"""Per-call-site signatures (Part B item 2, spike/rd-partb/DESIGN.md): the function-pointer type the recovered
C gives an indirect call, handed to the prover as equiv.check(site_sigs={call instruction in the recovered
code: Signature}).

The recovered C is not trusted, so the type narrows what is compared only with a label: argument registers
past its count, and the bits above a narrow argument, are left out only when the proof needs it, and then
Result.relaxed says so. Its stack arguments are compared (they were not compared at all before: a ninth
argument through a pointer could differ and still be PROVEN), and its result width is not trusted.

Here the map is built by hand (every indirect call instruction of the recovered code gets the one type); the
pipeline does the same when all the C's calls through a pointer have one type and pass stack arguments
(pipeline.make_plan's Plan.site, tests/test_pointer_site_stack.py).
"""

from __future__ import annotations

import pypcode
import pytest

from drdoom import binfmt, equiv
from drdoom.equiv import COUNTEREXAMPLE, PROVEN, UNSUPPORTED
from drdoom.symex import Program
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

TARGETS = ["x86_64-elf", "aarch64-elf"]
targets = pytest.mark.parametrize("target", TARGETS)


def indirect_calls(arch, code: bytes, base: int) -> list[int]:
    prog, out, a = Program(arch, code, base), [], base
    while a < base + len(code):
        insn = prog.insn(a)
        if any(o.opcode == pypcode.OpCode.CALLIND for o in insn.ops):
            out.append(a)
        a += insn.length
    return out


def run(target, orig_c, rec_c, sig, site: S | None, func="f"):
    """equiv on the pair, with `site` as the signature of every indirect call of the recovered code."""
    orig = original(orig_c, target)
    pair = _pair(orig, func, rec_c, sig, {}, [])
    sites = None
    if site is not None:
        calls = indirect_calls(orig.arch, pair.rec.code, pair.rec.base)
        assert calls, "the recovered code has no indirect call"
        sites = {a: site for a in calls}
    return equiv.check(pair.arch, equiv.Version(pair.code, pair.entry, "original"),
                       equiv.Version(pair.rec.code, pair.rec.base, "recovered"), pair.sig, pair.callee_sigs,
                       rodata=binfmt.merged_rodata(pair.original, pair.rec.image), readonly=pair.readonly,
                       site_sigs=sites)


T3 = "typedef long (*cb3)(long, long, long);\nstruct S { cb3 fn; long *out; long x; };\n"
# f has more parameters than the callee takes: d is f's own parameter, passed through untouched in the
# original (so it is compared without a type), and the rewrite keeps a temporary in its register.
WIDE_A = T3 + """
long f(struct S *s, long a, long b, long c, long d, long *out) {
    cb3 g = s->fn;
    out[0] = c * 3 + d;
    long r = g(a, b, c);
    return r + 1;
}"""
WIDE_B = T3 + """
long f(struct S *s, long a, long b, long c, long d, long *out) {
    cb3 g = s->fn;
    long t = (c + d) + (c << 1);
    out[0] = t;
    return g(a, b, c) + 1;
}"""
WIDE_BAD = WIDE_B.replace("g(a, b, c)", "g(a, b, c + 1)")

# The callee takes ints: the original (typed with long) leaves the whole 64-bit values in the registers, the
# rewrite passes the low halves. The same call for an int callee.
NARROW_A = ("typedef long (*cbl)(long, long);\nstruct S { cbl fn; };\n"
            "long f(struct S *s, long a, long b) { return s->fn(a, b) + 1; }\n")
NARROW_B = ("typedef long (*cbi)(int, int);\nstruct S { cbi fn; };\n"
            "long f(struct S *s, long a, long b) { return s->fn((int)a, (int)b) + 1; }\n")
NARROW_BAD = NARROW_B.replace("(int)b)", "(int)b + 1)")

# Nine arguments: the last ones on the stack (x86-64: 6 registers; arm64: 8).
T9 = "typedef long (*cb9)(long,long,long,long,long,long,long,long,long);\nstruct S { cb9 fn; };\n"
STACK_A = T9 + "long f(struct S *s, long x) { return s->fn(x,x,x,x,x,x,x,x,x) + 1; }\n"
STACK_BAD = T9 + "long f(struct S *s, long x) { return s->fn(x,x,x,x,x,x,x,x,x + 1) + 1; }\n"


def test_without_a_site_signature_the_wide_pair_is_a_false_alarm():
    """What item 1 can't fix: r8 is f's own 5th parameter, so it may be an argument of the callee."""
    r = run("x86_64-elf", WIDE_A, WIDE_B, S(8, [8] * 6), None)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@targets
def test_callee_taking_fewer_arguments_than_the_caller_has_is_proven_with_a_label(target):
    r = run(target, WIDE_A, WIDE_B, S(8, [8] * 6), S(8, [8, 8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    if target == "x86_64-elf":          # arm64: the same registers stay untouched in both
        assert any("function-pointer type" in x for x in r.relaxed), r.relaxed
        assert any("R8" in x for x in r.relaxed_detail), r.relaxed_detail


@targets
def test_a_declared_argument_that_differs_is_a_counterexample(target):
    r = run(target, WIDE_A, WIDE_BAD, S(8, [8] * 6), S(8, [8, 8, 8]))
    assert r.verdict == COUNTEREXAMPLE and "call 0 argument 2" in r.reason, (r.verdict, r.reason)


@targets
def test_upper_half_of_an_int_argument_is_left_out_with_a_label(target):
    r = run(target, NARROW_A, NARROW_B, S(8, [8, 8, 8]), S(8, [4, 4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("function-pointer type" in x for x in r.relaxed), r.relaxed


@targets
def test_low_half_of_an_int_argument_is_compared(target):
    r = run(target, NARROW_A, NARROW_BAD, S(8, [8, 8, 8]), S(8, [4, 4]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@targets
def test_stack_arguments_of_an_indirect_call_are_compared(target):
    """Review R1 / W3: a ninth argument through a pointer used to be PROVEN whatever it was."""
    r = run(target, STACK_A, STACK_A, S(8, [8, 8]), S(8, [8] * 9))
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)
    r = run(target, STACK_A, STACK_BAD, S(8, [8, 8]), S(8, [8] * 9))
    assert r.verdict == COUNTEREXAMPLE and "call 0 argument 8" in r.reason, (r.verdict, r.reason)


@targets
def test_matching_type_needs_no_label(target):
    r = run(target, NARROW_A, NARROW_A, S(8, [8, 8, 8]), S(8, [8, 8]))
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


@targets
def test_result_width_of_the_type_is_not_trusted(target):
    """The rewrite's type says the callee returns int, so it keeps the low half; the original uses the whole
    register. Different on hardware for a callee that returns 64 bits."""
    a = "typedef long (*cbl)(long);\nstruct S { cbl fn; };\nlong f(struct S *s, long x) { return s->fn(x) + 1; }\n"
    b = "typedef int (*cbi)(long);\nstruct S { cbi fn; };\nlong f(struct S *s, long x) { return (long)s->fn(x) + 1; }\n"
    r = run(target, a, b, S(8, [8, 8]), S(4, [8]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@targets
def test_float_argument_site_is_unsupported(target):
    src = ("typedef long (*cbd)(double);\nstruct S { cbd fn; };\nunion U { long l; double d; };\n"
           "long f(struct S *s, long x) { union U u; u.l = x; return s->fn(u.d) + 1; }\n")
    r = run(target, src, src.replace("u.l = x;", "u.l = x + 1;"), S(8, [8, 8]), S(8, [], has_float=True))
    assert r.verdict == UNSUPPORTED, (r.verdict, r.reason)
