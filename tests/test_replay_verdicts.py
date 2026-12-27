"""How the replay results (verify.FuzzReport, verify.ReplayReport) become verdicts and feedback.

TESTED needs enough conclusive random runs (verify.MIN_CONCLUSIVE); below that the verdict is UNKNOWN, with the
reasons the other runs said nothing. A random-testing difference after BOUNDED is a prover bug when the failing
run stayed inside the loop bound. A counterexample's replay says whether the emulator could run the inputs.
"""

from __future__ import annotations

import pytest

from drdoom import equiv, mcp_server, pipeline, replay, verify
from tests.test_mcp import call, store_for
from tests.test_mcp_ux import prove_args
from tests.test_pipeline import bad, good, run
from tests.test_pipeline import x86  # noqa: F401 - fixture

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    for var in ("DRDOOM_PLUGIN_ROOT", "CLAUDE_PLUGIN_ROOT", "UV_PROJECT_ENVIRONMENT"):
        monkeypatch.delenv(var, raising=False)


def no_proof(monkeypatch):
    monkeypatch.setattr(verify.Pair, "prove", lambda self, *a, **k: equiv.Result(equiv.UNKNOWN, "timeout"))


def fuzz_gives(monkeypatch, **fields):
    monkeypatch.setattr(verify.Pair, "fuzz", lambda self, runs=200, seed=None, **k: verify.FuzzReport(**fields))


# -- TESTED needs enough conclusive runs ------------------------------------------------------------------


def test_too_few_conclusive_runs_is_unknown_with_the_reasons(x86, tmp_path, monkeypatch):
    no_proof(monkeypatch)
    fuzz_gives(monkeypatch, runs=60, conclusive=10,
               inconclusive={replay.BOTH_FAILED: 45, replay.LIMIT_HIGH: 5})
    report, _, _ = run(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.UNKNOWN, f.detail
    assert (f"10 of 60 random runs ran to completion and agree; at least {verify.MIN_CONCLUSIVE} are needed"
            in f.detail)
    assert f"{replay.BOTH_FAILED} (45)" in f.detail and f"{replay.LIMIT_HIGH} (5)" in f.detail
    assert f.fuzz["enough"] is False and f.fuzz["min_conclusive"] == verify.MIN_CONCLUSIVE
    assert pipeline.verdict_text(f) == f"UNKNOWN (too few test runs: 10/60 completed, {verify.MIN_CONCLUSIVE} needed)"


def test_no_conclusive_run_names_the_reasons_not_every_run_faulted(x86, tmp_path, monkeypatch):
    no_proof(monkeypatch)
    fuzz_gives(monkeypatch, runs=60, conclusive=0, inconclusive={replay.LIMIT_MAP: 60})
    report, _, _ = run(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.UNKNOWN
    assert "0 of 60 random runs ran to completion" in f.detail and f"{replay.LIMIT_MAP} (60)" in f.detail
    assert "faulted or ran out of steps" not in f.detail and "each one" not in f.detail
    assert pipeline.verdict_text(f) == "UNKNOWN (not checked)"


def test_enough_conclusive_runs_is_tested(x86, tmp_path, monkeypatch):
    no_proof(monkeypatch)
    fuzz_gives(monkeypatch, runs=60, conclusive=verify.MIN_CONCLUSIVE, inconclusive={replay.BOTH_FAILED: 10})
    report, _, _ = run(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.TESTED
    assert f"{verify.MIN_CONCLUSIVE} of 60 random runs ran to completion and agree" in f.detail


def test_runs_reaching_refused_code_rule_out_tested(x86, tmp_path, monkeypatch):
    """Random testing never runs code the prover refused as no C function (review F3): however many other runs
    agree, that is UNKNOWN, as with float values not compared, and the detail says in how many runs."""
    no_proof(monkeypatch)
    fuzz_gives(monkeypatch, runs=200, conclusive=175, inconclusive={replay.LIMIT_REFUSED: 25}, refused=25,
               refused_detail="the original version reached 0x201165: the jump to 0x201165 is ...")
    report, _, _ = run(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.UNKNOWN, f.detail
    assert ("175 of 200 random runs ran to completion and agree, but in 25 of 200 runs random testing reached "
            "code the prover refused to take for a C function, which it does not run (the original version "
            "reached 0x201165") in f.detail, f.detail
    assert f.fuzz["refused"] == 25 and f.fuzz["enough"] is False
    assert pipeline.verdict_text(f) == ("UNKNOWN (random testing reached code the prover refused to take for a C "
                                        "function: 25/200 runs)")


# -- BOUNDED, then a random-testing difference --------------------------------------------------------------


def bounded(monkeypatch):
    monkeypatch.setattr(verify.Pair, "prove",
                        lambda self, *a, **k: equiv.Result(equiv.BOUNDED, smt2="(fake)", bound=8))


def test_difference_inside_the_bound_is_a_prover_bug(x86, tmp_path, monkeypatch):
    bounded(monkeypatch)
    fuzz_gives(monkeypatch, runs=3, conclusive=3, failure=["return value: original 0x1, recovered 0x2"],
               failing_run=2, max_visits=(4, 9))
    report, scribe, _ = run(x86, ["rotl32"], {"rotl32": [bad("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.PROVER_BUG and "inside the loop bound" in f.detail
    assert len(scribe.feedback) == 0                                # nothing goes back to the scribe


def test_difference_past_the_bound_goes_back_as_a_counterexample(x86, tmp_path, monkeypatch):
    bounded(monkeypatch)
    fuzz_gives(monkeypatch, runs=3, conclusive=3, failure=["return value: original 0x1, recovered 0x2"],
               failing_run=2, max_visits=(40, 3))
    report, scribe, _ = run(x86, ["rotl32"], {"rotl32": [bad("rotl32"), bad("rotl32")]}, tmp_path,
                            options=pipeline.Options(timeout_ms=30000, fuzz_proven=20, fuzz_tested=60,
                                                     max_repairs=1))
    (f,) = report.functions
    assert f.verdict == pipeline.COUNTEREXAMPLE
    fb = scribe.feedback[0][1]
    assert "past the bound" in fb and "40" in fb


# -- the counterexample's replay ----------------------------------------------------------------------------


def replay_gives(monkeypatch, rr: verify.ReplayReport):
    monkeypatch.setattr(verify.Pair, "replay_report", lambda self, cx: rr)


def test_replay_the_emulator_could_not_run(x86, tmp_path, monkeypatch):
    replay_gives(monkeypatch, verify.ReplayReport([], False, "memory above the emulator's 52-bit addresses"))
    _, scribe, _ = run(x86, ["rotl32"], {"rotl32": [bad("rotl32"), good("rotl32")]}, tmp_path)
    fb = scribe.feedback[0][1]
    assert "the emulator couldn't run these inputs (memory above the emulator's 52-bit addresses)" in fb
    cx = _first_counterexample(x86, tmp_path)
    assert cx["replay_conclusive"] is False and cx["replay_reason"].startswith("memory above")


def test_replay_that_ran_and_agreed(x86, tmp_path, monkeypatch):
    replay_gives(monkeypatch, verify.ReplayReport([], True))
    _, scribe, _ = run(x86, ["rotl32"], {"rotl32": [bad("rotl32"), good("rotl32")]}, tmp_path)
    fb = scribe.feedback[0][1]
    assert ("these inputs ran and both versions agreed: the difference is in something the emulator doesn't "
            "model") in fb


def _first_counterexample(x86, tmp_path):
    """rep.counterexample after one wrong attempt, through the MCP server (which keeps it in its result)."""
    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "cx"})
        return await c.call_tool("drdoom_prove", prove_args(x86, name="rotl32", which=2))
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    return r.structured_content["counterexample"]


def test_replayed_counterexample_records_that_it_was_conclusive(x86, tmp_path):
    cx = _first_counterexample(x86, tmp_path)
    assert cx["replayed"] and cx["replay_conclusive"] is True and cx["replay_reason"] == ""


def test_docs_name_the_same_threshold():
    from pathlib import Path
    root = Path(__file__).resolve().parent.parent
    for doc in ("README.md", "skills/prove/SKILL.md", "src/drdoom/prompts/agent_rules.md"):
        assert f"fewer than {verify.MIN_CONCLUSIVE} random" in (root / doc).read_text(), doc
