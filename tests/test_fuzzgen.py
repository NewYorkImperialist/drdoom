"""drdoom.fuzzgen: input shapes, mined constants, the fuzz() drop-in, and the TESTED rule (x86_64-elf builds)."""

import random
from types import SimpleNamespace

import pytest

from drdoom import fuzzgen, replay, verify
from drdoom.arch import X86_64
from drdoom.equiv import STACK_HI, STACK_LO
from drdoom.symex import Signature
from tests.helpers import _pair, original

TARGET = "x86_64-elf"
H = "#include <stdint.h>\n#include <stddef.h>\n"


def _shaper(arg_bytes, seed=1, constants=()):
    fake = SimpleNamespace(arch=X86_64, sig=Signature(8, list(arg_bytes)))
    return fuzzgen.InputShaper(fake, random.Random(seed), list(constants))


def _build(orig_c, rec_c, func, sig, callee_sigs=None):
    orig = original(orig_c, TARGET)
    return _pair(orig, func, H + rec_c, sig, callee_sigs or {}, [])


# ------------------------------------------------------------------------------ generator (no compiler)

def test_generation_is_deterministic():
    a, b = _shaper([4, 8, 4], seed=7), _shaper([4, 8, 4], seed=7)
    assert [s.regs for s in (a.fresh() for _ in range(30))] == [s.regs for s in (b.fresh() for _ in range(30))]
    assert [s.regs for s in (_shaper([4], seed=8).fresh() for _ in range(5))] != \
           [s.regs for s in (_shaper([4], seed=9).fresh() for _ in range(5))]


def test_inputs_stay_inside_the_prover_assumptions():
    sh = _shaper([8, 8, 8, 4, 4, 8])
    for _ in range(500):
        spec = sh.fresh()
        sp = spec.regs["RSP"]
        assert sp % 16 == X86_64.sp_mod_at_entry and STACK_LO <= sp < STACK_HI
        assert spec.regs["DF"] == 0
        for name in X86_64.arg_regs:
            assert not sp - replay.STACK_MAX <= spec.regs[name] < sp + 8     # no argument into the stack window
        assert all(0 <= v < 2**64 for v in spec.regs.values())


def test_small_lengths_and_boundaries_are_common():
    sh = _shaper([4])
    vals = [sh.fresh().regs["RDI"] & 0xFFFFFFFF for _ in range(600)]
    assert sum(v < 20 for v in vals) > 100                       # small counts
    assert {0, 1, 0xFFFFFFFF, 0x80000000, 0x7FFFFFFF} <= set(vals)


def test_narrow_arguments_get_unspecified_upper_bits():
    sh = _shaper([4, 1])
    seen = {"garbage": False, "signext": False, "zero": False}
    for _ in range(300):
        v = sh.fresh().regs["RDI"]
        hi = v >> 32
        seen["garbage"] |= hi not in (0, 0xFFFFFFFF)
        seen["signext"] |= hi == 0xFFFFFFFF
        seen["zero"] |= hi == 0
    assert all(seen.values())


def test_pointer_shapes_and_deliberate_overlap():
    sh = _shaper([8, 8])
    specs = [sh.fresh() for _ in range(800)]
    ptrs = [s.regs["RDI"] for s in specs if s.regs["RDI"] >= replay.HEAP]
    assert any(p % 16 == 0 for p in ptrs) and any(p % 16 != 0 for p in ptrs)
    assert any(0 < (-p) % replay.PAGE <= 32 for p in ptrs)       # buffer ends at a page edge
    args = X86_64.arg_regs

    def overlapping(s, exact=False):
        v = [s.regs[r] for r in args if s.regs[r] >= replay.HEAP]
        return any((a == b if exact else abs(a - b) <= 16) for i, a in enumerate(v) for b in v[i + 1:])
    assert sum(overlapping(s) for s in specs) > 30                # overlapping / adjacent buffers
    assert any(overlapping(s, exact=True) for s in specs)


def test_mined_constants_are_used_as_values():
    sh = _shaper([4, 4], constants=[1000, 999, 1001, 2**64 - 1000])
    hits = sum(sh.fresh().regs["RDI"] & 0xFFFFFFFF in (1000, 999, 1001) for _ in range(800))
    assert hits > 20


def test_shrunk_makes_large_arguments_small_and_keeps_the_rest():
    sh = _shaper([4, 8, 8])
    spec = fuzzgen.Spec(dict(sh.fresh().regs), 5, "random", [1, 2, 3, 4], [0] * 4)
    spec.regs.update(RDI=0x7FFF0000, RSI=0x123456789, RDX=replay.HEAP + 40)
    small = sh.shrunk(spec)
    assert small is not None and small.origin.endswith("+shrunk")
    assert small.regs["RDI"] & 0xFFFFFFFF <= 255 and small.regs["RSI"] <= 64
    assert small.regs["RDX"] == replay.HEAP + 40 and small.mem_seed == 5 and small.calls == [1, 2, 3, 4]
    assert sh.shrunk(small) is None                               # nothing left to shrink


def test_scenario_keeps_the_return_address_and_is_a_pure_function_of_the_spec():
    sh = _shaper([8])
    spec = sh.fresh()
    a, b = fuzzgen.to_scenario(X86_64, spec), fuzzgen.to_scenario(X86_64, spec)
    sp = spec.regs["RSP"]
    ret = bytes(a.mem(sp + i) for i in range(8))
    assert ret == bytes(b.mem(sp + i) for i in range(8))
    assert 0x5000_0000_0000 <= int.from_bytes(ret, "little") < 0x5000_0001_0000
    assert all(a.mem(x) == b.mem(x) for x in range(replay.HEAP, replay.HEAP + 3000, 7))
    assert len(a.call_results) >= 4 and len(a.call_results_hi) >= 4


@pytest.mark.parametrize("style", fuzzgen.MEM_STYLES)
def test_memory_styles(style):
    mem = fuzzgen._memory(3, style, [0x41])
    data = [mem(replay.HEAP + i) for i in range(4096)]
    assert all(0 <= b < 256 for b in data)
    assert data == [mem(replay.HEAP + i) for i in range(4096)]
    if style == "zero":
        assert set(data) == {0}
    if style == "sparse":
        assert data.count(0) > 3000


# ------------------------------------------------------------------------------ TESTED rule

def _rep(runs, conclusive, fail=False):
    return verify.FuzzReport(runs=runs, conclusive=conclusive, failure=["x"] if fail else [])


def test_tested_label_thresholds():
    assert fuzzgen.tested_label(_rep(200, 200)) == "TESTED"
    assert fuzzgen.tested_label(_rep(200, 50)) == "TESTED"
    assert fuzzgen.tested_label(_rep(200, 49)) == "TESTED (weak)"
    assert fuzzgen.tested_label(_rep(500, 1)) == "TESTED (weak)"
    assert fuzzgen.tested_label(_rep(200, 0)) == "UNTESTED"
    assert fuzzgen.tested_label(_rep(30, 12, fail=True)) == "COUNTEREXAMPLE"


def test_tested_label_threshold_is_a_parameter():
    assert fuzzgen.tested_label(_rep(200, 20), min_conclusive=20) == "TESTED"
    assert fuzzgen.tested_label(_rep(200, 20), min_conclusive=21) == "TESTED (weak)"
    assert fuzzgen.tested_label(_rep(10, 10)) == "TESTED (weak)"        # asked for fewer runs than the minimum
    assert fuzzgen.tested_label(_rep(10, 10), min_conclusive=5) == "TESTED"


# ------------------------------------------------------------------------------ with a compiler

BUMP = "int bump(int v, int by) { return v + by; }\n"
BUMP_BAD = "int bump(int v, int by) { return v + by - (by == 1000); }\n"
BUMP_SIG = Signature(4, [4, 4])


@pytest.fixture(scope="module")
def bump_pair():
    return _build(BUMP, BUMP, "bump", BUMP_SIG)


@pytest.fixture(scope="module")
def bump_bad_pair():
    return _build(BUMP, BUMP_BAD, "bump", BUMP_SIG)


def test_mined_constants_come_from_both_versions(bump_bad_pair, bump_pair):
    assert {1000, 999, 1001} <= set(fuzzgen.harvest_constants(bump_bad_pair))
    assert 1000 not in fuzzgen.harvest_constants(bump_pair)


def test_fuzz_is_a_drop_in_for_pair_fuzz(bump_pair):
    rep = fuzzgen.fuzz(bump_pair, 30, seed="t")
    assert isinstance(rep, verify.FuzzReport) and rep.ok
    assert rep.runs == 30 and rep.conclusive == 30 and rep.failing_run is None
    assert set(rep.to_dict()) == set(bump_pair.fuzz(2, seed="t").to_dict())
    again = fuzzgen.fuzz(bump_pair, 30, seed="t")
    assert (again.runs, again.conclusive) == (rep.runs, rep.conclusive)


def test_fuzz_finds_a_constant_bug_the_plain_fuzzer_misses(bump_bad_pair):
    rep = fuzzgen.fuzz(bump_bad_pair, 200, seed="rd:bump")
    assert not rep.ok and rep.failing_run is not None and rep.scenario is not None
    assert "return value" in rep.failure[0]
    # the failing scenario reproduces on the production runner, twice
    d1 = bump_bad_pair.run(rep.scenario)[0]
    assert d1 and d1 == bump_bad_pair.run(rep.scenario)[0]
    assert fuzzgen.tested_label(rep) == "COUNTEREXAMPLE"


def test_fuzz_stops_at_the_first_failure_and_reports_its_run(bump_bad_pair):
    rep, stats = fuzzgen.fuzz_detailed(bump_bad_pair, 200, seed="rd:bump")
    assert rep.runs == rep.failing_run + 1 and stats.failing_origin in ("shaped", "shaped+shrunk")
    assert stats.constants > 0 and stats.seconds > 0


def test_generate_yields_runnable_scenarios(bump_pair):
    gen = fuzzgen.generate(bump_pair, "g")
    for _ in range(5):
        sc = next(gen)
        diffs, conclusive = bump_pair.run(sc)
        assert diffs == [] and conclusive


COPY = "void copy_bytes(uint8_t *d, const uint8_t *s, unsigned n) { for (unsigned i = 0; i < n; i++) d[i] = s[i]; }\n"
COPY_SIG = Signature(0, [8, 8, 4])


def test_scanning_loops_get_mostly_conclusive_runs():
    pair = _build(H + COPY, COPY, "copy_bytes", COPY_SIG)
    rep = fuzzgen.fuzz(pair, 60, seed="copy")
    assert rep.ok
    assert rep.conclusive >= 30            # the plain generator is conclusive on about a quarter of these


def test_shrunk_retry_runs_after_an_inconclusive_input():
    # n is almost always huge under the plain generator; here a loop that never ends for n > 100000 makes
    # both versions run out of steps, so the shaped generator must fall back to small inputs
    src = "unsigned spin(unsigned n) { unsigned a = 0; for (unsigned i = 0; i < n; i++) a += i ^ (a >> 3); return a; }\n"
    pair = _build(H + src, src, "spin", Signature(4, [4]))
    rep, stats = fuzzgen.fuzz_detailed(pair, 40, seed="spin")
    assert rep.ok and rep.conclusive >= 20


def test_wall_clock_cap_stops_early_without_a_failure(bump_pair):
    rep, stats = fuzzgen.fuzz_detailed(bump_pair, 200, seed="cap", max_seconds=0.0)
    assert rep.ok and rep.runs == 1 and stats.timed_out
    rep = fuzzgen.fuzz(bump_pair, 5, seed="cap", max_seconds=60)
    assert rep.runs == 5
