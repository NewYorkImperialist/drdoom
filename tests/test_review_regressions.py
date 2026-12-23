"""Regressions from the independent review of the soundness fixes (spike/review/PROVER-REVIEW.md).

W* pairs differ in behaviour and must not be PROVEN; L* pairs are identical C and must stay PROVEN
(a soundness fix that throws away correct proofs is a regression too).
"""

from __future__ import annotations

import pytest

from drdoom import cproto
from drdoom.equiv import PROVEN
from tests.helpers import original, prove

P = cproto.parse_prototype
BOTH = ["x86_64-elf", "aarch64-macho"]
U = "union U { long l; double d; };\n"
OUT = "__attribute__((noinline)) int g(int *p) { int old = *p; *p = 5; return old != 7; }\n"
G8 = "__attribute__((noinline)) long g(long v) { return v * 3; }\n"
NODE = "struct N { struct N *next; long v; };\n"

# name: (orig C, recovered C, prototype of f, {callee: prototype}, pinned names)
WRONG = {
    # R2: a tail call to a callee with a double parameter skipped the float check.
    "W1_tailcall_float_arg": (
        U + "__attribute__((noinline)) long g(double d) { union U u; u.d = d; return u.l * 3; }\n"
            "long f(long x) { union U u; u.l = x; return g(u.d); }\n",
        U + "long g(double d);\nlong f(long x) { union U u; u.l = x + 1; return g(u.d); }\n",
        "long f(long x)", {"g": "long g(double d)"}, ["g"]),
    # R3: a pointer to a local reaches the callee through a global, not an argument.
    "W7_frame_pointer_escapes_via_global": (
        "int *gp;\n__attribute__((noinline)) int g(void) { *gp = 5; return 1; }\n"
        "int f(void) { int x = 0; gp = &x; g(); return x; }\n",
        "extern int *gp;\nint g(void);\nint f(void) { int x = 0; gp = &x; g(); return 0; }\n",
        "int f(void)", {"g": "int g(void)"}, ["g", "gp"]),
    # R8: the frame-pointer check trusted a narrow guessed callee prototype...
    "W10_frame_ptr_under_narrow_callee_sig": (
        OUT + "int f(void) { int x = 0; g(&x); return x; }\n",
        "int g(int *p);\nint f(void) { int x = 0; g(&x); return 0; }\n",
        "int f(void)", {"g": "undefined4 g(undefined4 p)"}, ["g"]),
    # ...or a K&R prototype read as zero arguments.
    "W10b_frame_ptr_under_empty_callee_sig": (
        OUT + "int f(void) { int x = 0; g(&x); return x; }\n",
        "int g(int *p);\nint f(void) { int x = 0; g(&x); return 0; }\n",
        "int f(void)", {"g": "int g()"}, ["g"]),
}

SAME = {
    # L1: a 64-bit call argument loaded from memory was flagged as a possible pointer into the frame.
    "L1_loaded_pointer_arg": (
        G8 + "long f(long *p) { return g(*p) + 1; }\n",
        "long g(long v);\nlong f(long *p) { return g(*p) + 1; }\n",
        "long f(long *p)", {"g": "long g(long v)"}, ["g"]),
    # zlib item 2a: a pointer loaded from memory (strm->state) aimed at the rewrite's own locals gave
    # false counterexamples; it is now assumed not to point into the frame (assumption A6).
    "Z2a_loaded_pointer_into_frame": (
        "int f(int **pp) { int *st = *pp; return st[0]; }\n",
        "int f(int **pp) { volatile char pad[16]; pad[0] = 1; int *st = *pp; return st[0] + pad[0] - 1; }\n",
        "int f(int **pp)", {}, []),
    "L1b_linked_list_next": (
        NODE + "__attribute__((noinline)) long g(struct N *n) { return n ? n->v : 0; }\n"
               "long f(struct N *n) { return g(n->next) + 1; }\n",
        NODE + "long g(struct N *n);\nlong f(struct N *n) { return g(n->next) + 1; }\n",
        "long f(struct N *n)", {"g": "long g(struct N *n)"}, ["g"]),
}


def _prove(target, orig_c, rec_c, proto, callees, pinned):
    orig = original(orig_c, target)
    sigs = {orig.symbols[n]: P(p) for n, p in callees.items()}
    return prove(orig, "f", rec_c, P(proto), sigs, pinned)


@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("name", list(WRONG))
def test_review_wrong_pair_is_not_proven(name, target):
    r = _prove(target, *WRONG[name])
    assert r.verdict != PROVEN, (name, r.verdict, r.reason)


@pytest.mark.parametrize("target", BOTH)
@pytest.mark.parametrize("name", list(SAME))
def test_review_identical_code_stays_proven(name, target):
    r = _prove(target, *SAME[name])
    assert r.verdict == PROVEN, (name, r.verdict, r.reason)


# ----------------------------------------------------------------------------- raw instruction pairs

from drdoom import equiv  # noqa: E402
from drdoom.arch import AARCH64, X86_64  # noqa: E402
from drdoom.symex import Signature as S  # noqa: E402

A64_RET = 0xd65f03c0


def _a64(*words: int) -> bytes:
    return b"".join(w.to_bytes(4, "little") for w in words + (A64_RET,))


def _check(arch, a: bytes, b: bytes, sig):
    return equiv.check(arch, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), sig)


STR_Q0 = 0x3d800000          # str q0, [x0]


@pytest.mark.parametrize("a, b", [
    # uqxtn v0.8b, v1.8h  vs  uqxtn v2.8b, v1.8h; mov v0.d[0], v2.d[0]  (then str q0, [x0])
    ((0x2e214820, STR_Q0), (0x2e214822, 0x6e080440, STR_Q0)),
    # uqsub v0.8b, v1.8b, v2.8b  vs  uqsub v3.8b, ...; mov v0.d[0], v3.d[0]
    ((0x2e222c20, STR_Q0), (0x2e222c23, 0x6e080460, STR_Q0)),
], ids=["uqxtn_8b", "uqsub_8b"])
def test_r9_vector_op_zeroes_upper_half(a, b):
    """R9: a 64-bit vector result zeroes bits 127:64 of the Q register on hardware; INS keeps them."""
    r = _check(AARCH64, _a64(*a), _a64(*b), S(0, [8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_l4_scalar_uqxtn_does_not_crash():
    """L4: scalar `uqxtn b0, h1` has no element-size operand and crashed the prover."""
    code = _a64(0x1e270001, 0x7e214820, 0x0e013c00)     # fmov s1, w0; uqxtn b0, h1; umov w0, v0.b[0]
    r = _check(AARCH64, code, code, S(1, [4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_l3_tzcnt_memory_operand_uses_closed_form():
    """L3: tzcnt with a memory operand missed the closed form and forked once per bit (path limit)."""
    a = bytes.fromhex("f30fbc07" "f30fbc0e" "01c8" "c3")              # tzcnt eax,[rdi]; tzcnt ecx,[rsi]; add; ret
    b = bytes.fromhex("8b07" "f30fbcc0" "8b0e" "f30fbcc9" "01c8" "c3")  # same via registers
    r = _check(X86_64, a, b, S(4, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# R10: `bsf`/`bsr r32` with a zero source keep the low half of the destination, but bits 63:32 differ
# between CPUs (Intel and Unicorn clear them, Rosetta 2 keeps them). The upper half is undefined: code that
# depends on it must not be proven; code that uses only the low 32 bits still is.
MOV_RAX_M1 = "48c7c0ffffffff"                                          # mov rax, -1
BIT_SCAN_32 = {"bsf": "0fbcc7", "bsr": "0fbdc7"}                       # bsf/bsr eax, edi


@pytest.mark.parametrize("op", list(BIT_SCAN_32))
def test_r10_bit_scan_zero_source_upper_half_is_not_proven(op):
    a = bytes.fromhex(MOV_RAX_M1 + BIT_SCAN_32[op] + "c3")
    b = bytes.fromhex(MOV_RAX_M1 + "85ff" + "7403" + BIT_SCAN_32[op] + "c3")   # test edi, edi; jz past the scan
    r = _check(X86_64, a, b, S(8, [4]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("op", list(BIT_SCAN_32))
def test_r10_bit_scan_zero_source_low_half_still_proven(op):
    a = bytes.fromhex(MOV_RAX_M1 + BIT_SCAN_32[op] + "c3")
    b = bytes.fromhex(MOV_RAX_M1 + "85ff" + "7403" + BIT_SCAN_32[op] + "c3")
    r = _check(X86_64, a, b, S(4, [4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)



# P1: bytes below the stack pointer at a call belong to the callee's frame, which overwrites them. A keeps a
# value in the red zone across a call (hardware: it comes back as callee junk); B keeps it in a callee-saved
# register; C spills it above the stack pointer, where the callee can't reach it.
P1_A = "48897c24f0" "49bb0000200000000000" "41ffd3" "488b4424f0" "c3"     # mov [rsp-16], rdi; ...; mov rax, [rsp-16]
P1_B = "53" "4889fb" "49bb0000200000000000" "41ffd3" "4889d8" "5b" "c3"   # push rbx; mov rbx, rdi; ...; mov rax, rbx
P1_C = ("4883ec18" "48897c2408" "49bb0000200000000000" "41ffd3" "488b442408" "4883c418" "c3")


def test_p1_red_zone_across_call_is_not_proven():
    r = _check(X86_64, bytes.fromhex(P1_A), bytes.fromhex(P1_B), S(8, [8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_p1_spill_above_stack_pointer_still_proven():
    r = _check(X86_64, bytes.fromhex(P1_C), bytes.fromhex(P1_B), S(8, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
