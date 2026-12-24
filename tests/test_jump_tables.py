"""Jump tables and jumps through pointers (symex.Executor._indirect).

The enumeration of a jump's targets gets the read-only data facts only as its models need them, and a jump
that is a tail call through a function pointer is not enumerated at all (assumption A12). Both shortcuts must
never lose a target, so every shape here comes with a version that differs somewhere and must NOT be PROVEN.
"""

from __future__ import annotations

import pypcode
import pytest
import z3

from drdoom import equiv, symex
from drdoom.arch import X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove

TARGETS = ["x86_64-elf", "aarch64-elf"]
targets = pytest.mark.parametrize("target", TARGETS)


def indirect_jumps(orig, func="f") -> int:
    """How many jumps through a register or memory the original's `func` has."""
    addr, code = orig.function_bytes(func)
    p = symex.Program(orig.arch, code, addr)
    n, at = 0, addr
    while at < addr + len(code):
        insn = p.insn(at)
        n += any(op.opcode == pypcode.OpCode.BRANCHIND for op in insn.ops)
        at += insn.length
    return n


def switch(body: list[str], index: str = "x", head: str = "int f(unsigned x, int a)",
           default: str = "return 0;") -> str:
    cases = " ".join(f"case {i}: {s}" for i, s in enumerate(body))
    return f"{head} {{ switch ({index}) {{ {cases} default: {default} }} }}\n"


# Different enough that the compiler keeps a jump table and doesn't turn the switch into a table of values.
OPS = ["return a + 1;", "return a * 3;", "return a - 7;", "return a ^ 5;",
       "return a << 2;", "return a >> 1;", "return ~a;", "return a * a;"]
# AArch64 clang builds a jump table only from 13 cases up.
OPS += ["return a - (a << 3);", "return a & 0x55;", "return a | 9;", "return a * 11 + 2;",
        "return (a >> 3) ^ a;", "return a + (a << 5);", "return -a;", "return a * 100;"]


def replaced(ops: list[str], i: int, s: str) -> list[str]:
    return ops[:i] + [s] + ops[i + 1:]


# ------------------------------------------------------------------ bounded index

@targets
def test_bounded_switch_is_proven(target):
    orig = original(switch(OPS), target)
    assert indirect_jumps(orig) == 1
    r = prove(orig, "f", switch(OPS), S(4, [4, 4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@targets
@pytest.mark.parametrize("entry", [0, 15])
def test_bounded_switch_with_one_entry_changed_is_not_proven(target, entry):
    orig = original(switch(OPS), target)
    r = prove(orig, "f", switch(replaced(OPS, entry, "return a + 100;")), S(4, [4, 4]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# The index is biased: a negative x reaches the first entries, through a wrap-around that looks out of range.
NEG = "int f(int x, int a) { switch (x) { %s default: return 0; } }\n"


def neg(ops):
    return NEG % " ".join(f"case {i - 3}: {s}" for i, s in enumerate(ops))


@targets
def test_entry_reached_by_a_negative_index(target):
    orig = original(neg(OPS), target)
    assert indirect_jumps(orig) == 1
    r = prove(orig, "f", neg(OPS), S(4, [4, 4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    r = prove(orig, "f", neg(replaced(OPS, 0, "return a + 2;")), S(4, [4, 4]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# The original switches on the low 32 bits of a 64-bit argument: x = 2**32 + 2 takes case 2.
@targets
def test_entry_reached_by_an_index_past_32_bits(target):
    a = switch(OPS, index="(unsigned)x", head="int f(unsigned long x, int a)")
    orig = original(a, target)
    assert indirect_jumps(orig) == 1
    r = prove(orig, "f", a, S(4, [8, 4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    # Same table, but 64-bit values past it go to the default: differs only for such an x.
    b = switch(OPS, index="x > 15 ? 16u : (unsigned)x", head="int f(unsigned long x, int a)")
    r = prove(orig, "f", b, S(4, [8, 4]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# ------------------------------------------------------------------ unbounded index

@targets
def test_unchecked_index_is_never_proven_against_a_checked_one(target):
    """`default: __builtin_unreachable()` drops the bounds check: on hardware any x jumps through whatever
    lies past the table. The enumeration must not stop at the table's end."""
    a = switch(OPS, default="__builtin_unreachable();")
    orig = original(a, target)
    assert indirect_jumps(orig) == 1
    r = prove(orig, "f", switch(OPS), S(4, [4, 4]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


# ------------------------------------------------------------------ a table in a section of its own

FNS = """__attribute__((noinline)) long g0(long a) { return a + 1; }
__attribute__((noinline)) long g1(long a) { return a * 3; }
__attribute__((noinline)) long g2(long a) { return a - 7; }
__attribute__((noinline)) long g3(long a) { return a ^ 5; }
typedef long (*fn)(long);
"""
DECL = "long g0(long); long g1(long); long g2(long); long g3(long);\ntypedef long (*fn)(long);\n"
NAMES = ["g0", "g1", "g2", "g3"]
SECTION = '__attribute__((section(".my_table"))) const fn table[4] = {g0, g1, g2, g3};\n'
FA = FNS + SECTION + "long f(long i, long a) { return table[i & 3](a); }\n"
FB = DECL + "extern const fn table[4];\nlong f(long i, long a) { fn p = table[i & 3]; return p(a); }\n"


def pointer_table(target, rec, orig_src=FA, pins=("g0", "g1", "g2", "g3", "table")):
    orig = original(orig_src, target)
    assert indirect_jumps(orig) >= 1
    sigs = {orig.symbols[n]: S(8, [8]) for n in NAMES}
    return prove(orig, "f", rec, S(8, [8, 8]), sigs, list(pins))


@targets
def test_table_in_another_section(target):
    r = pointer_table(target, FB)
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@targets
def test_table_in_another_section_wrong_index(target):
    """Differs for one index in four (i & 3 == 3), so the last entry must have been enumerated."""
    bad = FB.replace("table[i & 3]", "table[(i & 3) == 3 ? 2 : (i & 3)]")
    r = pointer_table(target, bad)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@targets
def test_table_mask_that_reaches_past_the_table(target):
    """The original masks with 7 over a 4-entry table: indexes 4..7 read what lies after it."""
    a = FA.replace("table[i & 3]", "table[i & 7]")
    r = pointer_table(target, FB, orig_src=a)
    assert r.verdict != PROVEN, (r.verdict, r.reason)


# ------------------------------------------------------------------ two tables

# One table on each side of a branch (one after the other would multiply the paths).
def two(first: list[str], second: list[str]) -> str:
    def cases(ops):
        return " ".join(f"case {i}: {s}" for i, s in enumerate(ops))
    return ("int f(unsigned x, unsigned which, int a) {\n"
            f" if (which & 1) {{ switch (x) {{ {cases(first)} default: return 1; }} }}\n"
            f" a += 3; switch (x) {{ {cases(second)} default: return 2; }} }}\n")


@targets
def test_two_tables(target):
    ops = OPS[:14]
    a = two(ops, ops[::-1])
    orig = original(a, target)
    assert indirect_jumps(orig) == 2
    r = prove(orig, "f", a, S(4, [4, 4, 4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    bad = two(ops, replaced(ops[::-1], 13, "return a + 9;"))
    r = prove(orig, "f", bad, S(4, [4, 4, 4]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# ------------------------------------------------------------------ tables of relative offsets

# x86-64 as GCC and clang write it for position-independent code. (The arm64 tables of the tests above are
# relative too: adr + ldrb/ldrh/ldrsw + add + br.)
REL = """__asm__(
 ".text\\n.globl f\\n.type f,@function\\nf:\\n"
 " movl %edi, %eax\\n cmpl $3, %eax\\n ja 9f\\n"
 " leaq 8f(%rip), %rcx\\n movslq (%rcx,%rax,4), %rax\\n addq %rcx, %rax\\n jmpq *%rax\\n"
 "1: leal 1(%rsi), %eax\\n ret\\n"
 "2: leal (%rsi,%rsi,2), %eax\\n ret\\n"
 "3: leal -7(%rsi), %eax\\n ret\\n"
 "4: movl %esi, %eax\\n xorl $5, %eax\\n ret\\n"
 "9: xorl %eax, %eax\\n ret\\n"
 ".size f, .-f\\n"
 ".section .rodata\\n.p2align 2\\n8: .long 1b-8b, 2b-8b, 3b-8b, 4b-8b\\n.text\\n");
"""


def test_relative_offset_table_x86():
    orig = original(REL, "x86_64-elf")
    assert indirect_jumps(orig) == 1
    r = prove(orig, "f", switch(OPS[:4]), S(4, [4, 4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    r = prove(orig, "f", switch(replaced(OPS[:4], 3, "return a ^ 4;")), S(4, [4, 4]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


def test_arm64_table_is_relative():
    orig = original(switch(OPS), "aarch64-elf")
    addr, code = orig.function_bytes("f")
    p = symex.Program(orig.arch, code, addr)
    text = [p.disasm(a).split()[0].lower() for a in range(addr, addr + len(code), 4)]
    assert "br" in text and {"ldrb", "ldrh", "ldrsw"} & set(text) and "adr" in text, text


# ------------------------------------------------------------------ tail calls through a pointer (A12)

OPS_T = "typedef long (*cb)(long);\nstruct S { struct S *in; cb a; cb b; };\n"
ASSERTS = ("#include <stddef.h>\n_Static_assert(offsetof(struct S, in) == 0, \"in\");\n"
           "_Static_assert(offsetof(struct S, a) == 8, \"a\");\n_Static_assert(offsetof(struct S, b) == 16, \"b\");\n")


@targets
def test_pointer_tail_call_is_proven(target):
    a = OPS_T + "long f(struct S *s, long x) { return s->in->a(x); }\n"
    orig = original(a, target)
    assert indirect_jumps(orig) == 1
    good = OPS_T + ASSERTS + "long f(struct S *s, long x) { struct S *i = s->in; cb g = i->a; return g(x); }\n"
    r = prove(orig, "f", good, S(8, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    bad = OPS_T + ASSERTS + "long f(struct S *s, long x) { return s->in->b(x); }\n"
    r = prove(orig, "f", bad, S(8, [8, 8]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@targets
def test_pointer_tail_call_with_a_float_argument_is_not_proven(target):
    """The prover compares no vector registers, so a jump that sets one up is not taken as a tail call."""
    t = "struct S { void (*a)(double); };\n"
    a = t + "void f(struct S *s) { s->a(1.5); }\n"
    orig = original(a, target)
    b = t.replace("void (*a)(double)", "void (*a)(void)") + (
        "#include <stddef.h>\n_Static_assert(offsetof(struct S, a) == 0, \"a\");\n"
        "void f(struct S *s) { s->a(); }\n")
    r = prove(orig, "f", b, S(0, [8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def run_original(src, target):
    orig = original(src, target)
    addr, code = orig.function_bytes("f")
    inputs = symex.Inputs(orig.arch, orig.rodata)
    ex = symex.Executor(symex.Program(orig.arch, code, addr), inputs, "A",
                        assume=equiv.assumptions(orig.arch, inputs))
    return orig, ex


@targets
def test_computed_goto_through_a_callers_table_is_not_a_call(target):
    """`goto *t[i]` with the table in the caller's memory looks like a call through a pointer (a plain load,
    stack untouched). Its labels are code only an indirect jump reaches, so it is enumerated instead."""
    src = ("void sink(void *, void *);\n__attribute__((noinline)) void sink(void *a, void *b) "
           "{ __asm__ volatile(\"\" :: \"r\"(a), \"r\"(b) : \"memory\"); }\n"
           "long f(void **t, long i) { if (i == 77) { sink(&&one, &&two); return 0; }\n"
           " goto *t[i & 1];\n one: return i + 1;\n two: return i * 3; }\n")
    _, ex = run_original(src, target)
    with pytest.raises(symex.Unsupported, match="unbounded indirect jump"):
        ex.run()


@targets
def test_pointer_from_a_read_only_table_is_enumerated(target):
    """A dispatch table is read at a fixed read-only address: its targets are enumerated, not left symbolic."""
    orig, ex = run_original(FA, target)
    paths = ex.run()
    assert {p.events[-1].target.as_long() for p in paths} == {orig.symbols[n] for n in NAMES}


# ------------------------------------------------------------------ the facts themselves

def test_read_only_facts_are_the_terms_z3py_builds():
    """symex._byte_facts goes through the C API; it must build exactly the terms the wrapper would."""
    rodata = [(0x200000, bytes(range(256))), (0x7FFF_0000, b"ab")]
    inputs = symex.Inputs(X86_64, rodata)
    plain = [z3.Select(inputs.mem0_raw, z3.BitVecVal(a + i, 64)) == z3.BitVecVal(b, 8)
             for a, d in rodata for i, b in enumerate(d)]
    assert len(inputs.facts) == len(plain) and all(x.eq(y) for x, y in zip(inputs.facts, plain))
    assert inputs.rodata_fact(0x200005, 5).eq(plain[5])
    norm = equiv.normalise(plain)
    assert norm is not None and all(x.eq(y) for x, y in zip(norm, plain)), "equiv skips the normaliser for these"
