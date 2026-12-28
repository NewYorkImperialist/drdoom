"""Tail calls through a function pointer the caller hands over (`jmp *reg`, `jmp *[reg + 8]`, `jmp *[global]`;
`br xN` on arm64) are compared as tail calls; jumps whose target may be the function's own code stay refused.

R2 in the fresh pilot: cJSON_free (`global_hooks.deallocate(object)`, a sibling call) was refused as an
"unbounded indirect jump".
"""
from __future__ import annotations

import pytest

from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove, prove_and_replay

ARCHES = ["x86_64-elf", "aarch64-elf"]

ARG = "void apply(void (*fn)(long), long x) { fn(x + 1); }\n"
FIELD = "struct ops { long a; long (*f)(long); };\nlong run(struct ops *o, long x) { return o->f(x * 3); }\n"
HOOKS = "struct hooks { void *(*alloc)(unsigned long); void (*dealloc)(void *); };\n"
GLOBAL = HOOKS + "struct hooks global_hooks;\nvoid my_free(void *p) { global_hooks.dealloc(p); }\n"
CHAIN = ("struct vt { long (*f)(long); };\nstruct obj { long n; struct vt *vt; };\n"
         "long call(struct obj *o, long x) { return o->vt->f(x); }\n")


def check(src: str, fn: str, rec: str, sig: S, pinned=(), target="x86_64-elf"):
    img = original(src, target)
    return prove_and_replay(img, fn, rec, sig, {}, list(pinned), fuzz=100)


@pytest.mark.parametrize("target", ARCHES)
def test_a_tail_call_through_a_pointer_argument_proves(target):
    r, replay_diffs, fuzz_fail = check(ARG, "apply", ARG, S(0, [8, 8]), target=target)
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert not replay_diffs and not fuzz_fail, (replay_diffs, fuzz_fail)


@pytest.mark.parametrize("target", ARCHES)
def test_a_tail_call_through_a_struct_field_proves(target):
    r, replay_diffs, fuzz_fail = check(FIELD, "run", FIELD, S(8, [8, 8]), target=target)
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert not replay_diffs and not fuzz_fail, (replay_diffs, fuzz_fail)


@pytest.mark.parametrize("target", ARCHES)
def test_a_tail_call_through_a_global_hook_proves(target):
    rec = HOOKS + "extern struct hooks global_hooks;\nvoid my_free(void *p) { global_hooks.dealloc(p); }\n"
    r, replay_diffs, fuzz_fail = check(GLOBAL, "my_free", rec, S(0, [8]), ["global_hooks"], target=target)
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert not replay_diffs and not fuzz_fail, (replay_diffs, fuzz_fail)


def test_a_tail_call_through_a_pointer_read_through_a_pointer_proves():
    r, replay_diffs, fuzz_fail = check(CHAIN, "call", CHAIN, S(8, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    assert not replay_diffs and not fuzz_fail, (replay_diffs, fuzz_fail)


@pytest.mark.parametrize("target", ARCHES)
def test_a_wrong_argument_at_a_pointer_tail_call_is_a_counterexample(target):
    rec = "void apply(void (*fn)(long), long x) { fn(x + 2); }\n"
    r, replay_diffs, _ = check(ARG, "apply", rec, S(0, [8, 8]), target=target)
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert replay_diffs, "the counterexample must replay"


def test_the_wrong_field_is_a_counterexample():
    src = "struct ops { long (*g)(long); long (*f)(long); };\nlong run(struct ops *o, long x) { return o->f(x); }\n"
    rec = "struct ops { long (*g)(long); long (*f)(long); };\nlong run(struct ops *o, long x) { return o->g(x); }\n"
    r, replay_diffs, _ = check(src, "run", rec, S(8, [8, 8]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert replay_diffs, "the counterexample must replay"


def test_a_jump_to_the_return_address_is_not_a_tail_call():
    """`pop rcx; jmp rcx` returns: its result register is compared, not the argument registers."""
    src = ('__attribute__((naked)) long f(long x) { __asm__(".intel_syntax noprefix\\n'
           ' mov eax, 1\\n pop rcx\\n jmp rcx\\n .att_syntax\\n"); }\n')
    r = prove(original(src, "x86_64-elf"), "f", "long f(long x) { return 2; }\n", S(8, [8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_a_jump_through_an_indexed_pointer_table_stays_refused():
    """`fns[i](x)`: an index into a table may be the function's own computed-goto table."""
    src = "long pick(long (**fns)(long), long i, long x) { return fns[i](x); }\n"
    r = prove(original(src, "x86_64-elf"), "pick", src, S(8, [8, 8, 8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)


def test_a_jump_through_a_callee_saved_register_stays_refused():
    src = ('__attribute__((naked)) void f(long x) { __asm__(".intel_syntax noprefix\\n'
           ' jmp rbx\\n .att_syntax\\n"); }\n')
    r = prove(original(src, "x86_64-elf"), "f", "void f(long x) { }\n", S(0, [8]))
    assert r.verdict != PROVEN, (r.verdict, r.reason)
