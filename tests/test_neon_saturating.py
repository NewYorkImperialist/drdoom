"""arm64 saturating integer instructions (sleigh_fixes._saturating_arm64).

Ghidra lifts sqneg and suqadd as plain wrapping arithmetic (the vector forms as one 128-bit op, so carries
cross lanes), and sqdmull, sqdmlal, sqdmlsl (scalar, by-element and second-half forms) and the by-element
sqdmulh and sqrdmulh without saturation (sqrdmulh without its rounding too). The executor ran that P-code,
so `sqneg s0, s0` was PROVEN equal to `0u - x`, although the M1 gives 0x7fffffff for 0x80000000.

sqneg, sqabs, suqadd and usqadd are now rebuilt lane by lane with saturation; the multiplies are refused.
The rest of the family (sqadd, uqadd, sqsub, uqsub, the saturating shifts, the narrowing sqxtn/uqxtn/
sqxtun, sqshrn and its rounding and unsigned forms, sqrdmlah/sqrdmlsh, the vector sqdmull/sqdmulh/
sqrdmulh) is lifted as CALLOTHERs: uqsub and uqxtn are modelled by symex.USEROPS and match the chip, the
others are UNSUPPORTED.

The rebuilt P-code is run by the executor on edge inputs and compared with Unicorn and, on Apple silicon
or arm64 Linux, with the CPU itself.
"""

from __future__ import annotations

import ctypes
import platform
import random
import shutil
import subprocess
import sys
import tempfile
from functools import cache
from pathlib import Path

import pytest
import unicorn as uc
import z3
from unicorn import arm64_const as A64

from drdoom import equiv
from drdoom.arch import AARCH64
from drdoom.symex import Executor, Inputs, Program
from drdoom.symex import Signature as S

from .helpers import original, prove

# Instruction words (llvm-mc). Sources v1 (and v0 for suqadd/usqadd, which accumulate), result v0.
FIXED = {
    "suqadd b0, b1": 0x5e203820, "suqadd v0.8b, v1.8b": 0x0e203820, "suqadd v0.16b, v1.16b": 0x4e203820,
    "suqadd h0, h1": 0x5e603820, "suqadd v0.4h, v1.4h": 0x0e603820, "suqadd v0.8h, v1.8h": 0x4e603820,
    "suqadd s0, s1": 0x5ea03820, "suqadd v0.2s, v1.2s": 0x0ea03820, "suqadd v0.4s, v1.4s": 0x4ea03820,
    "suqadd d0, d1": 0x5ee03820, "suqadd v0.2d, v1.2d": 0x4ee03820,
    "usqadd b0, b1": 0x7e203820, "usqadd v0.8b, v1.8b": 0x2e203820, "usqadd v0.16b, v1.16b": 0x6e203820,
    "usqadd h0, h1": 0x7e603820, "usqadd v0.4h, v1.4h": 0x2e603820, "usqadd v0.8h, v1.8h": 0x6e603820,
    "usqadd s0, s1": 0x7ea03820, "usqadd v0.2s, v1.2s": 0x2ea03820, "usqadd v0.4s, v1.4s": 0x6ea03820,
    "usqadd d0, d1": 0x7ee03820, "usqadd v0.2d, v1.2d": 0x6ee03820,
    "sqneg b0, b1": 0x7e207820, "sqneg v0.8b, v1.8b": 0x2e207820, "sqneg v0.16b, v1.16b": 0x6e207820,
    "sqneg h0, h1": 0x7e607820, "sqneg v0.4h, v1.4h": 0x2e607820, "sqneg v0.8h, v1.8h": 0x6e607820,
    "sqneg s0, s1": 0x7ea07820, "sqneg v0.2s, v1.2s": 0x2ea07820, "sqneg v0.4s, v1.4s": 0x6ea07820,
    "sqneg d0, d1": 0x7ee07820, "sqneg v0.2d, v1.2d": 0x6ee07820,
    "sqabs b0, b1": 0x5e207820, "sqabs v0.8b, v1.8b": 0x0e207820, "sqabs v0.16b, v1.16b": 0x4e207820,
    "sqabs h0, h1": 0x5e607820, "sqabs v0.4h, v1.4h": 0x0e607820, "sqabs v0.8h, v1.8h": 0x4e607820,
    "sqabs s0, s1": 0x5ea07820, "sqabs v0.2s, v1.2s": 0x0ea07820, "sqabs v0.4s, v1.4s": 0x4ea07820,
    "sqabs d0, d1": 0x5ee07820, "sqabs v0.2d, v1.2d": 0x4ee07820,
    # The same register as source and destination: every lane is read before any is written.
    "sqneg v1.4s, v1.4s": 0x6ea07821, "suqadd v1.8h, v1.8h": 0x4e603821,
}
# Lifted as plain arithmetic without saturation: refused.
REFUSED = {
    "sqdmull s0, h1, h2": 0x5e62d020, "sqdmull2 v0.4s, v1.8h, v2.8h": 0x4e62d020,
    "sqdmull d0, s1, v2.s[1]": 0x5fa2b020, "sqdmlal s0, h1, h2": 0x5e629020,
    "sqdmlal v0.4s, v1.4h, v2.4h": 0x0e629020, "sqdmlal2 v0.2d, v1.4s, v2.4s": 0x4ea29020,
    "sqdmlsl d0, s1, s2": 0x5ea2b020, "sqdmlsl v0.2d, v1.2s, v2.s[1]": 0x0fa27020,
    "sqdmlsl2 v0.4s, v1.8h, v2.h[3]": 0x4f727020,
    "sqdmulh h0, h1, v2.h[3]": 0x5f72c020, "sqdmulh v0.4h, v1.4h, v2.h[3]": 0x0f72c020,
    "sqdmulh v0.8h, v1.8h, v2.h[3]": 0x4f72c020, "sqdmulh s0, s1, v2.s[1]": 0x5fa2c020,
    "sqdmulh v0.2s, v1.2s, v2.s[1]": 0x0fa2c020, "sqdmulh v0.4s, v1.4s, v2.s[1]": 0x4fa2c020,
    "sqrdmulh h0, h1, v2.h[3]": 0x5f72d020, "sqrdmulh v0.4h, v1.4h, v2.h[3]": 0x0f72d020,
    "sqrdmulh v0.8h, v1.8h, v2.h[3]": 0x4f72d020, "sqrdmulh s0, s1, v2.s[1]": 0x5fa2d020,
    "sqrdmulh v0.2s, v1.2s, v2.s[1]": 0x0fa2d020, "sqrdmulh v0.4s, v1.4s, v2.s[1]": 0x4fa2d020,
}
RET = 0xd65f03c0


def read_out(rd: int) -> bytes:
    """fmov x0, d<rd>; mov x1, v<rd>.d[1]: the whole result register into x0 (low) and x1 (high)."""
    return ((0x9E660000 | rd << 5).to_bytes(4, "little") + (0x4E183C01 | rd << 5).to_bytes(4, "little"))


def _vec(e: int, lanes: list[int]) -> int:
    return sum((x & ((1 << 8 * e) - 1)) << (8 * e * i) for i, x in enumerate(lanes))


@cache
def inputs() -> list[tuple[int, int]]:
    """(v0, v1) pairs: every pair of edge values in every lane size, then lanes mixed at random."""
    rng = random.Random(5)
    out = [(0, 0), ((1 << 128) - 1, (1 << 128) - 1)]
    for e in (1, 2, 4, 8):
        b = 8 * e
        edge = [0, 1, -1, 2, 1 << (b - 1), (1 << (b - 1)) - 1, (1 << (b - 1)) + 1, (1 << (b - 1)) - 2,
                -(1 << (b - 2))]
        out += [(_vec(e, [x] * (16 // e)), _vec(e, [y] * (16 // e))) for x in edge for y in edge]
        out += [(_vec(e, [rng.choice(edge) for _ in range(16 // e)]),
                 _vec(e, [rng.choice(edge) for _ in range(16 // e)])) for _ in range(10)]
    out += [(rng.getrandbits(128), rng.getrandbits(128)) for _ in range(10)]
    return out


def lifted(word: int):
    """The result register after the instruction, as the executor computes it, as a function of v0 and v1."""
    rd = word & 0x1F
    code = word.to_bytes(4, "little") + read_out(rd) + RET.to_bytes(4, "little")
    inp = Inputs(AARCH64, [])
    paths = Executor(Program(AARCH64, code, 0x10000), inp, "A", ret_two_regs=True).run()
    assert len(paths) == 1
    res = z3.Concat(paths[0].regs["x1"], paths[0].regs["x0"])
    q0 = inp.regs["q0"].offset
    q = [[inp.reg_byte(q0 + 0x20 * r + i) for i in range(16)] for r in (0, 1)]
    # A register the executor read whole has one entry symbol, and its bytes are slices of it: substitute
    # the whole symbol then (a slice can't be substituted).
    whole = [e.arg(0) if z3.is_app_of(e, z3.Z3_OP_EXTRACT) and e.arg(0).size() == 128 else None
             for e in (q[0][0], q[1][0])]

    def run(a: int, b: int) -> int:
        subs = [(whole[r], z3.BitVecVal(v, 128)) if whole[r] is not None else None for r, v in ((0, a), (1, b))]
        subs = [x for x in subs if x is not None]
        subs += [(q[r][i], z3.BitVecVal((v >> 8 * i) & 0xFF, 8)) for r, v in ((0, a), (1, b)) if whole[r] is None
                 for i in range(16)]
        e = z3.simplify(z3.substitute(res, *subs))
        assert z3.is_bv_value(e), e
        return e.as_long()
    return run


def unicorn(word: int):
    """The instruction under Unicorn, as a function of v0 and v1."""
    mu = uc.Uc(uc.UC_ARCH_ARM64, uc.UC_MODE_ARM)
    mu.ctl_set_cpu_model(A64.UC_CPU_ARM64_MAX)
    mu.mem_map(0x1000, 0x1000)
    mu.mem_write(0x1000, word.to_bytes(4, "little"))
    mu.reg_write(A64.UC_ARM64_REG_CPACR_EL1, 0x300000)
    out = getattr(A64, f"UC_ARM64_REG_Q{word & 0x1F}")

    def run(a: int, b: int) -> int:
        mu.reg_write(A64.UC_ARM64_REG_Q0, a)
        mu.reg_write(A64.UC_ARM64_REG_Q1, b)
        mu.emu_start(0x1000, 0x1004)
        return mu.reg_read(out)
    return run


def _can_run_arm64() -> bool:
    if sys.platform == "darwin":
        r = subprocess.run(["sysctl", "-n", "hw.optional.arm64"], capture_output=True, text=True, check=False)
        return r.stdout.strip() == "1"
    return platform.machine() in ("aarch64", "arm64")


@cache
def chip():
    """A shared library with one function per FIXED instruction: v0, v1 from in[], the result register to out[]."""
    if not _can_run_arm64():
        return None
    cc = shutil.which("clang") or shutil.which("cc")
    if cc is None:
        return None
    sym = "_" if sys.platform == "darwin" else ""
    lines = [".text", ".p2align 2"]
    for i, word in enumerate(FIXED.values()):
        lines += [f".globl {sym}sat{i}", f"{sym}sat{i}:", "ldp q0, q1, [x0]", f".inst {word:#010x}",
                  f"str q{word & 0x1F}, [x1]", "ret"]
    work = Path(tempfile.mkdtemp(prefix="drdoom-neonsat-"))
    (work / "h.S").write_text("\n".join(lines) + "\n")
    flags = ["-arch", "arm64"] if sys.platform == "darwin" else ["-fPIC"]
    try:
        subprocess.run([cc, "-shared", *flags, str(work / "h.S"), "-o", str(work / "h.so")], check=True,
                       capture_output=True, timeout=120)
        lib = ctypes.CDLL(str(work / "h.so"))
    except (OSError, subprocess.SubprocessError):
        return None

    def run(i: int, a: int, b: int) -> int:
        buf = (ctypes.c_uint8 * 32).from_buffer_copy(a.to_bytes(16, "little") + b.to_bytes(16, "little"))
        out = (ctypes.c_uint8 * 16)()
        getattr(lib, f"sat{i}")(buf, out)
        return int.from_bytes(bytes(out), "little")
    return run


def test_rebuilt_lanes_match_the_cpu():
    """Every FIXED form on every input: the executor's result against Unicorn, and against the CPU when the
    tests run on arm64."""
    on_chip = chip()
    bad = []
    for i, (text, word) in enumerate(FIXED.items()):
        run, emu = lifted(word), unicorn(word)
        for a, b in inputs():
            got = run(a, b)
            for oracle, want in (("unicorn", emu(a, b)), ("chip", on_chip(i, a, b) if on_chip else got)):
                if got != want:
                    bad.append(f"{text} v0={a:#x} v1={b:#x}: {oracle} {want:#x}, lifted {got:#x}")
            if len(bad) > 10:
                break
    assert not bad, "\n".join(bad)


def check(a: bytes, b: bytes, sig: S) -> equiv.Result:
    return equiv.check(AARCH64, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), sig)


@pytest.mark.parametrize("text", list(REFUSED))
def test_unsaturated_lifts_are_refused(text):
    code = REFUSED[text].to_bytes(4, "little") + read_out(0) + RET.to_bytes(4, "little")
    r = check(code, code, S(8, [8]))
    assert r.verdict == equiv.UNSUPPORTED and "saturating" in r.reason, (r.verdict, r.reason)


# ------------------------------------------------------------------ pairs that differ on the chip

WRONG = [
    # fmov d1, x0; sqneg v0.2s, v1.2s; fmov x0, d0  vs  the same with neg: sqneg of 0x80000000 is 0x7fffffff.
    ("sqneg_2s_vs_neg", "0100679e2078a02e0000669ec0035fd6", "0100679e20b8a02e0000669ec0035fd6", S(8, [8])),
    # dup v1.2d, x0; sqneg v0.4s, v1.4s; mov x0, v0.d[1]  vs  the same with neg.
    ("sqneg_4s_vs_neg", "010c084e2078a06e003c184ec0035fd6", "010c084e20b8a06e003c184ec0035fd6", S(8, [8])),
    # fmov s0, w0; fmov s1, w1; suqadd s0, s1; fmov w0, s0  vs  add w0, w0, w1: 0x7fffffff + 1 saturates.
    ("suqadd_s_vs_add", "0000271e2100271e2038a05e0000261ec0035fd6", "0000010bc0035fd6", S(4, [4, 4])),
    # dup v0.2d, x0; dup v1.2d, x1; suqadd v0.4s, v1.4s; mov x0, v0.d[1]  vs  the same with add v0.4s.
    ("suqadd_4s_vs_add", "000c084e210c084e2038a04e003c184ec0035fd6", "000c084e210c084e0084a14e003c184ec0035fd6",
     S(8, [8, 8])),
    # fmov d0, x0; fmov d1, x1; usqadd v0.8b, v1.8b; fmov x0, d0  vs  the same with add v0.8b.
    ("usqadd_8b_vs_add", "0000679e2100679e2038202e0000669ec0035fd6", "0000679e2100679e0084210e0000669ec0035fd6",
     S(8, [8, 8])),
    # fmov d0, x0; fmov d1, x1; uqsub v0.8b, v0.8b, v1.8b; fmov x0, d0  vs  the same with sub v0.8b.
    ("uqsub_8b_vs_sub", "0000679e2100679e002c212e0000669ec0035fd6", "0000679e2100679e0084212e0000669ec0035fd6",
     S(8, [8, 8])),
    # dup v1.4s, w0; dup v2.4s, w1; sqdmulh v0.4s, v1.4s, v2.s[1]; fmov w0, s0  vs  smull x0, w0, w1;
    # asr x0, x0, #31: INT_MIN * INT_MIN saturates to 0x7fffffff, the wrapping (2ab) >> 32 is 0x80000000.
    ("sqdmulh_elem_vs_wrapping", "010c044e220c044e20c0a24f0000261ec0035fd6", "007c219b00fc5f93c0035fd6",
     S(4, [4, 4])),
    # The same with sqrdmulh, which rounds: (2ab + 2^31) >> 32 is 1 for a = b = 2^15, the unrounded value 0.
    ("sqrdmulh_elem_vs_unrounded", "010c044e220c044e20d0a24f0000261ec0035fd6", "007c219b00fc5f93c0035fd6",
     S(4, [4, 4])),
    # fmov d0, x0; fmov s1, w1; fmov s2, w2; sqdmlal d0, s1, s2; fmov x0, d0  vs  smull x9, w1, w2;
    # add x0, x0, x9, lsl #1: sqdmlal saturates the doubled product and the sum, SLEIGH wraps both.
    ("sqdmlal_d_vs_wrapping", "0000679e2100271e4200271e2090a25e0000669ec0035fd6", "297c229b0004098bc0035fd6",
     S(8, [8, 4, 4])),
]


@pytest.mark.parametrize("a, b, sig", [w[1:] for w in WRONG], ids=[w[0] for w in WRONG])
def test_wrapping_rewrite_is_not_proven(a, b, sig):
    r = check(bytes.fromhex(a), bytes.fromhex(b), sig)
    assert r.verdict != equiv.PROVEN, (r.verdict, r.reason)


SQNEG_ASM = ('int f(int x) { int r; __asm__("fmov s0, %w1\\n\\tsqneg s0, s0\\n\\tfmov %w0, s0" '
             ': "=r"(r) : "r"(x) : "v0"); return r; }\n')


@pytest.mark.parametrize("target", ["aarch64-elf", "aarch64-macho"])
def test_sqneg_is_not_proven_equal_to_wrapping_c(target):
    """The reviewer's pair: on the M1, f(0x80000000) is 0x7fffffff, and the rewrite gives 0x80000000."""
    res = prove(original(SQNEG_ASM, target), "f", "int f(int x) { return (int)(0u - (unsigned)x); }\n", S(4, [4]))
    assert res.verdict != equiv.PROVEN, (res.verdict, res.reason)


# ------------------------------------------------------------------ the C saturates too: still PROVEN

def _asm(insn: str, regs: str, ret: str = "int", args: str = "int a", ins: str = '"r"(a)') -> str:
    return (f'{ret} f({args}) {{ {ret} r; __asm__("{regs}" : "=r"(r) : {ins} : "v0", "v1"); return r; }}\n'
            .replace("INSN", insn))


SAT_C = [
    ("sqneg_s", _asm("sqneg s0, s0", "fmov s0, %w1\\n\\tINSN\\n\\tfmov %w0, s0"),
     "int f(int a) { return a == -2147483647 - 1 ? 2147483647 : -a; }\n", S(4, [4])),
    ("sqneg_d", _asm("sqneg d0, d0", "fmov d0, %1\\n\\tINSN\\n\\tfmov %0, d0", "long", "long a"),
     "long f(long a) { return a == -9223372036854775807L - 1 ? 9223372036854775807L : -a; }\n", S(8, [8])),
    ("sqabs_s", _asm("sqabs s0, s0", "fmov s0, %w1\\n\\tINSN\\n\\tfmov %w0, s0"),
     "int f(int a) { return a == -2147483647 - 1 ? 2147483647 : a < 0 ? -a : a; }\n", S(4, [4])),
    ("suqadd_s", _asm("suqadd s0, s1", "fmov s0, %w1\\n\\tfmov s1, %w2\\n\\tINSN\\n\\tfmov %w0, s0",
                      "int", "int a, unsigned b", '"r"(a), "r"(b)'),
     "int f(int a, unsigned b) { long s = (long)a + b; return s > 2147483647 ? 2147483647 : (int)s; }\n",
     S(4, [4, 4])),
    ("usqadd_h", _asm("usqadd h0, h1", "fmov s0, %w1\\n\\tfmov s1, %w2\\n\\tINSN\\n\\tfmov %w0, s0",
                      "unsigned", "unsigned short a, short b", '"r"(a), "r"(b)'),
     "unsigned f(unsigned short a, short b) { int s = a + b; return s < 0 ? 0 : s > 0xffff ? 0xffff : s; }\n",
     S(4, [2, 2])),
]


@pytest.mark.parametrize("target", ["aarch64-elf", "aarch64-macho"])
@pytest.mark.parametrize("asm_c, rec, sig", [c[1:] for c in SAT_C], ids=[c[0] for c in SAT_C])
def test_saturating_c_still_proves(asm_c, rec, sig, target):
    res = prove(original(asm_c, target), "f", rec, sig)
    assert res.verdict == equiv.PROVEN, (res.verdict, res.reason)


def test_vector_sqneg_proves_against_its_lane_wise_spelling():
    # dup v1.2d, x0; sqneg v0.4s, v1.4s; mov x0, v0.d[1]
    a = bytes.fromhex("010c084e2078a06e003c184ec0035fd6")
    # dup v1.2d, x0; movi v2.4s, #0x80, lsl #24; cmeq v2.4s, v1.4s, v2.4s; neg v0.4s, v1.4s;
    # eor v0.16b, v0.16b, v2.16b; mov x0, v0.d[1]  (INT_MIN lanes: -x ^ ~0 = INT_MAX)
    b = bytes.fromhex("010c084e0264044f228ca26e20b8a06e001c226e003c184ec0035fd6")
    r = check(a, b, S(8, [8]))
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
