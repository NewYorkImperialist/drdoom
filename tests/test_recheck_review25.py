"""Soundness review 25: z3's spelling of division by a variable (bvudiv_i and the rest) is renamed in the copy
cvc5 reads, so cvc5 checks those scripts instead of being excused, and an excused first parse error can no longer
hide a later spelling cvc5 cannot read."""
import dataclasses

import pytest

from tests.test_certificate_hardening import _opts, recheck
from tests.test_recheck_review23 import _add, _problems, cx  # noqa: F401  (fixture)

OPS = {"bvudiv_i": "bvudiv", "bvsdiv_i": "bvsdiv", "bvurem_i": "bvurem", "bvsrem_i": "bvsrem", "bvsmod_i": "bvsmod"}
needs_cvc5 = pytest.mark.skipif(not recheck.cvc5_available(), reason="cvc5 is not installed")


def test_only_whole_tokens_are_renamed():
    s = "(bvudiv_i x y) (bvsmod_i (bvurem_i a b) c) |bvudiv_i| bvudiv_ix xbvudiv_i bvadd_i"
    assert recheck.Z3_DIVISION.sub(r"\1", s) == "(bvudiv x y) (bvsmod (bvurem a b) c) |bvudiv_i| bvudiv_ix xbvudiv_i bvadd_i"


@needs_cvc5
@pytest.mark.parametrize("op", sorted(OPS))
def test_cvc5_reads_z3_s_division_by_zero_as_smt_lib_does(op):
    # SMT-LIB: x / 0 is all ones (unsigned), x % 0 is x; the signed forms follow from them
    want = {"bvudiv_i": "#xff", "bvurem_i": "x", "bvsrem_i": "x", "bvsmod_i": "x",
            "bvsdiv_i": "(ite (bvslt x #x00) #x01 #xff)"}[op]
    script = (f"(set-logic QF_ABV)\n(declare-fun x () (_ BitVec 8))\n"
              f"(assert (not (= ({op} x #x00) {want})))\n(check-sat)\n")
    c = recheck.cvc5_check([("q", script)], 30.0)
    assert not c.unreadable and not c.error, (c.unreadable, c.error)
    assert [b[1] for b in c.blocks] == ["unsat"], c.blocks


@needs_cvc5
def test_a_division_name_no_longer_hides_a_later_spelling_cvc5_cannot_read(cx):  # noqa: F811
    _add(cx / "clamp.query.smt2", "(declare-fun x_9 () (_ BitVec 8))\n(assert (= (bvudiv_i x_9 x_9) x_9))\n"
                                  "(assert (= (concat x_9) x_9))\n")
    results = recheck.collect([cx], dataclasses.replace(_opts(), use_cvc5=True))[0]
    assert any("not for a z3 extension drdoom writes" in p for p in _problems(results)), _problems(results)


@needs_cvc5
def test_a_division_name_alone_is_read_by_cvc5(cx):  # noqa: F811
    _add(cx / "clamp.query.smt2", "(declare-fun x_9 () (_ BitVec 8))\n(assert (= (bvudiv_i x_9 x_9) x_9))\n")
    results = recheck.collect([cx], dataclasses.replace(_opts(), use_cvc5=True))[0]
    assert not any(c.unreadable for r in results for c in r.checks), [c.unreadable for r in results for c in r.checks]
    assert not any("cvc5" in p and "not readable" in p for p in _problems(results)), _problems(results)


def test_z3_knows_the_division_names_so_declaring_or_binding_one_is_refused():
    # a declared or let-bound name z3 already knows is a problem in check_file and the link check
    assert recheck.z3_knows(set(OPS), _opts().z3) == set(OPS)
