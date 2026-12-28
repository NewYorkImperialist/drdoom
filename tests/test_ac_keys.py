"""symex.ACKeys: the memory model's condition keys (Inputs.mem_conds) are equal up to the order of and/or
arguments only, and a condition over a large shared address costs its new parts only (the fresh pilot's
st_scan_dir spent most of an hour past its budget rebuilding and hashing nested-tuple keys)."""
from __future__ import annotations

import time

import z3

from drdoom.symex import ACKeys


def test_and_or_argument_order_does_not_matter():
    a, b, c = z3.Bools("a b c")
    k = ACKeys()
    assert k.key(z3.And(a, z3.Or(b, c))) == k.key(z3.And(z3.Or(c, b), a))
    assert k.key(z3.And(a, b)) != k.key(z3.Or(a, b))
    assert k.key(z3.And(a, b)) != k.key(z3.And(a, c))


def test_other_argument_order_matters():
    x, y = z3.BitVecs("x y", 64)
    k = ACKeys()
    assert k.key(z3.ULT(x, y)) != k.key(z3.ULT(y, x))


def test_an_operators_parameters_are_part_of_its_key():
    """Extract(7, 0, x) and Extract(15, 8, x) are different terms."""
    x = z3.BitVec("x", 64)
    k = ACKeys()
    assert k.key(z3.Extract(7, 0, x) == 1) != k.key(z3.Extract(15, 8, x) == 1)
    assert k.key(z3.ZeroExt(8, z3.Extract(7, 0, x)) == 1) != k.key(z3.ZeroExt(16, z3.Extract(7, 0, x)) == 1)
    assert k.key(z3.Extract(7, 0, x) == 1) == k.key(z3.Extract(7, 0, x) == 1)


def test_a_deeply_shared_address_is_cheap():
    """An address built by 200 rounds that each use the previous one twice: a tree of 2**200 nodes, a DAG of
    a few hundred. Keys for many conditions on it take milliseconds."""
    x = z3.BitVec("x", 64)
    a = x
    for i in range(200):
        a = z3.If(z3.ULT(a, i), a + 1, a * 3)
    k = ACKeys()
    t0 = time.process_time()
    keys = {k.key(z3.ULT(a + j, 64)) for j in range(300)}
    assert len(keys) == 300
    assert time.process_time() - t0 < 5
