"""The floats branch's return-kind hole (review of a277629): a function whose declared return type has no float
part (void, an integer, a pointer, a struct of integers) had its vector result registers (XMM0-1 / v0-v3) left
out with no label. When the original really returns a double, its callers read XMM0 / d0, and the recompile
leaves whatever it likes there: PROVEN, plainly, for a wrong rewrite.

The pairs below: the original computes 2x, leaves it in RAX / x0 and returns a double in XMM0 / d0 (2x's
bits, or 2x converted); the recovered C says `long f(long x) { return x * 2; }`. RAX / x0 agree, XMM0 / d0
don't. Ghidra's prototype of the original may say long too (then the pipeline's cross-check finds nothing), so
only the vector registers can tell.

Now (equiv.Differ._float_return_parts) the vector result registers of such a function are left out only with
the label "fret", as for a function declared void, unless both versions return what the same call left there
(junk, A10). The pipeline's strict pass (RAX / x0 whole, ret_bytes 8 even for void) gets the same rule, so a
void prototype can't hide the double either.
"""

from __future__ import annotations

import pytest

from drdoom import build, contract, equiv, pipeline, verify
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Signature
from tests.helpers import original
from tests.test_float_pairs import ARM, NI, OPQ, X86, signatures
from tests.test_types_from_ir import check

FRET = "callers read no floating-point value"
BOTH = (X86, ARM)

# 2x stays in RAX / x0 (the asm makes the compiler put it there), and a double goes out in XMM0 / d0: its
# bits ("bits": movq / fmov, no float operation, so no other label either) or 2x converted ("convert":
# cvtsi2sd / scvtf, which only the original runs, so the old proof carried the "fpflags" label alone).
KEEP = {X86: 'long r = x * 2; __asm__ volatile("" :: "a"(r)); ',
        ARM: 'register long r __asm__("x0") = x * 2; __asm__ volatile("" :: "r"(r)); '}
U = "union U { long l; double d; };\n"
DOUBLE_2X = {
    "bits": {t: U + "double f(long x) { " + k + "union U u; u.l = r; return u.d; }\n" for t, k in KEEP.items()},
    "convert": {t: "double f(long x) { " + k + "return (double)r; }\n" for t, k in KEEP.items()},
}
SHAPES = list(DOUBLE_2X)
LONG_2X = "long f(long x) { return x * 2; }\n"


def _prove(oc: str, rc: str, target: str, callees=()) -> equiv.Result:
    orig = original(OPQ[target] + oc, target)
    pinned = {n: orig.symbols[n] for n in callees}
    rec = build.recompile(rc, "f", orig.arch, pinned, base=build.recompile_base(orig), abi=contract.abi_of(orig))
    a_addr, a_code = orig.function_bytes("f")
    sig, csigs, reasons = signatures(orig, rc, pinned)
    assert not reasons, reasons
    return verify.Pair(orig, a_addr, a_code, rec, sig, csigs, "f").prove(rlimit=100_000_000)


def _fret(relaxed) -> bool:
    return any(FRET in a for a in relaxed)


# ------------------------------------------------------------------ the hole: never plainly PROVEN

@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("shape", SHAPES)
def test_double_result_declared_long_is_labelled(target, shape):
    """At the prover: RAX / x0 agree, so the proof goes through, but only trusting `long`."""
    r = _prove(DOUBLE_2X[shape][target], LONG_2X, target)
    assert r.verdict == equiv.PROVEN and _fret(r.relaxed), (r.verdict, r.reason, r.relaxed)
    reg = "XMM0" if target == X86 else "q0"
    assert any(d.startswith(f"{reg} is not compared at the return") for d in r.relaxed_detail), r.relaxed_detail


@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("shape", SHAPES)
@pytest.mark.parametrize("ghidra", ["", "long f(long x)"], ids=["no-ghidra", "ghidra-says-long"])
def test_double_result_declared_long_is_never_plain_proven_in_the_pipeline(target, shape, ghidra):
    rep, _ = check(target, DOUBLE_2X[shape][target], LONG_2X, "long f(long x)", original_prototype=ghidra)
    assert rep.verdict != pipeline.PROVEN, (rep.verdict, rep.prover, rep.detail)
    assert rep.verdict == pipeline.PROVEN_ASSUMING and _fret(rep.assumes), (rep.verdict, rep.assumes)


@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("body", ["return y;", "return x * 2.0;"], ids=["bits", "convert"])
def test_double_result_declared_void_is_never_plain_proven_in_the_strict_pass(target, body):
    """The pipeline's strict pass compares RAX / x0 whole even for void (ret_bytes 8): the old rule ("void"
    meant ret_bytes 0) left the vector registers out there with no label. RAX / x0 are the caller's in both
    versions here, so the strict pass is the one that proves it."""
    rep, _ = check(target, "double f(double x, double y) { " + body + " }\n", "void f(double x, double y) { }\n",
                   "void f(double x, double y)", original_prototype="void f(double x, double y)")
    assert rep.verdict != pipeline.PROVEN, (rep.verdict, rep.prover, rep.detail)
    assert rep.verdict == pipeline.PROVEN_ASSUMING and _fret(rep.assumes), (rep.verdict, rep.assumes)


@pytest.mark.parametrize("target", BOTH)
def test_ghidra_saying_double_still_refuses(target):
    """The pipeline's cross-check with Ghidra's prototype of the original is unchanged: UNSUPPORTED."""
    rep, _ = check(target, DOUBLE_2X["bits"][target], LONG_2X, "long f(long x)", original_prototype="double f(long x)")
    assert rep.verdict not in pipeline.CERTIFIED, (rep.verdict, rep.prover, rep.detail)
    assert rep.prover and rep.prover["verdict"] == equiv.UNSUPPORTED and "Ghidra" in rep.prover["reason"]


# ------------------------------------------------------------------ no label where none is needed

@pytest.mark.parametrize("target", BOTH)
def test_integer_function_with_no_float_needs_no_label(target):
    r = _prove(LONG_2X, LONG_2X, target)
    assert r.verdict == equiv.PROVEN and not r.relaxed, (r.verdict, r.relaxed)


@pytest.mark.parametrize("target", BOTH)
def test_integer_function_with_the_same_float_temporary_needs_no_label(target):
    src = "long f(double x) { return (long)(x * 3.0); }\n"
    r = _prove(src, src, target)
    assert r.verdict == equiv.PROVEN and not _fret(r.relaxed), (r.verdict, r.relaxed)


@pytest.mark.parametrize("target", BOTH)
def test_integer_function_returning_a_calls_junk_needs_no_label(target):
    """Both versions return what call 0 left in the vector registers (junk, A10): no "fret"."""
    oc = NI + "long g(long x) { return x * 5; }\nlong f(long x) { return g(x) + 1; }\n"
    r = _prove(oc, "long g(long x);\nlong f(long x) { return g(x) + 1; }\n", target, ["g"])
    assert r.verdict == equiv.PROVEN and not _fret(r.relaxed), (r.verdict, r.relaxed)


@pytest.mark.parametrize("target", BOTH)
def test_declared_double_compares_the_double_and_labels_nothing_else(target):
    """Unchanged: a double function's result is compared (a wrong one is a counterexample); the other vector
    result registers are past the declared parts, like RDX / x1 past an 8-byte integer."""
    oc = "double f(double x) { return x * 2.0; }\n"
    assert _prove(oc, "double f(double x) { return x * 3.0; }\n", target).verdict == equiv.COUNTEREXAMPLE
    r = _prove(oc, "double f(double x) { return x + x; }\n", target)
    assert r.verdict == equiv.PROVEN and not _fret(r.relaxed), (r.verdict, r.relaxed)


# ------------------------------------------------------------------ the label's text

@pytest.mark.parametrize("arch, regs", [(X86_64, "XMM0-1"), (AARCH64, "v0-v3")])
def test_fret_text_covers_every_non_float_return(arch, regs):
    for sig in (Signature(0, []), Signature(8, [8]), Signature(4, [8])):
        t = equiv._relaxation_labels(arch, sig)["fret"]
        assert t.startswith(FRET) and f"({regs})" in t and "no floating-point part" in t, t
