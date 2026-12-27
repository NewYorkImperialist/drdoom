"""Ghidra integration: analyze stripped builds of the spike target and check what the LLM will be given.

Skipped unless PyGhidra is installed (`uv sync --extra ghidra`) and a Ghidra install is found the way
`drdoom setup` finds one: $GHIDRA_INSTALL_DIR, then `ghidra_dir` in $DRDOOM_HOME/config.toml, then a Ghidra
that `drdoom setup` downloaded into $DRDOOM_HOME/ghidra.
"""

from __future__ import annotations

import json
import os
import pwd
import subprocess
import sys
import types
from pathlib import Path

import pytest

from drdoom import binfmt, build, config
from drdoom import decompile as dc
from drdoom import setup as dsetup
from drdoom.arch import AARCH64, X86_64
from drdoom.decompile import DecompiledFunction, call_graph_order

TARGET_C = Path(__file__).parent.parent / "spike" / "target.c"
NAMES = ["clamp", "abs_diff", "rotl32", "is_pow2", "sat16", "move_point", "header_sum", "next_state",
         "scaled_clamp", "bump", "str_len", "checksum", "copy_bytes"]
TARGETS = {"aarch64-macho": (AARCH64, "macho", "target.dylib"), "x86_64-elf": (X86_64, "elf", "target.elf")}


def _ghidra_dir() -> Path | None:
    try:
        cfg = config.load()
    except Exception:  # noqa: BLE001 - an unreadable config means no configured Ghidra: skip, don't error
        cfg = config.Config()
    return dsetup.find_ghidra(None, cfg).path


GHIDRA = _ghidra_dir()
needs_ghidra = pytest.mark.skipif(GHIDRA is None or not dc.pyghidra_available(),
                                  reason="needs PyGhidra (uv sync --extra ghidra) and a Ghidra install")


@pytest.fixture(scope="module")
def project_dir(tmp_path_factory) -> Path:
    return tmp_path_factory.mktemp("ghidra-projects")


@pytest.fixture(scope="module", params=list(TARGETS))
def target(request, tmp_path_factory, project_dir):
    """(unstripped Image, stripped path, analyze() result) for one architecture."""
    arch, fmt, name = TARGETS[request.param]
    work = tmp_path_factory.mktemp(request.param)
    orig = build.build_original(TARGET_C, arch, work / name, fmt)
    stripped = build.strip(orig, work / f"stripped-{name}")
    funcs = dc.analyze(stripped, GHIDRA, project_dir=project_dir)
    return binfmt.load(orig), stripped, funcs


@needs_ghidra
def test_finds_all_functions_at_symbol_addresses(target):
    image, _, funcs = target
    expected = {image.functions[n].addr for n in NAMES}
    found = {e for e, f in funcs.items() if not f.is_thunk and not f.is_external}
    assert found == expected, {hex(a) for a in found ^ expected}
    for e in expected:
        f = funcs[e]
        assert f.entry == e
        assert f.body and f.body[0][0] == e
        assert f.c_code.strip(), f"no C for {f.name}: {f.decompile_error}"
        assert f.signature
        assert f.disassembly.splitlines()[0].startswith(f"{e:08x}: ")


@needs_ghidra
def test_call_and_data_references(target):
    image, _, funcs = target
    at = {n: image.functions[n].addr for n in NAMES}
    sc, clamp, bump = funcs[at["scaled_clamp"]], funcs[at["clamp"]], funcs[at["bump"]]
    assert at["clamp"] in [a for a, _ in sc.callees]
    assert at["scaled_clamp"] in [a for a, _ in clamp.callers]
    assert image.symbols["g_counter"] in [a for a, _, _ in bump.data_refs]
    assert bump.callees == []


@needs_ghidra
def test_call_graph_order_puts_callees_first(target):
    image, _, funcs = target
    order = call_graph_order(funcs)
    assert sorted(order) == sorted(funcs)
    assert order.index(image.functions["clamp"].addr) < order.index(image.functions["scaled_clamp"].addr)


@needs_ghidra
def test_second_analyze_reuses_cached_project(target, project_dir, monkeypatch):
    _, stripped, first = target

    def no_reanalysis(*a, **k):
        raise AssertionError("analysis ran again on a cached binary")

    monkeypatch.setattr(dc, "_run_analysis", no_reanalysis)
    entry = min(e for e, f in first.items() if not f.is_thunk)
    again = dc.analyze(stripped, GHIDRA, project_dir=project_dir, only=[entry])
    assert list(again) == [entry]
    assert again[entry].c_code == first[entry].c_code


def _fn(entry: int, callees: list[int]) -> DecompiledFunction:
    return DecompiledFunction(f"f{entry}", entry, [(entry, entry + 4)], "", "", "",
                              [(c, f"f{c}") for c in callees], [], [], [], False, False)


def test_call_graph_order_breaks_cycles_deterministically():
    # 1 -> 2 -> 3 -> 2 (cycle), 1 -> 4, 4 -> 99 (not in the set), 5 self-recursive
    funcs = {1: _fn(1, [2, 4]), 2: _fn(2, [3]), 3: _fn(3, [2]), 4: _fn(4, [99]), 5: _fn(5, [5])}
    order = call_graph_order(funcs)
    assert order == call_graph_order(dict(reversed(list(funcs.items()))))
    assert sorted(order) == [1, 2, 3, 4, 5]
    pos = {e: i for i, e in enumerate(order)}
    assert pos[2] < pos[1] and pos[3] < pos[1] and pos[4] < pos[1]
    assert abs(pos[2] - pos[3]) == 1          # the cycle stays together, lower address first
    assert pos[2] < pos[3]


@needs_ghidra
def test_decompiling_stops_at_the_time_limit(target, project_dir):
    _, stripped, _ = target
    with pytest.raises(dc.AnalysisTimeout, match="DRDOOM_ANALYSIS_MAX_SECONDS"):
        dc.analyze(stripped, GHIDRA, project_dir=project_dir, max_seconds=0)


# -- Ghidra keeps its settings in drdoom's folder, not the user's (spike/launch/FRESH-INSTALL.md item 5) -----


def _fake_ghidra(tmp_path: Path) -> Path:
    install = tmp_path / "ghidra_9.9_PUBLIC"
    (install / "Ghidra").mkdir(parents=True)
    (install / "Ghidra" / "application.properties").write_text("application.version=9.9\n")
    return install


def test_start_ghidra_points_its_settings_at_drdooms_folder(tmp_path, monkeypatch):
    """The JVM gets -Dapplication.settingsdir, and LaunchSupport (a separate java run that pyghidra starts to
    find the JDK, and which writes java_home.save) gets XDG_CONFIG_HOME, both inside drdoom's own folder."""
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    monkeypatch.setenv("XDG_CONFIG_HOME", "/users/own/config")
    seen: dict = {}

    class FakeLauncher:
        def __init__(self, verbose=False, *, install_dir=None):
            seen["install"] = install_dir
            self.vm_args = ["-Dfrom.launch.properties=1"]

        def add_vmargs(self, *args):
            self.vm_args += args

        def start(self):
            seen["vm_args"] = list(self.vm_args)
            seen["xdg"] = os.environ.get("XDG_CONFIG_HOME")
    fake = types.ModuleType("pyghidra")
    fake.started = lambda: False
    fake_launcher = types.ModuleType("pyghidra.launcher")
    fake_launcher.HeadlessPyGhidraLauncher = FakeLauncher
    fake.launcher = fake_launcher
    monkeypatch.setitem(sys.modules, "pyghidra", fake)
    monkeypatch.setitem(sys.modules, "pyghidra.launcher", fake_launcher)
    monkeypatch.setattr(dc, "_started_dir", None)

    install = _fake_ghidra(tmp_path)
    assert dc.start_ghidra(install) == install
    settings = config.ghidra_settings_root()
    assert settings == (tmp_path / "home" / "ghidra-settings").absolute() and settings.is_dir()
    assert seen["install"] == install
    assert f"-Dapplication.settingsdir={settings}" in seen["vm_args"]
    assert "-Dfrom.launch.properties=1" in seen["vm_args"]
    assert seen["xdg"] == str(settings)
    assert os.environ["XDG_CONFIG_HOME"] == "/users/own/config"     # restored after the start


_SETTINGS_PROBE = """
import json, sys
from pathlib import Path
from drdoom import decompile as dc
funcs = dc.analyze(Path(sys.argv[1]), Path(sys.argv[2]), project_dir=Path(sys.argv[3]))
from java.lang import System
from ghidra.framework import Application
print(json.dumps({"n": len(funcs), "prop": str(System.getProperty("application.settingsdir")),
                  "user_settings": str(Application.getUserSettingsDirectory().getAbsolutePath())}))
"""


@needs_ghidra
def test_a_real_decompile_leaves_the_users_ghidra_settings_alone(tmp_path):
    work = tmp_path / "work"
    work.mkdir()
    orig = build.build_original(TARGET_C, X86_64, work / "target.elf", "elf")
    stripped = build.strip(orig, work / "stripped.elf")
    home, projects = tmp_path / "home", tmp_path / "projects"
    env = {k: v for k, v in os.environ.items() if k not in ("XDG_CONFIG_HOME", "GHIDRA_INSTALL_DIR")}
    env["DRDOOM_HOME"] = str(home)
    r = subprocess.run([sys.executable, "-c", _SETTINGS_PROBE, str(stripped), str(GHIDRA), str(projects)],
                       env=env, capture_output=True, text=True, timeout=900,
                       cwd=Path(__file__).resolve().parents[1])
    assert r.returncode == 0, r.stderr[-3000:]
    got = json.loads(r.stdout.strip().splitlines()[-1])
    settings = (home / "ghidra-settings").absolute()
    assert got["n"] > 0 and got["prop"] == str(settings)
    assert Path(got["user_settings"]).resolve().is_relative_to(settings.resolve())
    prefs = list(settings.rglob("preferences"))
    assert prefs and str(projects) in prefs[0].read_text()             # Ghidra wrote its recent projects here
    # ... and not into the user's own Ghidra settings (Java takes user.home from the account, not $HOME).
    real_home = Path(pwd.getpwuid(os.getuid()).pw_dir)
    user_dir = real_home / "Library" / "ghidra" if sys.platform == "darwin" else real_home / ".config" / "ghidra"
    for p in user_dir.glob("*/preferences"):
        assert str(projects) not in p.read_text(errors="replace"), p
    for p in user_dir.glob("*/application.log"):
        assert str(tmp_path) not in p.read_text(errors="replace")[-200_000:], p


SHORT_STRINGS_C = r'''
__attribute__((noinline)) int show(const char *fmt, const char *x) { return fmt[0] + x[0]; }
int report(const char *x) { return show("%s", x); }
const char *pick(int p) { return p == 1 ? "Kitty graphics" : p == 2 ? "iTerm2 inline images" : "none"; }
const char *escaped(int p) { return p ? "a\n\"b\"" : "ok"; }
'''


def test_c_literal_writes_ghidras_escapes():
    assert dc._c_literal("%s") == '"%s"'
    assert dc._c_literal('a\n"b"\\') == '"a\\n\\"b\\"\\\\"'


@needs_ghidra
def test_short_strings_the_c_shows_are_listed(tmp_path):
    """Coverage gap G25 (fresh-code pilot): strings shorter than Ghidra's string search ("%s", "none") are
    left undefined, so they were missing from data_refs and the C could not name them."""
    src = tmp_path / "short.c"
    src.write_text(SHORT_STRINGS_C)
    orig = build.build_original(src, X86_64, tmp_path / "short.elf", "elf")
    stripped = build.strip(orig, tmp_path / "stripped-short.elf")
    funcs = dc.analyze(stripped, GHIDRA, project_dir=tmp_path / "proj")
    img = binfmt.load(orig)
    found = {}
    for name in ("report", "pick", "escaped"):
        f = funcs[img.symbols[name]]
        found[name] = {s for _, s in f.strings}
        listed = {a for a, _, _ in f.data_refs}
        assert {a for a, _ in f.strings} <= listed, (name, f.strings, f.data_refs)
    assert "%s" in found["report"]
    assert {"none", "Kitty graphics", "iTerm2 inline images"} <= found["pick"]
    assert {"ok", 'a\n"b"'} <= found["escaped"]
