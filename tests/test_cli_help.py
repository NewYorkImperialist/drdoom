"""What `drdoom --help` shows a new user."""

from __future__ import annotations

import pytest
from click.testing import CliRunner

from drdoom.cli import main


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def help_text() -> str:
    r = CliRunner().invoke(main, ["--help"], catch_exceptions=False)
    assert r.exit_code == 0
    return r.output


def test_help_does_not_list_the_conquer_stub():
    text = help_text()
    assert "conquer" not in text and "not wired" not in text
    for command in ("setup", "prove", "mcp", "version"):
        assert f"  {command} " in text


def test_the_hidden_conquer_stub_still_answers(tmp_path):
    binary = tmp_path / "t.bin"
    binary.write_bytes(b"\x7fELF")
    r = CliRunner().invoke(main, ["--quiet", "conquer", str(binary)], catch_exceptions=False)
    assert r.exit_code == 0 and "not wired yet" in r.output
