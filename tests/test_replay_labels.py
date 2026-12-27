"""What random testing leaves out, made visible on a TESTED (or UNKNOWN) verdict.

Replay leaves three things uncompared, as the prover does: (a) at a call with no signature, argument
registers holding only what an earlier call left there, or an untouched entry value past the declared
parameters (replay._skip_arg, labelled "clobber" / "ret2" / "entry" on a proof); (b) a float argument the
original never set (replay.UNSET); (c) the bits of a NaN result (replay._same_float). FuzzReport records
which of these decided a completed run (the left-out values differed between the versions), and the
pipeline puts the matching label on the verdict. Nothing is added when no left-out value differed.
"""

from __future__ import annotations

import json

import pytest

from drdoom import equiv, mcp_server, pipeline, replay, verify
from drdoom.symex import Signature as S
from tests.helpers import _pair, clang_major, original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

TARGETS = ["x86_64-elf", "aarch64-elf"]
targets = pytest.mark.parametrize("target", TARGETS)

CB = ("typedef long (*cb1)(long);\ntypedef long (*cb3)(long, long, long);\n"
      "struct S { cb1 fn; cb3 fn3; };\n")
H_DEF = "__attribute__((noinline)) long h(long a) { __asm__ volatile(\"\" ::: \"memory\"); return a * 7; }\n"
H_DECL = "long h(long);\n"
AFTER_1 = "long f(struct S *s, long a) { cb1 g = s->fn; long t = h(a); return g(t) + 1; }\n"
ENTRY_1 = "long f(cb1 g) { return g(7) + 1; }\n"


def fuzz_of(target, orig_c, rec_c, sig, callees=None, floats=None, runs=60):
    orig = original(orig_c, target)
    callees = callees or {}
    p = _pair(orig, "f", rec_c, sig, {orig.symbols[n]: s for n, s in callees.items() if s is not None},
              list(callees))
    if floats is not None:
        p.floats = floats(orig)
    return p, p.fuzz(runs)


# ------------------------------------------------------------------- (a) leftover and entry registers

@targets
def test_leftover_registers_at_a_call_through_a_pointer_are_labelled(target):
    """g(t) in the original; the rewrite calls g(t, 5, 5). The second and third argument registers hold what
    h left there in the original (RSI / x2: "clobber"; RDX / x1, the second result register after h's 8-byte
    result: "ret2"), and the rewrite's 5s differ from it, so the TESTED verdict names both assumptions, in the
    prover's own words."""
    rec = AFTER_1.replace("g(t)", "((cb3)g)(t, 5, 5)")
    p, fz = fuzz_of(target, CB + H_DEF + AFTER_1, CB + H_DECL + rec, S(8, [8, 8]), {"h": S(8, [8])})
    assert fz.ok and fz.enough, fz
    assert fz.skipped == ["clobber", "ret2"], fz.skipped
    text = equiv._relaxation_labels(p.arch, p.sig)
    assert fz.assumes == [text["clobber"], text["ret2"]], fz.assumes
    assert fz.to_dict()["skipped"] == ["clobber", "ret2"] and fz.to_dict()["assumes"] == fz.assumes


@targets
def test_untouched_register_past_the_parameters_is_labelled(target):
    """f declares one parameter; at g(7) the original leaves the second and third argument registers as they
    were at entry, the rewrite passes 5 in both ("entry")."""
    rec = ENTRY_1.replace("g(7)", "((cb3)g)(7, 5, 5)")
    p, fz = fuzz_of(target, CB + ENTRY_1, CB + rec, S(8, [8]))
    assert fz.ok and fz.enough, fz
    assert fz.skipped == ["entry"], fz.skipped
    assert fz.assumes == [equiv._relaxation_labels(p.arch, p.sig)["entry"]], fz.assumes
    assert "1 declared parameter(s)" in fz.assumes[0]


# ---------------------------------------------------------------------- (b) a float argument left unset

H2_DEF = ("volatile double sink;\n__attribute__((noinline)) void h(double a, double b) { sink = a; }\n"
          "typedef void (*h1_t)(double);\n")
H2_DECL = "void h(double, double);\n"
UNSET_ORIG = H2_DEF + "int f(double x) { ((h1_t)h)(x * 2); return 3; }\n"
UNSET_REC = H2_DECL + "int f(double x) { h(x * 2, x); return 3; }\n"
UNSET_SAME = H2_DECL + "typedef void (*h1_t)(double);\nint f(double x) { ((h1_t)h)(x * 2); return 3; }\n"


def _h2_floats(orig):
    return replay.FloatLayout(args=((0, 8),), callee_args={orig.symbols["h"]: ((0, 8), (1, 8))})


@targets
def test_float_argument_the_original_leaves_unset_is_labelled(target):
    """h takes two doubles; the original passes only the first (its compiler knew h ignores the second), the
    rewrite passes x there as well. Not a difference, but the verdict says what it rests on."""
    _, fz = fuzz_of(target, UNSET_ORIG, UNSET_REC, S(4, [], has_float=True),
                    {"h": S(0, [], has_float=True)}, floats=_h2_floats)
    assert fz.ok and fz.enough, fz
    assert fz.skipped == ["unset"], fz.skipped
    assert fz.assumes == [verify.SKIP_LABELS["unset"]], fz.assumes


# ---------------------------------------------------------------------------------- (c) NaN results

NAN_ORIG = "double f(void) { return __builtin_nan(\"1\"); }\n"
NAN_REC = "double f(void) { return __builtin_nan(\"2\"); }\n"


@targets
def test_nan_results_with_different_bits_are_labelled(target):
    _, fz = fuzz_of(target, NAN_ORIG, NAN_REC, S(0, [], has_float=True),
                    floats=lambda o: replay.FloatLayout(ret=((0, 8),)))
    assert fz.ok and fz.enough, fz
    assert fz.skipped == ["nan"], fz.skipped
    assert fz.assumes == [verify.SKIP_LABELS["nan"]], fz.assumes


# ------------------------------------------------------------------------ nothing left out that differed

# clang < 20 zero-fills the missing argument when a known function is called through a cast, in UNSET_SAME but not
# in UNSET_ORIG (where h is defined in the file): the two builds then differ there and the "unset" label is right.
UNSET_CASE = (UNSET_ORIG, UNSET_SAME, S(4, [], has_float=True), {"h": S(0, [], has_float=True)}, _h2_floats)


@targets
def test_pairs_whose_left_out_values_agree_get_no_label(target):
    """The same C on both sides: every left-out register, unset float argument and NaN is the same in both
    versions, so nothing is labelled."""
    cases = [(CB + H_DEF + AFTER_1, CB + H_DECL + AFTER_1, S(8, [8, 8]), {"h": S(8, [8])}, None),
             (CB + ENTRY_1, CB + ENTRY_1, S(8, [8]), None, None),
             *([UNSET_CASE] if clang_major() >= 20 else []),
             (NAN_ORIG, NAN_ORIG, S(0, [], has_float=True), None, lambda o: replay.FloatLayout(ret=((0, 8),)))]
    for orig_c, rec_c, sig, callees, floats in cases:
        _, fz = fuzz_of(target, orig_c, rec_c, sig, callees, floats)
        assert fz.ok and fz.enough, (orig_c, fz)
        assert fz.skipped == [] and fz.assumes == [], (orig_c, fz.skipped)
        assert "skipped" not in fz.to_dict() and "assumes" not in fz.to_dict()


# ----------------------------------------------------------------------- the verdict, report.json, MCP

def test_verdict_text_names_what_testing_left_out():
    R = pipeline.FunctionReport
    fz = {"runs": 500, "conclusive": 130}
    plain = R(1, "f", verdict="TESTED", fuzz=fz)
    assert pipeline.verdict_text(plain) == "TESTED (no proof; 130/500 random runs completed and agree)"
    tested = R(1, "f", verdict="TESTED", fuzz=fz, assumes=["a", "b"])
    assert pipeline.verdict_text(tested) == ("TESTED (no proof; 130/500 random runs completed and agree; "
                                             "assumes a; b)")
    few = R(1, "f", verdict="UNKNOWN", fuzz={"runs": 60, "conclusive": 10, "min_conclusive": 50}, assumes=["a"])
    assert pipeline.verdict_text(few) == "UNKNOWN (too few test runs: 10/60 completed, 50 needed; assumes a)"


def _labelled_fuzz(monkeypatch, conclusive=60):
    monkeypatch.setattr(verify.Pair, "prove",
                        lambda self, timeout_ms=0, loop_bound=0, rlimit=0: equiv.Result(equiv.UNKNOWN, "timeout"))
    real = verify.Pair.fuzz

    def fuzz(self, runs=200, seed=None, **k):
        rep = real(self, runs, seed, **k)
        rep.conclusive = min(rep.conclusive, conclusive)
        rep.skipped, rep.assumes = ["entry"], ["callees read nothing past the parameters"]
        return rep
    monkeypatch.setattr(verify.Pair, "fuzz", fuzz)


def test_pipeline_puts_the_label_on_tested_and_in_report_json(tmp_path, monkeypatch):
    from tests.test_pipeline import good, run
    from tests.test_prover import TARGET
    _labelled_fuzz(monkeypatch)
    x86 = original(TARGET, "x86_64-elf")
    report, _, _ = run(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == "TESTED" and f.assumes == ["callees read nothing past the parameters"], f
    shown = pipeline.verdict_text(f)
    assert shown.endswith("; assumes callees read nothing past the parameters)") and f.label == shown
    assert "assumes callees read nothing past the parameters" in f.detail
    doc = json.loads((tmp_path / "out" / "report.json").read_text())
    (d,) = doc["functions"]
    assert d["label"] == shown and d["fuzz"]["skipped"] == ["entry"]
    assert (tmp_path / "out" / "rotl32.c").read_text().startswith(f"/* drdoom: {shown}")


def test_pipeline_labels_unknown_from_too_few_runs(tmp_path, monkeypatch):
    from tests.test_pipeline import good, run
    from tests.test_prover import TARGET
    _labelled_fuzz(monkeypatch, conclusive=10)
    x86 = original(TARGET, "x86_64-elf")
    report, _, _ = run(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == "UNKNOWN" and pipeline.verdict_text(f).endswith(
        "; assumes callees read nothing past the parameters)"), pipeline.verdict_text(f)


def test_mcp_result_carries_the_label(tmp_path, monkeypatch):
    from tests.test_mcp import c_of, call, prototype, store_for, text
    from tests.test_prover import TARGET
    _labelled_fuzz(monkeypatch)
    x86 = original(TARGET, "x86_64-elf")
    binary = str(x86.path)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": binary, "out_dir": "out"})
        return await c.call_tool("drdoom_prove", {"binary": binary, "function": "rotl32", "name": "rotl32",
                                                  "prototype": prototype("rotl32"),
                                                  "c_source": c_of("rotl32", 1)})
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    d = r.structured_content
    assert d["verdict"] == "TESTED" and d["assumes"] == ["callees read nothing past the parameters"], d
    assert d["verdict_text"].endswith("; assumes callees read nothing past the parameters)") and \
        d["label"] == d["verdict_text"]
    assert text(r).startswith(d["verdict_text"]) and f"always show it as {d['verdict_text']}" in d["next_step"]
