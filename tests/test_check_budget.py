"""One CPU-time budget per check (coverage gap G17, drdoom/checkbudget.py).

Running out may only weaken a verdict: a stopped pass turns into what that pass already does at its own limit
(unknown, the bound below, a run not made), never into PROVEN or a difference.
"""

import itertools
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


def test_memory_from_env(monkeypatch):
    monkeypatch.delenv(checkbudget.MEM_ENV, raising=False)
    assert 1024 <= checkbudget.default_memory_mb() <= 4096
    assert checkbudget.memory_from_env() == checkbudget.default_memory_mb() * 2**20
    for off in ("0", "off", "none"):
        monkeypatch.setenv(checkbudget.MEM_ENV, off)
        assert checkbudget.memory_from_env() is None
    monkeypatch.setenv(checkbudget.MEM_ENV, "1500")
    assert checkbudget.memory_from_env() == 1500 * 2**20
    monkeypatch.setenv(checkbudget.MEM_ENV, "lots")
    with pytest.raises(ValueError):
        checkbudget.memory_from_env()


def test_memory_limit_stops_the_pass_it_hit_in():
    """z3's memory passing the limit counts as the running pass's time running out: that pass and the passes
    inside it are expired, the rest of the check goes on once it ends."""
    c = Clock(100.0, mem_limit=10)
    with c.slice(0.5, "unrolling"):
        c.mem_hit = len(c._deadlines)                   # what the watcher does
        with c.slice(0.5, "inner"):
            assert c.expired() and not c.whole_expired()
        assert c.expired() and "memory limit was reached" in c.text() and "during unrolling" in c.text()
    assert not c.expired() and not c.ran_out and c.mem_out == ["unrolling"] and "unrolling" not in c.cut
    with c.slice(0.5, "next"):
        assert not c.expired()
    assert c.summary()["memory_stopped"] == ["unrolling"]
    w = Clock(100.0, mem_limit=10)
    w.mem_hit = 1                                       # outside any pass: the whole check
    assert w.expired() and w.whole_expired() and w.ran_out == "check" and "memory limit" in w.text()


def test_memory_z3_already_held_stops_nothing(monkeypatch):
    """z3 keeps the memory a query used, so its count never goes back down (review of fb3cc3b: after one large
    proof every later check stopped at once, random testing too). Only growth past both the limit and what z3
    held when the check started, or when a pass last stopped for memory, stops a pass."""
    held = [500]
    monkeypatch.setattr(checkbudget, "z3_memory", lambda: held[0])
    c = Clock(100.0, mem_limit=100)
    assert c.mem_floor == 500
    assert not c.over_memory(500) and c.over_memory(501)
    with c.slice(0.5, "unrolling"):
        held[0] = 800                                   # this pass grew z3's memory past the limit
        assert c.over_memory(held[0])
        c.mem_hit = len(c._deadlines)                   # what the watcher does
    assert c.mem_floor == 800 and not c.over_memory(800) and c.over_memory(801)
    assert not c.expired()                              # the rest of the check (random testing) goes on
    small = Clock(100.0, mem_limit=1000)                # below the limit: never stopped
    assert not small.over_memory(900) and small.over_memory(1001)
    assert not Clock(100.0, mem_limit=None).over_memory(10**12)


def test_no_proof_past_the_memory_limit(orig, monkeypatch):
    """The watcher itself: with a limit z3 is always over, a check that lasts past one poll gives no proof."""
    pair = _pair(orig, "clamp", CLAMP, S(4, [4, 4, 4]), {}, [])
    real = equiv._a6_vacuous

    def slow(*a, **k):
        time.sleep(4 * checkbudget.POLL_S)
        return real(*a, **k)

    monkeypatch.setattr(equiv, "_a6_vacuous", slow)
    grows = itertools.count(10**6, 10**6)              # z3's memory, growing at every reading
    monkeypatch.setattr(checkbudget, "z3_memory", lambda: next(grows))
    clock = Clock(3600.0, mem_limit=1)
    with checkbudget.active(clock):
        r = pair.prove()
    assert r.verdict == UNKNOWN, (r.verdict, r.reason)
    assert "memory limit was reached" in r.reason
    assert clock.summary()["memory_stopped"] == ["check"]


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


# ------------------------------------------------------------------------------------------- stray interrupts

def _wait_for_an_interrupt() -> None:
    n, t = checkbudget._Watcher.interrupts, time.monotonic()
    while checkbudget._Watcher.interrupts == n and time.monotonic() - t < 10:
        time.sleep(0.05)
    assert checkbudget._Watcher.interrupts > n, "the watcher never interrupted"


def test_an_interrupt_no_solver_call_took_does_not_outlive_the_check():
    """z3 keeps an interrupt no solver call took until the next solver call (simplify meanwhile returns its input
    unchanged, and the solver call it reaches can give models outside its assertions): the next check must not
    start with one (seen on CI: a counterexample after this file's budget tests did not replay)."""
    import z3
    with checkbudget.active(spent()):
        _wait_for_an_interrupt()
    assert z3.is_bv_value(z3.simplify(z3.BitVecVal(2, 32) + 3))


def test_an_interrupt_for_a_pass_that_ended_does_not_reach_the_rest_of_the_check():
    import z3
    clock = Clock(3600.0)
    with checkbudget.active(clock):
        with clock.until(0.0, "a pass out of time"):
            _wait_for_an_interrupt()
        assert not clock.expired()
        assert z3.is_bv_value(z3.simplify(z3.BitVecVal(2, 32) + 3))


def test_a_stray_interrupt_never_gives_a_counterexample_without_a_difference():
    """Whatever an interrupt left in the solver, the counterexample shown is a model of the query: the difference
    it names is there in it."""
    import z3
    from tests.test_replay_model import CALL_H, G, H as H_ADDR, pair
    a = f"  push rbx\n{CALL_H}  mov eax, dword ptr [{G:#x}]\n  pop rbx\n  ret\n"
    b = f"  push rbx\n  mov ebx, dword ptr [{G:#x}]\n{CALL_H}  mov eax, ebx\n  pop rbx\n  ret\n"
    p = pair(a, b, S(4, []), {H_ADDR: S(0, [])})
    z3.main_ctx().interrupt()           # as if the watcher had sent one just before
    res = p.prove()
    assert res.verdict in (equiv.COUNTEREXAMPLE, UNKNOWN), (res.verdict, res.reason)
    if res.verdict == equiv.COUNTEREXAMPLE:
        assert res.counterexample.differs == ["return value"], res.counterexample.differs


# ------------------------------------------------------------------------------------------- canceled z3 calls

def _canceled(*_a, **_k):
    import z3
    expire(checkbudget.current())
    raise z3.Z3Exception(b"push canceled")


def test_a_canceled_solver_push_in_the_executor_is_out_of_time(orig, monkeypatch):
    """The budget's interrupt reaching a push between solver calls (the fresh pilot's buf_table_destroy: an
    internal error, FAILED) is the budget running out: UNKNOWN, saying so."""
    pair = _pair(orig, "clamp", CLAMP, S(4, [4, 4, 4]), {}, [])
    monkeypatch.setattr(symex.Executor, "step", _canceled)
    with checkbudget.active(Clock(3600.0)):
        r = pair.prove()
    assert r.verdict == UNKNOWN and "time budget" in r.reason, (r.verdict, r.reason)


def test_a_canceled_z3_call_anywhere_in_the_check_is_out_of_time(orig, monkeypatch):
    """After the executor too (here: choosing the counterexample to show, for a wrong C)."""
    wrong = H + "int clamp(int x, int lo, int hi) { return x; }"
    pair = _pair(orig, "clamp", wrong, S(4, [4, 4, 4]), {}, [])
    assert pair.prove().verdict == equiv.COUNTEREXAMPLE
    monkeypatch.setattr(equiv, "_friendly_model", _canceled)
    with checkbudget.active(Clock(3600.0)):
        r = pair.prove()
    assert r.verdict == UNKNOWN and "time budget" in r.reason, (r.verdict, r.reason)


def test_a_z3_error_with_time_left_is_not_hidden(orig, monkeypatch):
    import z3
    pair = _pair(orig, "clamp", CLAMP, S(4, [4, 4, 4]), {}, [])

    def broken(*_a, **_k):
        raise z3.Z3Exception(b"something else")
    monkeypatch.setattr(symex.Executor, "step", broken)
    with checkbudget.active(Clock(3600.0)):
        with pytest.raises(z3.Z3Exception):
            pair.prove()


def test_memory_reads_look_at_the_budget():
    """One load through a long chain of symbolic stores can outlast the budget by an hour (the fresh pilot's
    st_scan_dir): Memory.byte itself stops once the budget has run out, not only the executor every 64 steps."""
    import z3
    from drdoom.arch import X86_64
    inputs = symex.Inputs(X86_64, [])
    mem = symex.Memory(inputs)
    p = z3.BitVec("p", 64)
    for i in range(8):
        mem = mem.store(p + i, z3.BitVec(f"v{i}", 8), 1)
    with checkbudget.active(spent()):
        with pytest.raises(symex.OutOfTime):
            for i in range(600):
                mem.byte(z3.BitVec(f"q{i}", 64))
    for i in range(600):                # with time left nothing stops
        mem.byte(z3.BitVec(f"r{i}", 64))


def test_branch_feasibility_checks_look_at_the_budget(orig, monkeypatch):
    pair = _pair(orig, "str_len", STR_LEN, S(8, [8]), {}, [])
    real, calls = symex.Executor._feasible, []

    def late(self, *a, **k):
        calls.append(1)
        expire(checkbudget.current())
        return real(self, *a, **k)
    monkeypatch.setattr(symex.Executor, "_feasible", late)
    with checkbudget.active(Clock(3600.0)):
        r = pair.prove()
    assert calls, "the loop has branches to check"
    assert r.verdict == UNKNOWN and "time budget" in r.reason, (r.verdict, r.reason)
