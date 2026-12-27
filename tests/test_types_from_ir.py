"""Signatures from clang's IR of the recovered C, and policy U3, at the level the pipeline and MCP server use
(`pipeline.check_candidate`).

Review items (spike/review/PROVER-REVIEW.md): R1 (calls through function pointers), R4 (structs by value),
R5 (variadic arguments on the stack), R6 (structs holding doubles), R7 (types from unchecked prototype
text), L2 (struct return widths). For each wrong pair there is a twin with correct C: representable cases
must still be PROVEN, cases the prover can't compare yet end UNSUPPORTED -> TESTED (never a
counterexample, never a rejection).
"""

from __future__ import annotations

import tempfile
from pathlib import Path

import pytest

from drdoom import build, contract, cproto, equiv, pipeline
from drdoom.scribe import Callee, DataRef, ScribeRequest, ScribeResult
from tests.helpers import original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

FAST = pipeline.Options(timeout_ms=30000, fuzz_proven=20, fuzz_tested=120)  # TESTED needs verify.MIN_CONCLUSIVE conclusive runs
BOTH = ["x86_64-elf", "aarch64-macho"]
U = "union U { long l; double d; };\n"


def check(target, orig_c, rec_c, prototype, callees=None, globals_=(), original_prototype="", func="f"):
    """check_candidate on one candidate; returns (report, Check)."""
    orig = original(orig_c, target)
    callees = callees or {}
    entry, code = orig.function_bytes(func)
    request = ScribeRequest(
        arch=orig.arch.name, entry=entry, decompiled="", disassembly="",
        callees=tuple(Callee(orig.symbols[n], n, p) for n, p in callees.items()),
        data_refs=tuple(DataRef(orig.symbols[g], g, "8 bytes") for g in globals_), original_name=func)
    result = ScribeResult(name=func, prototype=prototype, c_source=rec_c,
                          globals=[{"name": g, "address": f"{orig.symbols[g]:#x}"} for g in globals_],
                          callees_used=list(callees), notes="")
    known = {orig.symbols[n]: cproto.parse_prototype(p) for n, p in callees.items()}
    ctx = pipeline.CheckContext(orig, build.recompile_base(orig), Path(tempfile.mkdtemp(prefix="drdoom-t-")), FAST)
    rep = pipeline.FunctionReport(entry, func, name=func, prototype=prototype)
    c = pipeline.check_candidate(ctx, rep, 0, request, result, code, known, original_prototype=original_prototype)
    if not c.done:
        rep.verdict = {"counterexample": pipeline.COUNTEREXAMPLE, "lint": "REJECTED"}.get(c.kind, c.kind)
    return rep, c


def unsupported(rep):
    return rep.prover is not None and rep.prover["verdict"] == equiv.UNSUPPORTED


def assert_not_proven(rep):
    assert rep.verdict not in pipeline.CERTIFIED, (rep.verdict, rep.prover, rep.detail)


def assert_tested_not_proven(rep, why, unknown_ok=False):
    """The correct twin of a case the prover can't compare yet: UNSUPPORTED, then differential testing
    (UNKNOWN when every random run faults, e.g. calling a random function pointer)."""
    ok = (pipeline.TESTED, pipeline.UNKNOWN) if unknown_ok else (pipeline.TESTED,)
    assert rep.verdict in ok and unsupported(rep), (rep.verdict, rep.prover, rep.detail)
    assert why in rep.prover["reason"], rep.prover["reason"]


# ------------------------------------------------------------------ R7: the prototype text is checked

def test_prototype_says_void_but_body_returns_double_is_rejected():
    rep, c = check("x86_64-elf", "double f(double a, double b, int c) { return c ? a : b; }\n",
                   "double f(double a, double b, int c) { return c ? b : a; }\n", "void f(void)")
    assert rep.verdict == "REJECTED" and c.kind == "lint"
    assert "the prototype says void but the body returns double" in c.feedback
    assert rep.rounds[-1].stage == "lint"


@pytest.mark.parametrize("target", BOTH)
def test_typedef_hiding_a_double_is_compared(target):
    """W9: `typedef double real` gave has_float=False from the prototype words. The IR's types are used, and
    doubles are modelled now (spike/floats/PLAN.md step 4): compared in XMM0 / v0."""
    orig = "double f(double a, double b, int c) { return c ? a : b; }\n"
    wrong, _ = check(target, orig, "typedef double real;\nreal f(real a, real b, int c) { return c ? b : a; }\n",
                     "real f(real a, real b, int c)")
    assert wrong.verdict == pipeline.COUNTEREXAMPLE, (wrong.verdict, wrong.prover)
    assert "floating-point return value" in wrong.prover["reason"], wrong.prover
    twin, _ = check(target, orig, "typedef double real;\nreal f(real a, real b, int c) { return c ? a : b; }\n",
                    "real f(real a, real b, int c)")
    assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.prover, twin.detail)


@pytest.mark.parametrize("target", BOTH)
def test_void_prototype_for_a_float_function_with_ghidra_saying_double(target):
    """W11: the C and the prototype both say void; only the original returns a double. The IR of the C can't
    see that; Ghidra's prototype of the original can, and makes it UNSUPPORTED (conservative)."""
    rep, _ = check(target, "double f(double a, double b, int c) { return c ? a : b; }\n", "void f(void) { }\n",
                   "void f(void)", original_prototype="double f(double a, double b, int c)")
    assert_not_proven(rep)
    assert unsupported(rep) and "Ghidra" in rep.prover["reason"]


def test_knr_prototype_for_a_prototyped_definition_is_rejected():
    rep, c = check("x86_64-elf", "long f(long a) { return a + 1; }\n", "long f(long a) { return a + 1; }\n",
                   "long f()")
    assert rep.verdict == "REJECTED" and "empty parameter list" in c.feedback


def test_signature_comes_from_the_ir_and_is_recorded():
    rep, _ = check("x86_64-elf", "long f(long a) { return a + 1; }\n",
                   "typedef long word;\nword f(word a) { return a + 1; }\n", "word f(word a)")
    assert rep.verdict == pipeline.PROVEN
    assert rep.signature == {"ret_bytes": 8, "arg_bytes": [8]}           # cproto would have said 8 by luck
    assert rep.abi["definition"]["ret_parts"] == [["RAX", 8, "int"]] and rep.abi["calls"] == []


# ------------------------------------------------------------------ R4: structs passed by value

SP = "struct P { long a, b; };\n"
W5_ORIG = (SP + "__attribute__((noinline)) long g(struct P p, long c) { return p.a + p.b * 3 + c * 7; }\n"
                "long f(long x) { struct P p = { x, x }; return g(p, x) + 1; }\n")


@pytest.mark.parametrize("target", BOTH)
def test_struct16_by_value_counts_as_two_registers(target):
    """W5: `c` travels in RDX / x2 and is now compared."""
    g = {"g": "long g(struct P p, long c)"}
    wrong, _ = check(target, W5_ORIG, SP + "long g(struct P p, long c);\n"
                     "long f(long x) { struct P p = { x, x }; return g(p, x + 1) + 1; }\n", "long f(long x)", g)
    assert wrong.verdict == pipeline.COUNTEREXAMPLE, (wrong.verdict, wrong.prover)
    twin, _ = check(target, W5_ORIG, SP + "long g(struct P p, long c);\n"
                    "long f(long x) { struct P p = { x, x }; return g(p, x) + 1; }\n", "long f(long x)", g)
    assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.prover, twin.detail)


SB = "struct B { long a, b, c; };\n"
W6_ORIG = (SB + "__attribute__((noinline)) long g(struct B b) { return b.a + b.b * 3 + b.c * 7; }\n"
                "long f(long x, long y) { struct B b = { x, y, y }; return g(b) + 1; }\n")


@pytest.mark.parametrize("target", BOTH)
def test_big_struct_by_value_is_unsupported(target):
    """W6: x86-64 copies it into the stack-argument area, arm64 passes a pointer to a frame copy."""
    g = {"g": "long g(struct B b)"}
    wrong, _ = check(target, W6_ORIG, SB + "long g(struct B b);\n"
                     "long f(long x, long y) { struct B b = { x, y, y + 1 }; return g(b) + 1; }\n",
                     "long f(long x, long y)", g)
    assert_not_proven(wrong)
    twin, _ = check(target, W6_ORIG, SB + "long g(struct B b);\n"
                    "long f(long x, long y) { struct B b = { x, y, y }; return g(b) + 1; }\n",
                    "long f(long x, long y)", g)
    if target.startswith("x86"):
        # The copy in the stack-argument area is never compared: no TESTED (review E5).
        assert twin.verdict == pipeline.UNKNOWN and unsupported(twin), (twin.verdict, twin.detail)
        assert "passes a 24-byte struct by value on the stack, which is not compared" in twin.detail, twin.detail
    else:
        assert_tested_not_proven(twin, "struct")


# ------------------------------------------------------------------ R6: structs holding doubles

SD, SDD = "struct D { double d; long l; };\n", "struct DD { double a, b; };\n"


@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("case", ["W8b_return", "W8c_arg"])
def test_struct_of_doubles_is_compared(target, case):
    if case == "W8b_return":
        body = "struct DD f(long x) {{ union U u; u.l = x{}; struct DD r = {{ u.d, u.d }}; return r; }}\n"
        orig, rec, proto, g = SDD + U + body.format(""), SDD + U + body.format(" + 1"), "struct DD f(long x)", None
        twin_rec = orig
    else:
        callee = "__attribute__((noinline)) long g(struct DD s) { union U u; u.d = s.a; return u.l * 3; }\n"
        body = "long f(long x) {{ union U u; u.l = x{}; struct DD s = {{ u.d, u.d }}; return g(s) + 1; }}\n"
        orig = SDD + U + callee + body.format("")
        rec, twin_rec = (SDD + U + "long g(struct DD s);\n" + body.format(k) for k in (" + 1", ""))
        proto, g = "long f(long x)", {"g": "long g(struct DD s)"}
    wrong, _ = check(target, orig, rec, proto, g)
    assert wrong.verdict == pipeline.COUNTEREXAMPLE, (wrong.verdict, wrong.prover)
    twin, _ = check(target, orig, twin_rec, proto, g)
    if case == "W8c_arg" and target == "x86_64-elf":
        # The original's clang sees that g reads only s.a and leaves XMM1 unset; the separately compiled
        # rewrite sets it, and g's type says it is read: a (sound) false counterexample, as for an unused
        # long in a struct P passed in RDI:RSI ("call 0 argument 1").
        assert twin.verdict == pipeline.COUNTEREXAMPLE and "XMM1" in twin.prover["reason"], twin.prover
    else:
        assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.prover, twin.detail)


def test_struct_with_a_double_return_x86_is_compared():
    """W8: x86-64 returns struct { double; long } in XMM0 + RAX: both parts compared now."""
    body = "struct D f(long x) {{ union U u; u.l = x{}; struct D r = {{ u.d, x }}; return r; }}\n"
    wrong, _ = check("x86_64-elf", SD + U + body.format(""), SD + U + body.format(" + 1"), "struct D f(long x)")
    assert wrong.verdict == pipeline.COUNTEREXAMPLE and "XMM0" in wrong.prover["reason"], wrong.prover
    twin, _ = check("x86_64-elf", SD + U + body.format(""), SD + U + body.format(""), "struct D f(long x)")
    assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.prover, twin.detail)


def test_struct_with_a_double_return_arm64_is_compared_in_x0_x1():
    """W8 on AAPCS64: a non-HFA { double, long } comes back in x0:x1, which the prover compares."""
    body = "struct D f(long x) {{ union U u; u.l = x{}; struct D r = {{ u.d, x }}; return r; }}\n"
    wrong, _ = check("aarch64-macho", SD + U + body.format(""), SD + U + body.format(" + 1"), "struct D f(long x)")
    assert wrong.verdict == pipeline.COUNTEREXAMPLE, (wrong.verdict, wrong.prover)
    twin, _ = check("aarch64-macho", SD + U + body.format(""), SD + U + body.format(""), "struct D f(long x)")
    assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.prover, twin.detail)


# ------------------------------------------------------------------ R5: variadic arguments on the stack

VA = ("#include <stdarg.h>\n__attribute__((noinline)) long g(const char *fmt, ...) { va_list ap; va_start(ap, fmt);"
      " long s = 0; for (int i = 0; i < 8; i++) s = s * 3 + va_arg(ap, long); va_end(ap); return s; }\n"
      "long f(const char *s, long x) { return g(s, x,x,x,x,x,x,x,x) + 1; }\n")


def test_variadic_stack_arguments_are_compared_x86():
    g = {"g": "long g(const char *fmt, ...)"}
    wrong, _ = check("x86_64-elf", VA, "long g(const char *fmt, ...);\n"
                     "long f(const char *s, long x) { return g(s, x,x,x,x,x,x,x,x + 1) + 1; }\n",
                     "long f(const char *s, long x)", g)
    assert wrong.verdict == pipeline.COUNTEREXAMPLE, (wrong.verdict, wrong.prover)
    twin, _ = check("x86_64-elf", VA, "long g(const char *fmt, ...);\n"
                    "long f(const char *s, long x) { return g(s, x,x,x,x,x,x,x,x) + 1; }\n",
                    "long f(const char *s, long x)", g)
    assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.prover, twin.detail)


# ------------------------------------------------------------------ R1: calls through function pointers

NINE_T = "long (*g)(long,long,long,long,long,long,long,long,long)"


@pytest.mark.parametrize("target", BOTH)
def test_indirect_call_with_a_float_argument_is_compared(target):
    """The double the call-site type gives is compared in XMM0 / v0 (it was UNSUPPORTED before floats were
    modelled). Any label is the "stack" one or, since the C's function-pointer type is used at registers too
    (G16), the function-pointer one (arm64: the original leaves x7 unset)."""
    orig = U + "long f(long (*g)(double), long x, long y) { union U u; u.l = x; return g(u.d) + y; }\n"
    wrong, _ = check(target, orig, U + "long f(long (*g)(double), long x, long y) "
                     "{ union U u; u.l = y; return g(u.d) + y; }\n", "long f(long (*g)(double), long x, long y)")
    assert wrong.verdict == pipeline.COUNTEREXAMPLE, (wrong.verdict, wrong.prover)
    twin, _ = check(target, orig, orig, "long f(long (*g)(double), long x, long y)")
    assert twin.verdict in (pipeline.PROVEN, pipeline.PROVEN_ASSUMING), (twin.verdict, twin.prover, twin.detail)
    assert all(a.startswith(("callees read no stack argument", "callees reached through a function pointer read "
                             "only the arguments its function-pointer type")) for a in twin.assumes), twin.assumes
    assert [c["indirect"] for c in twin.abi["calls"]] == [True]


@pytest.mark.parametrize("target", BOTH)
def test_indirect_call_with_stack_arguments(target):
    """x86-64: the stack arguments are read by the C's function-pointer type (G13) and compared, so the twin is
    proven and a wrong 9th argument is not. Apple arm64 packs stack arguments by type: still refused."""
    orig = f"long f({NINE_T}, long x) {{ return g(x,x,x,x,x,x,x,x,x) + 1; }}\n"
    wrong, _ = check(target, orig, f"long f({NINE_T}, long x) {{ return g(x,x,x,x,x,x,x,x,x + 1) + 1; }}\n",
                     f"long f({NINE_T}, long x)")
    assert_not_proven(wrong)
    twin, _ = check(target, orig, orig, f"long f({NINE_T}, long x)")
    if target.startswith("x86"):
        assert twin.verdict in (pipeline.PROVEN, pipeline.PROVEN_ASSUMING), (twin.verdict, twin.prover)
    else:
        assert_tested_not_proven(twin, "Apple", unknown_ok=True)


@pytest.mark.parametrize("target", BOTH)
def test_plain_indirect_call_still_proves(target):
    orig = "long f(long (*g)(long, long), long x) { return g(x, x + 1) * 2; }\n"
    twin, _ = check(target, orig, orig, "long f(long (*g)(long, long), long x)")
    assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.prover, twin.detail)


# ------------------------------------------------------------------ L2: struct returns

@pytest.mark.parametrize("target", BOTH)
def test_small_struct_return_with_a_call_stays_proven(target):
    orig = ("struct S { int a; };\n__attribute__((noinline)) int g(int v) { return v * 3; }\n"
            "struct S f(int x) { struct S s = { g(x) + 1 }; return s; }\n")
    rec = "struct S { int a; };\nint g(int v);\nstruct S f(int x) { struct S s = { g(x) + 1 }; return s; }\n"
    rep, _ = check(target, orig, rec, "struct S f(int x)", {"g": "int g(int v)"})
    assert rep.verdict == pipeline.PROVEN, (rep.verdict, rep.prover, rep.detail)
    assert rep.signature["ret_bytes"] == 4


TWELVE = ("struct T3 {{ int a, b, c; }};\n__attribute__((noinline)) int g(int v) {{ return v * 3; }}\n"
          "struct T3 f(int x) {{ struct T3 s = {{ g(x), x, x{} }}; return s; }}\n")


@pytest.mark.parametrize("target", BOTH)
def test_twelve_byte_struct_return(target):
    rec = "struct T3 {{ int a, b, c; }};\nint g(int v);\nstruct T3 f(int x) {{ struct T3 s = {{ g(x), x, x{} }}; return s; }}\n"
    g = {"g": "int g(int v)"}
    twin, _ = check(target, TWELVE.format(""), rec.format(""), "struct T3 f(int x)", g)
    assert twin.verdict in (pipeline.PROVEN, pipeline.PROVEN_ASSUMING), (twin.verdict, twin.prover, twin.detail)
    assert twin.signature["ret_bytes"] == 12
    wrong, _ = check(target, TWELVE.format(""), rec.format(" + 1"), "struct T3 f(int x)", g)
    assert wrong.verdict == pipeline.COUNTEREXAMPLE, (wrong.verdict, wrong.prover)


@pytest.mark.parametrize("target", BOTH)
def test_sret_return_is_unsupported_not_a_counterexample(target):
    orig = ("struct B4 { long a, b, c; };\n__attribute__((noinline)) long g(long v) { return v * 3; }\n"
            "struct B4 f(long x) { struct B4 s = { g(x), x, x }; return s; }\n")
    rec = "struct B4 { long a, b, c; };\nlong g(long v);\nstruct B4 f(long x) { struct B4 s = { g(x), x, x }; return s; }\n"
    rep, _ = check(target, orig, rec, "struct B4 f(long x)", {"g": "long g(long v)"})
    assert_tested_not_proven(rep, "hidden pointer")


# ------------------------------------------------------------------ callee signatures can't be narrowed by the C

def test_a_callee_declared_with_fewer_arguments_still_has_them_compared():
    """The C declares g with one argument; g's known prototype has two, so both are compared."""
    orig = "__attribute__((noinline)) long g(long a, long b) { return a * 3 + b; }\nlong f(long x) { return g(x, x) + 1; }\n"
    rec = "long g(long a);\nlong f(long x) { return g(x) + 1; }\n"
    rep, _ = check("x86_64-elf", orig, rec, "long f(long x)", {"g": "long g(long a, long b)"})
    assert rep.verdict == pipeline.COUNTEREXAMPLE, (rep.verdict, rep.prover)
    assert "argument 1" in rep.counterexample["differs"]


# ------------------------------------------------------------------ policy U3

U8_ORIG = "#include <stdint.h>\nuint8_t f(int a, int b) { return a + b; }\n"
U8_GOOD = "#include <stdint.h>\nuint8_t f(int a, int b) { uint8_t s = a + b; if (s == 0) return 0; return s; }\n"
U8_BAD = "#include <stdint.h>\nuint8_t f(int a, int b) { uint8_t s = a + b; if (s == 0) return 1; return s; }\n"


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_junk_in_the_upper_return_bits_gives_a_labelled_proof(target):
    """Compared in full, the versions differ above bit 7 when the sum's low byte is 0; at the declared
    uint8_t they are equal. Accepted with a label, never as plain PROVEN."""
    rep, c = check(target, U8_ORIG, U8_GOOD, "uint8_t f(int a, int b)")
    assert c.done and rep.verdict == pipeline.PROVEN_ASSUMING, (rep.verdict, rep.prover, rep.detail)
    assert rep.assumes == ["return type uint8_t"]
    assert rep.label == "PROVEN (assumes return type uint8_t)"
    assert rep.prover["verdict"] == pipeline.PROVEN_ASSUMING and rep.prover["full_width"]["verdict"] == "COUNTEREXAMPLE"
    assert rep.detail.startswith("assumes return type uint8_t")
    lines = rep.certificate.splitlines()
    assert lines[0].startswith("; drdoom equivalence certificate")
    assert any(ln.startswith("; ASSUMES (not checked): callers use only bits 0..7 of") for ln in lines)
    d = rep.to_dict()
    assert d["verdict"] == "PROVEN_ASSUMING" and d["label"] == rep.label and d["assumes"] == rep.assumes


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_a_difference_inside_the_declared_type_is_still_a_counterexample(target):
    rep, _ = check(target, U8_ORIG, U8_BAD, "uint8_t f(int a, int b)")
    assert rep.verdict == pipeline.COUNTEREXAMPLE, (rep.verdict, rep.prover)
    assert rep.prover["full_width"]["verdict"] == "COUNTEREXAMPLE"       # the declared width was tried too


def test_apple_extends_small_returns_so_the_rewrite_is_plainly_proven():
    rep, _ = check("aarch64-macho", U8_ORIG, U8_GOOD, "uint8_t f(int a, int b)")
    assert rep.verdict == pipeline.PROVEN and rep.label == "" and rep.assumes == [], (rep.verdict, rep.prover)


def test_identical_code_is_plain_proven_without_a_label():
    rep, _ = check("x86_64-elf", U8_ORIG, U8_ORIG, "uint8_t f(int a, int b)")
    assert rep.verdict == pipeline.PROVEN and not rep.label and "full_width" not in rep.prover


def test_a_long_return_has_nothing_to_relax():
    orig = "long f(long a, long b) { return a + b; }\n"
    rep, _ = check("x86_64-elf", orig, "long f(long a, long b) { return a - b; }\n", "long f(long a, long b)")
    assert rep.verdict == pipeline.COUNTEREXAMPLE and "full_width" not in rep.prover


ARG_ORIG = ("#include <stdint.h>\n__attribute__((noinline)) int g(uint8_t v) { return v * 3; }\n"
            "int f(int a, int b) { return g(a + b) + 1; }\n")
ARG_REC = ("#include <stdint.h>\nint g(uint8_t v);\n"
           "int f(int a, int b) { uint8_t s = a + b; if (s == 0) return g(0) + 1; return g(s) + 1; }\n")


def test_junk_in_the_upper_argument_bits_gives_a_labelled_proof():
    """Linux arm64 callers needn't extend a uint8_t argument: the original passes a + b as is, the rewrite
    passes 0 when the low byte is 0. Equal at the declared width only: labelled."""
    rep, _ = check("aarch64-elf", ARG_ORIG, ARG_REC, "int f(int a, int b)", {"g": "int g(uint8_t v)"})
    assert rep.verdict == pipeline.PROVEN_ASSUMING, (rep.verdict, rep.prover)
    # Also, since the review fixes: x0 before the call differs (a + b vs s), so taking it to hold g's result
    # after the call is labelled ("result": a callee that returns nothing may leave it unchanged); and the
    # rewrite uses x8 for a temporary where the original leaves its entry value ("x8 entry").
    assert rep.assumes[0] == "argument types of g", rep.assumes
    assert all(a.startswith(("callees write their result to x0", "this function returns no struct"))
               for a in rep.assumes[1:]), rep.assumes
    assert rep.label.startswith("PROVEN (assumes argument types of g"), rep.label
    fw = rep.prover["full_width"]
    assert (fw["verdict"], fw["reason"]) == ("COUNTEREXAMPLE", "call 0 argument 0"), fw
    assert "the first pass" in fw["note"], fw          # coverage gap G9: says what the first pass compares
    assert any("g uses only bits 0..7 of argument 0 (x0)" in ln for ln in rep.certificate.splitlines())


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-macho"])
def test_callers_that_extend_small_arguments_prove_plainly(target):
    """x86-64 clang and Apple arm64 callers extend a uint8_t argument to 32 bits, so both versions agree.
    (arm64: the two versions keep different temporaries in x8 at the call, and g's own C isn't proven, so
    leaving x8 out rests on g's declared type: the "x8" label, and only that.)"""
    rep, _ = check(target, ARG_ORIG, ARG_REC, "int f(int a, int b)", {"g": "int g(uint8_t v)"})
    if target == "aarch64-macho":
        assert rep.verdict == pipeline.PROVEN_ASSUMING, (rep.verdict, rep.prover)
        assert rep.assumes == ["callees not declared to return a struct through x8 don't read x8"], rep.assumes
        return
    assert rep.verdict == pipeline.PROVEN and not rep.assumes, (rep.verdict, rep.prover)


def test_label_text():
    assert contract.label(contract.PROVEN_ASSUMING, ["return type int"]) == "PROVEN (assumes return type int)"
    assert contract.label(contract.BOUNDED_ASSUMING, ["a", "b"]) == "BOUNDED (assumes a; b)"
    assert contract.ret_bytes(1, "apple-arm64") == 4 and contract.ret_bytes(1, "sysv") == 1
    assert contract.arg_bytes(1, "sysv") == 4 and contract.arg_bytes(1, "aapcs64") == 1
    assert contract.strict_ret_bytes(0) == 8 and contract.strict_ret_bytes(12) == 16
