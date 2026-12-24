"""Small pieces of the symbolic executor, each found missing by the zlib coverage survey (spike/zlib)."""

import pytest

from drdoom.equiv import COUNTEREXAMPLE
from drdoom.symex import Signature
from tests.helpers import original, prove

S = Signature

CALLS = """
__attribute__((noinline)) int f(int x) { return x + 1; }
__attribute__((noinline)) long g(long x) { return x * 3; }
int caller(int x) { return f(x) + 1; }
"""


@pytest.mark.parametrize("target", ["aarch64-macho", "x86_64-elf"])
def test_different_callees_with_different_argument_widths(target):
    """Call k of one version has a 4-byte argument (signature known), call k of the other an 8-byte one
    (no signature). Comparing their arguments used to raise a Z3 sort error; it is a difference in the
    call target."""
    orig = original(CALLS, target)
    rec = "extern long g(long);\nint caller(int x) { return (int)g(x) + 1; }\n"
    r = prove(orig, "caller", rec, S(4, [4]), {orig.symbols["f"]: S(4, [4])}, ["g"])
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert "call 0 target" in r.reason


# --------------------------------------------------------------------------- SIMD user-ops
# Ghidra models these as named CALLOTHER ops. zlib's slide_hash/fill_window use them once vectorized:
# NEON uqsub/uqxtn/uqxtn2 on AArch64, SSE2 psubusw/packssdw (and pshuflw) on x86-64.

import random  # noqa: E402

import z3  # noqa: E402

from drdoom.equiv import PROVEN  # noqa: E402
from drdoom.symex import USEROPS  # noqa: E402


def _lanes_of(v: int, nbytes: int, esize: int) -> list[int]:
    return [(v >> (8 * esize * i)) & ((1 << (8 * esize)) - 1) for i in range(nbytes // esize)]


def _join(lanes: list[int], esize: int) -> int:
    return sum(x << (8 * esize * i) for i, x in enumerate(lanes))


def _eval(name: str, out_bytes: int, *args) -> int:
    vals = [z3.BitVecVal(v, w * 8) for v, w in args]
    return z3.simplify(USEROPS[name](out_bytes, *vals)).as_long()


def _sat_s(x: int, bits: int) -> int:
    if x >= 1 << (2 * bits - 1):
        x -= 1 << (2 * bits)
    x = max(-(1 << (bits - 1)), min((1 << (bits - 1)) - 1, x))
    return x & ((1 << bits) - 1)


@pytest.mark.parametrize("seed", range(20))
def test_simd_userops_match_reference(seed):
    rng = random.Random(seed)
    edge = [0, 1, 0x7FFF, 0x8000, 0xFFFF, 0x10000, 0x7FFFFFFF, 0x80000000, 0xFFFFFFFF]

    def vec(nbytes, esize):
        return _join([rng.choice(edge) & ((1 << (8 * esize)) - 1) if rng.random() < 0.4
                      else rng.getrandbits(8 * esize) for _ in range(nbytes // esize)], esize)

    for e in (1, 2, 4, 8):                                  # NEON_uqsub, vector form
        a, b = vec(16, e), vec(16, e)
        want = _join([x - y if x >= y else 0 for x, y in zip(_lanes_of(a, 16, e), _lanes_of(b, 16, e))], e)
        assert _eval("NEON_uqsub", 16, (a, 16), (b, 16), (e, 1)) == want
    a, b = vec(2, 2), vec(2, 2)                             # scalar form: no element-size operand
    assert _eval("NEON_uqsub", 2, (a, 2), (b, 2)) == (a - b if a >= b else 0)

    for e in (2, 4, 8):                                     # NEON_uqxtn / uqxtn2
        h = e // 2
        src, dest = vec(16, e), vec(16, e)
        narrowed = _join([min(x, (1 << (8 * h)) - 1) for x in _lanes_of(src, 16, e)], h)
        assert _eval("NEON_uqxtn", 8, (dest & (2**64 - 1), 8), (src, 16), (e, 1)) == narrowed
        assert _eval("NEON_uqxtn2", 16, (dest, 16), (src, 16), (e, 1)) == (narrowed << 64) | (dest & (2**64 - 1))

    a, b = vec(16, 4), vec(16, 4)                           # packssdw
    want = _join([_sat_s(x, 16) for x in _lanes_of(a, 16, 4) + _lanes_of(b, 16, 4)], 2)
    assert _eval("packssdw", 16, (a, 16), (b, 16)) == want

    a, b = vec(16, 2), vec(16, 2)                           # psubusw
    want = _join([x - y if x >= y else 0 for x, y in zip(_lanes_of(a, 16, 2), _lanes_of(b, 16, 2))], 2)
    assert _eval("psubusw", 16, (a, 16), (b, 16)) == want

    src, imm = vec(16, 2), rng.getrandbits(8)               # pshuflw
    w = _lanes_of(src, 16, 2)
    want = _join([w[(imm >> (2 * i)) & 3] for i in range(4)] + w[4:], 2)
    assert _eval("pshuflw", 16, (vec(16, 2), 16), (src, 16), (imm, 1)) == want


SLIDE = """
void slide(unsigned short *d, unsigned m) {
    for (int i = 0; i < 8; i++) { unsigned v = d[i]; d[i] = (unsigned short)(v >= m ? v - m : 0); }
}
void slide16(unsigned short *d, unsigned short m) {
    for (int i = 0; i < 8; i++) { unsigned short v = d[i]; d[i] = (unsigned short)(v >= m ? v - m : 0); }
}
"""

# Scalar, branch-free rewrites (the recompiler does not vectorize; a branch per element would make 2**8
# paths). The bad one is off by one where v == 65535.
_SLIDE_BODY = "{ for (int i = 7; i >= 0; i--) { unsigned v = d[i]; unsigned t = v - m%s; " \
              "d[i] = (unsigned short)(t & (0u - (unsigned)(v >= m))); } }"
SLIDE_GOOD = {
    "slide": "void slide(unsigned short *d, unsigned m) " + _SLIDE_BODY % "",
    "slide16": "void slide16(unsigned short *d, unsigned short m) " + _SLIDE_BODY % "",
}
SLIDE_BAD = {
    "slide": "void slide(unsigned short *d, unsigned m) " + _SLIDE_BODY % " - (v == 65535u)",
    "slide16": "void slide16(unsigned short *d, unsigned short m) " + _SLIDE_BODY % " - (v == 65535u)",
}


_SLIDE_ORIG: dict[str, object] = {}


# x86-64 `slide` (packssdw after pcmpgtd/pxor/shift tricks) proves too, but takes ~40 s of solver time;
# packssdw is covered by test_simd_userops_match_reference instead.
@pytest.mark.slow  # long vector proofs; CI runs them nightly (.github/workflows/slow.yml)
@pytest.mark.parametrize("target,name", [("aarch64-macho", "slide"), ("aarch64-macho", "slide16"),
                                         ("x86_64-elf", "slide16")])
def test_vectorized_saturating_code_is_proven(target, name):
    """The original uses uqsub/uqxtn/uqxtn2 (AArch64) or pshuflw/psubusw (x86-64)."""
    if target not in _SLIDE_ORIG:
        _SLIDE_ORIG[target] = original(SLIDE, target)
    orig = _SLIDE_ORIG[target]
    sig = S(0, [8, 4 if name == "slide" else 2])
    r = prove(orig, name, SLIDE_GOOD[name], sig)
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    r = prove(orig, name, SLIDE_BAD[name], sig)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# --------------------------------------------------------------------------- x86 CMOVcc
# SLEIGH lifts `cmovcc dst, src` as "CBRANCH to the next instruction; dst = src". Forking there doubled the
# paths at every cmov (2**8 for eight of them, which hit the path limit); the executor now merges the
# skipped register writes with If.

MAX8 = """
int max8(const int *a) {
    int m = a[0];
    for (int i = 1; i < 8; i++) m = a[i] > m ? a[i] : m;
    return m;
}
"""


def test_cmov_chain_is_one_path():
    from tests.helpers import prove_and_replay
    orig = original(MAX8, "x86_64-elf")
    good = "int max8(const int *a) { int m = a[7]; for (int i = 6; i >= 0; i--) m = m >= a[i] ? m : a[i]; return m; }"
    res, _, fuzz_fail = prove_and_replay(orig, "max8", good, S(4, [8]), {}, [])
    assert res.verdict == PROVEN and res.paths == (1, 1), (res.verdict, res.reason, res.paths)
    assert not fuzz_fail
    bad = "int max8(const int *a) { int m = a[7]; for (int i = 6; i >= 1; i--) m = m >= a[i] ? m : a[i]; return m; }"
    res, diffs, _ = prove_and_replay(orig, "max8", bad, S(4, [8]), {}, [])
    assert res.verdict == COUNTEREXAMPLE, (res.verdict, res.reason)
    assert diffs, "the counterexample must reproduce concretely"
