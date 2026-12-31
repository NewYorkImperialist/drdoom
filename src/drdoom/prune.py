"""Drop the stack tests that the query's own facts already answer, with a lemma for every step.

After a call, each byte the function reads is a chain of "is this address in my stack window / a saved
slot?" tests (symex.Memory). Assumption A6 answers them, but it is stated once per access inside each path
pair, and in a loop that calls a function each round the solver works it out again for every byte until its
budget is gone. Pruner replaces such a test by the constant it has wherever it stands.

Why each replacement is implied. A test p is replaced by v only when
    (assumptions about sp0 and the arguments: A2, A3) and (facts in scope) and p != v
is unsat. The facts in scope are the conjuncts, taken before the one being rewritten, of the Ands that
enclose p: a path condition (A6 among them), or the "probe outside the stack window" of the compared part.
And(f, g) equals And(f, g') whenever f implies g = g', and the conjunct that supplies a fact stays in the
formula (rewritten only under earlier ones, so two conjuncts can't erase each other). Nothing is added to
the query; the result is equivalent to it under its own assumptions. A6b's conditions are never used.

What makes it checkable without trusting this module. Every step is a lemma, valid for all values of its
variables, of the form (facts => old = new):
  * a test: the assumptions => (facts => test = v), with every subterm that isn't stack arithmetic replaced
    by a variable;
  * a rule: from (facts_i => child_i = child_i') to (facts => op(children) = op(children') simplified), by
    propositional identities alone.
The lemmas go into <name>.lemmas.smt2 and their instances into <name>.link.smt2 with the normaliser's
(equiv.lemma_certificate, link_certificate): recheck/recheck.py checks each lemma unsat and derives the
rewritten query from the original one by congruence closure and unit propagation.

The feasibility queries (<name>.feasible.smt2, the side questions about the loop bound) are rewritten by the
same steps (equiv._pruned_feasibility). Their blocks stay as they are; the rewritten ones are a second way to
prove them (<name>.feasible.pruned.smt2), tied by <name>.feasible.link.smt2.
"""

from __future__ import annotations

import sys
from dataclasses import dataclass

import z3
import z3.z3core as _z3c

# Work budget of one test's question (tiny bit-vector queries; undecided: the test stays).
RLIMIT = 2_000_000

# The operators kept when a term is abstracted for a lemma; everything else becomes a variable.
_KEEP = frozenset({
    z3.Z3_OP_AND, z3.Z3_OP_OR, z3.Z3_OP_NOT, z3.Z3_OP_IMPLIES, z3.Z3_OP_EQ, z3.Z3_OP_DISTINCT,
    z3.Z3_OP_ULEQ, z3.Z3_OP_ULT, z3.Z3_OP_UGEQ, z3.Z3_OP_UGT,
    z3.Z3_OP_SLEQ, z3.Z3_OP_SLT, z3.Z3_OP_SGEQ, z3.Z3_OP_SGT,
    z3.Z3_OP_BADD, z3.Z3_OP_BSUB, z3.Z3_OP_BNEG, z3.Z3_OP_BMUL,
})
# Operators z3 keeps as one application of many arguments.
_FLAT = frozenset({z3.Z3_OP_CONCAT, z3.Z3_OP_BADD, z3.Z3_OP_BMUL, z3.Z3_OP_BOR, z3.Z3_OP_BAND, z3.Z3_OP_BXOR})
# The largest abstracted conjunct used as a fact (address conditions are far smaller).
_MAX_FACT = 400


@dataclass
class Lemma:
    """As equiv.Lemma: hyps -> concl for all values of its variables."""
    name: str
    hyps: list
    concl: z3.BoolRef


class Failed(Exception):
    """A step's own lemma did not check: nothing is rewritten."""


def _solver() -> z3.Solver:
    """For the small quantifier-free bit-vector questions here (z3's core solver, without preprocessing: the
    fastest of those tried on them)."""
    s = z3.SimpleSolver()
    s.set("rlimit", RLIMIT)
    return s


def _update(e: z3.ExprRef, args: list) -> z3.ExprRef:
    """e's operator applied to args."""
    ctx = e.ctx
    arr = (z3.Ast * len(args))(*[a.as_ast() for a in args])
    return z3.z3._to_expr_ref(_z3c.Z3_update_term(ctx.ref(), e.as_ast(), len(args), arr), ctx)


def _eq(a: z3.ExprRef, b: z3.ExprRef) -> z3.BoolRef:
    """(= a b) in that order. Python's == swaps the sides when b is a numeral and a is not (a subclass's __eq__
    is tried first), and the link check compares terms as written."""
    return z3.BoolRef(_z3c.Z3_mk_eq(a.ctx.ref(), a.as_ast(), b.as_ast()), a.ctx)


def _simplified(n: z3.ExprRef) -> z3.ExprRef:
    """n with the constants among its arguments folded away (and/or/not/ite only)."""
    kind, args = n.decl().kind(), n.children()
    if kind == z3.Z3_OP_NOT:
        if z3.is_true(args[0]):
            return z3.BoolVal(False)
        if z3.is_false(args[0]):
            return z3.BoolVal(True)
    elif kind in (z3.Z3_OP_AND, z3.Z3_OP_OR):
        unit, zero = (z3.is_true, z3.is_false) if kind == z3.Z3_OP_AND else (z3.is_false, z3.is_true)
        if any(zero(a) for a in args):
            return z3.BoolVal(kind == z3.Z3_OP_OR)
        rest = [a for a in args if not unit(a)]
        if len(rest) != len(args):
            if not rest:
                return z3.BoolVal(kind == z3.Z3_OP_AND)
            if len(rest) == 1:
                return rest[0]
            # a new application: Z3_update_term keeps the arity, so it refuses fewer arguments
            return z3.And(*rest) if kind == z3.Z3_OP_AND else z3.Or(*rest)
    elif kind == z3.Z3_OP_ITE:
        c, a, b = args
        if z3.is_true(c) or a.eq(b):
            return a
        if z3.is_false(c):
            return b
    return n


def _guarded(facts: list, concl: z3.BoolRef) -> z3.BoolRef:
    if not facts:
        return concl
    return z3.Implies(facts[0] if len(facts) == 1 else z3.And(*facts), concl)


# Answers to the questions of Pruner._ask, shared by every Pruner: one check asks about the same loop several
# times (label variants, other bounds), and the terms are the same ones each time. The formulas are kept with the
# answer, so their ids stay theirs.
_ASKED: dict[tuple, tuple] = {}
_ASKED_MAX = 50_000

_TRUE, _FALSE = z3.BoolVal(True), z3.BoolVal(False)
_CONSTANT_BOOLS = frozenset({_TRUE.get_id(), _FALSE.get_id()})


def _is_const_bool(t) -> bool:
    return t.get_id() in _CONSTANT_BOOLS


class Pruner:
    """One rewrite of one goal. lemmas and instances are what the certificate needs for it."""

    def __init__(self, assume: list, sp0: z3.BitVecRef, skip: z3.BoolRef | None = None,
                 expired=lambda: False, prefix: str = ""):
        """assume: the query's assumptions; skip: a switch (A6b's) whose conditions are never used as facts;
        expired: the check's time budget ran out; prefix: starts each lemma's name, so that the lemmas of
        several rewrites can share one lemma file."""
        self.sp0 = sp0
        self.skip = None if skip is None else skip.get_id()
        self.expired = expired
        self.prefix = prefix
        self.lemmas: list[Lemma] = []
        self.instances: list[tuple[str, list]] = []
        self.replaced = 0
        self._by_shape: dict[tuple, str] = {}     # a lemma's formulas (hash-consed) -> its name
        self._children: dict[int, list] = {}
        self._seen: set[tuple] = set()
        self._keep: list = []                   # every term an id-keyed cache refers to
        self._sp: dict[int, tuple[bool, bool, bool]] = {}      # (has sp0, has skip, has a load)
        self._leaves: dict[int, frozenset] = {}
        self._origin: dict[int, int] = {}       # a rewritten term -> the term it came from
        self._keys: dict[int, frozenset] = {}
        self._memo: dict[tuple, tuple] = {}
        self._decided: dict[tuple, tuple | None] = {}
        # The assumptions that speak of the stack pointer (A2, A3).
        # Not the image ranges (disjunctions no test has needed, that slow every question) nor definitions.
        self.assume = [f for f in assume if self._flags(f)[0] and not self._flags(f)[1]
                       and not z3.is_or(f) and not (z3.is_eq(f) and z3.is_bool(f.arg(0)))]

    # ------------------------------------------------------------------ term facts

    def _kids(self, e) -> list:
        """e.children(), made once per term (the wrappers dominate the running time otherwise)."""
        hit = self._children.get(e.get_id())
        if hit is None:
            hit = self._children[e.get_id()] = (e, e.children())      # e kept: its id stays unique
        return hit[1]

    def _flags(self, root) -> tuple[bool, bool, bool]:
        todo = [root]
        while todo:
            e = todo[-1]
            i = e.get_id()
            if i in self._sp:
                todo.pop()
                continue
            kids = self._kids(e)
            missing = [c for c in kids if c.get_id() not in self._sp]
            if missing:
                todo.extend(missing)
                continue
            todo.pop()
            sp, skip, load = e.eq(self.sp0), i == self.skip, z3.is_app_of(e, z3.Z3_OP_SELECT)
            for c in kids:
                a, b, d = self._sp[c.get_id()]
                sp, skip, load = sp or a, skip or b, load or d
            self._sp[i] = (sp, skip, load)
            self._keep.append(e)
        return self._sp[root.get_id()]

    def _abstract(self, t, env: dict) -> z3.ExprRef:
        """t with every subterm that is not address arithmetic, a comparison or a connective replaced by a
        variable (env: term id -> (term, variable), shared by the formulas of one lemma)."""
        i = t.get_id()
        hit = env.get(i)
        if hit is not None:
            return hit[1]
        if t.eq(self.sp0) or z3.is_bv_value(t) or _is_const_bool(t):
            return t
        kids = self._kids(t)
        if kids and t.decl().kind() in _KEEP and \
                (t.decl().kind() != z3.Z3_OP_BMUL or any(z3.is_bv_value(c) for c in kids)):
            out = [self._abstract(c, env) for c in kids]
            return t if all(a.eq(b) for a, b in zip(out, kids)) else _update(t, out)
        v = z3.Const(f"v{len(env)}", t.sort())
        env[i] = (t, v)
        return v

    def _leaf_ids(self, t) -> frozenset:
        """The terms _abstract would replace in t."""
        hit = self._leaves.get(t.get_id())
        if hit is None:
            env: dict = {}
            self._abstract(t, env)
            hit = self._leaves[t.get_id()] = frozenset(env)
            self._keep.append(t)
        return hit

    def _key_leaves(self, root) -> frozenset:
        """The leaves (as they were before rewriting) of the comparisons with the stack pointer inside root:
        which facts can matter for rewriting it."""
        todo = [root]
        while todo:
            e = todo[-1]
            i = e.get_id()
            if i in self._keys:
                todo.pop()
                continue
            missing = [c for c in self._kids(e) if c.get_id() not in self._keys]
            if missing:
                todo.extend(missing)
                continue
            todo.pop()
            out: set = set()
            for c in self._kids(e):
                out |= self._keys[c.get_id()]
            if z3.is_bool(e) and self._flags(e)[0] and e.num_args() and not (z3.is_and(e) or z3.is_or(e)):
                out |= {self._origin.get(x, x) for x in self._leaf_ids(e)}
            self._keys[i] = frozenset(out)
            self._keep.append(e)
        return self._keys[root.get_id()]

    # ------------------------------------------------------------------ lemmas

    def _add(self, kind: str, hyps: list, concl: z3.BoolRef, binds: list, proven: bool = False) -> None:
        """One lemma (written once per shape: its variables are numbered in order) and one instance of it."""
        shape = (concl.get_id(), *[h.get_id() for h in hyps])
        name = self._by_shape.get(shape)
        if name is None:
            if not proven:
                # A rule is congruence and propositional identities: z3's default solver, whose preprocessing
                # substitutes the equalities (the core solver bit-blasts a multiplication under them).
                s = z3.Solver()
                s.set("rlimit", RLIMIT)
                s.add(*hyps, z3.Not(concl))
                if s.check() != z3.unsat:
                    raise Failed(f"a {kind} lemma of the stack-test rewrite did not check")
            name = self._by_shape[shape] = f"{self.prefix}prune {kind} {len(self.lemmas)}"
            self.lemmas.append(Lemma(name, hyps, concl))      # keeps the formulas, so their ids stay theirs
        key = (name, *[t.get_id() for _, t in binds])
        if key not in self._seen:
            self._seen.add(key)
            self.instances.append((name, binds))

    def _rule(self, old, steps: list, built_from: list, facts: tuple):
        """The rule step: from (guard_i => x_i = y_i) for the changed children (steps: (x, y, guard)) to
        facts => old = simplify(old's operator over the y's)."""
        env: dict = {}

        def var(t):
            if _is_const_bool(t):
                return t
            hit = env.get(t.get_id())
            if hit is None:
                hit = env[t.get_id()] = (t, z3.Const(f"x{len(env)}", t.sort()))
            return hit[1]

        xs = [var(x) for x, _, _ in steps]
        ys = [var(y) for y in built_from]
        hyps = [_guarded([var(f) for f in g], _eq(var(x), var(y))) for x, y, g in steps if not x.eq(y)]
        hyps = list({h.get_id(): h for h in hyps}.values())
        out = _simplified(_update(old, ys))
        concl = _guarded([var(f) for f in facts], _eq(_update(old, xs), out))
        self._add("rule", hyps, concl, [(v, t) for t, v in env.values()])

    def _decide(self, p, scope: tuple):
        """(value, facts used) when the assumptions and facts in scope fix p, else None."""
        leaves = set(self._leaf_ids(p))
        rest = list(scope)
        near: list = []
        grew = True
        while grew:
            grew = False
            for f in list(rest):
                ls = self._leaf_ids(f)
                if ls & leaves:
                    near.append(f)
                    rest.remove(f)
                    leaves |= ls
                    grew = True
        if leaves and not near and not any(leaves & self._leaf_ids(g) for g in self.assume):
            return None             # nothing is known about its addresses: a comparison with sp0 stays open
        near.sort(key=lambda f: f.get_id())
        key = (p.get_id(), *[f.get_id() for f in near])
        if key in self._decided:
            return self._decided[key]
        self._keep.append(p)
        env: dict = {}
        ap = self._abstract(p, env)
        afacts = [self._abstract(f, env) for f in near]
        aglobal = []
        for g in self.assume:
            # an assumption about the stack pointer and variables the question already has, or the pointer alone
            trial = dict(env)
            a = self._abstract(g, trial)
            if len(trial) == len(env):
                aglobal.append(a)
        answer = self._ask([*aglobal, *afacts], ap)
        res = None
        if answer is not None:
            value, core = answer
            used_g = [f for i, f in enumerate(aglobal) if i in core]
            used = [(f, a) for i, (f, a) in enumerate(zip(near, afacts), len(aglobal)) if i in core]
            concl = _guarded([a for _, a in used], _eq(ap, value))
            seen: set = set()
            todo = [*used_g, concl]
            while todo:
                e = todo.pop()
                if e.get_id() not in seen:
                    seen.add(e.get_id())
                    todo.extend(self._kids(e))
            # (proven: _ask showed these hypotheses and the negation unsat)
            self._add("test", used_g, concl, [(v, t) for t, v in env.values() if v.get_id() in seen], proven=True)
            res = (value, tuple(f for f, _ in used))
        self._decided[key] = res
        return res

    def _ask(self, facts: list, p):
        """(value, indexes of the facts used) when facts fix p, else None. Terms are in the lemma's variables, so
        one answer serves every place with the same shape."""
        key = (p.get_id(), *[f.get_id() for f in facts])
        if key in _ASKED:
            return _ASKED[key][0]
        s = _solver()
        marks = []
        for i, f in enumerate(facts):
            m = z3.Bool(f"m{i}")
            s.add(z3.Implies(m, f))
            marks.append(m)
        res = None
        first = s.check(*marks)
        undecided = first == z3.unknown
        if first == z3.sat:
            value = s.model().eval(p, model_completion=True)
            if _is_const_bool(value):
                second = s.check(*marks, p != value)
                undecided = second == z3.unknown
                if second == z3.unsat:
                    core = {str(c) for c in s.unsat_core()}
                    res = (value, {i for i in range(len(facts)) if f"m{i}" in core})
        if not undecided:                   # an unknown may be the check's time budget: asked again next time
            if len(_ASKED) >= _ASKED_MAX:
                _ASKED.clear()
            _ASKED[key] = (res, facts, p)
        return res

    # ------------------------------------------------------------------ the rewrite

    def _rw(self, t, scope: tuple, keep: int) -> tuple:
        """(t', facts) with facts (from scope) => t = t'. keep: how many levels of and/or keep their shape
        (the query's path pairs, which equiv splits by)."""
        if not self._flags(t)[0] or not t.num_args():
            return t, ()
        keys = self._key_leaves(t)
        relevant = tuple(f.get_id() for f in scope
                         if keys & {self._origin.get(x, x) for x in self._leaf_ids(f)})
        memo = (t.get_id(), keep > 0, *relevant)
        hit = self._memo.get(memo)
        if hit is not None:
            return hit
        if self.expired():
            raise Failed("out of time")
        kids = self._kids(t)
        new = list(kids)
        guards: list = [()] * len(kids)
        order = range(len(kids))
        facts: dict = {}
        if z3.is_and(t):
            # conjuncts without loads first: the stack facts among them help with the rest
            order = sorted(order, key=lambda i: self._flags(kids[i])[2])
        local: list = []
        for i in order:
            new[i], guards[i] = self._rw(kids[i], scope + tuple(local), max(keep - 1, 0))
            inside = {f.get_id() for f in local}
            facts.update((f.get_id(), f) for f in guards[i] if f.get_id() not in inside)
            if z3.is_and(t):
                c = new[i]
                sp, skip, _ = self._flags(c)
                if sp and not skip and not _is_const_bool(c) and self._small(c):
                    local.append(c)
        used = tuple(facts[i] for i in sorted(facts))
        out = t
        if any(not a.eq(b) for a, b in zip(kids, new)):
            built = _update(t, new)
            keeps = keep > 0 and (z3.is_and(t) or z3.is_or(t))
            out = built if keeps else _simplified(built)
            if keeps:
                self._rule_keeping(t, list(zip(kids, new, guards)), used)
            else:
                self._rule(t, list(zip(kids, new, guards)), new, used)
        if keep == 0 and z3.is_bool(out) and not _is_const_bool(out) and self._flags(out)[0] \
                and not self._flags(out)[1] and self._small(out):
            d = self._decide(out, scope)
            if d is not None:
                value, why = d
                self.replaced += 1
                total = dict(facts)
                total.update((f.get_id(), f) for f in why)
                both = tuple(total[i] for i in sorted(total))
                if not out.eq(t):
                    self._chain(t, out, value, used, why, both)
                out, used = value, both
        if not out.eq(t):
            self._origin.setdefault(out.get_id(), self._origin.get(t.get_id(), t.get_id()))
            self._keep += [out, t]
        self._keep += list(used)
        res = self._memo[memo] = (out, used)
        return res

    def _rule_keeping(self, old, steps: list, facts: tuple) -> None:
        """_rule for a level that keeps its shape: the new term is the operator over the new children."""
        env: dict = {}

        def var(t):
            if _is_const_bool(t):
                return t
            hit = env.get(t.get_id())
            if hit is None:
                hit = env[t.get_id()] = (t, z3.Const(f"x{len(env)}", t.sort()))
            return hit[1]

        xs = [var(x) for x, _, _ in steps]
        ys = [var(y) for _, y, _ in steps]
        hyps = [_guarded([var(f) for f in g], _eq(var(x), var(y))) for x, y, g in steps if not x.eq(y)]
        hyps = list({h.get_id(): h for h in hyps}.values())
        concl = _guarded([var(f) for f in facts], _eq(_update(old, xs), _update(old, ys)))
        self._add("rule", hyps, concl, [(v, t) for t, v in env.values()])

    def _chain(self, a, b, c, g1: tuple, g2: tuple, both: tuple) -> None:
        """(g1 => a = b) and (g2 => b = c) give (both => a = c)."""
        env: dict = {}

        def var(t):
            if _is_const_bool(t):
                return t
            hit = env.get(t.get_id())
            if hit is None:
                hit = env[t.get_id()] = (t, z3.Const(f"x{len(env)}", t.sort()))
            return hit[1]

        hyps = [_guarded([var(f) for f in g1], _eq(var(a), var(b))), _guarded([var(f) for f in g2], _eq(var(b), var(c)))]
        concl = _guarded([var(f) for f in both], _eq(var(a), var(c)))
        self._add("rule", hyps, concl, [(v, t) for t, v in env.values()])

    def _small(self, t) -> bool:
        seen: set = set()
        todo = [t]
        leaves = self._leaf_ids(t)
        while todo:
            e = todo.pop()
            if e.get_id() in seen or e.get_id() in leaves:
                continue
            seen.add(e.get_id())
            if len(seen) > _MAX_FACT:
                return False
            todo.extend(self._kids(e))
        return True

    def run(self, goal):
        """goal (Or of path pairs) rewritten, or None: nothing to replace, or a step could not be made."""
        limit = sys.getrecursionlimit()
        sys.setrecursionlimit(max(limit, 50000))
        flat = z3.get_param("pp.flat_assoc")
        z3.set_param("pp.flat_assoc", False)        # lemmas print terms as they are (the link is syntactic)
        try:
            # or-of-pairs, and-of-conditions, or-of-parts keep their shape; one pair has no outer Or
            out, facts = self._rw(goal, (), 3 if z3.is_or(goal) else 2)
        except (Failed, RecursionError, z3.Z3Exception):
            return None
        finally:
            z3.set_param("pp.flat_assoc", flat)
            sys.setrecursionlimit(limit)
        if facts or out.eq(goal):
            return None
        return out

    # ------------------------------------------------------------------ link file

    def link_terms(self) -> tuple[list[str], list[tuple[str, list]]]:
        """(define-funs naming every term the instances bind, each node once; the instances with those names
        for their terms)."""
        lines: list[str] = []
        named: dict[int, z3.ExprRef] = {}

        def ref(t):
            todo = [t]
            while todo:
                e = todo[-1]
                if e.get_id() in named:
                    todo.pop()
                    continue
                if not e.num_args():
                    named[e.get_id()] = e
                    todo.pop()
                    continue
                missing = [c for c in e.children() if c.get_id() not in named]
                if missing:
                    todo.extend(missing)
                    continue
                todo.pop()
                name = f"drdoom_p{e.get_id()}"
                args = [named[c.get_id()] for c in e.children()]
                body = _update(e, args).sexpr()
                if len(args) > 2 and e.decl().kind() in _FLAT:
                    # the queries' solver printer writes one n-ary application, .sexpr() a nest of pairs
                    body = f"({e.decl().name()} {' '.join(a.sexpr() for a in args)})"
                if z3.is_app_of(e, z3.Z3_OP_DISTINCT):
                    body = f"(and {body} true)"         # as z3's solver printer writes it in the queries
                lines.append(f"(define-fun {name} () {e.sort().sexpr()} {body})")
                named[e.get_id()] = z3.Const(name, e.sort())
            return named[t.get_id()]

        return lines, [(name, [(v, ref(t)) for v, t in binds]) for name, binds in self.instances]
