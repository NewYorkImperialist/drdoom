"""Prove one recovered function equal to the original, and check the verdict concretely.

`Pair` holds the two versions of one function (original bytes in the original image, recompiled bytes
in their own image) and does the three things the pipeline needs:

  * `prove()`: the SMT equivalence check (`equiv.check`);
  * `replay(cx)`: run a counterexample on both versions in Unicorn and report the concrete difference;
  * `fuzz(n)`: run both versions on random inputs. After PROVEN this cross-checks the prover (a
    difference is a prover bug); after UNKNOWN/UNSUPPORTED/LOOP it is differential testing.

Both concrete runs see the same initial memory, as in the prover: the read-only segments of both images
are mapped in both runs, the `fixed` ranges (read-only data, which the prover states as facts, and
executable segments) keep the files' bytes, and every other byte the code reads before writing it
(globals, heap, stack) comes from the scenario, like the prover's free initial memory.
"""

from __future__ import annotations

import random
from dataclasses import dataclass, field

from drdoom import binfmt, build, equiv, replay
from drdoom.arch import Arch
from drdoom.symex import Signature


@dataclass
class FuzzReport:
    runs: int = 0
    conclusive: int = 0                         # runs that say something (replay.conclusive)
    failure: list[str] = field(default_factory=list)   # the first difference found, if any
    failing_run: int | None = None
    scenario: replay.Scenario | None = field(default=None, repr=False)   # the failing run's inputs

    @property
    def ok(self) -> bool:
        return not self.failure

    def to_dict(self) -> dict:
        return {"runs": self.runs, "conclusive": self.conclusive, "failure": self.failure or None}


RETRY_STEPS = 64 * 200_000      # steps for the slower version when only one returned in the normal budget


class Pair:
    def __init__(self, original: binfmt.Image, entry: int, code: bytes, rec: build.Recompiled,
                 sig: Signature, callee_sigs: dict[int, Signature], name: str = ""):
        self.original = original
        self.arch: Arch = original.arch
        self.entry = entry
        self.code = code
        self.rec = rec
        self.sig = sig
        self.callee_sigs = dict(callee_sigs)
        self.callees = set(self.callee_sigs)
        self.name = name or f"sub_{entry:x}"
        images = (original, rec.image)
        self.segments = [(s.addr, s.data) for im in images for s in im.segments if not s.writable]
        self.fixed = ([(a, a + len(d)) for im in images for a, d in im.rodata]
                      + [(s.addr, s.addr + len(s.data)) for im in images for s in im.segments if s.executable])
        self.code_ranges = [(entry, entry + len(code)), (rec.base, rec.base + len(rec.code))]
        # Where a store crashes on hardware: read-only data, and every segment that isn't writable while the
        # code runs (code, __DATA_CONST, RELRO), including slots whose loaded value is unknown.
        self.readonly = ([(a, a + len(d)) for im in images for a, d in im.rodata if d]
                         + [(s.addr, s.addr + len(s.data)) for im in images for s in im.segments
                            if not s.writable])

    def prove(self, timeout_ms: int | None = None, loop_bound: int = equiv.DEFAULT_LOOP_BOUND,
              rlimit: int = equiv.MAIN_RLIMIT) -> equiv.Result:
        """timeout_ms: wall-clock backstop only; rlimit: the final query's work budget (equiv.check)."""
        return equiv.check(
            self.arch,
            equiv.Version(self.code, self.entry, f"original {self.name}"),
            equiv.Version(self.rec.code, self.rec.base, f"recovered {self.name}"),
            self.sig, self.callee_sigs,
            rodata=binfmt.merged_rodata(self.original, self.rec.image),
            timeout_ms=timeout_ms, loop_bound=loop_bound, readonly=self.readonly, rlimit=rlimit,
        )

    def run(self, sc: replay.Scenario) -> tuple[list[str], bool]:
        """(differences, conclusive) for one scenario; inconclusive = both versions faulted, or the
        emulator couldn't model memory one of them touched (replay.conclusive)."""
        kw = dict(protect=self.code_ranges, fixed=self.fixed, readonly=self.readonly)
        ra = replay.execute(self.arch, self.segments, self.entry, sc, self.callee_sigs, self.callees, **kw)
        rb = replay.execute(self.arch, self.segments, self.rec.base, sc, self.callee_sigs, self.callees, **kw)
        # One version returned and the other ran out of steps: often only a speed difference (a
        # vectorized original against a plain loop). Give the slow one far more steps before calling it a
        # difference; one that still doesn't return is reported (it may never terminate).
        if ra.out_of_steps != rb.out_of_steps and (ra.error is None or rb.error is None):
            budget = dict(kw, max_insns=RETRY_STEPS)
            if ra.out_of_steps:
                ra = replay.execute(self.arch, self.segments, self.entry, sc, self.callee_sigs, self.callees,
                                    **budget)
            else:
                rb = replay.execute(self.arch, self.segments, self.rec.base, sc, self.callee_sigs,
                                    self.callees, **budget)
        diffs = replay.compare(self.arch, self.sig, sc.regs[self.arch.sp], ra, rb,
                               replay._final_byte(ra, sc, self.segments, self.fixed),
                               replay._final_byte(rb, sc, self.segments, self.fixed))
        return diffs, replay.conclusive(ra, rb)

    def replay(self, cx: equiv.Counterexample) -> list[str]:
        """The concrete difference on the solver's counterexample (empty: it did not reproduce)."""
        return self.run(replay.scenario_from_counterexample(cx))[0]

    def fuzz(self, runs: int = 200, seed: str | None = None) -> FuzzReport:
        rng = random.Random(seed or f"{self.arch.name}:{self.entry:#x}")
        rep = FuzzReport()
        for i in range(runs):
            sc = replay.random_scenario(self.arch, rng)
            diffs, conclusive = self.run(sc)
            rep.runs += 1
            rep.conclusive += conclusive
            if diffs:
                rep.failure, rep.failing_run, rep.scenario = diffs, i, sc
                break
        return rep
