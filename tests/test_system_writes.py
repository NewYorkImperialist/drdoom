"""Writes of system state: SLEIGH lifts them as plain register writes, or as nothing at all.

`mov %ax,%fs`, cli, popfq, xsetbv and the like came out as writes of FS, IF, TF, XCR0, which nothing compares, so
`mov %ax,%fs; lea 1(%rdi),%eax; ret` was PROVEN equal to `return x + 1`, though on hardware it faults or changes
the machine for everything after it. wbinvd and hlt, and arm64 stg (a tag store) lift to no effect at all. Now
the executor refuses a write to any register outside symex.writable_registers (so does the tail-target check,
which runs it), and sleigh_fixes refuses instructions Ghidra lifts to no effect that are not no-ops (and MTE, and pointer
authentication of anything but the return address). The return address's own signing and authentication must
pair up (symex _PAC_SIGN).
"""

from __future__ import annotations

import re
import shutil
import subprocess

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import PROVEN, UNSUPPORTED
from drdoom import borrow_ni
from drdoom.symex import Program, Signature as S
from tests.helpers import tail_target
from tests.test_holes_f2 import asm as x86_asm

PLUS1_X86 = "lea eax, [rdi + 1]; ret"
PLUS1_A64 = "add w0, w0, #1; ret"


def a64_asm(text: str) -> bytes:
    mc = shutil.which("llvm-mc") or shutil.which("llvm-mc-18") or "/opt/homebrew/opt/llvm/bin/llvm-mc"
    out = subprocess.run([mc, "-triple=aarch64", "-mattr=+mte,+pauth,+bti", "-show-encoding"],
                         input=text.replace(";", "\n") + "\n", capture_output=True, text=True, check=True).stdout
    return b"".join(bytes(int(x, 16) for x in m.group(1).split(","))
                    for m in re.finditer(r"encoding: \[([^\]]*)\]", out))


def check(arch, a: bytes, b: bytes) -> equiv.Result:
    return equiv.check(arch, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), S(4, [4]))


X86_CASES = {
    "mov-fs": ("mov fs, ax", "writes FS"),
    "pop-gs": ("push rdi; pop gs", "writes GS"),
    "lss": ("lss eax, [rsi]", "writes SS"),
    "cli": ("cli", "writes IF"),
    "popfq-tf": ("push 0x102; popfq", "writes rflags"),       # TF (bit 8) set: a trap after every instruction
    "xsetbv": ("xor ecx, ecx; mov eax, 3; xor edx, edx; xsetbv", "writes XCR0"),
    "mov-cr0": ("mov cr0, rax", "writes CR0"),
    "clac": ("clac", "writes AC"),
    "rstorssp": ("rstorssp [rsi]", "writes SSP"),
    "wbinvd": ("wbinvd", "wbinvd"),
    "hlt": ("hlt", "hlt"),
    "invd": ("invd", "invd"),
    "fwait": ("fwait", "no effect"),
    "lar": ("lar eax, edi", "lar"),                           # Ghidra: eax = edi & 0xffff00, ZF = 1
    "lar-mem": ("lar eax, word ptr [rsi]", "lar"),
    "rdsspd": ("rdsspd eax", "register operand"),             # Ghidra: NOP EAX
}


@pytest.mark.parametrize("pre,why", X86_CASES.values(), ids=X86_CASES.keys())
def test_x86_system_state_is_not_proven(pre, why):
    r = check(X86_64, x86_asm(f"{pre}; {PLUS1_X86}"), x86_asm(PLUS1_X86))
    assert r.verdict == UNSUPPORTED and why in r.reason, (r.verdict, r.reason)


def test_x86_lar_flag_is_not_proven():
    """lar of a null selector clears ZF on hardware; Ghidra's ZF = 1 made this PROVEN equal to `return 1`."""
    r = check(X86_64, x86_asm("xor eax, eax; lar ecx, edi; setz al; ret"), x86_asm("mov eax, 1; ret"))
    assert r.verdict == UNSUPPORTED and "lar" in r.reason, (r.verdict, r.reason)


A64_CASES = {
    "stg": ("stg x1, [x1]", "memory tagging"),
    "st2g": ("st2g x1, [x1]", "memory tagging"),
    "ldg": ("ldg x1, [x1]", "memory tagging"),
    "stgp": ("stgp x1, x2, [x1]", "memory tagging"),
    "pacia": ("pacia x1, x2", "pointer authentication"),
    "xpaci": ("xpaci x1", "pointer authentication"),
    "msr-tpidr": ("msr tpidr_el0, x1", "system register"),
    "hint-chkfeat": ("hint #0x28", "no effect"),
}


@pytest.mark.parametrize("pre,why", A64_CASES.values(), ids=A64_CASES.keys())
def test_arm64_system_state_is_not_proven(pre, why):
    r = check(AARCH64, a64_asm(f"{pre}; {PLUS1_A64}"), a64_asm(PLUS1_A64))
    assert r.verdict == UNSUPPORTED and why in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("arch,pre", [
    (X86_64, "endbr64; nop; nop dword ptr [rax]; pause; lfence; prefetcht0 [rsi]; prefetchw [rsi]"),
    (X86_64, "nop word ptr cs:[rax + rax]; mfence; sfence"),
    (AARCH64, "bti c; paciasp; nop; csdb; autiasp"),
    (AARCH64, "pacibsp; autibsp; xpaclri"),
], ids=["x86-nops", "x86-nops2", "arm64-pac-ret", "arm64-pacib"])
def test_real_no_ops_still_prove(arch, pre):
    enc = x86_asm if arch is X86_64 else a64_asm
    plus1 = PLUS1_X86 if arch is X86_64 else PLUS1_A64
    r = check(arch, enc(f"{pre}; {plus1}"), enc(plus1))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("pre", ["ldr wzr, [x1]", "ldrb wzr, [x1, #3]", "ldar wzr, [x1]"])
def test_arm64_discarded_load_still_proves(pre):
    """clang compiles `(void)*volatile_p` to `ldr wzr, [x0]`: a load whose value Ghidra drops with the write to
    wzr. The executor runs the load (its access and fault), so it is no "no effect" instruction."""
    r = check(AARCH64, a64_asm(f"{pre}; {PLUS1_A64}"), a64_asm(PLUS1_A64))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_arm64_retab_is_a_return():
    """arm64e: pacibsp ... retab signs and authenticates the return address: matched, the same as ret."""
    r = check(AARCH64, a64_asm("pacibsp; add w0, w0, #1; retab"), a64_asm(PLUS1_A64))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# Sign and authenticate that don't pair up: on PAC hardware each traps (or returns to a corrupted address) or
# hands out the signed value, and retaa/retab are undefined instructions on a core without PAC. The model
# treated the hints as no-ops and retab as ret, so all of them were PROVEN equal to working code.
PAC_BAD = {
    "retab-unsigned": ("add w0, w0, #1; retab", PLUS1_A64, "cannot match"),
    "aut-unsigned": ("autiasp; add w0, w0, #1; ret", PLUS1_A64, "cannot match"),
    "sign-no-aut": ("paciasp; add w0, w0, #1; ret", PLUS1_A64, "cannot match"),
    "key-a-then-b": ("paciasp; add w0, w0, #1; retab", PLUS1_A64, "cannot match"),
    "sp-moved": ("paciasp; sub sp, sp, #16; autiasp; add sp, sp, #16; add w0, w0, #1; ret", PLUS1_A64,
                 "cannot match"),
    "signed-escapes": ("paciasp; mov x0, x30; autiasp; ret", "mov x0, x30; ret", "cannot match"),
    "stripped-then-aut": ("pacibsp; xpaclri; autibsp; add w0, w0, #1; ret", PLUS1_A64, "cannot match"),
    "zero-then-sp": ("paciaz; add w0, w0, #1; autiasp; ret", PLUS1_A64, "cannot match"),
    "stored": ("paciasp; str x30, [x1]; autiasp; add w0, w0, #1; ret", "str x30, [x1]; add w0, w0, #1; ret",
               "stored outside"),
    "compared": ("paciasp; cmp x30, x1; cset w0, eq; autiasp; ret", "cmp x30, x1; cset w0, eq; ret", "compared"),
    "computed": ("paciasp; add x0, x30, #0; autiasp; ret", "mov x0, x30; ret", "computed"),
    # x0 need not be canonical, and authenticating a non-canonical pointer fails: x0 comes back changed.
    "not-a-return-address": ("mov x9, x30; mov x30, x0; paciasp; autiasp; mov x0, x30; mov x30, x9; ret", "ret",
                             "not a return address"),
    "signed-twice": ("paciasp; paciasp; autiasp; autiasp; add w0, w0, #1; ret", PLUS1_A64, "not a return address"),
}


@pytest.mark.parametrize("a,b,why", PAC_BAD.values(), ids=PAC_BAD.keys())
def test_arm64_unmatched_pointer_authentication_is_not_proven(a, b, why):
    r = check(AARCH64, a64_asm(a), a64_asm(b))
    assert r.verdict == UNSUPPORTED and "pointer authentication" in r.reason and why in r.reason, \
        (r.verdict, r.reason)


_CALL16 = "movz x16, #0x20, lsl #16; blr x16"
PAC_CLANG = {
    # clang -O2 -mbranch-protection=pac-ret(+b-key)(+leaf), with the call to g at 0x200000.
    "call": (f"stp x29, x30, [sp, #-16]!; mov x29, sp; {_CALL16}; add w0, w0, #1; ldp x29, x30, [sp], #16; RET",
             S(4, [4])),
    "frame-visible": ("sub sp, sp, #48; stp x20, x19, [sp, #32]; mov w19, w0; mov x0, sp; stp x29, x30, [sp, #16];"
                      f" add x29, sp, #16; mov x20, sp; {_CALL16}; and w8, w19, #0x3; ldp x29, x30, [sp, #16];"
                      " ldr w0, [x20, w8, uxtw #2]; ldp x20, x19, [sp, #32]; add sp, sp, #48; RET", S(0, [8])),
    "leaf": ("add w0, w0, #1; RET", None),
    "return-address": ("str x30, [sp, #-16]!; xpaclri; mov x0, x30; ldr x30, [sp], #16; RET", None),
}


@pytest.mark.parametrize("sign,ret", [("paciasp", "autiasp; ret"), ("pacibsp", "autibsp; ret"),
                                      ("pacibsp", "retab"), ("paciasp", "retaa")], ids=["a", "b", "retab", "retaa"])
@pytest.mark.parametrize("name", PAC_CLANG)
def test_arm64_compiler_pointer_authentication_still_proves(name, sign, ret):
    body, callee = PAC_CLANG[name]
    sig = S(8, []) if name == "return-address" else S(4, [4])
    r = equiv.check(AARCH64, equiv.Version(a64_asm(f"{sign}; " + body.replace("RET", ret)), 0x100000, "original"),
                    equiv.Version(a64_asm(body.replace("RET", "ret")), equiv.RECOMPILED_BASE, "recompiled"), sig,
                    callee_sigs={0x200000: callee} if callee else {})
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_tail_jump_target_writing_a_segment_register_is_refused():
    """borrow_ni: a cold part that loads FS does what no C function does; the check runs the executor, which
    refuses the write, so a target with no symbol is not proven."""
    out = tail_target(X86_64, x86_asm("mov fs, di; mov eax, 1; ret"), ret_bytes=4)
    assert out.verdict == borrow_ni.UNDECIDED and "FS" in out.why, out
    assert tail_target(X86_64, x86_asm("mov eax, 1; ret"), ret_bytes=4).verdict == borrow_ni.INDEPENDENT


@pytest.mark.parametrize("keep,restore", [
    ("vmovd xmm16, edi", "vmovd eax, xmm16"),
    ("kmovd k1, edi", "kmovd eax, k1"),
], ids=["zmm16", "k1"])
def test_x86_avx512_registers_do_not_survive_calls(keep, restore):
    """SysV: ZMM16-31 and K0-K7 are caller-saved. Keeping x there across a call was PROVEN equal to spilling it."""
    from tests.test_holes_f2 import CALL_G, G, check_asm
    a = f"push rbx; mov ebx, edi; {keep}; {CALL_G}; {restore}; pop rbx; ret"
    b = f"push rbx; mov ebx, edi; {CALL_G}; mov eax, ebx; pop rbx; ret"
    r = check_asm(a, b, S(4, [4]), {G: S(4, [])})
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=["x86", "arm64"])
def test_calls_clobber_every_caller_saved_vector_and_mask_byte(arch, monkeypatch):
    """After a call, ZMM16-31 and K0-K7 (x86), and the z bytes above q0-q31 and p0-p15 (arm64 SVE) hold the
    callee's junk, not what they held before. No arm64 instruction the prover runs reads them yet."""
    from drdoom import symex
    regs = symex.register_table(arch)
    if arch is X86_64:
        names = [*(f"ZMM{i}" for i in range(16, 32)), *(f"K{i}" for i in range(8))]
        want = {b for n in names for b in range(regs[n].offset, regs[n].offset + regs[n].size)}
        code = x86_asm("push rbx; movabs r11, 0x200000; call r11; pop rbx; ret")
    else:
        want = {b for i in range(32) for b in range(regs[f"z{i}"].offset + 16, regs[f"z{i}"].offset + 32)}
        want |= {b for i in range(16) for b in range(regs[f"p{i}"].offset, regs[f"p{i}"].offset + regs[f"p{i}"].size)}
        code = a64_asm("stp x29, x30, [sp, #-16]!; bl #0x100; ldp x29, x30, [sp], #16; ret")
    seen = []
    exit_ = symex.Executor._exit

    def spy(self, st, kind, ret_target):
        seen.append({b: str(self.read(st, symex.RegRef(b, 1))) for b in want})
        return exit_(self, st, kind, ret_target)

    monkeypatch.setattr(symex.Executor, "_exit", spy)
    symex.Executor(Program(arch, code, 0x100000), symex.Inputs(arch, []), "A").run()
    assert seen
    for final in seen:
        kept = sorted(b for b in want if "clobber" not in final[b])
        assert not kept, [hex(b) for b in kept[:8]]
