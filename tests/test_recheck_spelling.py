"""recheck.py refuses an atom that a solver would read as other terms than recheck.py does (review 10).

z3 and cvc5 end a literal at the first character that cannot continue it: "#x0x1" is the literal #x0 and then the
symbol x1 to them, one atom to recheck.py's reader. They also read a |quoted| reserved word as the word itself. A
certificate is read by both, so any atom not spelled as SMT-LIB defines it is refused, as is a control character
(a carriage return may end a comment for a solver).
"""

from __future__ import annotations

import pytest

from tests.test_certificate_hardening import _opts, recheck

FORGED = "(assert (let ((x1 #x1)) (= #x0x1 #x0x1)))"


@pytest.mark.parametrize("atom", ["#x0x1", "#b0b1", "#x", "01", "|let|", "|!|", "|_|", "||", "|1|", "|#x0|",
                                  "|:named|", "|unterminated"])
def test_odd_atoms_are_named(atom):
    assert recheck.odd_spelling(atom) == atom


@pytest.mark.parametrize("atom", ["x1", "#x0F", "#b01", "0", "17", "1.5", "a!1", "bvadd", ":named", "|a b|",
                                  "|x|", "drdoom_within_K1", "in_RSP"])
def test_plain_atoms_pass(atom):
    assert recheck.odd_spelling(atom) is None


def test_a_carriage_return_is_refused():
    assert "control character" in recheck.odd_spelling("(assert (and ;c\r false\n true))")
    assert recheck.odd_spelling("(assert\t(and ; c\n false true))") is None


def test_the_query_reader_refuses_an_odd_atom():
    forms, problems = recheck.vet_forms(f"(declare-fun q () Bool)\n{FORGED}\n(check-sat)\n",
                                        recheck.QUERY_COMMANDS, "the query")
    assert [h for h, _ in forms] == ["declare-fun", "check-sat"]
    assert any("not spelled as SMT-LIB" in p for p in problems), problems


def test_the_link_refuses_an_odd_atom_in_the_queries():
    """The main normalisation link: a rewritten query spelled oddly must not be read as tied to the original."""
    query = "(declare-fun q () Bool)\n(assert %s)\n(check-sat)\n"
    lemmas = "; drdoom normalisation lemmas for x\n; 0 lemmas.\n(set-logic ALL)\n"
    why = recheck.link_check(query % "q", query % "(let ((x1 #x1)) (= #x0x1 #x0x1))", lemmas,
                             "; instance: none\n(assert true)\n", _opts().z3)
    assert "not spelled as SMT-LIB" in why, why


def test_every_shipped_certificate_is_plainly_spelled():
    from pathlib import Path
    files = sorted(Path(__file__).parent.parent.joinpath("examples").rglob("*.smt2"))
    assert files
    for f in files:
        text = f.read_text()
        for a, b in recheck._form_spans(text)[0]:
            assert recheck.odd_spelling(text[a:b]) is None, f
