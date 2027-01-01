"""Ways recheck.py accepted a false claim, found by soundness review 13 (all older than the review-12 fixes).

1. A report.json naming a *.original.smt2 as its certificate got PROVEN with no solver run: originals are skipped
   without --originals, so the certificate's question was never asked.
2. A define-sort of a built-in name (RoundingMode, declared first as a function of the same name) let the link's
   sort check read the built-in 5-value sort, so a lemma true only of that sort stood for 8-bit values. Queries,
   the pairs prelude and the link file may now declare or define no sort at all.
3. A constant declared twice at two widths is two constants to a solver and one name to the checks here: a name
   declared twice in one script, query or link file is refused.
4. A folder holding both report.json and verdict.json had the verdict.json ignored: that is now a mismatch.
"""

from __future__ import annotations

import json
import shutil
from pathlib import Path

from tests.test_certificate_hardening import _opts, recheck

EXAMPLES = Path(__file__).resolve().parent.parent / "examples"
LEMMAS = "; drdoom normalisation lemmas for x\n; 0 lemmas.\n(set-logic ALL)\n"


def test_an_original_is_not_a_certificate(tmp_path):
    d = tmp_path / "orig"
    d.mkdir()
    shutil.copy(EXAMPLES / "clamp" / "clamp.original.smt2", d)
    res = recheck.check_set(d / "clamp.original.smt2", _opts())
    assert any("not a certificate query" in p for r in res for p in r.problems), [r.problems for r in res]


def test_a_block_file_is_not_a_certificate():
    res = recheck.check_set(EXAMPLES / "clamp" / "clamp.lemmas.smt2", _opts())
    assert any("not a certificate query" in p for r in res for p in r.problems), [r.problems for r in res]


def test_queries_may_not_declare_sorts():
    text = "(set-logic QF_BV)\n(define-sort S () (_ BitVec 8))\n(declare-fun a () S)\n(assert (= a a))\n(check-sat)\n"
    _, problems = recheck.vet_forms(text, recheck.QUERY_COMMANDS, "query")
    assert any("define-sort" in p for p in problems), problems
    why = recheck.link_check(text, text, LEMMAS, "", _opts().z3)
    assert "declares or defines a sort" in why, why


def test_a_name_declared_twice_is_refused():
    query = "(set-logic QF_BV)\n(declare-fun g () (_ BitVec 1))\n(declare-fun g () (_ BitVec 8))\n(assert (= g g))\n" \
            "(check-sat)\n"
    assert recheck.labels_in(query) == ["g is declared twice"]
    why = recheck.link_check(query, query, LEMMAS, "", _opts().z3)
    assert "declares g twice" in why, why
    once = query.replace("(declare-fun g () (_ BitVec 1))\n", "")
    assert recheck.link_check(once, once, LEMMAS, "", _opts().z3) == ""
    assert recheck.labels_in(once) == []


def test_both_report_and_verdict_json_is_a_mismatch(tmp_path):
    d = tmp_path / "clamp"
    shutil.copytree(EXAMPLES / "clamp", d)
    (d / "report.json").write_text(json.dumps({"functions": [], "counts": {}}))
    _, mism, _ = recheck.collect([d], _opts())
    assert any("holds both report.json and verdict.json" in m for m in mism), mism
