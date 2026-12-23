"""Unbounded proofs for loops: Houdini-style relational loop invariants (BOUNDED -> PROVEN).

`equiv.check` proves "equal for the first K iterations" (BOUNDED). This module tries to prove "equal for
any number of iterations" by finding a relational loop invariant over the two versions:

  * Both functions are cut at their loop heads (targets of DFS back edges of the P-code CFG).
  * Pairs of cut points (one per version) are the *product nodes*, each with an alignment ratio kA:kB
    (one product step = kA trips of A and kB trips of B; this is how an unrolled loop lines up with a plain one).
  * Each node gets a long list of plausible candidate facts about the two states (register equalities, linear
    relations, unchanged memory, ...). Houdini drops every candidate one product step can break, until nothing
    more is dropped. The survivors are an inductive invariant by construction.
  * The proof is then *re-done from the survivors alone*, as four kinds of Z3 queries that must all be unsat:
      initiation   the entry paths of A and B establish the invariant at the first node they reach;
      consecution  from any state pair satisfying the invariant (reachable or not), one product step ends at
                   a node whose invariant holds again;
      exit         whenever both versions leave the loop, `equiv.Differ` finds no observable difference;
      alignment    one version leaving while the other is still at a loop head (or a pair of loop heads that
                   is not a node) is infeasible, so the two versions also stop on the same inputs.
    By induction on product steps the invariant holds at every node arrival, so the exit check applies at
    every exit: the two versions agree for every number of iterations.

Soundness rules this file follows (the long list is in spike/rd9/MODULE.md):

  1. The candidate source is untrusted. Candidates are only ever dropped; the verdict rests on the four
     final query kinds above, run once more on the survivors. Z3 `unknown` and `sat` are both "not proven":
     during Houdini a candidate whose check is not `unsat` is dropped (also when the solver times out), and
     any final query that is not `unsat` makes the whole search fail.
  2. Anything this engine does not model is refused (`Unsupported`), never assumed away: calls and
     read-only-memory stores on a path that reaches a loop head, indirect jumps, stack-frame pointers kept in
     registers or memory across a loop head, a stack pointer the invariant does not pin down.
  3. Any internal error is a failed search (None), never a PROVEN.

Reuses `symex.Executor` (subclassed so that paths stop at cut points), `equiv.assumptions`, `equiv.Differ`
and `equiv._Normaliser` (subclassed). Nothing in drdoom's other modules is changed.
"""

from __future__ import annotations

import math
import time
from dataclasses import dataclass, field
from typing import Callable

import z3

from drdoom import equiv
from drdoom.arch import Arch
from drdoom.symex import (BV64, OP, Executor, Inputs, Memory, PathResult, Program, Signature, State,
                          Unsupported)

BV8 = z3.BitVecSort(8)

PROVEN, FAILED, UNSUPPORTED, NOLOOP = "PROVEN", "FAILED", "UNSUPPORTED", "NOLOOP"


class OutOfTime(Exception):
    """The search budget ran out inside symbolic execution (a failed search, never a proof)."""

DEFAULT_TIMEOUT_MS = 30_000         # per Z3 query
DEFAULT_BUDGET_S = 120.0            # whole search, all ratio attempts
MAX_RATIO = 8                       # alignment ratios above this (vector loops: 16 or 32 bytes per trip) are refused
# Alignment ratios tried, in order, when the stride-derived ratio does not prove (single loop on each side only).
RATIO_LADDER = [(2, 1), (1, 2), (4, 1), (1, 4), (3, 1), (1, 3)]

# What a proof from this module assumes on top of README "Trusted base and assumptions". Written into
# Result.assumptions. Each line is explained in spike/rd9/MODULE.md.
EXTRA_ASSUMPTIONS = [
    "Loop proof: calls, stores that may hit read-only memory, and stack-frame pointers held in registers or "
    "memory exist only on paths that never reach a loop head (otherwise the search is refused, not assumed away).",
    "Loop proof: an address loaded from memory at any loop iteration (also memory the loop itself wrote) is "
    "outside this function's stack frame, the same assumption A6 makes for memory at entry.",
    "Loop proof: loads and stores never fault on unmapped memory, however many iterations run (as for every "
    "proof here, but an unbounded loop reaches addresses a bounded unrolling does not).",
    "Loop proof: both versions stop on the same inputs (alignment checks). On inputs where both run forever "
    "nothing is claimed about their endless side effects.",
    "Loop proof: the Z3 normaliser's identities (equiv._Normaliser and the difference-form rule below) are "
    "value-preserving; each rewrite has a lemma in the lemma certificate.",
]


# --------------------------------------------------------------------------- helpers copied from symex/equiv
# (to move into symex/equiv later: they are what the engine needs from the Executor and the solver that the
# existing modules do not expose)

def _prepare_run(ex: Executor) -> None:
    """The per-run state `Executor.run` sets up before stepping (copied; `run` also owns the main loop, which
    the segment executor replaces). Keep in step with Executor.run."""
    ex._extra_exits = []
    ex._carry_cache = {}
    ex._q_bases = None
    ex._sp_base = ex.inputs.sp0.get_id()


def _over_inputs(e: z3.ExprRef, limit: int = 50000) -> bool:
    """True if e mentions no havoc symbol (`h_*`): it is a function of the entry inputs only, so a relation
    built from it means the same at every product step."""
    seen, todo = set(), [e]
    while todo:
        x = todo.pop()
        k = x.get_id()
        if k in seen:
            continue
        seen.add(k)
        if len(seen) > limit:
            return False
        if z3.is_const(x) and x.decl().kind() == z3.Z3_OP_UNINTERPRETED:
            if x.decl().name().startswith("h_"):
                return False
        elif z3.is_app(x):
            todo.extend(x.children())
    return True


def _and(fs: list) -> z3.BoolRef:
    return z3.And(*fs) if fs else z3.BoolVal(True)


# --------------------------------------------------------------------------- CFG, cut points, register sets

@dataclass
class FuncInfo:
    prog: Program
    succ: dict[int, list[int]]
    cuts: list[int]                     # loop heads (DFS back-edge targets), sorted by address
    written: set[int]                   # register-space byte offsets some instruction writes
    has_store: bool
    has_call: bool
    has_indirect: bool                  # BRANCHIND: successors unknown, so the cuts could be incomplete


def analyse(prog: Program) -> FuncInfo:
    succ: dict[int, list[int]] = {}
    written: set[int] = set()
    has_store = has_call = has_indirect = False
    work = [prog.base]
    while work:
        a = work.pop()
        if a in succ:
            continue
        insn = prog.insn(a)
        out = []
        falls = True
        for op in insn.ops:
            o = op.opcode
            if op.output is not None and op.output.space.name == "register":
                written.update(range(op.output.offset, op.output.offset + op.output.size))
            if o == OP.STORE:
                has_store = True
            if o in (OP.CALL, OP.CALLIND):
                has_call = True
            if o in (OP.BRANCH, OP.CBRANCH):
                t = op.inputs[0]
                if t.space.name == "ram":
                    if prog.contains(t.offset):
                        out.append(t.offset)
                    if o == OP.BRANCH:
                        falls = False
            elif o == OP.BRANCHIND:
                has_indirect = True
                falls = False
            elif o == OP.RETURN:
                falls = False
        if falls:
            out.append(a + insn.length)
        succ[a] = out
        work.extend(x for x in out if x not in succ)
    # DFS back edges (iterative); their targets cut every cycle, also in irreducible CFGs.
    cuts: set[int] = set()
    color: dict[int, int] = {}
    stack = [(prog.base, iter(succ[prog.base]))]
    color[prog.base] = 1
    while stack:
        node, it = stack[-1]
        nxt = next(it, None)
        if nxt is None:
            color[node] = 2
            stack.pop()
            continue
        c = color.get(nxt, 0)
        if c == 1:
            cuts.add(nxt)
        elif c == 0:
            color[nxt] = 1
            stack.append((nxt, iter(succ[nxt])))
    return FuncInfo(prog, succ, sorted(cuts), written, has_store, has_call, has_indirect)


def havoc_registers(arch: Arch, regs: dict, written: set[int], has_call: bool) -> list[tuple[str, int, int]]:
    """Registers to replace by fresh values at a cut: the largest named register covering each written
    byte (plus everything a call clobbers). Over-approximating is sound; missing a byte would not be."""
    offs = set(written)
    if has_call:
        for n in (*arch.caller_saved, *arch.flags, *arch.vector_caller_saved, arch.sp):
            r = regs[n]
            offs.update(range(r.offset, r.offset + r.size))
    by_size = sorted(((r.size, n, r.offset) for n, r in regs.items() if r.size <= 64), key=lambda t: (-t[0], t[1]))
    owner: dict[int, tuple[str, int, int]] = {}
    chosen: dict[str, tuple[str, int, int]] = {}
    for size, name, off in by_size:
        span = range(off, off + size)
        if any(o in offs and o not in owner for o in span) and not any(o in owner for o in span):
            for o in span:
                owner[o] = (name, off, size)
            chosen[name] = (name, off, size)
    missing = offs - set(owner)
    if missing:   # bytes covered only partly by a big register already chosen elsewhere: own fresh bytes
        for o in sorted(missing):
            chosen[f"byte_{o:x}"] = (f"byte_{o:x}", o, 1)
    return sorted(chosen.values(), key=lambda t: t[1])


def gprs(arch: Arch, regs: dict) -> list[str]:
    return [n for n in arch.seeded if regs[n].size == 8]


# --------------------------------------------------------------------------- segment executor

class SegExec(Executor):
    """Runs one segment: from `start` until a cut point is reached (the start cut itself only after
    `ratio` returns to it), or an exit. Arrivals are kept as States (with .arrived set)."""

    def __init__(self, program, inputs, tag, cuts, start, ratio, assume, callee_sigs=None, ret_two_regs=False,
                 deadline: float | None = None, max_paths=4096, max_steps=400000):
        super().__init__(program, inputs, tag, callee_sigs, max_paths=max_paths, max_steps=max_steps,
                         assume=assume, loop_bound=1, ret_two_regs=ret_two_regs)
        self.looped = True              # makes _cbranch prune infeasible sides under assume
        self.cutset = set(cuts)
        self.start = start
        self.ratio = ratio
        self.arrivals: list[State] = []
        self.deadline = deadline

    def _goto(self, st, addr):
        n = st.visited.get(addr, 0)
        if addr in self.cutset and not (addr == self.start and n < self.ratio):
            st.cut = True
            st.arrived = addr
            return
        if addr not in self.cutset and n > self.ratio:
            raise Unsupported(f"segment revisits {addr:#x} without passing a cut point")
        st.addr, st.idx = addr, 0
        st.uniq = {}
        st.visited[addr] = n + 1
        st.trace.append(addr)

    def run_from(self, st0: State) -> tuple[list[PathResult], list[State]]:
        _prepare_run(self)
        work = [st0]
        done: list[PathResult] = []
        steps = 0
        while work:
            st = work.pop()
            while True:
                if st.cut:
                    self.arrivals.append(st)
                    break
                steps += 1
                if steps > self.max_steps:
                    raise Unsupported("step limit reached")
                if self.deadline is not None and steps % 64 == 0 and time.monotonic() > self.deadline:
                    raise OutOfTime()
                insn = self.p.insn(st.addr)
                if st.idx >= len(insn.ops):
                    self._goto(st, insn.addr + insn.length)
                    continue
                outcome = self.step(st, insn, insn.ops[st.idx])
                if outcome is None:
                    st.idx += 1
                    continue
                kind, payload = outcome
                if kind == "fork":
                    work.extend(payload)
                    break
                if kind == "exit":
                    done.append(payload)
                    break
            if len(done) + len(self.arrivals) + len(self._extra_exits) > self.max_paths:
                raise Unsupported(f"more than {self.max_paths} segment paths")
        done.extend(self._extra_exits)
        return done, self.arrivals


# --------------------------------------------------------------------------- views, candidates

class View:
    """Register / memory values of the two sides at one moment (pre-state at a node, or a post-state)."""

    def __init__(self, inputs: Inputs, exA, stA: State, exB, stB: State, probe=None):
        self.inputs, self.exA, self.stA, self.exB, self.stB = inputs, exA, stA, exB, stB
        self.probe = probe if probe is not None else z3.BitVec("probe_inv", 64)

    def r(self, side: str, name: str) -> z3.BitVecRef:
        ex, st = (self.exA, self.stA) if side == "A" else (self.exB, self.stB)
        return ex.reg(st, name)

    def A(self, name):
        return self.r("A", name)

    def B(self, name):
        return self.r("B", name)

    def inp(self, name):
        return self.inputs.named[name]

    def mem(self, side) -> Memory:
        return (self.stA if side == "A" else self.stB).mem


@dataclass
class Define:
    side: str
    reg: str
    hi: int
    lo: int
    deps: tuple                         # ((side, reg), ...) the expression reads
    expr: Callable[[View], z3.BitVecRef]


@dataclass
class Cand:
    name: str
    f: Callable[[View], z3.BoolRef]     # the conjunct, over a View
    define: Define | None = None        # implement by substitution when possible (must agree with f)
    source: str = "auto"
    mem: str | None = None              # "unchanged:A", "unchanged:B", "shared"
    alive: bool = True


def _stack(inputs, p):
    return inputs.in_stack_window(p)


def mem_candidates() -> list[Cand]:
    def unchanged(side):
        return lambda v: z3.Implies(z3.Not(_stack(v.inputs, v.probe)),
                                    v.mem(side).byte(v.probe) == z3.Select(v.inputs.mem0, v.probe))

    def stack_unchanged(side):
        return lambda v: z3.Implies(_stack(v.inputs, v.probe),
                                    v.mem(side).byte(v.probe) == z3.Select(v.inputs.mem0, v.probe))
    return [
        Cand("stack A unchanged", stack_unchanged("A"), mem="stack:A"),
        Cand("stack B unchanged", stack_unchanged("B"), mem="stack:B"),
        Cand("mem A unchanged", unchanged("A"), mem="unchanged:A"),
        Cand("mem B unchanged", unchanged("B"), mem="unchanged:B"),
        Cand("mem A == mem B outside stack",
             lambda v: z3.Implies(z3.Not(_stack(v.inputs, v.probe)),
                                  v.mem("A").byte(v.probe) == v.mem("B").byte(v.probe)), mem="shared"),
    ]


def eq_cand(ra: str, rb: str, bits: int = 64, source="auto") -> Cand:
    if bits == 64:
        return Cand(f"A.{ra} == B.{rb}", lambda v: v.A(ra) == v.B(rb),
                    Define("B", rb, 63, 0, (("A", ra),), lambda v: v.A(ra)), source)
    h = bits - 1
    return Cand(f"A.{ra}[{h}:0] == B.{rb}[{h}:0]",
                lambda v: z3.Extract(h, 0, v.A(ra)) == z3.Extract(h, 0, v.B(rb)),
                Define("B", rb, h, 0, (("A", ra),), lambda v: z3.Extract(h, 0, v.A(ra))), source)


def lin_cand(su: str, u: str, c: int, sv: str, vreg: str, e: z3.BitVecRef, source="auto") -> Cand:
    """X.u - c*Y.v == e  (e over entry inputs); defined as X.u := c*Y.v + e."""
    cc = z3.BitVecVal(c, 64)
    txt = f"{su}.{u} - {c}*{sv}.{vreg} == {e}" if c != 1 else f"{su}.{u} - {sv}.{vreg} == {e}"
    return Cand(txt, lambda v: v.r(su, u) - cc * v.r(sv, vreg) == e,
                Define(su, u, 63, 0, ((sv, vreg),), lambda v: cc * v.r(sv, vreg) + e), source)


def const_cand(side: str, r: str, e: z3.BitVecRef, source="auto") -> Cand:
    return Cand(f"{side}.{r} == {e}", lambda v: v.r(side, r) == e, Define(side, r, 63, 0, (), lambda v: e), source)


def fact(name: str, f: Callable[[View], z3.BoolRef], source="extra") -> Cand:
    """A candidate with no substitution form (so it can never make the premise stronger than its own check)."""
    return Cand(name, f, None, source)


# --------------------------------------------------------------------------- normaliser with difference-form equalities

class DiffNormaliser(equiv._Normaliser):
    """equiv._Normaliser plus one identity: a bit-vector (dis)equality whose two sides have a non-constant
    linear difference is written as `sum of leaves == constant`, with a canonical sign. Alias tests between
    `dst + i + k` and `src + i + j` then become `dst - src == j - k`. Like every other rewrite it is an
    identity; equiv.lemmas() states it as a node lemma, so the lemma certificate covers it."""

    def _expr(self, e):
        if z3.is_app(e) and e.num_args() == 2 and e.decl().kind() in (z3.Z3_OP_EQ, z3.Z3_OP_DISTINCT) \
                and z3.is_bv(e.arg(0)):
            fa, fb = self.lin(e.arg(0)), self.lin(e.arg(1))
            w = fa.w
            d = self.add(w, fa, fb, scale=[1, -1])
            eq = e.decl().kind() == z3.Z3_OP_EQ
            if not d.coef:
                return z3.BoolVal((d.const == 0) == eq)
            k0 = min(d.coef)
            if d.coef[k0] > (1 << (w - 1)):
                d = self.add(w, d, scale=[-1])
            lhs = self.build(equiv._Lin(w, d.coef, 0))
            rhs = z3.BitVecVal((-d.const) & ((1 << w) - 1), w)
            return lhs == rhs if eq else lhs != rhs
        return super()._expr(e)


@dataclass
class Stats:
    queries: int = 0
    solver_s: float = 0.0
    max_query_s: float = 0.0
    unknown: int = 0


def solve(fs: list[z3.BoolRef], stats: Stats, timeout_ms: int, diff_norm: bool = True):
    """Check the conjunction of `fs`. Returns (result, model or None, solver, normaliser or None); the solver
    holds the formulas actually asked (normalised if the normaliser worked). Only `unsat` is ever used as a
    proof by callers; sat and unknown both mean "not proven"."""
    import sys
    t = time.monotonic()
    n = DiffNormaliser() if diff_norm else equiv._Normaliser()
    lim = sys.getrecursionlimit()
    sys.setrecursionlimit(max(lim, 50000))
    try:
        nf = [n.expr(f) for f in fs]
    except (RecursionError, z3.Z3Exception):
        nf, n = fs, None
    finally:
        sys.setrecursionlimit(lim)
    s = z3.Solver()
    s.set("timeout", timeout_ms)
    s.add(*nf)
    r = s.check()
    dt = time.monotonic() - t
    stats.queries += 1
    stats.solver_s += dt
    stats.max_query_s = max(stats.max_query_s, dt)
    if r == z3.unknown:
        stats.unknown += 1
    return r, (s.model() if r == z3.sat else None), s, n


# --------------------------------------------------------------------------- the engine

@dataclass
class Node:
    cA: int
    cB: int
    kA: int
    kB: int
    idx: tuple[int, int]                # loop indices (position of the cut in address order)
    cands: list[Cand] = field(default_factory=list)

    @property
    def key(self):
        return (self.cA, self.cB)


@dataclass
class VC:
    kind: str                           # initiation | consecution | exit | alignment (...)
    where: str
    result: str                         # the solver's answer; PROVEN needs every one to be "unsat"
    smt2: str | None                    # the query as asked (normalised), expected unsat
    original_smt2: str | None = None    # the same query before normalisation
    lemmas_smt2: str | None = None      # lemma certificate for the rewrites


@dataclass
class Outcome:
    verdict: str                        # PROVEN (unbounded) | FAILED | UNSUPPORTED | NOLOOP
    reason: str = ""
    nodes: list = field(default_factory=list)
    survivors: dict = field(default_factory=dict)
    rounds: int = 0
    stats: Stats = field(default_factory=Stats)
    seconds: float = 0.0
    vcs: list[VC] = field(default_factory=list)
    candidates: int = 0
    ratios: dict = field(default_factory=dict)
    loops: tuple[int, int] = (0, 0)
    attempts: list = field(default_factory=list)     # (ratio override, verdict, reason) per attempt
    houdini_queries: int = 0            # solver queries before the final checks


class Engine:
    def __init__(self, arch: Arch, a: equiv.Version, b: equiv.Version, sig: Signature,
                 callee_sigs: dict[int, Signature] | None = None, rodata=None, readonly=None,
                 timeout_ms: int = DEFAULT_TIMEOUT_MS, extra: Callable | None = None,
                 ratios: dict | None = None, keep_smt2: bool = True, lemmas: bool = True,
                 diff_norm: bool = True, budget_s: float = DEFAULT_BUDGET_S, deadline: float | None = None):
        self.arch = arch
        self.sig = sig
        self.callee_sigs = dict(callee_sigs or {})
        self.ret_two = sig.ret_bytes > 8
        self.inputs = Inputs(arch, rodata or [], readonly=readonly)
        self.assume = equiv.assumptions(arch, self.inputs)
        self.fA = analyse(Program(arch, a.code, a.base))
        self.fB = analyse(Program(arch, b.code, b.base))
        self.regs = self.inputs.regs
        self.hvA = havoc_registers(arch, self.regs, self.fA.written, self.fA.has_call)
        self.hvB = havoc_registers(arch, self.regs, self.fB.written, self.fB.has_call)
        self.timeout_ms = timeout_ms
        self.extra = extra
        self.ratio_override = ratios or {}
        self.keep_smt2 = keep_smt2
        self.lemmas = lemmas
        self.diff_norm = diff_norm
        self.stats = Stats()
        self.differ = equiv.Differ(self.inputs, arch, sig)
        self.t0 = time.monotonic()
        self.deadline = deadline if deadline is not None else self.t0 + budget_s
        self._cache: dict = {}

    # ---- states
    def side(self, s):
        return (self.fA, self.hvA) if s == "A" else (self.fB, self.hvB)

    def seg(self, s: str, start: int, ratio: int, assume) -> SegExec:
        f, _ = self.side(s)
        return SegExec(f.prog, self.inputs, s, f.cuts, start, ratio, assume, self.callee_sigs, self.ret_two,
                       self.deadline)

    def entry_state(self, s) -> State:
        f, _ = self.side(s)
        b = f.prog.base
        return State({}, {}, Memory(self.inputs), b, 0, [], [], [b], {b: 1})

    def run_entry(self, s):
        f, _ = self.side(s)
        st = self.entry_state(s)
        if f.prog.base in f.cuts:
            st.cut = True
            st.arrived = f.prog.base
            return [], [st]
        ex = self.seg(s, f.prog.base, 1, self.assume)
        xs, arr = ex.run_from(st)
        self.check_arrivals(ex, arr, f"entry of {s}")
        return xs, arr

    # ---- guards: things the product construction does not model are refused, not assumed away
    def check_arrivals(self, ex: SegExec, arrivals: list[State], where: str) -> None:
        """A state that reaches a cut is replaced by a havoced one in the next segment, so what the havoc
        cannot carry must not be in it: calls (their events and clobbers), stores that may hit read-only
        memory (the crash would be forgotten), and pointers into this function's stack frame (the executor's
        A6 assumes a havoced pointer is not one)."""
        sp = self.regs[self.arch.sp]
        sp_bytes = set(range(sp.offset, sp.offset + sp.size))
        for st in arrivals:
            if st.events:
                raise Unsupported(f"a call on a path to a loop head ({where})")
            if st.ro_faults:
                raise Unsupported(f"a store that may hit read-only memory on a path to a loop head ({where})")
            for off, v in st.regs.items():
                if off not in sp_bytes and ex._carries_sp(v):
                    raise Unsupported(f"a stack-frame pointer is live in a register at a loop head ({where})")
            for _, sv, _ in st.mem.stores:
                if ex._carries_sp(sv):
                    raise Unsupported(f"a stack-frame pointer is stored to memory before a loop head ({where})")

    def havoc_state(self, node: Node, use: list[Cand], proof: bool = True) -> tuple[SegExec, State, SegExec, State, list]:
        """Pre-state pair at `node` under the candidates `use`: fresh symbols for every havoced register,
        definitions substituted (in dependency order), memory per the memory candidates; returns the
        remaining candidates' formulas as facts. The result is never stronger than the conjunction of `use`.
        proof=False is for the analyses that only guess ratios and relevant registers (nothing is concluded
        from their states)."""
        tag = f"n{node.idx[0]}_{node.idx[1]}"
        mems = {c.mem for c in use if c.mem}
        mem0 = self.inputs.mem0
        if "unchanged:A" in mems and "unchanged:B" in mems:
            bases = {"A": mem0, "B": mem0}
        elif "shared" in mems:
            sh = z3.Array(f"h_{tag}_mem", BV64, BV8)
            bases = {"A": mem0 if "unchanged:A" in mems else sh, "B": mem0 if "unchanged:B" in mems else sh}
        else:
            bases = {s: (mem0 if f"unchanged:{s}" in mems else z3.Array(f"h_{tag}_{s}_mem", BV64, BV8))
                     for s in "AB"}
        exs, sts = {}, {}
        for s in "AB":
            f, hv = self.side(s)
            ex = self.seg(s, node.cA if s == "A" else node.cB, 1, self.assume)
            _prepare_run(ex)
            cut = node.cA if s == "A" else node.cB
            if f"stack:{s}" in mems and bases[s] is mem0:
                mem = Memory(self.inputs)               # exactly the entry memory
            else:
                stack = Memory(self.inputs, base=mem0 if f"stack:{s}" in mems else
                               z3.Array(f"h_{tag}_{s}_stack", BV64, BV8))
                mem = Memory(self.inputs, base=bases[s], prev=stack)
            st = State({}, {}, mem, cut, 0, [], [], [cut], {cut: 1})
            for name, off, size in hv:
                bv = z3.BitVec(f"h_{tag}_{s}_{name}", size * 8)
                if name.startswith("byte_"):
                    st.regs[off] = bv
                else:
                    ex.set_reg(st, name, bv)
            exs[s], sts[s] = ex, st
        # choose definitions: greedy in candidate order, no target twice, no dependency cycle
        defs: dict[tuple, Cand] = {}
        facts: list[Cand] = []
        for c in sorted((c for c in use if not c.mem), key=lambda c: bool(c.define and c.define.deps)):
            d = c.define
            if d is None:
                facts.append(c)
                continue
            tgt = (d.side, d.reg)
            if tgt in defs or self._reaches(defs, d.deps, tgt):
                facts.append(c)
                continue
            defs[tgt] = c
        # topological order
        order, seen = [], set()

        def visit(t):
            if t in seen:
                return
            seen.add(t)
            for dep in defs[t].define.deps:
                if dep in defs:
                    visit(dep)
            order.append(t)
        for t in defs:
            visit(t)
        view = View(self.inputs, exs["A"], sts["A"], exs["B"], sts["B"])
        for t in order:
            d = defs[t].define
            ex, st = exs[d.side], sts[d.side]
            cur = ex.reg(st, d.reg)
            val = d.expr(view)
            if d.hi - d.lo + 1 < cur.size():
                parts = []
                if d.hi < cur.size() - 1:
                    parts.append(z3.Extract(cur.size() - 1, d.hi + 1, cur))
                parts.append(val)
                if d.lo > 0:
                    parts.append(z3.Extract(d.lo - 1, 0, cur))
                val = z3.Concat(*parts) if len(parts) > 1 else parts[0]
            ex.set_reg(st, d.reg, val)
        # The executor assumes a value not computed from the entry stack pointer is not a frame address
        # (A6). That is only right for the stack pointer itself if the havoced one is tied to the entry one.
        for s in "AB" if proof else "":
            if not exs[s]._carries_sp(exs[s].reg(sts[s], self.arch.sp)):
                raise Unsupported(f"the stack pointer of {s} is not fixed by the invariant at loop head "
                                  f"{node.cA if s == 'A' else node.cB:#x}")
        pre_facts = [c.f(view) for c in facts]
        return exs["A"], sts["A"], exs["B"], sts["B"], pre_facts

    @staticmethod
    def _reaches(defs, deps, tgt) -> bool:
        todo, seen = list(deps), set()
        while todo:
            t = todo.pop()
            if t == tgt:
                return True
            if t in seen:
                continue
            seen.add(t)
            if t in defs:
                todo.extend(defs[t].define.deps)
        return False

    def run_node(self, node: Node, use: list[Cand]):
        exA, stA, exB, stB, facts = self.havoc_state(node, use)
        assume = self.assume + facts
        ea = self.seg("A", node.cA, node.kA, assume)
        eb = self.seg("B", node.cB, node.kB, assume)
        xa, aa = ea.run_from(stA)
        xb, ab = eb.run_from(stB)
        for p in [*xa, *xb]:
            if p.events:
                raise Unsupported("a call after a loop head (calls in loops are not handled)")
        self.check_arrivals(ea, aa, f"A after node {node.idx}")
        self.check_arrivals(eb, ab, f"B after node {node.idx}")
        return (exA, stA, exB, stB, facts), (ea, xa, aa), (eb, xb, ab)

    # ---- alignment
    def stride(self, s: str, cut: int) -> int:
        key = ("stride", s, cut)
        if key not in self._cache:
            self._cache[key] = self._stride(s, cut)
        return self._cache[key]

    def _stride(self, s: str, cut: int) -> int:
        f, _ = self.side(s)
        node = Node(cut, cut, 1, 1, (0, 0))
        st = self.havoc_state(node, [], proof=False)[1 if s == "A" else 3]
        ex = self.seg(s, cut, 1, self.assume)
        _, arr = ex.run_from(st)
        best = {"load": 0, "store": 0}
        for a in arr:
            if a.arrived != cut:
                continue
            tot = {"load": 0, "store": 0}
            for addr in a.trace:
                for op in f.prog.insn(addr).ops:
                    if op.opcode == OP.LOAD:
                        tot["load"] += op.output.size
                    elif op.opcode == OP.STORE:
                        tot["store"] += op.inputs[2].size
            for k in tot:
                best[k] = max(best[k], tot[k])
        return best["load"] or best["store"] or 0

    def ratio(self, cA, cB) -> tuple[int, int]:
        ia, ib = self.fA.cuts.index(cA), self.fB.cuts.index(cB)
        if (ia, ib) in self.ratio_override:
            r = self.ratio_override[(ia, ib)]
        else:
            sa, sb = self.stride("A", cA), self.stride("B", cB)
            if not sa or not sb:
                r = (1, 1)
            else:
                g = math.gcd(sa, sb)
                r = (sb // g, sa // g)
        if max(r) > MAX_RATIO:
            raise Unsupported(f"alignment ratio {r[0]}:{r[1]} (a vectorised loop against a scalar one) "
                              f"is past the supported {MAX_RATIO}")
        return r

    # ---- candidate generation (tier 0)
    def relevant(self, s: str, cut: int) -> list[str]:
        key = ("relevant", s, cut)
        if key not in self._cache:
            self._cache[key] = self._relevant(s, cut)
        return self._cache[key]

    def _relevant(self, s: str, cut: int) -> list[str]:
        f, _ = self.side(s)
        node = Node(cut, cut, 1, 1, (0, 0))
        st = self.havoc_state(node, [], proof=False)[1 if s == "A" else 3]
        ex = self.seg(s, cut, 1, self.assume)
        xs, arr = ex.run_from(st)
        addrs = set()
        for p in [*xs, *arr]:
            addrs.update(p.trace)
        offs = set()
        for a in addrs:
            for op in f.prog.insn(a).ops:
                for vn in [*op.inputs, op.output]:
                    if vn is not None and vn.space.name == "register":
                        offs.update(range(vn.offset, vn.offset + vn.size))
        out = [n for n in gprs(self.arch, self.regs)
               if any(o in offs for o in range(self.regs[n].offset, self.regs[n].offset + 8))]
        if self.arch.sp not in out:
            out.append(self.arch.sp)
        return out

    def tier0_cands(self, node: Node, entry_pairs: list) -> list[Cand]:
        relA, relB = self.relevant("A", node.cA), self.relevant("B", node.cB)
        regs = [("A", r) for r in relA] + [("B", r) for r in relB]
        cands: list[Cand] = []
        sp = self.arch.sp
        for ra in relA:
            for rb in relB:
                if sp not in (ra, rb):
                    cands.append(eq_cand(ra, rb))
        for ra in relA:
            for rb in relB:
                if sp not in (ra, rb):
                    cands.append(eq_cand(ra, rb, 32))
        stable: dict = {}
        if entry_pairs:
            def val(s, r, exA, stA, exB, stB):
                return (exA.reg(stA, r) if s == "A" else exB.reg(stB, r))

            for s, r in regs:
                vs = [z3.simplify(val(s, r, *p)) for p in entry_pairs]
                if all(v.eq(vs[0]) for v in vs) and _over_inputs(vs[0]):
                    stable[(s, r)] = vs[0]
                    cands.append(const_cand(s, r, vs[0]))
            for su, u in regs:
                for sv, w in regs:
                    if (su, u) == (sv, w) or sp in (u, w):
                        continue
                    for c in (1, -1, 2, 4, 8):
                        vs = [z3.simplify(val(su, u, *p) - z3.BitVecVal(c, 64) * val(sv, w, *p)) for p in entry_pairs]
                        if all(v.eq(vs[0]) for v in vs) and _over_inputs(vs[0]):
                            cands.append(lin_cand(su, u, c, sv, w, vs[0]))
            for (s, r), e in stable.items():
                for m in (1, 2, 3, 4, 5, 6):
                    mask = z3.BitVecVal((1 << m) - 1, 64)
                    cands.append(fact(f"{s}.{r} & {(1 << m) - 1} == ({e}) & {(1 << m) - 1}",
                                      (lambda s, r, e, mask: lambda v: v.r(s, r) & mask == e & mask)(s, r, e, mask),
                                      "auto"))
        for side, rel in (("A", relA), ("B", relB)):
            for x in rel:
                for y in rel:
                    if x == y or self.arch.sp in (x, y):
                        continue
                    cands.append(fact(f"{side}.{x} <u {side}.{y}",
                                      (lambda side, x, y: lambda v: z3.ULT(v.r(side, x), v.r(side, y)))(side, x, y), "auto"))
                    cands.append(fact(f"{side}.{x} <=u {side}.{y}",
                                      (lambda side, x, y: lambda v: z3.ULE(v.r(side, x), v.r(side, y)))(side, x, y), "auto"))
        cands += mem_candidates()
        return cands

    # ---- Houdini
    def over_budget(self):
        return time.monotonic() > self.deadline

    def qtimeout(self) -> int:
        """Per-query timeout: the configured one, but never past the search deadline (1 s floor)."""
        return int(max(1, min(self.timeout_ms, max(1000.0, (self.deadline - time.monotonic()) * 1000))))

    def check_post(self, pre_facts, conds, post_cands: list[Cand], view: View) -> list[Cand]:
        """Return the candidates of the target node that some state allowed by the premises falsifies, or that
        the solver could not show to hold (unknown counts as falsified: the candidate is dropped)."""
        live = [c for c in post_cands if c.alive]
        if not live:
            return []
        posts = [c.f(view) for c in live]
        r, m, _, _ = solve([*self.assume, *pre_facts, *conds, z3.Not(z3.And(*posts))], self.stats, self.qtimeout(),
                           self.diff_norm)
        if r == z3.unsat:
            return []
        if r == z3.sat:
            bad = [c for c, p in zip(live, posts) if z3.is_false(m.eval(p, model_completion=True))]
            if bad:
                return bad
        # unknown (or a model that falsifies none: never trust it): check one candidate at a time
        bad = []
        for c, p in zip(live, posts):
            if self.over_budget():          # out of time: nothing more is shown, so the rest is dropped
                bad.append(c)
                continue
            r1, _, _, _ = solve([*self.assume, *pre_facts, *conds, z3.Not(p)], self.stats, self.qtimeout(),
                                self.diff_norm)
            if r1 != z3.unsat:
                bad.append(c)
        return bad

    def prove(self) -> Outcome:
        out = Outcome(FAILED, stats=self.stats)
        try:
            return self._prove(out)
        except Unsupported as e:
            out.verdict, out.reason = UNSUPPORTED, str(e)
            return out
        except OutOfTime:
            out.verdict, out.reason = FAILED, "time budget exhausted during symbolic execution"
            return out
        except Exception as e:                                   # noqa: BLE001 - anything else is a failed search
            # An engine bug or a Z3 failure: a failed search, never a proof.
            out.verdict, out.reason = FAILED, f"internal error: {type(e).__name__}: {e}"
            return out
        finally:
            out.seconds = time.monotonic() - self.t0

    def _prove(self, out: Outcome) -> Outcome:
        out.loops = (len(self.fA.cuts), len(self.fB.cuts))
        if not self.fA.cuts and not self.fB.cuts:
            out.verdict = NOLOOP
            out.reason = "neither version has a loop"
            return out
        for s, f in (("A", self.fA), ("B", self.fB)):
            if f.has_indirect:
                raise Unsupported(f"{s} has an indirect jump (a jump table): its loop heads cannot be found")
        xA0, aA0 = self.run_entry("A")
        xB0, aB0 = self.run_entry("B")
        nodes: dict[tuple, Node] = {}
        entry_pairs: dict[tuple, list] = {}
        exA_e = self.seg("A", self.fA.prog.base, 1, self.assume)
        exB_e = self.seg("B", self.fB.prog.base, 1, self.assume)
        _prepare_run(exA_e)
        _prepare_run(exB_e)

        def add(cA, cB):
            if (cA, cB) not in nodes:
                kA, kB = self.ratio(cA, cB)
                nodes[(cA, cB)] = Node(cA, cB, kA, kB, (self.fA.cuts.index(cA), self.fB.cuts.index(cB)))
                return True
            return False
        for a in aA0:
            for b in aB0:
                entry_pairs.setdefault((a.arrived, b.arrived), []).append((exA_e, a, exB_e, b))
                add(a.arrived, b.arrived)

        def fill(n: Node, seeds=()):
            # Nodes reached from the entry learn stable values from the entry arrivals; a node found later
            # (A's second loop against B's first, say) learns them from the arrival that found it. Only a
            # heuristic: whatever it proposes is checked like any other candidate.
            n.cands = self.tier0_cands(n, entry_pairs.get(n.key) or list(seeds))
            if self.extra:
                # Untrusted candidates: facts only (no substitution form), dropped like any other if not inductive.
                n.cands += [fact(c.name, c.f, c.source) for c in self.extra(n, self) or []]
            out.candidates += len(n.cands)
        for n in nodes.values():
            fill(n)

        # ---- Houdini: drop candidates until a fixpoint
        while True:
            out.rounds += 1
            if self.over_budget():
                out.reason = "time budget exhausted during Houdini"
                return out
            dropped = 0
            for (cA, cB), pairs in entry_pairs.items():           # initiation
                tgt = nodes[(cA, cB)]
                for exA, a, exB, b in pairs:
                    view = View(self.inputs, exA, a, exB, b)
                    for c in self.check_post([], [*a.cond, *b.cond], tgt.cands, view):
                        c.alive = False
                        dropped += 1
            # consecution (a feasible cut pair that is no node yet becomes a new node: lazy discovery)
            new_nodes: list = []
            seeds: dict = {}
            for n in list(nodes.values()):
                if self.over_budget():
                    out.reason = "time budget exhausted during Houdini"
                    return out
                use = [c for c in n.cands if c.alive]
                pre, (ea, xa, aa), (eb, xb, ab) = self.run_node(n, use)
                facts = pre[4]
                for a in aa:
                    for b in ab:
                        tgt = nodes.get((a.arrived, b.arrived))
                        if tgt is None:
                            if (a.arrived, b.arrived) not in new_nodes:
                                r, _, _, _ = solve([*self.assume, *facts, *a.cond, *b.cond], self.stats,
                                                   self.qtimeout(), self.diff_norm)
                                if r != z3.unsat:
                                    new_nodes.append((a.arrived, b.arrived))
                                    seeds[(a.arrived, b.arrived)] = [(ea, a, eb, b)]
                            continue
                        view = View(self.inputs, ea, a, eb, b)
                        for c in self.check_post(facts, [*a.cond, *b.cond], tgt.cands, view):
                            c.alive = False
                            dropped += 1
            for k in new_nodes:
                add(*k)
                fill(nodes[k], seeds[k])
            if not dropped and not new_nodes:
                break
        out.nodes = [(f"A#{n.idx[0]}@{n.cA:#x}", f"B#{n.idx[1]}@{n.cB:#x}", f"{n.kA}:{n.kB}") for n in nodes.values()]
        out.ratios = {f"A#{n.idx[0]}/B#{n.idx[1]}": (n.kA, n.kB) for n in nodes.values()}
        out.survivors = {f"A#{n.idx[0]}/B#{n.idx[1]}": [c.name for c in n.cands if c.alive] for n in nodes.values()}

        # ---- the proof proper: every query again, from the survivors alone, each must be unsat
        out.houdini_queries = self.stats.queries
        failures: list[str] = []

        def vc(kind, where, fs):
            r, _, s, norm = solve(fs, self.stats, self.qtimeout(), self.diff_norm)
            rec = VC(kind, where, str(r), None)
            if self.keep_smt2:
                rec.smt2 = s.to_smt2()
                o = z3.Solver()
                o.add(*fs)
                rec.original_smt2 = o.to_smt2()
                if self.lemmas and norm is not None and r == z3.unsat:
                    rec.lemmas_smt2 = equiv.lemma_certificate(norm, f"{kind} at {where}")
            out.vcs.append(rec)
            if r != z3.unsat:
                failures.append(f"{kind} at {where}: {r}")

        def posts_vc(kind, where, facts, conds, tgt: Node, view: View):
            posts = [c.f(view) for c in tgt.cands if c.alive]
            if posts:
                vc(kind, where, [*self.assume, *facts, *conds, z3.Not(z3.And(*posts))])

        def pairs_vcs(where, facts, xa, aa, xb, ab):
            for pa in xa:
                for pb in xb:
                    parts = self.differ.parts(pa, pb)
                    vc("exit", where, [*self.assume, *facts, *pa.cond, *pb.cond, z3.Or(*[c for _, c in parts])])
                for b in ab:
                    vc("alignment (A exits, B at a cut)", where, [*self.assume, *facts, *pa.cond, *b.cond])
            for a in aa:
                for pb in xb:
                    vc("alignment (A at a cut, B exits)", where, [*self.assume, *facts, *a.cond, *pb.cond])
                for b in ab:
                    if (a.arrived, b.arrived) not in nodes:
                        vc("alignment (cut pair is not a node)", where, [*self.assume, *facts, *a.cond, *b.cond])

        for (cA, cB), pairs in entry_pairs.items():
            tgt = nodes[(cA, cB)]
            for exA, a, exB, b in pairs:
                posts_vc("initiation", f"A#{tgt.idx[0]}/B#{tgt.idx[1]}", [], [*a.cond, *b.cond], tgt,
                         View(self.inputs, exA, a, exB, b))
        pairs_vcs("entry", [], xA0, aA0, xB0, aB0)
        for n in list(nodes.values()):
            if self.over_budget():
                out.reason = "time budget exhausted during the final checks"
                return out
            use = [c for c in n.cands if c.alive]
            pre, (ea, xa, aa), (eb, xb, ab) = self.run_node(n, use)
            where = f"A#{n.idx[0]}/B#{n.idx[1]}"
            for a in aa:
                for b in ab:
                    tgt = nodes.get((a.arrived, b.arrived))
                    if tgt is not None:
                        posts_vc("consecution", f"{where} -> A#{tgt.idx[0]}/B#{tgt.idx[1]}", pre[4],
                                 [*a.cond, *b.cond], tgt, View(self.inputs, ea, a, eb, b))
            pairs_vcs(where, pre[4], xa, aa, xb, ab)
        if failures:
            out.reason = "; ".join(failures[:4]) + (f" (+{len(failures) - 4} more)" if len(failures) > 4 else "")
            return out
        out.verdict = PROVEN
        return out


# --------------------------------------------------------------------------- entry points

def _ratio_attempts(eng: Engine) -> list[dict | None]:
    """None = ratios from the strides. For one loop on each side, then the ladder of small ratios (a gcd
    unrolled twice has no loads or stores, so its stride says nothing)."""
    out: list[dict | None] = [None]
    if len(eng.fA.cuts) == 1 and len(eng.fB.cuts) == 1:
        out += [{(0, 0): r} for r in RATIO_LADDER]
    return out


def find_invariant(arch: Arch, a: equiv.Version, b: equiv.Version, sig: Signature,
                   callee_sigs: dict[int, Signature] | None = None,
                   rodata: list[tuple[int, bytes]] | None = None, timeout_ms: int = DEFAULT_TIMEOUT_MS,
                   readonly: list[tuple[int, int]] | None = None, budget_s: float = DEFAULT_BUDGET_S,
                   extra: Callable | None = None, keep_smt2: bool = True, lemmas: bool = True) -> Outcome:
    """The search with its full report. PROVEN only if every initiation, consecution, exit and alignment
    query was unsat. Never raises for a function the engine cannot handle: the Outcome says why."""
    t0 = time.monotonic()
    deadline = t0 + budget_s
    out = Outcome(UNSUPPORTED)
    if sig.has_float:
        out.reason = "floating-point or vector values (the prover does not compare them yet)"
        return out
    try:
        probe = Engine(arch, a, b, sig, callee_sigs, rodata, readonly, timeout_ms, extra, None, keep_smt2,
                       lemmas, True, budget_s, deadline)
        attempts = _ratio_attempts(probe)
    except Unsupported as e:
        out.reason = str(e)
        return out
    except Exception as e:                                       # noqa: BLE001 - see Engine.prove
        out.verdict, out.reason = FAILED, f"internal error: {type(e).__name__}: {e}"
        return out
    last: Outcome | None = None
    for i, ratios in enumerate(attempts):
        if i and time.monotonic() > deadline:
            break
        eng = probe if i == 0 else Engine(arch, a, b, sig, callee_sigs, rodata, readonly, timeout_ms, extra,
                                          ratios, keep_smt2, lemmas, True, budget_s, deadline)
        o = eng.prove()
        o.attempts = (last.attempts if last else []) + [(ratios, o.verdict, o.reason)]
        o.seconds = time.monotonic() - t0
        last = o
        if o.verdict == PROVEN or o.verdict in (UNSUPPORTED, NOLOOP):
            break
    assert last is not None
    if last.verdict != PROVEN and len(last.attempts) > 1:
        last.reason = f"{last.reason} (tried {len(last.attempts)} alignment ratios)"
    return last


def prove_loops(arch: Arch, version_a: equiv.Version, version_b: equiv.Version, sig: Signature,
                callee_sigs: dict[int, Signature] | None = None,
                rodata: list[tuple[int, bytes]] | None = None, timeout_ms: int = DEFAULT_TIMEOUT_MS, *,
                readonly: list[tuple[int, int]] | None = None, budget_s: float = DEFAULT_BUDGET_S,
                extra: Callable | None = None) -> equiv.Result | None:
    """Try to upgrade a loop pair from BOUNDED to an unbounded PROVEN.

    Same arguments as `equiv.check` (`readonly` as there; `budget_s` bounds the whole search; `timeout_ms` is
    per solver query). Returns an `equiv.Result` with verdict PROVEN, `bound=None` and a certificate (`smt2`:
    the initiation, consecution, exit and alignment queries as SMT-LIB, each expected `unsat`; `original_smt2`
    the same before normalisation; `lemmas_smt2` the rewrite lemmas), or None when no invariant was found
    (unsupported shape, solver timeout, wrong recovery, anything else). None never says the versions differ:
    keep the BOUNDED/COUNTEREXAMPLE verdict `equiv.check` gave.
    """
    o = find_invariant(arch, version_a, version_b, sig, callee_sigs, rodata, timeout_ms, readonly, budget_s, extra)
    if o.verdict != PROVEN:
        return None
    return result_of(arch, version_a, version_b, o)


def result_of(arch: Arch, a: equiv.Version, b: equiv.Version, o: Outcome) -> equiv.Result:
    head = [
        f"; drdoom loop-invariant certificate ({arch.name})",
        f"; A = {a.label} @ {a.base:#x} ({len(a.code)} bytes), B = {b.label} @ {b.base:#x} ({len(b.code)} bytes)",
        "; UNBOUNDED: equal for every number of loop iterations. Each block below must answer unsat:",
        ";   initiation   the entry paths establish the invariant at the first loop heads reached",
        ";   consecution  from any state pair satisfying the invariant, one product step re-establishes it",
        ";   exit         when both versions leave, they are indistinguishable (return value, callee-saved",
        ";                registers, memory outside the stack frame, calls)",
        ";   alignment    one version leaving while the other is at a loop head is infeasible",
        "; Bit-vector arithmetic is in drdoom's linear normal form (identities only); original_smt2 has the",
        "; queries before the rewrites and lemmas_smt2 one lemma per rewrite.",
        f"; product nodes (loop head of A, of B, trips A:B): {o.nodes}",
    ]
    for k, names in o.survivors.items():
        head.append(f"; invariant at {k}: {len(names)} facts")
        head += [f";   {n}" for n in names[:60]]
        if len(names) > 60:
            head.append(f";   ... {len(names) - 60} more")

    def blocks(field_name: str) -> str:
        parts = []
        for i, v in enumerate(o.vcs):
            text = getattr(v, field_name)
            if text:
                parts.append(f"; VC {i}: {v.kind} at {v.where}: expected unsat\n(push 1)\n{text}\n(pop 1)")
        return "\n".join(parts) + "\n"
    kinds = sorted({v.kind.split(" ")[0] for v in o.vcs})
    smt2 = "\n".join(head) + "\n(set-logic QF_ABV)\n" + blocks("smt2")
    original = "\n".join(head[:2]) + "\n; the same queries before normalisation\n" + blocks("original_smt2")
    lemmas = "".join(f"; VC {i}\n{v.lemmas_smt2}" for i, v in enumerate(o.vcs) if v.lemmas_smt2) or None
    return equiv.Result(
        equiv.PROVEN,
        f"loop invariant: equal for every number of iterations ({len(o.vcs)} checks: {', '.join(kinds)})",
        paths=o.loops, seconds=o.seconds, smt2=smt2, bound=None,
        original_smt2=original if o.vcs and o.vcs[0].original_smt2 else None, lemmas_smt2=lemmas,
        assumptions=[*equiv._assumption_text(arch), *EXTRA_ASSUMPTIONS])


def check_certificate(text: str, timeout_ms: int = 60000) -> tuple[int, list[str]]:
    """Re-check a certificate (`Result.smt2` or `.original_smt2`) block by block with a fresh solver:
    returns (blocks checked, the ones that were not unsat). Needs no trust in anything above."""
    import re
    blocks = re.findall(r"; VC (\d+): (.*?): expected unsat\n\(push 1\)\n(.*?)\n\(pop 1\)", text, re.S)
    bad = []
    for i, name, body in blocks:
        s = z3.Solver()
        s.set("timeout", timeout_ms)
        s.from_string(body)
        r = s.check()
        if r != z3.unsat:
            bad.append(f"VC {i} {name} ({r})")
    return len(blocks), bad
