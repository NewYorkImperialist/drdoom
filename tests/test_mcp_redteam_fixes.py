"""Regressions for the MCP red-team findings (spike/patches/burn/mcp-redteam.md): the tool caller is treated
as hostile, so a call must not make the results on disk or in a report claim more than was checked, or put
its own text in drdoom's voice."""

from __future__ import annotations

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
