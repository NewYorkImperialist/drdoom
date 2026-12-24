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


# ---- B and F3 (sysreg2-review B, merge4-redteam F3): arm64 tail calls compare x30 (the address the callee
# returns to), and a signed x30 may not leave the function by a conditional or indirect jump either.

TAIL = "movz x16, #0x20, lsl #16; br x16"


def a64_at(text: str, base: int, g: int = 0x104000) -> bytes:
    """Assembled and linked at `base`, with the symbol g at `g` (for direct and conditional jumps to it)."""
    from drdoom import build
    mc = shutil.which("llvm-mc") or shutil.which("llvm-mc-18") or build.tool("llvm-mc")
    oc = shutil.which("llvm-objcopy") or shutil.which("llvm-objcopy-18") or build.tool("llvm-objcopy")
    with tempfile.TemporaryDirectory() as d:
        s, o, e, b = (os.path.join(d, n) for n in ("a.s", "a.o", "a.elf", "a.bin"))
        with open(s, "w") as f:
            f.write(".text\n" + text.replace(";", "\n") + "\n")
        subprocess.run([mc, "-triple=aarch64", "-mattr=+pauth", "-filetype=obj", "-o", o, s], check=True)
        subprocess.run([build.tool("ld.lld"), "-o", e, o, f"-Ttext={base:#x}", f"--defsym=g={g:#x}", "-e", "0",
                        "--image-base=0"], check=True, capture_output=True)
        subprocess.run([oc, "-O", "binary", "--only-section=.text", e, b], check=True)
        with open(b, "rb") as f:
            return f.read()


def test_arm64_tail_call_compares_x30():
    r = check(AARCH64, a64_asm(f"mov x30, x1; {TAIL}"), a64_asm(TAIL), S(4, [4, 8]), {G: S(4, [4])})
    assert r.verdict == COUNTEREXAMPLE and "x30" in r.reason, (r.verdict, r.reason)


def test_arm64_tail_call_with_x30_restored_still_proves():
    a = f"stp x29, x30, [sp, #-16]!; mov x29, sp; add w0, w0, #1; ldp x29, x30, [sp], #16; {TAIL}"
    b = f"add w0, w0, #1; {TAIL}"
    r = check(AARCH64, a64_asm(a), a64_asm(b), S(4, [4]), {G: S(4, [4])})
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_signed_x30_at_an_indirect_tail_call_is_refused():
    r = check(AARCH64, a64_asm(f"paciasp; {TAIL}"), a64_asm(TAIL), S(4, [4, 8]), {G: S(4, [4])})
    assert r.verdict == UNSUPPORTED and "is in x30" in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("a,b", [
    ("paciasp; cbz w0, g; autiasp; add w0, w0, #1; ret", "cbz w0, g; add w0, w0, #1; ret"),
    ("paciasp; tbz w0, #0, g; autiasp; add w0, w0, #1; ret", "tbz w0, #0, g; add w0, w0, #1; ret"),
    ("paciasp; cmp w0, #0; b.eq g; autiasp; add w0, w0, #1; ret", "cmp w0, #0; b.eq g; add w0, w0, #1; ret"),
], ids=["cbz", "tbz", "b.eq"])
def test_signed_x30_at_a_conditional_tail_call_is_refused(a, b):
    rb = 0x108000
    r = equiv.check(AARCH64, equiv.Version(a64_at(a, 0x100000), 0x100000, "original"),
                    equiv.Version(a64_at(b, rb), rb, "recompiled"), S(4, [4]), callee_sigs={0x104000: S(4, [4])})
    assert r.verdict == UNSUPPORTED and "is in x30" in r.reason, (r.verdict, r.reason)


def test_conditional_tail_call_after_authentication_still_proves():
    rb = 0x108000
    a = "paciasp; autiasp; cbz w0, g; add w0, w0, #1; ret"
    b = "cbz w0, g; add w0, w0, #1; ret"
    r = equiv.check(AARCH64, equiv.Version(a64_at(a, 0x100000), 0x100000, "original"),
                    equiv.Version(a64_at(b, rb), rb, "recompiled"), S(4, [4]), callee_sigs={0x104000: S(4, [4])})
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# ---- A, C, E (sysreg2-review): the pointer-authentication model's escapes.

VIS = f"sub sp, sp, #16; str x30, [sp]; mov x0, sp; {CALL}"      # a callee that sees the slot


@pytest.mark.parametrize("a,b,sig", [
    (f"paciasp; {VIS}; ldr x30, [sp]; add sp, sp, #16; ret",
     f"{VIS}; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [4])),
    (f"paciasp; {VIS}; ldr x30, [sp]; add sp, sp, #16; autiasp; autiasp; ret",
     f"{VIS}; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [4])),
    (f"paciasp; {VIS}; ldr x30, [sp]; add sp, sp, #16; autiasp; retaa",
     f"{VIS}; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [4])),
    (f"paciasp; {VIS}; ldr x0, [sp]; ldr x30, [sp]; add sp, sp, #16; autiasp; ret",
     f"{VIS}; ldr x0, [sp]; ldr x30, [sp]; add sp, sp, #16; ret", S(8, [8])),
], ids=["no-aut", "double-aut", "aut-then-retaa", "slot-returned"])
def test_signed_slot_stays_signed_after_a_frame_seeing_call(a, b, sig):
    """A: the slot a callee that sees the frame leaves is the signed value again (A7: it leaves the slot)."""
    r = check(AARCH64, a64_asm(a), a64_asm(b), sig, {G: S(4, [8])})
    assert r.verdict == UNSUPPORTED and "pointer authentication" in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("a,b,sig", [
    (f"paciasp; sub sp, sp, #32; str x30, [sp]; mov x0, sp; {CALL}; ldr x8, [sp]; str x8, [sp, #16]; "
     "ldr x30, [sp, #16]; add sp, sp, #32; autiasp; ret",
     f"sub sp, sp, #32; str x30, [sp]; mov x0, sp; {CALL}; ldr x8, [sp]; str x8, [sp, #16]; ldr x30, [sp, #16]; "
     "add sp, sp, #32; ret", S(4, [4])),
    (f"paciasp; {VIS}; ldr x30, [sp]; xpaclri; mov x0, x30; ldr x30, [sp]; add sp, sp, #16; autiasp; ret",
     f"{VIS}; ldr x30, [sp]; mov x0, x30; add sp, sp, #16; ret", S(8, [8])),
    (f"paciasp; {VIS}; ldr x30, [sp]; add sp, sp, #16; autiasp; ret",
     f"{VIS}; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [4])),
], ids=["copied-slot", "stripped", "plain"])
def test_signed_slot_after_a_frame_seeing_call_still_proves(a, b, sig):
    r = check(AARCH64, a64_asm(a), a64_asm(b), sig, {G: S(4, [8])})
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_xpaclri_of_a_value_that_may_not_be_canonical_is_refused():
    """C: on PAC hardware xpaclri clears the bits above the address size of any value, not only a signed one."""
    r = check(AARCH64, a64_asm("mov x9, x30; mov x30, x0; xpaclri; mov x0, x30; mov x30, x9; ret"), a64_asm("ret"),
              S(8, [8]))
    assert r.verdict == UNSUPPORTED and "xpaclri" in r.reason, (r.verdict, r.reason)


def test_signed_search_giving_up_answers_signed():
    """E: a signed slot reached only past _holds_signed's walk limit, loaded into x30 at a tail call."""
    st = "; ".join(f"str x2, [x1, #{8 * i}]" for i in range(6))
    a = (f"{st}; paciasp; sub sp, sp, #64; str x30, [sp, #16]; and x3, x3, #7; ldr x30, [sp, x3, lsl #3]; "
         f"add sp, sp, #64; {TAIL}")
    b = f"{st}; sub sp, sp, #64; str x30, [sp, #16]; add sp, sp, #64; {TAIL}"
    r = check(AARCH64, a64_asm(a), a64_asm(b), S(8, [8, 8, 8, 8]), {G: S(4, [])})
    assert r.verdict == UNSUPPORTED and "pointer authentication" in r.reason, (r.verdict, r.reason)


# ---- loops F1 / F1b (loops-redteam): BOUNDED must cover every input on which the original stays within the
# bound; the recovered C picks its own trip counts.

LOOP_H = "#include <stdint.h>\n#include <stddef.h>\n"
SUM = "int f(const int *p, unsigned n, unsigned m) { int s = 0; for (unsigned i = 0; i < n; i++) s += p[i]; return s; }"


@pytest.mark.slow
def test_bounded_does_not_hide_a_loop_only_the_recovered_c_has():
    """F1: the recovered C's extra loop over m (which the original ignores) hides a difference at m = 20."""
    from tests.helpers import original, prove
    t = 0
    for _ in range(20):
        t = (t * 3 + 1) & 0xFFFFFFFF
    rec = ("int f(const int *p, unsigned n, unsigned m) { int s = 0; for (unsigned i = 0; i < n; i++) s += p[i];\n"
           f"  uint32_t t = 0; for (unsigned j = 0; j < m; j++) t = t * 3 + 1; if (t == {t}u) s += 1; return s; }}")
    img = original(LOOP_H + SUM, "aarch64-macho")
    r = prove(img, "f", LOOP_H + rec, S(4, [8, 4, 4]))
    assert r.verdict not in ("PROVEN", "BOUNDED"), (r.verdict, r.bound, r.reason)


@pytest.mark.slow
def test_bounded_shrinks_when_the_recovered_c_loops_more_per_trip():
    """F1b: four recovered-C trips per original trip, and a difference at n = 3: a bound of 3 or more for the
    original would be a claim the proof doesn't back."""
    from tests.helpers import original, prove
    orig = "int f(const int *p, unsigned n) { int s = 0; for (unsigned i = 0; i < n; i++) s += p[i]; return s; }"
    rec = ("int f(const int *p, unsigned n) { int s = 0; const unsigned char *b = (const unsigned char *)p;\n"
           "  unsigned j = 0; while (j < 4 * n) { s += (int)((unsigned)b[j] << (8 * (j & 3))); j++;\n"
           "    if (b[j - 1] == 0xA5 && j == 1000000) break; }\n  if (n == 3) s ^= 1; return s; }")
    img = original(LOOP_H + orig, "aarch64-macho")
    r = prove(img, "f", LOOP_H + rec, S(4, [8, 4]))
    assert r.verdict != "PROVEN" and not (r.verdict == "BOUNDED" and r.bound >= 3), (r.verdict, r.bound, r.reason)


# ------------------------------------------------- decode-check-review2 G3: cmpxchg writes its destination back

CMPXCHG = "mov rcx, rdi; mov eax, esi; cmpxchg ecx, edx; mov rax, rcx; ret"


def test_failing_cmpxchg_r32_clears_the_upper_half():
    """The CPU writes the destination back when the comparison fails, so a 32-bit one is zero-extended (Rosetta:
    rcx 0x100000005 -> 0x5); SLEIGH left RCX's upper half."""
    cpu = "mov eax, edi; cmp edi, esi; cmove eax, edx; ret"
    sig = S(8, [8, 4, 4])
    assert check(X86_64, x86_asm(CMPXCHG), x86_asm(cpu), sig).verdict == PROVEN
    kept = "mov rax, rdi; cmp edi, esi; jne 1f; mov eax, edx; 1: ret"         # the upper half kept
    assert check(X86_64, x86_asm(CMPXCHG), x86_asm(kept), sig).verdict == COUNTEREXAMPLE


@pytest.mark.parametrize("code", ["cmpxchg dword ptr [rdi], edx", "lock cmpxchg qword ptr [rdi + 8], rdx",
                                  "lock cmpxchg8b qword ptr [rdi]", "cmpxchg16b xmmword ptr [rdi]",
                                  "cmpxchg byte ptr [rdi], dl"])
def test_failing_cmpxchg_to_memory_writes_it_back(code):
    """A failing cmpxchg to memory still writes it (its old value): a fault where the memory is read-only."""
    from pypcode import OpCode as OP
    from drdoom.symex import Program
    ops = Program(X86_64, x86_asm(code), 0x1000).insn(0x1000).ops
    branch = next(i for i, o in enumerate(ops) if o.opcode == OP.CBRANCH)
    assert any(o.opcode == OP.STORE for o in ops[:branch]), ops
