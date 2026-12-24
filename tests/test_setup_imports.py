"""`drdoom setup` reports a compiled package that won't load (a wheel for the other CPU under `arch -x86_64`, a
broken or missing wheel) as failed rows and exits 1; it never crashes with a traceback before the rows."""

from __future__ import annotations

import builtins
import json
import os
import subprocess
import sys

import pytest
from click.testing import CliRunner

from drdoom import sandbox as dsandbox
from drdoom import setup as dsetup
from drdoom.cli import main
from tests.test_cli import _no_plugin

COMPILED = ("lief", "z3", "pypcode", "unicorn")
# What `import drdoom.cli` loads; everything else under drdoom is dropped so it is imported again in the test.
CLI_MODULES = {"drdoom", "drdoom.cli", "drdoom.setup", "drdoom.config", "drdoom.sandbox", "drdoom.persona",
               "drdoom.banner"}
ARCH_ERROR = ("dlopen(/venv/site-packages/{0}/_{0}.so, 0x0002): tried: '/venv/site-packages/{0}/_{0}.so' "
              "(mach-o file, but is an incompatible architecture (have 'arm64', need 'x86_64')), "
              "'/System/Volumes/Preboot/Cryptexes/OS/venv/site-packages/{0}/_{0}.so' (no such file)")


@pytest.fixture(autouse=True)
def isolated(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    monkeypatch.delenv("GHIDRA_INSTALL_DIR", raising=False)
    monkeypatch.delenv(dsandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.setattr(dsandbox, "_opt_out", False)
    _no_plugin(monkeypatch)
    monkeypatch.setattr(dsetup, "under_rosetta", lambda: False)
    monkeypatch.setattr(dsetup, "latest_release_asset", lambda: (_ for _ in ()).throw(OSError("offline")))
    ok = lambda name: (lambda *a, **k: dsetup.Check(name, True, "stub"))  # noqa: E731
    # The checks that don't import compiled packages, stubbed so the test is fast and host-independent; clang,
    # ld.lld, the module rows and the sandbox row stay real.
    for fn, name in (("check_python", "Python 3.12"), ("check_macos_sdk", "macOS SDK"),
                     ("check_server_import", "MCP server imports"), ("check_java", "JDK 21+"),
                     ("check_disk_space", "Disk space"), ("check_credentials", "Claude credentials"),
                     ("check_z3_cli", "z3 command")):
        monkeypatch.setattr(dsetup, fn, ok(name))
    monkeypatch.setattr(dsandbox, "pick", lambda: dsandbox.SANDBOX_EXEC)


def _forget(monkeypatch, module: str) -> None:
    """Drop `module`, its submodules and the drdoom modules that may have imported it, so the next import of
    any of them runs again (monkeypatch puts them all back afterwards)."""
    for name in list(sys.modules):
        if (name == module or name.startswith(module + ".")
                or (name.startswith("drdoom.") and name not in CLI_MODULES)):
            monkeypatch.delitem(sys.modules, name)
            parent, _, child = name.rpartition(".")
            # `from drdoom import binfmt` takes the package attribute when there is one, without importing.
            if parent in sys.modules and hasattr(sys.modules[parent], child):
                monkeypatch.delattr(sys.modules[parent], child)


def block_with_none(monkeypatch, module: str) -> None:
    """sys.modules[module] = None: every import of it raises ImportError."""
    _forget(monkeypatch, module)
    monkeypatch.setitem(sys.modules, module, None)


def block_with_import_hook(monkeypatch, module: str, error: Exception) -> None:
    """builtins.__import__ (the import statement) and importlib.import_module both raise `error` for it."""
    _forget(monkeypatch, module)
    real_import, real_import_module = builtins.__import__, dsetup.importlib.import_module

    def hits(name: str) -> bool:
        return name == module or name.startswith(module + ".")

    def fake_import(name, globals=None, locals=None, fromlist=(), level=0):
        if level == 0 and hits(name):
            raise error
        return real_import(name, globals, locals, fromlist, level)

    def fake_import_module(name, package=None):
        if hits(name):
            raise error
        return real_import_module(name, package)
    monkeypatch.setattr(builtins, "__import__", fake_import)
    monkeypatch.setattr(dsetup.importlib, "import_module", fake_import_module)


def run_setup(*args: str):
    return CliRunner().invoke(main, ["setup", *args])


def rows(output: str) -> dict[str, str]:
    """Row name -> the whole printed row, for the check lines (✓, ✗ or -)."""
    out = {}
    for line in output.splitlines():
        if line[:4] in ("  ✓ ", "  ✗ ", "  - "):
            out[line[4:28].strip()] = line
    return out


def assert_reported_not_crashed(r) -> dict[str, str]:
    assert "Traceback" not in r.output
    assert r.exit_code == 1, r.output
    assert r.exception is None or isinstance(r.exception, SystemExit), repr(r.exception)
    got = rows(r.output)
    assert "Compiler sandbox" in got and "z3 command" in got     # it got to the end of the list
    return got


# -- each compiled package failing in turn -----------------------------------------------------------------


@pytest.mark.parametrize("module", COMPILED)
def test_setup_reports_a_module_set_to_none(monkeypatch, module):
    block_with_none(monkeypatch, module)
    got = assert_reported_not_crashed(run_setup())
    row = got[f"python module {module}"]
    assert row.startswith("  ✗ ") and "Error: " in row and module in row
    # The other compiled modules still load.
    for other in COMPILED:
        if other != module:
            assert got[f"python module {other}"].startswith("  ✓ ")
    if module == "unicorn":     # drdoom.build doesn't need it: the build rows don't blame it
        for name in ("clang", "ld.lld", "Compiler sandbox"):
            assert "unicorn" not in got[name]
    else:                       # drdoom.build loads lief, z3 and pypcode: those rows can't be checked
        for name in ("clang", "ld.lld", "Compiler sandbox"):
            assert got[name].startswith("  ✗ ")
            assert f"not checked: python module {module} does not import" in got[name]


@pytest.mark.parametrize("module", COMPILED)
def test_setup_reports_a_wheel_for_the_other_cpu(monkeypatch, module):
    """An x86_64 Python under Rosetta with arm64 wheels: the row has the library and the CPU, not every path
    dlopen tried, and the fix is the arm64 rebuild."""
    monkeypatch.setattr(dsetup, "under_rosetta", lambda: True)
    block_with_import_hook(monkeypatch, module, ImportError(ARCH_ERROR.format(module)))
    r = run_setup()
    got = assert_reported_not_crashed(r)
    row = got[f"python module {module}"]
    assert row.startswith("  ✗ ")
    assert f"ImportError: _{module}.so: incompatible architecture (have 'arm64', need 'x86_64')" in row
    assert "Cryptexes" not in row
    assert "uv sync --project " in r.output and "--python cpython-3.12-macos-aarch64" in r.output
    if module != "unicorn":
        assert f"not checked: python module {module} does not import" in got["clang"]


@pytest.mark.parametrize("module", COMPILED)
def test_setup_reports_a_broken_wheel(monkeypatch, module):
    """A broken wheel raises something other than ImportError (z3 raises Z3Exception, ctypes OSError)."""
    block_with_import_hook(monkeypatch, module, OSError(f"cannot load library {module}\nsecond line"))
    r = run_setup()
    got = assert_reported_not_crashed(r)
    row = got[f"python module {module}"]
    assert f"OSError: cannot load library {module}" in row and "second line" not in row
    assert "--reinstall" in r.output            # the package is there: reinstalling it is the fix


def test_setup_json_reports_the_failed_module(monkeypatch):
    block_with_none(monkeypatch, "lief")
    r = CliRunner().invoke(main, ["--json", "setup"])
    assert r.exit_code == 1 and "Traceback" not in r.output
    doc = json.loads(r.output)
    names = {m["name"] for m in doc["missing"]}
    assert {"python module lief", "clang", "ld.lld", "Compiler sandbox"} <= names


def test_a_check_that_crashes_becomes_its_row(monkeypatch):
    def boom():
        raise RuntimeError("unexpected\nmore")
    monkeypatch.setattr(dsetup, "check_disk_space", boom)
    got = assert_reported_not_crashed(run_setup())
    assert got["Disk space"].startswith("  ✗ ") and "RuntimeError: unexpected" in got["Disk space"]


# -- helpers -----------------------------------------------------------------------------------------------


def test_import_error_text_keeps_the_first_line_short():
    assert dsetup.import_error_text(ImportError("No module named 'lief'")) == "ImportError: No module named 'lief'"
    long = dsetup.import_error_text(OSError("x" * 1000))
    assert len(long) < 320 and long.endswith("...")


def test_native_module_names_the_package_from_the_traceback(monkeypatch):
    block_with_none(monkeypatch, "z3")
    with pytest.raises(dsetup.ModuleImportError) as e:
        dsetup.native_module("build")
    assert e.value.module == "z3"


def test_fix_for_a_missing_module_is_uv_sync():
    assert dsetup.import_fix(ModuleNotFoundError("No module named 'lief'")) == dsetup.sync_command()


# -- nothing compiled is imported until a check needs it -------------------------------------------------


def test_importing_the_cli_loads_no_compiled_package():
    code = ("import sys, drdoom.cli; "
            "print([m for m in ('lief', 'z3', 'pypcode', 'unicorn', 'drdoom.build') if m in sys.modules])")
    r = subprocess.run([sys.executable, "-c", code], capture_output=True, text=True, timeout=120)
    assert r.returncode == 0, r.stderr
    assert r.stdout.strip() == "[]"


def test_setup_in_a_fresh_process_with_lief_blocked(tmp_path):
    """End to end in a new interpreter, nothing cached: lief can't load, the rows still print."""
    code = ("import sys; sys.modules['lief'] = None\n"
            "from drdoom.cli import main\n"
            "main(['--json', 'setup'], prog_name='drdoom')\n")
    env = {**os.environ, "DRDOOM_HOME": str(tmp_path / "home")}
    env.pop("GHIDRA_INSTALL_DIR", None)
    r = subprocess.run([sys.executable, "-c", code], capture_output=True, text=True, timeout=300, env=env,
                       stdin=subprocess.DEVNULL)
    assert "Traceback" not in r.stderr, r.stderr
    assert r.returncode == 1
    doc = json.loads(r.stdout)
    by_name = {c["name"]: c for c in doc["checks"]}
    assert not by_name["python module lief"]["ok"]
    assert "python module lief does not import" in by_name["clang"]["detail"]
