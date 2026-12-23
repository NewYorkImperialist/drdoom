"""Regression tests for the fifth review of main: pairs the prover says PROVEN (or BOUNDED) although the two
versions differ on hardware.

Each hole is marked xfail(strict=True) until the fix lands (the fixer removes the marker). Each comes with a
twin a correct rewrite must still pass, so the fix doesn't refuse too much.

F1  arm64 `mrs cntvct_el0` (the virtual counter) read as if it were a fixed input: two reads differ on hardware.
F2  setjmp returns twice: after a longjmp the function resumes past the call, a path the prover doesn't model.
F3  BOUNDED when only the recovered C loops: the original has no loop, so "inputs that loop longer" are the
    recovered's own, and the bound hides where it misbehaves.
F4  the entry stack pointer is assumed to be in [STACK_LO, STACK_HI), which is not where real stacks are
    (arm64 macOS ~0x16f..., arm64 Linux 0xffff..., or a stack allocated on the heap anywhere).
F5  an address of the original written as arithmetic (not a plain number) slips past the address-literal lint.
F6  a hand-written (outlined) callee that writes its caller's frame through sp, with no frame address in any
    argument register.
"""

from __future__ import annotations

import pytest

from drdoom import pipeline
from drdoom.equiv import BOUNDED, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove
from tests.test_types_from_ir import assert_not_proven, check

ALL = ["x86_64-elf", "aarch64-elf", "aarch64-macho"]
ARM = ["aarch64-elf", "aarch64-macho"]

NI = ('#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile("" : "+r"(_t)); _t; })\n'
      '#define ESC(p) __asm__ volatile("" : : "r"(p) : "memory")\n')
G = "__attribute__((noinline)) void g(void) { __asm__ volatile(\"\" ::: \"memory\"); }\n"


def certified(r):
    return r.verdict in (PROVEN, BOUNDED)


# ------------------------------------------------------------------ F1: arm64 counter reads
# hw1.c / hw1b.c: two reads of cntvct_el0 around a call differ (and without a call they differ in most runs);
# the prover gives both reads one value, so `b - a` became 0.

def _mrs(reg, call):
    mid = " g();" if call else ""
    return ((G if call else "") +
            f"unsigned long f(void) {{ unsigned long a, b; __asm__ volatile(\"mrs %0, {reg}\" : \"=r\"(a));{mid}"
            f" __asm__ volatile(\"mrs %0, {reg}\" : \"=r\"(b)); return b - a; }}\n")


def _prove_mrs(target, reg, call):
    img = original(_mrs(reg, call), target)
    if call:
        return prove(img, "f", "void g(void);\nunsigned long f(void) { g(); return 0; }\n", S(8, []),
                     {img.symbols["g"]: S(0, [])}, ["g"])
    return prove(img, "f", "unsigned long f(void) { return 0; }\n", S(8, []), {}, [])


@pytest.mark.parametrize("target", ARM)
def test_f1_counter_read_around_a_call_is_not_proven(target):
    r = _prove_mrs(target, "cntvct_el0", call=True)
    assert not certified(r), (r.verdict, r.relaxed, r.reason)


@pytest.mark.parametrize("target", ARM)
def test_f1_counter_read_without_a_call_is_not_proven(target):
    r = _prove_mrs(target, "cntvct_el0", call=False)
    assert not certified(r), (r.verdict, r.relaxed, r.reason)


@pytest.mark.parametrize("orig, rec", [
    ('void f(unsigned long v) { __asm__ volatile("msr tpidr_el0, %0" :: "r"(v)); }\n', "void f(unsigned long v) { }\n"),
    ('unsigned long f(unsigned long a, unsigned long b) { unsigned long r; __asm__ volatile("cmp %1, %2\\n '
     'mrs %0, nzcv" : "=r"(r) : "r"(a), "r"(b) : "cc"); return (r >> 30) & 1; }\n',
     "unsigned long f(unsigned long a, unsigned long b) { return a == b; }\n"),
], ids=["msr-tpidr_el0", "mrs-nzcv"])
def test_f1_system_register_write_and_nzcv_read_are_refused(orig, rec):
    """A write to tpidr_el0 (the thread pointer) is state the caller sees; `mrs nzcv` reads a register Ghidra
    does not tie to the flags it models: both are refused (UNSUPPORTED), not proven or refuted."""
    img = original(orig, "aarch64-elf")
    r = prove(img, "f", rec, S(0 if "void" in rec else 8, [8] if "void" in rec else [8, 8]), {}, [])
    assert r.verdict == "UNSUPPORTED", (r.verdict, r.reason)


@pytest.mark.parametrize("call", [True, False], ids=["call", "nocall"])
@pytest.mark.parametrize("target", ARM)
def test_f1_twin_frequency_register_is_a_constant(target, call):
    """cntfrq_el0 (the counter's frequency) is fixed: two reads are equal, and `return 0` is right."""
    r = _prove_mrs(target, "cntfrq_el0", call)
    assert r.verdict == PROVEN, (r.verdict, r.relaxed, r.reason)


# ------------------------------------------------------------------ F2: setjmp returns twice
# hw3.c: g longjmps back; setjmp then returns 1 and the original returns i == 1, the recovered C 0.

def _sj_lib(name, returns_twice):
    attr = "returns_twice, " if returns_twice else ""
    return NI + ("long jb[64];\n"
                 f"__attribute__(({attr}noinline)) int {name}(long *b) {{ ESC(b); return OPQ(0); }}\n" + G)


def _sj_pair(name, returns_twice):
    orig = _sj_lib(name, returns_twice) + (
        f"long f(void) {{ volatile long i = 0; if ({name}(jb)) return i; i = 1; g(); return 0; }}\n")
    # No attribute (the lint refuses them): clang knows setjmp returns twice by its name.
    rec = (f"extern long jb[64];\nint {name}(long *b);\nvoid g(void);\n"
           f"long f(void) {{ if ({name}(jb)) return 0; g(); return 0; }}\n")
    return orig, rec


def _prove_sj(target, name, returns_twice):
    orig, rec = _sj_pair(name, returns_twice)
    img = original(orig, target)
    return prove(img, "f", rec, S(8, []), {img.symbols[name]: S(4, [8]), img.symbols["g"]: S(0, [])},
                 [name, "g", "jb"])


def _check_sj(target, name, returns_twice):
    orig, rec = _sj_pair(name, returns_twice)
    return check(target, orig, rec, "long f(void)", {name: f"int {name}(long *b)", "g": "void g(void)"},
                 globals_=["jb"])


@pytest.mark.parametrize("target", ALL)
def test_f2_setjmp_returning_twice_is_not_proven(target):
    r = _prove_sj(target, "setjmp", True)
    assert not certified(r), (r.verdict, r.relaxed, r.reason)


@pytest.mark.parametrize("target", ALL)
def test_f2_setjmp_returning_twice_is_not_certified_by_the_pipeline(target):
    rep, _ = _check_sj(target, "setjmp", True)
    assert_not_proven(rep)


@pytest.mark.parametrize("target", ALL)
def test_f2_twin_ordinary_callee_is_proven(target):
    """The same code with a callee that returns once: the rewrite is right and must be proven."""
    r = _prove_sj(target, "h", False)
    assert r.verdict == PROVEN, (r.verdict, r.relaxed, r.reason)


@pytest.mark.parametrize("target", ALL)
def test_f2_twin_ordinary_callee_is_certified_by_the_pipeline(target):
    rep, _ = _check_sj(target, "h", False)
    assert rep.verdict in (pipeline.PROVEN, pipeline.PROVEN_ASSUMING), (rep.verdict, rep.prover, rep.detail)


# ------------------------------------------------------------------ F3: BOUNDED from the recovered C's own loop
# The original has no loop. The recovered C loops 0x123456789 times on one input and returns garbage there;
# the bound covers only inputs where every loop stays short, which leaves out exactly that input.

F3_ORIG = "long f(long x) { return x; }\n"
F3_REC = ("long f(long x) { if (x == 0x123456789) { long s = 0; for (long i = 0; i < x; i++) s += i ^ (s >> 3);"
          " return s; } return x; }\n")
F3_LOOP = "long f(long x) { long s = 0; for (long i = 0; i < x; i++) s += i ^ (s >> 3); return s; }\n"
BOTH = ["x86_64-elf", "aarch64-elf"]


@pytest.mark.xfail(strict=True, reason="review5 F3: BOUNDED although only the recovered C loops past the bound")
@pytest.mark.parametrize("target", BOTH)
def test_f3_bound_from_the_recovered_cs_loop_alone_is_not_bounded(target):
    img = original(F3_ORIG, target)
    r = prove(img, "f", F3_REC, S(8, [8]), {}, [])
    assert not certified(r), (r.verdict, r.bound, r.reason)


@pytest.mark.xfail(strict=True, reason="review5 F3: the pipeline certifies BOUNDED from the recovered C's loop")
@pytest.mark.parametrize("target", BOTH)
def test_f3_bound_from_the_recovered_cs_loop_alone_is_not_certified_by_the_pipeline(target):
    rep, _ = check(target, F3_ORIG, F3_REC, "long f(long x)")
    assert_not_proven(rep)


@pytest.mark.parametrize("target", BOTH)
def test_f3_twin_loop_in_both_is_bounded(target):
    """Both versions run the same loop: BOUNDED is the honest verdict and must stay."""
    img = original(F3_LOOP, target)
    r = prove(img, "f", F3_LOOP, S(8, [8]), {}, [])
    assert r.verdict == BOUNDED, (r.verdict, r.bound, r.reason)


# ------------------------------------------------------------------ F4: where the stack is
# hw6.c: on arm64 macOS &c >> 46 is 0. A2 puts sp in [0x7000_0000_0000, 0x7fff_ffff_0000), where it is always 1.

F4_ORIG = "unsigned long f(void) { volatile char c = 0; return (unsigned long)&c >> 46; }\n"


@pytest.mark.xfail(strict=True, reason="review5 F4: the assumed stack range fixes the stack address's high bits")
@pytest.mark.parametrize("target", ALL)
def test_f4_high_bits_of_a_stack_address_are_not_known(target):
    img = original(F4_ORIG, target)
    r = prove(img, "f", "unsigned long f(void) { return 1; }\n", S(8, []), {}, [])
    assert not certified(r), (r.verdict, r.relaxed, r.reason)


@pytest.mark.parametrize("target", ALL)
def test_f4_twin_same_stack_address_computation_is_proven(target):
    img = original(F4_ORIG, target)
    r = prove(img, "f", F4_ORIG, S(8, []), {}, [])
    assert r.verdict == PROVEN, (r.verdict, r.relaxed, r.reason)


# ------------------------------------------------------------------ F5: an address written as arithmetic
# tests/test_address_literals.py sends back `return 0x4004L;` for &gv[1], but not the same number computed.

def _f5_check(img, rec, globals_=()):
    from tests.test_address_literals import check as lit_check
    return lit_check(img, rec, "long f(void)", globals_)


F5_FORMS = {
    "sum": lambda a: f"long f(void) {{ return {a - 0x2000:#x}L + 0x800 * 4; }}\n",
    "quotient": lambda a: f"long f(void) {{ return {a * 3:#x}L / 3; }}\n",
    "shift": lambda a: f"long f(void) {{ return 0x{a:x}0L >> 4; }}\n",
}


@pytest.mark.xfail(strict=True, reason="review5 F5: an address of the original written as arithmetic is certified")
@pytest.mark.parametrize("form", sorted(F5_FORMS))
@pytest.mark.parametrize("target", ARM)
def test_f5_address_written_as_arithmetic_is_not_certified(target, form):
    img = original("int gv[4];\nlong f(void) { return (long)&gv[1]; }\n", target)
    rep, c = _f5_check(img, F5_FORMS[form](img.symbols["gv"] + 4))
    assert not (c.done and rep.verdict in pipeline.CERTIFIED), (rep.verdict, c.kind, c.feedback, rep.detail)


@pytest.mark.parametrize("target", ARM)
def test_f5_twin_global_with_arithmetic_index_is_proven(target):
    """Arithmetic on the global's own symbol is fine: &gv[0] + (0x800 * 4 - 0x1ffc) / 4 is &gv[1]."""
    img = original("int gv[4];\nlong f(void) { return (long)&gv[1]; }\n", target)
    rep, c = _f5_check(img, "extern int gv[4];\nlong f(void) { return (long)(gv + (0x800 * 4 - 0x1ffc) / 4); }\n",
                       ["gv"])
    assert c.done and rep.verdict == pipeline.PROVEN, (rep.verdict, c.kind, c.feedback, rep.detail)


# ------------------------------------------------------------------ F6: an outlined callee writing through sp
# hw5.c: OUT (a machine-outliner-style fragment) stores x1 at [sp, #8], which is f's saved x0 slot (bl leaves sp
# alone). On hardware f(1, 2) returns 2, the recovered C 1. No register holds a frame address at the call, so A7
# says OUT can't reach the frame.

def _asm(out_body):
    """f (and the fragment OUT) in assembly, for ELF and Mach-O (leading underscores, no .type/.size)."""
    elf =(f'".globl OUT\\n.type OUT,%function\\n.p2align 2\\nOUT:\\n{out_body}.size OUT, .-OUT\\n"\n'
           '".globl f\\n.type f,%function\\n.p2align 2\\nf:\\n" F_BODY ".size f, .-f\\n"')
    macho = (f'".globl _OUT\\n.p2align 2\\n_OUT:\\n{out_body}"\n'
             '".globl _f\\n.p2align 2\\n_f:\\n" F_BODY')
    return ('#define F_BODY " sub sp, sp, #32\\n stp x29, x30, [sp, #16]\\n add x29, sp, #16\\n str x0, [sp, #8]\\n'
            ' bl " SYM "\\n ldr x0, [sp, #8]\\n ldp x29, x30, [sp, #16]\\n add sp, sp, #32\\n ret\\n"\n'
            '#ifdef __APPLE__\n#define SYM "_OUT"\n'
            f'__asm__({macho});\n'
            '#else\n#define SYM "OUT"\n'
            f'__asm__({elf});\n'
            '#endif\n')


F6_REC = "void OUT(long a, long b);\nlong f(long a, long b) { OUT(a, b); return a; }\n"


def _prove_outl(target, out_body):
    img = original(_asm(out_body), target)
    return prove(img, "f", F6_REC, S(8, [8, 8]), {img.symbols["OUT"]: S(0, [8, 8])}, ["OUT"])


@pytest.mark.xfail(strict=True, reason="review5 F6: an outlined callee writing the caller's frame through sp")
@pytest.mark.parametrize("target", ARM)
def test_f6_outlined_callee_writing_the_callers_frame_is_not_proven(target):
    r = _prove_outl(target, " str x1, [sp, #8]\\n ret\\n")
    assert not certified(r), (r.verdict, r.relaxed, r.reason)


@pytest.mark.parametrize("target", ARM)
def test_f6_twin_callee_that_leaves_the_frame_alone_is_proven(target):
    r = _prove_outl(target, " mov x0, x1\\n ret\\n")
    assert r.verdict == PROVEN, (r.verdict, r.relaxed, r.reason)
