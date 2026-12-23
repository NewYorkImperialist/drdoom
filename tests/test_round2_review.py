"""Regression tests for spike/review/ROUND2-REVIEW.md (the second independent review of the prover-holes fix).
Each test is the review's repro (spike/review/round2/) at the prover level."""

from __future__ import annotations

import pytest

from drdoom.equiv import PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove

BOTH = ["x86_64-elf", "aarch64-elf"]
both = pytest.mark.parametrize("target", BOTH)

NI = ('#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile("" : "+r"(_t)); _t; })\n'
      '#define ESC(p) __asm__ volatile("" : : "r"(p) : "memory")\n')


# ------------------------------------------------------------------ N1: one-past-the-end pointers at a save slot
# endp returns buf + n, mempcpy-like. buf + 16 is the first byte of a saved-register slot (arm64: x29; x86-64: the
# pushed rbx). A7 used to rule that address out for the callee's result, so the recovered's d == 16 branch was
# never compared; on hardware the two return 16 vs 0.

ENDP = NI + "__attribute__((noinline)) char *endp(char *s, long n) { ESC(s); return OPQ(s) + n; }\n"
N1_HEAD = "long f(long n) { long b2[2] = {n, n}; char *buf = (char *)b2; char *e = endp(buf, n); long d = e - buf; "
N1_SIG = {"endp": S(8, [8, 8])}


@both
@pytest.mark.parametrize("end", [16, 15])
def test_n1_one_past_the_end_at_a_save_slot_is_compared(target, end):
    img = original(ENDP + N1_HEAD + "return d; }\n", target)
    rec = "char *endp(char *s, long n);\n" + N1_HEAD + f"if (d == {end}) return 0; return d; }}\n"
    r = prove(img, "f", rec, S(8, [8]), {img.symbols["endp"]: N1_SIG["endp"]}, ["endp"])
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@both
def test_n1_twin_is_proven(target):
    body = N1_HEAD + "return d; }\n"
    img = original(ENDP + body, target)
    r = prove(img, "f", "char *endp(char *s, long n);\n" + body, S(8, [8]), {img.symbols["endp"]: N1_SIG["endp"]},
              ["endp"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# ------------------------------------------------------------------ N2: widths of accesses at a returned pointer
# The width of an access at exactly a callee's result became a fact shared by both versions. (a) The recovered's
# 8-byte read at p hid its own wrong branch for p in buf+9..buf+15. (b) An original overflowing by the width of
# its own write lost those inputs.

FIND = NI + "__attribute__((noinline)) char *find(char *s, long n) { ESC(s); return OPQ(s) + n; }\n"
N2_HEAD = "long f(long n) { long b2[2] = {n, n}; char *buf = (char *)b2; char *p = find(buf, n); "
N2 = {
    "a": ("long v = *p; if (p > buf + 8 && p < buf + 16) return v; if (p == buf + 100) v += 1; return v; }\n",
          "long v = *(long *)p; if (p > buf + 8 && p < buf + 16) return 99 + (v == 1); v = (char)v; "
          "if (p == buf + 100) v += 1; return v; }\n"),
    "b": ("if (p >= buf && p < buf + 16) *(long *)p = 0; return n; }\n",
          "if (p >= buf && p < buf + 9) *(long *)p = 0; else if (p >= buf && p < buf + 16) return n + 1; "
          "return n; }\n"),
}


def _n2(target, case):
    orig, rec = N2[case]
    img = original(FIND + N2_HEAD + orig, target)
    return prove(img, "f", "char *find(char *s, long n);\n" + N2_HEAD + rec, S(8, [8]),
                 {img.symbols["find"]: S(8, [8, 8])}, ["find"])


@both
def test_n2_the_recovered_cs_access_width_adds_no_assumption(target):
    r = _n2(target, "a")
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ["aarch64-elf"])
def test_n2_an_original_overflowing_right_at_a_returned_pointer_is_the_stated_a7_assumption(target):
    # A7 states that the original's access at exactly a returned pointer doesn't overlap a save slot (so the common
    # out-parameter pattern, tests/test_outparams.py T1_same, isn't a false alarm). This original breaks it.
    r = _n2(target, "b")
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# ------------------------------------------------------------------ A6 taken from the recovered C's accesses
# spike/review/IDENTICAL-CX.md, a6_vacuous.py: A6 was added for whichever version made the access, and the inputs
# are shared, so the recovered C could make an access A6 rules out exactly where it misbehaves. Original: return 0.
# Recovered: when p is just above a local, read far below it (inside the stack window) and return 1.

A6_ORIG = "long f(char *p) { return 0; }\n"
A6_REC = ("long f(char *p) { char l; if ((unsigned long)(p - &l) < 0x1000) {\n"
          "    (void)*(volatile char *)(p - 0x2000); return 1; } return 0; }\n")


@both
def test_a6_from_the_recovered_cs_access_is_not_assumed(target):
    img = original(A6_ORIG, target)
    r = prove(img, "f", A6_REC, S(8, [8]), {}, [])
    assert r.verdict != PROVEN, (r.verdict, r.reason)
