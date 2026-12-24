"""The hand-made float queries Q1-Q11 (spike/floats/PLAN.md 9.1) built with the prover's own op table
(drdoom.floatsem, strict NaN rules, both architectures) and asked the way equiv asks them (the FP tactic,
then the default solver), plus the float certificate: its logic, and that z3 re-parses and re-checks it.

Each query asks "is there an input where the two sides give different bits?": unsat = equal. In strict mode
NaN payloads count, so Q2 (a*b vs b*a) is sat: two NaN operands, and the first one's payload wins.
"""

from __future__ import annotations

import pypcode
import pytest
import z3

from drdoom import equiv, floatsem
from drdoom.arch import X86_64
from drdoom.equiv import PROVEN
from drdoom.symex import Signature
from tests.helpers import original, prove

OP = pypcode.OpCode
ARCHS = ("x86_64", "aarch64")
RLIMIT = 100_000_000


class E:
    """Float ops on bit-vectors, as the executor computes them (floatsem.op), for one architecture."""

    def __init__(self, arch: str):
        self.arch = arch
        self.fresh = 0

    def _undef(self, n):
        self.fresh += 1
        return z3.BitVec(f"undef{self.fresh}", n)

    def _op(self, o, args, out_bytes=None):
        return floatsem.op(self.arch, o, list(args), out_bytes or args[0].size() // 8, self._undef)

    def add(self, a, b): return self._op(OP.FLOAT_ADD, (a, b))            # noqa: E704
    def sub(self, a, b): return self._op(OP.FLOAT_SUB, (a, b))            # noqa: E704
    def mul(self, a, b): return self._op(OP.FLOAT_MULT, (a, b))           # noqa: E704
    def div(self, a, b): return self._op(OP.FLOAT_DIV, (a, b))            # noqa: E704
    def sqrt(self, a): return self._op(OP.FLOAT_SQRT, (a,))               # noqa: E704
    def neg(self, a): return self._op(OP.FLOAT_NEG, (a,))                 # noqa: E704
    def fabs(self, a): return self._op(OP.FLOAT_ABS, (a,))                # noqa: E704
    def cvt(self, a, n): return self._op(OP.FLOAT_FLOAT2FLOAT, (a,), n // 8)   # noqa: E704
    def i2f(self, i, n): return self._op(OP.FLOAT_INT2FLOAT, (i,), n // 8)     # noqa: E704
    def f2i(self, a, n): return self._op(OP.FLOAT_TRUNC, (a,), n // 8)         # noqa: E704

    def fma(self, a, b, c):
        return floatsem.fma(self.arch, a, b, c, a.size() // 8)


def d(name):
    return z3.BitVec(name, 64)


def s(name):
    return z3.BitVec(name, 32)


TWO, HALF, TWOF = (z3.BitVecVal(v, n) for v, n in ((0x4000000000000000, 64), (0x3FE0000000000000, 64),
                                                     (0x40000000, 32)))
# name: (expected answer, builder(E) -> (lhs, rhs), extra facts, archs). "not sat": unsat or out of budget.
QUERIES = {
    "Q1_identical": ("unsat", lambda e: (e.add(e.mul(d("a"), d("b")), d("c")), e.add(e.mul(d("a"), d("b")), d("c")))),
    "Q2_commute": ("sat", lambda e: (e.mul(d("a"), d("b")), e.mul(d("b"), d("a")))),
    "Q2f_commute32": ("sat", lambda e: (e.mul(s("a"), s("b")), e.mul(s("b"), s("a")))),
    "Q3_mul2_add": ("unsat", lambda e: (e.mul(d("x"), TWO), e.add(d("x"), d("x")))),
    "Q3f_mul2_add32": ("unsat", lambda e: (e.mul(s("x"), TWOF), e.add(s("x"), s("x")))),
    "Q4_div2_mulhalf": ("unsat", lambda e: (e.div(d("x"), TWO), e.mul(d("x"), HALF))),
    "Q5_float_via_double": ("not sat", lambda e: (e.cvt(e.mul(e.cvt(s("a"), 64), e.cvt(s("b"), 64)), 32),
                                                  e.mul(s("a"), s("b")))),
    "Q6_int_roundtrip": ("unsat", lambda e: (e.f2i(e.i2f(s("i"), 64), 64), z3.SignExt(32, s("i")))),
    "Q7_fma_split": ("sat", lambda e: (e.fma(d("a"), d("b"), d("c")), e.add(e.mul(d("a"), d("b")), d("c")))),
    "Q8_assoc": ("sat", lambda e: (e.add(e.add(d("a"), d("b")), d("c")), e.add(d("a"), e.add(d("b"), d("c"))))),
    "Q9_negzero": ("sat", lambda e: (e.neg(e.sub(d("a"), d("b"))), e.sub(d("b"), d("a")))),
    "Q10_sqrt_sq": ("sat", lambda e: (e.sqrt(e.mul(d("x"), d("x"))), e.fabs(d("x")))),
    "Q11_poly_same": ("unsat", lambda e: (e.sub(e.mul(e.add(e.mul(d("x"), d("k3")), d("k2")), d("x")), d("k1")),
                                          e.sub(e.mul(e.add(e.mul(d("x"), d("k3b")), d("k2b")), d("x")), d("k1b")))),
}
FACTS = {"Q11_poly_same": lambda: [d("k3") == 0x4008000000000000, d("k3b") == 0x4008000000000000,
                                   d("k2") == 0x4000000000000000, d("k2b") == 0x4000000000000000,
                                   d("k1") == 0x3FF0000000000000, d("k1b") == 0x3FF0000000000000]}
ONLY = {"Q7_fma_split": ("aarch64",)}          # drdoom_fma is arm64's (x86 FMA3 is refused)
# arm64: converting to double quiets a signalling NaN, so it loses its priority in the multiply: a real
# difference (test_q5_differs_on_arm64), which the solver may or may not find within the budget.
PER_ARCH = {("Q5_float_via_double", "aarch64"): "not unsat"}
# Expected sat, but unknown is accepted too: how long the solver takes depends on the z3 work done before in the
# same process (term ids, solver order): from under a second to past the budget (floats-fix/NOTES.md).
SAT_OR_UNKNOWN = {("Q7_fma_split", "aarch64")}
CASES = [(q, a) for q in QUERIES for a in ONLY.get(q, ARCHS)]


def ask(fs, rlimit=RLIMIT):
    s = equiv.budget(z3.Solver(), rlimit, None)
    s.add(*fs)
    return equiv._solve(s, fs, fs, True, rlimit, None)


@pytest.mark.parametrize("name, arch", CASES, ids=[f"{q}-{a}" for q, a in CASES])
def test_query(name, arch):
    expect, build = QUERIES[name]
    expect = PER_ARCH.get((name, arch), expect)
    lhs, rhs = build(E(arch))
    fs = (FACTS[name]() if name in FACTS else []) + [lhs != rhs]
    r, solver = ask(fs, 20_000_000 if expect.startswith("not") else RLIMIT)
    if expect == "not sat":
        assert r != z3.sat, name
        return
    if expect == "not unsat":
        assert r != z3.unsat, name
        return
    if (name, arch) in SAT_OR_UNKNOWN and r == z3.unknown:
        return
    assert str(r) == expect, (name, arch, r)
    if r == z3.sat:
        m = solver.model()
        assert z3.is_true(m.eval(lhs != rhs, model_completion=True))


def test_q2_counterexample_is_two_nans():
    """Strict mode: the only difference a*b vs b*a has is which NaN's payload comes out."""
    for arch in ARCHS:
        lhs, rhs = E(arch).mul(d("a"), d("b")), E(arch).mul(d("b"), d("a"))
        r, solver = ask([lhs != rhs])
        assert r == z3.sat
        m = solver.model()
        a, b = (m.eval(v, model_completion=True).as_long() for v in (d("a"), d("b")))
        nan = lambda v: (v >> 52) & 0x7FF == 0x7FF and v & ((1 << 52) - 1)     # noqa: E731
        assert nan(a) and nan(b), (arch, hex(a), hex(b))


def test_q5_differs_on_arm64():
    """(float)((double)a * (double)b) vs a*b with a quiet NaN a and a signalling NaN b: arm64 gives b (quieted)
    for the float multiply, but the conversions quiet b first, so the double multiply gives a. x86-64 takes
    the first NaN either way. M1, with the conversions kept (fcvt d0, s0; fcvt d1, s1; fmul; fcvt s0, d0):
    7fc00001 against fmul s0, s0, s1's 7fc00002; Rosetta 2: 7fc00001 for both."""
    a, b = z3.BitVecVal(0x7FC00001, 32), z3.BitVecVal(0x7F800002, 32)
    for arch, same in (("x86_64", True), ("aarch64", False)):
        lhs, rhs = QUERIES["Q5_float_via_double"][1](E(arch))
        sub = [(s("a"), a), (s("b"), b)]
        va, vb = (z3.simplify(z3.substitute(v, *sub)).as_long() for v in (lhs, rhs))
        assert (va == vb) == same, (arch, hex(va), hex(vb))


def test_nan_rules_differ_between_archs():
    """The same query, two answers: a quiet NaN times a signalling NaN gives the first operand on x86-64 and
    the signalling one on arm64 (so the rules really are per architecture in the queries above)."""
    q, sn = 0x7FF8000000000001, 0x7FF0000000000002
    for arch, want in (("x86_64", q), ("aarch64", sn | (1 << 51))):
        v = z3.simplify(E(arch).mul(z3.BitVecVal(q, 64), z3.BitVecVal(sn, 64))).as_long()
        assert v == want, (arch, hex(v))


# --------------------------------------------------------------------------- certificates

MUL2 = '#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile("" : "+x"(_t)); _t; })\n' \
       "double f(double x) { return x * OPQ(2.0); }\n"
DSIG = Signature(0, [], has_float=True, float_args=((0, 8),), float_ret=((0, 8),), float_exact=True)


@pytest.fixture(scope="module")
def mul2_proof():
    o = original(MUL2, "x86_64-elf")
    return prove(o, "f", "double f(double x) { return x + x; }\n", DSIG)


def test_float_certificate_reparses_and_rechecks(mul2_proof):
    r = mul2_proof
    # x*2.0 and x+x are different operations: the flags they raise are not compared (A13), and the proof
    # says so (its label, and where: at the return).
    assert r.verdict == PROVEN and len(r.relaxed) == 1 and "exception flags" in r.relaxed[0], \
        (r.verdict, r.reason, r.relaxed)
    assert any(d.startswith("the return: the floating-point exception flags") for d in r.relaxed_detail), \
        r.relaxed_detail
    assert "(set-logic QF_ABVFP)" in r.smt2 and "A13" in r.smt2
    for text in (r.smt2, r.original_smt2):
        if not text:
            continue
        assert "(set-logic QF_ABVFP)" in text
        # As the prover asks it: the FP tactic, then (on unknown) z3's solver for the certificate's logic.
        answers = []
        for s in (equiv.fp_tactic_solver(), z3.SolverFor("QF_ABVFP")):
            s.from_string(text)
            answers.append((s.check(), s.reason_unknown()))
            if answers[-1][0] != z3.unknown:
                break
        assert answers[-1][0] == z3.unsat, answers
    if r.pairs_smt2:
        n, bad = equiv.check_pairs(r.pairs_smt2)
        assert n and not bad


def _z3_cli() -> str | None:
    """The z3 command-line solver: the one z3-solver installs next to this Python, else one on PATH."""
    import os
    import shutil
    import sys
    here = os.path.join(os.path.dirname(sys.executable), "z3")
    return here if os.access(here, os.X_OK) else shutil.which("z3")


def test_float_certificate_rechecks_with_the_z3_command_line(mul2_proof, tmp_path):
    """The certificate as a file, given to z3's own command line (not the Python API that wrote it): the
    declared logic includes FP, so the solver takes the FloatingPoint terms, and the answer is unsat."""
    import subprocess
    z3_cli = _z3_cli()
    if z3_cli is None:
        pytest.skip("no z3 command-line solver")
    r = mul2_proof
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    f = tmp_path / "f.smt2"
    f.write_text(r.smt2)
    out = subprocess.run([z3_cli, "-T:300", str(f)], capture_output=True, text=True, timeout=330)
    assert out.stdout.split() == ["unsat"], (out.stdout[-2000:], out.stderr[-2000:])


def test_certificate_logic_has_fp_whenever_the_query_does():
    """The logic comes from the query itself, not only from whether the code ran a float op: a query with
    a FloatingPoint term declares QF_ABVFP (QF_ABV would make a strict solver reject it)."""
    x = z3.FP("x", z3.Float64())
    s = z3.Solver()
    s.add(z3.fpIsNaN(x), z3.Not(z3.fpIsNaN(x)))
    v = equiv.Version(b"\xc3", 0x1000, "A")
    text = equiv._certificate(s, X86_64, v, v, False, floats=False)
    assert "(set-logic QF_ABVFP)" in text, text[:600]
    s2 = z3.Solver()
    s2.add(z3.BitVec("y", 64) == 1)
    assert "(set-logic QF_ABV)" in equiv._certificate(s2, X86_64, v, v, False, floats=False)


def test_fp_tactic_decides_float_queries(monkeypatch):
    """x*2.0 vs x+x: the FP tactic alone proves it (the default solver is never asked)."""
    def main(s):
        raise AssertionError("the default solver was asked")
    monkeypatch.setattr(equiv, "_main_check", main)
    o = original(MUL2, "x86_64-elf")
    r = prove(o, "f", "double f(double x) { return x + x; }\n", DSIG)
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_fp_tactic_unknown_falls_back(monkeypatch):
    """The tactic giving up is not an answer: the default solver gets the query."""
    asked = []
    monkeypatch.setattr(equiv, "_fp_check", lambda s: z3.unknown)
    real = equiv._main_check
    monkeypatch.setattr(equiv, "_main_check", lambda s: asked.append(1) or real(s))
    o = original(MUL2, "x86_64-elf")
    r = prove(o, "f", "double f(double x) { return x * 3.0; }\n", DSIG)
    assert asked and r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason)


def test_fp_tactic_bad_model_is_not_trusted(monkeypatch):
    """A tactic sat whose model doesn't satisfy the query (a tactic bug) is not an answer: the default solver
    is asked too."""
    monkeypatch.setattr(equiv, "_satisfies", lambda m, q: False)
    e = E("x86_64")
    fs = [e.mul(d("x"), TWO) != e.mul(d("x"), z3.BitVecVal(0x4008000000000000, 64))]
    s = equiv.budget(z3.Solver(), RLIMIT, None)
    s.add(*fs)
    r, solver = equiv._solve(s, fs, fs, True, RLIMIT, None)
    assert r == z3.sat and solver is s


def test_integer_certificate_keeps_qf_abv():
    o = original("long f(long x) { return x * 2; }\n", "x86_64-elf")
    r = prove(o, "f", "long f(long x) { return x + x; }\n", Signature(8, [8]))
    assert r.verdict == PROVEN and "(set-logic QF_ABV)" in r.smt2
