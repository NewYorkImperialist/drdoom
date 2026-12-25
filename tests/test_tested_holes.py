"""Random testing (the no-proof path) never gives an unlabelled TESTED to a rewrite that behaves differently.

Each pair comes from the replay review's round 6 (E1-E7): the original C, a wrong recovered C, and a correct
one, run end to end through pipeline.run with a fake Ghidra (every prototype is `undefined4 name(void)`), the
real compiler, prover and replay. The wrong one must come out as a counterexample, UNKNOWN with a reason
naming what was not compared, or TESTED with a label naming what it rests on; the correct one keeps its plain
TESTED (or PROVEN).
"""

from __future__ import annotations

import inspect

import pytest
from rich.console import Console

from drdoom import pipeline
from drdoom.persona import Output
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

TARGETS = ["x86_64-elf", "aarch64-elf"]
OPTIONS = pipeline.Options(max_repairs=0, timeout_ms=60000, fuzz_tested=200)
W = "__attribute__((noinline, weak)) "


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def check(target: str, orig_c: str, rec_c: str, callees: list[str], tmp_path,
          callers: tuple[str, ...] = ()) -> pipeline.FunctionReport:
    """f's report; callers: functions of the original that call f (seen by the return-width check)."""
    img = original(orig_c, target)
    scribe = FakeScribe({"f": [answer("f", rec_c, callees_used=callees)]})
    con = Console(record=True, width=200, color_system=None)
    calls = {"f": callees, **{c: ["f"] for c in callers}}
    rep = pipeline.run(img.path, tmp_path / "out", scribe, Output("quiet", console=con, err_console=con),
                       functions=["f"], analyze=fake_analyze(img, ["f", *callees, *callers], calls=calls, data={}),
                       options=OPTIONS)
    return next(x for x in rep.functions if x.orig_name == "f")


def plain(f: pipeline.FunctionReport) -> bool:
    """An accepted verdict with no label."""
    return f.verdict in pipeline.ACCEPTED and not f.label and not f.assumes


# -- E1: callees compared at the C's own calls too, and at full width first -----------------------------------

G_LONG = W + "long g(long a) { __asm__ volatile(\"\" ::: \"memory\"); return a; }\n"
E1_ORIG = G_LONG + "long f(double d, long x) { return g(x) + (d > 0.5); }\n"


@pytest.mark.parametrize("target", TARGETS)
def test_e1_callee_argument_ghidra_has_no_parameter_for(target, tmp_path):
    f = check(target, E1_ORIG, "long g(long);\nlong f(double d, long x) { return g(x + 1) + (d > 0.5); }\n",
              ["g"], tmp_path)
    assert f.verdict == pipeline.COUNTEREXAMPLE, (f.verdict, f.detail)
    assert "calls:" in f.detail


@pytest.mark.parametrize("target", TARGETS)
def test_e1_correct_call_stays_tested(target, tmp_path):
    f = check(target, E1_ORIG, "long g(long);\nlong f(double d, long x) { return g(x) + (d > 0.5); }\n",
              ["g"], tmp_path)
    assert f.verdict == pipeline.TESTED and plain(f), (f.verdict, f.label, f.detail)


G9 = (W + "long g(long a,long b,long c,long d,long e,long f_,long h,long i,long j) "
      "{ __asm__ volatile(\"\" ::: \"memory\"); return a+j; }\n")


@pytest.mark.parametrize("target", TARGETS)
def test_e1_stack_argument_past_ghidra_prototype(target, tmp_path):
    f = check(target, G9 + "long f(double d, long x) { return g(1,2,3,4,5,6,7,8,x) + (d > 0.5); }\n",
              "long g(long,long,long,long,long,long,long,long,long);\n"
              "long f(double d, long x) { return g(1,2,3,4,5,6,7,8,x+1) + (d > 0.5); }\n", ["g"], tmp_path)
    assert f.verdict == pipeline.COUNTEREXAMPLE, (f.verdict, f.detail)


# -- E2: the return value at full width first; the declared width only with a label --------------------------

E2_ORIG = "long f(double d, long x) { return d > 0.5 ? x * 3 : x + 1; }\n"


@pytest.mark.parametrize("target", TARGETS)
def test_e2_narrower_return_type_is_labelled(target, tmp_path):
    f = check(target, E2_ORIG, "int f(double d, long x) { return d > 0.5 ? x * 3 : x + 1; }\n", [], tmp_path)
    assert f.verdict == pipeline.TESTED, (f.verdict, f.detail)
    # "return type int" with the pipeline handing the type text over (tested-holes-pipeline.diff), else the
    # bits the declared width covers.
    assert f.assumes and f.assumes[0].startswith("return type"), (f.label, f.assumes)
    assert f.label.startswith("TESTED") and "assumes return type" in f.label, f.label
    assert f.fuzz["relaxed"] == ["ret"]


@pytest.mark.parametrize("target", TARGETS)
def test_e2_full_width_return_stays_plain_tested(target, tmp_path):
    f = check(target, E2_ORIG, E2_ORIG, [], tmp_path)
    assert f.verdict == pipeline.TESTED and plain(f), (f.verdict, f.label, f.detail)


# Needs the pipeline side (tested-holes-pipeline.diff): the declared return width a test fell back to is
# checked against the original's callers, as for a proof (pipeline._refuted_return_label).
needs_pipeline_patch = pytest.mark.skipif(
    "tested" not in inspect.signature(pipeline._refuted_return_label).parameters,
    reason="needs tested-holes-pipeline.diff (pipeline.py)")


@needs_pipeline_patch
@pytest.mark.parametrize("target", TARGETS)
def test_e2_narrower_return_type_refuted_by_a_caller(target, tmp_path):
    orig = ("__attribute__((noinline, weak)) " + E2_ORIG
            + W + "long h(double d, long x) { return f(d, x) >> 40; }\n")
    f = check(target, orig, "int f(double d, long x) { return d > 0.5 ? x * 3 : x + 1; }\n", [], tmp_path,
              callers=("h",))
    assert f.verdict not in pipeline.ACCEPTED, (f.verdict, f.detail)
    assert "the test passes only if callers use just 4 byte(s)" in f.rounds[-1].detail, f.rounds[-1].detail


@needs_pipeline_patch
@pytest.mark.parametrize("target", TARGETS)
def test_e2_label_names_the_declared_type(target, tmp_path):
    f = check(target, E2_ORIG, "int f(double d, long x) { return d > 0.5 ? x * 3 : x + 1; }\n", [], tmp_path)
    assert f.verdict == pipeline.TESTED and f.assumes == ["return type int"], (f.verdict, f.assumes)


GR = W + "long g(void) { __asm__ volatile(\"\" ::: \"memory\"); return 0x100000001; }\n"


@pytest.mark.parametrize("target", TARGETS)
def test_e2_narrower_callee_result_is_labelled(target, tmp_path):
    # The recovered C zero-extends a result the original uses whole: equal only if g's result type is right.
    f = check(target, GR + "long f(double d) { return g() + (d > 0.5); }\n",
              "unsigned g(void);\nlong f(double d) { return (long)g() + (d > 0.5); }\n", ["g"], tmp_path)
    assert f.verdict == pipeline.TESTED, (f.verdict, f.detail)
    assert f.assumes == ["result types of g"], f.assumes


@pytest.mark.parametrize("target", TARGETS)
def test_e2_callee_result_used_whole_stays_plain_tested(target, tmp_path):
    f = check(target, GR + "long f(double d) { return g() + (d > 0.5); }\n",
              "long g(void);\nlong f(double d) { return g() + (d > 0.5); }\n", ["g"], tmp_path)
    assert f.verdict == pipeline.TESTED and plain(f), (f.verdict, f.label, f.detail)


# -- E3: a float argument of a callee the C drops --------------------------------------------------------------

GF = W + "long g(long a, double d) { __asm__ volatile(\"\" ::: \"memory\"); return a + (long)d; }\n"
E3_ORIG = GF + "long f(double d, long x) { return g(x, d * 2); }\n"


@pytest.mark.parametrize("target", TARGETS)
def test_e3_dropped_float_argument_is_not_tested(target, tmp_path):
    f = check(target, E3_ORIG, "long g(long);\nlong f(double d, long x) { return g(x); }\n", ["g"], tmp_path)
    assert f.verdict == pipeline.UNKNOWN, (f.verdict, f.detail)
    assert "passes no floating-point argument" in f.detail, f.detail


@pytest.mark.parametrize("target", TARGETS)
def test_e3_float_argument_passed_stays_tested(target, tmp_path):
    f = check(target, E3_ORIG, "long g(long, double);\nlong f(double d, long x) { return g(x, d * 2); }\n",
              ["g"], tmp_path)
    # The original's call to g is a tail jump: since red team cert-3 T1 random testing labels a verdict that rests
    # on A17 for its target, as the prover does. That label is the only one: the float argument costs nothing.
    assert f.verdict == pipeline.TESTED, (f.verdict, f.label, f.detail)
    assert f.assumes and all("A17" in a for a in f.assumes), (f.label, f.assumes)


def test_e3_known_float_prototype_the_c_drops_is_blind():
    from drdoom import verify
    from drdoom.replay import FloatLayout
    from drdoom.symex import Signature

    class P(verify.Pair):
        def __init__(self, floats, known):
            self.floats, self.callee_sigs, self.sig = floats, known, Signature(8, [8])
    sites = {0x1000: (Signature(8, [8]),)}
    p = P(FloatLayout(call_sites=sites, call_names={0x1000: "h"}), {0x1000: Signature(8, [8], has_float=True)})
    assert p.float_blind == ("the known prototype of h has floating-point values that the C's calls to it "
                             "don't, which are not compared")
    p = P(FloatLayout(call_sites={0x1000: (Signature(8, [8], has_float=True),)}),
          {0x1000: Signature(8, [8], has_float=True)})
    assert p.float_blind == ""


# -- E4: stack arguments of a call through a function pointer --------------------------------------------------

FP9 = "typedef long (*fp9)(long,long,long,long,long,long,long,long,long);\n"


@pytest.mark.parametrize("target", TARGETS)
def test_e4_stack_argument_through_a_function_pointer_is_not_tested(target, tmp_path):
    f = check(target, FP9 + "long f(fp9 g, long x) { return g(1,2,3,4,5,6,7,8,x); }\n",
              FP9 + "long f(fp9 g, long x) { return g(1,2,3,4,5,6,7,8,x + 1); }\n", [], tmp_path)
    # Random testing now compares the slots the original stored above the stack pointer (replay StackArgs, red
    # team T4), and finds the difference; where it could not, the layout makes the verdict UNKNOWN.
    if f.verdict == pipeline.COUNTEREXAMPLE:
        assert "call 0 stack argument " in f.detail and "(undeclared)" in f.detail, f.detail
    else:
        assert f.verdict == pipeline.UNKNOWN, (f.verdict, f.detail)
        assert "a call through a function pointer passes arguments on the stack, which are not compared" in f.detail


def test_e4_float_layout_names_stack_arguments_it_cannot_read():
    from drdoom import abi_facts, verify
    from drdoom.arch import X86_64
    calls = FP9 + "long f(fp9 g, long x) { return g(1,2,3,4,5,6,7,8,x); }\n"
    regs = "typedef long (*fp2)(long,long);\nlong f(fp2 g, long x) { return g(1, x); }\n"
    for src, blind in ((calls, True), (regs, False)):
        ff = abi_facts.facts_of(src, "f", X86_64, "sysv")
        assert bool(verify.float_layout(ff, X86_64, {}).blind) == blind, src


# -- E5: a struct passed by value on the stack -----------------------------------------------------------------

S3 = "struct S { long a, b, c; };\n"
E5_ORIG = (S3 + W + "long g(struct S s) { __asm__ volatile(\"\" ::: \"memory\"); return s.c; }\n"
           "long f(long x) { struct S s = { x, 2, 3 }; return g(s); }\n")


@pytest.mark.parametrize("target", TARGETS)
def test_e5_wrong_field_of_a_struct_passed_by_value(target, tmp_path):
    f = check(target, E5_ORIG, S3 + "long g(struct S s);\nlong f(long x) { struct S s = { x, 2, 4 }; return g(s); }\n",
              ["g"], tmp_path)
    # x86-64 copies it onto the stack (not compared: UNKNOWN); arm64 passes a pointer to a copy in the frame,
    # which the callee's view of the frame compares.
    assert not plain(f), (f.verdict, f.detail)
    if target == "x86_64-elf":
        assert f.verdict == pipeline.UNKNOWN, (f.verdict, f.detail)
        assert "the call to g passes a 24-byte struct by value on the stack, which is not compared" in f.detail


# -- E6: a frame object laid out differently, with a field the rewrite never sets ------------------------------

S2 = "struct S { long a, b; };\n"
E6_ORIG = (S2 + W + "long g(struct S *p) { __asm__ volatile(\"\" ::: \"memory\"); return p->b; }\n"
           "long f(long x) { struct S s; s.a = x; s.b = 7; return g(&s); }\n")
E6_DECL = ("#include <stddef.h>\n" + S2 + "_Static_assert(offsetof(struct S, a) == 0, \"a\");\n"
           "_Static_assert(offsetof(struct S, b) == 8, \"b\");\nlong g(struct S *p);\n")


@pytest.mark.parametrize("target", TARGETS)
def test_e6_field_never_set_in_another_layout(target, tmp_path):
    f = check(target, E6_ORIG, E6_DECL + "long f(long x) { struct S s[2]; s[1].a = x; return g(&s[1]); }\n",
              ["g"], tmp_path)
    assert f.verdict == pipeline.COUNTEREXAMPLE, (f.verdict, f.detail)
    assert "stack object reached through argument 0, byte 8" in f.detail, f.detail


@pytest.mark.parametrize("target", TARGETS)
def test_e6_every_field_set_in_another_layout_stays_tested(target, tmp_path):
    f = check(target, E6_ORIG,
              E6_DECL + "long f(long x) { struct S s[2]; s[1].a = x; s[1].b = 7; return g(&s[1]); }\n",
              ["g"], tmp_path)
    assert f.verdict == pipeline.TESTED and plain(f), (f.verdict, f.label, f.detail)


# -- E7: a float result the C's return type doesn't cover ------------------------------------------------------

@pytest.mark.parametrize("target", TARGETS)
def test_e7_void_for_a_double_result_is_not_tested(target, tmp_path):
    f = check(target, "double f(double x) { return x * 2; }\n", "void f(double x) { }\n", [], tmp_path)
    assert f.verdict == pipeline.UNKNOWN, (f.verdict, f.detail)
    assert "that the C's return type doesn't cover" in f.detail, f.detail


@pytest.mark.parametrize("target", TARGETS)
def test_e7_second_half_of_a_float_struct_result_is_not_tested(target, tmp_path):
    f = check(target, "struct P { double x, y; };\nstruct P f(double a) { struct P r = { a, a * 2 }; return r; }\n",
              "double f(double a) { return a; }\n", [], tmp_path)
    assert f.verdict == pipeline.UNKNOWN, (f.verdict, f.detail)
    assert "that the C's return type doesn't cover" in f.detail, f.detail


@pytest.mark.parametrize("target", TARGETS)
def test_e7_double_result_stays_tested(target, tmp_path):
    f = check(target, "double f(double x) { return x * 2; }\n", "double f(double x) { return x + x; }\n", [],
              tmp_path)
    assert f.verdict == pipeline.TESTED and plain(f), (f.verdict, f.label, f.detail)


@pytest.mark.parametrize("target", TARGETS)
def test_e7_float_struct_result_stays_tested(target, tmp_path):
    src = "struct P { double x, y; };\nstruct P f(double a) { struct P r = { a, a * 2 }; return r; }\n"
    f = check(target, src, src, [], tmp_path)
    assert f.verdict == pipeline.TESTED and plain(f), (f.verdict, f.label, f.detail)


# -- M1: a saved register whose value has bit 63 set is still a saved-register slot ---------------------------

@pytest.mark.parametrize("target", TARGETS)
def test_m1_saved_slot_found_for_a_negative_value(target):
    from drdoom import build, contract, replay, verify
    from drdoom.symex import Signature
    import random
    src = "long g(long *);\nlong f(long x) { long s = x; long r = g(&s); return r + x; }\n"
    orig = original(src.replace("long g(long *);", W + "long g(long *p) { return *p; }"), target)
    rec = build.recompile(src, "f", orig.arch, {"g": orig.symbols["g"]}, base=build.recompile_base(orig),
                          abi=contract.abi_of(orig))
    a, code = orig.function_bytes("f")
    p = verify.Pair(orig, a, code, rec, Signature(8, [8]), {orig.symbols["g"]: Signature(8, [8])}, "f")
    regs = ("RBX", "RBP") if target.startswith("x86") else ("x19", "x29")

    def saved(value: int) -> frozenset[int]:
        sc = replay.random_scenario(orig.arch, random.Random(1))
        for r in regs:
            sc.regs[r] = value
        _, ra, _ = p._run(sc)
        assert ra.frames, ra
        return ra.frames[0].saved
    # The slots holding the saved registers (the callee sees the frame through &s) don't depend on their values.
    assert saved(0x8000_0000_0000_0001) == saved(0x1234) != frozenset()


# -- M2: arm64 x8 (the struct-return pointer) reaches the frame -----------------------------------------------

B3 = "struct B { long a, b, c; };\n"
B3_DECL = ("#include <stddef.h>\n" + B3 + "".join(f"_Static_assert(offsetof(struct B, {n}) == {o}, \"{n}\");\n"
                                                for n, o in (("a", 0), ("b", 8), ("c", 16))))
M2_ORIG = (B3 + W + "struct B g(long x) { __asm__ volatile(\"\" ::: \"memory\"); struct B r = { x, x + 1, x + 2 }; "
           "return r; }\nlong f(long x) { struct B b = g(x); return b.a + b.c; }\n")


@pytest.mark.parametrize("target", TARGETS)
def test_m2_struct_result_in_another_frame_layout_stays_tested(target, tmp_path):
    # The callee writes its result through x8 (arm64) or RDI (x86-64) into objects at different places in the
    # two frames: the same bytes in both, so a correct rewrite agrees.
    f = check(target, M2_ORIG, B3_DECL + "struct B g(long);\n"
              "long f(long x) { struct B r[2]; r[1] = g(x); return r[1].a + r[1].c; }\n", ["g"], tmp_path)
    assert f.verdict == pipeline.TESTED and plain(f), (f.verdict, f.label, f.detail)


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("via", ["x8", "chain"])
def test_m2_callee_reaches_the_frame_through_x8_or_the_static_chain(target, via):
    import random
    from drdoom import build, replay, verify
    from drdoom.symex import Signature
    x86 = target.startswith("x86")
    if via == "x8":
        # arm64 passes the struct-return pointer in x8 (x86-64: in RDI, an argument already).
        src, sig = M2_ORIG, Signature(8, [8, 8] if x86 else [8], sret=True)
    else:
        # A frame address left in the static-chain register (R10 / x18) at a call.
        move = "mov %0, %%r10" if x86 else "mov x18, %0"
        src = (W + "long g(void) { __asm__ volatile(\"\" ::: \"memory\"); return 0; }\n"
               "long f(long x) { long s = x; __asm__ volatile(\"" + move + "\" :: \"r\"(&s) : \""
               + ("r10" if x86 else "x18") + "\", \"memory\"); return g() + s; }\n")
        sig = Signature(8, [])
    orig = original(src, target)
    a, code = orig.function_bytes("f")
    rec = build.Recompiled(orig, code, a, orig.path)            # the original against itself
    p = verify.Pair(orig, a, code, rec, Signature(8, [8]), {orig.symbols["g"]: sig}, "f")
    _, ra, _ = p._run(replay.random_scenario(orig.arch, random.Random(5)))
    assert 0 in ra.frames, "the callee should see the frame"
    if not (via == "x8" and x86):
        key = replay.SRET_KEY if via == "x8" else replay.CHAIN_KEY
        assert key in ra.frames[0].ptrs, ra.frames[0].ptrs


@pytest.mark.parametrize("target", TARGETS)
def test_m2_wrong_field_of_a_struct_result(target, tmp_path):
    f = check(target, M2_ORIG, B3_DECL + "struct B g(long);\n"
              "long f(long x) { struct B r[2]; r[1] = g(x); return r[1].a + r[1].b; }\n", ["g"], tmp_path)
    assert f.verdict == pipeline.COUNTEREXAMPLE, (f.verdict, f.detail)


# -- L1: writes are keyed by the full address, not the emulator's 52-bit cut ----------------------------------

@pytest.mark.parametrize("target", TARGETS)
def test_l1_stores_differing_above_bit_52_differ(target):
    from drdoom import build, contract, verify
    from drdoom.symex import Signature
    orig = original("long f(long *p) { *p = 1; return 0; }\n", target)
    rec_c = "long f(long *p) { *(long *)((unsigned long)p ^ (1UL << 53)) = 1; return 0; }\n"
    rec = build.recompile(rec_c, "f", orig.arch, {}, base=build.recompile_base(orig), abi=contract.abi_of(orig))
    a, code = orig.function_bytes("f")
    fz = verify.Pair(orig, a, code, rec, Signature(8, [8]), {}, "f").fuzz(100)
    assert not fz.ok, fz
    assert fz.failure[0].startswith("memory at"), fz.failure
