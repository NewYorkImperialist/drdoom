"""The JDK version `drdoom setup` asks for comes from the Ghidra install: Ghidra 12.2 needs JDK 25, and a
check that only asked for 21 passed while `drdoom_open` then failed with a Java error."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from drdoom import setup as dsetup
from tests.test_cli import fast_checks, make_ghidra, run  # noqa: F401 - fast_checks is a fixture


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    """`setup --ghidra` saves the path to $DRDOOM_HOME/config.toml: never the real one."""
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    monkeypatch.delenv("GHIDRA_INSTALL_DIR", raising=False)


def ghidra(tmp_path: Path, java_min: str | None) -> Path:
    d = make_ghidra(tmp_path, "12.2")
    if java_min is not None:
        with (d / "Ghidra" / "application.properties").open("a") as f:
            f.write(f"application.java.min={java_min}\n")
    return d


def fake_jdks(monkeypatch, tmp_path, on_path: int, installed: tuple[int, ...] = ()):
    """A Linux machine whose PATH java is `on_path`, with `installed` JDKs under the system JVM folder."""
    versions = {"/fake/bin/java": on_path}
    root = tmp_path / "jvm"
    for v in installed:
        java = root / f"java-{v}" / "bin" / "java"
        java.parent.mkdir(parents=True)
        java.write_text("")
        versions[str(java)] = v
    monkeypatch.delenv("JAVA_HOME", raising=False)
    monkeypatch.setattr(dsetup.sys, "platform", "linux")
    monkeypatch.setattr(dsetup, "LINUX_JVM_ROOT", root)
    monkeypatch.setattr(dsetup.shutil, "which", lambda name: "/fake/bin/java" if name == "java" else None)
    monkeypatch.setattr(dsetup, "java_major", lambda java: versions.get(java))
    monkeypatch.setattr(dsetup, "package_manager", lambda: "apt")


@pytest.mark.parametrize("java_min, want", [("25", 25), ("21", 21), ("17", 21), ("x", 21), (None, 21)])
def test_java_min_comes_from_the_ghidra_install(tmp_path, java_min, want):
    assert dsetup.ghidra_java_min(ghidra(tmp_path, java_min)) == want


def test_java_min_without_ghidra():
    assert dsetup.ghidra_java_min(None) == 21


def test_jdk_21_is_not_enough_for_a_ghidra_that_needs_25(monkeypatch, tmp_path):
    fake_jdks(monkeypatch, tmp_path, on_path=21, installed=(21,))
    c = dsetup.check_java(25)
    assert not c.ok and c.name == "JDK 25+" and "Java 21" in c.detail
    assert c.hint == "sudo apt-get install -y openjdk-25-jdk"


def test_jdk_in_the_system_jvm_folder_counts_as_ghidra_finds_it(monkeypatch, tmp_path):
    fake_jdks(monkeypatch, tmp_path, on_path=21, installed=(21, 25))
    c = dsetup.check_java(25)
    assert c.ok and "Java 25" in c.detail


def test_setup_fails_when_ghidra_needs_a_newer_jdk(monkeypatch, tmp_path, fast_checks):
    asked = []

    def java(minimum=21):
        asked.append(minimum)
        return dsetup.Check(f"JDK {minimum}+", minimum <= 21, "Java 21", "install a newer one")
    monkeypatch.setattr(dsetup, "check_java", java)
    r = run(["--json", "setup", "--ghidra", str(ghidra(tmp_path, "25"))])
    assert r.exit_code == 1 and asked == [25]
    assert [m["name"] for m in json.loads(r.stdout)["missing"]] == ["JDK 25+"]


def test_setup_checks_java_again_for_the_ghidra_it_downloads(monkeypatch, tmp_path, fast_checks):
    install = ghidra(tmp_path, "25")
    monkeypatch.setattr(dsetup, "check_java", lambda minimum=21: dsetup.Check(
        f"JDK {minimum}+", minimum <= 21, "Java 21", "install a newer one"))
    monkeypatch.setattr(dsetup, "latest_release_asset", lambda: dsetup.ReleaseAsset(
        "t", "g.zip", "https://example.invalid/g.zip", 1, {"0" * 64}))
    monkeypatch.setattr(dsetup, "install_ghidra", lambda asset: (install, "12.2"))
    r = run(["--json", "setup", "--yes"])
    assert r.exit_code == 1
    got = json.loads(r.stdout)
    assert [m["name"] for m in got["missing"]] == ["JDK 25+"]
    assert [c["name"] for c in got["checks"] if c["name"].startswith("JDK")] == ["JDK 25+"]


# -- the sandbox check's messages on Linux ---------------------------------------------------------


def linux_sandbox(monkeypatch, picked: str, bwrap_installed: bool, apparmor: str = ""):
    from drdoom import sandbox
    monkeypatch.delenv(sandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.delenv(sandbox.FORCE_ENV, raising=False)
    monkeypatch.setattr(dsetup.sys, "platform", "linux")
    monkeypatch.setattr(dsetup, "package_manager", lambda: "apt")
    monkeypatch.setattr(dsetup.shutil, "which",
                        lambda name: "/usr/bin/bwrap" if name == "bwrap" and bwrap_installed else None)
    # The stubbed which() also hides clang from the probe's lookup, which on Linux (no Homebrew) comes from
    # PATH: without this, check_sandbox stops early at "clang was not found", the message these tests are not about.
    monkeypatch.setattr(dsetup, "_sandbox_probe_tool", lambda: "/usr/bin/clang")
    monkeypatch.setattr(sandbox, "pick", lambda: picked)
    monkeypatch.setattr(sandbox, "_sysctl", lambda name: apparmor)
    return dsetup.check_sandbox()


def test_blocked_bubblewrap_is_not_reported_as_missing(monkeypatch):
    c = linux_sandbox(monkeypatch, "none", bwrap_installed=True, apparmor="1")
    assert not c.ok and "apt-get install" not in c.hint
    assert "AppArmor" in c.hint and "userns" in c.hint
    # The narrow fix comes first; the system-wide relaxation is only offered after it.
    assert c.hint.index("userns") < c.hint.find("sysctl -w") or "sysctl -w" not in c.hint


def test_broken_bubblewrap_without_apparmor_says_how_to_see_why(monkeypatch):
    c = linux_sandbox(monkeypatch, "none", bwrap_installed=True)
    assert not c.ok and "apt-get install" not in c.hint and "bwrap --unshare-all" in c.hint


def test_missing_bubblewrap_says_to_install_it(monkeypatch):
    c = linux_sandbox(monkeypatch, "none", bwrap_installed=False)
    assert c.hint == "sudo apt-get install -y bubblewrap"


def test_landlock_fallback_says_bubblewrap_does_not_work(monkeypatch):
    c = linux_sandbox(monkeypatch, "landlock", bwrap_installed=True)
    assert c.ok and c.detail.startswith("landlock:") and "bubblewrap is installed but does not work" in c.detail
    c = linux_sandbox(monkeypatch, "landlock", bwrap_installed=False)
    assert c.ok and "does not work" not in c.detail
