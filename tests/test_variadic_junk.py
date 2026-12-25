"""Argument registers past a variadic callee's named parameters that hold junk (equiv.Differ._vararg_twin).

A callee with a variadic Signature had every argument register compared at 8 bytes. At a second call to it, the
registers the call doesn't use hold what the first call left there, a separate unknown in each version, so
`logv(1, a) + logv(2, a, a)` was a COUNTEREXAMPLE against itself ("call 1 argument 3, 4, 5"), on x86-64 and
arm64. Now such a register is left out where it would be at a callee with no signature (what an earlier call
left; the caller's value past the function's own parameters, "entry"), with the label "varargs": a variadic
callee whose format string or count asks for more arguments than the original passes would read that junk.
Named parameters, and registers the original sets (or passes on in a function that is itself variadic), are
still compared.
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.arch import X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove, prove_and_replay
from tests.test_call_site_signatures import run as run_with_site
from tests.test_holes_f2 import CALL_G, G, asm

TARGETS = ["x86_64-elf", "aarch64-elf"]
LOGV_DEF = ("#include <stdarg.h>\n__attribute__((noinline)) long logv(long lvl, ...) "
            "{ va_list ap; va_start(ap, lvl); long r = 0; for (long i = 0; i < lvl; i++) r += va_arg(ap, long); "
            "va_end(ap); return r; }\n")
LOGV_DECL = "long logv(long lvl, ...);\n"
LOGV = S(8, [8], variadic=True)
TWO_CALLS = "long f(long a) { return logv(1, a) + logv(2, a, a); }\n"
VARARGS = equiv._relaxation_labels(X86_64, S())["varargs"]


def check_asm(a: str, b: str, sig, callees):
    return equiv.check(X86_64, equiv.Version(asm(a), 0x100000, "original"),
                       equiv.Version(asm(b), equiv.RECOMPILED_BASE, "recompiled"), sig, callee_sigs=callees)


def prove_logv(target: str, orig_body: str, rec_body: str):
    img = original(LOGV_DEF + orig_body, target)
    return prove(img, "f", LOGV_DECL + rec_body, S(8, [8]), {img.symbols["logv"]: LOGV}, ["logv"])


# ------------------------------------------------------------------ proven, with the label

@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("orig,rec", [
    (TWO_CALLS, TWO_CALLS),
    (TWO_CALLS, "long f(long a) { long x = logv(1, a); long y = logv(2, a, a); return y + x; }\n"),
    ("long f(long a) { logv(1, a); return logv(2, a, a); }\n",) * 2,
], ids=["same-c", "rewritten", "second-call-is-a-tail-call"])
def test_second_call_to_a_variadic_callee_proves_with_the_label(target, orig, rec):
    r = prove_logv(target, orig, rec)
    if "return logv(2" in orig:
        # The tail jump's target is checked (verify.Pair._borrow_refusal): logv's va_arg loop is past the
        # refuter's loop bound, so the proof rests on A17 for it, and says so.
        assert r.verdict == PROVEN and r.relaxed == [VARARGS, equiv.tail_entry_label(r.tail_assumed)], (
            r.verdict, r.reason, r.relaxed)
        assert len(r.tail_assumed) == 1 and r.tail_assumed[0].startswith("logv at 0x"), r.tail_assumed
    else:
        assert r.verdict == PROVEN and r.relaxed == [VARARGS], (r.verdict, r.reason, r.relaxed)
    assert any("past the 1 named parameter(s) of a variadic callee" in d for d in r.relaxed_detail), r.relaxed_detail


@pytest.mark.parametrize("target", TARGETS)
def test_one_call_to_a_variadic_callee_needs_no_label(target):
    """At the first call the unused registers hold the caller's values in both versions: nothing to leave out."""
    body = "long f(long a) { return logv(1, a) * 3; }\n"
    r = prove_logv(target, body, "long f(long a) { long r = logv(1, a); return r + r + r; }\n")
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


@pytest.mark.parametrize("target", TARGETS)
def test_extra_variadic_argument_in_the_rewrite_proves_and_fuzz_agrees(target):
    """The rewrite passes a third value where the original leaves junk; logv(1, ...) reads one. Random testing
    leaves the same register out (replay.Run.var_fixed), so it doesn't contradict the proof."""
    img = original(LOGV_DEF + "long f(long a) { return logv(1, a) + logv(1, a); }\n", target)
    r, replay_diffs, fuzz_fail = prove_and_replay(
        img, "f", LOGV_DECL + "long f(long a) { return logv(1, a) + logv(1, a, a * 3); }\n", S(8, [8]),
        {img.symbols["logv"]: LOGV}, ["logv"])
    assert r.verdict == PROVEN and VARARGS in r.relaxed, (r.verdict, r.reason, r.relaxed)
    assert fuzz_fail == [], fuzz_fail


def test_variadic_call_site_type_proves_with_the_label():
    """The same through a pointer whose type the recovered C gives as variadic (site_sigs)."""
    c = ("typedef long (*vf)(long, ...);\nstruct S { vf v; };\n"
         "long f(struct S *s, long a) { return s->v(1, a) + s->v(2, a, a); }\n")
    r = run_with_site("x86_64-elf", c, c, S(8, [8, 8]), S(8, [8], variadic=True))
    assert r.verdict == PROVEN and VARARGS in r.relaxed, (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ still counterexamples

@pytest.mark.parametrize("target", TARGETS)
def test_dropped_variadic_argument_differs(target):
    """The original passes a in the third register, the rewrite leaves the first call's junk there."""
    r = prove_logv(target, TWO_CALLS, "long f(long a) { return logv(1, a) + logv(2, a); }\n")
    assert r.verdict == COUNTEREXAMPLE and r.reason == "call 1 argument 2", (r.verdict, r.reason)


# f(a, b): call 0 g(a), then call 1 g(...) with RDI and RCX as below; g is variadic with one named parameter.
CALL2 = f"push rbx; mov rbx, rdi; {CALL_G}; mov rsi, rbx; {{pre}}; {CALL_G}; pop rbx; ret"


def test_junk_in_a_named_parameter_differs():
    """RDI, g's named parameter, holds call 0's junk in the original and 5 in the rewrite: compared."""
    r = check_asm(CALL2.format(pre="nop"), CALL2.format(pre="mov edi, 5"), S(8, [8, 8]), {G: LOGV})
    assert r.verdict == COUNTEREXAMPLE and "call 1 argument 0" in r.reason, (r.verdict, r.reason)


def test_variadic_argument_the_original_sets_differs():
    """RCX past the named parameter, set by the original (a + 1), the rewrite's junk: compared."""
    r = check_asm(CALL2.format(pre="mov edi, 1; lea rcx, [rbx + 1]"), CALL2.format(pre="mov edi, 1"),
                  S(8, [8, 8]), {G: LOGV})
    assert r.verdict == COUNTEREXAMPLE and "call 1 argument 3" in r.reason, (r.verdict, r.reason)


def test_variadic_function_passing_on_its_own_argument_differs():
    """f is itself variadic: RCX at entry may be its caller's fourth argument, passed on to g: compared."""
    a = f"push rbx; mov edi, 1; {CALL_G}; pop rbx; ret"
    b = f"push rbx; mov edi, 1; xor ecx, ecx; {CALL_G}; pop rbx; ret"
    r = check_asm(a, b, S(8, [8], variadic=True), {G: LOGV})
    assert r.verdict == COUNTEREXAMPLE and "call 0 argument 3" in r.reason, (r.verdict, r.reason)
    r = check_asm(a, b, S(8, [8]), {G: LOGV})          # not variadic: RCX is f's caller's junk
    assert r.verdict == PROVEN and VARARGS in r.relaxed and len(r.relaxed) == 2, (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ vector registers at or past AL
# A variadic callee reads XMM i only when AL > i, unless it reads more variadic arguments than the original
# passes (printf("%f %f", x) with AL = 1 reads XMM1): left out where AL <= i only with the label "varargs".

ENTER, LEAVE = "push rbx", "pop rbx; ret"
G_VARIADIC = {G: S(8, [8], variadic=True)}


def test_vector_register_past_al_at_a_variadic_call_is_labelled():
    """AL = 1 in both; the rewrite zeroes XMM1, the original leaves the caller's value there."""
    r = check_asm(f"{ENTER}; mov eax, 1; {CALL_G}; {LEAVE}",
                  f"{ENTER}; mov eax, 1; pxor xmm1, xmm1; {CALL_G}; {LEAVE}", S(8, [8]), G_VARIADIC)
    assert r.verdict == PROVEN and VARARGS in r.relaxed, (r.verdict, r.reason, r.relaxed)
    assert any("XMM1 is not compared where AL <= 1" in d for d in r.relaxed_detail), r.relaxed_detail


def test_vector_register_below_al_at_a_variadic_call_differs():
    """AL = 1: XMM0 is a variadic argument, compared whole."""
    r = check_asm(f"{ENTER}; mov eax, 1; {CALL_G}; {LEAVE}",
                  f"{ENTER}; mov eax, 1; pxor xmm0, xmm0; {CALL_G}; {LEAVE}", S(8, [8]), G_VARIADIC)
    assert r.verdict == COUNTEREXAMPLE and "XMM0" in r.reason, (r.verdict, r.reason)


def test_same_vector_registers_at_a_variadic_call_need_no_label():
    r = check_asm(f"{ENTER}; mov eax, 1; {CALL_G}; {LEAVE}", f"{ENTER}; mov eax, 1; {CALL_G}; {LEAVE}",
                  S(8, [8]), G_VARIADIC)
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)
