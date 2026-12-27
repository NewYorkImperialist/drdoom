"""Pipeline regressions from the review of the prover-holes fix: which callee signatures a caller is compared at.

H1: a callee's proof made its signature `trusted` (callers then compare only its declared argument registers),
    but a recovered callee that leaves a register untouched passes it on to its own callees exactly as the
    original does, so its proof doesn't bound what the original reads. Trusted now only when the callee's C
    makes no call (so the proof shows the original's behaviour depends on the declared arguments alone), and
    never for BOUNDED (past the loop bound the proof says nothing).
H5: a callee whose recovered C was not proven had its unproven prototype used for comparison instead of
    Ghidra's (losing Ghidra's floating-point parameter).
"""

from __future__ import annotations

import dataclasses
import json
import tempfile
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import pipeline
from drdoom.persona import Output
from drdoom.symex import Signature
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original
from tests.test_types_from_ir import FAST, check

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

BOTH = ["x86_64-elf", "aarch64-elf"]
both = pytest.mark.parametrize("target", BOTH)


def run_pipeline(img, answers, names, calls, analyze=None):
    out_dir = Path(tempfile.mkdtemp(prefix="drdoom-hfp-")) / "out"
    console = Console(record=True, width=200, color_system=None)
    pipeline.run(img.path, out_dir, FakeScribe(answers), Output("quiet", console=console, err_console=console),
                 analyze=analyze or fake_analyze(img, names, calls=calls, data={}), options=FAST)
    doc = json.loads((out_dir / "report.json").read_text())
    return {fn["orig_name"]: fn for fn in doc["functions"]}


# ------------------------------------------------------------------ H1
H1_ORIG = ("__attribute__((noinline)) long h(long a, long b) { return a * 3 + b; }\n"
           "__attribute__((noinline)) long g(long a, long b) { return h(a, b) + 1; }\n"
           "long f(long x, long y) { return g(x, y * 5) + 1; }\n")
H1_REC_G = "long h(long a);\nlong g(long a) { return h(a) + 1; }\n"
H1_REC_F = "long g(long a);\nlong f(long x, long y) { return g(x) + 1; }\n"


@both
def test_h1_proven_callee_that_passes_a_register_on_is_not_trusted(target):
    rep, _ = check(target, H1_ORIG, H1_REC_G, "long g(long a)", {"h": "long h(long a)"}, func="g")
    assert rep.verdict in pipeline.CERTIFIED, (rep.verdict, rep.detail)
    sig = pipeline.caller_signature(rep)
    assert sig is None or not sig.trusted, sig


@both
def test_h1_whole_pipeline_caller_is_not_plain_proven(target):
    img = original(H1_ORIG, target)
    answers = {"h": [answer("h", "long h(long a, long b) { return a * 3 + b; }\n")],
               "g": [answer("g", H1_REC_G, callees_used=["h"])],
               "f": [answer("f", H1_REC_F, callees_used=["g"])]}
    fns = run_pipeline(img, answers, ["h", "g", "f"], {"g": ["h"], "f": ["g"]})
    assert fns["f"]["verdict"] != pipeline.PROVEN, fns["f"]


@both
def test_h1_proven_leaf_callee_is_trusted(target):
    """A callee whose C calls nothing: its proof shows the original reads only what it declares."""
    rep, _ = check(target, H1_ORIG, "long h(long a, long b) { return a * 3 + b; }\n", "long h(long a, long b)",
                   func="h")
    assert rep.verdict == pipeline.PROVEN, (rep.verdict, rep.detail)
    sig = pipeline.caller_signature(rep)
    assert sig is not None and sig.trusted, sig


def test_h1_bounded_callee_is_not_trusted():
    rep = pipeline.FunctionReport(0x1000, "g", name="g", prototype="long g(long a)")
    rep.verdict = pipeline.BOUNDED
    rep.signature = None
    sig = pipeline.caller_signature(rep)
    assert sig is None or not sig.trusted, sig


# ------------------------------------------------------------------ H5
U = "union U { long l; double d; };\n"
H5_ORIG = (U + "__attribute__((noinline)) long g(double d) { union U u; u.d = d; return u.l * 3; }\n"
           "long f(long a) { union U u; u.l = a + 5; return g(u.d) + 1; }\n")
H5_REC_G = "long g(long a) { return a * 3; }\n"
H5_REC_F = {"x86_64-elf": "long g(long a);\nlong f(long a) { return g(a + 5) + 1; }\n",
            "aarch64-elf": "long g(long a);\nlong f(long a) { return g(a) + 1; }\n"}


def h5_analyze(img):
    base = fake_analyze(img, ["g", "f"], calls={"f": ["g"]}, data={})

    def analyze(binary):
        out = base(binary)
        for e, fn in out.items():               # Ghidra sees g's double parameter
            if fn.name == "g":
                out[e] = dataclasses.replace(fn, signature="long g(double d)")
            if fn.name == "f":
                out[e] = dataclasses.replace(fn, signature="long f(long a)")
        return out
    return analyze


@both
def test_h5_unproven_callee_prototype_is_not_used(target):
    img = original(H5_ORIG, target)
    answers = {"g": [answer("g", H5_REC_G)], "f": [answer("f", H5_REC_F[target], callees_used=["g"])]}
    fns = run_pipeline(img, answers, ["g", "f"], {"f": ["g"]}, analyze=h5_analyze(img))
    assert fns["g"]["verdict"] not in pipeline.CERTIFIED, fns["g"]
    assert fns["f"]["verdict"] not in pipeline.CERTIFIED, fns["f"]


def test_h5_callee_sig_takes_ghidras_float():
    """Pipeline._callee_sig for a recovered but unproven callee: Ghidra's prototype (its double)."""
    img = original(H5_ORIG, "x86_64-elf")
    p = pipeline.Pipeline(img.path, Path(tempfile.mkdtemp(prefix="drdoom-hfp-")) / "out", FakeScribe({}),
                          Output("quiet"), analyze=h5_analyze(img), options=FAST)
    p.image, p.funcs = img, h5_analyze(img)(img.path)
    g = img.symbols["g"]
    p.recovered[g] = ("g", "long g(long a)")
    c = pipeline.callee_info(g, p.funcs, p.recovered, "g")
    assert c.prototype == "long g(long a)"          # the scribe still sees the recovered name and prototype
    assert p._callee_sig(c).has_float
    p.sigs[g] = Signature(8, [8], trusted=True)     # proven: its own signature
    assert not p._callee_sig(c).has_float
