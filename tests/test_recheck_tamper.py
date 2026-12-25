"""Certificate sets edited after drdoom wrote them, which recheck must fail (spike/patches/burn/cert-redteam.md,
C1-C6), and the genuine sets they start from, which must still pass.

Every set is built here with tests/helpers (x86_64-elf, the fastest target). What recheck can't catch from
the files alone (C2: an edited question with the genuine hashes) is stated in its output and its README; the
test of that statement is at the end. Tests marked "format 3" check what the certificate writer change in
spike/patches/burn/cert-writer.diff adds (the loop bound and the self-calls in the query, hashes in the
feasibility file); they skip on certificates from a writer without it.
"""

from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

import pytest

from drdoom import equiv
from drdoom.equiv import BOUNDED, COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import _pair, original
from tests.test_certificate_hardening import _opts, _problems, _write, recheck

H = "#include <stdint.h>\n#include <stddef.h>\n"
ADD = H + "int g(int a, int b) { return a + b; }"
XOR = H + "int g(int a, int b) { return a ^ b; }"
CLAMP = H + "int c(int a) { return a < 0 ? 0 : a > 100 ? 100 : a; }"
CLAMP_GOOD = H + "int c(int x) { if (x < 0) return 0; if (x > 100) return 100; return x; }"
STR_LEN = H + "size_t str_len(const char *s) { const char *p = s; while (*p) p++; return (size_t)(p - s); }"
FACT = H + "int fact(int n) { if (n <= 1) return 1; return (n * fact(n - 1)) ^ 5; }"
FACT_GOOD = H + "int fact(int x) { if (x < 2) return 1; int r = fact(x - 1); return (r * x) ^ 5; }"
SWITCH = ("int f(unsigned x, int a) { switch (x) { case 0: return a + 1; case 1: return a * 3; case 2: return "
          "a - 7; case 3: return a ^ 5; case 4: return a << 2; case 5: return a >> 1; case 6: return ~a; "
          "case 7: return a * a; default: return 0; } }\n")
NORM = ("; Bit-vector arithmetic is in drdoom's linear normal form", "; <name>.")


def _build(factory, name: str, c_orig: str, func: str, c_rec: str, sig: S, verdict: str) -> Path:
    """A real set in its own folder: <func>.smt2 and its companions, plus build/ (the recompiled C's object
    and placement link, and the original binary as orig.elf)."""
    img = original(c_orig, "x86_64-elf")
    pair = _pair(img, func, c_rec, sig, {}, [])
    r = pair.prove()
    assert r.verdict == verdict, (r.verdict, r.reason)
    d = factory.mktemp(name)
    _write(r, d, func)
    b = d / "build"
    b.mkdir()
    for p in pair.rec.path.parent.iterdir():
        if p.is_file():
            shutil.copy(p, b / p.name)
    shutil.copy(img.path, b / "orig.elf")
    return d


@pytest.fixture(scope="module")
def add_xor(tmp_path_factory):
    """a + b vs a ^ b: they differ, and drdoom says so."""
    return _build(tmp_path_factory, "add_xor", ADD, "g", XOR, S(4, [4, 4]), COUNTEREXAMPLE)


@pytest.fixture(scope="module")
def clamp(tmp_path_factory):
    return _build(tmp_path_factory, "clamp", CLAMP, "c", CLAMP_GOOD, S(4, [4]), PROVEN)


@pytest.fixture(scope="module")
def strlen(tmp_path_factory):
    return _build(tmp_path_factory, "strlen", STR_LEN, "str_len", STR_LEN, S(8, [8]), BOUNDED)


@pytest.fixture(scope="module")
def unrolled(tmp_path_factory):
    """str_len with the planted claim that no input reaches its cut paths: PROVEN, with an UNROLLED header and
    a feasibility file (whose query is sat: the structure is what these tests look at)."""
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(equiv, "_feasible", lambda assume, cuts, timeout_ms=None: (False, False))
        return _build(tmp_path_factory, "unrolled", STR_LEN, "str_len", STR_LEN, S(8, [8]), PROVEN)


@pytest.fixture(scope="module")
def fact(tmp_path_factory):
    return _build(tmp_path_factory, "fact", FACT, "fact", FACT_GOOD, S(4, [4]), PROVEN)


@pytest.fixture(scope="module")
def switch(tmp_path_factory):
    """A placed proof (A16) whose C has its own .rodata, reached through one X86_64_32S fit."""
    return _build(tmp_path_factory, "switch", SWITCH, "f", SWITCH, S(4, [4, 4]), PROVEN)


def _copy(src: Path, tmp_path: Path, name: str = "set") -> Path:
    d = tmp_path / name
    shutil.copytree(src, d)
    return d


def _edit(path: Path, fn) -> None:
    path.write_text(fn(path.read_text()))


def _drop_lines(text: str, *prefixes: str) -> str:
    return "\n".join(ln for ln in text.split("\n") if not ln.startswith(prefixes))


def _question_span(text: str) -> tuple[int, int]:
    for a, b in recheck._form_spans(text)[0]:
        f = text[a:b]
        if f.startswith("(assert") and recheck.unnamed(f[len("(assert"):-1].strip())[1] is None:
            return a, b
    raise AssertionError("no question")


def _notes(results) -> list[str]:
    return [n for r in results for n in r.notes]


def _ok(results) -> bool:
    return all(r.ok for r in results)


# -- controls: the genuine sets pass ----------------------------------------------------------------------------


@pytest.mark.parametrize("name,stem", [("clamp", "c"), ("strlen", "str_len"), ("fact", "fact"), ("switch", "f")])
def test_genuine_sets_pass(request, name, stem):
    d = request.getfixturevalue(name)
    results = recheck.check_set(d / f"{stem}.smt2", _opts())
    assert _ok(results), [(r.path.name, r.problems) for r in results if r.problems]


def test_genuine_placed_set_passes_with_its_build_files(switch):
    b = switch / "build"
    results = recheck.check_set(switch / "f.smt2", _opts(objects=[str(b / "f.o"), str(b / "f.own.elf")]))
    assert _ok(results), _problems(results)
    assert not any("A16" in n for n in _notes(results)), _notes(results)


# -- C1: the link check sort-checks every binding ----------------------------------------------------------------


def _forged_lemma_set(add_xor: Path, tmp_path: Path, lemma_decls: str, lemma: str, binding: str) -> Path:
    """The genuine a ^ b query as the original; the "normalised" query with its bvxor turned into bvadd (so its
    question is (distinct X X), unsat); one lemma block and one instance of it in the link file."""
    d = _copy(add_xor, tmp_path)
    genuine = (d / "g.smt2").read_text()
    (d / "g.original.smt2").write_text(_drop_lines(genuine, *NORM))
    a, b = _question_span(genuine)
    q = genuine[a:b]
    m = re.search(r"\(bvxor (\?x\d+) (\?x\d+)\)", q)
    assert m, q
    (d / "g.smt2").write_text(genuine[:a] + q.replace(m.group(0), f"(bvadd {m.group(1)} {m.group(2)})") + genuine[b:])
    (d / "g.lemmas.smt2").write_text(
        "; drdoom normalisation lemmas for the certificate of original g vs recovered g (x86_64)\n"
        "; 1 lemmas. Each block asks for a counterexample to one rewrite; every answer must be unsat.\n"
        f"(set-logic ALL)\n; lemma: node 1 (bvxor)\n(push 1)\n{lemma_decls}\n(assert (not {lemma}))\n(check-sat)\n"
        "(pop 1)\n")
    (d / "g.link.smt2").write_text(
        "; drdoom normalisation link for the certificate of original g vs recovered g (x86_64)\n(set-logic ALL)\n"
        "(declare-fun in_RDI () (_ BitVec 64))\n(declare-fun in_RSI () (_ BitVec 64))\n"
        f"; instance: node 1 (bvxor)\n(assert (let ({binding}) {lemma}))\n")
    return d


BIND32 = "(leaf_0 ((_ extract 31 0) in_RDI)) (leaf_1 ((_ extract 31 0) in_RSI))"


def test_lemma_valid_at_one_width_does_not_link_terms_of_another(add_xor, tmp_path):
    """C1: xor is addition for 1-bit vectors (the lemma block is unsat), not for 32-bit ones. Bound to the 32-bit
    arguments, the lemma "explained" a + b vs a ^ b away: the link must fail on the binding's sort."""
    d = _forged_lemma_set(add_xor, tmp_path, "(declare-fun leaf_0 () (_ BitVec 1))\n"
                          "(declare-fun leaf_1 () (_ BitVec 1))", "(= (bvxor leaf_0 leaf_1) (bvadd leaf_0 leaf_1))",
                          BIND32)
    results = recheck.check_set(d / "g.smt2", _opts())
    lemmas = next(r for r in results if r.kind == "lemmas")
    assert lemmas.ok, lemmas.problems                    # the lemma itself is valid: the fault is the binding
    link = next(r for r in results if r.kind == "link")
    assert not link.ok
    assert any("not well sorted" in p and "leaf_0" in p and "(_ BitVec 1)" in p for p in link.problems), link.problems
    # The same lemma at the arguments' own width is invalid, and its block says so (the control: 32-bit xor is
    # not addition).
    d2 = _forged_lemma_set(add_xor, tmp_path / "w32", "(declare-fun leaf_0 () (_ BitVec 32))\n"
                           "(declare-fun leaf_1 () (_ BitVec 32))", "(= (bvxor leaf_0 leaf_1) (bvadd leaf_0 leaf_1))",
                           BIND32)
    results = recheck.check_set(d2 / "g.smt2", _opts())
    assert not next(r for r in results if r.kind == "lemmas").ok


def test_lemma_declaring_a_function_is_refused(add_xor, tmp_path):
    """C1: a lemma's function symbol is never renamed per instance (operators are read by name), so it would
    stand for any same-named function of the query. Only constants may be a lemma's variables."""
    d = _forged_lemma_set(add_xor, tmp_path, "(declare-fun leaf_0 () (_ BitVec 32))\n"
                          "(declare-fun leaf_1 () (_ BitVec 32))\n"
                          "(declare-fun op ((_ BitVec 32) (_ BitVec 32)) (_ BitVec 32))",
                          "(= (op leaf_0 leaf_1) (op leaf_0 leaf_1))", BIND32)
    why = recheck.link_check(*(p.read_text() for p in (d / "g.original.smt2", d / "g.smt2", d / "g.lemmas.smt2",
                                                        d / "g.link.smt2")))
    assert "declares op as a function of arguments" in why, why


def test_link_file_definition_of_the_wrong_sort_fails(clamp, tmp_path):
    """C1: a link definition is typed; z3 reads it with its sort, so a leaf named at a width other than its
    term's fails too."""
    d = _copy(clamp, tmp_path)
    text = (d / "c.link.smt2").read_text()
    m = re.search(r"\(define-fun (\w+) \(\) \(_ BitVec (\d+)\)", text)
    assert m
    other = "16" if m.group(2) != "16" else "8"
    (d / "c.link.smt2").write_text(text.replace(m.group(0), f"(define-fun {m.group(1)} () (_ BitVec {other})", 1))
    link = next(r for r in recheck.check_set(d / "c.smt2", _opts()) if r.kind == "link")
    assert not link.ok and any("not well sorted" in p for p in link.problems), link.problems


# -- C5: report.json's entry is the certificate's function ------------------------------------------------------


def _report(d: Path, name: str, entry: str) -> Path:
    funcs = [{"name": name, "orig_name": name, "entry": entry, "verdict": "PROVEN", "certificate": str(d / "c.smt2"),
              "certificate_extra": {s: str(d / f"c{s}") for s in (".lemmas.smt2", ".link.smt2", ".original.smt2",
                                                                    ".assumptions.smt2")}}]
    p = d / "report.json"
    p.write_text(json.dumps({"functions": funcs, "counts": {"PROVEN": 1}, "report_hmac": "00" * 32}))
    return p


def test_report_entry_pointing_at_another_functions_certificate_fails(clamp, tmp_path):
    """C5: parse_packet @ 0x401000 'proven' by c's genuine certificate."""
    d = _copy(clamp, tmp_path)
    _, mism, _ = recheck.check_report(_report(d, "parse_packet", "0x401000"), _opts())
    assert any("parse_packet @ 0x401000: the certificate is about original c @ 0x" in m for m in mism), mism
    assert any("'original c', not 'original parse_packet'" in m for m in mism), mism
    # The control: the entry the certificate is about.
    h = recheck.parse_header((d / "c.smt2").read_text())
    _, mism, _ = recheck.check_report(_report(d, "c", f"{h.a_addr:#x}"), _opts())
    assert not any("certificate is about" in m or "certificate's A is" in m for m in mism), mism


# -- C3: the loop bound and the feasibility file ------------------------------------------------------------------


def test_feasibility_file_about_another_function_fails(unrolled, tmp_path):
    """C3: the feasibility file's first line must name the certificate's pair."""
    d = _copy(unrolled, tmp_path)
    _edit(d / "str_len.feasible.smt2", lambda t: t.replace("original str_len vs recovered str_len",
                                                          "original memcpy vs recovered memcpy"))
    feas = next(r for r in recheck.check_set(d / "str_len.smt2", _opts()) if r.kind == "feasible")
    assert any("is not about 'original str_len vs recovered str_len (x86_64)'" in p for p in feas.problems), \
        feas.problems


def test_feasibility_query_for_another_bound_fails(unrolled, tmp_path):
    """C3: its K must be the header's UNROLLED K."""
    d = _copy(unrolled, tmp_path)
    _edit(d / "str_len.feasible.smt2", lambda t: re.sub(r"(; query: .*?)K=\d+", r"\1K=2", t))
    feas = next(r for r in recheck.check_set(d / "str_len.smt2", _opts()) if r.kind == "feasible")
    assert any("are not the header's UNROLLED K=" in p for p in feas.problems), feas.problems


def test_vacuous_feasibility_query_fails(strlen, tmp_path):
    """C3: BOUNDED relabelled UNROLLED, with a feasibility block of the named assumptions and `false`."""
    d = _copy(strlen, tmp_path)
    for n in ("str_len.smt2", "str_len.original.smt2"):
        _edit(d / n, lambda t: _drop_lines(t.replace("; BOUNDED: ", "; UNROLLED: K=8. was: ", 1),
                                           "; Paths past that bound"))
    orig = (d / "str_len.original.smt2").read_text()
    forms = recheck.top_level_forms(orig)
    decls = [f for f in forms if f.startswith("(declare-")]
    named = [f for f in forms if f.startswith("(assert") and ":named assume_" in f]
    (d / "str_len.feasible.smt2").write_text(
        "; drdoom feasibility queries for the certificate of original str_len vs recovered str_len (x86_64)\n"
        "; 1 queries.\n(set-logic QF_ABV)\n; query: an input reaches a path past the loop bound K=8\n(push 1)\n"
        + "\n".join(decls + named) + "\n(assert false)\n(check-sat)\n(pop 1)\n")
    results = recheck.check_set(d / "str_len.smt2", _opts())
    feas = next(r for r in results if r.kind == "feasible")
    assert not feas.ok
    # Format 2: the block shares nothing with the query's paths; format 3: it doesn't ask for drdoom_cut_K8.
    assert any("mentions none of the symbols" in p or "does not ask for exactly the cut paths" in p
               for p in feas.problems), feas.problems


def test_deleted_bound_lines(strlen, tmp_path):
    """C3: BOUNDED (K=8) with its bound lines deleted. A format-3 query states the bound (assume_cut_K8), and
    the header without it fails; a format-2 certificate can't show it, and recheck says the bound is read from
    the header comment."""
    d = _copy(strlen, tmp_path)
    for n in ("str_len.smt2", "str_len.original.smt2"):
        _edit(d / n, lambda t: _drop_lines(t, "; BOUNDED:", "; Paths past that bound"))
    results = recheck.check_set(d / "str_len.smt2", _opts())
    if "assume_cut_K" in (d / "str_len.smt2").read_text():
        assert any("header claims no bound" in p for p in results[0].problems), results[0].problems
    else:
        assert any("loop bound and the recursive-call rule would be marked only by header lines" in n
                   for n in results[0].notes), results[0].notes
    # Unedited, a format-2 BOUNDED certificate says where its bound comes from.
    results = recheck.check_set(strlen / "str_len.smt2", _opts())
    if "assume_cut_K" not in (strlen / "str_len.smt2").read_text():
        assert any("(K=8) is read from the header comment alone" in n for n in results[0].notes), results[0].notes


def _bound_query(k: int | None, extra: str = "") -> str:
    decls = "(declare-fun in_RSP () (_ BitVec 64))\n(declare-fun drdoom_cut_K8 () Bool)\n"
    cut = ("" if k is None else
           f"(assert (! (= drdoom_cut_K{k} (bvult in_RSP (_ bv5 64))) :named assume_cut_K{k}))\n")
    return decls + cut + extra + "(assert (bvult in_RSP (_ bv3 64)))\n(check-sat)\n"


def test_bound_stated_in_the_query_is_checked_against_the_header():
    """C3, format 3 (the logic, on hand-made queries): the header's K against the query's assume_cut_K."""
    def check(header: list[str], text: str):
        h = recheck.parse_header("\n".join(header) + "\n")
        named, _ = recheck.named_assertions(text)
        return recheck.bound_problems(h, text, named, "f.smt2")
    fmt3 = ["; drdoom certificate format 3"]
    bounded = fmt3 + ["; BOUNDED: proven for every input on which each loop runs at most 8 iterations"]
    unrolled = fmt3 + ["; UNROLLED: K=8. Paths past that bound are left out, and no input reaches one:"]
    assert check(bounded, _bound_query(8)) == ([], [])
    assert check(unrolled, _bound_query(8)) == ([], [])
    probs, _ = check(fmt3, _bound_query(8))
    assert any("header claims no bound" in p for p in probs), probs
    probs, _ = check(bounded, _bound_query(None))
    assert any("names no cut paths" in p for p in probs), probs
    probs, _ = check(fmt3 + ["; BOUNDED: ... at most 4 iterations"], _bound_query(8))
    assert any("K=4, the query's loop bound is K=8" in p for p in probs), probs
    # Not a definition, or the symbol used by another assumption: fails.
    bad = _bound_query(None, "(assert (! (= drdoom_cut_K8 (not drdoom_cut_K8)) :named assume_cut_K8))\n")
    probs, _ = check(bounded, bad)
    assert any("is not a definition" in p for p in probs), probs
    bad = _bound_query(None, "(assert (! (let ((drdoom_cut_K8 (bvult in_RSP (_ bv1 64)))) (= drdoom_cut_K8 "
                             "(bvult in_RSP (_ bv2 64)))) :named assume_cut_K8))\n")
    probs, _ = check(bounded, bad)           # a let that rebinds the symbol: an assertion, not a definition
    assert any("is not a definition" in p for p in probs), probs
    bad = _bound_query(8, "(assert (! drdoom_cut_K8 :named assume_A5_DF))\n")
    probs, _ = check(bounded, bad)
    assert any("mentions a loop-bound symbol" in p for p in probs), probs


def test_format3_bound_and_feasibility_tie(strlen, unrolled, tmp_path):
    """C3, format 3 (needs cert-writer.diff): a genuine BOUNDED and UNROLLED set state their bound in the query,
    the feasibility file carries the certificate's hashes and asks exactly for the cut paths."""
    if "assume_cut_K" not in (strlen / "str_len.smt2").read_text():
        pytest.skip("certificates from a writer without the loop bound in the query (cert-writer.diff)")
    assert _ok(recheck.check_set(strlen / "str_len.smt2", _opts()))
    d = _copy(unrolled, tmp_path)
    feas = d / "str_len.feasible.smt2"
    assert recheck.parse_header(feas.read_text()).sha_a is not None
    _edit(feas, lambda t: re.sub(r"(; sha256 A \(original bytes\): )[0-9a-f]", r"\g<1>0", t, count=1))
    f = next(r for r in recheck.check_set(d / "str_len.smt2", _opts()) if r.kind == "feasible")
    assert any("sha256 lines differ" in p for p in f.problems), f.problems
    shutil.copy(unrolled / "str_len.feasible.smt2", feas)
    _edit(feas, lambda t: t.replace("(assert\n drdoom_cut_K8)", "(assert\n (not drdoom_cut_K8))")
          .replace("(assert drdoom_cut_K8)", "(assert (not drdoom_cut_K8))"))
    f = next(r for r in recheck.check_set(d / "str_len.smt2", _opts()) if r.kind == "feasible")
    assert any("does not ask for exactly the cut paths" in p for p in f.problems), f.problems


# -- C4: the recursion rule ---------------------------------------------------------------------------------------


def test_vacuous_recursion_blocks_fail(fact, tmp_path):
    """C4: every block of fact.recursion.smt2 cut down to its declarations, its named assumptions and `false`
    (still unsat, header and counts intact)."""
    d = _copy(fact, tmp_path)

    def gut(m):
        forms = recheck.top_level_forms(m.group(2))
        keep = [f for f in forms if f.startswith("(declare-") or (f.startswith("(assert") and ":named assume_" in f)]
        return f"; {m.group(1)}\n(push 1)\n" + "\n".join(keep) + "\n(assert false)\n(check-sat)\n(pop 1)"
    _edit(d / "fact.recursion.smt2", lambda t: re.sub(recheck.BLOCK_PATTERNS["recursion"], gut, t, flags=re.S | re.M))
    rres = next(r for r in recheck.check_set(d / "fact.smt2", _opts()) if r.kind == "recursion")
    assert all(a == "unsat" for c in rres.checks for _, a, _ in c.blocks)
    assert not rres.ok
    assert any("side condition 0: mentions none of the symbols" in p for p in rres.problems), rres.problems


def test_deleted_recursion_marker(fact, tmp_path):
    """C4: the recursion file and the 'Recursive calls' line deleted. A format-3 query names the self-call's
    results self<k>_..., so recheck asks for both; a format-2 certificate reads as an ordinary proof, and
    recheck says the rule is marked by header lines alone."""
    d = _copy(fact, tmp_path)
    (d / "fact.recursion.smt2").unlink()
    for n in ("fact.smt2", "fact.original.smt2"):
        _edit(d / n, lambda t: _drop_lines(t, "; Recursive calls:", "; The loop bound is counted in each recursive"))
    results = recheck.check_set(d / "fact.smt2", _opts())
    if recheck.SELF_SYMBOL.search((d / "fact.original.smt2").read_text()):
        assert any("doesn't say they were proven by induction" in p for p in results[0].problems)
        assert any("recursion.smt2) are missing" in p for p in results[0].problems)
    else:
        assert any("the recursive-call rule would be marked only by header lines" in n for n in results[0].notes)
    # A genuine format-2 recursive certificate says so too.
    results = recheck.check_set(fact / "fact.smt2", _opts())
    if not recheck.SELF_SYMBOL.search((fact / "fact.original.smt2").read_text()):
        assert any("marked by its header line alone" in n for n in results[0].notes), results[0].notes


def test_self_call_symbols_need_the_rule():
    """C4, format 3 (the logic, on a hand-made query): a query declaring self<k>_ret needs the header line and
    the recursion file."""
    text = "(declare-fun self0_ret () (_ BitVec 64))\n(assert (= self0_ret self0_ret))\n(check-sat)\n"
    h = recheck.parse_header("; drdoom certificate format 3\n")
    probs, _ = recheck.self_call_problems(h, text, have_recursion=False)
    assert len(probs) == 2, probs
    h.recursive = True
    assert recheck.self_call_problems(h, text, have_recursion=True) == ([], [])


# -- C6: --object -------------------------------------------------------------------------------------------------


DOUBLED = "; A16 fit X86_64_32S: +start(own1_rodata_shift) +start(own1_rodata_shift) +c, c from 0x0 to 0x0"


def _double_fit(d: Path) -> None:
    for n in ("f.smt2", "f.original.smt2"):
        text = (d / n).read_text()
        m = re.search(r"^; A16 fit X86_64_32S: \+start\(own1_rodata_shift\) \+c, c from 0x0 to 0x0$", text, re.M)
        assert m, "the switch set's own .rodata fit"
        (d / n).write_text(text.replace(m.group(0), DOUBLED, 1))


def test_fit_line_naming_a_section_twice_fails(switch, tmp_path):
    """C6: a fit line with the rodata start twice (the section below 1 GiB, not 2 GiB). It compared equal to
    the link's one fit when only the first + and - section were compared."""
    d = _copy(switch, tmp_path)
    _double_fit(d)
    b = switch / "build"
    for objects in ([], [str(b / "f.o"), str(b / "f.own.elf")]):
        probs = _problems(recheck.check_set(d / "f.smt2", _opts(objects=objects)))
        assert any("is no relocation's" in p for p in probs), probs
        if objects:
            assert any("the A16 fit lines are not the fits of its relocations" in p for p in probs), probs


def test_object_alone_keeps_the_note(switch):
    """C6: with only <func>.o the sections and fits were not recomputed: the note stays."""
    results = recheck.check_set(switch / "f.smt2", _opts(objects=[str(switch / "build/f.o")]))
    assert _ok(results), _problems(results)
    assert any("taken as given (the object alone gives only the least alignments)" in n for n in _notes(results))


def test_build_files_next_to_the_certificate_are_used(switch, tmp_path):
    """C6: <stem>.o and <stem>.own.elf next to the certificate (where drdoom copies them with cert-writer.diff)
    are matched and used without --object; one of another build fails."""
    d = _copy(switch, tmp_path)
    shutil.copy(switch / "build/f.o", d / "f.o")
    shutil.copy(switch / "build/f.own.elf", d / "f.own.elf")
    results = recheck.check_set(d / "f.smt2", _opts())
    assert _ok(results) and not any("A16" in n for n in _notes(results)), (_problems(results), _notes(results))
    (d / "f.own.elf").write_bytes((d / "f.own.elf").read_bytes() + b"\0")
    probs = _problems(recheck.check_set(d / "f.smt2", _opts()))
    assert any("f.own.elf: its sha256 is neither" in p for p in probs), probs


def test_object_files_are_matched_per_certificate(switch, strlen, tmp_path, capsys):
    """C6: a folder with two placed certificates and the build files of one: the other is not failed for
    them. A file that is no certificate's build fails the run."""
    d = tmp_path / "out"
    d.mkdir()
    for src in (switch, strlen):
        for p in src.glob("*.smt2"):
            shutil.copy(p, d / p.name)
    b = switch / "build"
    args = [str(d), "--no-cvc5", "--timeout", "120", "--object", str(b / "f.o"), "--object", str(b / "f.own.elf")]
    assert recheck.main(args) == 0, capsys.readouterr().out[-3000:]
    out = capsys.readouterr().out
    assert recheck.main([str(d), "--no-cvc5", "--timeout", "120", "--object", str(strlen / "build/orig.elf")]) == 1
    out = capsys.readouterr().out
    assert "orig.elf: its sha256 is neither the A16 object nor the placement link of any certificate" in out, out


# -- C2: the assumptions are drdoom's -------------------------------------------------------------------------------


def test_never_returns_lines_are_read():
    """The A12 and A18 lines are comments, as the ASSUMES lines are: recheck reads them, compares them between
    the main and the original query, and names A18's library functions in a note."""
    h = recheck.parse_header("; drdoom equivalence certificate (x86_64)\n"
                             "; never returns (A12): stub for abort (0x401020) never returns: ...\n"
                             "; never returns (A18): abort: abort is imported and declared noreturn (...)\n"
                             "; never returns (A18): exit: exit is imported and declared noreturn (...)\n"
                             "(set-logic QF_ABV)\n(assert (! true :named assume_A2_align))\n")
    assert h.noreturn_code == ["stub for abort (0x401020) never returns: ..."]
    assert h.noreturn_library == ["abort", "exit"]


@pytest.mark.parametrize("name,stem", [("clamp", "c"), ("strlen", "str_len"), ("fact", "fact"), ("switch", "f")])
def test_never_returns_line_in_one_query_only_fails(request, tmp_path, name, stem):
    src = request.getfixturevalue(name)
    if not (src / f"{stem}.original.smt2").exists():
        pytest.skip("not normalised: no original query to compare with")
    d = _copy(src, tmp_path)
    line = "; never returns (A18): abort: abort is imported and declared noreturn (planted)"
    _edit(d / f"{stem}.smt2", lambda t: t.replace("\n", "\n" + line + "\n", 1))
    results = recheck.check_set(d / f"{stem}.smt2", _opts())
    assert not _ok(results)
    assert any("'never returns' lines" in p for p in _problems(results)), _problems(results)
    assert any("A18" in n and "abort" in n for n in _notes(results)), _notes(results)


def _with_assumption(add_xor: Path, tmp_path: Path, line: str) -> Path:
    """a + b vs a ^ b with one more named assumption before the question (and the normalised header lines
    dropped, so the query stands alone)."""
    d = _copy(add_xor, tmp_path)
    text = _drop_lines((d / "g.smt2").read_text(), *NORM)
    a, _ = _question_span(text)
    (d / "g.smt2").write_text(text[:a] + line + "\n" + text[a:])
    return d


@pytest.mark.parametrize("name", ["assume_A3_RDI_value", "assume_extra"])
def test_added_assumption_of_an_unknown_name_fails(add_xor, tmp_path, name):
    """C2: a + b equals a ^ b when the first argument is 0. That one added assumption made the query unsat
    (the assumptions alone still sat), and recheck passed it."""
    d = _with_assumption(add_xor, tmp_path, f"(assert (! (= ((_ extract 31 0) in_RDI) (_ bv0 32)) :named {name}))")
    results = recheck.check_set(d / "g.smt2", _opts())
    assert all(c.all_are("unsat") for c in results[0].checks)    # the edit works on the solvers ...
    probs = results[0].problems                                   # ... and recheck refuses it
    assert any(name in p and ("not one of the assumptions drdoom states" in p or "names no argument register" in p)
               for p in probs), probs


def test_narrowed_generic_assumption_fails(clamp, tmp_path):
    """C2: assume_A2_low with a stack pointer of at least 4 GiB instead of 64 KiB (in both queries, so the link
    still holds): recheck rebuilds A2 from its own constants."""
    d = _copy(clamp, tmp_path)
    for n in ("c.smt2", "c.original.smt2"):
        _edit(d / n, lambda t: t.replace("(bvuge in_RSP (_ bv65536 64)) :named assume_A2_low",
                                         "(bvuge in_RSP (_ bv4294967296 64)) :named assume_A2_low"))
    assert "4294967296" in (d / "c.original.smt2").read_text()
    probs = _problems(recheck.check_set(d / "c.smt2", _opts()))
    assert any("assume_A2_low says something other than drdoom's assumption" in p for p in probs), probs


def _code_a(d: Path) -> str:
    """--code-a BINARY@OFFSET for the set's original function."""
    binary = d / "build/orig.elf"
    h = recheck.parse_header((d / "f.smt2").read_text())
    _, _, secs, _ = recheck.read_elf(binary.read_bytes())
    s = next(s for s in secs if s.addr <= h.a_addr < s.addr + s.size and s.type == 1)
    return f"{binary}@{s.offset + h.a_addr - s.addr:#x}"


def test_read_only_data_assumptions_are_compared_with_the_binary(switch, tmp_path):
    """C2: the switch's jump table is read-only data the proof assumes (assume_rodata_<addr>). With the original
    binary given, every byte is compared with it; one edited byte fails."""
    results = recheck.check_set(switch / "f.smt2", _opts(code_a=_code_a(switch)))
    assert _ok(results), _problems(results)
    assert not any("read-only data" in n for n in _notes(results)), _notes(results)
    d = _copy(switch, tmp_path)
    orig = (d / "f.original.smt2").read_text()
    m = re.search(r"\(= \(_ bv(\d+) 8\) (\?x\d+)\)\) :named (assume_rodata_0x[0-9a-f]+)\)", orig)
    assert m, "a read-only data assumption"
    new = m.group(0).replace(f"(_ bv{m.group(1)} 8)", f"(_ bv{(int(m.group(1)) + 1) % 256} 8)")
    for n in ("f.smt2", "f.original.smt2"):
        _edit(d / n, lambda t: t.replace(m.group(0), new))
    probs = _problems(recheck.check_set(d / "f.smt2", _opts(code_a=_code_a(d))))
    assert any("read-only data assumption(s) don't hold" in p and m.group(3) in p for p in probs), probs


def test_output_says_what_a_pass_does_not_show(add_xor, tmp_path, capsys):
    """C2: a question edited after the fact can't be caught from the files: nothing ties it to the hashed bytes.
    a + b vs a ^ b with its question replaced by `false` (and the normalised header lines dropped) passes, with
    drdoom's own hashes and assumptions; recheck says plainly what a pass does not show. (Only re-deriving the
    query with drdoom catches this edit: cert-redteam.md C2.)"""
    d = _copy(add_xor, tmp_path)

    def false_question(t: str) -> str:
        t = _drop_lines(t, *NORM)
        a, b = _question_span(t)
        return t[:a] + "(assert false)" + t[b:]
    _edit(d / "g.smt2", false_question)
    code = recheck.main([str(d / "g.smt2"), "--no-cvc5", "--timeout", "120"])
    out = capsys.readouterr().out
    assert "What it does not show: that these are the files drdoom wrote" in out, out
    assert "a question edited after the fact" in out and "(or `false`) passes" in out
    assert code == 0, out
