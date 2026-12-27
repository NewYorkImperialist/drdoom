"""Coverage gap G11: random testing must not show a COUNTEREXAMPLE that rests on a stack slot no prototype reads.

OpenSSL's tls1_process_heartbeat calls s->msg_callback (seven arguments, the seventh on the stack) through a
pointer. Random testing compared the run of slots the original stored above its stack pointer there as
undeclared stack arguments and reported "call 0 stack argument 3 (undeclared): original 0x1, recovered
0x1000000bd391": a local of the original, no argument. At a call whose callee has no Signature (through a
function pointer), such a slot that differs is now left out with the label "pointer stack" instead; a TESTED
verdict carries the label, and a C that passes stack arguments through a pointer leaves random testing blind
anyway (verify.float_layout, review E4). The prover still compares them (A11).
"""

from __future__ import annotations

from drdoom import equiv, replay, verify
from drdoom.arch import X86_64
from drdoom.symex import CLOBBER, SET, Signature as S
from tests.helpers import _pair, original
from tests.test_replay_fixes import _facts
from tests.test_stack_arguments import IND_A, IND_B, IND_BAD

T = 0x5000


def _runs(typed: bool, last: str = SET, full: bool = False, va: int = 1, vb: int = 0x1000000BD391,
          pointer: bool = True):
    def run(v: int) -> replay.Run:
        r = replay.Run({}, {}, events=[(T, (1, 2, 3, 4, 5, 6))])
        r.stack_args = {0: replay.StackArgs({3: (1 << 64) - 1}, {3: v}, last, full, typed=typed)}
        return r
    a = run(va)
    if pointer:
        a.indirect_calls = {0}          # the original made call 0 through a pointer (verify.Pair._mark_calls)
    return a, run(vb)


def test_an_untyped_callee_slot_that_differs_is_left_out_with_its_label():
    a, b = _runs(typed=False)
    left: list[str] = []
    assert replay._stack_arg_diffs(X86_64, S(8, [8]), a, b, left) == []
    assert left == [replay.SKIP_PTR_STACK]
    assert replay.skips_that_mattered(X86_64, S(8, [8]), a, b) >= {replay.SKIP_PTR_STACK}


def test_a_typed_callee_slot_that_differs_is_still_a_difference():
    """Guard: a callee with a Signature (even an untrusted one) keeps the comparison (review H3, A11)."""
    a, b = _runs(typed=True)
    out = replay._stack_arg_diffs(X86_64, S(8, [8]), a, b, [])
    assert out == ["call 0 stack argument 3 (undeclared): original 0x1, recovered 0x1000000bd391"], out
    a, b = _runs(typed=True, full=True, last=CLOBBER)     # the signature itself takes stack arguments
    assert replay._stack_arg_diffs(X86_64, S(8, [8]), a, b, [])


def test_an_untyped_slot_at_a_direct_call_is_still_a_difference():
    """Guard: a direct call to a callee with no Signature (a helper declared without a prototype, or none given)
    keeps the comparison; only calls the original made through a pointer leave the slot out."""
    a, b = _runs(typed=False, pointer=False)
    left: list[str] = []
    out = replay._stack_arg_diffs(X86_64, S(8, [8]), a, b, left)
    assert out == ["call 0 stack argument 3 (undeclared): original 0x1, recovered 0x1000000bd391"], out
    assert replay.SKIP_PTR_STACK not in left


def test_an_untyped_slot_with_the_last_register_unset_keeps_the_stack_label():
    a, b = _runs(typed=False, last=CLOBBER)
    left: list[str] = []
    assert replay._stack_arg_diffs(X86_64, S(8, [8]), a, b, left) == [] and left == [replay.SKIP_STACK]


def test_the_label_names_what_was_left_out():
    p = verify.Pair.__new__(verify.Pair)
    p.arch, p.sig = X86_64, S(8, [8])
    text = p.skip_labels()[replay.SKIP_PTR_STACK]
    assert "function pointer" in text and "not compared" in text, text


def test_a_pointer_call_stack_argument_that_differs_is_no_fuzz_counterexample_and_never_plain_tested():
    """End to end (x86-64: a nine-argument call through a pointer, the ninth differs). Random testing used to
    report it as a COUNTEREXAMPLE on an undeclared slot; now its agreement carries the label, the prover still
    finds the difference (A11), and the C's stack arguments through a pointer keep the pipeline from TESTED."""
    orig = original(IND_A, "x86_64-elf")
    pair = _pair(orig, "f", IND_BAD, S(8, [8, 8]), {}, [])
    rep = pair.fuzz(40, seed="g11")
    assert rep.ok, rep.failure
    assert replay.SKIP_PTR_STACK in rep.skipped and any("function pointer" in a for a in rep.assumes), rep.assumes
    res = pair.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE and "stack" in res.reason, (res.verdict, res.reason)
    assert "stack" in verify.float_layout(_facts(IND_BAD), X86_64, {}).blind
    same = _pair(orig, "f", IND_B, S(8, [8, 8]), {}, []).fuzz(40, seed="g11")
    assert same.ok and replay.SKIP_PTR_STACK not in same.skipped, (same.failure, same.skipped)
