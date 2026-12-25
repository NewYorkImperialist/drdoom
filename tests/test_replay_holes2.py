"""Wrong TESTED verdicts (or a missing label) from random testing, found in the review of the replay-holes branch
(spike/patches/burn/review-replay-holes.md). Each needs the prover to stop early (an undecided instruction), so
that random testing stands in for it.

H1: the original tail-calls g, passing its own incoming stack argument through; the rewrite makes an ordinary call
    and passes junk in that slot. Replay compared neither the slot nor the exit kind. Now replay.compare reports a
    tail call against a call and a return, as the prover does ("exit kind (tailcall vs return)").
H3: Unicorn never sets MXCSR's exception flags from SSE arithmetic, so code that reads them (stmxcsr, fxsave,
    xsave...) reads 0x1F80 where hardware reads a flag set. Now such an instruction stops the run (LIMIT_MACHINE),
    and the pipeline doesn't let random testing stand in at all (Pair.system_instruction).
H2: for the same reason the "fpflags" label never fired for SSE code on x86. Now it fires where the two versions
    ran different SSE / AVX floating-point operations (on different values) before a call or the exit
    (Run.fsegs), as the prover's label does.
"""

from __future__ import annotations

import random

import pytest

from drdoom import equiv, pipeline, replay
from drdoom.arch import X86_64
from drdoom.symex import Signature
from tests.helpers import _pair, original
from tests.test_holes_f2 import asm as x86_asm
from tests.test_replay_tested import INC, PMADDWD, UNDECIDED, X, asm_fn, fuzz, verdict


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


# ------------------------------------------------------------------------------------------- H1
# g takes a seventh argument on the stack. The original's f passes its own seventh argument (h, in its incoming
# slot) straight through by `jmp g`; the C drops h, and its multiply by a read-only global stops the sibcall, so
# g reads whatever the C's frame holds there.
G = ("const long one = 1;\n__attribute__((noinline)) long g(long a, long b, long c, long d, long e, long f, long h)"
     " { return a + b + c + d + e + f + h * 1000; }\n")
P = "long a, long b, long c, long d, long e, long f, long h"
A = "a, b, c, d, e, f"
H1_ORIG = G + f"long f({P}) {{ {UNDECIDED['x86_64-elf']} return g({A}, h); }}\n"
H1_C = ("extern const long one;\nlong g(long a, long b, long c, long d, long e, long f);\n"
        f"long f({P}) {{ return g({A}) * one; }}\n")
H1_TAIL_C = f"long g({P});\nlong f({P}) {{ return g({A}, h); }}\n"      # tail-calls too
SIG7 = Signature(8, [8] * 7)


def h1_pair(rec_c: str):
    img = original(H1_ORIG, "x86_64-elf")
    return _pair(img, "f", rec_c, SIG7, {}, ["g", "one"])


def test_h1_a_tail_call_against_a_call_and_a_return_is_a_difference():
    pair = h1_pair(H1_C)
    rep = pair.fuzz(60)
    assert not rep.ok, rep.to_dict()
    assert any(d.startswith("exit kind (tail call vs return)") for d in rep.failure), rep.failure


def test_h1_both_versions_tail_calling_is_no_difference():
    rep = h1_pair(H1_TAIL_C).fuzz(60)
    assert rep.ok and rep.enough, rep.to_dict()


def _x86_run(text: str, seed: int = 1) -> replay.Run:
    code = x86_asm(text)
    sc = replay.random_scenario(X86_64, random.Random(seed))
    return replay.execute(X86_64, [(0x10000, code)], 0x10000, sc, {}, {0x200000},
                          readonly=[(0x10000, 0x10000 + len(code))])


def test_h1_compare_sees_the_exit_kind_in_both_directions():
    tail = _x86_run("mov rax, 0x200000; jmp rax")
    call = _x86_run("push rbx; mov rax, 0x200000; call rax; pop rbx; ret")
    assert tail.tail and not call.tail and tail.error is None and call.error is None
    sig = Signature(8, [])
    for a, b, want in ((tail, call, "exit kind (tail call vs return)"), (call, tail, "exit kind (return vs tail call)")):
        diffs = replay.compare(X86_64, sig, 0, a, b, lambda x: 0, lambda x: 0)
        assert any(d.startswith(want) for d in diffs), diffs
    assert replay.compare(X86_64, sig, 0, tail, tail, lambda x: 0, lambda x: 0) == []
    assert replay.compare(X86_64, sig, 0, call, call, lambda x: 0, lambda x: 0) == []


@pytest.mark.slow
def test_h1_a_tail_call_against_a_call_is_not_tested(tmp_path):
    """The review's end-to-end case (scripts/tailpass_pipeline4.py): TESTED before."""
    import json

    from rich.console import Console

    from drdoom.persona import Output
    from tests.fakes import FakeScribe, answer, fake_analyze
    from tests.test_replay_tested import OPTIONS
    img = original(H1_ORIG, "x86_64-elf")
    out = tmp_path / "out"
    con = Console(record=True, width=200, color_system=None)
    scribe = FakeScribe({"f": [answer("f", H1_C, callees_used=["g"], globals={"one": img.symbols["one"]})]})
    pipeline.run(img.path, out, scribe, Output("quiet", console=con, err_console=con),
                 analyze=fake_analyze(img, ["f"], calls={"f": ["g"]}, data={"f": ["one"]}), options=OPTIONS)
    (f,) = [fn for fn in json.loads((out / "report.json").read_text())["functions"] if fn["orig_name"] == "f"]
    assert f["verdict"] != pipeline.TESTED, (f["verdict"], f["detail"])
