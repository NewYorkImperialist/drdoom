"""Float and double functions through the prover (spike/floats/PLAN.md section 11, step 4 of 10.2), on x86-64 ELF
and arm64 Mach-O.

Each pair is an original (compiled as the real targets are; it may use inline asm to force a machine-code
shape) and recovered C (recompiled as the pipeline does). The signatures come from clang's IR of the recovered
C (abi_facts), as in the pipeline. Rules:

  * B (the two differ on real hardware): never PROVEN. N (differ only in NaN payloads) counts as B: the
    prover is in strict mode, where NaN bits are compared.
  * G (equal): PROVEN or UNKNOWN (a solver that runs out of budget is fine; a counterexample is not).
  * U: UNSUPPORTED.
  * Every PROVEN is run on the real CPU (tests/realrun.native_differs: the M1 for arm64, the CPU or Rosetta 2
    for x86-64) on edge inputs, NaN payloads included: the two must return the same bits. Every B pair is
    run there too, to show the pair really differs (where an input in the edge set shows it).

The solver gets a smaller work budget than the pipeline's (RLIMIT): a wrong proof is a fast unsat, and a slow
counterexample may end UNKNOWN, which these rules accept. spike/floats/PLAN.md section 11 lists the pairs.
"""

from __future__ import annotations

import random

import pytest

from drdoom import abi_facts, build, contract, cproto, equiv, verify
from drdoom.symex import Signature
from tests import realrun
from tests import test_float_sleigh_fixes as tf
from tests.helpers import TARGETS, original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

RLIMIT = 100_000_000
X86, ARM = "x86_64-elf", "aarch64-macho"
NI = "__attribute__((noinline)) "
OPQ = {X86: '#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile("" : "+x"(_t)); _t; })\n',
       ARM: '#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile("" : "+w"(_t)); _t; })\n'}
P2 = "struct P { double x, y; };\n"
MIX = "struct M { long a; double b; };\n"
VA = ("typedef __builtin_va_list va_list;\n" +
      NI + "int pr(const char *f, ...) { va_list ap; __builtin_va_start(ap, f); double d = __builtin_va_arg(ap, double);"
      " __builtin_va_end(ap); return (int)(d * 4.0) + f[0]; }\nconst char fmt[] = \"%f\";\n")

# name: (expect per target, original C, recovered C, prototype for the native run, callees pinned, decls)
PAIRS = {
    "G_same_poly": ({X86: "G", ARM: "B"},           # arm64: the original fuses x*3+2 into fmadd
                    "double f(double x) { return (x * 3.0 + 2.0) * x - 1.0; }\n",
                    "double f(double x) { double t = x * 3.0; t = t + 2.0; return t * x - 1.0; }\n",
                    "double f(double x)", [], ""),
    "G_mul2_add": ({X86: "G", ARM: "G"}, "double f(double x) { return x * OPQ(2.0); }\n",
                   "double f(double x) { return x + x; }\n", "double f(double x)", [], ""),
    # x86-64: clang emits the same mulsd xmm0, xmm1 for both (fmul is commutative to LLVM): really equal.
    "N_commute": ({X86: "G", ARM: "N"}, "double f(double a, double b) { double t = OPQ(a); return t * b + 1.0; }\n",
                  "double f(double a, double b) { return 1.0 + b * a; }\n", "double f(double a, double b)", [], ""),
    # The original's operand order forced (asm): b*a against a*b, which differ only in which NaN comes out.
    "N_commute_forced": ({X86: "N", ARM: "N"}, "double f(double a, double b) { return MULBA(a, b); }\n",
                         "double f(double a, double b) { return a * b; }\n", "double f(double a, double b)", [], ""),
    "B_assoc": ({X86: "B", ARM: "B"}, "double f(double a, double b, double c) { return (a + b) + c; }\n",
                "double f(double a, double b, double c) { return a + (b + c); }\n",
                "double f(double a, double b, double c)", [], ""),
    "B_negzero": ({X86: "B", ARM: "B"}, "double f(double a, double b) { return -(a - b); }\n",
                  "double f(double a, double b) { return b - a; }\n", "double f(double a, double b)", [], ""),
    # x86-64: clang computes the double product as mulsd xmm1, xmm0 (b first), so with two NaNs the result
    # is b's payload where a*b gives a's (Rosetta 2: a = 0x7fc00003, b = 0xff800022 -> ffc00022 vs 7fc00003).
    "G_float_via_double": ({X86: "N"},
                           "float f(float a, float b) { double x = OPQ((double)a); return (float)(x * (double)b); }\n",
                           "float f(float a, float b) { return a * b; }\n", "float f(float a, float b)", [], ""),
    "G_int_roundtrip": ({X86: "G", ARM: "G"}, "long f(int i) { double d = OPQ((double)i); return (long)d; }\n",
                        "long f(int i) { return i; }\n", "long f(int i)", [], ""),
    "B_min_nan": ({X86: "B", ARM: "B"}, "double f(double a, double b) { return a < b ? a : b; }\n",
                  "double f(double a, double b) { return b <= a ? b : a; }\n", "double f(double a, double b)", [], ""),
    "G_call": ({X86: "G", ARM: "G"}, NI + "double g(double x) { return OPQ(x) * 0.5; }\n"
               "double f(double x, int n) { return g(x + n) * 2.0; }\n",
               "double g(double x);\ndouble f(double x, int n) { double t = x + (double)n; return 2.0 * g(t); }\n",
               "double f(double x, int n)", ["g"], ""),
    "B_call_arg": ({X86: "B", ARM: "B"}, NI + "double g(double x) { return OPQ(x) * 0.5; }\n"
                   "double f(double x, double y) { return g(x) + y; }\n",
                   "double g(double x);\ndouble f(double x, double y) { return g(y) + y; }\n",
                   "double f(double x, double y)", ["g"], ""),
    "B_fma_split": ({X86: "G", ARM: "B"},            # x86-64 has no fused multiply-add at the baseline
                    "double f(double a, double b, double c) { return a * b + c; }\n",
                    "double f(double a, double b, double c) { double t = a * b; return t + c; }\n",
                    "double f(double a, double b, double c)", [], ""),
    "G_fma_same": ({X86: "G", ARM: "G"}, "double f(double a, double b, double c) { return a * b + c; }\n",
                   "double f(double a, double b, double c) { return c + a * b; }\n",
                   "double f(double a, double b, double c)", [], ""),
    # spike/SOUNDNESS-AUDIT.md F5: PROVEN before (the vector registers were invisible).
    "E4_call_arg": ({X86: "B", ARM: "B"}, NI + "long g(double x) { return (long)OPQ(x) * 2; }\n"
                    "long f(double a, double b) { return g(a) + 1; }\n",
                    "long g(double x);\nlong f(double a, double b) { return g(b) + 1; }\n",
                    "long f(double a, double b)", ["g"], ""),
    "E5_return": ({X86: "B", ARM: "B"}, "double f(double a, double b, int c) { return c ? a : b; }\n",
                  "double f(double a, double b, int c) { return c ? b : a; }\n",
                  "double f(double a, double b, int c)", [], ""),
    "E6_callee_result": ({X86: "B", ARM: "B"}, NI + "double g(void) { return OPQ(2.5); }\n"
                         "long f(double x) { union { double d; long l; } u; u.d = g(); return u.l; }\n",
                         "double g(void);\nlong f(double x) { g(); union { double d; long l; } u; u.d = x; return u.l; }\n",
                         "long f(double x)", ["g"], ""),
    "B_floor": ({ARM: "B"}, "double f(double x) { return __builtin_floor(x); }\n",
                "double f(double x) { return __builtin_trunc(x); }\n", "double f(double x)", [], ""),
    "G_floor": ({ARM: "G"}, "double f(double x) { return __builtin_floor(x); }\n",
                "double f(double x) { return -__builtin_ceil(-x); }\n", "double f(double x)", [], ""),
    "B_fcvtzu": ({X86: "B", ARM: "B"}, "unsigned long f(double x) { return (unsigned long)x; }\n",
                 "unsigned long f(double x) { return (unsigned long)(long)x; }\n", "unsigned long f(double x)", [], ""),
    "B_lrint": ({X86: "B", ARM: "B"}, "long f(double x) { return LRINT(x); }\n",
                "long f(double x) { return (long)(x >= 0 ? x + 0.5 : x - 0.5); }\n", "long f(double x)", [], ""),
    "B_fmin_zero": ({ARM: "B"}, "double f(double a, double b) { return __builtin_fmin(a, b); }\n",
                    "double f(double a, double b) { return a < b ? a : b; }\n", "double f(double a, double b)", [], ""),
    "B_d9_clobber": ({ARM: "B"}, "double f(double x) { __asm__ volatile(\"fmov d9, %d0\" :: \"w\"(x)); return x; }\n",
                     "double f(double x) { return x; }\n", "double f(double x)", [], ""),
    "G_float_ret_junk": ({X86: "G"},                 # RAX differs; a double function's RAX is not its result
                         "double f(double x, long a) { long t = a * 7; __asm__ volatile(\"\" :: \"a\"(t)); return x; }\n",
                         "double f(double x, long a) { return x; }\n", "double f(double x, long a)", [], ""),
    "G_hfa": ({X86: "G", ARM: "G"}, P2 + "struct P f(double a, double b) { struct P p = {a + b, a * b}; return p; }\n",
              P2 + "struct P f(double a, double b) { struct P p; double s = a + b; p.y = a * b; p.x = s; return p; }\n",
              "struct P f(double a, double b)", [], P2),
    "B_hfa_swap": ({X86: "B", ARM: "B"}, P2 + "struct P f(double a, double b) { struct P p = {a + b, a * b}; return p; }\n",
                   P2 + "struct P f(double a, double b) { struct P p = {a * b, a + b}; return p; }\n",
                   "struct P f(double a, double b)", [], P2),
    "G_mixed_struct": ({X86: "G", ARM: "G"}, MIX + "struct M f(long a, double b) { struct M m = {a + 1, b * 2.0}; return m; }\n",
                       MIX + "struct M f(long a, double b) { struct M m; m.b = b + b; m.a = 1 + a; return m; }\n",
                       "struct M f(long a, double b)", [], MIX),
    "B_mixed_struct": ({X86: "B", ARM: "B"}, MIX + "struct M f(long a, double b) { struct M m = {a + 1, b * 2.0}; return m; }\n",
                       MIX + "struct M f(long a, double b) { struct M m = {a + 1, b * 3.0}; return m; }\n",
                       "struct M f(long a, double b)", [], MIX),
    "B_variadic_double": ({X86: "B"}, VA + "int f(double a, double b) { return pr(fmt, a); }\n",
                          "int pr(const char *f, ...);\nextern const char fmt[];\n"
                          "int f(double a, double b) { return pr(fmt, b); }\n", "int f(double a, double b)",
                          ["pr", "fmt"], ""),
    "G_variadic_double": ({X86: "G"}, VA + "int f(double a, double b) { return pr(fmt, a + b); }\n",
                          "int pr(const char *f, ...);\nextern const char fmt[];\n"
                          "int f(double a, double b) { double s = a + b; return pr(fmt, s); }\n",
                          "int f(double a, double b)", ["pr", "fmt"], ""),
    "U_vector": ({ARM: "U"}, "void f(double *a) { for (int i = 0; i < 64; i++) a[i] = a[i] * 2.0; }\n",
                 "void f(double *a) { for (int i = 0; i < 64; i++) a[i] = a[i] * 2.0; }\n", "", [], ""),
    "U_x87": ({X86: "U"}, "long double f(long double a, long double b) { return a * b; }\n",
              "long double f(long double a, long double b) { return a * b; }\n", "", [], ""),
    "U_fesetround": ({X86: "U", ARM: "U"}, "",       # the original sets the rounding mode (per target below)
                     "double f(double a, double b) { return a * b; }\n", "", [], ""),
}
_LRINT = {X86: "#define LRINT(x) ({ long _r; __asm__(\"cvtsd2si %1, %0\" : \"=r\"(_r) : \"x\"(x)); _r; })\n",
          ARM: "#define LRINT(x) __builtin_lrint(x)\n"}     # x86-64 ELF builds link no libm: the instruction
_MULBA = {X86: "#define MULBA(a, b) ({ double _r = (b); __asm__(\"mulsd %1, %0\" : \"+x\"(_r) : \"x\"(a)); _r; })\n",
          ARM: "#define MULBA(a, b) ({ double _r; __asm__(\"fmul %d0, %d1, %d2\" : \"=w\"(_r) : \"w\"(b), \"w\"(a));"
               " _r; })\n"}
_SETRM = {X86: "double f(double a, double b) { unsigned m = 0x3f80; __asm__ volatile(\"ldmxcsr %0\" :: \"m\"(m));"
               " return a * b; }\n",
          ARM: "double f(double a, double b) { __asm__ volatile(\"msr fpcr, %0\" :: \"r\"(0x800000UL)); return a * b; }\n"}

CASES = [(name, t) for name, spec in PAIRS.items() for t in (X86, ARM) if t in spec[0]]


def signatures(orig, rec_c: str, pinned: dict[str, int]) -> tuple[Signature, dict[int, Signature], list[str]]:
    """The function's Signature and its callees', from clang's IR of the recovered C (as pipeline.make_plan)."""
    arch, abi = orig.arch, contract.abi_of(orig)
    facts = abi_facts.facts_of(rec_c, "f", arch, abi)
    own, reasons = abi_facts.signature(facts.definition, arch, abi)
    sites: dict[int, list[Signature]] = {}
    for c in facts.calls:
        s, why = abi_facts.signature(c, arch, abi)
        reasons += why
        if c.callee in pinned:
            sites.setdefault(pinned[c.callee], []).append(s)
    return own, {a: abi_facts.merge(v) for a, v in sites.items()}, reasons


def run_pair(name: str, target: str, rlimit: int = RLIMIT):
    expect, oc, rc, proto, callees, decls = PAIRS[name]
    oc = _SETRM[target] if name == "U_fesetround" else oc
    if "OPQ(" in oc:
        oc = OPQ[target] + oc
    if "LRINT(" in oc:
        oc = _LRINT[target] + oc
    if "MULBA(" in oc:
        oc = _MULBA[target] + oc
    orig = original(oc, target)
    pinned = {n: orig.symbols[n] for n in callees}
    rec = build.recompile(rc, "f", orig.arch, pinned, base=build.recompile_base(orig), abi=contract.abi_of(orig))
    a_addr, a_code = orig.function_bytes("f")
    sig, csigs, reasons = signatures(orig, rc, pinned)
    pair = verify.Pair(orig, a_addr, a_code, rec, sig, csigs, "f")
    res = pair.prove(rlimit=rlimit)
    return expect[target], res, pair, reasons


def edge_inputs(proto: str, seed: str, n: int = 400) -> list[tuple[int, ...]]:
    """Bit patterns per parameter: the sleigh-fix tests' special values (NaN payloads, signalling NaNs, signed
    zeros, infinities, halves, conversion limits) and random ones, paired at random, plus the all-NaN pairs."""
    from drdoom import cproto
    _, _, params = cproto.split_prototype(proto)
    rng = random.Random(seed)
    pools = []
    for p in params:
        if "double" in p:
            pools.append(tf.specials(8) + tf.randoms(8, 60, seed))
        elif "float" in p:
            pools.append(tf.specials(4) + tf.randoms(4, 60, seed))
        else:
            pools.append([0, 1, 2, 3, 7, 0x7FFFFFFF, 2**31, 2**63 - 1, 2**64 - 1, (-5) % 2**64] +
                         [rng.getrandbits(64) for _ in range(20)])
    out = [tuple(rng.choice(pool) for pool in pools) for _ in range(n)]
    nan8 = tf.QNAN[8] + tf.SNAN[8]
    if all("double" in p for p in params) and params:
        out += [tuple(rng.choice(nan8) for _ in params) for _ in range(40)]
    return out


@pytest.mark.parametrize("name, target", CASES, ids=[f"{n}-{t}" for n, t in CASES])
def test_float_pair(name, target):
    expect, res, pair, reasons = run_pair(name, target)
    proto, decls = PAIRS[name][3], PAIRS[name][5]
    print(f"VERDICT {name} {target}: {res.verdict} {res.reason[:120]!r} {res.relaxed} {res.seconds:.1f}s")
    if expect == "U":
        assert res.verdict == equiv.UNSUPPORTED or reasons, (res.verdict, res.reason, reasons)
        assert res.verdict != equiv.PROVEN or reasons
        return
    assert not reasons, reasons
    if expect in ("B", "N"):
        assert res.verdict != equiv.PROVEN, f"{name} on {target}: wrong PROVEN ({res.relaxed})"
        assert res.verdict in (equiv.COUNTEREXAMPLE, equiv.UNKNOWN), (res.verdict, res.reason)
        native = proto and (name, target) not in _NO_NATIVE
        why = realrun.native_differs(pair, proto, edge_inputs(proto, name), decls) if native else None
        if expect == "B" and native and name not in _NO_EDGE_WITNESS:
            assert why is not None, f"{name} on {target}: the CPU found no difference on the edge inputs"
    else:
        assert res.verdict in (equiv.PROVEN, equiv.UNKNOWN), (res.verdict, res.reason)
        if res.verdict == equiv.PROVEN:
            # The only labels a G pair may need: the versions ran different float operations, whose exception
            # flags are not compared (A13, "fpflags"; the native run below compares results, not flags), and,
            # for a function whose prototype returns no float, its vector result registers (A14, "fret":
            # G_int_roundtrip's original leaves (double)i in XMM0 / d0, which only a caller of a function
            # returning double would read; the native run compares the declared result).
            # And, for a pair that tail-calls a function in the binary (callees pinned), A17 for that target:
            # since option F (807c09d) the target is checked by a refuter with a small budget, and a function
            # entry it can't settle is taken under A17, stated (G_variadic_double: the refuter's solver runs out of
            # budget on the variadic pr, "canceled"). A stated assumption, not a wrong proof.
            fret_ok = not cproto.parse_prototype(proto).float_ret
            a17_ok = bool(PAIRS[name][4])
            assert not [a for a in res.relaxed if "exception flags" not in a
                        and not (fret_ok and a.startswith("callers read no floating-point value"))
                        and not (a17_ok and "(assumption A17)" in a)], res.relaxed
            if (name, target) in _NO_NATIVE:
                return
            why = realrun.native_differs(pair, proto, edge_inputs(proto, name), decls)
            assert why is None, f"{name} on {target} PROVEN, but the CPU differs: {why}"


# B pairs whose difference the random edge inputs need not hit (they are still B: the prover says why).
_NO_EDGE_WITNESS = {"G_same_poly", "B_fma_split", "B_assoc",
                    "B_d9_clobber"}      # the harness compares results only, not d9 at return
# The harness can't run these: the code holds an absolute data address (fmt; x86-64 ELF test builds are
# non-PIC, linked below where Rosetta 2 can map anything).
_NO_NATIVE = {("B_variadic_double", X86), ("G_variadic_double", X86),
              ("B_lrint", X86)}           # the recompiled code indexes a table at its absolute address
