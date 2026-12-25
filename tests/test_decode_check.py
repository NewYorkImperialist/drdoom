"""decode_check: every instruction the prover lifts is cross-checked against LLVM's disassembler.

The refused encodings are the red team's (spike/patches/burn/merge3-redteam.md F6, F7) and ones the random
sweep of spike/rd/decode-check.md found; each traps on an Apple M-series CPU or under Rosetta 2. The accepted
ones are what clang emits, where SLEIGH and LLVM spell the same instruction differently.
"""

from __future__ import annotations

import subprocess

import lief
import pytest

from drdoom import build, decode_check as dc
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Program


@pytest.fixture(autouse=True)
def cold_cache():
    dc._CACHE.clear()
    dc._FUNCTIONS.clear()
    yield
    dc._CACHE.clear()
    dc._FUNCTIONS.clear()
    dc._MAJORS.clear()


def problems(arch, hexbytes: str) -> list[dc.Problem]:
    """decode_check on the first instruction SLEIGH decodes in the bytes (the rest is what follows it)."""
    code = bytes.fromhex(hexbytes)
    first = dc.sweep(arch, code, 0x1000)[0]
    assert first[0] == 0x1000, "SLEIGH does not decode these bytes: nothing the prover would lift"
    return dc.check(arch, code, 0x1000, [first])


# --------------------------------------------------------------------------- refused

@pytest.mark.parametrize("hexbytes, ghidra", [
    ("c5f16ed7", "VMOVD"),            # vmovd xmm2, edi with VEX.vvvv = 1110 (F6)
    ("c5f17ed0", "VMOVD"),            # vmovd eax, xmm2, same
    ("ff3f", "INC"),                  # FF /7 with a memory operand (F6)
    ("ff3e", "INC"),
    ("fe17", "INC"),                  # FE /2 with a memory operand
    ("0fc50700", "PEXTRW"),           # PEXTRW with a memory operand
    ("ea00000000000090", "JMPF"),     # far jump: invalid in 64-bit mode
    ("c5f198b5", "KORTESTB"),         # VEX mask op with reserved vvvv
])
def test_x86_encodings_llvm_rejects(hexbytes, ghidra):
    probs = problems(X86_64, hexbytes)
    assert len(probs) == 1 and probs[0].sleigh.startswith(ghidra)
    assert "rejects the encoding" in probs[0].why


@pytest.mark.parametrize("word", [
    0x9240fc00,                       # "and x0, x0, #-1": imms all ones, reserved (F7)
    0xd239bf0b,                       # "eor x11, x24, #-1"
    0x522f7dd3,                       # "eor w19, w14, #0xffffffff"
])
def test_a64_reserved_logical_immediates(word):
    probs = problems(AARCH64, word.to_bytes(4, "little").hex())
    assert len(probs) == 1 and "rejects the encoding" in probs[0].why


def test_a64_softfail_is_refused():
    """ldr x0, [x0], #0: a load writing back into its own destination. LLVM calls it potentially undefined
    and the M-series traps on it."""
    probs = problems(AARCH64, "000440f8")
    assert len(probs) == 1 and "potentially undefined" in probs[0].why


@pytest.mark.parametrize("hexbytes", ["f74e1178", "00840078"])    # strh w23, [x23, #-0xec]!; strh w0, [x0], #8
def test_a64_store_writing_back_into_its_source(hexbytes):
    """LLVM accepts these; the Arm ARM makes them CONSTRAINED UNPREDICTABLE and the M-series traps."""
    probs = problems(AARCH64, hexbytes)
    assert len(probs) == 1 and "writes back into the base register" in probs[0].why


@pytest.mark.parametrize("hexbytes, llvm_len", [
    ("66e873650000", 6),              # call rel16 to SLEIGH (AMD), rel32 to LLVM (Intel ignores the 66)
    ("6666a9cff2da28", 5),            # two 66 prefixes: SLEIGH reads a 32-bit TEST, the CPU a 16-bit one
])
def test_x86_length_disagreements(hexbytes, llvm_len):
    probs = problems(X86_64, hexbytes)
    assert len(probs) == 1 and probs[0].why.startswith(f"LLVM decodes {llvm_len} bytes")


@pytest.mark.parametrize("hexbytes", [
    "660f7909",                       # EXTRQ to SLEIGH with a memory operand; vmwrite to LLVM; #UD on the CPU
    "ff6800",                         # JMPF [rax] to SLEIGH, jmp [rax] to LLVM
    "0f1826",                         # NOP/reserved to SLEIGH, prefetchrst2 to LLVM (Rosetta traps)
])
def test_x86_other_instruction(hexbytes):
    probs = problems(X86_64, hexbytes)
    assert len(probs) == 1 and "another instruction" in probs[0].why


@pytest.mark.parametrize("hexbytes", ["f3c1d405", "f2dd3a"])     # rep rcl; repne fnstsw
def test_x86_rep_prefix_on_other_instructions(hexbytes):
    probs = problems(X86_64, hexbytes)
    assert len(probs) == 1 and "rep" in probs[0].why


@pytest.mark.parametrize("hexbytes, llvm", [
    ("666601f0", "add ax, si"),                   # SLEIGH: ADD EAX,ESI (each 0x66 toggles; review F1)
    ("66668937", "mov word ptr [rdi], si"),
    ("6666896701", "mov word ptr [rdi + 1], sp"),
    ("66660fafc6", "imul ax, si"),
    ("66660f44c1", "cmove ax, cx"),
    ("6666d3e0", "shl ax, cl"),
    ("6666f7f1", "div cx"),
    ("666650", "push ax"),
    ("666658", "pop ax"),
])
def test_x86_repeated_operand_size_prefix(hexbytes, llvm):
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "byte(s) where Ghidra reads" in p[0].why and p[0].llvm == llvm


@pytest.mark.parametrize("hexbytes", ["660fae51ab", "660f77", "f30fae11", "660fae01"])  # ldmxcsr, emms, fxsave
def test_x86_prefix_on_no_prefix_instructions(hexbytes):
    """`66 0f ae /2` and `66 0f 77` trap on an x86-64 CPU (the survey on ubuntu-latest); both decoders accept."""
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "which allows none" in p[0].why


@pytest.mark.parametrize("hexbytes", [
    "678b07",                     # G1: mov eax, [edi]: SLEIGH sign-extends the address, the CPU zero-extends it
    "67488b0437", "67418b00",     # [edi+esi], [r8d]
    "67a4", "67f3ab", "67e200",   # G2: movsb, rep stosd, loop: SLEIGH keeps the upper halves of RSI/RDI/RCX
])
def test_x86_address_size_prefix(hexbytes):
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "0x67" in p[0].why


@pytest.mark.parametrize("hexbytes", [
    "6666d1e0", "66666a05", "6666c9", "6666c8080000",   # G4: shl by 1, push imm8, leave, enter
    "6666416a05",                                       # REX without W leaves the size to the prefixes
])
def test_x86_doubled_operand_size_prefix_without_a_width(hexbytes):
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "0x66 twice" in p[0].why


@pytest.mark.parametrize("hexbytes", ["6666ffd0", "6666e800000000"])    # call rax, call rel with doubled 66
def test_x86_doubled_operand_size_prefix_on_a_call(hexbytes):
    """Only REX.W exempts a call (the TLS `66 66 48 e8`): without it the 66 is vendor-dependent there."""
    p = problems(X86_64, hexbytes)
    assert len(p) == 1


@pytest.mark.parametrize("hexbytes", ["66c3", "66c20800", "66eb00", "667400", "66e300", "66e9000000000000",
                                      "66ff20", "66ffd0"])
def test_x86_operand_size_prefix_on_a_near_branch(hexbytes):
    """Intel ignores 0x66 on near branches, calls and returns; AMD truncates the target to 16 bits."""
    assert len(problems(X86_64, hexbytes)) == 1


@pytest.mark.parametrize("hexbytes", ["6666c5f97ec0", "666666 66c5f97ec0".replace(" ", ""), "2e6666c5f97ec0",
                                      "6666c4e1f97ec0", "6666c5f877", "6666c4e27d5807"])
def test_x86_prefix_in_front_of_vex(hexbytes):
    """G5: 66 before VEX is #UD; SLEIGH's toggle cancels for two, and LLVM accepts any number."""
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "in front of a VEX" in p[0].why


@pytest.mark.parametrize("hexbytes", [
    "67e800000000", "67e900000000",                     # addr32 call/jmp: the linker's GOTPCREL relaxation
    "67488d0437", "678d0437",                           # lea with 32-bit addresses (SLEIGH zero-extends)
    "66662e0f1f840000000000", "6766662e0f1f840000000000",  # clang's NOP padding
    "666648e800000000", "6648ff1500000000",             # the TLS general-dynamic call (-fno-plt: through the GOT)
    "6648ffd0",                                         # REX.W call rax
    "662e0f1f840000000000", "66900f1f00",               # single-66 NOPs (nopw cs:..., xchg ax,ax)
    "66666664488b042500000000",                         # lld's TLS relaxation (REX.W fixes the size)
    "66664801f0",                                       # REX.W: 64-bit whatever the 66s
    "66f30fb8c1", "66f30fbcc1", "66f30fbdc1",           # popcnt, tzcnt, lzcnt r16 (66 with F3: all agree)
    "66f20f38f1c1", "f2660f38f1c1",                     # crc32 r16
    "f2f30f58c1", "f3f20f58c1",                         # F2 with F3, no 66: the last one wins for all
    "62f17c0810d3", "62f17c4810d3", "62f17c8910d3",     # EVEX vmovups xmm, zmm, and zeroing under k1
    "62f17c5858d3",                                     # EVEX rounding control at 512 bits (L'L = 10, b = 1)
])
def test_x86_prefix_patterns_compilers_and_linkers_emit(hexbytes):
    assert problems(X86_64, hexbytes) == []


@pytest.mark.parametrize("hexbytes", ["f3660fefd2", "66f30fefd2", "f2660fefd2", "66f20fefd2", "f366410fefd2",
                                      "f3660f3a0fc108", "66f30f6ec7", "66f30fd7c0", "66f30f10c1"])
def test_x86_operand_size_with_rep_prefix_on_0f(hexbytes):
    """Round 3 H1: 66 with F2/F3 on a 0F opcode: SLEIGH reads the 66 (XMM) form, LLVM the MMX one, Rosetta traps
    (pxor, palignr, movd, pmovmskb; movss with 66 too: refused by the same rule, compilers never emit it)."""
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "0x66 together with f" in p[0].why, p


@pytest.mark.parametrize("hexbytes, what", [("62f17c6810d3", "L'L = 11"), ("62f17c681007", "L'L = 11"),
                                            ("62f17c8810d3", "no mask register")])
def test_x86_evex_reserved_fields(hexbytes, what):
    """Round 3 H2: EVEX.L'L = 11 without rounding control, and z = 1 with aaa = 000: both decoders accept them,
    the SDM and Intel's XED call them invalid."""
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and what in p[0].why, p


@pytest.mark.parametrize("hexbytes", ["6666480ffec1", "66664c0f7ec0", "6666480fd7c0"])
def test_x86_doubled_operand_size_prefix_with_rex_w_on_0f(hexbytes):
    """Round 3 H3: REX.W exempts a doubled 66 only off the 0F map: `66 66 48 0f fe c1` is PADDD MM0,MM1 to SLEIGH
    (its toggles cancel), paddd xmm0, xmm1 to LLVM and the CPU."""
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "0x66 twice" in p[0].why, p


@pytest.mark.parametrize("hexbytes", ["66c8080000", "66c9"])
def test_x86_operand_size_prefix_on_enter_leave(hexbytes):
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and "enter or leave" in p[0].why, p


@pytest.mark.parametrize("hexbytes, sleigh, llvm", [
    ("62f17c1858d3", "XMM", "ZMM"),     # EVEX rounding control: 512 bits whatever L'L says; SLEIGH reads L'L
    ("62f17c7858d3", "YMM", "ZMM"),
    ("f3480f7e16", "XMM", "MM"),        # LLVM's misread of f3 REX.W 0f 7e: refused too (compilers don't emit it)
])
def test_x86_vector_register_class(hexbytes, sleigh, llvm):
    """Round 3: the classes of the vector registers (MM, XMM, YMM, ZMM) must agree; the backstop for H1 and H2."""
    p = problems(X86_64, hexbytes)
    assert len(p) == 1 and f"as {llvm} where Ghidra reads {sleigh}" in p[0].why, p


def test_x86_vector_register_class_rule_alone():
    """The class comparison without the prefix rules in front of it: H1's bytes give the class reason too."""
    sl = ("PXOR", "XMM2, XMM2", 5)
    g = dc._Llvm("ok", 5, "pxor", "pxor mm2, mm2")
    assert "as MM where Ghidra reads XMM" in dc._x86_vector_classes(sl, g)
    assert dc._x86_vector_classes(("PXOR", "XMM2, XMM2", 4), dc._Llvm("ok", 4, "pxor", "pxor xmm2, xmm2")) is None
    gather = ("VPGATHERQD", "YMM1{K1}, qword ptr [RAX*0x1]", 11)    # SLEIGH prints a VSIB index as a GPR
    assert dc._x86_vector_classes(gather, dc._Llvm("ok", 11, "vpgatherqd",
                                                   "vpgatherqd ymm1 {k1}, dword ptr [1*zmm0]")) is None


def test_x86_mov_to_cs():
    probs = problems(X86_64, "8e0e")
    assert len(probs) == 1 and "CS" in probs[0].why


def test_problem_text_and_reason():
    probs = problems(X86_64, "ff3e")
    text = dc.reason(probs, "the original")
    assert text.startswith(f"{dc.REASON} in the original: at 0x1000 (bytes ff 3e, which Ghidra reads as 'INC")
    assert "LLVM's disassembler rejects the encoding" in text


# --------------------------------------------------------------------------- accepted

@pytest.mark.parametrize("arch, hexbytes", [
    (X86_64, "7419"), (X86_64, "750a"), (X86_64, "731f"), (X86_64, "721d"),        # jz/je, jnz, jnc/jae, jc/jb
    (X86_64, "0f94c0"), (X86_64, "0f42ca"), (X86_64, "0f43c7"),                    # setz, cmovc, cmovnc
    (X86_64, "48b878563412ffffffff"),                                               # MOV / movabs
    (X86_64, "f0480fc10500000000"), (X86_64, "f00fb011"), (X86_64, "f048ff0401"),  # lock xadd/cmpxchg/inc
    (X86_64, "f348a5"), (X86_64, "f3a4"), (X86_64, "dfe8"),                        # rep movsq/movsb, fucomip
    (X86_64, "f3c3"), (X86_64, "f2c3"), (X86_64, "f390"), (X86_64, "f30fbcc0"),    # rep ret, bnd ret, pause, tzcnt
    (X86_64, "f30f1efa"), (X86_64, "662e0f1f840000000000"), (X86_64, "48c1e003"),  # endbr64, nopw, shl
    (X86_64, "e1d1"), (X86_64, "48a7"),                                            # loopz/loope, CMPSD/cmpsq
    (X86_64, "c5fe6f07"), (X86_64, "62f17d48fec1"),                                # vmovdqu, vpaddd zmm
    (X86_64, "0f180e"), (X86_64, "0f0d0e"),                                        # prefetcht0 (NOP), prefetchw
    (X86_64, "66662e0f1f840000000000"), (X86_64, "666648e800000000"),              # clang's NOP pad, TLS call
    (X86_64, "6601f0"), (X86_64, "66896701"), (X86_64, "f348ab"), (X86_64, "a7"),  # add ax,si; mov; rep stosq
    (X86_64, "62f27e08350424"), (X86_64, "62f2fd29a10c18"),                        # vpmovqd [rsp]; vpscatterqq
    (X86_64, "62f27d49910c0500000000"), (X86_64, "d9c9"),                          # vpgatherqd; fxch
    (X86_64, "0f77"), (X86_64, "0fae5424fc"), (X86_64, "480fae00"),                # emms, ldmxcsr, fxsave64
    (AARCH64, "42000054"), (AARCH64, "43000054"),                                  # b.cs/b.hs, b.cc/b.lo
    (AARCH64, "e97f40b2"), (AARCH64, "00a4082f"), (AARCH64, "54a6086f"),           # orr/mov, uxtl/ushll(2)
    (AARCH64, "21a4084f"), (AARCH64, "28791f33"), (AARCH64, "ff0308eb"),           # sxtl2, bfm/bfi, negs/cmp
    (AARCH64, "0104185e"), (AARCH64, "fd7bbfa9"), (AARCH64, "c0035fd6"),           # dup/mov, stp fp,lr; ret
    (AARCH64, "e10700a9"), (AARCH64, "e08f0078"),                                  # stp, strh [sp]!
])
def test_aliases_are_one_family(arch, hexbytes):
    assert problems(arch, hexbytes) == []


@pytest.mark.parametrize("arch, sleigh, llvm, same", [
    (X86_64, "JZ", "je", True), (X86_64, "CMOVNBE", "cmova", True), (X86_64, "SETPE", "setp", True),
    (X86_64, "MOV", "movabs", True), (X86_64, "ADD.LOCK", "add", True), (X86_64, "CMPSD", "cmpltsd", True),
    (X86_64, "VPCMPUB", "vpcmpnleub", True), (X86_64, "CMPCXADD", "cmpbxadd", True),
    (X86_64, "ADD", "sub", False), (X86_64, "JZ", "jne", False), (X86_64, "INC", "dec", False),
    (X86_64, "JMPF", "jmp", False),
    (AARCH64, "negs", "cmp", True), (AARCH64, "orr", "mov", True), (AARCH64, "ubfm", "lsl", True),
    (AARCH64, "csinc", "cset", True), (AARCH64, "hint", "nop", True), (AARCH64, "b.cs", "b.hs", True),
    (AARCH64, "add", "sub", False), (AARCH64, "cmp", "cmn", False), (AARCH64, "b.cs", "b.lo", False),
    (AARCH64, "lsl", "asr", False),
])
def test_same_family(arch, sleigh, llvm, same):
    assert dc.same_family(arch, sleigh, llvm) is same


C_SOURCE = r"""
#include <stdint.h>
struct bits { unsigned a : 3, b : 7, c : 22; };
long pick(long a, long b, int c) { return c > 3 ? a : b; }
int is_zero(unsigned x) { return x == 0; }
uint64_t big(uint64_t x) { return x * 0x9e3779b97f4a7c15ull + 0x123456789abcdefull; }
int field(struct bits *p, int v) { p->b = v; return p->c + p->a; }
long shifts(long x, unsigned long y, int n) { return (x >> n) ^ (long)(y << (n & 7)) ^ (long)(y >> 3); }
int add_atomic(int *p, int v) { return __atomic_fetch_add(p, v, __ATOMIC_SEQ_CST); }
int cas(long *p, long o, long n) { return __atomic_compare_exchange_n(p, &o, n, 0, 5, 5); }
void widen(int64_t *out, const int8_t *in, int n) { for (int i = 0; i < n; i++) out[i] = in[i]; }
unsigned ctz(unsigned long x) { return x ? __builtin_ctzl(x) : 64; }
double mix(double a, float b, long c) { return a * b + (double)c; }
int sw(int x) { switch (x) { case 0: return 7; case 1: return 9; case 2: return 13; case 5: return 4; }
                return -1; }
unsigned long mulhi(unsigned long a, unsigned long b) { return (unsigned long)(((unsigned __int128)a * b) >> 64); }
"""


@pytest.mark.parametrize("target, flags", [
    ("x86_64-linux-gnu", "-O0"), ("x86_64-linux-gnu", "-O2"), ("x86_64-linux-gnu", "-O3 -march=x86-64-v4"),
    ("aarch64-linux-gnu", "-O0"), ("aarch64-linux-gnu", "-O2"), ("aarch64-linux-gnu", "-O3 -mcpu=apple-m1"),
])
def test_clang_output_is_not_refused(tmp_path, target, flags):
    src = tmp_path / "f.c"
    src.write_text(C_SOURCE)
    obj = tmp_path / "f.o"
    subprocess.run([build.clang(), f"--target={target}", *flags.split(), "-ffreestanding", "-c", "-o", str(obj),
                    str(src)], check=True)
    elf = lief.parse(str(obj))
    arch = X86_64 if target.startswith("x86") else AARCH64
    text = next(s for s in elf.sections if s.name == ".text")
    code = bytes(text.content)
    insns = []
    for sym in elf.symbols:
        if sym.type == lief.ELF.Symbol.TYPE.FUNC and sym.size:
            insns += dc.sweep(arch, code[sym.value:sym.value + sym.size], sym.value)
    assert len(insns) > 50
    assert dc.check(arch, code, 0, insns) == []


# --------------------------------------------------------------------------- batching, caching, failing closed

def test_one_process_per_batch_and_cached(monkeypatch):
    calls = []
    real = dc._run

    def counting(cmd, workdir, stdin):
        if "--version" not in cmd:
            calls.append(cmd[0])
        return real(cmd, workdir, stdin)

    monkeypatch.setattr(dc, "_run", counting)
    a = bytes.fromhex("554889e5c5f16ed7ff3f5dc3")       # push rbp; mov rbp, rsp; 2 bad; pop rbp; ret
    b = bytes.fromhex("31c0c3")
    got = dc.check_many(X86_64, [([(0x1000, a)], None), ([(0x2000, b)], None)])
    assert len(calls) == 1
    assert [p.addr for p in got[0]] == [0x1004, 0x1008] and got[1] == []
    assert dc.check(X86_64, a, 0x1000) == got[0] and len(calls) == 1     # every window cached: no process


def test_fails_closed_without_llvm(monkeypatch):
    monkeypatch.setattr(build, "tool", lambda name: "/nonexistent/" + name)
    for arch, code in ((X86_64, "31c0c3"), (AARCH64, "c0035fd6")):
        probs = dc.check(arch, bytes.fromhex(code), 0x1000)
        assert len(probs) == 1 and "could not cross-check" in probs[0].why


def test_check_programs_reads_what_was_lifted():
    """Only the instructions a Program lifted are checked, each against its own program's bytes and parts."""
    main = bytes.fromhex("85ff7402ff3e31c0c3")         # test edi, edi; jz +2; FF /7 [rsi]; xor eax, eax; ret
    cold = bytes.fromhex("c5f16ed7c3")
    a = Program(X86_64, main, 0x1000, parts=((0x5000, cold),))
    b = Program(X86_64, bytes.fromhex("31c0c3"), 0x9000)
    for addr in (0x1000, 0x1002, 0x1006, 0x1008):     # the path that jumps over the bad instruction
        a.insn(addr)
    for addr in (0x9000, 0x9002):
        b.insn(addr)
    assert dc.check_programs([a, b]) == [[], []]
    a.insn(0x1004)
    a.insn(0x5000)
    bad_a, bad_b = dc.check_programs([a, b])
    assert [p.addr for p in bad_a] == [0x1004, 0x5000] and bad_b == []


# --------------------------------------------------------------------------- the parsers and the version, with
# the tools' answers changed (decode-check-review.md F4, F5)

def _changed(monkeypatch, tool: str, change):
    """dc._run, with `change(rc, out, err) -> (rc, out, err)` applied to what `tool` answers (not --version)."""
    real = dc._run

    def fake(cmd, workdir, stdin):
        rc, out, err = real(cmd, workdir, stdin)
        if cmd[0].endswith(tool) and "--version" not in cmd:
            rc, out, err = change(rc, out, err)
        return rc, out, err
    monkeypatch.setattr(dc, "_run", fake)


def _refused(arch, hexbytes):
    probs = dc.check(arch, bytes.fromhex(hexbytes), 0x1000)
    return len(probs) == 1 and probs[0].why.startswith(dc.UNAVAILABLE)


def test_objdump_exit_status_counts(monkeypatch):
    _changed(monkeypatch, "llvm-objdump", lambda rc, out, err: (1, out, err))
    assert _refused(X86_64, "31c0c3")


def test_objdump_stderr_counts(monkeypatch):
    _changed(monkeypatch, "llvm-objdump", lambda rc, out, err: (rc, out, err + "warning: something new\n"))
    assert _refused(X86_64, "31c0c3")


def test_mc_printed_line_count_is_checked(monkeypatch):
    """One printed instruction more than the words sent: the lines can't be matched to the words."""
    _changed(monkeypatch, "llvm-mc", lambda rc, out, err: (rc, out + "\tnop\n", err))
    assert _refused(AARCH64, "1f2003d5c0035fd6")


def test_mc_unknown_stderr_line_refuses(monkeypatch):
    """A SoftFail word prints its instruction, so only the warning tells it apart: a warning reworded (by
    another LLVM version) must refuse, not pass."""
    _changed(monkeypatch, "llvm-mc", lambda rc, out, err: (rc, out, err.replace("potentially undefined",
                                                                                "possibly unpredictable")))
    assert _refused(AARCH64, "000440f8")
    _changed(monkeypatch, "llvm-mc", lambda rc, out, err: (rc, out, err + "<stdin>:1:1: note: new\n"))
    assert _refused(AARCH64, "1f2003d5")


@pytest.mark.parametrize("version", ["LLVM (http://llvm.org/):\n  LLVM version 18.1.3\n",
                                     "LLVM (http://llvm.org/):\n  LLVM version 22.1.0\n",
                                     "LLVM (http://llvm.org/):\n  LLVM version 24.0.0\n",
                                     "Apple LLVM version 17.0.0\n", "garbage\n"])
def test_llvm_version_outside_the_tested_range_refuses(monkeypatch, version):
    real = dc._run

    def fake(cmd, workdir, stdin):
        return (0, version, "") if "--version" in cmd else real(cmd, workdir, stdin)
    monkeypatch.setattr(dc, "_run", fake)
    dc._MAJORS.clear()
    for arch, code in ((X86_64, "31c0c3"), (AARCH64, "c0035fd6")):
        probs = dc.check(arch, bytes.fromhex(code), 0x1000)
        assert len(probs) == 1 and "LLVM_TESTED" in probs[0].why


@pytest.mark.parametrize("major", [21, 23])
def test_tested_llvm_versions_pass(monkeypatch, major):
    """LLVM_TESTED is exactly the surveyed versions (round 3: 22 was accepted without a survey)."""
    real = dc._run

    def fake(cmd, workdir, stdin):
        return (0, f"LLVM (http://llvm.org/):\n  LLVM version {major}.1.0\n", "") if "--version" in cmd \
            else real(cmd, workdir, stdin)
    monkeypatch.setattr(dc, "_run", fake)
    dc._MAJORS.clear()
    assert dc.LLVM_TESTED == frozenset({21, 23}) and dc.tested_text() == "LLVM 21 or 23"
    for tool in ("llvm-objdump", "llvm-mc"):
        dc._tool(tool)


def test_this_llvm_is_in_the_tested_range():
    for tool in ("llvm-objdump", "llvm-mc"):
        dc._tool(tool)


def test_check_programs_second_program():
    """A problem only in the second program (the recovered C's build) is found and reported there."""
    a = Program(X86_64, bytes.fromhex("31c0c3"), 0x1000)
    b = Program(X86_64, bytes.fromhex("c5f16ed7c3"), 0x9000)
    a.insn(0x1000), a.insn(0x1002), b.insn(0x9000), b.insn(0x9004)
    bad_a, bad_b = dc.check_programs([a, b])
    assert bad_a == [] and [p.addr for p in bad_b] == [0x9000]


# --------------------------------------------------------------------------- the analyses' checked decoder

def test_checked_batches_and_remembers(monkeypatch):
    calls = []
    real = dc._run

    def counting(cmd, workdir, stdin):
        if "--version" not in cmd:
            calls.append(cmd[0])
        return real(cmd, workdir, stdin)
    monkeypatch.setattr(dc, "_run", counting)
    code = bytes.fromhex("31c0666601f0c3")       # xor eax, eax; add ax, si (doubled 66); ret
    c = dc.Checked(X86_64)
    for addr, n in dc.sweep(X86_64, code, 0x1000):
        c.note(addr, n, 0x1000, code)
    assert [p.addr for p in c.problems()] == [0x1002] and len(calls) == 1
    assert c.problems([0x1000, 0x1006]) == [] and [p.addr for p in c.problems([0x1002])] == [0x1002]
    assert len(calls) == 1


def test_checked_fails_closed(monkeypatch):
    monkeypatch.setattr(build, "tool", lambda name: "/nonexistent/" + name)
    c = dc.Checked(X86_64)
    c.note(0x1000, 2, 0x1000, bytes.fromhex("31c0c3"))
    c.note(0x1002, 1, 0x1000, bytes.fromhex("31c0c3"))
    probs = c.problems([0x1002])
    assert len(probs) == 1 and probs[0].why.startswith(dc.UNAVAILABLE)


def test_check_functions():
    good, bad = (0x1000, bytes.fromhex("31c0c3")), (0x2000, bytes.fromhex("66660f44c1c3"))
    assert dc.check_functions(X86_64, [good]) == []
    assert [p.addr for p in dc.check_functions(X86_64, [good, bad])] == [0x2000]


# --------------------------------------------------------------------------- noreturn.py and retuse.py

def _asm_fn(name: str, body: str) -> str:
    return (f'__asm__(".globl {name}\\n.type {name},%function\\n.p2align 4\\n{name}:\\n.intel_syntax noprefix\\n'
            f'{body}.size {name}, .-{name}\\n");\n')


@pytest.mark.parametrize("body, never", [
    (".byte 0x66,0x66,0xb8,0x00,0x00,0xc3,0x90\\nud2\\n", False),   # mov ax, 0; ret to the CPU (review F2)
    ("mov eax, 0\\nud2\\n", True),
])
def test_noreturn_misread_code_may_return(body, never):
    from drdoom import noreturn
    from tests.helpers import original
    img = original(_asm_fn("g", body) + "int main(void) { return 0; }\n", "x86_64-elf")
    d = noreturn.analyze(img).decision(img.symbols["g"])
    assert d.never_returns is never
    assert (dc.REASON in d.reason) is not never


@pytest.mark.parametrize("hidden", [True, False])
def test_retuse_misread_caller_reads_everything(hidden):
    from drdoom import retuse
    from tests.helpers import original
    after = ".byte 0x66,0x66,0xb8,0x00,0x00,0x89,0x03\\n" if hidden else "mov eax, 0\\nmov [rbx], ax\\n"
    img = original(_asm_fn("f", "lea eax, [rdi+1]\\nret\\n")
                   + _asm_fn("h", f"push rbx\\nmov rbx, rsi\\ncall f\\n{after}pop rbx\\nret\\n"), "x86_64-elf")
    fs = {f.addr: retuse.CodeRange(f.addr, img.read(f.addr, f.size)) for f in img.functions.values() if f.size}
    f, h = img.symbols["f"], img.symbols["h"]
    use = retuse.return_use(img.arch, f, fs)
    an = retuse.DemandAnalysis(img.arch, fs)
    if hidden:
        assert use.width == 8 and dc.REASON in use.unreadable
        assert an.ret_demand(f).mask == retuse.FULL and an.ret_demand(f).open
        assert retuse.unreadable(img.arch, fs, skip=h) == ""       # the asking function's own code is left out
    else:
        assert use.width == 0 and use.unreadable == "" and an.ret_demand(f).mask == 0


def test_noreturn_checks_every_function_in_one_process(monkeypatch):
    from drdoom import noreturn
    from tests.helpers import original
    src = "__attribute__((noinline, noreturn)) void die(void) { for (;;) __builtin_trap(); }\n" + "".join(
        f"__attribute__((noinline)) int f{i}(int x) {{ if (x == {i}) die(); return x * {i} + (x > 3 ? "
        f"f{max(i - 1, 0)}(x - 1) : 0); }}\n" for i in range(30))
    img = original(src, "x86_64-elf")
    calls = []
    real = dc._run

    def counting(cmd, workdir, stdin):
        if "--version" not in cmd:
            calls.append(cmd[0])
        return real(cmd, workdir, stdin)
    monkeypatch.setattr(dc, "_run", counting)
    a = noreturn.analyze(img)
    assert a.never_returns(img.symbols["die"]) and not a.never_returns(img.symbols["f7"])
    assert len(calls) == 1
