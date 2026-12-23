"""IEEE 754 semantics of the P-code float ops, on the raw bits of registers and memory (spike/floats/PLAN.md
sections 3-5, strict mode).

Registers and memory stay bit-vectors; a float op converts its operands with z3's IEEE theory
(fpBVToFP), computes with round to nearest, ties to even (assumption A12: the control register is at its
default), and converts back. z3 leaves the bits of a NaN result unspecified (fpToIEEEBV of a NaN is one
solver-chosen pattern), so every op that can produce a NaN picks the result bits itself, by the
architecture's rules, measured on the M1 and under Rosetta 2 (spike/floats/verify_sleigh.out):

  * x86-64 SSE: if an operand is a NaN, the result is the first NaN operand (the destination comes first in
    Ghidra's P-code), quieted; an invalid operation (inf*0, 0/0, inf-inf, sqrt(-1)) gives the default NaN
    0xFFF8000000000000 / 0xFFC00000.
  * arm64 with FPCR.DN = 0: the first signalling NaN operand, quieted, else the first quiet NaN; invalid gives
    0x7FF8000000000000 / 0x7FC00000. Fused multiply-add (drdoom_fma, from sleigh_fixes): the order is addend,
    multiplicand, multiplier, and a quiet-NaN addend with inf*0 gives the default NaN.
  * Conversions between float and double keep a NaN's sign and the top payload bits, quieted.
  * FLOAT_NEG / FLOAT_ABS change the sign bit only (NaNs included); FLOAT_NAN reads the bits.

So "the same bits" is what a proof compares: NaN payloads included (strict mode; no relaxed mode yet).
Only 4- and 8-byte operands are modelled (half precision, x87 and binary128 are refused), and every operand
of one op must have the same size (Ghidra's arm64 vector float lifts mix 8- and 16-byte operands: refused).
FLOAT_ROUND is refused (its only emitter, x86 cvtsd2si, is rewritten by sleigh_fixes; Ghidra's own emulator
rounds it as floor(x + 0.5), so its meaning is ambiguous).
"""

from __future__ import annotations

from typing import Callable

import pypcode
import z3

OP = pypcode.OpCode
RNE = z3.RNE()
FMA = "drdoom_fma"              # sleigh_fixes' fused multiply-add user op: round(x*y + z), once


class FloatUnsupported(Exception):
    """A float op the model doesn't cover (the executor turns it into symex.Unsupported)."""


def sort_of(nbytes: int):
    if nbytes == 4:
        return z3.Float32()
    if nbytes == 8:
        return z3.Float64()
    raise FloatUnsupported(f"a {nbytes}-byte floating-point operand (only 4- and 8-byte float and double are "
                           "modelled: not half precision, x87 or binary128)")


def _frac_bits(n: int) -> int:
    return 23 if n == 32 else 52


def fp(v: z3.BitVecRef) -> z3.FPRef:
    return z3.fpBVToFP(v, sort_of(v.size() // 8))


def is_nan_bits(v: z3.BitVecRef) -> z3.BoolRef:
    n = v.size()
    m = _frac_bits(n)
    e = n - 1 - m
    return z3.And(z3.Extract(n - 2, m, v) == (1 << e) - 1, z3.Extract(m - 1, 0, v) != 0)


def is_snan_bits(v: z3.BitVecRef) -> z3.BoolRef:
    m = _frac_bits(v.size())
    return z3.And(is_nan_bits(v), z3.Extract(m - 1, m - 1, v) == 0)


def quiet(v: z3.BitVecRef) -> z3.BitVecRef:
    return v | z3.BitVecVal(1 << (_frac_bits(v.size()) - 1), v.size())


def default_nan(arch: str, n: int) -> z3.BitVecRef:
    if arch == "x86_64":
        return z3.BitVecVal(0xFFC00000 if n == 32 else 0xFFF8000000000000, n)
    return z3.BitVecVal(0x7FC00000 if n == 32 else 0x7FF8000000000000, n)


def _pick_nan(arch: str, ops: list[z3.BitVecRef], otherwise: z3.BitVecRef) -> z3.BitVecRef:
    """The result bits when an operand is a NaN (operands in the chip's priority order), else `otherwise`."""
    res = otherwise
    for o in reversed(ops):
        res = z3.If(is_nan_bits(o), quiet(o), res)
    if arch == "aarch64":                   # FPProcessNaNs: a signalling NaN first
        for o in reversed(ops):
            res = z3.If(is_snan_bits(o), quiet(o), res)
    return res


def result_bits(arch: str, ops: list[z3.BitVecRef], value: z3.FPRef) -> z3.BitVecRef:
    """Bits of an arithmetic result: the NaN rule on the operands, else the default NaN for an invalid
    operation, else the IEEE value (fpToIEEEBV is exact for every value but NaN)."""
    n = ops[0].size()
    plain = z3.If(z3.fpIsNaN(value), default_nan(arch, n), z3.fpToIEEEBV(value))
    return _pick_nan(arch, ops, plain)


def _same_size(name: str, vals: list[z3.BitVecRef], out_bytes: int | None) -> int:
    sizes = {v.size() for v in vals}
    if len(sizes) != 1 or (out_bytes is not None and out_bytes * 8 not in sizes):
        raise FloatUnsupported(f"{name} with operands of different sizes ({sorted(s // 8 for s in sizes)} bytes"
                               + (f", {out_bytes}-byte result" if out_bytes is not None else "") + ")")
    n = sizes.pop()
    sort_of(n // 8)
    return n


def _bool(c: z3.BoolRef) -> z3.BitVecRef:
    return z3.If(c, z3.BitVecVal(1, 8), z3.BitVecVal(0, 8))


_ARITH = {
    OP.FLOAT_ADD: lambda a, b: z3.fpAdd(RNE, a, b),
    OP.FLOAT_SUB: lambda a, b: z3.fpSub(RNE, a, b),
    OP.FLOAT_MULT: lambda a, b: z3.fpMul(RNE, a, b),
    OP.FLOAT_DIV: lambda a, b: z3.fpDiv(RNE, a, b),
}
_CMP = {
    OP.FLOAT_EQUAL: z3.fpEQ,
    OP.FLOAT_NOTEQUAL: lambda a, b: z3.Not(z3.fpEQ(a, b)),
    OP.FLOAT_LESS: z3.fpLT,
    OP.FLOAT_LESSEQUAL: z3.fpLEQ,
}
FLOAT_OPS = frozenset({*_ARITH, *_CMP, OP.FLOAT_SQRT, OP.FLOAT_NEG, OP.FLOAT_ABS, OP.FLOAT_NAN,
                       OP.FLOAT_INT2FLOAT, OP.FLOAT_FLOAT2FLOAT, OP.FLOAT_TRUNC, OP.FLOAT_CEIL, OP.FLOAT_FLOOR,
                       OP.FLOAT_ROUND})


def op(arch: str, o, args: list[z3.BitVecRef], out_bytes: int,
       undefined: Callable[[int], z3.BitVecRef]) -> z3.BitVecRef:
    """The value P-code float op `o` writes (out_bytes wide) from its operand values. `undefined(nbits)` makes
    a value the CPU leaves undefined, fresh in each version (only FLOAT_TRUNC of a NaN or out of range: the
    sleigh_fixes rewrites never let that value reach a result, and a fresh one makes sure no proof does)."""
    name = o.name
    if o in _ARITH:
        _same_size(name, args, out_bytes)
        a, b = args
        return result_bits(arch, [a, b], _ARITH[o](fp(a), fp(b)))
    if o == OP.FLOAT_SQRT:
        _same_size(name, args, out_bytes)
        return result_bits(arch, args, z3.fpSqrt(RNE, fp(args[0])))
    if o in (OP.FLOAT_NEG, OP.FLOAT_ABS):
        n = _same_size(name, args, out_bytes)
        sign = 1 << (n - 1)
        v = args[0]
        return v ^ z3.BitVecVal(sign, n) if o == OP.FLOAT_NEG else v & z3.BitVecVal(sign - 1, n)
    if o == OP.FLOAT_NAN:
        _same_size(name, args, None)
        return _bool(is_nan_bits(args[0]))
    if o in _CMP:
        _same_size(name, args, None)
        return _bool(_CMP[o](fp(args[0]), fp(args[1])))
    if o == OP.FLOAT_INT2FLOAT:
        return z3.fpToIEEEBV(z3.fpSignedToFP(RNE, args[0], sort_of(out_bytes)))
    if o == OP.FLOAT_FLOAT2FLOAT:
        v = args[0]
        n_in, n_out = v.size(), out_bytes * 8
        sort_of(n_in // 8)
        sort_of(out_bytes)
        if n_in == n_out:
            raise FloatUnsupported(f"{name} from {n_in // 8} to {out_bytes} bytes")
        bits = z3.fpToIEEEBV(z3.fpFPToFP(RNE, fp(v), sort_of(out_bytes)))     # never NaN for a non-NaN input
        m_in, m_out = _frac_bits(n_in), _frac_bits(n_out)
        sign = z3.Extract(n_in - 1, n_in - 1, v)
        if m_out < m_in:
            frac = z3.Extract(m_in - 1, m_in - m_out, v)
        else:
            frac = z3.Concat(z3.Extract(m_in - 1, 0, v), z3.BitVecVal(0, m_out - m_in))
        e_out = n_out - 1 - m_out
        nan = quiet(z3.Concat(sign, z3.BitVecVal((1 << e_out) - 1, e_out), frac))
        return z3.If(is_nan_bits(v), nan, bits)
    if o == OP.FLOAT_TRUNC:
        v = args[0]
        sort = sort_of(v.size() // 8)
        n = out_bytes * 8
        f = fp(v)
        t = z3.fpRoundToIntegral(z3.RTZ(), f)
        lim = z3.FPVal(2.0 ** (n - 1), sort)
        ok = z3.And(z3.Not(z3.fpIsNaN(f)), z3.fpGEQ(t, z3.fpNeg(lim)), z3.fpLT(t, lim))
        return z3.If(ok, z3.fpToSBV(z3.RTZ(), f, z3.BitVecSort(n)), undefined(n))
    if o in (OP.FLOAT_FLOOR, OP.FLOAT_CEIL):
        _same_size(name, args, out_bytes)
        v = args[0]
        mode = z3.RTN() if o == OP.FLOAT_FLOOR else z3.RTP()
        # A NaN gives itself quieted (one operand: the same on both architectures); the sign of zero is kept.
        return z3.If(is_nan_bits(v), quiet(v), z3.fpToIEEEBV(z3.fpRoundToIntegral(mode, fp(v))))
    if o == OP.FLOAT_ROUND:
        raise FloatUnsupported("FLOAT_ROUND (its rounding of halves is ambiguous; sleigh_fixes rewrites the one "
                               "instruction known to emit it)")
    raise FloatUnsupported(name)


def fma(arch: str, x: z3.BitVecRef, y: z3.BitVecRef, z: z3.BitVecRef, out_bytes: int) -> z3.BitVecRef:
    """drdoom_fma(x, y, z) = round(x*y + z) with one rounding (arm64 FPMulAdd, FPCR.DN = 0)."""
    if arch != "aarch64":
        raise FloatUnsupported(f"{FMA} outside arm64 (x86 FMA3 is refused in strict NaN mode)")
    n = _same_size(FMA, [x, y, z], out_bytes)
    fx, fy, fz = fp(x), fp(y), fp(z)
    val = result_bits(arch, [z, x, y], z3.fpFMA(RNE, fx, fy, fz))
    inv = z3.Or(z3.And(z3.fpIsInf(fx), z3.fpIsZero(fy)), z3.And(z3.fpIsZero(fx), z3.fpIsInf(fy)))
    qz = z3.And(is_nan_bits(z), z3.Not(is_snan_bits(z)))
    return z3.If(z3.And(qz, inv), default_nan(arch, n), val)
