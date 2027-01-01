"""Soundness review 22 of the certificate checker. (1) On a COUNTEREXAMPLE set the files given (--source, --code-a,
--code-b) were never checked against the header's sha256 lines: the check ran only for proofs, so a wrong file
passed with exit 0. (2) z3 reads ((_ a 3) x), a declared array indexed, as (select a x), and cvc5 cannot read it, so
cvc5 was excused: an indexed identifier must now be one that the theories drdoom writes have."""
from __future__ import annotations

import hashlib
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


def test_the_genuine_counterexample_set_still_passes(cx):
    results = recheck.collect([cx], _opts(source=str(cx / "clamp.c")))[0]
    assert not _problems(results), _problems(results)


@pytest.mark.parametrize("which", ["source", "code_a", "code_b"])
def test_a_wrong_file_given_for_a_counterexample_is_refused(cx, tmp_path, which):
    wrong = tmp_path / ("wrong.c" if which == "source" else "wrong.bin")
    wrong.write_text("int nothing(void) { return 0; }\n") if which == "source" else wrong.write_bytes(b"X" * 13)
    results = recheck.collect([cx], _opts(**{which: str(wrong)}))[0]
    assert any("does not match" in p for p in _problems(results)), _problems(results)


def test_an_object_a_counterexample_header_names_counts_as_used(cx, tmp_path):
    # Before, only a proof matched --object files to its header, so the run failed with "--object ...: its sha256
    # is neither the A16 object nor the placement link of any certificate checked" even for the right file.
    obj = tmp_path / "clamp.o"
    obj.write_bytes(b"a stand-in for the build's object")
    q = cx / "clamp.query.smt2"
    sha = hashlib.sha256(obj.read_bytes()).hexdigest()
    lines = [f"; A16 object sha256: {sha} (clamp.o, the compiled C)" if ln.startswith("; A16 object sha256: ")
             else ln for ln in q.read_text().split("\n")]
    q.write_text("\n".join(lines))
    opts = _opts(objects=[str(obj)])
    recheck.collect([cx], opts)
    assert str(obj) in opts.objects_used
    other = tmp_path / "other.o"
    other.write_bytes(b"not it")
    opts = _opts(objects=[str(other)])
    recheck.collect([cx], opts)
    assert str(other) not in opts.objects_used


@pytest.mark.parametrize("term", ["((_ a_1 3) x_1)", "(_ x_1 3)", "((_ extract a_1 0) x_1)", "((_ bvadd 1) x_1 x_1)",
                                  "(_ bv5)"])
def test_an_indexed_identifier_drdoom_does_not_write_is_refused(term):
    forms = recheck.parse_sexps(f"(assert (= {term} {term}))")
    assert any("an indexed identifier" in p for p in recheck.binder_problems(forms)), forms


@pytest.mark.parametrize("term", ["(_ bv5 8)", "((_ extract 7 0) x_1)", "((_ zero_extend 24) x_1)",
                                  "((_ to_fp 11 53) RNE x_1)", "((_ fp.to_sbv 32) RTZ x_1)", "(_ +zero 8 24)"])
def test_the_indexed_identifiers_drdoom_writes_are_allowed(term):
    forms = recheck.parse_sexps(f"(assert (= {term} {term}))\n(declare-fun v () (_ BitVec 8))")
    assert not recheck.binder_problems(forms), recheck.binder_problems(forms)
