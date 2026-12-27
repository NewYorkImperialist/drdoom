"""examples/patchdiff: the checked-in files say what examples/patchdiff/README.md says, and the demo still works.

test_examples.py re-checks the certificates and queries with z3 (every examples/ folder with a verdict.json, these
included). Here: the sources are the two cJSON releases, the C each check used is the 1.7.17 text of the function,
the verdicts are the ones the README describes, and one live run of DrDoom's pipeline on a freshly built 1.7.18
x86-64 binary finds valuestring = NULL again.
"""

from __future__ import annotations

import difflib
import importlib.util
import json
import sys
from pathlib import Path

import pytest

EXAMPLES = Path(__file__).resolve().parent.parent / "examples"
PATCHDIFF = EXAMPLES / "patchdiff"
ARCHES = ("x86_64", "arm64")
CHANGED = "cJSON_SetValuestring"


def _module(name: str, path: Path):
    """examples/generate.py as a module (registered first: its dataclass needs to find its own module)."""
    if name not in sys.modules:
        spec = importlib.util.spec_from_file_location(name, path)
        sys.modules[name] = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(sys.modules[name])
    return sys.modules[name]


def cjson():
    """examples/patchdiff/cjson.py, imported as generate.py imports it."""
    if str(EXAMPLES) not in sys.path:
        sys.path.insert(0, str(EXAMPLES))
    return importlib.import_module("patchdiff.cjson")


def verdict(arch: str, name: str) -> dict:
    return json.loads((PATCHDIFF / arch / name / "verdict.json").read_text())


def folders() -> list[tuple[str, str]]:
    return [(a, f.name) for a in ARCHES for f in cjson().FUNCTIONS]


def test_sources_differ_by_the_release_and_keep_their_licence():
    old, new = (PATCHDIFF / "source" / "cjson-1.7.17"), (PATCHDIFF / "source" / "cjson-1.7.18")
    for d in (old, new):
        assert "Permission is hereby granted, free of charge" in (d / "LICENSE").read_text()
    h = [ln for ln in difflib.ndiff((old / "cJSON.h").read_text().splitlines(), (new / "cJSON.h").read_text()
                                    .splitlines()) if ln[:2] in ("- ", "+ ")]
    assert h == ["- #define CJSON_VERSION_PATCH 17", "+ #define CJSON_VERSION_PATCH 18"]
    # The fix for CVE-2024-31755 (upstream commit 7e4d5dab, pull request #840).
    c = cjson()
    assert "if (object->valuestring == NULL)\n" in c.function_text("1.7.17", CHANGED)
    assert "if (object->valuestring == NULL || valuestring == NULL)\n" in c.function_text("1.7.18", CHANGED)


def test_only_the_changed_function_changed_source():
    c = cjson()
    for f in c.FUNCTIONS:
        same = c.function_text("1.7.17", f.name) == c.function_text("1.7.18", f.name)
        assert same != f.changed, f.name


@pytest.mark.parametrize("arch,name", folders())
def test_recovered_c_is_the_1717_function(arch, name):
    c = cjson()
    saved = (PATCHDIFF / arch / name / f"{name}.c").read_text().split("\n", 1)[1]   # after drdoom's comment
    assert saved == c.recovered_c(name)
    assert saved.endswith(c.function_text("1.7.17", name))
    doc = verdict(arch, name)
    assert doc["source"] == "examples/patchdiff/source/cjson-1.7.18"


@pytest.mark.parametrize("arch,name", [(a, n) for a, n in folders() if n != CHANGED])
def test_unchanged_functions_are_proven(arch, name):
    doc = verdict(arch, name)
    assert doc["verdict"] == "PROVEN" and doc["shown"] == "PROVEN"
    assert doc["fuzz"]["failure"] is None and doc["fuzz"]["runs"] == 200


@pytest.mark.parametrize("arch", ARCHES)
def test_changed_function_counterexample_is_valuestring_null(arch):
    doc = verdict(arch, CHANGED)
    assert doc["verdict"] == "COUNTEREXAMPLE"
    assert doc["counterexample"]["arguments"][1].endswith("(0x0)"), doc["counterexample"]["arguments"]
    assert doc["replay_conclusive"] is True
    # The 1.7.18 machine code makes no call; the 1.7.17 source calls strlen first (on NULL).
    assert any(r.startswith("calls: original [], recovered [") for r in doc["replay"]), doc["replay"]


def test_random_testing_results_are_the_ones_the_readme_gives():
    # arm64: the NULL input (the 1.7.18 code makes no call, the 1.7.17 source calls strlen), at run 198. x86-64: a
    # difference at run 2 where both versions make the same calls, in an argument register (README: "What random
    # testing said").
    arm = verdict("arm64", CHANGED)["random_testing"]
    assert arm["runs"] == 198 and any(f.startswith("calls: original [], recovered [") for f in arm["failure"])
    x86 = verdict("x86_64", CHANGED)["random_testing"]
    assert x86["runs"] == 2 and len(x86["failure"]) == 1 and x86["failure"][0].startswith("calls: original [(")


def test_pipeline_finds_valuestring_null_in_a_fresh_build(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    gen = _module("examples_generate", EXAMPLES / "generate.py")
    (ex,) = [e for e in gen.EXAMPLES if e.directory == f"patchdiff/x86_64/{CHANGED}"]
    images = gen.build_originals([ex], tmp_path)
    rep, proof = gen._run_pipeline(ex, images[(ex.source, ex.target)], tmp_path / "out")
    assert rep.verdict == "COUNTEREXAMPLE" and rep.counterexample["replayed"]
    assert proof.res.counterexample.regs["RSI"] == 0
