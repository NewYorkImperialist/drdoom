"""examples/deobf: the checked-in files say what examples/deobf/README.md says, and the demo still works.

test_examples.py re-checks the certificates and queries with z3 (every examples/ folder with a verdict.json, the
deobf ones included). Here: Claude's C is the blind run's C unchanged, the README's claims about the verdicts, then one
live run of DrDoom's pipeline on the wrong opaque-predicate rewrite against a freshly built x86-64 original, as
examples/generate.py runs it, which must land on one of the four trigger values again.
"""

from __future__ import annotations

import importlib.util
import json
import re
import sys
from pathlib import Path

import pytest

DEOBF = Path(__file__).resolve().parent.parent / "examples" / "deobf"
TRIGGERS = {0x3FFFFFFF, 0x40000001, 0xBFFFFFFF, 0xC0000001}     # the a with a * a == 0x80000001 (mod 2^32)
# Claude's name for the function, the blind run's entry address, the scrambled function in source/obfuscated.c
CASES = {"add_or_magic": ("0x2011a0", "opaque"), "check_key": ("0x201250", "check_key"),
         "add32": ("0x201180", "sum_widen"), "clamp_i32": ("0x2011e0", "clamp")}


def verdict(folder: str) -> dict:
    return json.loads((DEOBF / folder / "verdict.json").read_text())


def record(entry: str) -> dict:
    return json.loads((DEOBF / "blind-run" / f"{entry}.json").read_text())


def without_header(text: str) -> str:
    """A source/claude-*.c file without the header comment we added (everything up to its first `*/` line end)."""
    assert text.startswith("/* Written by one Claude run")
    return text.split("*/\n", 1)[1]


def test_each_trigger_value_squares_to_0x80000001():
    assert all(a * a % 2**32 == 0x80000001 for a in TRIGGERS)


@pytest.mark.parametrize("name", CASES)
def test_claudes_c_is_the_blind_runs_c_unchanged(name):
    entry, _ = CASES[name]
    rec = record(entry)
    assert rec["name"] == name and rec["submission"] == 1
    assert without_header((DEOBF / "source" / f"claude-{name}.c").read_text()) == rec["c_source"]
    assert (DEOBF / "source" / f"claude-{name}.notes.txt").read_text() == rec["notes"].rstrip() + "\n"
    # The pipeline folder checked that same C (after the pipeline's one-line drdoom comment).
    saved = (DEOBF / f"{name}-claude-x86_64" / f"{name}.c").read_text().split("\n", 1)[1]
    assert saved == (DEOBF / "source" / f"claude-{name}.c").read_text()
    assert verdict(f"{name}-claude-x86_64")["prototype"] == rec["prototype"]


def test_claudes_opaque_c_lists_exactly_the_four_values():
    text = without_header((DEOBF / "source" / "claude-add_or_magic.c").read_text())
    assert {int(v, 16) for v in re.findall(r"a == (0x[0-9a-f]+)u", text)} == TRIGGERS


def test_the_blind_run_records():
    # What the README says the blind run gave: three PROVEN, a false COUNTEREXAMPLE for the clamp (G18), TESTED for
    # the hidden multiply.
    got = {e: record(e)["verdict"] for e in ("0x201180", "0x2011a0", "0x2011e0", "0x201250", "0x201290")}
    assert got == {"0x201180": "PROVEN", "0x2011a0": "PROVEN", "0x2011e0": "COUNTEREXAMPLE", "0x201250": "PROVEN",
                   "0x201290": "TESTED"}
    clamp = record("0x2011e0")
    assert "tail call" in clamp["detail"]
    mul = record("0x201290")
    assert "UNKNOWN" in mul["detail"] and "a * b" in mul["c_source"]


@pytest.mark.parametrize("name", CASES)
def test_claudes_c_is_proven_and_the_wrong_rewrite_is_caught(name):
    _, func = CASES[name]
    good, bad = verdict(f"{name}-claude-x86_64"), verdict(f"{name}-wrong-x86_64")
    assert good["function"] == bad["function"] == func and good["name"] == bad["name"] == name
    assert good["source"] == bad["source"] == "examples/deobf/source/obfuscated.c"
    assert good["verdict"] == "PROVEN" and good["fuzz"]["failure"] is None
    assert bad["verdict"] == "COUNTEREXAMPLE" and bad["replay"] and bad["replay_conclusive"] is True


def test_opaque_counterexample_is_a_trigger_value_and_random_testing_missed_it():
    doc = verdict("add_or_magic-wrong-x86_64")
    a = int(re.search(r"\((0x[0-9a-f]+)\)$", doc["counterexample"]["arguments"][0]).group(1), 16)
    assert a in TRIGGERS
    rt = doc["random_testing"]
    assert rt["failure"] is None and rt["runs"] == rt["conclusive"] == 2000 and not rt["inconclusive"]


def test_random_testing_found_the_other_wrong_rewrites():
    for name in ("check_key", "add32", "clamp_i32"):
        assert verdict(f"{name}-wrong-x86_64")["random_testing"]["failure"], name


def _generate():
    """examples/generate.py as a module (registered first: its dataclass needs to find its own module)."""
    name = "examples_generate"
    if name not in sys.modules:
        spec = importlib.util.spec_from_file_location(name, DEOBF.parent / "generate.py")
        sys.modules[name] = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(sys.modules[name])
    return sys.modules[name]


def test_pipeline_finds_a_trigger_value_against_a_fresh_build(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    gen = _generate()
    (ex,) = [e for e in gen.EXAMPLES if e.directory == "deobf/add_or_magic-wrong-x86_64"]
    images = gen.build_originals([ex], tmp_path)
    rep, proof = gen._run_pipeline(ex, images[(ex.source, ex.target)], tmp_path / "out")
    assert rep.verdict == "COUNTEREXAMPLE" and rep.counterexample["replayed"]
    assert proof.res.counterexample.regs["RDI"] & 0xFFFFFFFF in TRIGGERS
