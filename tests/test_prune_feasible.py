"""The feasibility queries of a loop that calls a function, rewritten as the main query is (drdoom/prune.py).

z3 answers <name>.feasible.smt2 as it is; cvc5 does not. The blocks stay, and <name>.feasible.pruned.smt2 holds
them with the stack tests dropped, which recheck.py uses only when <name>.feasible.link.smt2 derives them from the
blocks with lemmas both solvers prove. Each tampering below must be refused.
"""

import re
import shutil

import pytest

from drdoom import equiv
from drdoom.equiv import BOUNDED, PROVEN
from tests.helpers import original
from tests.test_certificate_hardening import _opts, _problems, _write, recheck
from tests.test_prune import GOOD, ORIG, _loop_pair

pytestmark = pytest.mark.slow

PRUNED, LINK, BLOCKS, LEMMAS = "f.feasible.pruned.smt2", "f.feasible.link.smt2", "f.feasible.smt2", "f.lemmas.smt2"


@pytest.fixture(scope="module")
def orig():
    return original(ORIG, "x86_64-elf")


@pytest.fixture(scope="module")
def sample(orig, tmp_path_factory):
    """The certificate set of the BOUNDED (K=1) proof."""
    r = _loop_pair(orig, GOOD).prove(loop_bound=1)
    assert r.verdict == BOUNDED, (r.verdict, r.reason)
    folder = tmp_path_factory.mktemp("sample")
    _write(r, folder)
    return folder


@pytest.fixture(scope="module")
def planted(orig, tmp_path_factory):
    """A false PROVEN: the claim that no input reaches the paths past the bound is planted (longer arrays do)."""
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(equiv, "_feasible", lambda assume, cuts, timeout_ms=None: (False, False))
        r = _loop_pair(orig, GOOD).prove(loop_bound=1)
    assert r.verdict == PROVEN and r.feasible_pruned_smt2, (r.verdict, r.reason)
    folder = tmp_path_factory.mktemp("planted")
    _write(r, folder)
    return folder


_ANSWERS: dict = {}


@pytest.fixture(autouse=True)
def _ask_z3_once(monkeypatch):
    """The tamperings re-check the same few hundred lemma blocks: each distinct script is run once."""
    run = recheck.run_z3

    def cached(z3, script, timeout):
        if script not in _ANSWERS:
            answer = run(z3, script, timeout)
            if answer[0] == ["timeout"]:
                return answer
            _ANSWERS[script] = answer
        return _ANSWERS[script]

    monkeypatch.setattr(recheck, "run_z3", cached)


def _copy(sample, tmp_path):
    shutil.copytree(sample, tmp_path, dirs_exist_ok=True)
    return tmp_path


def _check(folder):
    """{file name: result} of a z3-only re-check. (z3 proves the genuine block without the rewritten form, so a
    refusal here is the rewritten form's or the lemmas' own.)"""
    return {r.path.name: r for r in recheck.check_set(folder / "f.smt2", _opts())}


def _refused(results, name: str, what: str):
    r = results[name]
    assert not r.ok and any(what in p for p in r.problems), (name, r.problems)


def _edit(folder, name: str, change):
    text = (folder / name).read_text()
    new = change(text)
    assert new != text, f"the edit of {name} changed nothing"
    (folder / name).write_text(new)


def _block(folder, name: str, kind: str) -> str:
    prelude, blocks, problems = recheck.split_blocks((folder / name).read_text(), kind)
    assert not problems and len(blocks) == 1, problems
    return prelude + "\n" + blocks[0][1] + "\n"


def _question(pruned: str) -> str:
    """The rewritten block's one unnamed assertion."""
    block = pruned[pruned.index("(push 1)"):]
    found = [f for f in recheck.top_level_forms(block) if f.startswith("(assert") and ":named" not in f]
    assert len(found) == 1
    return found[0]


def test_the_rewritten_form_is_written_with_its_lemmas(sample):
    for name in (PRUNED, LINK):
        assert (sample / name).is_file(), name
    assert "; lemma: feasible prune test " in (sample / LEMMAS).read_text()
    assert recheck.stem_of(sample / LINK) == recheck.stem_of(sample / PRUNED) == "f"
    # The blocks themselves are what they were: the definitions and the two symbols asked.
    blocks = (sample / BLOCKS).read_text()
    assert re.search(r"\(assert\s+drdoom_cutB_K1\)", blocks) and ":named assume_within_K1" in blocks
    assert "drdoom_within_K1" not in (sample / PRUNED).read_text().split("(push 1)")[1]


def test_the_sample_passes_with_cvc5(sample):
    """With cvc5 and 60 s a query: the block itself times out in cvc5, the rewritten form does not."""
    pytest.importorskip("cvc5")
    opts = _opts()
    opts.use_cvc5 = True
    results = recheck.check_set(sample / "f.smt2", opts)
    assert all(r.ok for r in results), _problems(results)
    feasible = next(r for r in results if r.kind == "feasible")
    assert [(c.solver, c.all_are("unsat")) for c in feasible.checks] == [("z3", True), ("cvc5", True)]
    assert any(n.startswith("cvc5: 1 of 1 queries proven through the rewritten form") for n in feasible.notes)


def test_without_the_new_files_it_is_checked_as_before(sample, tmp_path):
    d = _copy(sample, tmp_path)
    (d / PRUNED).unlink()
    (d / LINK).unlink()
    results = _check(d)
    assert all(r.ok for r in results.values()), _problems(results.values())
    assert PRUNED not in results and not results[BLOCKS].notes


@pytest.mark.parametrize("gone", [PRUNED, LINK])
def test_one_of_the_two_files_alone_is_refused(sample, tmp_path, gone):
    d = _copy(sample, tmp_path)
    (d / gone).unlink()
    _refused(_check(d), LINK if gone == PRUNED else PRUNED, "which is missing")


def _first_test_lemma(text: str, change) -> str:
    """text with the block of the feasibility rewrite's first test lemma changed."""
    start = text.index("; lemma: feasible prune test ")
    end = text.index("(pop 1)", start)
    return text[:start] + change(text[start:end]) + text[end:]


def test_a_lemma_with_its_value_flipped_is_refused(sample, tmp_path):
    """The step now says the test has the other value: the lemma is sat, and the link no longer follows."""
    d = _copy(sample, tmp_path)

    def flip(block):
        out, n = re.subn(r"(\(= \$x\d+ )(true|false)(\)\))",
                         lambda m: m[1] + ("false" if m[2] == "true" else "true") + m[3], block)
        assert n == 1, block
        return out

    _edit(d, LEMMAS, lambda t: _first_test_lemma(t, flip))
    results = _check(d)
    _refused(results, LEMMAS, "sat")
    _refused(results, LINK, "does not tie")


def test_a_lemma_that_is_false_is_not_used(sample, tmp_path):
    """A step without its hypotheses still gives the link what it needs (more, in fact): only proving the lemma
    refuses it, and the rewritten query is then not used."""
    d = _copy(sample, tmp_path)

    def drop_hypotheses(block):
        forms = [f for f in recheck.top_level_forms(block) if f.startswith("(assert")]
        assert len(forms) > 1
        for f in forms[:-1]:
            block = block.replace(f + "\n", "", 1)
        return block

    _edit(d, LEMMAS, lambda t: _first_test_lemma(t, drop_hypotheses))
    results = _check(d)
    _refused(results, LEMMAS, "sat")
    assert results[LINK].ok, results[LINK].problems
    assert any("not used" in n for n in results[PRUNED].notes), results[PRUNED].notes
    assert not results[PRUNED].checks


def test_a_rewritten_question_with_a_value_flipped_is_refused(sample, tmp_path):
    d = _copy(sample, tmp_path)
    _edit(d, PRUNED, lambda t: t.replace(_question(t), _question(t).replace("(_ bv0 8)", "(_ bv1 8)", 1)))
    _refused(_check(d), LINK, "does not tie")


def test_a_link_without_the_rewrite_steps_is_refused(sample, tmp_path):
    d = _copy(sample, tmp_path)

    def drop(text):
        head, *instances = text.split("; instance: ")
        kept = [i for i in instances if not i.startswith("feasible prune test ")]
        assert len(kept) < len(instances)
        return "; instance: ".join([head, *kept])

    _edit(d, LINK, drop)
    _refused(_check(d), LINK, "does not tie")


def test_a_rewritten_question_of_false_is_refused(sample, tmp_path):
    d = _copy(sample, tmp_path)
    _edit(d, PRUNED, lambda t: t.replace(_question(t), "(assert false)"))
    _refused(_check(d), LINK, "does not tie")


@pytest.mark.parametrize("change, what", [
    (lambda t: t.replace(_question(t), ""), "exactly one assertion"),
    (lambda t: re.sub(r"\(assert \(! \(bvuge in_RSP [^\n]*:named assume_A2_low\)\)\n", "", t),
     "named assumptions are not those"),
    (lambda t: t.replace(_question(t), "(assert (! false :named drdoom_alias))"), "exactly one assertion"),
    (lambda t: t.replace("(check-sat)", "(assert false)\n(check-sat)"), "exactly one assertion"),
    (lambda t: t.replace("(declare-fun in_RSP", "(declare-fun drdoom_other () Bool)\n(declare-fun in_RSP"),
     "declares drdoom_other"),
], ids=["no-question", "an-assumption-dropped", "a-named-alias", "one-assertion-more", "a-new-symbol"])
def test_a_rewritten_block_of_another_shape_is_refused(sample, tmp_path, change, what):
    d = _copy(sample, tmp_path)
    _edit(d, PRUNED, change)
    _refused(_check(d), PRUNED, what)


def test_a_rewritten_block_of_other_code_is_refused(sample, tmp_path):
    d = _copy(sample, tmp_path)
    _edit(d, PRUNED, lambda t: re.sub(r"(; sha256 A \(original bytes\): )[0-9a-f]{64}", r"\g<1>" + "0" * 64, t))
    _refused(_check(d), PRUNED, "about other code")


def test_the_rewrite_of_a_false_claim_is_still_sat(planted):
    """The other shape of feasibility query (PROVEN with cut paths): rewritten and linked, it answers sat too."""
    results = _check(planted)
    assert results[LINK].ok and results[PRUNED].ok, _problems(results.values())
    _refused(results, BLOCKS, "sat")
    assert [a for _, a, _ in results[PRUNED].checks[0].blocks] == ["sat"]


def test_another_certificates_rewritten_block_is_refused(sample, planted, tmp_path):
    """The genuine proof's rewritten query (unsat), its link and its lemmas, under the header and title of a
    certificate of the same code whose feasibility query is sat: the link must not tie them to that block."""
    d = _copy(planted, tmp_path)
    title = re.search(r"^; query: .*$", (d / BLOCKS).read_text(), re.M)[0]
    for name in (PRUNED, LINK, LEMMAS):
        shutil.copy(sample / name, d / name)
    _edit(d, PRUNED, lambda t: re.sub(r"^; query: .*$", lambda m: title, t, flags=re.M))
    _edit(d, LINK, lambda t: re.sub(r"^; link of query: .*$", lambda m: title.replace("query:", "link of query:"),
                                    t, flags=re.M))
    results = _check(d)
    _refused(results, LINK, "does not tie")
    assert not results[BLOCKS].ok


def test_an_edited_block_with_the_old_rewritten_form_is_refused(sample, tmp_path):
    d = _copy(sample, tmp_path)
    _edit(d, BLOCKS, lambda t: re.sub(r"\(assert\s+drdoom_within_K1\)", "(assert true)", t))
    results = _check(d)
    _refused(results, LINK, "does not tie")
    assert not results[BLOCKS].ok
    # The link alone sees it too, without the check of what each block asks.
    section = (sample / LINK).read_text()
    pruned, lemmas = _block(sample, PRUNED, "feasible.pruned"), (sample / LEMMAS).read_text()
    assert not recheck.link_check(_block(sample, BLOCKS, "feasible"), pruned, lemmas, section)
    assert recheck.link_check(_block(d, BLOCKS, "feasible"), pruned, lemmas, section)


def test_a_lemma_with_a_named_term_is_refused():
    """A solver reads (! false :named q) as defining q, and answers unsat; the link check would read q as the
    query's own symbol and conclude it is false. Lemma blocks may not annotate."""
    lemmas = ("; drdoom normalisation lemmas for x\n; 1 lemmas.\n(set-logic ALL)\n; lemma: forged\n(push 1)\n"
              "(assert (not (= (! false :named q) q)))\n(check-sat)\n(pop 1)\n")
    query = "(declare-fun q_0 () Bool)\n(assert %s)\n(check-sat)\n"
    assert any("annotation" in p for p in recheck.split_blocks(lemmas, "lemmas")[2])
    why = recheck.link_check(query % "true", query % "(not q_0)", lemmas, "; instance: forged\n(assert true)\n",
                             _opts().z3)
    assert "annotation" in why, why


def test_a_rewritten_question_spelled_oddly_is_refused(planted, tmp_path):
    """Review 10: the link check read "#x0x1" as one literal (t = t, which ties to anything) while z3 and cvc5 read
    the literal #x0 then the symbol x1 (unsat), so a false PROVEN passed. Atoms must be spelled as SMT-LIB does."""
    d = _copy(planted, tmp_path)
    _edit(d, PRUNED, lambda t: t.replace(_question(t), "(assert (let ((x1 #x1)) (= #x0x1 #x0x1)))"))
    results = _check(d)
    _refused(results, PRUNED, "not spelled as SMT-LIB")
    assert not results[BLOCKS].ok


@pytest.mark.parametrize("atom", ["#x0x1", "#b0b1"])
def test_a_lemma_spelled_oddly_is_refused(atom):
    lemmas = ("; drdoom normalisation lemmas for x\n; 1 lemmas.\n(set-logic ALL)\n; lemma: forged\n(push 1)\n"
              f"(assert (let ((x1 {atom[:3]})) (= {atom} {atom})))\n(check-sat)\n(pop 1)\n")
    query = "(declare-fun q_0 () Bool)\n(assert %s)\n(check-sat)\n"
    assert any("not spelled" in p for p in recheck.split_blocks(lemmas, "lemmas")[2])
    why = recheck.link_check(query % "true", query % "(not q_0)", lemmas, "; instance: forged\n(assert true)\n",
                             _opts().z3)
    assert "not spelled" in why, why
