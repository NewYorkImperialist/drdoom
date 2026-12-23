"""Tester-style input generation for differential fuzzing, and a `fuzz()` that is a drop-in for `verify.Pair.fuzz`.

When the prover gives up, fuzzing is the only evidence behind a TESTED verdict, so the inputs matter. The
generator here picks them the way a person testing the function would (spike/rd8/FUZZER.md):

  * each argument is generated at its declared width: small counts and lengths, boundary values
    (0, 1, -1, INT_MIN, 0x7fff...), and garbage in the unused upper register bits (the ABI leaves them
    unspecified; the prover agrees);
  * 8-byte arguments are often pointers to valid buffers: aligned, at an odd offset, or ending at a page
    edge; pointer arguments alias on purpose (equal, or a few bytes apart) some of the time; integer
    arguments are sometimes equal or off by one;
  * constants mined from both versions' code (compare and arithmetic immediates, +-1, negated) are used as
    argument values, memory bytes and callee results, so `if (n == 1000)` is reachable;
  * memory comes in several styles (random, small alphabet with zeros and newlines, mostly zero);
  * when both versions ran out of steps (a length of 0x7fff0000 says nothing), the same input is retried
    with every large integer made small.

Every input stays inside the prover's assumptions (stack aligned and in range, no argument register
pointing into the stack window or at the return-address slot, DF = 0), and runs through
`Pair.run`, so the observables, the retry for slow versions and the "inconclusive" rules are exactly the
production ones. Nothing here changes replay.py or verify.py. Float observables need replay changes; see
spike/rd8/FUZZGEN.md.

Entry points: `fuzz(pair, runs, seed)` (returns `verify.FuzzReport`), `fuzz_detailed` (also returns
`FuzzStats`), `generate(pair, seed)` (an endless stream of Scenarios), `tested_label(report, ...)`.
"""

from __future__ import annotations

import hashlib
import random
import time
from dataclasses import dataclass, field
from typing import Callable, Iterator

import pypcode

from drdoom import replay, verify
from drdoom.arch import Arch
from drdoom.equiv import STACK_HI, STACK_LO
from drdoom.replay import HEAP, MASK64, PAGE, STACK_MAX, Scenario

# P-code operations whose constant inputs are worth trying as values.
_INTERESTING_OPS = {
    pypcode.OpCode.INT_EQUAL, pypcode.OpCode.INT_NOTEQUAL, pypcode.OpCode.INT_LESS, pypcode.OpCode.INT_SLESS,
    pypcode.OpCode.INT_LESSEQUAL, pypcode.OpCode.INT_SLESSEQUAL, pypcode.OpCode.INT_ADD,
    pypcode.OpCode.INT_SUB, pypcode.OpCode.INT_AND, pypcode.OpCode.INT_OR, pypcode.OpCode.INT_XOR,
    pypcode.OpCode.INT_MULT, pypcode.OpCode.COPY,
}

DEFAULT_CONSTANT_LIMIT = 64
DEFAULT_MIN_CONCLUSIVE = 50          # proposal for the TESTED rule; the owner decides (see tested_label)


# ------------------------------------------------------------------------------------ constants

def harvest_constants(pair: verify.Pair, limit: int = DEFAULT_CONSTANT_LIMIT) -> list[int]:
    """Constants from both versions' code, as 64-bit values: each immediate, +-1 around it, and negated.

    Addresses inside the binary images, and 0 and 1 (always tried anyway), are left out. Order is first
    seen, original code first, and the list is cut at `limit`."""
    vals: dict[int, None] = {}
    spans = [(a, a + len(d)) for a, d in pair.segments]
    for code, base in ((pair.code, pair.entry), (pair.rec.code, pair.rec.base)):
        try:
            tx = pypcode.Context(pair.arch.sleigh).translate(code, base)
        except Exception:  # noqa: BLE001 - undecodable bytes: nothing to mine
            continue
        for op in tx.ops:
            if op.opcode not in _INTERESTING_OPS:
                continue
            for v in op.inputs:
                if v.space.name != "const" or v.size > 8:
                    continue
                c = v.offset & ((1 << (8 * v.size)) - 1)
                if c in (0, 1) or any(lo <= c < hi for lo, hi in spans):
                    continue
                signed = c - (1 << (8 * v.size)) if c >> (8 * v.size - 1) else c
                for x in (signed, signed - 1, signed + 1, -signed):
                    vals[x & MASK64] = None
    return list(vals)[:limit]


# ------------------------------------------------------------------------------------ inputs

@dataclass
class Spec:
    """A description of one input; `to_scenario` builds the replay.Scenario."""
    regs: dict[str, int]
    mem_seed: int
    mem_style: str                       # random | alpha | sparse | zero
    calls: list[int]
    calls_hi: list[int]
    origin: str = "shaped"


MEM_STYLES = ("random", "alpha", "sparse", "zero")
_ALPHA = [0, 0, 0, 1, 2, 0x0A, 0x20, 0x30, 0x41, 0x7F, 0x80, 0xFE, 0xFF]
_SMALL = [0, 1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 31, 33, 64, 100, 255, 256, 1000]
_SMALL_COUNTS = [0, 1, 2, 3, 8, 9, 15, 16, 17, 33, 64, 255]


def _memory(seed: int, style: str, dict_bytes: list[int]) -> Callable[[int], int]:
    """Initial memory: a deterministic byte per address, by page hash, with the byte distribution of `style`."""
    alpha = _ALPHA + dict_bytes[:8]
    cache: dict[int, bytes] = {}

    def f(addr: int) -> int:
        page = addr >> 12
        blk = cache.get(page)
        if blk is None:
            blk = hashlib.shake_128(f"{seed}:{page}".encode()).digest(PAGE)
            if len(cache) > 256:
                cache.clear()
            cache[page] = blk
        h = blk[addr & (PAGE - 1)]
        if style == "random":
            return h
        if style == "alpha":
            return alpha[h % len(alpha)]
        if style == "sparse":
            return h if h < 24 else 0
        return 0
    return f


def to_scenario(arch: Arch, spec: Spec, dict_bytes: list[int] = (), ncalls: int = 4) -> Scenario:
    mem = _memory(spec.mem_seed, spec.mem_style, list(dict_bytes))
    if arch.link_reg is None:            # x86: the return address lives on the stack; keep it fixed
        sp0 = spec.regs[arch.sp]
        ret = (0x5000_0000_0000 + (spec.mem_seed & 0xFFFF)).to_bytes(8, "little")
        inner = mem

        def mem(addr: int, _inner=inner, _ret=ret, _sp=sp0) -> int:  # type: ignore[no-redef]
            return _ret[addr - _sp] if _sp <= addr < _sp + 8 else _inner(addr)
    calls = (spec.calls + [0] * ncalls)[:max(ncalls, len(spec.calls))]
    hi = (spec.calls_hi + [0] * ncalls)[:max(ncalls, len(spec.calls_hi))]
    return Scenario(dict(spec.regs), mem, calls, call_results_hi=hi)


class InputShaper:
    """Draws Specs for one pair. Deterministic for a given rng and constants."""

    def __init__(self, pair: verify.Pair, rng: random.Random, constants: list[int]):
        self.arch, self.rng, self.constants = pair.arch, rng, constants
        # Only the declared arguments are shaped (relations between them need a pair of real arguments);
        # the registers past them keep the plain scenario's values. No signature, or a variadic callee
        # convention, means every argument register could matter.
        sig = pair.sig
        self.widths = list(sig.arg_bytes) or [8] * len(self.arch.arg_regs)
        if sig.arg_bytes and getattr(sig, "variadic", False):
            self.widths += [8] * (len(self.arch.arg_regs) - len(self.widths))
        self.widths = self.widths[:len(self.arch.arg_regs)]
        self.dict_bytes = sorted({v & 0xFF for v in constants})

    def integer(self, width: int) -> int:
        r, bits = self.rng, 8 * width
        m = (1 << bits) - 1
        c = r.random()
        if c < 0.40:
            v = r.choice(_SMALL)
        elif c < 0.60:
            v = r.choice([0, 1, m, m - 1, 1 << (bits - 1), (1 << (bits - 1)) - 1, (1 << (bits - 1)) + 1,
                          0x7F, 0x80, 0xFF, 0x100, 0x7FFF, 0x8000, 0xFFFF, 0x10000, 1 << (bits // 2)])
        elif c < 0.75 and self.constants:
            v = r.choice(self.constants)
        elif c < 0.88:
            v = r.randrange(-1000, 1000)
        else:
            v = r.getrandbits(bits)
        return self._upper(v & m, width)

    def _upper(self, v: int, width: int) -> int:
        """Fill the register bits above a narrow argument: zeros, sign extension, or garbage."""
        if width >= 8:
            return v & MASK64
        r = self.rng.random()
        if r < 0.4:
            return (self.rng.getrandbits(64 - 8 * width) << (8 * width)) | v
        if r < 0.7 and v >> (8 * width - 1):
            return (MASK64 ^ ((1 << (8 * width)) - 1)) | v
        return v

    def pointer(self) -> int:
        r = self.rng
        c = r.random()
        page = HEAP + r.randrange(0, 1 << 20) * PAGE
        if c < 0.40:
            return page + r.randrange(0, PAGE // 16) * 16            # aligned buffer
        if c < 0.65:
            return page + PAGE - r.randrange(1, 33)                  # ends at a page edge
        if c < 0.90:
            return page + r.randrange(0, PAGE)                       # odd offset
        if c < 0.95:
            return r.randrange(0, 1 << 16)                           # near NULL (still valid memory here)
        return HEAP + r.randrange(0, 1 << 20)                        # the plain scenario's distribution

    def call_value(self) -> int:
        r = self.rng.random()
        if r < 0.3:
            return self.rng.choice([0, 1, 2**64 - 1, 2**31 - 1, 2**31, 2**32 - 1])
        if r < 0.5 and self.constants:
            return self.rng.choice(self.constants)
        if r < 0.7:
            return self.rng.randrange(-100, 100) & MASK64
        return self.rng.getrandbits(64)

    def fresh(self) -> Spec:
        r, arch = self.rng, self.arch
        sp0 = (r.randrange(STACK_LO + STACK_MAX, STACK_HI - PAGE * 4) & ~0xF) + arch.sp_mod_at_entry
        base = replay.random_scenario(arch, random.Random(r.getrandbits(64)))   # non-argument registers
        regs = dict(base.regs)
        regs[arch.sp] = sp0
        ptrs: list[str] = []
        for name, w in zip(arch.arg_regs, self.widths):
            if w == 8 and r.random() < 0.5:
                regs[name] = self.pointer()
                ptrs.append(name)
            else:
                regs[name] = self.integer(w)
        if len(ptrs) >= 2 and r.random() < 0.3:                      # overlapping buffers, on purpose
            a, b = r.sample(ptrs, 2)
            regs[b] = (regs[a] + r.choice([0, 0, 1, -1, 2, -2, 3, 7, -7, 8, -8, 16])) & MASK64
        ints = [n for n in arch.arg_regs[:len(self.widths)] if n not in ptrs]
        if len(ints) >= 2 and r.random() < 0.25:                     # related integers: equal or off by one
            a, b = r.sample(ints, 2)
            wb = self.widths[arch.arg_regs.index(b)]
            regs[b] = self._upper((regs[a] + r.choice([0, 0, 1, -1])) & ((1 << (8 * wb)) - 1), wb)
        style = r.choices(MEM_STYLES, [0.35, 0.35, 0.2, 0.1])[0]
        spec = Spec(regs, r.getrandbits(32), style, [self.call_value() for _ in range(4)],
                    [r.getrandbits(64) for _ in range(4)])
        return self._legal(spec)

    def shrunk(self, spec: Spec) -> Spec | None:
        """The same input with every large integer argument made small, or None when nothing is large."""
        regs = dict(spec.regs)
        changed = False
        for name, w in zip(self.arch.arg_regs, self.widths):
            v = regs.get(name, 0)
            if w < 8 and v & ((1 << (8 * min(w, 4))) - 1) > 4096:
                regs[name] = (v & ~((1 << (8 * w)) - 1)) | self.rng.choice(_SMALL_COUNTS)
                changed = True
            elif w == 8 and 4096 < v < HEAP:                  # big, but not a heap pointer
                regs[name] = self.rng.choice([1, 2, 8, 9, 16, 17, 64])
                changed = True
        if not changed:
            return None
        return self._legal(Spec(regs, spec.mem_seed, spec.mem_style, list(spec.calls), list(spec.calls_hi),
                                spec.origin + "+shrunk"))

    def _legal(self, spec: Spec) -> Spec:
        """Keep the input inside the prover's assumptions: no argument register into the stack window or
        at the return-address slot (such values move to the heap)."""
        sp0 = spec.regs[self.arch.sp]
        for name in self.arch.arg_regs:
            v = spec.regs.get(name, 0)
            if sp0 - STACK_MAX <= v < sp0 + 8:
                spec.regs[name] = HEAP + (v & 0xFFFFF)
        return spec


def generate(pair: verify.Pair, seed: str | None = None) -> Iterator[Scenario]:
    """An endless stream of shaped Scenarios for `pair`."""
    rng = random.Random(seed or f"{pair.arch.name}:{pair.entry:#x}")
    shaper = InputShaper(pair, rng, harvest_constants(pair))
    while True:
        yield to_scenario(pair.arch, shaper.fresh(), shaper.dict_bytes)


# ------------------------------------------------------------------------------------ fuzzing

@dataclass
class FuzzStats:
    seconds: float = 0.0
    shrunk_runs: int = 0                          # runs spent on shrunk retries of inconclusive inputs
    constants: int = 0                            # size of the mined dictionary
    timed_out: bool = False                       # stopped by max_seconds before `runs` runs
    failing_origin: str | None = None             # "shaped" or "shaped+shrunk" for the failing run
    conclusive_by_run: list[bool] = field(default_factory=list, repr=False)


def fuzz_detailed(pair: verify.Pair, runs: int = 200, seed: str | None = None,
                  max_seconds: float | None = None) -> tuple[verify.FuzzReport, FuzzStats]:
    """`fuzz` plus statistics. max_seconds: stop (without failure) once this much wall time has passed; a
    pair whose versions both spin can cost seconds per run, and the report's runs/conclusive then say how
    far it got."""
    rng = random.Random(seed or f"{pair.arch.name}:{pair.entry:#x}")
    constants = harvest_constants(pair)
    shaper = InputShaper(pair, rng, constants)
    rep, stats = verify.FuzzReport(), FuzzStats(constants=len(constants))
    queue: list[Spec] = []
    t0 = time.monotonic()
    for i in range(runs):
        spec = queue.pop(0) if queue else shaper.fresh()
        sc = to_scenario(pair.arch, spec, shaper.dict_bytes)
        diffs, conclusive = pair.run(sc)
        rep.runs += 1
        rep.conclusive += conclusive
        stats.conclusive_by_run.append(conclusive)
        stats.shrunk_runs += spec.origin.endswith("+shrunk")
        if diffs:
            rep.failure, rep.failing_run, rep.scenario = diffs, i, sc
            stats.failing_origin = spec.origin
            break
        if not conclusive and not spec.origin.endswith("+shrunk"):
            small = shaper.shrunk(spec)               # both ran out of steps, or hit an emulator limit
            if small is not None:
                queue.insert(0, small)
        if max_seconds is not None and time.monotonic() - t0 > max_seconds:
            stats.timed_out = True
            break
    stats.seconds = time.monotonic() - t0
    return rep, stats


def fuzz(pair: verify.Pair, runs: int = 200, seed: str | None = None,
         max_seconds: float | None = None) -> verify.FuzzReport:
    """Same signature and result as `Pair.fuzz` (plus an optional wall-clock cap), with shaped inputs."""
    return fuzz_detailed(pair, runs, seed, max_seconds)[0]


# ------------------------------------------------------------------------------------ TESTED rule

TESTED = "TESTED"
TESTED_WEAK = "TESTED (weak)"
UNTESTED = "UNTESTED"
FAILED = "COUNTEREXAMPLE"


def tested_label(report: verify.FuzzReport, min_conclusive: int = DEFAULT_MIN_CONCLUSIVE) -> str:
    """Proposed evidence rule for a pair the prover could not settle.

      * a failing run                      -> "COUNTEREXAMPLE" (after PROVEN it is a prover bug instead)
      * no conclusive run                  -> "UNTESTED" (nothing was compared)
      * fewer than `min_conclusive`        -> "TESTED (weak)"
      * otherwise                          -> "TESTED"

    `min_conclusive` is a parameter because the number is the owner's call; FUZZER.md suggests 50 (50
    conclusive runs caught 91% of the corpus's bugs, 20 caught 81%, 1 caught 47%). Fewer runs than
    `min_conclusive` requested can never reach TESTED. A success never upgrades a PROVEN or BOUNDED
    verdict."""
    if not report.ok:
        return FAILED
    if report.conclusive <= 0:
        return UNTESTED
    if report.conclusive < min_conclusive:
        return TESTED_WEAK
    return TESTED
