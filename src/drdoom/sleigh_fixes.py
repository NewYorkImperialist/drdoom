"""Corrections to Ghidra's SLEIGH semantics where real CPUs were seen to disagree.

Each fix comes from spike/SEMANTICS-VALIDATION.md (checked on an M1 and under Rosetta) and has a
regression test in tests/test_semantics_regressions.py. The prover trusts SLEIGH (trusted base, A1), so a
wrong instruction model can give a wrong PROVEN. Until Ghidra fixes them, Program.insn rewrites the
P-code of these instructions:

  AArch64 LDRSB/LDRSH/LDURSB/LDURSH/LDTRSB/LDTRSH Wt  sign-extend to 32 bits, then zero bits 63:32 (§1.1)
  AArch64 LDAPR/LDAPRB/LDAPRH Wt                      zero bits 63:32 of Xt (§1.2)
  AArch64 SBCS/NGCS with wzr (32-bit)                 N and Z from the result, not from the zero register (§1.3)
  x86-64  LZCNT with destination = source             CF from the source before it is overwritten (§1.4)
  x86-64  BSF/BSR                                     a zero source leaves the destination unchanged (P3);
                                                      for r32, bits 63:32 are undefined (review R10)
  x86-64  BSF/BSR/TZCNT                               closed forms instead of a loop over the bits

Instructions are matched by mnemonic and operands from the disassembler, and the rewrite then checks
that the P-code has the shape these notes describe. If the shape differs (a future SLEIGH that fixed
the bug, say), the instruction is left alone.
"""

from __future__ import annotations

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
    if arch_name == "aarch64":
        if m in ("ldrsb", "ldrsh", "ldursb", "ldursh", "ldtrsb", "ldtrsh") and b.startswith("w"):
            return _signed_load_w(ops)
        if m in ("ldapr", "ldaprb", "ldaprh") and b.startswith("w"):
            return _ldapr_w(ops)
        if m in ("sbcs", "ngcs") and b.startswith("wzr,"):
            return _sbcs_wzr(ops)
    elif arch_name == "x86_64":
        if m == "lzcnt":
            return _lzcnt(ops, registers)
        if m in ("bsf", "bsr", "tzcnt"):
            return _bit_scan(ops, m)
    return ops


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
    """The flags read the 4-byte zero temporary that stands for wzr; point them at the real result."""
    zero = next((o.output for o in ops[:3] if o.opcode == OP.COPY and o.output is not None
                 and o.output.size == 4 and o.inputs[0].space.name == "const" and o.inputs[0].offset == 0), None)
    if zero is None:
        return ops
    # The result: the last `x:8 = zext(r:4)` (the write to the 64-bit zero register).
    k = next((i for i in range(len(ops) - 1, -1, -1) if ops[i].opcode == OP.INT_ZEXT
              and ops[i].output is not None and ops[i].output.size == 8 and ops[i].inputs[0].size == 4), None)
    if k is None:
        return ops
    result = ops[k].inputs[0]
    out = ops[:k + 1]
    for o in ops[k + 1:]:
        out.append(_op(o, inputs=[result if _same(v, zero) else v for v in o.inputs]))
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
