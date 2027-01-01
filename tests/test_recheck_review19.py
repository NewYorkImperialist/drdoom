"""Older gaps soundness review 19 found (main had them). A script a solver runs could bind a name z3 reads otherwise
at another use, and z3's probe for names it knows missed some (a let of `divisible`: (_ divisible 3) then reads the
binding), and never saw names a quantifier or lambda binds; with a z3-only operator beside it cvc5 could not read
the file and z3's unsat passed a sat query. Now only the let names z3's printer writes are allowed, and no
quantifier, lambda or match term. And a cvc5 timeout on a block it read was excused when another block was
unreadable."""
from __future__ import annotations

import pytest

from tests.test_certificate_hardening import _opts, recheck

A = "(Array (_ BitVec 1) (_ BitVec 1))"
Z = "(= (fp.to_ieee_bv ((_ to_fp 8 24) #x00000000)) #x00000000)"
TERMS = {
    "divisible": "(let ((divisible ((as const (Array Int Bool)) false))) ((_ divisible 3) 6))",
    "exists": f"(exists ((extract {A})) (and (= extract ((as const {A}) #b1)) (= ((_ extract 0 0) #b0) #b0)))",
    "lambda": f"(select (lambda ((extract {A})) (= ((_ extract 0 0) #b0) #b0)) ((as const {A}) #b1))",
    "plain_let": "(let ((v #b1)) (= v #b1))",
}


@pytest.mark.parametrize("case", sorted(TERMS))
def test_a_binding_drdoom_does_not_write_is_refused(tmp_path, case):
    q = tmp_path / "f.smt2"
    q.write_text(f"(set-logic ALL)\n(assert (and {Z} {TERMS[case]}))\n(check-sat)\n")
    res = recheck.check_file(q, _opts(), kind="query")
    assert any("does not write" in p for p in res.problems), res.problems


def test_the_printer_let_names_are_allowed():
    forms = recheck.parse_sexps("(assert (let (($x1 true) (?x2 false) (a!3 true)) (or $x1 ?x2 a!3)))")
    assert recheck.binder_problems(forms) == []


def test_a_cvc5_timeout_is_not_excused_by_an_unreadable_block():
    res = recheck.FileResult(recheck.Path("f.lemmas.smt2"), "lemmas", "unsat")
    res.checks.append(recheck.Check("z3", blocks=[("a", "unsat", 0.0), ("b", "unsat", 0.0)]))
    res.checks.append(recheck.Check("cvc5", blocks=[("a", "timeout", 0.0), ("b", "unreadable", 0.0)],
                                    unreadable="Symbol 'fp.to_ieee_bv' not declared"))
    recheck.judge(res)
    assert not res.ok, res.notes
