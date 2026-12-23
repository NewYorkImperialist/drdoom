"""Random testing (the no-proof path) never gives an unlabelled TESTED to a rewrite that behaves differently.

Each pair comes from the replay review's round 6 (E1-E7): the original C, a wrong recovered C, and a correct
one, run end to end through pipeline.run with a fake Ghidra (every prototype is `undefined4 name(void)`), the
real compiler, prover and replay. The wrong one must come out as a counterexample, UNKNOWN with a reason
naming what was not compared, or TESTED with a label naming what it rests on; the correct one keeps its plain
TESTED (or PROVEN).
"""

from __future__ import annotations

import pytest
from rich.console import Console

from drdoom import pipeline
from drdoom.persona import Output
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original

TARGETS = ["x86_64-elf", "aarch64-elf"]
OPTIONS = pipeline.Options(max_repairs=0, timeout_ms=60000, fuzz_tested=200)
W = "__attribute__((noinline, weak)) "


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def check(target: str, orig_c: str, rec_c: str, callees: list[str], tmp_path) -> pipeline.FunctionReport:
    img = original(orig_c, target)
    scribe = FakeScribe({"f": [answer("f", rec_c, callees_used=callees)]})
    con = Console(record=True, width=200, color_system=None)
    rep = pipeline.run(img.path, tmp_path / "out", scribe, Output("quiet", console=con, err_console=con),
                       functions=["f"], analyze=fake_analyze(img, ["f"] + callees, calls={"f": callees}, data={}),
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

