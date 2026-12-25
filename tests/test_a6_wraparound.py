"""A6 for a multi-byte access that wraps past the top of memory (spike: ptrtarget).

A2 lets the stack window [sp0 - stack_max, sp0) start at address 0 (A2_low is sp0 >= stack_max). The n-byte
A6 fact was the unsigned range test sp0 - (stack_max + n - 1) <= addr < sp0, which wraps to an empty range
then: an 8-byte load at 2**64 - 2 reads bytes 0..5, in the window, and A6 did not rule it out. After a call
those bytes are the callee's frame, fresh in each version, so identical code reloading a function pointer
through a struct after a call (`s->v(1, a) + s->v(2, a, a)`) gave "call 1 target" on arm64. x86-64 escaped
only by alignment (sp0 = 8 mod 16 puts the window at >= 8, past what an 8-byte access wrapping can reach).
"""

from __future__ import annotations

from types import SimpleNamespace

import pytest
import z3

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Executor, Inputs, Program, Signature as S
from tests.helpers import original, prove, prove_and_replay

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

RET = {AARCH64.name: bytes.fromhex("c0035fd6"), X86_64.name: b"\xc3"}


def _a6_fact(arch, n):
    """The fact the original's n-byte access through an entry argument (not computed from sp) adds."""
    inputs = Inputs(arch, [])
    ex = Executor(Program(arch, RET[arch.name], 0x10000), inputs, "A")
    ex.run()                            # sets up the executor's per-run caches (one path: a bare return)
    addr = inputs.named[arch.arg_regs[0]]
    st = SimpleNamespace(cond=[], tainted=frozenset(), exact_access=frozenset())
    ex._assume_outside_frame(st, addr, n)
    assert len(st.cond) == 1
    return inputs, addr, st.cond[0]


@pytest.mark.parametrize("arch", [AARCH64, X86_64], ids=lambda a: a.name)
@pytest.mark.parametrize("n", [1, 2, 4, 8, 16])
def test_a6_fact_is_exactly_no_byte_in_the_window(arch, n):
    """Under A2, the fact holds exactly when no byte addr+i (mod 2**64) is in the window (and, x86-64, the
    access doesn't start at the return address): it assumes no more than A6 states, and no less."""
    inputs, addr, fact = _a6_fact(arch, n)
    sp0 = inputs.sp0
    no_byte = z3.Not(z3.Or(*[inputs.in_stack_window(addr + i) for i in range(n)]))
    want = no_byte
    if arch.call_pushes_return:
        want = z3.And(want, z3.Not(z3.And(z3.UGE(addr, sp0), z3.ULT(addr, sp0 + arch.pointer_bytes))))
    s = z3.Solver()
    s.add(*equiv.assumptions(arch, inputs))
    s.add(fact != want)
    assert s.check() == z3.unsat, s.model()


@pytest.mark.parametrize("arch, sp0, addr, n", [
    (AARCH64, 0x10000, 2**64 - 2, 8),     # the ptr-target counterexample: bytes 0..5 are in [0, 0x10000)
    (X86_64, 0x10008, 2**64 - 1, 16),     # x86-64 by alignment needs a wider access: bytes 8..14
])
def test_a6_rules_out_an_access_wrapping_onto_a_window_at_zero(arch, sp0, addr, n):
    inputs, a, fact = _a6_fact(arch, n)
    s = z3.Solver()
    s.add(*equiv.assumptions(arch, inputs))
    s.add(inputs.sp0 == sp0, a == addr, fact)
    assert s.check() == z3.unsat


# ------------------------------------------------------------------ the end-to-end repro (identical C)

VAR = "typedef long (*vf)(long, ...);\nstruct S { vf v; };\n"
PLAIN = "typedef long (*nf)(long, long, long);\nstruct S { nf v; };\n"
RELOAD = {VAR: "long f(struct S *s, long a) { return s->v(1, a) + s->v(2, a, a); }\n",
          PLAIN: "long f(struct S *s, long a) { return s->v(1, a, 0) + s->v(2, a, a); }\n"}
targets = pytest.mark.parametrize("target", ["aarch64-elf", "x86_64-elf"])


@targets
@pytest.mark.parametrize("hdr", [VAR, PLAIN], ids=["variadic", "plain"])
def test_identical_c_reloading_a_function_pointer_after_a_call_proves(target, hdr):
    """Both versions reload s->v from [s] after call 0 (byte-identical code): call 0's memory effect is shared,
    so the reloaded target is the same unless [s] is in the callee's frame, which A6 rules out."""
    c = hdr + RELOAD[hdr]
    r = prove(original(c, target), "f", c, S(8, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert r.relaxed == []


# ------------------------------------------------------------------ negative controls: real differences

KEEP = "long f(struct S *s, long a) { nf g = s->v; return g(1, a, 0) + g(2, a, a); }\n"


@targets
@pytest.mark.parametrize("orig_c, rec_c", [(KEEP, RELOAD[PLAIN]), (RELOAD[PLAIN], KEEP)],
                         ids=["orig-keeps", "orig-reloads"])
def test_keeping_versus_reloading_the_pointer_is_a_counterexample(target, orig_c, rec_c):
    """Call 0 may change s->v: one version calling the old pointer and the other the new one really differ,
    with s anywhere outside the stack window. The fix must leave that a counterexample, and it must replay."""
    res, diffs, _ = prove_and_replay(original(PLAIN + orig_c, target), "f", PLAIN + rec_c, S(8, [8, 8]), {}, [])
    assert res.verdict == COUNTEREXAMPLE, (res.verdict, res.reason)
    assert res.reason.startswith("call 1 target"), res.reason
    assert diffs, "the counterexample did not replay"
