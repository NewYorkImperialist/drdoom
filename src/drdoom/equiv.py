"""Equivalence checking of two functions' machine code (original vs recompiled).

Claim checked: for every entry state allowed by the assumptions below, both functions produce the same
observable behaviour:
  * the same sequence of calls (target, arguments at the callee's declared widths, and every byte of memory
    the callee can see outside the caller's stack window),
  * the same exit kind (return or tail call) and return target,
  * the same return value at the declared return width,
  * the same values in every callee-saved register (and the stack pointer),
  * the same contents of every memory byte outside the caller's stack window.

Assumptions (part of the trusted base, recorded in every certificate):
  A1. Ghidra's SLEIGH semantics for the instruction set are correct.
  A2. The stack pointer at entry is ABI-aligned and lies in [STACK_LO, STACK_HI); the stack window
      [sp - stack_max, sp) does not overlap either binary image.
  A3. No integer argument register points into the stack window (callers don't pass pointers into a
      callee's future frame).
  A4. Callees behave as functions of what they can observe (same inputs -> same results).
  A5. (x86-64) The direction flag is clear at entry.
"""

from __future__ import annotations

import time
from dataclasses import dataclass, field

import z3

from drdoom.arch import Arch
from drdoom.symex import (Executor, Inputs, LoopFound, PathResult, Program, Signature, Unsupported)

STACK_LO = 0x7000_0000_0000
STACK_HI = 0x7FFF_FFFF_0000
RECOMPILED_BASE = 0x6000_0000_0000

PROVEN, COUNTEREXAMPLE, UNKNOWN, UNSUPPORTED, LOOP = (
    "PROVEN", "COUNTEREXAMPLE", "UNKNOWN", "UNSUPPORTED", "LOOP")


@dataclass
class Version:
    """One side of the comparison: the function's code and where it lives."""
    code: bytes
    base: int
    label: str


@dataclass
class Counterexample:
    regs: dict[str, int]
    mem_default: int
    mem: dict[int, int]
    call_results: dict[int, int]
    differs: list[str]


@dataclass
class Result:
    verdict: str
    reason: str = ""
    paths: tuple[int, int] = (0, 0)
    seconds: float = 0.0
    smt2: str | None = None
    counterexample: Counterexample | None = None
    assumptions: list[str] = field(default_factory=list)


def assumptions(arch: Arch, inputs: Inputs) -> list[z3.BoolRef]:
    sp0 = inputs.sp0
    a = [
        (sp0 & (arch.stack_align - 1)) == arch.sp_mod_at_entry,
        z3.UGE(sp0, STACK_LO),
        z3.ULT(sp0, STACK_HI),
    ]
    for name in arch.arg_regs:
        a.append(z3.Not(inputs.in_stack_window(inputs.named[name])))
    if "DF" in inputs.named:
        a.append(inputs.named["DF"] == 0)
    a.extend(inputs.facts)              # initial memory holds both binaries' read-only data
    return a


def _width(v: z3.BitVecRef, nbytes: int) -> z3.BitVecRef:
    return z3.Extract(nbytes * 8 - 1, 0, v) if nbytes * 8 < v.size() else v


class Differ:
    """Builds 'these two paths behave differently' formulas, with named parts for explanations."""

    def __init__(self, inputs: Inputs, arch: Arch, sig: Signature):
        self.inputs = inputs
        self.arch = arch
        self.sig = sig
        self.probe = z3.BitVec("probe_mem", 64)
        self._event_probes: dict[int, z3.BitVecRef] = {}

    def event_probe(self, k: int) -> z3.BitVecRef:
        if k not in self._event_probes:
            self._event_probes[k] = z3.BitVec(f"probe_call{k}_mem", 64)
        return self._event_probes[k]

    def mem_differs(self, ma, mb, probe) -> z3.BoolRef:
        return z3.And(z3.Not(self.inputs.in_stack_window(probe)), ma.byte(probe) != mb.byte(probe))

    def parts(self, pa: PathResult, pb: PathResult) -> list[tuple[str, z3.BoolRef]]:
        if pa.kind != pb.kind:
            return [(f"exit kind ({pa.kind} vs {pb.kind})", z3.BoolVal(True))]
        if len(pa.events) != len(pb.events):
            return [(f"number of calls ({len(pa.events)} vs {len(pb.events)})", z3.BoolVal(True))]
        out: list[tuple[str, z3.BoolRef]] = []
        for k, (ea, eb) in enumerate(zip(pa.events, pb.events)):
            if ea.tail != eb.tail:
                out.append((f"call {k} tail-call mismatch", z3.BoolVal(True)))
                continue
            out.append((f"call {k} target", ea.target != eb.target))
            for i, (x, y) in enumerate(zip(ea.args, eb.args)):
                out.append((f"call {k} argument {i}", x != y))
            out.append((f"call {k} memory seen by callee", self.mem_differs(ea.mem, eb.mem, self.event_probe(k))))
        if pa.kind == "return":
            out.append(("return address", pa.ret_target != pb.ret_target))
            if self.sig.ret_bytes:
                r = self.arch.ret_reg
                out.append(("return value", _width(pa.regs[r], self.sig.ret_bytes) != _width(pb.regs[r], self.sig.ret_bytes)))
        for name in self.arch.callee_saved:
            out.append((f"callee-saved {name}", pa.regs[name] != pb.regs[name]))
        out.append(("memory", self.mem_differs(pa.mem, pb.mem, self.probe)))
        return out


def check(arch: Arch, a: Version, b: Version, sig: Signature,
          callee_sigs: dict[int, Signature] | None = None,
          rodata: list[tuple[int, bytes]] | None = None,
          timeout_ms: int = 60000) -> Result:
    t0 = time.monotonic()
    inputs = Inputs(arch, rodata or [])
    assume = assumptions(arch, inputs)
    try:
        paths_a = Executor(Program(arch, a.code, a.base), inputs, "A", callee_sigs, assume=assume).run()
        paths_b = Executor(Program(arch, b.code, b.base), inputs, "B", callee_sigs, assume=assume).run()
    except LoopFound as e:
        return Result(LOOP, str(e), seconds=time.monotonic() - t0)
    except Unsupported as e:
        return Result(UNSUPPORTED, str(e), seconds=time.monotonic() - t0)

    differ = Differ(inputs, arch, sig)
    disjuncts, explain = [], []
    for pa in paths_a:
        for pb in paths_b:
            parts = differ.parts(pa, pb)
            d = z3.Or(*[c for _, c in parts]) if len(parts) > 1 else parts[0][1]
            disjuncts.append(z3.And(*pa.cond, *pb.cond, d))
            explain.append((pa, pb, parts))

    s = z3.Solver()
    s.set("timeout", timeout_ms)
    s.add(*assume)
    s.add(z3.Or(*disjuncts) if len(disjuncts) > 1 else disjuncts[0])
    smt2 = _certificate(s, arch, a, b)
    res = s.check()
    secs = time.monotonic() - t0
    paths = (len(paths_a), len(paths_b))
    if res == z3.unsat:
        return Result(PROVEN, paths=paths, seconds=secs, smt2=smt2, assumptions=_assumption_text(arch))
    if res == z3.unknown:
        return Result(UNKNOWN, s.reason_unknown(), paths=paths, seconds=secs, smt2=smt2)
    m = s.model()
    differs = []
    for pa, pb, parts in explain:
        if z3.is_true(m.eval(z3.And(*pa.cond, *pb.cond), model_completion=True)):
            differs = [name for name, c in parts if z3.is_true(m.eval(c, model_completion=True))]
            break
    return Result(COUNTEREXAMPLE, ", ".join(differs), paths=paths, seconds=secs, smt2=smt2,
                  counterexample=_extract(m, inputs, differs))


def _assumption_text(arch: Arch) -> list[str]:
    lines = [ln.strip() for ln in __doc__.split("Assumptions")[1].splitlines()[1:] if ln.strip()]
    return [ln for ln in lines if arch.name == "x86_64" or "x86-64" not in ln]


def _certificate(s: z3.Solver, arch: Arch, a: Version, b: Version) -> str:
    header = [
        f"; drdoom equivalence certificate ({arch.name})",
        f"; A = {a.label} @ {a.base:#x} ({len(a.code)} bytes), B = {b.label} @ {b.base:#x} ({len(b.code)} bytes)",
        "; The query asks for an entry state where A and B behave differently.",
        "; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).",
        "(set-logic QF_ABV)",
    ]
    return "\n".join(header) + "\n" + s.to_smt2()


def _decode_array(expr) -> tuple[int, dict[int, int]]:
    entries: dict[int, int] = {}
    while z3.is_store(expr):
        arr, idx, val = expr.children()
        entries.setdefault(idx.as_long(), val.as_long())
        expr = arr
    if z3.is_const_array(expr):
        return expr.children()[0].as_long(), entries
    return 0, entries


def _extract(m: z3.ModelRef, inputs: Inputs, differs: list[str]) -> Counterexample:
    regs = {name: m.eval(bv, model_completion=True).as_long() for name, bv in inputs.named.items()}
    default, mem = 0, {}
    interp = m.eval(inputs.mem0_raw, model_completion=True)
    try:
        default, mem = _decode_array(interp)
    except Exception:
        pass
    calls = {k: m.eval(v, model_completion=True).as_long() for k, v in inputs._call_results.items()}
    return Counterexample(regs, default, mem, calls, differs)
