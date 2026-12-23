"""Solver work budgets: every check is limited by z3 resource units (rlimit), not by wall-clock time.

A wall-clock limit makes the verdict depend on how busy the machine is (spike/rd18/PROVER-SPEED.md: x86
copy_bytes came out UNKNOWN under load). With work budgets the same proof gets the same answer on a busy and
an idle machine; a wall clock is kept only as a far-off backstop, and when it fires the reason says so.
"""

import pytest
import z3

from drdoom import equiv, symex
from drdoom.arch import X86_64
from drdoom.equiv import BOUNDED, COUNTEREXAMPLE, PROVEN, UNKNOWN
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

# x86-64: lea eax, [rdi+rdi]; ret   vs   add edi, edi; mov eax, edi; ret
DOUBLE_A = bytes.fromhex("8d043f" "c3")
DOUBLE_B = bytes.fromhex("01ff" "89f8" "c3")
# add edi, 1; mov eax, edi; ret  (differs)
PLUS1 = bytes.fromhex("83c701" "89f8" "c3")


def _check(a: bytes, b: bytes, **kw) -> equiv.Result:
    return equiv.check(X86_64, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), S(4, [4]), **kw)


class _Recorder:
    """Wraps z3.Solver.set/check: at every check, the rlimit and timeout that solver was given."""

    def __init__(self, monkeypatch):
        self.params: dict[int, dict] = {}
        self.checks: list[tuple[str, dict]] = []
        real_set, real_check = z3.Solver.set, z3.Solver.check
        rec = self

        def set_(s, *args, **kw):
            d = rec.params.setdefault(id(s), {})
            if len(args) == 2:
                d[args[0]] = args[1]
            d.update(kw)
            return real_set(s, *args, **kw)

        def check(s, *a):
            import sys
            f = sys._getframe(1)
            names = []
            while f is not None and len(names) < 4:
                names.append(f.f_code.co_name)
                f = f.f_back
            rec.checks.append(("/".join(names), dict(rec.params.get(id(s), {}))))
            return real_check(s, *a)

        monkeypatch.setattr(z3.Solver, "set", set_)
        monkeypatch.setattr(z3.Solver, "check", check)

    def assert_all_budgeted(self):
        assert self.checks
        for who, p in self.checks:
            assert p.get("rlimit", 0) > 0, f"check without a work budget: {who} {p}"
            assert p.get("timeout", equiv.BACKSTOP_MS) >= equiv.BACKSTOP_MS, f"short wall clock: {who} {p}"


def test_final_query_has_a_work_budget():
    assert _check(DOUBLE_A, DOUBLE_B).verdict == PROVEN
    r = _check(DOUBLE_A, DOUBLE_B, rlimit=1)
    assert r.verdict == UNKNOWN, r.verdict
    assert "work budget" in r.reason and "1 " in r.reason, r.reason


def test_budget_and_version_are_in_the_certificate():
    r = _check(DOUBLE_A, DOUBLE_B)
    assert f"z3 {z3.get_version_string()}" in r.smt2
    assert f"{equiv.MAIN_RLIMIT:,} rlimit units" in r.smt2


def test_wall_clock_backstop_is_its_own_reason(monkeypatch):
    """If the far-off wall clock ever fires, the reason says the answer depends on load: not a plain UNKNOWN."""
    monkeypatch.setattr(z3.Solver, "check", lambda s, *a: z3.unknown)
    monkeypatch.setattr(z3.Solver, "reason_unknown", lambda s: "timeout")
    r = _check(DOUBLE_A, DOUBLE_B)
    assert r.verdict == UNKNOWN
    assert "backstop" in r.reason and "not reproducible" in r.reason, r.reason
    assert r.backstop


def test_every_check_of_a_loop_proof_is_budgeted(monkeypatch):
    """Feasibility checks, the cut check, the final query and lemma re-checks: rlimit set, no short timeout."""
    orig = original("#include <stddef.h>\nsize_t str_len(const char *s) { size_t n = 0; while (s[n]) n++; "
                    "return n; }\n", "x86_64-elf")
    pair = _pair(orig, "str_len", "#include <stddef.h>\nsize_t str_len(const char *s) { const char *p = s; "
                 "while (*p) p++; return (size_t)(p - s); }", S(8, [8]), {}, [])
    rec = _Recorder(monkeypatch)
    r = pair.prove()
    assert r.verdict == BOUNDED, (r.verdict, r.reason)
    kinds = " ".join(w for w, _ in rec.checks)
    assert "_feasible/_cbranch" in kinds and "_feasible/_check" in kinds and "_check/check/prove" in kinds, kinds
    if r.lemmas_smt2:
        equiv.check_lemmas(r.lemmas_smt2)
    rec.assert_all_budgeted()


def test_counterexample_and_jump_table_checks_are_budgeted(monkeypatch):
    rec = _Recorder(monkeypatch)
    assert _check(DOUBLE_A, PLUS1).verdict == COUNTEREXAMPLE
    assert any("_friendly_model" in w for w, _ in rec.checks)
    sw = """int f(unsigned x, int a) { switch (x) {
     case 0: return a + 1; case 1: return a * 3; case 2: return a - 7; case 3: return a ^ 5;
     case 4: return a << 2; case 5: return a >> 1; case 6: return ~a; case 7: return a * a;
     default: return 0; } }
    """
    orig = original(sw, "x86_64-elf")
    r = _pair(orig, "f", sw, S(4, [4, 4]), {}, []).prove()
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert any("_indirect" in w for w, _ in rec.checks)
    rec.assert_all_budgeted()


def test_legacy_timeout_argument_still_works():
    """Callers that pass timeout_ms (pipeline Options, spike scripts) keep working: it is the backstop now."""
    assert _check(DOUBLE_A, DOUBLE_B, timeout_ms=60000).verdict == PROVEN


@pytest.mark.parametrize("budget", [symex.FEASIBLE_RLIMIT, symex.ENUM_RLIMIT, equiv.MAIN_RLIMIT,
                                    equiv.CUT_RLIMIT, equiv.FRIENDLY_RLIMIT, equiv.LEMMA_RLIMIT])
def test_budgets_fit_z3s_unsigned_parameter(budget):
    assert 0 < budget < 2**32

