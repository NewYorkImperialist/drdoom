"""The recursion certificate (<name>.recursion.smt2, assumption A15) justifies itself, and recheck checks it.

The dependence query of a recursive proof compares each path's terms with the stack-pointer tests that the
path's own condition refutes replaced by false (equiv._without_stack_tests). Each such test is a lemma the
proof rests on; the certificate carries one block per lemma next to the side conditions, and
spike/recheck/recheck.py checks every block unsat and ties the file to its main certificate. (Its own file:
tests/test_certificate_hardening.py is close to the fast tier's time budget per file.)
"""

from __future__ import annotations

import re
from pathlib import Path

import pytest

from drdoom.equiv import PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove
from tests.test_certificate_hardening import _opts, _problems, _write, recheck

H = "#include <stdint.h>\n#include <stddef.h>\n"
# A list walk: its loads through p->next are the "is this a saved register's slot?" chains that get stripped.
LIST_T = H + "struct l { struct l *next; int v; };\n"
LEN = LIST_T + "int len(const struct l *p) { if (!p) return 0; return (len(p->next) * 3) ^ p->v; }"
LEN_GOOD = LIST_T + "int len(const struct l *q) { if (q == 0) return 0; int r = len(q->next); return (r * 3) ^ q->v; }"
FACT = H + "int fact(int n) { if (n <= 1) return 1; return (n * fact(n - 1)) ^ 5; }"
FACT_GOOD = H + "int fact(int x) { if (x < 2) return 1; int r = fact(x - 1); return (r * x) ^ 5; }"


@pytest.fixture(scope="module")
def walk():
    """A proof of the list walk on arm64 (about 10 s) that rests on stripping lemmas."""
    r = prove(original(LEN, "aarch64-elf"), "len", LEN_GOOD, S(4, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    return r


def _set(tmp_path: Path, r, recursion: str | None = None) -> Path:
    main = _write(r, tmp_path, "len")
    if recursion is not None:
        (tmp_path / "len.recursion.smt2").write_text(recursion)
    return main


def _recursion_result(results):
    return next(x for x in results if x.kind == "recursion")


def _block(text: str, name: str) -> tuple[int, int]:
    """[start, end) of the block "; <name>" (its name line to its (pop 1))."""
    m = re.search(rf"^; {re.escape(name)}\n\(push 1\)\n.*?\n\(pop 1\)\n", text, re.S | re.M)
    assert m, name
    return m.span()


def test_recursion_certificate_holds_its_stripping_lemmas(walk):
    text = walk.recursion_smt2
    m = re.search(r"^; (\d+) queries: (\d+) stripping lemmas and (\d+) side conditions", text, re.M)
    assert m and int(m.group(2)) > 0 and int(m.group(3)) > 0, text[:600]
    assert text.count("\n; stripping lemma ") == int(m.group(2))
    assert text.count("\n; side condition ") == int(m.group(3))
    assert "check-sat-assuming" not in text and "(define-" not in text
    assert "(assumption A15)" in text.splitlines()[0]


def test_recursion_certificate_rechecks(tmp_path, walk):
    results = recheck.check_set(_set(tmp_path, walk), _opts())
    assert not _problems(results), _problems(results)
    rres = _recursion_result(results)
    assert rres.ok and rres.checks and all(c.all_are("unsat") for c in rres.checks)
    names = [n for n, _, _ in rres.checks[0].blocks]
    assert any(n.startswith("stripping lemma") for n in names) and any(n.startswith("side condition") for n in names)


def test_x86_recursion_certificate_rechecks(tmp_path):
    r = prove(original(FACT, "x86_64-elf"), "fact", FACT_GOOD, S(4, [4]))
    assert r.verdict == PROVEN and r.recursion_smt2, (r.verdict, r.reason)
    results = recheck.check_set(_write(r, tmp_path, "fact"), _opts())
    assert not _problems(results), _problems(results)
    assert _recursion_result(results).ok


@pytest.mark.parametrize("which", ["first", "last"])
def test_dropped_stripping_lemma_fails_recheck(tmp_path, walk, which):
    text = walk.recursion_smt2
    n = int(re.search(r"(\d+) stripping lemmas", text).group(1))
    a, b = _block(text, f"stripping lemma {0 if which == 'first' else n - 1}")
    results = recheck.check_set(_set(tmp_path, walk, text[:a] + text[b:]), _opts())
    assert not _recursion_result(results).ok
    assert any("stripping lemma" in p for p in _problems(results)), _problems(results)


def test_stripping_lemma_without_its_test_fails_recheck(tmp_path, walk):
    """The block's last assertion is the stripped test: replaced by true, the block asks only whether the path
    is feasible, and it is (sat)."""
    text = walk.recursion_smt2
    a, b = _block(text, "stripping lemma 0")
    block = text[a:b]
    last = [f for f in recheck.top_level_forms(block) if f.startswith("(assert")][-1]
    tampered = text[:a] + block.replace(last, "(assert true)") + text[b:]
    results = recheck.check_set(_set(tmp_path, walk, tampered), _opts())
    rres = _recursion_result(results)
    assert not rres.ok
    assert any("stripping lemma 0 (sat)" in p for p in rres.problems), rres.problems


def _tie_problems(tmp_path: Path, r, text: str) -> list[str]:
    """recheck's ties between a recursion file and its main certificate (no solver runs: the blocks' answers
    are what the end-to-end tests above check)."""
    main = _write(r, tmp_path, "len")
    h = recheck.parse_header(main.read_text())
    base = (tmp_path / "len.original.smt2") if h.normalised else main
    named, _ = recheck.named_assertions(base.read_text())
    return recheck.recursion_problems(main.name, h, text, named, base.name) + recheck.split_blocks(text, "recursion")[2]


def test_recursion_certificate_is_tied_to_its_main_certificate(tmp_path, walk):
    assert _tie_problems(tmp_path, walk, walk.recursion_smt2) == []


def test_stripping_lemma_with_other_assumptions_fails_recheck(tmp_path, walk):
    text = walk.recursion_smt2
    a, b = _block(text, "stripping lemma 0")
    block = text[a:b]
    named = next(f for f in recheck.top_level_forms(block) if ":named assume_A2_low" in f)
    problems = _tie_problems(tmp_path, walk, text[:a] + block.replace(named, "") + text[b:])
    assert any("stripping lemma 0: its assumptions are not those" in p for p in problems), problems


def test_recursion_block_with_check_sat_assuming_fails_recheck(tmp_path, walk):
    text = walk.recursion_smt2
    a, b = _block(text, "stripping lemma 0")
    block = text[a:b].replace("(check-sat)", "(check-sat-assuming (false))")
    problems = _tie_problems(tmp_path, walk, text[:a] + block + text[b:])
    assert any("check-sat-assuming" in p for p in problems), problems


def test_recursion_certificate_about_other_code_fails_recheck(tmp_path, walk):
    text = re.sub(r"(; sha256 A \(original bytes\): )([0-9a-f])", lambda m: m.group(1) + "0f"[m.group(2) == "0"],
                  walk.recursion_smt2, count=1)
    problems = _tie_problems(tmp_path, walk, text)
    assert any("sha256 lines differ" in p for p in problems), problems
    other = walk.recursion_smt2.replace("certificate of original len vs", "certificate of original fact vs", 1)
    assert other != walk.recursion_smt2
    assert any("is not about" in p for p in _tie_problems(tmp_path, walk, other))


def test_missing_recursion_certificate_fails_recheck(tmp_path, walk):
    main = _set(tmp_path, walk)
    (tmp_path / "len.recursion.smt2").unlink()
    results = recheck.check_set(main, _opts())
    assert any("len.recursion.smt2" in p and "missing" in p for p in _problems(results)), _problems(results)


def test_old_recursion_certificate_fails_recheck(tmp_path, walk):
    """The format before the stripping lemmas: one check-sat-assuming per query behind a switch."""
    old = ("; drdoom recursion side conditions (assumption A15). Every (check-sat-assuming) must answer unsat.\n"
           "(declare-fun side0 () Bool)\n(assert (=> side0 false))\n; unsat rules out: something\n"
           "(check-sat-assuming (side0))\n")
    results = recheck.check_set(_set(tmp_path, walk, old), _opts())
    assert any("older drdoom's recursion file" in p for p in _problems(results)), _problems(results)


# A call of the function to itself and an ordinary call at the same call index (0), on different paths.
SHARED = H + "extern int helper(int);\nint f(int x) { if (x > 0) return helper(x) ^ 7; return (f(x + 1) * 3) ^ 5; }"
SHARED_HELPER = "\n__attribute__((noinline)) int helper(int v) { static volatile int s; s = v; return v + 1; }\n"


def test_self_call_is_named_apart_where_an_ordinary_call_shares_its_index(tmp_path):
    """Call symbols are made once per (kind, call index) and shared by both versions and all paths. Keyed by
    the index alone, the self-call reused the call0_ret an ordinary call at index 0 made first on another path,
    so the query showed no sign of the recursion rule, and with its header line and <name>.recursion.smt2
    deleted the set rechecked as an ordinary proof (cert-writer-review 1.4)."""
    orig = original(SHARED + SHARED_HELPER, "x86_64-elf")
    r = prove(orig, "f", SHARED, S(4, [4]), {orig.symbols["helper"]: S(4, [4])}, ["helper"])
    assert r.verdict == PROVEN and r.recursion_smt2, (r.verdict, r.reason)
    declared = set(re.findall(r"\(declare-fun ((?:call|self)\d+_\w+)", r.smt2))
    assert {"call0_ret", "self0_ret"} <= declared, sorted(declared)
    main = _write(r, tmp_path, "f")
    assert not _problems(recheck.check_set(main, _opts()))
    # The rule's header line and side conditions deleted: the self0_* symbols still show it.
    main.write_text("\n".join(ln for ln in r.smt2.split("\n") if not ln.startswith("; Recursive calls")))
    for p in tmp_path.glob("f.original.smt2"):
        p.write_text("\n".join(ln for ln in p.read_text().split("\n") if not ln.startswith("; Recursive calls")))
    (tmp_path / "f.recursion.smt2").unlink()
    problems = _problems(recheck.check_set(main, _opts()))
    assert any("calls of the function to itself" in p for p in problems), problems
