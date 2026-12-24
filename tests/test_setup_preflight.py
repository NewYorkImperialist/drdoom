"""`drdoom setup` checks what the MCP server needs before it starts: that the server's own imports work in this
Python (a Rosetta x86_64 Python on an Apple Silicon Mac passed every check, then the server crashed on
start), and that there is room on disk for Ghidra."""

from __future__ import annotations

import subprocess

import pytest

from drdoom import setup as dsetup
from tests.test_cli import _no_plugin, fast_checks, run  # noqa: F401 - fast_checks is a fixture


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    monkeypatch.delenv("GHIDRA_INSTALL_DIR", raising=False)


def as_mac(monkeypatch, machine: str, sysctls: dict[str, int]) -> None:
    monkeypatch.setattr(dsetup.sys, "platform", "darwin")
    monkeypatch.setattr(dsetup.platform, "machine", lambda: machine)
    monkeypatch.setattr(dsetup, "_sysctl_int", lambda name: sysctls.get(name))


# -- Rosetta -------------------------------------------------------------------------------------------


@pytest.mark.parametrize("machine, sysctls, expected", [
    ("x86_64", {"sysctl.proc_translated": 1, "hw.optional.arm64": 1}, True),    # Rosetta
    ("x86_64", {"hw.optional.arm64": 1}, True),                                # translated flag unreadable
    ("x86_64", {"sysctl.proc_translated": 0}, False),                          # an Intel Mac
    ("x86_64", {}, False),
    ("arm64", {"hw.optional.arm64": 1}, False),                                # native on Apple Silicon
])
def test_under_rosetta(monkeypatch, machine, sysctls, expected):
    as_mac(monkeypatch, machine, sysctls)
    assert dsetup.under_rosetta() is expected


def test_under_rosetta_is_false_off_macos(monkeypatch):
    monkeypatch.setattr(dsetup.sys, "platform", "linux")
    monkeypatch.setattr(dsetup.platform, "machine", lambda: "x86_64")
    monkeypatch.setattr(dsetup, "_sysctl_int", lambda name: 1)
    assert not dsetup.under_rosetta()


def test_under_rosetta_reads_this_mac():
    """The real sysctl call works here and gives a plain answer (this test Python is native)."""
    assert dsetup.under_rosetta() is False or dsetup.platform.machine() == "x86_64"


def test_python_check_fails_under_rosetta_and_says_how_to_get_an_arm64_python(monkeypatch):
    _no_plugin(monkeypatch)
    as_mac(monkeypatch, "x86_64", {"sysctl.proc_translated": 1, "hw.optional.arm64": 1})
    py = dsetup.check_python()
    assert not py.ok
    assert "this Python runs under Rosetta" in py.detail and "use an arm64 Python" in py.detail
    assert "uv venv --python /path/to/arm64/python3.12" in py.detail
    assert "uv python install cpython-3.12-macos-aarch64" in py.detail
    first = py.hint.splitlines()[0]
    assert first.startswith("uv sync --project ") and "--extra ghidra" in first
    assert "--python cpython-3.12-macos-aarch64" in first


def test_rosetta_fix_in_plugin_mode_targets_the_plugin_environment(monkeypatch, tmp_path):
    monkeypatch.setenv("DRDOOM_PLUGIN_ROOT", str(tmp_path / "plugin"))
    monkeypatch.setenv("UV_PROJECT_ENVIRONMENT", str(tmp_path / "data" / "venv"))
    hint = dsetup.rosetta_hint().splitlines()[0]
    assert hint.startswith(f"UV_PROJECT_ENVIRONMENT={tmp_path / 'data' / 'venv'} uv sync --frozen --project ")
    assert "--extra ghidra" in hint and "--python cpython-3.12-macos-aarch64" in hint


def test_native_python_passes(monkeypatch):
    as_mac(monkeypatch, "arm64", {"hw.optional.arm64": 1})
    assert dsetup.check_python().ok


# -- the server's own imports --------------------------------------------------------------------------


def test_server_import_check_passes_here():
    c = dsetup.check_server_import()
    assert c.ok, c.detail
    assert c.name == "MCP server imports"


def test_server_import_check_reports_the_real_error_line(monkeypatch):
    """A real failing import in a subprocess of this Python: the last line of the traceback is shown."""
    _no_plugin(monkeypatch)
    monkeypatch.setattr(dsetup, "SERVER_IMPORT", "import drdoom.mcp_server; import drdoom_no_such_module")
    c = dsetup.check_server_import()
    assert not c.ok and not c.optional
    assert "ModuleNotFoundError: No module named 'drdoom_no_such_module'" in c.detail
    assert "Traceback" not in c.detail
    assert c.hint.splitlines()[0] == dsetup.sync_command()
    assert "server" in c.note


BIO_ERROR = ("ImportError: dlopen(/x/.venv/lib/python3.12/site-packages/cryptography/hazmat/bindings/_rust.abi3.so, "
             "0x0002): symbol not found in flat namespace '_BIO_ADDR_free'")


def fake_import(monkeypatch, returncode: int, stderr: str) -> list[list[str]]:
    calls = []

    def run_(cmd, **kw):
        calls.append(cmd)
        return subprocess.CompletedProcess(cmd, returncode, "", stderr)
    monkeypatch.setattr(dsetup.subprocess, "run", run_)
    return calls


def test_server_import_check_runs_this_python(monkeypatch):
    calls = fake_import(monkeypatch, 0, "")
    assert dsetup.check_server_import().ok
    assert calls[0][0] == dsetup.sys.executable and "import drdoom.mcp_server" in calls[0][-1]


def test_server_import_failure_under_rosetta_points_at_an_arm64_python(monkeypatch):
    _no_plugin(monkeypatch)
    fake_import(monkeypatch, 1, f"Traceback (most recent call last):\n  File \"<string>\", line 1\n{BIO_ERROR}\n")
    as_mac(monkeypatch, "x86_64", {"sysctl.proc_translated": 1, "hw.optional.arm64": 1})
    c = dsetup.check_server_import()
    assert not c.ok and BIO_ERROR in c.detail
    assert "runs under Rosetta" in c.detail
    assert c.hint == dsetup.rosetta_hint()


def test_server_import_timeout_is_a_failure(monkeypatch):
    def slow(cmd, **kw):
        raise subprocess.TimeoutExpired(cmd, kw.get("timeout"))
    monkeypatch.setattr(dsetup.subprocess, "run", slow)
    c = dsetup.check_server_import(timeout=1)
    assert not c.ok and "did not finish in 1 s" in c.detail


def test_setup_fails_when_the_server_would_not_start(monkeypatch, fast_checks):
    monkeypatch.setattr(dsetup, "check_server_import",
                        lambda: dsetup.Check("MCP server imports", False, BIO_ERROR, "uv sync --extra ghidra"))
    r = run(["setup"])
    assert r.exit_code == 1
    assert "All checks passed" not in r.stdout
    assert "_BIO_ADDR_free" in r.stdout


# -- disk space ----------------------------------------------------------------------------------------


GB = 1_000_000_000


def fake_disks(monkeypatch, disks: dict[str, tuple[int, int]]) -> list[str]:
    """`disks`: folder -> (device, free bytes). Returns the folders that were measured."""
    asked = []

    def disk(path):
        asked.append(str(path))
        return disks[str(path)]
    monkeypatch.setattr(dsetup, "_disk", disk)
    return asked


def test_no_disk_problem_with_room(tmp_path, monkeypatch):
    fake_disks(monkeypatch, {str(tmp_path): (1, 50 * GB)})
    assert dsetup.disk_space_problem([tmp_path]) is None


def test_disk_problem_names_the_folder_and_the_free_space(tmp_path, monkeypatch):
    projects, temp = tmp_path / "projects", tmp_path / "temp"
    projects.mkdir(), temp.mkdir()
    fake_disks(monkeypatch, {str(projects): (1, 50 * GB), str(temp): (2, int(1.2 * GB))})
    msg = dsetup.disk_space_problem([projects, temp])
    assert msg is not None
    assert f"{temp} has 1.2 GB free" in msg and str(projects) not in msg
    assert "about 2 GB" in msg and "TMPDIR" in msg and "DRDOOM_GHIDRA_PROJECTS" in msg


def test_disk_problem_measures_the_nearest_folder_that_exists(tmp_path, monkeypatch):
    asked = fake_disks(monkeypatch, {str(tmp_path): (1, 100_000_000)})
    msg = dsetup.disk_space_problem([tmp_path / "not" / "made" / "yet"])
    assert asked == [str(tmp_path)]
    assert f"{tmp_path / 'not' / 'made' / 'yet'} has 0.1 GB free" in msg


def test_disk_problem_reports_one_disk_once(tmp_path, monkeypatch):
    a, b = tmp_path / "a", tmp_path / "b"
    a.mkdir(), b.mkdir()
    fake_disks(monkeypatch, {str(a): (7, 0), str(b): (7, 0)})
    msg = dsetup.disk_space_problem([a, b])
    assert msg.count("has 0.0 GB free") == 1


def test_disk_problem_with_the_real_disk(tmp_path):
    """No mocks: the threshold decides, and a huge one always reports this folder."""
    assert dsetup.disk_space_problem([tmp_path], minimum=1 << 62) is not None
    assert dsetup.disk_space_problem([tmp_path], minimum=0) is None


def test_ghidra_work_folders_are_the_project_and_temp_folders(tmp_path, monkeypatch):
    import tempfile
    monkeypatch.setenv("DRDOOM_GHIDRA_PROJECTS", str(tmp_path / "projects"))
    assert dsetup.ghidra_work_folders() == [(tmp_path / "projects").absolute(), dsetup.Path(tempfile.gettempdir())]


def test_setup_row_fails_on_a_full_disk(tmp_path, monkeypatch):
    monkeypatch.setattr(dsetup, "disk_space_problem", lambda paths, minimum=dsetup.MIN_FREE_BYTES:
                        "not enough free disk space for Ghidra: /x has 0.3 GB free.")
    c = dsetup.check_disk_space()
    assert not c.ok and not c.optional and "/x has 0.3 GB free" in c.detail
    assert "TMPDIR" in c.hint


def test_setup_row_says_how_much_is_free(tmp_path, monkeypatch):
    monkeypatch.setattr(dsetup, "ghidra_work_folders", lambda: [tmp_path])
    monkeypatch.setattr(dsetup._config, "home", lambda: tmp_path / "home")
    fake_disks(monkeypatch, {str(tmp_path): (1, 40 * GB)})
    c = dsetup.check_disk_space()
    assert c.ok and c.detail == f"40.0 GB free in {tmp_path}"


def test_setup_fails_on_a_full_disk(monkeypatch, fast_checks):
    monkeypatch.setattr(dsetup, "check_disk_space",
                        lambda: dsetup.Check("Disk space", False, "/tmp has 0.1 GB free", "# free some space"))
    r = run(["--quiet", "setup"])
    assert r.exit_code == 1 and "All checks passed" not in r.stdout and "/tmp has 0.1 GB free" in r.stdout


def test_prove_stops_before_ghidra_on_a_full_disk(tmp_path, monkeypatch):
    from drdoom import cli, config, decompile
    monkeypatch.setattr(dsetup, "find_ghidra", lambda arg, cfg: dsetup.GhidraFind(tmp_path, "12.0", "test", []))
    monkeypatch.setattr(decompile, "pyghidra_available", lambda: True)
    monkeypatch.setattr(dsetup, "disk_space_problem", lambda paths, minimum=dsetup.MIN_FREE_BYTES: "LOW DISK")
    from drdoom.persona import Output
    with pytest.raises(cli._Abort, match="LOW DISK"):
        cli._make_analyzer(config.Config(), Output("quiet"))
