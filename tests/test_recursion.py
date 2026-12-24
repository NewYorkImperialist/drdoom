"""Recursive functions (spike/recursion/REPORT.md).

Two ways a self-call is proven, chosen by the code of the two versions (equiv._calls_itself):

  * both versions call themselves: each self-call is taken to be a call of the original (induction over the
    calls), after checking that the original really is a function of the arguments its prototype declares;
  * one version calls itself and the other doesn't (tail recursion turned into a loop): the self-calls are
    executed like any other code, up to the loop bound (BOUNDED).

Every correct rewrite must be PROVEN or BOUNDED; no broken twin may be.
"""

from __future__ import annotations

import subprocess
import sys
import tempfile
from pathlib import Path

import pytest

from drdoom import build, equiv, pipeline
from drdoom.scribe import Callee, ScribeRequest, ScribeResult
from drdoom.equiv import BOUNDED, COUNTEREXAMPLE, PROVEN, UNKNOWN, UNSUPPORTED
from drdoom.symex import Signature as S
from tests.helpers import _pair, original, prove, prove_and_replay

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

H = "#include <stdint.h>\n#include <stddef.h>\n"
ELF = ["x86_64-elf", "aarch64-elf"]
OK = (PROVEN, BOUNDED)
INT1 = S(4, [4])


def original_at(source: str, target: str, level: str):
    """tests.helpers.original with more compiler flags (e.g. another optimisation level: the last -O wins)."""
    saved = build.COMMON_CFLAGS
    build.COMMON_CFLAGS = [*saved, *level.split()]
    try:
        return original(source, target)
    finally:
        build.COMMON_CFLAGS = saved


# --------------------------------------------------------------------------- both versions recurse

# (factorial with a last step clang can't turn into an accumulator loop, so -O2 keeps the call)
FACT = H + "int fact(int n) { if (n <= 1) return 1; return (n * fact(n - 1)) ^ 5; }"
FACT_GOOD = "int fact(int x) { if (x < 2) return 1; int r = fact(x - 1); return (r * x) ^ 5; }"
FACT_BAD = {
    "wrong base case": "int fact(int n) { if (n <= 1) return 2; return (n * fact(n - 1)) ^ 5; }",
    "one level too deep": "int fact(int n) { if (n <= 0) return 1; return (n * fact(n - 1)) ^ 5; }",
    "wrong argument": "int fact(int n) { if (n <= 1) return 1; return (n * fact(n - 2)) ^ 5; }",
    "diverges on one input": "int fact(int n) { if (n <= 1) return 1; if (n == 77) return (n * fact(n)) ^ 5; "
                             "return (n * fact(n - 1)) ^ 5; }",
    "always diverges": "int fact(int n) { if (n <= 1) return 1; return (n * fact(n)) ^ 5; }",
}

FIB = H + "unsigned fib(unsigned n) { if (n < 2) return n; return fib(n - 1) + fib(n - 2); }"
FIB_GOOD = "unsigned fib(unsigned k) { if (k <= 1) return k; unsigned a = fib(k - 1); return a + fib(k - 2); }"
FIB_BAD = {
    "wrong base case": "unsigned fib(unsigned n) { if (n < 2) return 1; return fib(n - 1) + fib(n - 2); }",
    "wrong argument": "unsigned fib(unsigned n) { if (n < 2) return n; return fib(n - 1) + fib(n - 3); }",
}

TREE_T = H + "struct node { struct node *left, *right; int value; };\n"
TREE = TREE_T + ("int total(const struct node *t) { if (!t) return 1; "
                 "return (total(t->left) * 3) ^ (total(t->right) + t->value); }")
TREE_GOOD = TREE_T + ("int total(const struct node *t) { if (t == 0) return 1; int l = total(t->left); "
                      "int r = total(t->right); return (r + t->value) ^ (l * 3); }")
TREE_BAD = {
    "wrong base case": TREE_GOOD.replace("return 1;", "return 0;"),
    "same child twice": TREE_GOOD.replace("total(t->right)", "total(t->left)"),
    "children swapped": TREE_T + ("int total(const struct node *t) { if (!t) return 1; "
                                  "return (total(t->right) * 3) ^ (total(t->left) + t->value); }"),
}

# A side effect before and after the recursive calls: the order of the calls is compared.
WALK = TREE_T + ("extern void visit(int);\n"
                 "void walk(const struct node *t) { if (!t) return; visit(t->value); walk(t->left); "
                 "walk(t->right); visit(-t->value); }")
WALK_BAD = {
    "side effect after the recursion": WALK.replace("visit(t->value); walk(t->left);",
                                                    "walk(t->left); visit(t->value);"),
    "subtrees in the other order": WALK.replace("walk(t->left); walk(t->right);",
                                                "walk(t->right); walk(t->left);"),
    "missing recursive call": WALK.replace("walk(t->left); walk(t->right);", "walk(t->left);"),
    "one recursive call too many": WALK.replace("walk(t->right);", "walk(t->right); walk(t->right);"),
}


def _sig(ret: int, *args: int) -> S:
    return S(ret, list(args))


CASES = {
    "fact": (FACT, "fact", INT1, H + FACT_GOOD, {k: H + v for k, v in FACT_BAD.items()}, {}),
    "fib": (FIB, "fib", INT1, H + FIB_GOOD, {k: H + v for k, v in FIB_BAD.items()}, {}),
    "tree": (TREE, "total", _sig(4, 8), TREE_GOOD, TREE_BAD, {}),
    "walk": (WALK, "walk", _sig(0, 8), WALK, WALK_BAD, {"visit": _sig(0, 4)}),
}
BAD = [(name, twin) for name, case in CASES.items() for twin in case[4]]


@pytest.fixture(scope="module")
def built():
    cache = {}

    def get(source: str, target: str, level: str = "-O2"):
        key = (source, target, level)
        if key not in cache:
            extra = "\n__attribute__((noinline)) void visit(int v) { static volatile int s; s = v; }\n"
            src = source + extra if "extern void visit" in source else source
            cache[key] = original_at(src, target, level)
        return cache[key]
    return get


# clang turns one of fib's two recursive calls into a loop with a call in it, whose query is expensive: on
# x86-64 it runs out of its work budget at the default loop bound (8).
LOOP_BOUND = {"fib": 2}
# Random memory sends a tree walk down garbage pointers until the emulator gives up, slowly: fuzz these only.
FUZZED = ("fact", "fib")


def _run(built, target, name, rec, level="-O2", fuzz=30):
    source, func, sig, _, _, callees = CASES[name]
    orig = built(source, target, level)
    sigs = {orig.symbols[n]: s for n, s in callees.items()}
    pair = _pair(orig, func, rec, sig, sigs, list(callees))
    r = pair.prove(loop_bound=LOOP_BOUND.get(name, equiv.DEFAULT_LOOP_BOUND))
    failures = []
    if r.verdict == PROVEN and name in FUZZED:
        report = pair.fuzz(fuzz, seed=f"{orig.arch.name}:{func}")
        if not report.ok:
            failures.append((report.failure, report.scenario))
    return r, [], failures


@pytest.mark.parametrize("target", ELF)
@pytest.mark.parametrize("name", list(CASES))
def test_correct_recursion_is_proven(built, target, name):
    r, _, fuzz_fail = _run(built, target, name, CASES[name][3])
    assert r.verdict in OK, (r.verdict, r.reason)
    assert not fuzz_fail, fuzz_fail


@pytest.mark.parametrize("target", ELF)
@pytest.mark.parametrize("name,twin", BAD, ids=[f"{n}-{t}" for n, t in BAD])
def test_broken_recursion_is_not_proven(built, target, name, twin):
    r, _, _ = _run(built, target, name, CASES[name][4][twin])
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# --------------------------------------------------------------------------- mutual recursion

# The other function of the cycle is an ordinary pinned callee (A4): both versions call the original's.
MUTUAL = H + """
__attribute__((noinline)) int odd_sum(int n);
__attribute__((noinline)) int even_sum(int n) { if (n <= 0) return 7; return (odd_sum(n - 1) * 3) ^ n; }
__attribute__((noinline)) int odd_sum(int n) { if (n <= 0) return 9; return (even_sum(n - 1) * 5) ^ n; }
"""
MUTUAL_DECL = H + "extern int odd_sum(int);\n"
MUTUAL_GOOD = MUTUAL_DECL + "int even_sum(int k) { if (k < 1) return 7; int r = odd_sum(k - 1); return k ^ (3 * r); }"
MUTUAL_BAD = {
    "wrong base case": MUTUAL_GOOD.replace("return 7", "return 9"),
    "wrong argument": MUTUAL_GOOD.replace("odd_sum(k - 1)", "odd_sum(k - 2)"),
}


@pytest.mark.parametrize("target", ELF)
@pytest.mark.parametrize("twin", ["good", *MUTUAL_BAD])
def test_mutual_recursion(target, twin):
    orig = original(MUTUAL, target)
    r, _, fuzz_fail = prove_and_replay(orig, "even_sum", MUTUAL_BAD.get(twin, MUTUAL_GOOD), INT1,
                                       {orig.symbols["odd_sum"]: INT1}, ["odd_sum"], fuzz=30)
    assert (r.verdict in OK) == (twin == "good"), (r.verdict, r.reason)
    assert not fuzz_fail, fuzz_fail


# --------------------------------------------------------------------------- recursion in one version only

SUM = H + "unsigned sum(unsigned n) { if (n == 0) return 0; return n + sum(n - 1); }"
SUM_GOOD = H + "unsigned sum(unsigned n) { unsigned s = 0; while (n) s += n--; return s; }"
SUM_BAD = {
    "wrong base case": H + "unsigned sum(unsigned n) { unsigned s = 1; while (n) s += n--; return s; }",
    "one term short": H + "unsigned sum(unsigned n) { unsigned s = 0; while (n > 1) s += n--; return s; }",
}

# An external call at every level, so the order of side effects is checked too.
COUNT = H + ("extern void emit(int);\n"
             "void count(int n) { if (n <= 0) return; emit(n); count(n - 1); }")
COUNT_GOOD = H + "extern void emit(int);\nvoid count(int n) { for (; n > 0; n--) emit(n); }"
COUNT_BAD = {
    "other order": H + "extern void emit(int);\nvoid count(int n) { for (int i = 1; i <= n; i++) emit(i); }",
    "one level too many": H + "extern void emit(int);\nvoid count(int n) { for (; n >= 0; n--) emit(n); }",
}
EMIT = "\n__attribute__((noinline)) void emit(int v) { static volatile int s; s = v; }\n"


@pytest.mark.parametrize("target", ELF)
def test_divergence_clang_turns_into_a_loop_is_not_accepted(built, target):
    """clang makes this divergence an infinite loop. The original has no loop there, so a bounded claim would
    leave out exactly the inputs the recompiled loop picks out: no claim (equiv's "only the recovered C loops"
    rule, main review 5 F3; before it this was BOUNDED)."""
    r, _, _ = _run(built, target, "fact", H + "int fact(int n) { if (n <= 1) return 1; if (n == 77) "
                   "return fact(n) ^ 5; return (n * fact(n - 1)) ^ 5; }")
    assert r.verdict not in OK, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ELF)
@pytest.mark.parametrize("twin", ["good", *SUM_BAD])
def test_recursion_against_a_loop(built, target, twin):
    """The original built at -O0 keeps the recursive call; the recompile has a loop (here a closed form,
    whose multiplication the solver only manages at a small loop bound)."""
    orig = built(SUM, target, "-O0")
    r = _pair(orig, "sum", SUM_BAD.get(twin, SUM_GOOD), INT1, {}, []).prove(loop_bound=2)
    assert r.verdict == (BOUNDED if twin == "good" else COUNTEREXAMPLE), (r.verdict, r.reason)


@pytest.mark.parametrize("target", ELF)
@pytest.mark.parametrize("twin", ["good", *COUNT_BAD])
def test_tail_recursion_with_side_effects_against_a_loop(target, twin):
    # (without frame pointers: a saved frame pointer of an outer call is a frame address the callee could
    # follow, so the unrolled return address would be unknown after emit)
    orig = original_at(COUNT + EMIT, target, "-O0 -fomit-frame-pointer")
    r, _, _ = prove_and_replay(orig, "count", COUNT_BAD.get(twin, COUNT_GOOD), _sig(0, 4),
                               {orig.symbols["emit"]: _sig(0, 4)}, ["emit"])
    assert r.verdict == (BOUNDED if twin == "good" else COUNTEREXAMPLE), (r.verdict, r.reason)


MIX_LOOP = H + "unsigned mix(unsigned n) { unsigned s = 0; for (unsigned i = 1; i <= n; i++) s = (s * 3) ^ i; return s; }"
MIX_REC = H + "unsigned mix(unsigned n) { if (n == 0) return 0; return (mix(n - 1) * 3) ^ n; }"


@pytest.mark.parametrize("target", ELF)
def test_loop_original_against_a_recursive_rewrite(target):
    """BOUNDED is a claim about the original's trips (loops-redteam F1b). clang's loop runs once for
    n = 0xffffffff (its trip count n + 1 wraps to 0; i <= n never fails there, and a loop with no side effects
    may be assumed to end), where the recursive rewrite recurses n deep: no bound for the original covers what
    the rewrite does, so no claim (it was BOUNDED, leaving those inputs out). A difference is still found."""
    orig = original(MIX_LOOP, target)
    r = _pair(orig, "mix", MIX_REC, INT1, {}, []).prove(loop_bound=2)
    assert r.verdict == UNKNOWN and "loops past the loop bound" in r.reason, (r.verdict, r.reason)
    r = _pair(orig, "mix", MIX_REC.replace("return 0;", "return 1;"), INT1, {}, []).prove(loop_bound=2)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


# --------------------------------------------------------------------------- the side conditions

# Each original depends on something a recursive call doesn't get from its arguments, so "same arguments, same
# result" is false for it: the rule must refuse, even though the recompiled source is the same.
HIDDEN = {
    "its stack address": (H + "uintptr_t f(long n) { volatile char c = 0; if (!n) return (uintptr_t)&c; "
                              "return (f(n - 1) * 3) ^ n; }", S(8, [8])),
    "an argument the prototype omits": (H + "long f(long n, long m) { if (!n) return m; "
                                            "return (f(n - 1, m) * 3) ^ n; }", S(8, [8])),
    "uninitialised stack": (H + "long f(long n) { volatile long x; if (!n) return x; "
                                "return (f(n - 1) * 3) ^ n; }", S(8, [8])),
}


@pytest.mark.parametrize("target", ELF)
@pytest.mark.parametrize("name", list(HIDDEN))
def test_recursion_that_depends_on_hidden_state_is_refused(target, name):
    source, sig = HIDDEN[name]
    r = prove(original(source, target), "f", source, sig)
    assert r.verdict == UNSUPPORTED and "recursive" in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ELF)
def test_pointer_to_a_local_passed_to_itself_is_refused(target):
    source = H + ("void f(long n, long *out) { if (!n) { *out = 1; return; } long t; f(n - 1, &t); "
                  "*out = t * 3; }")
    r = prove(original(source, target), "f", source, S(0, [8, 8]))
    assert r.verdict == UNSUPPORTED and "recursive" in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ELF)
def test_recursion_that_writes_its_callers_frame_is_refused(target):
    """After a recursive call the model keeps the caller's frame; this function doesn't."""
    source = H + ("long f(long n) { if (!n) { ((volatile long *)__builtin_frame_address(0))[64] = 0; return 0; } "
                  "return (f(n - 1) * 3) ^ n; }")
    r = prove(original(source, target), "f", source, S(8, [8]))
    assert r.verdict == UNSUPPORTED and "recursive" in r.reason, (r.verdict, r.reason)


# rd/recursion review F1, after main's A3 change (A3 only for registers the original reads): the original reads
# its second register (a volatile spill: a store's value) without depending on it, so A3 held for it at the top,
# and the recompiled side handed its own recursive call a pointer into the nested frame there.
SPILL = H + ("__attribute__((noinline)) int f(int n, long p) { volatile long sink = p; (void)sink;"
             " if (n <= 0) return 7; return (f(n - 1, p) * 3) ^ n; }")
SPILL_BAD = H + ("int f(int n, char *p) { volatile char here = 0; uintptr_t h = (uintptr_t)&here, q = (uintptr_t)p;"
                 " if (q < h && h - q <= 32768) return 12345;"
                 " if (n <= 0) return 7; return (f(n - 1, (char *)(h - 64)) * 3) ^ n; }")
SPILL_GOOD = H + "int f(int n, long p) { if (n < 1) return 7; int r = f(n - 1, p); return (r * 3) ^ n; }"


@pytest.mark.parametrize("target", ELF)
def test_undeclared_register_gets_no_a3_in_a_recursion_proof(target):
    """Prototype narrower than what the recompiled code reads (equiv.check's API; the pipeline declares p):
    a register the self-call doesn't compare carries no assumption into the recursion (equiv._self_a3)."""
    orig = original(SPILL, target)
    r = prove(orig, "f", SPILL_BAD, INT1)
    assert r.verdict not in OK, (r.verdict, r.reason)
    assert prove(orig, "f", SPILL_BAD, S(4, [4, 8])).verdict not in OK
    for sig in (INT1, S(4, [4, 8])):
        r = prove(orig, "f", SPILL_GOOD, sig)
        assert r.verdict == PROVEN, (sig, r.verdict, r.reason)


def test_recursion_that_clobbers_a_callee_saved_register_is_refused():
    source = H + ("long f(long n) { if (!n) { __asm__ volatile(\"movq $1, %%r15\" :::); return 0; } "
                  "return (f(n - 1) * 3) ^ n; }")
    orig = original(source, "x86_64-elf")
    addr, code = orig.function_bytes("f")
    # The same machine code on both sides: recovered C may not use inline assembly.
    r = equiv.check(orig.arch, equiv.Version(code, addr, "original"),
                    equiv.Version(code, equiv.RECOMPILED_BASE, "copy"), S(8, [8]))
    assert r.verdict == UNSUPPORTED and "callee-saved" in r.reason, (r.verdict, r.reason)


DOWN = H + ("extern void emit(int);\n"
            "int down(int n) { if (n <= 0) return 0; emit(n); return (down(n - 1) * 3) ^ n; }")


@pytest.mark.parametrize("target", ELF)
def test_pipeline_proves_recursion_and_keeps_the_side_conditions(target):
    """The pipeline's path: recursive calls at the declared widths, and the side conditions saved."""
    img = original(DOWN + EMIT, target)
    entry, code = img.function_bytes("down")
    emit = img.symbols["emit"]
    request = ScribeRequest(arch=img.arch.name, entry=entry, decompiled="", disassembly="",
                            callees=(Callee(emit, "emit", "void emit(int)"),), original_name="down")
    result = ScribeResult(name="down", prototype="int down(int n)", c_source=DOWN, globals=[],
                          callees_used=["emit"], notes="")
    options = pipeline.Options(timeout_ms=None, fuzz_proven=2, fuzz_tested=2, max_repairs=0)  # random n recurses deep
    ctx = pipeline.CheckContext(img, build.recompile_base(img), Path(tempfile.mkdtemp(prefix="drdoom-rec-")), options)
    rep = pipeline.FunctionReport(entry, "down", name="down", prototype="int down(int n)")
    c = pipeline.check_candidate(ctx, rep, 0, request, result, code, {emit: S(0, [4])})
    assert c.done and rep.verdict in (pipeline.PROVEN, pipeline.PROVEN_ASSUMING), (rep.verdict, rep.detail)
    side = rep.certificate_extra[".recursion.smt2"]
    assert side.count("\n; side condition ") >= 1 and "check-sat-assuming" not in side
    z3_binary = Path(sys.executable).parent / "z3"
    if z3_binary.exists():
        script = Path(tempfile.mkdtemp(prefix="drdoom-rec-")) / "side.smt2"
        script.write_text(side)
        answers = subprocess.run([str(z3_binary), str(script)], capture_output=True, text=True).stdout.split()
        assert answers and set(answers) == {"unsat"}, answers


def test_recursion_proof_states_its_assumption():
    orig = original(FACT, "x86_64-elf")
    r = prove(orig, "fact", H + FACT_GOOD, INT1)
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any(a.startswith("A15.") for a in r.assumptions)
    assert "A15" in r.smt2 and r.recursion_smt2


def test_same_recursion_at_different_stack_depths_is_not_proven():
    """The attack on a bare "same arguments, same result" rule (spike/review/recursion/naive_rule_unsound.py):
    f(n) = n ? f(n - 1) : its own stack pointer, with a different frame size in each version. They agree at the
    top level and differ on hardware from n = 1 on."""
    def code(frame: int):
        source = ('__asm__(".text; .globl f; .type f, @function; f: test %rdi, %rdi; jnz 1f; mov %rsp, %rax; ret; '
                  f'1: sub ${frame}, %rsp; lea -1(%rdi), %rdi; call f; add ${frame}, %rsp; ret; .size f, . - f");')
        orig = original(source, "x86_64-elf")
        addr, data = orig.function_bytes("f")
        return orig.arch, data, addr

    arch, a, addr = code(8)
    _, b, _ = code(24)
    for other in (b, a):            # against the other frame size, and against itself
        r = equiv.check(arch, equiv.Version(a, addr, "original"), equiv.Version(other, equiv.RECOMPILED_BASE, "copy"),
                        S(8, [8]))
        assert r.verdict == UNSUPPORTED and "stack address" in r.reason, (r.verdict, r.reason)


# Review of the merge with main (x86-64 DF and AL, calls that never return, float results): hand-made code.
from drdoom.arch import X86_64  # noqa: E402

G = 0x200000


def _self_call(c: bytes) -> bytes:
    return c + b"\xe8" + ((0 - (len(c) + 5)) & 0xffffffff).to_bytes(4, "little")


def _check(a: bytes, b: bytes, sig, **kw):
    return equiv.check(X86_64, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), sig, **kw)


def test_recursion_that_returns_with_df_set_is_refused():
    """n == 0 returns with DF set (std); after the nested call the original reads with lodsb, which DF steers."""
    def code(tail: bytes) -> bytes:
        c = bytes.fromhex("4885ff" "7504" "fd" "31c0" "c3" "4883ec08" "48ffcf")
        return _self_call(c) + bytes.fromhex("4883c408") + tail

    a = code(bytes.fromhex("31f6" "ac" "4889f0" "c3"))      # xor esi,esi; lodsb; mov rax,rsi; ret
    b = code(bytes.fromhex("b801000000" "c3"))              # mov eax,1; ret
    r = _check(a, b, S(8, [8]))
    assert r.verdict == UNSUPPORTED and "direction flag" in r.reason, (r.verdict, r.reason)


def test_recursion_that_calls_itself_with_df_set_is_refused():
    """Both versions set DF before calling themselves: the nested call's entry state isn't one A5 covers."""
    def code(base: bytes) -> bytes:
        c = bytes.fromhex("4885ff" "75" + format(len(base), "02x")) + base + bytes.fromhex("4883ec08" "fd" "48ffcf")
        return _self_call(c) + bytes.fromhex("fc" "4883c408" "c3")

    r = _check(code(bytes.fromhex("31f6" "ac" "4889f0" "c3")), code(bytes.fromhex("b801000000" "c3")), S(8, [8]))
    assert r.verdict == UNSUPPORTED and "direction flag" in r.reason, (r.verdict, r.reason)


def test_recursion_whose_calls_get_df_from_an_undeclared_register_is_refused():
    """At depth the original sets DF before calling g when rsi (not declared) is nonzero."""
    def code(pre: bytes) -> bytes:
        c = bytes.fromhex("4883ec08" "4885ff" "7519" "4885f6" "7401" "fd") + b"\x49\xbb" + G.to_bytes(8, "little")
        c += bytes.fromhex("41ffd3" "fc" "4883c408" "c3") + pre + bytes.fromhex("48ffcf")
        return _self_call(c) + bytes.fromhex("4883c408" "c3")

    r = _check(code(bytes.fromhex("9090")), code(bytes.fromhex("31f6")), S(0, [8]), callee_sigs={G: S(0, [])})
    assert r.verdict == UNSUPPORTED and "declared arguments" in r.reason, (r.verdict, r.reason)


def test_recursion_that_passes_its_entry_al_to_an_unknown_callee_is_refused():
    """The original passes its entry AL to g (no signature) at depth, and sets AL before calling itself."""
    def code(set_al: bytes) -> bytes:
        c = bytes.fromhex("4883ec08" "4885ff" "751e" "31f6" "31d2" "31c9" "4531c0" "4531c9")
        c += b"\x49\xbb" + G.to_bytes(8, "little") + bytes.fromhex("41ffd3" "4883c408" "c3")
        return _self_call(c + set_al + bytes.fromhex("48ffcf")) + bytes.fromhex("4883c408" "c3")

    r = _check(code(bytes.fromhex("b001")), code(bytes.fromhex("31c0")), S(0, [8]))     # mov al,1 / xor eax,eax
    assert r.verdict not in OK, (r.verdict, r.reason)


def test_recursion_that_uses_a_float_result_is_proven():
    """A callee's floating-point result is the same in two activations that call it alike (precision)."""
    c = bytes.fromhex("4883ec08" "4885ff" "7517") + b"\x49\xbb" + G.to_bytes(8, "little")
    c += bytes.fromhex("41ffd3" "f2480f2cc0" "4883c408" "c3" "48ffcf")       # cvttsd2si rax, xmm0
    c = _self_call(c) + bytes.fromhex("4883c408" "c3")
    g = S(0, [], has_float=True, float_exact=True, float_ret=((0, 8),))
    r = _check(c, c, S(8, [8]), callee_sigs={G: g})
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ELF)
def test_recursion_with_a_path_to_a_function_that_never_returns(target):
    lib = "int g;\n__attribute__((noinline)) void fail(long x) { g = (int)x; __builtin_trap(); }\n"
    f = "long f(long n) { if (n < 0) fail(n); if (!n) return 0; return f(n - 1) * 3 + 1; }\n"
    orig = original(lib + f, target)
    r = prove(orig, "f", "extern void fail(long);\n" + f, S(8, [8]),
              callee_sigs={orig.symbols["fail"]: S(0, [8])}, pinned_names=["fail"])
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert r.noreturn_facts
