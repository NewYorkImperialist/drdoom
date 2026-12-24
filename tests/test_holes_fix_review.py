"""Regression tests for spike/review/HOLES-FIX-REVIEW.md (the independent review of the prover-holes fix). Each
test is the review's repro (spike/review/holesfix/) at the prover level; hardware differences are checked with
the real callee code (tests/realrun.py) where the review showed one."""

from __future__ import annotations

import pytest

from drdoom import pipeline
from drdoom.equiv import PROVEN
from drdoom.symex import Signature as S
from tests import realrun
from tests.helpers import _pair, original, prove

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

BOTH = ["x86_64-elf", "aarch64-elf"]
both = pytest.mark.parametrize("target", BOTH)

NI = ('#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile("" : "+r"(_t)); _t; })\n'
      '#define ESC(p) __asm__ volatile("" : : "r"(p) : "memory")\n')


# ------------------------------------------------------------------ H0: A7 facts constrained the caller's accesses
# A callee that saw the frame hands back buf+9, a pointer into the buffer it was given (A7 allows that). The
# original then writes past the end of buf (a stack overflow bug), onto its register-save area / return address.
# The facts "accesses through handed-back pointers don't touch save slots" made every input where find returns a
# pointer into buf impossible, for both versions, so the rewrite was never compared there.

FIND = NI + "__attribute__((noinline)) char *find(char *s) { ESC(s); return OPQ(s) + 9; }\n"
H0_HEAD = "long f(long x) { long b2[2] = {x, x}; char *buf = (char *)b2; char *p = find(buf); "
H0_K = {"x86_64-elf": 24, "aarch64-elf": 16}
H0_REC = "char *find(char *s);\n" + H0_HEAD + "if (p >= buf && p < buf + 16) return x + 1; return x; }\n"


def h0_orig(target):
    return FIND + H0_HEAD + f"if (p >= buf && p < buf + 16) p[{H0_K[target]}] = 0; return x; }}\n"


@both
def test_h0_overflow_through_a_handed_back_pointer_is_not_proven(target):
    img = original(h0_orig(target), target)
    r = prove(img, "f", H0_REC, S(8, [8]), {img.symbols["find"]: S(8, [8])}, ["find"])
    assert r.verdict != PROVEN, (r.verdict, r.reason, r.relaxed)


@both
def test_h0_same_code_with_the_overflow_is_still_proven(target):
    """Both versions overflow the same way: the write lands on the same slot in both."""
    img = original(h0_orig(target), target)
    rec = "char *find(char *s);\n" + h0_orig(target).split("\n", 3)[3]
    r = prove(img, "f", rec, S(8, [8]), {img.symbols["find"]: S(8, [8])}, ["find"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# ------------------------------------------------------------------ L1: the callee was given the save slot's address
# x86-64 with a frame pointer: rbp is the address of the saved rbp, so pick(__builtin_frame_address(0)) returning
# its argument hands back a save-slot address. A7 must not exclude that (the identity function).

L1_ORIG = (NI + "__attribute__((noinline)) void **pick(void **p) { return OPQ(p); }\n"
           "long f(void) { void **q = pick(__builtin_frame_address(0)); *q = (void *)0x1234; return 0; }\n")
L1_REC = ("void **pick(void **p);\nlong f(void) { void **q = pick(__builtin_frame_address(0));"
          " if (q != __builtin_frame_address(0)) *q = (void *)0x1234; return 0; }\n")


def test_l1_callee_handing_back_the_save_slot_it_was_given_is_not_excluded():
    img = original(L1_ORIG, "x86_64-elf")
    r = prove(img, "f", L1_REC, S(8, []), {img.symbols["pick"]: S(8, [8])}, ["pick"])
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_l1_twin_is_proven():
    img = original(L1_ORIG, "x86_64-elf")
    rec = "void **pick(void **p);\n" + L1_ORIG.split("\n", 3)[3]
    r = prove(img, "f", rec, S(8, []), {img.symbols["pick"]: S(8, [8])}, ["pick"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# ------------------------------------------------------------------ FA1: reading through a handed-back pointer
FA1_DEFS = NI + "__attribute__((noinline)) char *find(char *s) { ESC(s); return OPQ(s) + 2; }\n"
FA1_BODY = ("int f(long x) { char buf[16]; __builtin_memcpy(buf, &x, 8); buf[8] = 0; char *p = find(buf); "
            "return *p; }\n")


@both
def test_fa1_reading_through_a_handed_back_pointer_is_proven(target):
    img = original(FA1_DEFS + FA1_BODY, target)
    r = prove(img, "f", "char *find(char *s);\n" + FA1_BODY, S(4, [8]), {img.symbols["find"]: S(8, [8])}, ["find"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def realdiff(img, rec, callees, ret_bytes, nargs):
    return realrun.differs(_pair(img, "f", rec, S(ret_bytes, [8] * nargs), {}, callees), ret_bytes, nargs)


# ------------------------------------------------------------------ H3: stack arguments a prototype doesn't list
# g has a 7th / 9th parameter (on the stack) that its known prototype misses. The original passes y * 5 there,
# the rewrite passes nothing. The undeclared stack slots used to be compared only for callees with no signature.

H3_N = {"x86_64-elf": 6, "aarch64-elf": 8}


def h3_pair(target, known):
    n = H3_N[target]
    regs = ", ".join(f"long a{i}" for i in range(n))
    body = " + ".join(f"a{i}" for i in range(n))
    orig = (f"__attribute__((noinline)) long g({regs}, long s) {{ return {body} + 10 * s; }}\n"
            f"long f(long x, long y) {{ return g({', '.join(['x'] * n)}, y * 5) + 1; }}\n")
    args = ", ".join(["x"] * n) if known == "regs" else ""
    decl = f"long g({regs})" if known == "regs" else "long g(void)"
    rec = f"{decl};\nlong f(long x, long y) {{ return g({args}) + 1; }}\n"
    sig = S(8, [8] * n) if known == "regs" else S(8, [])
    return orig, rec, sig


@both
@pytest.mark.parametrize("known", ["regs", "void"])
def test_h3_stack_parameter_the_prototype_misses_is_compared(target, known):
    orig, rec, sig = h3_pair(target, known)
    img = original(orig, target)
    assert realdiff(img, rec, ["g"], 8, 2) is not None
    # The pipeline's strict pass gives an untrusted callee every argument register at 8 bytes.
    strict = S(8, [8] * H3_N[target])
    for s in (sig, strict):
        r = prove(img, "f", rec, S(8, [8, 8]), {img.symbols["g"]: s}, ["g"])
        assert r.verdict != PROVEN, (s, r.verdict, r.reason, r.relaxed)


@both
def test_h3_twin_is_proven(target):
    orig, _, _ = h3_pair(target, "regs")
    img = original(orig, target)
    n = H3_N[target]
    regs = ", ".join(f"long a{i}" for i in range(n))
    rec = f"long g({regs}, long s);\n" + orig.split("\n", 1)[1]
    r = prove(img, "f", rec, S(8, [8, 8]), {img.symbols["g"]: S(8, [8] * n)}, ["g"])
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)


def test_h3_trusted_signature_keeps_its_stack_slots():
    """A callee whose own proof bounds what it reads (trusted): only its declared slots are compared. Here g
    really reads a seventh, stack, argument that the trusted signature leaves out; its code contradicts the
    signature, so the call is refused (convention_breaks sees the read of the caller's frame) rather than
    proven on a signature that is wrong."""
    orig, rec, _ = h3_pair("x86_64-elf", "regs")
    img = original(orig, "x86_64-elf")
    r = prove(img, "f", rec, S(8, [8, 8]), {img.symbols["g"]: S(8, [8] * 6, trusted=True)}, ["g"])
    assert r.verdict == "UNSUPPORTED" and "reads the caller's stack frame" in r.reason, (r.verdict, r.reason)


VS = ("__attribute__((noinline)) long vs(long n, ...) { __builtin_va_list ap; __builtin_va_start(ap, n);"
      " long s = 0; for (long i = 0; i < n; i++) s += __builtin_va_arg(ap, long) * (i + 1);"
      " __builtin_va_end(ap); return s; }\n")


def test_h3_variadic_stack_argument_is_compared():
    orig = VS + "long f(long x, long y) { return vs(6, x, x, x, x, x, y * 5) + 1; }\n"
    rec = "long vs(long n, ...);\nlong f(long x, long y) { return vs(6, x, x, x, x, x) + 1; }\n"
    img = original(orig, "x86_64-elf")
    r = prove(img, "f", rec, S(8, [8, 8]), {img.symbols["vs"]: S(8, [8], variadic=True)}, ["vs"])
    assert r.verdict != PROVEN, (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ H4: arm64 x8 (struct return) reaches the frame
H4_ORIG = ("struct big { long a, b, c, d, e; };\n"
           "__attribute__((noinline)) struct big mk(long x) { struct big r = {1, 2, 3, 4, x * 3}; return r; }\n"
           "long f(long x) { struct big s = mk(x); return s.e; }\n")
H4_REC = "void mk(long x);\nlong f(long x) { volatile long s[2]; mk(x); return s[1]; }\n"


def test_h4_struct_return_pointer_into_the_frame_is_seen():
    img = original(H4_ORIG, "aarch64-elf")
    r = prove(img, "f", H4_REC, S(8, [8]), {img.symbols["mk"]: S(0, [8])}, ["mk"])
    assert r.verdict != PROVEN, (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ H2: Apple arm64, a callee returning plain char
# Apple's plain char is signed and the callee sign-extends it to 32 bits; the declared model zero-extended a
# result whose extension the prototype leaves open, so `(unsigned char)g(a) + 1` was PROVEN equal to `g(a) + 1`
# under "assumes result types of g", with g's prototype exactly right.

H2_ORIG = ("__attribute__((noinline)) {t} g(int a) {{ return ({t})(a * 3); }}\n"
           "int f(int a) {{ return g(a) + 1; }}\n")
H2_REC = "{t} g(int a);\nint f(int a) {{ return (unsigned char)g(a) + 1; }}\n"


@pytest.mark.parametrize("ty", ["char", "signed char"])
def test_h2_apple_plain_char_result_is_not_proven(ty):
    from tests.test_types_from_ir import check
    rep, _ = check("aarch64-macho", H2_ORIG.format(t=ty), H2_REC.format(t=ty), "int f(int a)",
                   {"g": f"{ty} g(int a)"})
    assert rep.verdict not in pipeline.CERTIFIED, (rep.verdict, rep.label, rep.assumes)


def test_h2_apple_plain_char_twin_is_proven():
    from tests.test_types_from_ir import check
    rep, _ = check("aarch64-macho", H2_ORIG.format(t="char"), H2_ORIG.format(t="char").replace(
        "__attribute__((noinline)) char g(int a) { return (char)(a * 3); }", "char g(int a);"), "int f(int a)",
        {"g": "char g(int a)"})
    assert rep.verdict in pipeline.CERTIFIED, (rep.verdict, rep.label, rep.detail)
    assert "zero extension" not in (rep.certificate or ""), rep.certificate


# ------------------------------------------------------------------ GCC's static chain (R10 / x18)
# A nested function gets its parent's frame through the static-chain register. A frame address there must make
# the callee see the frame, like one in an argument register.

def test_static_chain_r10_reaches_the_frame():
    from tests.test_holes_f2 import CALL_G, G, check_asm
    pre = "sub rsp, 24; mov qword ptr [rsp + 8], 0; lea r10, [rsp + 8]; " + CALL_G + "; "
    a = pre + "mov rax, qword ptr [rsp + 8]; add rsp, 24; ret"
    b = pre + "xor eax, eax; add rsp, 24; ret"
    r = check_asm(a, b, S(8, []), {G: S(0, [])})
    assert r.verdict != PROVEN, (r.verdict, r.reason)
    assert check_asm(a, a, S(8, []), {G: S(0, [])}).verdict == PROVEN


def test_static_chain_x18_reaches_the_frame():
    from tests.test_struct_return import CALL_G, G, check_asm
    from drdoom.arch import AARCH64
    pre = "sub sp, sp, #32; stp x29, x30, [sp, #16]; str xzr, [sp, #8]; add x18, sp, #8; " + CALL_G + "; "
    a = pre + "ldr x0, [sp, #8]; ldp x29, x30, [sp, #16]; add sp, sp, #32; ret"
    b = pre + "mov x0, #0; ldp x29, x30, [sp, #16]; add sp, sp, #32; ret"
    r = check_asm(AARCH64, a, b, S(8, []), {G: S(0, [])})
    assert r.verdict != PROVEN, (r.verdict, r.reason)
    assert check_asm(AARCH64, a, a, S(8, []), {G: S(0, [])}).verdict == PROVEN
