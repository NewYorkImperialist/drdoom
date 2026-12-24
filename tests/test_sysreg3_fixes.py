"""Wrong-PROVEN holes closed on branch sysreg-3 (spike/patches/burn/sysreg3-queue.md): each case here was PROVEN
before its fix (merge4-redteam.md, sysreg2-review.md, loops-redteam.md)."""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN, UNSUPPORTED
from drdoom.symex import Signature as S
from tests.test_holes_f2 import asm as x86_asm
from tests.test_system_writes import a64_asm

G = 0x200000
CALL = "movz x16, #0x20, lsl #16; blr x16"


def check(arch, a: bytes, b: bytes, sig=None, callee_sigs=None, **kw) -> equiv.Result:
    return equiv.check(arch, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), sig or S(4, [4]),
                       callee_sigs=callee_sigs or {}, **kw)


def a64_obj(text: str) -> bytes:
    """Assemble with labels resolved (an ELF object's .text)."""
    mc = shutil.which("llvm-mc") or shutil.which("llvm-mc-18") or "/opt/homebrew/opt/llvm/bin/llvm-mc"
    oc = shutil.which("llvm-objcopy") or shutil.which("llvm-objcopy-18") or "/opt/homebrew/opt/llvm/bin/llvm-objcopy"
    with tempfile.TemporaryDirectory() as d:
        s, o, b = (os.path.join(d, n) for n in ("a.s", "a.o", "a.bin"))
        with open(s, "w") as f:
            f.write(".text\n" + text.replace(";", "\n") + "\n")
        subprocess.run([mc, "-triple=aarch64", "-mattr=+pauth,+bti,+mte", "-filetype=obj", "-o", o, s], check=True)
        subprocess.run([oc, "-O", "binary", "--only-section=.text", o, b], check=True)
        with open(b, "rb") as f:
            return f.read()


# ---- F1 (merge4-redteam): arm64 x18 is not preserved by calls (Linux: a temporary; Apple: the platform
# register the kernel zeroes).

X18_ORIG = (f"stp x29, x30, [sp, #-16]!; mov x29, sp; mov x18, x0; {CALL}; add x0, x18, #1; "
            "ldp x29, x30, [sp], #16; ret")
X18_REC = (f"stp x29, x30, [sp, #-32]!; str x19, [sp, #16]; mov x29, sp; mov x19, x0; {CALL}; add x0, x19, #1; "
           "ldr x19, [sp, #16]; ldp x29, x30, [sp], #32; ret")


@pytest.mark.parametrize("callees", [{G: S(0, [])}, {}], ids=["sig", "nosig"])
def test_x18_is_clobbered_at_calls(callees):
    r = check(AARCH64, a64_asm(X18_ORIG), a64_asm(X18_REC), S(8, [8]), callees)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


def test_x18_is_clobbered_at_self_calls():
    a = ("f: cbz x0, 1f; stp x29, x30, [sp, #-16]!; mov x29, sp; mov x18, x0; sub x0, x0, #1; bl f; mov x0, x18;"
         " ldp x29, x30, [sp], #16; ret; 1: mov x18, #7; mov x0, #0; ret")
    b = ("f: cbz x0, 1f; stp x29, x30, [sp, #-32]!; str x19, [sp, #16]; mov x29, sp; mov x19, x0; sub x0, x0, #1;"
         " bl f; mov x0, x19; ldr x19, [sp, #16]; ldp x29, x30, [sp], #32; ret; 1: mov x0, #0; ret")
    r = check(AARCH64, a64_obj(a), a64_obj(b), S(8, [8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_x18_write_is_refused_on_apple():
    """No call at all: macOS zeroes x18 on preemption, so a value kept there is lost at any moment."""
    a = "mov x18, x0; mov x1, #100; 1: subs x1, x1, #1; b.ne 1b; add x0, x18, #1; ret"
    r = check(AARCH64, a64_obj(a), a64_asm("add x0, x0, #1; ret"), S(8, [8]), apple=True)
    assert r.verdict == UNSUPPORTED and "x18" in r.reason, (r.verdict, r.reason)


def test_x18_as_scratch_without_calls_still_proves_on_linux():
    r = check(AARCH64, a64_asm("add x18, x0, #1; mov x0, x18; ret"), a64_asm("add x0, x0, #1; ret"), S(8, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target,apple", [("aarch64-macho", True), ("aarch64-elf", False)])
def test_verify_passes_the_platform(monkeypatch, target, apple):
    """verify.Pair tells the prover whether the original is a Mach-O (where x18 is reserved)."""
    from drdoom import verify
    from tests.helpers import _pair, original
    img = original("long f(long x) { return x + 1; }\n", target)
    seen = {}
    monkeypatch.setattr(verify.equiv, "check", lambda *a, **kw: seen.update(kw) or equiv.Result(PROVEN))
    _pair(img, "f", "long f(long x) { return x + 1; }", S(8, [8]), {}, ()).prove()
    assert seen.get("apple") is apple


# ---- loops R1 (loops-redteam): a self-call through a function pointer got A4's naive "same target, same
# arguments, same result" rule instead of A15. f(n) = n ? (*fp)(n - 1) : its own stack pointer, fp a read-only
# pointer to f's entry, frames of 8 vs 24 bytes.

def _pointer_recursion(frame: int, slot: int) -> bytes:
    return bytes([0x48, 0x85, 0xFF, 0x75, 0x04, 0x48, 0x89, 0xE0, 0xC3,       # test rdi; jnz; mov rax, rsp; ret
                  0x48, 0x83, 0xEC, frame, 0x48, 0x8D, 0x7F, 0xFF,             # sub rsp, frame; lea rdi, [rdi-1]
                  0xFF, 0x14, 0x25]) + slot.to_bytes(4, "little") + bytes([0x48, 0x83, 0xC4, frame, 0xC3])


@pytest.mark.parametrize("frames", [(8, 24), (8, 8)], ids=["different-frames", "same-code"])
def test_self_call_through_a_pointer_is_not_proven(frames):
    a, b = (_pointer_recursion(f, G) for f in frames)
    r = check(X86_64, a, b, S(8, [8]), rodata=[(G, (0x100000).to_bytes(8, "little"))])
    assert r.verdict == UNSUPPORTED, (r.verdict, r.reason)


def test_call_through_a_pointer_to_another_function_still_proves():
    a, b = (_pointer_recursion(f, G) for f in (8, 24))
    a = a.replace(b"\x48\x89\xE0", b"\x31\xC0\x90")         # mov rax, rsp -> xor eax, eax; nop
    b = b.replace(b"\x48\x89\xE0", b"\x31\xC0\x90")
    r = check(X86_64, a, b, S(8, [8]), rodata=[(G, (0x300000).to_bytes(8, "little"))])
    assert r.verdict == PROVEN, (r.verdict, r.reason)
