"""Soundness review 23 of the certificate checker. No false claim passed, but a file could still take cvc5 out:
(1) a declared array named bv5 made ((_ bv5 3) x) an indexed identifier the check allowed, which z3 reads as
(select bv5 x) and cvc5 cannot read; (2) any spelling z3 reads and cvc5 doesn't ((concat x), a unary bvadd,
(as = Bool), an array applied as a function) excused cvc5 as unreadable. Only fp.to_ieee_bv, the one z3 extension
drdoom writes, excuses it now. (3) --code-a-part was ignored when the header hashes no cold part, and (4) the file
options were ignored when no main certificate was checked (a lone companion file)."""
from __future__ import annotations

import dataclasses
import shutil
from pathlib import Path

import pytest

from tests.test_certificate_hardening import _opts, recheck

EXAMPLES = Path(__file__).resolve().parent.parent / "examples"


def _problems(results):
    return [p for r in results for p in r.problems]


@pytest.fixture
def cx(tmp_path):
    d = tmp_path / "cx"
    shutil.copytree(EXAMPLES / "clamp-counterexample", d)
    return d


def _add(q: Path, lines: str) -> None:
    t = q.read_text()
    i = t.rindex("(check-sat)")
    q.write_text(t[:i] + lines + t[i:])


@pytest.mark.parametrize("name", ["bv5", "bv0", "bv64"])
def test_a_variable_named_like_a_bit_vector_literal_is_refused(name):
    forms = recheck.parse_sexps(f"(declare-fun {name} () (Array (_ BitVec 8) (_ BitVec 8)))")
    assert "bit-vector literal" in recheck.declaration_problem(forms)


@pytest.mark.parametrize("name", ["bv_5", "x_1", "a_bv5"])
def test_names_drdoom_writes_are_still_allowed(name):
    forms = recheck.parse_sexps(f"(declare-fun {name} () (_ BitVec 8))")
    assert recheck.declaration_problem(forms) == ""


def test_only_the_fp_to_ieee_bv_parse_error_excuses_cvc5():
    assert recheck.CVC5_EXCUSED.search("Symbol 'fp.to_ieee_bv' not declared as a variable")
    for op in ("bvudiv_i", "bvsdiv_i", "bvurem_i", "bvsrem_i", "bvsmod_i"):
        assert recheck.CVC5_EXCUSED.search(f"Symbol '{op}' not declared as a variable"), op
    for op in ("bvudiv_ix", "bvadd_i", "bvudiv0"):
        assert not recheck.CVC5_EXCUSED.search(f"Symbol '{op}' not declared as a variable"), op
    for msg in ("Expecting function-like symbol, found 'a_1'", "Unknown indexed function `a_1'",
                "invalid kind 'BITVECTOR_CONCAT', expected Terms with kind BITVECTOR_CONCAT must have at least",
                "Symbol 'fp.to_ieee_bv_x' not declared as a variable"):
        assert not recheck.CVC5_EXCUSED.search(msg), msg


@pytest.mark.skipif(not recheck.cvc5_available(), reason="cvc5 is not installed")
@pytest.mark.parametrize("extra", ["(declare-fun x_9 () (_ BitVec 8))\n(assert (= (concat x_9) x_9))\n",
                                   "(declare-fun x_9 () (_ BitVec 8))\n(assert (= (bvadd x_9) x_9))\n"])
def test_a_script_cvc5_cannot_read_for_another_reason_fails(cx, extra):
    _add(cx / "clamp.query.smt2", extra)
    results = recheck.collect([cx], dataclasses.replace(_opts(), use_cvc5=True))[0]
    assert any("not for a z3 extension drdoom writes" in p for p in _problems(results)), _problems(results)


@pytest.mark.skipif(not recheck.cvc5_available(), reason="cvc5 is not installed")
def test_the_genuine_counterexample_still_passes_with_cvc5(cx):
    results = recheck.collect([cx], dataclasses.replace(_opts(), use_cvc5=True))[0]
    assert not _problems(results), _problems(results)


def test_a_cold_part_file_the_header_has_no_hash_for_is_refused(cx, tmp_path):
    part = tmp_path / "part.bin"
    part.write_bytes(b"\x90" * 8)
    results = recheck.collect([cx], _opts(code_a_parts=[str(part)]))[0]
    assert any("hashes no cold part" in p for p in _problems(results)), _problems(results)


def test_file_options_with_no_main_certificate_fail_the_run(tmp_path):
    d = tmp_path / "lone"
    d.mkdir()
    shutil.copy(EXAMPLES / "clamp" / "clamp.lemmas.smt2", d)
    wrong = tmp_path / "wrong.c"
    wrong.write_text("int nothing(void) { return 0; }\n")
    assert recheck.main([str(d / "clamp.lemmas.smt2"), "--no-cvc5", "--source", str(wrong)]) == 1


@pytest.mark.skipif(not recheck.cvc5_available(), reason="cvc5 is not installed")
def test_division_by_a_variable_in_z3_s_spelling_excuses_cvc5(cx):
    # z3.simplify writes bvudiv_i and the like for division by a variable; cvc5 has no such operator (review 24).
    _add(cx / "clamp.query.smt2", "(declare-fun x_9 () (_ BitVec 8))\n(assert (= (bvudiv_i x_9 x_9) x_9))\n")
    results = recheck.collect([cx], dataclasses.replace(_opts(), use_cvc5=True))[0]
    assert not any("not for a z3 extension" in p for p in _problems(results)), _problems(results)
    assert any("bvudiv_i" in c.unreadable for r in results for c in r.checks), results
