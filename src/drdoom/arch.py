"""Per-architecture facts the prover needs: calling convention, stack rules, SLEIGH language id."""

from __future__ import annotations

from dataclasses import dataclass, field


@dataclass(frozen=True)
class Arch:
    name: str
    sleigh: str                      # pypcode language id
    arg_regs: tuple[str, ...]        # integer argument registers, in order
    ret_reg: str
    sp: str
    pc: str
    link_reg: str | None             # register holding the return address at entry (None: on the stack)
    callee_saved: tuple[str, ...]    # must hold their entry values at exit
    caller_saved: tuple[str, ...]    # clobbered by any call
    flags: tuple[str, ...]           # 1-byte flag registers (clobbered by calls)
    seeded: tuple[str, ...]          # registers given named symbolic inputs
    call_pushes_return: bool         # x86 `call` pushes the return address
    stack_align: int
    sp_mod_at_entry: int             # sp % stack_align at function entry
    pointer_bytes: int = 8
    clang_target_elf: str = ""
    extra_cflags: tuple[str, ...] = field(default_factory=tuple)
    # Vector/FP registers a call may change (each gets a fresh per-version value after a call).
    vector_caller_saved: tuple[str, ...] = field(default_factory=tuple)
    ret_reg2: str = ""               # second half of a 9-16 byte return value
    # Floating-point ABI (spike/floats/PLAN.md section 7). vector_regs: the 128-bit vector registers, each a
    # named symbolic input at entry (in_XMM0, in_q0). vector_arg_regs: vector register i carries the i-th
    # float/double argument (Signature.float_args) and, for i < len(vector_ret_regs), part of a float result.
    # vector_callee_saved: what a callee preserves of them (arm64: the low 8 bytes of v8-v15, d8-d15).
    vector_regs: tuple[str, ...] = field(default_factory=tuple)
    vector_arg_regs: tuple[str, ...] = field(default_factory=tuple)
    vector_ret_regs: tuple[str, ...] = field(default_factory=tuple)
    vector_callee_saved: tuple[str, ...] = field(default_factory=tuple)


_X = tuple(f"x{i}" for i in range(31))

AARCH64 = Arch(
    name="aarch64",
    sleigh="AARCH64:LE:64:v8A",
    arg_regs=_X[:8],
    ret_reg="x0",
    sp="sp",
    pc="pc",
    link_reg="x30",
    # x29 (frame pointer) is callee-saved. x18 is caller-saved on Linux (a temporary any callee may use) and
    # the platform register on Apple targets (the kernel zeroes it at any moment): either way a call may change
    # it (merge4-redteam F1). Writes to it are refused on Apple (symex.writable_registers).
    callee_saved=tuple(f"x{i}" for i in range(19, 30)) + ("sp",),
    caller_saved=tuple(f"x{i}" for i in range(0, 19)),
    flags=("NG", "ZR", "CY", "OV"),
    seeded=_X + ("sp", "NG", "ZR", "CY", "OV"),
    call_pushes_return=False,
    stack_align=16,
    sp_mod_at_entry=0,
    clang_target_elf="aarch64-linux-gnu",
    # Match Apple's arm64 ABI where it differs from Linux AAPCS64.
    extra_cflags=("-fsigned-char", "-ffixed-x18"),
    # v0-v7 and v16-v31 are caller-saved; v8-v15 keep only their low 64 bits (d8-d15) across calls.
    vector_caller_saved=tuple(f"q{i}" for i in (*range(8), *range(16, 32))),
    ret_reg2="x1",
    vector_regs=tuple(f"q{i}" for i in range(32)),
    vector_arg_regs=tuple(f"q{i}" for i in range(8)),
    vector_ret_regs=tuple(f"q{i}" for i in range(4)),          # a homogeneous aggregate of up to 4
    vector_callee_saved=tuple(f"d{i}" for i in range(8, 16)),
)

_X86_GPR = ("RAX", "RBX", "RCX", "RDX", "RSI", "RDI", "RBP", "RSP",
            "R8", "R9", "R10", "R11", "R12", "R13", "R14", "R15")

X86_64 = Arch(
    name="x86_64",
    sleigh="x86:LE:64:default",
    arg_regs=("RDI", "RSI", "RDX", "RCX", "R8", "R9"),
    ret_reg="RAX",
    sp="RSP",
    pc="RIP",
    link_reg=None,
    callee_saved=("RBX", "RBP", "R12", "R13", "R14", "R15", "RSP"),
    caller_saved=("RAX", "RCX", "RDX", "RSI", "RDI", "R8", "R9", "R10", "R11"),
    flags=("CF", "PF", "AF", "ZF", "SF", "OF"),
    seeded=_X86_GPR + ("CF", "PF", "AF", "ZF", "SF", "OF", "DF"),
    call_pushes_return=True,
    stack_align=16,
    sp_mod_at_entry=8,               # the call pushed 8 bytes onto a 16-aligned stack
    clang_target_elf="x86_64-linux-gnu",
    extra_cflags=(),
    vector_caller_saved=tuple(f"ZMM{i}" for i in range(16)),   # SysV: every vector register
    ret_reg2="RDX",
    vector_regs=tuple(f"XMM{i}" for i in range(16)),
    vector_arg_regs=tuple(f"XMM{i}" for i in range(8)),
    vector_ret_regs=("XMM0", "XMM1"),                          # struct {double, double}
)

ARCHES = {a.name: a for a in (AARCH64, X86_64)}
