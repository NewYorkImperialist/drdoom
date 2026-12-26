"""Calls to code in the binary that never returns, entered below the caller's frame (review-call-noreturn N1, N2).

The target check (borrow_ni.check's depth) runs such a target twice from entry states that agree on what equiv
compares at the call. N1: a caller frame deeper than the 64 KiB stack window put the target's entry, and the
caller's frame bytes above it, below the window, where both runs share memory, so a hand-written target reading
that frame came out a plain PROVEN; on hardware the two versions exit with different codes (spike/patches/burn/
review-call-noreturn.md).
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.symex import Signature as S
from drdoom.symex import noreturn_jump_leftovers
from tests.helpers import _pair, original
from tests.test_tail_entries import asm_fn

TRAP = {"x86_64-elf": " ud2\\n", "aarch64-elf": " udf #0\\n"}
REC = "void T(void);\nint f(void) { T(); return 0; }\n"


def _sub_sp(frame: int) -> str:
    """arm64 instructions that allocate `frame` bytes."""
    return (f" sub sp, sp, #{frame >> 12}, lsl #12\\n" if frame >> 12 else "") + \
        (f" sub sp, sp, #{frame & 0xfff}\\n" if frame & 0xfff else "")


def _reader(fmt: str, frame: int, k: int):
    """The review's pair: T reads its stack `k` bytes above its entry and never returns (on Apple through exit(),
    an import; on ELF through `nr`, a trap); the original f calls it with a `frame`-byte frame below its saved
    x29/x30 (x86-64: `sub $frame, %rsp`). The C is DrDoom's `T(); return 0;` with a 16-byte frame."""
    if fmt == "x86_64-elf":
        src = asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", f" mov {k}(%rsp), %rdi\\n call nr\\n") + \
            asm_fn(fmt, "f", f" sub ${frame}, %rsp\\n call T\\n ud2\\n")
    elif fmt == "aarch64-elf":
        src = asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", f" ldr x0, [sp, #{k}]\\n bl nr\\n") + \
            asm_fn(fmt, "f", f" stp x29, x30, [sp, #-16]!\\n mov x29, sp\\n{_sub_sp(frame)} bl T\\n brk #1\\n")
    else:
        src = "void exit(int) __attribute__((noreturn));\n" + \
            asm_fn(fmt, "T", f" ldr x0, [sp, #{k}]\\n bl _exit\\n") + \
            asm_fn(fmt, "f", f" stp x29, x30, [sp, #-16]!\\n mov x29, sp\\n{_sub_sp(frame)} bl _T\\n brk #1\\n")
    img = original(src, fmt)
    nr = img.symbols.get("nr")
    p = _pair(img, "f", REC, S(4, []), {nr: S(0, [8], trusted=True)} if nr else {}, ["T"])
    return img, p, img.symbols.get("T", img.symbols.get("_T"))


def _t_line(lines, t: int) -> bool:
    """Whether an A17 line is T's own (not nr's, reached through T)."""
    return any(ln.startswith(f"T at {t:#x}") and " (reached through " not in ln for ln in lines)


def _not_plain(res, rep, t: int) -> None:
    """Neither the proof nor random testing may take the pair without naming T: refused, or T's A17 line."""
    assert res.verdict not in (equiv.PROVEN, equiv.BOUNDED) or _t_line(res.tail_assumed, t), \
        (res.verdict, res.relaxed, res.tail_assumed, res.reason[:300])
    assert not (rep.ok and rep.enough and not rep.assumes), (rep.ok, rep.enough, rep.assumes)


@pytest.mark.parametrize("fmt", ["aarch64-elf", "aarch64-macho"])
def test_a_caller_frame_deeper_than_the_window_is_not_proven_plain(fmt):
    """N1: f's frame is 0x10100 bytes, T reads 16 bytes above its entry (f's frame, which no call passes). Was
    PROVEN with no T line (Apple: no label at all) and TESTED-grade random testing."""
    img, p, t = _reader(fmt, 0x10100, 16)
    res = p.prove()
    _not_plain(res, p.fuzz(10, seed=1), t)


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
@pytest.mark.parametrize("depth", [0x10010, 0x20000])
def test_the_target_check_covers_a_caller_frame_of_any_depth(fmt, depth):
    """N1, the check itself (the review's p_window.py): a T reading its caller's frame, called from deeper than the
    64 KiB window, is refused or gets T's own A17 line, as it does from a shallow frame."""
    t_body = {"x86_64-elf": " mov 8(%rsp), %rdi\\n call nr\\n", "aarch64-elf": " ldr x0, [sp, #8]\\n bl nr\\n"}
    calls = {"x86_64-elf": " push %rax\\n call T\\n ud2\\n", "aarch64-elf": " stp x29, x30, [sp, #-16]!\\n bl T\\n brk #1\\n"}
    img = original(asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", t_body[fmt]) + asm_fn(fmt, "f", calls[fmt]), fmt)
    p = _pair(img, "f", REC, S(4, []), {img.symbols["nr"]: S(0, [8], trusted=True)}, ["T"])
    t = img.symbols["T"]
    why = p.call_refusal(t, False, noreturn_jump_leftovers(p.arch), depth)
    assert why is not None or _t_line(p._a17.get(t, []), t), (why, p._a17)
