"""Certificates that check out (unsat) only if they answer the real question.

The holes closed here (recheck/README.md, "What it checks"): a normalised certificate accepted without
its original or without anything tying the two together; assumptions that contradict each other, so that
every query is unsat; a header that says nothing of the code it is about; the feasibility queries that turn
a cut loop into PROVEN; and drdoom's own lemma re-check missing blocks that recheck counts.
"""

from __future__ import annotations

import hashlib
import importlib.util
import re
import sys
from pathlib import Path

import pytest
import z3

from drdoom import equiv
from drdoom.arch import X86_64
from drdoom.equiv import BOUNDED, PROVEN, UNKNOWN
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

ROOT = Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location("recheck", ROOT / "recheck" / "recheck.py")
recheck = importlib.util.module_from_spec(_spec)
sys.modules["recheck"] = recheck            # dataclasses look their module up there
_spec.loader.exec_module(recheck)

# x86-64: lea eax, [rdi+rdi]; ret   vs   add edi, edi; mov eax, edi; ret
DOUBLE_A = bytes.fromhex("8d043f" "c3")
DOUBLE_B = bytes.fromhex("01ff" "89f8" "c3")
H = "#include <stdint.h>\n#include <stddef.h>\n"
STR_LEN = "size_t str_len(const char *s) { const char *p = s; while (*p) p++; return (size_t)(p - s); }"
TARGET = (ROOT / "examples" / "target.c").read_text()


def _double(**kw) -> equiv.Result:
    return equiv.check(X86_64, equiv.Version(DOUBLE_A, 0x100000, "original"),
                       equiv.Version(DOUBLE_B, equiv.RECOMPILED_BASE, "recompiled"), S(4, [4]), **kw)


def _write(r: equiv.Result, folder: Path, stem: str = "f") -> Path:
    main = folder / f"{stem}.smt2"
    main.write_text(r.smt2)
    for suffix, text in equiv.certificate_files(r).items():
        (folder / f"{stem}{suffix}").write_text(text)
    return main


def _opts(**kw):
    z3_cmd = recheck.find_z3(None)
    if z3_cmd is None:
        pytest.skip("no z3 program for recheck")
    return recheck.Options(z3_cmd, 60, False, False, 2, True, 60, **kw)


def _problems(results) -> list[str]:
    return [p for r in results for p in r.problems]


@pytest.fixture(scope="module")
def str_len_orig():
    return original(TARGET, "x86_64-elf")


# -- 2. assumptions that contradict each other ------------------------------------------------------------


def test_contradictory_assumptions_give_no_proven():
    """Two read-only images that disagree about one byte: no entry state satisfies the assumptions, so the
    query is unsat for every pair of functions. That must not come out PROVEN."""
    r = _double(rodata=[(0x200000, b"\x01"), (0x200000, b"\x02")])
    assert r.verdict == UNKNOWN, (r.verdict, r.reason)
    assert "contradict" in r.reason, r.reason
    # The exported assumptions query shows it: unsat (a sound one must be sat).
    assert r.assumptions_smt2 and "assume_rodata_0x200000" in r.assumptions_smt2
    s = z3.Solver()
    s.from_string(r.assumptions_smt2)
    assert s.check() == z3.unsat
    # The same functions with consistent assumptions are PROVEN, and their assumptions query is sat.
    ok = _double(rodata=[(0x200000, b"\x01")])
    assert ok.verdict == PROVEN, (ok.verdict, ok.reason)
    s = z3.Solver()
    s.from_string(ok.assumptions_smt2)
    assert s.check() == z3.sat


def test_undecided_assumptions_give_no_proven(monkeypatch):
    monkeypatch.setattr(equiv, "_assumption_check", lambda s: z3.unknown)
    r = _double()
    assert r.verdict == UNKNOWN and "assumptions" in r.reason, (r.verdict, r.reason)


def test_assumptions_are_named_apart_from_the_question():
    r = _double()
    assert r.verdict == PROVEN
    for text in (r.smt2, r.original_smt2):
        named, rest = recheck.named_assertions(text)
        assert len(rest) == 1, rest                     # exactly one question
        names = [n for n, _ in named]
        assert "assume_A2_align" in names and "assume_A3_RDI" in names and "assume_A5_DF" in names, names
        assert len(set(names)) == len(names)
    assert recheck.named_assertions(r.smt2)[0][0][0] == recheck.named_assertions(r.assumptions_smt2)[0][0][0]


def test_recheck_fails_contradictory_named_assumptions(tmp_path):
    """recheck builds the assumptions-only query from the certificate's own named assertions: a certificate
    whose assumptions contradict each other fails even if no .assumptions.smt2 file says so."""
    r = _double()
    main = _write(r, tmp_path)
    (tmp_path / "f.assumptions.smt2").unlink()
    bad = re.sub(r"\(assert \(! (.*?) :named assume_A2_low\)\)", "(assert (! false :named assume_A2_low))",
                 r.smt2, count=1, flags=re.S)
    assert bad != r.smt2
    main.write_text(bad)
    (tmp_path / "f.original.smt2").write_text(
        re.sub(r"\(assert \(! (.*?) :named assume_A2_low\)\)", "(assert (! false :named assume_A2_low))",
               r.original_smt2, count=1, flags=re.S))
    probs = _problems(recheck.check_set(main, _opts()))
    assert any("assumptions alone" in p for p in probs), probs


# -- 1. a rewritten certificate needs its original, and a link to it ----------------------------------------


def test_fresh_certificate_set_rechecks(tmp_path):
    r = _double()
    assert r.link_smt2 and r.lemmas_smt2 and r.original_smt2
    results = recheck.check_set(_write(r, tmp_path), _opts())
    assert all(x.ok for x in results), [(x.path.name, x.problems) for x in results]
    assert {x.kind for x in results} >= {"query", "lemmas", "link", "assumptions", "original"}


def test_missing_original_fails_recheck(tmp_path):
    r = _double()
    main = _write(r, tmp_path)
    (tmp_path / "f.original.smt2").unlink()
    results = recheck.check_set(main, _opts())
    assert not results[0].ok
    assert any("original.smt2 is missing" in p for p in results[0].problems), results[0].problems


def test_missing_original_fails_even_for_a_legacy_certificate(tmp_path):
    """--allow-legacy lets a format-1 certificate pass without what it couldn't carry yet, never without
    its original."""
    r = _double()
    legacy = "\n".join(ln for ln in r.smt2.split("\n") if not ln.startswith("; drdoom certificate format"))
    main = tmp_path / "f.smt2"
    main.write_text(legacy)
    (tmp_path / "f.lemmas.smt2").write_text(r.lemmas_smt2)
    results = recheck.check_set(main, _opts(allow_legacy=True))
    assert any("original.smt2 is missing" in p for p in results[0].problems), results[0].problems


def test_missing_link_fails_recheck(tmp_path):
    r = _double()
    main = _write(r, tmp_path)
    (tmp_path / "f.link.smt2").unlink()
    results = recheck.check_set(main, _opts())
    assert any("link.smt2 is missing" in p for p in results[0].problems), results[0].problems


def _link_parts(fs: list[z3.BoolRef]):
    norm, out = equiv._normalise(fs)
    ls, inst = equiv._lemma_set(norm)
    o, m = z3.Solver(), z3.Solver()
    o.add(*fs)
    m.add(*out)
    return (o.to_smt2(), m.to_smt2(), equiv.lemma_certificate(norm, "t", ls),
            equiv.link_certificate(norm, fs, out, "t", inst, ls))


def test_link_check_follows_the_rewrites_and_catches_a_tampered_query():
    x, y = z3.BitVecs("x_0 y_0", 32)
    b = z3.BitVec("b_0", 8)
    fs = [x * 3 == y + x + x + 1, z3.ULT(y, 10), (z3.ZeroExt(24, b) | (x << 8)) == y ^ 5]
    orig, main, lemmas, link = _link_parts(fs)
    assert "; instance:" in link
    assert recheck.link_check(orig, main, lemmas, link) == ""
    # A rewritten query that asks something else: an assertion the original doesn't imply.
    tampered = main.replace("(check-sat)", "(assert (bvult y_0 (_ bv3 32)))\n(check-sat)")
    assert "do not follow" in recheck.link_check(orig, tampered, lemmas, link)
    # The question replaced by `false` (unsat for the wrong reason).
    s = z3.Solver()
    s.add(*equiv._normalise(fs)[1][:-1], z3.BoolVal(False))
    assert "do not follow" in recheck.link_check(orig, s.to_smt2(), lemmas, link)
    # The link file can't add facts: without its instances nothing follows, and a lemma body written into it
    # is ignored (recheck takes the body from the lemma file).
    bare = "\n".join(ln for ln in link.split("\n") if not ln.startswith(("; instance:", "(assert")))
    assert recheck.link_check(orig, main, lemmas, bare) != ""
    forged = re.sub(r"(; instance: [^\n]*\n\(assert ).*", r"\1false)", link, count=1)
    assert recheck.link_check(orig, tampered, lemmas, forged) != ""


def test_link_check_catches_a_wrong_rewrite(monkeypatch):
    """A normaliser that rewrites ~x as -x (wrong): its lemma fails in the lemma file, and the link, built
    from the lemma's statement, ties nothing the lemma file doesn't prove."""
    real = equiv._Normaliser._lin

    def broken(self, e):
        if z3.is_app(e) and e.decl().kind() == z3.Z3_OP_BNOT:
            return self.add(e.size(), self.lin(e.children()[0]), scale=[-1])
        return real(self, e)

    monkeypatch.setattr(equiv._Normaliser, "_lin", broken)
    x, y = z3.BitVecs("x y", 32)
    orig, main, lemmas, link = _link_parts([~x + y == 7, z3.ULT(x, 100)])
    n, bad = equiv.check_lemmas(lemmas)
    assert any(b.endswith("(sat)") for b in bad), bad


def test_tampered_rewritten_query_fails_recheck(tmp_path, str_len_orig):
    """A real normalised loop proof: replace the normalised question by `false` (trivially unsat); the lemma
    blocks still check, but the link does not."""
    r = _pair(str_len_orig, "str_len", H + STR_LEN, S(8, [8]), {}, []).prove()
    assert r.verdict == BOUNDED, (r.verdict, r.reason)
    main = _write(r, tmp_path)
    assert all(x.ok for x in recheck.check_set(main, _opts())), "the untouched set must pass"
    forms = recheck.top_level_forms(r.smt2)
    question = [f for f in forms if f.startswith("(assert") and ":named assume_" not in f]
    assert len(question) == 1
    main.write_text(r.smt2.replace(question[0], "(assert false)"))
    results = recheck.check_set(main, _opts())
    link = next(x for x in results if x.kind == "link")
    assert not link.ok and any("do not follow" in p for p in link.problems), link.problems


# -- 3. the header ties the query to the code ---------------------------------------------------------------


def test_header_has_the_code_hashes_and_recheck_verifies_them(tmp_path):
    r = _double()
    assert f"; sha256 A (original bytes): {hashlib.sha256(DOUBLE_A).hexdigest()}" in r.smt2
    assert f"; sha256 B (recompiled bytes): {hashlib.sha256(DOUBLE_B).hexdigest()}" in r.smt2
    # The recovered C's hash is added where the C is known (pipeline: the header's build lines).
    c_source = "int f(int x) { return x + x; }\n"
    lines = r.smt2.split("\n")
    lines.insert(2, equiv.source_sha256_line(c_source))
    main = _write(r, tmp_path)
    main.write_text("\n".join(lines))
    (tmp_path / "a.bin").write_bytes(DOUBLE_A)
    (tmp_path / "image.bin").write_bytes(b"\x90" * 16 + DOUBLE_A + b"\xcc" * 8)
    (tmp_path / "b.bin").write_bytes(DOUBLE_B)
    (tmp_path / "f.c").write_text("/* drdoom: PROVEN: ... */\n" + c_source)
    good = recheck.check_set(main, _opts(code_a=str(tmp_path / "image.bin") + "@16", code_b=str(tmp_path / "b.bin"),
                                         source=str(tmp_path / "f.c")))
    assert all(x.ok for x in good), _problems(good)
    for kw in (dict(code_a=str(tmp_path / "b.bin")), dict(code_b=str(tmp_path / "a.bin")),
               dict(code_a=str(tmp_path / "image.bin") + "@15")):
        bad = recheck.check_set(main, _opts(**kw))
        assert any("does not match" in p for p in _problems(bad)), (kw, _problems(bad))
    (tmp_path / "g.c").write_text("/* drdoom: PROVEN: ... */\nint f(int x) { return 2 * x; }\n")
    bad = recheck.check_set(main, _opts(source=str(tmp_path / "g.c")))
    assert any("recovered C" in p and "does not match" in p for p in _problems(bad)), _problems(bad)


# x86-64, A's main part at 0x100000 jumps to its cold part at 0x100010 for negative x (test edi, edi; js), and
# both double x. The proof runs the cold part, so its bytes are what was proven too (review F4).
SPLIT_A = bytes.fromhex("85ff" "780c" "8d043f" "c3")
SPLIT_COLD = bytes.fromhex("8d043f" "c3")


def _split(cold: bytes = SPLIT_COLD) -> equiv.Result:
    return equiv.check(X86_64, equiv.Version(SPLIT_A, 0x100000, "original", ((0x100010, cold),)),
                       equiv.Version(DOUBLE_B, equiv.RECOMPILED_BASE, "recompiled"), S(4, [4]))


def test_cold_parts_are_hashed_and_recheck_verifies_them(tmp_path):
    r = _split()
    assert r.verdict == PROVEN, r.reason
    assert f"; sha256 A cold part 0x100010: {hashlib.sha256(SPLIT_COLD).hexdigest()}" in r.smt2
    assert _split(bytes.fromhex("8d047f" "c3")).verdict != PROVEN    # the cold part's bytes matter
    main = _write(r, tmp_path)
    # A binary with the main part at file offset 0x40 and the cold part 0x10 after it, as in the address space.
    image = bytearray(b"\xcc" * 0x80)
    image[0x40:0x48], image[0x50:0x54] = SPLIT_A, SPLIT_COLD
    (tmp_path / "image.bin").write_bytes(bytes(image))
    changed = bytearray(image)
    changed[0x50:0x54] = bytes.fromhex("8d047f" "c3")                 # the cold part changed, the main part not
    (tmp_path / "changed.bin").write_bytes(bytes(changed))
    (tmp_path / "a.bin").write_bytes(SPLIT_A)
    (tmp_path / "cold.bin").write_bytes(SPLIT_COLD)
    for kw in (dict(code_a=str(tmp_path / "image.bin") + "@0x40"),
               dict(code_a=str(tmp_path / "a.bin"), code_a_parts=[str(tmp_path / "cold.bin")])):
        good = recheck.check_set(main, _opts(**kw))
        assert all(x.ok for x in good), (kw, _problems(good))
    bad = recheck.check_set(main, _opts(code_a=str(tmp_path / "changed.bin") + "@0x40"))
    assert any("cold part of A at 0x100010" in p and "does not match" in p for p in _problems(bad)), _problems(bad)
    bad = recheck.check_set(main, _opts(code_a=str(tmp_path / "a.bin"), code_a_parts=[str(tmp_path / "a.bin")]))
    assert any("does not match the header's cold part" in p for p in _problems(bad)), _problems(bad)
    # A file of the main part only can't show the cold part: that is a failure, not a pass.
    bad = recheck.check_set(main, _opts(code_a=str(tmp_path / "a.bin")))
    assert any("does not hold" in p for p in _problems(bad)), _problems(bad)


def test_cold_part_lines_and_their_hashes_must_match_one_to_one(tmp_path):
    """Review R4: a cold part whose sha256 line is gone (or a hash for a part the header doesn't name, or two for
    one) fails recheck, with or without --code-a. Only a header with no cold-part hash at all reads as an older
    drdoom's (the next test)."""
    r = _split()
    lines = r.smt2.split("\n")
    sha = next(ln for ln in lines if ln.startswith("; sha256 A cold part"))
    part = next(ln for ln in lines if ln.startswith("; split-off cold part of A"))
    other = "; split-off cold part of A: 0x100020 (4 bytes)"
    for i, text in enumerate((
            "\n".join(ln for ln in lines if ln != part),                       # a hash for no named part
            "\n".join(ln if ln != part else part + "\n" + other for ln in lines),   # a named part with no hash
            "\n".join(ln if ln != sha else sha + "\n" + sha for ln in lines))):   # two hashes for one part
        (tmp_path / str(i)).mkdir()
        main = _write(r, tmp_path / str(i))
        main.write_text(text)
        bad = recheck.check_set(main, _opts())
        assert any("one to one" in p for p in _problems(bad)), (i, _problems(bad))
    (tmp_path / "ok").mkdir()
    good = recheck.check_set(_write(r, tmp_path / "ok"), _opts())
    assert not any("one to one" in p for p in _problems(good)), _problems(good)


def test_certificate_without_cold_part_hashes_still_rechecks(tmp_path):
    """A format-2 certificate from before the cold-part hashes: --code-a checks the main part, with a note."""
    r = _split()
    main = _write(r, tmp_path)
    main.write_text("\n".join(ln for ln in r.smt2.split("\n") if not ln.startswith("; sha256 A cold part")))
    (tmp_path / "a.bin").write_bytes(SPLIT_A)
    results = recheck.check_set(main, _opts(code_a=str(tmp_path / "a.bin")))
    assert all(x.ok for x in results), _problems(results)
    assert any("no sha256 of them" in n for n in results[0].notes), results[0].notes


def test_a_given_file_without_a_hash_in_the_header_fails(tmp_path):
    r = _double()
    main = _write(r, tmp_path)
    (tmp_path / "f.c").write_text("int f(int x) { return x + x; }\n")
    bad = recheck.check_set(main, _opts(source=str(tmp_path / "f.c")))
    assert any("no sha256 for the recovered C" in p for p in _problems(bad)), _problems(bad)


# -- 4. the feasibility queries behind PROVEN with cut paths ------------------------------------------------


def test_unreachable_cuts_are_exported_and_rechecked(tmp_path, str_len_orig, monkeypatch):
    """Plant the claim that no input reaches str_len's cut paths (it is false: long strings do). drdoom then
    says PROVEN, with an UNROLLED header and the query that is supposed to show it; recheck asks that query
    and finds it sat."""
    monkeypatch.setattr(equiv, "_feasible", lambda assume, cuts, timeout_ms=None: (False, False))
    r = _pair(str_len_orig, "str_len", H + STR_LEN, S(8, [8]), {}, []).prove()
    assert r.verdict == PROVEN and r.bound is None, (r.verdict, r.reason)
    assert "; UNROLLED: K=" in r.smt2 and "; BOUNDED:" not in r.smt2
    assert "; UNROLLED: K=" in r.original_smt2
    assert r.feasible_smt2 and "; query: an input reaches a path past the loop bound" in r.feasible_smt2
    main = _write(r, tmp_path)
    results = recheck.check_set(main, _opts())
    feas = next(x for x in results if x.kind == "feasible")
    assert not feas.ok
    assert any("expected unsat, got" in p and "sat" in p for p in feas.problems), feas.problems
    assert not any("assumptions are not those" in p for p in feas.problems), feas.problems
    # Without the feasibility file the UNROLLED header can't be trusted.
    (tmp_path / "f.feasible.smt2").unlink()
    results = recheck.check_set(main, _opts())
    assert any("feasible.smt2 (which shows it) is missing" in p for p in results[0].problems), results[0].problems


def test_reachable_cuts_stay_bounded_with_the_recovered_cs_cuts_shown_harmless(str_len_orig):
    """BOUNDED is about the original's trip counts: the feasibility file shows that no input within the bound
    reaches a cut of the recovered C (equiv._original_bound, loops-redteam F1); there is no UNROLLED line."""
    r = _pair(str_len_orig, "str_len", H + STR_LEN, S(8, [8]), {}, []).prove()
    assert r.verdict == BOUNDED and "; BOUNDED:" in r.smt2 and "; UNROLLED" not in r.smt2
    assert r.feasible_smt2 is not None and ".feasible.smt2 asks for an input on which the original" in r.smt2


def test_bounded_feasibility_file_is_rechecked(tmp_path, str_len_orig):
    r = _pair(str_len_orig, "str_len", H + STR_LEN, S(8, [8]), {}, []).prove()
    main = _write(r, tmp_path)
    results = recheck.check_set(main, _opts())
    assert all(x.ok for x in results), _problems(results)
    assert any(x.kind == "feasible" for x in results)
    (tmp_path / "f.feasible.smt2").unlink()
    results = recheck.check_set(main, _opts())
    assert any("the bound rests on" in p for p in results[0].problems), results[0].problems


def test_bounded_guard_is_named_and_tied(tmp_path, str_len_orig):
    """A BOUNDED(K') claim about the original rests on the guard query (equiv._original_bound). From format 3
    the guard's two parts are named in the query (assume_cutB_K<k_b>, assume_within_K<K'>), recheck ties the
    header's K' and its "Paths past K=" line to those names, the feasibility block must ask for exactly that
    pair, and the feasibility file must carry the sha256 lines. Each tamper below must fail; the genuine set
    passes."""
    r = _pair(str_len_orig, "str_len", H + STR_LEN, S(8, [8]), {}, []).prove()
    assert r.verdict == BOUNDED and r.bound == 8, (r.verdict, r.reason)
    for text in (r.smt2, r.original_smt2, r.feasible_smt2, r.assumptions_smt2):
        assert ":named assume_cutB_K8" in text and ":named assume_within_K8" in text
    assert "; Paths past K=8 are left out (the recovered C's past K=8)." in r.smt2
    genuine = {"f.smt2": r.smt2, **{f"f{s}": t for s, t in equiv.certificate_files(r).items()}}

    def run(**changed):
        for p in tmp_path.iterdir():
            p.unlink()
        for name, text in {**genuine, **changed}.items():
            (tmp_path / name).write_text(text)
        return _problems(recheck.check_set(tmp_path / "f.smt2", _opts()))

    assert run() == []
    # Raising the header's bound (in both the main and the original query, so they still agree): the guard
    # names K'=8.
    raised = {n: genuine[n].replace("more than 9 times", "more than 10 times").replace("at most 8 iterations",
                                                                                       "at most 9 iterations")
              for n in ("f.smt2", "f.original.smt2")}
    assert raised["f.smt2"] != genuine["f.smt2"]
    probs = run(**raised)
    assert any("the guard's bound for the original is K=8" in p for p in probs), probs
    # The "Paths past K=" line deleted, or naming other bounds.
    for line in ("; Paths past K=8 are left out (the recovered C's past K=8).\n",):
        probs = run(**{n: genuine[n].replace(line, "") for n in ("f.smt2", "f.original.smt2")})
        assert any("'Paths past K=...' line" in p for p in probs), probs
        probs = run(**{n: genuine[n].replace(line, line.replace("past K=8)", "past K=9)"))
                       for n in ("f.smt2", "f.original.smt2")})
        assert any("'Paths past K=...' line" in p for p in probs), probs
    # The feasibility block asks for the cut paths of both versions instead of the guard pair.
    feas = genuine["f.feasible.smt2"]
    ask = re.search(r"\(assert\s+drdoom_cutB_K8\)\s*\(assert\s+drdoom_within_K8\)", feas)
    assert ask, "the guard query asks for the pair"
    probs = run(**{"f.feasible.smt2": feas.replace(ask.group(0), "(assert drdoom_cut_K8)")})
    assert any("does not ask for exactly the guard" in p for p in probs), probs
    # Only one half of the pair.
    probs = run(**{"f.feasible.smt2": feas.replace(ask.group(0), "(assert drdoom_cutB_K8)")})
    assert any("does not ask for exactly the guard" in p for p in probs), probs
    # The sha256 lines dropped from the feasibility file (and its format line lowered, which doesn't excuse it).
    bare = "\n".join(ln for ln in feas.split("\n") if not ln.startswith("; sha256 "))
    for f in (bare, bare.replace("; drdoom certificate format 3", "; drdoom certificate format 2")):
        probs = run(**{"f.feasible.smt2": f})
        assert any("no sha256 lines" in p for p in probs), probs
    # The header's pointer to the feasibility file deleted: the guard in the query still needs it.
    probs = run(**{n: genuine[n].replace("; <name>.feasible.smt2 asks for an input on which the original",
                                         "; (the guard query)") for n in ("f.smt2", "f.original.smt2")})
    assert any("doesn't say the bound rests on" in p for p in probs), probs


# -- 5. drdoom's own lemma re-check counts blocks the way recheck does --------------------------------------


def test_check_lemmas_compares_block_counts():
    r = _double()
    n, bad = equiv.check_lemmas(r.lemmas_smt2)
    assert n and not bad, bad
    count = re.search(r"^; (\d+) lemmas", r.lemmas_smt2, re.M).group(1)
    wrong = r.lemmas_smt2.replace(f"; {count} lemmas", f"; {int(count) + 1} lemmas", 1)
    assert any("header says" in b for b in equiv.check_lemmas(wrong)[1])
    # A block the pattern misses (here: written `(push  1)`) is not silently skipped.
    hidden = r.lemmas_smt2.replace("\n(push 1)\n", "\n(push  1)\n", 1)
    bad = equiv.check_lemmas(hidden)[1]
    assert any("header says" in b or "check-sat" in b or "outside the blocks" in b for b in bad), bad
    stray = r.lemmas_smt2 + "(assert false)\n"
    assert any("outside the blocks" in b for b in equiv.check_lemmas(stray)[1])


def test_old_lemma_files_still_check():
    """A format-1 certificate set (examples/clamp as shipped before format 2, kept in tests/fixtures/format1):
    drdoom's lemma check still reads it."""
    old = ROOT / "tests" / "fixtures" / "format1"
    text = (old / "clamp.lemmas.smt2").read_text()
    n, bad = equiv.check_lemmas(text)
    assert n and not bad, bad
    h = recheck.parse_header((old / "clamp.smt2").read_text())
    assert h.format == 1 and h.normalised and h.sha_a is None



def _deep(depth: int, lets: bool) -> str:
    """A term nested depth levels deep: (bvadd (bvadd ... x ...) #x01), or the same as a chain of nested lets
    (how z3 prints a large term)."""
    if not lets:
        return "(bvadd " * depth + "x_0" + " #x01)" * depth
    binds = "".join(f"(let ((a!{i} (bvadd {'x_0' if i == 0 else f'a!{i - 1}'} #x01))) " for i in range(depth))
    return binds + f"a!{depth - 1}" + ")" * depth


@pytest.mark.parametrize("lets", [False, True])
def test_link_check_reads_terms_deeper_than_the_recursion_limit(lets):
    """The walk certificate's original query nests lets far deeper than Python's recursion limit: the link
    check must read it (not fail with "could not read the link"), and still find what does not follow."""
    depth = 3 * sys.getrecursionlimit()
    decls = "(declare-fun x_0 () (_ BitVec 8))\n(declare-fun y_0 () (_ BitVec 8))\n"
    query = decls + f"(assert (= y_0 {_deep(depth, lets)}))\n(check-sat)\n"
    assert recheck.link_check(query, query, "", "") == ""
    other = decls + f"(assert (= y_0 {_deep(depth + 1, lets)}))\n(check-sat)\n"
    assert "do not follow" in recheck.link_check(query, other, "", "")
