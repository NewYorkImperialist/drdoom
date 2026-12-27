"""The prove pipeline end to end, offline: a fake scribe with canned C, real compiler, prover and replay.

Ghidra is faked from the unstripped binary's symbols (one optional test uses the real thing).
"""

from __future__ import annotations

import json
import os
import re
from pathlib import Path

import pytest
from click.testing import CliRunner
from rich.console import Console

from drdoom import cli, equiv, pipeline, verify
from drdoom import setup as dsetup
from drdoom.cproto import ghidra_to_c, parse_prototype, rename, split_prototype
from drdoom.persona import Output
from drdoom.scribe import ScribeRefusal
from drdoom.symex import Signature
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original
from tests.test_prover import CASES, TARGET

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

FAST = pipeline.Options(timeout_ms=30000, fuzz_proven=20, fuzz_tested=60)   # TESTED needs verify.MIN_CONCLUSIVE
ALL = ["clamp", "abs_diff", "rotl32", "scaled_clamp", "bump"]


def good(name: str, **kw):
    return answer(name, "#include <stdint.h>\n" + CASES[name][1], **kw)


def bad(name: str, **kw):
    return answer(name, "#include <stdint.h>\n" + CASES[name][2], **kw)


@pytest.fixture(scope="module")
def x86():
    return original(TARGET, "x86_64-elf")


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def run(image, names, answers, tmp_path, options=FAST, mode="quiet", calls=None):
    scribe = FakeScribe(answers)
    console = Console(record=True, width=160, color_system=None)
    out = Output(mode, console=console, err_console=console)
    report = pipeline.run(image.path, tmp_path / "out", scribe, out, functions=names,
                          analyze=fake_analyze(image, ALL, calls=calls), options=options)
    return report, scribe, console.export_text()


def by_name(report):
    return {f.orig_name: f for f in report.functions}


# -- prototype parser ----------------------------------------------------------------------


@pytest.mark.parametrize("proto, sig", [
    ("int clamp(int v, int lo, int hi)", Signature(4, [4, 4, 4])),
    ("void move_point(struct point *p, int dx, int dy);", Signature(0, [8, 4, 4])),
    ("uint32_t rotl32(uint32_t x, unsigned n)", Signature(4, [4, 4])),
    ("int16_t sat16(int v)", Signature(2, [4])),
    ("int is_pow2(uint64_t x)", Signature(4, [8])),
    ("unsigned long long f(short s, bool b, unsigned char c, long x, signed y, char z)",
     Signature(8, [2, 1, 1, 8, 4, 1])),
    ("size_t g(const char *s, size_t n, int (*cb)(int, long), ...)", Signature(8, [8, 8, 8], variadic=True)),
    ("void h(void)", Signature(0, [])),
    ("_Bool k(uint8_t a, int8_t b, uint16_t c, long long d, enum mode m)", Signature(1, [1, 1, 2, 8, 4])),
    ("struct pair make(struct pair p, my_handle_t h, int a[4])", Signature(16, [8, 8, 8])),
    # Floats sit in the vector registers (in order: a in XMM0 / v0, c in XMM1 / v1), the result too.
    ("double mix(double a, int b, float c, int d)", Signature(0, [4, 4], has_float=True, float_args=((0, 8), (1, 4)),
                                                              float_ret=((0, 8),), float_exact=True)),
    ("static inline const unsigned int *__attribute__((noinline)) p(void)", Signature(8, [])),
    ("undefined4 FUN_00401000(undefined8 param_1, uint param_2, byte param_3)", Signature(4, [8, 4, 1])),
])
def test_parse_prototype(proto, sig):
    assert parse_prototype(proto) == sig


def test_prototype_helpers():
    assert split_prototype("int f(int (*cb)(int), char *s)")[1:] == ("f", ["int (*cb)(int)", "char *s"])
    assert rename("int clamp(int v, int (*g)(int))", "clamp_range") == "int clamp_range(int v, int (*g)(int))"
    assert ghidra_to_c("undefined4 FUN_1(undefined8 p, uint q)") == "uint32_t FUN_1(uint64_t p, uint32_t q)"
    with pytest.raises(ValueError):
        parse_prototype("not a prototype")


# -- the pipeline ----------------------------------------------------------------------------


def test_proven_path_writes_c_certificate_and_report(x86, tmp_path):
    report, scribe, text = run(x86, ["clamp"], {"clamp": [good("clamp")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.attempts, f.repairs) == ("PROVEN", 1, 0)
    assert f.signature == {"ret_bytes": 4, "arg_bytes": [4, 4, 4]}
    assert f.fuzz["runs"] == 20 and f.fuzz["failure"] is None
    out = tmp_path / "out"
    assert "int clamp(int v, int a, int b)" in (out / "clamp.c").read_text()
    assert (out / "clamp.smt2").read_text().startswith("; drdoom equivalence certificate")
    assert (out / "clamp.lemmas.smt2").read_text().startswith("; drdoom normalisation lemmas")
    assert (out / "clamp.original.smt2").exists()
    doc = json.loads((out / "report.json").read_text())
    assert doc["counts"] == {"PROVEN": 1}
    rf = doc["functions"][0]
    assert rf["verdict"] == "PROVEN" and rf["model"] == "claude-fable-5-2"
    assert rf["cost_usd"] == pytest.approx(0.01) and rf["tokens"]["input"] == 1000
    assert "PROVEN" in text and "$0.0100 so far" in text


def test_repair_after_counterexample(x86, tmp_path):
    report, scribe, _ = run(x86, ["clamp"], {"clamp": [bad("clamp"), good("clamp")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.attempts, f.repairs) == ("PROVEN", 2, 1)
    assert [r.outcome for r in f.rounds] == ["COUNTEREXAMPLE", "PROVEN"]
    (key, feedback), = scribe.feedback
    assert key == "clamp"
    assert "COUNTEREXAMPLE" in feedback and "differs in: return value" in feedback
    assert "arg 0 (RDI, 4 bytes)" in feedback
    # The replayed concrete difference goes back to the scribe.
    assert "concrete replay" in feedback and "return value: original" in feedback
    assert f.cost_usd == pytest.approx(0.02)


def test_repair_after_build_error(x86, tmp_path):
    broken = answer("clamp", "int clamp(int v, int a, int b) { return v + ; }")
    report, scribe, _ = run(x86, ["clamp"], {"clamp": [broken, good("clamp")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.repairs) == ("PROVEN", 1)
    assert f.rounds[0].stage == "build"
    (_, feedback), = scribe.feedback
    assert feedback.startswith("BUILD ERROR: compile recovered C failed")
    assert "error:" in feedback


def test_report_json_keeps_a_short_build_summary_not_the_log(x86, tmp_path):
    broken = answer("clamp", "int clamp(int v, int a, int b) { return v + ; }")
    report, scribe, _ = run(x86, ["clamp"], {"clamp": [broken, good("clamp")]}, tmp_path)
    (_, feedback), = scribe.feedback
    assert "return v + ;" in feedback                          # the repair text has the quoted line
    rnd = json.loads((tmp_path / "out" / "report.json").read_text())["functions"][0]["rounds"][0]
    assert rnd["stage"] == "build" and "error: expected expression" in rnd["detail"]
    assert "return v + ;" not in rnd["detail"] and "/" not in rnd["detail"]


def test_repair_after_lint_problem(x86, tmp_path):
    noisy = answer("clamp", "#include <string.h>\n" + CASES["clamp"][1])
    report, scribe, _ = run(x86, ["clamp"], {"clamp": [noisy, good("clamp")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.repairs) == ("PROVEN", 1)
    assert f.rounds[0].stage == "lint"
    assert "string.h" in scribe.feedback[0][1]


def test_void_prototype_rejected_when_callers_read_the_return_value(x86, tmp_path):
    # scaled_clamp uses clamp's result, so a void clamp must go back for repair, not be "proven".
    void = answer("clamp", "void clamp(int v, int a, int b) { (void)v; (void)a; (void)b; }")
    report, scribe, _ = run(x86, ["clamp"], {"clamp": [void, good("clamp")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.repairs) == ("PROVEN", 1)
    assert f.rounds[0].stage == "lint" and "returns void" in scribe.feedback[0][1]
    assert "4 byte(s)" in scribe.feedback[0][1]


def test_gives_up_after_three_repairs(x86, tmp_path):
    report, scribe, _ = run(x86, ["clamp"], {"clamp": [bad("clamp")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.attempts, f.repairs) == ("COUNTEREXAMPLE", 4, 3)
    assert len(scribe.feedback) == 3
    assert f.counterexample["replayed"] and f.counterexample["differs"] == "return value"
    assert "gave up after 3 repairs" in f.detail
    assert f.certificate is None and not (tmp_path / "out" / "clamp.smt2").exists()
    # Only accepted results are written as <name>.c; this attempt is kept under attempts/.
    assert not (tmp_path / "out" / "clamp.c").exists()
    assert "COUNTEREXAMPLE" in (tmp_path / "out" / "attempts" / "clamp.c").read_text().splitlines()[0]


def test_build_that_never_works_is_failed(x86, tmp_path):
    broken = answer("clamp", "int clamp(int v, int a, int b) { return v + ; }")
    report, _, _ = run(x86, ["clamp"], {"clamp": [broken]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == "BUILD_ERROR" and "build error after 3 repairs" in f.detail


def test_refusal_is_reported_and_the_run_continues(x86, tmp_path):
    answers = {"clamp": [ScribeRefusal("cyber", "declined", None)], "abs_diff": [good("abs_diff")]}
    report, _, _ = run(x86, ["clamp", "abs_diff"], answers, tmp_path)
    v = by_name(report)
    assert v["clamp"].verdict == "REFUSED" and "cyber" in v["clamp"].detail
    assert v["clamp"].cost_usd == pytest.approx(0.01)       # the refused call is still billed
    assert v["abs_diff"].verdict == "PROVEN"


def test_callee_gets_recovered_name_and_is_pinned(x86, tmp_path):
    clamp_c = "int clamp_range(int v, int lo, int hi) { if (v < lo) return lo; if (v > hi) return hi; return v; }"
    caller_c = ("extern int clamp_range(int v, int lo, int hi);\n"
                "int scale_and_clamp(int x) { return clamp_range(x * 3, -100, 100) + 1; }")
    answers = {"clamp": [answer("clamp_range", clamp_c)],
               "scaled_clamp": [answer("scale_and_clamp", caller_c, callees_used=["clamp_range"])]}
    # Listed caller first: call-graph order must still recover the callee first.
    report, scribe, _ = run(x86, ["scaled_clamp", "clamp"], answers, tmp_path)
    assert [f.orig_name for f in report.functions] == ["clamp", "scaled_clamp"]
    assert all(f.verdict == "PROVEN" for f in report.functions), [(f.verdict, f.detail) for f in report.functions]
    req = next(r for r in scribe.requests if r.original_name == "scaled_clamp")
    (callee,) = req.callees
    assert (callee.address, callee.name, callee.prototype) == (
        x86.functions["clamp"].addr, "clamp_range", "int clamp_range(int v, int lo, int hi)")


def test_global_is_pinned(x86, tmp_path):
    report, _, _ = run(x86, ["bump"], {"bump": [good("bump", globals={"g_counter": x86.symbols["g_counter"]})]},
                       tmp_path)
    assert report.functions[0].verdict == "PROVEN"


def test_proven_but_fuzz_disagrees_is_a_prover_bug(x86, tmp_path, monkeypatch):
    monkeypatch.setattr(verify.Pair, "prove",
                        lambda self, timeout_ms=0, loop_bound=0: equiv.Result(equiv.PROVEN, smt2="(fake)"))
    report, _, text = run(x86, ["rotl32"], {"rotl32": [bad("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == "PROVER_BUG" and f.verdict != "PROVEN"
    assert "random testing found a difference" in f.detail
    assert "PROVER BUG in rotl32" in text
    assert not (tmp_path / "out" / "rotl32.smt2").exists()


def test_unknown_falls_back_to_differential_testing(x86, tmp_path, monkeypatch):
    monkeypatch.setattr(verify.Pair, "prove",
                        lambda self, timeout_ms=0, loop_bound=0: equiv.Result(equiv.UNKNOWN, "timeout"))
    # Wrong first (fuzzing catches it and it goes back as a counterexample), right second: TESTED.
    report, scribe, _ = run(x86, ["rotl32"], {"rotl32": [bad("rotl32"), good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.repairs) == ("TESTED", 1)
    assert "prover UNKNOWN (timeout)" in f.detail and "60 of 60 random runs ran to completion and agree" in f.detail
    assert "COUNTEREXAMPLE from random testing" in scribe.feedback[0][1]


def test_bounded_fuzz_difference_goes_back_for_repair(x86, tmp_path, monkeypatch):
    """A BOUNDED proof says nothing past the bound, so a fuzz difference past it is a counterexample, not a
    prover bug; the repaired version ends BOUNDED with its certificate. (rotl32 has no loop, so the failing
    run is made to count as past the bound; tests/test_replay_verdicts.py covers one inside it.)"""
    monkeypatch.setattr(verify.Pair, "prove", lambda self, timeout_ms=0, loop_bound=0: equiv.Result(
        equiv.BOUNDED, equiv.bound_text(8), smt2="(fake)", bound=8))
    monkeypatch.setattr(verify.FuzzReport, "within_bound", lambda self, bound: False)
    report, scribe, _ = run(x86, ["rotl32"], {"rotl32": [bad("rotl32"), good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert (f.verdict, f.repairs) == ("BOUNDED", 1)
    assert "no instruction of the original runs more than 9 times" in f.detail
    assert "covers only inputs on which no instruction of the original runs more than 9 times" in scribe.feedback[0][1]
    cert = (tmp_path / "out" / "rotl32.smt2").read_text().splitlines()
    assert cert[-1] == "(fake)" and any(l.startswith("; recompiled with: ") for l in cert[:12])  # the build is recorded
    doc = json.loads((tmp_path / "out" / "report.json").read_text())
    assert doc["cflags"] and doc["clang"] and doc["loop_bound"] == FAST.loop_bound


def test_too_many_functions_stops_before_any_api_call(x86, tmp_path):
    import dataclasses
    opts = dataclasses.replace(FAST, max_functions=2)
    with pytest.raises(pipeline.PipelineError, match="--max-functions") as ei:
        run(x86, [], {}, tmp_path, options=opts)
    assert "--function" in str(ei.value) and "5 functions" in str(ei.value)
    report, scribe, _ = run(x86, ["clamp", "abs_diff"], {"clamp": [good("clamp")], "abs_diff": [good("abs_diff")]},
                            tmp_path, options=opts)
    assert len(report.functions) == 2


def test_cli_max_functions_flag(x86, tmp_path, monkeypatch):
    _patch_cli(monkeypatch, x86, {})
    import dataclasses
    monkeypatch.setattr(pipeline, "Options", lambda: dataclasses.replace(FAST))   # the flag must not change FAST
    r = CliRunner().invoke(cli.main, ["prove", str(x86.path), "--out", str(tmp_path / "o"), "--max-functions", "3"])
    assert r.exit_code == 1 and "--max-functions 5" in r.output


def test_select_rejects_unknown_names(x86, tmp_path):
    with pytest.raises(pipeline.PipelineError, match="no function named 'nope'"):
        run(x86, ["nope"], {}, tmp_path)


# -- the CLI ------------------------------------------------------------------------------


def _patch_cli(monkeypatch, image, answers):
    monkeypatch.setattr(cli, "_make_scribe", lambda model, effort: FakeScribe(answers, model=model))
    monkeypatch.setattr(cli, "_make_analyzer", lambda cfg, out: fake_analyze(image, ALL))
    monkeypatch.setattr(dsetup, "check_credentials", lambda: dsetup.Check("Claude credentials", True))
    monkeypatch.setattr(pipeline, "Options", lambda: FAST)


def test_cli_json_output_is_one_document(x86, tmp_path, monkeypatch):
    _patch_cli(monkeypatch, x86, {"clamp": [bad("clamp"), good("clamp")], "abs_diff": [good("abs_diff")]})
    r = CliRunner().invoke(cli.main, ["--json", "prove", str(x86.path), "-f", "clamp", "-f", "abs_diff",
                                      "--out", str(tmp_path / "o")], catch_exceptions=False)
    assert r.exit_code == 0, r.output
    doc = json.loads(r.stdout)                  # the whole of stdout is one JSON document
    assert doc["status"] == "ok" and doc["command"] == "prove"
    assert doc["summary"]["counts"] == {"PROVEN": 2}
    assert [f["verdict"] for f in doc["report"]["functions"]] == ["PROVEN", "PROVEN"]
    assert doc["report"]["functions"][0]["repairs"] == 1
    assert doc["summary"]["cost_usd"] == pytest.approx(0.03)
    assert "██" not in r.output and "placeholder" not in r.output


def test_cli_normal_output_shows_verdicts_and_cost(x86, tmp_path, monkeypatch):
    _patch_cli(monkeypatch, x86, {"clamp": [good("clamp")]})
    r = CliRunner().invoke(cli.main, ["prove", str(x86.path), "-f", "clamp", "--out", str(tmp_path / "o")],
                           catch_exceptions=False)
    assert r.exit_code == 0, r.output
    assert "Run configuration" in r.stdout
    assert "[1/1] clamp" in r.stdout and "PROVEN" in r.stdout and "so far" in r.stdout
    assert "PROVEN 1" in r.stdout


def _cli_prove(x86, tmp_path, monkeypatch, names, *mode):
    """`drdoom [mode] prove -f clamp` with Ghidra faked to list only `names`."""
    _patch_cli(monkeypatch, x86, {"clamp": [good("clamp")]})
    monkeypatch.setattr(cli, "_make_analyzer", lambda cfg, out: fake_analyze(x86, names))
    r = CliRunner().invoke(cli.main, [*mode, "prove", str(x86.path), "-f", "clamp", "--out", str(tmp_path / "o")],
                           catch_exceptions=False)
    assert r.exit_code == 0, r.output
    return r


def test_cli_warns_about_unlisted_code(x86, tmp_path, monkeypatch):
    """Code Ghidra found no function in (here: every function the fake analysis leaves out) gets one warning line
    after the tally, in normal and quiet mode, as drdoom_open's note says it."""
    left_out = sorted(set(x86.functions) - set(ALL))
    assert left_out
    for mode in ((), ("--quiet",)):
        r = _cli_prove(x86, tmp_path, monkeypatch, ALL, *mode)
        lines = [ln for ln in r.stderr.splitlines() if "unlisted code" in ln]
        assert len(lines) == 1 and lines[0].startswith("warning: the code sections hold "), r.stderr
        assert "Ghidra found no function there, so the results don't cover that code." in lines[0]
        named = [tuple(int(x, 16) for x in m.split("-")) for m in re.findall(r"0x[0-9a-f]+-0x[0-9a-f]+", lines[0])]
        first = min(x86.functions[n].addr for n in left_out)
        assert any(lo <= first < hi for lo, hi in named) and "unlisted code" not in r.stdout
    report = json.loads((tmp_path / "o" / "report.json").read_text())
    assert report["unlisted_code"] and all(set(g) == {"start", "end", "size"} for g in report["unlisted_code"])


def test_cli_json_puts_unlisted_code_in_the_report_not_in_the_messages(x86, tmp_path, monkeypatch):
    r = _cli_prove(x86, tmp_path, monkeypatch, ALL, "--json")
    doc = json.loads(r.stdout)
    gaps_ = doc["report"]["unlisted_code"]
    covered = sorted((x86.functions[n].addr, x86.functions[n].addr + x86.functions[n].size) for n in ALL)
    for g in gaps_:
        lo, hi = int(g["start"], 16), int(g["end"], 16)
        assert g["size"] == hi - lo > 0 and not any(a < hi and lo < b for a, b in covered)
    assert any(int(g["start"], 16) <= x86.functions["checksum"].addr < int(g["end"], 16) for g in gaps_)
    assert not any("unlisted" in m for m in doc["messages"] + doc["errors"])
    assert "warning:" not in r.output.replace(r.stdout, "")


def test_cli_says_nothing_when_the_functions_cover_the_code(x86, tmp_path, monkeypatch):
    r = _cli_prove(x86, tmp_path, monkeypatch, sorted(x86.functions))
    assert "unlisted" not in r.output and "warning:" not in r.stderr
    assert json.loads((tmp_path / "o" / "report.json").read_text())["unlisted_code"] == []


def test_cli_refuses_a_planted_symlink_in_the_default_output_path(x86, tmp_path, monkeypatch):
    _patch_cli(monkeypatch, x86, {"clamp": [good("clamp")]})
    victim = tmp_path / "project"
    victim.mkdir()
    cwd = tmp_path / "ctf"
    cwd.mkdir()
    os.symlink(victim, cwd / "drdoom-out")
    monkeypatch.chdir(cwd)
    r = CliRunner().invoke(cli.main, ["prove", str(x86.path), "-f", "clamp"])
    assert r.exit_code == 1 and "symbolic link" in r.output
    assert list(victim.iterdir()) == []


def test_cli_without_credentials_points_at_ant_login(x86, tmp_path, monkeypatch):
    monkeypatch.setattr(dsetup, "check_credentials",
                        lambda: dsetup.Check("Claude credentials", False, "no ANTHROPIC_API_KEY and no ant CLI"))
    r = CliRunner().invoke(cli.main, ["prove", str(x86.path), "--out", str(tmp_path / "o")])
    assert r.exit_code == 1
    assert "ant auth login" in r.output and "ANTHROPIC_API_KEY" in r.output
    r = CliRunner().invoke(cli.main, ["--json", "prove", str(x86.path), "--out", str(tmp_path / "o")])
    doc = json.loads(r.stdout)
    assert doc["status"] == "error" and "ant auth login" in doc["errors"][0]


# -- real Ghidra on a stripped binary (optional) ------------------------------------------------

from tests.test_decompile import GHIDRA, needs_ghidra  # noqa: E402


@needs_ghidra
def test_pipeline_on_stripped_binary_with_real_ghidra(x86, tmp_path):
    from drdoom import build, decompile
    stripped = build.strip(Path(x86.path), tmp_path / "stripped.elf")
    keys = {x86.functions[n].addr: n for n in ("clamp", "scaled_clamp")}
    scribe = FakeScribe({"clamp": [good("clamp")], "scaled_clamp": [good("scaled_clamp", callees_used=["clamp"])]},
                        keys=keys)
    # The scribe names clamp "clamp", so the caller's canned C (which calls `clamp`) links against it.
    out = Output("quiet", console=Console(record=True, width=160, color_system=None))
    names = [f"{a:#x}" for a in keys]
    report = pipeline.run(stripped, tmp_path / "out", scribe, out, functions=names, options=FAST,
                          analyze=lambda b: decompile.analyze(b, GHIDRA, project_dir=tmp_path / "proj"))
    assert [f.verdict for f in report.functions] == ["PROVEN", "PROVEN"], [f.detail for f in report.functions]
    assert all(f.orig_name.startswith("FUN_") for f in report.functions)
