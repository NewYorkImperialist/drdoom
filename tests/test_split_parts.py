"""A jump into a part of a function, not a function (GCC red team R1, spike/redteam-x86/REDTEAM.md).

GCC moves a function's unlikely code to `f.cold` (in .text.unlikely, which GNU ld places below the parent) and
jumps there with live values in registers no call passes: RAX, R10, R11, the flags, the red zone. The prover
took every jump out of the function for an ABI tail call and compared only what a call passes, so a rewrite
that "tail-calls" the cold part with junk in EAX was plain PROVEN. Now a call or jump to a cold part, or into
a known function past its entry, is refused (verify.Pair.call_refusal).

The originals are the GCC -O2 output written as assembly (no GCC here): f computes y = 3x in EAX and jumps
to f.cold for x < 0, which passes EAX on to report.
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.symex import Signature as S
from tests.helpers import original, prove

REPORT = "int g;\n__attribute__((noinline)) int report(int v) { g = v; return v; }\n"
X86 = (REPORT + '__asm__(".intel_syntax noprefix\\n"\n'
       '".type f.cold,@function\\nf.cold:\\n mov edi, eax\\n call report\\n or eax, -1\\n ret\\n.size f.cold, .-f.cold\\n"\n'
       '".globl f_cold\\n.set f_cold, f.cold\\n"\n'
       '".globl f\\n.type f,@function\\nf:\\n lea eax, [rdi+rdi*2]\\n test edi, edi\\n js f.cold\\n ret\\n'
       '.size f, .-f\\n"\n".att_syntax\\n");\n')
A64 = (REPORT + '__asm__(".type f.cold,%function\\nf.cold:\\n mov w0, w1\\n stp x29, x30, [sp, #-16]!\\n'
       ' bl report\\n mov w0, #-1\\n ldp x29, x30, [sp], #16\\n ret\\n.size f.cold, .-f.cold\\n"\n'
       '".globl f_cold\\n.set f_cold, f.cold\\n"\n'
       '".globl f\\n.type f,%function\\nf:\\n add w1, w0, w0, lsl #1\\n tbnz w0, #31, f.cold\\n mov w0, w1\\n ret\\n'
       '.size f, .-f\\n");\n')
ORIG = {"x86_64-elf": X86, "aarch64-elf": A64}
REC = "extern int f_cold(int x);\nint f(int x) { if (x < 0) return f_cold(x); return x * 3; }\n"


@pytest.mark.parametrize("target", sorted(ORIG))
def test_r1_jump_into_a_cold_part_is_refused(target):
    img = original(ORIG[target], target)
    r = prove(img, "f", REC, S(4, [4]), {img.symbols["f_cold"]: S(4, [4])}, ["f_cold"])
    assert r.verdict == equiv.UNSUPPORTED, (r.verdict, r.relaxed, r.reason)
    assert "cold part" in r.reason, r.reason


MID = ('__asm__(".intel_syntax noprefix\\n.globl h\\n.type h,@function\\nh:\\n nop\\nh_mid:\\n lea eax, [rdi+1]\\n ret\\n.size h, .-h\\n"\n'
       '".globl f\\n.type f,@function\\nf:\\n jmp h_mid\\n.size f, .-f\\n.att_syntax\\n");\n')


def test_r1_jump_into_the_middle_of_a_function_is_refused():
    img = original(MID, "x86_64-elf")
    r = prove(img, "f", "int h(int);\nint f(int x) { return h(x); }\n", S(4, [4]),
              {img.symbols["h"]: S(4, [4])}, ["h"])
    assert r.verdict == equiv.UNSUPPORTED, (r.verdict, r.relaxed, r.reason)
    assert "inside h" in r.reason, r.reason


TAIL = ("__attribute__((noinline)) int h(int v) { __asm__ volatile(\"\" : \"+r\"(v)); return v + 1; }\n"
        "int f(int x) { return h(x * 3); }\n")


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf", "aarch64-macho"])
def test_r1_twin_tail_call_to_a_function_is_proven(target):
    img = original(TAIL, target)
    r = prove(img, "f", "int h(int);\nint f(int x) { return h(x * 3); }\n", S(4, [4]),
              {img.symbols["h"]: S(4, [4])}, ["h"])
    assert r.verdict == equiv.PROVEN, (r.verdict, r.relaxed, r.reason)
