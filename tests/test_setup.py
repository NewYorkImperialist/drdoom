"""`drdoom setup`: the Ghidra it finds or downloads goes into config.toml (never replacing a path the user
set), the compiler sandbox check (bubblewrap on Linux) and the llvm-objdump/llvm-mc checks. Every test runs in a
temporary DRDOOM_HOME, with no network."""

from __future__ import annotations

import json
from pathlib import Path

import pytest
from click.testing import CliRunner

from drdoom import config, mcp_server, sandbox
from drdoom import setup as dsetup
from drdoom.cli import main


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
    ok = lambda name: (lambda *a, **k: dsetup.Check(name, True, "stub"))  # noqa: E731
    for fn, name in (("check_python", "Python 3.12"), ("check_clang", "clang"), ("check_lld", "ld.lld"),
                     ("check_llvm_objdump", "llvm-objdump"), ("check_llvm_mc", "llvm-mc"),
                     ("check_macos_sdk", "macOS SDK"), ("check_java", "JDK 21+"),
                     ("check_credentials", "Claude credentials"), ("check_z3_cli", "z3 command"),
                     ("check_server_import", "MCP server imports"), ("check_disk_space", "Disk space")):
        monkeypatch.setattr(dsetup, fn, ok(name))
    monkeypatch.setattr(dsetup, "check_modules", lambda: [dsetup.Check("python module z3", True)])
    monkeypatch.setattr(dsetup, "sandbox_checks", lambda: [dsetup.Check("Compiler sandbox", True, "stub")])


def make_ghidra(parent: Path, version: str = "9.9.1") -> Path:
    d = parent / f"ghidra_{version}_PUBLIC"
    (d / "Ghidra").mkdir(parents=True)
    (d / "Ghidra" / "application.properties").write_text(f"application.version={version}\n")
    return d.resolve()


def run(args, **kw):
    return CliRunner().invoke(main, args, catch_exceptions=False, **kw)


# -- the Ghidra path goes into the config --------------------------------------------------------------


def test_ghidra_from_the_environment_is_saved_and_the_output_says_what(tmp_path, monkeypatch, fast_checks):
    g = make_ghidra(tmp_path)
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(g))
    r = run(["--quiet", "setup"])
    assert r.exit_code == 0, r.output
    cfg = config.load()
    assert cfg.ghidra_dir == str(g) and cfg.ghidra_dir_saved_by_setup == str(g)
    assert f"Saved ghidra_dir = {g} to {config.config_path()}" in r.stdout
    assert "found via GHIDRA_INSTALL_DIR" in r.stdout and "without GHIDRA_INSTALL_DIR" in r.stdout
    # A second run has nothing to save and says nothing about it.
    again = run(["--quiet", "setup"])
    assert not any(w in again.stdout for w in ("Saved ghidra_dir", "Kept ghidra_dir", "Updated ghidra_dir"))


def test_a_ghidra_dir_the_user_set_is_never_replaced(tmp_path, monkeypatch, fast_checks):
    mine, env = make_ghidra(tmp_path / "mine", "11.0"), make_ghidra(tmp_path / "env", "12.0")
    config.save(config.Config(ghidra_dir=str(mine)))
    before = config.config_path().read_text()
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(env))
    r = run(["--quiet", "setup"])
    assert r.exit_code == 0, r.output
    assert config.config_path().read_text() == before
    assert f"Kept ghidra_dir = {mine}" in r.stdout and "you set it" in r.stdout
    assert f"--ghidra {env}" in r.stdout                      # how to switch, if they want to
    doc = json.loads(run(["--json", "setup"]).stdout)
    assert doc["config_saved"] is False and "Kept ghidra_dir" in doc["config_message"]


def test_a_hand_edited_ghidra_dir_counts_as_set_by_the_user(tmp_path, monkeypatch, fast_checks):
    old, edited, env = (make_ghidra(tmp_path / n, v) for n, v in (("old", "1.0"), ("edit", "2.0"), ("env", "3.0")))
    config.save(config.Config(ghidra_dir=str(edited), ghidra_dir_saved_by_setup=str(old)))
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(env))
    r = run(["--quiet", "setup"])
    assert config.load().ghidra_dir == str(edited) and "Kept ghidra_dir" in r.stdout


def test_a_ghidra_dir_an_earlier_setup_saved_is_updated(tmp_path, monkeypatch, fast_checks):
    old, new = make_ghidra(tmp_path / "old", "11.0"), make_ghidra(tmp_path / "new", "12.0")
    config.save(config.Config(ghidra_dir=str(old), ghidra_dir_saved_by_setup=str(old), model="claude-x"))
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(new))
    r = run(["--quiet", "setup"])
    cfg = config.load()
    assert (cfg.ghidra_dir, cfg.ghidra_dir_saved_by_setup, cfg.model) == (str(new), str(new), "claude-x")
    assert f"Updated ghidra_dir in {config.config_path()}: {old} -> {new}" in r.stdout


def test_ghidra_flag_saves_it_as_the_users_choice(tmp_path, monkeypatch, fast_checks):
    auto, chosen, env = (make_ghidra(tmp_path / n, v) for n, v in (("a", "1.0"), ("c", "2.0"), ("e", "3.0")))
    config.save(config.Config(ghidra_dir=str(auto), ghidra_dir_saved_by_setup=str(auto)))
    r = run(["--quiet", "setup", "--ghidra", str(chosen)])
    cfg = config.load()
    assert (cfg.ghidra_dir, cfg.ghidra_dir_saved_by_setup) == (str(chosen), None)
    assert f"Saved ghidra_dir = {chosen}" in r.stdout and "from --ghidra" in r.stdout
    # From now on it is the user's: a later run with GHIDRA_INSTALL_DIR leaves it alone.
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(env))
    run(["--quiet", "setup"])
    assert config.load().ghidra_dir == str(chosen)


def test_the_managed_install_is_saved_too(fast_checks):
    g = make_ghidra(dsetup.managed_ghidra_root(), "12.1")
    r = run(["--quiet", "setup"])
    assert config.load().ghidra_dir == str(g)
    assert f"found in {dsetup.managed_ghidra_root()}" in r.stdout


def test_ghidra_found_through_the_config_saves_nothing(tmp_path, fast_checks):
    g = make_ghidra(tmp_path / "parent", "12.2")
    config.save(config.Config(ghidra_dir=str(g.parent)))          # the unzip folder: the same install
    before = config.config_path().read_text()
    r = run(["--quiet", "setup"])
    assert r.exit_code == 0 and config.config_path().read_text() == before
    assert not any(w in r.stdout for w in ("Saved ghidra_dir", "Kept ghidra_dir", "Updated ghidra_dir"))


def test_a_download_does_not_replace_a_broken_path_the_user_set(tmp_path, monkeypatch, fast_checks):
    broken = tmp_path / "not-ghidra"
    broken.mkdir()
    config.save(config.Config(ghidra_dir=str(broken)))
    got = make_ghidra(dsetup.managed_ghidra_root(), "12.9")
    monkeypatch.setattr(dsetup, "find_ghidra", lambda *a: dsetup.GhidraFind(None, None, None, ["broken"]))
    monkeypatch.setattr("drdoom.cli._offer_ghidra_download", lambda out, yes, **k: (got, "12.9"))
    r = run(["--quiet", "setup", "--yes"])
    assert config.load().ghidra_dir == str(broken)
    assert f"Kept ghidra_dir = {broken}" in r.stdout and "not a Ghidra install" in r.stdout
    assert f"uses {got}" in r.stdout


def test_a_download_is_saved_when_the_config_names_none(monkeypatch, fast_checks):
    got = make_ghidra(dsetup.managed_ghidra_root(), "12.9")
    monkeypatch.setattr(dsetup, "find_ghidra", lambda *a: dsetup.GhidraFind(None, None, None, []))
    monkeypatch.setattr("drdoom.cli._offer_ghidra_download", lambda out, yes, **k: (got, "12.9"))
    r = run(["--quiet", "setup", "--yes"])
    assert config.load().ghidra_dir == str(got) and "(downloaded)" in r.stdout


def test_the_mcp_server_finds_the_saved_ghidra_without_the_environment(tmp_path, monkeypatch, fast_checks):
    from drdoom import decompile
    g = make_ghidra(tmp_path)
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(g))
    assert run(["--quiet", "setup"]).exit_code == 0
    monkeypatch.delenv("GHIDRA_INSTALL_DIR")
    seen = {}

    def analyze(binary, ghidra_dir, **k):
        seen["ghidra_dir"] = ghidra_dir
        return {}
    monkeypatch.setattr(decompile, "pyghidra_available", lambda: True)
    monkeypatch.setattr(decompile, "analyze", analyze)
    mcp_server.Store(out_root=tmp_path / "out").analyze(tmp_path / "a.out")
    assert seen["ghidra_dir"] == g


def test_config_keeps_the_marker_through_a_round_trip():
    config.save(config.Config(ghidra_dir="/a", ghidra_dir_saved_by_setup="/a"))
    text = config.config_path().read_text()
    assert 'ghidra_dir_saved_by_setup = "/a"' in text and "# " in text
    assert config.load().ghidra_dir_saved_by_setup == "/a"
    config.save(config.Config(ghidra_dir="/b"))
    assert "saved_by_setup" not in config.config_path().read_text()


# -- the compiler sandbox -------------------------------------------------------------------------------


@pytest.fixture
def linux(monkeypatch):
    monkeypatch.delenv(sandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.setattr(dsetup.sys, "platform", "linux")
    monkeypatch.setattr(dsetup, "_sandbox_probe_tool", lambda: "/usr/bin/clang")
    monkeypatch.setattr(dsetup, "_userns_blocked_by_apparmor", lambda: False)


DISTROS = [("apt", "sudo apt-get install -y bubblewrap"), ("dnf", "sudo dnf install -y bubblewrap"),
           ("pacman", "sudo pacman -S --needed bubblewrap"), ("zypper", "sudo zypper install -y bubblewrap"),
           ("apk", "sudo apk add bubblewrap")]


@pytest.mark.parametrize("pm, command", DISTROS)
def test_linux_without_bubblewrap_or_landlock_fails_with_the_distro_command(linux, monkeypatch, pm, command):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: False)
    monkeypatch.setattr(dsetup, "package_manager", lambda: pm)
    [c] = dsetup.sandbox_checks()
    assert c.name == "Compiler sandbox" and not c.ok and not c.optional
    assert c.hint == command
    assert "won't compile" in c.note and "SETUP_ERROR" in c.note


def test_unknown_distro_lists_the_command_for_each_common_one(linux, monkeypatch):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: False)
    monkeypatch.setattr(dsetup, "package_manager", lambda: "other")
    [c] = dsetup.sandbox_checks()
    for _, command in DISTROS:
        assert command in c.hint


def test_linux_on_landlock_suggests_bubblewrap_and_says_what_differs(linux, monkeypatch):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.LANDLOCK)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: False)
    monkeypatch.setattr(dsetup, "package_manager", lambda: "apt")
    box, bw = dsetup.sandbox_checks()
    assert box.ok and box.detail.startswith("landlock")
    assert bw.name == "bubblewrap" and not bw.ok and bw.optional
    assert bw.hint == "sudo apt-get install -y bubblewrap"
    assert "Landlock" in bw.note and "which files exist" in bw.note
    assert not dsetup.missing([box, bw])                     # it doesn't fail setup


def test_linux_with_bubblewrap_working_has_no_suggestion(linux, monkeypatch):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.BWRAP)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: True)
    assert [(c.name, c.ok) for c in dsetup.sandbox_checks()] == [("Compiler sandbox", True)]


def test_bubblewrap_blocked_by_apparmor_names_the_sysctl(linux, monkeypatch):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: True)
    monkeypatch.setattr(dsetup, "_userns_blocked_by_apparmor", lambda: True)
    [c] = dsetup.sandbox_checks()
    assert not c.ok and "AppArmor" in c.detail
    first, second = c.hint.splitlines()
    assert "AppArmor profile" in first and "/usr/bin/bwrap" in first and "README, Sandbox" in first
    assert second.endswith("sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0")
    assert "system-wide" in second and "every program" in second
    assert "install -y bubblewrap" not in c.hint


def test_sandbox_not_tested_without_clang_says_so(linux, monkeypatch):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: True)
    monkeypatch.setattr(dsetup, "_sandbox_probe_tool", lambda: None)
    monkeypatch.setattr(dsetup, "package_manager", lambda: "apt")
    [c] = dsetup.sandbox_checks()
    assert not c.ok and "clang" in c.detail and c.hint == "sudo apt-get install -y clang"


def test_sandbox_rows_are_printed_with_the_fix(linux, monkeypatch, tmp_path):
    monkeypatch.setenv("GHIDRA_INSTALL_DIR", str(make_ghidra(tmp_path)))
    ok = lambda name: (lambda *a, **k: dsetup.Check(name, True, "stub"))  # noqa: E731
    for fn in ("check_python", "check_clang", "check_lld", "check_llvm_objdump", "check_llvm_mc",
               "check_macos_sdk", "check_java", "check_credentials", "check_z3_cli"):
        monkeypatch.setattr(dsetup, fn, ok(fn))
    monkeypatch.setattr(dsetup, "check_modules", lambda: [])
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.LANDLOCK)
    monkeypatch.setattr(dsetup, "_bwrap_installed", lambda: False)
    monkeypatch.setattr(dsetup, "package_manager", lambda: "dnf")
    r = run(["--quiet", "setup"])
    assert r.exit_code == 0, r.output
    optional = r.stdout.split("Optional:")[1]
    assert "bubblewrap" in optional and "sudo dnf install -y bubblewrap" in optional


def test_install_hints_cover_every_package_manager():
    for tool, hints in dsetup.INSTALL.items():
        assert set(hints) >= {"brew", "apt", "dnf", "pacman", "zypper", "apk", "other"}, tool


@pytest.mark.parametrize("tool, pm", [("pacman", "pacman"), ("zypper", "zypper"), ("apk", "apk")])
def test_more_linux_package_managers_are_detected(monkeypatch, tool, pm):
    monkeypatch.setattr(dsetup.sys, "platform", "linux")
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: f"/usr/bin/{name}" if name == tool else None)
    assert dsetup.package_manager() == pm


def test_clang_and_lld_are_found_where_the_build_looks(monkeypatch, tmp_path):
    """Intel Macs keep Homebrew's LLVM in /usr/local: setup reports the tools build.py will use."""
    from drdoom import build
    clang = tmp_path / "clang"
    clang.write_text("#!/bin/sh\necho 'Homebrew clang version 99.0.0'\n")
    clang.chmod(0o755)
    lld = tmp_path / "ld.lld"
    lld.write_text("#!/bin/sh\n")
    lld.chmod(0o755)
    monkeypatch.setattr(build, "tool", lambda name: str(clang if name == "clang" else lld))
    c, l = dsetup.check_clang(), dsetup.check_lld()
    assert c.ok and str(clang) in c.detail and "99.0.0" in c.detail
    assert l.ok and l.detail == str(lld)
    monkeypatch.setattr(build, "tool", lambda name: name)
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: None)
    assert not dsetup.check_clang().ok and not dsetup.check_lld().ok


@pytest.mark.parametrize("name, check", [("llvm-objdump", "check_llvm_objdump"), ("llvm-mc", "check_llvm_mc")])
def test_llvm_disassembler_is_found_where_the_build_looks_and_its_version_checked(monkeypatch, tmp_path, name,
                                                                                    check):
    """decode_check's llvm-objdump and llvm-mc: setup reports the path and LLVM version, fails (not optional:
    without them every proof is UNKNOWN) when decode_check._tool refuses the version or the tool is missing."""
    from drdoom import build, decode_check
    tool = tmp_path / name
    tool.write_text("#!/bin/sh\necho 'Homebrew LLVM version 99.1.2'\n")
    tool.chmod(0o755)
    monkeypatch.setattr(build, "tool", lambda n: str(tool))
    monkeypatch.setattr(decode_check, "LLVM_TESTED", frozenset({21, 23}))
    monkeypatch.setattr(decode_check, "_tool", lambda n: str(tool))
    c = getattr(dsetup, check)()
    assert c.ok and c.name == name and c.detail == f"{tool} (LLVM 99.1.2)"

    def refuse(n):
        raise decode_check.Unavailable(f"{n} is LLVM 99; decode_check is tested with LLVM 21 and 23 only")
    monkeypatch.setattr(decode_check, "_tool", refuse)
    monkeypatch.setattr(dsetup, "package_manager", lambda: "brew")
    c = getattr(dsetup, check)()
    assert not c.ok and not c.optional and str(tool) in c.detail and "LLVM 99" in c.detail
    assert c.hint.startswith("brew install llvm")
    assert "llvm-objdump and llvm-mc from LLVM 21 or 23" in c.note and "every proof is UNKNOWN" in c.note

    monkeypatch.setattr(decode_check, "_tool", lambda n: (_ for _ in ()).throw(OSError("exec format error")))
    monkeypatch.setattr(dsetup, "package_manager", lambda: "apt")
    c = getattr(dsetup, check)()
    assert not c.ok and "exec format error" in c.detail
    assert "sudo apt-get install -y llvm-21" in c.hint and "/usr/lib/llvm-21/bin" in c.hint

    monkeypatch.setattr(build, "tool", lambda n: n)
    monkeypatch.setattr(dsetup.shutil, "which", lambda n: None)
    c = getattr(dsetup, check)()
    assert not c.ok and c.detail == "not found" and "llvm-objdump and llvm-mc" in c.note


def test_llvm_versions_text_follows_llvm_tested():
    assert dsetup._llvm_versions(frozenset({21, 23})) == "LLVM 21 or 23"
    assert dsetup._llvm_versions(frozenset({23})) == "LLVM 23"
    assert dsetup._llvm_versions({23, 21, 22}) == "LLVM 21, 22 or 23"


@pytest.mark.parametrize("present", [True, False])
def test_macos_sandbox_failure_says_whether_sandbox_exec_is_there(monkeypatch, present):
    monkeypatch.delenv(sandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.setattr(dsetup.sys, "platform", "darwin")
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(dsetup, "_sandbox_probe_tool", lambda: "/opt/homebrew/opt/llvm/bin/clang")
    monkeypatch.setattr(dsetup, "_sandbox_exec_present", lambda: present)
    monkeypatch.setattr(dsetup, "sandbox_exec_failure", lambda: "sandbox_apply: Operation not permitted")
    [c] = dsetup.sandbox_checks()
    assert not c.ok and "won't compile" in c.note
    if present:
        assert "present but failed" in c.detail and "missing" not in c.hint
        assert c.hint == f"{dsetup.SANDBOX_EXEC_PATH} is there but failed: sandbox_apply: Operation not permitted"
    else:
        assert "is missing" in c.hint
