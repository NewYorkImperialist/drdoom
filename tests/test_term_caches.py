"""The term-construction fast paths in symex build exactly the terms the plain construction builds.

spike/rd18/PROVER-SPEED.md: most of symbolic execution is z3's Python wrapper creating objects, mainly in
Memory.byte's store chains and join_bytes. The fast paths (a per-memory byte memo, If/== through the C API,
memoised join_bytes and simplify) must only save work, never change a term: the formulas, and so every
verdict, stay the same.
"""

import random

import z3

from drdoom import symex
from drdoom.arch import X86_64


def _plain_byte(mem: symex.Memory, a: z3.BitVecRef) -> z3.BitVecRef:
    """Memory.byte as written before the fast paths."""
    a = z3.simplify(a)
    concrete = a.as_long() if z3.is_bv_value(a) else None
    base, off = symex._split(a)
    expr = mem._base_byte(a, concrete)
    for sa, sv, (sbase, soff) in mem.stores:
        if sbase == base:
            if soff == off:
                expr = sv
            continue
        expr = z3.If(a == sa, sv, expr)
    return expr


def _memory(rng: random.Random, frame: bool):
    """Stores at symbolic, constant and entry-sp-relative addresses, across a call (with or without the
    callee seeing the frame, F2), so byte() goes through every branch of _base_byte."""
    inputs = symex.Inputs(X86_64, [(0x1000, bytes(range(16)))])
    p, q, sp0 = z3.BitVec("p", 64), z3.BitVec("q", 64), inputs.sp0
    mem = symex.Memory(inputs)
    addrs = [p, q, p + 3, q - 2, z3.BitVecVal(0x1004, 64), z3.BitVecVal(0x5000, 64), p + q,
             sp0 - 8, sp0 - 24, sp0 - 40, sp0 + 8]
    for i in range(12):
        n = rng.choice([1, 2, 4])
        mem = mem.store(rng.choice(addrs) + rng.randrange(4), z3.BitVec(f"v{i}", 8 * n), n)
        if i == 6:
            sp_call = rng.choice([sp0 - 32, p])          # constant offset from sp0, or not
            if frame:
                mem = mem.after_call(0, sp_call, "A", -32, frozenset({-8, -7}))
            else:
                mem = mem.after_call(0, sp_call, "A")
            mem = mem.store(p, z3.BitVec("w", 8), 1)
    return mem, addrs


def test_memory_byte_builds_the_same_terms():
    rng = random.Random(7)
    for i in range(8):
        mem, addrs = _memory(rng, frame=i % 2 == 1)
        for a in addrs:
            for d in range(6):
                fast = mem.byte(a + d)
                assert fast.eq(_plain_byte(mem, a + d)), (a, d)
                assert mem.byte(a + d).eq(fast)               # memo hit: same term again
                assert mem.load(a + d, 4).eq(symex._join_bytes([_plain_byte(mem, a + d + i) for i in range(4)]))


def test_join_bytes_and_simplify_caches_return_the_plain_results():
    x, y = z3.BitVecs("x y", 64)
    v = z3.simplify(x + 5)
    parts = [z3.Extract(8 * i + 7, 8 * i, v) for i in range(8)]
    mixed = parts[:4] + [z3.Extract(7, 0, y)] + parts[5:]
    for ps in (parts, mixed, parts[:2], parts[2:6]):
        assert symex.join_bytes(ps).eq(symex._join_bytes(ps))
        assert symex.join_bytes(ps).eq(symex._join_bytes(ps))     # second time from the cache
    for e in (x + 0, (x + 1) - 1, z3.Extract(7, 0, x * 3) + 1, z3.If(x == y, x, y) & 0xFF):
        assert symex.simplify(e).eq(z3.simplify(e))
        assert symex.simplify(e).eq(z3.simplify(e))


def test_caches_are_bounded_and_cleared():
    x = z3.BitVec("x", 32)
    for i in range(50):
        symex.simplify(x + i)
    assert symex._SIMPLIFY
    symex.clear_caches()
    assert not symex._SIMPLIFY and not symex._JOIN
