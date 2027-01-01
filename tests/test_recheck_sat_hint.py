"""recheck.py: a query claimed sat that cvc5 cannot decide in time on its own is asked again with its
constants pinned to z3's values (confirm_sat_with_z3_values). Pinning only adds assertions, so cvc5's sat
still shows by itself that the query is sat: wrong values from z3 must leave the row failed.
"""

from __future__ import annotations

from pathlib import Path

import pytest

from tests.test_certificate_hardening import _opts, recheck

pytestmark = pytest.mark.skipif(not recheck.cvc5_available(), reason="needs the cvc5 Python package")

QUERY = ("(set-logic QF_ABV)\n(declare-const x (_ BitVec 8))\n(declare-const m (Array (_ BitVec 8) (_ BitVec 8)))\n"
         "(assert (! (bvugt x #x04) :named assume_low))\n(assert (= (select m x) #x2a))\n(assert (= x #x05))\n"
         "(check-sat)\n")


def _row(checks):
    res = recheck.FileResult(Path("f.smt2"), "query", "sat")
    for solver, answer in checks:
        c = recheck.Check(solver)
        c.blocks.append(("query", answer, 1.0))
        res.checks.append(c)
    return res


def test_z3_values_are_the_declared_constants_only():
    values = recheck.z3_values(_opts().z3, QUERY, 30)
    assert set(values) == {"x", "m"}            # not the :named label assume_low
    assert values["x"] == "#x05"


def test_a_timed_out_cvc5_row_is_confirmed_with_z3s_values():
    res = _row([("z3", "sat"), ("cvc5", "timeout")])
    recheck.confirm_sat_with_z3_values(res, ("query", QUERY), _opts())
    assert res.checks[1].all_are("sat") and any("pinned to z3's values" in n for n in res.notes)
    recheck.judge(res)
    assert res.ok


def test_wrong_values_from_z3_are_not_trusted(monkeypatch):
    """cvc5 checks the pinned query itself: values that don't satisfy it leave the row as it was."""
    monkeypatch.setattr(recheck, "z3_values", lambda z3, script, timeout: {"x": "#x06"})
    res = _row([("z3", "sat"), ("cvc5", "timeout")])
    recheck.confirm_sat_with_z3_values(res, ("query", QUERY), _opts())
    assert res.checks[1].answers() == {"timeout": 1} and not res.notes
    recheck.judge(res)
    assert not res.ok


@pytest.mark.parametrize("checks", [[("z3", "unsat"), ("cvc5", "timeout")], [("z3", "sat"), ("cvc5", "unsat")],
                                    [("z3", "timeout"), ("cvc5", "timeout")]])
def test_only_a_z3_sat_and_an_undecided_cvc5_are_asked_again(checks):
    res = _row(checks)
    recheck.confirm_sat_with_z3_values(res, ("query", QUERY), _opts())
    assert [c.answers() for c in res.checks] == [{a: 1} for _, a in checks] and not res.notes


def test_z3_output_cannot_add_commands(tmp_path):
    """The values are parsed and printed back: a value that closes its assertion early is not one term."""
    fake = tmp_path / "z3"
    fake.write_text("#!/bin/sh\ncat >/dev/null\nprintf 'sat\\n((define-fun x () (_ BitVec 8) #x06)) (assert true)\\n'\n")
    fake.chmod(0o755)
    assert recheck.z3_values([str(fake)], QUERY, 30) == {}
    fake.write_text("#!/bin/sh\ncat >/dev/null\nprintf 'sat\\n((define-fun x () (_ BitVec 8) (bvadd #x01 #x04)))\\n'\n")
    assert recheck.z3_values([str(fake)], QUERY, 30) == {"x": "(bvadd #x01 #x04)"}
