"""Stack arguments that no signature declares (Part B item 5 of spike/rd-partb/DESIGN.md, "item 4" of the port):
the extra arguments of a variadic call, every stack argument of a call through a pointer, and those past the
ones a function-pointer type declares. They used to be compared nowhere (review R4/R5, W3/W4: wrong PROVEN).

Rule (assumption A11): the callee reads only stack-argument bytes the original stored, in the run of 8-byte
slots from the stack pointer at the call that the original stored to (a gap of one slot allowed, for
alignment padding). Those bytes are compared.
"""

from __future__ import annotations

import pytest

from drdoom.arch import AARCH64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove
from tests.test_call_site_signatures import run as run_site
from tests.test_struct_return import CALL_G, ENTER, LEAVE, check_asm

TARGETS = ["x86_64-elf", "aarch64-elf"]
targets = pytest.mark.parametrize("target", TARGETS)


def run(target, orig_c, rec_c, sig, callees=None, func="f"):
    orig = original(orig_c, target)
    callees = callees or {}
    return prove(orig, func, rec_c, sig, {orig.symbols[n]: s for n, s in callees.items()}, list(callees))


# vsum(n, ...) sums its extra arguments; ten arguments in all, so the last of them are on the stack on both
# x86-64 (6 registers) and arm64 (8).
VS_DEF = ("#define VA __builtin_va_list\n__attribute__((noinline)) long vsum(long n, ...) { VA ap; "
          "__builtin_va_start(ap, n); long s = 0; for (long i = 0; i < n; i++) s += __builtin_va_arg(ap, long); "
          "__builtin_va_end(ap); return s; }\n")
VS_DECL = "long vsum(long, ...);\n"
VS_A = VS_DEF + "long f(long x) { return vsum(9L, x, x, x, x, x, x, x, x, x) + 1; }\n"
VS_B = VS_DECL + "long f(long x) { return vsum(9L, x, x, x, x, x, x, x, x, x + 0) + 1; }\n"
VS_BAD_LAST = VS_DECL + "long f(long x) { return vsum(9L, x, x, x, x, x, x, x, x, x + 1) + 1; }\n"
VS_BAD_FIRST = VS_DECL + "long f(long x) { return vsum(9L, x, x, x, x, x, x, x + 1, x, x) + 1; }\n"
VSUM = {"vsum": S(8, [8], variadic=True)}


@targets
def test_variadic_extras_on_the_stack_equal_is_proven(target):
    r = run(target, VS_A, VS_B, S(8, [8]), VSUM)
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@targets
@pytest.mark.parametrize("bad", [VS_BAD_LAST, VS_BAD_FIRST], ids=["last", "first-on-stack"])
def test_variadic_extra_on_the_stack_that_differs_is_a_counterexample(target, bad):
    """Review W4: PROVEN before (the extras past the registers were never read)."""
    r = run(target, VS_A, bad, S(8, [8]), VSUM)
    if target == "aarch64-elf" and bad is VS_BAD_FIRST:
        assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)     # x7: a register on arm64
        return
    assert r.verdict == COUNTEREXAMPLE and "stack" in r.reason, (r.verdict, r.reason)


# A call through a pointer with nine arguments and no type for it.
T9 = "typedef long (*cb9)(long,long,long,long,long,long,long,long,long);\nstruct S { cb9 fn; };\n"
IND_A = T9 + "long f(struct S *s, long x) { return s->fn(x,x,x,x,x,x,x,x,x) + 1; }\n"
IND_B = T9 + "long f(struct S *s, long x) { return s->fn(x,x,x,x,x,x,x,x,x + 0) + 1; }\n"
IND_BAD = T9 + "long f(struct S *s, long x) { return s->fn(x,x,x,x,x,x,x,x,x + 1) + 1; }\n"


@targets
def test_indirect_call_stack_argument_without_a_type(target):
    """Review W3: PROVEN for the bad pair before, on both targets."""
    r = run(target, IND_A, IND_B, S(8, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    r = run(target, IND_A, IND_BAD, S(8, [8, 8]))
    assert r.verdict == COUNTEREXAMPLE and "stack" in r.reason, (r.verdict, r.reason)


@targets
def test_stack_argument_past_those_a_pointer_type_declares(target):
    """The type (wrongly) declares one argument fewer than the original passes: the ninth, which differs, is past
    what the type declares, so it is left out only with the label "site" (coverage gap G13: the original's slots
    there are as likely its locals), never a plain PROVEN; equal or not, the declared ones are compared
    (tests/test_pointer_site_stack.py)."""
    r = run_site(target, IND_A, IND_BAD, S(8, [8, 8]), S(8, [8] * 8))
    assert r.verdict == PROVEN and any("function pointer" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)


# A 16-byte-aligned __int128 after a long on the stack (x86-64): one slot of padding between them, which the
# original never stores. The run must reach past it. (arm64: seven longs in x0-x6, the __int128 on the stack
# because it needs an even register pair; x7 stays unset, so nothing says the callee has stack arguments.)
TW = ("typedef long (*cbw)(long,long,long,long,long,long,long,__int128);\nstruct S { cbw fn; };\n"
      "long f(struct S *s, long x) { return s->fn(x,x,x,x,x,x,x,(__int128)x * 3) + 1; }\n")


@targets
def test_stack_argument_after_alignment_padding_is_compared(target):
    r = run(target, TW, TW, S(8, [8, 8]))
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)
    r = run(target, TW, TW.replace("(__int128)x * 3", "(__int128)x * 3 + 1"), S(8, [8, 8]))
    if target == "aarch64-elf":
        assert r.verdict == PROVEN and any("stack argument" in x for x in r.relaxed), (r.verdict, r.relaxed)
    else:
        assert r.verdict == COUNTEREXAMPLE and "stack" in r.reason, (r.verdict, r.reason)


# Locals at the bottom of the frame, right above the stack pointer, at a call through a pointer with no
# signature (arm64, llvm-mc): the two versions keep different values there (1 vs 2 at sp+16). With x7 unset
# they can't be arguments (no struct passed in memory), so leaving them out is labelled; with x7 set they may
# be the ninth argument, a counterexample.
def _loc(v: int, x7: bool) -> str:
    return (f"{ENTER}; mov x9, #{v}; str x9, [sp, #16]; " + ("mov x7, #0; " if x7 else "")
            + f"{CALL_G}; mov x0, #0; {LEAVE}")


def test_locals_above_the_stack_pointer_at_a_call_with_few_arguments_are_labelled():
    r = check_asm(AARCH64, _loc(1, False), _loc(2, False), S(8, []), {})
    assert r.verdict == PROVEN and any("stack argument" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)
    r = check_asm(AARCH64, _loc(1, False), _loc(1, False), S(8, []), {})
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_locals_above_the_stack_pointer_with_every_argument_register_set_are_compared():
    r = check_asm(AARCH64, _loc(1, True), _loc(2, True), S(8, []), {})
    assert r.verdict == COUNTEREXAMPLE and "stack argument 2 (undeclared)" in r.reason, (r.verdict, r.reason)


# A 24-byte struct passed by value: x86-64 copies it to the stack. The callee's signature (from Ghidra, or the
# pipeline's IR facts, which give such a call a reason and no proof) declares one 8-byte argument.
ST = "struct Big { long a, b, c; };\n"
BV_DEF = ST + "__attribute__((noinline)) long gb(struct Big s, long z) { return s.a + s.b * 3 + s.c * 5 + z; }\n"
BV_DECL = ST + "long gb(struct Big, long);\n"
BV_A = BV_DEF + "long f(long x) { struct Big s = { x, x + 1, x + 2 }; return gb(s, x) + 1; }\n"
BV_BAD = BV_DECL + "long f(long x) { struct Big s = { x, x + 1, x + 3 }; return gb(s, x) + 1; }\n"


def test_struct_copied_to_the_stack_for_a_declared_callee():
    """A direct callee whose signature is not trusted gets the stored stack slots past its declared ones
    compared too (review H3). The original leaves its last argument register unset, so they are left out
    with the label "stack" (only a struct passed in memory puts arguments there). A trusted signature that
    leaves out the struct gb really reads from the stack is contradicted by gb's code: the call is refused
    (convention_breaks), never proven on the wrong signature."""
    r = run("x86_64-elf", BV_A, BV_BAD, S(8, [8]), {"gb": S(8, [8])})
    assert r.verdict != PROVEN or any("stack" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)
    r = run("x86_64-elf", BV_A, BV_BAD, S(8, [8]), {"gb": S(8, [8], trusted=True)})
    assert r.verdict == "UNSUPPORTED" and "reads the caller's stack frame" in r.reason, (r.verdict, r.reason)
