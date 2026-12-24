"""Wrong-PROVEN holes (and false alarms) in the out-parameter ("frame") callee model, from
spike/review/F2-REVIEW.md. Findings are numbered as in that review.

Every `test_*_not_proven` test is a pair that behaves differently on real hardware and must NOT be PROVEN
(they fail on main until the prover is fixed). Every `*_twin` is the correct version and must stay PROVEN
(they pass today; they stop a fix from simply refusing everything). Tests marked xfail are false alarms.

C pairs also check, first, that the two versions really differ when run with the real callee (tests/realrun.py),
so a test cannot pass for the wrong reason. Pairs written as machine code (llvm-mc, x86-64) say in the
docstring what the callee must do on hardware.
"""

from __future__ import annotations

import re
import shutil
import subprocess

import pytest

from drdoom import equiv
from drdoom.arch import X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests import realrun
from tests.helpers import _pair, original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

NI = ("#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile(\"\" : \"+r\"(_t)); _t; })\n"
      "#define ESC(p) __asm__ volatile(\"\" : : \"r\"(p) : \"memory\")\n"
      "__attribute__((noinline)) ")


def c_pair(target, orig_c, rec_c, sig, callees):
    orig = original(orig_c, target)
    callee_sigs = {orig.symbols[n]: s for n, s in callees.items()}
    return _pair(orig, "f", rec_c, sig, callee_sigs, list(callees))


def assert_real_difference(pair, sig):
    d = realrun.differs(pair, sig.ret_bytes, 0, runs=5)
    assert d, "repro is stale: the two versions agree when run with the real callee"


# ---------------------------------------------------------------- finding 1: frame pointer in an undeclared
# stack slot. The callee is told about 6 register arguments (the pipeline's fallback signature) or is
# variadic, but &v travels in the 7th argument, on the stack. The prover never sees that the callee can reach
# `v`, assumes v keeps 0, and PROVES a rewrite that ignores the callee's write.

SA1_ORIG = (NI + "void get7(long a, long b, long c, long d, long e, long f, int *p)"
            " { ESC(p); *p = 42 + (int)OPQ(a + b + c + d + e + f); }\n"
            "int f(void) { int v = 0; get7(0, 0, 0, 0, 0, 0, &v); return v; }\n")
SA1_DECL = "void get7(long, long, long, long, long, long, int *);\n"
SA1_SIG, SA1_CALLEES = S(4, []), {"get7": S(8, [8] * 6)}      # the fallback signature: no stack slot


def test_f2_1_seventh_argument_pointer_not_proven():
    """Real hardware: get7 writes 42 through the 7th argument; the rewrite returns 0. Prover said PROVEN."""
    pair = c_pair("x86_64-elf", SA1_ORIG, SA1_DECL + "int f(void) { int v = 0; get7(0,0,0,0,0,0,&v); return 0; }\n",
                  SA1_SIG, SA1_CALLEES)
    assert_real_difference(pair, SA1_SIG)
    r = pair.prove()
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_1_seventh_argument_pointer_twin():
    """The correct rewrite (returns v) must still be PROVEN with the same short signature."""
    pair = c_pair("x86_64-elf", SA1_ORIG, SA1_DECL + "int f(void) { int v = 0; get7(0,0,0,0,0,0,&v); return v; }\n",
                  SA1_SIG, SA1_CALLEES)
    r = pair.prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_f2_1_seventh_argument_pointer_declared_control():
    """Control: with the 7th argument declared the prover already finds the difference."""
    pair = c_pair("x86_64-elf", SA1_ORIG, SA1_DECL + "int f(void) { int v = 0; get7(0,0,0,0,0,0,&v); return 0; }\n",
                  SA1_SIG, {"get7": S(0, [8] * 7)})
    assert pair.prove().verdict == COUNTEREXAMPLE


SA2_ORIG = (NI + "long vs(long n, ...) { __builtin_va_list ap; __builtin_va_start(ap, n); long s = n;"
            " for (int i = 0; i < 5; i++) s += __builtin_va_arg(ap, long); int *p = __builtin_va_arg(ap, int *);"
            " __builtin_va_end(ap); *p = 42 + (int)OPQ(s); return OPQ(0L); }\n"
            "int f(void) { int v = 0; vs(0, 0L, 0L, 0L, 0L, 0L, &v); return v; }\n")
SA2_SIG, SA2_CALLEES = S(4, []), {"vs": S(8, [8], variadic=True)}


def test_f2_1_variadic_seventh_argument_pointer_not_proven():
    """Same hole through a variadic callee (the syscall(n, a, b, c, d, e, &v) shape): &v is past the 5th
    variadic argument, on the stack, and the variadic signature only reads register slots."""
    rec = "long vs(long n, ...);\nint f(void) { int v = 0; vs(0, 0L, 0L, 0L, 0L, 0L, &v); return 0; }\n"
    pair = c_pair("x86_64-elf", SA2_ORIG, rec, SA2_SIG, SA2_CALLEES)
    assert_real_difference(pair, SA2_SIG)
    r = pair.prove()
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_1_variadic_seventh_argument_pointer_twin():
    rec = "long vs(long n, ...);\nint f(void) { int v = 0; vs(0, 0L, 0L, 0L, 0L, 0L, &v); return v; }\n"
    r = c_pair("x86_64-elf", SA2_ORIG, rec, SA2_SIG, SA2_CALLEES).prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# ---------------------------------------------------------------- finding 2: saved-register slots are found
# by their contents. A C local that holds the caller's frame pointer (entry rbp / x29) or, on AArch64, the
# return address (x30) looks like a saved-register slot, so the callee's write through &local is dropped.

GET = NI + "void get(void **p) { ESC(p); *p = (void *)0x1234; }\n"
GET_UPPER = NI + "void get(void **p) { ESC(p); *p = (void *)0x123400000000; }\n"
GETSIG = {"get": S(0, [8])}
BOTH = ["x86_64-elf", "aarch64-elf"]


@pytest.mark.parametrize("target", BOTH)
def test_f2_2_frame_address_local_not_proven(target):
    """M1. Real hardware: get() writes 0x1234 into fp, the original returns it; the rewrite re-reads the saved
    frame-pointer slot and returns the caller's frame pointer. Prover said PROVEN (fuzzing catches this one)."""
    orig = GET + "void *f(void) { void *fp = __builtin_frame_address(1); get(&fp); return fp; }\n"
    rec = ("void get(void **p);\nvoid *f(void) { void *fp = __builtin_frame_address(1); get(&fp);"
           " return *(void **)__builtin_frame_address(0); }\n")
    pair = c_pair(target, orig, rec, S(8, []), GETSIG)
    assert_real_difference(pair, S(8, []))
    r = pair.prove()
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", BOTH)
def test_f2_2_frame_address_local_twin(target):
    orig = GET + "void *f(void) { void *fp = __builtin_frame_address(1); get(&fp); return fp; }\n"
    rec = "void get(void **p);\nvoid *f(void) { void *fp = __builtin_frame_address(1); get(&fp); return fp; }\n"
    r = c_pair(target, orig, rec, S(8, []), GETSIG).prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", BOTH)
def test_f2_2_upper_half_not_proven(target):
    """M3. As M1 but only the upper 32 bits are used, so the fuzzer (it writes 4 bytes per frame pointer)
    cannot see the dropped write either: the pipeline would report plain PROVEN."""
    orig = GET_UPPER + "long f(void) { void *fp = __builtin_frame_address(1); get(&fp); return (long)fp >> 32; }\n"
    rec = ("void get(void **p);\nlong f(void) { void *fp = __builtin_frame_address(1); get(&fp);"
           " return (long)*(void **)__builtin_frame_address(0) >> 32; }\n")
    pair = c_pair(target, orig, rec, S(8, []), GETSIG)
    assert_real_difference(pair, S(8, []))
    r = pair.prove()
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", BOTH)
def test_f2_2_upper_half_twin(target):
    orig = GET_UPPER + "long f(void) { void *fp = __builtin_frame_address(1); get(&fp); return (long)fp >> 32; }\n"
    rec = ("void get(void **p);\nlong f(void) { void *fp = __builtin_frame_address(1); get(&fp);"
           " return (long)fp >> 32; }\n")
    r = c_pair(target, orig, rec, S(8, []), GETSIG).prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_f2_2_return_address_local_not_proven():
    """M2 (AArch64): the local holds x30 (the return address); the rewrite reads the saved-x30 slot."""
    orig = GET + "void *f(void) { void *ra = __builtin_return_address(0); get(&ra); return ra; }\n"
    rec = ("void get(void **p);\nvoid *f(void) { void *ra = __builtin_return_address(0); get(&ra);"
           " return ((void **)__builtin_frame_address(0))[1]; }\n")
    pair = c_pair("aarch64-elf", orig, rec, S(8, []), GETSIG)
    assert_real_difference(pair, S(8, []))
    r = pair.prove()
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_2_return_address_local_twin():
    orig = GET + "void *f(void) { void *ra = __builtin_return_address(0); get(&ra); return ra; }\n"
    rec = "void get(void **p);\nvoid *f(void) { void *ra = __builtin_return_address(0); get(&ra); return ra; }\n"
    r = c_pair("aarch64-elf", orig, rec, S(8, []), GETSIG).prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)


PICK = NI + "void **pick(void **p) { ESC(p); return OPQ(p); }\n"
PICK_ORIG = PICK + ("void *f(void) { void *fp = __builtin_frame_address(1); void **q = pick(&fp);"
                    " *q = (void *)0x1234; return fp; }\n")


@pytest.mark.parametrize("target", BOTH)
def test_f2_2_handed_back_pointer_to_frame_address_local_not_proven(target):
    """Variant of M1 (added with the fix): the callee hands back &fp, the caller writes through it. fp holds the
    entry frame pointer, but it is not a register-save slot (nothing restores a register from it), so the
    write may land there. Hardware: the original returns 0x1234, the rewrite the caller's frame pointer."""
    rec = ("void **pick(void **p);\nvoid *f(void) { void *fp = __builtin_frame_address(1); void **q = pick(&fp);"
           " void *old = fp; *q = (void *)0x1234; return old; }\n")
    pair = c_pair(target, PICK_ORIG, rec, S(8, []), {"pick": S(8, [8])})
    assert_real_difference(pair, S(8, []))
    r = pair.prove()
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", BOTH)
def test_f2_2_handed_back_pointer_to_frame_address_local_twin(target):
    rec = ("void **pick(void **p);\nvoid *f(void) { void *fp = __builtin_frame_address(1); void **q = pick(&fp);"
           " *q = (void *)0x1234; return fp; }\n")
    r = c_pair(target, PICK_ORIG, rec, S(8, []), {"pick": S(8, [8])}).prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# ---------------------------------------------------------------- machine-code pairs (x86-64, llvm-mc)

G = 0x200000          # callee address
H = 0x300000          # second callee
CALL_G = f"movabs r11, {G:#x}; call r11"
CALL_H = f"movabs r11, {H:#x}; call r11"


def asm(text: str) -> bytes:
    mc = shutil.which("llvm-mc") or shutil.which("llvm-mc-18") or "/opt/homebrew/opt/llvm/bin/llvm-mc"
    src = ".intel_syntax noprefix\n" + text.replace(";", "\n") + "\n"
    out = subprocess.run([mc, "-triple=x86_64", "-show-encoding"], input=src, capture_output=True, text=True,
                         check=True).stdout
    return b"".join(bytes(int(x, 16) for x in m.group(1).split(","))
                    for m in re.finditer(r"encoding: \[([^\]]*)\]", out))


def check_asm(a: str, b: str, sig, callees):
    return equiv.check(X86_64, equiv.Version(asm(a), 0x100000, "original"),
                       equiv.Version(asm(b), equiv.RECOMPILED_BASE, "recompiled"), sig, callee_sigs=callees)


ZERO6 = "xor edi, edi; xor esi, esi; xor edx, edx; xor ecx, ecx; xor r8d, r8d; xor r9d, r9d"


def test_f2_1_asm_undeclared_stack_slot_not_proven():
    """Finding 1 in machine code. `&v` is stored in the 7th-argument slot [rsp]; g's signature declares 6
    registers. Hardware: g writes through its 7th argument, A returns that value, B returns 0."""
    pre = (f"sub rsp, 24; mov dword ptr [rsp + 12], 0; lea rax, [rsp + 12]; mov qword ptr [rsp], rax; {ZERO6}; "
           f"{CALL_G}; ")
    r = check_asm(pre + "mov eax, dword ptr [rsp + 12]; add rsp, 24; ret", pre + "xor eax, eax; add rsp, 24; ret",
                  S(4, []), {G: S(8, [8] * 6)})
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_1_asm_undeclared_stack_slot_twin():
    pre = (f"sub rsp, 24; mov dword ptr [rsp + 12], 0; lea rax, [rsp + 12]; mov qword ptr [rsp], rax; {ZERO6}; "
           f"{CALL_G}; ")
    body = pre + "mov eax, dword ptr [rsp + 12]; add rsp, 24; ret"
    assert check_asm(body, body, S(4, []), {G: S(8, [8] * 6)}).verdict == PROVEN


def test_f2_1_asm_variadic_stack_slot_not_proven():
    """As above for `long g(long, ...)` called with 7 arguments (al = 0 vector registers)."""
    pre = (f"sub rsp, 24; mov dword ptr [rsp + 12], 0; lea rax, [rsp + 12]; mov qword ptr [rsp], rax; {ZERO6}; "
           f"xor eax, eax; {CALL_G}; ")
    r = check_asm(pre + "mov eax, dword ptr [rsp + 12]; add rsp, 24; ret", pre + "xor eax, eax; add rsp, 24; ret",
                  S(4, []), {G: S(8, [8], variadic=True)})
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_1_asm_variadic_stack_slot_twin():
    pre = (f"sub rsp, 24; mov dword ptr [rsp + 12], 0; lea rax, [rsp + 12]; mov qword ptr [rsp], rax; {ZERO6}; "
           f"xor eax, eax; {CALL_G}; ")
    body = pre + "mov eax, dword ptr [rsp + 12]; add rsp, 24; ret"
    assert check_asm(body, body, S(4, []), {G: S(8, [8], variadic=True)}).verdict == PROVEN


def test_f2_2_asm_saved_slot_by_content_not_proven():
    """Finding 2 in machine code: the local at [rsp+8] holds the entry rbx, so it is taken for a saved-register
    slot and g's write through it is dropped. Hardware: g writes *p; A returns g's value, B returns rbx."""
    pre = f"sub rsp, 24; mov qword ptr [rsp + 8], rbx; lea rdi, [rsp + 8]; {CALL_G}; "
    r = check_asm(pre + "mov rax, qword ptr [rsp + 8]; add rsp, 24; ret", pre + "mov rax, rbx; add rsp, 24; ret",
                  S(8, []), {G: S(0, [8])})
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_2_asm_saved_slot_by_content_twin():
    pre = f"sub rsp, 24; mov qword ptr [rsp + 8], rbx; lea rdi, [rsp + 8]; {CALL_G}; "
    body = pre + "mov rax, qword ptr [rsp + 8]; add rsp, 24; ret"
    assert check_asm(body, body, S(8, []), {G: S(0, [8])}).verdict == PROVEN


# ---------------------------------------------------------------- finding 3: callee-owned stack arguments

def test_f2_3_callee_may_overwrite_its_stack_argument_not_proven():
    """Finding 3 (machine code only: compilers never read the outgoing area back). The 7th argument slot
    [rsp] belongs to the callee under SysV; g may write its 7th parameter (clang's AArch64 sibling calls do).
    A re-reads the slot and returns what g left, B returns the constant 7. The prover assumes the slot keeps 7."""
    pre = f"sub rsp, 24; mov qword ptr [rsp], 7; {ZERO6}; {CALL_G}; "
    r = check_asm(pre + "mov rax, qword ptr [rsp]; add rsp, 24; ret", pre + "mov eax, 7; add rsp, 24; ret",
                  S(8, []), {G: S(0, [8] * 7)})
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_3_callee_may_overwrite_its_stack_argument_twin():
    """Identical code in both versions: must stay PROVEN after the fix (shared fresh value)."""
    pre = f"sub rsp, 24; mov qword ptr [rsp], 7; {ZERO6}; {CALL_G}; "
    body = pre + "mov rax, qword ptr [rsp]; add rsp, 24; ret"
    assert check_asm(body, body, S(8, []), {G: S(0, [8] * 7)}).verdict == PROVEN


# ---------------------------------------------------------------- finding 4: tail call with a handed-back
# frame address

def test_f2_4_tail_call_with_frame_address_from_callee_not_proven():
    """Finding 4 (needs a dangling pointer, so not valid C). g sees the frame and returns its argument (a frame
    address); both versions write different bytes there and then tail-call h(q), which frees the frame. If h
    reads *q first, A returns 1 and B returns 2."""
    a = f"sub rsp, 24; lea rdi, [rsp + 8]; {CALL_G}; mov byte ptr [rsp + 8], 1; mov rdi, rax; add rsp, 24; "
    b = a.replace("[rsp + 8], 1", "[rsp + 8], 2")
    tail = f"movabs r11, {H:#x}; jmp r11"
    r = check_asm(a + tail, b + tail, S(8, []), {G: S(8, [8]), H: S(8, [8])})
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_f2_4_tail_call_with_frame_address_from_callee_twin():
    a = (f"sub rsp, 24; lea rdi, [rsp + 8]; {CALL_G}; mov byte ptr [rsp + 8], 1; mov rdi, rax; add rsp, 24; "
         f"movabs r11, {H:#x}; jmp r11")
    assert check_asm(a, a, S(8, []), {G: S(8, [8]), H: S(8, [8])}).verdict in (PROVEN, equiv.UNSUPPORTED)


# ---------------------------------------------------------------- finding 5: false alarms (correct pairs
# that get a COUNTEREXAMPLE no replay can confirm). Expected after the fix: PROVEN or UNSUPPORTED.

ACCEPT = (PROVEN, equiv.UNSUPPORTED, equiv.BOUNDED)


def test_f2_5a_saved_registers_pushed_in_different_order():
    body = "sub rsp, 24; mov dword ptr [rsp + 8], edi; lea rdi, [rsp + 8]; " + CALL_G + \
           "; mov eax, dword ptr [rsp + 8]; add rsp, 24; "
    a = "push rbx; push r12; " + body + "pop r12; pop rbx; ret"
    b = "push r12; push rbx; " + body + "pop rbx; pop r12; ret"
    r = check_asm(a, b, S(4, [4]), {G: S(0, [8])})
    assert r.verdict in ACCEPT, (r.verdict, r.reason)


@pytest.mark.xfail(reason="F2 finding 5b: a dead spill into a frame slot no pointer covers is compared once "
                          "the frame is visible; correct pair gets COUNTEREXAMPLE")
def test_f2_5b_dead_spill_in_visible_frame():
    a = (f"sub rsp, 24; mov dword ptr [rsp + 8], edi; lea rdi, [rsp + 8]; {CALL_G}; "
         "mov eax, dword ptr [rsp + 8]; add rsp, 24; ret")
    b = (f"sub rsp, 24; mov qword ptr [rsp + 16], rsi; mov dword ptr [rsp + 8], edi; lea rdi, [rsp + 8]; "
         f"{CALL_G}; mov eax, dword ptr [rsp + 8]; add rsp, 24; ret")
    r = check_asm(a, b, S(4, [4, 8]), {G: S(0, [8])})
    assert r.verdict in ACCEPT, (r.verdict, r.reason)


@pytest.mark.xfail(reason="F2 finding 5c: identical machine code gets COUNTEREXAMPLE when the stack grows after "
                          "a call (stale return-address bytes and per-version fresh bytes sit in the new frame)")
def test_f2_5c_identical_code_stack_grows_after_call():
    a = f"sub rsp, 8; {CALL_H}; sub rsp, 32; mov rdi, rsp; {CALL_G}; mov eax, dword ptr [rsp]; add rsp, 40; ret"
    r = check_asm(a, a, S(4, []), {G: S(0, [8]), H: S(0, [])})
    assert r.verdict in ACCEPT, (r.verdict, r.reason)
