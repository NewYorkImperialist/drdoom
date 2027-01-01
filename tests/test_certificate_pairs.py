"""Certificates of a proof split one path pair (or one compared part) at a time, what their blocks may make a
solver run, and the placement of the C's own sections (A16).

Split from test_certificate_hardening.py (which holds the shared helpers) so that neither file runs past the fast
tier's per-file time budget in CI.
"""

from __future__ import annotations

import dataclasses
import re
from pathlib import Path

import pytest
import z3

from drdoom import equiv
from drdoom.equiv import BOUNDED, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import _pair, original
from tests.test_certificate_hardening import H, STR_LEN, _double, _opts, _problems, _write, recheck, str_len_orig  # noqa: F401

# -- 6. a proof split one path pair, or one compared part, at a time ----------------------------------------


def _split_proof(str_len_orig, parted: bool) -> equiv.Result:
    """str_len's loop proof as if the whole query ran out of budget (and, if parted, every pair with several
    compared parts too, so those are proven one part at a time)."""
    real = equiv._pair_check

    def pair_check(s):
        if parted and len(equiv._pair_parts(s.assertions()[-1])) > 1:
            return z3.unknown
        return real(s)
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(equiv, "_main_check", lambda s: z3.unknown)
        mp.setattr(equiv, "_pair_check", pair_check)
        r = _pair(str_len_orig, "str_len", H + STR_LEN, S(8, [8]), {}, []).prove()
    assert r.verdict == BOUNDED and r.pairs_smt2, (r.verdict, r.reason)
    return r


@pytest.fixture(scope="module")
def parted_proof(str_len_orig):
    r = _split_proof(str_len_orig, parted=True)
    assert re.search(r"^; pair \d+ part 1$", r.pairs_smt2, re.M), "no pair was proven part by part"
    return r


def _pairs_result(results):
    return next(x for x in results if x.kind == "pairs")


def test_split_certificate_rechecks(tmp_path, str_len_orig):
    r = _split_proof(str_len_orig, parted=False)
    assert " part 0\n" not in r.pairs_smt2
    results = recheck.check_set(_write(r, tmp_path), _opts())
    assert all(x.ok for x in results), [(x.path.name, x.problems) for x in results]


def test_parted_certificate_rechecks(tmp_path, parted_proof):
    """Pairs proven one compared part at a time: recheck runs every part and cover block, counts the pairs
    by index against the header and links the blocks to the main query."""
    results = recheck.check_set(_write(parted_proof, tmp_path), _opts())
    assert all(x.ok for x in results), [(x.path.name, x.problems) for x in results]
    pairs = _pairs_result(results)
    names = [n for n, _, _ in pairs.checks[0].blocks]
    assert any(n.endswith(" covered by its parts") for n in names), names
    assert any(" part " in n for n in names) and len(names) > int(re.search(
        r"^; (\d+) path pairs", parted_proof.pairs_smt2, re.M).group(1)), names


def _drop_block(text: str, name: str) -> str:
    out, n = re.subn(rf"^; {re.escape(name)}\n\(push 1\)\n.*?\n\(pop 1\)\n", "", text, count=1, flags=re.S | re.M)
    assert n == 1, name
    return out


@pytest.mark.parametrize("which", ["first", "last"])
def test_parted_certificate_without_a_part_fails_recheck(tmp_path, parted_proof, which):
    text = parted_proof.pairs_smt2
    i, m = max(((int(a), int(b)) for a, b in re.findall(r"^; pair (\d+) part (\d+)$", text, re.M)),
               key=lambda t: t[1])
    main = _write(parted_proof, tmp_path)
    (tmp_path / "f.pairs.smt2").write_text(_drop_block(text, f"pair {i} part {0 if which == 'first' else m}"))
    pairs = _pairs_result(recheck.check_set(main, _opts()))
    assert not pairs.ok
    want = "not numbered" if which == "first" else "cover block names"
    assert any(want in p for p in pairs.problems), pairs.problems


def test_parted_certificate_without_its_cover_block_fails_recheck(tmp_path, parted_proof):
    text = parted_proof.pairs_smt2
    i = re.search(r"^; pair (\d+) covered by its parts$", text, re.M).group(1)
    main = _write(parted_proof, tmp_path)
    (tmp_path / "f.pairs.smt2").write_text(_drop_block(text, f"pair {i} covered by its parts"))
    pairs = _pairs_result(recheck.check_set(main, _opts()))
    assert not pairs.ok
    assert any(f"pair {i} is proven part by part but has 0" in p for p in pairs.problems), pairs.problems


def test_check_pairs_reads_a_parted_certificate(parted_proof):
    n, bad = equiv.check_pairs(parted_proof.pairs_smt2)
    assert n == len(re.findall(r"^\(check-sat\)", parted_proof.pairs_smt2, re.M)) and not bad, bad


@pytest.mark.parametrize("which", ["first part", "last part", "cover"])
def test_check_pairs_catches_a_missing_part_or_cover(parted_proof, which):
    """drdoom's own re-check finds the shape problems recheck finds, though every block left is still unsat."""
    text = parted_proof.pairs_smt2
    i, m = max(((int(a), int(b)) for a, b in re.findall(r"^; pair (\d+) part (\d+)$", text, re.M)),
               key=lambda t: t[1])
    name, want = {
        "first part": (f"pair {i} part 0", "not numbered"),
        "last part": (f"pair {i} part {m}", "cover block names"),
        "cover": (f"pair {i} covered by its parts", f"pair {i} is proven part by part but has 0"),
    }[which]
    n, bad = equiv.check_pairs(_drop_block(text, name))
    assert not any(b.endswith(("(sat)", "(unknown)")) for b in bad), bad
    assert any(want in b for b in bad), bad


def test_check_pairs_catches_a_missing_whole_pair(str_len_orig):
    text = _split_proof(str_len_orig, parted=False).pairs_smt2
    last = re.findall(r"^; pair (\d+)$", text, re.M)[-1]
    assert not equiv.check_pairs(text)[1]
    bad = equiv.check_pairs(_drop_block(text, f"pair {last}"))[1]
    assert any("header says" in b for b in bad), bad
    bad = equiv.check_pairs(_drop_block(text, "pair 0"))[1]
    assert any("not numbered" in b for b in bad), bad


# -- 7. what a pairs (or lemma) file may make a solver run ---------------------------------------------------


def _toy_split(tmp_path, parted=None) -> tuple[Path, str]:
    """A small split proof: y = 0 and x < 100 are the assumptions; pair 0 is x < 10 and x = 20, pair 1 is x > 50
    and (x = 5 or x = 200), both unsat. Returns (main path, pairs text); parted={1: 2} proves pair 1 by parts."""
    x, y = z3.BitVecs("x_0 y_0", 8)
    assume = [y == 0, z3.ULT(x, 100)]
    pairs = [z3.And(z3.ULT(x, 10), x == 20), z3.And(z3.UGT(x, 50), z3.Or(x == 5, x == 200))]
    s = z3.Solver()
    s.add(*assume, z3.Or(*pairs))
    main = tmp_path / "f.smt2"
    main.write_text(s.to_smt2())
    return main, equiv.pairs_certificate(s.to_smt2(), assume, pairs, "toy", parted=parted)


def _recheck_pairs(main: Path, text: str):
    (main.parent / "f.pairs.smt2").write_text(text)
    return _pairs_result(recheck.check_set(main, _opts()))


def _with_pair_0(text: str, body: str) -> str:
    out, n = re.subn(r"^; pair 0\n\(push 1\)\n.*?\n\(pop 1\)$", lambda m: f"; pair 0\n(push 1)\n{body}\n(pop 1)", text,
                     count=1, flags=re.S | re.M)
    assert n == 1
    return out


@pytest.mark.parametrize("parted", [None, {1: 2}])
def test_toy_split_certificate_rechecks(tmp_path, parted):
    """Both a whole-pair file and a mixed one (pair 0 whole, pair 1 by parts) recheck."""
    main, text = _toy_split(tmp_path, parted)
    assert ("; pair 1 part 1\n" in text) == bool(parted)
    pairs = _recheck_pairs(main, text)
    assert pairs.ok, pairs.problems


# The review's tricks (pair-parts review, F1b): each makes the z3 command line answer
# unsat for a block whose assertion the link reads as `true`, or makes the link read a different formula.
TRICKS = {
    "echo then exit": ('(assert true)\n(echo "unsat")\n(exit)\n(check-sat)', "a echo command"),
    "output to /dev/null": ('(assert true)\n(echo "unsat")\n(set-option :regular-output-channel "/dev/null")\n'
                            "(check-sat)", "a set-option command"),
    "spaced assert": ("(assert true)\n( assert false)\n(check-sat)", "not written (name ...)"),
    "check-sat in a quoted symbol": ("(assert true)\n(set-info :source |\n(check-sat)\n|)\n(check-sat-assuming (false))",
                                     "a set-info command"),
    "reset and define": ("(reset)\n(define-fun x () (_ BitVec 8) #x00)\n(assert (not (= x #x00)))\n(check-sat)",
                         "a reset command"),
}


@pytest.mark.parametrize("trick", list(TRICKS))
def test_pairs_block_commands_are_refused(tmp_path, trick):
    body, want = TRICKS[trick]
    main, text = _toy_split(tmp_path)
    pairs = _recheck_pairs(main, _with_pair_0(text, body))
    assert not pairs.ok
    assert any(want in p for p in pairs.problems), pairs.problems


def test_check_sat_assuming_and_define_fun_are_refused_in_a_block(tmp_path):
    main, text = _toy_split(tmp_path)
    for body, want in (("(assert true)\n(check-sat-assuming (false))", "a check-sat-assuming command"),
                       ("(define-fun z () Bool false)\n(assert z)\n(check-sat)", "a define-fun command"),
                       ("(declare-fun z () Bool)\n(assert (and z (not z)))\n(check-sat)", "a declare-fun command")):
        pairs = _recheck_pairs(main, _with_pair_0(text, body))
        assert not pairs.ok and any(want in p for p in pairs.problems), (body, pairs.problems)


def test_pairs_prelude_must_be_the_main_declarations_and_assumptions(tmp_path):
    """F1: a declared constant turned into a define-fun that contradicts an assumption (y = 0) makes every
    block unsat for no reason, while the link, which reads the main's declarations, still holds."""
    main, text = _toy_split(tmp_path)
    tampered = text.replace("(declare-fun y_0 () (_ BitVec 8))", "(define-fun y_0 () (_ BitVec 8) #x01)")
    assert tampered != text
    pairs = _recheck_pairs(main, tampered)
    assert not pairs.ok
    assert any("define-fun" in p for p in pairs.problems), pairs.problems
    assert any("declarations are not exactly" in p for p in pairs.problems), pairs.problems
    # An extra shared assertion (here a contradiction) is refused too, though every block is then unsat.
    extra = text.replace("\n; pair 0\n", "\n(assert (= y_0 #x01))\n; pair 0\n", 1)
    pairs = _recheck_pairs(main, extra)
    assert any("shared assertions are not" in p for p in pairs.problems), pairs.problems


def test_lemma_block_commands_are_refused():
    r = _double()
    first = re.search(r"^; lemma: .*?\n\(push 1\)\n", r.lemmas_smt2, re.M)
    tampered = r.lemmas_smt2[:first.end()] + '(echo "unsat")\n(exit)\n' + r.lemmas_smt2[first.end():]
    _, _, problems = recheck.split_blocks(tampered, "lemmas")
    assert any("a echo command" in p for p in problems), problems
    assert not recheck.split_blocks(r.lemmas_smt2, "lemmas")[2]


def test_only_check_sat_answers_count():
    z3_cmd = recheck.find_z3(None)
    if z3_cmd is None:
        pytest.skip("no z3 program for recheck")
    answers, err, _ = recheck.run_z3(z3_cmd, '(echo "hello")\n(assert false)\n(check-sat)\n', 10)
    assert answers == ["unsat"] and "unexpected output" in err, (answers, err)
    c = recheck.z3_check(z3_cmd, [("b", '(echo "unsat")\n(assert true)\n(check-sat)\n')], 10, 1)
    assert c.error and not c.all_are("unsat"), (c.error, c.blocks)


def test_link_rejects_part_or_cover_terms_that_are_not_the_pairs(tmp_path):
    """F2's reproducer, on recheck: the pair (x < 10 and (x = 5 or x = 20)) is sat, but its part blocks are
    replaced by an unsat term (and then the cover block too). Every block is unsat and the shape is right; only
    the link (main AND NOT (shared AND some block)), which is sat, shows the file proves nothing."""
    x = z3.BitVec("x_0", 8)
    assume = [z3.ULT(x, 100)]
    d = z3.And(z3.ULT(x, 10), z3.Or(x == 5, x == 20))
    s = z3.Solver()
    s.add(*assume, d)
    main = tmp_path / "f.smt2"
    main.write_text(s.to_smt2())
    text = equiv.pairs_certificate(s.to_smt2(), assume, [d], "toy", parted={0: 2})
    fake = "(assert (and (bvult x_0 #x0a) (= x_0 #x14)))"
    for blocks in (["pair 0 part 0", "pair 0 part 1"], ["pair 0 part 0", "pair 0 part 1", "pair 0 covered by its parts"]):
        tampered = text
        for name in blocks:
            tampered, n = re.subn(rf"^; {name}\n\(push 1\)\n.*?\n\(check-sat\)",
                                  f"; {name}\n(push 1)\n{fake}\n(check-sat)", tampered, count=1, flags=re.S | re.M)
            assert n == 1
        pairs = _recheck_pairs(main, tampered)
        assert pairs.checks[0].all_are("unsat"), pairs.checks[0].blocks
        assert not pairs.ok
        assert any("not linked" in p and "answers sat" in p for p in pairs.problems), (blocks, pairs.problems)


# -- the placement of the C's own sections (A16): rebuilt from the header, so a narrowed one is caught --------
# (red team of A16, F3 and F4)

A16_SWITCH = ("int f(unsigned x, int a) { switch (x) { case 0: return a + 1; case 1: return a * 3; case 2: return "
              "a - 7; case 3: return a ^ 5; case 4: return a << 2; case 5: return a >> 1; case 6: return ~a; "
              "case 7: return a * a; default: return 0; } }\n")


@pytest.fixture(scope="module", params=["x86_64-elf", "aarch64-elf"])
def placed_switch(request):
    """A PROVEN placed certificate set: the C's own jump table, read through the placement."""
    img = original(A16_SWITCH, request.param)
    r = _pair(img, "f", A16_SWITCH, S(4, [4, 4]), {}, []).prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert "assume_A16_" in r.smt2
    return r


def _narrowed(text: str) -> str:
    """Every own section pinned to drdoom's layout, under the align assertions' names."""
    out, n = re.subn(r"\(assert \(! (.*?) :named (assume_A16_(\d+)_\w+?_align)\)\)",
                     lambda m: f"(assert (! (= {re.search(r'own' + m.group(3) + r'_[A-Za-z0-9_]*_shift', text).group(0)}"
                               f" (_ bv0 64)) :named {m.group(2)}))", text, flags=re.S)
    assert n
    return out


def test_placed_certificate_set_rechecks(tmp_path, placed_switch):
    results = recheck.check_set(_write(placed_switch, tmp_path), _opts())
    assert all(x.ok for x in results), [(x.path.name, x.problems) for x in results]


def test_narrowed_placement_fails_recheck(tmp_path, placed_switch):
    main = _write(placed_switch, tmp_path)
    for name in ("f.smt2", "f.original.smt2"):
        p = tmp_path / name
        if p.exists():
            p.write_text(_narrowed(p.read_text()))
    probs = _problems(recheck.check_set(main, _opts()))
    assert any("A16" in p and "narrow" in p for p in probs), probs


def test_placement_without_its_header_lines_fails_recheck(tmp_path, placed_switch):
    main = _write(placed_switch, tmp_path)
    for p in tmp_path.glob("f*.smt2"):
        p.write_text("\n".join(ln for ln in p.read_text().split("\n") if not ln.startswith("; A16 ")))
    probs = _problems(recheck.check_set(main, _opts()))
    assert any("A16" in p for p in probs), probs


def test_sent_back_query_narrowed_to_drdoom_layout_fails_recheck(tmp_path):
    """The red team's tamper: a pair drdoom sends back (it differs only away from drdoom's layout), with its
    placement pinned to drdoom's layout and the normalisation lines dropped, was answered `ok`."""
    from tests.test_x86_literals import GV, _own_plus_opaque
    img = original(GV + "long f(long x) { return (long)&gv[1]; }\n", "x86_64-elf")
    r = _pair(img, "f", _own_plus_opaque(img, img.symbols["gv"] + 4), S(8, [8]), {}, []).prove()
    assert r.verdict == equiv.UNSUPPORTED and r.placed and r.smt2, (r.verdict, r.reason)
    text = _narrowed(r.smt2)
    text = "\n".join(ln for ln in text.split("\n") if not ln.startswith(("; Bit-vector arithmetic", "; <name>.")))
    main = tmp_path / "f.smt2"
    main.write_text(text)
    probs = _problems(recheck.check_set(main, _opts()))
    assert any("A16" in p and "narrow" in p for p in probs), probs


def test_placement_variable_outside_a16_fails_recheck(tmp_path, placed_switch):
    main = _write(placed_switch, tmp_path)
    for name in ("f.smt2", "f.original.smt2"):
        p = tmp_path / name
        if p.exists():
            t = p.read_text()
            t, n = re.subn(r":named assume_A16_0_(\w+?)_align\)", r":named assume_A2_extra)", t, count=1)
            assert n
            p.write_text(t)
    probs = _problems(recheck.check_set(main, _opts()))
    assert any("assume_A2_extra" in p for p in probs), probs


def test_placed_certificate_rechecks_with_cvc5(tmp_path, placed_switch):
    """F4: the own table is a constant array, which cvc5 reads only with arrays-exp."""
    if not recheck.cvc5_available():
        pytest.skip("cvc5 is not installed")
    o = _opts()
    o = dataclasses.replace(o, use_cvc5=True)
    results = recheck.check_set(_write(placed_switch, tmp_path), o)
    assert all(x.ok for x in results), [(x.path.name, x.problems, [(c.solver, c.error, c.unreadable)
                                                                    for c in x.checks]) for x in results]


# -- round 2 (a16-redteam2.md, G1): the "; A16" lines themselves, checked where recheck can --------------------

def _sent_back(tmp_path):
    """The F1 pair (an own address through a zero-extended field), sent back: its certificate is sat, and the
    build folder holding the object and the placement link."""
    img = original("unsigned long f(void) { return 0; }\n", "x86_64-elf")
    pair = _pair(img, "f", "static const char tbl[16] = {1, 2, 3};\n"
                           "unsigned long f(void) { return (unsigned long)tbl >> 31; }\n", S(8, []), {}, [])
    r = pair.prove()
    assert r.verdict == equiv.UNSUPPORTED and r.placed, (r.verdict, r.reason)
    return r, pair.rec.path.parent


def _drop_normalised(text: str) -> str:
    return "\n".join(ln for ln in text.split("\n") if not ln.startswith(("; Bit-vector arithmetic", "; <name>.")))


def _recheck_text(tmp_path, text: str, **kw):
    main = tmp_path / "f.smt2"
    main.write_text(text)
    return _problems(recheck.check_set(main, _opts(**kw)))


def test_alignment_claimed_in_header_and_assertion_fails_recheck(tmp_path):
    """The red team's tamper: .rodata claimed aligned to 2**46, in the header line and the align assertion."""
    r, _ = _sent_back(tmp_path)
    text, n = re.subn(r"(; A16 section own1_rodata_shift: at 0x[0-9a-f]+, 0x[0-9a-f]+ bytes, aligned to )0x[0-9a-f]+",
                      r"\g<1>0x400000000000", _drop_normalised(r.smt2))
    assert n == 1
    text, n = re.subn(r"\(assert \(! (.*?) :named assume_A16_1_rodata_align\)\)",
                      f"(assert (! (= (bvand own1_rodata_shift {_bv64(2**46 - 1)}) {_bv64(0)}) "
                      ":named assume_A16_1_rodata_align))", text, flags=re.S)
    assert n == 1
    probs = _recheck_text(tmp_path, text)
    assert any("alignment" in p for p in probs), probs


def _bv64(v: int) -> str:
    return f"(_ bv{v % 2**64} 64)"


def test_keep_out_line_that_is_no_segment_fails_recheck(tmp_path):
    r, _ = _sent_back(tmp_path)
    text = _drop_normalised(r.smt2).replace("; A16 stack:", "; A16 keep out: 0x80000000 to 0x100000000\n; A16 stack:", 1)
    probs = _recheck_text(tmp_path, text)
    assert any("keep-out" in p for p in probs), probs


def test_fit_line_the_object_never_had_fails_recheck_with_the_build_files(tmp_path):
    """Without the build files recheck takes fit lines as given; with --object it recomputes them."""
    r, folder = _sent_back(tmp_path)
    objs = [str(folder / "f.o"), str(folder / "f.own.elf")]
    assert all(Path(p).is_file() for p in objs)
    genuine = _recheck_text(tmp_path, _drop_normalised(r.smt2), objects=objs)
    assert not any("A16" in p for p in genuine), genuine
    text = _drop_normalised(r.smt2).replace(
        "; A16 keep out:", "; A16 fit X86_64_32S: +start(own1_rodata_shift) +c, c from 0x0 to 0x0\n; A16 keep out:", 1)
    probs = _recheck_text(tmp_path, text, objects=objs)
    assert any("fit lines" in p for p in probs), probs


def test_build_file_that_is_not_the_headers_fails_recheck(tmp_path):
    r, folder = _sent_back(tmp_path)
    other = tmp_path / "other.o"
    other.write_bytes((folder / "f.o").read_bytes() + b"\0")
    probs = _recheck_text(tmp_path, _drop_normalised(r.smt2), objects=[str(other)])
    assert any("neither the header's object" in p for p in probs), probs
