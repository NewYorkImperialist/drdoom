"""Soundness review 21 of the certificate checker: a set-logic only z3 accepts (SMTFD, QF_FD, QF_BVRE) made cvc5
unable to read the file, so it was excused and z3, in an engine the file chose, decided alone. Only the logics
drdoom writes are now allowed."""
from __future__ import annotations

import shutil
from pathlib import Path

import pytest

from tests.test_certificate_hardening import _opts, recheck

EXAMPLES = Path(__file__).resolve().parent.parent / "examples"


@pytest.mark.parametrize("logic", ["SMTFD", "QF_FD", "QF_BVRE", "HORN", "QF_BV"])
def test_a_logic_drdoom_does_not_write_is_refused(tmp_path, logic):
    d = tmp_path / "clamp"
    shutil.copytree(EXAMPLES / "clamp", d)
    q = d / "clamp.smt2"
    text = q.read_text()
    assert "(set-logic QF_ABV)" in text
    q.write_text(text.replace("(set-logic QF_ABV)", f"(set-logic {logic})", 1))
    res = recheck.check_file(q, _opts(), kind="query")
    assert any("a logic drdoom does not write" in p for p in res.problems), res.problems


@pytest.mark.parametrize("logic", ["ALL", "QF_ABV", "QF_ABVFP"])
def test_the_logics_drdoom_writes_are_allowed(logic):
    forms, problems = recheck.vet_forms(f"(set-logic {logic})\n(check-sat)\n", recheck.QUERY_COMMANDS, "f")
    assert not problems, problems
