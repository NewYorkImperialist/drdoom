"""Counterexamples the emulator can run (replayable.py).

Each pair is run twice: with the preference switched off (the model as before) and on. Switched off, the
x86-64 counterexample does not replay; switched on it does. The verdict must be the same both times.
"""

from __future__ import annotations

import pytest
import z3

from drdoom import equiv, replayable
from drdoom.symex import Signature

from .helpers import _pair, original

STRUCTS = "struct T { int a, b, c; }; struct S { struct T *t; };\n"

# name: (original, recovered, signature). Every difference is behind a pointer loaded from memory, which
# nothing kept the solver from placing at a non-canonical address.
UNREPLAYED = {
    "field": (STRUCTS + "int f(struct S *s) { return s->t->a; }",
              STRUCTS + "int f(struct S *s) { return s->t->b; }", Signature(4, [8])),
    "guarded": (STRUCTS + "int f(struct S *s) { if (!s || !s->t) return -2; return s->t->c > 0; }",
                STRUCTS + "int f(struct S *s) { if (!s || !s->t) return -2; return s->t->c >= 0; }",
                Signature(4, [8])),
    "chain": ("int f(int ***p) { return ***p; }", "int f(int ***p) { return ***p + 1; }", Signature(4, [8])),
}

# The difference itself needs an address the preference rules out: the counterexample must survive.
NEEDS_BAD_ADDRESS = {
    "upper half": ("int f(int *p) { if ((long)p < 0) return *p; return 0; }",
                   "int f(int *p) { if ((long)p < 0) return *p + 1; return 0; }"),
    "unaligned": ("int f(int *p) { if ((long)p & 1) return *p; return 0; }",
                  "int f(int *p) { if ((long)p & 1) return *p + 1; return 0; }"),
    "near null": ("int f(int *p) { if ((unsigned long)p < 64) return *p; return 0; }",
                  "int f(int *p) { if ((unsigned long)p < 64) return *p + 1; return 0; }"),
}


def _off(monkeypatch):
    monkeypatch.setattr(replayable, "prefer", lambda s, model, *a, **k: model)


@pytest.mark.parametrize("name", UNREPLAYED)
def test_counterexample_now_replays(name, monkeypatch):
    a, b, sig = UNREPLAYED[name]
    pair = _pair(original(a, "x86_64-elf"), "f", b, sig, {}, [])
    new = pair.prove()
    with monkeypatch.context() as m:
        _off(m)
        old = pair.prove()
    assert old.verdict == new.verdict == equiv.COUNTEREXAMPLE
    assert pair.replay(new.counterexample), pair.replay_report(new.counterexample).reason
    if pair.replay(old.counterexample):
        # Which model the solver picks depends on the compiler's code (clang 21 on Linux picks a
        # canonical pointer here); the pair then shows nothing about the old model, but the new one
        # replayed above, which is what matters.
        pytest.skip("the old model's counterexample happened to replay with this compiler")


@pytest.mark.parametrize("name", NEEDS_BAD_ADDRESS)
def test_counterexample_survives_an_unwanted_address(name):
    a, b = NEEDS_BAD_ADDRESS[name]
    pair = _pair(original(a, "x86_64-elf"), "f", b, Signature(4, [8]), {}, [])
    res = pair.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE
    p = res.counterexample.regs["RDI"]
    assert {"upper half": p >> 63 == 1, "unaligned": p & 1 == 1, "near null": p < 64}[name], hex(p)


def test_no_budget_keeps_the_model(monkeypatch):
    """A preference that runs out of work changes nothing: prefer hands back the very model it was given.
    (Two separate proofs can't be compared model for model: z3 may pick a different model each time.)"""
    a, b, sig = UNREPLAYED["field"]
    pair = _pair(original(a, "x86_64-elf"), "f", b, sig, {}, [])
    real, calls = replayable.prefer, []

    def watched(s, model, *args, **kw):
        out = real(s, model, *args, **kw)
        calls.append(out is model)
        return out

    monkeypatch.setattr(replayable, "prefer", watched)
    monkeypatch.setattr(replayable, "TOTAL_RLIMIT", 0)
    new = pair.prove()
    assert new.verdict == equiv.COUNTEREXAMPLE and calls and all(calls)


def test_a_free_memory_probe_is_kept_low():
    """The address the query compares memory at is free when the difference is elsewhere, and its byte is pinned
    in the counterexample: above 2^52 the x86-64 replay is inconclusive (patchdiff's cJSON_SetValuestring, some
    runs). prefer moves it below 2^47, unless the difference is only there."""
    probe, sp0 = z3.BitVec("probe_mem", 64), z3.BitVec("sp0", 64)
    s = z3.Solver()
    s.add(sp0 == 0x7000_0000)
    assert s.check(probe == 1 << 61) == z3.sat
    best = replayable.prefer(s, s.model(), [], sp0, [], [], probes=[probe])
    assert best.eval(probe, model_completion=True).as_long() < replayable.LOW
    s.add(z3.UGE(probe, 1 << 61))
    assert s.check() == z3.sat
    best = replayable.prefer(s, s.model(), [], sp0, [], [], probes=[probe])
    assert best.eval(probe, model_completion=True).as_long() >= 1 << 61


def test_the_prover_hands_its_memory_probes_to_prefer(monkeypatch):
    a, b, sig = UNREPLAYED["field"]
    pair = _pair(original(a, "x86_64-elf"), "f", b, sig, {}, [])
    real, seen = replayable.prefer, []

    def watched(*args):
        out = real(*args)
        seen.extend((str(p), out.eval(p, model_completion=True).as_long()) for p in args[-1])
        return out

    monkeypatch.setattr(replayable, "prefer", watched)
    res = pair.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE
    assert [n for n, _ in seen] == ["probe_mem"] and seen[0][1] < replayable.LOW, seen
    assert all(x < 1 << 52 for x in res.counterexample.mem)


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_verdict_and_pointers(target):
    """On both architectures: same verdict, and the pointer argument and the pointer it leads to are ordinary."""
    a, b, sig = UNREPLAYED["field"]
    pair = _pair(original(a, target), "f", b, sig, {}, [])
    res = pair.prove()
    cx = res.counterexample
    assert res.verdict == equiv.COUNTEREXAMPLE
    s = cx.regs["RDI" if target == "x86_64-elf" else "x0"]
    t = int.from_bytes(bytes(cx.mem[s + i] for i in range(8)), "little")
    for p in (s, t):
        assert 0x10000 <= p < 1 << 47 and p % 4 == 0, (hex(s), hex(t))
    assert pair.replay(cx)
