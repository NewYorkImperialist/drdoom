"""Assumption A6b: after a call the function hands a frame address (A7), what it reads through a pointer it loads
from memory may be a frame address, so A6 says nothing about it. The solver then aimed such a pointer below the
stack pointer, at what the finished call left there, which differs between the builds, and found a "difference"
on identical code (true-source survey: stacky_instruction_write, arm64). A6b keeps the original's accesses
through such addresses out of the stack below its stack pointer (less the red zone before its first call), and
labels a proof only when it needs that.

Guards: a real difference is still found; a proof that doesn't need A6b carries no label; the red zone is the
ABI's, and none after a call.
"""

from __future__ import annotations

import pytest

from drdoom import equiv, symex
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Signature as S
from tests.helpers import original, prove

pytestmark = pytest.mark.slow  # two identical-code queries run into their time limit (about a minute each)

STACKY = """typedef struct { long n; long *stack; } T;
void get(long *dst, const long *src);
int f(T *t, const long *src) {
    long len;
    get(&len, src);
    long *e = t->stack + t->n;
    if (t->n < 2) return 2;
    if (e[-1] != 0) return 3;
    return e[-2] < len ? 0 : 4;
}
"""
GET = "__attribute__((noinline)) void get(long *dst, const long *src) { *dst = *src; }\n"
WRONG = STACKY.replace("return e[-2] < len ? 0 : 4;", "return e[-2] <= len ? 0 : 4;")


@pytest.mark.parametrize("target", ["aarch64-elf", "x86_64-elf"])
def test_identical_code_after_a_frame_seeing_call_is_no_counterexample(target):
    """Before A6b: COUNTEREXAMPLE "return value" within about 30 s on both, the reads of t->stack[...] aimed below
    the stack pointer. Now no counterexample (the query is hard: UNKNOWN in the time given, or proven)."""
    img = original(STACKY + GET, target)
    r = prove(img, "f", STACKY, S(4, [8, 8]), pinned_names=["get"], timeout_ms=60_000)
    assert r.verdict != equiv.COUNTEREXAMPLE, (r.verdict, r.reason)
    if r.verdict in (equiv.PROVEN, equiv.BOUNDED):
        assert equiv.A6B_LABEL in r.relaxed, r.relaxed


@pytest.mark.parametrize("target", ["aarch64-elf", "x86_64-elf"])
def test_a_real_difference_after_the_call_is_still_found(target):
    img = original(STACKY + GET, target)
    r = prove(img, "f", WRONG, S(4, [8, 8]), pinned_names=["get"], timeout_ms=60_000)
    assert r.verdict == equiv.COUNTEREXAMPLE and "return value" in r.reason, (r.verdict, r.reason)


LOCAL = """void put(int *p);
int g(unsigned i) { int a[8]; put(a); return a[i & 7]; }
"""
PUT = "__attribute__((noinline)) void put(int *p) { for (int k = 0; k < 8; k++) p[k] = k; }\n"


@pytest.mark.parametrize("target", ["aarch64-elf", "x86_64-elf"])
def test_a_proof_that_does_not_need_a6b_has_no_label(target, monkeypatch):
    """a[i & 7] after put(a): an address computed from the stack pointer (A6b applies to it), always in the live
    frame. Proven without the label: the proof is asked again with A6b off and still holds."""
    seen = []
    orig = equiv._a6b_needed

    def needed(*a, **k):
        out = orig(*a, **k)
        seen.append(out[0])
        return out
    monkeypatch.setattr(equiv, "_a6b_needed", needed)
    img = original(LOCAL + PUT, target)
    r = prove(img, "g", LOCAL, S(4, [4]), pinned_names=["put"])
    assert r.verdict == equiv.PROVEN and not r.relaxed, (r.verdict, r.reason, r.relaxed)
    assert seen == [False], seen


def test_the_red_zone_is_the_abis_and_none_after_a_call():
    assert symex.a6b_red(X86_64, False, False) == 128
    assert symex.a6b_red(AARCH64, True, False) == 128       # Apple arm64
    assert symex.a6b_red(AARCH64, False, False) == 0        # Linux arm64 has no red zone
    assert symex.a6b_red(X86_64, False, True) == 0          # a call overwrote it (its return address is there)
    assert symex.a6b_red(AARCH64, True, True) == 0
