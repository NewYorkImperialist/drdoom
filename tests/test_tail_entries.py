"""Assumption A17: a tail call to a real function's entry (verify.Pair._borrow_refusal, drdoom/borrow_ni.py).

A target that is a function's entry is trusted to be the C function it looks like, as A4 and A10 trust every
called function, unless borrow_ni's refuter shows it depends on what its jumper left. A proof that rests on the
assumption states A17 (Result.assumptions), names the targets in a label (Result.relaxed, so the pipeline says
"PROVEN (assumes ...)") and lists them in the certificate header with a hash of their bytes. A proof that
doesn't, because the refuter's own answer was exact, mentions A17 nowhere.
"""

from __future__ import annotations

import hashlib

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Signature as S
from tests.helpers import original, prove_and_replay

# t sums 1..n: a loop, which the refuter (loop bound 1) cuts, so it can't be exact. u is straight-line.
LOOP = {
    "x86_64-elf": " xor %eax, %eax\\n1:\\n add %rdi, %rax\\n dec %rdi\\n jg 1b\\n ret\\n",
    "aarch64-elf": " mov x1, x0\\n mov x0, #0\\n1:\\n add x0, x0, x1\\n subs x1, x1, #1\\n b.gt 1b\\n ret\\n",
    "aarch64-macho": " mov x1, x0\\n mov x0, #0\\n1:\\n add x0, x0, x1\\n subs x1, x1, #1\\n b.gt 1b\\n ret\\n",
}
PLUS1 = {"x86_64-elf": " lea 1(%rdi), %rax\\n ret\\n", "aarch64-elf": " add x0, x0, #1\\n ret\\n",
         "aarch64-macho": " add x0, x0, #1\\n ret\\n"}
JUMP = {"x86_64-elf": " lea 1(%rdi), %rdi\\n jmp {t}\\n", "aarch64-elf": " add x0, x0, #1\\n b {t}\\n",
        "aarch64-macho": " add x0, x0, #1\\n b {t}\\n"}


def asm_fn(fmt: str, name: str, body: str) -> str:
    if fmt == "x86_64-elf":
        return f'__asm__(".globl {name}\\n.type {name}, @function\\n{name}:\\n{body}.size {name}, .-{name}\\n");\n'
    if fmt == "aarch64-elf":
        return (f'__asm__(".globl {name}\\n.type {name}, %function\\n.p2align 2\\n{name}:\\n{body}'
                f'.size {name}, .-{name}\\n");\n')
    return f'__asm__(".globl _{name}\\n.p2align 2\\n_{name}:\\n{body}");\n'


def jumper(fmt: str, target: str) -> tuple[str, str]:
    t = target if fmt != "aarch64-macho" else "_" + target
    body = (LOOP if target == "t" else PLUS1)[fmt]
    src = asm_fn(fmt, target, body) + asm_fn(fmt, "f", JUMP[fmt].replace("{t}", t))
    rec = f"long {target}(long);\nlong f(long x) {{ return {target}(x + 1); }}\n"
    return src, rec


def proof(fmt: str, target: str):
    src, rec = jumper(fmt, target)
    img = original(src, fmt)
    res, _, fuzz = prove_and_replay(img, "f", rec, S(8, [8]), {img.symbols[target]: S(8, [8])}, [target], fuzz=50)
    assert not fuzz, fuzz
    return img, res


def test_a17_is_stated_only_when_used():
    for arch in (X86_64, AARCH64):
        plain = [t.split(".", 1)[0] for t in equiv._assumption_text(arch)]
        assert "A17" not in plain and plain[-1] == "A16", plain
        used = equiv._assumption_text(arch, ("A17",))
        a17 = used[-1]
        assert a17.startswith("A17. A jump out of the function to the entry of a function in the binary"), a17
        assert "Stated only" not in a17 and "drdoom/borrow_ni.py" in a17 and "as A4 and A10 assume" in a17, a17
        assert ("direction flag" in a17) == (arch is X86_64), a17
        assert "x86-64" not in a17 or arch is X86_64, a17


@pytest.mark.parametrize("fmt", ["x86_64-elf", pytest.param("aarch64-elf", marks=pytest.mark.slow),
                                 pytest.param("aarch64-macho", marks=pytest.mark.slow)])
def test_tail_call_to_a_function_with_a_loop_rests_on_a17(fmt):
    img, r = proof(fmt, "t")
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    assert any(a.startswith("A17.") for a in r.assumptions), [a[:4] for a in r.assumptions]
    label = equiv.tail_entry_label(r.tail_assumed)
    assert r.relaxed == [label], r.relaxed
    assert label == ("the function its tail call jumps to (t) reads only what a call passes it, as a C function does "
                     "(assumption A17), not what the jumper left in other registers, in the flags or in its dead "
                     "stack frame"), label
    addr, code = img.function_bytes("t")
    assert len(r.tail_assumed) == 1, r.tail_assumed
    line = r.tail_assumed[0]
    assert line.startswith(f"t at {addr:#x} ({len(code)} bytes, sha256 {hashlib.sha256(code).hexdigest()}): "), line
    assert "loop bound" in line, line
    head = [ln for ln in r.smt2.splitlines() if ln.startswith(";")]
    assert f"; tail call to a function entry (A17): {line}" in head, head
    assert any("Each A17 line's target is assumed to read only what a call passes it" in ln for ln in head), head


def test_tail_call_to_a_straight_line_function_needs_no_assumption():
    """The refuter's answer for u is exact (no path cut, nothing left out): a proof, so A17 is not used."""
    _, r = proof("x86_64-elf", "u")
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    assert not r.tail_assumed and not r.relaxed, (r.tail_assumed, r.relaxed)
    assert not any(a.startswith("A17.") for a in r.assumptions)
    assert "A17" not in r.smt2


def test_a17_label_names_every_target():
    lines = ["t at 0x1000 (4 bytes, sha256 00): x", "g at 0x2000 (8 bytes, sha256 11): y"]
    assert equiv.tail_entry_label(lines).startswith("the functions its tail calls jump to (t, g) read only what a "
                                                    "call passes them, as a C function does (assumption A17)")


@pytest.mark.slow
def test_pipeline_reports_proven_assuming_a17(tmp_path, monkeypatch):
    """The pipeline turns the label into PROVEN (assumes ...), with the A17 line in the certificate."""
    import dataclasses
    import json

    from rich.console import Console

    from drdoom import pipeline
    from drdoom.persona import Output
    from tests.fakes import FakeScribe, answer, fake_analyze, prototype_of
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    src, rec = jumper("x86_64-elf", "t")
    img = original(src, "x86_64-elf")
    out = tmp_path / "out"
    con = Console(record=True, width=200, color_system=None)
    scribe = FakeScribe({"f": [answer("f", rec, callees_used=["t"])]})
    fake = fake_analyze(img, ["f"], calls={"f": ["t"]}, data={})

    def analyze(binary):
        return {a: dataclasses.replace(d, signature=prototype_of(rec, "f")) for a, d in fake(binary).items()}

    opts = pipeline.Options(timeout_ms=60000, fuzz_proven=50, fuzz_tested=50, max_repairs=0)
    pipeline.run(img.path, out, scribe, Output("quiet", console=con, err_console=con), analyze=analyze, options=opts)
    (f,) = [fn for fn in json.loads((out / "report.json").read_text())["functions"] if fn["orig_name"] == "f"]
    assert f["verdict"] == pipeline.PROVEN_ASSUMING, (f["verdict"], f["detail"])
    assert any("assumption A17" in a and "(t)" in a for a in f["assumes"]), f["assumes"]
    certs = [p.read_text() for p in out.rglob("*.smt2")]
    assert any("; tail call to a function entry (A17): t at " in c for c in certs), [c[:200] for c in certs]
    assert any("; ASSUMES (not checked): A17: t at 0x" in c for c in certs), [c[:200] for c in certs]

    # review-borrow-f B1: recheck accepts the honest report and rejects it relabelled as plain PROVEN, or with
    # the certificate's ASSUMES lines taken out.
    from tests.test_certificate_hardening import _opts, recheck
    report = out / "report.json"
    _, mism, _ = recheck.check_report(report, _opts())
    assert not mism, mism
    doc = json.loads(report.read_text())
    honest = report.read_text()
    for fn in doc["functions"]:
        if fn["orig_name"] == "f":
            fn.update(verdict=pipeline.PROVEN, assumes=[], label="PROVEN")
    report.write_text(json.dumps(doc))
    _, mism, _ = recheck.check_report(report, _opts())
    assert any("A17 line" in m for m in mism), mism
    report.write_text(honest)
    for cert in out.rglob("*.smt2"):
        cert.write_text("\n".join(ln for ln in cert.read_text().splitlines() if not ln.startswith("; ASSUMES")) + "\n")
    _, mism, _ = recheck.check_report(report, _opts())
    assert any("has no ASSUMES line for it" in m for m in mism), mism


# ------------------------------------------------- what the refuter refuses, so A17 never covers it (round 4)

@pytest.mark.parametrize("code", [
    # F7: the leftover becomes the onward callee's return address; the slot is in writable memory, so the
    # jump's target is unbounded: the refuter takes it as a tail call and compares the stack it leaves. (Here
    # no image holds the slot, so it may also alias the window; end to end, the stack is what differs.)
    "push r11; jmp qword ptr [rip+0x2000]",
    "jmp r11",                                      # a jump to where the jumper's R11 points
])
def test_refuter_compares_what_an_unbounded_jump_out_leaves(code):
    from drdoom import borrow_ni
    from tests.helpers import tail_target
    from tests.test_holes_f2 import asm as x86_asm
    out = tail_target(X86_64, x86_asm(code), refute=True)
    assert out.verdict == borrow_ni.DEPENDS and "R11" in out.why, out
    # Unbounded, it is still refused as code with no symbol, which must be proven with nothing left out.
    assert tail_target(X86_64, x86_asm(code)).verdict == borrow_ni.UNDECIDED


@pytest.mark.parametrize("code,why", [
    ("mrs x0, nzcv; ret", "reads nzcv"),            # F10: the flags read whole, a register the executor skips
    ("cntp x0, p0, p0.b; ret", "reads p0"),         # F2: an SVE op the executor doesn't model, passed P0
])
def test_refuter_counts_reads_of_unmodelled_leftovers(code, why):
    from drdoom import borrow_ni
    from tests.helpers import tail_target
    from tests.test_sysreg3_fixes import a64_sve
    out = tail_target(AARCH64, a64_sve(code), refute=True)
    assert out.verdict == borrow_ni.DEPENDS and why in out.why, out


def test_target_returning_rax_after_a_void_callee_is_refused():
    """A target that calls a function declared void and then returns RAX hands back its jumper's RAX when the
    callee leaves RAX alone. equiv's Differ leaves out that "result" twin when RAX held its entry value (the
    caller's junk, in a proof of the function itself); in the two-run check RAX at entry is the leftover under
    test, so it is compared: refused, named or not. After a callee with no signature it is a twin the refuter
    leaves out (`return g(x)`), so no exact answer: A17."""
    from drdoom import borrow_ni
    from tests.helpers import tail_target
    from tests.test_holes_f2 import asm as x86_asm
    code = x86_asm("sub rsp, 8; movabs r11, 0x5000; call r11; add rsp, 8; ret")
    for refute in (False, True):
        out = tail_target(X86_64, code, ret_bytes=4, callee_sigs={0x5000: S(0, [])}, refute=refute)
        assert out.verdict == borrow_ni.DEPENDS and "callee's result" in out.why, (refute, out)
    out = tail_target(X86_64, code, ret_bytes=4, refute=True)
    assert out.verdict == borrow_ni.INDEPENDENT and not out.exact, out


def test_a17_carries_through_a_wrapper():
    """Reviewer F2: u is a plain wrapper (`jmp t`), exact by itself, but t (a loop) is taken under A17. A proof
    of f, which jumps to u, rests on A17 for t: it says so, with t's line marked as reached through u."""
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "t", LOOP[fmt]) + asm_fn(fmt, "u", " jmp t\\n")
           + asm_fn(fmt, "f", JUMP[fmt].replace("{t}", "u")))
    img = original(src, fmt)
    rec = "long u(long);\nlong f(long x) { return u(x + 1); }\n"
    sigs = {img.symbols["u"]: S(8, [8]), img.symbols["t"]: S(8, [8])}
    res, _, fuzz = prove_and_replay(img, "f", rec, S(8, [8]), sigs, ["u"], fuzz=30)
    assert not fuzz, fuzz
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert len(res.tail_assumed) == 1 and res.tail_assumed[0].startswith("t at 0x"), res.tail_assumed
    assert res.tail_assumed[0].endswith("(reached through a tail call from u)"), res.tail_assumed
    assert res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], res.relaxed


def test_a_cycle_of_tail_calls_leaves_no_stale_acceptance():
    """Reviewer F3: t jumps to u, u jumps back to t, and t returns R11 on the other branch. Checking t checks u
    with the jump back to t taken unchecked; t is refused, and u must not stay accepted for a later jump."""
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "t", " test %edi, %edi\\n jne u\\n mov %r11, %rax\\n ret\\n")
           + asm_fn(fmt, "u", " xor %edi, %edi\\n jmp t\\n")
           + asm_fn(fmt, "f", " lea 1(%rdi), %rdi\\n jmp t\\n")
           + asm_fn(fmt, "g", " lea 1(%rdi), %rdi\\n jmp u\\n"))
    img = original(src, fmt)
    sigs = {img.symbols["u"]: S(8, [8]), img.symbols["t"]: S(8, [8])}
    for name in ("f", "g"):
        rec = f"long {'t' if name == 'f' else 'u'}(long);\nlong {name}(long x) {{ return " \
              f"{'t' if name == 'f' else 'u'}(x + 1); }}\n"
        res, _, _ = prove_and_replay(img, name, rec, S(8, [8]), sigs, ["t" if name == "f" else "u"], fuzz=0)
        assert res.verdict == equiv.UNSUPPORTED and "not a C function" in res.reason, (name, res.verdict, res.reason)
        assert name == "f" or "it goes on to" in res.reason, res.reason


def test_a17_is_kept_for_a_tail_target_that_never_returns():
    """review-borrow-f B2: a jump to a function that never returns ends its path as "noreturn", not "tailcall".
    T is accepted under A17 (its refuter gives up at the ud2), so the proof rests on A17 and must say so. Here
    T hands g the R11 its jumper left, which the refuter never reached: without the label this was plain
    PROVEN, though the original calls g(1) and the rewrite g(whatever R11 held)."""
    from tests.helpers import _pair
    fmt = "x86_64-elf"
    branches = "".join(f" test ${1 << i}, %edi\\n jz 1{i}f\\n inc %rax\\n1{i}:\\n" for i in range(6))
    t = " xor %eax, %eax\\n" + branches + " mov %r11, %rdi\\n call g\\n ud2\\n"
    src = (asm_fn(fmt, "g", " ret\\n") + asm_fn(fmt, "T", t)
           + asm_fn(fmt, "f", " mov $1, %r11d\\n lea 1(%rdi), %rdi\\n jmp T\\n"))
    img = original(src, fmt)
    sigs = {img.symbols["T"]: S(0, [8]), img.symbols["g"]: S(0, [8])}
    p = _pair(img, "f", "void T(long);\nvoid f(long x) { T(x + 1); }\n", S(0, [8]), sigs, ["T"])
    assert p.ends.decision(img.symbols["T"]) is not None        # T never returns
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert len(res.tail_assumed) == 1 and res.tail_assumed[0].startswith("T at 0x"), res.tail_assumed
    assert res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], res.relaxed
    assert any(a.startswith("A17") for a in res.assumptions), res.assumptions


def test_macho_local_label_inside_a_function_is_no_function_entry():
    """review-borrow-f B3: on Mach-O every symbol in __text cuts a function, so a local label inside
    hand-written code looked like a function entry (the refuter and A17 instead of the full check). ld64 lists
    such a label in LC_FUNCTION_STARTS too; an entry is now an external symbol, or a local one the code before
    it doesn't run into. A static C function still is one."""
    from drdoom import build, contract, verify
    src = ('__asm__(".globl _h\\n.p2align 2\\n_h:\\n mov x9, #5\\n cbz x0, 2f\\n add x9, x9, #1\\n2:\\n'
           '_inner:\\n mov x0, x9\\n ret\\n");\n'
           '__asm__(".globl _f\\n.p2align 2\\n_f:\\n b _inner\\n");\n'
           'static long __attribute__((noinline)) s(long x) { return x * 3; }\n'
           'long (*keep)(long) = s;\n')
    img = original(src, "aarch64-macho")
    inner = img.symbols["inner"]
    rec = build.recompile("long inner(long);\nlong f(long x) { return inner(x); }\n", "f", img.arch,
                          {"inner": inner}, base=build.recompile_base(img), abi=contract.abi_of(img))
    f = img.functions["f"]
    p = verify.Pair(img, f.addr, img.read(f.addr, f.size), rec, S(8, [8]), {inner: S(8, [8])}, "f")
    assert "inner" in img.functions and p._function_entry(inner) == "", p._function_entry(inner)
    assert p._function_entry(img.symbols["h"]) == "h"
    assert p._function_entry(img.symbols["s"]) == "s"


def test_argument_register_holding_a_callees_junk_is_a_leftover_at_a_tail_call():
    """review-borrow-f B4: g leaves a stack address in RSI and f then jumps to T, which returns RSI. equiv
    leaves RSI uncompared at the tail call (an earlier call's junk, A10), but the target check shared it
    between its two runs, so T came out exact and this was plain PROVEN although the two versions' frames
    (and so the returned addresses) differ. Such registers are now leftovers for the target check."""
    from tests.helpers import _pair
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "g", " lea -16(%rsp), %rsi\\n ret\\n") + asm_fn(fmt, "T", " mov %rsi, %rax\\n ret\\n")
           + asm_fn(fmt, "f", " sub $8, %rsp\\n call g\\n add $8, %rsp\\n jmp T\\n"))
    img = original(src, fmt)
    rec = "void g(void);\nlong T(void);\nlong f(void) { volatile long pad[8]; pad[0] = 0; g(); return T(); }\n"
    p = _pair(img, "f", rec, S(8, []), {img.symbols["g"]: S(0, [])}, ["g", "T"])     # T: no signature
    res = p.prove()
    assert not (res.verdict == equiv.PROVEN and not res.relaxed), (res.verdict, res.relaxed, res.reason)


def test_junk_argument_register_is_a_leftover_at_a_jump_that_never_returns():
    """Red team cert-3 T5: B4's leftovers were passed only at an ordinary tail call. g leaves a stack address in
    RSI; f then jumps to T, which never returns and hands RSI to nr. equiv leaves RSI uncompared at that jump
    (an earlier call's junk, A10), and the target check shared it, so this was plain PROVEN although the two
    versions' frames (and so the address nr gets) differ (on hardware: base-80 against base-48)."""
    from tests.helpers import _pair
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "g", " lea -16(%rsp), %rsi\\n ret\\n") + asm_fn(fmt, "nr", " ud2\\n")
           + asm_fn(fmt, "T", " push %rsi\\n push %rsi\\n mov %rsi, %rdi\\n xor %eax, %eax\\n call nr\\n")
           + asm_fn(fmt, "f", " sub $40, %rsp\\n call g\\n add $40, %rsp\\n jmp T\\n"))
    img = original(src, fmt)
    p = _pair(img, "f", "void g(void);\nvoid T(void);\nvoid f(void) { g(); T(); }\n", S(0, []),
              {img.symbols["g"]: S(0, [])}, ["g", "T"])     # T: no signature
    assert p.ends.decision(img.symbols["T"]) is not None        # T never returns
    res = p.prove()
    assert not (res.verdict == equiv.PROVEN and not res.relaxed), (res.verdict, res.relaxed, res.reason)
    assert res.verdict == equiv.UNSUPPORTED and "depends on RSI" in res.reason, (res.verdict, res.reason)


NORETURN_SAVED = {   # (nr, T, f): T never returns and passes nr its jumper's RBX / x19; f sets that register first
    "x86_64-elf": (" ud2\\n", " mov %rbx, %rdi\\n push %rdi\\n push %rdi\\n xor %eax, %eax\\n call nr\\n",
                   " mov $1, %ebx\\n jmp T\\n"),
    "aarch64-elf": (" udf #0\\n", " mov x0, x19\\n bl nr\\n", " mov x19, #1\\n b T\\n"),
}


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_callee_saved_registers_are_leftovers_at_a_jump_that_never_returns(fmt):
    """Red team cert-3 T6: at a jump to code that never returns equiv compares no callee-saved register (A12),
    but the target check shared them between its two runs, as at an ordinary tail call. T reads RBX / x19, which
    f sets to 1 and the C (`T();`) leaves as its caller had it: plain PROVEN, though on hardware nr gets 1 from
    the original and the caller's value from the C. They are now leftovers there: refused."""
    from tests.helpers import _pair
    nr, t, f = NORETURN_SAVED[fmt]
    img = original(asm_fn(fmt, "nr", nr) + asm_fn(fmt, "T", t) + asm_fn(fmt, "f", f), fmt)
    p = _pair(img, "f", "void T(void);\nvoid f(void) { T(); }\n", S(0, []), {img.symbols["T"]: S(0, [])}, ["T"])
    assert p.ends.decision(img.symbols["T"]) is not None        # T never returns
    res = p.prove()
    assert not (res.verdict == equiv.PROVEN and not res.relaxed), (res.verdict, res.relaxed, res.reason)
    reg = "RBX" if fmt == "x86_64-elf" else "x19"
    assert res.verdict == equiv.UNSUPPORTED and f"depends on {reg}" in res.reason, (res.verdict, res.reason)
    rep = p.fuzz(20)            # random testing asks the same of the target (Pair.target_refusal)
    assert rep.refused and not rep.enough, rep.to_dict()


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_compiled_c_that_never_returns_and_saves_registers_is_still_accepted(fmt):
    """The other side of T6: compiled C that never returns keeps its caller's callee-saved registers (and x30)
    in its frame, where a callee with no stack arguments declared could read them. The refuter counts such an
    untouched saved register as it counts the jumper's RAX in clang's `push rax`: not a dependence, but not an
    exact answer either, so the jump rests on A17 (it was exact when the registers were shared)."""
    from tests.helpers import _pair
    jmp = " lea 1(%rdi), %rdi\\n jmp T\\n" if fmt == "x86_64-elf" else " add x0, x0, #1\\n b T\\n"
    src = (asm_fn(fmt, "sink", " ret\\n") + asm_fn(fmt, "nr", NORETURN_SAVED[fmt][0])
           + "void sink(long); void nr(void);\n"
           "void T(long x) { long y = x * 3; sink(x); sink(y); nr(); for (;;) sink(y); }\n"
           + asm_fn(fmt, "f", jmp))
    img = original(src, fmt)
    t = img.symbols["T"]
    p = _pair(img, "f", "void T(long);\nvoid f(long x) { T(x + 1); }\n", S(0, [8]),
              {t: S(0, [8]), img.symbols["sink"]: S(0, [8])}, ["T"])
    assert p.ends.decision(t) is not None
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], res.relaxed
    rep = p.fuzz(20)            # random testing rests on A17 for T too, and says so (red team cert-3 T1)
    assert rep.ok and not rep.refused and rep.assumes == res.relaxed, rep.to_dict()


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_random_testing_refuses_a_tail_target_that_reads_a_callees_junk(fmt):
    """Red team cert-3 T4: B4 made the prover refuse the jump to T (T returns RSI / x1, which g left there), but
    random testing asked its target check with no junk, accepted T, and agreed on every run: TESTED (on hardware
    the two versions return different stack addresses). Testing now passes the same junk registers."""
    from tests.helpers import _pair
    if fmt == "x86_64-elf":
        g, t, f = (" lea -16(%rsp), %rsi\\n ret\\n", " mov %rsi, %rax\\n ret\\n",
                   " sub $8, %rsp\\n call g\\n add $8, %rsp\\n jmp T\\n")
    else:
        g, t, f = (" sub x1, sp, #16\\n ret\\n", " mov x0, x1\\n ret\\n",
                   " stp x29, x30, [sp, #-16]!\\n mov x29, sp\\n bl g\\n ldp x29, x30, [sp], #16\\n b T\\n")
    img = original(asm_fn(fmt, "g", g) + asm_fn(fmt, "T", t) + asm_fn(fmt, "f", f), fmt)
    rec = ("void g(void);\nlong T(void);\n"
           "long f(void) { volatile long pad[8]; pad[0] = 0; pad[7] = 0; g(); return T(); }\n")
    p = _pair(img, "f", rec, S(8, []), {img.symbols["g"]: S(0, [])}, ["g", "T"])     # T: no signature
    rep = p.fuzz(30)
    assert rep.refused and not rep.enough, rep.to_dict()
    assert "depends on" in rep.refused_detail, rep.refused_detail


def test_random_testing_states_a17_for_a_tail_target_it_rests_on():
    """Red team cert-3 T1: when the prover gives no answer the pipeline tests at random, and a run's jump to t is
    modelled as a call to a C function, exactly as the prover takes t under A17 (its refuter cuts t's loop). t
    adds the R11 its jumper left after 3 loop trips (f sets R11 = 1, the C leaves its caller's), so on hardware
    the versions differ, yet every run agrees: TESTED with no label. The report now carries the A17 label (the
    prover is not run here: f's divisions keep it busy for minutes, and target_refusal runs the target check)."""
    from tests.helpers import _pair
    fmt = "x86_64-elf"
    t = (" xor %eax, %eax\\n mov %rdi, %rcx\\n1:\\n add %rcx, %rax\\n dec %rcx\\n jg 1b\\n"
         " cmp $3, %rdi\\n jl 2f\\n add %r11, %rax\\n2:\\n ret\\n")
    f = (" mov %rdi, %rax\\n xor %edx, %edx\\n mov $10, %ecx\\n div %rcx\\n xor %edx, %edx\\n mov $7, %ecx\\n"
         " div %rcx\\n mov %rax, %r10\\n mov %rdi, %rax\\n xor %edx, %edx\\n mov $13, %ecx\\n div %rcx\\n"
         " lea (%r10,%rdx), %rdi\\n mov %r10, %rcx\\n mov %rax, %rdx\\n mov $1, %r11d\\n jmp t\\n")
    img = original(asm_fn(fmt, "t", t) + asm_fn(fmt, "f", f), fmt)
    rec = "long t(long);\nlong f(long x) { unsigned long u = x; return t((long)(u / 10 / 7 + u % 13)); }\n"
    p = _pair(img, "f", rec, S(8, [8]), {img.symbols["t"]: S(8, [8])}, ["t"])
    rep = p.fuzz(60)
    assert rep.ok and not rep.refused, rep.to_dict()
    assert len(rep.tail_assumed) == 1 and rep.tail_assumed[0].startswith("t at 0x"), rep.tail_assumed
    assert rep.assumes[-1] == equiv.tail_entry_label(rep.tail_assumed), rep.assumes
    assert rep.to_dict()["assumes"] == rep.assumes


X8_SRC = r'''long buf[3];
__asm__(".globl g\n.type g, %function\n.p2align 2\ng:\n str x0, [x8]\n str x0, [x8, #8]\n str x0, [x8, #16]\n ret\n"
        ".size g, .-g\n");
__asm__(".globl f\n.type f, %function\n.p2align 2\nf:\n stp x29, x30, [sp, #-16]!\n mov x29, sp\n"
        " mov x9, #10\n udiv x10, x0, x9\n mov x9, #7\n udiv x10, x10, x9\n mov x9, #13\n udiv x11, x0, x9\n"
        " msub x12, x11, x9, x0\n add x0, x10, x12\n adrp x8, buf\n add x8, x8, :lo12:buf\n bl g\n"
        " adrp x9, buf\n ldr x0, [x9, :lo12:buf]\n ldp x29, x30, [sp], #16\n ret\n.size f, .-f\n");
'''
X8_REC = ("long g(long);\nextern long buf[3];\n"
          "long f(long x) { unsigned long u = x; g((long)(u / 10 / 7 + u % 13)); return buf[0]; }\n")


def test_random_testing_compares_or_labels_x8_at_calls():
    """Red team cert-3 T3: the prover compares arm64 x8 at every call (outright where the callee is declared to
    return a struct through it, else under the label "x8"); random testing never looked at it. g returns a
    struct through x8 = &buf; the C declares g as returning a long, so clang's build calls g with whatever x8
    held (it crashes on hardware), and every run agreed: TESTED with no label. Now the verdict carries the "x8"
    label, and with g declared as returning a struct the runs differ."""
    from drdoom import replay
    from tests.helpers import _pair
    img = original(X8_SRC, "aarch64-elf")
    g = img.symbols["g"]
    p = _pair(img, "f", X8_REC, S(8, [8]), {g: S(8, [8])}, ["g", "buf"])
    rep = p.fuzz(30)
    assert rep.ok and replay.SKIP_X8 in rep.skipped, rep.to_dict()
    assert equiv._relaxation_labels(p.arch, p.sig)["x8"] in rep.assumes, rep.assumes
    p = _pair(img, "f", X8_REC, S(8, [8]), {g: S(0, [8], sret=True)}, ["g", "buf"])
    rep = p.fuzz(30)
    assert not rep.ok and any("struct-return pointer (x8)" in d for d in rep.failure), rep.to_dict()


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_bits_above_a_declared_argument_are_leftovers_in_the_target_check(fmt):
    """Red team cert-3 T2: equiv compares a declared double argument in its low 8 bytes only, but the target
    check shared the whole vector register. T (`long T(double)`) returns the upper half, where f puts s: plain
    PROVEN against `return T(d);`, though on hardware the versions return s and 0. Those bytes are leftovers now;
    a function entry whose runs differ only through them rests on A17 (a C function reads its declared part)."""
    from tests.helpers import _pair
    if fmt == "x86_64-elf":
        t, f = (" movhlps %xmm0, %xmm0\\n movq %xmm0, %rax\\n ret\\n",
                " mov %rdi, -8(%rsp)\\n movhps -8(%rsp), %xmm0\\n jmp T\\n")
    else:
        t, f = " mov x0, v0.d[1]\\n ret\\n", " mov v0.d[1], x0\\n b T\\n"
    img = original(asm_fn(fmt, "T", t) + asm_fn(fmt, "f", f), fmt)
    tsig = S(8, [], has_float=True, float_args=((0, 8),), float_exact=True)
    fsig = S(8, [8], has_float=True, float_args=((0, 8),), float_exact=True)
    p = _pair(img, "f", "long T(double);\nlong f(double d, long s) { return T(d); }\n", fsig,
              {img.symbols["T"]: tsig}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.PROVEN and res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], \
        (res.verdict, res.relaxed, res.reason)
    # T declares no integer parameter, so its integer registers count too: both kinds are named.
    assert "an argument register past, or the bits of one above, what its signature declares" in \
        res.tail_assumed[0] and "XMM0 above its low 8" in res.tail_assumed[0].replace("q0 above", "XMM0 above"), \
        res.tail_assumed


def test_argument_register_past_a_declared_count_is_a_leftover_in_the_target_check():
    """T2's other half (red team cert-3 T5 with T's signature): T, declared with no parameters, hands nr the RSI
    that g left; equiv compares no argument register past a signature's count at the jump, and the target check
    shared RSI: plain PROVEN. Now a leftover: the proof rests on A17 and says so."""
    from tests.helpers import _pair
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "g", " lea -16(%rsp), %rsi\\n ret\\n") + asm_fn(fmt, "nr", " ud2\\n")
           + asm_fn(fmt, "T", " push %rsi\\n push %rsi\\n mov %rsi, %rdi\\n xor %eax, %eax\\n call nr\\n")
           + asm_fn(fmt, "f", " sub $40, %rsp\\n call g\\n add $40, %rsp\\n jmp T\\n"))
    img = original(src, fmt)
    p = _pair(img, "f", "void g(void);\nvoid T(void);\nvoid f(void) { g(); T(); }\n", S(0, []),
              {img.symbols["g"]: S(0, []), img.symbols["T"]: S(0, [])}, ["g", "T"])
    res = p.prove()
    assert res.verdict == equiv.PROVEN and res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], \
        (res.verdict, res.relaxed, res.reason)
    assert "an argument register past those its signature declares" in res.tail_assumed[0], res.tail_assumed


def test_compiled_c_passing_on_a_narrow_argument_is_still_accepted():
    """The other side of T2: compiled C passes a narrow argument on as the register it is in, to a callee of its
    own that the target check (no signature for it) compares whole. Not refused: accepted under A17."""
    from tests.helpers import _pair
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "sink", " ret\\n") + "long sink(int);\nlong T(int x) { return sink(x) + 1; }\n"
           + asm_fn(fmt, "f", " lea 1(%rdi), %edi\\n jmp T\\n"))
    img = original(src, fmt)
    p = _pair(img, "f", "long T(int);\nlong f(int x) { return T(x + 1); }\n", S(8, [4]),
              {img.symbols["T"]: S(8, [4])}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert res.relaxed in ([], [equiv.tail_entry_label(res.tail_assumed)]), res.relaxed


NORETURN_FRAME = {   # (nr, T, f): T never returns and hands nr what is at its stack pointer; f jumps with its frame
    "x86_64-elf": (" ud2\\n", " mov (%rsp), %rdi\\n call nr\\n", " sub $24, %rsp\\n movq $7, (%rsp)\\n jmp T\\n"),
    "aarch64-elf": (" udf #0\\n", " ldr x0, [sp]\\n bl nr\\n",
                    " sub sp, sp, #32\\n mov x9, #7\\n str x9, [sp]\\n b T\\n"),
}


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_jump_that_never_returns_with_the_frame_allocated_is_refused(fmt):
    """review-stack-fix S2: at a jump to code that never returns equiv compares no stack pointer, and the target
    check takes what is at and above it for the caller's memory. f jumps to T with its frame still allocated;
    T reads its return-address slot: plain PROVEN (x86-64) against `T();`, though on hardware nr gets 7 from the
    original and the caller's return address from the C. Refused now, in the prover and in random testing."""
    from tests.helpers import _pair
    nr, t, f = NORETURN_FRAME[fmt]
    img = original(asm_fn(fmt, "nr", nr) + asm_fn(fmt, "T", t) + asm_fn(fmt, "f", f), fmt)
    p = _pair(img, "f", "void T(void);\nvoid f(void) { T(); }\n", S(0, []),
              {img.symbols["T"]: S(0, []), img.symbols["nr"]: S(0, [8], trusted=True)}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED and "stack frame still allocated" in res.reason, (res.verdict, res.reason)
    rep = p.fuzz(20)
    assert rep.refused and not rep.enough and "still allocated" in rep.refused_detail, rep.to_dict()


X8_FRAME_SRC = r'''
__asm__(".globl g\n.type g, %function\n.p2align 2\ng:\n str x0, [x8]\n str x0, [x8, #8]\n str x0, [x8, #16]\n ret\n"
        ".size g, .-g\n");
__asm__(".globl f\n.type f, %function\n.p2align 2\nf:\n stp x29, x30, [sp, #-48]!\n mov x29, sp\n str x19, [sp, #16]\n"
        " mov x19, x0\n mov x9, #10\n udiv x10, x0, x9\n mov x9, #7\n udiv x10, x10, x9\n mov x9, #13\n"
        " udiv x11, x0, x9\n msub x12, x11, x9, x0\n add x0, x10, x12\n add x8, sp, #24\n bl g\n"
        " mov x0, x19\n ldr x19, [sp, #16]\n ldp x29, x30, [sp], #48\n ret\n.size f, .-f\n");
'''


def test_random_testing_sees_x8_holding_a_frame_address_in_one_version_only():
    """review-stack-fix S1: the T3 fix skipped calls where either version's x8 held a frame address, leaving it
    to the frame model, which compares only frames visible in both versions. The original passes g a frame
    temporary in x8, the C (g declared as returning a long) clang's scratch value: TESTED with no label (the C
    crashes on hardware). Now labelled "x8", and a difference where g is declared to return a struct."""
    from drdoom import replay
    from tests.helpers import _pair
    img = original(X8_FRAME_SRC, "aarch64-elf")
    g = img.symbols["g"]
    rec = "long g(long);\nlong f(long x) { unsigned long u = x; g((long)(u / 10 / 7 + u % 13)); return x; }\n"
    p = _pair(img, "f", rec, S(8, [8]), {g: S(8, [8])}, ["g"])
    rep = p.fuzz(30)
    assert rep.ok and replay.SKIP_X8 in rep.skipped, rep.to_dict()
    p = _pair(img, "f", rec, S(8, [8]), {g: S(0, [8], sret=True)}, ["g"])
    rep = p.fuzz(30)
    assert not rep.ok and any("in one version only" in d for d in rep.failure), rep.to_dict()


def test_random_testing_sees_a_float_dropped_at_a_variadic_call_through_a_pointer():
    """review-stack-fix S3: the original passes a double to a variadic callback (GCC's code for
    `return fp(x, 1.5);`: XMM0 = 1.5, AL = 1, jmp *r11); the C drops it and has no float anywhere, so testing
    compared no vector register (float_aware is false) and AL only at variadic signatures: TESTED with no
    label (on hardware a callback summing its va_args returns 4 against 7 for x = 1). No TESTED now."""
    from tests.helpers import _pair
    fmt = "x86_64-elf"
    f = (" mov %rdi, %r11\\n mov %rsi, %rdi\\n movabs $0x3ff8000000000000, %rax\\n movq %rax, %xmm0\\n"
         " mov $1, %eax\\n jmp *%r11\\n")
    img = original(asm_fn(fmt, "f", f), fmt)
    p = _pair(img, "f", "typedef long (*cb_t)(long);\nlong f(cb_t fp, long x) { return fp(x); }\n",
              S(8, [8, 8]), {}, [])
    rep = p.fuzz(30)
    assert rep.ok and not rep.enough and "xmm0" in rep.float_blind, rep.to_dict()
