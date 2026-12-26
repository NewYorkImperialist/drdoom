"""Coverage gap G9: prove_u3's label named every callee with narrow argument types ("argument types of adler32,
crc32, tr_init") when the proof needed the declared types of only one of them. After the category minimization,
each of up to ARGS_MINIMIZE callees is tried at full width on its own; one the proof holds without is left out of
the label and the certificate header. Guard: a callee whose declared types the proof does need stays named."""

from __future__ import annotations

from types import SimpleNamespace

from drdoom import equiv, pipeline
from drdoom.arch import X86_64
from drdoom.symex import Signature as S

STRICT, DECLARED = S(8, [8]), S(8, [8])
NARROW, WIDE = S(0, [4]), S(0, [8])
CALLEES = (0x10, 0x20, 0x30)


def _run(monkeypatch, needs: set[int]):
    """prove_u3 with a stand-in Pair: the proof differs ("call 0 argument 0") whenever a callee in `needs` gets
    its full-width (strict) signature, and holds otherwise."""
    tries = []

    class FakePair:
        def __init__(self, image, entry, code, rec, sig, callees, name, listed=None):
            self.callees = callees

        def prove(self, *a):
            wide = {c for c, s in self.callees.items() if s.arg_bytes == WIDE.arg_bytes}
            tries.append(wide)
            if wide & needs:
                return equiv.Result(equiv.COUNTEREXAMPLE, "call 0 argument 0", counterexample="x")
            return equiv.Result(equiv.PROVEN, "")

        def replay_report(self, cx):
            return SimpleNamespace(diffs=["differs"])

    monkeypatch.setattr(pipeline.verify, "Pair", FakePair)
    plan = SimpleNamespace(sig=DECLARED, strict_sig=STRICT, callees={c: NARROW for c in CALLEES},
                           strict_callees={c: WIDE for c in CALLEES}, narrow={c: [0] for c in CALLEES}, nargs={},
                           fnarrow={}, narrow_ret={}, site=None,
                           names={0x10: "adler32", 0x20: "crc32", 0x30: "tr_init"}, ret_type="long")
    ctx = SimpleNamespace(options=SimpleNamespace(timeout_ms=1, loop_bound=1), image=SimpleNamespace(arch=X86_64),
                          listed=None)
    return pipeline.prove_u3(ctx, SimpleNamespace(entry=0x1000), b"", None, plan, "f"), tries


def test_only_the_callee_the_proof_needs_is_named(monkeypatch):
    proof, _ = _run(monkeypatch, {0x20})
    assert proof.res.verdict == equiv.PROVEN
    assert proof.assumes == ["argument types of crc32"], proof.assumes
    assert all("crc32" in line for line in proof.header), proof.header
    # The proof kept is one where adler32 and tr_init are compared at full width.
    assert {c for c, s in proof.pair.callees.items() if s.arg_bytes == WIDE.arg_bytes} == {0x10, 0x30}


def test_callees_the_proof_needs_stay_named(monkeypatch):
    """Guard: two callees needed, both named; none dropped that the proof needs."""
    proof, _ = _run(monkeypatch, {0x10, 0x30})
    assert proof.res.verdict == equiv.PROVEN
    assert proof.assumes == ["argument types of adler32, tr_init"], proof.assumes


def test_every_callee_needed_keeps_the_whole_label(monkeypatch):
    proof, _ = _run(monkeypatch, set(CALLEES))
    assert proof.assumes == ["argument types of adler32, crc32, tr_init"], proof.assumes


def test_too_many_callees_are_not_tried_one_by_one(monkeypatch):
    monkeypatch.setattr(pipeline, "ARGS_MINIMIZE", 2)
    proof, tries = _run(monkeypatch, {0x20})
    assert proof.assumes == ["argument types of adler32, crc32, tr_init"], proof.assumes
    assert len(tries) == 2, tries      # the strict pass and the declared-type pass, nothing more
