"""Float arguments the recovered C leaves out of a call (replay review 6 E8, signature review 9 F3).

The prover refuses a callee whose signature has a float, but a call whose C (and whose known prototype)
declares none was compared on its integer argument registers only: an original passing a double in XMM0/v0
to a callee that reads it, and a rewrite dropping that argument, were plain PROVEN (and fuzzing agrees, since
replay doesn't compare vector registers either). Now the vector argument registers are compared at every call
with the label "fargs" (equiv.Differ._vector_arg_twins), so such a proof is never plain PROVEN.
"""

from __future__ import annotations

import pytest

from drdoom import pipeline
from tests.test_types_from_ir import check

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

ALL = ["x86_64-elf", "aarch64-elf", "aarch64-macho"]
ELF = ["x86_64-elf", "aarch64-elf"]
LABEL = "no vector argument register (floating-point argument) that the recovered C doesn't pass a value in"

# g reads its double; the barrier keeps clang from folding g's result into f.
G = ("__attribute__((noinline)) long g(long a, double d) { __asm__ volatile(\"\" : \"+r\"(a)); "
     "return a + (long)d; }\n")


def _labelled(rep, callee: str | None = None) -> bool:
    """Not plain PROVEN: no proof, or one labelled "fargs", naming the callee (by the C's name) when given."""
    if rep.verdict not in pipeline.CERTIFIED:
        return True
    return rep.verdict != pipeline.PROVEN and LABEL in rep.label and (callee is None or f"callee {callee} " in rep.label)


@pytest.mark.parametrize("target", ALL)
@pytest.mark.parametrize("known", ["long g(long a)", "undefined4 g(void)"])
def test_e8_constant_double_dropped_at_a_direct_call(target, known):
    rep, c = check(target, G + "long f(long x) { return g(x, 2.5); }\n",
                   "long g(long a);\nlong f(long x) { return g(x); }\n", "long f(long x)", callees={"g": known})
    assert _labelled(rep, "g"), (rep.verdict, rep.label, rep.prover)


@pytest.mark.parametrize("target", ELF)
def test_abi9_f3_loaded_double_dropped_with_a_prototype_missing_it(target):
    rep, c = check(target, G + "long f(long x, double *p) { return g(x, *p) + 1; }\n",
                   "long g(long a);\nlong f(long x, double *p) { return g(x) + 1; }\n", "long f(long x, double *p)",
                   callees={"g": "long g(long a)"})
    assert _labelled(rep), (rep.verdict, rep.label, rep.prover)


@pytest.mark.parametrize("target", ALL)
def test_abi9_f3_double_dropped_at_an_indirect_call(target):
    rep, c = check(target, "long f(long (*g)(long, double), long x, double *p) { return g(x, *p) + 1; }\n",
                   "long f(long (*g)(long), long x, double *p) { return g(x) + 1; }\n",
                   "long f(long (*g)(long), long x, double *p)", original_prototype="long f(code *g, long x, double *p)")
    assert _labelled(rep), (rep.verdict, rep.label, rep.prover)


GVA = ("#include <stdarg.h>\n__attribute__((noinline)) long gv(const char *s, ...) { va_list ap; va_start(ap, s);"
       " double d = va_arg(ap, double); va_end(ap); return (long)d + *s; }\n")


@pytest.mark.parametrize("target", ELF)
@pytest.mark.parametrize("known", ["long gv(const char *s)", "long gv(const char *s, ...)"])
def test_abi9_f3_double_dropped_at_a_variadic_call(target, known):
    rec = "long gv(const char *s" + (", ...);\n" if "..." in known else ");\n")
    rep, c = check(target, GVA + "long f(const char *s, double *p) { return gv(s, *p); }\n",
                   rec + "long f(const char *s, double *p) { return gv(s); }\n", "long f(const char *s, double *p)",
                   callees={"gv": known})
    assert _labelled(rep), (rep.verdict, rep.label, rep.prover)


# ------------------------------------------------------------------ twins: no float anywhere, no "fargs" label
# (other labels, such as the strict pass's argument registers past h's declared one, are not this test's concern)

H = "__attribute__((noinline)) long h(long a) { __asm__ volatile(\"\" : \"+r\"(a)); return a; }\n"


@pytest.mark.parametrize("target", ALL)
def test_twin_calls_with_no_float_need_no_label(target):
    """Calls in a row: the vector registers hold what the earlier call left in both versions (junk the next
    callee can't rely on), or their values at entry. Neither needs the label."""
    body = "long f(long x) { long a = h(x); long b = h(x + 1); return a * 3 + b + h(b); }\n"
    rep, c = check(target, H + body, "long h(long a);\n" + body, "long f(long x)", callees={"h": "long h(long a)"})
    assert rep.verdict in pipeline.CERTIFIED and LABEL not in (rep.label or ""), (rep.verdict, rep.label, rep.prover)


@pytest.mark.parametrize("target", ALL)
def test_twin_indirect_call_with_no_float_needs_no_label(target):
    body = "long f(long (*g)(long), long x) { return g(x) + g(x + 2) + 1; }\n"
    rep, c = check(target, body, body, "long f(long (*g)(long), long x)")
    assert rep.verdict in pipeline.CERTIFIED and LABEL not in (rep.label or ""), (rep.verdict, rep.label, rep.prover)
