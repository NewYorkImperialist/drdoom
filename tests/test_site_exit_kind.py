"""Red team R3: a call through a function pointer that passes stack arguments, where the original calls and
returns and clang makes the C's identical call a tail call (`jmp *tbl(,%rax,8)`: the stack arguments can stay in
place). The prover compares exit kinds, so after G13 this was a COUNTEREXAMPLE "exit kind (return vs tailcall)"
the agent can't repair (clang chooses the tail call). With the C's pointer type passing stack arguments
(Plan.site, site_blind) such a difference is refused (verify.Pair.prove), and random testing, blind to those
stack arguments, counts a run whose only difference is the exit kind as saying nothing (Pair.fuzz
exit_kind_blind): UNKNOWN. Guards: a swapped stack argument is still a COUNTEREXAMPLE; a real difference beside
the exit kind still fails random testing; without a pointer type with stack arguments the exit kind is still a
difference (H1).
"""

from __future__ import annotations

import json

import pytest

from drdoom import equiv, pipeline
from drdoom.symex import Signature
from tests.helpers import _pair, original
from tests.test_replay_holes2 import H1_C, h1_pair

X = ".intel_syntax noprefix\\n"


def asm_fn(name, body):
    return (f'__asm__(".globl {name}\\n.type {name},%function\\n.p2align 4\\n{name}:\\n{body}'
            f'.size {name}, .-{name}\\n");\n')


CALLEES = r"""
typedef long (*cb)(long, long, long, long, long, long, long, long);
__attribute__((noinline)) long g0(long a, long b, long c, long d, long e, long z, long g, long h) { return g - 2 * h + a; }
__attribute__((noinline)) long g1(long a, long b, long c, long d, long e, long z, long g, long h) { return 3 * g + h - b; }
cb const tbl[2] = { g0, g1 };
"""
CALL_RET = ("mov eax, edi\\nand eax, 1\\npush qword ptr [rsp+16]\\npush qword ptr [rsp+16]\\nxor r9d, r9d\\n"
            "call [tbl + rax*8]\\nadd rsp, 16\\n")
ORIG_CALL = CALLEES + asm_fn("f", X + CALL_RET + "ret\\n")                    # calls, then returns its result
ORIG_CALL_PLUS = CALLEES + asm_fn("f", X + CALL_RET + "add rax, 1\\nret\\n")    # ... plus one: a real difference
SWAP = "mov r10, [rsp+8]\\nmov r11, [rsp+16]\\nmov [rsp+8], r11\\nmov [rsp+16], r10\\n"
ORIG_SWAP = CALLEES + asm_fn("f", X + "mov eax, edi\\nand eax, 1\\n" + SWAP + "xor r9d, r9d\\njmp [tbl + rax*8]\\n")
REC = ("typedef long (*cb)(long, long, long, long, long, long, long, long);\nextern cb const tbl[2];\n"
       "long f(long a, long b, long c, long d, long e, long z, long g, long h) { return tbl[a & 1](a, b, c, d, e, 0, g, h); }\n")
SITE = Signature(8, [8] * 8)


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def _site_pair(orig_src: str):
    pair = _pair(original(orig_src, "x86_64-elf"), "f", REC, SITE, {}, ["tbl"])
    pair.site_sig, pair.site_blind = SITE, pipeline.SITE_BLIND      # as prove_u3 sets them from Plan.site
    return pair


def test_a_call_and_return_against_the_c_s_tail_call_is_refused_not_a_counterexample():
    pair = _site_pair(ORIG_CALL)
    res = pair.prove()
    assert res.verdict == equiv.UNSUPPORTED and "the compiler, not the C" in res.reason, (res.verdict, res.reason)
    rep = pair.fuzz(60, exit_kind_blind=True)
    assert rep.ok and not rep.enough, rep.to_dict()


def test_the_pipeline_ends_unknown(tmp_path):
    from rich.console import Console
    from drdoom.persona import Output
    from tests.fakes import FakeScribe, answer, fake_analyze
    img = original(ORIG_CALL, "x86_64-elf")
    out = tmp_path / "out"
    con = Console(record=True, width=200, color_system=None)
    scribe = FakeScribe({"f": [answer("f", REC, globals={"tbl": img.symbols["tbl"]})]})
    pipeline.run(img.path, out, scribe, Output("quiet", console=con, err_console=con),
                 analyze=fake_analyze(img, ["f"], calls={}, data={"f": ["tbl"]}),
                 options=pipeline.Options(max_repairs=0, fuzz_tested=100))
    (f,) = [fn for fn in json.loads((out / "report.json").read_text())["functions"] if fn["orig_name"] == "f"]
    assert f["verdict"] == pipeline.UNKNOWN and "tail call" in f["detail"], (f["verdict"], f["detail"])


def test_a_swapped_stack_argument_is_still_a_counterexample():
    res = _site_pair(ORIG_SWAP).prove()
    assert res.verdict == equiv.COUNTEREXAMPLE and "memory" in res.reason, (res.verdict, res.reason)


def test_a_real_difference_beside_the_exit_kind_still_fails_random_testing():
    pair = _site_pair(ORIG_CALL_PLUS)
    assert pair.prove().verdict == equiv.UNSUPPORTED        # the prover sees only the exit kind there
    rep = pair.fuzz(60, exit_kind_blind=True)
    assert not rep.ok and any("return value" in d for d in rep.failure), rep.failure


def test_without_a_pointer_type_with_stack_arguments_the_exit_kind_is_a_difference():
    """H1 (tests/test_replay_holes2.py): there the exit kind is the only sign that the C drops a stack argument."""
    rep = h1_pair(H1_C).fuzz(60, exit_kind_blind=True)
    assert not rep.ok and any(d.startswith("exit kind (tail call vs return)") for d in rep.failure), rep.failure
