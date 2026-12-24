"""x86-64 AL and the direction flag at calls (spike design: AL at variadic calls, DF at ordinary calls).

AL: a variadic (or unprototyped) callee reads AL as an upper bound on the vector registers the call uses. It was
compared only when the callee's signature (or call-site type) said variadic, so at a call through a function
pointer, a direct call with no signature, or a tail call with no signature, two versions that set AL differently
were PROVEN equal. Now (equiv.Differ._al_parts) AL is compared there whenever the original sets it to a
vector-register count (a constant 0..8), or passes on its own AL in a function declared variadic.

DF: the ABI requires the direction flag clear at every call. It was compared at returns and tail calls only.

Every `*_differs` pair behaves differently on hardware when the callee is variadic (or, for DF, uses a string
instruction); every `*_proves` pair must stay PROVEN, so the fix can't simply compare AL everywhere.
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.arch import X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove
from tests.test_holes_f2 import CALL_G, G, asm

X86 = "x86_64-elf"
ENTER, LEAVE = "push rbx", "pop rbx; ret"
PTR = "mov r11, rsi"                     # the callee: f's second argument, a function pointer
AL_PART = "AL (the vector-register count"


def check_asm(a: str, b: str, sig, callees=None):
    return equiv.check(X86_64, equiv.Version(asm(a), 0x100000, "original"),
                       equiv.Version(asm(b), equiv.RECOMPILED_BASE, "recompiled"), sig, callee_sigs=callees or {})


def call(pre: str, how: str = "call r11") -> str:
    return f"{ENTER}; {PTR}; {pre}; {how}; {LEAVE}" if pre else f"{ENTER}; {PTR}; {how}; {LEAVE}"


# ------------------------------------------------------------------ AL: counterexamples

@pytest.mark.parametrize("a_pre,b_pre", [("xor eax, eax", "mov eax, 1"),     # one vector register vs none
                                         ("mov al, 1", ""),                  # the rewrite leaves AL as it was
                                         ("mov al, 8", "mov al, 0")],
                         ids=["0-vs-1", "1-vs-untouched", "8-vs-0"])
def test_al_at_a_call_through_a_pointer_differs(a_pre, b_pre):
    """The callee has no known prototype; the original sets AL to a count, so it may be variadic."""
    r = check_asm(call(a_pre), call(b_pre), S(8, [8, 8]))
    assert r.verdict == COUNTEREXAMPLE and AL_PART in r.reason, (r.verdict, r.reason)


def test_al_at_a_direct_call_with_no_signature_differs():
    r = check_asm(f"{ENTER}; xor eax, eax; {CALL_G}; {LEAVE}", f"{ENTER}; mov eax, 1; {CALL_G}; {LEAVE}", S(8, [8]))
    assert r.verdict == COUNTEREXAMPLE and AL_PART in r.reason, (r.verdict, r.reason)


def test_al_at_a_tail_call_with_no_signature_differs():
    """`xor eax, eax; jmp printf` is what clang emits for `return printf(...)`."""
    jmp = f"movabs r11, {G:#x}; jmp r11"
    r = check_asm(f"xor eax, eax; {jmp}", f"mov eax, 1; {jmp}", S(8, [8]))
    assert r.verdict == COUNTEREXAMPLE and AL_PART in r.reason, (r.verdict, r.reason)


def test_al_passed_on_by_a_variadic_function_differs():
    """f is declared variadic: AL at entry is its caller's count, which the original passes on (a thunk)."""
    r = check_asm(call(""), call("xor eax, eax"), S(8, [8, 8], variadic=True))
    assert r.verdict == COUNTEREXAMPLE and AL_PART in r.reason, (r.verdict, r.reason)


def test_al_at_a_variadic_callee_through_a_pointer_in_c_differs():
    """The NIGHT-LOG case: the rewrite drops the double that is already in XMM0 (f's own parameter), so XMM0 is
    the same in both, and only AL (1 vs 0) shows that the callee reads it as a variadic argument."""
    hdr = "typedef long (*vf)(void *, ...);\nstruct S { vf v; };\n"
    a = hdr + "long f(struct S *s, double d) { return s->v(s, d) + 1; }\n"
    b = hdr + "long f(struct S *s, double d) { return s->v(s) + 1; }\n"
    r = prove(original(a, X86), "f", b, S(8, [8]))
    assert r.verdict == COUNTEREXAMPLE and AL_PART in r.reason, (r.verdict, r.reason)


# ------------------------------------------------------------------ AL: proofs that must stay

def test_al_set_alike_at_a_call_through_a_pointer_proves():
    r = check_asm(call("xor eax, eax"), call("xor eax, eax"), S(8, [8, 8]))
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_al_that_is_no_vector_count_is_not_compared():
    """`call rax` (AL is the target's low byte) vs `call r11` with 77 in RAX: neither is a count (0..8), so the
    original treats the callee as not variadic (A10): no difference, no label."""
    r = check_asm(f"{ENTER}; mov rax, rsi; call rax; {LEAVE}", call("mov eax, 77"), S(8, [8, 8]))
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_al_left_by_an_earlier_call_is_not_compared():
    """After `call g` RAX holds g's result: no count the original chose for the next call."""
    a = f"{ENTER}; mov rbx, rsi; {CALL_G}; mov r11, rbx; call r11; {LEAVE}"
    b = f"{ENTER}; mov rbx, rsi; {CALL_G}; mov r11, rbx; mov eax, 3; call r11; {LEAVE}"
    r = check_asm(a, b, S(8, [8, 8]), {G: S(8, [8])})
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert not any("AL" in x for x in r.relaxed), r.relaxed


def test_al_at_entry_in_a_function_declared_not_variadic_is_labelled():
    """The original passes AL on untouched; junk unless f is variadic, which only its declaration says."""
    r = check_asm(call(""), call("xor eax, eax"), S(8, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("not variadic, as its declared prototype says" in x for x in r.relaxed), r.relaxed


@pytest.mark.parametrize("trusted", [False, True])
def test_al_count_at_a_callee_declared_not_variadic(trusted):
    """g is declared `long g(long)`, yet the original sets AL = 0 as for a variadic call: left out only with the
    label "al", unless g's own proof bounds what it reads (trusted)."""
    r = check_asm(f"{ENTER}; xor eax, eax; {CALL_G}; {LEAVE}", f"{ENTER}; mov eax, 1; {CALL_G}; {LEAVE}", S(8, [8]),
                  {G: S(8, [8], trusted=trusted)})
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("not variadic" in x for x in r.relaxed) != trusted, r.relaxed


VARIADIC_DEF = ("#include <stdarg.h>\n__attribute__((noinline)) long logv(long lvl, ...) "
                "{ va_list ap; va_start(ap, lvl); long x = va_arg(ap, long); va_end(ap); return lvl + x; }\n")
VARIADIC_DECL = "long logv(long lvl, ...);\n"
CB = "typedef long (*vf)(long, ...);\ntypedef long (*nf)(long, long);\nstruct S { vf v; nf n; };\n"


@pytest.mark.parametrize("sig", [S(8, [8], variadic=True), None], ids=["variadic-signature", "no-signature"])
@pytest.mark.parametrize("body,rec", [
    ("long f(long a) { return logv(1, a) * 3; }\n", "long f(long a) { long r = logv(1, a); return r + r + r; }\n"),
    ("long f(long a) { return logv(a, a, 2); }\n", "long f(long b) { return logv(b, b, 2); }\n"),     # jmp logv
], ids=["call", "tail-call"])
def test_clang_variadic_extern_call_proves(sig, body, rec):
    """clang -O2: `xor eax, eax; call logv` (or `jmp logv`) in both versions. (One call each: at a second call
    the registers logv doesn't take hold the first call's junk, left out with the label "varargs":
    test_variadic_junk.)"""
    orig = original(VARIADIC_DEF + body, X86)
    callees = {orig.symbols["logv"]: sig} if sig is not None else {}
    r = prove(orig, "f", VARIADIC_DECL + rec, S(8, [8]), callees, ["logv"])
    if "logv(a, a, 2)" in body:                    # the tail-call case
        # The tail jump's target is walked (verify.Pair._borrow_refusal, merged after this test was written):
        # clang's va_start prologue copies all of EAX (`mov r10d, eax; test r10b, r10b`), and borrowed_state
        # follows RAX's leftover bytes through that copy, so the jump is refused. Sound (a refusal), if
        # over-cautious; the AL comparison at a tail call is covered by the asm tests above.
        assert r.verdict == equiv.UNSUPPORTED and "taken for a tail call" in r.reason, (r.verdict, r.reason)
        return
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert not any("AL" in x or "variadic" in x for x in r.relaxed), r.relaxed


def test_clang_calls_through_variadic_and_plain_pointers_prove():
    """`xor eax, eax; call *(%r14)` for the variadic pointer, AL = the first call's result for the plain one."""
    body = "long f(struct S *s, long x) { return s->v(1, x) + s->n(x, 2); }\n"
    r = prove(original(CB + body, X86), "f", CB + body, S(8, [8, 8]))
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ the direction flag at calls

@pytest.mark.parametrize("how", [CALL_G, "call r11"], ids=["direct", "through-a-pointer"])
def test_direction_flag_set_at_a_call_differs(how):
    a = f"{ENTER}; {PTR}; {how}; {LEAVE}"
    b = f"{ENTER}; {PTR}; std; {how}; cld; {LEAVE}"
    r = check_asm(a, b, S(8, [8, 8]), {G: S(8, [8])})
    assert r.verdict == COUNTEREXAMPLE and "call 0 direction flag" in r.reason, (r.verdict, r.reason)


def test_direction_flag_set_at_a_call_in_c_differs():
    """The original (hand-written assembly in it) sets DF around the call, the rewrite doesn't: a callee that
    copies with `rep movsb` copies backwards in the original only. (Recovered C can't contain assembly.)"""
    g = "__attribute__((noinline)) long g(char *d, const char *s) { __builtin_memcpy(d, s, 8); return d[0]; }\n"
    a = g + ("long f(char *d, const char *s) { __asm__ volatile(\"std\"); long r = g(d, s); "
             "__asm__ volatile(\"cld\"); return r + 1; }\n")
    b = "long g(char *, const char *);\nlong f(char *d, const char *s) { return g(d, s) + 1; }\n"
    orig = original(a, X86)
    r = prove(orig, "f", b, S(8, [8, 8]), {orig.symbols["g"]: S(8, [8, 8])}, ["g"])
    assert r.verdict == COUNTEREXAMPLE and "direction flag" in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("a_pre,b_pre", [("std; cld", ""), ("std", "std")], ids=["cleared-again", "same-in-both"])
def test_direction_flag_at_a_call_proves(a_pre, b_pre):
    """Cleared before the call, or set alike in both (the callee then sees the same flag: A4)."""
    a = f"{ENTER}; {a_pre}; {CALL_G}; cld; {LEAVE}"
    b = f"{ENTER}; {b_pre + '; ' if b_pre else ''}{CALL_G}; cld; {LEAVE}"
    r = check_asm(a, b, S(8, [8]), {G: S(8, [8])})
    assert r.verdict == PROVEN, (r.verdict, r.reason)
