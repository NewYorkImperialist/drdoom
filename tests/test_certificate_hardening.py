"""Certificates that check out (unsat) only if they answer the real question.

The holes closed here (spike/recheck/README.md, "What it checks"): a normalised certificate accepted without
its original or without anything tying the two together; assumptions that contradict each other, so that
every query is unsat; a header that says nothing of the code it is about; the feasibility queries that turn
a cut loop into PROVEN; and drdoom's own lemma re-check missing blocks that recheck counts.
"""

from __future__ import annotations

import dataclasses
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
_spec = importlib.util.spec_from_file_location("recheck", ROOT / "spike" / "recheck" / "recheck.py")
recheck = importlib.util.module_from_spec(_spec)
sys.modules["recheck"] = recheck            # dataclasses look their module up there
_spec.loader.exec_module(recheck)

# x86-64: lea eax, [rdi+rdi]; ret   vs   add edi, edi; mov eax, edi; ret
DOUBLE_A = bytes.fromhex("8d043f" "c3")
DOUBLE_B = bytes.fromhex("01ff" "89f8" "c3")
H = "#include <stdint.h>\n#include <stddef.h>\n"
STR_LEN = "size_t str_len(const char *s) { const char *p = s; while (*p) p++; return (size_t)(p - s); }"
TARGET = (ROOT / "spike" / "target.c").read_text()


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
    x, y = z3.BitVecs("x y", 32)
    b = z3.BitVec("b", 8)
    fs = [x * 3 == y + x + x + 1, z3.ULT(y, 10), (z3.ZeroExt(24, b) | (x << 8)) == y ^ 5]
    orig, main, lemmas, link = _link_parts(fs)
    assert "; instance:" in link
    assert recheck.link_check(orig, main, lemmas, link) == ""
    # A rewritten query that asks something else: an assertion the original doesn't imply.
    tampered = main.replace("(check-sat)", "(assert (bvult y (_ bv3 32)))\n(check-sat)")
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
        return "(bvadd " * depth + "x" + " #x01)" * depth
    binds = "".join(f"(let ((a!{i} (bvadd {'x' if i == 0 else f'a!{i - 1}'} #x01))) " for i in range(depth))
    return binds + f"a!{depth - 1}" + ")" * depth


@pytest.mark.parametrize("lets", [False, True])
def test_link_check_reads_terms_deeper_than_the_recursion_limit(lets):
    """The walk certificate's original query nests lets far deeper than Python's recursion limit: the link
    check must read it (not fail with "could not read the link"), and still find what does not follow."""
    depth = 3 * sys.getrecursionlimit()
    decls = "(declare-fun x () (_ BitVec 8))\n(declare-fun y () (_ BitVec 8))\n"
    query = decls + f"(assert (= y {_deep(depth, lets)}))\n(check-sat)\n"
    assert recheck.link_check(query, query, "", "") == ""
    other = decls + f"(assert (= y {_deep(depth + 1, lets)}))\n(check-sat)\n"
    assert "do not follow" in recheck.link_check(query, other, "", "")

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
    x, y = z3.BitVecs("x y", 8)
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


# The review's tricks (spike/patches/burn/pair-parts-review.md, F1b): each makes the z3 command line answer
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
    tampered = text.replace("(declare-fun y () (_ BitVec 8))", "(define-fun y () (_ BitVec 8) #x01)")
    assert tampered != text
    pairs = _recheck_pairs(main, tampered)
    assert not pairs.ok
    assert any("define-fun" in p for p in pairs.problems), pairs.problems
    assert any("declarations are not exactly" in p for p in pairs.problems), pairs.problems
    # An extra shared assertion (here a contradiction) is refused too, though every block is then unsat.
    extra = text.replace("\n; pair 0\n", "\n(assert (= y #x01))\n; pair 0\n", 1)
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
    x = z3.BitVec("x", 8)
    assume = [z3.ULT(x, 100)]
    d = z3.And(z3.ULT(x, 10), z3.Or(x == 5, x == 20))
    s = z3.Solver()
    s.add(*assume, d)
    main = tmp_path / "f.smt2"
    main.write_text(s.to_smt2())
    text = equiv.pairs_certificate(s.to_smt2(), assume, [d], "toy", parted={0: 2})
    fake = "(assert (and (bvult x #x0a) (= x #x14)))"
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
# (red team of A16, F3 and F4: spike/patches/burn/a16-redteam.md)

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
