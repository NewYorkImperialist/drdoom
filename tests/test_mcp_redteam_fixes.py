"""Regressions for the MCP red-team findings (spike/patches/burn/mcp-redteam.md): the tool caller is treated
as hostile, so a call must not make the results on disk or in a report claim more than was checked, or put
its own text in drdoom's voice."""

from __future__ import annotations

import json
import os
import shutil
from pathlib import Path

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


# -- R2: one session per output folder; restore checks the files -------------------------------------


def test_a_second_session_in_the_same_output_folder_is_refused(x86, tmp_path):
    for d in ("A", "B"):
        (tmp_path / d).mkdir()
        shutil.copy(x86.path, tmp_path / d / "prog")
    a, b = str(tmp_path / "A" / "prog"), str(tmp_path / "B" / "prog")

    async def steps(c):
        first = await c.call_tool("drdoom_open", {"binary": a})
        same_name = await c.call_tool("drdoom_open", {"binary": b})
        same_dir = await c.call_tool("drdoom_open", {"binary": b, "out_dir": "prog"})
        other_dir = await c.call_tool("drdoom_open", {"binary": b, "out_dir": "progB"})
        return first, same_name, same_dir, other_dir
    first, same_name, same_dir, other_dir = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert not first.is_error and not other_dir.is_error
    for r in (same_name, same_dir):
        assert r.is_error and "is in use by another drdoom session" in text(r)
        assert f"pid {os.getpid()}" in text(r) and "Pass a different out_dir" in text(r)


def test_another_server_cannot_use_a_folder_a_live_session_holds(x86, tmp_path):
    b = str(x86.path)
    held = store_for(x86, root=tmp_path)
    held.open(b, "o")                       # a live session (another server process, as far as the lock goes)

    async def steps(c):
        return await c.call_tool("drdoom_open", {"binary": b, "out_dir": "o"})
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert r.is_error and "is in use by another drdoom session" in text(r)
    held.release()
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    assert not r.is_error


def _proven_then_reopened(x86, tmp_path, damage):
    b = str(x86.path)

    async def first(c):
        await c.call_tool("drdoom_open", {"binary": b, "out_dir": "o"})
        return await prove(c, b, "clamp", c_of("clamp", 1), prototype("clamp"))
    assert call(mcp_server.create_server(store_for(x86, root=tmp_path)), first).structured_content["verdict"] == "PROVEN"
    damage(tmp_path / "o")

    async def reopen(c):
        return await c.call_tool("drdoom_open", {"binary": b, "out_dir": "o"})
    r = call(mcp_server.create_server(store_for(x86, root=tmp_path)), reopen).structured_content
    return next(f for f in r["functions"] if f["ghidra_name"] == "clamp"), r["notes"]


def test_restore_keeps_a_record_whose_files_match(x86, tmp_path):
    row, _ = _proven_then_reopened(x86, tmp_path, lambda o: None)
    assert (row["status"], row["restored"]) == ("proven", True)


@pytest.mark.parametrize("damage", ["delete_c", "edit_c", "delete_cert", "other_function"])
def test_restore_drops_a_record_whose_files_are_missing_or_changed(x86, tmp_path, damage):
    def do(o: Path) -> None:
        c = o / "clamp.c"
        if damage == "delete_c":
            c.unlink()
        elif damage == "edit_c":
            c.write_text(c.read_text().replace("return", "return 1 +", 1))
        elif damage == "delete_cert":
            (o / "clamp.smt2").unlink()
        else:                                   # another function's C under this name
            head, _, body = c.read_text().partition("\n")
            c.write_text(head.replace(f"{x86.functions['clamp'].addr:#x}", "0x1234") + "\n" + body)
    row, notes = _proven_then_reopened(x86, tmp_path, do)
    assert (row["status"], row["restored"], row["name"]) == ("todo", False, None)
    assert any("were not used, because their files" in n and "clamp" in n for n in notes)
