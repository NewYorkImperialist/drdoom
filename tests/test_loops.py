"""Bounded loop proofs: loops are unrolled up to K, and the verdict BOUNDED states K.

The originals are spike/target.c's loop functions at -O2 (vectorized and unrolled by clang, so the two
versions' loops have different shapes); the recovered C is written differently on purpose.
"""

from pathlib import Path

import pytest

from drdoom import equiv
from drdoom.equiv import BOUNDED, COUNTEREXAMPLE, LOOP, PROVEN, check_lemmas
from drdoom.symex import Signature as S
from tests.helpers import _pair, original, prove_and_replay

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


@pytest.mark.parametrize("name", list(LOOP_CASES))
def test_correct_loop_is_bounded(orig, name):
    sig, good, _ = LOOP_CASES[name]
    r, _, fuzz_fail = prove_and_replay(orig, name, H + good, sig, {}, [], fuzz=100)
    assert r.verdict == BOUNDED, (r.verdict, r.reason)
    assert 1 <= r.bound <= equiv.DEFAULT_LOOP_BOUND and f"unrolled {r.bound} time" in r.reason
    assert "; BOUNDED:" in r.smt2
    assert not fuzz_fail, fuzz_fail
    if r.lemmas_smt2:
        # Every lemma checks, even on unrolled loops (whose width-changing rewrites are split, see lemmas()).
        n, bad = check_lemmas(r.lemmas_smt2, timeout_ms=2000)
        assert n and not bad, bad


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
    finishes. The prover's memory has no faults, so that run is inconclusive, not a difference."""
    from drdoom import pipeline, replay, verify
    orig = original(TARGET, "aarch64-macho")
    sig, good, _ = LOOP_CASES["copy_bytes"]
    pair = _pair(orig, "copy_bytes", H + good, sig, {}, [])
    sc = replay.Scenario({"x0": 0x1000_0008_D0BA, "x1": 0x2A, "x2": 0x5633, "sp": 0x7000_0000_0000,
                          "x30": 0x5000_0000_0000}, lambda a: a & 0xFF, [1, 2, 3, 4])
    diffs, conclusive = pair.run(sc)
    assert not diffs and not conclusive, diffs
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
