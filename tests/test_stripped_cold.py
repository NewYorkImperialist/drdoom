"""GCC cold parts in a stripped binary (the stripped half of red team R1).

GCC moves a function's unlikely code to `f.cold` and jumps there with live values in registers no call
passes. verify.Pair.call_refusal refuses a target named `*.cold`; in a stripped binary there is no name, and
Ghidra makes the cold part one more FUN_xxxx, so the prover took the jump for an ABI tail call and compared
only what a call passes. Now every tail jump's target in the binary is checked (verify.Pair._borrow_refusal,
drdoom/borrow_ni.py: the target run twice, from states that agree on everything a tail call compares): code
whose outcome depends on what its jumper left in a register no call passes (RAX, R11, x9-x17, an argument
register past its signature), in the flags or below the stack pointer (the red zone), is refused. A target
with no symbol must be shown not to depend on any of it, so one the check can't finish (a loop) is refused
too.

The originals are GCC -O2-style output written as assembly (no GCC here), built with clang's integrated
assembler and stripped with llvm-strip. Each wrong pair (must not be proven) comes with correct twins (a
tail call to a real function) that must still be PROVEN.
"""

from __future__ import annotations

import pytest

from drdoom import binfmt, borrow_ni, build, contract, equiv, verify
from drdoom.symex import Signature as S
from tests.helpers import original

REPORT = "int gv;\n__attribute__((noinline)) int report(int v) { gv = v; return v; }\n"


def _x86(cold: str, hot: str) -> str:
    return (REPORT + '__asm__(".intel_syntax noprefix\\n"\n'
            f'".type f.cold,@function\\nf.cold:\\n{cold}.size f.cold, .-f.cold\\n"\n'
            '".globl f_cold\\n.set f_cold, f.cold\\n"\n'
            f'".globl f\\n.type f,@function\\nf:\\n{hot}.size f, .-f\\n"\n".att_syntax\\n");\n')


def _a64(cold: str, hot: str) -> str:
    return (REPORT + f'__asm__(".type f.cold,%function\\nf.cold:\\n{cold}.size f.cold, .-f.cold\\n"\n'
            '".globl f_cold\\n.set f_cold, f.cold\\n"\n'
            f'".globl f\\n.type f,%function\\nf:\\n{hot}.size f, .-f\\n");\n')


def stripped(src: str, target: str, *names: str):
    """(stripped image, {name: address}) for the original built from `src`: the addresses (f's code, the
    cold part's) come from the unstripped build, which has the same layout."""
    img = original(src, target)
    out = binfmt.load(build.strip(img.path, img.path.with_name("stripped.elf")))
    assert not out.symbols and not out.functions
    return out, img, {n: img.symbols[n] for n in names}


def prove_stripped(src: str, target: str, rec_c: str, callee: str, sig=S(4, [4]), callee_sig=S(4, [4]),
                   func: str = "f") -> equiv.Result:
    """Prove the recovered C against f in the stripped binary; `callee` (f_cold, h) is called by the C as
    Ghidra names it there, FUN_<address>."""
    img, full, addrs = stripped(src, target, callee)
    a, code = full.function_bytes(func)
    fun = f"FUN_{addrs[callee]:x}"
    rec = build.recompile(rec_c.replace(callee, fun), func, img.arch, {fun: addrs[callee]},
                          base=build.recompile_base(img), abi=contract.abi_of(img))
    sigs = {addrs[callee]: callee_sig} if callee_sig is not None else {}
    return verify.Pair(img, a, code, rec, sig, sigs, func).prove()


def refused(r: equiv.Result, *words: str):
    assert r.verdict == equiv.UNSUPPORTED, (r.verdict, r.relaxed, r.reason)
    assert "tail call" in r.reason and all(w in r.reason for w in words), r.reason


def proven(r: equiv.Result):
    assert r.verdict == equiv.PROVEN, (r.verdict, r.relaxed, r.reason)


REC = "extern int f_cold(int x);\nint f(int x) { if (x < 0) return f_cold(x); return x * 3; }\n"
BOTH = ["x86_64-elf", "aarch64-elf"]

# ------------------------------------------------------------------ wrong pairs: the cold part borrows state

# f computes y = 3x and jumps to the cold part for x < 0, which passes y on to report: in RAX on x86-64 (no
# argument register), in w1 on arm64 (an argument register past the one its signature declares).
PASS_ON = {
    "x86_64-elf": _x86(" mov edi, eax\\n call report\\n or eax, -1\\n ret\\n",
                       " lea eax, [rdi+rdi*2]\\n test edi, edi\\n js f.cold\\n ret\\n"),
    "aarch64-elf": _a64(" mov w0, w1\\n stp x29, x30, [sp, #-16]!\\n bl report\\n mov w0, #-1\\n"
                        " ldp x29, x30, [sp], #16\\n ret\\n",
                        " add w1, w0, w0, lsl #1\\n tbnz w0, #31, f.cold\\n mov w0, w1\\n ret\\n"),
}


@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("callee_sig", [S(4, [4]), None], ids=["sig", "nosig"])
def test_cold_part_passing_on_a_parents_value_is_refused(target, callee_sig):
    r = prove_stripped(PASS_ON[target], target, REC, "f_cold", callee_sig=callee_sig)
    if callee_sig is None and target == "aarch64-elf":
        # No signature: every argument register is compared, so w1 already tells the versions apart.
        assert r.verdict != equiv.PROVEN, (r.verdict, r.reason)
        return
    refused(r, "argument", "RAX" if target.startswith("x86") else "x1")


# The cold part returns the parent's result untouched: f's caller gets 3x, the recovered C's tail call hands
# back whatever its RAX held. (Not proven before only for a target named *.cold.)
RETURN_PARENTS = _x86(" add dword ptr [rip+gv], 1\\n ret\\n", " lea eax, [rdi+rdi*2]\\n test edi, edi\\n js f.cold\\n ret\\n")


def test_cold_part_returning_the_parents_rax_is_refused():
    refused(prove_stripped(RETURN_PARENTS, "x86_64-elf", REC, "f_cold"), "return value", "RAX")


def test_named_tail_callee_returning_the_jumpers_rax_is_refused():
    """The same code under an ordinary name (hand-written, not a compiler's .cold): still no C function."""
    src = RETURN_PARENTS.replace("f.cold", "g").replace("f_cold", "g_alias")
    img = original(src, "x86_64-elf")
    a, code = img.function_bytes("f")
    rec = build.recompile(REC.replace("f_cold", "g"), "f", img.arch, {"g": img.symbols["g"]},
                          base=build.recompile_base(img))
    refused(verify.Pair(img, a, code, rec, S(4, [4]), {img.symbols["g"]: S(4, [4])}, "f").prove(), "return value",
            "RAX")


# The cold part branches on the flags the parent's compare left.
FLAGS = {
    "x86_64-elf": _x86(" je 1f\\n mov eax, 1\\n ret\\n1:\\n mov eax, 2\\n ret\\n",
                       " cmp edi, 10\\n jbe f.cold\\n lea eax, [rdi+1]\\n ret\\n"),
    "aarch64-elf": _a64(" b.eq 1f\\n mov w0, #1\\n ret\\n1:\\n mov w0, #2\\n ret\\n",
                        " cmp w0, #10\\n b.ls f.cold\\n add w0, w0, #1\\n ret\\n"),
}
REC_FLAGS = "extern int f_cold(int x);\nint f(int x) { if ((unsigned)x <= 10) return f_cold(x); return x + 1; }\n"


@pytest.mark.parametrize("target", BOTH)
def test_cold_part_branching_on_the_parents_flags_is_refused(target):
    refused(prove_stripped(FLAGS[target], target, REC_FLAGS, "f_cold"), "return value",
            "ZF" if target.startswith("x86") else "ZR")


# A frameless parent keeps y in its red zone (x86-64 SysV: 128 bytes below the stack pointer) for the cold part.
RED_ZONE = _x86(" mov edi, dword ptr [rsp-4]\\n jmp report\\n",
                " lea eax, [rdi+rdi*2]\\n mov dword ptr [rsp-4], eax\\n test edi, edi\\n js f.cold\\n ret\\n")


def test_cold_part_reading_the_parents_red_zone_is_refused():
    refused(prove_stripped(RED_ZONE, "x86_64-elf", REC, "f_cold"), "dead stack")


# The cold part jumps back into its parent, which reads what it computed before the jump.
BACK = _x86(" add dword ptr [rip+gv], 1\\n jmp 2f\\n",
            " lea eax, [rdi+rdi*2]\\n test edi, edi\\n js f.cold\\n2:\\n add eax, 7\\n ret\\n")
REC_BACK = "extern int f_cold(int x);\nint f(int x) { if (x < 0) return f_cold(x); return x * 3 + 7; }\n"


def test_cold_part_jumping_back_into_its_parent_is_refused():
    refused(prove_stripped(BACK, "x86_64-elf", REC_BACK, "f_cold"), "return value", "RAX")


# x9 on arm64: no argument; the cold part returns a value computed from it.
X9 = _a64(" add w0, w9, #1\\n ret\\n", " add w9, w0, w0, lsl #1\\n tbnz w0, #31, f.cold\\n mov w0, w9\\n ret\\n")


def test_arm64_cold_part_returning_from_x9_is_refused():
    refused(prove_stripped(X9, "aarch64-elf", REC, "f_cold"), "x9")


def test_target_with_a_computed_jump_is_followed_without_a_symbol():
    """An indirect jump through a computed address (not a PLT slot), in code with no symbol: the check runs the
    real code, which resolves the jump, and the code reads only EDI (the old walk could not follow it)."""
    src = _x86(" lea rcx, [rip+3f]\\n jmp rcx\\n3:\\n mov eax, edi\\n ret\\n", " test edi, edi\\n js f.cold\\n"
               " lea eax, [rdi+rdi*2]\\n ret\\n")
    proven(prove_stripped(src, "x86_64-elf", REC, "f_cold"))


def test_target_the_check_cannot_finish_is_refused_without_a_symbol():
    """A loop in code with no symbol: the check leaves out paths past its loop bound, so it proves nothing, and
    the tail call is refused."""
    src = _x86(" mov eax, edi\\n1:\\n add eax, edi\\n dec edi\\n jnz 1b\\n ret\\n", " test edi, edi\\n js f.cold\\n"
               " lea eax, [rdi+rdi*2]\\n ret\\n")
    refused(prove_stripped(src, "x86_64-elf", REC, "f_cold"), "could not follow", "loop bound")


# ------------------------------------------------------------------ correct twins: real functions still prove

TAIL = ("__attribute__((noinline)) int h(int v) { __asm__ volatile(\"\" : \"+r\"(v)); return v + 1; }\n"
        "int f(int x) { return h(x * 3); }\n")
REC_TAIL = "int h(int);\nint f(int x) { return h(x * 3); }\n"


@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("callee_sig", [S(4, [4]), None], ids=["sig", "nosig"])
def test_twin_tail_call_to_a_real_function_is_proven(target, callee_sig):
    proven(prove_stripped(TAIL, target, REC_TAIL, "h", callee_sig=callee_sig))


# A callee with a frame, callee-saved registers, a loop and calls of its own (what clang makes of it: push
# rax / pop rcx for alignment, xor-zeroing, a conditional move).
BUSY = ("extern int report(int);\nint gv;\n__attribute__((noinline)) int report(int v) { gv += v; return v; }\n"
        "__attribute__((noinline)) int h(int v) { int s = 0; for (int i = 0; i < v; i++) s += report(i) ? i : 1;"
        " return s > 100 ? 100 : s; }\n"
        "int f(int x) { return h(x + 3); }\n")


@pytest.mark.parametrize("target", BOTH)
def test_twin_tail_call_to_a_busy_function(target):
    """A false refusal: in the stripped binary h has no symbol and loops, so the check can't prove it and the tail
    call is refused (a bounded check would accept it). With its symbol h is a function entry: the check only
    refutes, and finds nothing, so the proof rests on A17."""
    refused(prove_stripped(BUSY, target, "int h(int);\nint f(int x) { return h(x + 3); }\n", "h"), "could not follow")
    img = original(BUSY, target)
    rec = build.recompile("int h(int);\nint f(int x) { return h(x + 3); }\n", "f", img.arch, {"h": img.symbols["h"]},
                          base=build.recompile_base(img), abi=contract.abi_of(img))
    a, code = img.function_bytes("f")
    r = verify.Pair(img, a, code, rec, S(4, [4]), {img.symbols["h"]: S(4, [4])}, "f").prove()
    proven(r)
    assert len(r.tail_assumed) == 1 and r.tail_assumed[0].startswith("h at "), r.tail_assumed


VOID = ("__attribute__((noinline)) void h(int v) { __asm__ volatile(\"\" : : \"r\"(v) : \"memory\"); }\n"
        "void f(int x) { h(x * 3); }\n")


def test_twin_void_tail_call_is_proven():
    """h leaves RAX as it found it, which is fine when f returns nothing either."""
    proven(prove_stripped(VOID, "x86_64-elf", "void h(int);\nvoid f(int x) { h(x * 3); }\n", "h", sig=S(0, [4]),
                          callee_sig=S(0, [4])))


CALL = ("__attribute__((noinline)) int h(int v) { __asm__ volatile(\"\" : \"+r\"(v)); return v + 1; }\n"
        "int f(int x) { return h(x * 3) * 5; }\n")


@pytest.mark.parametrize("target", BOTH)
def test_twin_plain_call_to_a_real_function_is_proven(target):
    proven(prove_stripped(CALL, target, "int h(int);\nint f(int x) { return h(x * 3) * 5; }\n", "h"))


def test_check_of_a_real_function_finds_no_dependence():
    """borrow_ni on the busy callee of every build: the refuter finds nothing (it leaves out paths past its
    loop bound); the full check can't finish the loop."""
    for target in BOTH:
        img = original(BUSY, target)
        a, code = img.function_bytes("h")
        sig = S(4, [4])
        refute = borrow_ni.check(img.arch, code, a, sig, {}, limits=borrow_ni.REFUTER)
        assert refute.verdict != borrow_ni.DEPENDS, (target, refute)
        full = borrow_ni.check(img.arch, code, a, sig, {}, nargs=1, limits=borrow_ni.FULL)
        assert full.verdict == borrow_ni.UNDECIDED, (target, full)
