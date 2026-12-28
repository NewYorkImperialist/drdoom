"""Wrong-PROVEN holes closed in the sysreg-3 round of fixes: each case here was PROVEN
before its fix (red team merge-4, the sysreg-2 review, the loops red team)."""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile

import pytest

from drdoom import borrow_ni, equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN, UNSUPPORTED
from drdoom.symex import Signature as S
from tests.helpers import tail_target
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


X18_READ = "mov x9, x18; mov x1, #3; 1: subs x1, x1, #1; b.ne 1b; sub x0, x9, x18; ret"


def test_x18_read_is_refused_on_apple():
    """review-sysreg3-rest S2: reads too. The kernel may zero x18 between the two reads, so the original can return
    a non-zero value; one input for x18 would make it 0."""
    r = check(AARCH64, a64_obj(X18_READ), a64_asm("mov x0, #0; ret"), S(8, [8]), apple=True)
    assert r.verdict == UNSUPPORTED and "x18" in r.reason and "a system register" in r.reason, (r.verdict, r.reason)


def test_x18_read_without_a_write_still_proves_on_linux():
    r = check(AARCH64, a64_obj(X18_READ), a64_asm("mov x0, #0; ret"), S(8, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("limits", ["REFUTER", "FULL"])
def test_tail_target_reading_x18_on_apple_is_refused(limits):
    """In the tail-target check an x18 read on Apple is a read of what the jumper (or the kernel) left: refused,
    not undecided (which a function entry would pass under A17)."""
    from drdoom import borrow_ni
    out = borrow_ni.check(AARCH64, a64_asm("mov x0, x18; ret"), 0x1000, S(8, [8]), {}, nargs=None, apple=True,
                          limits=getattr(borrow_ni, limits))
    assert out.verdict == borrow_ni.DEPENDS and "x18" in out.why, out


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


# ---- review-sysreg3-rest S1: the same self-call through a const table of function pointers at a computed index
# (`tbl[(n - 1) & 1](n - 1)`, the way an interpreter dispatches). The target is no constant, but read only from
# read-only data, so the solver is asked whether it can be either version's entry.

_BASE_CASE = bytes([0x48, 0x85, 0xFF, 0x75, 0x04, 0x48, 0x89, 0xE0, 0xC3])  # test rdi; jnz; mov rax, rsp; ret
_ENTRY, _OTHER = (0x100000).to_bytes(8, "little"), (0x300000).to_bytes(8, "little")


def _table_recursion(frame: int, before: str = "", base_case: bytes = _BASE_CASE) -> bytes:
    return base_case + x86_asm(f"sub rsp, {frame}; {before}lea rdi, [rdi - 1]; mov eax, edi; and eax, 1; "
                               f"call qword ptr [8*rax + {G}]; add rsp, {frame}; ret")


@pytest.mark.parametrize("table", [_ENTRY + _OTHER, _OTHER + _ENTRY, _ENTRY + _ENTRY],
                         ids=["entry-first", "entry-second", "entry-both"])
@pytest.mark.parametrize("frames", [(8, 24), (8, 8)], ids=["different-frames", "same-code"])
def test_self_call_through_a_read_only_table_is_not_proven(frames, table):
    a, b = (_table_recursion(f) for f in frames)
    r = check(X86_64, a, b, S(8, [8]), rodata=[(G, table)])
    assert r.verdict == UNSUPPORTED and "may reach this function's own entry" in r.reason, (r.verdict, r.reason)


def test_self_call_through_a_read_only_table_after_a_call_is_not_proven():
    """After a call the model reads memory outside the stack from the callee's memory effect, not from the
    read-only data; the table is still the table."""
    before = "push rdi; mov r11, 0x300000; call r11; pop rdi; "
    a, b = (_table_recursion(f, before) for f in (8, 24))
    r = check(X86_64, a, b, S(8, [8]), rodata=[(G, _ENTRY + _OTHER)])
    assert r.verdict == UNSUPPORTED and "may reach this function's own entry" in r.reason, (r.verdict, r.reason)


def test_call_through_a_read_only_table_of_other_functions_still_proves():
    no_sp = bytes([0x48, 0x85, 0xFF, 0x75, 0x04, 0x31, 0xC0, 0x90, 0xC3])     # mov rax, rsp -> xor eax, eax; nop
    a, b = (_table_recursion(f, base_case=no_sp) for f in (8, 24))
    r = check(X86_64, a, b, S(8, [8]), rodata=[(G, _OTHER + (0x300040).to_bytes(8, "little"))])
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_call_through_a_pointer_passed_in_still_proves_where_read_only_data_holds_the_entry():
    """`o->cb()` with o an argument: A15 assumes such a pointer reaches neither entry, even where the binary's
    read-only data holds the entry's address somewhere (a const table of callbacks, say)."""
    a, b = (x86_asm(f"sub rsp, {f}; call qword ptr [rdi + 8]; add rsp, {f}; ret") for f in (8, 24))
    r = check(X86_64, a, b, S(8, [8]), rodata=[(G, _ENTRY + _ENTRY)])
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


# ---- tail-jump targets (merge4-redteam F5, F2, F6, F7): what a target may not use of its jumper's leftovers.
# borrow_ni.check runs the target twice from states that agree on everything a tail call compares (FULL: a target
# with no symbol, which must be proven; REFUTER: a function entry, which only a shown dependence refuses).

def a64_sve(text: str) -> bytes:
    import re
    from drdoom import build
    mc = shutil.which("llvm-mc") or shutil.which("llvm-mc-18") or build.tool("llvm-mc")
    out = subprocess.run([mc, "-triple=aarch64", "-mattr=+sve", "-show-encoding"], input=text.replace(";", "\n") + "\n",
                         capture_output=True, text=True, check=True).stdout
    return b"".join(bytes(int(x, 16) for x in m.group(1).split(","))
                    for m in re.finditer(r"encoding: \[([^\]]*)\]", out))


def _asm(arch, code: str) -> bytes:
    return x86_asm(code) if arch is X86_64 else a64_asm(code)


def depends(out) -> bool:
    return out.verdict == borrow_ni.DEPENDS


def independent(out) -> bool:
    return out.verdict == borrow_ni.INDEPENDENT


@pytest.mark.parametrize("arch,code", [
    (X86_64, "mov rax, r10; ret"),                  # F5: R10, the static chain, is compared nowhere
    (AARCH64, "mov x0, x18; ret"),                  # F5: x18 likewise
    (X86_64, "kmovw eax, k1; ret"),                 # F2: AVX-512 mask registers are call-clobbered
    (AARCH64, "cntp x0, p0, p0.b; ret"),            # F2: SVE predicates likewise
], ids=["r10", "x18", "k1", "p0"])
def test_tail_target_reading_other_leftovers_is_refused(arch, code):
    """K1 is a leftover the executor doesn't model: reading it before writing it is a dependence. The SVE
    instruction is one the executor doesn't model, passed P0 before anything wrote it: a dependence too, so even
    a function entry is refused, not left to A17."""
    out = tail_target(arch, x86_asm(code) if arch is X86_64 else a64_sve(code))
    assert depends(out) and ("return value" in out.why or "reads K1" in out.why or "reads p0" in out.why), (code, out)
    assert depends(tail_target(arch, x86_asm(code) if arch is X86_64 else a64_sve(code), refute=True))


def test_tail_target_returning_a_leftover_in_the_second_result_register_is_refused():
    """F6: a 16-byte result comes back in RAX and RDX (x0 and x1); the second half was not looked at."""
    out = tail_target(X86_64, x86_asm("xor eax, eax; mov rdx, r11; ret"), ret_bytes=16)
    assert depends(out) and "second register" in out.why and "R11" in out.why, out
    assert depends(tail_target(AARCH64, a64_asm("mov x0, xzr; mov x1, x9; ret"), ret_bytes=16))
    assert independent(tail_target(X86_64, x86_asm("xor eax, eax; mov rdx, rdi; ret"), ret_bytes=16))


def test_tail_target_returning_a_leftover_float_is_refused():
    """F6: a floating-point result in XMM0 / d0, copied from a leftover vector register."""
    assert depends(tail_target(X86_64, x86_asm("movapd xmm0, xmm9; ret"), ret_bytes=0, float_ret=((0, 8),)))
    assert depends(tail_target(AARCH64, a64_asm("fmov d0, d17; ret"), ret_bytes=0, float_ret=((0, 8),)))
    assert independent(tail_target(X86_64, x86_asm("movapd xmm0, xmm1; ret"), ret_bytes=0, float_ret=((0, 8),)))


@pytest.mark.parametrize("code", [
    "push r11; mov rdi, rsp; mov rax, 0x200000; call rax; pop rcx; ret",          # a pointer to the frame
    "sub rsp, 8; push r11; mov rax, 0x200000; call rax; add rsp, 16; ret",         # an outgoing stack argument
    "xor edx, edx; mov eax, 1; div r11; mov eax, 5; ret",                         # a divisor (faults on 0)
], ids=["frame-pointer", "stack-arg", "divisor"])
def test_tail_target_passing_a_leftover_through_memory_is_refused(code):
    """F7: a leftover spilled into the target's frame reaches a callee, or decides whether it faults. As a
    stack argument the slot is a twin (the target leaves R9 unset, so its callee is taken to have no stack
    arguments); the refuter, which leaves twins out, still counts a stack slot holding a leftover (compiled C
    stores there only values it has)."""
    assert depends(tail_target(X86_64, x86_asm(code))), code
    assert depends(tail_target(X86_64, x86_asm(code), refute=True)), code      # a named target too


@pytest.mark.parametrize("code", [
    "push rax; mov rdi, rsp; mov rax, 0x200000; call rax; mov rax, [rsp]; pop rcx; ret",   # long x; g(&x)
    "push rbx; sub rsp, 16; mov rdi, rsp; mov rax, 0x200000; call rax; mov rax, [rsp + 8]; add rsp, 16; "
    "pop rbx; ret",                                                                 # a slot the callee may write
], ids=["out-param", "callee-wrote"])
def test_tail_target_frame_idioms_pass_only_as_function_entries(code):
    """clang's out-parameter idioms hand a callee frame bytes the target never wrote (stale, or the jumper's RAX
    pushed for alignment). A function entry passes the refuter (the bytes are left out, so A17 is used); code
    with no symbol is refused, as the check can't tell them from a leftover handed on."""
    out = tail_target(X86_64, x86_asm(code), refute=True)
    assert independent(out) and not out.exact, out
    assert depends(tail_target(X86_64, x86_asm(code))), code


def test_tail_target_frame_idiom_without_a_frame_address():
    """`push rax` as clang's stack alignment before a call that sees no frame: the slot is where a stack argument
    would be, left out of the comparison only on the "stack" relaxation (the original leaves R9 unset). A
    function entry passes the refuter, which counts such a slot only when it holds something other than stale
    bytes or the jumper's RAX untouched; code with no symbol must be proven with it compared, and is refused."""
    code = x86_asm("push rax; mov rax, 0x200000; call rax; pop rcx; ret")
    out = tail_target(X86_64, code, refute=True)
    assert independent(out) and not out.exact, out
    out = tail_target(X86_64, code)
    assert depends(out), out        # on the slot, or on an argument register past its one parameter (a twin)


def test_tail_target_csel_writes_its_destination():
    """csel/csinc lift with a branch inside the instruction; the register write after the join is definite."""
    assert independent(tail_target(AARCH64, a64_asm("cmp x0, #0; csel x9, x0, x1, eq; mov x0, x9; ret"), nargs=2))
    assert independent(tail_target(AARCH64, a64_asm("cmp x0, #0; csinc x9, x1, x0, eq; mov x0, x9; ret"), nargs=2))


def test_tail_target_csel_of_a_leftover_is_refused():
    """The arm that copies a leftover may be the one taken."""
    assert depends(tail_target(AARCH64, a64_asm("cmp x0, #0; csel x0, x9, x1, eq; ret"), nargs=2))
    assert depends(tail_target(AARCH64, a64_asm("cmp x0, #0; csel x0, x1, x9, eq; ret"), nargs=2))


A64_FRAME = "sub sp, sp, #32; stp x29, x30, [sp, #16]; add x29, sp, #16"
A64_LEAVE = "ldp x29, x30, [sp, #16]; add sp, sp, #32; ret"


@pytest.mark.parametrize("arch,code", [
    # sysreg3-review S1: a callee given no frame address leaves the unwritten slot the jumper's dead stack
    (X86_64, "sub rsp, 24; mov rax, 0x200000; call rax; mov rax, [rsp + 8]; add rsp, 24; ret"),
    # ... nor one given 0 computed from the stack pointer (not a frame address)
    (X86_64, "sub rsp, 24; mov rdi, rsp; sub rdi, rsp; mov rax, 0x200000; call rax; mov rax, [rsp + 8]; "
             "add rsp, 24; ret"),
    (AARCH64, f"{A64_FRAME}; mov x9, sp; sub x0, x9, x9; {CALL}; ldr x0, [sp, #8]; {A64_LEAVE}"),
    (AARCH64, f"{A64_FRAME}; mov x0, #0; {CALL}; ldr x0, [sp, #8]; {A64_LEAVE}"),
    # ... nor a slot below the frame address it was given (an object starts at the address handed over)
    (X86_64, "sub rsp, 24; lea rdi, [rsp + 16]; mov rax, 0x200000; call rax; mov rax, [rsp]; add rsp, 24; ret"),
], ids=["x86-no-address", "x86-zero", "a64-zero", "a64-no-address", "x86-below-the-object"])
def test_tail_target_reading_its_dead_stack_after_a_call_is_refused(arch, code):
    out = tail_target(arch, _asm(arch, code))
    assert depends(out) and "dead stack" in out.why, (code, out)


def test_tail_target_struct_return_through_x8():
    """arm64's indirect result register x8 hands the callee a frame address too (A7): the frame it sees has
    bytes the target never wrote, so only a function entry passes; a leftover stored there is refused."""
    code = f"sub sp, sp, #32; stp x29, x30, [sp, #16]; mov x8, sp; {CALL}; ldr x0, [sp]; {A64_LEAVE}"
    assert independent(tail_target(AARCH64, a64_asm(code), nargs=None, refute=True))
    assert depends(tail_target(AARCH64, a64_asm(code), nargs=0))
    leak = f"sub sp, sp, #32; stp x29, x30, [sp, #16]; str x9, [sp, #8]; mov x8, sp; {CALL}; mov x0, #0; {A64_LEAVE}"
    out = tail_target(AARCH64, a64_asm(leak), nargs=None, refute=True)
    assert depends(out) and "x9" in out.why, out


def test_tail_target_conditional_stack_address_is_followed():
    """sysreg3-review S5: csel of a stack address and a pointer argument may be either; a load through it reads
    the dead stack on one of them."""
    for arms in ("x9, x0", "x0, x9"):
        code = f"sub sp, sp, #16; mov x9, sp; cmp x1, #0; csel x1, {arms}, ne; ldr x0, [x1, #8]; add sp, sp, #16; ret"
        assert depends(tail_target(AARCH64, a64_asm(code), nargs=2)), arms
        assert depends(tail_target(AARCH64, a64_asm(code), nargs=2, refute=True)), arms
    # Written first, the slot read through it is no dead stack either way.
    ok = ("sub sp, sp, #16; str xzr, [sp, #8]; mov x9, sp; cmp x1, #0; csel x1, x9, x0, ne; ldr x0, [x1, #8]; "
          "add sp, sp, #16; ret")
    assert independent(tail_target(AARCH64, a64_asm(ok), nargs=2))


@pytest.mark.parametrize("arch,code,kw", [
    (X86_64, "test edi, edi; cmovz rax, rdi; ret", {}),                         # RAX kept when edi != 0
    (X86_64, "xor eax, eax; mov rcx, rdi; cmpxchg rcx, r11; mov rax, rcx; ret", {}),  # RCX = R11 when equal
    (AARCH64, "cmp x0, #0; fcsel d0, d17, d1, ne; ret", {"ret_bytes": 0, "float_ret": ((0, 8),)}),
], ids=["cmov", "cmpxchg", "fcsel"])
def test_tail_target_instruction_that_exits_early_keeps_the_leftover(arch, code, kw):
    """sysreg3-review S3: these lift with a branch to the next instruction partway through; the ops after it
    may not run."""
    assert depends(tail_target(arch, _asm(arch, code), **kw)), code


def test_tail_target_push_rax_as_a_stack_argument_is_refused():
    """sysreg3-review M1: the jumper's RAX pushed last before a call that takes stack arguments is passed."""
    code = bytes([0x50, 0xE8]) + (0x2000 - 0x1006).to_bytes(4, "little") + bytes([0x48, 0x83, 0xC4, 0x08, 0xC3])
    seven = S(8, [8] * 7, trusted=True)
    assert depends(tail_target(X86_64, code, callee_sigs={0x2000: seven}, refute=True))
    assert independent(tail_target(X86_64, code, callee_sigs={0x2000: S(8, [8], trusted=True)}))


def test_tail_target_arm64_frame_after_a_frame_seeing_call():
    """zlib's compress2 on arm64: a z_stream in the frame, given to callees that fill it in, read back after;
    `add sp, sp, #n` lifts through a temporary holding n. Only a function entry passes (the frame the callee sees
    has bytes the target never wrote)."""
    code = ("sub sp, sp, #0xb0; stp x29, x30, [sp, #0xa0]; add x29, sp, #0xa0; mov x0, sp; bl #0x1000; "
            "ldr x8, [sp, #0x28]; mov x0, x8; ldp x29, x30, [sp, #0xa0]; add sp, sp, #0xb0; ret")
    out = tail_target(AARCH64, a64_asm(code), refute=True)
    assert independent(out) and not out.exact, out
    assert depends(tail_target(AARCH64, a64_asm(code)))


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


# ----------------------- sysreg3-tests note 2: a tail callee that leaves RAX alone (a double or void function)

def test_tail_target_returning_the_jumpers_rax_is_kept_not_refused():
    """x86-64: a result that is the jumper's RAX differs only through RAX; with RAX compared at the tail call
    (share_rax, verify.Pair._borrow_check) the target is a function of what is compared."""
    t = x86_asm("cvtsi2sd xmm0, rdi; ret")
    out = tail_target(X86_64, t)
    assert depends(out) and out.stats["differs"] == "return value" and "RAX" in out.why, out
    assert independent(tail_target(X86_64, t, share_rax=True))
    assert depends(tail_target(X86_64, x86_asm("mov rax, r11; ret"), share_rax=True))   # R11 is still a use


def _tail_rax(code_a: str, code_b: str, sig=S(8, [8])):
    """f tail-calls t at 0x200000 (t leaves RAX alone); the RAX each version leaves there differs or not."""
    kept = independent(tail_target(X86_64, x86_asm("cvtsi2sd xmm0, rdi; ret"), share_rax=True, base=G))
    return check(X86_64, x86_asm(code_a), x86_asm(code_b), sig, {G: sig}, tail_rax=lambda a: a == G and kept)


def test_rax_at_a_tail_call_to_such_a_target_is_compared():
    jmp = "inc rdi; mov r11, 0x200000; jmp r11"
    assert _tail_rax(f"lea rax, [rdi + 5]; {jmp}", f"lea rax, [rdi + 5]; {jmp}").verdict == PROVEN
    r = _tail_rax(f"lea rax, [rdi + 5]; {jmp}", f"lea rax, [rdi + 6]; {jmp}")
    assert r.verdict == COUNTEREXAMPLE and "return value" in r.reason, (r.verdict, r.reason)


# ----------------------- sysreg3-rereview N1-N5: more ways a tail target's check lost a leftover or a frame address

@pytest.mark.parametrize("arch,code,kw", [
    (X86_64, "test edi, edi; cmovz rax, rbx; ret", {}),
    (X86_64, "test edi, edi; cmovz r11, rbx; mov rax, r11; ret", {}),
    (X86_64, "xor eax, eax; cmpxchg r11d, ebx; mov rax, r11; ret", {}),        # rereview m2
    (AARCH64, "cmp x0, #0; csel x0, x9, x19, ne; ret", {}),
    (AARCH64, "cmp x0, #0; fcsel d0, d17, d8, ne; ret", {"ret_bytes": 0, "float_ret": ((0, 8),)}),
    (AARCH64, "cmp x0, #0; fcsel s0, s17, s8, ne; ret", {"ret_bytes": 0, "float_ret": ((0, 4),)}),
], ids=["cmov-rax", "cmov-r11", "cmpxchg", "csel", "fcsel-d", "fcsel-s"])
def test_maybe_write_of_a_callee_saved_value_keeps_the_leftover(arch, code, kw):
    """N1: the arm that skips the write of a callee-saved register's entry value still holds the leftover."""
    assert depends(tail_target(arch, _asm(arch, code), **kw)), code
    assert depends(tail_target(arch, _asm(arch, code), refute=True, **kw)), code


@pytest.mark.parametrize("code,kw", [
    ("lea rax, [rax + r11]; ret", {}),
    ("add rax, r11; ret", {}),
    ("imul rax, r11; ret", {}),
], ids=["lea", "add", "imul"])
def test_result_computed_from_the_jumpers_rax_and_another_leftover_is_refused(code, kw):
    """N2: with RAX compared at the tail call, a result computed from it and another leftover still depends on
    that leftover."""
    out = tail_target(X86_64, x86_asm(code), share_rax=True, **kw)
    assert depends(out) and "R11" in out.why, (code, out)


def test_result_computed_from_part_of_the_jumpers_rax_is_kept():
    """N2: `shr rax, 32` for an int result depends on RAX alone, and RAX is compared whole at the tail call."""
    assert depends(tail_target(X86_64, x86_asm("shr rax, 32; ret"), ret_bytes=4))
    assert independent(tail_target(X86_64, x86_asm("shr rax, 32; ret"), ret_bytes=4, share_rax=True))


def test_rax_at_a_tail_call_is_compared_whole():
    """N2: the target may return any part of the RAX it was left (`shr rax, 32` for an int result)."""
    jmp = "mov r11, 0x200000; jmp r11"
    r = _tail_rax(f"mov rax, rdi; {jmp}", f"mov eax, edi; {jmp}", S(4, [8]))
    assert r.verdict == COUNTEREXAMPLE and "return value" in r.reason, (r.verdict, r.reason)


A64_TWO = "sub sp, sp, #16; mov x9, sp; add x10, sp, #32; cmp x1, #0; csel x1, {}, ne; ldr x0, [x1, #8]; " \
          "add sp, sp, #16; ret"


@pytest.mark.parametrize("arch,code", [
    (AARCH64, A64_TWO.format("x9, x10")),
    (AARCH64, A64_TWO.format("x10, x9")),
    (X86_64, "sub rsp, 24; lea rax, [rsp + 16]; lea rcx, [rsp + 48]; test esi, esi; cmovz rax, rcx; mov rax, [rax]; "
             "add rsp, 24; ret"),
], ids=["a64", "a64-swapped", "x86"])
def test_conditional_choice_of_two_frame_addresses_is_checked(arch, code):
    """N3: either of two frame addresses: one is an unwritten slot, the jumper's dead stack."""
    for refute in (False, True):
        out = tail_target(arch, _asm(arch, code), nargs=2, refute=refute)
        assert depends(out) and "dead stack" in out.why, out


def test_conditional_choice_of_two_written_frame_slots_passes():
    ok = ("sub sp, sp, #16; str xzr, [sp, #8]; mov x9, sp; add x10, sp, #32; cmp x1, #0; csel x1, x9, x10, ne; "
          "ldr x0, [x1, #8]; add sp, sp, #16; ret")
    assert independent(tail_target(AARCH64, a64_asm(ok), nargs=2))


def test_maybe_frame_address_the_check_loses_is_a_use():
    """N3: a stack address or one aligned down from it: a load through it may read the dead stack."""
    code = ("sub rsp, 24; mov rcx, rsp; and rcx, -16; lea rax, [rsp + 16]; test esi, esi; cmovz rax, rcx; "
            "mov rax, [rax]; add rsp, 24; ret")
    for refute in (False, True):
        out = tail_target(X86_64, x86_asm(code), nargs=2, refute=refute)
        assert depends(out) and "dead stack" in out.why, out


@pytest.mark.parametrize("arch,code", [
    (X86_64, "sub rsp, 24; lea rax, [rsp + 16]; mov [rsp], rax; mov rcx, [rsp]; mov rax, [rcx]; add rsp, 24; ret"),
    (AARCH64, "sub sp, sp, #32; add x9, sp, #24; str x9, [sp]; ldr x10, [sp]; ldr x0, [x10]; add sp, sp, #32; ret"),
    (X86_64, "push rax; lea rax, [rsp - 16]; push rax; pop rcx; mov rax, [rcx]; pop rcx; ret"),
], ids=["x86", "a64", "x86-push"])
def test_frame_address_spilled_and_reloaded_is_still_one(arch, code):
    """N4: clang -O0 keeps `long *p = &local` in a stack slot; the reload is the same frame address."""
    for refute in (False, True):
        out = tail_target(arch, _asm(arch, code), refute=refute)
        assert depends(out) and "dead stack" in out.why, out


def test_frame_address_written_in_part_is_a_use():
    """N4: `mov ax, ax` leaves RAX the frame address it was (and `mov al, n` one near it)."""
    for code in ("lea rax, [rsp - 8]; mov ax, ax; mov rax, [rax]; ret",
                 "sub rsp, 24; lea rax, [rsp + 16]; mov al, 0x10; mov rax, [rax]; add rsp, 24; ret"):
        out = tail_target(X86_64, x86_asm(code))
        assert depends(out) and "dead stack" in out.why, (code, out)


def test_frame_address_spilled_and_reloaded_after_a_write_passes():
    ok = "sub rsp, 24; mov qword ptr [rsp + 16], 0; lea rax, [rsp + 16]; mov [rsp], rax; mov rcx, [rsp]; " \
         "mov rax, [rcx]; add rsp, 24; ret"
    out = tail_target(X86_64, x86_asm(ok))
    assert independent(out) and out.exact, out


def _xcall(pre: str, post: str, callee: S | None = None, refute: bool = False):
    """`pre; call 0x3000; post` at 0x1000 as a tail target (callee: the signature at 0x3000)."""
    a = x86_asm(pre)
    at = 0x1000 + len(a)
    code = a + bytes([0xE8]) + (0x3000 - (at + 5)).to_bytes(4, "little", signed=True) + x86_asm(post)
    return tail_target(X86_64, code, callee_sigs={0x3000: callee} if callee else {}, refute=refute)


@pytest.mark.parametrize("store", ["mov [rip + 0x2000], rax", "mov qword ptr [0x404000], rax",
                                   "mov rcx, 0x404000; mov [rcx], rax"], ids=["rip", "absolute", "pointer"])
def test_frame_address_stored_at_a_constant_address_shows_the_frame(store):
    """N5: a frame address stored outside the frame before a call: the executor refuses it (review R3), so a target
    with no symbol is not proven; one that stores nothing is."""
    callee = S(8, [8], trusted=True)
    out = _xcall(f"sub rsp, 24; mov [rsp + 8], r11; lea rax, [rsp + 8]; {store}", "add rsp, 24; ret", callee)
    assert out.verdict == borrow_ni.UNDECIDED and "stack frame" in out.why, out
    assert independent(_xcall("sub rsp, 24; mov [rsp + 8], r11; lea rax, [rsp + 8]", "add rsp, 24; ret", callee))


# ----------------------- sysreg3-rereview3 H1-H5: refuse what the tail target check can't follow or tell apart

def _e2e(fmt: str, tbody: str, fbody: str, rec: str, sig):
    """f (fbody, then a jump to t) against the recovered C `rec`; t is the named tail target tbody."""
    from tests.helpers import original, prove
    if fmt.startswith("aarch64"):
        u = "_" if fmt == "aarch64-macho" else ""
        ty = (lambda n: "") if u else (lambda n: f".type {n}, %function\\n")
        sz = (lambda n: "") if u else (lambda n: f".size {n}, .-{n}\\n")
        src = (f'__asm__(".globl {u}t\\n{ty("t")}.p2align 2\\n{u}t:\\n{tbody}{sz("t")}");\n'
               f'__asm__(".globl {u}f\\n{ty("f")}.p2align 2\\n{u}f:\\n{fbody} b {u}t\\n{sz("f")}");\n')
    else:
        src = (f'__asm__(".globl t\\n.type t, @function\\nt:\\n{tbody}.size t, .-t\\n");\n'
               f'__asm__(".globl f\\n.type f, @function\\nf:\\n{fbody} jmp t\\n.size f, .-f\\n");\n')
    orig = original(src, fmt)
    return prove(orig, "f", rec, sig, {orig.symbols["t"]: sig}, ["t"])


REC2 = "long t(long, long);\nlong f(long a, long b) { return t(a, b); }\n"
H1_TABLE = (" and $1, %edi\\n lea .Ltab(%rip), %rax\\n movslq (%rax,%rdi,4), %rcx\\n add %rax, %rcx\\n jmp *%rcx\\n"
            ".Lc0:\\n mov %r11, %rax\\n ret\\n.Lc1:\\n mov %r11, %rax\\n ret\\n"
            ".section .rodata\\n.p2align 2\\n.Ltab:\\n .long .Lc0-.Ltab\\n .long .Lc1-.Ltab\\n.text\\n")


@pytest.mark.parametrize("fmt,tbody,fbody", [
    ("x86_64-elf", " sub $40, %rsp\\n and $3, %edi\\n mov %rsi, (%rsp,%rdi,8)\\n mov %r11, %rax\\n add $40, %rsp\\n"
                   " ret\\n", " lea 1(%rsi), %r11\\n"),
    ("aarch64-macho", " sub sp, sp, #32\\n and x0, x0, #3\\n str x1, [sp, x0, lsl #3]\\n mov x0, x9\\n"
                      " add sp, sp, #32\\n ret\\n", " add x9, x1, #1\\n"),
    ("x86_64-elf", H1_TABLE, " lea 1(%rsi), %r11\\n"),
], ids=["x86-indexed-store", "a64-indexed-store", "jump-table"])
def test_named_tail_target_returning_a_leftover_is_refused(fmt, tbody, fbody):
    """H1: past an indexed frame store or a jump table, a named target went unchecked (and returned a leftover).
    The refuter runs the real code: it shows the dependence."""
    r = _e2e(fmt, tbody, fbody, REC2, S(8, [8, 8]))
    assert r.verdict == UNSUPPORTED and "not a C function" in r.reason, (r.verdict, r.reason)


def test_named_tail_target_too_long_for_the_refuter_rests_on_a17():
    """H1's 4100-instruction body: more steps than the refuter takes (as the prover itself takes for a function),
    so the named target is trusted under A17 though it returns R11. The proof says so: A17 is stated, the label
    names t, and the certificate lists it."""
    tbody = " xor %eax, %eax\\n" + " add %rdi, %rax\\n" * 4100 + " add %r11, %rax\\n ret\\n"
    r = _e2e("x86_64-elf", tbody, " lea 1(%rsi), %r11\\n", REC2, S(8, [8, 8]))
    # The step limit, or on a loaded machine the 120 s backstop first: either way not conclusive.
    assert r.verdict == PROVEN and len(r.tail_assumed) == 1 and "not conclusive" in r.tail_assumed[0], (
        r.verdict, r.tail_assumed)
    assert any("(t)" in t and "A17" in t for t in r.relaxed), r.relaxed
    assert any(a.startswith("A17.") for a in r.assumptions)


@pytest.mark.parametrize("arch,code", [
    (X86_64, "sub rsp, 24; lea rax, [rsp + 16]; mov [rsp], rax; mov [rsp], al; mov rcx, [rsp]; mov rax, [rcx]; "
             "add rsp, 24; ret"),
    (X86_64, "sub rsp, 24; lea rax, [rsp + 16]; mov [rsp], eax; shr rax, 32; mov [rsp + 4], eax; mov rcx, [rsp]; "
             "mov rax, [rcx]; add rsp, 24; ret"),
    (X86_64, "sub rsp, 40; lea rax, [rsp + 32]; mov [rsp], rax; mov ecx, [rsp]; mov [rsp + 16], ecx; "
             "mov ecx, [rsp + 4]; mov [rsp + 20], ecx; mov rcx, [rsp + 16]; mov rax, [rcx]; add rsp, 40; ret"),
    (X86_64, "sub rsp, 40; lea rax, [rsp + 32]; mov [rsp], rax; mov qword ptr [rsp + 8], 0; movups xmm0, [rsp]; "
             "movups [rsp + 16], xmm0; mov rcx, [rsp + 16]; mov rax, [rcx]; add rsp, 40; ret"),
    (AARCH64, "sub sp, sp, #48; add x9, sp, #40; stp x9, xzr, [sp]; ldr q0, [sp]; str q0, [sp, #16]; "
              "ldr x10, [sp, #16]; ldr x0, [x10]; add sp, sp, #48; ret"),
    (AARCH64, "sub sp, sp, #80; add x9, sp, #72; stp x9, xzr, [sp]; stp xzr, xzr, [sp, #16]; ldp q0, q1, [sp]; "
              "stp q0, q1, [sp, #32]; ldr x10, [sp, #32]; ldr x0, [x10]; add sp, sp, #80; ret"),
], ids=["byte-over", "halves", "half-copies", "movups", "ldr-q", "ldp-q"])
def test_frame_address_kept_in_pieces_or_copied_as_a_vector_is_followed(arch, code):
    """H2: a frame address stored in parts, partly overwritten or copied 16 bytes at a time (a struct copy):
    what is loaded back may be the frame address."""
    for refute in (False, True):
        assert not independent(tail_target(arch, _asm(arch, code), refute=refute)), code


def test_frame_address_in_a_slot_a_callee_is_given_is_maybe_one_after():
    """H3: `long buf; long *p = &buf; g(&p); return *p;`: g may leave p as it was, so p may still be &buf (an
    unwritten slot, the jumper's dead stack)."""
    assert not independent(_xcall("sub rsp, 40; lea rax, [rsp]; mov [rsp + 24], rax; lea rdi, [rsp + 24]",
                                  "mov rcx, [rsp + 24]; mov rax, [rcx]; add rsp, 40; ret"))
    code = (f"sub sp, sp, #48; stp x29, x30, [sp, #32]; mov x9, sp; str x9, [sp, #16]; add x0, sp, #16; {CALL}; "
            "ldr x10, [sp, #16]; ldr x0, [x10, #8]; ldp x29, x30, [sp, #32]; add sp, sp, #48; ret")
    assert not independent(tail_target(AARCH64, a64_asm(code), nargs=0))


@pytest.mark.parametrize("arch,code", [
    (X86_64, "sub rsp, 24; lea rcx, [rsp + 16]; movq xmm0, rcx; movq [rsp], xmm0; mov rcx, [rsp]; mov rax, [rcx]; "
             "add rsp, 24; ret"),
    (X86_64, "lea rcx, [rsp - 8]; movq xmm0, rcx; punpcklqdq xmm0, xmm0; pextrq rax, xmm0, 1; mov rax, [rax]; ret"),
    (X86_64, "sub rsp, 40; lea rcx, [rsp + 32]; movq xmm0, rcx; punpcklqdq xmm0, xmm0; movdqa [rsp], xmm0; "
             "mov rax, [rsp + 8]; mov rax, [rax]; add rsp, 40; ret"),
    (AARCH64, "sub x9, sp, #8; ins v0.d[1], x9; ext v1.16b, v0.16b, v0.16b, #8; fmov x10, d1; ldr x0, [x10]; ret"),
    (AARCH64, "sub sp, sp, #32; add x9, sp, #24; dup v0.2d, x9; str q0, [sp]; ldr x10, [sp, #8]; ldr x0, [x10]; "
              "add sp, sp, #32; ret"),
], ids=["movq-spill", "pextrq", "struct-init", "ins-ext", "dup-str-q"])
def test_frame_address_moved_through_vector_lanes_is_followed(arch, code):
    """H4: a frame address in a lane of a vector register (clang's `struct node n = { &x, &x }`): a read of
    another part of the register, or a lane shuffle, gives it back."""
    for refute in (False, True):
        assert not independent(tail_target(arch, _asm(arch, code), refute=refute)), code


@pytest.mark.parametrize("arch,code", [
    (X86_64, "mov [rsp + 8], r11; mov rax, [rsp + 8]; ret"),
    (AARCH64, "str x9, [sp]; ldr x0, [sp]; ret"),
], ids=["x86", "a64"])
def test_leftover_stored_in_its_own_stack_arguments_is_a_use(arch, code):
    """H5: a target with stack arguments may write them, but a leftover laundered through one is still used."""
    assert depends(tail_target(arch, _asm(arch, code)))
    assert independent(tail_target(X86_64, x86_asm("mov rax, [rsp + 8]; ret")))     # its argument


@pytest.mark.parametrize("arch,code", [
    (X86_64, "lea rax, [rsp - 8]; mov [rsp + 8], rax; mov rcx, [rsp + 8]; mov rax, [rcx]; ret"),
    (AARCH64, "sub x9, sp, #8; str x9, [sp]; ldr x10, [sp]; ldr x0, [x10]; ret"),
], ids=["x86", "a64"])
def test_frame_address_kept_in_its_own_stack_arguments_is_followed(arch, code):
    """H2/H5: the stack-argument slots are memory like any other."""
    out = tail_target(arch, _asm(arch, code))
    assert depends(out) and "dead stack" in out.why, out
