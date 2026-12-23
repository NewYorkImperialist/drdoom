"""Structs returned through a hidden pointer, "sret" (Part B item 4 of spike/rd-partb/DESIGN.md, item 3 of the port):
Signature(sret=True).

  * The function itself returns one: x86-64 RDI holds the pointer (the first argument register) and RAX must
    hand it back; AAPCS64 passes it in x8 and leaves x0 undefined. The struct is memory the caller owns,
    compared like all memory outside the frame. RDX (x86-64) is not a second result register: comparing it,
    as a 24-byte ret_bytes used to, was a false alarm. Leaving x0 out on arm64 trusts the declared type, so a
    proof that needs it is labelled.
  * It calls one: on arm64 the pointer goes in x8, which no argument comparison looked at. x8 is now compared
    for a callee declared sret, and a frame address in x8 makes the frame visible to the callee (the
    out-parameter model), for that callee and for a callee with no signature.
"""

from __future__ import annotations

import re
import shutil
import subprocess

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN, UNSUPPORTED
from drdoom.symex import Signature as S
from tests.helpers import original, prove

TARGETS = ["x86_64-elf", "aarch64-elf"]
targets = pytest.mark.parametrize("target", TARGETS)


def run(target, orig_c, rec_c, sig, callees=None, func="f"):
    orig = original(orig_c, target)
    callees = callees or {}
    return prove(orig, func, rec_c, sig, {orig.symbols[n]: s for n, s in callees.items()}, list(callees))


def sret_sig(target: str, nargs: int, size: int = 24) -> S:
    """x86-64: the hidden pointer is argument register 0 (as abi_facts lays it out); arm64: x8, no argument."""
    return S(size, [8] * (nargs + (target == "x86_64-elf")), sret=True)


BIG = "struct B { long a, b, c; };\n"
RET_A = BIG + "struct B f(long x, long y) { struct B r; r.a = x + y; r.b = x - y; r.c = x * y; return r; }\n"
RET_B = BIG + "struct B f(long x, long y) { struct B r; r.c = y * x; r.b = x - y; r.a = y + x; return r; }\n"
RET_BAD = RET_B.replace("r.c = y * x;", "r.c = y * x + 1;")


@targets
def test_function_returning_a_struct_equal_is_proven(target):
    """x86-64: a false counterexample before (RDX compared as a second result register)."""
    r = run(target, RET_A, RET_B, sret_sig(target, 2))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@targets
def test_function_returning_a_struct_with_a_different_field_is_a_counterexample(target):
    r = run(target, RET_A, RET_BAD, sret_sig(target, 2))
    assert r.verdict == COUNTEREXAMPLE and "memory" in r.reason, (r.verdict, r.reason)


# ------------------------------------------------------------------ machine-code pairs (llvm-mc)

def asm(text: str, triple: str) -> bytes:
    mc = shutil.which("llvm-mc") or shutil.which("llvm-mc-18") or "/opt/homebrew/opt/llvm/bin/llvm-mc"
    src = (".intel_syntax noprefix\n" if triple == "x86_64" else "") + text.replace(";", "\n") + "\n"
    out = subprocess.run([mc, f"-triple={triple}", "-show-encoding"], input=src, capture_output=True, text=True,
                         check=True).stdout
    return b"".join(bytes(int(x, 16) for x in m.group(1).split(","))
                    for m in re.finditer(r"encoding: \[([^\]]*)\]", out))


def check_asm(arch, a: str, b: str, sig, callees):
    triple = "x86_64" if arch is X86_64 else "aarch64"
    return equiv.check(arch, equiv.Version(asm(a, triple), 0x100000, "original"),
                       equiv.Version(asm(b, triple), equiv.RECOMPILED_BASE, "recompiled"), sig, callee_sigs=callees)


G = 0x200000
CALL_G = "movz x16, #0x20, lsl #16; blr x16"
ENTER, LEAVE = "stp x29, x30, [sp, #-48]!; mov x29, sp", "ldp x29, x30, [sp], #48; ret"


def test_rax_of_a_function_returning_a_struct_is_compared():
    """x86-64: RAX must hand the hidden pointer back."""
    a = "mov qword ptr [rdi], 0; mov rax, rdi; ret"
    b = "mov qword ptr [rdi], 0; mov rax, 5; ret"
    r = check_asm(X86_64, a, b, S(24, [8], sret=True), {})
    assert r.verdict == COUNTEREXAMPLE and "return value" in r.reason, (r.verdict, r.reason)


def test_x0_of_a_function_returning_a_struct_is_left_out_with_a_label():
    """arm64: x0 is undefined after a struct return through x8. Not comparing it rests on the declared type."""
    a = "str xzr, [x8]; mov x0, #1; ret"
    b = "str xzr, [x8]; mov x0, #2; ret"
    r = check_asm(AARCH64, a, b, S(24, [], sret=True), {})
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("x8" in x for x in r.relaxed), r.relaxed
    r = check_asm(AARCH64, a, a, S(24, [], sret=True), {})
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.relaxed)


# The callee fills a local through x8. Both versions first store 7 in r.a and r.b; the original then returns
# r.a, the rewrite r.b. On hardware they return the callee's r.a and r.b: different. With x8 not looked at,
# the callee's write was lost and both returned 7 (PROVEN).
PRE = f"{ENTER}; mov x9, #7; str x9, [sp, #16]; str x9, [sp, #24]; add x8, sp, #16; {CALL_G}"
READ_A = f"{PRE}; ldr x0, [sp, #16]; {LEAVE}"
READ_B = f"{PRE}; ldr x0, [sp, #24]; {LEAVE}"


@pytest.mark.parametrize("callee", [S(24, [], sret=True), None, S(8, [])], ids=["sret", "no-signature", "declared-not"])
def test_callee_filling_a_local_through_x8_is_modelled(callee):
    """Also for a callee declared to return a plain long: declarations aren't trusted (a frame address in
    any argument register counts, review R8)."""
    callees = {G: callee} if callee is not None else {}
    r = check_asm(AARCH64, READ_A, READ_B, S(8, []), callees)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    r = check_asm(AARCH64, READ_A, READ_A, S(8, []), callees)
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# x8 holds a pointer the caller got (out, in x1): the callee writes its struct at out vs out + 8.
PTR_A = f"{ENTER}; mov x8, x1; {CALL_G}; mov x0, #0; {LEAVE}"
PTR_B = f"{ENTER}; add x8, x1, #8; {CALL_G}; mov x0, #0; {LEAVE}"


def test_struct_return_pointer_of_a_declared_callee_is_compared():
    r = check_asm(AARCH64, PTR_A, PTR_B, S(8, [8, 8]), {G: S(24, [], sret=True)})
    assert r.verdict == COUNTEREXAMPLE and "x8" in r.reason, (r.verdict, r.reason)
    r = check_asm(AARCH64, PTR_A, PTR_A, S(8, [8, 8]), {G: S(24, [], sret=True)})
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_x8_at_a_callee_without_signature_is_not_plain_proven():
    """The callee may return a struct through x8: leaving x8 out needs a label."""
    r = check_asm(AARCH64, PTR_A, PTR_B, S(8, [8, 8]), {})
    assert r.verdict != PROVEN or any("x8" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)


def test_x8_at_a_callee_declared_without_struct_return_is_not_plain_proven():
    """Leaving x8 out trusts the declaration that the callee returns no struct: labelled."""
    r = check_asm(AARCH64, PTR_A, PTR_B, S(8, [8, 8]), {G: S(8, [])})
    assert r.verdict != PROVEN or any("x8" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)
    r = check_asm(AARCH64, PTR_A, PTR_A, S(8, [8, 8]), {G: S(8, [])})
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_x8_at_a_trusted_callee_is_not_plain_proven():
    """A trusted callee declared to return no struct: its own proof bounds what the recovered callee reads, not
    what the original one does (it may pass x8 on: review PARTB R2). Labelled like any other callee."""
    r = check_asm(AARCH64, PTR_A, PTR_B, S(8, [8, 8]), {G: S(8, [], trusted=True)})
    assert r.verdict != PROVEN or any("x8" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)


def test_x8_still_holding_its_entry_value_is_left_out_with_a_label():
    """The original leaves x8 as it came; the rewrite uses it for a temporary. It is the caller's junk only if
    this function returns no struct through x8, as declared (unchecked, like the parameter count of "entry"):
    if the declaration is wrong, the original hands its own struct-return address on. Left out with the label
    "x8" (it used to be left out with no label). Passed on alike, it needs none."""
    a = f"{ENTER}; {CALL_G}; mov x0, #0; {LEAVE}"
    b = f"{ENTER}; mov x8, #5; {CALL_G}; mov x0, #0; {LEAVE}"
    for callee in ({G: S(8, [])}, {}):
        r = check_asm(AARCH64, a, b, S(8, []), callee)
        assert r.verdict == PROVEN and any("x8" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)
        assert any("at entry" in d for d in r.relaxed_detail), r.relaxed_detail
        r = check_asm(AARCH64, a, a, S(8, []), callee)
        assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_x8_after_an_earlier_call_is_junk():
    """x8 still holding what the first call left there (A10), and the same value before that call in both
    versions: not compared, no label (if the call left it unchanged, it is still equal)."""
    body = f"{ENTER}; {CALL_G}; {CALL_G}; mov x0, #0; {LEAVE}"
    r = check_asm(AARCH64, body, body, S(8, []), {})
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_tail_call_with_a_frame_address_in_x8_is_refused():
    """The frame is gone once the callee runs (as for a frame address in an argument register)."""
    body = "stp x29, x30, [sp, #-48]!; add x8, sp, #16; ldp x29, x30, [sp], #48; movz x16, #0x20, lsl #16; br x16"
    r = check_asm(AARCH64, body, body, S(0, []), {G: S(24, [], sret=True)})
    assert r.verdict == UNSUPPORTED, (r.verdict, r.reason)
