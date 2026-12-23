"""What the agent is told (spike/review/PLUGIN-UX.md): Claude Code passes the model a tool's structured JSON,
not its text, so everything that matters is in both; setup problems are SETUP_ERROR, never the C's fault;
verdicts keep their loop bound and assumptions wherever they are shown; `next` skips functions given up on."""

from __future__ import annotations

import json
import shutil
from pathlib import Path

import pytest

from drdoom import build, mcp_server, pipeline, sandbox
from drdoom import setup as dsetup
from tests.fakes import fake_analyze
from tests.helpers import original
from tests.test_mcp import c_of, call, prototype, store_for, text
from tests.test_pipeline import ALL
from tests.test_prover import TARGET


@pytest.fixture(scope="module")
def x86():
    return original(TARGET, "x86_64-elf")


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    for var in ("DRDOOM_PLUGIN_ROOT", "CLAUDE_PLUGIN_ROOT", "UV_PROJECT_ENVIRONMENT"):
        monkeypatch.delenv(var, raising=False)


def structured(r) -> str:
    """The result as Claude Code hands it to the model: the structured content as JSON, nothing else."""
    return json.dumps(r.structured_content)


def prove_args(x86, name="clamp", which=1):
    return {"binary": str(x86.path), "function": name, "name": name, "prototype": prototype(name),
            "c_source": c_of(name, which)}


def fabricate(monkeypatch, verdict, **fields):
    """Make check_candidate return `verdict` without proving anything (to reach rare verdicts quickly)."""
    def fake(ctx, rep, rnd, request, cand, *a, **k):
        rep.verdict = verdict
        for key, v in fields.items():
            setattr(rep, key, v)
        rep.rounds.append(pipeline.Round(rnd, "prove", verdict))
        return pipeline.Check(True)
    monkeypatch.setattr(pipeline, "check_candidate", fake)


# -- P0-1: the structured data carries the message, notes and next step -------------------------------


def test_structured_results_carry_message_next_step_and_notes(x86, tmp_path):
    binary = str(x86.path)
    (tmp_path / "o").mkdir()
    (tmp_path / "o" / "report.json").write_text(json.dumps({"source": "drdoom mcp", "sha256": "0" * 64}))

    async def steps(c):
        opened = await c.call_tool("drdoom_open", {"binary": binary, "out_dir": "o"})
        wrong = await c.call_tool("drdoom_prove", prove_args(x86, which=2))
        right = await c.call_tool("drdoom_prove", prove_args(x86))
        fn = await c.call_tool("drdoom_function", {"binary": binary, "function": "clamp"})
        rules = await c.call_tool("drdoom_rules", {})
        status = await c.call_tool("drdoom_status", {"binary": binary})
        return opened, wrong, right, fn, rules, status

    opened, wrong, right, fn, rules, status = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    o = opened.structured_content
    assert next(iter(o)) == "message" and "Next: drdoom_function" in o["message"]
    assert o["next_step"].startswith("Next: drdoom_function")
    w = wrong.structured_content
    assert next(iter(w)) == "message" and w["next_step"] == mcp_server._FIX and w["next_step"] in structured(wrong)
    assert w["next_step"] in text(wrong)
    r = right.structured_content
    assert "under drdoom's stated assumptions" in r["message"] and r["next_step"].startswith("Done. Next:")
    assert f"{r['fuzz']['conclusive']} of {r['fuzz']['runs']} random runs ran to completion" in r["detail"]
    # Prose tools come back as plain text, not as {"result": "..."} with every newline escaped.
    assert fn.structured_content is None and "<disassembly>" in text(fn)
    assert rules.structured_content is None and "## What the prover compares" in text(rules)
    s = status.structured_content
    assert s["caveat"] == mcp_server.CAVEAT and mcp_server.CAVEAT in s["message"] and text(status).endswith(
        mcp_server.CAVEAT)


def test_restore_note_reaches_the_structured_data(x86, tmp_path):
    from tests.test_mcp import _planted_report
    (tmp_path / "o").mkdir()
    (tmp_path / "o" / "report.json").write_text(json.dumps(_planted_report(x86)))

    async def steps(c):
        return await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
    opened = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert any("Ignored report.json" in n for n in opened.structured_content["notes"])
    assert "Ignored report.json" in opened.structured_content["message"]


def test_labelled_proof_explanation_is_in_the_structured_data(tmp_path):
    from tests.test_mcp_labels import SRC, store
    from tests.test_types_from_ir import U8_GOOD
    image = original(SRC, "x86_64-elf")
    binary = str(image.path)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": binary, "out_dir": "o"})
        return await c.call_tool("drdoom_prove", {"binary": binary, "function": "f", "name": "f",
                                                  "prototype": "uint8_t f(int a, int b)", "c_source": U8_GOOD})
    r = call(mcp_server.create_server(store(image, tmp_path)), steps)
    d = r.structured_content
    assert "only under an assumption drdoom cannot check" in d["message"] and "never as plain PROVEN" in d["message"]
    assert d["verdict_text"] == "PROVEN (assumes return type uint8_t)"
    assert "always show the label" in d["next_step"]


# -- P0-2: setup problems are SETUP_ERROR --------------------------------------------------------------


def test_no_sandbox_is_a_setup_error_not_a_build_error(x86, tmp_path, monkeypatch):
    def none():
        raise sandbox.SandboxUnavailable("no sandbox for the compiler is available on this machine")
    monkeypatch.setattr(sandbox, "current", none)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        return await c.call_tool("drdoom_prove", prove_args(x86))
    store = store_for(x86, root=tmp_path)
    r = call(mcp_server.create_server(store), steps)
    d = r.structured_content
    assert r.is_error and d["verdict"] == "SETUP_ERROR" and d["attempt"] == 0 and d["status"] == "todo"
    assert "not a problem with your C" in d["message"] and "README 'Sandbox'" in d["message"]
    # The agent is never told how to switch the sandbox off (that is in the README, for the human).
    assert "--no-sandbox" not in d["message"] and "DRDOOM_NO_SANDBOX" not in d["message"]
    assert "Stop and tell the user" in d["next_step"] and "SETUP ERROR" in text(r)
    assert not (tmp_path / "o" / "clamp.c").exists() and not (tmp_path / "o" / "attempts").exists()
    s = store.sessions[x86.path.resolve()]
    assert s.states[x86.functions["clamp"].addr].attempts == 0


def test_missing_clang_is_a_setup_error(x86, tmp_path, monkeypatch):
    monkeypatch.setattr(build, "clang", lambda: "clang-that-does-not-exist")
    msg = mcp_server.compile_setup_problem()
    assert msg and "clang was not found" in msg and "not a problem with your C" in msg
    assert dsetup.install_hint("clang") in msg


def test_header_check_on_a_clean_c_is_a_setup_error():
    check = pipeline.Check(False, "build error", "BUILD ERROR: the C opened a file other than itself and the "
                           "compiler's own headers, which is not allowed (only <stdint.h>, ...)")
    clean = "#include <stdint.h>\n#include <stdbool.h>\nint f(int x) { return x; }\n"
    assert "not your C" in mcp_server.build_setup_problem(check, clean)
    for own_fault in ('#include "/etc/passwd"\n', "#include <stdio.h>\n", "#define H <x.h>\n#include H\n",
                      '%:include "a.h"\n', "#if __has_include(<x.h>)\n#endif\n"):
        assert mcp_server.build_setup_problem(check, own_fault + clean) is None, own_fault
    other = pipeline.Check(False, "build error", "BUILD ERROR: compile recovered C failed.\nerror: x")
    assert mcp_server.build_setup_problem(other, clean) is None


def test_header_check_setup_problem_is_not_counted_as_an_attempt(x86, tmp_path, monkeypatch):
    def fake(*a, **k):
        return pipeline.Check(False, "build error", "BUILD ERROR: the C opened a file other than itself and "
                              "the compiler's own headers, which is not allowed")
    monkeypatch.setattr(pipeline, "check_candidate", fake)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        return await c.call_tool("drdoom_prove", prove_args(x86))
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert r.structured_content["verdict"] == "SETUP_ERROR" and r.structured_content["attempt"] == 0
    assert "known drdoom issue" in r.structured_content["message"]


# -- P0-3: the setup command is one plugin users can run ----------------------------------------------


def _no_ghidra(monkeypatch):
    monkeypatch.setattr(dsetup, "find_ghidra", lambda *a: dsetup.GhidraFind(None, None, None, []))


def test_missing_ghidra_names_the_plugin_setup_command(x86, tmp_path, monkeypatch):
    _no_ghidra(monkeypatch)
    monkeypatch.setenv("DRDOOM_PLUGIN_ROOT", "/plugins/cache/drdoom")
    monkeypatch.setenv("UV_PROJECT_ENVIRONMENT", "/plugins/data/drdoom/venv")

    async def steps(c):
        return await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
    r = call(mcp_server.create_server(mcp_server.Store(out_root=tmp_path)), steps)
    t = text(r)
    assert r.is_error and "SETUP ERROR: Ghidra was not found" in t
    assert ("UV_PROJECT_ENVIRONMENT=/plugins/data/drdoom/venv uv run --frozen --project /plugins/cache/drdoom "
            "--extra ghidra drdoom setup") in t
    assert "doesn't need a restart" in t


def test_missing_ghidra_outside_the_plugin_says_drdoom_setup(monkeypatch):
    assert mcp_server.setup_command() == "drdoom setup"
    monkeypatch.setenv("CLAUDE_PLUGIN_ROOT", "/p dir")
    assert mcp_server.setup_command() == "uv run --frozen --project '/p dir' --extra ghidra drdoom setup"
    assert mcp_server.sync_command() == "uv sync --frozen --project '/p dir' --extra ghidra"


def test_ghidra_failing_without_java_is_a_setup_error(x86, tmp_path, monkeypatch):
    from drdoom import decompile
    monkeypatch.setattr(dsetup, "find_ghidra", lambda *a: dsetup.GhidraFind(tmp_path, "11", "config", []))
    monkeypatch.setattr(decompile, "pyghidra_available", lambda: True)

    def boom(*a, **k):
        raise RuntimeError("Unable to find a JDK")
    monkeypatch.setattr(decompile, "analyze", boom)
    monkeypatch.setattr(dsetup, "check_java", lambda: dsetup.Check("JDK 21+", False, "no java found", "brew x"))
    with pytest.raises(mcp_server.ToolError, match="SETUP ERROR: Ghidra could not start: it needs a JDK 21"):
        mcp_server.Store(out_root=tmp_path).analyze(x86.path)


# -- P0-6, P1-1, P1-2: UNKNOWN is kept apart; K and assumptions stay with the verdict ---------------


def test_unknown_goes_to_attempts_and_is_reported_as_unchecked(x86, tmp_path, monkeypatch):
    fabricate(monkeypatch, pipeline.UNKNOWN, detail="prover UNSUPPORTED; no random run ran to completion",
              fuzz={"runs": 30, "conclusive": 0, "failure": None})

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        r = await c.call_tool("drdoom_prove", prove_args(x86))
        return r, await c.call_tool("drdoom_status", {"binary": str(x86.path)})
    r, status = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    out = tmp_path / "o"
    assert not (out / "clamp.c").exists()
    assert (out / "attempts" / "clamp.c").read_text().startswith("/* drdoom: UNKNOWN (not checked): not checked")
    d = r.structured_content
    assert d["status"] == "unknown" and "unchecked, never as tested or proven" in d["next_step"]
    assert d["message"].splitlines()[0].startswith("UNKNOWN (not checked): clamp")
    row = next(f for f in status.structured_content["functions"] if f["ghidra_name"] == "clamp")
    assert row["verdict_text"] == "UNKNOWN (not checked)"
    assert pipeline.UNKNOWN not in pipeline.ACCEPTED


def test_bounded_keeps_k_in_rows_header_and_result(x86, tmp_path, monkeypatch):
    fabricate(monkeypatch, pipeline.BOUNDED, prover={"verdict": "BOUNDED", "bound": 8},
              detail="proven for every input ...", certificate="; drdoom equivalence certificate (x)\n(check-sat)\n")

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        r = await c.call_tool("drdoom_prove", prove_args(x86))
        return r, await c.call_tool("drdoom_status", {"binary": str(x86.path)})
    r, status = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    d = r.structured_content
    assert d["verdict_text"] == "BOUNDED (K=8)" and d["bound"] == 8 and "Not a full proof" in d["message"]
    row = next(f for f in status.structured_content["functions"] if f["ghidra_name"] == "clamp")
    assert (row["verdict_text"], row["bound"], row["status"]) == ("BOUNDED (K=8)", 8, "bounded")
    assert "BOUNDED (K=8)" in text(status)
    header = (tmp_path / "o" / "clamp.c").read_text().splitlines()[0]
    assert header.startswith("/* drdoom: BOUNDED (K=8): proven for every input on which each loop runs at most "
                             "8 iterations") and "certificate clamp.smt2" in header
    cert = (tmp_path / "o" / "clamp.smt2").read_text().splitlines()
    assert cert[0] == "; drdoom equivalence certificate (x)" and cert[1].startswith("; recompiled with: ")
    summary = (tmp_path / "o" / "SUMMARY.md").read_text()
    assert "BOUNDED (K=8)" in summary and mcp_server.CAVEAT in summary and "z3 <name>.smt2" in summary


def test_verdict_text_and_headers_for_every_accepted_verdict():
    R = pipeline.FunctionReport
    assert pipeline.verdict_text(R(1, "f", verdict="PROVEN")) == "PROVEN"
    assert pipeline.verdict_text(R(1, "f", verdict="BOUNDED_ASSUMING", assumes=["return type int"],
                                   prover={"bound": 4})) == "BOUNDED (K=4, assumes return type int)"
    tested = R(1, "f", verdict="TESTED", fuzz={"runs": 500, "conclusive": 130})
    assert pipeline.verdict_text(tested) == "TESTED (no proof; 130/500 random runs completed and agree)"
    h = pipeline.c_header("TESTED", "g", "FUN_1", 0x10, tested, "g")
    assert h.startswith("/* drdoom: TESTED (no proof; 130/500") and "certificate" not in h
    pa = R(1, "f", verdict="PROVEN_ASSUMING", assumes=["return type uint8_t"])
    h = pipeline.c_header("PROVEN_ASSUMING", "g", "FUN_1", 0x10, pa, "g")
    assert h.startswith("/* drdoom: PROVEN (assumes return type uint8_t): equal to the machine code on every "
                        "input, and only if callers and callees use values") and "certificate g.smt2" in h
    assert h.count("*/") == 1 and h.endswith("*/\n")


# -- P1-4: tool descriptions and instructions cover every status -------------------------------------


def test_descriptions_cover_every_status(x86):
    async def steps(c):
        return await c.list_tools()
    tools = {t.name: t for t in call(mcp_server.create_server(store_for(x86)), steps).tools}
    prove = tools["drdoom_prove"].description
    for v in ("PROVEN", "BOUNDED", "PROVEN_ASSUMING", "BOUNDED_ASSUMING", "TESTED", "UNKNOWN", "PROVER_BUG",
              "COUNTEREXAMPLE", "BUILD ERROR", "REJECTED", "FAILED", "SETUP_ERROR", "next_step"):
        assert v in prove, v
    assert "Never describe BOUNDED, TESTED or UNKNOWN to the user as proven or verified" in prove
    opened = tools["drdoom_open"].description
    for status in ("todo", "proven_assuming", "bounded_assuming", "unknown", "build_error", "rejected", "failed",
                   "prover_bug", "verdict_text"):
        assert status in opened, status
    ins = mcp_server.INSTRUCTIONS
    assert "never call them proven or verified" in ins and "SETUP_ERROR" in ins and "next_step" in ins


def test_rules_say_what_to_do_about_a_callee_missing_from_the_list():
    rules = mcp_server.agent_rules()
    assert "not listed under `<callees>`, the function can't be proven yet" in rules
    assert "UNKNOWN means neither the prover nor random testing could check" in rules
    assert " ".join(build.COMMON_CFLAGS + build.RECOMPILE_CFLAGS) in rules        # one flag list, build.py's
    assert "-O2 -ffreestanding -fno-builtin," not in rules


# -- P1-5: `next` skips functions given up on ---------------------------------------------------------


def test_next_skips_functions_given_up_on(x86, tmp_path):
    s = store_for(x86, root=tmp_path).open(str(x86.path), "o")
    clamp = x86.functions["clamp"].addr
    first = s.next_todo()
    st = s.states[first]
    st.status, st.attempts = "counterexample", mcp_server.MAX_ATTEMPTS
    assert s.next_todo() != first and s.next_todo(after=first) != first
    for e in s.order:
        if e != first:
            s.states[e].status = "prover_bug" if e == clamp else "proven"
    assert s.next_todo() is None
    t = s.next_text(None)
    assert t.startswith("No functions left to try:") and "drdoom_status" in t
    st.attempts = 1
    assert s.next_todo() == first                                # 1 attempt: still worth another try


def test_fourth_failed_attempt_says_move_on(x86, tmp_path):
    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        return [await c.call_tool("drdoom_prove", {**prove_args(x86), "c_source": "int clamp(int v, int a, int b) "
                                                   "{ return v + ; }"}) for _ in range(4)]
    results = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert results[2].structured_content["next_step"] == mcp_server._FIX
    last = results[3].structured_content
    assert last["next_step"].startswith("That was attempt 4.") and "clamp" not in last["next_step"].split("Next:")[-1]


def test_internal_error_says_it_is_not_the_c(x86, tmp_path, monkeypatch):
    def crash(*a, **k):
        raise ZeroDivisionError("boom")
    monkeypatch.setattr(pipeline, "check_candidate", crash)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        return await c.call_tool("drdoom_prove", prove_args(x86))
    d = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps).structured_content
    assert d["verdict"] == "FAILED" and d["status"] == "failed"
    assert d["next_step"].startswith("This is a drdoom internal error, not a problem with your C.")


# -- P1-7, P2-7: report.json records the build, and keeps one meaning per key ------------------------


def test_report_records_the_build_and_drops_api_fields(x86, tmp_path):
    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        await c.call_tool("drdoom_prove", prove_args(x86))
    call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    doc = json.loads((tmp_path / "o" / "report.json").read_text())
    from drdoom import __version__
    assert doc["drdoom_version"] == __version__ and doc["clang"] and doc["sandbox"]
    assert doc["cflags"][:len(build.COMMON_CFLAGS)] != [] and "-fno-builtin" in doc["cflags"]
    assert doc["loop_bound"] == pipeline.Options().loop_bound
    assert doc["report_hmac"].startswith("hmac-sha256:") and "signature" not in doc
    assert not {"model", "effort", "cost_usd", "tokens"} & set(doc)
    assert not {"model", "cost_usd", "tokens"} & set(doc["functions"][0])
    cert = (tmp_path / "o" / "clamp.smt2").read_text().splitlines()
    rec = next(ln for ln in cert if ln.startswith("; recompiled with: "))
    assert doc["clang"] in rec and "-fno-builtin" in rec
    assert cert.index(rec) < next(i for i, ln in enumerate(cert) if not ln.startswith(";"))


def test_a_report_signed_under_the_old_key_is_still_restored(x86, tmp_path):
    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        await c.call_tool("drdoom_prove", prove_args(x86))
    call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    path = tmp_path / "o" / "report.json"
    doc = json.loads(path.read_text())
    doc["signature"] = doc.pop("report_hmac")
    path.write_text(json.dumps(doc))
    s = store_for(x86, root=tmp_path).open(str(x86.path), "o")
    assert s.states[x86.functions["clamp"].addr].status == "proven"


# -- P1-8: two binaries with the same file name -------------------------------------------------------


def test_same_file_name_different_binary_gets_its_own_folder(x86, tmp_path, monkeypatch):
    a, b = tmp_path / "x86" / x86.path.name, tmp_path / "other" / x86.path.name
    for p in (a, b):
        p.parent.mkdir()
        shutil.copy(x86.path, p)
    with open(b, "ab") as f:
        f.write(b"\0" * 16)                                          # same code, different bytes
    monkeypatch.chdir(tmp_path)
    store = mcp_server.Store(analyze=fake_analyze(x86, ALL), options=store_for(x86).options)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(a)})
        await c.call_tool("drdoom_prove", {**prove_args(x86), "binary": str(a)})
        return await c.call_tool("drdoom_open", {"binary": str(b)})
    r = call(mcp_server.create_server(store), steps)
    d = r.structured_content
    first = tmp_path / "drdoom-out" / x86.path.name
    assert Path(d["out_dir"]).parent == first.parent and Path(d["out_dir"]) != first
    assert Path(d["out_dir"]).name.startswith(x86.path.name + "-")
    assert any("different file with the same name" in n for n in d["notes"])
    assert json.loads((first / "report.json").read_text())["counts"] == {"PROVEN": 1}
