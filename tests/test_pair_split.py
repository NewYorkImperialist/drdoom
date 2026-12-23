"""When the one big equivalence query runs out of budget, it is asked one path pair at a time.

The query is assumptions AND (pair_1 OR ... OR pair_n), so it is unsat exactly when every
assumptions AND pair_i is unsat (spike/rd12/SOLVERS.md: the biggest single lever, z3 answers 14 of 20 hard
queries this way against 6 whole). A PROVEN still needs every pair unsat; one sat pair is a counterexample;
anything else is UNKNOWN. The split proof comes with its own certificate, one block per pair.
"""

import z3

from drdoom import equiv
from drdoom.equiv import BOUNDED, COUNTEREXAMPLE, PROVEN, UNKNOWN
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

H = "#include <stddef.h>\n"
ORIG = H + "size_t str_len(const char *s) { size_t n = 0; while (s[n]) n++; return n; }\n"
GOOD = H + "size_t str_len(const char *s) { const char *p = s; while (*p) p++; return (size_t)(p - s); }"
BAD = H + "size_t str_len(const char *s) { const char *p = s; while (*p && *p != 10) p++; return (size_t)(p - s); }"


def _unknown_whole_query(monkeypatch):
    """The whole query comes back unknown (as if its budget ran out); the per-pair checks are real."""
    calls = {"main": 0, "pairs": 0}

    def main(s):
        calls["main"] += 1
        return z3.unknown

    real_pair = equiv._pair_check

    def pair(s):
        calls["pairs"] += 1
        return real_pair(s)
    monkeypatch.setattr(equiv, "_main_check", main)
    monkeypatch.setattr(equiv, "_pair_check", pair)
    return calls


def test_split_proves_when_every_pair_is_unsat(monkeypatch):
    orig = original(ORIG, "x86_64-elf")
    pair = _pair(orig, "str_len", GOOD, S(8, [8]), {}, [])
    calls = _unknown_whole_query(monkeypatch)
    r = pair.prove()
    assert r.verdict == BOUNDED, (r.verdict, r.reason)
    n = r.paths[0] * r.paths[1]
    assert calls["pairs"] == n > 1
    assert r.pairs_smt2 and f"; {n} path pairs" in r.pairs_smt2
    checked, bad = equiv.check_pairs(r.pairs_smt2)
    assert checked == n and not bad, bad


def test_split_finds_a_replayable_counterexample(monkeypatch):
    orig = original(ORIG, "x86_64-elf")
    pair = _pair(orig, "str_len", BAD, S(8, [8]), {}, [])
    _unknown_whole_query(monkeypatch)
    r = pair.prove()
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert pair.replay(r.counterexample), "the counterexample did not replay"


def test_an_undecided_pair_is_never_proven(monkeypatch):
    """Soundness: if any pair stays unknown, the verdict is UNKNOWN even when every other pair is unsat."""
    orig = original(ORIG, "x86_64-elf")
    pair = _pair(orig, "str_len", GOOD, S(8, [8]), {}, [])
    calls = {"n": 0}
    real_pair = equiv._pair_check

    def pair_check(s):
        calls["n"] += 1
        return z3.unknown if calls["n"] == 3 else real_pair(s)
    monkeypatch.setattr(equiv, "_main_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_pair_check", pair_check)
    r = pair.prove()
    assert r.verdict == UNKNOWN, (r.verdict, r.reason)
    assert "1 of" in r.reason and "pair" in r.reason, r.reason
    assert r.pairs_smt2 is None


def test_check_pairs_catches_a_satisfiable_block():
    x = z3.BitVec("x", 8)
    s = z3.Solver()
    s.add(z3.ULT(x, 10), z3.Or(x == 20, x == 5))
    text = equiv.pairs_certificate(s.to_smt2(), [z3.ULT(x, 10)], [x == 20, x == 5], "toy")
    n, bad = equiv.check_pairs(text)
    assert n == 2 and len(bad) == 1 and "pair 1" in bad[0] and "sat" in bad[0], bad


def test_whole_query_answer_is_used_when_it_has_one(monkeypatch):
    """Splitting is only the fallback: a decided whole query never pays for per-pair checks."""
    calls = {"pairs": 0}
    monkeypatch.setattr(equiv, "_pair_check", lambda s: calls.__setitem__("pairs", calls["pairs"] + 1))
    orig = original(ORIG, "x86_64-elf")
    r = _pair(orig, "str_len", GOOD, S(8, [8]), {}, []).prove()
    assert r.verdict == BOUNDED and calls["pairs"] == 0 and r.pairs_smt2 is None
    assert PROVEN != r.verdict
