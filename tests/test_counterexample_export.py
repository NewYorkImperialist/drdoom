"""What a counterexample says about callees (equiv.Counterexample): the bytes a callee leaves in memory
(call_mem, which replay applies), what it leaves in its declared stack-argument slots (args_out) and the
per-version junk above a narrow result (ret_junk, ret_hi_junk). Hand-written x86-64, as in
test_replay_model."""

from __future__ import annotations

from drdoom import equiv
from drdoom.symex import Signature
from tests.test_replay_model import CALL_H, G, H, pair


def test_difference_through_a_callees_memory_replays():
    """The original reads global g after h(), the rewrite before it: they differ only in what h leaves at g."""
    a = f"  push rbx\n{CALL_H}  mov eax, dword ptr [{G:#x}]\n  pop rbx\n  ret\n"
    b = f"  push rbx\n  mov ebx, dword ptr [{G:#x}]\n{CALL_H}  mov eax, ebx\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(4, []), {H: Signature(0, [])})
    res = p.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    cx = res.counterexample
    assert set(cx.call_mem) == {0} and {G, G + 1, G + 2, G + 3} <= set(cx.call_mem[0]), cx.call_mem
    rr = p.replay_report(cx)
    assert rr.conclusive and rr.diffs and "return value" in rr.diffs[0], rr


def test_stack_argument_slot_a_callee_leaves_is_exported():
    """h declares a 7th argument (a stack slot), which it may overwrite: the original reads it back."""
    a = f"  sub rsp, 8\n  mov qword ptr [rsp], 5\n{CALL_H}  mov rax, qword ptr [rsp]\n  add rsp, 8\n  ret\n"
    b = f"  sub rsp, 8\n  mov qword ptr [rsp], 5\n{CALL_H}  mov eax, 5\n  add rsp, 8\n  ret\n"
    p = pair(a, b, Signature(8, []), {H: Signature(0, [8] * 7)})
    res = p.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    out = res.counterexample.args_out
    assert set(out) == {0} and set(range(8)) <= set(out[0]), out
    assert int.from_bytes(bytes(out[0][i] for i in range(8)), "little") != 5


def test_junk_above_a_narrow_result_is_exported_per_version():
    """h returns an int (strict model: the upper half of RAX is junk of each version's own)."""
    a = f"  push rbx\n{CALL_H}  pop rbx\n  ret\n"
    b = f"  push rbx\n{CALL_H}  mov eax, eax\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(8, []), {H: Signature(4, [], ret_junk=True)})
    res = p.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    junk = res.counterexample.ret_junk
    assert set(junk) == {"original", "recompiled"} and 0 in junk["original"], junk
    assert res.counterexample.ret_hi_junk == {"original": {}, "recompiled": {}}


def test_counterexample_defaults_say_nothing_about_callees():
    cx = equiv.Counterexample({}, 0, {}, {}, [])
    assert cx.call_mem == {} and cx.args_out == {} and cx.ret_junk == {} and cx.ret_hi_junk == {}
