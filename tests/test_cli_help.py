"""What `drdoom --help` shows a new user."""

from __future__ import annotations

import pytest
from click.testing import CliRunner

from drdoom.cli import main
from tests.test_cli import fake_release_zip, fast_checks, mock_release, run, sha  # noqa: F401 - fast_checks is a fixture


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


def test_help_says_to_start_with_setup_and_what_prove_needs():
    text = " ".join(help_text().split())
    assert "Start with `drdoom setup`" in text
    assert "needs Claude API credentials" in text


# -- paths in setup's output are printed whole -----------------------------------------------------------


@pytest.fixture
def long_home(tmp_path, monkeypatch):
    home = tmp_path / ("a-rather-long-folder-name-" * 4) / "drdoom-home"
    monkeypatch.setenv("DRDOOM_HOME", str(home))
    monkeypatch.delenv("GHIDRA_INSTALL_DIR", raising=False)
    return home


def test_setup_prints_the_config_path_on_one_line(long_home, fast_checks):
    from drdoom import config
    r = run(["setup"])
    assert f"Config: {config.config_path()}" in r.stdout


def test_setup_prints_the_download_paths_on_one_line(tmp_path, long_home, monkeypatch, fast_checks):
    zpath = fake_release_zip(tmp_path)
    mock_release(monkeypatch, zpath, f"SHA-256: `{sha(zpath)}`\n", [])
    r = run(["setup", "--yes"])
    assert r.exit_code == 0, r.output
    install = (long_home / "ghidra" / "ghidra_12.9_PUBLIC").resolve()
    assert f"Downloading https://example.invalid/{zpath.name}" in r.stdout
    assert f"installed Ghidra 12.9 at {install}" in r.stdout
