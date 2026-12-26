"""Coverage gap G14: when the strict pass of prove_u3 and its retry under the declared types both end in a
COUNTEREXAMPLE, the one shown must replay. The retry's used to replace the strict pass's even when only the
strict pass's inputs showed a difference on the emulator."""

from __future__ import annotations

from types import SimpleNamespace

import pytest

from drdoom import equiv, pipeline
from drdoom.symex import Signature as S

STRICT, DECLARED = S(8, [8]), S(4, [8])


def _run(monkeypatch, replays: dict[str, bool]):
    """prove_u3 with a stand-in Pair: the strict pass's counterexample "A", the declared-type pass's "B" (both
    differing in the return value); replays: which of them shows a difference when run under the declared
    types."""
    seen = []

    class FakePair:
        def __init__(self, image, entry, code, rec, sig, callees, name, listed=None):
            self.sig = sig

        def prove(self, *a):
            cx = "A" if self.sig is STRICT else "B"
            return equiv.Result(equiv.COUNTEREXAMPLE, "return value", counterexample=cx)

        def replay_report(self, cx):
            seen.append((self.sig is STRICT, cx))
            return SimpleNamespace(diffs=["return value differs"] if replays[cx] else [])

    monkeypatch.setattr(pipeline.verify, "Pair", FakePair)
    plan = SimpleNamespace(sig=DECLARED, strict_sig=STRICT, callees={}, strict_callees={}, narrow={}, nargs={},
                           fnarrow={}, narrow_ret={}, site=None)
    ctx = SimpleNamespace(options=SimpleNamespace(timeout_ms=1, loop_bound=1), image=None, listed=None)
    proof = pipeline.prove_u3(ctx, SimpleNamespace(entry=0x1000), b"", None, plan, "f")
    return proof, seen


def test_the_strict_pass_counterexample_is_kept_when_only_it_replays(monkeypatch):
    proof, seen = _run(monkeypatch, {"A": True, "B": False})
    assert proof.res.counterexample == "A" and proof.pair.sig is DECLARED, (proof.res, seen)
    assert proof.full is not None and proof.full.counterexample == "A"


@pytest.mark.parametrize("a_replays", [True, False])
def test_the_declared_type_counterexample_is_kept_when_it_replays(monkeypatch, a_replays):
    """Guard: the retry's counterexample stays when it replays (it differs where the declared types count), and
    when neither replays (nothing better to show)."""
    proof, _ = _run(monkeypatch, {"A": a_replays, "B": True})
    assert proof.res.counterexample == "B" and proof.pair.sig is DECLARED
    proof, _ = _run(monkeypatch, {"A": False, "B": False})
    assert proof.res.counterexample == "B" and proof.res.verdict == equiv.COUNTEREXAMPLE
