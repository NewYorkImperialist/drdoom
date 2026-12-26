"""Calls to code in the binary that never returns, entered below the caller's frame (review-call-noreturn N1, N2).

The target check (borrow_ni.check's depth) runs such a target twice from entry states that agree on what equiv
compares at the call. N1: a caller frame deeper than the 64 KiB stack window put the target's entry, and the
caller's frame bytes above it, below the window, where both runs share memory, so a hand-written target reading
that frame came out a plain PROVEN; on hardware the two versions exit with different codes (spike/patches/burn/
review-call-noreturn.md). N2: the two versions call the target at different stack pointers (their frames differ),
but the check entered it at one and shared memory from the caller's entry stack pointer up, so a target reading
its stack there (past its stack arguments) came out PROVEN too, while it reads different bytes in each version.
Now what a call-entered target reads through its stack pointer above its entry is fresh in the check's second
run, except the stack arguments its signature declares (equiv compares those at the call).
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


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf", "aarch64-macho"])
def test_a_target_reading_above_its_callers_entry_sp_is_refused(fmt):
    """N2: T reads 48 bytes above its entry; the original calls it at depth 48 (that is f's caller's memory at f's
    entry stack pointer), the C at depth 16 (32 bytes higher). Was a plain PROVEN on Apple arm64 and PROVEN with
    an A17 label naming only nr on ELF, with random testing agreeing; on hardware the exit codes differ."""
    img, p, t = _reader(fmt, 40 if fmt == "x86_64-elf" else 32, 48)
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED and "stack above its entry" in res.reason, (res.verdict, res.reason)
    rep = p.fuzz(10, seed=1)
    assert rep.refused and not rep.enough, (rep.refused, rep.enough, rep.assumes)


def test_a_jump_from_a_called_target_to_one_reading_above_is_refused():
    """N2 through a jump: T, entered by a call, jumps to T2 at its own entry stack pointer, and T2 reads above it.
    T2 is entered at different stack pointers in the two versions just as T is."""
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T2", " mov 48(%rsp), %rdi\\n call nr\\n")
           + asm_fn(fmt, "T", " jmp T2\\n") + asm_fn(fmt, "f", " sub $40, %rsp\\n call T\\n ud2\\n"))
    img = original(src, fmt)
    p = _pair(img, "f", REC, S(4, []), {img.symbols["nr"]: S(0, [8], trusted=True)}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED and "stack above its entry" in res.reason, (res.verdict, res.reason)


STACK_C = {  # compiled C that never returns, with one stack argument (x86-64: 7 longs; arm64: 9)
    "x86_64-elf": ("long a, long b, long c, long d, long e, long f, long g", "a + b + c + d + e + f + g",
                   "x, x + 1, x * 3, x ^ 4, x - 5, x * 6, x + 7", 7),
    "aarch64-elf": ("long a, long b, long c, long d, long e, long f, long g, long h, long i",
                    "a + b + c + d + e + f + g + h + i", "x, x + 1, x * 3, x ^ 4, x - 5, x * 6, x + 7, x | 8, x - 9",
                    9),
}


def _stack_c(fmt: str, declared: bool):
    params, total, args, n = STACK_C[fmt]
    src = (asm_fn(fmt, "sink", " ret\\n") + asm_fn(fmt, "nr", TRAP[fmt]) + "void sink(long); void nr(void);\n"
           f"__attribute__((noinline,noreturn)) void T({params}) {{ sink({total}); nr(); for (;;) sink(0); }}\n"
           f"long f(long x) {{ T({args}); }}\n")
    img = original(src, fmt)
    t = img.symbols["T"]
    sigs = {img.symbols["sink"]: S(0, [8])}
    if declared:
        sigs[t] = S(0, [8] * n)
    rec = f"void T({', '.join(['long'] * n)});\nlong f(long x) {{ T({args}); return 0; }}\n"
    return p_of(img, rec, sigs), t


def p_of(img, rec, sigs):
    return _pair(img, "f", rec, S(8, [8]), sigs, ["T"])


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_compiled_c_reading_a_declared_stack_argument_is_checked_exactly(fmt):
    """Compiled C that never returns reads its stack argument, which its signature declares and equiv compares
    at the call: both runs of the check see it alike, so T's A17 line (if any: clang's `push rax`, the trap in nr)
    never blames its caller's frame or stack (review L2: it always did before)."""
    p, t = _stack_c(fmt, declared=True)
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert not any("stack frame" in ln or "stack above" in ln for ln in res.tail_assumed), res.tail_assumed


def test_compiled_c_reading_an_undeclared_stack_argument_is_refused():
    """The same T with no signature: its stack argument is a slot the check can't tie to what the call compares
    (equiv compares undeclared stack arguments only as far as the original stores a run of them, A11), so it is
    refused, not accepted under A17 (review-call-noreturn L1: the owner's choice to make)."""
    p, t = _stack_c("x86_64-elf", declared=False)
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED and "stack" in res.reason, (res.verdict, res.reason)


def test_a_target_reading_past_its_declared_stack_arguments_is_refused():
    """Declared stack arguments are shared, nothing past them: T declares 7 arguments (one stack slot) but reads
    the second slot, which no call passes."""
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "T", " mov 16(%rsp), %rdi\\n call nr\\n")
           + asm_fn(fmt, "f", " sub $24, %rsp\\n movq $7, (%rsp)\\n movq $8, 8(%rsp)\\n call T\\n ud2\\n"))
    img = original(src, fmt)
    t = img.symbols["T"]
    p = _pair(img, "f", "void T(long, long, long, long, long, long, long);\nint f(void) { T(0, 0, 0, 0, 0, 0, 7); "
              "return 0; }\n", S(4, []), {img.symbols["nr"]: S(0, [8], trusted=True), t: S(0, [8] * 7)}, ["T"])
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    # The check of T at the original's depth, on its own: refused, and with the second slot declared, not.
    from drdoom.symex import noreturn_jump_leftovers as nl
    assert p.call_refusal(t, False, nl(p.arch), 32) is not None
    q = _pair(img, "f", REC, S(4, []), {img.symbols["nr"]: S(0, [8], trusted=True), t: S(0, [8] * 8)}, ["T"])
    assert q.call_refusal(t, False, nl(q.arch), 32) is None, q._a17


def test_a_called_target_forwarding_a_stack_slot_it_was_not_passed_is_refused():
    """N2 through a tail call's stack arguments: T declares none and jumps to g with its own stack slots as g's (g
    declares 8 arguments, two stack slots, and reads them). Entered at depth 8 (a frameless caller's `call T`),
    both slots are above the caller's entry stack pointer: T hands g bytes no call passed it, which a version
    calling T at another depth has at other addresses. The check read them as shared memory where T passes them
    on (the declared stack arguments of a callee, read as the call is made, not by T's own loads)."""
    fmt = "x86_64-elf"
    src = (asm_fn(fmt, "nr", TRAP[fmt]) + asm_fn(fmt, "g", " mov 16(%rsp), %rdi\\n call nr\\n")
           + asm_fn(fmt, "T", " jmp g\\n") + asm_fn(fmt, "f", " call T\\n ud2\\n"))
    img = original(src, fmt)
    t = img.symbols["T"]
    sigs = {img.symbols["nr"]: S(0, [8], trusted=True), img.symbols["g"]: S(0, [8] * 8), t: S(0, [])}
    p = _pair(img, "f", REC, S(4, []), sigs, ["T"])
    why = p.call_refusal(t, False, noreturn_jump_leftovers(p.arch), 8)
    assert why is not None and "argument 6" in why, (why, p._a17)
    res = p.prove()
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.relaxed, res.tail_assumed, res.reason)
