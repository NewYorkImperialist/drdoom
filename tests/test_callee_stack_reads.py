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


# Review of 890b947: ways a stack address escaped the rule, or a read of the area went unseen.
ASM = {
    "to_global": "movq %rsp, gp(%rip)",                         # a COPY into memory, not a STORE
    "add_to_global": "addq %rsp, gp(%rip)",
    "via_rax_to_global": "leaq 8(%rsp), %rax\n\tmovq %rax, gp(%rip)\n\txorl %eax, %eax",
    "gather": "vpgatherdd %xmm2, (%rsp,%xmm1,4), %xmm0",          # the address stays in a temporary
    "sp_twice_minus_sp": "movq %rsp, %rax\n\taddq %rsp, %rax\n\tsubq %rsp, %rax\n\tmovq 16(%rax), %rax",
    "sp_from_memory": "movq %rsp, %rax\n\tpopq %rsp\n\tmovq %rax, %rsp",
    "aligned_sp": "pushq %rbp\n\tmovq %rsp, %rbp\n\tandq $-32, %rsp\n\tmovq %rbp, %rsp\n\tpopq %rbp",
}


@pytest.mark.parametrize("name", sorted(ASM))
def test_escapes_and_hidden_reads_are_refused(name):
    src = "long *gp;\n" + "".join(
        f'long {n}(void) {{ __asm__ volatile("{a.replace("%", "%%").replace(chr(10) + chr(9), "; ")}" '
        f'::: "rax", "xmm0", "xmm2", "memory"); return 0; }}\n'
        for n, a in ASM.items())
    img = original(src, "x86_64-elf")
    assert not stackreads.reads_no_incoming_stack(img, img.symbols[name])


def test_a_stack_address_kept_in_a_global_for_a_later_callee_keeps_the_slots_compared():
    """g stores the address of its stack parameter s in a global and calls peek, which reads through it: the
    rewrite that drops s was PROVEN_ASSUMING (review of 890b947)."""
    orig = ("long *gp;\n"
            "__attribute__((noinline)) long peek(long q) { return *gp + q; }\n"
            "__attribute__((noinline)) long g(long a0, long a1, long a2, long a3, long a4, long a5, long s) "
            "{ gp = &s; long t = a0 + a1 + a2 + a3 + a4 + a5; long r = peek(a0 / (a1 | 1)); return r + t; }\n"
            "long f(long x, long y) { return g(x, x, x, x, x, x, y * 5) + 1; }\n")
    regs = "long a0, long a1, long a2, long a3, long a4, long a5"
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g(x, x, x, x, x, x) + 1; }}\n"
    img = original(orig, "x86_64-elf")
    assert not stackreads.reads_no_incoming_stack(img, img.symbols["g"])
    rep, _ = check("x86_64-elf", orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)


# Re-review of 655d44c: a jump written as a return, and a system call, reached code or a reader the rule didn't see.
NAKED = {
    "x86_64-elf": {
        "push_ret": "pushq fp(%rip)\n\tret",
        "retpoline": "movq fp(%rip), %r11\n\tjmp thunk",
        "syscall": "leaq 8(%rsp), %rsi\n\tmovl $1, %eax\n\tmovl $1, %edi\n\tmovl $8, %edx\n\tsyscall\n\t"
                   "movl $0, %esi\n\tmovl $0, %edx\n\tmovl $0, %edi\n\tret",
        "ret_slot": "movq fp(%rip), %rax\n\tmovq %rax, (%rsp)\n\tret",
        "callers_ret_slot": "call over\n\tret",           # `over` replaces this function's return address
        "plain": "movq %rdi, %rax\n\tret",
    },
    "aarch64-elf": {
        "ret_x16": "adrp x16, fp\n\tldr x16, [x16, :lo12:fp]\n\tret x16",
        "lr_moved": "adrp x30, fp\n\tldr x30, [x30, :lo12:fp]\n\tret",
        "svc": "mov x1, sp\n\tmov x0, #1\n\tmov x2, #8\n\tmov x8, #64\n\tsvc #0\n\tmov x1, #0\n\tret",
        "plain": "mov x0, x1\n\tret",
    },
}
THUNK = ('__attribute__((naked)) void thunk(void) { __asm__("call 2f\\n1:\\tpause\\n\\tlfence\\n\\tjmp 1b\\n'
         '2:\\tmov %r11, (%rsp)\\n\\tret"); }\n'
         '__attribute__((naked)) void over(void) { __asm__("movq fp(%rip), %rax\\n\\tmovq %rax, 8(%rsp)\\n\\tret"); }\n')


def _naked(target):
    src = "void *fp;\n" + (THUNK if target.startswith("x86") else "")
    for n, a in NAKED[target].items():
        body = a.replace("\n", "\\n").replace("\t", "\\t")
        src += f'__attribute__((naked)) long {n}(long a, long b) {{ __asm__("{body}"); }}\n'
    return src


@pytest.mark.parametrize("target,name", [(t, n) for t in NAKED for n in NAKED[t]])
def test_returns_elsewhere_and_system_calls_are_refused(target, name):
    img = original(_naked(target), target)
    assert stackreads.reads_no_incoming_stack(img, img.symbols[name]) == (name == "plain")


def test_a_callee_that_jumps_by_return_to_a_stack_argument_reader_keeps_the_slots_compared():
    """g `returns` to h (push; ret), and h reads the 7th argument: the rewrite that drops it was PROVEN_ASSUMING
    (re-review of 655d44c)."""
    regs = "long a0, long a1, long a2, long a3, long a4, long a5"
    orig = (f"__attribute__((noinline)) long h({regs}, long s) {{ return a0 + s; }}\n"
            "long (*fp)() = (long (*)())h;\n"
            f"__attribute__((naked, noinline)) long g({regs}, long s) {{ __asm__(\"pushq fp(%rip)\\n\\tret\"); }}\n"
            "long f(long x, long y) { return g(x, x, x, x, x, x, y * 5) + 1; }\n")
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g(x, x, x, x, x, x) + 1; }}\n"
    img = original(orig, "x86_64-elf")
    assert not stackreads.reads_no_incoming_stack(img, img.symbols["g"])
    rep, _ = check("x86_64-elf", orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)


# Review round 3 of 905c460: the stack pointer rebuilt by a search of comparisons and branches (or cmov / csel)
# into a register the rule doesn't track, then a read of the 7th argument through it.
SEARCH = {
    "x86_64-elf": {
        "search_jb": "xorl %eax, %eax\n\tmovabsq $0x800000000000, %rdx\n1:\n\tmovq %rax, %rcx\n\taddq %rdx, %rcx\n\t"
                     "cmpq %rcx, %rsp\n\tjb 2f\n\tmovq %rcx, %rax\n2:\n\tshrq %rdx\n\tjnz 1b\n\t"
                     "movq 8(%rax), %rax\n\taddq %rdi, %rax\n\tret",
        "search_cmov": "xorl %eax, %eax\n\tmovabsq $0x800000000000, %rdx\n1:\n\tmovq %rax, %rcx\n\taddq %rdx, %rcx\n\t"
                       "cmpq %rcx, %rsp\n\tcmovaeq %rcx, %rax\n\tshrq %rdx\n\tjnz 1b\n\t"
                       "movq 8(%rax), %rax\n\taddq %rdi, %rax\n\tret",
    },
    "aarch64-elf": {
        "search_csel": "mov x9, #0\n\tmov x10, #0x800000000000\n1:\n\tadd x11, x9, x10\n\tmov x12, sp\n\t"
                       "cmp x12, x11\n\tcsel x9, x11, x9, hs\n\tlsr x10, x10, #1\n\tcbnz x10, 1b\n\t"
                       "mov x12, #0\n\tcmp x0, x0\n\tldr x0, [x9]\n\tret",
        "search_b": "mov x9, #0\n\tmov x10, #0x800000000000\n1:\n\tadd x11, x9, x10\n\tmov x12, sp\n\t"
                    "cmp x12, x11\n\tb.lo 2f\n\tmov x9, x11\n2:\n\tlsr x10, x10, #1\n\tcbnz x10, 1b\n\t"
                    "mov x12, #0\n\tcmp x0, x0\n\tldr x0, [x9]\n\tret",
    },
}


@pytest.mark.parametrize("target,name", [(t, n) for t in SEARCH for n in SEARCH[t]])
def test_a_stack_pointer_rebuilt_by_comparisons_is_refused(target, name):
    src = ""
    for n, a in SEARCH[target].items():
        body = a.replace("\n", "\\n").replace("\t", "\\t")
        src += f'__attribute__((naked)) long {n}(long a, long b) {{ __asm__("{body}"); }}\n'
    img = original(src, target)
    assert not stackreads.reads_no_incoming_stack(img, img.symbols[name])


def test_a_callee_that_rebuilds_the_stack_pointer_by_comparisons_keeps_the_slots_compared():
    regs = "long a0, long a1, long a2, long a3, long a4, long a5"
    body = SEARCH["x86_64-elf"]["search_jb"].replace("\n", "\\n").replace("\t", "\\t")
    orig = (f'__attribute__((naked, noinline)) long g({regs}, long s) {{ __asm__("{body}"); }}\n'
            "long f(long x, long y) { return g(x, x, x, x, x, x, y * 5) + 1; }\n")
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g(x, x, x, x, x, x) + 1; }}\n"
    img = original(orig, "x86_64-elf")
    assert not stackreads.reads_no_incoming_stack(img, img.symbols["g"])
    rep, _ = check("x86_64-elf", orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)


# The status flags: an instruction that moves the stack pointer sets them from it (an epilogue's add $8, %rsp before
# its ret), so flags at a return are no escape; but flags carry its bits to a branch, so flags a function did not set
# itself (left by a callee, or by its caller at entry) count as derived from the stack pointer.
FLAGS = {
    "x86_64-elf": {
        "fl_epilogue": (True, "subq $8, %rsp\n\taddq $8, %rsp\n\tret"),
        "fl_cmp": (True, "leaq 8(%rsp), %r8\n\tcmpq %rcx, %r8\n\tmovq $0, %r8\n\tret"),
        "fl_search_ret": (False, "xorl %eax, %eax\n\tmovabsq $0x800000000000, %rdx\n1:\n\tmovq %rax, %rcx\n\t"
                                 "addq %rdx, %rcx\n\tcall fl_cmp\n\tjb 2f\n\tmovq %rcx, %rax\n2:\n\tshrq %rdx\n\t"
                                 "jnz 1b\n\tmovq 8(%rax), %rax\n\taddq %rdi, %rax\n\tret"),
        "fl_bit": (False, "jb 1f\n\tmovq $0, %r8\n\tret\n1:\n\tmovq $1, %r8\n\tret"),
        "fl_search_entry": (False, "xorl %eax, %eax\n\tmovabsq $0x800000000000, %rdx\n1:\n\tmovq %rax, %rcx\n\t"
                                   "addq %rdx, %rcx\n\tcmpq %rcx, %rsp\n\tcall fl_bit\n\ttestq %r8, %r8\n\tjz 2f\n\t"
                                   "movq %rcx, %rax\n2:\n\tshrq %rdx\n\tjnz 1b\n\tmovq 8(%rax), %rax\n\t"
                                   "addq %rdi, %rax\n\tret"),
    },
    "aarch64-elf": {
        "fl_epilogue": (True, "mov x9, sp\n\tcmp x9, #16\n\tmov x9, #0\n\tret"),
        "fl_bit": (False, "b.lo 1f\n\tmov x0, #0\n\tret\n1:\n\tmov x0, #1\n\tret"),
    },
}


@pytest.mark.parametrize("target,name", [(t, n) for t in FLAGS for n in FLAGS[t]])
def test_flags_from_the_stack_pointer(target, name):
    src = ""
    for n, (_, a) in FLAGS[target].items():
        body = a.replace("\n", "\\n").replace("\t", "\\t")
        src += f'__attribute__((naked)) long {n}(long a, long b) {{ __asm__("{body}"); }}\n'
    img = original(src, target)
    assert stackreads.reads_no_incoming_stack(img, img.symbols[name]) is FLAGS[target][name][0]


def test_a_callee_that_rebuilds_the_stack_pointer_from_a_callees_flags_keeps_the_slots_compared():
    regs = "long a0, long a1, long a2, long a3, long a4, long a5"
    cmp_ = FLAGS["x86_64-elf"]["fl_cmp"][1].replace("\n", "\\n").replace("\t", "\\t")
    body = FLAGS["x86_64-elf"]["fl_search_ret"][1].replace("\n", "\\n").replace("\t", "\\t")
    orig = (f'__attribute__((naked, noinline)) long fl_cmp(void) {{ __asm__("{cmp_}"); }}\n'
            f'__attribute__((naked, noinline)) long g({regs}, long s) {{ __asm__("{body.replace("fl_search_ret", "g")}"); }}\n'
            "long f(long x, long y) { return g(x, x, x, x, x, x, y * 5) + 1; }\n")
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g(x, x, x, x, x, x) + 1; }}\n"
    img = original(orig, "x86_64-elf")
    assert stackreads.reads_no_incoming_stack(img, img.symbols["fl_cmp"])
    assert not stackreads.reads_no_incoming_stack(img, img.symbols["g"])
    rep, _ = check("x86_64-elf", orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)


# Status bits the decoding leaves out: a floating-point conversion sets x86 MXCSR's inexact flag (arm64: FPSR's IXC)
# when the integer doesn't fit the mantissa; code reads the flag back as a plain number, one bit of the stack pointer
# per conversion, and rebuilds the address (review round 4; the x86 loop returned the 7th argument natively).
HIDDEN = {
    "x86_64-elf": {
        "fp_mxcsr": "movq %rsp, %rcx\n\txorl %eax, %eax\n\tmovl $64, %r10d\n\tmovl $0x1f80, -16(%rsp)\n1:\n\t"
                    "movl %ecx, %edx\n\tandl $1, %edx\n\torl $0x40000000, %edx\n\tldmxcsr -16(%rsp)\n\t"
                    "cvtsi2ssl %edx, %xmm0\n\tstmxcsr -8(%rsp)\n\tmovl -8(%rsp), %r9d\n\tshrl $5, %r9d\n\t"
                    "andl $1, %r9d\n\tshrq $1, %rax\n\tshlq $63, %r9\n\torq %r9, %rax\n\tshrq $1, %rcx\n\t"
                    "subl $1, %r10d\n\tjnz 1b\n\tmovq $0, %rcx\n\tmovq $0, %rdx\n\tmovaps %xmm1, %xmm0\n\t"
                    "movq 8(%rax), %rax\n\taddq %rdi, %rax\n\tret",
        "div": "movq %rsp, %rcx\n\tmovq $1, %rax\n\txorl %edx, %edx\n\tdivq %rcx\n\tmovq $0, %rcx\n\t"
               "movq $0, %rax\n\tmovq $0, %rdx\n\tret",
    },
    "aarch64-elf": {
        "fp_fpsr": "mov x10, #0\n\tmov x12, #64\n\tmov x11, sp\n1:\n\tand x13, x11, #1\n\torr x13, x13, #0x40000000\n\t"
                   "msr fpsr, xzr\n\tscvtf s0, x13\n\tmrs x14, fpsr\n\tubfx x14, x14, #4, #1\n\t"
                   "orr x10, x14, x10, lsl #1\n\tlsr x11, x11, #1\n\tsubs x12, x12, #1\n\tb.ne 1b\n\t"
                   "mov x11, #0\n\tmov x13, #0\n\tmovi v0.2d, #0\n\tldr x0, [x10]\n\tret",
    },
}


@pytest.mark.parametrize("target,name", [(t, n) for t in HIDDEN for n in HIDDEN[t]])
def test_operations_with_effects_the_decoding_leaves_out_are_refused(target, name):
    src = ""
    for n, a in HIDDEN[target].items():
        body = a.replace("\n", "\\n").replace("\t", "\\t")
        src += f'__attribute__((naked)) long {n}(long a, long b) {{ __asm__("{body}"); }}\n'
    img = original(src, target)
    assert not stackreads.reads_no_incoming_stack(img, img.symbols[name])


def test_a_callee_that_rebuilds_the_stack_pointer_from_the_fp_status_keeps_the_slots_compared():
    regs = "long a0, long a1, long a2, long a3, long a4, long a5"
    body = HIDDEN["x86_64-elf"]["fp_mxcsr"].replace("\n", "\\n").replace("\t", "\\t")
    orig = (f'__attribute__((naked, noinline)) long g({regs}, long s) {{ __asm__("{body}"); }}\n'
            "long f(long x, long y) { return g(x, x, x, x, x, x, y * 5) + 1; }\n")
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g(x, x, x, x, x, x) + 1; }}\n"
    rep, _ = check("x86_64-elf", orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)


# Processor state the decoding doesn't model in full (review round 5): arm64 `mrs xN, nzcv` reads the flags through
# a register of its own, unconnected to NG/ZR/CY/OV; an x87 load records its address (a stack address) as the data
# pointer, which fnstenv stores to memory; fxsave stores such state through an opaque operation; `msr nzcv` sets the
# flags from a register. Each lets a callee rebuild its stack pointer unseen, so each refuses.
STATE = {
    "x86_64-elf": {
        "x87_fdp": "fnclex\n\tmovw $0x037e, -4(%rsp)\n\tfldcw -4(%rsp)\n\tmovl $0x7fa00000, -8(%rsp)\n\t"
                   "flds -8(%rsp)\n\tfnstenv -48(%rsp)\n\tfnclex\n\tfninit\n\tmovl -28(%rsp), %eax\n\t"
                   "movq %fs:0, %rdx\n\tshrq $32, %rdx\n\tshlq $32, %rdx\n\torq %rdx, %rax\n\tmovq $0, %rdx\n\t"
                   "movq 16(%rax), %rax\n\taddq %rdi, %rax\n\tret",
        "fxsave": "flds -8(%rsp)\n\tfxsave fxbuf(%rip)\n\tfstp %st(0)\n\tret",
    },
    "aarch64-elf": {
        "mrs_nzcv": "mov x9, #0\n\tmov x10, #0x800000000000\n1:\n\tadd x11, x9, x10\n\tmov x12, sp\n\t"
                    "cmp x12, x11\n\tmrs x13, nzcv\n\ttbz x13, #29, 2f\n\tmov x9, x11\n2:\n\tlsr x10, x10, #1\n\t"
                    "cbnz x10, 1b\n\tmov x12, #0\n\tcmp x0, x0\n\tldr x13, [x9]\n\tadd x0, x0, x13\n\tret",
        "msr_nzcv": "cmp x0, x0\n\tmov x9, sp\n\tmsr nzcv, x9\n\tmov x9, #0\n\tb.eq 1f\n1:\n\tmov x10, #0\n\t"
                    "msr nzcv, x10\n\tret",
    },
}


@pytest.mark.parametrize("target,name", [(t, n) for t in STATE for n in STATE[t]])
def test_processor_state_the_decoding_leaves_out_is_refused(target, name):
    src = "char fxbuf[512] __attribute__((aligned(16)));\n"
    for n, a in STATE[target].items():
        body = a.replace("\n", "\\n").replace("\t", "\\t")
        src += f'__attribute__((naked)) long {n}(long a, long b) {{ __asm__("{body}"); }}\n'
    img = original(src, target)
    assert not stackreads.reads_no_incoming_stack(img, img.symbols[name])


def test_a_callee_that_rebuilds_the_stack_pointer_from_nzcv_keeps_the_slots_compared():
    regs = "long a0, long a1, long a2, long a3, long a4, long a5, long a6, long a7"
    body = STATE["aarch64-elf"]["mrs_nzcv"].replace("\n", "\\n").replace("\t", "\\t")
    orig = (f'__attribute__((naked, noinline)) long g({regs}, long s) {{ __asm__("{body}"); }}\n'
            "long f(long x, long y) { return g(x, x, x, x, x, x, x, x, y * 5) + 1; }\n")
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g(x, x, x, x, x, x, x, x) + 1; }}\n"
    rep, _ = check("aarch64-elf", orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)


# Flags the decoding leaves unwritten where the hardware sets them (review round 6): x86 `mul` writes CF and OF in
# the decoding, but Intel cores also set SF from the result (documented as undefined), so a `jns` after it carried
# one bit of the stack pointer per step; the original read the 7th argument natively.
MUL_SF = ("movq %rsp, %rcx\n\txorl %r8d, %r8d\n\tmovl $1, %r10d\n\tmovl $64, %r11d\n1:\n\tmovq %rcx, %rax\n\t"
          "shlq $63, %rax\n\tmovl $1, %r9d\n\ttestl %r11d, %r11d\n\tmulq %r9\n\tjns 2f\n\torq %r10, %r8\n2:\n\t"
          "shrq $1, %rcx\n\taddq %r10, %r10\n\tsubl $1, %r11d\n\tjnz 1b\n\tmovq $0, %rcx\n\tmovq $0, %rdx\n\t"
          "movq 8(%r8), %rax\n\taddq %rdi, %rax\n\tret")


def test_flags_an_instruction_leaves_unwritten_count_as_derived():
    body = MUL_SF.replace("\n", "\\n").replace("\t", "\\t")
    img = original(f'__attribute__((naked)) long g(long a) {{ __asm__("{body}"); }}\n', "x86_64-elf")
    assert not stackreads.reads_no_incoming_stack(img, img.symbols["g"])


# sar by more than 1 leaves OF undefined; the decoding writes it as a constant, so it looked independent of the value.
# Intel cores clear it, but a core may compute it from the operand: every flag of such an instruction counts as derived.
SAR_OF = MUL_SF.replace("movl $1, %r9d\n\ttestl %r11d, %r11d\n\tmulq %r9\n\tjns 2f",
                        "testl %r11d, %r11d\n\tsarq $5, %rax\n\tjno 2f")


def test_flags_an_instruction_writes_as_constants_count_as_derived():
    assert "sarq" in SAR_OF
    body = SAR_OF.replace("\n", "\\n").replace("\t", "\\t")
    img = original(f'__attribute__((naked)) long g(long a) {{ __asm__("{body}"); }}\n', "x86_64-elf")
    assert not stackreads.reads_no_incoming_stack(img, img.symbols["g"])


def test_a_callee_that_rebuilds_the_stack_pointer_from_muls_sign_flag_keeps_the_slots_compared():
    regs = "long a0, long a1, long a2, long a3, long a4, long a5"
    body = MUL_SF.replace("\n", "\\n").replace("\t", "\\t")
    orig = (f'__attribute__((naked, noinline)) long g({regs}, long s) {{ __asm__("{body}"); }}\n'
            "long f(long x, long y) { return g(x, x, x, x, x, x, y * 5) + 1; }\n")
    rec = f"long g({regs});\nlong f(long x, long y) {{ return g(x, x, x, x, x, x) + 1; }}\n"
    rep, _ = check("x86_64-elf", orig, rec, "long f(long x, long y)", callees={"g": f"long g({regs})"})
    assert rep.verdict not in pipeline.CERTIFIED and rep.verdict != pipeline.TESTED, (rep.verdict, rep.prover)
