"""symex.convention_breaks follows callee-saved registers' entry values through the stack (review5 F6).

The scan used to count a register as saved only when a STORE's value varnode was that register. x86 `push` and
arm64 `stp` copy the register into a temporary first and store that, so no save was ever seen: every callee
that saves a callee-saved register and then writes it was refused, which covers most non-leaf callees (and
every self-call after the recursion merge). The scan now follows where each entry value is: a save counts
while its stack slot still holds the value, and a load from the slot moves the value to the register it loads.
"""

from __future__ import annotations

import pytest

from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import BOUNDED, PROVEN
from drdoom.symex import Signature as S
from drdoom.symex import convention_breaks
from tests.helpers import original, prove

# (machine code, assembly it encodes, None if the code keeps the convention, else a word of the break it reports)
X86 = [
    ("5389fb", "push rbx; mov ebx, edi", None),
    ("5389fb5bc3", "push rbx; mov ebx, edi; pop rbx; ret", None),
    ("4883ec1848895c240889fb488b5c24084883c418c3",
     "sub rsp, 24; mov [rsp+8], rbx; mov ebx, edi; mov rbx, [rsp+8]; add rsp, 24; ret", None),
    ("48895c24f889fb488b5c24f8c3", "mov [rsp-8], rbx; mov ebx, edi; mov rbx, [rsp-8]; ret (red zone)", None),
    ("534883ec1089fb64488b0425280000004889442408488907",
     "push rbx; sub rsp, 16; mov ebx, edi; mov rax, fs:[0x28]; mov [rsp+8], rax; mov [rdi], rax", None),
    ("554889e5535089fb488b5df84883c4085b5dc3",
     "push rbp; mov rbp, rsp; push rbx; push rax; mov ebx, edi; mov rbx, [rbp-8]; add rsp, 8; pop rbx; pop rbp; ret",
     None),
    ("89fb", "mov ebx, edi", "without saving"),
    ("53415c", "push rbx; pop r12", "R12 without saving"),
    ("534883c4085789f3", "push rbx; add rsp, 8; push rdi; mov ebx, esi", "overwritten or freed"),
    ("5389f34883c40857", "push rbx; mov ebx, esi; add rsp, 8; push rdi", "overwritten or freed"),
    ("5389fb48890424", "push rbx; mov ebx, edi; mov [rsp], rax", "overwritten or freed"),
    ("415453415c5bc3", "push r12; push rbx; pop r12; pop rbx; ret", "returns with"),
    ("4883ec1848895c240889fb488b5c24104883c418c3",
     "sub rsp, 24; mov [rsp+8], rbx; mov ebx, edi; mov rbx, [rsp+16]; add rsp, 24; ret", "returns with"),
    ("535789f35b59c3", "push rbx; push rdi; mov ebx, esi; pop rbx; pop rcx; ret", "returns with"),
    ("554889e5535089fbc9c3", "push rbp; mov rbp, rsp; push rbx; push rax; mov ebx, edi; leave; ret", "returns with"),
    ("5389fb488d0434488910", "push rbx; mov ebx, edi; lea rax, [rsp+rsi]; mov [rax], rdx", "overwritten or freed"),
    ("5389fb4883c408e800000000", "push rbx; mov ebx, edi; add rsp, 8; call", "overwritten or freed"),
    ("5389fb4881c4c8000000", "push rbx; mov ebx, edi; add rsp, 200", "overwritten or freed"),
    ("554889e55389fb488945f8", "push rbp; mov rbp, rsp; push rbx; mov ebx, edi; mov [rbp-8], rax",
     "overwritten or freed"),
    ("5389fb488927488b06488910", "push rbx; mov ebx, edi; mov [rdi], rsp; mov rax, [rsi]; mov [rax], rdx",
     "overwritten or freed"),
    ("48897c2408c3", "mov [rsp+8], rdi; ret", "caller's stack frame (sp+8"),
]
ARM64 = [
    ("fd7bbea9f44f01a9fd030091f303002a", "stp x29, x30, [sp, #-32]!; stp x20, x19, [sp, #16]; mov x29, sp; mov w19, w0",
     None),
    ("f44fbfa9f30300aaf44fc1a8c0035fd6", "stp x20, x19, [sp, #-16]!; mov x19, x0; ldp x20, x19, [sp], #16; ret", None),
    ("f30f1ff8f30300aaf30741f8c0035fd6", "str x19, [sp, #-16]!; mov x19, x0; ldr x19, [sp], #16; ret", None),
    ("3f2303d5fd7bbea9f44f01a9fd030091f30300aa410000b9",
     "paciasp; stp x29, x30, [sp, #-32]!; stp x20, x19, [sp, #16]; mov x29, sp; mov x19, x0; str w1, [x2]", None),
    ("f30300aa", "mov x19, x0", "without saving"),
    ("f44fbfa9f30300aaf353c1a8c0035fd6", "stp x20, x19, [sp, #-16]!; mov x19, x0; ldp x19, x20, [sp], #16; ret",
     "x19"),
    ("f44fbfa9ff430091f30300aa", "stp x20, x19, [sp, #-16]!; add sp, sp, #16; mov x19, x0", "overwritten or freed"),
    ("ff8300d1f44f01a9f30300aae10f00f9", "sub sp, sp, #32; stp x20, x19, [sp, #16]; mov x19, x0; str x1, [sp, #24]",
     "overwritten or freed"),
    ("ffc300d1fd7b02a9fd830091f44f01a9f30300aaa1831ff8f44f41a9fd7b42a9ffc30091c0035fd6",
     ("sub sp, sp, #48; stp x29, x30, [sp, #32]; add x29, sp, #32; stp x20, x19, [sp, #16]; mov x19, x0; "
      "stur x1, [x29, #-8]; ldp ...; ret"), "overwritten or freed"),
    ("f44fbfa9f30300aae80300910801018b020100f9",
     "stp x20, x19, [sp, #-16]!; mov x19, x0; mov x8, sp; add x8, x8, x1; str x2, [x8]", "overwritten or freed"),
]


@pytest.mark.parametrize("arch,code,text,want", [(X86_64, *c) for c in X86] + [(AARCH64, *c) for c in ARM64],
                         ids=[c[1] for c in X86 + ARM64])
def test_scan(arch, code, text, want):
    got = convention_breaks(arch, bytes.fromhex(code), 0x1000)
    if want is None:
        assert got == [], got
    else:
        assert got and want in got[0], got


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_ordinary_non_leaf_callee_is_not_refused(target):
    src = ("__attribute__((noinline)) int h(int n) { static volatile int s; s = n; return s; }\n"
           "__attribute__((noinline)) int g(int n) { int a = h(n); return a * n + h(n + 1); }\n"
           "int f(int x) { return g(x) + 1; }\n")
    img = original(src, target)
    r = prove(img, "f", "extern int g(int);\nint f(int x) { return g(x) + 1; }\n", S(4, [4]),
              {img.symbols["g"]: S(4, [4])}, ["g"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)


# OUT saves a callee-saved register, so a scan that only looks for the save accepts it, but OUT returns with that
# register changed. The original f keeps b on the stack across the call; the recompiled f keeps it in a
# callee-saved register (rbx / x19), so on hardware the two differ, while the prover (every callee is a C
# function) would call them equal.
_OUT = {
    "x86_64-elf": " pushq %rbx\\n movq %rdi, %rbx\\n addq $8, %rsp\\n movq %rdi, %rax\\n ret\\n",
    "aarch64-elf": " stp x19, x20, [sp, #-16]!\\n mov x19, x0\\n ldp x20, x19, [sp], #16\\n ret\\n",
}
_F = {
    "x86_64-elf": " pushq %rsi\\n call OUT\\n popq %rcx\\n addq %rcx, %rax\\n ret\\n",
    "aarch64-elf": " stp x29, x30, [sp, #-32]!\\n str x1, [sp, #16]\\n bl OUT\\n ldr x1, [sp, #16]\\n"
                   " add x0, x0, x1\\n ldp x29, x30, [sp], #32\\n ret\\n",
}


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_callee_that_saves_but_does_not_restore_is_refused(target):
    fn = "%function" if target.startswith("aarch64") else "@function"
    src = "".join(f'__asm__(".globl {n}\\n.type {n},{fn}\\n.p2align 2\\n{n}:\\n{body}.size {n}, .-{n}\\n");\n'
                  for n, body in (("OUT", _OUT[target]), ("f", _F[target])))
    img = original(src, target)
    rec = "long OUT(long a);\nlong f(long a, long b) { return OUT(a) + b; }\n"
    r = prove(img, "f", rec, S(8, [8, 8]), {img.symbols["OUT"]: S(8, [8])}, ["OUT"])
    assert r.verdict not in (PROVEN, BOUNDED), (r.verdict, r.reason)
    assert "returns with callee-saved" in (r.reason or "") or "overwritten or freed" in (r.reason or ""), r.reason
