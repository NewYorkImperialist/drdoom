"""Ghidra integration: analyze stripped builds of the spike target and check what the LLM will be given.

Skipped unless PyGhidra is installed (`uv sync --extra ghidra`) and a Ghidra install is found the way
`drdoom setup` finds one: $GHIDRA_INSTALL_DIR, then `ghidra_dir` in $DRDOOM_HOME/config.toml, then a Ghidra
that `drdoom setup` downloaded into $DRDOOM_HOME/ghidra.
"""

from __future__ import annotations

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
