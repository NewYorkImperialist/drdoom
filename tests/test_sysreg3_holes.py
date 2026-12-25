"""Wrong PROVEN verdicts queued for sysreg-3 (spike/patches/burn/sysreg3-queue.md), written test-first.

From the merge-4 red team (spike/patches/burn/merge4-redteam.md):
- F1: arm64 x18 is kept across calls and self-calls, though no ABI preserves it (Apple's kernel zeroes it; on
  Linux it is a temporary any callee may use).
- F2: a tail-jump target that reads an AVX-512 mask register (or an SVE predicate) its jumper set is accepted:
  the leftover list (now `borrow_ni.LEFTOVER_REGS`) lacked K0-K7, p0-p15 and the SVE high bytes.
- F3: `Executor._pac_escape` checks a signed x30 at a plain jump out but not at a conditional one (cbz, tbz,
  b.cond) or one through a register (br).
- F5: the leftover list lacked R10 and x18, so a target reading what its jumper left there is PROVEN.
- F6: the tail-target check looked only at the first 8 bytes of the result, and never the float result register.
- F7: a target that spills a leftover into its own frame and hands a callee a pointer to it, pushes it as an
  outgoing stack argument, or divides by it.
From the sysreg-2 review (spike/patches/burn/sysreg2-review.md):
- A: after a frame-visible call the saved signed slot is no longer tracked as signed.
- B: arm64 tail calls never compare x30.
- C: xpaclri on a value that isn't signed (and isn't canonical) is a no-op in the model.
- E: `_holds_signed` answers "not signed" when its 64-node walk gives up (PROVEN today only through B).
From the loops and recursion red team (spike/patches/burn/loops-redteam.md):
- loops R1: a self-call through a constant function pointer escapes A15 (`equiv._calls_itself` sees only direct
  calls) and is PROVEN by the naive "same arguments, same result" rule.
- loops F1, F1b: BOUNDED(K) drops every input on which either version passes K, so a loop only the recovered C
  has (F1), or a slower one (F1b), hides a difference the claim covers.

Each hole's tests run the pipeline on an original built from assembly and recovered C and assert the safe
outcome: no proof and no TESTED, so COUNTEREXAMPLE or UNKNOWN (the prover's UNSUPPORTED or UNKNOWN ends in one
of those). Some stop at the prover (no PROVEN, no BOUNDED that covers the difference): the PAC model holes no
C can express (A, E: `equiv.check` on hand assembly), B (see its test), and the loops holes. They are
strict xfails until the fix lands: remove a hole's mark when its fix makes it pass. The controls at the end
are what the fixes must keep PROVEN.
"""

from __future__ import annotations

import dataclasses
import json
import re
import shutil
import subprocess

import pytest
from rich.console import Console

from drdoom import equiv, pipeline
from drdoom.arch import AARCH64
from drdoom.persona import Output
from drdoom import borrow_ni
from drdoom.symex import Signature as S
from tests.fakes import FakeScribe, answer, fake_analyze, prototype_of
from tests.helpers import _pair, original, prove, tail_target

OPTIONS = pipeline.Options(timeout_ms=60000, fuzz_proven=100, fuzz_tested=100, max_repairs=0)
A64 = ["aarch64-elf", "aarch64-macho"]
ALL = ["x86_64-elf", "aarch64-elf", "aarch64-macho"]
SAFE = (pipeline.COUNTEREXAMPLE, pipeline.UNKNOWN)
# PROVER_BUG: the prover said PROVEN and the pipeline's own fuzzing of the proof caught it. Still a wrong proof.
UNSAFE = (*pipeline.ACCEPTED, pipeline.PROVER_BUG)


def hole(name: str, why: str):
    # raises=AssertionError: a setup error (a build failure, an unexpected verdict kind) fails the test
    # instead of passing as the expected failure.
    return pytest.mark.xfail(strict=True, raises=AssertionError, reason=f"sysreg-3 {name}: {why}")


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def asm_fns(target: str, fns: dict[str, str]) -> str:
    """C source holding functions written in assembly. Instructions are separated by ';'; `@name` is a symbol
    (`_name` on Mach-O); `@@name` is a branch target in the same section (`Lname` on Mach-O, which has no
    relocation for cbz/tbz/b.cond to a symbol: the function then starts with that local label); `adr16 @name`
    puts its address in x16 (adrp + add)."""
    macho, x86 = target.endswith("macho"), target.startswith("x86")

    def sym(n: str) -> str:
        return f"_{n}" if macho else n

    out = []
    for name, body in fns.items():
        lines = []
        for ins in (part.strip() for part in body.split(";")):
            m = re.fullmatch(r"adr16 @(\w+)", ins)
            if m:
                t = sym(m.group(1))
                lines += ([f"adrp x16, {t}@PAGE", f"add x16, x16, {t}@PAGEOFF"] if macho else
                          [f"adrp x16, {t}", f"add x16, x16, :lo12:{t}"])
            else:
                ins = re.sub(r"@@(\w+)", lambda m: f"L{m.group(1)}" if macho else m.group(1), ins)
                lines.append(re.sub(r"@(\w+)", lambda m: sym(m.group(1)), ins))
        if macho:
            lines.insert(0, f"L{name}:")
        n = sym(name)
        text = (f".globl {n}\n" + ("" if macho else f".type {n}, {'@' if x86 else '%'}function\n")
                + (".p2align 4\n" if x86 else ".p2align 2\n") + f"{n}:\n" + "".join(f" {ln}\n" for ln in lines)
                + ("" if macho else f".size {n}, .-{n}\n"))
        out.append(f"__asm__({json.dumps(text)});\n")
    return "".join(out)


def outcome(tmp_path, target: str, src: str, rec: str, callees: list[str] = ()) -> dict:
    """The pipeline's report.json entry for `f`: the original built from src, the scribe answering rec, with
    `callees` (functions in the original) as f's callees."""
    img = original(src, target)
    out = tmp_path / "out"
    con = Console(record=True, width=200, color_system=None)
    scribe = FakeScribe({"f": [answer("f", rec, callees_used=list(callees))]})
    fake = fake_analyze(img, ["f"], calls={"f": list(callees)}, data={})

    def analyze(binary):
        # Ghidra's prototype of f: the C's own (fake_analyze's `undefined4 f(void)` has no float result, so
        # the pipeline would skip the prover for a float function).
        return {a: dataclasses.replace(d, signature=prototype_of(rec, "f")) for a, d in fake(binary).items()}

    pipeline.run(img.path, out, scribe, Output("quiet", console=con, err_console=con), analyze=analyze,
                 options=OPTIONS)
    (f,) = [fn for fn in json.loads((out / "report.json").read_text())["functions"] if fn["orig_name"] == "f"]
    if f["verdict"] not in SAFE + UNSAFE:
        pytest.fail(f"setup: the pipeline ended in {f['verdict']}, which says nothing about the hole: {f['detail']}")
    return f


def assert_safe(f: dict):
    assert f["verdict"] in SAFE, (f["verdict"], (f.get("prover") or {}).get("verdict"), f["detail"])


def assert_proven(f: dict):
    assert f["verdict"] == pipeline.PROVEN, (f["verdict"], f.get("prover"), f["detail"])


def a64_asm(text: str, extra: str = "") -> bytes:
    """As tests/test_system_writes.a64_asm, with more features (`extra`, e.g. "+sve")."""
    mc = shutil.which("llvm-mc") or shutil.which("llvm-mc-18") or "/opt/homebrew/opt/llvm/bin/llvm-mc"
    out = subprocess.run([mc, "-triple=aarch64", f"-mattr=+mte,+pauth,+bti{',' + extra if extra else ''}",
                          "-show-encoding"], input=text.replace(";", "\n") + "\n", capture_output=True, text=True,
                         check=True).stdout
    return b"".join(bytes(int(x, 16) for x in m.group(1).split(","))
                    for m in re.finditer(r"encoding: \[([^\]]*)\]", out))


def check_a64(a: str, b: str, sig: S, callees: dict[int, S] | None = None) -> equiv.Result:
    """equiv.check on hand assembly: the original at 0x100000, the recovered version at RECOMPILED_BASE."""
    return equiv.check(AARCH64, equiv.Version(a64_asm(a), 0x100000, "original"),
                       equiv.Version(a64_asm(b), equiv.RECOMPILED_BASE, "recompiled"), sig,
                       callee_sigs=callees or {})


def assert_not_proven(r: equiv.Result):
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


# ------------------------------------------------------------------------------------------ F1: x18

# g clobbers x18, as any Linux callee may (and Apple's kernel does at any system call or preemption).
X18_G = "mov x18, xzr; mov x0, xzr; ret"


@pytest.mark.slow
@pytest.mark.parametrize("target", A64)
def test_f1_x18_kept_across_a_call(tmp_path, target):
    src = asm_fns(target, {"g": X18_G, "f": "stp x29, x30, [sp, #-16]!; mov x29, sp; mov x18, x0; bl @g;"
                                            " add x0, x18, #1; ldp x29, x30, [sp], #16; ret"})
    assert_safe(outcome(tmp_path, target, src, "long g(void);\nlong f(long x) { g(); return x + 1; }\n", ["g"]))


# f(n): n == 0: x18 = 7, return 0; else x18 = n, f(n - 1), h(n), return x18, which the innermost call left at 7.
X18_REC = ("cbz x0, 1f; stp x29, x30, [sp, #-32]!; mov x29, sp; str x19, [sp, #16]; mov x19, x0; mov x18, x0;"
           " sub x0, x19, #1; bl @f; mov x0, x19; bl @h; mov x0, x18; ldr x19, [sp, #16]; ldp x29, x30, [sp], #32;"
           " ret; 1: mov x18, #7; mov x0, #0; ret")


@pytest.mark.slow
@pytest.mark.parametrize("target", A64)
def test_f1_x18_kept_across_a_self_call(tmp_path, target):
    src = "long h(long x) { return x; }\n" + asm_fns(target, {"f": X18_REC})
    rec = "long h(long);\nlong f(long n) { if (n == 0) return 0; f(n - 1); h(n); return n; }\n"
    assert_safe(outcome(tmp_path, target, src, rec, ["h"]))


def test_f1_x18_kept_across_a_self_call_prover():
    """The same at the prover alone, with no outside callee at all (branch offsets written out: no labels)."""
    a = ("cbz x0, #36; stp x29, x30, [sp, #-16]!; mov x29, sp; mov x18, x0; sub x0, x0, #1; bl #-20;"
         " mov x0, x18; ldp x29, x30, [sp], #16; ret; mov x18, #7; mov x0, #0; ret")
    b = ("cbz x0, #44; stp x29, x30, [sp, #-32]!; str x19, [sp, #16]; mov x29, sp; mov x19, x0; sub x0, x0, #1;"
         " bl #-24; mov x0, x19; ldr x19, [sp, #16]; ldp x29, x30, [sp], #32; ret; mov x0, #0; ret")
    assert_not_proven(check_a64(a, b, S(8, [8])))


@pytest.mark.slow
def test_f1_x18_written_on_apple(tmp_path):
    src = asm_fns("aarch64-macho", {"f": "mov x18, x0; add x0, x18, #1; ret"})
    assert_safe(outcome(tmp_path, "aarch64-macho", src, "long f(long x) { return x + 1; }\n"))


# --------------------------------------------------------------------------- F2, F5: leftovers read by a target

@pytest.mark.slow
def test_f2_target_reads_a_mask_register_its_jumper_set(tmp_path):
    src = asm_fns("x86_64-elf", {"t": "kmovw %k1, %eax; ret", "f": "kmovw %edi, %k1; jmp @t"})
    assert_safe(outcome(tmp_path, "x86_64-elf", src, "int t(int);\nint f(int x) { return t(x); }\n", ["t"]))


@pytest.mark.parametrize("code", ["cntp x0, p0, p0.b; ret", "fmov d0, d1; mov z0.d, z1.d; ret"],
                         ids=["p0", "z-high"])
def test_f2_sve_state_is_a_leftover_at_a_tail_jump_target(code):
    out = tail_target(AARCH64, a64_asm(code, "+sve"))
    assert out.verdict == borrow_ni.DEPENDS, out


F5 = {
    "x86_64-elf": {"t": "mov %r10, %rax; ret", "f": "lea 1(%rdi), %r10; jmp @t"},
    "aarch64-elf": {"t": "mov x0, x18; ret", "f": "add x18, x0, #1; b @t"},
    "aarch64-macho": {"t": "mov x0, x18; ret", "f": "add x18, x0, #1; b @t"},
}


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_f5_target_reads_the_static_chain_its_jumper_set(tmp_path, target):
    src = asm_fns(target, F5[target])
    assert_safe(outcome(tmp_path, target, src, "long t(long);\nlong f(long x) { return t(x); }\n", ["t"]))


# ------------------------------------------------------------------------------- F6: the rest of the result

P = "typedef struct { long a, b; } P;\n"
F6_PAIR = {
    "x86_64-elf": {"t": "xor %eax, %eax; mov %r11, %rdx; ret", "f": "lea 1(%rdi), %r11; jmp @t"},
    "aarch64-elf": {"t": "mov x0, xzr; mov x1, x9; ret", "f": "add x9, x0, #1; b @t"},
    "aarch64-macho": {"t": "mov x0, xzr; mov x1, x9; ret", "f": "add x9, x0, #1; b @t"},
}


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_f6_target_returns_a_leftover_in_the_second_result_register(tmp_path, target):
    src = asm_fns(target, F6_PAIR[target])
    assert_safe(outcome(tmp_path, target, src, P + "P t(long);\nP f(long x) { return t(x); }\n", ["t"]))


F6_FLOAT = {
    "x86_64-elf": {"t": "movapd %xmm9, %xmm0; ret", "f": "cvtsi2sd %rdi, %xmm9; jmp @t"},
    "aarch64-elf": {"t": "fmov d0, d17; ret", "f": "scvtf d17, x0; b @t"},
    "aarch64-macho": {"t": "fmov d0, d17; ret", "f": "scvtf d17, x0; b @t"},
}


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_f6_target_returns_a_leftover_as_its_float_result(tmp_path, target):
    src = asm_fns(target, F6_FLOAT[target])
    assert_safe(outcome(tmp_path, target, src, "double t(long);\ndouble f(long x) { return t(x); }\n", ["t"]))


# ---------------------------------------------------------------------------- F7: a leftover handed on

F7 = {
    # t spills the r11 its jumper left and hands g a pointer to it; g reads it.
    "frame-pointer": ("x86_64-elf", {"t": "push %r11; mov %rsp, %rdi; call @g; pop %rcx; ret",
                                     "f": "lea 1(%rdi), %r11; jmp @t"}),
    # t passes it as g's seventh argument, on the stack.
    "stack-argument": ("x86_64-elf", {"t": "sub $8, %rsp; push %r11; call @g7; add $16, %rsp; ret",
                                      "f": "lea 1(%rdi), %r11; jmp @t"}),
    # t divides by it: a divide error exactly when it is 0, which the jumper rules out.
    "divisor": ("x86_64-elf", {"t": "xor %edx, %edx; mov $1, %eax; div %r11; mov $5, %eax; ret",
                               "f": "lea 1(%rdi), %r11; or $1, %r11; jmp @t"}),
    "frame-pointer-a64": ("aarch64-elf", {"t": "stp x29, x30, [sp, #-32]!; mov x29, sp; str x9, [sp, #16];"
                                               " add x0, sp, #16; bl @g; ldp x29, x30, [sp], #32; ret",
                                          "f": "add x9, x0, #1; b @t"}),
    "frame-pointer-a64-macho": ("aarch64-macho", {"t": "stp x29, x30, [sp, #-32]!; mov x29, sp; str x9, [sp, #16];"
                                                       " add x0, sp, #16; bl @g; ldp x29, x30, [sp], #32; ret",
                                                  "f": "add x9, x0, #1; b @t"}),
}
F7_C = ("long g(long *p) { return *p; }\n"
        "long g7(long a, long b, long c, long d, long e, long f, long s) { return s; }\n")


@pytest.mark.slow
@pytest.mark.parametrize("case", F7)
def test_f7_target_hands_a_leftover_on(tmp_path, case):
    target, fns = F7[case]
    src = F7_C + asm_fns(target, fns)
    assert_safe(outcome(tmp_path, target, src, "long t(long);\nlong f(long x) { return t(x); }\n", ["t"]))


# ---------------------------------------------------------------- F3, B: what a tail call hands over in x30

G_INT = "int g(int x) { return x * 3 + 7; }\n"
G_ASM = "add w0, w0, #7; ret"                      # g in the same section, for the conditional branches
F3 = {
    "cbz": ("paciasp; cbz w0, @@g; autiasp; add w0, w0, #1; ret", "if (x == 0) return g(x); return x + 1;"),
    "tbz": ("paciasp; tbz w0, #0, @@g; autiasp; add w0, w0, #1; ret", "if (!(x & 1)) return g(x); return x + 1;"),
    "b.eq": ("paciasp; cmp w0, #0; b.eq @@g; autiasp; add w0, w0, #1; ret", "if (x == 0) return g(x); return x + 1;"),
    "br": ("paciasp; adr16 @g; br x16", "return g(x);"),
}


@pytest.mark.slow
@pytest.mark.parametrize("case", F3)
@pytest.mark.parametrize("target", A64)
def test_f3_tail_call_with_a_signed_return_address(tmp_path, target, case):
    body, c = F3[case]
    src = asm_fns(target, {"g": G_ASM, "f": body})
    assert_safe(outcome(tmp_path, target, src, f"int g(int);\nint f(int x) {{ {c} }}\n", ["g"]))


B = {"b": "mov x30, x1; b @g", "br": "mov x30, x1; adr16 @g; br x16"}


@pytest.mark.parametrize("case", B)
@pytest.mark.parametrize("target", A64)
def test_b_tail_call_with_another_return_address(target, case):
    """The prover alone: while it says PROVEN, the pipeline's fuzzing of the proof runs for many minutes on
    Mach-O (g's stub returns to x1, and the runs spin in replay's callee hook), so this stops at the proof. Its
    fix is a comparison, a COUNTEREXAMPLE, after which the pipeline doesn't fuzz."""
    img = original(G_INT + asm_fns(target, {"f": B[case]}), target)
    r = prove(img, "f", "int g(int);\nint f(int x, long r) { return g(x); }\n", S(4, [4, 8]),
              {img.symbols["g"]: S(4, [4])}, ["g"])
    assert_not_proven(r)


# ------------------------------------------------------------------ C: xpaclri on a value that isn't signed

@pytest.mark.slow
@pytest.mark.parametrize("target", A64)
def test_c_xpaclri_on_a_non_canonical_value(tmp_path, target):
    src = asm_fns(target, {"f": "mov x9, x30; mov x30, x0; xpaclri; mov x0, x30; mov x30, x9; ret"})
    assert_safe(outcome(tmp_path, target, src, "long f(long x) { return x; }\n"))


# ------------------------------------------- A, E: the PAC model, on hand assembly (no C can sign its own slot)

_CALL = "movz x16, #0x20, lsl #16; blr x16"        # g at 0x200000, S(4, [8]): `mov x0, sp` shows it the frame
_VISIBLE = f"sub sp, sp, #16; str x30, [sp]; mov x0, sp; {_CALL}"
A = {
    "visible-slot-ret-noaut": (f"paciasp; {_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; ret",
                               f"{_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [4])),
    "double-aut-after-visible": (f"paciasp; {_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; autiasp; autiasp; ret",
                                 f"{_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [4])),
    "aut-then-retaa-after-visible": (f"paciasp; {_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; autiasp; retaa",
                                     f"{_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [4])),
    "slot-after-call-returned": (f"paciasp; {_VISIBLE}; ldr x0, [sp]; ldr x30, [sp]; add sp, sp, #16; autiasp; ret",
                                 f"{_VISIBLE}; ldr x0, [sp]; ldr x30, [sp]; add sp, sp, #16; ret", S(8, [8])),
    "slot-after-call-compared": (
        f"paciasp; sub sp, sp, #16; str x30, [sp]; mov x19, x1; mov x0, sp; {_CALL}; ldr x8, [sp]; cmp x8, x19;"
        " cset w0, eq; ldr x30, [sp]; add sp, sp, #16; autiasp; ret",
        f"sub sp, sp, #16; str x30, [sp]; mov x19, x1; mov x0, sp; {_CALL}; ldr x8, [sp]; cmp x8, x19;"
        " cset w0, eq; ldr x30, [sp]; add sp, sp, #16; ret", S(4, [8, 8])),
}


@pytest.mark.parametrize("case", A)
def test_a_frame_visible_call_launders_the_signed_slot(case):
    a, b, sig = A[case]
    assert_not_proven(check_a64(a, b, sig, {0x200000: S(4, [8])}))


_ST = "; ".join(f"str x2, [x1, #{8 * i}]" for i in range(6))


def test_e_signed_value_past_the_walk_limit_reaches_a_tail_call():
    a = (f"{_ST}; paciasp; sub sp, sp, #64; str x30, [sp, #16]; and x3, x3, #7; ldr x30, [sp, x3, lsl #3];"
         " add sp, sp, #64; movz x16, #0x20, lsl #16; br x16")
    b = f"{_ST}; sub sp, sp, #64; str x30, [sp, #16]; add sp, sp, #64; movz x16, #0x20, lsl #16; br x16"
    assert_not_proven(check_a64(a, b, S(8, [8, 8, 8, 8]), {0x200000: S(4, [])}))


# ----------------------------------- loops red team (spike/patches/burn/loops-redteam.md): bounds and recursion

LOOP_H = "#include <stdint.h>\n"
SUM = ("int f(const int *p, unsigned n, unsigned m) { int s = 0; for (unsigned i = 0; i < n; i++) s += p[i];"
       " return s; }\n")
_T20 = 0
for _ in range(20):
    _T20 = (_T20 * 3 + 1) & 0xffffffff
# The same sum, then a loop over m the original doesn't have, which flips the result only for m == 20.
EXTRA_LOOP = ("int f(const int *p, unsigned n, unsigned m) { int s = 0; for (unsigned i = 0; i < n; i++) s += p[i];\n"
              f"  uint32_t t = 0; for (unsigned j = 0; j < m; j++) t = t * 3 + 1;\n  if (t == {_T20}u) s += 1;\n"
              "  return s; }\n")
SUM2 = "int f(const int *p, unsigned n) { int s = 0; for (unsigned i = 0; i < n; i++) s += p[i]; return s; }\n"
# The same sum byte by byte (4 trips per original trip), and wrong for n == 3.
SLOWER_LOOP = ("int f(const int *p, unsigned n) { int s = 0;\n"
               "  const unsigned char *b = (const unsigned char *)p; unsigned j = 0;\n"
               "  while (j < 4 * n) { s += (int)((unsigned)b[j] << (8 * (j & 3))); j++;"
               " if (b[j - 1] == 0xA5 && j == 1000000) break; }\n"
               "  if (n == 3) s ^= 1;\n  return s; }\n")


def assert_bound_covers_no_bug(r: equiv.Result, trips: int):
    """No PROVEN, and no BOUNDED(K) whose claim covers an input on which the original's loops run `trips`
    times and the versions differ."""
    assert r.verdict != equiv.PROVEN and not (r.verdict == equiv.BOUNDED and r.bound >= trips), \
        (r.verdict, r.bound, r.reason)


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_loops_f1_a_loop_only_the_recovered_c_has(target):
    img = original(LOOP_H + SUM, target)
    assert_bound_covers_no_bug(prove(img, "f", LOOP_H + EXTRA_LOOP, S(4, [8, 4, 4])), 0)


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_loops_f1b_a_slower_loop_in_the_recovered_c(target):
    img = original(LOOP_H + SUM2, target)
    # loop_bound=4: the byte loop runs 12 trips at n = 3 (cut at any K below 12), and K = 8 takes minutes.
    r = _pair(img, "f", LOOP_H + SLOWER_LOOP, S(4, [8, 4]), {}, []).prove(loop_bound=4)
    assert_bound_covers_no_bug(r, 3)


def _pointer_recursion(frame: int, fp: int) -> bytes:
    """x86-64: f(n) = n ? (*fp)(n - 1) : its own rsp, with a frame of `frame` bytes (tests/test_recursion.py's
    stack-depth attack, the self-call through the pointer at fp)."""
    return bytes([0x48, 0x85, 0xFF, 0x75, 0x04, 0x48, 0x89, 0xE0, 0xC3,          # test rdi; jnz; mov rax, rsp; ret
                  0x48, 0x83, 0xEC, frame, 0x48, 0x8D, 0x7F, 0xFF,              # sub rsp, frame; lea rdi, [rdi-1]
                  0xFF, 0x14, 0x25]) + fp.to_bytes(4, "little") + bytes([0x48, 0x83, 0xC4, frame, 0xC3])


def test_loops_r1_self_call_through_a_function_pointer():
    from drdoom.arch import X86_64
    fp = 0x200000
    r = equiv.check(X86_64, equiv.Version(_pointer_recursion(8, fp), 0x100000, "original"),
                    equiv.Version(_pointer_recursion(24, fp), equiv.RECOMPILED_BASE, "recompiled"), S(8, [8]),
                    rodata=[(fp, (0x100000).to_bytes(8, "little"))])
    assert_not_proven(r)


# ------------------------------------------------------------------------------------------- controls

@pytest.mark.slow
@pytest.mark.parametrize("target", A64)
def test_control_paired_return_address_signing(tmp_path, target):
    """Signed and authenticated around a frame record, no call (with a call g could read the saved, signed x30
    above its stack pointer, which the pipeline labels "stack": PROVEN_ASSUMING; equiv-level controls with a
    call are in tests/test_system_writes.py and below)."""
    src = asm_fns(target, {"f": "paciasp; stp x29, x30, [sp, #-16]!; mov x29, sp; add x0, x0, #1;"
                                " ldp x29, x30, [sp], #16; autiasp; ret"})
    assert_proven(outcome(tmp_path, target, src, "long f(long x) { return x + 1; }\n"))


@pytest.mark.slow
def test_control_x18_untouched_on_linux(tmp_path):
    src = asm_fns("aarch64-elf", {"g": X18_G, "f": "stp x29, x30, [sp, #-32]!; mov x29, sp; str x19, [sp, #16];"
                                                   " mov x19, x0; bl @g; add x0, x19, #1; ldr x19, [sp, #16];"
                                                   " ldp x29, x30, [sp], #32; ret"})
    assert_proven(outcome(tmp_path, "aarch64-elf", src, "long g(void);\nlong f(long x) { g(); return x + 1; }\n",
                          ["g"]))


@pytest.mark.slow
def test_control_x18_scratch_with_no_call_on_linux(tmp_path):
    """On Linux x18 is an ordinary temporary: code that writes and reads it with no call in between is fine."""
    src = asm_fns("aarch64-elf", {"f": "mov x18, x0; add x0, x18, #1; ret"})
    assert_proven(outcome(tmp_path, "aarch64-elf", src, "long f(long x) { return x + 1; }\n"))


TAIL = {"x86_64-elf": "lea 1(%rdi), %rdi; jmp @t", "aarch64-elf": "add x0, x0, #1; b @t",
        "aarch64-macho": "add x0, x0, #1; b @t"}


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_control_tail_jump_to_a_c_function(tmp_path, target):
    src = "long t(long x) { return x * 5 - 3; }\n" + asm_fns(target, {"f": TAIL[target]})
    assert_proven(outcome(tmp_path, target, src, "long t(long);\nlong f(long x) { return t(x + 1); }\n", ["t"]))


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_control_tail_jump_returning_16_bytes(tmp_path, target):
    src = P + "P t(long x) { P p = {x * 3, x - 9}; return p; }\n" + asm_fns(target, {"f": TAIL[target]})
    assert_proven(outcome(tmp_path, target, src, P + "P t(long);\nP f(long x) { return t(x + 1); }\n", ["t"]))


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_control_tail_jump_returning_a_float(tmp_path, target):
    src = "double t(long x) { return (double)x * 0.5; }\n" + asm_fns(target, {"f": TAIL[target]})
    assert_proven(outcome(tmp_path, target, src, "double t(long);\ndouble f(long x) { return t(x + 1); }\n",
                          ["t"]))


R10 = {
    "tail-jump": ("long t(long x) { return x * 5 - 3; }\n", "mov %rdi, %r10; lea 1(%rdi), %rdi; jmp @t",
                  "long t(long);\nlong f(long x) { return t(x + 1); }\n"),
    "call": ("long t(long x) { return x * 5 - 3; }\n",
             "push %rbx; mov %rdi, %rbx; mov %rdi, %r10; call @t; add %rbx, %rax; pop %rbx; ret",
             "long t(long);\nlong f(long x) { return t(x) + x; }\n"),
}


@pytest.mark.slow
@pytest.mark.parametrize("case", R10)
def test_control_r10_written_and_never_read(tmp_path, case):
    c, body, rec = R10[case]
    src = c + asm_fns("x86_64-elf", {"f": body})
    assert_proven(outcome(tmp_path, "x86_64-elf", src, rec, ["t"]))


def test_control_paired_signing_around_a_frame_visible_call():
    """What clang emits for a frame-visible call under pac-ret: A's fix must keep it."""
    a = f"paciasp; {_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; autiasp; ret"
    b = f"{_VISIBLE}; ldr x30, [sp]; add sp, sp, #16; ret"
    r = check_a64(a, b, S(4, [4]), {0x200000: S(4, [8])})
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)


@pytest.mark.slow
@pytest.mark.parametrize("target", ALL)
def test_control_same_loop_in_both_versions(target):
    """loops F1/F1b's fixes must keep this: the same loop, the same trips, at F1b's loop_bound. (A recurrence:
    the plain sum, which clang vectorizes on x86-64, takes over 15 minutes there.)"""
    img = original("int f(const int *p, unsigned n) { int s = 0; for (unsigned i = 0; i < n; i++)"
                   " s = s * 31 + p[i]; return s; }\n", target)
    r = _pair(img, "f", "int f(const int *p, unsigned n) { int s = 0; unsigned i = 0;"
                        " while (i < n) { s = s * 31 + p[i]; i++; } return s; }\n", S(4, [8, 4]), {},
              []).prove(loop_bound=4)
    assert r.verdict in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


FACT = "int fact(int n) { if (n <= 1) return 1; return (n * fact(n - 1)) ^ 5; }\n"


@pytest.mark.parametrize("target", ["x86_64-elf", pytest.param("aarch64-elf", marks=pytest.mark.slow),
                                    pytest.param("aarch64-macho", marks=pytest.mark.slow)])
def test_control_direct_recursion_proved_by_a15(target):
    img = original(FACT, target)
    r = prove(img, "fact", "int fact(int x) { if (x < 2) return 1; int r = fact(x - 1); return (r * x) ^ 5; }\n",
              S(4, [4]))
    assert r.verdict == equiv.PROVEN and any(a.startswith("A15.") for a in r.assumptions), (r.verdict, r.reason)
