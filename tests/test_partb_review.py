"""Regressions from spike/review/PARTB-REVIEW.md (the independent review of Part B), the wrong-PROVEN routes:

F1 (R1): arm64, x8 still holding its entry value was left out because the function "is not declared to return a
    struct", a declaration the pipeline never makes: a struct-returning original that passes x8 on, against a
    rewrite that uses x8 for a temporary, was plain PROVEN through the whole pipeline.
F2 (R2): a callee marked trusted got no x8 at all (no comparison, no frame-address scan, no tail-call check).
F3 (R3): the "an earlier call's leftovers are junk" rule (A10) in the places outside the CLOBBER branch.
F4 (R4): the run of compared stack slots stopped after two empty slots or 32 slots, with no label.
F5 (R5): a call-site type narrowed the comparison when the original's callee has a signature, with no label.
F6 (R6): the "stack" label named structs passed in memory; the assumption is that the callee reads no stack
    argument.
F7 (R7): label and certificate text.
"""

from __future__ import annotations

import pytest

from drdoom import equiv, pipeline
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN, UNSUPPORTED
from drdoom.symex import Signature as S
from tests.helpers import original, prove
from tests.test_struct_return import CALL_G, ENTER, LEAVE, G, asm, check_asm
from tests.test_types_from_ir import check

H = 0x210000


def plain(r) -> bool:
    return r.verdict == PROVEN and not r.relaxed


# ------------------------------------------------------------------ F1: x8 at entry
R1_ORIG = ("struct B { long a, b, c; };\n"
           "__attribute__((noinline)) struct B mk(long x) { __asm__ volatile(\"\" ::: \"memory\"); "
           "struct B r = { x, 2 * x, 3 * x }; return r; }\n"
           "struct B f(long x, long *p) { return mk(x * *p); }\n")
R1_REC = "long mk(long x);\nlong f(long x, long *p) { return mk(x * *p); }\n"


def test_f1_x8_entry_value_label_names_this_functions_return_type():
    """Leaving x8 out rests on this function returning no struct through memory (as declared): the label says
    so, not only that the callee returns none."""
    a = f"{ENTER}; {CALL_G}; mov x0, #0; {LEAVE}"
    b = f"{ENTER}; mov x8, #5; {CALL_G}; mov x0, #0; {LEAVE}"
    for callee in ({G: S(8, [])}, {G: S(8, [], trusted=True)}, {}):
        r = check_asm(AARCH64, a, b, S(8, []), callee)
        assert r.verdict == PROVEN, (r.verdict, r.reason)
        assert any("this function returns no struct" in x for x in r.relaxed), r.relaxed
    # Declared sret: x8 at entry is this function's own struct-return pointer, passed on: compared.
    r = check_asm(AARCH64, a, b, S(24, [], sret=True), {G: S(24, [], sret=True)})
    assert r.verdict == COUNTEREXAMPLE and "x8" in r.reason, (r.verdict, r.reason)


def test_f1_pipeline_struct_wrapper_recovered_as_long_is_not_plain_proven():
    rep, _ = check("aarch64-elf", R1_ORIG, R1_REC, "long f(long x, long *p)", {"mk": "long mk(long x)"})
    assert rep.verdict != pipeline.PROVEN, (rep.verdict, rep.prover, rep.detail)
    if rep.verdict == pipeline.PROVEN_ASSUMING:
        assert any("this function returns no struct" in a for a in rep.assumes), rep.assumes


# ------------------------------------------------------------------ F2: trusted callees and x8
PTR_A = f"{ENTER}; mov x8, x1; {CALL_G}; mov x0, #0; {LEAVE}"
PTR_B = f"{ENTER}; add x8, x1, #8; {CALL_G}; mov x0, #0; {LEAVE}"


def test_f2_x8_at_a_trusted_callee_is_left_out_only_with_a_label():
    """A callee's proof bounds what the recovered callee reads, not what the original one does."""
    r = check_asm(AARCH64, PTR_A, PTR_B, S(8, [8, 8]), {G: S(8, [], trusted=True)})
    assert r.verdict != PROVEN or any("x8" in x for x in r.relaxed), (r.verdict, r.reason, r.relaxed)
    r = check_asm(AARCH64, PTR_A, PTR_A, S(8, [8, 8]), {G: S(8, [], trusted=True)})
    assert plain(r), (r.verdict, r.reason, r.relaxed)


def test_f2_frame_address_in_x8_reaches_a_trusted_callee():
    """The callee may fill a local through x8 (the out-parameter model): the rewrite reads the other local."""
    pre = f"{ENTER}; mov x9, #7; str x9, [sp, #16]; str x9, [sp, #24]; add x8, sp, #16; {CALL_G}"
    a, b = f"{pre}; ldr x0, [sp, #16]; {LEAVE}", f"{pre}; ldr x0, [sp, #24]; {LEAVE}"
    r = check_asm(AARCH64, a, b, S(8, []), {G: S(8, [], trusted=True)})
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    r = check_asm(AARCH64, a, a, S(8, []), {G: S(8, [], trusted=True)})
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_f2_tail_call_with_a_frame_address_in_x8_to_a_trusted_callee_is_refused():
    body = "stp x29, x30, [sp, #-48]!; add x8, sp, #16; ldp x29, x30, [sp], #48; movz x16, #0x20, lsl #16; br x16"
    r = check_asm(AARCH64, body, body, S(0, []), {G: S(8, [], trusted=True)})
    assert r.verdict == UNSUPPORTED, (r.verdict, r.reason)


# ------------------------------------------------------------------ F3: an earlier call's leftovers
# (a) x86-64: rdx = x * 3 kept across h (which leaves it alone, as GCC -fipa-ra code may rely on), then passed
# to g through a pointer. The rewrite passes whatever h left there.
CALL_H_X86 = "mov rdi, rsi; movabs rax, 0x210000; call rax"
A_X86 = f"push rbx; mov rbx, rdi; lea rdx, [rsi + 2*rsi]; {CALL_H_X86}; mov rdi, rax; xor esi, esi; call rbx; pop rbx; ret"
B_X86 = f"push rbx; mov rbx, rdi; {CALL_H_X86}; mov rdi, rax; xor esi, esi; call rbx; pop rbx; ret"
# (b) arm64: x8 = out kept across h, then g (through a pointer) may store its result at [x8].
PRO = "stp x29, x30, [sp, #-32]!; mov x29, sp; str x19, [sp, #16]; mov x19, x0"
EPI = "ldr x19, [sp, #16]; mov x0, #0; ldp x29, x30, [sp], #32; ret"
CALLS = "mov x0, x1; movz x16, #0x21, lsl #16; blr x16; blr x19"
A_A64, B_A64 = f"{PRO}; mov x8, x2; {CALLS}; {EPI}", f"{PRO}; {CALLS}; {EPI}"
CLOBBER = "a register the original left untouched across earlier calls holds nothing the next callee reads"


@pytest.mark.parametrize("hsig", [S(8, [8]), S(8, [8], trusted=True)], ids=["declared", "trusted"])
def test_f3_second_result_register_kept_across_a_call_is_labelled(hsig):
    """The "same earlier call in both versions" rule: labelled like any other leftover."""
    r = check_asm(X86_64, A_X86, B_X86, S(8, [8, 8]), {H: hsig})
    assert r.verdict != PROVEN or any(x.startswith(CLOBBER) for x in r.relaxed), (r.verdict, r.relaxed)
    assert any("call 1: RDX" in d for d in r.relaxed_detail), r.relaxed_detail
    r = check_asm(X86_64, B_X86, B_X86, S(8, [8, 8]), {H: hsig})
    assert plain(r), (r.verdict, r.reason, r.relaxed)


@pytest.mark.parametrize("hsig", [None, S(8, [8]), S(8, [8], trusted=True)],
                         ids=["no-signature", "declared", "trusted"])
def test_f3_x8_kept_across_a_call_is_labelled(hsig):
    r = check_asm(AARCH64, A_A64, B_A64, S(8, [8, 8, 8]), {H: hsig} if hsig else {})
    assert r.verdict != PROVEN or any(x.startswith(CLOBBER) for x in r.relaxed), (r.verdict, r.relaxed)
    assert any("call 1: x8" in d for d in r.relaxed_detail), r.relaxed_detail


def test_f3_clobber_label_says_it_assumes_the_c_calling_convention():
    r = check_asm(X86_64, A_X86, B_X86, S(8, [8, 8]), {H: S(8, [8])})
    assert any("C calling convention" in x for x in r.relaxed if x.startswith(CLOBBER)), r.relaxed


# ------------------------------------------------------------------ F4: long runs of stack slots
N = 40
TY = ", ".join(["long"] * N)
CAP_F = f"typedef long (*cb)({TY});\n" + "long f(cb g, long x) {{ return g({args}) + 1; }}\n"
CAP_A = CAP_F.format(args=", ".join(["x"] * N))
CAP_B = CAP_F.format(args=", ".join(["x"] * (N - 1) + ["x + 1"]))
AL_T = ("typedef struct { _Alignas(32) long a; } A32;\n"    # aligned like aligned(32): the build refuses attributes
        "typedef long (*cb)(long, long, long, long, long, long, long, A32);\n")
AL_F = "long f(cb g, long x) {{ A32 s = {{ x + {k} }}; return g(1, 2, 3, 4, 5, 6, x, s) + 1; }}\n"


def test_f4_34_stack_arguments_the_last_differs():
    img = original(CAP_A, "x86_64-elf")
    r = prove(img, "f", CAP_B, S(8, [8, 8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason, r.relaxed)
    r = prove(img, "f", CAP_A, S(8, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_f4_32_byte_aligned_struct_after_padding_is_compared():
    img = original(AL_T + AL_F.format(k=1), "x86_64-elf")
    r = prove(img, "f", AL_T + AL_F.format(k=2), S(8, [8, 8]))
    assert r.verdict == COUNTEREXAMPLE and "stack argument" in r.reason, (r.verdict, r.reason, r.relaxed)
    r = prove(img, "f", AL_T + AL_F.format(k=1), S(8, [8, 8]))
    assert plain(r), (r.verdict, r.reason, r.relaxed)


VS_DEF = ("__attribute__((noinline)) long vs(long n, ...) { __builtin_va_list ap; __builtin_va_start(ap, n); "
          "long r = 0; for (long i = 0; i < n; i++) r = __builtin_va_arg(ap, long); __builtin_va_end(ap); "
          "return r; }\n")
VS_F = "long f(long x) {{ return vs({n}L, {args}) + 1; }}\n"


def test_f4_variadic_callee_with_39_stack_arguments():
    a = VS_DEF + VS_F.format(n=N, args=", ".join(["x"] * N))
    b = "long vs(long n, ...);\n" + VS_F.format(n=N, args=", ".join(["x"] * (N - 1) + ["x + 1"]))
    img = original(a, "x86_64-elf")
    r = prove(img, "f", b, S(8, [8]), {img.symbols["vs"]: S(8, [8], variadic=True)}, ["vs"])
    assert r.verdict != PROVEN, (r.verdict, r.reason, r.relaxed)


# ------------------------------------------------------------------ F5: a call-site type vs a declared callee
SITE_HEAD = "movabs rcx, 0x200000; cmp rdi, rcx; jne 1f"
SITE_A = f"{SITE_HEAD}; mov edi, 1; mov esi, 2; call rcx; ret; 1: xor eax, eax; ret"
SITE_B = f"{SITE_HEAD}; mov rax, rdi; mov edi, 1; mov esi, 3; call rax; ret; 1: xor eax, eax; ret"


def _x86_text(src: str) -> bytes:
    """Labels need an assembled object: llvm-mc to .o, then the .text bytes."""
    import shutil
    import subprocess
    import tempfile
    from pathlib import Path
    mc = shutil.which("llvm-mc") or "/opt/homebrew/opt/llvm/bin/llvm-mc"
    oc = shutil.which("llvm-objcopy") or "/opt/homebrew/opt/llvm/bin/llvm-objcopy"
    d = Path(tempfile.mkdtemp(prefix="drdoom-f5-"))
    (d / "a.s").write_text(".intel_syntax noprefix\n.text\n" + src.replace(";", "\n") + "\n")
    subprocess.run([mc, "-triple=x86_64-linux-gnu", "-filetype=obj", str(d / "a.s"), "-o", str(d / "a.o")],
                   check=True)
    subprocess.run([oc, "-O", "binary", "--only-section=.text", str(d / "a.o"), str(d / "a.bin")], check=True)
    return (d / "a.bin").read_bytes()


@pytest.mark.parametrize("gsig", [S(8, [8, 8]), S(8, [8] * 6)], ids=["two", "six"])
def test_f5_call_site_type_narrowing_a_declared_callee_is_labelled(gsig):
    a, b = _x86_text(SITE_A), _x86_text(SITE_B)
    site_at = equiv.RECOMPILED_BASE + b.index(b"\xff\xd0")
    r = equiv.check(X86_64, equiv.Version(a, 0x100000, "original"), equiv.Version(b, equiv.RECOMPILED_BASE, "rec"),
                    S(8, [8]), callee_sigs={G: gsig}, site_sigs={site_at: S(8, [8])})
    assert r.verdict != PROVEN or any("function-pointer type" in x for x in r.relaxed), (r.verdict, r.relaxed)
    same = _x86_text(SITE_B.replace("mov esi, 3", "mov esi, 2"))
    r = equiv.check(X86_64, equiv.Version(a, 0x100000, "original"),
                    equiv.Version(same, equiv.RECOMPILED_BASE, "rec"), S(8, [8]), callee_sigs={G: gsig},
                    site_sigs={site_at: S(8, [8])})
    assert r.verdict == PROVEN and not any("function-pointer type" in x for x in r.relaxed), (r.verdict, r.relaxed)


# ------------------------------------------------------------------ F6, F7: label and certificate text
def test_f6_stack_label_says_the_callee_reads_no_stack_argument():
    text = equiv._relaxation_labels(AARCH64, S(8, []))["stack"]
    assert "read no stack argument" in text and "struct" in text, text


def test_f7_ret2_detail_for_a_struct_returning_callee():
    """CLOBBER2 also follows a callee declared to return its struct through memory: the detail says that,
    not "a result of at most 8 bytes"."""
    a = "push rbx; mov rbx, rdi; movabs rax, 0x210000; call rax; mov rdi, rax; call rbx; pop rbx; ret"
    b = "push rbx; mov rbx, rdi; movabs rax, 0x210000; call rax; mov rdi, rax; mov edx, 9; call rbx; pop rbx; ret"
    r = check_asm(X86_64, a, b, S(8, [8]), {H: S(24, [8], sret=True)})
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    d = [x for x in r.relaxed_detail if "RDX" in x]
    assert d and all("at most 8 bytes" not in x for x in d) and any("through memory" in x for x in d), d


def test_f7_pairs_certificate_gets_the_assumes_lines():
    res = equiv.Result(PROVEN, "", smt2="; main\n(check-sat)\n", pairs_smt2="; drdoom per-pair\n(check-sat)\n")
    extra = pipeline.certificate_extra(res, ["; ASSUMES (not checked): x"])
    assert "; ASSUMES (not checked): x" in extra[".pairs.smt2"], extra
