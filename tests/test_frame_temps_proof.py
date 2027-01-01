"""Assumption A19 (equiv.py; spike/frame-temps/DESIGN.md): a proof may leave out the frame bytes below every
frame address the function has handed out, and is then labelled, never plain PROVEN. Pairs it must prove, pairs it
must keep as counterexamples, and recheck on certificates whose header and definitions were edited apart."""
from __future__ import annotations

import re

import pytest
import z3

from drdoom import equiv, pipeline
from drdoom.belowptr import reaches_below_argument
from drdoom.symex import Signature
from tests.helpers import _pair, original
from tests.test_certificate_hardening import _opts, _problems, _write, recheck
from tests.test_types_from_ir import check

TARGET = "x86_64-elf"
# use() is given &s.x (entry sp-16 or so); s.t sits below it, is written, and stays in memory because s escapes.
USE = "__attribute__((noinline)) void use(int *p) { p[1] += 1; }\n"
BODY = ("struct S { long t; int x[4]; long u; };\n"
        "long f(int a) { struct S s = {0, {a, 0, 0, 0}, 3}; s.t = 7; use(s.x); return s.x[0] + s.u; }\n")
ORIG = USE + BODY
REC = ("#include <stddef.h>\nvoid use(int *p);\n" + BODY.split("\n")[0] + "\n"
       "_Static_assert(offsetof(struct S, t) == 0, \"t\");\n"
       "_Static_assert(offsetof(struct S, x) == 8, \"x\");\n"
       "_Static_assert(offsetof(struct S, u) == 24, \"u\");\n"
       + BODY.split("\n")[1].replace("s.t = 7", "s.t = 8") + "\n")
# The temporary is read back after the call: each version gets its own value back, so this differs.
READ_BACK = REC.replace("return s.x[0] + s.u", "return s.x[0] + s.u + *(volatile long *)&s.t")
ORIG_READ_BACK = ORIG.replace("return s.x[0] + s.u", "return s.x[0] + s.u + *(volatile long *)&s.t")

QUIET = Signature(0, [8], no_stack_reads=True)          # as the pipeline finds for a callee in the binary
SIG = Signature(8, [4])


def _prove(orig_c: str, rec_c: str, callee: Signature = QUIET, sig: Signature = SIG, **kw):
    img = original(orig_c, TARGET)
    p = _pair(img, "f", rec_c, sig, {img.symbols["use"]: callee}, ["use"])
    return p.prove(60_000, **kw)


def test_a_temporary_below_every_pointer_is_proven_only_with_the_label():
    plain = _prove(ORIG, REC)
    assert plain.verdict == equiv.COUNTEREXAMPLE and "stack frame byte" in plain.reason, (plain.verdict, plain.reason)
    assert not plain.relaxed and "A19" not in plain.smt2 and "ftfloor" not in plain.smt2
    r = _prove(ORIG, REC, frame_temps=True)
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    assert r.relaxed == [equiv.A19_LABEL]
    assert any(ln.startswith("A19: call 0: ") for ln in r.relaxed_detail), r.relaxed_detail
    assert any(a.startswith("A19.") for a in r.assumptions)
    assert "assume_A19_ftfloor_" in r.smt2 and "; A19 floor ftfloor_" in r.smt2


def test_the_same_function_without_a_temporary_difference_still_reads_its_own_slot():
    same = ORIG_READ_BACK.replace(USE, "#include <stddef.h>\nvoid use(int *p);\n")
    r = _prove(ORIG_READ_BACK, same, frame_temps=True)
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)


# -- must stay counterexamples -----------------------------------------------------------------------------


def _differs(r, text: str = "") -> None:
    assert r.verdict == equiv.COUNTEREXAMPLE and text in r.reason, (r.verdict, r.reason)


def test_a_temporary_read_back_after_the_call_is_compared():
    _differs(_prove(ORIG_READ_BACK, READ_BACK, frame_temps=True), "return value")


@pytest.mark.parametrize("reach", ["p[1] += (int)p[-2];", "p[1] += 1; p[-2] = 5;",
                                   "p[1] += 1; p[1] += *(int *)((long)(p - 1) & -16);"])
def test_a_callee_that_reaches_below_its_pointer_keeps_every_byte_compared(reach):
    use = "__attribute__((noinline)) void use(int *p) { " + reach + " }\n"
    img = original(use + BODY, TARGET)
    assert reaches_below_argument(img, img.symbols["use"])
    _differs(_prove(use + BODY, REC, frame_temps=True), "stack frame byte")


def test_a_callee_that_passes_a_lower_pointer_on_is_seen():
    use = ("__attribute__((noinline)) void low(int *p) { p[0] = p[-2]; }\n"
           "__attribute__((noinline)) void use(int *p) { low(p); p[1] += 1; }\n")
    img = original(use + BODY, TARGET)
    assert reaches_below_argument(img, img.symbols["use"])
    _differs(_prove(use + BODY, REC, frame_temps=True), "stack frame byte")


def test_a_callee_that_stays_at_or_above_its_pointer_is_not_flagged():
    for use in (USE, "__attribute__((noinline)) void use(int *p) { for (int i = 0; i < p[2]; i++) p[i] += p[3]; }\n",
                "__attribute__((noinline)) void use(int *p) { volatile int v[4]; v[0] = p[0]; p[1] = v[0]; }\n"):
        img = original(use + BODY, TARGET)
        assert not reaches_below_argument(img, img.symbols["use"]), use


# s.p holds &s.buf, below &s.p, the pointer use() gets: the stored address lowers the floor to &s.buf.
STORED = ("__attribute__((noinline)) void use(long **p) { **p += 1; }\n"
          "struct S { long t; long buf; long *p; };\n"
          "void f(int a) { struct S s; s.t = 7; s.buf = 5; s.p = &s.buf; use(&s.p); }\n")
STORED_REC = ("void use(long **p);\n" + STORED.split("\n", 1)[1])


def test_a_frame_address_stored_before_the_call_lowers_the_floor():
    sig = Signature(0, [4])
    _differs(_prove(STORED, STORED_REC.replace("s.buf = 5", "s.buf = 6"), sig=sig, frame_temps=True),
             "stack frame byte")
    r = _prove(STORED, STORED_REC.replace("s.t = 7", "s.t = 8"), sig=sig, frame_temps=True)
    assert r.verdict == equiv.PROVEN and r.relaxed == [equiv.A19_LABEL], (r.verdict, r.reason)


def test_a_difference_above_the_lowest_pointer_is_compared():
    _differs(_prove(ORIG, REC.replace("{a, 0, 0, 0}, 3", "{a, 0, 0, 0}, 4"), frame_temps=True))


def test_a_difference_in_the_object_pointed_at_is_compared():
    _differs(_prove(ORIG, REC.replace("{a, 0, 0, 0}", "{a, 1, 0, 0}"), frame_temps=True), "stack frame byte")


# use() keeps the pointer it got at the first call, which is below the one at the second.
LATER = ("int *kept;\n"
         "__attribute__((noinline)) void use(int *p) { if (kept) p[0] += kept[0]; else kept = p; }\n"
         "struct S { long t; int lo[4]; int hi[4]; };\n"
         "int f(int a) { struct S s = {7, {a}, {2}}; use(s.lo); use(s.hi); return s.hi[0]; }\n")
LATER_REC = "void use(int *p);\n" + LATER.split("\n", 2)[2]


def test_a_pointer_given_to_an_earlier_call_still_counts_at_a_later_one():
    r = _prove(LATER, LATER_REC.replace("{7, {a}", "{8, {a}"), sig=Signature(4, [4]), frame_temps=True)
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    _differs(_prove(LATER, LATER_REC.replace("{a}, {2}", "{a ^ 1}, {2}"), sig=Signature(4, [4]), frame_temps=True))


def test_bytes_the_callee_may_read_as_stack_arguments_stay_compared():
    """A callee not known to leave the stack-argument area alone (no signature of its own proof, code not
    scanned): A11's slots are compared whatever the floor says, and the temporary is one of them."""
    _differs(_prove(ORIG, REC, callee=Signature(0, [8]), frame_temps=True), "stack frame byte")


# -- the pipeline ----------------------------------------------------------------------------------------


def test_the_pipeline_reports_proven_assuming_and_recheck_passes(tmp_path):
    rep, c = check(TARGET, ORIG, REC, "long f(int a)", {"use": "void use(int *p)"})
    assert c.done and rep.verdict == pipeline.PROVEN_ASSUMING, (rep.verdict, rep.detail, rep.prover)
    assert equiv.A19_LABEL in rep.assumes and rep.label, rep.assumes
    (tmp_path / "f.smt2").write_text(rep.certificate)
    for suffix, text in rep.certificate_extra.items():
        if suffix not in pipeline.BUILD_SUFFIXES:       # the build files (A16): the header alone is enough here
            (tmp_path / f"f{suffix}").write_text(text)
    results = recheck.check_set(tmp_path / "f.smt2", _opts())
    assert _problems(results) == [], _problems(results)
    assert recheck.label_problems(rep.assumes, recheck.parse_header(rep.certificate)) == []


# -- recheck ----------------------------------------------------------------------------------------------


def test_recheck_has_the_same_label():
    assert recheck.A19_TEXT == equiv.A19_LABEL


@pytest.fixture(scope="module")
def certificate():
    r = _prove(ORIG, REC, frame_temps=True)
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    n = int(re.search(r"; A19 floor ftfloor_(\d+):", r.smt2).group(1))
    return r, n


def _run(tmp_path, r, edit) -> list[str]:
    _write(r, tmp_path)
    for p in tmp_path.iterdir():
        p.write_text(edit(p.read_text()))
    return _problems(recheck.check_set(tmp_path / "f.smt2", _opts()))


def _queries(edit_header=lambda s: s, edit_body=lambda s: s):
    """An edit of a certificate's header lines and of its commands, each on its own."""
    def edit(text: str) -> str:
        lines = text.split("\n")
        return "\n".join(edit_header(ln) if ln.startswith(";") else edit_body(ln) for ln in lines)
    return edit


def test_the_genuine_certificate_passes(tmp_path, certificate):
    assert _run(tmp_path, certificate[0], lambda s: s) == []


def test_a_header_floor_that_is_not_the_defined_one_fails(tmp_path, certificate):
    r, n = certificate
    edit = _queries(edit_header=lambda ln: ln.replace(f"ftfloor_{n}:", f"ftfloor_{n - 8}:")
                    .replace(f"sp-{n} ", f"sp-{n - 8} "))
    assert any("A19 floors" in p for p in _run(tmp_path, r, edit))


def test_a_definition_that_says_another_floor_fails(tmp_path, certificate):
    r, n = certificate
    old, new = f"(_ bv{2**64 - n} 64) ftfloor_{n})", f"(_ bv{2**64 - n + 8} 64) ftfloor_{n})"
    assert old in r.smt2
    assert any("does not define" in p for p in _run(tmp_path, r, lambda t: t.replace(old, new)))


@pytest.mark.parametrize("drop", ["; A19 floor", "; ASSUMES (not checked): A19:"])
def test_a_header_line_taken_out_fails(tmp_path, certificate, drop):
    r = certificate[0]
    assert any("A19" in p for p in
               _run(tmp_path, r, lambda t: "\n".join(ln for ln in t.split("\n") if not ln.startswith(drop))))


def test_a_reworded_assumption_fails(tmp_path, certificate):
    edit = _queries(edit_header=lambda ln: ln.replace("neither read nor write", "do not write"))
    assert any("ASSUMES line stating A19" in p for p in _run(tmp_path, certificate[0], edit))


def test_a_certificate_stripped_of_the_header_but_not_the_query_fails(tmp_path, certificate):
    strip = lambda t: "\n".join(ln for ln in t.split("\n") if "A19" not in ln or not ln.startswith(";"))
    assert any("A19" in p for p in _run(tmp_path, certificate[0], strip))


def test_the_pairs_certificate_carries_the_claim():
    main = "\n".join(["; drdoom", *equiv.a19_header_lines([-16]), "(declare-fun ftfloor_16 () (_ BitVec 64))"])
    x = z3.Bool("x")
    h = recheck.parse_header(equiv.pairs_certificate(main, [x], [x, z3.Not(x)], "a vs b"))
    assert h.a19 == [16] and h.assumes == [f"A19: {equiv.A19_LABEL}"]


def test_a_quoted_floor_name_is_still_a_floor():
    """|ftfloor_24| is ftfloor_24 to a solver: a query using it with no A19 header or definition fails."""
    from tests.test_certificate_hardening import recheck as rc
    text = ("(set-logic QF_BV)\n(declare-fun |ftfloor_24| () (_ BitVec 64))\n"
            "(assert (bvsge #x0000000000000000 |ftfloor_24|))\n(check-sat)\n")
    assert rc.floor_names(text) == {"ftfloor_24"}
    probs = rc.a19_problems(rc.parse_header(text), text, "q.smt2")
    assert any("no ASSUMES line stating A19" in p for p in probs), probs


# Review of A19: a frame address built from what a callee returned or wrote was handed out below the floor without
# lowering it, so s.lo[0] (7 vs 8) went unread by the comparison and the pair was proven. Now A19 is off on that path.
GET = ("__attribute__((noinline)) int *get(int *p) { int *volatile v = p; return v; }\n"
       "__attribute__((noinline)) void init(int *p) { *(int **)p = p + 1; }\n"
       "__attribute__((noinline)) long use(int *p, long a, long b, long c, long d, long e) "
       "{ return p[0] + a + b + c + d + e; }\n")
HIDDEN = {"returned": "int *p = get(s.hi); return use(p - 4, 0, 0, 0, 0, 0);",
          "written": "init(s.hi); return use(*(int **)s.hi - 5, 0, 0, 0, 0, 0);"}


@pytest.mark.parametrize("how", sorted(HIDDEN))
def test_a_frame_address_built_from_a_callee_output_turns_a19_off(how):
    body = ("struct S { int lo[4]; int hi[4]; };\n"
            "long f(int a) { struct S s = {{7, a}, {2}}; " + HIDDEN[how] + " }\n")
    rec = ("#include <stddef.h>\nint *get(int *p);\nvoid init(int *p);\n"
           "long use(int *p, long a, long b, long c, long d, long e);\n" + body.split("\n")[0] + "\n"
           "_Static_assert(offsetof(struct S, hi) == 16, \"hi\");\n" + body.split("\n")[1].replace("{7, a}", "{8, a}"))
    img = original(GET + body, TARGET)
    sigs = {img.symbols["get"]: Signature(8, [8], no_stack_reads=True),
            img.symbols["init"]: Signature(0, [8], no_stack_reads=True),
            img.symbols["use"]: Signature(8, [8] * 6, no_stack_reads=True)}
    p = _pair(img, "f", rec, SIG, sigs, ["get", "init", "use"])
    r = p.prove(60_000, frame_temps=True)
    assert r.verdict != equiv.PROVEN, (r.verdict, r.reason)
