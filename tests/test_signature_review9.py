"""Regression tests for signature review 9 (abi_facts, cproto, make_plan): pairs that were plain PROVEN although
the two versions differ on hardware. (Its F3, float arguments the C leaves out, is in test_vector_args_at_calls.)

F1  a return wider than 8 bytes was compared only in the first register when the C declares 8 bytes or less.
F2  arm64 _BitInt(65..127) was counted as one register.
F4  cproto missed Ghidra's (and C's) other floating-point type names: float2, float10, float16, longdouble,
    _Float16, __bf16, so the float gate on Ghidra's prototype didn't fire.
"""

from __future__ import annotations

import pytest

from drdoom import cproto, pipeline
from tests.test_types_from_ir import assert_not_proven, check

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

X, AE, AM = "x86_64-elf", "aarch64-elf", "aarch64-macho"

# ------------------------------------------------------------------ F4: Ghidra's float type names

LD = "long double f(long double *p) { return *p; }\n"


@pytest.mark.parametrize("target,ghidra", [(AE, "float16"), (X, "float16"), (AE, "longdouble"), (X, "float10")])
def test_f4_long_double_with_ghidras_name_is_not_proven(target, ghidra):
    rep, c = check(target, LD, "void f(long double *p) { }\n", "void f(long double *p)",
                   original_prototype=f"{ghidra} f({ghidra} *param_1)")
    assert_not_proven(rep)


@pytest.mark.parametrize("target", [AE, X])
def test_f4_half_with_ghidras_name_is_not_proven(target):
    rep, c = check(target, "_Float16 f(_Float16 *p) { return *p; }\n", "void f(_Float16 *p) { }\n",
                   "void f(_Float16 *p)", original_prototype="float2 f(float2 *param_1)")
    assert_not_proven(rep)


@pytest.mark.parametrize("name", ["float", "double", "long double", "float2", "float4", "float8", "float10",
                                  "float16", "longdouble", "_Float16", "_Float32", "_Float64", "_Float128",
                                  "__bf16", "__fp16", "__float128", "__float80"])
def test_f4_every_float_type_name_counts(name):
    assert cproto.parse_prototype(f"long g({name} x)").has_float
    assert cproto.parse_prototype(f"{name} g(long x)").has_float


@pytest.mark.parametrize("proto", ["long g(float *p)", "long g(undefined8 x)", "long g(floater x)",
                                   "long g(double_t_ptr x)"])
def test_f4_twin_pointers_and_other_names_are_not_floats(proto):
    assert not cproto.parse_prototype(proto).has_float


def test_f4_twin_double_prototype_still_refused():
    rep, c = check(AE, LD, "void f(long double *p) { }\n", "void f(long double *p)",
                   original_prototype="double f(double *param_1)")
    assert_not_proven(rep)
    assert rep.verdict in (pipeline.TESTED, pipeline.UNKNOWN), rep.verdict


# ------------------------------------------------------------------ F2: _BitInt(65..127) takes two registers

BO = "_BitInt(65) f(long x) { return (_BitInt(65))x * 2; }\n"


@pytest.mark.parametrize("target", [AE, AM, X])
def test_f2_bitint65_result_compares_its_second_register(target):
    """Bit 64 of the result is in x1 (RDX): the recovered C loses it."""
    rep, c = check(target, BO, "_BitInt(65) f(long x) { return (_BitInt(65))(long)((unsigned long)x * 2); }\n",
                   "_BitInt(65) f(long x)")
    assert_not_proven(rep)


@pytest.mark.parametrize("target", [AE, X])
def test_f2_twin_bitint65_result_is_proven(target):
    rep, c = check(target, BO, BO, "_BitInt(65) f(long x)")
    assert rep.verdict in pipeline.CERTIFIED, (rep.verdict, rep.prover, rep.detail)
    assert rep.signature["ret_bytes"] > 8, rep.signature


@pytest.mark.parametrize("target", [AE, AM])
def test_f2_bitint65_argument_takes_an_even_register_pair(target):
    from drdoom import abi_facts, build, contract
    from drdoom.arch import AARCH64
    src = "long g(long a, _BitInt(65) b, long c) { return a + (long)b + c; }\n"
    abi = contract.APPLE_ARM64 if target == AM else contract.AAPCS64
    ff = abi_facts.analyze_ir(build.emit_ir(src, AARCH64, abi), "g", AARCH64, abi)
    regs = [[p.loc for p in a.parts] for a in ff.definition.args]
    assert regs == [["x0"], ["x2", "x3"], ["x4"]], regs


# ------------------------------------------------------------------ F1: a result wider than the C's type

O16 = "__int128 f(long x) { return (__int128)x * 3 + ((__int128)(x ^ 5) << 64); }\n"
R8 = "long f(long x) { return x * 3; }\n"
ALL = [X, AE, AM]


@pytest.mark.parametrize("target", ALL)
@pytest.mark.parametrize("ghidra", ["__int128 f(long x)", "undefined1 [16] f(long param_1)",
                                    "undefined16 f(long param_1)"])
def test_f1_ghidra_says_16_bytes_and_the_c_says_8(target, ghidra):
    """Ghidra's prototype of the original returns 16 bytes: the strict pass compares both result registers,
    so the C's `long` is at best a labelled assumption."""
    rep, c = check(target, O16, R8, "long f(long x)", original_prototype=ghidra)
    assert rep.verdict != pipeline.PROVEN, (rep.verdict, rep.label, rep.prover)


@pytest.mark.parametrize("target", ALL)
def test_f1_twin_ghidra_says_8_bytes(target):
    rep, c = check(target, R8, R8, "long f(long x)", original_prototype="long f(long param_1)")
    assert rep.verdict == pipeline.PROVEN, (rep.verdict, rep.label, rep.prover)


# A caller in the original that reads only the upper half of f's result (RDX / x1).
CALLER = ("__attribute__((noinline)) " + O16 +
          "__attribute__((noinline)) long h(long x) { __int128 r = f(x); return (long)(r >> 64) * 7; }\n")


def _check_with_callers(target, rec, prototype, names, orig=CALLER):
    import tempfile
    from pathlib import Path

    from drdoom import build
    from drdoom.scribe import ScribeRequest, ScribeResult
    from tests.fakes import fake_analyze
    from tests.helpers import original
    from tests.test_types_from_ir import FAST
    img = original(orig, target)
    funcs = fake_analyze(img, names, calls={"h": ["f"]}, data={})(img.path)
    entry, code = img.function_bytes("f")
    ctx = pipeline.CheckContext(img, build.recompile_base(img), Path(tempfile.mkdtemp(prefix="drdoom-t-")), FAST,
                                return_use=pipeline.return_use_lookup(img, funcs))
    rep = pipeline.FunctionReport(entry, "f", name="f", prototype=prototype)
    req = ScribeRequest(arch=img.arch.name, entry=entry, decompiled="", disassembly="", callees=(), data_refs=(),
                        original_name="f")
    res = ScribeResult(name="f", prototype=prototype, c_source=rec, globals=[], callees_used=[], notes="")
    c = pipeline.check_candidate(ctx, rep, 0, req, res, code, {})
    return rep, c


@pytest.mark.parametrize("target", [X, AE])
@pytest.mark.parametrize("rec,proto", [(R8, "long f(long x)"), ("void f(long x) { }\n", "void f(long x)")])
def test_f1_callers_read_the_second_result_register(target, rec, proto):
    rep, c = _check_with_callers(target, rec, proto, ["f", "h"])
    assert not c.done and c.kind == "lint", (c.kind, rep.verdict, rep.label)
    assert ("RDX" if target == X else "x1") in c.feedback, c.feedback


@pytest.mark.parametrize("target", [X, AE])
def test_f1_twin_16_byte_type_with_callers_reading_it_is_proven(target):
    rep, c = _check_with_callers(target, O16, "__int128 f(long x)", ["f", "h"])
    assert c.done and rep.verdict == pipeline.PROVEN, (c.kind, rep.verdict, c.feedback)


@pytest.mark.parametrize("target", [X, AE])
def test_f1_twin_no_caller_reads_the_second_register(target):
    rep, c = _check_with_callers(target, R8, "long f(long x)", ["f"])
    assert "second half" not in (c.feedback or ""), c.feedback


# The GCC red team's R2 pairs (spike/redteam-x86/REDTEAM.md): a two-field struct and an unsigned __int128.
P_ORIG = ("struct P { long sum, diff; };\n"
          "__attribute__((noinline)) struct P f(long a, long b) { struct P p = {a + b, a - b}; return p; }\n"
          "__attribute__((noinline)) long h(long a, long b) { struct P p = f(a, b); return p.sum * 1000 + p.diff; }\n")
U_ORIG = ("__attribute__((noinline)) unsigned __int128 f(unsigned long a, unsigned long b) "
          "{ return (unsigned __int128)a * b; }\n"
          "__attribute__((noinline)) unsigned long h(unsigned long a, unsigned long b) "
          "{ unsigned __int128 r = f(a, b); return (unsigned long)(r >> 64) ^ (unsigned long)r; }\n")
R2 = {"struct": (P_ORIG, "long f(long a, long b) { return a + b; }\n", "long f(long a, long b)",
                 "struct P { long sum, diff; };\nstruct P f(long a, long b) { struct P p = {a + b, a - b}; return p; }\n",
                 "struct P f(long a, long b)"),
      "u128": (U_ORIG, "unsigned long f(unsigned long a, unsigned long b) { return a * b; }\n",
               "unsigned long f(unsigned long a, unsigned long b)",
               "unsigned __int128 f(unsigned long a, unsigned long b) { return (unsigned __int128)a * b; }\n",
               "unsigned __int128 f(unsigned long a, unsigned long b)")}


@pytest.mark.parametrize("target", [X, AE])
@pytest.mark.parametrize("case", sorted(R2))
def test_r2_first_half_of_a_two_register_result_is_rejected(target, case):
    orig, rec, proto, _, _ = R2[case]
    rep, c = _check_with_callers(target, rec, proto, ["f", "h"], orig)
    assert not c.done and c.kind == "lint", (c.kind, rep.verdict, rep.label)


@pytest.mark.parametrize("target", [X, AE])
@pytest.mark.parametrize("case", sorted(R2))
def test_r2_twin_whole_result_is_proven(target, case):
    orig, _, _, rec, proto = R2[case]
    rep, c = _check_with_callers(target, rec, proto, ["f", "h"], orig)
    assert c.done and rep.verdict == pipeline.PROVEN, (c.kind, rep.verdict, c.feedback)
