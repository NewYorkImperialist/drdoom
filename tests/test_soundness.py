"""Regression tests for the wrong-PROVEN classes found by the soundness audit (spike/SOUNDNESS-AUDIT.md).

Each test is the audit's pair: the two versions behave differently on real hardware, so the prover must
not say PROVEN.
"""

import pytest
import z3

from drdoom import build, cproto, symex
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove, prove_and_replay

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

H = "#include <stdint.h>\n#include <stddef.h>\n"


def test_f1_x86_bsf_backward_pcode_branch():
    """F1: rep bsf / tzcnt lift to a P-code loop whose backward branch is a 4-byte constant."""
    orig = original("int f(unsigned x) { return x ? __builtin_ctz(x) : 32; }\n", "x86_64-elf")
    r, replay_diffs, _ = prove_and_replay(orig, "f", "int f(unsigned x) { return (x & 1) ? 0 : 32; }\n",
                                          S(4, [4]), {}, [], fuzz=0)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert replay_diffs, "the counterexample did not replay"


def test_f1_correct_ctz_rewrite_is_proven():
    """F1's other face: the correct loop-free rewrite must not get a spurious counterexample."""
    orig = original("int f(unsigned x) { return x ? __builtin_ctz(x) : 32; }\n", "x86_64-elf")
    good = ("int f(unsigned x) { if (!x) return 32; int n = 0; "
            "if (!(x & 0xffff)) { n += 16; x >>= 16; } if (!(x & 0xff)) { n += 8; x >>= 8; } "
            "if (!(x & 0xf)) { n += 4; x >>= 4; } if (!(x & 3)) { n += 2; x >>= 2; } "
            "if (!(x & 1)) n += 1; return n; }\n")
    assert prove(orig, "f", good, S(4, [4])).verdict == PROVEN


SWITCH = """int f(unsigned x, int a) { switch (x) {
 case 0: return a + 1; case 1: return a * 3; case 2: return a - 7; case 3: return a ^ 5;
 case 4: return a << 2; case 5: return a >> 1; case 6: return ~a; case 7: return a * a;
 default: return 0; } }
"""


def test_f10_jump_table_unknown_is_not_proven(monkeypatch):
    """F10: if enumerating jump-table targets stops on `unknown`, the remaining cases must not vanish."""
    orig = original(SWITCH, "x86_64-elf")
    bad = SWITCH.replace("return a * a;", "return a * a + 1;")
    real_check = symex._enum_check
    calls = {"n": 0}

    def flaky_check(s):
        calls["n"] += 1
        return z3.unknown if calls["n"] > 3 else real_check(s)

    monkeypatch.setattr(symex, "_enum_check", flaky_check)
    r = prove(orig, "f", bad, S(4, [4, 4]))
    assert r.verdict != PROVEN, r.verdict


VARIADIC = """#include <stdarg.h>
__attribute__((noinline)) long g(const char *fmt, ...) { va_list ap; va_start(ap, fmt); long v = va_arg(ap, long);
 va_end(ap); return v + (fmt != 0); }
long f(const char *s, long x) { return g(s, x) + 1; }
"""


@pytest.mark.parametrize("target", ["x86_64-elf"])
def test_f4_variadic_arguments_are_compared(target):
    """F4: arguments after `...` were dropped from the callee's signature, so a changed one was PROVEN."""
    orig = original(VARIADIC, target)
    g = orig.symbols["g"]
    callee = {g: cproto.parse_prototype("long g(const char *fmt, ...)")}
    decl = "long g(const char *fmt, ...);\n"
    bad = decl + "long f(const char *s, long x) { return g(s, x + 1) + 1; }\n"
    r, diffs, _ = prove_and_replay(orig, "f", bad, S(8, [8, 8]), callee, ["g"], fuzz=0)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    good = decl + "long f(const char *s, long x) { return g(s, x) + 1; }\n"
    r, _, fuzz_fail = prove_and_replay(orig, "f", good, S(8, [8, 8]), callee, ["g"], fuzz=100)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)


F5_CASES = {
    # E4: float argument to a callee (the integer argument registers are equal on both sides).
    "float_arg": ("__attribute__((noinline)) long g(double d) { return (long)d; }\n"
                  "long f(double a, double b) { return g(a) + 1; }\n",
                  "long g(double d);\nlong f(double a, double b) { return g(b) + 1; }\n",
                  "long f(double a, double b)", {"g": "long g(double d)"}),
    # E5: double return value (test; fcsel / movaps: no float arithmetic).
    "float_ret": ("double f(double a, double b, int c) { return c ? a : b; }\n",
                  "double f(double a, double b, int c) { return c ? b : a; }\n",
                  "double f(double a, double b, int c)", {}),
    # E6: a callee's float result, read through a union.
    "float_result": ("__attribute__((noinline)) double g(void) { return 2.5; }\n"
                     "long f(double x) { union { double d; long l; } u; u.d = g(); return u.l; }\n",
                     "double g(void);\n"
                     "long f(double x) { g(); union { double d; long l; } u; u.d = x; return u.l; }\n",
                     "long f(double x)", {"g": "double g(void)"}),
}


@pytest.mark.parametrize("target", ["aarch64-macho", "x86_64-elf"])
@pytest.mark.parametrize("case", list(F5_CASES))
def test_f5_float_values_are_not_proven(case, target):
    """F5: float/vector values (arguments, return values, callee results) were invisible to the prover."""
    orig_c, bad, proto, callees = F5_CASES[case]
    orig = original(orig_c, target)
    callee_sigs = {orig.symbols[n]: cproto.parse_prototype(p) for n, p in callees.items()}
    r = prove(orig, "f", bad, cproto.parse_prototype(proto), callee_sigs, list(callees))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ["aarch64-macho", "x86_64-elf"])
def test_f6_second_return_register_is_compared(target):
    """F6: a 16-byte return comes back in RAX:RDX / x0:x1; only the first half was compared."""
    src = "struct P { long a, b; };\nstruct P f(long x) { struct P p = { x, x }; return p; }\n"
    orig = original(src, target)
    bad = "struct P { long a, b; };\nstruct P f(long x) { struct P p = { x, x + 1 }; return p; }\n"
    r, diffs, _ = prove_and_replay(orig, "f", bad, S(16, [8]), {}, [], fuzz=0)
    assert r.verdict == COUNTEREXAMPLE and diffs, (r.verdict, r.reason, diffs)
    r, _, fuzz_fail = prove_and_replay(orig, "f", src, S(16, [8]), {}, [], fuzz=100)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)


@pytest.mark.parametrize("target", ["aarch64-macho", "x86_64-elf"])
def test_f6_callee_second_half_is_shared(target):
    """F6, caller side: a callee's 16-byte result must be the same in both versions, both halves."""
    src = ("typedef struct { long a, b; } P;\n__attribute__((noinline)) P g(long x) { P p = { x, x * 3 }; return p; }\n"
           "long f(long x) { P p = g(x); return p.b; }\n")
    orig = original(src, target)
    callee = {orig.symbols["g"]: S(16, [8])}
    decl = "typedef struct { long a, b; } P;\nP g(long x);\n"
    good = decl + "long f(long x) { P p = g(x); return p.b; }\n"
    r, _, fuzz_fail = prove_and_replay(orig, "f", good, S(8, [8]), callee, ["g"], fuzz=100)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)
    bad = decl + "long f(long x) { P p = g(x); return p.a + 1; }\n"     # (p.a alone compiles to a tail call)
    r, diffs, _ = prove_and_replay(orig, "f", bad, S(8, [8]), callee, ["g"], fuzz=0)
    assert r.verdict == COUNTEREXAMPLE and diffs, (r.verdict, r.reason, diffs)


NINE = ("__attribute__((noinline)) long g(long a, long b, long c, long d, long e, long f, long h, long i, long j)"
        " { return a + b + c + d + e + f + h + i + j; }\n")
NINE_DECL = "long g(long a, long b, long c, long d, long e, long f, long h, long i, long j);\n"


@pytest.mark.parametrize("target", ["aarch64-macho", "x86_64-elf"])
def test_f3_stack_passed_arguments_are_compared(target):
    """F3: arguments past the argument registers travel on the stack and were never compared.

    On arm64 Mach-O the default (Apple ABI) build refuses calls with stack arguments (build.Unsupported);
    the prover is checked here with the Linux layout, which is the same as Apple's for 8-byte arguments."""
    orig = original(NINE + "long f(long x) { return g(x, x, x, x, x, x, x, x, x) + 1; }\n", target)
    callee = {orig.symbols["g"]: S(8, [8] * 9)}
    abi = "aapcs64" if target == "aarch64-macho" else None
    good = NINE_DECL + "long f(long x) { return g(x, x, x, x, x, x, x, x, x) + 1; }\n"
    if abi:
        with pytest.raises(build.Unsupported):
            prove(orig, "f", good, S(8, [8]), callee, ["g"])
    bad = NINE_DECL + "long f(long x) { return g(x, x, x, x, x, x, x, x, x + 1) + 1; }\n"
    r, diffs, _ = prove_and_replay(orig, "f", bad, S(8, [8]), callee, ["g"], fuzz=0, abi=abi)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    r, _, fuzz_fail = prove_and_replay(orig, "f", good, S(8, [8]), callee, ["g"], fuzz=100, abi=abi)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)


OUTPARAM = "__attribute__((noinline)) int g(int *p) { int old = *p; *p = 5; return old != 7; }\n"


@pytest.mark.parametrize("target", ["aarch64-macho", "x86_64-elf"])
@pytest.mark.parametrize("orig_body, bad_body", [
    ("int x = 0; g(&x); return x;", "int x = 0; g(&x); return 0;"),      # ignores what g wrote
    ("int x = 0; g(&x); return 7;", "int x = 7; g(&x); return 7;"),      # hands g a different value
], ids=["callee_writes", "callee_reads"])
def test_f2_pointer_to_local_is_not_proven(target, orig_body, bad_body):
    """F2: a callee can read and write the caller's locals through a pointer; the prover saw neither."""
    orig = original(OUTPARAM + f"int f(void) {{ {orig_body} }}\n", target)
    callee = {orig.symbols["g"]: S(4, [8])}
    r = prove(orig, "f", f"int g(int *p);\nint f(void) {{ {bad_body} }}\n", S(4, []), callee, ["g"])
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("orig_c, bad_c, sig", [
    # a = LONG_MIN, b = -1: the original returns LONG_MIN, the rewrite's idiv traps (#DE).
    ("long f(long a, long b) { return (b == -1) ? -a : a / b; }\n", "long f(long a, long b) { return a / b; }\n",
     S(8, [8, 8])),
    # b = 0: the original returns 0xffffffff, the rewrite's div traps.
    ("unsigned f(unsigned a, unsigned b) { return b ? a / b : 0xffffffffu; }\n",
     "unsigned f(unsigned a, unsigned b) { return a / b; }\n", S(4, [4, 4])),
], ids=["idiv_overflow", "div_by_zero"])
def test_f7_x86_division_trap_is_not_proven(orig_c, bad_c, sig):
    """F7: x86 div/idiv trap on a zero divisor or a quotient that doesn't fit; Z3's division never does."""
    orig = original(orig_c, "x86_64-elf")
    r = prove(orig, "f", bad_c, sig)
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("orig_c, bad_c, sig", [
    # clang -O2 emits `idivl (%rsi)` for the rewrite: the trap is on an instruction that also reads memory.
    ("int f(int a, int *b) { return *b ? a / *b : -1; }\n",
     "int f(int a, int *b) { return a / *b; }\n", S(4, [4, 8])),
    ("unsigned f(unsigned a, unsigned b) { return b ? a / b : 0xffffffffu; }\n",
     "unsigned f(unsigned a, unsigned b) { return a / b; }\n", S(4, [4, 4])),
], ids=["idiv_memory_operand", "div_by_zero"])
def test_f7_division_trap_counterexample_replays(orig_c, bad_c, sig):
    """The trap counterexample must reproduce in the emulator, also when the divisor is read from memory."""
    orig = original(orig_c, "x86_64-elf")
    r, diffs, _ = prove_and_replay(orig, "f", bad_c, sig, {}, [])
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert diffs, "the divide-trap counterexample did not replay"


@pytest.mark.parametrize("c, sig", [
    ("long f(long a, long b) { return a / b; }\n", S(8, [8, 8])),
    ("unsigned f(unsigned a, unsigned b) { return a % b + 1; }\n", S(4, [4, 4])),
])
def test_f7_same_division_is_still_proven(c, sig):
    """Both versions trap on exactly the same inputs: still PROVEN."""
    r = prove(original(c, "x86_64-elf"), "f", c, sig)
    assert r.verdict == PROVEN, (r.verdict, r.reason)
