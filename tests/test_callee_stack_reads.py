"""stackreads.reads_no_incoming_stack and Signature.no_stack_reads: at a call to a function whose machine code in
the original never reads where a caller's stack arguments are, the undeclared slots above the stack pointer are
not compared (zlib deflate_stored: correct C was rejected on "call 0 stack argument 2 (undeclared)" at
tr_stored_block, a four-argument callee that calls a helper, because the original used r9 as scratch). A callee
that does read them, itself or through a function it calls or jumps to, keeps them compared."""
from __future__ import annotations

import pytest

from drdoom import pipeline, stackreads
from tests.helpers import original
from tests.test_types_from_ir import check

SRC = r'''
#include <stdarg.h>
__attribute__((noinline)) void ext(long *p) { p[1] = p[0] + 1; }
long g;
void *zmemcpy(void *d, const void *s, unsigned long n) { char *a = d; const char *b = s; while (n--) *a++ = *b++; return d; }
void four(long *s, char *buf, unsigned long len, int last) { s[1] += last; zmemcpy(s + 4, buf, len); }
__attribute__((noinline)) long seven(long a, long b, long c, long d, long e, long f, long h) { return a + h; }
long nine(long a, long b, long c, long d, long e, long f, long h, long i, long j) { return j; }
long fwd(long a, long b, long c, long d, long e, long f, long h) { return seven(a, b, c, d, e, f, h); }
long calls_seven(long a) { return seven(a, 1, 2, 3, 4, 5, 6) + 1; }
long va(int n, ...) { va_list ap; va_start(ap, n); long r = va_arg(ap, long); va_end(ap); return r; }
long local_ptr(long a) { long x[4] = {a, 0, 0, 0}; ext(x); return x[1]; }
long via_ptr(long (*f)(long), long a) { return f(a) + 1; }
long leaf(long a, long b) { return a * b + g; }
long big_local(long a) { volatile long x[64]; for (int i = 0; i < 64; i++) x[i] = a + i; return x[a & 63]; }
'''

# True: shown never to read the area. False: reads it (seven, nine, fwd on x86-64: the 7th+ arguments are on the
# stack; fwd jumps to seven), or the rule can't show it (a variadic function, a pointer into the stack passed on,
# an indirect call, a local array indexed by an unknown).
EXPECT = {
    "x86_64-elf": dict(zmemcpy=True, four=True, seven=False, nine=False, fwd=False, calls_seven=True, va=False,
                       local_ptr=False, via_ptr=False, leaf=True, big_local=False),
    # AAPCS64 passes eight arguments in registers: seven and fwd take none on the stack.
    "aarch64-elf": dict(zmemcpy=True, four=True, seven=True, nine=False, fwd=True, va=False, local_ptr=False,
                        via_ptr=False, leaf=True, big_local=False),
}


@pytest.mark.parametrize("target", sorted(EXPECT))
def test_reads_no_incoming_stack(target):
    img = original(SRC, target)
    got = {n: stackreads.reads_no_incoming_stack(img, img.symbols[n]) for n in EXPECT[target]}
    assert got == EXPECT[target]


TR = r'''
__attribute__((noinline)) void *zm(void *d, const void *s, unsigned long n) { char *a = d; const char *b = s; while (n--) *a++ = *b++; return d; }
__attribute__((noinline)) void tr(long *s, char *buf, unsigned long len, int last) { s[1] += last; zm(s + 4, buf, len); }
'''
# The original sets r9 (the last argument register) and keeps locals right above the stack pointer at the call:
# without the callee's code read, those slots look like stack arguments and are compared.
ORIG = TR + r'''
long f(long *s, char *buf, long len, long y) {
    volatile long t[2]; t[0] = y; t[1] = len;
    register long r9v __asm__("r9") = y * 3;
    __asm__ volatile("" :: "r"(r9v));
    tr(s, buf, len, (int)y);
    return t[0] + t[1];
}
'''
PROTO = "long f(long *s, char *buf, long len, long y)"
CALLEES = {"tr": "void tr(long *s, char *buf, unsigned long len, int last)"}


def test_locals_above_the_stack_pointer_at_a_callee_that_never_reads_them_are_not_compared():
    rec = ("void tr(long *s, char *buf, unsigned long len, int last);\n"
           "long f(long *s, char *buf, long len, long y) { tr(s, buf, len, (int)y); return y + len; }\n")
    rep, _ = check("x86_64-elf", ORIG, rec, PROTO, callees=CALLEES)
    assert rep.verdict == pipeline.PROVEN_ASSUMING, (rep.verdict, rep.prover, rep.detail)


def test_without_the_callee_read_the_same_c_is_sent_back(monkeypatch):
    """What the check fixes (and that the test above exercises it)."""
    monkeypatch.setattr(stackreads, "reads_no_incoming_stack", lambda *a: False)
    rec = ("void tr(long *s, char *buf, unsigned long len, int last);\n"
           "long f(long *s, char *buf, long len, long y) { tr(s, buf, len, (int)y); return y + len; }\n")
    rep, _ = check("x86_64-elf", ORIG, rec, PROTO, callees=CALLEES)
    assert rep.verdict == pipeline.COUNTEREXAMPLE and "stack argument" in str(rep.prover), rep.prover


def test_a_wrong_argument_at_such_a_callee_is_still_a_counterexample():
    rec = ("void tr(long *s, char *buf, unsigned long len, int last);\n"
           "long f(long *s, char *buf, long len, long y) { tr(s, buf, len + 1, (int)y); return y + len; }\n")
    rep, _ = check("x86_64-elf", ORIG, rec, PROTO, callees=CALLEES)
    assert rep.verdict == pipeline.COUNTEREXAMPLE, (rep.verdict, rep.prover)


H3_N = {"x86_64-elf": 6, "aarch64-elf": 8}


@pytest.mark.parametrize("target", sorted(H3_N))
@pytest.mark.parametrize("via", ["direct", "forwarded"])
def test_a_stack_parameter_the_prototype_misses_is_still_compared(target, via):
    """g reads a parameter past the argument registers, itself or by passing it on to a function it jumps to;
    its prototype misses it, and the rewrite passes nothing there (review H3, through the pipeline)."""
    n = H3_N[target]
    regs = ", ".join(f"long a{i}" for i in range(n))
    body = " + ".join(f"a{i}" for i in range(n))
    names = ", ".join(f"a{i}" for i in range(n))
    inner = f"__attribute__((noinline)) long h({regs}, long s) {{ return {body} + 10 * s; }}\n"
    g = (f"__attribute__((noinline)) long g({regs}, long s) {{ return {body} + 10 * s; }}\n" if via == "direct"
         else inner + f"__attribute__((noinline)) long g({regs}, long s) {{ return h({names}, s); }}\n")
    orig = g + f"long f(long x, long y) {{ return g({', '.join(['x'] * n)}, y * 5) + 1; }}\n"
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g({', '.join(['x'] * n)}) + 1; }}\n"
    img = original(orig, target)
    assert not stackreads.reads_no_incoming_stack(img, img.symbols["g"])
    rep, _ = check(target, orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)
