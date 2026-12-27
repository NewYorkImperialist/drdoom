"""The prebuilt certificates in examples/ still re-check with z3, so the folder can't rot.

Each file is run as a whole SMT-LIB script through z3's own command interpreter (the same thing
`z3 <file>` does), in a fresh context. Regenerate the folder with `uv run python examples/generate.py`.
"""

from __future__ import annotations

import json
from pathlib import Path

import pytest
import z3

EXAMPLES = Path(__file__).resolve().parent.parent / "examples"
# Every folder with a verdict.json, nested ones too (examples/backdoor/honest-x86_64 and the like).
DIRS = sorted(p.parent for p in EXAMPLES.rglob("verdict.json"))


def z3_answers(path: Path, timeout_ms: int | None = None) -> list[str]:
    """What `z3 <path>` prints, one entry per (check-sat)."""
    ctx = z3.Context()
    text = path.read_text()
    if timeout_ms is not None:
        text = f"(set-option :timeout {timeout_ms})\n" + text
    out = z3.Z3_eval_smtlib2_string(ctx.ref(), text)
    if timeout_ms is not None:
        # z3 keeps (set-option :timeout) as a global parameter, so it would also cut short every later file's
        # check in this process (new contexts included): set it back to z3's default (no timeout).
        z3.set_param("timeout", 4294967295)
    return [ln.strip() for ln in out.splitlines() if ln.strip() in ("sat", "unsat", "unknown")]


def test_examples_exist():
    assert len(DIRS) >= 3
    verdicts = {json.loads((d / "verdict.json").read_text())["verdict"] for d in DIRS}
    assert {"PROVEN", "BOUNDED", "COUNTEREXAMPLE"} <= verdicts


@pytest.mark.parametrize("d", DIRS, ids=[d.relative_to(EXAMPLES).as_posix() for d in DIRS])
def test_example_rechecks(d: Path):
    doc = json.loads((d / "verdict.json").read_text())
    for name in doc["files"]:
        assert (d / name).is_file(), f"{d.name}: verdict.json lists {name}, which is missing"
    stem = doc.get("name", doc["function"])     # the recovered C's name, when it differs (examples/deobf)
    if doc["verdict"] == "COUNTEREXAMPLE":
        assert z3_answers(d / f"{stem}.query.smt2") == ["sat"]
        assert doc["replay"], "a counterexample example must replay"
        return
    assert doc["verdict"] in ("PROVEN", "PROVEN_ASSUMING", "BOUNDED", "BOUNDED_ASSUMING")
    assert z3_answers(d / f"{stem}.smt2") == ["unsat"]
    lemmas = d / f"{stem}.lemmas.smt2"
    if lemmas.exists():
        answers = z3_answers(lemmas)
        assert answers and set(answers) == {"unsat"}, sorted(set(answers))
    original = d / f"{stem}.original.smt2"
    if original.exists():
        # The un-normalised query can take minutes (that is why the normaliser exists): it must never
        # come back sat, but "unknown" after a short timeout is fine here.
        assert z3_answers(original, timeout_ms=2000) in (["unsat"], ["unknown"])
