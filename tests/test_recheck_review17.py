"""A gap soundness review 17 found in the link check (main had it too): z3 applies a value of array sort, a select,
and there it honours a let, a lemma's variable or a definition, while the link check read what is applied as raw
text. So (let ((f_0 A1)) (f_0 #b0)) and (let ((f_0 A0)) (f_0 #b0)) passed as one term, and a false PROVEN went
through with exit 0; the same through ((_ f_0) #b0), a let shadowing a declared function, and a lemma's variable."""
from __future__ import annotations

import pytest

from tests.test_certificate_hardening import _opts, recheck

LEMMAS = "; drdoom normalisation lemmas for x\n; 0 lemmas.\n(set-logic ALL)\n"
A = "(Array (_ BitVec 1) (_ BitVec 1))"


def _query(decls: str, question: str) -> str:
    return f"(set-logic ALL)\n{decls}\n(assert {question})\n(check-sat)\n"


def _const(v: str) -> str:
    return f"((as const {A}) {v})"


@pytest.mark.parametrize("head", ["f_0", "(_ f_0)", "(_ f_0 3)"])
def test_a_let_bound_array_applied_is_refused(head):
    original = _query("", f"(let ((f_0 {_const('#b1')})) (= ({head} #b0) #b1))")
    main = _query("", f"(let ((f_0 {_const('#b0')})) (= ({head} #b0) #b1))")
    why = recheck.link_check(original, main, LEMMAS, "", _opts().z3)
    assert "is applied" in why, why


def test_a_let_shadowing_a_declared_function_is_refused():
    decls = "(declare-fun drdoom_f ((_ BitVec 1)) (_ BitVec 1))"
    original = _query(decls, f"(let ((drdoom_f {_const('#b1')})) (= (drdoom_f #b0) #b1))")
    main = _query(decls, f"(let ((drdoom_f {_const('#b0')})) (= (drdoom_f #b0) #b1))")
    why = recheck.link_check(original, main, LEMMAS, "", _opts().z3)
    assert "is applied" in why, why


def test_a_lemma_variable_applied_is_refused():
    decls = f"(declare-fun a_0 () {A})"
    original = _query(decls, "(not (= (a_0 #b0) #b1))")
    main = _query(decls, "false")
    lemmas = LEMMAS.replace("; 0 lemmas.", "; 1 lemmas.") + (
        f"; lemma: arr\n(push 1)\n(declare-fun a_0 () {A})\n"
        f"(assert (not (=> (= a_0 {_const('#b1')}) (= (a_0 #b0) #b1))))\n(check-sat)\n(pop 1)\n")
    link = f"; instance: arr\n(assert (let ((a_0 {_const('#b1')})) (=> (= a_0 {_const('#b1')}) (= (a_0 #b0) #b1))))\n"
    why = recheck.link_check(original, main, lemmas, link, _opts().z3)
    assert "is applied" in why, why


@pytest.mark.parametrize("head", ["(as store (Array Bool Bool))", "(let () f_0)", "(! f_0 :a b)", "(ite true f_0 f_0)"])
def test_an_applied_term_must_be_an_operator(head):
    tb = recheck.TermBuilder(recheck.Terms())
    with pytest.raises(ValueError, match="is applied"):
        tb.build(recheck.parse_sexps(f"({head} #b0)")[0])


@pytest.mark.parametrize("term", ["((_ extract 7 0) x_0)", "((_ zero_extend 8) x_0)", "((_ to_fp 11 53) RNE x_0)",
                                  "(bvadd x_0 #x01)", "((as const (Array Bool Bool)) false)"])
def test_operators_are_still_read(term):
    tb = recheck.TermBuilder(recheck.Terms())
    assert tb.build(recheck.parse_sexps(term)[0]) == tb.build(recheck.parse_sexps(term)[0])
