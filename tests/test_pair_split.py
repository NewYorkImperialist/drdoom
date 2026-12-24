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
    """Soundness: if any pair stays unknown, the verdict is UNKNOWN even when every other pair is unsat. (The
    third pair is unknown whole and in each of its parts.)"""
    orig = original(ORIG, "x86_64-elf")
    pair = _pair(orig, "str_len", GOOD, S(8, [8]), {}, [])
    calls = {"n": 0, "third": None}
    real_pair = equiv._pair_check

    def pair_check(s):
        calls["n"] += 1
        if calls["n"] == 3:
            calls["third"] = s.assertions()[-1]
        if calls["third"] is not None and _of_third(s.assertions()[-1], calls["third"]):
            return z3.unknown
        return real_pair(s)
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


def _of_third(f, third):
    """f is the third pair, or one of its parts (equiv._pair_parts)."""
    return f.eq(third) or any(f.eq(p) for p in equiv._pair_parts(third))


def test_pair_parts_cover_the_pair():
    x, y = z3.BitVecs("x y", 8)
    d = z3.And(z3.ULT(x, 10), z3.Or(y == 1, y == 2, x == y))
    parts = equiv._pair_parts(d)
    assert len(parts) == 3
    s = z3.Solver()
    s.add(d != z3.Or(*parts))
    assert s.check() == z3.unsat
    assert equiv._pair_parts(x == 1)[0].eq(x == 1) and len(equiv._pair_parts(z3.And(x == 1, y == 2))) == 1


def test_a_pair_too_hard_whole_is_proven_part_by_part(monkeypatch):
    """A pair whose whole check is unknown is asked one compared part at a time; PROVEN needs every part unsat,
    and the certificate has one block per part plus one showing the parts cover the pair."""
    orig = original(ORIG, "x86_64-elf")
    pair = _pair(orig, "str_len", GOOD, S(8, [8]), {}, [])
    whole = set()
    real_pair = equiv._pair_check

    def pair_check(s):
        f = s.assertions()[-1]
        if len(equiv._pair_parts(f)) > 1:      # a whole pair with several parts: as if out of budget
            whole.add(f.get_id())
            return z3.unknown
        return real_pair(s)
    monkeypatch.setattr(equiv, "_main_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_pair_check", pair_check)
    r = pair.prove()
    assert r.verdict == BOUNDED, (r.verdict, r.reason)
    assert whole and " part 0\n" in r.pairs_smt2 and "covered by its parts" in r.pairs_smt2
    checked, bad = equiv.check_pairs(r.pairs_smt2)
    assert checked > r.paths[0] * r.paths[1] and not bad, bad


def test_a_part_left_undecided_is_never_proven(monkeypatch):
    orig = original(ORIG, "x86_64-elf")
    pair = _pair(orig, "str_len", GOOD, S(8, [8]), {}, [])
    calls = {"parts": 0}
    real_pair = equiv._pair_check

    def pair_check(s):
        f = s.assertions()[-1]
        if len(equiv._pair_parts(f)) > 1:
            return z3.unknown
        calls["parts"] += 1
        return z3.unknown if calls["parts"] == 2 else real_pair(s)
    monkeypatch.setattr(equiv, "_main_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_pair_check", pair_check)
    r = pair.prove()
    assert r.verdict == UNKNOWN and r.pairs_smt2 is None, (r.verdict, r.reason)


def test_check_pairs_catches_a_satisfiable_part():
    x = z3.BitVec("x", 8)
    s = z3.Solver()
    d = z3.And(z3.ULT(x, 10), z3.Or(x == 20, x == 5))
    s.add(z3.ULT(x, 100), d)
    text = equiv.pairs_certificate(s.to_smt2(), [z3.ULT(x, 100)], [d], "toy", parted={0: 2})
    n, bad = equiv.check_pairs(text)
    assert n == 3 and len(bad) == 1 and "pair 0 part 1" in bad[0], bad


# x86-64: lea eax, [rdi+rdi]; ret   vs   add edi, edi; mov eax, edi; ret  (one path each: a single path pair)
DOUBLE_A = bytes.fromhex("8d043f" "c3")
DOUBLE_B = bytes.fromhex("01ff" "89f8" "c3")


def _double():
    from drdoom.arch import X86_64
    return equiv.check(X86_64, equiv.Version(DOUBLE_A, 0x100000, "original"),
                       equiv.Version(DOUBLE_B, equiv.RECOMPILED_BASE, "recompiled"), S(4, [4]))


def test_a_single_path_pair_is_split_into_its_parts(monkeypatch):
    """A query with one path pair, never split by pair, is split into its compared parts when the whole query
    runs out of budget. The whole pair is re-asked first with at most half the split budget, so the parts
    keep a real budget of their own."""
    caps = {}
    real_budget = equiv.budget

    def budget(s, rlimit, backstop_ms=None):
        caps[id(s)] = rlimit
        return real_budget(s, rlimit, backstop_ms)
    asked = []
    real_pair = equiv._pair_check

    def pair_check(s):
        f = s.assertions()[-1]
        whole = len(equiv._pair_parts(f)) > 1
        asked.append((whole, caps[id(s)]))
        return z3.unknown if whole else real_pair(s)
    monkeypatch.setattr(equiv, "budget", budget)
    monkeypatch.setattr(equiv, "_main_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_pair_check", pair_check)
    r = _double()
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert r.paths == (1, 1) or r.paths == [1, 1], r.paths
    assert asked[0][0] and asked[0][1] <= equiv.MAIN_RLIMIT // 2, asked[:2]
    assert len(asked) > 2 and not any(w for w, _ in asked[1:]), asked
    assert asked[1][1] >= equiv.MAIN_RLIMIT // 2, asked[:2]       # the first part: what the whole ask left
    assert "; 1 path pairs" in r.pairs_smt2 and "; pair 0 part 1\n" in r.pairs_smt2
    assert "; pair 0 covered by its parts\n" in r.pairs_smt2
    checked, bad = equiv.check_pairs(r.pairs_smt2)
    assert checked == len(asked) and not bad, bad          # every part, plus the cover block
