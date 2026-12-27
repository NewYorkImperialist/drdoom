"""Calls whose callee has no known signature (calls through a function pointer, and direct calls to a function
nobody has a prototype for): which argument registers the prover compares (Part B item 1,
spike/rd-partb/DESIGN.md).

Such a call used to be compared on every argument register. Registers the callee never reads then hold
different junk in the two versions, which made correct rewrites fail (zlib deflateEnd: "call 3 argument 3").
Two kinds of junk are now left out:
  * what an earlier call left in a caller-saved register that never carries a result, when the original
    passes it on untouched (assumption A10: the original follows the ABI at its calls). No label when the two
    versions held the same value there before those calls; otherwise the label "clobber" (the calls may have
    left it unchanged, as GCC's -fipa-ra relies on: tests/test_ipra.py);
  * a register the original never writes, past the function's own declared parameters, and the second result
    register after a callee whose signature says it returns at most 8 bytes: both rest on a declaration, so a
    proof that needs them says so (equiv.Result.relaxed, the pipeline's label).
Every other argument register is still compared.
"""

from __future__ import annotations

import pytest

from drdoom import equiv, pipeline
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove
from tests.test_holes_u3 import assert_not_plain_proven, assert_plain_proven
from tests.test_types_from_ir import check

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

TARGETS = ["x86_64-elf", "aarch64-elf"]
targets = pytest.mark.parametrize("target", TARGETS)


def run(target, orig_c, rec_c, sig, callees=None, func="f"):
    """equiv on the pair; callees: {name: Signature or None} (None: pinned, but no signature known)."""
    orig = original(orig_c, target)
    callees = callees or {}
    sigs = {orig.symbols[n]: s for n, s in callees.items() if s is not None}
    return prove(orig, func, rec_c, sig, sigs, list(callees))


# ------------------------------------------------------------------ junk an earlier call left (A10)

CB = ("typedef long (*cb1)(long);\ntypedef long (*cb3)(long, long, long);\n"
      "struct S { cb1 fn; cb3 fn3; };\n")
H_DEF = "__attribute__((noinline)) long h(long a) { __asm__ volatile(\"\" ::: \"memory\"); return a * 7; }\n"
H_DECL = "long h(long);\n"
# The layout checks the prompt asks for in the recovered C (scribe.check refuses used fields without them).
CB_ASSERTS = ("#include <stddef.h>\n_Static_assert(offsetof(struct S, fn) == 0, \"fn\");\n"
              "_Static_assert(offsetof(struct S, fn3) == 8, \"fn3\");\n")
# Identical C: after h returns, the argument registers the callback doesn't take hold what h left there,
# different unknowns in the two versions. Compared, they made this pair a counterexample.
# (The callback is loaded before h runs: loading it after h's memory effect makes a much slower query.)
AFTER_1 = "long f(struct S *s, long a) { cb1 g = s->fn; long t = h(a); return g(t) + 1; }\n"
AFTER_3 = "long f(struct S *s, long a) { cb3 g = s->fn3; long t = h(a); return g(t, a, a) + 1; }\n"


@targets
def test_junk_left_by_an_earlier_call_is_not_compared(target):
    """Three arguments cover RDX / x1 (the second result register): the rest is junk from h, left out under
    A10. Both versions held the same values there before h, so the proof needs no label."""
    r = run(target, CB + H_DEF + AFTER_3, CB + H_DECL + AFTER_3, S(8, [8, 8]), {"h": S(8, [8])})
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert r.relaxed == [], r.relaxed


@targets
def test_argument_set_up_after_an_earlier_call_is_compared(target):
    bad = AFTER_3.replace("g(t, a, a)", "g(t, a + 1, a)")
    r = run(target, CB + H_DEF + AFTER_3, CB + H_DECL + bad, S(8, [8, 8]), {"h": S(8, [8])})
    assert r.verdict == COUNTEREXAMPLE and "call 1 argument 1" in r.reason, (r.verdict, r.reason)


@targets
@pytest.mark.parametrize("trusted", [False, True])
def test_second_result_register_after_a_callee_is_left_out_with_a_label(target, trusted):
    """RDX / x1 after h, in the original only (the rewrite passes 5 there): leaving it out trusts h's declared
    return type (8 bytes), which nothing checks (h's own proof, `trusted`, bounds what h reads, not what it
    leaves in RDX / x1)."""
    rec = AFTER_1.replace("g(t)", "((cb3)g)(t, 5, 5)")
    r = run(target, CB + H_DEF + AFTER_1, CB + H_DECL + rec, S(8, [8, 8]), {"h": S(8, [8], trusted=trusted)})
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("8 bytes" in x for x in r.relaxed), r.relaxed


@targets
@pytest.mark.parametrize("declared", [True, False], ids=["declared", "no-signature"])
def test_second_result_register_left_by_the_same_call_in_both_is_not_compared(target, declared):
    """Both versions pass on RDX / x1 as h left it: part of h's result (then equal: h's target and inputs are
    compared) or junk (A10) or, if h left it unchanged, the same value in both. No label, whatever h's
    signature says, and with none."""
    callees = {"h": S(8, [8]) if declared else None}
    r = run(target, CB + H_DEF + AFTER_1, CB + H_DECL + AFTER_1, S(8, [8, 8]), callees)
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


# The original forwards the second half of h's 16-byte result to the callback untouched (x1 on arm64, RDX on
# x86-64); the rewrite passes 0 there. Different on hardware whenever the callback reads that argument.
P16 = "struct P { long a, b; };\n"
P_DEF = P16 + ("__attribute__((noinline)) struct P h(long x) "
               "{ __asm__ volatile(\"\" ::: \"memory\"); struct P p = { x, x * 3 }; return p; }\n")
P_DECL = P16 + "struct P h(long);\n"
FWD = {"aarch64-elf": ("g2(p.a, p.b)", "g2(p.a, 0)"),
       "x86_64-elf": ("g3(p.a, 0, p.b)", "g3(p.a, 0, 0)")}
CB23 = ("typedef long (*cb2)(long, long);\ntypedef long (*cb3)(long, long, long);\n"
        "struct S { cb2 fn2; cb3 fn3; };\n")


def fwd_pair(target):
    good, bad = FWD[target]
    body = "long f(struct S *s, long a) {{ cb2 g2 = s->fn2; cb3 g3 = s->fn3; struct P p = h(a); return {} + 1; }}\n"
    return CB23 + P_DEF + body.format(good), CB23 + P_DECL + body.format(bad)


@targets
def test_second_result_register_of_a_callee_without_signature_is_compared(target):
    a, b = fwd_pair(target)
    r = run(target, a, b, S(8, [8, 8]), {"h": None})
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@targets
def test_second_result_register_of_a_callee_with_a_16_byte_result_is_compared(target):
    a, b = fwd_pair(target)
    r = run(target, a, b, S(8, [8, 8]), {"h": S(16, [8])})
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@targets
def test_second_result_register_of_a_wrongly_declared_callee_is_not_plain_proven(target):
    """h's signature says 8 bytes (wrong: it returns 16). Leaving RDX / x1 out is then only right if the
    declaration is, so the proof must carry the assumption."""
    a, b = fwd_pair(target)
    r = run(target, a, b, S(8, [8, 8]), {"h": S(8, [8])})
    assert r.verdict != PROVEN or r.relaxed, (r.verdict, r.reason)


# ------------------------------------------------------------------ registers the original never writes

CB2 = "typedef long (*cb2)(long, long);\nstruct S { cb2 fn; long *out; long x; };\n"
# Same calls and stores; the rewrite keeps a temporary in r8 (x86-64), which the original never writes and
# which is past f's three parameters: the two-argument callback can't be relying on it.
CB2_ASSERTS = ("#include <stddef.h>\n_Static_assert(offsetof(struct S, fn) == 0, \"fn\");\n"
               "_Static_assert(offsetof(struct S, out) == 8, \"out\");\n")
SCRATCH_A = CB2 + """
long f(struct S *s, long a, long b) {
    cb2 g = s->fn; long *o = s->out;
    o[0] = a * 3 + b;
    o[1] = b * 5 - a;
    return g(a, b) + 1;
}"""
SCRATCH_B = CB2 + """
long f(struct S *s, long a, long b) {
    cb2 g = s->fn; long *o = s->out;
    long t = (a << 1) + a, u = (b << 2) + b;
    o[1] = u - a;
    o[0] = t + b;
    return g(a, b) + 1;
}"""


@targets
def test_untouched_register_past_own_parameters_is_left_out_with_a_label(target):
    r = run(target, SCRATCH_A, SCRATCH_B, S(8, [8, 8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    if target == "x86_64-elf":          # arm64: both compilers leave the same registers alone
        assert any("declared parameter" in x for x in r.relaxed), r.relaxed


@targets
def test_untouched_register_within_own_parameters_is_compared(target):
    """f's 4th parameter passed straight through (never written in the original) is still an argument."""
    a = ("typedef long (*cb4)(long, long, long, long);\nstruct S { cb4 fn; };\n"
         "long f(struct S *s, long a, long b, long c) { return s->fn(s->fn == 0, a, b, c) + 1; }\n")
    b = a.replace("s->fn(s->fn == 0, a, b, c)", "s->fn(s->fn == 0, a, b, c + 1)")
    r = run(target, a, b, S(8, [8, 8, 8, 8]))
    assert r.verdict == COUNTEREXAMPLE and "argument 3" in r.reason, (r.verdict, r.reason)


@targets
def test_untouched_register_of_a_variadic_function_is_compared(target):
    """A variadic f has no fixed parameter count to go by: nothing is left out."""
    a, b = SCRATCH_A, SCRATCH_B
    r = run(target, a, b, S(8, [8, 8, 8], variadic=True))
    if target == "x86_64-elf":
        assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    # (arm64: the rewrite keeps a temporary in x8, which needs the "x8" label; that's a different rule.)
    assert not any("declared parameter" in x for x in r.relaxed), r.relaxed


@targets
def test_argument_the_original_writes_is_compared(target):
    """The original passes a third argument; the rewrite drops it."""
    a = CB2.replace("cb2", "cb3").replace("long, long)", "long, long, long)") + \
        "long f(struct S *s, long a, long b) { return s->fn(a, b, a + b) + 1; }\n"
    b = CB2 + "long f(struct S *s, long a, long b) { return s->fn(a, b) + 1; }\n"
    r = run(target, a, b, S(8, [8, 8, 8]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# ------------------------------------------------------------------ through the pipeline


@targets
def test_pipeline_junk_from_an_earlier_call_is_plain_proven(target):
    rep, _ = check(target, CB + H_DEF + AFTER_3, CB + CB_ASSERTS + H_DECL + AFTER_3, "long f(struct S *s, long a)",
                   {"h": "long h(long a)"})
    assert_plain_proven(rep)


def test_pipeline_untouched_register_past_own_parameters_is_labelled():
    rep, _ = check("x86_64-elf", SCRATCH_A, SCRATCH_B.replace(CB2, CB2 + CB2_ASSERTS, 1),
                   "long f(struct S *s, long a, long b)")
    assert_not_plain_proven(rep)
    assert rep.verdict == pipeline.PROVEN_ASSUMING, (rep.verdict, rep.prover, rep.detail)
    # r8 is past the callback's two parameters too: since the C's function-pointer type is used at registers
    # (G16), that is the label, else the one for registers past f's own parameters.
    assert any("declared parameter" in a or a.startswith("callees reached through a function pointer read only")
               for a in rep.assumes), rep.assumes
    assert "ASSUMES" in rep.certificate


def test_result_has_no_relaxation_by_default():
    assert equiv.Result(PROVEN).relaxed == []
