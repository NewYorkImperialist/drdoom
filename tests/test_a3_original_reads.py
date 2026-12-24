"""A3 is assumed only for the argument registers the original reads (equiv.original_reads), and the x86-64
direction flag is compared at the exit.

The bug: the pipeline takes the parameter list from the recovered C, so a recovered C could declare a
parameter the original doesn't have, and A3 ("no argument register points into the stack window") was then
assumed for that register too. Real callers leave junk there, often a pointer into a dead callee's frame just
below the stack pointer, so a recovered C that tests where its extra parameter points was PROVEN although it
returns something else on hardware.
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Executor, Inputs, Program
from drdoom.symex import Signature as S
from tests.helpers import _pair, original, prove

H = "#include <stdint.h>\n#include <stddef.h>\n"
TARGETS = ["x86_64-elf", "aarch64-elf"]

# The recovered C returns 12345 when its extra parameter points less than 32 KiB below its own local: inside
# the 64 KiB stack window, where the old A3 kept every argument register out.
NEAR = "(unsigned long)&here - (unsigned long)p < 0x8000UL"


def replayed(orig, func, rec, sig, callee_sigs=None, pinned=()):
    """Prove, and replay a counterexample on both versions: (result, concrete differences)."""
    pair = _pair(orig, func, rec, sig, callee_sigs or {}, list(pinned))
    res = pair.prove()
    diffs = pair.replay(res.counterexample) if res.counterexample is not None else []
    return res, diffs


# ------------------------------------------------------------------ the repro: an extra parameter


@pytest.mark.parametrize("target", TARGETS)
def test_extra_parameter_tested_against_the_stack_is_a_counterexample(target):
    orig = original(H + "int g(int n) { return n * 3 + 1; }\n", target)
    rec = ("int g(int n, char *p) {\n  volatile char here = 0;\n  if (" + NEAR + ") return 12345;\n"
           "  return n * 3 + 1;\n}\n")
    res, diffs = replayed(orig, "g", rec, S(4, [4, 8]))
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    assert "return value" in res.reason
    assert diffs, "the counterexample should replay"


CALLEE = "__attribute__((noinline)) int h(int x) { return x ^ 5; }\n"
REC_CALL = ("int h(int);\nint g(int n, char *p) {\n  volatile char here = 0;\n  int r = h(n) + 1;\n"
            "  if (" + NEAR + ") return 12345;\n  return r;\n}\n")


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("signed", [False, True])
def test_junk_left_untouched_at_a_call_is_not_read(target, signed):
    """The original passes the junk register on untouched to h: not a read when h's signature doesn't declare
    that argument, nor at a callee with no signature (which may never look at it)."""
    orig = original(H + CALLEE + "int g(int n) { return h(n) + 1; }\n", target)
    sigs = {orig.symbols["h"]: S(4, [4])} if signed else {}
    res, diffs = replayed(orig, "g", REC_CALL, S(4, [4, 8]), sigs, ["h"])
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    assert diffs, "the counterexample should replay"


# ------------------------------------------------------------------ registers the original reads keep A3


@pytest.mark.parametrize("target", TARGETS)
def test_a_pointer_the_original_reads_keeps_a3(target):
    """The original reads p (it compares it): p is an argument, so A3 holds for it and the recovered C's test
    of where it points never fires."""
    orig = original(H + "int g(char *p) { return p == 0; }\n", target)
    rec = ("int g(char *p) {\n  volatile char here = 0;\n  if (p && " + NEAR + ") return 12345;\n"
           "  return p == 0;\n}\n")
    res = prove(orig, "g", rec, S(4, [8]))
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)


@pytest.mark.parametrize("target", TARGETS)
def test_a_pointer_passed_on_as_a_declared_argument_is_read(target):
    """Passed on untouched to a callee whose signature declares it: a read (the callee takes it)."""
    src = H + "__attribute__((noinline)) int k(char *q) { return q != 0; }\nint g(char *p) { return k(p) + 1; }\n"
    orig = original(src, target)
    rec = ("int k(char *);\nint g(char *p) {\n  volatile char here = 0;\n  int r = k(p) + 1;\n"
           "  if (" + NEAR + ") return 12345;\n  return r;\n}\n")
    res = prove(orig, "g", rec, S(4, [8]), {orig.symbols["k"]: S(4, [8])}, ["k"])
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)


@pytest.mark.parametrize("target", TARGETS)
def test_correct_pointer_code_still_proves(target):
    src = H + "int g(int *p, int n) { p[1] = n; return p[0] + n; }\n"
    rec = "int g(int *p, int n) { int r = *p; p[1] = n; return r + n; }\n"
    res = prove(original(src, target), "g", rec, S(4, [8, 4]))
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)


# ------------------------------------------------------------------ original_reads itself


def _reads(target, src, func, callee_sigs=None):
    orig = original(H + src, target)
    addr, code = orig.function_bytes(func)
    inputs = Inputs(orig.arch, [])
    ex = Executor(Program(orig.arch, code, addr), inputs, "A", callee_sigs or {},
                  assume=equiv.assumptions(orig.arch, inputs))
    paths = ex.run()
    return equiv.original_reads(orig.arch, inputs, paths, ex.cuts, addr)


def test_original_reads_counts_conditions_addresses_values_and_narrow_reads():
    rdi, rsi, rdx = X86_64.arg_regs[:3]
    assert _reads("x86_64-elf", "int g(int n) { return n * 3 + 1; }\n", "g") == {rdi}     # at 4 bytes
    assert _reads("x86_64-elf", "int g(int n, int m) { return n > 0 ? 1 : 2; }\n", "g") == {rdi}
    assert _reads("x86_64-elf", "void g(int *p, int v) { *p = v; }\n", "g") == {rdi, rsi}
    assert _reads("x86_64-elf", "int g(int *p, int a, int b) { return *p; }\n", "g") == {rdi}
    assert rdx not in _reads("x86_64-elf", "long g(long a, long b) { return a + b; }\n", "g")


def test_original_reads_skips_arm64_x0_left_untouched():
    """arm64 x0 is an argument and the result register: a function that leaves it alone reads nothing."""
    x1 = AARCH64.arg_regs[1]
    assert _reads("aarch64-elf", "int G; void g(void) { G = 1; }\n", "g") == set()
    assert _reads("aarch64-elf", "long g(long a, long b) { return b; }\n", "g") == {x1}


# ------------------------------------------------------------------ the direction flag at the exit

STD_RET = r'''__asm__(".text\n.globl f\n.type f,@function\nf:\n std\n movq %rdi, %rax\n ret\n.size f, .-f\n");'''
STD_CLD_RET = (r'''__asm__(".text\n.globl f\n.type f,@function\nf:\n std\n cld\n movq %rdi, %rax\n ret\n'''
               r'''.size f, .-f\n");''')
STD_TAIL = (r'''__attribute__((noinline)) long h(long x) { return x + 1; }
__asm__(".text\n.globl f\n.type f,@function\nf:\n std\n jmp h\n.size f, .-f\n");''')


def test_direction_flag_left_set_is_a_difference():
    res = prove(original(STD_RET, "x86_64-elf"), "f", "long f(long x) { return x; }\n", S(8, [8]))
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    assert "direction flag" in res.reason


def test_direction_flag_set_at_a_tail_call_is_a_difference():
    orig = original(STD_TAIL, "x86_64-elf")
    h = orig.symbols["h"]
    res = prove(orig, "f", "long h(long);\nlong f(long x) { return h(x); }\n", S(8, [8]), {h: S(8, [8])}, ["h"])
    assert res.verdict != equiv.PROVEN, (res.verdict, res.reason)


def test_direction_flag_cleared_again_still_proves():
    res = prove(original(STD_CLD_RET, "x86_64-elf"), "f", "long f(long x) { return x; }\n", S(8, [8]))
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)

