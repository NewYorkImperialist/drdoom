"""CLI shell tests: banner, output modes, config, and `drdoom setup` (network mocked)."""

from __future__ import annotations

import hashlib
import json
import os
import re
import shlex
import stat
import subprocess
import zipfile
from pathlib import Path

import pytest
from click.testing import CliRunner
from rich.console import Console

from drdoom import __version__
from drdoom import banner, config, persona
from drdoom import setup as dsetup
from drdoom.cli import main
from drdoom.persona import LINES, Events, Output


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    home = tmp_path / "drdoom-home"
    monkeypatch.setenv("DRDOOM_HOME", str(home))
    monkeypatch.delenv("GHIDRA_INSTALL_DIR", raising=False)
    return home


@pytest.fixture(autouse=True)
def no_network(monkeypatch):
    def boom(*a, **k):
        raise AssertionError("unexpected network access in tests")
    monkeypatch.setattr(dsetup, "_http_get_json", boom)
    monkeypatch.setattr(dsetup, "_http_download", boom)


@pytest.fixture
def fast_checks(monkeypatch):
    """Replace the slow/host-dependent checks; Ghidra detection stays real."""
    ok = lambda name: (lambda *a, **k: dsetup.Check(name, True, "stub"))  # noqa: E731
    monkeypatch.setattr(dsetup, "check_python", ok("Python 3.12"))
    monkeypatch.setattr(dsetup, "check_clang", ok("clang"))
    monkeypatch.setattr(dsetup, "check_lld", ok("ld.lld"))
    monkeypatch.setattr(dsetup, "check_llvm_objdump", ok("llvm-objdump"))
    monkeypatch.setattr(dsetup, "check_llvm_mc", ok("llvm-mc"))
    monkeypatch.setattr(dsetup, "check_macos_sdk", ok("macOS SDK"))
    monkeypatch.setattr(dsetup, "check_modules", lambda: [dsetup.Check("python module z3", True)])
    monkeypatch.setattr(dsetup, "check_server_import", ok("MCP server imports"))
    monkeypatch.setattr(dsetup, "check_disk_space", ok("Disk space"))
    monkeypatch.setattr(dsetup, "check_java", ok("JDK 21+"))
    monkeypatch.setattr(dsetup, "check_credentials", ok("Claude credentials"))
    monkeypatch.setattr(dsetup, "check_sandbox", ok("Compiler sandbox"))
    monkeypatch.setattr(dsetup, "check_z3_cli", ok("z3 command"))


def make_ghidra(parent: Path, version: str = "9.9.1", name: str | None = None) -> Path:
    d = parent / (name or f"ghidra_{version}_PUBLIC")
    (d / "Ghidra").mkdir(parents=True)
    (d / "Ghidra" / "application.properties").write_text(
        f"application.name=Ghidra\napplication.version={version}\napplication.release.name=PUBLIC\n")
    return d


def run(args, **kw):
    return CliRunner().invoke(main, args, catch_exceptions=False, **kw)


# -- banner ------------------------------------------------------------------------


def render(fn, *args) -> str:
    c = Console(record=True, width=100, color_system=None)
    fn(c, *args)
    return c.export_text()


def test_banner_renders_art_subtitle_and_version():
    text = render(banner.print_banner)
    assert "██████╗ ██████╗ ██████╗  ██████╗  ██████╗ ███╗   ███╗" in text
    assert "The world's first formally verifying agentic reverse engineer" in text
    assert f"v{__version__}" in text
    panel = banner.banner_panel()
    assert panel.border_style == "green"
    assert panel.padding == (0, 2)
    assert panel.renderable.spans[0].style == "bold bright_green"


def test_run_header_has_config_panel():
    text = render(banner.print_run_header, "a.out", "out/a", "claude-fable-5-2")
    assert "Run configuration" in text
    for s in ("Target:", "a.out", "Output:", "out/a", "Model:", "claude-fable-5-2"):
        assert s in text


def test_prove_normal_prints_header_then_bad_binary_error(tmp_path):
    binary = tmp_path / "t.bin"
    binary.write_bytes(b"\x7fELF")
    r = run(["prove", str(binary), "--model", "m-1"])
    assert r.exit_code == 1
    assert "███╗   ███╗" in r.stdout
    assert "Run configuration" in r.stdout and "m-1" in r.stdout
    assert "could not read" in r.stderr


@pytest.fixture
def prove_options(monkeypatch):
    """Run `drdoom prove` up to pipeline.run with everything external faked; returns the Options seen."""
    from drdoom import binfmt, cli, equiv, pipeline
    seen: list[pipeline.Options] = []

    def fake_run(binary, out_dir, scribe, output, *, functions=(), analyze=None, options=None):
        seen.append(options)
        return pipeline.RunReport(str(binary), "x86_64", "m", None, str(out_dir))
    monkeypatch.setattr(binfmt, "load", lambda path: None)
    monkeypatch.setattr(cli, "_check_credentials", lambda out: None)
    monkeypatch.setattr(cli, "_check_sandbox", lambda: "test")
    monkeypatch.setattr(cli, "_make_scribe", lambda model, effort: None)
    monkeypatch.setattr(cli, "_make_analyzer", lambda cfg, out: None)
    monkeypatch.setattr(pipeline, "run", fake_run)
    assert pipeline.Options().loop_bound == equiv.DEFAULT_LOOP_BOUND == 8   # the default --help states
    return seen


def test_prove_loop_bound_flag(tmp_path, prove_options):
    binary = tmp_path / "t.bin"
    binary.write_bytes(b"\x7fELF")
    assert run(["prove", str(binary)]).exit_code == 0
    assert run(["prove", str(binary), "--loop-bound", "3"]).exit_code == 0
    assert run(["prove", str(binary), "--loop-bound", "0"]).exit_code == 0
    assert [o.loop_bound for o in prove_options] == [8, 3, 0]
    r = CliRunner().invoke(main, ["prove", str(binary), "--loop-bound", "-1"])
    assert r.exit_code == 2 and len(prove_options) == 3
    help_text = run(["prove", "--help"]).output
    assert "--loop-bound K" in help_text and "Default 8; 0 = no loop proofs" in help_text


# -- output modes --------------------------------------------------------------------


def test_lines_cover_every_event_and_are_placeholders():
    # Every line is a placeholder marked TODO-approve, or an approved line marked as such (the approved
    # wording itself is pinned in tests/test_persona_wire.py).
    assert set(LINES) == set(Events)
    src = Path(persona.__file__).read_text()
    for event, lines in LINES.items():
        assert lines
        for line in lines:
            src_line = next(ln for ln in src.splitlines() if json.dumps(line) in ln)
            if line.startswith("[placeholder]"):
                assert src_line.rstrip().endswith("# TODO-approve"), src_line
            else:
                assert "# approved" in src_line, src_line


def recording_output(mode: str) -> tuple[Output, Console]:
    c = Console(record=True, width=120, color_system=None)
    return Output(mode, console=c, err_console=c), c


def test_quiet_suppresses_persona_and_banner():
    out, c = recording_output("quiet")
    out.banner()
    out.persona(Events.proven)
    out.verdict(1, 2, "FUN_1000", "parse_header", "PROVEN", "z3, 0.4s")
    text = c.export_text()
    assert "[placeholder]" not in text and "██" not in text
    assert "PROVEN" in text and "parse_header" in text


def test_placeholder_persona_lines_are_never_printed():
    # Events whose lines aren't approved yet: normal output shows none of them.
    out, c = recording_output("normal")
    for event in Events:
        if not persona.approved(event):
            out.persona(event, round=3, name="f", target="t")
    assert c.export_text() == ""


def test_approved_persona_lines_print_in_normal_mode_only(monkeypatch):
    # The mechanism stays: a line that is no longer a placeholder is shown, formatted, in normal mode.
    monkeypatch.setitem(LINES, Events.repair_round, ["round {round} for {name}"])
    out, c = recording_output("normal")
    out.persona(Events.repair_round, round=3)   # missing field stays literal
    assert "round 3 for {name}" in c.export_text()
    for mode in ("quiet", "json"):
        out, c = recording_output(mode)
        out.persona(Events.repair_round, round=3)
        assert c.export_text() == ""
    assert persona.format_line(Events.repair_round, round=2) == "round 2 for {name}"


def test_verdict_running_cost_and_summary():
    out, c = recording_output("normal")
    out.verdict(2, 10, "FUN_2000", "checksum", "counterexample", "x=5", cost_usd=0.0312)
    data = out.summary({"proven": 7, "counterexample": 1}, cost_usd=1.5,
                       tokens={"input": 12000, "output": 3400})
    text = c.export_text()
    assert "COUNTEREXAMPLE" in text and "$0.0312 so far" in text
    assert "PROVEN 7" in text and "cost $1.50" in text and "12,000" in text
    assert data["counts"]["proven"] == 7


def test_json_mode_prints_nothing_until_emit(capsys):
    out, c = recording_output("json")
    out.banner()
    out.persona(Events.proven)
    out.verdict(1, 1, "f", "g", "TESTED")
    out.info("hello")
    out.error("bad")
    out.summary({"tested": 1})
    assert c.export_text() == ""
    out.emit_json({"verdicts": out.verdicts, "errors": out.errors})
    doc = json.loads(capsys.readouterr().out)
    assert doc["verdicts"][0]["verdict"] == "TESTED" and doc["errors"] == ["bad"]
    with pytest.raises(RuntimeError):
        out.emit_json({})


def test_warning_is_one_line_in_normal_and_quiet_mode_and_silent_in_json(capsys):
    """Output.warning (the CLI's unlisted-code line): printed whole on one line even when wider than the terminal,
    never collected into the json document's messages or errors (the command puts the facts in a field)."""
    msg = "the code sections hold 2 runs of unlisted code " + "x" * 200
    for mode in ("normal", "quiet"):
        out, c = recording_output(mode)
        out.warning(msg)
        out.warning("")
        assert c.export_text() == f"warning: {msg}\n"
    out, c = recording_output("json")
    out.warning(msg)
    assert c.export_text() == "" and out.messages == [] and out.errors == []


def test_cli_json_prints_only_json(tmp_path):
    binary = tmp_path / "t.bin"
    binary.write_bytes(b"\x7fELF")
    r = run(["--json", "prove", str(binary), "-f", "main"])
    assert r.exit_code == 1
    doc = json.loads(r.stdout)  # the whole of stdout is one document
    assert doc["command"] == "prove" and doc["functions"] == ["main"]
    assert doc["status"] == "error" and "could not read" in doc["errors"][0]
    assert "██" not in r.output


def test_quiet_and_json_are_exclusive():
    r = CliRunner().invoke(main, ["--quiet", "--json", "version"])
    assert r.exit_code == 2
    assert "mutually exclusive" in r.output


def test_version_command():
    assert run(["version"]).stdout.strip() == f"drdoom {__version__}"
    assert json.loads(run(["--json", "version"]).stdout) == {"version": __version__}


# -- config --------------------------------------------------------------------------


def test_config_defaults_and_round_trip(isolated_home):
    assert config.config_path() == isolated_home / "config.toml"
    cfg = config.load()
    assert (cfg.ghidra_dir, cfg.model, cfg.effort) == (None, "claude-opus-5-5", "high")
    weird = 'C:\\odd "path"\twith\nstuff'
    config.save(config.Config(ghidra_dir=weird, model="claude-opus-5-6", effort="max"))
    back = config.load()
    assert (back.ghidra_dir, back.model, back.effort) == (weird, "claude-opus-5-6", "max")


# -- setup: detection ---------------------------------------------------------------


def test_setup_detects_ghidra_from_env(tmp_path, monkeypatch, fast_checks, isolated_home):
    g = make_ghidra(tmp_path, "11.4.2")
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(g))
    r = run(["setup"])
    assert r.exit_code == 0, r.output
    assert "11.4.2" in r.stdout and "GHIDRA_INSTALL_DIR" in r.stdout
    # Saved, so the plugin's MCP server (started by Claude Code, maybe without this env) finds it.
    assert config.load().ghidra_dir == str(g.resolve())
    assert "Saved ghidra_dir" in r.stdout
    monkeypatch.delenv("GHIDRA_INSTALL_DIR")
    assert dsetup.find_ghidra(None, config.load()).version == "11.4.2"


def test_setup_detection_order(tmp_path, monkeypatch):
    a, b, c = (make_ghidra(tmp_path / n, v) for n, v in (("a", "1.0"), ("b", "2.0"), ("c", "3.0")))
    managed = make_ghidra(dsetup.managed_ghidra_root(), "4.0")
    cfg = config.Config(ghidra_dir=str(c))
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(b))
    assert dsetup.find_ghidra(str(a), cfg).version == "1.0"
    assert dsetup.find_ghidra(None, cfg).version == "2.0"
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(tmp_path / "nope"))
    f = dsetup.find_ghidra(None, cfg)
    assert f.version == "3.0" and f.rejected
    assert dsetup.find_ghidra(None, config.Config()).path == managed.resolve()
    # an explicit --ghidra that is invalid is not replaced by another install
    assert dsetup.find_ghidra(str(tmp_path / "nope"), cfg).path is None


def test_setup_ghidra_flag_saves_config(tmp_path, fast_checks, isolated_home):
    g = make_ghidra(tmp_path / "parent", "12.0")
    r = run(["setup", "--ghidra", str(g.parent)])  # unzip parent dir is accepted too
    assert r.exit_code == 0, r.output
    assert config.load().ghidra_dir == str(g.resolve())
    assert sorted(p.name for p in g.rglob("*")) == ["Ghidra", "application.properties"]


def test_setup_ghidra_flag_invalid_fails_without_download(tmp_path, fast_checks):
    bad = tmp_path / "empty"
    bad.mkdir()
    r = run(["setup", "--ghidra", str(bad), "--yes"])  # no_network would raise if contacted
    assert r.exit_code == 1
    assert config.load().ghidra_dir is None


def test_setup_json_and_quiet(tmp_path, monkeypatch, fast_checks):
    monkeypatch.setattr(dsetup, "check_credentials",
                        lambda: dsetup.Check("Claude credentials", False, "none",
                                             dsetup.ANT_LOGIN_HINT, optional=True))
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(make_ghidra(tmp_path, "8.8")))
    r = run(["--json", "setup"])
    doc = json.loads(r.stdout)
    assert r.exit_code == 0 and doc["ok"] is True          # credentials are only for drdoom prove
    assert doc["ghidra_dir"].endswith("ghidra_8.8_PUBLIC")
    assert {c["name"]: c["ok"] for c in doc["checks"]}["Claude credentials"] is False

    normal = run(["setup"])
    assert "[placeholder]" not in normal.stdout              # no unapproved persona lines in setup
    assert "Optional:" in normal.stdout and "Missing" not in normal.stdout
    quiet = run(["--quiet", "setup"])
    assert "[placeholder]" not in quiet.output and "██" not in quiet.output
    assert "Claude credentials" in quiet.stdout
    assert "ant auth login   # or set ANTHROPIC_API_KEY" in quiet.stdout


def test_setup_lists_what_is_missing_with_one_fix_each(tmp_path, monkeypatch, fast_checks):
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(make_ghidra(tmp_path, "8.8")))
    monkeypatch.setattr(dsetup, "check_clang",
                        lambda: dsetup.Check("clang", False, "not found", "brew install llvm"))
    monkeypatch.setattr(dsetup, "check_java",
                        lambda *a: dsetup.Check("JDK 21+", False, "no java found",
                                             "brew install --cask temurin@21", note="Ghidra needs it"))
    monkeypatch.setattr(dsetup, "check_z3_cli",
                        lambda: dsetup.Check("z3 command", False, "not on PATH", "brew install z3",
                                             optional=True))
    r = run(["--quiet", "setup"])
    assert r.exit_code == 1
    tail = r.stdout.split("Missing 2 things. To fix:")[1]
    fixes, optional = tail.split("Optional:")
    assert [ln.split()[0] for ln in fixes.strip().splitlines()] == ["clang", "JDK"]
    assert "brew install llvm" in fixes and "brew install --cask temurin@21" in fixes
    assert "brew install z3" in optional and f"Then run {dsetup.drdoom_command('setup')} again." in optional
    assert "(Ghidra needs it)" in r.stdout

    doc = json.loads(run(["--json", "setup"]).stdout)
    assert [m["name"] for m in doc["missing"]] == ["clang", "JDK 21+"]
    assert doc["missing"][0]["fix"] == ["brew install llvm"]


def test_setup_optional_check_does_not_fail(tmp_path, monkeypatch, fast_checks):
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(make_ghidra(tmp_path, "8.8")))
    monkeypatch.setattr(dsetup, "check_z3_cli",
                        lambda: dsetup.Check("z3 command", False, "not on PATH", "brew install z3",
                                             optional=True))
    r = run(["--quiet", "setup"])
    assert r.exit_code == 0, r.output
    assert "All checks passed." in r.stdout and "brew install z3" in r.stdout
    assert json.loads(run(["--json", "setup"]).stdout)["missing"] == []


@pytest.mark.parametrize("platform, which, pm", [
    ("darwin", set(), "brew"), ("linux", {"apt-get"}, "apt"), ("linux", {"dnf"}, "dnf"),
    ("linux", set(), "other"), ("win32", set(), "other")])
def test_install_hints_follow_the_platform(monkeypatch, platform, which, pm):
    monkeypatch.setattr(dsetup.sys, "platform", platform)
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: f"/usr/bin/{name}" if name in which else None)
    assert dsetup.package_manager() == pm
    for tool in dsetup.INSTALL:
        assert dsetup.install_hint(tool) == dsetup.INSTALL[tool][pm]
    if pm == "apt":
        assert dsetup.install_hint("java") == "sudo apt-get install -y openjdk-21-jdk"


def test_missing_credentials_say_when_they_matter(monkeypatch):
    monkeypatch.delenv("ANTHROPIC_API_KEY", raising=False)
    monkeypatch.delenv("ANTHROPIC_AUTH_TOKEN", raising=False)
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: None)
    c = dsetup.check_credentials()
    assert not c.ok and c.optional and "drdoom prove" in c.note      # plugin users don't need them


def test_credentials_hint_when_ant_missing(monkeypatch):
    monkeypatch.delenv("ANTHROPIC_API_KEY", raising=False)
    monkeypatch.delenv("ANTHROPIC_AUTH_TOKEN", raising=False)
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: None)
    c = dsetup.check_credentials()
    assert not c.ok
    assert c.hint.splitlines() == [dsetup.ANT_INSTALL_HINT, "ant auth login   # or set ANTHROPIC_API_KEY"]
    monkeypatch.setenv("ANTHROPIC_API_KEY", "sk-test")
    assert dsetup.check_credentials().ok


def test_ant_status_parsing():
    active = "Active profile: default\n\nCredentials\n  Profile default (active)\n  Env  -\n"
    inactive = "Active profile: default\n\nCredentials\n  none\n\nNotes (active) elsewhere\n"
    assert dsetup.ant_has_active_credential(active)
    assert not dsetup.ant_has_active_credential(inactive)


# -- setup: download (network mocked) ----------------------------------------------


def fake_release_zip(tmp_path: Path, version: str = "12.9") -> Path:
    src = make_ghidra(tmp_path / "zipsrc", version)
    support = src / "support"
    support.mkdir()
    launcher = support / "analyzeHeadless"
    launcher.write_text("#!/bin/sh\n")
    launcher.chmod(0o755)
    zpath = tmp_path / f"ghidra_{version}_PUBLIC_20261201.zip"
    with zipfile.ZipFile(zpath, "w") as zf:
        for p in sorted(src.rglob("*")):
            zf.write(p, p.relative_to(src.parent).as_posix())
    return zpath


def mock_release(monkeypatch, zpath: Path, body: str, calls: list):
    rel = {"tag_name": "Ghidra_12.9_build", "body": body, "assets": [
        {"name": zpath.name, "size": zpath.stat().st_size,
         "browser_download_url": f"https://example.invalid/{zpath.name}"},
        {"name": "something_else.txt", "size": 1, "browser_download_url": "x"}]}
    monkeypatch.setattr(dsetup, "_http_get_json", lambda url: rel)

    def download(url, dest, progress=None):
        calls.append(url)
        dest.write_bytes(zpath.read_bytes())
    monkeypatch.setattr(dsetup, "_http_download", download)


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def test_download_installs_after_checksum(tmp_path, monkeypatch, fast_checks, isolated_home):
    zpath = fake_release_zip(tmp_path)
    calls: list = []
    mock_release(monkeypatch, zpath, f"* [What's New](x)\n* SHA-256: `{sha(zpath)}`\n", calls)
    r = run(["setup", "--yes"])
    assert r.exit_code == 0, r.output
    install = isolated_home / "ghidra" / "ghidra_12.9_PUBLIC"
    assert dsetup.ghidra_version(install) == "12.9"
    assert os.stat(install / "support" / "analyzeHeadless").st_mode & stat.S_IXUSR
    assert config.load().ghidra_dir == str(install.resolve())
    assert [p.name for p in (isolated_home / "ghidra").iterdir()] == ["ghidra_12.9_PUBLIC"]
    assert len(calls) == 1
    # next run finds the managed install without downloading again
    calls.clear()
    assert run(["setup"]).exit_code == 0 and calls == []


def test_download_needs_consent(tmp_path, monkeypatch, fast_checks, isolated_home):
    zpath = fake_release_zip(tmp_path)
    calls: list = []
    mock_release(monkeypatch, zpath, f"SHA-256: {sha(zpath)}", calls)
    r = run(["setup"], input="n\n")
    assert r.exit_code == 1 and calls == []
    assert "Download ghidra_12.9_PUBLIC_20261201.zip" in r.output
    r = run(["--json", "setup"])  # json mode never prompts
    assert calls == [] and json.loads(r.stdout)["ghidra_dir"] is None
    r = run(["setup"], input="y\n")
    assert r.exit_code == 0 and len(calls) == 1


def test_download_refuses_checksum_mismatch(tmp_path, monkeypatch, fast_checks, isolated_home):
    zpath = fake_release_zip(tmp_path)
    calls: list = []
    mock_release(monkeypatch, zpath, "* SHA-256: `" + "0" * 64 + "`", calls)
    r = run(["setup", "--yes"])
    assert r.exit_code == 1
    assert "mismatch" in r.output and "refusing" in r.output
    assert len(calls) == 1
    root = isolated_home / "ghidra"
    assert not root.exists() or list(root.iterdir()) == []
    assert config.load().ghidra_dir is None


def test_download_refuses_missing_hash(tmp_path, monkeypatch, fast_checks, isolated_home):
    zpath = fake_release_zip(tmp_path)
    calls: list = []
    mock_release(monkeypatch, zpath, "release notes without a hash", calls)
    r = run(["setup", "--yes"])
    assert r.exit_code == 1 and "publishes no SHA-256" in r.output
    assert calls == []  # nothing downloaded at all
    assert config.load().ghidra_dir is None


def test_safe_extract_rejects_traversal(tmp_path):
    zpath = tmp_path / "evil.zip"
    with zipfile.ZipFile(zpath, "w") as zf:
        zf.writestr("../escape.txt", "x")
    dest = tmp_path / "dest"
    dest.mkdir()
    with pytest.raises(dsetup.SetupError):
        dsetup._safe_extract(zpath, dest)
    assert not (tmp_path / "escape.txt").exists()


def test_ghidra_project_root_has_no_dot_elements(tmp_path, monkeypatch):
    # Ghidra refuses project paths with an element starting with '.', such as the default ~/.drdoom.
    from drdoom import config
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / ".drdoom"))
    monkeypatch.delenv("DRDOOM_GHIDRA_PROJECTS", raising=False)
    root = config.ghidra_project_root()
    assert not any(p.startswith(".") for p in root.parts), root
    monkeypatch.setenv("DRDOOM_GHIDRA_PROJECTS", str(tmp_path / "proj"))
    assert config.ghidra_project_root() == (tmp_path / "proj").absolute()


def test_setup_without_ghidra_or_java_prints_no_persona_lines(tmp_path, monkeypatch, fast_checks):
    monkeypatch.setattr(dsetup, "check_java", lambda *a: dsetup.Check("JDK 21+", False, "no java found", "install"))
    monkeypatch.setattr(dsetup, "find_ghidra", lambda *a: dsetup.GhidraFind(None, None, "", []))
    r = run(["setup"], input="n\n")
    assert "[placeholder]" not in r.output and "JDK 21+" in r.output


@pytest.mark.parametrize("platform_name, pm, hint", [
    ("linux", "apt", "sudo apt-get install -y bubblewrap"), ("linux", "dnf", "sudo dnf install -y bubblewrap")])
def test_sandbox_check_names_bubblewrap(monkeypatch, platform_name, pm, hint):
    from drdoom import sandbox
    monkeypatch.delenv(sandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(dsetup.sys, "platform", platform_name)
    monkeypatch.setattr(dsetup, "package_manager", lambda: pm)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: False)
    monkeypatch.setattr(dsetup, "_sandbox_probe_tool", lambda: "/usr/bin/clang")
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: None)        # bubblewrap not installed
    c = dsetup.check_sandbox()
    assert not c.ok and not c.optional and c.hint == hint and "won't compile" in c.note
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: True)
    monkeypatch.setattr(dsetup, "_userns_blocked_by_apparmor", lambda: False)
    assert "user namespaces" in dsetup.check_sandbox().note
    monkeypatch.setattr(sandbox, "pick", lambda: "bwrap")
    assert dsetup.check_sandbox().ok


# -- fresh-install fixes (spike/launch/FRESH-INSTALL.md) -------------------------------------------------

CHECKOUT = Path(dsetup.__file__).resolve().parents[2]


def _no_plugin(monkeypatch):
    for var in ("DRDOOM_PLUGIN_ROOT", "CLAUDE_PLUGIN_ROOT", "UV_PROJECT_ENVIRONMENT"):
        monkeypatch.delenv(var, raising=False)


def test_prove_without_credentials_prints_no_placeholder(tmp_path, monkeypatch):
    from drdoom import binfmt, cli
    binary = tmp_path / "t.bin"
    binary.write_bytes(b"\x7fELF")
    monkeypatch.setattr(binfmt, "load", lambda path: None)
    monkeypatch.setattr(cli, "_check_sandbox", lambda: "test")
    monkeypatch.setattr(dsetup, "check_credentials",
                        lambda: dsetup.Check("Claude credentials", False, "no ANTHROPIC_API_KEY and no ant CLI"))
    r = run(["prove", str(binary)])
    assert r.exit_code == 1
    assert "no Claude credentials" in r.stderr
    assert "[placeholder]" not in r.output


def test_commands_name_how_to_run_drdoom(monkeypatch):
    _no_plugin(monkeypatch)
    assert dsetup.checkout_root() == CHECKOUT                       # the tests run from a checkout
    project = shlex.quote(str(CHECKOUT))
    assert dsetup.drdoom_command("setup") == f"uv run --project {project} --extra ghidra drdoom setup"
    assert dsetup.sync_command() == f"uv sync --project {project} --extra ghidra"
    monkeypatch.setattr(dsetup, "checkout_root", lambda: None)      # installed as a tool: on PATH
    monkeypatch.setattr(dsetup, "_drdoom_on_path", lambda: True)
    assert dsetup.drdoom_command("setup", "--yes") == "drdoom setup --yes"
    assert "--extra ghidra" in dsetup.sync_command()
    monkeypatch.setenv("CLAUDE_PLUGIN_ROOT", "/p dir")
    monkeypatch.setenv("UV_PROJECT_ENVIRONMENT", "/v")
    assert dsetup.drdoom_command("setup") == ("UV_PROJECT_ENVIRONMENT=/v uv run --frozen --project '/p dir' "
                                              "--extra ghidra drdoom setup")
    assert dsetup.sync_command() == "UV_PROJECT_ENVIRONMENT=/v uv sync --frozen --project '/p dir' --extra ghidra"


def test_setup_fix_list_prints_commands_that_run(tmp_path, monkeypatch, fast_checks):
    _no_plugin(monkeypatch)
    monkeypatch.setattr(dsetup, "latest_release_asset", lambda: (_ for _ in ()).throw(OSError("offline")))
    r = run(["--quiet", "setup"], input="n\n")
    assert r.exit_code == 1
    setup_cmd = dsetup.drdoom_command("setup")
    assert setup_cmd.startswith("uv run --project ")
    assert f"{setup_cmd} --yes" in r.stdout and f"{setup_cmd} --ghidra /path/to/ghidra" in r.stdout
    assert f"Then run {setup_cmd} again." in r.stdout
    assert not any(ln.strip().startswith("drdoom setup") for ln in r.stdout.splitlines())
    assert "  Ghidra" in r.stdout


def test_uv_sync_hints_keep_the_ghidra_extra(monkeypatch):
    _no_plugin(monkeypatch)
    real_import = dsetup.importlib.import_module

    def failing(name, *a, **k):
        if name == "lief":
            raise ImportError("No module named 'lief'")
        return real_import(name, *a, **k)
    monkeypatch.setattr(dsetup.importlib, "import_module", failing)
    lief = next(c for c in dsetup.check_modules() if c.name == "python module lief")
    assert not lief.ok and lief.hint == dsetup.sync_command() and "--extra ghidra" in lief.hint

    class OldPython(tuple):
        major, minor, micro = 3, 11, 9
    monkeypatch.setattr(dsetup.sys, "version_info", OldPython((3, 11, 9)))
    py = dsetup.check_python()
    monkeypatch.undo()
    assert not py.ok and py.hint.endswith("--extra ghidra") and "uv python install 3.12" in py.hint

    # pyproject.toml requires <3.13, so a newer Python fails the check too.
    class NewPython(tuple):
        major, minor, micro = 3, 13, 1
    monkeypatch.setattr(dsetup.sys, "version_info", NewPython((3, 13, 1)))
    py = dsetup.check_python()
    monkeypatch.undo()
    assert not py.ok and py.detail == "3.13.1" and "uv python install 3.12" in py.hint
    assert dsetup.check_python().ok
    assert 'requires-python = ">=3.12,<3.13"' in (CHECKOUT / "pyproject.toml").read_text()


@pytest.mark.parametrize("doc", ["README.md", "examples/README.md", "docs/install.md", "CONTRIBUTING.md"])
def test_docs_never_say_plain_uv_sync(doc):
    # uv sync is exact: without --extra ghidra it uninstalls pyghidra and jpype1.
    text = (CHECKOUT / doc).read_text()
    plain = [m.group(0) for m in re.finditer(r"uv sync[^\n`]*", text) if "--extra ghidra" not in m.group(0)]
    assert plain == []


def test_setup_shows_the_checks_before_offering_the_download(tmp_path, monkeypatch, fast_checks):
    zpath = fake_release_zip(tmp_path)
    calls: list = []
    mock_release(monkeypatch, zpath, f"SHA-256: {sha(zpath)}", calls)
    r = run(["setup"], input="n\n")
    assert r.exit_code == 1 and calls == []
    prompt = r.output.index("Download ghidra_12.9_PUBLIC_20261201.zip")
    # Every check is listed before the question, the Ghidra row and the last row included.
    for row in ("Python 3.12", "JDK 21+", "✗ Ghidra", "Compiler sandbox", "z3 command"):
        assert r.output.index(row) < prompt, row
    assert r.output.index("Download ghidra_") < r.output.index("Missing 1 thing")
    # After a download, the Ghidra line is shown again with the result.
    r = run(["setup"], input="y\n")
    assert r.exit_code == 0 and len(calls) == 1
    tail = r.output.split("Download ghidra_")[1]
    assert "12.9" in tail and "All checks passed." in tail


@pytest.mark.parametrize("make, says", [
    (lambda p: p / "no such dir", "does not exist"),
    (lambda p: (p / "not-ghidra").mkdir() or p / "not-ghidra", "is not a Ghidra folder")])
def test_wrong_ghidra_install_dir_is_reported_and_not_downloaded_over(tmp_path, monkeypatch, fast_checks,
                                                                      make, says):
    looked_up: list = []
    monkeypatch.setattr(dsetup, "latest_release_asset", lambda: looked_up.append(1))
    bad = make(tmp_path)
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(bad))
    for args in (["setup"], ["setup", "--yes"]):
        r = run(args, input="y\n")
        assert r.exit_code == 1
        assert looked_up == [] and "Download" not in r.output
        assert f"GHIDRA_INSTALL_DIR={bad} ({says}" in r.output
        assert "GHIDRA_INSTALL_DIR" in r.output.split("To fix:")[1]
    assert config.load().ghidra_dir is None


def test_ghidra_rejections_tell_missing_from_not_ghidra(tmp_path):
    (tmp_path / "plain").mkdir()
    (tmp_path / "file").write_text("x")
    for path, says in (("missing", "does not exist"), ("plain", "is not a Ghidra folder"),
                       ("file", "is a file, not a folder")):
        f = dsetup.find_ghidra(str(tmp_path / path), config.Config())
        assert f.path is None and f.rejected == [f"--ghidra={tmp_path / path} ({says}" + (
            ": no Ghidra/application.properties)" if says.startswith("is not") else ")")]


def test_sandbox_check_says_what_the_sandbox_does(monkeypatch):
    from drdoom import sandbox
    monkeypatch.delenv(sandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.SANDBOX_EXEC)
    c = dsetup.check_sandbox()
    assert c.ok and c.detail.startswith("sandbox-exec:") and "clang and lld run inside it" in c.detail
    assert "\n" not in c.detail


def test_sandbox_hint_on_macos_says_failed_when_sandbox_exec_is_there(monkeypatch, tmp_path):
    from drdoom import sandbox
    monkeypatch.delenv(sandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(dsetup.sys, "platform", "darwin")
    monkeypatch.setattr(dsetup, "_sandbox_probe_tool", lambda: "/opt/homebrew/opt/llvm/bin/clang")
    present = tmp_path / "sandbox-exec"
    present.write_text("")
    monkeypatch.setattr(dsetup, "SANDBOX_EXEC_PATH", str(present))
    monkeypatch.setattr(dsetup, "sandbox_exec_failure", lambda: "sandbox_apply: Operation not permitted")
    c = dsetup.check_sandbox()
    assert not c.ok and "missing" not in c.hint
    assert c.hint == f"{present} is there but failed: sandbox_apply: Operation not permitted"
    monkeypatch.setattr(dsetup, "SANDBOX_EXEC_PATH", str(tmp_path / "gone"))
    assert "is missing: it ships with macOS" in dsetup.check_sandbox().hint


def test_jdk_check_names_apples_java_stub(monkeypatch):
    monkeypatch.delenv("JAVA_HOME", raising=False)
    monkeypatch.setattr(dsetup.sys, "platform", "darwin")
    monkeypatch.setattr(dsetup.os, "access", lambda p, mode: p == "/usr/libexec/java_home")
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: "/usr/bin/java" if name == "java" else None)
    # Apple's stub is a plain file; a Linux /usr/bin/java is a symlink into its JDK.
    monkeypatch.setattr(dsetup.os.path, "realpath", lambda p, **kw: str(p))
    fail = subprocess.CompletedProcess([], 1, "", "Unable to locate a Java Runtime.")
    monkeypatch.setattr(dsetup, "_run", lambda cmd, timeout=15: fail)
    c = dsetup.check_java()
    assert not c.ok and "unusable" not in c.detail
    assert c.detail == "no JDK is installed (/usr/bin/java is Apple's stub, not a JDK)"
    monkeypatch.setenv("JAVA_HOME", "/nowhere")
    assert "JAVA_HOME: /nowhere/bin/java did not run" in dsetup.check_java().detail


# -- a Ghidra path the user set that isn't Ghidra -------------------------------------------------------


def _before(text: str, first: str, second: str) -> bool:
    return first in text and second in text and text.index(first) < text.index(second)


@pytest.mark.parametrize("make, says", [
    (lambda p: p / "no such dir", "does not exist"),
    (lambda p: (p / "not-ghidra").mkdir() or p / "not-ghidra", "is not a Ghidra folder")])
def test_wrong_ghidra_install_dir_is_explained_after_the_checks(tmp_path, monkeypatch, fast_checks, make, says):
    _no_plugin(monkeypatch)
    monkeypatch.setattr(dsetup, "latest_release_asset", lambda: (_ for _ in ()).throw(AssertionError("looked up")))
    bad = make(tmp_path)
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(bad))
    r = run(["setup"], input="y\n")
    assert r.exit_code == 1
    msg = f"GHIDRA_INSTALL_DIR is set to {bad}, which {says}"
    assert msg in r.stdout
    assert _before(r.stdout, "z3 command", msg) and _before(r.stdout, msg, "Missing 1 thing")
    tail = r.stdout.split(msg)[1].split("Missing 1 thing")[0]
    # How to fix it: point it at Ghidra, or unset it and let setup offer the download.
    assert "export GHIDRA_INSTALL_DIR=" in tail and "unset GHIDRA_INSTALL_DIR" in tail
    assert dsetup.drdoom_command("setup") in tail and "Download" not in r.stdout


def test_wrong_ghidra_flag_is_explained_after_the_checks(tmp_path, monkeypatch, fast_checks):
    _no_plugin(monkeypatch)
    bad = tmp_path / "typo"
    r = run(["setup", "--ghidra", str(bad), "--yes"])
    assert r.exit_code == 1 and "Download" not in r.stdout
    msg = f"--ghidra {bad} does not exist"
    assert _before(r.stdout, "z3 command", msg) and _before(r.stdout, msg, "Missing 1 thing")
    assert "Ghidra/application.properties" in r.stdout.split(msg)[1]


def test_wrong_ghidra_install_dir_is_reported_when_another_ghidra_is_used(tmp_path, monkeypatch, fast_checks):
    good = make_ghidra(tmp_path / "good", "12.0").resolve()
    config.save(config.Config(ghidra_dir=str(good)))
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(tmp_path / "typo"))
    r = run(["setup"])
    assert r.exit_code == 0, r.output
    msg = f"GHIDRA_INSTALL_DIR is set to {tmp_path / 'typo'}, which does not exist"
    assert msg in r.stdout and f"uses {good}" in r.stdout.split(msg)[1]
    assert "unset GHIDRA_INSTALL_DIR" in r.stdout.split(msg)[1]


def test_wrong_config_ghidra_dir_is_explained_and_the_download_offered_instead(tmp_path, monkeypatch,
                                                                              fast_checks):
    _no_plugin(monkeypatch)
    zpath = fake_release_zip(tmp_path)
    calls: list = []
    mock_release(monkeypatch, zpath, f"SHA-256: {sha(zpath)}", calls)
    bad = tmp_path / "moved-ghidra"
    config.save(config.Config(ghidra_dir=str(bad)))
    r = run(["setup"], input="n\n")
    assert r.exit_code == 1 and calls == []
    msg = f"ghidra_dir = {bad} in {config.config_path()} does not exist"
    assert _before(r.stdout, "z3 command", msg) and _before(r.stdout, msg, "Download ghidra_")
    between = r.stdout.split(msg)[1].split("Download ghidra_")[0]
    assert str(config.config_path()) in r.stdout and dsetup.drdoom_command("setup", "--ghidra") in between
    assert "instead?" in r.stdout.split("Download ghidra_")[1].splitlines()[0]
    assert config.load().ghidra_dir == str(bad)                           # untouched
    # Taking the download keeps the user's line, uses the download, and says how to save it.
    r = run(["setup"], input="y\n")
    assert r.exit_code == 0 and len(calls) == 1
    assert config.load().ghidra_dir == str(bad) and "Kept ghidra_dir" in r.stdout


def test_a_ghidra_an_earlier_setup_saved_that_is_gone_is_replaced_by_the_download(tmp_path, monkeypatch,
                                                                                  fast_checks):
    zpath = fake_release_zip(tmp_path)
    calls: list = []
    mock_release(monkeypatch, zpath, f"SHA-256: {sha(zpath)}", calls)
    gone = tmp_path / "old-download"
    config.save(config.Config(ghidra_dir=str(gone), ghidra_dir_saved_by_setup=str(gone)))
    r = run(["setup"], input="y\n")
    assert r.exit_code == 0 and len(calls) == 1
    assert "an earlier drdoom setup saved it" in r.stdout
    assert config.load().ghidra_dir == str(dsetup.managed_ghidra_root().resolve() / "ghidra_12.9_PUBLIC")


# -- the commands setup prints can be run as they are ----------------------------------------------------


def test_drdoom_command_outside_a_checkout_follows_path(monkeypatch, tmp_path):
    _no_plugin(monkeypatch)
    monkeypatch.setattr(dsetup, "checkout_root", lambda: None)
    bindir = tmp_path / "venv" / "bin"
    bindir.mkdir(parents=True)
    script = bindir / "drdoom"
    script.write_text("#!/bin/sh\n")
    monkeypatch.setattr(dsetup.sys, "executable", str(bindir / "python"))
    monkeypatch.setattr(dsetup.sys, "argv", [str(script), "setup"])
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: str(script) if name == "drdoom" else None)
    assert dsetup.drdoom_command("setup") == "drdoom setup"           # on PATH: this very drdoom
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: None)
    want = f"{shlex.quote(str(bindir / 'python'))} -m drdoom setup --yes"
    assert dsetup.drdoom_command("setup", "--yes") == want           # not on PATH
    other = tmp_path / "elsewhere" / "drdoom"
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: str(other) if name == "drdoom" else None)
    monkeypatch.setattr(dsetup.sys, "argv", ["/usr/lib/python3/site-packages/drdoom/__main__.py"])
    assert dsetup.drdoom_command("setup", "--yes") == want           # on PATH, but another drdoom


def test_the_config_message_names_a_command_that_runs(tmp_path, monkeypatch, fast_checks):
    _no_plugin(monkeypatch)
    mine, env = make_ghidra(tmp_path / "mine", "11.0").resolve(), make_ghidra(tmp_path / "env", "12.0").resolve()
    config.save(config.Config(ghidra_dir=str(mine)))
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(env))
    r = run(["--quiet", "setup"])
    assert r.exit_code == 0, r.output
    assert dsetup.drdoom_command("setup", "--ghidra", str(env)) in r.stdout
    assert "run drdoom setup" not in r.stdout


def test_readme_lists_the_narrow_apparmor_fix_first():
    text = (CHECKOUT / "README.md").read_text()
    section = text.split("### Sandbox", 1)[1].split("\n## ", 1)[0]
    flat = " ".join(section.split())
    profile = flat.index("/usr/bin/bwrap")
    sysctl = flat.index("kernel.apparmor_restrict_unprivileged_userns=0")
    assert profile < sysctl
    near = flat[max(0, sysctl - 250):sysctl + 250]
    assert "system-wide" in near and "every program" in near
