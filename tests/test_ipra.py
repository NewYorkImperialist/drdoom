"""Registers a callee may leave unchanged across a call (item 0 of the prover-holes follow-up).

Compilers that allocate registers across functions (GCC's -fipa-ra, on by default at -O2) keep live values in
caller-saved registers across a direct call to a callee they know doesn't touch them. The model said such a
register holds the callee's junk (or, for the result register, the callee's result), so:

  * "clobber": the original keeps x = a*3 in RCX / x3 across g() and passes it to hp, which has no known
    signature. Part B left a register an earlier call left untouched out of the comparison with no label, so
    a rewrite passing a*4 was PROVEN plain (on hardware: hp(.., 3a) vs hp(.., 4a)). Now the register is
    compared by what it held before the calls it stayed untouched across, and only a difference there is left
    out, with the label "clobber".
  * "result": the original keeps x = a*3 in RAX / x0 across a void g() and passes it on. If g's declaration
    (or Ghidra's guess) says g returns a value, a rewrite passing g's "result" on was PROVEN plain, because
    the model gives both versions the same result there. Now a proof whose paths use a direct callee's result
    is labelled "result" when the two versions held different values in that register before the call.

A register both versions set alike before the call needs no label.

At a tail call the "clobber" case is refused instead (review-borrow-f B4, commit 2ea9bda): an argument register
holding what an earlier call left there is a leftover for the tail-target check (borrow_ni), so a target with no
known signature that reads it (hp reads RCX / x3 as its 4th parameter) is no C function of what the tail call
compares. The check can't tell a value kept across g (-fipa-ra: equal, or labelled) from real junk g wrote
there (review-borrow-f r1b: plain PROVEN, wrong on hardware), so it refuses both. The labelling tests use a
plain call to hp; the tail-call shape is kept as a refusal test. (In the pipeline a tail target always has a
signature from the C's call site, and then its declared arguments are compared outright.)
"""

from __future__ import annotations

import pytest

from drdoom.equiv import PROVEN, UNSUPPORTED
from drdoom.symex import Signature as S
from tests import realrun
from tests.helpers import _pair, original, prove

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

TARGETS = ["x86_64-elf", "aarch64-elf"]
targets = pytest.mark.parametrize("target", TARGETS)

CALLEES = """
__attribute__((noinline)) void g(void) { __asm__ volatile("" ::: "memory"); }
__attribute__((noinline)) long hp(long a, long b, long c, long d) {
    __asm__ volatile("" ::: "memory"); return d * 5 + a + 1; }
__attribute__((noinline)) long hq(long x) { __asm__ volatile("" ::: "memory"); return x * 5 + 1; }
"""


def asm(body_x86: str, body_a64: str) -> dict[str, str]:
    def wrap(lines, ty):
        text = "".join(f'        "  {ln}\\n"\n' for ln in lines)
        return f'__asm__(".text\\n.globl f\\n.type f,{ty}\\nf:\\n"\n{text}        ".size f, .-f\\n");\n'
    return {"x86_64-elf": wrap(body_x86, "@function"), "aarch64-elf": wrap(body_a64, "%function")}


# What GCC -O2 -fipa-ra can emit for `long x = a * 3; g(); return hp(0, 0, 0, x);` when it knows g leaves RCX
# / x3 alone (hp tail-called).
KEEP_ARG = asm(["push %rbx", "lea (%rdi,%rdi,2), %rcx", "call g", "xor %edi, %edi", "xor %esi, %esi",
                "xor %edx, %edx", "pop %rbx", "jmp hp"],
               ["stp x29, x30, [sp, #-16]!", "mov x29, sp", "add x3, x0, x0, lsl #1", "bl g", "mov x0, #0",
                "mov x1, #0", "mov x2, #0", "ldp x29, x30, [sp], #16", "b hp"])
REC_ARG = "void g(void); long hp(long, long, long, long);\n" \
          "long f(long a) {{ long x = a * {k}; g(); return hp(0, 0, 0, x); }}\n"

# The same with hp called, not tail-called (`return hp(0, 0, 0, x) + 1;`), so hp is an ordinary call.
KEEP_ARG_CALL = asm(["push %rbx", "lea (%rdi,%rdi,2), %rcx", "call g", "xor %edi, %edi", "xor %esi, %esi",
                     "xor %edx, %edx", "call hp", "add $1, %rax", "pop %rbx", "ret"],
                    ["stp x29, x30, [sp, #-16]!", "mov x29, sp", "add x3, x0, x0, lsl #1", "bl g", "mov x0, #0",
                     "mov x1, #0", "mov x2, #0", "bl hp", "add x0, x0, #1", "ldp x29, x30, [sp], #16", "ret"])
REC_ARG_CALL = "void g(void); long hp(long, long, long, long);\n" \
               "long f(long a) {{ long x = a * {k}; g(); return hp(0, 0, 0, x) + 1; }}\n"

# The same with x kept in the result register across the void g: `long x = a * 3; g(); return hq(x);`.
KEEP_RET = asm(["push %rbx", "lea (%rdi,%rdi,2), %rax", "call g", "mov %rax, %rdi", "pop %rbx", "jmp hq"],
               ["stp x29, x30, [sp, #-16]!", "mov x29, sp", "add x0, x0, x0, lsl #1", "bl g",
                "ldp x29, x30, [sp], #16", "b hq"])
# The rewrite a decompiler suggests when it takes g to return a value: pass g's result on.
REC_RET = "long g(void); long hq(long);\nlong f(long a) { return hq(g()); }\n"


def build(target, orig_asm):
    return original(CALLEES + orig_asm[target], target)


def realdiff(orig, rec_c, callees):
    return realrun.differs(_pair(orig, "f", rec_c, S(8, [8]), {}, callees), 8, 1)


# ------------------------------------------------------------------ an argument register ("clobber")

def run_arg(target, k, tail=False):
    orig = build(target, KEEP_ARG if tail else KEEP_ARG_CALL)
    sigs = {orig.symbols["g"]: S(0, [])}         # hp: pinned, no known signature
    return orig, prove(orig, "f", (REC_ARG if tail else REC_ARG_CALL).format(k=k), S(8, [8]), sigs, ["g", "hp"])


@targets
def test_argument_kept_across_a_call_differs_on_hardware(target):
    """Ground truth: with the real g (which leaves RCX / x3 alone) the a*4 rewrite returns something else."""
    for keep, rec in ((KEEP_ARG, REC_ARG), (KEEP_ARG_CALL, REC_ARG_CALL)):
        orig = build(target, keep)
        assert realdiff(orig, rec.format(k=4), ["g", "hp"]) is not None
        assert realdiff(orig, rec.format(k=3), ["g", "hp"]) is None


@targets
@pytest.mark.parametrize("k", [3, 4])
def test_argument_kept_across_a_call_into_a_tail_call_is_refused(target, k):
    """hp tail-called with no known signature, reading RCX / x3, which holds what call 0 left there: refused
    (review-borrow-f B4; see the module docstring). Until 2ea9bda k=4 was PROVEN with the "clobber" label and
    k=3 plain PROVEN (both right here, since the real g leaves the register alone), but the same check passed
    review-borrow-f's r1b, where g writes the register and the versions differ, as plain PROVEN."""
    _, r = run_arg(target, k, tail=True)
    reg = "RCX" if target.startswith("x86_64") else "x3"
    assert r.verdict == UNSUPPORTED and f"depends on {reg}" in r.reason, (r.verdict, r.reason)


@targets
def test_argument_kept_across_a_call_is_labelled(target):
    _, r = run_arg(target, 4)
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("-fipa-ra" in x and "C calling convention" in x for x in r.relaxed), r.relaxed
    assert any("call 1" in d and "before call 0" in d for d in r.relaxed_detail), r.relaxed_detail


@targets
def test_same_argument_kept_across_a_call_needs_no_label(target):
    """The rewrite passes what the original held in RCX / x3 before g: equal whether or not g preserves it."""
    _, r = run_arg(target, 3)
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ the result register ("result")

def run_ret(target, rec_c, g_sig=S(8, [])):
    orig = build(target, KEEP_RET)
    sigs = {orig.symbols["g"]: g_sig, orig.symbols["hq"]: S(8, [8])}
    return orig, prove(orig, "f", rec_c, S(8, [8]), sigs, ["g", "hq"])


@targets
def test_result_register_kept_across_a_void_call_differs_on_hardware(target):
    orig = build(target, KEEP_RET)
    assert realdiff(orig, REC_RET, ["g", "hq"]) is not None


@targets
def test_result_register_kept_across_a_void_call_is_labelled(target):
    """g declared to return long (wrong: it returns nothing and leaves RAX / x0 alone)."""
    _, r = run_ret(target, REC_RET)
    assert r.verdict != PROVEN or any("-fipa-ra" in x and "result" in x for x in r.relaxed), \
        (r.verdict, r.reason, r.relaxed)


@targets
def test_result_passed_on_by_ordinary_code_needs_no_label(target):
    """Compiled without interprocedural register allocation, and the same in both versions: RAX / x0 before g
    holds the same value in both, so no label."""
    src = "long g(void); long hq(long);\nlong f(long a) { return hq(g() + a); }\n"
    callees = ("long G;\n__attribute__((noinline)) long g(void) { __asm__ volatile(\"\" ::: \"memory\"); return G; }\n"
               "__attribute__((noinline)) long hq(long x) { __asm__ volatile(\"\" ::: \"memory\"); return x * 5; }\n")
    orig = original(callees + src, target)
    sigs = {orig.symbols["g"]: S(8, []), orig.symbols["hq"]: S(8, [8])}
    r = prove(orig, "f", src, S(8, [8]), sigs, ["g", "hq"])
    # hq is tail-called. Since 2ea9bda (review-borrow-f B4) the vector argument registers (and arm64 x8), which
    # hold what g left there and are not compared at the tail call, are leftovers for the check of hq. hq leaves
    # them as they are, so they reach f's caller, and only f's declared integer result says that caller does
    # not read them: the refuter's answer is not exact, and hq is taken under A17, stated. No "result" label.
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert len(r.relaxed) == 1 and "(hq)" in r.relaxed[0] and "assumption A17" in r.relaxed[0], r.relaxed


@targets
def test_result_passed_on_by_ordinary_code_needs_no_label_at_a_call(target):
    """The same with hq called, not tail-called (no tail target to check): no label at all."""
    src = "long g(void); long hq(long);\nlong f(long a) { return hq(g() + a) + 1; }\n"
    callees = ("long G;\n__attribute__((noinline)) long g(void) { __asm__ volatile(\"\" ::: \"memory\"); return G; }\n"
               "__attribute__((noinline)) long hq(long x) { __asm__ volatile(\"\" ::: \"memory\"); return x * 5; }\n")
    orig = original(callees + src, target)
    sigs = {orig.symbols["g"]: S(8, []), orig.symbols["hq"]: S(8, [8])}
    r = prove(orig, "f", src, S(8, [8]), sigs, ["g", "hq"])
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ arm64 x8 (the struct-return pointer)

X8_CALLEES = """
long G;
__attribute__((noinline)) void g(void) { __asm__ volatile("" ::: "memory"); }
__attribute__((noinline)) void mk(long a) { __asm__ volatile("" ::: "memory"); G = a; }
"""


def test_x8_kept_across_a_call_is_labelled():
    """x8 = a + 5 kept across g and read by mk (no known signature): left out only with the label."""
    orig = original(X8_CALLEES + asm([], ["stp x29, x30, [sp, #-32]!", "mov x29, sp", "str x19, [sp, #16]",
                                          "mov x19, x0", "add x8, x0, #5", "bl g", "mov x0, x19", "bl mk",
                                          "mov x0, #0", "ldr x19, [sp, #16]", "ldp x29, x30, [sp], #32",
                                          "ret"])["aarch64-elf"],
                    "aarch64-elf")
    rec = "void g(void); void mk(long);\nlong f(long a) { g(); mk(a); return 0; }\n"
    r = prove(orig, "f", rec, S(8, [8]), {orig.symbols["g"]: S(0, [])}, ["g", "mk"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("-fipa-ra" in x for x in r.relaxed), r.relaxed
    assert any("x8" in d for d in r.relaxed_detail), r.relaxed_detail


def test_x8_at_entry_passed_on_is_labelled():
    """f passes its own x8 on to mk untouched; the rewrite uses x8 for an address. Leaving x8 out trusts f's
    declaration (it returns no struct through x8, so its x8 is junk): labelled "x8"."""
    orig = original(X8_CALLEES + asm([], ["stp x29, x30, [sp, #-16]!", "mov x29, sp", "adrp x9, G",
                                          "ldr x9, [x9, :lo12:G]", "add x0, x9, x0", "bl mk", "mov x0, #0",
                                          "ldp x29, x30, [sp], #16", "ret"])["aarch64-elf"], "aarch64-elf")
    # clang loads G through x8 (adrp x8, G), the original through x9.
    rec = "void mk(long);\nextern long G;\nlong f(long a) { mk(G + a); return 0; }\n"
    r = prove(orig, "f", rec, S(8, [8]), {orig.symbols["mk"]: S(0, [8])}, ["mk", "G"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("x8" in x for x in r.relaxed), r.relaxed
    assert any("at entry" in d for d in r.relaxed_detail), r.relaxed_detail
