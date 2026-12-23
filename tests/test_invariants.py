"""Unbounded loop proofs (src/drdoom/invariants.py): Houdini-style relational loop invariants.

Positive: the six loop pairs that `equiv.check` only proves BOUNDED reach PROVEN, the certificate re-checks,
and the proof survives concrete fuzzing. Negative: wrong recoveries are never PROVEN (also one whose bug sits
past the loop bound), vectorised originals report "no invariant found" cleanly, and a solver that answers
`unknown` can only make a search fail, never succeed. x86-64 ELF is what is measured; one AArch64 ELF case
checks that the module is not x86-specific.
"""

from __future__ import annotations

from pathlib import Path

import pytest
import z3

from drdoom import binfmt, equiv, invariants
from drdoom.symex import Signature as S
from drdoom.symex import State, Unsupported
from tests.helpers import _pair, original

ROOT = Path(__file__).parent.parent
TARGET = (ROOT / "spike" / "target.c").read_text()
LOOPS = (ROOT / "spike" / "rd9" / "loops.c").read_text()
H = "#include <stdint.h>\n#include <stddef.h>\n"
NOUNROLL = "\n#pragma clang loop unroll(disable)\n"

STR_LEN = "size_t str_len(const char *s) { const char *p = s; while (*p) p++; return (size_t)(p - s); }"
CHECKSUM = ("uint32_t checksum(const uint8_t *p, unsigned n) { uint32_t h = 0; "
            "for (unsigned i = 0; i != n; ++i) h = (h << 5) - h + p[i]; return h; }")

# name: (original source, function, recovered C, signature)
GOOD = {
    "str_len": (TARGET, "str_len", STR_LEN, S(8, [8])),
    "p_strlen": (LOOPS, "p_strlen",
                 "size_t p_strlen(const char *s) { size_t n = 0; while (s[n] != 0) n++; return n; }", S(8, [8])),
    "collatz": (LOOPS, "collatz",
                "unsigned collatz(uint32_t x) { unsigned n = 0; for (; x != 1; n++) { if (x % 2) x = x * 3 + 1; "
                "else x >>= 1; } return n; }", S(4, [4])),
    "gcd": (LOOPS, "gcd",
            "unsigned gcd(unsigned a, unsigned b) { for (;;) { if (!b) return a; a %= b; if (!a) return b; "
            "b %= a; } }", S(4, [4, 4])),
    "str_eq": (LOOPS, "str_eq",
               "int str_eq(const char *a, const char *b) { size_t i = 0; for (; a[i] != 0; i++) if (a[i] != b[i]) "
               "return 0; return b[i] == 0; }", S(4, [8, 8])),
    "checksum": (TARGET, "checksum", CHECKSUM, S(4, [8, 4])),
}

# Wrong recoveries: each differs from its original on some input.
BAD = {
    "str_len:bad": (TARGET, "str_len",
                    "size_t str_len(const char *s) { const char *p = s; while (*p && *p != '\\n') p++; "
                    "return (size_t)(p - s); }", S(8, [8])),
    "checksum:bad": (TARGET, "checksum",
                     "uint32_t checksum(const uint8_t *p, unsigned n) { uint32_t h = 0; "
                     "for (unsigned i = 0; i != n; ++i) h = h * 33 + p[i]; return h; }", S(4, [8, 4])),
    "copy_bytes:bad": (TARGET, "copy_bytes",
                       "void copy_bytes(uint8_t *d, const uint8_t *s, unsigned n) { "
                       "for (unsigned i = 0; i + 1 < n; i++) d[i] = s[i]; }", S(0, [8, 8, 4])),
    # The bug sits at iteration 1000: BOUNDED(8) accepts it, an unbounded proof must not.
    "checksum:bad-past-bound": (TARGET, "checksum",
                                "uint32_t checksum(const uint8_t *p, unsigned n) { uint32_t h = 0; "
                                "for (unsigned i = 0; i != n; ++i) { h = (h << 5) - h + p[i]; if (i == 1000) h ^= 1; } "
                                "return h; }", S(4, [8, 4])),
    # Mutants of the proven pairs (one operator changed).
    "collatz:bad": (LOOPS, "collatz",
                    "unsigned collatz(uint32_t x) { unsigned n = 0; for (; x != 1; n++) { if (x % 2) x = x * 3 + 3; "
                    "else x >>= 1; } return n; }", S(4, [4])),
    "str_eq:bad": (LOOPS, "str_eq",
                   "int str_eq(const char *a, const char *b) { size_t i = 0; for (; a[i] != 0; i++) if (a[i] != b[i]) "
                   "return 0; return 1; }", S(4, [8, 8])),
    "gcd:bad": (LOOPS, "gcd",
                "unsigned gcd(unsigned a, unsigned b) { for (;;) { if (!b) return a; a %= b; if (!a) return b + 1; "
                "b %= a; } }", S(4, [4, 4])),
}

# Vectorised originals (SSE, 16 bytes per trip) against a scalar recovery, and loops that store to pointers:
# no invariant is found, and the search says so without a proof.
VECTOR = {
    "copy_bytes": (TARGET, "copy_bytes",
                   "void copy_bytes(uint8_t *d, const uint8_t *s, unsigned n) { while (n--) *d++ = *s++; }",
                   S(0, [8, 8, 4])),
    "copy_words": (LOOPS, "copy_words",
                   "void copy_words(uint32_t *d, const uint32_t *s, unsigned n) { while (n) { *d++ = *s++; n--; } }",
                   S(0, [8, 8, 4])),
    "sum_u32": (LOOPS, "sum_u32",
                "uint32_t sum_u32(const uint32_t *p, unsigned n) { uint32_t s = 0; const uint32_t *e = p + n; "
                "while (p != e) s += *p++; return s; }", S(4, [8, 4])),
    "xor_all": (LOOPS, "xor_all",
                "uint8_t xor_all(const uint8_t *p, unsigned n) { uint8_t x = 0; while (n--) x ^= *p++; return x; }",
                S(1, [8, 4])),
    "count_byte": (LOOPS, "count_byte",
                   "unsigned count_byte(const uint8_t *p, unsigned n, uint8_t c) { unsigned k = 0; "
                   "for (unsigned i = 0; i != n; i++) if (p[i] == c) k++; return k; }", S(4, [8, 4, 1])),
    "add_k": (LOOPS, "add_k",
              "void add_k(uint32_t *p, unsigned n, uint32_t k) { uint32_t *e = p + n; for (; p != e; p++) "
              "*p = *p + k; }", S(0, [8, 4, 4])),
    "max_i32": (LOOPS, "max_i32",
                "int max_i32(const int *p, unsigned n) { int m = -2147483647 - 1; "
                "for (unsigned i = 0; i != n; i++) m = p[i] > m ? p[i] : m; return m; }", S(4, [8, 4])),
}


_pairs: dict = {}
_runs: dict = {}


def pair_of(key: str, spec, target: str = "x86_64-elf"):
    if (key, target) not in _pairs:
        orig_c, func, rec, sig = spec
        _pairs[key, target] = _pair(original(orig_c, target), func, H + rec, sig, {}, [])
    return _pairs[key, target]


def versions(p):
    return (equiv.Version(p.code, p.entry, f"original {p.name}"),
            equiv.Version(p.rec.code, p.rec.base, f"recovered {p.name}"))


def rodata_of(p):
    return binfmt.merged_rodata(p.original, p.rec.image)


def search(key: str, spec, budget_s: float, target: str = "x86_64-elf") -> invariants.Outcome:
    """find_invariant once per case and target (the report), shared by the tests below."""
    if (key, target) not in _runs:
        p = pair_of(key, spec, target)
        a, b = versions(p)
        _runs[key, target] = invariants.find_invariant(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000,
                                                       p.readonly, budget_s)
    return _runs[key, target]


# --------------------------------------------------------------------------- the six that now prove

@pytest.mark.parametrize("name", list(GOOD))
def test_loop_pair_is_proven_unbounded(name):
    o = search(name, GOOD[name], budget_s=240)
    assert o.verdict == invariants.PROVEN, (o.verdict, o.reason)
    kinds = {v.kind.split(" ")[0] for v in o.vcs}
    assert {"initiation", "consecution", "exit", "alignment"} <= kinds, kinds
    assert all(v.result == "unsat" for v in o.vcs), [(v.kind, v.result) for v in o.vcs if v.result != "unsat"]

    # The public entry point turns the same search into an equiv.Result.
    p = pair_of(name, GOOD[name])
    res = invariants.result_of(p.arch, *versions(p), o)
    assert res.verdict == equiv.PROVEN and res.bound is None
    assert "every number of iterations" in res.reason
    assert res.smt2 and "initiation" in res.smt2 and "consecution" in res.smt2 and "; VC " in res.smt2
    assert res.original_smt2 and res.lemmas_smt2
    assert any("loop head" in a or "Loop proof" in a for a in res.assumptions)
    assert set(invariants.EXTRA_ASSUMPTIONS) <= set(res.assumptions)

    # A PROVEN must survive concrete execution of both versions (a difference would be a prover bug).
    rep = p.fuzz(100, seed=f"invariants:{name}")
    assert rep.ok, (rep.failing_run, rep.failure)
    assert rep.conclusive > 10


@pytest.mark.parametrize("name", ["str_len", "p_strlen", "collatz"])
def test_certificate_rechecks_with_a_fresh_solver(name):
    p = pair_of(name, GOOD[name])
    res = invariants.result_of(p.arch, *versions(p), search(name, GOOD[name], budget_s=240))
    n, bad = invariants.check_certificate(res.smt2)
    assert n == res.smt2.count("; VC ") and n >= 4 and not bad, bad
    # The queries before normalisation are unsat too, and every normaliser rewrite has a checked lemma.
    n0, bad0 = invariants.check_certificate(res.original_smt2, timeout_ms=120000)
    assert n0 == n and not bad0, bad0
    if name == "str_len":
        nl, badl = equiv.check_lemmas(res.lemmas_smt2, timeout_ms=20000)
        assert nl and not badl, badl


def test_public_entry_point_returns_a_proven_result():
    p = pair_of("str_len", GOOD["str_len"])
    a, b = versions(p)
    res = invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000, readonly=p.readonly,
                                 budget_s=60)
    assert res is not None and res.verdict == equiv.PROVEN and res.bound is None
    # equiv.check on the same pair is BOUNDED: this is the upgrade the module exists for
    base = p.prove()
    assert base.verdict == equiv.BOUNDED


def test_aarch64_elf_pair_is_proven_unbounded():
    """Not Mach-O (which needs macOS), but the same A64 code: the module does not depend on x86 specifics."""
    p = pair_of("str_len", GOOD["str_len"], "aarch64-elf")
    a, b = versions(p)
    res = invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000, readonly=p.readonly,
                                 budget_s=120)
    assert res is not None and res.verdict == equiv.PROVEN
    assert p.fuzz(50, seed="invariants:a64").ok


# --------------------------------------------------------------------------- never PROVEN

@pytest.mark.parametrize("name", list(BAD))
def test_wrong_recovery_is_never_proven(name):
    o = search(name, BAD[name], budget_s=25)
    assert o.verdict != invariants.PROVEN, o.reason
    assert o.reason
    if name in ("str_len:bad", "checksum:bad-past-bound"):       # the public entry point, too
        p = pair_of(name, BAD[name])
        a, b = versions(p)
        assert invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000,
                                      readonly=p.readonly, budget_s=8) is None


@pytest.mark.parametrize("name", list(VECTOR))
def test_vectorised_or_storing_loops_report_no_invariant(name):
    o = search(name, VECTOR[name], budget_s=12)
    assert o.verdict in (invariants.UNSUPPORTED, invariants.FAILED), (o.verdict, o.reason)
    assert o.reason
    if name in ("copy_bytes", "sum_u32"):                        # the public entry point, too
        p = pair_of(name, VECTOR[name])
        a, b = versions(p)
        assert invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000,
                                      readonly=p.readonly, budget_s=8) is None


def test_loop_free_pair_is_not_this_modules_business():
    orig = original(H + "int add1(int x) { return x + 1; }", "x86_64-elf")
    p = _pair(orig, "add1", H + "int add1(int x) { return 1 + x; }", S(4, [4]), {}, [])
    a, b = versions(p)
    o = invariants.find_invariant(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000, p.readonly, 30)
    assert o.verdict == invariants.NOLOOP
    assert invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p)) is None


def test_float_signature_is_refused():
    p = pair_of("str_len", GOOD["str_len"])
    a, b = versions(p)
    o = invariants.find_invariant(p.arch, a, b, S(8, [8], has_float=True), {}, rodata_of(p))
    assert o.verdict == invariants.UNSUPPORTED


# --------------------------------------------------------------------------- soundness of the machinery

def test_solver_unknown_never_yields_a_proof(monkeypatch):
    """Every query answered `unknown`: nothing survives, nothing is proven. And unknown only in the final
    checks (after the candidates were found): the search must fail there, not accept."""
    p = pair_of("str_len", GOOD["str_len"])
    a, b = versions(p)
    real = invariants.solve
    clean = search("str_len", GOOD["str_len"], budget_s=240)
    assert clean.verdict == invariants.PROVEN and clean.houdini_queries > 0

    def run(unknown_from: int):
        calls = {"n": 0}

        def fake(fs, stats, timeout_ms, diff_norm=True):
            calls["n"] += 1
            if calls["n"] > unknown_from:
                stats.queries += 1
                stats.unknown += 1
                s = z3.Solver()
                s.add(*fs)
                return z3.unknown, None, s, None
            return real(fs, stats, timeout_ms, diff_norm)
        monkeypatch.setattr(invariants, "solve", fake)
        try:
            return invariants.find_invariant(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000, p.readonly,
                                             60, lemmas=False)
        finally:
            monkeypatch.setattr(invariants, "solve", real)

    everything = run(0)
    assert everything.verdict in (invariants.FAILED, invariants.UNSUPPORTED), everything.verdict
    assert not any(v.result == "unsat" for v in everything.vcs)
    only_final = run(clean.houdini_queries)
    assert only_final.verdict != invariants.PROVEN, (only_final.verdict, only_final.reason)
    ratios, verdict, reason = only_final.attempts[0]          # the first attempt: candidates found, final checks unknown
    assert verdict == invariants.FAILED and "unknown" in reason, (verdict, reason)


def test_extra_candidates_are_only_ever_dropped():
    """An untrusted source of candidates (an LLM, later) can add facts; false ones are dropped by Houdini, and
    true-looking ones cannot make a wrong pair provable."""
    def liar(node, eng):
        return [invariants.fact("A.RAX == 12345", lambda v: v.A("RAX") == 12345, "llm"),
                invariants.fact("B.RDI == 0", lambda v: v.B("RDI") == 0, "llm"),
                invariants.fact("true", lambda v: z3.BoolVal(True), "llm")]
    p = pair_of("str_len", GOOD["str_len"])
    a, b = versions(p)
    res = invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000, readonly=p.readonly,
                                 budget_s=60, extra=liar)
    assert res is not None and res.verdict == equiv.PROVEN
    assert "12345" not in res.smt2.split("(set-logic")[0].split("; invariant at")[-1]
    pb = pair_of("str_len:bad", BAD["str_len:bad"])
    a, b = versions(pb)
    assert invariants.prove_loops(pb.arch, a, b, pb.sig, pb.callee_sigs, rodata_of(pb), 30000,
                                  readonly=pb.readonly, budget_s=20, extra=liar) is None


def _engine(key="str_len", spec=None):
    p = pair_of(key, spec or GOOD[key])
    a, b = versions(p)
    return p, invariants.Engine(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), p.readonly)


def _state(eng: invariants.Engine, **kw) -> State:
    st = State({}, {}, invariants.Memory(eng.inputs), eng.fA.prog.base, 0, [], [], [], {})
    for k, v in kw.items():
        setattr(st, k, v)
    return st


def test_guards_refuse_what_the_havoc_cannot_carry():
    """Paths that reach a loop head are replaced by havoced states, so a call, a possible read-only store or a
    stack-frame pointer on such a path would be forgotten: the search is refused instead."""
    p, eng = _engine()
    ex = eng.seg("A", eng.fA.prog.base, 1, eng.assume)
    invariants._prepare_run(ex)
    rax = eng.regs["RAX"]
    sp0 = eng.inputs.sp0
    eng.check_arrivals(ex, [_state(eng)], "plain")                       # nothing special: fine
    with pytest.raises(Unsupported, match="call"):
        eng.check_arrivals(ex, [_state(eng, events=[object()])], "x")
    with pytest.raises(Unsupported, match="read-only"):
        eng.check_arrivals(ex, [_state(eng, ro_faults=[(z3.BoolVal(True), 0)])], "x")
    with pytest.raises(Unsupported, match="register"):                   # lea rax, [rsp + 16]
        st = _state(eng)
        st.regs[rax.offset] = z3.Extract(7, 0, sp0 + 16)
        eng.check_arrivals(ex, [st], "x")
    with pytest.raises(Unsupported, match="memory"):                     # mov [rdi], rsp-derived value
        st = _state(eng)
        st.mem = st.mem.store(z3.BitVec("some_ptr", 64), sp0 - 24, 8)
        eng.check_arrivals(ex, [st], "x")
    st = _state(eng)                                                      # the stack pointer itself is fine
    sp = eng.regs[eng.arch.sp]
    for i in range(sp.size):
        st.regs[sp.offset + i] = z3.Extract(8 * i + 7, 8 * i, sp0 - 8)
    eng.check_arrivals(ex, [st], "sp")


def test_stack_pointer_must_be_pinned_by_the_invariant():
    """The executor takes a value that is not computed from the entry stack pointer to be outside the frame.
    A havoced stack pointer with no candidate tying it to the entry one would make that vacuous: refused."""
    p, eng = _engine()
    node = invariants.Node(eng.fA.cuts[0], eng.fB.cuts[0], 1, 1, (0, 0))
    with pytest.raises(Unsupported, match="stack pointer"):
        eng.havoc_state(node, [])                                        # no candidates alive at all
    eng.havoc_state(node, [], proof=False)                               # analysis-only states are exempt


def test_a_call_before_the_loop_is_refused_not_ignored():
    src = H + ("__attribute__((noinline)) void sink(const char *s) { __asm__ volatile(\"\" :: \"r\"(s) : \"memory\"); }\n"
               "size_t f(const char *s) { sink(s); size_t n = 0; while (s[n]) n++; return n; }")
    orig = original(src, "x86_64-elf")
    sink = orig.symbols["sink"]
    rec = ("void sink(const char *s);\nsize_t f(const char *s) { sink(s); const char *p = s; while (*p) p++; "
           "return (size_t)(p - s); }")
    p = _pair(orig, "f", H + rec, S(8, [8]), {sink: S(0, [8])}, ["sink"])
    a, b = versions(p)
    o = invariants.find_invariant(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000, p.readonly, 30)
    assert o.verdict == invariants.UNSUPPORTED and "call" in o.reason, (o.verdict, o.reason)
    assert invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000,
                                  readonly=p.readonly, budget_s=10) is None


def test_internal_errors_are_a_failed_search_not_a_proof(monkeypatch):
    p = pair_of("str_len", GOOD["str_len"])
    a, b = versions(p)

    def boom(*args, **kw):
        raise KeyError("engine bug")
    monkeypatch.setattr(invariants.Engine, "tier0_cands", boom)
    o = invariants.find_invariant(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), 30000, p.readonly, 20)
    assert o.verdict == invariants.FAILED and "internal error" in o.reason
    assert invariants.prove_loops(p.arch, a, b, p.sig, p.callee_sigs, rodata_of(p), budget_s=20) is None
