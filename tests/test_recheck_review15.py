"""Gaps soundness review 15 found in the link check, all older than the review-14 fixes: the link check read a
name one way and z3 another. A link file defined a theory constant (RTZ as RNE, z3's bit1 as #b0); the queries
declared z3's bit1 as their own while a lemma proved a fact about the built-in one; a let renamed the name inside
an indexed identifier such as (_ +zero 8 24), which no solver does. Each let a false PROVEN through."""
from __future__ import annotations

from tests.test_certificate_hardening import _opts, recheck

LEMMAS = "; drdoom normalisation lemmas for x\n; 0 lemmas.\n(set-logic ALL)\n"


def _query(decls: str, question: str) -> str:
    return f"(set-logic ALL)\n{decls}\n(assert {question})\n(check-sat)\n"


def test_a_link_file_may_not_redefine_a_theory_constant():
    decls = "(declare-fun a_0 () (_ FloatingPoint 8 24))\n(declare-fun b_0 () (_ FloatingPoint 8 24))"
    original = _query(decls, "(not (fp.eq (fp.add RNE a_0 b_0) (fp.add RTZ a_0 b_0)))")   # sat
    main = _query(decls, "(not (fp.eq (fp.add RNE a_0 b_0) (fp.add RNE a_0 b_0)))")       # unsat
    why = recheck.link_check(original, main, LEMMAS, "(define-fun RTZ () RoundingMode RNE)\n", _opts().z3)
    assert why, "a link redefining RTZ passed"


def test_a_link_file_may_not_define_z3s_bit1():
    decls = "(declare-fun x_0 () (_ BitVec 1))"
    original = _query(decls, "(and (= x_0 #b0) (not (= x_0 #b1)))")                        # sat
    main = _query(decls, "(and (= x_0 bit1) (not (= x_0 #b1)))")                           # unsat to z3
    why = recheck.link_check(original, main, LEMMAS, "(define-fun bit1 () (_ BitVec 1) #b0)\n", _opts().z3)
    assert "z3 already knows" in why or "which a query mentions" in why, why


def test_the_queries_may_not_declare_a_name_z3_knows():
    decls = "(declare-fun x_0 () (_ BitVec 1))\n(declare-fun bit1 () (_ BitVec 1))"
    original = _query(decls, "(and (= x_0 bit1) (not (= x_0 #b1)))")                       # sat
    main = _query(decls, "(and (= x_0 #b1) (not (= x_0 #b1)))")                            # unsat
    lemmas = LEMMAS + "; lemma: bit\n(push 1)\n(assert (not (= bit1 #b1)))\n(check-sat)\n(pop 1)\n"
    link = "; instance: bit\n(assert (= bit1 #b1))\n"
    why = recheck.link_check(original, main, lemmas, link, _opts().z3)
    assert "bit1, a name z3 already knows" in why, why


def test_a_let_does_not_rename_an_indexed_identifier():
    decls = "(declare-fun f_0 () (_ FloatingPoint 8 24))"
    # To z3 the let binds a Bool nobody uses; (_ +zero 8 24) stays the float. The link check read the two
    # identifiers as one term with the bound name inside, so the renamed one "followed".
    original = _query(decls, "(let ((p_0 true)) (and p_0 (= f_0 (_ -zero 8 24))))")
    main = _query(decls, "(let ((p_0 true)) (and p_0 (= f_0 (_ +zero 8 24))))")
    tb = recheck.TermBuilder(recheck.Terms())
    plus, minus = (tb.build(recheck.parse_sexps(f"(_ {z}zero 8 24)")[0], {"+zero": 1, "-zero": 1})
                   for z in "+-")
    assert plus != minus
    assert recheck.link_check(original, main, LEMMAS, "", _opts().z3)
    let_bound = _query(decls, "(let ((+zero true)) (= f_0 (_ +zero 8 24)))")
    assert "z3 already knows" in recheck.link_check(let_bound, let_bound, LEMMAS, "", _opts().z3)


def test_drdoom_names_are_not_known_to_z3():
    names = {"leaf_0", "drdoom_leaf_14", "a!1", "?x5", "$x7", "x27", "in_a", "ftfloor_24", "m3"}
    assert recheck.z3_knows(names, _opts().z3) == set()
    assert recheck.z3_knows({"RNE", "bit1", "true", "bv2nat", "leaf_0"}, _opts().z3) == {"RNE", "bit1", "true",
                                                                                          "bv2nat"}
