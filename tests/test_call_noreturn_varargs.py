"""A variadic error function that never returns, reached by a call: `die(fmt, ...)` handing its va_list on to a printer.

The target check (borrow_ni.check) runs such a target twice, the second run with fresh leftovers (the callee-saved
registers among them: a call to code that never returns compares none). equiv's Differ called the whole frame a
callee sees different when "the two versions keep saved registers in different frame slots"; those slots are found
by content (bytes of the entry register symbols), which the second run's fresh registers never are. So compiled C
that saves a callee-saved register (x86-64 `push rbx` to keep fmt across a call) and then hands a callee a pointer
into its frame (va_start's save area) was refused at every call: in the survey of call-noreturn
(spike/patches/burn/survey-call-noreturn.md) 21 of the 23 refusals, every x86-64 `die` of the CLI corpus and Lua's
luaL_error / luaG_runerror. Now the frame is compared byte by byte (both runs run the same code: no layout to
compare), and a saved register's bytes are left out only by the refuter, under A17, as for any frame.
"""

from __future__ import annotations

import pytest

from drdoom import borrow_ni, equiv
from drdoom.symex import Signature as S
from drdoom.symex import noreturn_jump_leftovers
from tests.helpers import _pair, original
from tests.test_tail_entries import asm_fn

TRAP = {"x86_64-elf": " ud2\\n", "aarch64-elf": " udf #0\\n"}

# die as the CLI corpus's util.c has it (print the program's name, then the message through the va_list, then
# stop), with the printers as stubs in the binary and a trap for exit; f calls it on a bad argument.
DIE_C = r"""
#include <stdarg.h>
void say(int, const char *, ...);
int vsay(int, const char *, va_list);
void nr(void);
const char *progname = "tool";
const char msg[] = "bad value %d";
__attribute__((noinline, noreturn)) void die(const char *fmt, ...) {
    va_list ap;
    say(2, "%s: ", progname);
    va_start(ap, fmt);
    vsay(2, fmt, ap);
    va_end(ap);
    nr();
    for (;;) say(0, fmt);
}
int f(int x) { if (x < 0) die(msg, x); return x + 1; }
"""
# Lua's luaL_error shape: a callee is handed a pointer into the frame before the va_list is passed on (luaL_where's
# lua_getinfo(L, "Sl", &ar)), so the frame, with its saved registers, is seen at the first call already.
WHERE_C = r"""
#include <stdarg.h>
struct ar { long a[8]; };
void say(int, const char *, ...);
int vsay(int, const char *, va_list);
int getinfo(struct ar *);
void nr(void);
const char msg[] = "bad value %d";
__attribute__((noinline, noreturn)) void die(const char *fmt, ...) {
    va_list ap;
    struct ar ar;
    va_start(ap, fmt);
    if (getinfo(&ar)) say(2, "%ld: ", ar.a[3]);
    vsay(2, fmt, ap);
    va_end(ap);
    nr();
    for (;;) say(0, fmt);
}
int f(int x) { if (x < 0) die(msg, x); return x + 1; }
"""
DIE_REC = ("_Noreturn void die(const char *, ...);\nextern const char msg[];\n"
           "int f(int x) { if (x < 0) die(msg, x); return x + 1; }\n")


def _die_pair(fmt: str, shape: str = "die"):
    img = original(asm_fn(fmt, "say", " ret\\n") + asm_fn(fmt, "vsay", " ret\\n") + asm_fn(fmt, "getinfo", " ret\\n")
                   + asm_fn(fmt, "nr", TRAP[fmt]) + (DIE_C if shape == "die" else WHERE_C), fmt)
    die = img.symbols["die"]
    sigs = {die: S(0, [8], variadic=True), img.symbols["say"]: S(4, [4, 8], variadic=True)}
    return img, _pair(img, "f", DIE_REC, S(4, [4]), sigs, ["die", "msg"]), die


@pytest.mark.slow
@pytest.mark.parametrize("shape", ["die", "where"])
@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_die_handing_its_va_list_on_is_accepted_under_a17(fmt, shape):
    """Was UNSUPPORTED ("its call 1: the two versions keep saved registers in different frame slots can differ
    between two runs ...") and random testing refused. Now PROVEN with die's own A17 line, which names what the
    refuter left out (the saved register, the frame addresses in the va_list), and random testing agrees under the
    same label (arm64 `die` was accepted under A17 before: the check could not place a frame address; the `where`
    shape was refused on both arches, as Lua's luaL_error was)."""
    img, p, die = _die_pair(fmt, shape)
    assert p.ends.decision(die) is not None                     # die never returns
    res = p.prove()
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)
    assert res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], res.relaxed
    (line,) = [ln for ln in res.tail_assumed if ln.startswith(f"die at {die:#x}")]
    assert equiv.A17_CALLED in line and "not conclusive" in line, line
    assert "different frame slots" not in res.reason
    rep = p.fuzz(20, seed=1)
    assert rep.ok and not rep.refused and rep.assumes in ([], res.relaxed), rep.to_dict()


@pytest.mark.parametrize("shape", ["die", "where"])
@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_the_check_of_die_at_its_call_is_not_exact(fmt, shape):
    """The check itself, at f's depth: accepted (None), never exact (x86-64 die keeps the caller's RBX in the frame
    vdprintf sees, `push rbx`, and hands it addresses in that frame: what the A17 label states)."""
    img, p, die = _die_pair(fmt, shape)
    why = p.call_refusal(die, False, noreturn_jump_leftovers(p.arch), 16)
    assert why is None, why
    lines = [ln for ln in p._a17.get(die, []) if ln.startswith(f"die at {die:#x}")]
    assert lines and all(equiv.A17_CALLED in ln and "not conclusive" in ln for ln in lines), lines


# A target that is no C function: it saves the caller's RBX / x19 and hands nr a pointer to that slot (nr reads it
# and exits with it, on hardware the caller's value, which differs between the two versions' callers).
HANDS_SAVED = {
    "x86_64-elf": (asm_fn("x86_64-elf", "nr", " mov (%rdi), %rdi\\n ud2\\n")
                   + asm_fn("x86_64-elf", "T", " push %rbx\\n mov %rsp, %rdi\\n call nr\\n")
                   + asm_fn("x86_64-elf", "f", " push %rax\\n mov $1, %ebx\\n call T\\n ud2\\n")),
    "aarch64-elf": (asm_fn("aarch64-elf", "nr", " ldr x0, [x0]\\n udf #0\\n")
                    + asm_fn("aarch64-elf", "T", " str x19, [sp, #-16]!\\n mov x0, sp\\n bl nr\\n")
                    + asm_fn("aarch64-elf", "f", " stp x29, x30, [sp, #-16]!\\n mov x29, sp\\n mov x19, #1\\n"
                             " bl T\\n brk #1\\n")),
}


@pytest.mark.parametrize("fmt", ["x86_64-elf", "aarch64-elf"])
def test_a_target_handing_its_callers_saved_register_to_a_callee_is_never_plain(fmt):
    """What the byte-by-byte comparison may leave out (only a refuter, only under A17): a saved register's bytes in
    the frame a callee sees. A target whose callee reads them is refused, or accepted with T's own A17 line naming
    the register (the label: "not what its caller left ... in the callee-saved registers"); never PROVEN without
    it, and random testing never TESTED-grade without the label. (At 3c4aa34 it was refused, through the frame-slot
    rule; this is the cost of the fix, the same answer as for a register kept in a stack slot a callee sees.)"""
    img = original(HANDS_SAVED[fmt], fmt)
    p = _pair(img, "f", "void T(void);\nint f(void) { T(); return 0; }\n", S(4, []), {}, ["T"])
    t = img.symbols["T"]
    res = p.prove()
    if res.verdict in (equiv.PROVEN, equiv.BOUNDED):
        mine = [ln for ln in res.tail_assumed if ln.startswith(f"T at {t:#x}") and " (reached through " not in ln]
        assert mine and "not conclusive" in mine[0], res.tail_assumed
        assert res.relaxed == [equiv.tail_entry_label(res.tail_assumed)], res.relaxed
        assert "in the callee-saved registers" in res.relaxed[0], res.relaxed
    rep = p.fuzz(10, seed=1)
    assert not (rep.ok and rep.enough and not rep.assumes), rep.to_dict()


def test_a_frame_slot_rule_still_holds_in_the_full_budget():
    """Code with no symbol must be proven independent within FULL's budget, where nothing is left out (the frame
    bytes holding the caller's RBX, the frame address handed on): DEPENDS, as before (then through the frame-slot
    rule)."""
    fmt = "x86_64-elf"
    img = original(HANDS_SAVED[fmt], fmt)
    p = _pair(img, "f", "void T(void);\nint f(void) { T(); return 0; }\n", S(4, []), {}, ["T"])
    t = img.symbols["T"]
    code = img.read(t, img.function_at(t).size)
    out = borrow_ni.check(p.arch, code, t, S(4, []), {}, junk=noreturn_jump_leftovers(p.arch), depth=16,
                          rodata=list(img.rodata), images=[(s.addr, s.addr + len(s.data)) for s in img.segments
                                                           if s.data], call_refusal=p.call_refusal, ends=p.ends,
                          limits=borrow_ni.FULL)
    assert out.verdict == borrow_ni.DEPENDS, (out.verdict, out.why)


def test_a_layout_difference_between_the_two_runs_reads_as_a_sentence():
    """The refusal text for equiv's layout parts, which are statements about two versions, not things: it read
    "its call 0 argument 0 points to entry sp-16 vs sp-24 can differ between two runs ...". T hands nr a pointer to
    one of two frame slots, chosen by the caller's RBX (a leftover at a call that never returns)."""
    fmt = "x86_64-elf"
    body = " sub $24, %rsp\\n lea 8(%rsp), %rdi\\n test %rbx, %rbx\\n jz 1f\\n mov %rsp, %rdi\\n1:\\n call nr\\n"
    img = original(asm_fn(fmt, "nr", " ud2\\n") + asm_fn(fmt, "T", body)
                   + asm_fn(fmt, "f", " push %rax\\n call T\\n ud2\\n"), fmt)
    p = _pair(img, "f", "void T(void);\nint f(void) { T(); return 0; }\n", S(4, []), {}, ["T"])
    why = p.call_refusal(img.symbols["T"], False, noreturn_jump_leftovers(p.arch), 16)
    assert why is not None and "points to entry sp" in why, why
    assert "at its call 0, argument 0 points to entry sp" in why, why
    assert "can differ between" not in why and "version" not in why.split(": ", 1)[1], why


def test_the_a17_label_names_each_target_once():
    """One target checked at two depths (or reached through two callers) has two A17 lines; the label named it once
    per line ("(luaG_errormsg, luaD_throw, luaD_throw)" in the survey). Two targets of one name at different
    addresses are still both named."""
    a = f"g at 0x1000 (16 bytes, sha256 ab{equiv.A17_CALLED}): the check of its leftovers was not conclusive (x)"
    b = f"g at 0x1000 (16 bytes, sha256 ab{equiv.A17_CALLED}): the check of its leftovers was not conclusive (y)"
    c = f"h at 0x2000 (16 bytes, sha256 cd{equiv.A17_CALLED}): the check of its leftovers was not conclusive (x)"
    assert equiv.tail_entry_label([a, b]).startswith(
        "the function it reaches by a tail call or by a call that never returns (g) reads only what a call passes it")
    assert "(h, g)" in equiv.tail_entry_label([c, a, f"{b} (reached through a call from h)"])
    d = f"g at 0x3000 (16 bytes, sha256 ef{equiv.A17_CALLED}): the check of its leftovers was not conclusive (x)"
    assert "(g, g)" in equiv.tail_entry_label([a, d])
