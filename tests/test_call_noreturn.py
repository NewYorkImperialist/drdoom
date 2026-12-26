"""Calls to code in the binary that never returns (red team residuals F1-F4, spike/patches/burn/redteam-residuals.md).

At a call that never returns equiv compares no callee-saved register and no return address (A12). The tail-target
check (borrow_ni, A17) ran only at jumps (red team cert-3 T6), but GCC calls a function it knows never returns, so
a never-returning target that reads RBX / x19 reached by `call` / `bl` got a plain PROVEN, though on hardware it
gets the original's value from the original and the caller's from the C. Now a call to such code is checked as a
jump to it is (symex._call's depth, verify.Pair.call_refusal), in the prover and in random testing.
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.symex import Signature as S
from tests.helpers import _pair, original
from tests.test_tail_entries import asm_fn

ARCHES = ["x86_64-elf", "aarch64-elf"]
TRAP = {"x86_64-elf": " ud2\\n", "aarch64-elf": " udf #0\\n"}
# T never returns and hands nr its caller's RBX / x19 (red team cert-3 T6's target).
READS_SAVED = {"x86_64-elf": " mov %rbx, %rdi\\n push %rdi\\n push %rdi\\n xor %eax, %eax\\n call nr\\n",
               "aarch64-elf": " mov x0, x19\\n bl nr\\n"}
# f sets RBX / x19 to 1 and calls T, in clang's frame for the C below (then a trap, as clang -mllvm
# -trap-unreachable and Apple clang put after a call that never returns).
CALLS_T = {"x86_64-elf": " push %rax\\n mov $1, %ebx\\n call T\\n ud2\\n",
           "aarch64-elf": " stp x29, x30, [sp, #-16]!\\n mov x29, sp\\n mov x19, #1\\n bl T\\n brk #1\\n"}
REC = "void T(void);\nint f(void) { T(); return 0; }\n"


@pytest.mark.parametrize("fmt", ARCHES)
def test_call_to_a_noreturn_target_reading_a_callee_saved_register_is_refused(fmt):
    """F1: plain PROVEN before (the check ran only at jumps), on both arches; hardware differs (nr(1) against
    nr(caller's RBX / x19)). Refused now by the prover, and by random testing (no TESTED)."""
    img = original(asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", READS_SAVED[fmt]) + asm_fn(fmt, "f", CALLS_T[fmt]),
                   fmt)
    p = _pair(img, "f", REC, S(4, []), {}, ["T"])
    assert p.ends.decision(img.symbols["T"]) is not None        # T never returns
    res = p.prove()
    assert not (res.verdict == equiv.PROVEN and not res.relaxed), (res.verdict, res.relaxed, res.reason)
    reg = "RBX" if fmt == "x86_64-elf" else "x19"
    assert res.verdict == equiv.UNSUPPORTED and f"depends on {reg}" in res.reason, (res.verdict, res.reason)
    assert "reaches code that never returns" in res.reason, res.reason
    rep = p.fuzz(20)
    assert rep.refused and not rep.enough, rep.to_dict()
    assert f"depends on {reg}" in rep.refused_detail, rep.refused_detail


@pytest.mark.parametrize("fmt", ARCHES)
def test_compiled_c_that_never_returns_is_still_accepted_at_a_call(fmt):
    """The other side of F1: compiled C that never returns, called. It may keep its caller's callee-saved
    registers (x86-64 RAX by clang's `push rax`, arm64 x29/x30) in its frame, which the check counts as stale
    (A17, a label), never as a dependence; the label then says the target is reached by a call."""
    call = (" push %rax\\n lea 1(%rdi), %rdi\\n call T\\n ud2\\n" if fmt == "x86_64-elf" else
            " stp x29, x30, [sp, #-16]!\\n mov x29, sp\\n add x0, x0, #1\\n bl T\\n brk #1\\n")
    src = (asm_fn(fmt, "sink", " ret\\n") + asm_fn(fmt, "nr", TRAP[fmt])
           + "void sink(long); void nr(void);\n"
           "void T(long x) { long y = x * 3; sink(x); sink(y); nr(); for (;;) sink(y); }\n"
           + asm_fn(fmt, "f", call))
    img = original(src, fmt)
    t = img.symbols["T"]
    p = _pair(img, "f", "void T(long);\nint f(long x) { T(x + 1); return 0; }\n", S(4, [8]),
              {t: S(0, [8]), img.symbols["sink"]: S(0, [8])}, ["T"])
    assert p.ends.decision(t) is not None
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert res.relaxed in ([], [equiv.tail_entry_label(res.tail_assumed)]), res.relaxed
    if res.relaxed:
        assert any(equiv.A17_CALLED in ln for ln in res.tail_assumed), res.tail_assumed
        assert "it reaches by a tail call or by a call that never returns (T" in res.relaxed[0], res.relaxed
        # The certificate header says a call reached it, not a tail call.
        head = [ln for ln in res.smt2.splitlines() if ln.startswith(";")]
        for ln in res.tail_assumed:
            assert equiv.a17_header_line(ln) in head, head
            assert ("; call to a function entry that never returns (A17): " if equiv.A17_CALLED in ln
                    else "; tail call to a function entry (A17): ") + " ".join(ln.split()) in head, head
        assert not any(ln.startswith("; tail call to a function entry (A17): T at ") for ln in head), head
    rep = p.fuzz(20)
    assert rep.ok and not rep.refused and rep.assumes == res.relaxed, rep.to_dict()


def test_compiled_c_given_a_pointer_into_its_callers_frame_is_accepted_under_a17():
    """At a call the caller's frame is a leftover in the target check, but a C function given a pointer into it
    reads it (the call compares that frame then). It is accepted under A17 (labelled), never refused for that."""
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "sink", " ret\\n") + asm_fn(fmt, "nr", TRAP[fmt])
           + "void sink(long); void nr(void);\n"
           "__attribute__((noinline)) void T(long *p) { sink(*p); nr(); for (;;) sink(0); }\n"
           "long f(long x) { long v = x + 1; T(&v); return 0; }\n")
    img = original(src, fmt)
    t = img.symbols["T"]
    p = _pair(img, "f", "void T(long *);\nlong f(long x) { long v = x + 1; T(&v); return 0; }\n", S(8, [8]),
              {t: S(0, [8]), img.symbols["sink"]: S(0, [8])}, ["T"])
    assert p.ends.decision(t) is not None
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], res.relaxed
    assert any(ln.startswith("T at 0x") and equiv.A17_CALLED in ln for ln in res.tail_assumed), res.tail_assumed


def test_noreturn_target_reading_its_callers_frame_is_refused():
    """A hand-written target that reads its caller's frame past any stack argument (f's slot 4, after four
    empty slots, so not one A11 compares): what it reads differs between the versions, which call it at different
    stack pointers. Refused (it was accepted under A17 by a second check with the frame shared: review-call-noreturn
    L1), in the proof and in random testing."""
    fmt = "x86_64-elf"
    t = " mov 40(%rsp), %rdi\\n call nr\\n"
    f = " sub $40, %rsp\\n movq $7, 32(%rsp)\\n call T\\n ud2\\n"
    img = original(asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", t) + asm_fn(fmt, "f", f), fmt)
    p = _pair(img, "f", REC, S(4, []), {img.symbols["nr"]: S(0, [8], trusted=True)}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED and "its caller's stack frame" in res.reason, (res.verdict, res.reason)
    rep = p.fuzz(10, seed=1)
    assert rep.refused and not rep.enough, (rep.refused, rep.enough)


@pytest.mark.parametrize("fmt", ARCHES)
def test_a_caller_frame_of_unknown_size_is_never_exact(fmt):
    """F1, a call made after a dynamic allocation (symex.UNKNOWN_DEPTH): the check can't place the caller's frame,
    so it runs with the frame shared and is never exact (A17); a target reading RBX / x19 is still refused."""
    from drdoom.symex import UNKNOWN_DEPTH, noreturn_jump_leftovers
    benign = " xor %edi, %edi\\n call nr\\n" if fmt == "x86_64-elf" else " mov x0, #0\\n bl nr\\n"
    for t, refused in ((benign, False), (READS_SAVED[fmt], True)):
        img = original(asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", t) + asm_fn(fmt, "f", CALLS_T[fmt]), fmt)
        p = _pair(img, "f", REC, S(4, []), {}, ["T"])
        why = p.call_refusal(img.symbols["T"], False, noreturn_jump_leftovers(p.arch), UNKNOWN_DEPTH)
        if refused:
            assert why and "reaches code that never returns" in why, why
        else:
            assert why is None, why
            assert any(ln.startswith("T at 0x") and "no known size" in ln for ln in p._a17[img.symbols["T"]]), p._a17


def test_a17_label_for_a_target_reached_by_a_call():
    """The label and spike/recheck agree on the wording for a target a call reaches."""
    from tests.test_certificate_hardening import recheck
    lines = [f"T at 0x1000 (4 bytes, sha256 00{equiv.A17_CALLED}): x", "g at 0x2000 (8 bytes, sha256 11): y"]
    label = equiv.tail_entry_label(lines)
    assert label.startswith("the functions it reaches by a tail call or by a call that never returns (T, g) read "
                            "only what a call passes them"), label
    assert equiv.tail_entry_label(lines[1:]).startswith("the function its tail call jumps to (g)")
    h = recheck.Header()
    h.assumes = [equiv.a17_assumes_line(ln) for ln in lines]
    assert recheck.label_problems([label], h) == []
    # The header's A17 lines: a call-reached target under its own heading, which recheck pairs with its ASSUMES
    # line as it does a tail call's.
    head = [equiv.a17_header_line(ln) for ln in lines]
    assert head[0].startswith("; call to a function entry that never returns (A17): T at "), head
    assert head[1].startswith("; tail call to a function entry (A17): g at "), head
    h2 = recheck.parse_header("\n".join(head + ["; ASSUMES (not checked): " + a for a in h.assumes]) + "\n")
    assert len(h2.a17) == 2 and recheck.a17_problems(h2) == [], (h2.a17, recheck.a17_problems(h2))


# f's last instruction is the call to T, which never returns: its return address is the end of f's code.
FINAL_CALL = {"x86_64-elf": " push %rax\\n call T\\n",
              "aarch64-elf": " stp x29, x30, [sp, #-16]!\\n mov x29, sp\\n bl T\\n"}


@pytest.mark.parametrize("fmt", ARCHES)
def test_a_call_as_the_last_instruction_is_a_call_in_random_testing(fmt):
    """F4: random testing took a call whose return address is the end of the code for a jump out of it, and with
    f's frame still allocated refused every run ("0 of 200 random runs ... agree" under a PROVEN), while the
    prover took it for a call. Now testing takes it for a call too, and labels what the prover labels."""
    img = original(asm_fn(fmt, "T", TRAP[fmt]) + asm_fn(fmt, "f", FINAL_CALL[fmt]), fmt)
    p = _pair(img, "f", REC, S(4, []), {}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    rep = p.fuzz(20)
    assert rep.ok and not rep.refused and rep.conclusive == 20, rep.to_dict()
    assert rep.assumes == res.relaxed, (rep.assumes, res.relaxed)


def test_cross_check_text_never_says_agree_when_no_run_was_conclusive():
    """F4: the verdict text says plainly that random testing could not run, and why."""
    from drdoom import pipeline, verify
    why = "the original version reached 0x2010: the code there is not a C function of what a call passes"
    fz = verify.FuzzReport(runs=200, conclusive=0, refused=200, refused_detail=why,
                           inconclusive={"reached code the prover refuses to take for a C function": 200})
    text = pipeline.runs_agree_text(fz, cross_check=True)
    assert "agree" not in text, text
    assert text.startswith("random testing could not cross-check it: 0 of 200 random runs ran to completion"), text
    assert why in text, text
    fz = verify.FuzzReport(runs=200, conclusive=0, inconclusive={"both versions faulted": 200})
    text = pipeline.runs_agree_text(fz, cross_check=True)
    assert "agree" not in text and "both versions faulted (200)" in text, text
    assert pipeline.runs_agree_text(fz) == "0 of 200 random runs ran to completion"
    fz = verify.FuzzReport(runs=200, conclusive=180)
    assert pipeline.runs_agree_text(fz, cross_check=True) == "180 of 200 random runs ran to completion and agree"


# T never returns and saves its jumper's RBX / x19 in its frame, where nr (no signature) could read it as a
# stack argument; f sets that register and jumps to T (red team residuals R2 'stack').
SAVES = {"x86_64-elf": (" push %rbx\\n xor %eax, %eax\\n call nr\\n", " mov $1, %ebx\\n jmp T\\n"),
         "aarch64-elf": (" stp x19, x30, [sp, #-16]!\\n bl nr\\n", " mov x19, #1\\n b T\\n")}


@pytest.mark.parametrize("fmt", ARCHES)
def test_a17_line_names_the_saved_register_it_left_out(fmt):
    """F2: accepted under A17 (right), but the certificate's line said the check "left out frame bytes it never
    wrote and what a declaration says callees don't read", where what it left out is the jumper's RBX / x19,
    which T saved in its frame for nr to see. The line now names it."""
    t, f = SAVES[fmt]
    img = original(asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", t) + asm_fn(fmt, "f", f), fmt)
    p = _pair(img, "f", "void T(void);\nvoid f(void) { T(); }\n", S(0, []), {}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.PROVEN and res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], \
        (res.verdict, res.relaxed, res.reason)
    (line,) = [ln for ln in res.tail_assumed if ln.startswith("T at 0x")]
    reg = "RBX" if fmt == "x86_64-elf" else "x19"
    assert f"it left out its jumper's {reg}, a callee-saved register it saved in its frame untouched" in line, line
    assert "frame bytes it never wrote" not in line, line


# Apple arm64 (red team residuals F3): g(long x 8, int j, int k) finds j at [sp] and k at [sp+4]; it returns k.
# f is DrDoom's own build of the C below except that it stores 2 where the C stores 3, at [sp+4].
APPLE_G = " ldrsw x0, [sp, #4]\\n ret\\n"
APPLE_F = (" sub sp, sp, #32\\n mov w8, #1\\n mov w9, #2\\n mov x0, xzr\\n mov w1, #1\\n mov w2, #2\\n mov w3, #3\\n"
           " mov w4, #4\\n mov w5, #5\\n mov w6, #6\\n mov w7, #7\\n stp x29, x30, [sp, #16]\\n add x29, sp, #16\\n"
           " str w8, [sp, #8]\\n str w9, [sp, #4]\\n bl _g\\n ldp x29, x30, [sp, #16]\\n add x0, x0, #1\\n"
           " add sp, sp, #32\\n ret\\n")
APPLE_REC = ("long g(long, long, long, long, long, long, long, long);\n"
             "long f(void) { volatile int *p = __builtin_alloca(8); p[0] = 1; p[1] = 3; "
             "return g(0, 1, 2, 3, 4, 5, 6, 7) + 1; }\n")


@pytest.mark.parametrize("trusted", [False, True])
def test_apple_signature_with_stack_arguments_is_refused(trusted):
    """F3: the prover and random testing read a declared stack argument i at sp + 8*i; Apple arm64 packs them,
    so k was compared at [sp+8] and the real one at [sp+4] never: plain PROVEN (and with g's signature trusted,
    200/200 TESTED), though on hardware the versions return 3 and 4. Refused now in both."""
    fmt = "aarch64-macho"
    img = original(asm_fn(fmt, "g", APPLE_G) + asm_fn(fmt, "f", APPLE_F), fmt)
    g = img.symbols["_g"] if "_g" in img.symbols else img.symbols["g"]
    p = _pair(img, "f", APPLE_REC, S(8, []), {g: S(8, [8] * 8 + [4, 4], trusted=trusted)}, ["g"])
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED and "Apple arm64 packs" in res.reason, (res.verdict, res.reason)
    rep = p.fuzz(20)
    assert not rep.enough, rep.to_dict()
    if trusted:
        assert rep.refused and "Apple arm64 packs" in rep.refused_detail, rep.to_dict()
