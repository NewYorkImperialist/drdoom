"""recheck.py refuses a label used as anything but a label, and a verdict.json whose answers don't fit its verdict.

To z3 and cvc5, (! t :named n) defines n as t; recheck.py's link check drops the annotation and reads n as a free
symbol. A query whose question was (assert (not n)), with a link file defining n as false, was unsat to the solvers
and "followed" from any original to the link: a false PROVEN passed (soundness review 11). DrDoom writes a label
only as (assert (! TERM :named assume_...)) and never mentions it again, so that is all recheck.py accepts.
"""

from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

import pytest

from tests.test_certificate_hardening import _opts, recheck

EXAMPLES = Path(__file__).resolve().parent.parent / "examples"
DECL = "(declare-fun x () (_ BitVec 8))\n"


def _problem(text: str) -> str:
    return recheck.label_problem(recheck.parse_sexps(text))[1]


def test_a_label_written_as_drdoom_writes_it_passes():
    text = DECL + "(set-info :status unsat)\n(assert (! (bvult x #x05) :named assume_A1))\n(assert (= x #x07))\n"
    assert recheck.label_problem(recheck.parse_sexps(text)) == ({"assume_A1"}, "")


@pytest.mark.parametrize("text, why", [
    ("(assert (! (bvult x #x05) :named assume_A1))\n(assert (not assume_A1))\n", "mentioned outside"),
    ("(assert (! (bvult x #x05) :named assume_A1))\n(assert (not |assume_A1|))\n", "mentioned outside"),
    ("(assert (! (bvult x #x05) :named assume_A1))\n(assert (! (= x #x01) :named assume_A1))\n", "given twice"),
    ("(assert (! (bvult x #x05) :named q))\n", "not named assume_"),
    ("(assert (and (! (bvult x #x05) :named assume_A1) true))\n", "annotation"),
    ("(assert (! (! (bvult x #x05) :named assume_A2) :named assume_A1))\n", "annotation"),
    ("(assert (! (bvult x #x05) :pattern (x)))\n", "annotation"),
    ("(define-fun y () Bool (! (bvult x #x05) :named assume_A1))\n", "annotation"),
])
def test_any_other_use_of_a_label_is_refused(text, why):
    assert why in _problem(DECL + text)


def test_the_query_reader_refuses_a_mentioned_label():
    res = recheck.FileResult(Path("q.smt2"), "query", "unsat")
    recheck.scripts_for(DECL + "(assert (! (bvult x #x05) :named assume_A1))\n(assert (not assume_A1))\n"
                        "(check-sat)\n", "query", res)
    assert any("mentioned outside" in p for p in res.problems), res.problems


def test_blocks_may_each_name_a_label_once():
    text = ("(set-logic ALL)\n" + DECL + "; pair 0\n(push 1)\n(assert (! (bvult x #x05) :named assume_A1))\n"
            "(assert (= x #x07))\n(check-sat)\n(pop 1)\n; pair 1\n(push 1)\n"
            "(assert (! (bvult x #x05) :named assume_A1))\n(assert (= x #x08))\n(check-sat)\n(pop 1)\n")
    res = recheck.FileResult(Path("f.pairs.smt2"), "pairs", "unsat")
    recheck.scripts_for(text, "pairs", res)
    assert not [p for p in res.problems if "label" in p], res.problems


def test_a_block_may_not_mention_a_label_of_the_prelude():
    text = ("(set-logic ALL)\n" + DECL +
            "(assert (! (bvult x #x05) :named assume_A1))\n; pair 0\n(push 1)\n(assert (not assume_A1))\n"
            "(check-sat)\n(pop 1)\n")
    res = recheck.FileResult(Path("f.pairs.smt2"), "pairs", "unsat")
    recheck.scripts_for(text, "pairs", res)
    assert any("label" in p for p in res.problems), res.problems


def test_the_link_may_not_define_a_label_of_the_queries():
    query = DECL + "(assert (! (bvult x #x05) :named assume_A1))\n(assert %s)\n(check-sat)\n"
    lemmas = "; drdoom normalisation lemmas for x\n; 0 lemmas.\n(set-logic ALL)\n"
    why = recheck.link_check(query % "(= x #x01)", DECL + "(assert (bvult x #x05))\n(assert (= x #x01))\n(check-sat)\n",
                             lemmas, "(define-fun assume_A1 () Bool false)\n; instance: none\n(assert true)\n",
                             _opts().z3)
    assert "mentions assume_A1" in why, why


def test_review_11s_forged_normalisation_link_is_refused(tmp_path):
    d = tmp_path / "clamp"
    shutil.copytree(EXAMPLES / "clamp", d)

    def question(t):
        return [f for f in recheck.top_level_forms(t) if f.startswith("(assert")][-1]

    main = (d / "clamp.smt2").read_text()
    label = re.findall(r":named (assume_\w+)", main)[0]
    (d / "clamp.smt2").write_text(main.replace(question(main), f"(assert (not {label}))"))
    link = (d / "clamp.link.smt2").read_text()
    i = link.index("(define-fun")
    (d / "clamp.link.smt2").write_text(link[:i] + f"(define-fun {label} () Bool false)\n" + link[i:])
    orig = (d / "clamp.original.smt2").read_text()
    (d / "clamp.original.smt2").write_text(orig.replace(question(orig), "(assert (= in_RDI (_ bv1 64)))"))
    results, mism, _ = recheck.collect([d], _opts())
    bad = {r.path.name: r.problems for r in results if not r.ok}
    assert "clamp.smt2" in bad and any("mentioned outside" in p for p in bad["clamp.smt2"]), bad
    assert "clamp.link.smt2" in bad, bad


def test_a_proven_verdict_over_a_sat_query_is_refused(tmp_path):
    d = tmp_path / "cx"
    shutil.copytree(EXAMPLES / "clamp-counterexample", d)
    doc = json.loads((d / "verdict.json").read_text())
    doc["verdict"] = "PROVEN"
    (d / "verdict.json").write_text(json.dumps(doc))
    results, mism, _ = recheck.collect([d], _opts())
    assert any("says PROVEN but lists" in m for m in mism), mism


def test_a_counterexample_verdict_needs_a_sat_query(tmp_path):
    d = tmp_path / "cx"
    shutil.copytree(EXAMPLES / "clamp-counterexample", d)
    doc = json.loads((d / "verdict.json").read_text())
    doc["files"] = {k: ("unsat" if k.endswith(".smt2") else v) for k, v in doc["files"].items()}
    (d / "verdict.json").write_text(json.dumps(doc))
    results, mism, _ = recheck.collect([d], _opts())
    assert any("says COUNTEREXAMPLE but lists" in m for m in mism), mism


def test_every_shipped_certificate_uses_labels_as_drdoom_writes_them():
    files = sorted(EXAMPLES.rglob("*.smt2"))
    assert files
    for f in files:
        text = f.read_text()
        kind = recheck.kind_of(f, text)
        res = recheck.FileResult(f, kind, "unsat")
        recheck.scripts_for(text, kind, res)
        assert not [p for p in res.problems if "label" in p or "annotation" in p], f
