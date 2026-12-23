"""Float semantics in the executor (spike/floats/PLAN.md sections 4-5, step 3 of 10.2): every float P-code op,
strict NaN rules per architecture, checked instruction by instruction against the real chip and Unicorn.

Each case runs one instruction (or a short sequence) through the symbolic executor, fixes the inputs, and asks
the solver for the result bits, which must be unique (so nothing depends on a value the CPU leaves undefined)
and equal to what the CPU gives:

  * arm64: Unicorn (it matched the M1 on every arm64 float case in the plan) and the M1 itself (a harness that
    runs the very instruction words, tests/test_float_sleigh_fixes.Chip);
  * x86-64: the CPU (natively or under Rosetta 2) on every input; Unicorn only on inputs with at most one NaN
    (QEMU picks the NaN with the larger payload, the CPU the first operand: spike/floats/PLAN.md section 8).
"""

from __future__ import annotations

import pytest
import z3

from drdoom import floatsem
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Executor, Inputs, Program, Unsupported
from tests import test_float_sleigh_fixes as tf

ARCH = {"aarch64": AARCH64, "x86_64": X86_64}
RET = {"aarch64": bytes.fromhex("c0035fd6"), "x86_64": bytes.fromhex("c3")}

# arm64: inputs in d1/s1, d2/s2, d3/s3 (x1 = the first), result in d0/s0 or x0/w0 (as the sleigh-fix tests).
A64 = {
    "fadd d0, d1, d2": 0x1e622820, "fadd s0, s1, s2": 0x1e222820,
    "fsub d0, d1, d2": 0x1e623820, "fsub s0, s1, s2": 0x1e223820,
    "fmul d0, d1, d2": 0x1e620820, "fmul s0, s1, s2": 0x1e220820,
    "fdiv d0, d1, d2": 0x1e621820, "fdiv s0, s1, s2": 0x1e221820,
    "fnmul d0, d1, d2": 0x1e628820,
    "fsqrt d0, d1": 0x1e61c020, "fsqrt s0, s1": 0x1e21c020,
    "fneg d0, d1": 0x1e614020, "fabs d0, d1": 0x1e60c020, "fneg s0, s1": 0x1e214020,
    "fcvt s0, d1": 0x1e624020, "fcvt d0, s1": 0x1e22c020,
    "scvtf d0, x1": 0x9e620020, "ucvtf d0, x1": 0x9e630020, "scvtf s0, w1": 0x1e220020,
    "fcvtzs x0, d1": 0x9e780020, "fcvtzu w0, s1": 0x1e390020, "fcvtms x0, d1": 0x9e700020,
    "frintm d0, d1": 0x1e654020, "frintp s0, s1": 0x1e24c020, "frinta d0, d1": 0x1e664020,
    "frintn d0, d1": 0x1e644020, "frintz d0, d1": 0x1e65c020,
    "fmadd d0, d1, d2, d3": 0x1f420c20, "fmsub d0, d1, d2, d3": 0x1f428c20,
    "fnmadd d0, d1, d2, d3": 0x1f620c20, "fnmsub s0, s1, s2, s3": 0x1f228c20,
    "fmin d0, d1, d2": 0x1e625820, "fmaxnm d0, d1, d2": 0x1e626820,
}
# Sequences for comparisons (fcmp sets flags, cset reads them into x0) and selects.
A64_SEQ = {
    "fcmp d1, d2; cset x0, eq": (0x1e622020, 0x9a9f17e0),
    "fcmp d1, d2; cset x0, mi": (0x1e622020, 0x9a9f57e0),     # less than (ordered)
    "fcmp d1, d2; cset x0, ls": (0x1e622020, 0x9a9f87e0),     # less or equal, or unordered? (ls: C=0 or Z=1)
    "fcmp d1, d2; cset x0, vs": (0x1e622020, 0x9a9f77e0),     # unordered
    "fcmp d1, d2; fcsel d0, d1, d2, gt": (0x1e622020, 0x1e62cc20),
}


def _a64_bin(text: str) -> int | str:
    if text in A64:
        return A64[text]
    return "".join(w.to_bytes(4, "little").hex() for w in A64_SEQ[text])


# x86-64: inputs in xmm1, xmm2, xmm3; xmm0 starts all-ones and rax -1. Each case copies xmm1 into xmm0 first
# where the instruction works in place, so the destination operand is the first input.
MOV01 = "660f28c1"                      # movapd xmm0, xmm1
X86 = {
    "addsd": MOV01 + "f20f58c2", "subsd": MOV01 + "f20f5cc2", "mulsd": MOV01 + "f20f59c2",
    "divsd": MOV01 + "f20f5ec2", "addss": MOV01 + "f30f58c2", "mulss": MOV01 + "f30f59c2",
    "subss": MOV01 + "f30f5cc2", "divss": MOV01 + "f30f5ec2",
    "minsd": MOV01 + "f20f5dc2", "maxsd": MOV01 + "f20f5fc2",
    "sqrtsd xmm0, xmm1": "f20f51c1", "sqrtss xmm0, xmm1": "f30f51c1",
    "cvtsd2ss xmm0, xmm1": "f20f5ac1", "cvtss2sd xmm0, xmm1": "f30f5ac1",
    "cvttsd2si rax, xmm1": "f2480f2cc1", "cvtsd2si rax, xmm1": "f2480f2dc1", "cvttss2si eax, xmm1": "f30f2cc1",
    "cvtsi2sd xmm0, rax (rax = low bits of xmm1)": "66480f7ec8" + "f2480f2ac0",      # movq rax, xmm1; cvtsi2sd
    "ucomisd; seta al": "660f2eca" + "0f97c0",          # ucomisd xmm1, xmm2; seta al
    "ucomisd; setp al": "660f2eca" + "0f9ac0",
    "ucomisd; sete al": "660f2eca" + "0f94c0",
    "cmpltsd": MOV01 + "f20fc2c201",                    # cmpltsd xmm0, xmm2
    "xorpd sign (negate)": MOV01 + "660f57c2",           # xorpd xmm0, xmm2
    "andpd (abs)": MOV01 + "660f54c2",
}


def inputs_for(arch: str, text: str) -> list[tuple[int, int, int]]:
    """The edge inputs of the sleigh-fix tests (NaN payloads, signalling NaNs, inf*0, signed zeros, halves,
    conversion limits, random bits), by operand count and precision."""
    m = text.split()[0].rstrip(";")
    single = ("s0" in text.split(",")[0] or " s1" in text or text.endswith("s1")) if arch == "aarch64" else \
        (text.endswith("ss") or "ss2" in text or "ss " in text or "ss," in text)
    if arch == "aarch64" and m in ("fcvt", "fcvtzs", "fcvtzu", "fcvtms", "frintm", "frintp", "frinta", "frintn",
                                   "frintz", "fsqrt", "fneg", "fabs"):
        n = 4 if text.split(",")[1].strip().startswith("s") else 8
        return tf.unary_inputs(n, text)
    if arch == "aarch64" and m in ("scvtf", "ucvtf"):
        return tf.int_inputs(text)
    if arch == "aarch64" and m in ("fmadd", "fmsub", "fnmadd", "fnmsub"):
        return tf.fma_inputs(4 if single else 8, text)
    if arch == "x86_64" and (text.startswith(("sqrt", "cvt"))):
        n = 4 if ("ss xmm0" in text or "ss2" in text or "ss2si" in text) else 8
        return tf.unary_inputs(n, text)
    return tf.pair_inputs(4 if single else 8, text)


def symbolic_result(arch_name: str, enc) -> tuple:
    """(the executor's (low 64 bits of v0/xmm0, its high 64 bits, x0/rax) as terms, the named inputs)."""
    arch = ARCH[arch_name]
    code = tf.code_of(arch_name, enc) if isinstance(enc, int) else bytes.fromhex(enc)
    code += RET[arch_name]
    inputs = Inputs(arch, [])
    paths = Executor(Program(arch, code, 0x10000), inputs, "A").run()
    assert len(paths) == 1, len(paths)
    regs = paths[0].regs
    v0 = regs["q0" if arch_name == "aarch64" else "XMM0"]
    x0 = regs["x0" if arch_name == "aarch64" else "RAX"]
    return (z3.Extract(63, 0, v0), z3.Extract(127, 64, v0), x0), inputs


def concrete(arch_name: str, terms: tuple, inputs: Inputs, a: int, b: int, c: int) -> tuple:
    """The result bits under the harness's start state; asserts they are unique (no undefined value used)."""
    if arch_name == "aarch64":
        fix = {"q0": (1 << 128) - 1, "q1": a, "q2": b, "q3": c}
        ints = {"x0": (1 << 64) - 1, "x1": a}
    else:
        fix = {"XMM0": (1 << 128) - 1, "XMM1": a, "XMM2": b, "XMM3": c}
        ints = {"RAX": (1 << 64) - 1}
    subs = [(inputs.vectors[n], z3.BitVecVal(v, 128)) for n, v in fix.items()]
    subs += [(inputs.named[n], z3.BitVecVal(v, 64)) for n, v in ints.items()]
    out = []
    for t in terms:
        e = z3.simplify(z3.substitute(t, *subs))
        if not z3.is_bv_value(e):
            s = z3.Solver()
            x = z3.BitVec("x", e.size())
            s.add(x == e)
            assert s.check() == z3.sat
            v = s.model()[x]
            s.add(x != v)
            assert s.check() == z3.unsat, f"the result is not unique: {e}"
            e = v
        out.append(e.as_long())
    return tuple(out)


def run_cases(arch: str, table: dict, oracle: str, keep_x0: bool) -> list[str]:
    texts = list(table)
    cases = [(t, a, b, c) for t in texts for a, b, c in inputs_for(arch, t)]
    insns = {t: _a64_bin(t) if arch == "aarch64" else table[t] for t in texts}
    if oracle == "chip":
        ch = _chip(arch, insns)
        if ch is None:
            pytest.skip(f"cannot build and run a {arch} harness on this machine")
        truth = ch.run_all(cases)
    else:
        u = tf.Unicorn(arch)
        truth = []
        for t, a, b, c in cases:
            enc = insns[t]
            truth.append(u.run(enc if isinstance(enc, int) else enc, a, b, c) if arch == "x86_64" or isinstance(enc, int)
                         else _unicorn_seq(u, enc, a, b, c))
    sym = {t: symbolic_result(arch, insns[t]) for t in texts}
    bad = []
    for (t, a, b, c), want in zip(cases, truth):
        if oracle == "unicorn" and arch == "x86_64":
            n = 4 if t.endswith("ss") else 8
            if sum(tf.is_nan(v & ((1 << 8 * n) - 1), n) for v in (a, b)) > 1:
                continue                # QEMU's two-NaN rule is not the CPU's
        terms, inputs = sym[t]
        got = concrete(arch, terms, inputs, a, b, c)
        keep = (2,) if keep_x0(t) else (0, 1)
        if any(got[k] != want[k] for k in keep):
            bad.append(f"{t} ({a:x}, {b:x}, {c:x}): {oracle} {[hex(want[k]) for k in keep]} "
                       f"executor {[hex(got[k]) for k in keep]}")
    return bad


def _unicorn_seq(u, enc_hex: str, a, b, c):
    """Unicorn for a multi-instruction arm64 sequence (tf.Unicorn takes one word)."""
    from unicorn import arm64_const as A64C
    code = bytes.fromhex(enc_hex)
    mu = u.mu
    mu.mem_write(0x1000, code)
    mu.reg_write(A64C.UC_ARM64_REG_Q0, (1 << 128) - 1)
    mu.reg_write(A64C.UC_ARM64_REG_X0, (1 << 64) - 1)
    for r, v in ((A64C.UC_ARM64_REG_Q1, a), (A64C.UC_ARM64_REG_Q2, b), (A64C.UC_ARM64_REG_Q3, c),
                 (A64C.UC_ARM64_REG_X1, a)):
        mu.reg_write(r, v)
    mu.emu_start(0x1000, 0x1000 + len(code))
    q = mu.reg_read(A64C.UC_ARM64_REG_Q0)
    return q & ((1 << 64) - 1), q >> 64, mu.reg_read(A64C.UC_ARM64_REG_X0)


_CHIPS: dict = {}


class _Words(str):
    """Several instruction words for tf.Chip's `.inst {word:#010x}` (it formats the value with that spec)."""

    def __format__(self, spec):
        return str(self)


def _chip(arch: str, insns: dict):
    key = (arch, tuple(sorted(insns)))
    if key not in _CHIPS:
        if arch == "aarch64" and not tf._can_run_arm64():
            _CHIPS[key] = None
        else:
            if arch == "aarch64":
                insns = {t: enc if isinstance(enc, int) else
                         _Words(", ".join(f"{int.from_bytes(bytes.fromhex(enc)[i:i + 4], 'little'):#010x}"
                                          for i in range(0, len(enc) // 2, 4))) for t, enc in insns.items()}
            try:
                _CHIPS[key] = tf.Chip(arch, insns)
            except Exception:  # noqa: BLE001 - no compiler, or it can't run here: skipped
                _CHIPS[key] = None
    return _CHIPS[key]


def _keep_x0_a64(t: str) -> bool:
    return t.split()[1].rstrip(",") in ("x0", "w0") or "cset" in t


def _keep_x0_x86(t: str) -> bool:
    return "si" in t.split()[0] and "2si" in t or "set" in t


@pytest.mark.parametrize("oracle", ["unicorn", "chip"])
def test_arm64_float_instructions_match_the_cpu(oracle):
    table = {**A64, **A64_SEQ}
    bad = run_cases("aarch64", table, oracle, _keep_x0_a64)
    assert not bad, "\n".join(bad[:20])


@pytest.mark.parametrize("oracle", ["unicorn", "chip"])
def test_x86_float_instructions_match_the_cpu(oracle):
    bad = run_cases("x86_64", X86, oracle, _keep_x0_x86)
    assert not bad, "\n".join(bad[:20])


# --------------------------------------------------------------------------- the op table itself

def _bv(v: int, n: int) -> z3.BitVecRef:
    return z3.BitVecVal(v, n)


def _ev(e) -> int:
    return z3.simplify(e).as_long()


def test_nan_rules_differ_by_architecture():
    """x86: the first NaN operand wins (quieted); arm64: a signalling NaN wins over a quiet one."""
    q, sn = 0x7FF8000000000001, 0x7FF0000000000002
    add = floatsem.OP.FLOAT_ADD
    x = _ev(floatsem.op("x86_64", add, [_bv(q, 64), _bv(sn, 64)], 8, None))
    a = _ev(floatsem.op("aarch64", add, [_bv(q, 64), _bv(sn, 64)], 8, None))
    assert x == q and a == sn | (1 << 51)
    inf, zero = 0x7FF0000000000000, 0
    mul = floatsem.OP.FLOAT_MULT
    assert _ev(floatsem.op("x86_64", mul, [_bv(inf, 64), _bv(zero, 64)], 8, None)) == 0xFFF8000000000000
    assert _ev(floatsem.op("aarch64", mul, [_bv(inf, 64), _bv(zero, 64)], 8, None)) == 0x7FF8000000000000


def test_sizes_other_than_float_and_double_are_refused():
    for args, out in (([_bv(0, 16), _bv(0, 16)], 2), ([_bv(0, 80), _bv(0, 80)], 10), ([_bv(0, 128), _bv(0, 128)], 16),
                      ([_bv(0, 64), _bv(0, 128)], 8), ([_bv(0, 64), _bv(0, 64)], 16)):
        with pytest.raises(floatsem.FloatUnsupported):
            floatsem.op("aarch64", floatsem.OP.FLOAT_ADD, args, out, None)
    with pytest.raises(floatsem.FloatUnsupported):
        floatsem.op("x86_64", floatsem.OP.FLOAT_ROUND, [_bv(0, 64)], 8, None)
    with pytest.raises(floatsem.FloatUnsupported):
        floatsem.op("x86_64", floatsem.OP.FLOAT_FLOAT2FLOAT, [_bv(0, 64)], 8, None)
    with pytest.raises(floatsem.FloatUnsupported):
        floatsem.fma("x86_64", _bv(0, 64), _bv(0, 64), _bv(0, 64), 8)


def test_truncation_out_of_range_is_undefined_per_version():
    """FLOAT_TRUNC of a NaN or an out-of-range value is a fresh value, never something a proof can use."""
    made = []

    def fresh(n):
        made.append(z3.BitVec(f"u{len(made)}", n))
        return made[-1]
    nan = floatsem.op("x86_64", floatsem.OP.FLOAT_TRUNC, [_bv(0x7FF8000000000000, 64)], 8, fresh)
    big = floatsem.op("x86_64", floatsem.OP.FLOAT_TRUNC, [_bv(0x43E0000000000000, 64)], 8, fresh)   # 2^63
    ok = floatsem.op("x86_64", floatsem.OP.FLOAT_TRUNC, [_bv(0xC3E0000000000000, 64)], 8, fresh)    # -2^63
    assert z3.simplify(nan).eq(made[0]) and z3.simplify(big).eq(made[1])
    assert _ev(ok) == 1 << 63


def test_refused_instructions_stay_unsupported():
    """sleigh_fixes' `drdoom_refused` CALLOTHER is not a user op the executor knows (vector fmla, FPCR write)."""
    for word in (0x4e62cc20, 0xd51b4400, 0x1ee22820):        # fmla v.2d; msr fpcr; fadd h0 (half precision)
        code = word.to_bytes(4, "little") + RET["aarch64"]
        with pytest.raises(Unsupported):
            Executor(Program(AARCH64, code, 0x10000), Inputs(AARCH64, []), "A").run()
    for enc in ("c4e2f1b9c2", "dd07", "0fae17"):              # vfmadd231sd; fld; ldmxcsr
        code = bytes.fromhex(enc) + RET["x86_64"]
        with pytest.raises(Unsupported):
            Executor(Program(X86_64, code, 0x10000), Inputs(X86_64, []), "A").run()


def test_vector_registers_are_named_inputs():
    inputs = Inputs(AARCH64, [])
    assert str(inputs.vectors["q0"]) == "in_q0" and inputs.vectors["q31"].size() == 128
    inputs = Inputs(X86_64, [])
    assert str(inputs.vectors["XMM15"]) == "in_XMM15" and "XMM0" not in inputs.named
