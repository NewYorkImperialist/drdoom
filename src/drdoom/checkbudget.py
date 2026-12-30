"""One processor-time budget per check (coverage gap G17).

A check (pipeline.check_candidate: prove under policy U3, then random testing) gets `seconds` of this process's
CPU time in all, shared by every pass: each rung of loop unrolling, the recovered C unrolled further, the main
query and its per-pair split, the side checks, every prove_u3 pass, the tail-call target checks (borrow_ni) and
random testing. Process CPU time, not the wall clock, so another program loading the machine does not shorten
it (the pilot's runaways were measured on a starved machine).

Running out never makes a verdict: it only turns the pass it stops into what that pass already does when its
own limit is reached. A solver call becomes `unknown` (z3 is interrupted, or a solver made after the budget ran
out gets a work budget of 1 unit), an executor run raises symex.OutOfTime (an Unsupported), a random-testing run
not yet made is not made. Every caller already handles those conservatively: unknown never proves, an
unfinished unrolling falls back to the bound below it (BOUNDED states the K it holds for), and a fuzz run that
did not happen is not counted. So the budget can only weaken a verdict, never strengthen one.

The budget is split so the cheap and likely useful passes come first and are not starved by speculative ones:
random testing keeps a reserve (TEST_SHARE of the budget) that the prover cannot spend; inside the prover a
higher loop bound is only explored with what is left after keeping QUERY_SHARE for the query of the bound
already reached (Clock.slice).

DRDOOM_CHECK_BUDGET: CPU seconds per check (default DEFAULT_S); 0 or "off": no limit.

The same watcher keeps z3's memory within a limit (MEM_ENV, default default_memory_mb()): a proof that would need
more (the Ascon permutation's twelve unrolled rounds took 8.7 GB on an 8 GB laptop) is stopped like a pass whose
time ran out, at the pass it was in, so the verdict falls back as above (a smaller loop bound, else no proof and
random testing) instead of the machine running out of memory or the kernel killing drdoom. Only z3's own memory
is counted (Z3_get_estimated_alloc_size), and only while a check with a time budget runs. z3 keeps the memory a
query used for later queries, so that count never goes back down: a check is stopped only when the count grows
past the limit and past what it was when the check started or a pass was last stopped for memory (Clock.mem_floor).
Otherwise one large proof would stop every later check in the process at once, random testing included.
"""

from __future__ import annotations

import contextlib
import os
import threading
import time
from dataclasses import dataclass, field

ENV = "DRDOOM_CHECK_BUDGET"
DEFAULT_S = 900.0               # CPU seconds per check
TEST_SHARE = 0.25               # of the budget, kept for random testing
MIN_TEST_S = 60.0               # but at least this much (when the budget allows)
QUERY_SHARE = 0.5               # of what is left, kept for the query when a higher loop bound is explored
POLL_S = 0.2                    # how often the watcher looks at the clock during a long solver call
MEM_ENV = "DRDOOM_PROVER_MEMORY"


def budget_from_env(default: float = DEFAULT_S) -> float | None:
    """CPU seconds from $DRDOOM_CHECK_BUDGET (None: no limit)."""
    raw = os.environ.get(ENV, "").strip().lower()
    if not raw:
        return default
    if raw in ("0", "off", "none", "unlimited"):
        return None
    try:
        v = float(raw)
    except ValueError:
        raise ValueError(f"{ENV}={raw!r} is not a number of CPU seconds (or 'off')") from None
    return None if v <= 0 else v


def default_memory_mb() -> int:
    """A quarter of the machine's memory, between 1 and 4 GB."""
    try:
        total = os.sysconf("SC_PAGE_SIZE") * os.sysconf("SC_PHYS_PAGES") // 2**20
    except (AttributeError, OSError, ValueError):
        total = 8192
    return int(min(4096, max(1024, total // 4)))


def memory_from_env() -> int | None:
    """z3's memory limit in bytes from $DRDOOM_PROVER_MEMORY (megabytes; None: no limit)."""
    raw = os.environ.get(MEM_ENV, "").strip().lower()
    if not raw:
        return default_memory_mb() * 2**20
    if raw in ("0", "off", "none", "unlimited"):
        return None
    try:
        v = float(raw)
    except ValueError:
        raise ValueError(f"{MEM_ENV}={raw!r} is not a number of megabytes (or 'off')") from None
    return None if v <= 0 else int(v * 2**20)


def z3_memory() -> int:
    """Bytes z3 has allocated now, in this process (0 before z3 is loaded)."""
    import sys
    z3 = sys.modules.get("z3")
    if z3 is None:
        return 0
    try:
        return int(z3.Z3_get_estimated_alloc_size())
    except Exception:  # noqa: BLE001 - an old z3 without it: no memory limit
        return 0


@dataclass
class Clock:
    """The budget of one check. `limit` in CPU seconds (None: unlimited, a clock that never runs out)."""
    limit: float | None
    t0: float = field(default_factory=time.process_time)
    _deadlines: list = field(default_factory=list)     # stack: [(deadline, what)], innermost last
    ran_out: str = ""               # the pass the budget ran out in (first time), "" if it never did
    cut: list = field(default_factory=list)            # passes a slice stopped (the check went on with less)
    spent: dict = field(default_factory=dict)          # pass -> CPU seconds
    emulator: object = None         # the Unicorn engine running for this check now (replay.execute), or None
    mem_limit: int | None = field(default_factory=memory_from_env)    # bytes of z3 memory (None: no limit)
    # Set by the watcher when z3's memory passed mem_limit: the number of deadlines in force then. Every pass at
    # that depth or deeper counts as out of time (expired), until the pass it hit in ends (Clock.until).
    mem_hit: int = 0
    mem_out: list = field(default_factory=list)        # passes stopped for memory, in order
    # z3's memory when the check started, raised to its memory when a pass stopped for memory ends: z3 reuses
    # that memory, so only growth past it (and past mem_limit) stops a pass (over_memory).
    mem_floor: int = field(default_factory=lambda: z3_memory())

    def __post_init__(self):
        self._deadlines = [(self.t0 + self.limit, "check")] if self.limit is not None else []

    # -- reading
    def used(self) -> float:
        return time.process_time() - self.t0

    def deadline(self) -> float | None:
        return min(d for d, _ in self._deadlines) if self._deadlines else None

    def left(self) -> float:
        d = self.deadline()
        return float("inf") if d is None else d - time.process_time()

    def over_memory(self, mem: int) -> bool:
        """z3's memory `mem` is past the limit, and past what z3 already held (mem_floor)."""
        return self.mem_limit is not None and mem > max(self.mem_limit, self.mem_floor)

    def mem_stopped(self) -> bool:
        """z3's memory passed the limit during the pass now running (or one it is part of)."""
        return bool(self.mem_hit) and len(self._deadlines) >= self.mem_hit

    def expired(self) -> bool:
        if self.mem_stopped():
            if not self.ran_out and self.whole_expired():
                self.ran_out = self._what()
            return True
        d = self.deadline()
        if d is None or time.process_time() < d:
            return False
        if not self.ran_out and self.whole_expired():
            self.ran_out = self._what()
        return True

    def whole_expired(self) -> bool:
        """The whole check's budget (not just a slice) is used up (and then `ran_out` says so: the watcher may
        not have seen it yet when a check ends right after its deadline)."""
        if self.limit is None:
            return False
        if self.mem_hit == 1 and self.mem_stopped():
            if not self.ran_out:
                self.ran_out = "check"
            return True
        if self.used() < self.limit:
            return False
        if not self.ran_out:
            self.ran_out = self._what()
        return True

    def _what(self) -> str:
        d = self.deadline()
        return next((w for dd, w in reversed(self._deadlines) if dd == d), "check")

    def text(self) -> str:
        """Why a pass stopped, for verdict reasons."""
        what = self.ran_out or self._what()
        if self.mem_stopped():
            where = "" if what == "check" else f", during {what}"
            return (f"the prover's memory limit was reached ({self.mem_limit // 2**20} MB of z3 memory{where}; "
                    f"{MEM_ENV} raises it)")
        if self.whole_expired():
            where = "" if what == "check" else f", during {what}"
            return (f"the check's time budget ran out ({self.limit:g} CPU seconds{where}; {ENV} raises it); "
                    "this depends on the machine's speed")
        return (f"{what} stopped to keep time for the rest of the check (budget {self.limit:g} CPU seconds; "
                f"{ENV} raises it)")

    # -- slicing
    @contextlib.contextmanager
    def until(self, deadline: float, what: str):
        """Run a pass with a deadline of its own (absolute process time), never past the enclosing one."""
        if self.limit is None:
            yield self
            return
        self._deadlines.append((deadline, what))
        t, fired = time.process_time(), _Watcher.interrupts
        try:
            yield self
        finally:
            with _Watcher.firing:
                stopped_for_memory = self.mem_stopped() and len(self._deadlines) == self.mem_hit
                self._deadlines.pop()
                if stopped_for_memory:
                    self.mem_hit = 0        # the pass it hit in is over: the rest of the check goes on
                    self.mem_floor = max(self.mem_floor, z3_memory())    # z3 keeps it: only growth counts
                    if what not in self.mem_out:
                        self.mem_out.append(what)
            self.spent[what] = round(self.spent.get(what, 0.0) + time.process_time() - t, 2)
            if time.process_time() >= deadline and what not in self.cut and what not in self.mem_out:
                self.cut.append(what)
            if _Watcher.interrupts != fired:
                clear_pending()         # the rest of the check runs with time left: no interrupt meant for this pass

    def slice(self, share: float, what: str):
        """A pass that may use `share` of what is left now."""
        left = self.left()
        if left == float("inf"):
            return self.until(float("inf"), what)
        return self.until(time.process_time() + max(0.0, left) * share, what)

    def keep(self, reserve: float, what: str):
        """A pass that may use all that is left now except `reserve` seconds."""
        left = self.left()
        if left == float("inf"):
            return self.until(float("inf"), what)
        return self.until(time.process_time() + max(0.0, left - reserve), what)

    def summary(self) -> dict:
        return {"limit_s": self.limit, "used_s": round(self.used(), 1), "ran_out": self.ran_out or None,
                "cut": list(self.cut), "spent_s": dict(self.spent),
                "memory_mb": self.mem_limit // 2**20 if self.mem_limit else None,
                "memory_stopped": list(self.mem_out) + (["check"] if self.mem_hit == 1 else [])}


_UNLIMITED = Clock(None)
_local = threading.local()


def current() -> Clock:
    return getattr(_local, "clock", None) or _UNLIMITED


@contextlib.contextmanager
def active(clock: Clock):
    """Make `clock` the current check's clock on this thread (and start the watcher that interrupts z3)."""
    prev = getattr(_local, "clock", None)
    clear_pending()
    _local.clock = clock
    if clock.limit is not None:
        _Watcher.ensure()
        _Watcher.clocks[threading.get_ident()] = clock
    try:
        yield clock
    finally:
        with _Watcher.firing:
            _Watcher.clocks.pop(threading.get_ident(), None)
            _local.clock = prev
            if prev is not None and prev.limit is not None:
                _Watcher.clocks[threading.get_ident()] = prev
        clear_pending()


def clear_pending() -> None:
    """Clear an interrupt the watcher sent that no solver call took. z3 keeps it in the main context until the
    next solver call, and until then simplify returns its input unchanged; the solver call it then reaches can be
    left giving models that do not satisfy its assertions (a counterexample's model, ruined for a later check:
    seen on CI after a test whose budget ran out). A throwaway solver call takes it instead. Only when the watcher
    has interrupted since the last clearing, so z3 is loaded."""
    with _Watcher.firing:
        if _Watcher.interrupts == _Watcher.cleared:
            return
        import z3
        z3.Solver().check()
        _Watcher.cleared = _Watcher.interrupts


def rlimit(requested: int) -> int:
    """A solver's work budget: `requested`, or 1 unit once the current check's budget is used up (the check
    then answers unknown at once instead of running until the watcher interrupts it)."""
    return 1 if current().expired() else requested


class _Watcher:
    """Interrupts z3 (the main context) when a running check's clock passes its deadline: the solver call in
    progress then returns unknown ("interrupted"). Process CPU time is read from this thread; z3 releases the
    GIL while it works, so the check thread's time keeps counting."""
    clocks: dict[int, Clock] = {}
    _thread: threading.Thread | None = None
    _lock = threading.Lock()
    # Held while interrupting and while a check or a pass ends (active, Clock.until): an interrupt is only sent for
    # a deadline still in force, never for one that ended a moment ago.
    firing = threading.Lock()
    interrupts = 0
    cleared = 0                     # `interrupts` when clear_pending last cleared

    @classmethod
    def ensure(cls) -> None:
        with cls._lock:
            if cls._thread is None or not cls._thread.is_alive():
                cls._thread = threading.Thread(target=cls._run, name="drdoom-check-budget", daemon=True)
                cls._thread.start()

    @classmethod
    def _run(cls) -> None:
        import z3
        while True:
            time.sleep(POLL_S)
            with cls.firing:
                mem = None
                for c in list(cls.clocks.values()):
                    if c.mem_limit is not None and not c.mem_hit and c._deadlines:
                        mem = z3_memory() if mem is None else mem
                        if c.over_memory(mem):
                            c.mem_hit = len(c._deadlines)
                    d = c.deadline()
                    if not c.mem_stopped() and (d is None or time.process_time() < d):
                        continue
                    if not c.ran_out and c.whole_expired():
                        c.ran_out = c._what()
                    try:
                        z3.main_ctx().interrupt()
                        cls.interrupts += 1
                    except Exception:  # noqa: BLE001 - nothing running, or z3 not loaded
                        pass
                    mu = c.emulator
                    if mu is not None and c.whole_expired():
                        try:
                            mu.emu_stop()       # replay.execute marks the run LIMIT_BUDGET (inconclusive)
                        except Exception:  # noqa: BLE001 - the run just ended
                            pass
