"""Three ways recheck.py accepted a false claim, found by soundness review 12 (all older than the label rule).

1. The pairs link is a script spliced from the assertions' text: an assertion with a comment in it, (assert true ;c
   then a newline and ')', hid the next block's text joined after it, so two unsat blocks "covered" any query.
2. The normalisation link compares declarations by their text, which names a sort: (define-sort S () (_ BitVec 8))
   in the original and (_ BitVec 1) in the rewritten query let a fact true of 1-bit values stand for 8-bit ones.
3. A verdict.json that lists no files had its certificates checked as loose files, with no claim tied to a header.
"""

from __future__ import annotations

import json
import shutil
from pathlib import Path

from tests.test_certificate_hardening import _opts, recheck

EXAMPLES = Path(__file__).resolve().parent.parent / "examples"


def test_forms_come_without_their_comments():
    forms = recheck.top_level_forms("; head\n(assert true ;c\n)\n(assert (and false ; x\n true))\n")
    assert forms == ["(assert true  \n)", "(assert (and false  \n true))"]
    assert recheck.top_level_forms('(assert (= |a;b| x)) ; tail') == ['(assert (= |a;b| x))']


def test_a_commented_pair_block_does_not_cover_the_query():
    decl = "(declare-fun x () (_ BitVec 8))\n"
    main = "(set-logic QF_BV)\n" + decl + "(assert (= x #x01))\n(check-sat)\n"
    pairs = ("(set-logic QF_BV)\n" + decl + "; pair 0\n(push 1)\n(assert true ;c\n)\n(assert false)\n(check-sat)\n"
             "(pop 1)\n; pair 1\n(push 1)\n(assert (and false\n true))\n(check-sat)\n(pop 1)\n")
    script, problem = recheck.pairs_link_script(main, pairs)
    assert not problem and ";" not in script
    assert recheck.pairs_link(_opts().z3, 30, main, pairs), "two unsat blocks shown to cover a sat query"


def test_the_queries_must_give_their_sorts_alike():
    query = "(define-sort S () (_ BitVec %d))\n(declare-fun a_0 () S)\n(declare-fun b_0 () S)\n(declare-fun c_0 () S)\n" \
            "(assert (distinct a_0 b_0 c_0))\n(check-sat)\n"
    lemmas = "; drdoom normalisation lemmas for x\n; 0 lemmas.\n(set-logic ALL)\n"
    why = recheck.link_check(query % 8, query % 1, lemmas, "; instance: none\n(assert true)\n", _opts().z3)
    assert "declares or defines a sort" in why, why
    plain = query.split("\n", 1)[1].replace(" S)", " (_ BitVec 8))")
    assert recheck.link_check(plain, plain, lemmas, "", _opts().z3) == ""


def test_a_verdict_json_must_list_the_folders_certificates(tmp_path):
    d = tmp_path / "clamp"
    shutil.copytree(EXAMPLES / "clamp", d)
    doc = json.loads((d / "verdict.json").read_text())
    doc["files"] = {k: v for k, v in doc["files"].items() if not k.endswith(".smt2")}
    (d / "verdict.json").write_text(json.dumps(doc))
    _, mism, _ = recheck.collect([d], _opts())
    assert any("lists no main certificate" in m for m in mism), mism
    assert any("does not list clamp.smt2" in m for m in mism), mism


def test_a_certificate_left_out_of_verdict_json_is_a_mismatch(tmp_path):
    d = tmp_path / "clamp"
    shutil.copytree(EXAMPLES / "clamp", d)
    shutil.copy(d / "clamp.smt2", d / "extra.smt2")
    _, mism, _ = recheck.collect([d], _opts())
    assert any("does not list extra.smt2" in m for m in mism), mism
