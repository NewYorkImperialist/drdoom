"""Loops whose trip count the path already fixes are followed past the loop bound (coverage gap G3, zlib pilot).

init_block clears three tables in loops of 143, 15 and 10 trips: every path ran past K = 8, so the proof was
"UNKNOWN: every path runs past the loop bound". A path that makes no symbolic decision between two entries of an
instruction runs a trip count it already fixes, so the executor follows it on, up to CONCRETE_TRIPS entries
(symex.Executor._goto): that adds steps, not paths, and the inputs the cut used to leave out are covered.
Guards: a loop with an input-dependent trip count (strlen) is still cut at the bound (BOUNDED, not PROVEN); a fixed loop
longer than CONCRETE_TRIPS is still cut; and a difference only in a late trip of a fixed loop is a counterexample.
"""

from __future__ import annotations

from drdoom import equiv, symex
from drdoom.symex import Signature as S
from tests.helpers import prove

CLEAR = """typedef struct { unsigned short freq, len; } ct;
typedef struct { ct dyn[143]; ct dd[15]; ct bl[10]; long a, b; } st;
void clear(st *s) {
    for (int n = 0; n < 143; n++) s->dyn[n].freq = 0;
    for (int n = 0; n < 15; n++) s->dd[n].freq = 0;
    for (int n = 0; n < 10; n++) s->bl[n].freq = 0;
    s->dyn[100].freq = 1;
    s->a = s->b = 0;
}
"""
FLAGS = "-O2 -fno-vectorize -fno-slp-vectorize -fno-unroll-loops"


def _orig(src: str):
    from tests.test_recursion import original_at
    return original_at(src, "x86_64-elf", FLAGS)


def test_fixed_trip_loops_are_proven_in_full():
    img = _orig(CLEAR)
    r = prove(img, "clear", CLEAR, S(0, [8]))
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    assert r.bound is None or r.verdict == equiv.PROVEN, r.bound


def test_a_difference_in_a_late_trip_is_found():
    wrong = CLEAR.replace("n < 143", "n < 142")
    img = _orig(CLEAR)
    r = prove(img, "clear", wrong, S(0, [8]))
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason)


LEN = "long len(const char *p) { long n = 0; while (p[n]) n++; return n; }\n"


def test_an_input_dependent_loop_is_still_cut_at_the_bound():
    img = _orig(LEN)
    r = prove(img, "len", LEN, S(8, [8]))
    assert r.verdict == equiv.BOUNDED, (r.verdict, r.reason)


LONG = ("typedef struct { unsigned short f[400]; } big;\n"
        "void wipe(big *b) { for (int n = 0; n < 400; n++) b->f[n] = 0; }\n")


def test_a_fixed_loop_longer_than_the_cap_is_still_cut():
    assert symex.CONCRETE_TRIPS < 400
    img = _orig(LONG)
    r = prove(img, "wipe", LONG, S(0, [8]))
    assert r.verdict != equiv.PROVEN, (r.verdict, r.reason)
