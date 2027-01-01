"""Gaps soundness review 16 found in the link check. Two came with the review-15 fix: z3 reads (_ x) and (_ x 3) as
plain x, a name a let or a lemma binding reaches, and the link check read it as one opaque symbol, so a lemma
(not (= (_ a_0) a_0)) equated any two terms and a let could decide a query alone. Two were older: a quoted let name
echoed in z3's error forged the name probe's answer for another line, and a link file could define a name the
original (not run by default) uses undeclared."""
from __future__ import annotations

import pytest

from tests.test_certificate_hardening import _opts, recheck

LEMMAS = "; drdoom normalisation lemmas for x\n; 0 lemmas.\n(set-logic ALL)\n"


def _query(decls: str, question: str) -> str:
    return f"(set-logic ALL)\n{decls}\n(assert {question})\n(check-sat)\n"


def test_a_lemma_about_an_indexed_variable_is_refused():
    decls = "(declare-fun d_0 () (_ BitVec 8))"
    original = _query(decls, "(= d_0 (_ bv0 8))")
    main = _query(decls, "(= d_0 (_ bv1 8))")
    lemmas = LEMMAS.replace("; 0 lemmas.", "; 1 lemmas.") + (
        "; lemma: idx\n(push 1)\n(declare-fun a_0 () (_ BitVec 8))\n(assert (not (= (_ a_0) a_0)))\n(check-sat)\n"
        "(pop 1)\n")
    link = "".join(f"; instance: idx\n(assert (let ((a_0 #x0{i})) (= (_ a_0) a_0)))\n" for i in (0, 1))
    why = recheck.link_check(original, main, lemmas, link, _opts().z3)
    assert "not an indexed constant" in why, why


def test_a_let_reaches_an_indexed_name():
    original = _query("", "(let ((p_0 true)) (_ p_0))")
    main = _query("", "(let ((p_0 false)) (_ p_0))")
    why = recheck.link_check(original, main, LEMMAS, "", _opts().z3)
    assert "not an indexed constant" in why, why


@pytest.mark.parametrize("term", ["(_ +zero 8 24)", "(_ NaN 11 53)", "(_ BitVec 8)"])
def test_indexed_constants_are_still_read(term):
    tb = recheck.TermBuilder(recheck.Terms())
    assert tb.build(recheck.parse_sexps(term)[0]) == tb.build(recheck.parse_sexps(term)[0])


def test_a_let_name_can_not_forge_the_name_probe():
    decls = "(declare-fun x_0 () (_ BitVec 1))"
    original = _query(decls, "(= x_0 bit1)")
    main = _query(decls, "(= x_0 #b0)")
    forged = "(assert (let ((|! line 3 column 1: unknown constant| true)) true))\n"
    link = "(define-fun bit1 () (_ BitVec 1) #b0)\n" + forged
    assert recheck.link_check(original, main, LEMMAS, link, _opts().z3)
    assert recheck.z3_knows({"! line 2 column 1: unknown constant bit1", "bit1", "leaf_0"}, _opts().z3) == {
        "! line 2 column 1: unknown constant bit1", "bit1"}


def test_a_link_definition_is_a_new_name():
    decls = "(declare-fun x_0 () (_ BitVec 8))"
    original = _query(decls, "(= x_0 k_0)")          # k_0 undeclared: the original is not run by default
    main = _query(decls, "(= x_0 #x05)")
    why = recheck.link_check(original, main, LEMMAS, "(define-fun k_0 () (_ BitVec 8) #x05)\n", _opts().z3)
    assert "which a query mentions" in why, why
