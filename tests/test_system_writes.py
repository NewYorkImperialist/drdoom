"""Writes of system state: SLEIGH lifts them as plain register writes, or as nothing at all.

`mov %ax,%fs`, cli, popfq, xsetbv and the like came out as writes of FS, IF, TF, XCR0, which nothing compares, so
`mov %ax,%fs; lea 1(%rdi),%eax; ret` was PROVEN equal to `return x + 1`, though on hardware it faults or changes
the machine for everything after it. wbinvd and hlt, and arm64 stg (a tag store) lift to no effect at all. Now
the executor refuses a write to any register outside symex.writable_registers, borrowed_state counts one as a
use, and sleigh_fixes refuses instructions Ghidra lifts to no effect that are not no-ops (and MTE, and pointer
authentication of anything but the return address).
"""

from __future__ import annotations

import re
import shutil
import subprocess

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import PROVEN, UNSUPPORTED
from drdoom.symex import Program, Signature as S, borrowed_state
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
    (AARCH64, "pacibsp; xpaclri; autibsp"),
], ids=["x86-nops", "x86-nops2", "arm64-pac-ret", "arm64-pacib"])
def test_real_no_ops_still_prove(arch, pre):
    enc = x86_asm if arch is X86_64 else a64_asm
    plus1 = PLUS1_X86 if arch is X86_64 else PLUS1_A64
    r = check(arch, enc(f"{pre}; {plus1}"), enc(plus1))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_arm64_retab_is_a_return():
    """arm64e: pacibsp ... retab signs and authenticates the return address; without PAC, the same as ret."""
    r = check(AARCH64, a64_asm("pacibsp; add w0, w0, #1; retab"), a64_asm(PLUS1_A64))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_tail_jump_target_writing_a_segment_register_is_a_use():
    """borrowed_state: a cold part that loads FS uses state no C function has."""
    code = x86_asm("mov fs, di; mov eax, 1; ret")
    uses, unfollowed = borrowed_state(X86_64, [Program(X86_64, code, 0x1000)], 0x1000, ret_bytes=4, nargs=1)
    assert any("writes FS" in u for u in uses), (uses, unfollowed)
    ok = x86_asm("mov eax, 1; ret")
    assert borrowed_state(X86_64, [Program(X86_64, ok, 0x1000)], 0x1000, ret_bytes=4, nargs=1) == ([], None)
