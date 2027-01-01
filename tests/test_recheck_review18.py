"""Two older gaps soundness review 18 found (main had both). A name z3 already knows, let-bound in a script a solver
runs (not a link file), let z3 read another use as the binding: (let ((extract ARRAY)) ((_ extract 0 0) x)) is a
select to z3, a real extract to cvc5, and a query that is sat passed on z3's unsat while cvc5 could not read the file.
And one block cvc5 could not read excused cvc5's sat on another block of the same file."""
from __future__ import annotations

from tests.test_certificate_hardening import _opts, recheck

A = "(Array (_ BitVec 1) (_ BitVec 1))"


def test_a_let_bound_theory_name_in_a_query_is_refused(tmp_path):
    q = tmp_path / "f.smt2"
    q.write_text("(set-logic ALL)\n(declare-fun x_0 () (_ BitVec 1))\n"
                 f"(assert (let ((extract ((as const {A}) #b1))) (= ((_ extract 0 0) #b0) #b0)))\n(check-sat)\n")
    res = recheck.check_file(q, _opts(), kind="query")
    assert any("a name z3 already knows" in p for p in res.problems), res.problems


def test_a_contrary_cvc5_answer_is_not_excused_by_an_unreadable_block():
    res = recheck.FileResult(recheck.Path("f.lemmas.smt2"), "lemmas", "unsat")
    res.checks.append(recheck.Check("z3", blocks=[("a", "unsat", 0.0), ("b", "unsat", 0.0)]))
    res.checks.append(recheck.Check("cvc5", blocks=[("a", "sat", 0.0), ("b", "unreadable", 0.0)],
                                    unreadable="Symbol 'fp.to_ieee_bv' not declared"))
    recheck.judge(res)
    assert not res.ok, res.notes


def test_an_unreadable_file_alone_is_still_excused():
    res = recheck.FileResult(recheck.Path("f.smt2"), "query", "unsat")
    res.checks.append(recheck.Check("z3", blocks=[("query", "unsat", 0.0)]))
    res.checks.append(recheck.Check("cvc5", blocks=[("query", "unreadable", 0.0)],
                                    unreadable="Symbol 'fp.to_ieee_bv' not declared"))
    recheck.judge(res)
    assert res.ok, res.problems
