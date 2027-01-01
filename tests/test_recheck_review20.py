"""Soundness review 20 of the certificate checker: z3 reads a let with more than one body, (let () A B), as its
last body, while the link check read the first, and cvc5 can't read it, so it was excused as unreadable: a query
whose question was changed after the fact, or a false lemma, passed with exit 0. A let must now be
(let ((name term) ...) body), at least one binding, distinct names."""
from __future__ import annotations

import pytest

from tests.test_certificate_hardening import _opts, recheck

BAD = {
    "two_bodies": "(let ((?x1 true)) (= ?x1 true) false)",
    "no_binding": "(let () false)",
    "no_binding_two_bodies": "(let () true false)",
    "repeated_name": "(let ((?x1 true) (?x1 false)) ?x1)",
    "long_binding": "(let ((?x1 true false)) ?x1)",
    "no_body": "(let ((?x1 true)))",
}


@pytest.mark.parametrize("case", sorted(BAD))
def test_a_let_of_another_shape_is_refused(case):
    assert any("not (let" in p for p in recheck.binder_problems(recheck.parse_sexps(f"(assert {BAD[case]})")))
    with pytest.raises(ValueError):
        recheck.TermBuilder(recheck.Terms()).build(recheck.parse_sexps(BAD[case])[0])


def test_a_query_with_a_two_body_let_is_refused(tmp_path):
    q = tmp_path / "f.smt2"
    q.write_text("(set-logic ALL)\n(declare-fun v_1 () (_ BitVec 8))\n"
                 "(assert (let ((?x1 (distinct v_1 v_1))) ?x1 false))\n(check-sat)\n")
    res = recheck.check_file(q, _opts(), kind="query")
    assert any("not (let" in p for p in res.problems), res.problems


def test_the_let_shape_drdoom_writes_is_read():
    e = recheck.parse_sexps("(let ((?x1 #b1) ($x2 #b0)) (let ((a!3 (bvor ?x1 $x2))) a!3))")[0]
    assert recheck.binder_problems([e]) == []
    tb = recheck.TermBuilder(recheck.Terms())
    assert tb.build(e) == tb.build(recheck.parse_sexps("(bvor #b1 #b0)")[0])
