"""Random testing of recursive functions when one version returns and the other recurses on
(spike/patches/burn/batch2-seams-review.md F1).

A run that a recursive version doesn't finish in its small step budget is dropped as "too deep" only when
neither version returned. When the other one returned, the recursive one is rerun with a larger budget and,
if it still doesn't return, the run is a difference: on hardware it recurses until the stack overflows.
"""

from __future__ import annotations

import pytest

from drdoom import verify
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

ELF = ["x86_64-elf", "aarch64-elf"]
SIG = S(16, [8])
T = "struct r { long a, b; };\n"
# A struct result over 8 bytes: the prover refuses this recursion (UNSUPPORTED), so random testing decides.
HALVE = T + ("struct r f(long n) { struct r x; if (n <= 0) { x.a = 3; x.b = n; return x; } "
             "x = f(n >> 1); x.a = (x.a * 3) ^ n; return x; }")
# Wrong for n < 0: n >> 1 sticks at -1, so it recurses forever where the original returns at once.
HALVE_FOREVER = HALVE.replace("n <= 0", "n == 0")
HALVE_GOOD = HALVE.replace("n <= 0", "n < 1")
# Random n recurses far deeper than the emulator runs it, in both versions.
COUNT = T + ("struct r f(long n) { struct r x; if (n <= 0) { x.a = 3; x.b = n; return x; } "
             "x = f(n - 1); x.a = (x.a * 3) ^ n; return x; }")
COUNT_GOOD = COUNT.replace("n <= 0", "n < 1")


@pytest.mark.parametrize("target", ELF)
def test_recursion_without_end_where_the_original_returns_is_a_difference(target):
    pair = _pair(original(HALVE, target), "f", HALVE_FOREVER, SIG, {}, [])
    assert pair.recursive == (True, True)
    rep = pair.fuzz(200, seed="deep")
    assert not rep.ok and not rep.enough
    assert any("did not return" in f or "calls" in f for f in rep.failure), rep.failure
    assert verify.LIMIT_RECURSION not in rep.inconclusive


@pytest.mark.parametrize("target", ELF)
def test_correct_recursion_is_still_tested(target):
    pair = _pair(original(HALVE, target), "f", HALVE_GOOD, SIG, {}, [])
    rep = pair.fuzz(200, seed="deep")
    assert rep.ok and rep.enough, rep.failure


@pytest.mark.parametrize("target", ELF)
def test_runs_neither_version_finishes_are_dropped_and_counted(target):
    pair = _pair(original(COUNT, target), "f", COUNT_GOOD, SIG, {}, [])
    rep = pair.fuzz(200, seed="deep")
    assert rep.ok, rep.failure
    assert rep.inconclusive.get(verify.LIMIT_RECURSION, 0) > 0
    assert rep.conclusive + sum(rep.inconclusive.values()) == rep.runs
