"""Corrections to Ghidra's SLEIGH semantics where real CPUs were seen to disagree.

Each fix comes from checking SLEIGH against real CPUs (an M1, and x86-64 under Rosetta 2) and has a
regression test in tests/test_semantics_regressions.py. The prover trusts SLEIGH (trusted base, A1), so a
wrong instruction model can give a wrong PROVEN. Until Ghidra fixes them, Program.insn rewrites the
P-code of these instructions:

  AArch64 LDRSB/LDRSH/LDURSB/LDURSH/LDTRSB/LDTRSH Wt  sign-extend to 32 bits, then zero bits 63:32 (§1.1)
  AArch64 LDAPR/LDAPRB/LDAPRH Wt                      zero bits 63:32 of Xt (§1.2)
  AArch64 SBCS/NGCS with wzr (32-bit)                 N and Z from the result, not from the zero register (§1.3)
  x86-64  LZCNT with destination = source             CF from the source before it is overwritten (§1.4)
  x86-64  BSF/BSR                                     a zero source leaves the destination unchanged (P3);
                                                      for r32, bits 63:32 are undefined (review R10)
  x86-64  BSF/BSR/TZCNT                               closed forms instead of a loop over the bits (a memory
                                                      source with an address computation too: liftfuzz)
  x86-64  SHR/SHRD by a count in a register or 1      OF: the top bit of the source (SHR) or whether the sign
                                                      changed (SHRD) for a count of 1, unchanged for 0,
                                                      undefined above; SLEIGH swaps the two arms (liftfuzz)
  x86-64  CMPXCHG, CMPXCHG8B/16B that fail            the destination written back: a 32-bit register's bits
                                                      63:32 cleared, memory stored to (decode-check-review2 G3)
  AArch64 RMIF                                         refused: SLEIGH copies the old N into Z (liftfuzz)
  AArch64 LSE atomics (LD<op>, ST<op>, SWP, CAS, CASP) refused: SLEIGH keeps bits 63:32 of a W register
                                                      the old value goes to (LDADD w, CASB) and compares whole
                                                      registers in byte/halfword min/max (liftfuzz)
  AArch64 SBCS/NGCS wzr with wzr as a source too       the flags read the result, not the zero (liftfuzz)
  AArch64 SQNEG/SQABS/SUQADD/USQADD (scalar, vector)   rebuilt lane by lane with saturation; SLEIGH wraps, and
                                                      as one 128-bit op for vectors (tests/test_neon_saturating.py)
  AArch64 SQDMULL/SQDMLAL/SQDMLSL, SQ(R)DMULH by element
                                                      refused: lifted without saturation (and any other
                                                      saturating instruction not lifted as a CALLOTHER)
  x86-64  HLT, WBINVD, INVD, LAR, LAHF and PUSHF/PUSHFQ (they read AF, which SLEIGH never computes),
          NOP with a register operand (rdsspd); AArch64 MTE (STG, LDG, IRG, ...)
          and pointer authentication of other registers than the return address (PACIA, AUTDA, XPACI, ...)
                                                      refused: lifted to no effect or without the tag or
                                                      signature; and so is any instruction lifted to no effect
                                                      that is not a known no-op (_NO_EFFECT)

Instructions are matched by mnemonic and operands from the disassembler, and the rewrite then checks
that the P-code has the shape these notes describe. If the shape differs (a future SLEIGH that fixed
the bug, say), the instruction is left alone.

Floating point (tests/test_float_sleigh_fixes.py checks every fix against the
M1, Unicorn and, for x86-64, Rosetta 2 on edge inputs):

  AArch64 FMADD/FMSUB/FNMADD/FNMSUB (S, D)   one CALLOTHER drdoom_fma(x, y, z) = x*y + z rounded once, operands
                                             in FPMulAdd's NaN-priority order (Rn', Rm, Ra'), the negations
                                             as FLOAT_NEG before it (6.1); Ghidra rounds twice
  AArch64 FRINTZ/M/P/A/N/X/I (S, D)          round to integral in floating point (6.2); Ghidra converts to
                                             an integer
  AArch64 FCVT{Z,A,M,N,P}{S,U} (to W/X, S/D, fixed point)
                                             the rounding direction, unsigned range, saturation, NaN -> 0
                                             (6.3); Ghidra truncates as signed
  AArch64 FMIN/FMAX/FMINNM/FMAXNM (S, D)     -0 < +0 and the NaN rules (6.5)
  x86-64  CVT(T)SD2SI/CVT(T)SS2SI (+VEX)     round half to even (MXCSR under A13) instead of FLOAT_ROUND (6.6);
                                             NaN and out of range give 0x80..0 explicitly

Everything else that is a float instruction is checked against a list of instructions verified on the
chips (_A64_CHECKED below, and the x86-64 list); the rest are refused (`drdoom_refused: <reason>` CALLOTHER, which the
executor turns into UNSUPPORTED): vector and by-element float ops, half precision and x87 (FLOAT ops on
sizes other than 4 and 8 bytes), x86 FMA3/FMA4 (NaN order unverified on Intel/AMD: refused in strict
NaN mode), VEX scalar float ops (Ghidra zeroes bits 127:64), packed conversions that round by MXCSR,
FJCVTZS, FRINT32/64, FCVTXN, writes to FPCR and reads or writes of FPSR, any access to MXCSR, every x87
instruction and anything touching the x87 status, control or tag word (emms), and float instructions not yet
checked. A float fix whose P-code shape is not the one checked is refused too
(leaving Ghidra's float P-code in place would be wrong, not just slow).

The float fixes use only ordinary P-code ops plus drdoom_fma, with this meaning (which the executor must
give them; drdoom.floatsem implements it): IEEE 754 binary32/binary64 with round-to-nearest-even (A13);
FLOAT_FLOOR / FLOAT_CEIL round to integral toward -inf / +inf, keep the sign of zero, and return the
quieted input for a NaN; FLOAT_ABS / FLOAT_NEG only touch the sign bit; comparisons are IEEE (false
with a NaN, -0 == +0). FLOAT_TRUNC is only reached with NaN-free, in-range operands on any path whose
result is used: the out-of-range result is selected away, so its value never matters. FLOAT_ROUND is
never emitted (Ghidra's own emulator rounds it as floor(x + 0.5)).
"""

from __future__ import annotations

import re
import struct
from dataclasses import dataclass

from pypcode import OpCode as OP

ARCHES = ("aarch64", "x86_64")

# A unique-space offset far above anything SLEIGH allocates, for the temporaries the fixes add.
_TMP = 0x7F00_0000


@dataclass(frozen=True)
class Space:
    name: str


@dataclass(frozen=True)
class Varnode:
    space: Space
    offset: int
    size: int


@dataclass(frozen=True)
class UserOp:
    """The first input of a CALLOTHER the fixes add: names a user op the executor implements itself."""
    name: str
    space: Space = Space("const")
    offset: int = 0
    size: int = 4

    def getUserDefinedOpName(self) -> str:      # noqa: N802 - pypcode's spelling
        return self.name


# A value the CPU leaves undefined: the executor gives each execution its own fresh value, separately in
# each version, so no proof can depend on it.
UNDEFINED = "drdoom_undefined"

# out = drdoom_fma(x, y, z): x*y + z with one rounding (round to nearest even), and the architecture's NaN
# rules with the operands in this priority order (arm64 FPMulAdd: a signalling NaN in z, x, y in that
# order, else a quiet one; a quiet-NaN z with inf*0 gives the default NaN). Only arm64 emits it.
FMA = "drdoom_fma"

# An instruction the prover must not model: the user op's name is "drdoom_refused: <reason>", and the
# executor, which knows no such op, stops with UNSUPPORTED naming it.
REFUSED = "drdoom_refused"


@dataclass(frozen=True)
class Op:
    opcode: OP
    inputs: tuple
    output: Varnode | None


_REG, _UNIQUE, _CONST = Space("register"), Space("unique"), Space("const")


def _same(a, b) -> bool:
    return a is not None and b is not None and a.space.name == b.space.name \
        and a.offset == b.offset and a.size == b.size


def _op(o, opcode=None, inputs=None, output=...):
    return Op(o.opcode if opcode is None else opcode, tuple(o.inputs if inputs is None else inputs),
              o.output if output is ... else output)


def patch(arch_name: str, mnem: str, body: str, ops: list, registers: dict) -> list:
    """The corrected P-code for one instruction (its ops after IMARK), or ops unchanged."""
    m, b = mnem.lower(), body.lower().replace(" ", "")
    why = _machine_refusal(arch_name, m, b, ops)
    if why is not None:
        return _refuse(why)
    if arch_name == "aarch64":
        if m in ("ldrsb", "ldrsh", "ldursb", "ldursh", "ldtrsb", "ldtrsh") and b.startswith("w"):
            return _signed_load_w(ops)
        if m in ("ldapr", "ldaprb", "ldaprh") and b.startswith("w"):
            return _ldapr_w(ops)
        if m in ("sbcs", "ngcs") and b.startswith("wzr,"):
            return _sbcs_wzr(ops)
        if m == "rmif":
            return _refuse(f"rmif {b}: SLEIGH's flag selection is wrong")
        if _LSE.fullmatch(m):
            return _refuse(f"{m} {b}: SLEIGH gets LSE atomics wrong (bits 63:32 of a W register kept, byte and "
                           f"halfword min/max comparing the whole register)")
        if m.startswith(("sq", "uq")) or m in ("suqadd", "usqadd"):
            return _saturating_arm64(m, b, ops, registers)
        return _float_arm64(m, b, ops, registers)
    elif arch_name == "x86_64":
        if m == "lzcnt":
            return _lzcnt(ops, registers)
        if m in ("bsf", "bsr", "tzcnt"):
            return _bit_scan(ops, m)
        if m in ("shr", "shrd"):
            return _shift_of(ops, registers)
        if m.split(".")[0] in ("cmpxchg", "cmpxchg8b", "cmpxchg16b"):
            return _cmpxchg(ops)
        return _float_x86(m, b, ops, registers)
    return ops


# ---- instructions Ghidra lifts to no effect (or to a plain load, store or branch) that are not what they look like

# Instructions with no effect on the state the prover models: on these the empty P-code is right.
_NO_EFFECT = {
    # prefetches disassemble as NOP or PREFETCHW/PREFETCHWT1; fences only order memory for other threads
    "x86_64": frozenset({"nop", "endbr64", "endbr32", "pause", "lfence", "mfence", "sfence", "prefetchw",
                         "prefetchwt1"}),
    # bti: a landing pad. pac/aut with the SP or zero modifier and xpaclri sign, check and strip the return
    # address in x30: no P-code here, the executor models them (and retaa/retab's check before their return) as
    # an uninterpreted signature that must pair up (symex _PAC_SIGN). Not as no-ops: on PAC hardware unpaired
    # ones trap or return a signed value, and retaa/retab are undefined instructions on a core without PAC.
    "aarch64": frozenset({"nop", "bti", "paciasp", "pacibsp", "autiasp", "autibsp", "paciaz", "pacibz", "autiaz",
                          "autibz", "xpaclri"}),
}
# arm64 HINT immediates that are no-ops for the prover: dgh, esb, psb csync, tsb csync, gcsb dsync, csdb, clrbhb
# (chkfeat, 0x28, writes x16 on a core with the feature; unallocated hints may mean something on a newer core).
_A64_NOP_HINTS = frozenset({"0x6", "0x10", "0x11", "0x12", "0x13", "0x14", "0x16"})
# A LOAD counts: the executor runs it (its access and possible fault), as for clang's `ldr wzr, [x0]` for
# `(void)*volatile_p`, whose loaded value Ghidra drops with the write to wzr.
_EFFECTS = frozenset({OP.LOAD, OP.STORE, OP.BRANCH, OP.CBRANCH, OP.BRANCHIND, OP.CALL, OP.CALLIND, OP.CALLOTHER,
                      OP.RETURN})

# x86-64: halt, and cache invalidation (wbinvd and wbnoinvd disassemble as WBINVD), which trap in user mode;
# lar, which Ghidra lifts as a mask of the selector's own bits and ZF = 1 (the CPU reads the access rights from
# the GDT or LDT descriptor the selector names, and clears ZF, leaving the destination alone, for a bad one).
_X86_MACHINE = {"hlt": "halts the processor (a fault in user mode)",
                "wbinvd": "writes back and invalidates the caches (a fault in user mode)",
                "invd": "invalidates the caches (a fault in user mode)",
                "lar": "loads a segment descriptor's access rights from the descriptor tables"}
# x86-64: the flags as data, AF (the auxiliary carry) among them. Ghidra's x86 model never computes AF, so these
# would read the value from before the instruction that set it on the CPU, and two versions that differ only
# there would be proven equal (liftfuzz finding lahf_reads_stale_af). Jumps, set and cmov never read AF.
_X86_READS_AF = frozenset({"lahf", "pushf", "pushfq"})
# x86-64 NOPs with a register operand: the reserved-NOP space (0f 18-1f with mod = 3) newer cores assign
# instructions in; Ghidra disassembles rdsspd (f3 0f 1e c8+r, the shadow-stack pointer into r32 when CET
# shadow stacks are on) as one. Compilers pad only with the operand-free and memory forms.
_X86_REGISTER_NOP = re.compile(r"[a-z][a-z0-9]*")
# arm64 memory tagging (MTE): tags and tag checks are not modelled (Ghidra drops the tag stores and loads).
_A64_MTE = frozenset({"irg", "gmi", "addg", "subg", "subp", "subps", "stg", "stzg", "st2g", "stz2g", "stgp", "ldg",
                      "ldgm", "stgm", "stzgm"})
# arm64 pointer authentication on other registers than x30 (arm64e data and function pointers): Ghidra lifts
# signing and stripping as no-ops and the authenticating loads and branches as plain ones, but a signed pointer
# is another value than the plain one, and authentication fails (and faults) on a pointer that was not signed.
_A64_PAC = re.compile(r"(pac|aut)(i|d)(a|b|za|zb)|pac(i|d)?(a|b)1716|aut(i|d)?(a|b)1716|pacga|xpac(i|d)|"
                      r"ldra(a|b)|bl?ra(a|b)z?|eret(aa|ab)")


def _no_effect(ops: list) -> bool:
    return all(o.opcode not in _EFFECTS and (o.output is None or o.output.space.name == "unique") for o in ops)


def _machine_refusal(arch_name: str, m: str, b: str, ops: list) -> str | None:
    """Why an instruction is refused that SLEIGH lifts as less than it does, or None."""
    if arch_name == "x86_64" and m in _X86_MACHINE:
        return f"{m}: {_X86_MACHINE[m]}, which the prover does not model"
    if arch_name == "x86_64" and m in _X86_READS_AF:
        return (f"{m}: reads the flags as data, AF (the auxiliary carry) included, and Ghidra's x86 model never "
                "computes AF")
    if arch_name == "x86_64" and m == "nop" and _X86_REGISTER_NOP.fullmatch(b):
        return (f"nop {b}: a reserved NOP with a register operand, which some cores run as another instruction "
                "(rdsspd reads the shadow-stack pointer)")
    if arch_name == "aarch64" and m in _A64_MTE:
        return f"{m} {b}: memory tagging (MTE), which the prover does not model (Ghidra drops the tags)"
    if arch_name == "aarch64" and _A64_PAC.fullmatch(m):
        return (f"{m} {b}: pointer authentication of a pointer other than the return address, which the prover "
                "does not model (Ghidra lifts it without the signature)")
    if arch_name == "aarch64" and m == "hint" and b in _A64_NOP_HINTS:
        return None
    if _no_effect(ops) and m not in _NO_EFFECT.get(arch_name, ()):
        return f"{m} {b}: Ghidra lifts this instruction to no effect, but it is not a no-op"
    return None


# The LSE atomics (ARMv8.1): load-op-store, swap, compare-and-swap, with acquire/release and byte/halfword forms.
# All of them are refused (recovered C has no atomics to match them anyway), the ST* aliases (no result
# register) too.
_LSE = re.compile(r"((ld|st)(add|clr|eor|set|smax|smin|umax|umin)|swp|casp?)(a|al|l)?(b|h)?")


# ---- arm64 saturating integer NEON (and SVE) instructions: every mnemonic starting sq/uq, suqadd, usqadd

# Rebuilt lane by lane from the operands (_sat_unary).
_A64_SAT_UNARY = ("sqneg", "sqabs", "suqadd", "usqadd")
_A64_SAT_SCALAR = re.compile(r"([bhsd])(\d+)")
_A64_SAT_VECTOR = re.compile(r"v(\d+)\.(\d+)([bhsd])")
_ESIZE = {"b": 1, "h": 2, "s": 4, "d": 8}


def _saturating_arm64(m: str, b: str, ops: list, registers: dict) -> list:
    """The saturating integer instructions, every mnemonic starting sq/uq plus suqadd and usqadd (swept against
    the M1 and Unicorn; tests/test_neon_saturating.py). Ghidra lifts most as CALLOTHERs (NEON_sqadd, ...),
    which the executor refuses unless symex.USEROPS models them (uqsub and uqxtn, which match the chip);
    those are left alone. Some it lifts as plain wrapping arithmetic: sqneg and suqadd (the vector forms as
    one 128-bit op, so carries cross lanes), and the scalar, by-element and second-half forms of sqdmull,
    sqdmlal and sqdmlsl and the by-element sqdmulh and sqrdmulh (no saturation, no rounding for sqrdmulh).
    sqneg, sqabs, suqadd and usqadd are rebuilt here from their operands with saturation (Arm SatQ; sqabs
    and usqadd were CALLOTHERs, so refused before); every other saturating instruction lifted as anything
    but CALLOTHERs is refused. QC (FPSR bit 27, set on saturation) is not modelled: reading FPSR is refused
    (_float_arm64)."""
    if m in _A64_SAT_UNARY:
        return _sat_unary(m, b, registers)
    if any(o.opcode == OP.CALLOTHER for o in ops) \
            and all(o.opcode == OP.CALLOTHER or _is_zeroing(o) for o in ops):
        return ops
    return _refuse(f"{m} {b}: Ghidra lifts this saturating instruction as plain wrapping arithmetic, "
                   "without the saturation; not modelled")


def _sat_operand(s: str, registers: dict):
    """(q register offset, element size, element count) of `v3.4s` or `s3`, or None."""
    v = _A64_SAT_VECTOR.fullmatch(s)
    if v:
        n, k, e = int(v.group(1)), int(v.group(2)), _ESIZE[v.group(3)]
        if k * e not in (8, 16):
            return None
    else:
        v = _A64_SAT_SCALAR.fullmatch(s)
        if not v:
            return None
        n, k, e = int(v.group(2)), 1, _ESIZE[v.group(1)]
    q = registers.get(f"q{n}")
    return None if q is None else (q.offset, e, k)


def _sat_unary(m: str, b: str, registers: dict) -> list:
    """SQNEG/SQABS Vd, Vn and SUQADD/USQADD Vd, Vn (accumulate into Vd), scalar and vector, every size:

      sqneg   d = SatS(-sint(n))            sqabs   d = SatS(|sint(n)|)
      suqadd  d = SatS(sint(d) + uint(n))   usqadd  d = SatU(uint(d) + sint(n))

    each lane computed exactly in twice its width, then clamped to the signed (unsigned) range. All lanes are
    computed before any is written; the rest of the 32-byte vector register is zeroed, as SLEIGH does."""
    names = b.split(",")
    parsed = [_sat_operand(s, registers) for s in names]
    if len(names) != 2 or None in parsed or parsed[0][1:] != parsed[1][1:]:
        return _refuse(f"{m}: unexpected operands {b}")
    (qd, e, k), (qn, _, _) = parsed
    w = 2 * e
    c = _Code()
    smax, smin = (1 << (8 * e - 1)) - 1, -(1 << (8 * e - 1))

    def clamp(r, signed: bool):
        hi, lo = (smax, smin) if signed else ((1 << 8 * e) - 1, 0)
        over = c.op(OP.INT_SLESS, _const(hi, w), r, size=1)
        under = c.op(OP.INT_SLESS, r, _const(lo, w), size=1)
        t = c.op(OP.SUBPIECE, r, _const(0, 4), size=e)
        return c.select(over, _const(hi, e), c.select(under, _const(lo, e), t))

    lanes = []
    for i in range(k):
        d, n = Varnode(_REG, qd + i * e, e), Varnode(_REG, qn + i * e, e)
        sn = c.op(OP.INT_SEXT, n, size=w)
        if m == "sqneg":
            r, signed = c.op(OP.INT_2COMP, sn, size=w), True
        elif m == "sqabs":
            neg = c.op(OP.INT_SLESS, sn, _const(0, w), size=1)
            r, signed = c.select(neg, c.op(OP.INT_2COMP, sn, size=w), sn), True
        elif m == "suqadd":
            r = c.op(OP.INT_ADD, c.op(OP.INT_SEXT, d, size=w), c.op(OP.INT_ZEXT, n, size=w), size=w)
            signed = True
        else:
            r, signed = c.op(OP.INT_ADD, c.op(OP.INT_ZEXT, d, size=w), sn, size=w), False
        lanes.append(clamp(r, signed))
    for i, v in enumerate(lanes):
        c.op(OP.COPY, v, size=e, out=Varnode(_REG, qd + i * e, e))
    at = k * e
    while at < 0x20:
        size = next(s for s in (8, 4, 2, 1) if at % s == 0)
        c.ops.append(Op(OP.COPY, (_const(0, size),), Varnode(_REG, qd + at, size)))
        at += size
    return c.ops


def _shift_of(ops: list, registers: dict) -> list:
    """OF after SHR/SHRD (liftfuzz): `OF = (n == 1) * 0 | (n != 1) * X`, where X is the count-1 value (the
    source's top bit for SHR, the sign change for SHRD), has its arms swapped. Intel: X for a count of 1, OF
    unchanged for 0, undefined for more. Rewritten as `OF = (n == 1) * X | (n != 1) * ((n == 0) * OF |
    (n != 0) * u)` with u a fresh undefined bit. Left alone (the immediate-1 form, which SLEIGH gets right)
    unless the P-code has exactly that shape."""
    of = registers.get("OF")
    if of is None:
        return ops
    i = next((j for j, o in enumerate(ops) if o.output is not None and _same(o.output, of)), None)
    if i is None or i < 6:
        return ops
    cp, m0, neg, cp2, m1, orr = ops[i - 5:i + 1]
    if not (cp.opcode == OP.COPY and m0.opcode == OP.INT_MULT and m0.inputs[1].space.name == "const"
            and m0.inputs[1].offset == 0 and _same(m0.inputs[0], cp.output) and neg.opcode == OP.BOOL_NEGATE
            and cp2.opcode == OP.COPY and _same(cp2.inputs[0], neg.output) and m1.opcode == OP.INT_MULT
            and _same(m1.inputs[0], cp2.output) and orr.opcode == OP.INT_OR):
        return ops
    one = next((o for o in ops[:i] if o.output is not None and _same(o.output, cp.inputs[0])), None)
    if one is None or one.opcode != OP.INT_EQUAL or one.inputs[1].space.name != "const" or one.inputs[1].offset != 1:
        return ops
    if not _same(neg.inputs[0], cp.inputs[0]):
        return ops
    n, x = one.inputs[0], m1.inputs[1]
    t = [Varnode(_UNIQUE, _TMP + 0x100 * k, 1) for k in range(1, 9)]
    new = [
        Op(OP.INT_MULT, (cp.output, x), m0.output),                     # (n == 1) * X
        Op(OP.INT_EQUAL, (n, _const(0, n.size)), t[0]),                 # n == 0
        Op(OP.BOOL_NEGATE, (t[0],), t[1]),
        Op(OP.INT_MULT, (t[0], of), t[2]),                              # (n == 0) * OF
        Op(OP.CALLOTHER, (UserOp(UNDEFINED),), t[3]),
        Op(OP.INT_AND, (t[3], _const(1, 1)), t[4]),                     # an undefined bit
        Op(OP.INT_MULT, (t[1], t[4]), t[5]),
        Op(OP.INT_OR, (t[2], t[5]), t[6]),
        neg, cp2,
        Op(OP.INT_MULT, (cp2.output, t[6]), m1.output),                 # (n != 1) * (kept or undefined)
        orr,
    ]
    return ops[:i - 4] + new + ops[i + 1:]


def _signed_load_w(ops: list) -> list:
    """`Xt = sext(load)` or `Xt = zext(load)`  ->  `tmp:4 = sext(load); Xt = zext(tmp)`."""
    last = ops[-1] if ops else None
    if last is None or last.opcode not in (OP.INT_SEXT, OP.INT_ZEXT) or last.output is None \
            or last.output.space.name != "register" or last.output.size != 8 \
            or len(last.inputs) != 1 or last.inputs[0].size not in (1, 2):
        return ops
    tmp = Varnode(_UNIQUE, _TMP, 4)
    return ops[:-1] + [Op(OP.INT_SEXT, (last.inputs[0],), tmp), Op(OP.INT_ZEXT, (tmp,), last.output)]


def _ldapr_w(ops: list) -> list:
    """`Wt = v` (writes only the low half of Xt)  ->  `Xt = zext(v)`."""
    last = ops[-1] if ops else None
    if last is None or last.opcode != OP.COPY or last.output is None \
            or last.output.space.name != "register" or last.output.size != 4:
        return ops
    xt = Varnode(_REG, last.output.offset, 8)      # little-endian: Wt is the low 4 bytes of Xt
    return ops[:-1] + [Op(OP.INT_ZEXT, tuple(last.inputs), xt)]


def _sbcs_wzr(ops: list) -> list:
    """The flags read the 4-byte zero temporary that stands for wzr; point them at the real result.

    With wzr as a source too (`sbcs wzr, w1, wzr`, `ngcs wzr, wzr`) SLEIGH makes a second zero temporary
    first, so every 4-byte zero the instruction starts with counts (liftfuzz)."""
    zeros = [o.output for o in ops[:4] if o.opcode == OP.COPY and o.output is not None
             and o.output.size == 4 and o.inputs[0].space.name == "const" and o.inputs[0].offset == 0]
    if not zeros:
        return ops
    # The result: the last `x:8 = zext(r:4)` (the write to the 64-bit zero register).
    k = next((i for i in range(len(ops) - 1, -1, -1) if ops[i].opcode == OP.INT_ZEXT
              and ops[i].output is not None and ops[i].output.size == 8 and ops[i].inputs[0].size == 4), None)
    if k is None:
        return ops
    result = ops[k].inputs[0]
    out = ops[:k + 1]
    for o in ops[k + 1:]:
        out.append(_op(o, inputs=[result if any(_same(v, z) for z in zeros) else v for v in o.inputs]))
    return out


def _lzcnt(ops: list, registers: dict) -> list:
    """`dst = lzcount(src); ...; CF = src == 0` with dst = src: copy src first and test the copy."""
    if not ops or ops[0].opcode != OP.LZCOUNT or not _same(ops[0].output, ops[0].inputs[0]):
        return ops
    cf = registers.get("CF")
    src = ops[0].inputs[0]
    saved = Varnode(_UNIQUE, _TMP, src.size)
    out = [Op(OP.COPY, (src,), saved), ops[0]]
    fixed = False
    for o in ops[1:]:
        if cf is not None and o.output is not None and o.output.space.name == "register" \
                and o.output.offset == cf.offset and o.output.size == cf.size:
            o = _op(o, inputs=[saved if _same(v, src) else v for v in o.inputs])
            fixed = True
        out.append(o)
    return out if fixed else ops


def _cmpxchg(ops: list) -> list:
    """The CPU writes cmpxchg's destination back when the comparison fails (Intel SDM), which SLEIGH leaves
    out: a 32-bit register then has bits 63:32 cleared, and memory is written with its old value (a fault
    where it is read-only). Added before the branch on the comparison, where the destination still holds its
    old value: the arm where it succeeds writes the destination again (decode-check-review2 G3)."""
    k = next((i for i, o in enumerate(ops) if o.opcode == OP.CBRANCH and o.inputs[0].space.name == "const"), None)
    if k is None:
        return ops
    load = next((o for o in ops[:k] if o.opcode == OP.LOAD), None)
    if load is not None:
        st = [o for o in ops[k + 1:] if o.opcode == OP.STORE]
        if len(st) != 1 or not _same(st[0].inputs[1], load.inputs[1]):
            return ops
        return [*ops[:k], Op(OP.STORE, (st[0].inputs[0], st[0].inputs[1], load.output), None), *ops[k:]]
    first = ops[0] if ops else None
    if first is None or first.opcode != OP.COPY or first.inputs[0].space.name != "register":
        return ops
    d = first.inputs[0]
    if d.size != 4:
        return ops                      # 8, 16 and 64 bits: writing the old value back changes nothing
    return [*ops[:k], Op(OP.INT_ZEXT, (d,), Varnode(d.space, d.offset, 8)), *ops[k:]]


def _const(v: int, size: int) -> Varnode:
    return Varnode(_CONST, v & ((1 << size * 8) - 1), size)


def _bit_scan(ops: list, mnem: str) -> list:
    """Closed forms for the bit-scan loops, and the zero-source rule for BSF/BSR.

    SLEIGH writes these as a P-code loop over the bits, which forks once per bit (64 paths for a 64-bit
    operand, past the step limit). The loop is replaced by straight-line P-code:

      tzcnt, bsf:  n = popcount(~x & (x - 1))      (the count of trailing zeros; the width for x = 0)
      bsr:         n = (width - 1) - lzcount(x)

    BSF/BSR: `ZF = x == 0; t = ZF == 1; if (t) goto <write>; <loop>; dst = n [; Rdst = zext(dst)]`.
    A zero source leaves the destination unchanged (AMD documents it; Rosetta and Intel parts do it), so
    the zero test now jumps past the end of the instruction. TZCNT has no zero test.

    The 32-bit forms (the ones ending in `Rdst = zext(dst)`) differ between CPUs at a zero source: Intel
    and Unicorn clear bits 63:32 of Rdst, Rosetta 2 keeps them (review R10). There the zero test jumps to
    `Rdst = concat(undefined, dst)`: the low half is kept, the high half is undefined.
    """
    # A memory source's address computation may come first (`t = RSP - 8; counter = 0; ...`): keep it in front.
    # Relative branches count ops from where they are, so moving the rest as a block keeps them right.
    lead = 0
    while lead < len(ops) and ops[lead].opcode in (OP.INT_ADD, OP.INT_SUB, OP.INT_MULT, OP.COPY) \
            and ops[lead].output is not None and ops[lead].output.space.name == "unique" \
            and not (ops[lead].opcode == OP.COPY and ops[lead].inputs[0].space.name == "const"):
        lead += 1
    if lead:
        sub = ops[lead:]
        fixed = _bit_scan(sub, mnem)
        return ops if fixed is sub else ops[:lead] + fixed
    if not ops or ops[0].opcode != OP.COPY or ops[0].inputs[0].space.name != "const" or ops[0].output is None:
        return ops
    counter = ops[0].output
    back = [i for i, o in enumerate(ops) if o.opcode == OP.BRANCH and o.inputs[0].space.name == "const"]
    if len(back) != 1:
        return ops
    tail = ops[back[0] + 1:]
    if mnem == "tzcnt":
        # `counter = 0; [tmp = *addr;] v = src; <loop>`: a memory operand adds a LOAD before the copy.
        j = 1
        while j < len(ops) and ops[j].opcode == OP.LOAD:
            j += 1
        if j >= len(ops) or ops[j].opcode != OP.COPY:
            return ops
        src, prefix = ops[j].inputs[0], ops[1:j]
    else:
        k = next((i for i, o in enumerate(ops) if o.opcode == OP.CBRANCH), None)
        test = next((o for o in ops[:k] if o.opcode == OP.INT_EQUAL and o.inputs[1].space.name == "const"
                     and o.inputs[1].offset == 0), None) if k is not None else None
        if test is None or any(t.opcode not in (OP.COPY, OP.INT_ZEXT) or t.output is None
                               or t.output.space.name != "register" for t in tail):
            return ops
        src, prefix = test.inputs[0], ops[:k]
    w = src.size
    if counter.size != w:
        return ops
    t1, t2, t3 = (Varnode(_UNIQUE, _TMP + 0x100 * i, w) for i in (1, 2, 3))
    if mnem == "bsr":
        calc = [Op(OP.LZCOUNT, (src,), t1), Op(OP.INT_SUB, (_const(w * 8 - 1, w), t1), counter)]
    else:
        calc = [Op(OP.INT_SUB, (src, _const(1, w)), t1), Op(OP.INT_NEGATE, (src,), t2),
                Op(OP.INT_AND, (t2, t1), t3), Op(OP.POPCOUNT, (t3,), counter)]
    if mnem == "tzcnt":
        return prefix + calc + tail
    k = len(prefix)
    size = ops[k].inputs[0].size
    end = k + 1 + len(calc) + len(tail)
    zext = tail[-1] if tail and tail[-1].opcode == OP.INT_ZEXT else None
    if zext is not None and zext.output.size == 8 and zext.inputs[0].size == 4:
        # if (zero) goto Z; <calc>; <tail>; goto end; Z: u = undefined; Rdst = concat(u, dst)
        undef = Varnode(_UNIQUE, _TMP + 0x400, 4)
        zero = [Op(OP.CALLOTHER, (UserOp(UNDEFINED),), undef), Op(OP.PIECE, (undef, zext.inputs[0]), zext.output)]
        skip = Op(OP.CBRANCH, (_const(end + 1 - k, size),) + tuple(ops[k].inputs[1:]), None)
        done = Op(OP.BRANCH, (_const(1 + len(zero), size),), None)
        return prefix + [skip] + calc + tail + [done] + zero
    skip = Op(OP.CBRANCH, (_const(end - k, size),) + tuple(ops[k].inputs[1:]), None)
    return prefix + [skip] + calc + tail


# --------------------------------------------------------------------------- floating point

_FLOAT_OPS = frozenset(o for o in OP if o.name.startswith("FLOAT_"))
_FLOAT_COMPARE = frozenset({OP.FLOAT_EQUAL, OP.FLOAT_NOTEQUAL, OP.FLOAT_LESS, OP.FLOAT_LESSEQUAL, OP.FLOAT_NAN})


def _refuse(reason: str) -> list:
    return [Op(OP.CALLOTHER, (UserOp(f"{REFUSED}: {reason}"),), None)]


def _float_sizes(o) -> list[int]:
    """The sizes of the operands a FLOAT op reads or writes as floating-point values."""
    if o.opcode == OP.FLOAT_INT2FLOAT:
        return [o.output.size]
    if o.opcode == OP.FLOAT_TRUNC or o.opcode in _FLOAT_COMPARE:
        return [v.size for v in o.inputs]
    return [v.size for v in o.inputs] + [o.output.size]


def _bad_float_size(ops: list) -> int | None:
    for o in ops:
        if o.opcode in _FLOAT_OPS:
            for s in _float_sizes(o):
                if s not in (4, 8):
                    return s
    return None


def _touches(ops: list, reg, *, reads: bool, writes: bool) -> bool:
    """Does any op read (an input) or write (the output) a varnode overlapping register `reg`?"""
    if reg is None:
        return False

    def hit(v) -> bool:
        return v is not None and v.space.name == "register" and v.offset < reg.offset + reg.size \
            and reg.offset < v.offset + v.size
    return any((writes and hit(o.output)) or (reads and any(hit(v) for v in o.inputs)) for o in ops)


def _fbits(x: float, n: int) -> int:
    return struct.unpack("<Q" if n == 8 else "<I", struct.pack("<d" if n == 8 else "<f", x))[0]


def _fconst(x: float, n: int) -> Varnode:
    """An exactly representable float constant (its bit pattern)."""
    return Varnode(_CONST, _fbits(x, n), n)


def _quiet_bit(n: int) -> int:
    return 1 << (51 if n == 8 else 22)


def _inf_bits(n: int) -> int:
    return 0x7FF0000000000000 if n == 8 else 0x7F800000


class _Code:
    """Straight-line P-code with fresh unique temporaries (above those the integer fixes use)."""

    def __init__(self) -> None:
        self.ops: list = []
        self._next = _TMP + 0x10000

    def op(self, opcode, *inputs, size: int, out=None):
        if out is None:
            out = Varnode(_UNIQUE, self._next, size)
            self._next += 0x10
        self.ops.append(Op(opcode, tuple(inputs), out))
        return out

    def select(self, cond, a, b):
        """a if the 1-byte boolean cond else b, as bit masks (no branch, so no fork in the executor)."""
        n = a.size
        mask = self.op(OP.INT_2COMP, self.op(OP.INT_ZEXT, cond, size=n), size=n)
        diff = self.op(OP.INT_AND, self.op(OP.INT_XOR, a, b, size=n), mask, size=n)
        return self.op(OP.INT_XOR, b, diff, size=n)

    def round_integral(self, x, mode: str):
        """x rounded to an integral float: m toward -inf, p toward +inf, z toward zero, a to nearest with
        ties away from zero, n to nearest with ties to even. Exact for every input:

          f = floor(|x|) is exact, d = |x| - f is exact (Sterbenz for |x| >= 1, f = 0 below), f + 1 is
          exact whenever it is chosen (then |x| < 2^52, or 2^23 for float), f * 0.5 is exact (f is 0 or
          >= 1). The sign is copied back from x, so -0.3 rounds to -0 and a NaN comes out as quiet(x)
          (floor of |NaN| is quiet(|NaN|)), as the chip's FPRoundInt does. inf: f = inf, d = NaN, so no
          rounding up: inf.
        """
        n = x.size
        if mode == "m":
            return self.op(OP.FLOAT_FLOOR, x, size=n)
        if mode == "p":
            return self.op(OP.FLOAT_CEIL, x, size=n)
        ax = self.op(OP.FLOAT_ABS, x, size=n)
        f = self.op(OP.FLOAT_FLOOR, ax, size=n)
        if mode in ("a", "n"):
            half = _fconst(0.5, n)
            d = self.op(OP.FLOAT_SUB, ax, f, size=n)
            if mode == "a":
                up = self.op(OP.FLOAT_LESSEQUAL, half, d, size=1)
            else:
                gt = self.op(OP.FLOAT_LESS, half, d, size=1)
                tie = self.op(OP.FLOAT_EQUAL, d, half, size=1)
                h = self.op(OP.FLOAT_MULT, f, half, size=n)
                odd = self.op(OP.FLOAT_NOTEQUAL, h, self.op(OP.FLOAT_FLOOR, h, size=n), size=1)
                up = self.op(OP.BOOL_OR, gt, self.op(OP.BOOL_AND, tie, odd, size=1), size=1)
            f = self.select(up, self.op(OP.FLOAT_ADD, f, _fconst(1.0, n), size=n), f)
        sign = 1 << (8 * n - 1)
        mag = self.op(OP.INT_AND, f, _const(~sign, n), size=n)
        return self.op(OP.INT_OR, mag, self.op(OP.INT_AND, x, _const(sign, n), size=n), size=n)

    def to_int(self, x, r, k: int, signed: bool, saturate: bool):
        """The k-byte integer for x, already rounded to the integral float r. arm64 (saturate): NaN -> 0,
        out of range -> the nearest end of the range. x86 (not saturate, signed only): NaN or out of range
        -> the integer indefinite 0x80..0. FLOAT_TRUNC is applied only to values it can convert exactly."""
        n = r.size
        nan = self.op(OP.FLOAT_NAN, x, size=1)
        if signed:
            low = self.op(OP.FLOAT_LESS, r, _fconst(-2.0 ** (8 * k - 1), n), size=1)
            high = self.op(OP.FLOAT_LESSEQUAL, _fconst(2.0 ** (8 * k - 1), n), r, size=1)
            t = self.op(OP.FLOAT_TRUNC, r, size=k)
            smin = _const(1 << (8 * k - 1), k)
            if not saturate:
                bad = self.op(OP.BOOL_OR, nan, self.op(OP.BOOL_OR, low, high, size=1), size=1)
                return self.select(bad, smin, t)
            v = self.select(high, _const((1 << (8 * k - 1)) - 1, k), self.select(low, smin, t))
            return self.select(nan, _const(0, k), v)
        assert saturate
        neg = self.op(OP.FLOAT_LESS, r, _fconst(0.0, n), size=1)          # r is integral: r <= -1
        high = self.op(OP.FLOAT_LESSEQUAL, _fconst(2.0 ** (8 * k), n), r, size=1)
        if k == 4:
            t = self.op(OP.SUBPIECE, self.op(OP.FLOAT_TRUNC, r, size=8), _const(0, 4), size=4)
        else:
            # [2^63, 2^64) is past FLOAT_TRUNC's signed range: convert r - 2^63 (exact there) and add 2^63.
            big = self.op(OP.FLOAT_LESSEQUAL, _fconst(2.0 ** 63, n), r, size=1)
            lo = self.op(OP.FLOAT_TRUNC, r, size=8)
            shifted = self.op(OP.FLOAT_TRUNC, self.op(OP.FLOAT_SUB, r, _fconst(2.0 ** 63, n), size=n), size=8)
            t = self.select(big, self.op(OP.INT_XOR, shifted, _const(1 << 63, 8), size=8), lo)
        v = self.select(high, _const(-1, k), self.select(neg, _const(0, k), t))
        return self.select(nan, _const(0, k), v)


def _is_zeroing(o) -> bool:
    """`reg = 0`: the COPYs SLEIGH adds to clear the rest of a vector register (or bits 63:32 of Xd)."""
    return o.opcode == OP.COPY and o.output is not None and o.output.space.name == "register" \
        and o.inputs[0].space.name == "const" and o.inputs[0].offset == 0


# ---- arm64

_A64_FMA = {"fmadd": (False, False), "fmsub": (True, False), "fnmadd": (True, True), "fnmsub": (False, True)}
_A64_FRINT = {"frintz": "z", "frintm": "m", "frintp": "p", "frinta": "a", "frintn": "n",
              "frintx": "n", "frinti": "n"}      # x and i: FPCR's rounding mode, nearest-even under A13
_A64_FCVT = re.compile(r"fcvt([zamnp])([su])$")
_A64_MINMAX = ("fmin", "fmax", "fminnm", "fmaxnm")
# Checked on the M1 against Ghidra's P-code, scalar forms only.
_A64_CHECKED = frozenset({"fadd", "fsub", "fmul", "fdiv", "fsqrt", "fneg", "fabs", "fnmul", "fcmp", "fcmpe",
                          "fccmp", "fccmpe", "fcsel", "fcvt", "scvtf", "ucvtf", "fmov", "movi"})
_A64_WRONG = {
    "fjcvtzs": "fjcvtzs (JavaScript conversion: modulo 2^32, sets Z) is lifted as a plain truncation",
    "frint32x": "frint32x is lifted as a conversion to a 32-bit integer stored as raw bits",
    "frint32z": "frint32z is lifted as a conversion to a 32-bit integer stored as raw bits",
    "frint64x": "frint64x is lifted as a conversion to a 64-bit integer stored as raw bits",
    "frint64z": "frint64z is lifted as a conversion to a 64-bit integer stored as raw bits",
    "fcvtxn": "fcvtxn (round-to-odd narrowing) is lifted as an ordinary round-to-nearest conversion",
}
_VECTOR_OPERAND = re.compile(r"(^|,)v\d+\.")
_FBITS = re.compile(r",#(0x[0-9a-f]+|\d+)$")


def _fixed_point_refusal(m: str, b: str, ops: list, fbits: int) -> str | None:
    """Fixed-point conversions are lifted with a scale factor `int2float(2^fbits)`. Ghidra computes it in
    64 bits: 2^63 comes out negative and 2^64 as 1. The vector-register forms are an unimplemented
    CALLOTHER (fcvtzs) or take |x| first (fcvtzu)."""
    if m.startswith("fcvt") and b[:1] in ("b", "h", "s", "d", "q"):
        return f"{m} {b}: fixed-point conversion to a vector register, which Ghidra lifts wrongly"
    scale = [o for o in ops if o.opcode == OP.FLOAT_INT2FLOAT and o.inputs[0].space.name == "const"]
    if len(scale) != 1:
        return f"{m} {b}: the fixed-point P-code is not the shape that was checked"
    c = scale[0].inputs[0]
    v = c.offset - (1 << 8 * c.size) if c.offset >> (8 * c.size - 1) else c.offset
    if v != 1 << fbits:
        return f"{m} with {fbits} fraction bits: Ghidra's scale factor is {v}, not 2^{fbits}"
    return None


def _float_arm64(m: str, b: str, ops: list, registers: dict) -> list:
    if _touches(ops, registers.get("fpcr"), reads=False, writes=True):
        return _refuse("writes fpcr (rounding mode, flush-to-zero, default NaN): the prover assumes "
                       "FPCR = 0 throughout (A13)")
    if _touches(ops, registers.get("fpsr"), reads=True, writes=True):
        # Writes too (msr fpsr): the caller sees the cumulative flags (and QC) this function leaves.
        return _refuse("reads or writes fpsr (the float exception flags and QC, which the prover does not "
                       "model; the caller sees what the function leaves there)")
    if m == "msr":
        # A write to a system register (tpidr_el0, nzcv as a whole, ...): state the caller or later code can
        # see that the prover does not model (main review 5, F1).
        return _refuse(f"msr {b}: writes a system register, which the prover does not model")
    floaty = any(o.opcode in _FLOAT_OPS for o in ops)
    if not floaty and not (m.startswith("f") and any(o.opcode == OP.CALLOTHER for o in ops)):
        return ops
    if _VECTOR_OPERAND.search(b):
        return _refuse(f"{m} with vector or by-element operands: Ghidra lifts these float instructions "
                       "wrongly (one float op on a whole 16-byte register, wrong lanes, fmls multiplies by "
                       "the destination); not modelled")
    size = _bad_float_size(ops)
    if size is not None:
        return _refuse(f"{m}: floating point on a {size}-byte value (half precision is not modelled)")
    if m in _A64_WRONG:
        return _refuse(_A64_WRONG[m])
    fixed = _FBITS.search(b)
    if fixed and m in ("fcvtzs", "fcvtzu", "scvtf", "ucvtf"):
        why = _fixed_point_refusal(m, b, ops, int(fixed.group(1), 0))
        if why:
            return _refuse(why)
    if m in _A64_FMA and b[:1] in ("d", "s"):
        return _fused_arm64(ops, m)
    if m in _A64_FRINT and b[:1] in ("d", "s"):
        return _frint(ops, _A64_FRINT[m], m)
    cvt = _A64_FCVT.match(m)
    if cvt:
        return _fcvt_int(ops, cvt.group(1), cvt.group(2) == "s", m)
    if m in _A64_MINMAX and b[:1] in ("d", "s"):
        return _fminmax(m, b, registers)
    if m in _A64_CHECKED:
        return ops
    return _refuse(f"{m}: this floating-point instruction's P-code has not been checked against the chip")


def _fma_neg(v, k: int):
    t = Varnode(_UNIQUE, _TMP + 0x800 + 0x100 * k, v.size)
    return Op(OP.FLOAT_NEG, (v,), t), t


def _fused_arm64(ops: list, mnem: str) -> list:
    """FMADD/FMSUB/FNMADD/FNMSUB: SLEIGH's multiply-then-add (two roundings) -> one drdoom_fma.

    SLEIGH (pypcode 4.1):                        rewritten to (Arm: negate operands, then one FPMulAdd):
      fmadd  Rd = Ra + Rn*Rm  t = Rm*Rn; Rd = Ra + t          Rd = fma(Rn, Rm, Ra)
      fmsub  Rd = Ra - Rn*Rm  t = Rm*Rn; Rd = Ra - t          n = -Rn; Rd = fma(n, Rm, Ra)
      fnmadd Rd = -Ra - Rn*Rm t = Rn*Rm; u = -t; Rd = u - Ra  n = -Rn; a = -Ra; Rd = fma(n, Rm, a)
      fnmsub Rd = -Ra + Rn*Rm t = Rn*Rm; Rd = t - Ra          a = -Ra; Rd = fma(Rn, Rm, a)
    then the COPYs that zero the rest of the vector register, kept. FPNeg flips the sign of a NaN too
    (FPCR.AH = 0), so a NaN chosen from a negated operand comes out sign-flipped, as on the M1.
    """
    neg_n, neg_a = _A64_FMA[mnem]
    bad = _refuse(f"{mnem}: the P-code is not the multiply-then-add shape the fused multiply-add fix was "
                  "checked against")
    if len(ops) < 2 or ops[0].opcode != OP.FLOAT_MULT:
        return bad
    mul = ops[0]
    if mnem == "fnmadd":
        if len(ops) < 3 or ops[1].opcode != OP.FLOAT_NEG or not _same(ops[1].inputs[0], mul.output):
            return bad
        last, rest, want, prod = ops[2], ops[3:], (OP.FLOAT_SUB, 0), ops[1].output
    else:
        last, rest, prod = ops[1], ops[2:], mul.output
        want = {"fmadd": (OP.FLOAT_ADD, 1), "fmsub": (OP.FLOAT_SUB, 1), "fnmsub": (OP.FLOAT_SUB, 0)}[mnem]
    if last.opcode != want[0] or len(last.inputs) != 2 or not _same(last.inputs[want[1]], prod) \
            or not all(_is_zeroing(o) for o in rest):
        return bad
    ra = last.inputs[1 - want[1]]
    rn, rm = (mul.inputs[1], mul.inputs[0]) if mnem in ("fmadd", "fmsub") else (mul.inputs[0], mul.inputs[1])
    if len({rn.size, rm.size, ra.size, last.output.size}) != 1 or rn.size not in (4, 8):
        return bad
    pre = []
    if neg_n:
        o, rn = _fma_neg(rn, 0)
        pre.append(o)
    if neg_a:
        o, ra = _fma_neg(ra, 1)
        pre.append(o)
    return pre + [Op(OP.CALLOTHER, (UserOp(FMA), rn, rm, ra), last.output)] + list(rest)


def _frint(ops: list, mode: str, mnem: str) -> list:
    """FRINT*: SLEIGH's `Rd = trunc(Rn)` (a float-to-integer conversion) -> round to integral in float."""
    first = ops[0] if ops else None
    if first is None or first.opcode != OP.FLOAT_TRUNC or first.inputs[0].size != first.output.size \
            or first.output.space.name != "register" or not all(_is_zeroing(o) for o in ops[1:]):
        return _refuse(f"{mnem}: the P-code is not the shape the round-to-integral fix was checked against")
    c = _Code()
    r = c.round_integral(first.inputs[0], mode)
    c.op(OP.COPY, r, size=r.size, out=first.output)
    return c.ops + list(ops[1:])


def _fcvt_int(ops: list, mode: str, signed: bool, mnem: str) -> list:
    """FCVT{Z,A,M,N,P}{S,U}: SLEIGH's `Rd = trunc(src)` (signed, toward zero, out of range undefined) ->
    round with the instruction's direction, then saturate to the signed or unsigned range, NaN -> 0
    (Arm FPToFixed). The fixed-point forms' scaling (`src = Rn * 2^fbits`, exact or overflowing to an
    infinity that saturates the same way) is kept in front."""
    k = next((i for i, o in enumerate(ops) if o.opcode == OP.FLOAT_TRUNC), None)
    bad = _refuse(f"{mnem}: the P-code is not the shape the float-to-integer fix was checked against")
    if k is None:
        return bad
    trunc = ops[k]
    prefix, suffix = ops[:k], ops[k + 1:]
    if trunc.inputs[0].size not in (4, 8) or trunc.output.size not in (4, 8) \
            or trunc.output.space.name != "register" or not all(_is_zeroing(o) for o in suffix) \
            or any(o.opcode not in (OP.FLOAT_INT2FLOAT, OP.FLOAT_MULT) for o in prefix):
        return bad
    src = trunc.inputs[0]
    c = _Code()
    r = c.round_integral(src, mode)
    v = c.to_int(src, r, trunc.output.size, signed, saturate=True)
    c.op(OP.COPY, v, size=v.size, out=trunc.output)
    return list(prefix) + c.ops + list(suffix)


def _fminmax(m: str, b: str, registers: dict) -> list:
    """FMIN/FMAX/FMINNM/FMAXNM, rebuilt from the operands (SLEIGH: compare-and-select, which gets -0/+0
    and NaNs wrong; fminnm is an unimplemented CALLOTHER). Arm FPMin/FPMax with FPCR = 0:

      any NaN operand -> the first signalling NaN, quieted, else the first quiet NaN (FPProcessNaNs);
      else the smaller (larger) value, and for equal values (only -0/+0 differ in bits) the OR (AND) of
      the two patterns: min(-0, +0) = -0, max(-0, +0) = +0.
      FMINNM/FMAXNM first replace a lone quiet NaN by +inf (-inf for max), so the number wins (FPMinNum).
    """
    names = b.split(",")
    if len(names) != 3 or any(nm not in registers for nm in names):
        return _refuse(f"{m}: unexpected operands {b}")
    rd, a, bb = (Varnode(_REG, registers[nm].offset, registers[nm].size) for nm in names)
    n = rd.size
    if n not in (4, 8) or a.size != n or bb.size != n or rd.offset % 0x20:
        return _refuse(f"{m}: unexpected operands {b}")
    is_min = m in ("fmin", "fminnm")
    q = _const(_quiet_bit(n), n)
    zero = _const(0, n)
    c = _Code()

    def kinds(x):
        nan = c.op(OP.FLOAT_NAN, x, size=1)
        quiet_set = c.op(OP.INT_NOTEQUAL, c.op(OP.INT_AND, x, q, size=n), zero, size=1)
        signalling = c.op(OP.BOOL_AND, nan, c.op(OP.BOOL_NEGATE, quiet_set, size=1), size=1)
        return nan, c.op(OP.BOOL_AND, nan, quiet_set, size=1), signalling

    if m.endswith("nm"):
        _, qa, _ = kinds(a)
        _, qb, _ = kinds(bb)
        inf = _const(_inf_bits(n) | (0 if is_min else 1 << (8 * n - 1)), n)
        only_a = c.op(OP.BOOL_AND, qa, c.op(OP.BOOL_NEGATE, qb, size=1), size=1)
        only_b = c.op(OP.BOOL_AND, qb, c.op(OP.BOOL_NEGATE, qa, size=1), size=1)
        a, bb = c.select(only_a, inf, a), c.select(only_b, inf, bb)
    na, _, sa = kinds(a)
    nb, _, sb = kinds(bb)
    first = c.op(OP.BOOL_OR, sa, c.op(OP.BOOL_AND, c.op(OP.BOOL_NEGATE, sb, size=1), na, size=1), size=1)
    nan_result = c.select(first, c.op(OP.INT_OR, a, q, size=n), c.op(OP.INT_OR, bb, q, size=n))
    better = c.op(OP.FLOAT_LESS, a, bb, size=1) if is_min else c.op(OP.FLOAT_LESS, bb, a, size=1)
    equal = c.op(OP.FLOAT_EQUAL, a, bb, size=1)
    tie = c.op(OP.INT_OR if is_min else OP.INT_AND, a, bb, size=n)
    number = c.select(better, a, c.select(equal, tie, bb))
    res = c.select(c.op(OP.BOOL_OR, na, nb, size=1), nan_result, number)
    c.op(OP.COPY, res, size=n, out=Varnode(_REG, rd.offset, n))
    # Zero the rest of the vector register, as SLEIGH does for the other scalar float instructions.
    if n == 4:
        c.ops.append(Op(OP.COPY, (_const(0, 4),), Varnode(_REG, rd.offset + 4, 4)))
    for off in (8, 0x10, 0x18):
        c.ops.append(Op(OP.COPY, (_const(0, 8),), Varnode(_REG, rd.offset + off, 8)))
    return c.ops


# ---- x86-64

_X86_CVT = re.compile(r"v?cvt(t?)s[sd]2si$")
_X86_SCALAR = re.compile(r"(add|sub|mul|div|sqrt|min|max)s[sd]|cmp(eq|lt|le|unord|neq|nlt|nle|ord)s[sd]"
                         r"|cvtsi2s[sd]|cvtsd2ss|cvtss2sd|u?comis[sd]")
_X86_MXCSR = frozenset({"ldmxcsr", "vldmxcsr", "stmxcsr", "vstmxcsr", "fxrstor", "fxrstor64", "xrstor",
                        "xrstor64", "xrstors", "xrstors64", "fxsave", "fxsave64", "xsave", "xsave64",
                        "xsaveopt", "xsaveopt64", "xsavec", "xsavec64", "xsaves", "xsaves64"})
_X86_MXCSR_ROUNDED = frozenset({"cvtpd2dq", "cvtps2dq", "cvtpd2pi", "cvtps2pi"})
# The x87 state a caller can see: status word (exception flags, TOP), control word (precision, rounding),
# tag word, the last-instruction pointers and the condition codes. emms/femms rewrite the tag word.
_X87_STATE = ("C0", "C1", "C2", "C3", "FPUControlWord", "FPUStatusWord", "FPUTagWord", "FPULastInstructionOpcode",
              "FPUDataPointer", "FPUInstructionPointer", "FPUPointerSelector", "FPUDataSelector")


def _float_x86(m: str, b: str, ops: list, registers: dict) -> list:
    if m in _X86_MXCSR or _touches(ops, registers.get("MXCSR"), reads=True, writes=True):
        return _refuse(f"{m} reads or writes MXCSR (rounding mode and exception flags): the prover assumes "
                       "MXCSR = 0x1F80 throughout (A13) and does not model the flags")
    if m.startswith(("vfm", "vfnm")):
        return _refuse(f"{m}: x86 FMA3/FMA4 fused multiply-add; the chip's NaN-propagation order is not "
                       "verified on Intel/AMD hardware (Rosetta 2 disagrees with the documented order), so it "
                       "is refused in strict NaN mode")
    floaty = any(o.opcode in _FLOAT_OPS for o in ops)
    if not floaty and (m.startswith("f") or m in ("emms", "femms")
                       or any(_touches(ops, registers.get(r), reads=True, writes=True) for r in _X87_STATE)):
        # fnclex, fninit, fldcw, fnsave / frstor, fldenv / fnstenv, fxch, ...: every x87 instruction (they all
        # start with f) and anything else that touches the x87 status, control or tag word (review round 4).
        return _refuse(f"{m}: x87 state (status, control or tag word, x87 registers), which the prover does not "
                       "model and the caller can see")
    if not floaty:
        return ops
    size = _bad_float_size(ops)
    if size is not None:
        return _refuse(f"{m}: floating point on a {size}-byte value (x87 extended precision is not modelled)")
    if _X86_CVT.match(m):
        return _x86_cvt_int(ops, m, truncate=bool(_X86_CVT.match(m).group(1)))
    if m.lstrip("v") in _X86_MXCSR_ROUNDED:
        return _refuse(f"{m} rounds by MXCSR (to nearest even) but Ghidra lifts it as a truncation")
    if _X86_SCALAR.fullmatch(m):
        return ops
    if m.startswith("v") and _X86_SCALAR.fullmatch(m[1:]):
        if "comis" in m:
            return ops                       # flags only, nothing written to a vector register
        return _refuse(f"{m}: Ghidra zeroes bits 127:64 of the destination; the chip copies them from the "
                       "first source operand (checked under Rosetta 2 with vaddsd)")
    return _refuse(f"{m}: this floating-point instruction's P-code has not been checked against the chip")


def _x86_cvt_int(ops: list, mnem: str, truncate: bool) -> list:
    """CVTSD2SI/CVTSS2SI (+VEX): SLEIGH's `t = round(x); dst = trunc(t)` rounds halves away from zero;
    the chip rounds by MXCSR, to nearest even under A13 (Rosetta 2: cvtsd2si(2.5) = 2). vcvtsd2si r64 is
    even lifted as `RAX = round(x)`, a float result in an integer register. CVTTSD2SI/CVTTSS2SI truncate.
    Both give the integer indefinite 0x80..0 for NaN and out-of-range inputs, written out here so that
    FLOAT_TRUNC never sees an out-of-range value."""
    bad = _refuse(f"{mnem}: the P-code is not the shape the conversion fix was checked against")
    first = OP.FLOAT_TRUNC if truncate else OP.FLOAT_ROUND
    i = next((j for j, o in enumerate(ops) if o.opcode in _FLOAT_OPS), None)
    if i is None or ops[i].opcode != first:
        return bad
    src, dst, j = ops[i].inputs[0], ops[i].output, i + 1
    if not truncate and j < len(ops) and ops[j].opcode == OP.FLOAT_TRUNC and _same(ops[j].inputs[0], dst):
        dst, j = ops[j].output, j + 1
    rest = ops[j:]
    if src.size not in (4, 8) or dst.size not in (4, 8) or dst.space.name != "register" \
            or any(o.opcode in _FLOAT_OPS for o in ops[:i] + rest):
        return bad
    c = _Code()
    r = c.round_integral(src, "z" if truncate else "n")
    v = c.to_int(src, r, dst.size, signed=True, saturate=False)
    c.op(OP.COPY, v, size=v.size, out=dst)
    if dst.size == 4 and not any(o.opcode == OP.INT_ZEXT and _same(o.inputs[0], dst) for o in rest):
        # vcvtss2si/vcvttss2si/vcvttsd2si r32 are lifted without the zero-extension into the 64-bit
        # register that every 32-bit destination gets (Rosetta 2 and Unicorn clear bits 63:32).
        c.op(OP.INT_ZEXT, dst, size=8, out=Varnode(_REG, dst.offset, 8))
    return list(ops[:i]) + c.ops + list(rest)
