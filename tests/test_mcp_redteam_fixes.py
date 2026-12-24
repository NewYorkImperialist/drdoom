"""Regressions for the MCP red-team findings (spike/patches/burn/mcp-redteam.md): the tool caller is treated
as hostile, so a call must not make the results on disk or in a report claim more than was checked, or put
its own text in drdoom's voice."""

from __future__ import annotations

import json

import pytest

from drdoom import mcp_server
from tests.helpers import original
from tests.test_mcp import c_of, call, prototype, store_for, text
from tests.test_prover import TARGET


@pytest.fixture(scope="module")
def x86():
    return original(TARGET, "x86_64-elf")


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def prove(c, binary, function, c_source, proto, name=None, **kw):
    args = {"binary": binary, "function": function, "name": name or function, "prototype": proto,
            "c_source": c_source, **kw}
    return c.call_tool("drdoom_prove", args)


def renamed(fn: str, which: int, name: str) -> tuple[str, str]:
    """CASES' C and prototype for `fn`, with the function renamed to `name`."""
    return c_of(fn, which).replace(fn, name), prototype(fn).replace(fn, name)


# -- R5: drdoom_function shows the last attempt's feedback ----------------------------------------------


def test_function_head_shows_the_last_attempt(x86, tmp_path):
    b = str(x86.path)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": b, "out_dir": "o"})
        wrong = await prove(c, b, "clamp", c_of("clamp", 2), prototype("clamp"))
        fn = await c.call_tool("drdoom_function", {"binary": b, "function": "clamp"})
        return wrong, fn
    wrong, fn = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert wrong.structured_content["verdict"] == "COUNTEREXAMPLE"
    head = text(fn).split("\n\n", 1)[0]
    assert "Last attempt (clamp): " in head


# -- R1: a stem collision never lands on another function's files ---------------------------------------


def test_a_suffixed_stem_is_checked_again_and_files_stay_with_their_function(x86, tmp_path):
    b = str(x86.path)
    clamp = x86.functions["clamp"].addr
    victim = f"clampx_{clamp:x}"            # what the old code gave clamp after "clampx" was taken (casefolded)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": b, "out_dir": "o"})
        r = {}
        r["abs_diff"] = await prove(c, b, "abs_diff", *renamed("abs_diff", 1, "clampx"), name="clampx")
        r["rotl32"] = await prove(c, b, "rotl32", *renamed("rotl32", 1, victim), name=victim)
        # "Clampx" is another name, but its stem clashes with "clampx" on a case-insensitive volume.
        r["wrong"] = await prove(c, b, "clamp", *renamed("clamp", 2, "Clampx"), name="Clampx")
        r["after_wrong"] = sorted(p.name for p in (tmp_path / "o").iterdir())
        r["right"] = await prove(c, b, "clamp", *renamed("clamp", 1, "Clampx"), name="Clampx")
        return r
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    out = tmp_path / "o"
    assert r["rotl32"].structured_content["c_file"] == f"{victim}.c"
    assert r["wrong"].structured_content["verdict"] == "COUNTEREXAMPLE"
    # rotl32's proven files survive clamp's failed attempt.
    assert f"{victim}.c" in r["after_wrong"] and f"{victim}.smt2" in r["after_wrong"]
    right = r["right"].structured_content
    assert right["verdict"] == "PROVEN"
    assert right["c_file"].casefold() not in ("clampx.c", f"{victim}.c".casefold())
    assert (out / right["c_file"]).read_text().splitlines()[0].endswith(f"recovered from clamp @ {clamp:#x}. */")
    rot = x86.functions["rotl32"].addr
    assert (out / f"{victim}.c").read_text().splitlines()[0].endswith(f"recovered from rotl32 @ {rot:#x}. */")
    files = {f["c_file"] for f in json.loads((out / "report.json").read_text())["functions"]}
    assert len(files) == 3


def test_a_stem_with_files_another_session_left_is_not_reused(x86, tmp_path):
    b = str(x86.path)
    (tmp_path / "o").mkdir()
    (tmp_path / "o" / "clamp.c").write_text("/* not this session's */\n")

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": b, "out_dir": "o"})
        return await prove(c, b, "clamp", c_of("clamp", 2), prototype("clamp"))
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert r.structured_content["verdict"] == "COUNTEREXAMPLE"
    assert (tmp_path / "o" / "clamp.c").read_text() == "/* not this session's */\n"
