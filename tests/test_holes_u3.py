"""Wrong-PROVEN holes from callee prototypes that are trusted without a check, from
spike/review/TYPES-U3-REVIEW.md (findings H1, H2, H3, M1, M2, M3). L1-L3 are not wrong-PROVEN findings and have
no test here (see HOLES.md).

`*_not_proven` tests: the pair behaves differently on hardware if the callee really is what the original code
says, so the verdict must NOT be a plain PROVEN (a PROVEN_ASSUMING with a label that names the assumption, a
COUNTEREXAMPLE, UNSUPPORTED/TESTED are all fine). They fail on main until the prover is fixed.
`*_twin` tests: the correct version, which must still be a plain PROVEN (they pass today).

They go through pipeline.check_candidate (tests/test_types_from_ir.check) or pipeline.run with the fake
scribe, as the real tool does. Apple-only cases skip off macOS (Mach-O builds need the SDK).
"""

from __future__ import annotations

import json
import tempfile
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import pipeline
from drdoom.persona import Output
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original
from tests.test_types_from_ir import check

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

PLAIN = pipeline.PROVEN          # the verdict that carries no label
TARGETS = ["x86_64-elf", "aarch64-elf"]


def assert_not_plain_proven(rep):
    assert rep.verdict != "build error", ("the C did not build: the test proves nothing", rep.detail)
    assert rep.verdict != PLAIN, (rep.verdict, rep.label, rep.prover, rep.detail)


def assert_plain_proven(rep):
    assert rep.verdict == PLAIN, (rep.verdict, rep.label, rep.prover, rep.detail)


# ------------------------------------------------------------------------------------------------ H1
# g really returns int but its known prototype says unsigned char (Ghidra `undefined` return, or its own
# recovered C). The model zero-extends g's result from the declared width in both versions, so a caller that
# drops bits 8..31 looks equal. Hardware (x86-64, a=1): original f returns 301, the rewrite returns 45.

H1_ORIG = ("__attribute__((noinline)) int g(int a) { return a * 300; }\n"
           "int f(int a) { return g(a) + 1; }\n")
H1_REC = "unsigned char g(int a);\nint f(int a) { return g(a) + 1; }\n"


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("proto", ["unsigned char g(int a)", "undefined1 g(int a)"])
def test_h1_callee_result_width_trusted_not_proven(target, proto):
    """The caller's C (unsigned char g(int); f = g(a) + 1) matches the original f only if g returns < 256."""
    from drdoom import cproto
    p = cproto.ghidra_to_c(proto) if "undefined" in proto else proto
    rep, _ = check(target, H1_ORIG, H1_REC, "int f(int a)", {"g": p})
    assert_not_plain_proven(rep)


@pytest.mark.parametrize("proto", ["unsigned char g(int a)", "undefined1 g(int a)"])
def test_h1_apple_caller_relying_on_callee_extension_is_proven(proto):
    """Changed from the review's expectation (aarch64-macho was in the test above). Apple arm64 callers rely on
    the callee to extend a char result to 32 bits and use w0 as it is, so the recovered f is `add w0, w0, #1`,
    like the original, whatever g really returns (the review notes the pair agrees on hardware). Both versions
    call the same g, and the strict model shares bits 0..31 of its result (the ABI makes the callee define
    them) without trusting the prototype's extension: a plain PROVEN that relies on no prototype."""
    from drdoom import cproto
    p = cproto.ghidra_to_c(proto) if "undefined" in proto else proto
    rep, _ = check("aarch64-macho", H1_ORIG, H1_REC, "int f(int a)", {"g": p})
    assert_plain_proven(rep)


@pytest.mark.parametrize("target", TARGETS)
def test_h1_correct_prototype_twin(target):
    """With g's real prototype the same caller is PROVEN."""
    rep, _ = check(target, H1_ORIG, "int g(int a);\nint f(int a) { return g(a) + 1; }\n", "int f(int a)",
                   {"g": "int g(int a)"})
    assert_plain_proven(rep)


@pytest.mark.parametrize("target", TARGETS)
def test_h1_really_narrow_callee_twin(target):
    """g really returns unsigned char: the caller that uses the narrow result is PROVEN."""
    src = ("__attribute__((noinline)) unsigned char g(int a) { return a * 300; }\n"
           "int f(int a) { return g(a) + 1; }\n")
    rep, _ = check(target, src, H1_REC, "int f(int a)", {"g": "unsigned char g(int a)"})
    assert_plain_proven(rep)


# ------------------------------------------------------------------------------------------------ H2
# Apple arm64: callees sign-extend signed char/short results to 32 bits and callers rely on that; the model
# zero-extends. Even with the CORRECT prototype, a caller that zero-extends is PROVEN. Hardware (Apple arm64,
# a=-1): original f returns -2, the rewrite 254. (x86-64 and Linux arm64 callers extend themselves, so they
# are already caught: the test runs on all three, but only the macho one fails today.)

@pytest.mark.parametrize("target", TARGETS + ["aarch64-macho"])
@pytest.mark.parametrize("ty,mask", [("signed char", "unsigned char"), ("short", "unsigned short")])
def test_h2_apple_signed_small_result_not_proven(target, ty, mask):
    orig = (f"__attribute__((noinline)) {ty} g(int a) {{ return ({ty})(a * 3); }}\n"
            "int f(int a) { return g(a) + 1; }\n")
    rec = f"{ty} g(int a);\nint f(int a) {{ return ({mask})g(a) + 1; }}\n"
    rep, _ = check(target, orig, rec, "int f(int a)", {"g": f"{ty} g(int a)"})
    assert_not_proven_or_counterexample(rep)


def assert_not_proven_or_counterexample(rep):
    assert_not_plain_proven(rep)


@pytest.mark.parametrize("target", TARGETS + ["aarch64-macho"])
@pytest.mark.parametrize("ty", ["signed char", "short"])
def test_h2_signed_small_result_twin(target, ty):
    """The caller that sign-extends (what the original does) is PROVEN."""
    orig = (f"__attribute__((noinline)) {ty} g(int a) {{ return ({ty})(a * 3); }}\n"
            "int f(int a) { return g(a) + 1; }\n")
    rec = f"{ty} g(int a);\nint f(int a) {{ return g(a) + 1; }}\n"
    rep, _ = check(target, orig, rec, "int f(int a)", {"g": f"{ty} g(int a)"})
    assert_plain_proven(rep)


# ------------------------------------------------------------------------------------------------ H3
# The known prototype lists fewer parameters than g reads (Ghidra missed one, or `void`). Argument registers
# past the listed count are never compared, even in the strict pass. Hardware: g reads the second argument
# register, which holds y*5 in the original and a stale y in the rewrite.

H3_ORIG = ("__attribute__((noinline)) long g(long a, long b) { return a * 3 + b; }\n"
           "long f(long x, long y) { return g(x, y * 5) + 1; }\n")


@pytest.mark.parametrize("target", TARGETS + ["aarch64-macho"])
@pytest.mark.parametrize("proto,rec", [
    ("long g(long a)", "long g(long a);\nlong f(long x, long y) { return g(x) + 1; }\n"),
    ("long g(void)", "long g(void);\nlong f(long x, long y) { return g() + 1; }\n"),
], ids=["one_arg", "no_args"])
def test_h3_callee_arguments_past_prototype_not_proven(target, proto, rec):
    rep, _ = check(target, H3_ORIG, rec, "long f(long x, long y)", {"g": proto})
    assert_not_plain_proven(rep)


@pytest.mark.parametrize("target", TARGETS)
def test_h3_correct_prototype_twin(target):
    rep, _ = check(target, H3_ORIG, "long g(long a, long b);\nlong f(long x, long y) { return g(x, y * 5) + 1; }\n",
                   "long f(long x, long y)", {"g": "long g(long a, long b)"})
    assert_plain_proven(rep)


# ------------------------------------------------------------------------------------------------ M1
# Stack arguments of a callee are compared at the declared width with no full-width pass and no label. The
# callee's 9th argument is really int; the known prototype says char; the caller passes (char)h.

M1_P = "long g(long a, long b, long c, long d, long e, long f, long g7, long g8, {t} h)"
M1_ORIG = ("__attribute__((noinline)) " + M1_P.format(t="int") + " { return a + b + c + d + e + f + g7 + g8 + h; }\n"
           "long f(long a, int h) { return g(a, a, a, a, a, a, a, a, h) + 1; }\n")


@pytest.mark.parametrize("target", TARGETS)
def test_m1_callee_stack_argument_width_not_proven(target):
    p = M1_P.format(t="char")
    rec = p + ";\nlong f(long a, int h) { return g(a, a, a, a, a, a, a, a, (char)h) + 1; }\n"
    rep, _ = check(target, M1_ORIG, rec, "long f(long a, int h)", {"g": p})
    assert_not_plain_proven(rep)


@pytest.mark.parametrize("target", TARGETS)
def test_m1_correct_prototype_twin(target):
    p = M1_P.format(t="int")
    rec = p + ";\nlong f(long a, int h) { return g(a, a, a, a, a, a, a, a, h) + 1; }\n"
    rep, _ = check(target, M1_ORIG, rec, "long f(long a, int h)", {"g": p})
    assert_plain_proven(rep)


# ------------------------------------------------------------------------------------------------ M2, M3
# Pipeline level (fake scribe, real compiler, prover and fuzzer). The scribe's answers are canned.

FAST = pipeline.Options(timeout_ms=30000, fuzz_proven=20, fuzz_tested=20, max_repairs=1)
PIPE_ORIG = ("__attribute__((noinline)) int g(int a) { return a * 300; }\n"
             "int f(int a) { return g(a) + 1; }\n")
CALLER_U8 = "unsigned char g(int a);\nint f(int a) { return g(a) + 1; }\n"
CALLER_INT = "int g(int a);\nint f(int a) { return g(a) + 1; }\n"


def run_pipeline(target, answers):
    img = original(PIPE_ORIG, target)
    out_dir = Path(tempfile.mkdtemp(prefix="holes-u3-")) / "out"
    console = Console(record=True, width=200, color_system=None)
    pipeline.run(img.path, out_dir, FakeScribe(answers), Output("quiet", console=console, err_console=console),
                 analyze=fake_analyze(img, ["g", "f"], calls={"f": ["g"]}, data={}), options=FAST)
    doc = json.loads((out_dir / "report.json").read_text())
    return {fn["orig_name"]: fn for fn in doc["functions"]}


@pytest.mark.parametrize("target", ["x86_64-elf"])
def test_m2_rejected_callee_prototype_not_trusted(target):
    """g's only candidate is rejected (its prototype field says unsigned char, its body returns int), so g ends
    FAILED. f is recovered against that unchecked prototype and, today, comes out plain PROVEN."""
    fns = run_pipeline(target, {
        "g": [answer("g", "int g(int a) { return a * 300; }\n", prototype="unsigned char g(int a)")],
        "f": [answer("f", CALLER_U8, callees_used=["g"])]})
    assert fns["g"]["verdict"] not in pipeline.CERTIFIED, fns["g"]["verdict"]
    assert fns["f"]["verdict"] != PLAIN, (fns["f"]["verdict"], fns["f"]["label"], fns["f"]["detail"])


@pytest.mark.parametrize("target", ["x86_64-elf"])
def test_m2_twin_recovered_callee_proven(target):
    """The correct run: g recovered as int, f against it. Both plain PROVEN."""
    fns = run_pipeline(target, {
        "g": [answer("g", "int g(int a) { return a * 300; }\n")],
        "f": [answer("f", CALLER_INT, callees_used=["g"])]})
    assert fns["g"]["verdict"] == PLAIN and fns["f"]["verdict"] == PLAIN, {k: v["verdict"] for k, v in fns.items()}


NARROW_G = {"g": [answer("g", "unsigned char g(int a) { return a * 300; }\n")],
            "f": [answer("f", CALLER_U8, callees_used=["g"])]}


@pytest.mark.parametrize("target", TARGETS)
def test_m3_label_refuted_by_known_callers_not_accepted(target):
    """M3: g recovered as unsigned char is labelled 'PROVEN (assumes return type unsigned char)' although the
    original caller reads 4 bytes of its result (pipeline.return_use says so): drdoom can refute its own
    assumption and accepts the proof anyway. Fixed when that candidate is rejected (feedback: declare int)."""
    g = run_pipeline(target, NARROW_G)["g"]
    assert g["verdict"] != pipeline.PROVEN_ASSUMING, (g["verdict"], g["label"])


@pytest.mark.parametrize("target", TARGETS)
def test_h1_pipeline_caller_of_narrow_callee_not_proven(target):
    """H1 end to end: f, recovered against g's unsigned char prototype, is plain PROVEN, though it is only
    right if g's assumption holds. The label of g does not reach f."""
    f = run_pipeline(target, NARROW_G)["f"]
    assert f["verdict"] != PLAIN, (f["verdict"], f["label"])
