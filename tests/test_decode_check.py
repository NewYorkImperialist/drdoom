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
    yield
    dc._CACHE.clear()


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
