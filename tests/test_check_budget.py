"""One CPU-time budget per check (coverage gap G17, drdoom/checkbudget.py).

Running out may only weaken a verdict: a stopped pass turns into what that pass already does at its own limit
(unknown, the bound below, a run not made), never into PROVEN or a difference.
"""

import time

import pytest

from drdoom import checkbudget, equiv, pipeline, symex
from drdoom.checkbudget import Clock
from drdoom.equiv import BOUNDED, PROVEN, UNKNOWN
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

H = "#include <stdint.h>\n#include <stddef.h>\n"
SRC = H + """
int clamp(int x, int lo, int hi) { return x < lo ? lo : x > hi ? hi : x; }
size_t str_len(const char *s) { const char *p = s; while (*p) p++; return (size_t)(p - s); }
"""
CLAMP = H + "int clamp(int x, int lo, int hi) { if (x < lo) return lo; if (x > hi) return hi; return x; }"
STR_LEN = H + "size_t str_len(const char *s) { size_t n = 0; while (s[n]) n++; return n; }"


def spent() -> Clock:
    """A clock whose whole budget is already used up."""
    return Clock(1.0, t0=time.process_time() - 10)


def expire(clock: Clock) -> None:
    """Move every deadline of `clock` (the whole budget's and its slices') into the past."""
    clock.t0 -= 1e6
    clock._deadlines[:] = [(0.0, w) for _, w in clock._deadlines]


@pytest.fixture(scope="module")
def orig():
    return original(SRC, "x86_64-elf")


# ------------------------------------------------------------------------------------------- the clock

def test_budget_from_env(monkeypatch):
    monkeypatch.delenv(checkbudget.ENV, raising=False)
    assert checkbudget.budget_from_env() == checkbudget.DEFAULT_S
    for off in ("0", "off", "none"):
        monkeypatch.setenv(checkbudget.ENV, off)
        assert checkbudget.budget_from_env() is None
    monkeypatch.setenv(checkbudget.ENV, "12.5")
    assert checkbudget.budget_from_env() == 12.5
    monkeypatch.setenv(checkbudget.ENV, "soon")
    with pytest.raises(ValueError):
        checkbudget.budget_from_env()


def test_unlimited_clock_never_runs_out():
    c = Clock(None)
    assert not c.expired() and not c.whole_expired() and c.left() == float("inf")
    with c.slice(0.1, "a pass"), c.keep(5, "another"):
        assert not c.expired()
    assert checkbudget.current().limit is None          # no check running: unlimited
    assert checkbudget.rlimit(1000) == 1000


def test_slices_end_before_the_whole_budget():
    c = Clock(100.0)
    with c.slice(0.5, "half"):
        assert c.left() <= 50.0 + 0.5 and c._what() == "half"
        expire_slice = c._deadlines[-1][0]
        c._deadlines[-1] = (time.process_time() - 1, "half")
        assert c.expired() and not c.whole_expired()
        assert "stopped to keep time for the rest of the check" in c.text()
        c._deadlines[-1] = (expire_slice, "half")
    assert "half" not in c.cut and not c.expired()
    with c.keep(40.0, "keep"):
        assert c.left() <= 60.0 + 0.5
    s = spent()
    assert s.expired() and s.whole_expired() and "ran out (1 CPU seconds" in s.text()
    assert s.ran_out == "check"


def test_a_spent_budget_starves_new_solvers():
    with checkbudget.active(spent()):
        assert checkbudget.rlimit(10**9) == 1
    assert checkbudget.rlimit(10**9) == 10**9


# ------------------------------------------------------------------------------------------- the prover

def test_no_proof_without_time(orig):
    pair = _pair(orig, "clamp", CLAMP, S(4, [4, 4, 4]), {}, [])
    assert pair.prove().verdict == PROVEN
    with checkbudget.active(spent()):
        r = pair.prove()
    assert r.verdict == UNKNOWN, (r.verdict, r.reason)
    assert "time budget" in r.reason


def test_side_checks_cut_short_are_no_proof(orig, monkeypatch):
    """The budget running out after the main query answered unsat (in the checks a proof also needs, which may
    read an interrupted solver's unknown either way) leaves no proof."""
    pair = _pair(orig, "clamp", CLAMP, S(4, [4, 4, 4]), {}, [])
    real = equiv._a6_vacuous

    def late(*a, **k):
        expire(checkbudget.current())
        return real(*a, **k)

    monkeypatch.setattr(equiv, "_a6_vacuous", late)
    with checkbudget.active(Clock(3600.0)):
        r = pair.prove()
    assert r.verdict == UNKNOWN, (r.verdict, r.reason)
    assert "side checks were not finished" in r.reason


def test_a_higher_bound_out_of_time_keeps_the_bound_below(orig, monkeypatch):
    pair = _pair(orig, "str_len", STR_LEN, S(8, [8]), {}, [])
    full = pair.prove()
    assert full.verdict == BOUNDED and full.bound > 1, (full.verdict, full.reason)
    real = symex.Executor.run

    def run(self, *a, **k):
        if self.loop_bound == full.bound:
            raise symex.OutOfTime("test: no time for this bound")
        return real(self, *a, **k)

    monkeypatch.setattr(symex.Executor, "run", run)
    with checkbudget.active(Clock(3600.0)):
        r = pair.prove()
    assert r.verdict in (BOUNDED, UNKNOWN), (r.verdict, r.reason)
    if r.verdict == BOUNDED:
        assert r.bound < full.bound
        assert f"K={full.bound} not explored" in r.budget_note


def test_out_of_time_at_the_smallest_bound_is_unknown(orig, monkeypatch):
    pair = _pair(orig, "str_len", STR_LEN, S(8, [8]), {}, [])

    def run(self, *a, **k):
        raise symex.OutOfTime("test: no time at all")

    monkeypatch.setattr(symex.Executor, "run", run)
    r = pair.prove()
    assert r.verdict == UNKNOWN and "no time at all" in r.reason, (r.verdict, r.reason)


# ------------------------------------------------------------------------------------------- random testing

def test_random_testing_stops_and_says_so(orig):
    pair = _pair(orig, "clamp", CLAMP, S(4, [4, 4, 4]), {}, [])
    with checkbudget.active(spent()):
        rep = pair.fuzz(50, seed="g17")
    assert rep.runs == 0 and not rep.failure and rep.planned == 50
    text = pipeline.runs_agree_text(rep)
    assert "the check's time budget stopped random testing after 0 of 50 runs" in text
    assert "agree" not in text
    assert rep.to_dict()["planned"] == 50


def test_unlimited_random_testing_is_unchanged(orig):
    pair = _pair(orig, "clamp", CLAMP, S(4, [4, 4, 4]), {}, [])
    rep = pair.fuzz(30, seed="g17")
    assert rep.runs == 30 and rep.planned == 0 and rep.ok
    assert "stopped" not in pipeline.runs_agree_text(rep)


def test_a_run_stopped_by_the_budget_says_nothing(orig, monkeypatch):
    """A run the budget stops inside the emulator is inconclusive (LIMIT_BUDGET), never a difference, and is not
    counted as running out of steps."""
    pair = _pair(orig, "str_len", STR_LEN, S(8, [8]), {}, [])
    from drdoom import replay
    import random
    sc = replay.random_scenario(orig.arch, random.Random(1))
    with checkbudget.active(spent()):
        diffs, ra, rb = pair._run(sc)
    for r in (ra, rb):
        if r.emulator_limit is not None:
            assert r.limit_kind == replay.LIMIT_BUDGET and not r.out_of_steps
    assert diffs == [] or replay.inconclusive_reason(ra, rb) is None


def test_options_take_the_budget_from_the_environment(monkeypatch):
    monkeypatch.setenv(checkbudget.ENV, "off")
    assert pipeline.Options().check_budget_s is None
    monkeypatch.setenv(checkbudget.ENV, "42")
    assert pipeline.Options().check_budget_s == 42.0
    assert pipeline.test_reserve(None) == 0.0
    assert pipeline.test_reserve(900.0) == 225.0
    assert pipeline.test_reserve(40.0) == 20.0
