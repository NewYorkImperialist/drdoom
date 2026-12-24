"""Float fixes and refusals in sleigh_fixes (spike/floats/PLAN.md section 6, step 1 of its plan).

Ghidra describes several arm64 and x86-64 float instructions wrongly. Each fixed instruction is lifted, patched
and evaluated concretely here with IEEE arithmetic and the architecture's NaN rules (the semantics the symbolic
executor has to give the float P-code ops, spike/floats/PLAN.md sections 4-5), then compared bit for bit with
the real chip on edge inputs (NaN payloads, signalling NaNs, inf*0, signed zeros, subnormals, halves,
conversion limits):

  * arm64: Unicorn always (it matched the M1 on every arm64 float case in the plan), and the M1 itself when
    the tests run on Apple silicon (a generated harness that runs the very instruction words lifted here);
  * x86-64: the CPU, natively or under Rosetta 2, when clang can build an x86-64 harness.

Instructions whose P-code can't be fixed with ordinary P-code ops are refused: the patch replaces them with a
`drdoom_refused: <reason>` CALLOTHER, which the executor rejects as UNSUPPORTED.
"""

from __future__ import annotations

import ctypes
import math
import platform
import random
import shutil
import struct
import subprocess
import sys
import tempfile
from functools import cache
from pathlib import Path

import pypcode
import pytest
import unicorn as uc
import z3
from unicorn import arm64_const as A64
from unicorn import x86_const as X86

from drdoom import equiv, sleigh_fixes
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import PROVEN, UNSUPPORTED
from drdoom.symex import Signature as S

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

OP = pypcode.OpCode
LANG = {"aarch64": AARCH64.sleigh, "x86_64": X86_64.sleigh}

# Instruction words (llvm-mc). Inputs in d1/s1, d2/s2, d3/s3 (x86: xmm1); results in d0/s0/x0/w0 (x86: rax).
A64_INSNS = {
    "fmadd d0, d1, d2, d3": 0x1f420c20, "fmadd s0, s1, s2, s3": 0x1f020c20,
    "fmsub d0, d1, d2, d3": 0x1f428c20, "fmsub s0, s1, s2, s3": 0x1f028c20,
    "fnmadd d0, d1, d2, d3": 0x1f620c20, "fnmadd s0, s1, s2, s3": 0x1f220c20,
    "fnmsub d0, d1, d2, d3": 0x1f628c20, "fnmsub s0, s1, s2, s3": 0x1f228c20,
    "frintz d0, d1": 0x1e65c020, "frintz s0, s1": 0x1e25c020,
    "frintm d0, d1": 0x1e654020, "frintm s0, s1": 0x1e254020,
    "frintp d0, d1": 0x1e64c020, "frintp s0, s1": 0x1e24c020,
    "frinta d0, d1": 0x1e664020, "frinta s0, s1": 0x1e264020,
    "frintn d0, d1": 0x1e644020, "frintn s0, s1": 0x1e244020,
    "frintx d0, d1": 0x1e674020, "frintx s0, s1": 0x1e274020,
    "frinti d0, d1": 0x1e67c020, "frinti s0, s1": 0x1e27c020,
    "fcvtzs w0, d1": 0x1e780020, "fcvtzs w0, s1": 0x1e380020, "fcvtzs x0, d1": 0x9e780020,
    "fcvtzs x0, s1": 0x9e380020, "fcvtzu w0, d1": 0x1e790020, "fcvtzu w0, s1": 0x1e390020,
    "fcvtzu x0, d1": 0x9e790020, "fcvtzu x0, s1": 0x9e390020, "fcvtas w0, d1": 0x1e640020,
    "fcvtas w0, s1": 0x1e240020, "fcvtas x0, d1": 0x9e640020, "fcvtas x0, s1": 0x9e240020,
    "fcvtau w0, d1": 0x1e650020, "fcvtau w0, s1": 0x1e250020, "fcvtau x0, d1": 0x9e650020,
    "fcvtau x0, s1": 0x9e250020, "fcvtms w0, d1": 0x1e700020, "fcvtms w0, s1": 0x1e300020,
    "fcvtms x0, d1": 0x9e700020, "fcvtms x0, s1": 0x9e300020, "fcvtmu w0, d1": 0x1e710020,
    "fcvtmu w0, s1": 0x1e310020, "fcvtmu x0, d1": 0x9e710020, "fcvtmu x0, s1": 0x9e310020,
    "fcvtns w0, d1": 0x1e600020, "fcvtns w0, s1": 0x1e200020, "fcvtns x0, d1": 0x9e600020,
    "fcvtns x0, s1": 0x9e200020, "fcvtnu w0, d1": 0x1e610020, "fcvtnu w0, s1": 0x1e210020,
    "fcvtnu x0, d1": 0x9e610020, "fcvtnu x0, s1": 0x9e210020, "fcvtps w0, d1": 0x1e680020,
    "fcvtps w0, s1": 0x1e280020, "fcvtps x0, d1": 0x9e680020, "fcvtps x0, s1": 0x9e280020,
    "fcvtpu w0, d1": 0x1e690020, "fcvtpu w0, s1": 0x1e290020, "fcvtpu x0, d1": 0x9e690020,
    "fcvtpu x0, s1": 0x9e290020,
    "fcvtzs d0, d1": 0x5ee1b820, "fcvtzu s0, s1": 0x7ea1b820, "fcvtns d0, d1": 0x5e61a820,
    "fcvtau s0, s1": 0x7e21c820,
    "fcvtzs x0, d1, #3": 0x9e58f420, "fcvtzu w0, s1, #5": 0x1e19ec20, "fcvtzs w0, d1, #31": 0x1e588420,
    "fmin d0, d1, d2": 0x1e625820, "fmin s0, s1, s2": 0x1e225820,
    "fmax d0, d1, d2": 0x1e624820, "fmax s0, s1, s2": 0x1e224820,
    "fminnm d0, d1, d2": 0x1e627820, "fminnm s0, s1, s2": 0x1e227820,
    "fmaxnm d0, d1, d2": 0x1e626820, "fmaxnm s0, s1, s2": 0x1e226820,
    # Integer to float: lifted right (left unchanged), checked here too; the source is x1/w1.
    "scvtf d0, x1": 0x9e620020, "ucvtf d0, x1": 0x9e630020, "scvtf s0, x1": 0x9e220020,
    "ucvtf s0, x1": 0x9e230020, "scvtf s0, w1": 0x1e220020, "ucvtf d0, w1": 0x1e630020,
    "scvtf s0, w1, #32": 0x1e028020, "ucvtf d0, x1, #3": 0x9e43f420,
}
FMA = [k for k in A64_INSNS if k.split()[0] in ("fmadd", "fmsub", "fnmadd", "fnmsub")]
FRINT = [k for k in A64_INSNS if k.startswith("frint")]
FCVT = [k for k in A64_INSNS if k.startswith("fcvt")]
MINMAX = [k for k in A64_INSNS if k.split()[0] in ("fmin", "fmax", "fminnm", "fmaxnm")]
INT2FLOAT = [k for k in A64_INSNS if k.split()[0] in ("scvtf", "ucvtf")]

X86_INSNS = {
    "cvtsd2si rax, xmm1": "f2480f2dc1", "cvtsd2si eax, xmm1": "f20f2dc1",
    "cvtss2si rax, xmm1": "f3480f2dc1", "cvtss2si eax, xmm1": "f30f2dc1",
    "vcvtsd2si rax, xmm1": "c4e1fb2dc1", "vcvtsd2si eax, xmm1": "c5fb2dc1",
    "vcvtss2si rax, xmm1": "c4e1fa2dc1", "vcvtss2si eax, xmm1": "c5fa2dc1",
    "cvttsd2si rax, xmm1": "f2480f2cc1", "cvttsd2si eax, xmm1": "f20f2cc1",
    "cvttss2si rax, xmm1": "f3480f2cc1", "cvttss2si eax, xmm1": "f30f2cc1",
    "vcvttsd2si rax, xmm1": "c4e1fb2cc1", "vcvttss2si eax, xmm1": "c5fa2cc1",
}

# Refused: (arch, text, encoding, a word the reason must contain).
REFUSED = [
    ("aarch64", "fmla v0.2d, v1.2d, v2.2d", 0x4e62cc20, "vector"),
    ("aarch64", "fmls v0.2d, v1.2d, v2.2d", 0x4ee2cc20, "vector"),
    ("aarch64", "fmla d0, d1, v2.d[1]", 0x5fc21820, "vector"),
    ("aarch64", "fadd v0.2d, v1.2d, v2.2d", 0x4e62d420, "vector"),
    ("aarch64", "faddp d0, v1.2d", 0x7e70d820, "vector"),
    ("aarch64", "frintm v0.2d, v1.2d", 0x4e619820, "vector"),
    ("aarch64", "fadd h0, h1, h2", 0x1ee22820, "2-byte"),
    ("aarch64", "fmadd h0, h1, h2, h3", 0x1fc20c20, "2-byte"),
    ("aarch64", "frintm h0, h1", 0x1ee54020, "2-byte"),
    ("aarch64", "fcvtzs w0, h1", 0x1ef80020, "2-byte"),
    ("aarch64", "fjcvtzs w0, d1", 0x1e7e0020, "fjcvtzs"),
    ("aarch64", "frint32x d0, d1", 0x1e68c020, "frint32x"),
    ("aarch64", "fcvtxn s0, d1", 0x7e616820, "round-to-odd"),
    ("aarch64", "fmulx d0, d1, d2", 0x5e62dc20, "not been checked"),
    ("aarch64", "fabd d0, d1, d2", 0x7ee2d420, "not been checked"),
    ("aarch64", "fcvtzs d0, d1, #10", 0x5f76fc20, "fixed-point"),
    ("aarch64", "fcvtzu s0, s1, #5", 0x7f3bfc20, "fixed-point"),
    ("aarch64", "fcvtzs x0, d1, #63", 0x9e580420, "scale factor"),
    ("aarch64", "scvtf d0, x1, #64", 0x9e420020, "scale factor"),
    ("aarch64", "msr fpcr, x0", 0xd51b4400, "fpcr"),
    ("aarch64", "mrs x0, fpsr", 0xd53b4420, "fpsr"),
    ("x86_64", "vfmadd231sd xmm0, xmm1, xmm2", "c4e2f1b9c2", "FMA3"),
    ("x86_64", "vfmadd132ps xmm0, xmm1, xmm2", "c4e27198c2", "FMA3"),
    ("x86_64", "vfnmsub213sd xmm0, xmm1, xmm2", "c4e2f1afc2", "FMA3"),
    ("x86_64", "vfmaddsub231pd xmm0, xmm1, xmm2", "c4e2f1b6c2", "FMA3"),
    ("x86_64", "vaddsd xmm0, xmm1, xmm2", "c5f358c2", "127:64"),
    ("x86_64", "vmulss xmm0, xmm1, xmm2", "c5f259c2", "127:64"),
    ("x86_64", "cvtps2dq xmm0, xmm1", "660f5bc1", "MXCSR"),
    ("x86_64", "cvtpd2dq xmm0, xmm1", "f20fe6c1", "MXCSR"),
    ("x86_64", "fld qword ptr [rdi]", "dd07", "10-byte"),
    ("x86_64", "fadd st(0), st(1)", "d8c1", "10-byte"),
    ("x86_64", "frndint", "d9fc", "10-byte"),
    ("x86_64", "ldmxcsr dword ptr [rdi]", "0fae17", "MXCSR"),
    ("x86_64", "stmxcsr dword ptr [rdi]", "0fae1f", "MXCSR"),
    ("x86_64", "addpd xmm0, xmm1", "660f58c1", "not been checked"),
    # Writes to the floating-point status or state that callers can see (review round 4): refused, as reads are.
    ("aarch64", "msr fpsr, x0", 0xd51b4420, "fpsr"),
    ("aarch64", "msr fpsr, xzr", 0xd51b443f, "fpsr"),
    ("x86_64", "fnclex", "dbe2", "x87"),
    ("x86_64", "fninit", "dbe3", "x87"),
    ("x86_64", "fldcw word ptr [rdi]", "d92f", "x87"),
    ("x86_64", "fnstcw word ptr [rdi]", "d93f", "x87"),
    ("x86_64", "fnstsw ax", "dfe0", "x87"),
    ("x86_64", "fnsave [rdi]", "dd37", "x87"),
    ("x86_64", "frstor [rdi]", "dd27", "x87"),
    ("x86_64", "fldenv [rdi]", "d927", "x87"),
    ("x86_64", "fnstenv [rdi]", "d937", "x87"),
    ("x86_64", "fxch st(1)", "d9c9", "x87"),
    ("x86_64", "emms", "0f77", "x87"),
]

# Checked against the chip in spike/floats (section 6.7) and lifted right: left exactly as Ghidra lifts them.
UNCHANGED = [
    ("aarch64", "mrs x0, fpcr", 0xd53b4400),
    ("aarch64", "fadd d0, d1, d2", 0x1e622820), ("aarch64", "fcvt s0, d1", 0x1e624020),
    ("aarch64", "scvtf d0, x1", 0x9e620020), ("aarch64", "ucvtf s0, w1", 0x1e230020),
    ("aarch64", "fcsel d0, d1, d2, gt", 0x1e62cc20), ("aarch64", "fcmp d0, d1", 0x1e612000),
    ("aarch64", "fnmul s0, s1, s2", 0x1e228820), ("aarch64", "fsqrt d0, d1", 0x1e61c020),
    ("x86_64", "addsd xmm0, xmm1", "f20f58c1"), ("x86_64", "minsd xmm0, xmm1", "f20f5dc1"),
    ("x86_64", "cvtsi2sd xmm0, rax", "f2480f2ac0"), ("x86_64", "ucomisd xmm0, xmm1", "660f2ec1"),
    ("x86_64", "cmpltsd xmm0, xmm1", "f20fc2c101"), ("x86_64", "sqrtss xmm0, xmm1", "f30f51c1"),
    ("x86_64", "cvtsd2ss xmm0, xmm1", "f20f5ac1"), ("x86_64", "maxss xmm0, xmm1", "f30f5fc1"),
]


def code_of(arch: str, enc) -> bytes:
    return enc.to_bytes(4, "little") if arch == "aarch64" else bytes.fromhex(enc)


@cache
def ctx_of(arch: str) -> pypcode.Context:
    return pypcode.Context(LANG[arch])


def lifted(arch: str, enc) -> tuple[list, list]:
    """(Ghidra's ops, the patched ops) for one instruction, IMARK dropped (as Program.insn does)."""
    ctx, code = ctx_of(arch), code_of(arch, enc)
    ops = [o for o in ctx.translate(code, 0x1000, max_instructions=1).ops if o.opcode != OP.IMARK]
    d = ctx.disassemble(code, 0x1000, max_instructions=1).instructions[0]
    return ops, sleigh_fixes.patch(arch, d.mnem, d.body, list(ops), ctx.registers)


def userop(o) -> str | None:
    return o.inputs[0].getUserDefinedOpName() if o.opcode == OP.CALLOTHER else None


# --------------------------------------------------------------------------- IEEE helpers on bit patterns

def fmt(n: int) -> tuple[int, int]:
    """(exponent bits, fraction bits) of an n-byte float."""
    return (11, 52) if n == 8 else (8, 23)


def is_nan(v: int, n: int) -> bool:
    e, m = fmt(n)
    return (v >> m) & ((1 << e) - 1) == (1 << e) - 1 and v & ((1 << m) - 1) != 0


def is_snan(v: int, n: int) -> bool:
    return is_nan(v, n) and not (v >> (fmt(n)[1] - 1)) & 1


def quiet(v: int, n: int) -> int:
    return v | (1 << (fmt(n)[1] - 1))


def is_inf(v: int, n: int) -> bool:
    e, m = fmt(n)
    return v & ((1 << (8 * n - 1)) - 1) == ((1 << e) - 1) << m


def is_zero(v: int, n: int) -> bool:
    return v & ((1 << (8 * n - 1)) - 1) == 0


def to_f(v: int, n: int) -> float:
    return struct.unpack("<d" if n == 8 else "<f", v.to_bytes(n, "little"))[0]


def from_f(x: float, n: int) -> int:
    """Bits of x (a non-NaN Python float) rounded to n bytes, round-to-nearest-even."""
    if n == 4:
        x = ctypes.c_float(x).value          # C double -> float: one correct rounding
        return struct.unpack("<I", struct.pack("<f", x))[0]
    return struct.unpack("<Q", struct.pack("<d", x))[0]


def default_nan(arch: str, n: int) -> int:
    if arch == "x86_64":
        return 0xFFC00000 if n == 4 else 0xFFF8000000000000
    return 0x7FC00000 if n == 4 else 0x7FF8000000000000


def nan_result(arch: str, n: int, operands: list[int]) -> int | None:
    """The NaN an arithmetic op returns when an operand is NaN, operands in the chip's priority order."""
    if arch == "aarch64":                    # FPProcessNaNs (FPCR.DN = 0): signalling first, then quiet
        for o in operands:
            if is_snan(o, n):
                return quiet(o, n)
        for o in operands:
            if is_nan(o, n):
                return o
        return None
    for o in operands:                       # x86 SSE: the first NaN operand, quieted
        if is_nan(o, n):
            return quiet(o, n)
    return None


def fma_value(n: int, x: int, y: int, z: int) -> int | None:
    """round(x*y + z) once (z3's IEEE fused multiply-add), or None if the result is NaN."""
    srt = z3.Float32() if n == 4 else z3.Float64()
    f = [z3.fpBVToFP(z3.BitVecVal(v, 8 * n), srt) for v in (x, y, z)]
    e = z3.fpFMA(z3.RNE(), *f)
    if z3.is_true(z3.simplify(z3.fpIsNaN(e))):
        return None
    return z3.simplify(z3.fpToIEEEBV(e)).as_long()


def int_to_float(v: int, n: int) -> int:
    """The integer v rounded to an n-byte float (round to nearest even), exactly."""
    if v == 0:
        return 0
    p = 53 if n == 8 else 24
    mag, sign = abs(v), (1 << (8 * n - 1)) if v < 0 else 0
    shift = max(mag.bit_length() - p, 0)
    q, rem = divmod(mag, 1 << shift)
    half = (1 << shift) >> 1
    if shift and (rem > half or (rem == half and q & 1)):
        q += 1
    return from_f(float(q << shift), n) | sign        # q << shift has at most p significant bits


def round_integral(x: float, up: bool) -> float:
    """floor (up=False) or ceil of a finite, non-zero float, as a float with the sign of zero kept."""
    if abs(x) >= 2.0 ** 52:
        return x
    r = float(math.ceil(x) if up else math.floor(x))
    return math.copysign(0.0, x) if r == 0 else r


# --------------------------------------------------------------------------- concrete P-code

class Poison(Exception):
    pass


def run_pcode(arch: str, ops: list, regs: dict, trunc_oob: int = 0) -> dict:
    """Run straight-line P-code (relative and end-of-instruction branches allowed) over a byte store.

    regs: {(space, offset): byte}. FLOAT_TRUNC of a NaN or an out-of-range value returns `trunc_oob`
    repeated: the fixes must not let it reach a result, which the callers check by running twice.
    """
    mem = dict(regs)

    def rd(v) -> int:
        if v.space.name == "const":
            return v.offset
        return int.from_bytes(bytes(mem.get((v.space.name, v.offset + i), 0) for i in range(v.size)), "little")

    def wr(v, val: int) -> None:
        for i, b in enumerate((val & ((1 << 8 * v.size) - 1)).to_bytes(v.size, "little")):
            mem[(v.space.name, v.offset + i)] = b

    i = 0
    while i < len(ops):
        o = ops[i]
        c, ins, out = o.opcode, o.inputs, o.output
        n = ins[0].size if ins else 0
        if c == OP.CBRANCH or c == OP.BRANCH:
            if c == OP.BRANCH or rd(ins[1]):
                t = ins[0]
                if t.space.name == "const":
                    i += t.offset if t.offset < 1 << 63 else t.offset - (1 << 64)
                    continue
                break                                       # the next instruction
            i += 1
            continue
        a = [rd(v) for v in ins] if c != OP.CALLOTHER else [rd(v) for v in ins[1:]]
        mask = (1 << 8 * out.size) - 1 if out is not None else 0
        if c in (OP.COPY, OP.INT_ZEXT):
            r = a[0]
        elif c == OP.INT_SEXT:
            r = a[0] - (1 << 8 * n) if a[0] >> (8 * n - 1) else a[0]
        elif c in (OP.INT_AND, OP.BOOL_AND):
            r = a[0] & a[1]
        elif c in (OP.INT_OR, OP.BOOL_OR):
            r = a[0] | a[1]
        elif c in (OP.INT_XOR, OP.BOOL_XOR):
            r = a[0] ^ a[1]
        elif c == OP.INT_NEGATE:
            r = ~a[0]
        elif c == OP.BOOL_NEGATE:
            r = a[0] ^ 1
        elif c == OP.INT_2COMP:
            r = -a[0]
        elif c == OP.INT_ADD:
            r = a[0] + a[1]
        elif c == OP.INT_SUB:
            r = a[0] - a[1]
        elif c == OP.INT_MULT:
            r = a[0] * a[1]
        elif c == OP.INT_EQUAL:
            r = int(a[0] == a[1])
        elif c == OP.INT_NOTEQUAL:
            r = int(a[0] != a[1])
        elif c == OP.SUBPIECE:
            r = a[0] >> (8 * a[1])
        elif c == OP.PIECE:
            r = (a[0] << 8 * ins[1].size) | a[1]
        elif c == OP.FLOAT_NEG:
            r = a[0] ^ (1 << (8 * n - 1))
        elif c == OP.FLOAT_ABS:
            r = a[0] & ~(1 << (8 * n - 1))
        elif c == OP.FLOAT_NAN:
            r = int(is_nan(a[0], n))
        elif c in (OP.FLOAT_EQUAL, OP.FLOAT_NOTEQUAL, OP.FLOAT_LESS, OP.FLOAT_LESSEQUAL):
            x, y = to_f(a[0], n), to_f(a[1], n)
            r = int({OP.FLOAT_EQUAL: x == y, OP.FLOAT_NOTEQUAL: x != y,
                     OP.FLOAT_LESS: x < y, OP.FLOAT_LESSEQUAL: x <= y}[c])
        elif c in (OP.FLOAT_ADD, OP.FLOAT_SUB, OP.FLOAT_MULT):
            r = nan_result(arch, n, a)
            if r is None:
                x, y = to_f(a[0], n), to_f(a[1], n)
                v = x + y if c == OP.FLOAT_ADD else x - y if c == OP.FLOAT_SUB else x * y
                r = default_nan(arch, n) if math.isnan(v) else from_f(v, n)
        elif c in (OP.FLOAT_FLOOR, OP.FLOAT_CEIL):
            if is_nan(a[0], n):
                r = quiet(a[0], n)
            elif is_inf(a[0], n) or is_zero(a[0], n):
                r = a[0]
            else:
                r = from_f(round_integral(to_f(a[0], n), c == OP.FLOAT_CEIL), n)
        elif c == OP.FLOAT_TRUNC:
            k = out.size
            x = to_f(a[0], n)
            t = int(x) if math.isfinite(x) else None
            if t is None or not -(1 << (8 * k - 1)) <= t < 1 << (8 * k - 1):
                r = int.from_bytes(bytes([trunc_oob]) * k, "little")
            else:
                r = t
        elif c == OP.FLOAT_INT2FLOAT:
            v = a[0] - (1 << 8 * n) if a[0] >> (8 * n - 1) else a[0]
            r = int_to_float(v, out.size)
        elif c == OP.FLOAT_DIV:
            r = nan_result(arch, n, a)
            if r is None:
                assert not is_zero(a[1], n), "division by zero is not needed here"
                v = to_f(a[0], n) / to_f(a[1], n)
                r = default_nan(arch, n) if math.isnan(v) else from_f(v, n)
        elif c == OP.CALLOTHER and userop(o) == "drdoom_fma":
            x, y, z = a
            k = ins[1].size
            assert arch == "aarch64"
            # FPMulAdd: a quiet-NaN addend with inf*0 is an invalid operation -> default NaN; otherwise the
            # NaN priority is addend, multiplicand, multiplier (signalling first).
            if is_nan(z, k) and not is_snan(z, k) and ((is_inf(x, k) and is_zero(y, k))
                                                       or (is_zero(x, k) and is_inf(y, k))):
                r = default_nan(arch, k)
            else:
                r = nan_result(arch, k, [z, x, y])
                if r is None:
                    v = fma_value(k, x, y, z)
                    r = default_nan(arch, k) if v is None else v
        else:
            raise NotImplementedError(f"{c.name} {userop(o) or ''}")
        if out is not None:
            wr(out, r & mask)
        i += 1
    return mem


# --------------------------------------------------------------------------- inputs

D = 8
SIGN = {4: 1 << 31, 8: 1 << 63}


def dbl(x: float) -> int:
    return from_f(x, 8)


def flt(x: float) -> int:
    return from_f(x, 4)


def next_down(v: int) -> int:
    """The next float below a positive bit pattern."""
    return v - 1


QNAN = {8: [0x7FF8000000000001, 0xFFF8000000000002, 0x7FF8000000000003], 4: [0x7FC00001, 0xFFC00002, 0x7FC00003]}
SNAN = {8: [0x7FF0000000000011, 0xFFF0000000000022], 4: [0x7F800011, 0xFF800022]}

_NUMS = [0.0, 1.0, 0.5, 1.5, 2.5, 3.5, 0.49999999999999994, 0.3, 1 / 3, 3.0, 2.0 ** 52 - 0.5, 2.0 ** 52,
         2.0 ** 52 + 1, 2.0 ** 53, 2.0 ** 23 - 0.5, 2.0 ** 23, 2.0 ** 23 + 1, 2.0 ** 24, 8388607.5,
         2147483647.5, 2147483647.0, 2147483648.0, 2147483646.5, 2147483648.5, 2147483649.0, 4294967295.0,
         4294967295.5, 4294967296.0, 4294967296.5, 2.0 ** 63, 2.0 ** 64, 2.0 ** 62 + 2.0 ** 61, 1e300, 1e30,
         2.0 ** -1074, 2.0 ** -1022, 2.0 ** -149, 2.0 ** -126, 1e-310, 7.0, 6.5, 1023.5]


def specials(n: int) -> list[int]:
    vals = set()
    for x in _NUMS:
        b = from_f(x, n)
        vals |= {b, b | SIGN[n]}
    big = (0x43E0000000000000, 0x43F0000000000000) if n == 8 else (0x5F000000, 0x5F800000)   # 2^63, 2^64
    for b in big + (from_f(2147483648.0, n), from_f(4294967296.0, n)):
        vals |= {next_down(b), next_down(b) | SIGN[n]}
    e, m = fmt(n)
    inf = ((1 << e) - 1) << m
    vals |= {inf, inf | SIGN[n], inf - 1, (inf - 1) | SIGN[n],
             1, 1 | SIGN[n], (1 << m) - 1, (1 << m) | SIGN[n]}
    vals |= set(QNAN[n]) | set(SNAN[n]) | {default_nan("aarch64", n), default_nan("x86_64", n)}
    return sorted(vals)


def randoms(n: int, count: int, seed: str) -> list[int]:
    rng = random.Random(seed)
    out = [rng.getrandbits(8 * n) for _ in range(count // 3)]
    for _ in range(count // 3):            # halves and near-integers across the conversion ranges
        k = rng.randrange(-(1 << rng.choice((3, 20, 31, 40, 52))), 1 << 30)
        out.append(from_f(k + rng.choice((0.5, 0.25, 0.75, 0.0, -0.5)), n))
    for _ in range(count - len(out)):      # ordinary numbers of every size
        out.append(from_f(rng.uniform(-4, 4) * 2.0 ** rng.randrange(-60, 70), n))
    return out


def unary_inputs(n: int, seed: str) -> list[tuple[int, int, int]]:
    return [(v, 0, 0) for v in specials(n) + randoms(n, 90, seed)]


def pair_inputs(n: int, seed: str) -> list[tuple[int, int, int]]:
    base = [0, SIGN[n], from_f(1.0, n), from_f(-1.0, n), from_f(2.0, n), from_f(2.5, n), from_f(-3.0, n),
            ((1 << fmt(n)[0]) - 1) << fmt(n)[1], (((1 << fmt(n)[0]) - 1) << fmt(n)[1]) | SIGN[n], 1, 1 | SIGN[n],
            *QNAN[n][:2], *SNAN[n]]
    rng = random.Random(seed)
    rnd = randoms(n, 30, seed)
    out = [(a, b, 0) for a in base for b in base]
    out += [(rng.choice(rnd), rng.choice(rnd), 0) for _ in range(30)]
    out += [(a, a, 0) for a in rnd[:10]]
    return out


def fma_inputs(n: int, seed: str) -> list[tuple[int, int, int]]:
    if n == 8:
        one_p, one_m, third = 0x3FF0000008000000, 0x3FEFFFFFF0000000, 0x3FD5555555555555
    else:
        one_p, one_m, third = 0x3F800010, 0x3F7FFFE0, 0x3EAAAAAB
    q1, q2, q3 = QNAN[n]
    s1, s2 = SNAN[n]
    two, three, m_one = from_f(2.0, n), from_f(3.0, n), from_f(-1.0, n)
    inf, zero, nzero = ((1 << fmt(n)[0]) - 1) << fmt(n)[1], 0, SIGN[n]
    triples = [  # spike/floats/verify_sleigh.py's 18, in both precisions
        (one_p, one_m, m_one), (two, three, from_f(0.1, n)), (third, three, m_one),
        (q1, q2, q3), (two, q2, q3), (q1, two, q3), (q1, q2, two),
        (s1, q2, q3), (q1, s2, q3), (q1, q2, s1), (two, two, s2),
        (inf, zero, q3), (zero, inf, two), (inf, zero, two), (nzero, two, zero), (zero, two, nzero),
        (q1, two, three), (two, q2, three),
        (inf, nzero, s1), (nzero, inf, q2 | SIGN[n]), (inf, inf, inf | SIGN[n]), (nzero, nzero, zero),
        (zero, m_one, nzero), (1, 1, nzero), (1, from_f(0.5, n), 0),
    ]
    rng = random.Random(seed)
    pool = specials(n) + randoms(n, 40, seed)
    triples += [(rng.choice(pool), rng.choice(pool), rng.choice(pool)) for _ in range(40)]
    for _ in range(20):       # products that need the exact intermediate: x*y close to -z
        x = from_f(rng.uniform(-3, 3), n)
        y = from_f(rng.uniform(-3, 3), n)
        p = to_f(x, n) * to_f(y, n)
        triples.append((x, y, from_f(-p, n)))
    return triples


def int_inputs(seed: str) -> list[tuple[int, int, int]]:
    rng = random.Random(seed)
    edge = [0, 1, 2 ** 24 + 1, 2 ** 24 + 3, 2 ** 53 + 1, 2 ** 53 + 3, 2 ** 31 - 1, 2 ** 31, 2 ** 32 - 1,
            2 ** 63 - 1, 2 ** 63, 2 ** 64 - 1, 2 ** 64 - 2 ** 10, (2 ** 24 + 1) << 30]
    vals = edge + [(-v) % 2 ** 64 for v in edge] + [rng.getrandbits(64) for _ in range(60)]
    vals += [rng.getrandbits(rng.randrange(1, 64)) for _ in range(40)]
    return [(v, 0, 0) for v in vals]


def inputs_for(text: str) -> list[tuple[int, int, int]]:
    m = text.split()[0]
    if m in ("scvtf", "ucvtf"):
        return int_inputs(text)
    n = 4 if (" s1" in text or text.endswith("s1")) else 8
    if m in ("fmadd", "fmsub", "fnmadd", "fnmsub"):
        return fma_inputs(n, text)
    if m in ("fmin", "fmax", "fminnm", "fmaxnm"):
        return pair_inputs(n, text)
    return unary_inputs(n, text)


# --------------------------------------------------------------------------- the three ways to run one case

def int_result(text: str) -> bool:
    """The result goes to x0/w0 (arm64) or rax/eax (x86), not to a vector register."""
    return text.split()[1].rstrip(",") in ("x0", "w0", "rax", "eax")


def pcode_result(arch: str, enc, text: str, ops: list, a: int, b: int, c: int, oob: int = 0) -> tuple:
    """Run P-code with the harness's starting state; returns what the harness prints."""
    regs = ctx_of(arch).registers
    state = {}

    def put(name: str, val: int) -> None:
        r = regs[name]
        for i in range(r.size):
            state[("register", r.offset + i)] = (val >> (8 * i)) & 0xFF

    if arch == "aarch64":
        put("q0", (1 << 128) - 1)
        put("x0", (1 << 64) - 1)
        for name, v in (("q1", a), ("q2", b), ("q3", c), ("x1", a)):
            put(name, v)
    else:
        put("XMM0", (1 << 128) - 1)
        put("RAX", (1 << 64) - 1)
        for name, v in (("XMM1", a), ("XMM2", b), ("XMM3", c)):
            put(name, v)
    mem = run_pcode(arch, ops, state, oob)

    def get(name: str) -> int:
        r = regs[name]
        return int.from_bytes(bytes(mem.get(("register", r.offset + i), 0) for i in range(r.size)), "little")

    if arch == "aarch64":
        q = get("q0")
        return q & ((1 << 64) - 1), q >> 64, get("x0")
    q = get("XMM0")
    return q & ((1 << 64) - 1), q >> 64, get("RAX")


class Unicorn:
    def __init__(self, arch: str):
        self.arch = arch
        if arch == "aarch64":
            self.mu = uc.Uc(uc.UC_ARCH_ARM64, uc.UC_MODE_ARM)
            self.mu.ctl_set_cpu_model(A64.UC_CPU_ARM64_MAX)
        else:
            self.mu = uc.Uc(uc.UC_ARCH_X86, uc.UC_MODE_64)
        self.mu.mem_map(0x1000, 0x1000)

    def run(self, enc, a: int, b: int, c: int) -> tuple:
        code = code_of(self.arch, enc)
        mu = self.mu
        mu.mem_write(0x1000, code)
        if self.arch == "aarch64":
            mu.reg_write(A64.UC_ARM64_REG_Q0, (1 << 128) - 1)
            mu.reg_write(A64.UC_ARM64_REG_X0, (1 << 64) - 1)
            for r, v in ((A64.UC_ARM64_REG_Q1, a), (A64.UC_ARM64_REG_Q2, b), (A64.UC_ARM64_REG_Q3, c),
                         (A64.UC_ARM64_REG_X1, a)):
                mu.reg_write(r, v)
            mu.emu_start(0x1000, 0x1000 + len(code))
            q = mu.reg_read(A64.UC_ARM64_REG_Q0)
            return q & ((1 << 64) - 1), q >> 64, mu.reg_read(A64.UC_ARM64_REG_X0)
        mu.reg_write(X86.UC_X86_REG_MXCSR, 0x1F80)
        mu.reg_write(X86.UC_X86_REG_XMM0, (1 << 128) - 1)
        mu.reg_write(X86.UC_X86_REG_RAX, (1 << 64) - 1)
        for r, v in ((X86.UC_X86_REG_XMM1, a), (X86.UC_X86_REG_XMM2, b), (X86.UC_X86_REG_XMM3, c)):
            mu.reg_write(r, v)
        mu.emu_start(0x1000, 0x1000 + len(code))
        q = mu.reg_read(X86.UC_X86_REG_XMM0)
        return q & ((1 << 64) - 1), q >> 64, mu.reg_read(X86.UC_X86_REG_RAX)


_A64_BODY = """
    __asm__ volatile("fmov d1, %3\\n\\tfmov d2, %4\\n\\tfmov d3, %5\\n\\tmov x1, %3\\n\\t"
                     "movi v0.2d, #0xffffffffffffffff\\n\\tmov x0, #-1\\n\\t"
                     ".inst {word:#010x}\\n\\t"
                     "fmov %0, d0\\n\\tmov %1, v0.d[1]\\n\\tmov %2, x0"
                     : "=&r"(o[0]), "=&r"(o[1]), "=&r"(o[2]) : "r"(a), "r"(b), "r"(c)
                     : "x0", "x1", "v0", "v1", "v2", "v3");
"""
_X86_BODY = """
    __asm__ volatile("movq %3, %%xmm1\\n\\tmovq %4, %%xmm2\\n\\tmovq %5, %%xmm3\\n\\t"
                     "pcmpeqd %%xmm0, %%xmm0\\n\\tmov $-1, %%rax\\n\\t"
                     ".byte {bytes}\\n\\t"
                     "movq %%xmm0, %0\\n\\tpextrq $1, %%xmm0, %1\\n\\tmov %%rax, %2"
                     : "=&r"(o[0]), "=&r"(o[1]), "=&r"(o[2]) : "r"(a), "r"(b), "r"(c)
                     : "rax", "xmm0", "xmm1", "xmm2", "xmm3");
"""


class Chip:
    """A harness that runs each instruction word on this machine's CPU (or Rosetta 2 for x86-64 on Apple
    silicon): reads `index a b c` lines, prints the low and high halves of v0/xmm0 and x0/rax."""

    def __init__(self, arch: str, insns: dict):
        self.names = list(insns)
        funcs = []
        for i, name in enumerate(self.names):
            if arch == "aarch64":
                body = _A64_BODY.replace("{word:#010x}", f"{insns[name]:#010x}")
            else:
                body = _X86_BODY.replace("{bytes}", ",".join(f"0x{x:02x}" for x in bytes.fromhex(insns[name])))
            funcs.append(f"static void run{i}(u64 a, u64 b, u64 c, u64 *o) {{{body}}}\n")
        table = ", ".join(f"run{i}" for i in range(len(self.names)))
        src = ("#include <stdio.h>\ntypedef unsigned long long u64;\n" + "".join(funcs)
               + f"static void (*const RUN[])(u64, u64, u64, u64 *) = {{{table}}};\n"
               "int main(void) { unsigned i; u64 a, b, c, o[3];\n"
               "  while (scanf(\"%u %llx %llx %llx\", &i, &a, &b, &c) == 4) {\n"
               "    RUN[i](a, b, c, o); printf(\"%llx %llx %llx\\n\", o[0], o[1], o[2]); }\n  return 0; }\n")
        work = Path(tempfile.mkdtemp(prefix="drdoom-floats-"))
        (work / "h.c").write_text(src)
        self.exe = work / "h"
        cc = shutil.which("clang") or shutil.which("cc")
        if cc is None:
            raise OSError("no C compiler")
        flags = ["-arch", "arm64" if arch == "aarch64" else "x86_64"] if sys.platform == "darwin" else []
        if arch == "x86_64":
            flags.append("-msse4.1")
        subprocess.run([cc, "-O1", *flags, str(work / "h.c"), "-o", str(self.exe)], check=True,
                       capture_output=True, timeout=120)
        self.cmd = [str(self.exe)]
        subprocess.run(self.cmd, input="", capture_output=True, check=True, timeout=30)

    def run_all(self, cases: list[tuple[str, int, int, int]]) -> list[tuple]:
        idx = {n: i for i, n in enumerate(self.names)}
        lines = "".join(f"{idx[t]} {a:x} {b:x} {c:x}\n" for t, a, b, c in cases)
        p = subprocess.run(self.cmd, input=lines, capture_output=True, text=True, check=True, timeout=300)
        return [tuple(int(x, 16) for x in line.split()) for line in p.stdout.splitlines()]


def _can_run_arm64() -> bool:
    if sys.platform == "darwin":
        r = subprocess.run(["sysctl", "-n", "hw.optional.arm64"], capture_output=True, text=True, check=False)
        return r.stdout.strip() == "1"
    return platform.machine() in ("aarch64", "arm64")


@cache
def chip(arch: str) -> Chip | None:
    if arch == "aarch64" and not _can_run_arm64():
        return None
    if arch == "x86_64" and sys.platform != "darwin" and platform.machine() not in ("x86_64", "AMD64"):
        return None
    try:
        return Chip(arch, A64_INSNS if arch == "aarch64" else X86_INSNS)
    except (OSError, subprocess.SubprocessError):
        return None


def compare(arch: str, texts: list[str], oracle: str, insns: dict, inputs) -> list[str]:
    """Run every case on the oracle and through the fixed P-code; returns the disagreements."""
    cases = [(t, a, b, c) for t in texts for a, b, c in inputs(t)]
    if oracle == "chip":
        ch = chip(arch)
        if ch is None:
            pytest.skip(f"cannot build and run a {arch} harness on this machine")
        truth = ch.run_all(cases)
    else:
        u = Unicorn(arch)
        truth = [u.run(insns[t], a, b, c) for t, a, b, c in cases]
    lifts = {t: lifted(arch, insns[t])[1] for t in texts}
    bad = []
    for (t, a, b, c), want in zip(cases, truth):
        got = pcode_result(arch, insns[t], t, lifts[t], a, b, c, oob=0x00)
        again = pcode_result(arch, insns[t], t, lifts[t], a, b, c, oob=0xA5)
        if got != again:
            bad.append(f"{t} ({a:x}, {b:x}, {c:x}): result depends on FLOAT_TRUNC out of range")
        keep = (2, ) if int_result(t) else (0, 1)
        if any(got[k] != want[k] for k in keep):
            bad.append(f"{t} ({a:x}, {b:x}, {c:x}): {oracle} {[hex(want[k]) for k in keep]} "
                       f"p-code {[hex(got[k]) for k in keep]}")
    return bad


ORACLES = ["unicorn", "chip"]


# --------------------------------------------------------------------------- fused multiply-add (6.1)

@pytest.mark.parametrize("text", FMA)
def test_fma_pcode_is_one_fused_op(text):
    """Ghidra's multiply-then-add (two roundings) becomes one drdoom_fma(Rn', Rm, Ra'), negations first."""
    ghidra, fixed = lifted("aarch64", A64_INSNS[text])
    regs = ctx_of("aarch64").registers
    m, prec = text.split()[0], text.split()[1][0]
    rn, rm, ra, rd = (regs[f"{prec}{i}"] for i in (1, 2, 3, 0))
    calls = [o for o in fixed if o.opcode == OP.CALLOTHER]
    assert len(calls) == 1 and userop(calls[0]) == "drdoom_fma", fixed
    call = calls[0]
    assert len(call.inputs) == 4 and (call.output.offset, call.output.size) == (rd.offset, rd.size)
    assert not any(o.opcode in (OP.FLOAT_MULT, OP.FLOAT_ADD, OP.FLOAT_SUB) for o in fixed)
    negs = {(o.output.space.name, o.output.offset): o.inputs[0] for o in fixed if o.opcode == OP.FLOAT_NEG}
    neg_n, neg_a = {"fmadd": (False, False), "fmsub": (True, False), "fnmadd": (True, True),
                    "fnmsub": (False, True)}[m]

    def source(v, want):
        if (v.space.name, v.offset) in negs:
            return negs[(v.space.name, v.offset)], True
        return v, False

    for v, want, neg in ((call.inputs[1], rn, neg_n), (call.inputs[2], rm, False), (call.inputs[3], ra, neg_a)):
        src, negated = source(v, want)
        assert (src.offset, src.size, negated) == (want.offset, want.size, neg), (text, fixed)
    # The FLOAT_NEGs come before the call; the upper-lane zeroing COPYs after it are kept.
    assert fixed.index(call) == len(negs)
    assert fixed[len(negs) + 1:] == [o for o in ghidra if o.opcode == OP.COPY]


@pytest.mark.parametrize("oracle", ORACLES)
def test_fma_matches_chip(oracle):
    """One rounding and the FPMulAdd NaN rules: every case agrees with the chip (spike/floats/verify_sleigh)."""
    bad = compare("aarch64", FMA, oracle, A64_INSNS, inputs_for)
    assert not bad, "\n".join(bad[:20])


def test_fma_ghidra_was_wrong_on_plain_numbers():
    """The bug being fixed: fmadd(1/3, 3, -1) is -2^-54 on the M1; Ghidra's two roundings give 0."""
    ghidra, fixed = lifted("aarch64", A64_INSNS["fmadd d0, d1, d2, d3"])
    args = (0x3FD5555555555555, 0x4008000000000000, 0xBFF0000000000000)
    assert pcode_result("aarch64", None, "", ghidra, *args)[0] == 0
    assert pcode_result("aarch64", None, "", fixed, *args)[0] == 0xBC90000000000000


# --------------------------------------------------------------------------- round to integral (6.2)

@pytest.mark.parametrize("text", FRINT)
def test_frint_is_not_a_conversion_to_integer(text):
    """Ghidra lifts all seven as FLOAT_TRUNC (float to *integer*); the fix stays in floating point."""
    ghidra, fixed = lifted("aarch64", A64_INSNS[text])
    assert ghidra[0].opcode == OP.FLOAT_TRUNC
    assert not any(o.opcode in (OP.FLOAT_TRUNC, OP.FLOAT_ROUND, OP.CALLOTHER) for o in fixed), fixed


@pytest.mark.parametrize("oracle", ORACLES)
def test_frint_matches_chip(oracle):
    """floor/ceil/trunc/round/roundeven/rint as the chip does them: halves, -0, NaN payloads, subnormals."""
    bad = compare("aarch64", FRINT, oracle, A64_INSNS, inputs_for)
    assert not bad, "\n".join(bad[:20])


# --------------------------------------------------------------------------- float to integer (6.3)

@pytest.mark.parametrize("oracle", ORACLES)
def test_fcvt_matches_chip(oracle):
    """Rounding direction, unsigned forms, saturation and NaN -> 0, for w/x destinations and s/d sources,
    the vector-register (scalar) forms and the fixed-point forms."""
    bad = compare("aarch64", FCVT, oracle, A64_INSNS, inputs_for)
    assert not bad, "\n".join(bad[:20])


def test_fcvt_examples_from_the_plan():
    """The M1 values in spike/floats/PLAN.md 6.3, which Ghidra's lifting (signed truncation) gets wrong."""
    def x0(text, v):
        return pcode_result("aarch64", None, text, lifted("aarch64", A64_INSNS[text])[1], v, 0, 0)[2]
    assert x0("fcvtzu x0, d1", dbl(-2.5)) == 0
    assert x0("fcvtzu x0, d1", dbl(2.0 ** 64)) == 0xFFFFFFFFFFFFFFFF
    assert x0("fcvtzs x0, d1", 0x7FF8000000000001) == 0
    assert x0("fcvtzs w0, d1", 0x41DFFFFFFFC00000) == 0x7FFFFFFF
    assert x0("fcvtns x0, d1", dbl(2.5)) == 2
    assert x0("fcvtas x0, d1", dbl(2.5)) == 3


# --------------------------------------------------------------------------- fmin/fmax/fminnm/fmaxnm (6.5)

@pytest.mark.parametrize("oracle", ORACLES)
def test_fminmax_matches_chip(oracle):
    """-0 < +0, NaN propagation (signalling first), and fminnm/fmaxnm's "a quiet NaN loses to a number"."""
    bad = compare("aarch64", MINMAX, oracle, A64_INSNS, inputs_for)
    assert not bad, "\n".join(bad[:20])


@pytest.mark.parametrize("text", MINMAX)
def test_fminmax_has_no_branch(text):
    """Straight-line P-code (selects as bit masks), so the executor does not fork on every fmin."""
    fixed = lifted("aarch64", A64_INSNS[text])[1]
    assert not any(o.opcode in (OP.CBRANCH, OP.BRANCH, OP.CALLOTHER) for o in fixed), fixed


# --------------------------------------------------------------------------- x86-64 conversions (6.6)

def x86_inputs(text: str) -> list[tuple[int, int, int]]:
    n = 4 if "ss2si" in text else 8
    return unary_inputs(n, text)


def test_x86_cvtsd2si_rounds_half_to_even():
    """Ghidra's FLOAT_ROUND rounds 2.5 away from zero; the chip uses MXCSR (round half to even: 2)."""
    ghidra, fixed = lifted("x86_64", X86_INSNS["cvtsd2si rax, xmm1"])
    assert OP.FLOAT_ROUND in [o.opcode for o in ghidra]
    assert OP.FLOAT_ROUND not in [o.opcode for o in fixed]
    assert pcode_result("x86_64", None, "", fixed, dbl(2.5), 0, 0)[2] == 2
    assert pcode_result("x86_64", None, "", fixed, dbl(-3.5), 0, 0)[2] == (-4) & (2 ** 64 - 1)
    # vcvtsd2si rax: Ghidra writes FLOAT_ROUND's *float* result straight into RAX.
    fixed = lifted("x86_64", X86_INSNS["vcvtsd2si rax, xmm1"])[1]
    assert pcode_result("x86_64", None, "", fixed, dbl(2.5), 0, 0)[2] == 2


def test_x86_cvtsd2si_memory_operand():
    """The memory form keeps its load and gets the same rounding."""
    ghidra, fixed = lifted("x86_64", "f2480f2d07")
    assert fixed[0].opcode == OP.LOAD and fixed[0] is ghidra[0]
    assert OP.FLOAT_ROUND not in [o.opcode for o in fixed]


@pytest.mark.parametrize("oracle", ["chip"])
def test_x86_conversions_match_chip(oracle):
    """cvt(t)sd2si/cvt(t)ss2si (and VEX forms) against the CPU: half-even rounding, and the integer
    indefinite value 0x80..0 for NaN and out-of-range inputs, made explicit in the P-code."""
    bad = compare("x86_64", list(X86_INSNS), oracle, X86_INSNS, x86_inputs)
    assert not bad, "\n".join(bad[:20])


def test_x86_conversions_match_unicorn_on_numbers():
    """Unicorn (QEMU softfloat) agrees on everything but NaN inputs, where it is not a reliable oracle."""
    u = Unicorn("x86_64")
    bad = []
    for t, enc in X86_INSNS.items():
        fixed = lifted("x86_64", enc)[1]
        n = 4 if "ss2si" in t else 8
        for a, b, c in x86_inputs(t):
            if is_nan(a, n):
                continue
            want, got = u.run(enc, a, b, c)[2], pcode_result("x86_64", enc, t, fixed, a, b, c)[2]
            if want != got:
                bad.append(f"{t} {a:x}: unicorn {want:x} p-code {got:x}")
    assert not bad, "\n".join(bad[:20])


# --------------------------------------------------------------------------- integer to float (unchanged)

@pytest.mark.parametrize("oracle", ORACLES)
def test_int_to_float_matches_chip(oracle):
    """scvtf/ucvtf (also fixed point, whose scale factor is now checked) are lifted right: confirm it."""
    for t in INT2FLOAT:
        ghidra, fixed = lifted("aarch64", A64_INSNS[t])
        assert fixed == ghidra, t
    bad = compare("aarch64", INT2FLOAT, oracle, A64_INSNS, inputs_for)
    assert not bad, "\n".join(bad[:20])


# --------------------------------------------------------------------------- refusals and the rest

@pytest.mark.parametrize("arch, text, enc, word", REFUSED, ids=[r[1] for r in REFUSED])
def test_refused(arch, text, enc, word):
    """Replaced by one `drdoom_refused: <reason>` CALLOTHER, which the executor rejects."""
    fixed = lifted(arch, enc)[1]
    assert len(fixed) == 1 and fixed[0].opcode == OP.CALLOTHER and fixed[0].output is None, fixed
    name = userop(fixed[0])
    assert name.startswith(sleigh_fixes.REFUSED + ": ") and word in name, name


@pytest.mark.parametrize("arch, text, enc", UNCHANGED, ids=[u[1] for u in UNCHANGED])
def test_checked_instructions_unchanged(arch, text, enc):
    ghidra, fixed = lifted(arch, enc)
    assert fixed == ghidra


RET_A64 = 0xd65f03c0
FMOV_X0_D0 = 0x9e660000


def _check_a64(*words):
    code = b"".join(w.to_bytes(4, "little") for w in words + (FMOV_X0_D0, RET_A64))
    return equiv.check(AARCH64, equiv.Version(code, 0x100000, "original"),
                       equiv.Version(code, equiv.RECOMPILED_BASE, "recompiled"), S(8, [8]))


def test_executor_models_fma():
    """drdoom_fma is modelled (floatsem.fma): the same fused instruction on both sides is a proof, not a
    refusal (tests/test_float_ops.py checks its bits against Unicorn and the chip)."""
    for name in ("fmadd d0, d1, d2, d3", "fnmsub d0, d1, d2, d3"):
        r = _check_a64(A64_INSNS[name])
        assert r.verdict == PROVEN and not r.relaxed, (name, r.verdict, r.reason)


def test_executor_refuses_refused_instructions():
    r = _check_a64(0x4e62cc20)                         # fmla v0.2d, v1.2d, v2.2d
    assert r.verdict == UNSUPPORTED and sleigh_fixes.REFUSED in r.reason and "vector" in r.reason, r.reason
    r = _check_a64(0xd51b4400)                         # msr fpcr, x0 (no float op: integer code otherwise)
    assert r.verdict == UNSUPPORTED and "fpcr" in r.reason, (r.verdict, r.reason)
