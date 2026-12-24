"""Bounded loop proofs: loops are unrolled up to K, and the verdict BOUNDED states K.

The originals are spike/target.c's loop functions at -O2 (vectorized and unrolled by clang, so the two
versions' loops have different shapes); the recovered C is written differently on purpose.
"""

from pathlib import Path

import pytest

from drdoom import equiv
from drdoom.equiv import BOUNDED, COUNTEREXAMPLE, LOOP, PROVEN, UNKNOWN, check_lemmas
from drdoom.symex import Signature as S
from tests.helpers import _pair, original, prove_and_replay

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

TARGET = (Path(__file__).parent.parent / "spike" / "target.c").read_text()
H = "#include <stdint.h>\n#include <stddef.h>\n"

# name: (signature, good recovered C, bad recovered C); each bad one differs on short inputs
LOOP_CASES = {
    "str_len": (S(8, [8]),
                "size_t str_len(const char *s) { const char *p = s; while (*p) p++; return (size_t)(p - s); }",
                "size_t str_len(const char *s) { const char *p = s; while (*p && *p != '\\n') p++; "
                "return (size_t)(p - s); }"),
    "checksum": (S(4, [8, 4]),
                 "uint32_t checksum(const uint8_t *p, unsigned n) { uint32_t h = 0; "
                 "for (unsigned i = 0; i != n; ++i) h = (h << 5) - h + p[i]; return h; }",
                 "uint32_t checksum(const uint8_t *p, unsigned n) { uint32_t h = 0; "
                 "for (unsigned i = 0; i != n; ++i) h = h * 33 + p[i]; return h; }"),
    "copy_bytes": (S(0, [8, 8, 4]),
                   "void copy_bytes(uint8_t *d, const uint8_t *s, unsigned n) { while (n--) *d++ = *s++; }",
                   "void copy_bytes(uint8_t *d, const uint8_t *s, unsigned n) { "
                   "for (unsigned i = 0; i + 1 < n; i++) d[i] = s[i]; }"),
}


@pytest.fixture(scope="module", params=["aarch64-macho", "x86_64-elf"])
def orig(request):
    return original(TARGET, request.param)


# copy_bytes: the original is vectorized (16 to 64 bytes a trip), the recovered C's loop is not (below).
BOUNDED_CASES = [n for n in LOOP_CASES if n != "copy_bytes"]


@pytest.mark.parametrize("name", BOUNDED_CASES)
def test_correct_loop_is_bounded(orig, name):
    sig, good, _ = LOOP_CASES[name]
    r, _, fuzz_fail = prove_and_replay(orig, name, H + good, sig, {}, [], fuzz=100)
    assert r.verdict == BOUNDED, (r.verdict, r.reason)
    assert 1 <= r.bound <= equiv.DEFAULT_LOOP_BOUND and f"at most {r.bound} iteration" in r.reason
    assert "; BOUNDED:" in r.smt2
    assert not fuzz_fail, fuzz_fail
    if r.lemmas_smt2:
        # Every lemma checks, even on unrolled loops (whose width-changing rewrites are split, see lemmas()).
        n, bad = check_lemmas(r.lemmas_smt2, timeout_ms=2000)
        assert n and not bad, bad


def test_vectorized_loop_against_a_byte_loop_is_not_bounded(orig):
    """BOUNDED(K) is a claim about the original's trips (loops-redteam F1b). Where the vectorized original stays
    within K (one trip copies 16 to 64 bytes), the recovered C's byte loop runs up to a trip a byte: unrolled as
    far as the path budget allows (equiv.MAX_LOOP_PAIRS) it still stops short, so no bound is claimed (it was
    BOUNDED before, leaving out inputs the claim covered)."""
    sig, good, _ = LOOP_CASES["copy_bytes"]
    r = _pair(orig, "copy_bytes", H + good, sig, {}, []).prove()
    assert r.verdict == UNKNOWN and "loops past the loop bound" in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("name", list(LOOP_CASES))
def test_buggy_loop_gets_replayed_counterexample(orig, name):
    sig, _, bad = LOOP_CASES[name]
    r, replay_diffs, _ = prove_and_replay(orig, name, H + bad, sig, {}, [], fuzz=0)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert replay_diffs, "the counterexample did not replay concretely"


def test_simple_loop_keeps_the_full_bound(orig):
    """str_len is small enough to unroll all K = 8 times (checksum's 4x-unrolled x86 loop is not)."""
    sig, good, _ = LOOP_CASES["str_len"]
    r = _pair(orig, "str_len", H + good, sig, {}, []).prove()
    assert (r.verdict, r.bound) == (BOUNDED, equiv.DEFAULT_LOOP_BOUND), (r.verdict, r.bound)


FIXED = H + """
uint32_t sum6(const uint32_t *p) {
    uint32_t s = 0;
#pragma clang loop unroll(disable) vectorize(disable)
    for (int i = 0; i < 6; i++) s += p[i];
    return s;
}
"""


def test_loop_with_fixed_trip_count_within_bound_is_proven():
    """A loop that always ends within the bound leaves no input out: the verdict is a full PROVEN."""
    o = original(FIXED, "x86_64-elf")
    rec = H + "uint32_t sum6(const uint32_t *p) { return p[5] + p[4] + p[3] + p[2] + p[1] + p[0]; }"
    pair = _pair(o, "sum6", rec, S(4, [8]), {}, [])
    r = pair.prove()
    assert r.verdict == PROVEN and r.bound is None, (r.verdict, r.reason)
    assert pair.prove(loop_bound=0).verdict == LOOP     # loop-free mode still refuses loops


def test_emulator_memory_fault_is_not_a_counterexample():
    """Found by the first headless plugin run: Unicorn fails the original's wide vector stores with
    UC_ERR_WRITE_UNMAPPED even though every page is mapped on demand, while the recompiled byte loop
    finishes. The prover's memory has no faults, so that is never a difference. Replay now maps the page and
    resumes the access (replay.MAX_ACCESS_RESTARTS), so the run completes and the versions agree."""
    from drdoom import pipeline, replay, verify
    orig = original(TARGET, "aarch64-macho")
    sig, good, _ = LOOP_CASES["copy_bytes"]
    pair = _pair(orig, "copy_bytes", H + good, sig, {}, [])
    sc = replay.Scenario({"x0": 0x1000_0008_D0BA, "x1": 0x2A, "x2": 0x5633, "sp": 0x7000_0000_0000,
                          "x30": 0x5000_0000_0000}, lambda a: a & 0xFF, [1, 2, 3, 4])
    diffs, conclusive = pair.run(sc)
    assert not diffs and conclusive, diffs
    # Feedback for a function without callees doesn't list callee return values.
    fz = verify.FuzzReport(runs=1, failure=["x"], scenario=sc)
    text = pipeline.fuzz_feedback(pair, fz, equiv.Result(BOUNDED, bound=2))
    assert "values returned by callees" not in text


def test_slower_plain_loop_is_not_a_counterexample():
    """Found by the second headless plugin run: the vectorized original copies 60000 bytes well within
    the step budget while the recompiled byte loop runs out of steps. That is speed, not behaviour: the
    slow version gets a bigger budget before anything is reported."""
    from drdoom import replay
    orig = original(TARGET, "aarch64-macho")
    sig, good, _ = LOOP_CASES["copy_bytes"]
    pair = _pair(orig, "copy_bytes", H + good, sig, {}, [])
    sc = replay.Scenario({"x0": 0x1000_0000_0000, "x1": 0x1000_1000_0000, "x2": 60000,
                          "sp": 0x7000_0000_0000, "x30": 0x5000_0000_0000}, lambda a: a & 0xFF, [])
    diffs, conclusive = pair.run(sc)
    assert not diffs and conclusive, diffs


class _StopAfterSymex(Exception):
    pass


@pytest.mark.parametrize("name, k", [("copy_bytes", 1), ("checksum", 4), ("str_len", 8)])
def test_loop_bound_is_chosen_bottom_up(monkeypatch, name, k):
    """K is chosen by trying 1, 2, 4, 8 and stopping at the first bound that is too big (path counts only
    grow with K), so no time goes into exploring bounds above it. Top-down (8, 4, 2, 1) spent 95% of
    copy_bytes' symbolic execution on bounds it then threw away (spike/rd18/PROVER-SPEED.md). Same K."""
    from drdoom import symex
    o = original(TARGET, "x86_64-elf")
    sig, good, _ = LOOP_CASES[name]
    pair = _pair(o, name, H + good, sig, {}, [])
    runs, made = [], {}
    real_run = symex.Executor.run

    def run(self):
        try:
            paths = real_run(self)
        except symex.Unsupported:
            runs.append((self.loop_bound, self.tag, None))
            raise
        runs.append((self.loop_bound, self.tag, len(paths)))
        made[self.loop_bound, self.tag] = [id(p) for p in paths]
        return paths

    def stop(self, pa, pb):
        raise _StopAfterSymex(id(pa), id(pb))

    monkeypatch.setattr(symex.Executor, "run", run)
    monkeypatch.setattr(equiv.Differ, "parts", stop)
    with pytest.raises(_StopAfterSymex) as e:
        pair.prove()
    tried = sorted({b for b, tag, _ in runs if tag == "A"})
    too_big = [b for b in tried if b > k]
    assert len(too_big) <= 1 and max(tried) <= 2 * k, runs
    # Past the rungs, only the recovered C unrolled further, to keep K for the original (equiv._original_bound;
    # copy_bytes' byte loop against the vectorized original).
    deeper = {b for b, tag, _ in runs if tag == "B" and b not in tried}
    assert all(b > k for b in deeper), runs
    # the query is built from the original's paths of bound k
    ia, ib = e.value.args
    assert ia in made[k, "A"] and any(ib in made.get((b, "B"), ()) for b in {k} | deeper), (runs, k)
