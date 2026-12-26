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


def test_noreturn_target_reading_its_callers_frame_is_labelled():
    """A hand-written target that reads its caller's frame past any stack argument (f's slot 4, after four
    empty slots, so not one A11 compares): what it reads differs between the versions. Accepted only under A17,
    with the reason in its certificate line, never plain."""
    fmt = "x86_64-elf"
    t = " mov 40(%rsp), %rdi\\n call nr\\n"
    f = " sub $40, %rsp\\n movq $7, 32(%rsp)\\n call T\\n ud2\\n"
    img = original(asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", t) + asm_fn(fmt, "f", f), fmt)
    p = _pair(img, "f", REC, S(4, []), {img.symbols["nr"]: S(0, [8], trusted=True)}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.PROVEN and res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], \
        (res.verdict, res.relaxed, res.reason)
    assert any(ln.startswith("T at 0x") and "may depend on its caller's stack frame" in ln
               for ln in res.tail_assumed), res.tail_assumed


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
