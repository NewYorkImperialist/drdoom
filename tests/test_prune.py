"""Stack tests the path conditions answer are dropped before the solver sees them (drdoom/prune.py).

A loop that calls a function each round (free each entry of an array) leaves every byte read after a call as a
chain of "is this address in my stack window?" tests. A6 answers them, but the solver worked that out again for
every byte and ran out of budget, even for one round. The rewrite is a lemma per step of the certificate, so
recheck/recheck.py takes nothing from prune.py on trust.
"""

import pytest
import z3

from drdoom import equiv, prune
from drdoom.equiv import BOUNDED, COUNTEREXAMPLE
from drdoom.symex import Signature as S
from tests.helpers import _pair, original
from tests.test_certificate_hardening import _opts, _problems, _write, recheck

pytestmark = pytest.mark.slow

HDR = """
typedef unsigned long u64;
struct entry { void *name; unsigned char rest[0x60]; };
struct header { void *buf; u64 a, b; struct entry *entries; u64 count; };
"""
ORIG = HDR + """
__attribute__((noinline)) void myfree(void *p) { __asm__ volatile("" :: "r"(p) : "memory"); }
void f(struct header *h) {
    if (!h) return;
    for (u64 i = 0; i < h->count; i++) myfree(h->entries[i].name);
    myfree(h->entries);
}
"""
GOOD = HDR + """
void myfree(void *p);
void f(struct header *h) {
    if (!h) return;
    for (u64 i = 0; i < h->count; i++) myfree(h->entries[i].name);
    myfree(h->entries);
}
"""
SKIPS_THE_LAST = GOOD.replace("i < h->count", "i + 1 < h->count")


@pytest.fixture(scope="module")
def orig():
    return original(ORIG, "x86_64-elf")


def _loop_pair(orig, recovered):
    return _pair(orig, "f", recovered, S(0, [8]), {orig.symbols["myfree"]: S(0, [8])}, ["myfree"])


@pytest.fixture(scope="module")
def proof(orig):
    return _loop_pair(orig, GOOD).prove(loop_bound=1)


def test_a_loop_with_calls_is_proven(proof):
    assert proof.verdict == BOUNDED, (proof.verdict, proof.reason)
    assert "; lemma: prune test " in proof.lemmas_smt2 and "; lemma: prune rule " in proof.lemmas_smt2
    assert "drdoom/prune.py" in proof.smt2


def test_its_certificate_rechecks(tmp_path, proof):
    results = recheck.check_set(_write(proof, tmp_path), _opts())
    assert not _problems(results), _problems(results)


def test_the_link_needs_the_rewrite_steps(proof):
    """The rewritten query follows from the original only through the lemmas' instances."""
    args = [proof.original_smt2, proof.smt2, proof.lemmas_smt2, proof.link_smt2]
    assert not recheck.link_check(*args)
    head, *blocks = args[3].split("; instance: ")
    kept = [b for b in blocks if not b.startswith("prune test ")]
    assert len(kept) < len(blocks)
    assert recheck.link_check(*args[:3], "; instance: ".join([head, *kept]))


def test_a_wrong_loop_is_a_counterexample(orig):
    pair = _loop_pair(orig, SKIPS_THE_LAST)
    r = pair.prove(loop_bound=1)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert pair.replay(r.counterexample), "the counterexample did not replay"


def test_only_what_the_facts_imply_is_replaced():
    """A test stays unless the assumptions and the conjuncts before it fix it; a conjunct is never erased by the
    test it supplies; the other switch position of A6b is never used."""
    sp0, a, x = z3.BitVecs("sp0 a x", 64)
    low = z3.UGE(sp0, 0x10000)
    window = z3.And(z3.ULE(sp0 - 0x10000, a), z3.ULT(a, sp0))
    slot = z3.If(a == sp0 - 8, z3.BitVecVal(1, 64), x)
    part = z3.Or(slot == 2, x == 3)

    def run(pair):
        goal = z3.Or(z3.And(*pair, part), z3.And(x == 7, part))
        return goal, prune.Pruner([low], sp0).run(goal)

    goal, out = run([z3.Not(window)])
    assert out is not None and out.arg(0).arg(0).eq(z3.Not(window))         # the fact itself stays
    assert out.arg(0).arg(1).eq(z3.Or(x == 2, x == 3))
    assert out.arg(1).eq(goal.arg(1))                                       # the other pair has no such fact
    s = z3.Solver()
    s.add(low, goal != out)
    assert s.check() == z3.unsat
    assert run([z3.Not(z3.ULT(a, sp0 - 0x20000))])[1] is None               # a fact that doesn't decide it
    switch = z3.Bool("off")
    goal = z3.Or(z3.And(z3.Or(switch, z3.Not(window)), part), z3.And(x == 7, part))
    assert prune.Pruner([low], sp0, skip=switch).run(goal) is None
    assert equiv.prune is prune


def test_a_test_answered_among_three_conjuncts_is_dropped():
    """An And of three or more conjuncts, one of them answered true, keeps the others (review 9: the rewrite
    used to fail there and the whole query went unpruned)."""
    sp0, a, x, y = z3.BitVecs("sp0 a x y", 64)
    low = z3.UGE(sp0, 0x10000)
    window = z3.And(z3.ULE(sp0 - 0x10000, a), z3.ULT(a, sp0))
    inner = z3.And(z3.Not(window), x == 3, y == 1)
    goal = z3.Or(z3.And(z3.Not(window), z3.Or(inner, x == 5)), z3.And(x == 7, y == 2))
    out = prune.Pruner([low], sp0).run(goal)
    assert out is not None
    s = z3.Solver()
    s.add(low, goal != out)
    assert s.check() == z3.unsat
    p, q, r = z3.Bools("p q r")
    assert prune._simplified(z3.And(p, z3.BoolVal(True), r)).eq(z3.And(p, r))
    assert prune._simplified(z3.Or(p, z3.BoolVal(False), q, r)).eq(z3.Or(p, q, r))
