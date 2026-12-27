"""The prover must PROVE correct rewrites and find counterexamples for subtly wrong ones, on both targets.

The "recovered" C here is hand-written to look like decompiler output (different structure, names and
temporaries than the original) so the proofs are about behaviour, not identical code generation.
"""

from pathlib import Path

import pytest

from drdoom.equiv import COUNTEREXAMPLE, PROVEN, check_lemmas
from drdoom.symex import Signature
from tests.helpers import original, prove

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

TARGET = (Path(__file__).parent.parent / "examples" / "target.c").read_text()
S = Signature

HDR = "#include <stdint.h>\nstruct point { int x, y; short flags; };\nextern int g_counter;\n"

# name: (signature, good recovered C, bad recovered C, symbols to pin, callee signatures by name)
CASES = {
    "clamp": (S(4, [4, 4, 4]),
              "int clamp(int v, int a, int b) { if (v < a) return a; if (v > b) return b; return v; }",
              "int clamp(int v, int a, int b) { if (v <= a) return a; if (v > b) return b; return v; }",
              [], {}),
    "abs_diff": (S(4, [4, 4]),
                 "unsigned abs_diff(unsigned a, unsigned b) { unsigned d = a - b; return (int)(a > b) ? d : 0u - d; }",
                 "unsigned abs_diff(unsigned a, unsigned b) { return (int)a > (int)b ? a - b : b - a; }",
                 [], {}),
    "rotl32": (S(4, [4, 4]),
               "uint32_t rotl32(uint32_t x, unsigned n) { n = n % 32; if (!n) return x; return (x << n) | (x >> (32 - n)); }",
               "uint32_t rotl32(uint32_t x, unsigned n) { n = n % 32; return (x << n) | (x >> (31 - n)); }",
               [], {}),
    "is_pow2": (S(4, [8]),
                "int is_pow2(uint64_t x) { if (x == 0) return 0; return __builtin_popcountll(x) == 1; }",
                "int is_pow2(uint64_t x) { return (x & (x - 1)) == 0; }",
                [], {}),
    "sat16": (S(2, [4]),
              "int16_t sat16(int v) { int r = v; if (r >= 32768) r = 32767; else if (r <= -32769) r = -32768; return (int16_t)r; }",
              "int16_t sat16(int v) { if (v > 32767) return 32767; if (v < -32768) return -32767; return (int16_t)v; }",
              [], {}),
    "move_point": (S(0, [8, 4, 4]),
                   HDR + "void move_point(struct point *p, int dx, int dy) { int nx = p->x + dx; p->y = p->y + dy; p->x = nx; if (nx < 0) p->flags = p->flags | 1; }",
                   HDR + "void move_point(struct point *p, int dx, int dy) { int nx = p->x + dx; p->y = p->y + dy; p->x = nx; if (nx <= 0) p->flags = p->flags | 1; }",
                   [], {}),
    "header_sum": (S(4, [8]),
                   "#include <stdint.h>\nuint32_t header_sum(const uint8_t *p) { uint32_t s = p[6] ^ p[7]; s += p[0]; s += p[1] * 3u; s += p[2] * 5u; s += p[3] * 7u; s += (uint32_t)p[5] << 16; s += (uint32_t)p[4] << 8; return s; }",
                   "#include <stdint.h>\nuint32_t header_sum(const uint8_t *p) { uint32_t s = p[6] | p[7]; s += p[0]; s += p[1] * 3u; s += p[2] * 5u; s += p[3] * 7u; s += (uint32_t)p[5] << 16; s += (uint32_t)p[4] << 8; return s; }",
                   [], {}),
    "next_state": (S(4, [4, 4]),
                   "int next_state(int s, int e) { if (s == 0) return e == 1; if (s == 1) { if (e == 2) return 2; return e == 9 ? 0 : 1; } if (s == 2) return e == 3 ? 3 : 5; if (s == 3) return e == 4 ? 4 : 2; if (s == 4) return 0; if (s == 5) return e != 0 ? 5 : 0; if (s == 6) return e & 7; return -1; }",
                   "int next_state(int s, int e) { if (s == 0) return e == 1; if (s == 1) { if (e == 2) return 2; return e == 9 ? 0 : 1; } if (s == 2) return e == 3 ? 3 : 5; if (s == 3) return e == 4 ? 4 : 2; if (s == 4) return 0; if (s == 5) return e != 0 ? 5 : 0; if (s == 6) return e & 3; return -1; }",
                   [], {}),
    "scaled_clamp": (S(4, [4]),
                     "extern int clamp(int, int, int);\nint scaled_clamp(int x) { int r = clamp(x + x + x, -100, 100); return r + 1; }",
                     "extern int clamp(int, int, int);\nint scaled_clamp(int x) { int r = clamp(x + x + x, -100, 101); return r + 1; }",
                     ["clamp"], {"clamp": S(4, [4, 4, 4])}),
    "bump": (S(4, [4]),
             HDR + "int bump(int by) { int v = g_counter + by; g_counter = v; return v; }",
             HDR + "int bump(int by) { int v = g_counter + by; g_counter = v; return v - (by == 1000); }",
             ["g_counter"], {}),
}


@pytest.fixture(scope="module", params=["aarch64-macho", "x86_64-elf"])
def orig(request):
    return original(TARGET, request.param)


# Known gaps: the original uses an instruction the prover can't model yet (verdict falls to testing).
KNOWN_GAPS: dict[tuple[str, str], str] = {}


def _gap(orig, name):
    reason = KNOWN_GAPS.get((orig.arch.name, name))
    if reason:
        pytest.xfail(reason)


def _run(orig, name, which):
    sig, good, bad, pins, callee_names = CASES[name]
    callee_sigs = {orig.symbols[n]: s for n, s in callee_names.items()}
    src = "#include <stdint.h>\n" + (good if which == "good" else bad)
    return prove(orig, name, src, sig, callee_sigs, pins)


@pytest.mark.parametrize("name", list(CASES))
def test_correct_rewrite_is_proven(orig, name):
    _gap(orig, name)
    r = _run(orig, name, "good")
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    # The normaliser's rewrites come with lemmas that check on their own.
    assert r.lemmas_smt2 and r.original_smt2
    n, bad = check_lemmas(r.lemmas_smt2)
    assert n > 0 and not bad, bad


@pytest.mark.parametrize("name", list(CASES))
def test_buggy_rewrite_gets_counterexample(orig, name):
    _gap(orig, name)
    r = _run(orig, name, "bad")
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert r.counterexample is not None


@pytest.mark.parametrize("name", list(CASES))
def test_verdicts_hold_up_concretely(orig, name):
    """Counterexamples reproduce in the emulator; PROVEN functions never disagree under fuzzing."""
    from tests.helpers import prove_and_replay
    _gap(orig, name)
    sig, good, bad, pins, callee_names = CASES[name]
    callee_sigs = {orig.symbols[n]: s for n, s in callee_names.items()}
    res, _, fuzz_fail = prove_and_replay(orig, name, "#include <stdint.h>\n" + good, sig, callee_sigs, pins)
    assert res.verdict == PROVEN
    assert not fuzz_fail, f"prover said PROVEN but fuzzing found a difference: {fuzz_fail}"
    res, diffs, _ = prove_and_replay(orig, name, "#include <stdint.h>\n" + bad, sig, callee_sigs, pins)
    assert res.verdict == COUNTEREXAMPLE
    assert diffs, f"counterexample did not reproduce concretely ({res.reason}; {res.counterexample})"


def _random_bv(rng, w, depth, vs):
    """A random bit-vector term of width w over a few variables (for testing the normaliser)."""
    import z3
    if depth == 0 or rng.random() < 0.15:
        r = rng.random()
        if r < 0.3:
            return z3.BitVecVal(rng.choice([0, 1, 3, 255, (1 << w) - 1, rng.getrandbits(w)]), w)
        if r < 0.65 and w > 8:
            return z3.ZeroExt(w - 8, vs[(8, rng.randrange(3))])
        return z3.Extract(w - 1, 0, vs[(64, rng.randrange(3))])
    g = lambda ww=w: _random_bv(rng, ww, depth - 1, vs)  # noqa: E731
    op = rng.randrange(17)
    if op == 0:
        return g() + g()
    if op == 1:
        return g() - g()
    if op == 2:
        return -g()
    if op == 3:
        return ~g()
    if op == 4:
        return z3.BitVecVal(rng.choice([3, 5, 7, 256, (1 << w) - 1, rng.getrandbits(w)]), w) * g()
    if op == 5:
        return g() * g()
    if op == 6:
        return g() << rng.randrange(w + 2)
    if op == 7:
        return z3.LShR(g(), rng.randrange(w + 2))
    if op == 8:
        return z3.LShR(g(), g())
    if op == 9 and w > 1:
        k = rng.randrange(1, w)
        return z3.Concat(g(w - k), g(k))
    if op == 10 and w > 1:
        k = rng.randrange(1, w)
        return z3.ZeroExt(w - k, g(k))
    if op == 11:
        ww = rng.choice([w, min(w + 8, 64), max(w, 32), 64])
        lo = rng.randrange(ww - w + 1)
        return z3.Extract(lo + w - 1, lo, g(ww))
    if op == 12:
        return g() | g()
    if op == 13:
        return g() ^ g()
    if op == 14:
        return g() & z3.BitVecVal(rng.choice([255, 0xFF00, rng.getrandbits(w)]) & ((1 << w) - 1), w)
    if op == 15:
        return g() & g()
    return z3.If(z3.ULT(g(), g()), g(), g())


def test_normaliser_preserves_meaning():
    """The pre-solving normaliser (equiv.normalise) must be an identity: no formula may change meaning."""
    import random

    import z3

    from drdoom.equiv import normalise
    rng = random.Random(1)
    vs = {(w, i): z3.BitVec(f"v{w}_{i}", w) for w in (8, 64) for i in range(3)}
    for _ in range(150):
        w = rng.choice([8, 16, 24, 32])
        a = _random_bv(rng, w, 4, vs)
        b = _random_bv(rng, w, 4, vs) if rng.random() < 0.5 else a + z3.BitVecVal(0, w)
        for f in (a == b, a != b, z3.ULT(a, b)):
            nf, = normalise([f])
            s = z3.Solver()
            s.set("timeout", 2000)
            s.add(nf != f)
            assert s.check() != z3.sat, (f, nf, s.model())


def _random_formulas(seed: int, n: int):
    import random

    import z3
    rng = random.Random(seed)
    vs = {(w, i): z3.BitVec(f"v{w}_{i}", w) for w in (8, 64) for i in range(3)}
    for _ in range(n):
        w = rng.choice([8, 16, 24, 32])
        a = _random_bv(rng, w, 4, vs)
        b = _random_bv(rng, w, 4, vs) if rng.random() < 0.5 else a + z3.BitVecVal(0, w)
        yield from (a == b, a != b, z3.ULT(a, b))


def test_normaliser_lemmas_all_check():
    """Every rewrite the normaliser makes, on random formulas, comes out as a lemma z3 proves on its own."""
    from drdoom.equiv import _normalise, lemma_certificate
    total = 0
    for f in _random_formulas(2, 60):
        norm, out = _normalise([f])
        n, bad = check_lemmas(lemma_certificate(norm, "random formula"))
        assert not bad, (f, bad)
        total += n
    assert total > 100


def test_lemmas_catch_a_broken_normaliser(monkeypatch):
    """Plant a wrong rewrite (~x = -x instead of -x - 1): its lemma must fail to check."""
    import z3

    from drdoom import equiv
    real = equiv._Normaliser._lin

    def broken(self, e):
        if z3.is_app(e) and e.decl().kind() == z3.Z3_OP_BNOT:
            return self.add(e.size(), self.lin(e.children()[0]), scale=[-1])
        return real(self, e)

    monkeypatch.setattr(equiv._Normaliser, "_lin", broken)
    x, y = z3.BitVec("x", 32), z3.BitVec("y", 32)
    norm, out = equiv._normalise([~x + y == z3.BitVecVal(7, 32)])
    n, bad = check_lemmas(equiv.lemma_certificate(norm, "planted bug"))
    assert any("bvnot" in b and b.endswith("(sat)") for b in bad), bad


def test_lemma_file_checks_in_z3_cli(tmp_path):
    """The lemma file is plain SMT-LIB: the z3 command-line tool answers unsat to every block."""
    import shutil
    import subprocess

    from tests.helpers import original as build_original
    if not shutil.which("z3"):
        pytest.skip("z3 CLI not installed")
    r = _run(build_original(TARGET, "x86_64-elf"), "header_sum", "good")
    path = tmp_path / "header_sum.lemmas.smt2"
    path.write_text(r.lemmas_smt2)
    out = subprocess.run(["z3", str(path)], capture_output=True, text=True, timeout=120).stdout.split()
    assert out and set(out) == {"unsat"}, out[:5]
