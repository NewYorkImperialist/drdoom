"""Float soundness review (round 3): three pairs the float branch called PROVEN with no true label, though they
differ on real hardware (the reviewer's probes, spike/floats/PLAN.md 10.3), and one silent skip.

  1. FP exception flags. The original runs an extra, discarded divide, then calls rd(), which reads the sticky
     flags (FPSR / MXCSR): on the M1 it returns 0x10 (inexact) for the original and 0 for the rewrite. A12
     doesn't compare flags; a proof whose versions run different float operations before a call (or the
     return) now carries the label "fpflags", and calls to the C library's flag readers are refused.
  2. x86-64 variadic call: the original passes a 16-byte vector in XMM0, the rewrite a double. A variadic
     callee may read all 16 bytes (va_arg of a vector type): XMM i is compared whole when AL > i.
  3. A callee declared to take a float where the original passes a double: the pipeline's strict pass
     compares float arguments and results at the whole register, so the narrower declaration is a label
     (as for integer widths), never a plain PROVEN.
  4. A void function returning what the same call left in XMM0 in both versions: if that callee kept the
     register (A10), the versions' earlier values come back: the "clobber" label, not a silent skip.
"""

from __future__ import annotations

import pytest

from drdoom import build, contract, equiv, pipeline, verify
from tests.helpers import original
from tests.test_float_pairs import NI, OPQ, X86, ARM, signatures
from tests.test_types_from_ir import check


def _prove(oc: str, rc: str, target: str, callees=()):
    orig = original(OPQ[target] + oc, target)
    pinned = {n: orig.symbols[n] for n in callees}
    rec = build.recompile(rc, "f", orig.arch, pinned, base=build.recompile_base(orig), abi=contract.abi_of(orig))
    a_addr, a_code = orig.function_bytes("f")
    sig, csigs, reasons = signatures(orig, rc, pinned)
    assert not reasons, reasons
    return verify.Pair(orig, a_addr, a_code, rec, sig, csigs, "f").prove(rlimit=100_000_000)


# ------------------------------------------------------------------------------------------ 1: flags

RD = {X86: NI + 'int rd(void) { unsigned m; __asm__ volatile("stmxcsr %0" : "=m"(m)); return m & 0x3f; }\n',
      ARM: NI + 'int rd(void) { unsigned long m; __asm__ volatile("mrs %0, fpsr" : "=r"(m)); return (int)(m & 0x1f); }\n'}
JUNK = {X86: 'static const double three = 3.0;\n#define JUNK(a) __asm__ volatile("movapd %0, %%xmm9\\n divsd %1, %%xmm9" '
             ':: "x"(a), "m"(three) : "xmm9")\n',
        ARM: '#define JUNK(a) __asm__ volatile("fmov d21, #3.0\\n fdiv d20, %d0, d21" :: "w"(a) : "d20", "d21")\n'}
FLAGS_REC = "int rd(void);\nint f(double a, double *p) { *p = a; return rd(); }\n"


@pytest.mark.parametrize("target", (X86, ARM))
def test_float_op_only_one_version_runs_before_a_call_is_labelled(target):
    oc = JUNK[target] + RD[target] + "int f(double a, double *p) { JUNK(a); *p = a; return rd(); }\n"
    r = _prove(oc, FLAGS_REC, target, ["rd"])
    assert r.verdict != equiv.PROVEN or any("exception flags" in a for a in r.relaxed), (r.verdict, r.relaxed)


@pytest.mark.parametrize("target", (X86, ARM))
def test_same_float_ops_need_no_flags_label(target):
    src = "int rd(void);\nint f(double a, double *p) { *p = a * 3.0; return rd(); }\n"
    r = _prove(RD[target] + "int f(double a, double *p) { *p = a * 3.0; return rd(); }\n", src, target, ["rd"])
    assert r.verdict == equiv.PROVEN and not any("exception flags" in a for a in r.relaxed), (r.verdict, r.relaxed)


def test_flag_reading_library_call_is_refused():
    # A stand-in under the C library's name (the test builds have no libm to link); refused by that name.
    fe = NI + 'int fetestexcept(int m) { unsigned long s; __asm__ volatile("mrs %0, fpsr" : "=r"(s)); return (int)s & m; }\n'
    oc = fe + "int f(double a, double b) { return fetestexcept(16) + (int)(a / b); }\n"
    rc = "int fetestexcept(int);\nint f(double a, double b) { return fetestexcept(16) + (int)(a / b); }\n"
    rep, _ = check(ARM, oc, rc, "int f(double a, double b)", {"fetestexcept": "int fetestexcept(int m)"})
    assert rep.verdict not in pipeline.CERTIFIED, (rep.verdict, rep.prover, rep.detail)
    assert "fetestexcept" in (rep.prover or {}).get("reason", "") + rep.detail, (rep.prover, rep.detail)


# ------------------------------------------------------------------------------------------ 2: variadic

V = ("typedef __builtin_va_list va_list;\ntypedef float v4 __attribute__((vector_size(16)));\n" + NI +
     "int pr(int n, ...) { va_list ap; __builtin_va_start(ap, n); v4 v = __builtin_va_arg(ap, v4);"
     " __builtin_va_end(ap); return (int)v[2] + n; }\n")


def test_variadic_vector_argument_is_compared_whole():
    r = _prove(V + "int f(const v4 *p) { return pr(1, *p); }\n",
               "int pr(int n, ...);\nint f(const double *p) { return pr(1, *p); }\n", X86, ["pr"])
    assert r.verdict != equiv.PROVEN, (r.verdict, r.relaxed)


# ------------------------------------------------------------------------------------------ 3: widths

@pytest.mark.parametrize("target", (X86, ARM))
def test_double_argument_declared_float_is_never_plain_proven(target):
    # The original loads a double (movsd / ldr d0), the rewrite a float from the same address (movss /
    # ldr s0): the low 4 bytes agree, bytes 4-7 don't, and g reads them.
    oc = OPQ[target] + NI + "double g(double x) { return OPQ(x) * 0.5; }\ndouble f(const double *p) { return g(*p); }\n"
    rc = "double g(float x);\ndouble f(const double *p) { return g(*(const float *)p); }\n"
    # g's known prototype (Ghidra's, say) is as wrong as the C's: nothing else says g reads 8 bytes.
    rep, _ = check(target, oc, rc, "double f(const double *p)", {"g": "double g(float x)"})
    assert rep.verdict != pipeline.PROVEN, (rep.verdict, rep.prover, rep.detail)
    if rep.verdict == pipeline.PROVEN_ASSUMING:
        assert any("argument types of g" in a for a in rep.assumes), rep.assumes


@pytest.mark.parametrize("target", (X86, ARM))
def test_double_return_declared_float_is_never_plain_proven(target):
    oc = "double f(const double *p) { return *p; }\n"
    rc = "float f(const double *p) { return *(const float *)p; }\n"
    rep, _ = check(target, oc, rc, "float f(const double *p)")
    assert rep.verdict != pipeline.PROVEN, (rep.verdict, rep.prover, rep.detail)
    if rep.verdict == pipeline.PROVEN_ASSUMING:
        assert any("return type float" in a for a in rep.assumes), rep.assumes


# ------------------------------------------------------------------------------------------ 4: void return

@pytest.mark.parametrize("target", (X86, ARM))
def test_void_function_returning_a_kept_vector_register_is_labelled(target):
    g = NI + "void g(void) { __asm__ volatile(\"\"); }\n"
    oc = g + "void f(double x, int *p) { volatile double y = OPQ(x * 2.0); (void)y; g(); *p = 1; }\n"
    rc = "void g(void);\nvoid f(double x, int *p) { g(); *p = 1; }\n"
    r = _prove(oc, rc, target, ["g"])
    # The "fargs" label (g reads no vector argument) is not enough: g keeping XMM0/v0 is A10's "clobber".
    assert r.verdict != equiv.PROVEN or any("untouched across earlier calls" in a for a in r.relaxed), \
        (r.verdict, r.relaxed)
