"""Among the counterexamples of a query, prefer one the emulator can run.

The solver's memory is total, so a model may put a dereferenced pointer anywhere: at a non-canonical or
huge address (x86 Unicorn cuts addresses to 52 bits), on top of the code, or on another object. Such a
counterexample is real in the model and cannot be confirmed by replay. prefer() takes the query's solver
and the model already found, and looks for a model that also satisfies some soft constraints. It only ever
adds constraints to a satisfiable query, so every model it returns is a counterexample of that query, and it
returns the model it was given when nothing better is found. It never decides a verdict.
"""

from __future__ import annotations

import z3

from drdoom.symex import PathResult, _work, budget

# Tried in this order; a constraint accepted earlier is never given up for a later one.
LOW = 1 << 47               # end of canonical user space
NULL_END = 0x10000          # no pointers into the first 64 KiB (null and near-null)
MAX_APART = 24              # symbolic address bases compared pairwise for overlap (quadratic)
APART = 0x1000              # how far two different bases are kept from each other
SMALL = 1 << 16             # "small integer" argument values: -SMALL < v < SMALL
TOTAL_RLIMIT = 60_000_000   # all of prefer()'s solver calls together (z3 units; a used-up budget keeps the best)
CHECK_RLIMIT = 20_000_000   # one call (smaller loses replays, larger only waits longer on hard queries: REPORT.md)
ROUNDS = 12                 # unsat cores dropped per tier before the tier is given up


def _base(a: z3.BitVecRef) -> z3.BitVecRef:
    """The address without its constant offset."""
    if z3.is_app_of(a, z3.Z3_OP_BADD) and a.num_args() == 2:
        x, y = a.arg(0), a.arg(1)
        if z3.is_bv_value(x):
            return y
        if z3.is_bv_value(y):
            return x
    return a


def _accesses(paths: list[PathResult]) -> list[tuple[z3.BitVecRef, int, z3.BoolRef]]:
    """(address, bytes, condition under which some path uses it) for every access through an address that is
    not a constant: a constant is the code's own choice (a global), not the model's."""
    seen: dict[tuple[int, int], tuple[z3.BitVecRef, int, dict]] = {}
    for p in paths:
        cond = z3.And(*p.cond) if p.cond else z3.BoolVal(True)
        targets = [(e.target, 1) for e in p.events]          # a call through a pointer jumps there
        for addr, n in [*p.accesses, *targets]:
            if z3.is_bv_value(addr):
                continue
            seen.setdefault((addr.get_id(), n), (addr, n, {}))[2].setdefault(cond.get_id(), cond)
    return [(a, n, z3.Or(*c.values()) if len(c) > 1 else next(iter(c.values()))) for a, n, c in seen.values()]


def _tiers(paths, sp0: z3.BitVecRef, images, args, keep, probes) -> list[list[z3.BoolRef]]:
    acc = _accesses(paths)
    when = lambda c, f: z3.Implies(c, f)  # noqa: E731
    low = [when(c, z3.ULE(a, LOW - n)) for a, n, c in acc]
    # The addresses the query compares the two memories at. When the difference is elsewhere (in the calls, say)
    # they are free, the byte there still goes into the counterexample, and one pinned at or above 2^52 makes an
    # x86-64 replay inconclusive as soon as it touches the page with the same low 52 bits (the null page, say).
    low += [z3.ULT(p, LOW) for p in probes]

    def clear(a: z3.BitVecRef, n: int) -> z3.BoolRef:
        """Outside the null pages, the images and the stack around the entry stack pointer."""
        out = [z3.UGE(a, NULL_END), z3.Not(z3.ULT(a - (sp0 - NULL_END), 2 * NULL_END))]
        out += [z3.Not(z3.ULT(a - (lo - n + 1), hi - lo + n - 1)) for lo, hi in images]
        return z3.And(*out)

    outside = [when(c, clear(a, n)) for a, n, c in acc]
    aligned = [when(c, a & (n - 1) == 0) for a, n, c in acc if n in (2, 4, 8, 16)]
    bases: dict[int, tuple[z3.BitVecRef, list]] = {}
    for a, _, c in acc:
        b = _base(a)
        bases.setdefault(b.get_id(), (b, []))[1].append(c)
    picked = [(b, z3.Or(*cs)) for b, cs in list(bases.values())[:MAX_APART]]
    apart = [when(z3.And(ci, cj), z3.And(z3.UGE(bi - bj, APART), z3.UGE(bj - bi, APART)))
             for i, (bi, ci) in enumerate(picked) for bj, cj in picked[i + 1:]]
    # equiv._friendly_model's own wishes, kept: what is above a narrow argument is junk a real callee ignores.
    plain = [z3.ULT(v, 1 << 32 if nbytes <= 4 else LOW) for v, nbytes in args if v.size() == 64]
    small = []
    for v, nbytes in args:                                   # an argument used as a pointer just drops out
        w = 8 * min(nbytes, v.size() // 8)
        if w > 17:                                          # narrower ones are small already
            x = v if w == v.size() else z3.Extract(w - 1, 0, v)
            small.append(z3.ULT(x + (SMALL - 1), 2 * SMALL - 1))
    return [list(keep), plain, low, outside, aligned, apart, small]


def prefer(s: z3.Solver, model: z3.ModelRef, paths: list[PathResult], sp0: z3.BitVecRef,
           images: list[tuple[int, int]], args: list[tuple[z3.BitVecRef, int]],
           keep: list[z3.BoolRef] = (), probes: list[z3.BitVecRef] = ()) -> z3.ModelRef:
    """A model of s's assertions satisfying as many preferences as found within TOTAL_RLIMIT, else `model`.

    Greedy, tier by tier: all of a tier's constraints are assumed at once; when that is unsatisfiable the
    ones in the unsat core are dropped and the rest tried again; what holds is kept for the later tiers.
    keep: the caller's own preferences (tried first). images: [lo, hi) ranges of both binaries. probes: the free
    addresses at which the query compares memory."""
    best, accepted, spent, count = model, [], 0, 0
    budget(s, CHECK_RLIMIT)
    try:
        for tier in _tiers(paths, sp0, images, args, keep, probes):
            lits = []
            for f in tier:
                lit = z3.Bool(f"prefer!{count}")
                count += 1
                s.add(z3.Implies(lit, f))       # inert unless assumed: the query is unchanged
                lits.append(lit)
            for _ in range(ROUNDS):
                if not lits or spent >= TOTAL_RLIMIT:
                    break
                before = _work(s)
                r = s.check(*accepted, *lits)
                spent += _work(s) - before
                if r == z3.sat:
                    best, accepted = s.model(), accepted + lits
                    break
                if r != z3.unsat:
                    break                       # out of budget: skip this tier
                core = {c.get_id() for c in s.unsat_core()}
                rest = [x for x in lits if x.get_id() not in core]
                if len(rest) == len(lits):
                    break
                lits = rest
    except z3.Z3Exception:
        pass                                    # best is still a model of the query
    return best

