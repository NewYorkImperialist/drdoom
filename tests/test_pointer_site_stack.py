"""Coverage gap G13: calls through a function pointer that pass arguments on the stack.

They were refused outright ("a call through a function pointer passes arguments on the stack, which the prover
does not compare yet"): equiv.check takes call-site types (site_sigs) but nothing passed them. The pipeline now
gives every indirect call of the recovered code the C's function-pointer type when all its calls through a
pointer have that one type (pipeline.make_plan, Plan.site; verify.Pair.site_sig). The type's own stack arguments
are compared; the slots past them that the original stored (likely its locals, as in OpenSSL's msg_callback
call, seven arguments) are left out with the label "site" instead of giving a false difference. Random testing
reads no call-site type, so such a function can't end TESTED.
"""

from __future__ import annotations

from drdoom import abi_facts, equiv, pipeline, verify
from drdoom.arch import X86_64
from drdoom.symex import Signature as S
from tests.test_holes_f2 import asm
from tests.test_replay_fixes import _facts

SITE7 = S(8, [8] * 7)


def _version(local: int, seventh: str = "rsi") -> bytes:
    """f(struct *p, long x): calls p->fn(1, 2, 3, 4, 5, 6, x) with a local `local` kept two slots above the
    seventh argument (in the run of slots the original stored, so A11 would compare it)."""
    return asm("push rbx; sub rsp, 32; mov rbx, rdi; "
               f"mov qword ptr [rsp + 16], {local}; mov qword ptr [rsp], {seventh}; "
               "mov edi, 1; mov esi, 2; mov edx, 3; mov ecx, 4; mov r8d, 5; mov r9d, 6; "
               "call qword ptr [rbx]; add rsp, 32; pop rbx; ret")


def _check(b: bytes, site: S | None):
    sites = ({a: site for a in verify.indirect_call_sites(X86_64, b, equiv.RECOMPILED_BASE)}
             if site is not None else None)
    if site is not None:
        assert sites, "no indirect call found"
    return equiv.check(X86_64, equiv.Version(_version(1), 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), S(8, [8, 8]), site_sigs=sites)


def test_slots_past_the_types_stack_arguments_are_left_out_with_the_site_label():
    r = _check(_version(2), SITE7)
    assert r.verdict == equiv.PROVEN and any("function pointer" in x for x in r.relaxed), (r.verdict, r.relaxed)


def test_without_the_type_the_local_is_compared():
    """Guard (A11 unchanged): with no call-site type the slot is compared, a counterexample."""
    r = _check(_version(2), None)
    assert r.verdict == equiv.COUNTEREXAMPLE and "stack argument 2 (undeclared)" in r.reason, (r.verdict, r.reason)


def test_the_types_own_stack_argument_is_compared():
    """Guard: the seventh argument, which the type declares, differs: a counterexample, no label can excuse it."""
    r = _check(_version(1, seventh="rbx"), SITE7)
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason)


def test_equal_versions_need_no_label():
    r = _check(_version(1), SITE7)
    assert r.verdict == equiv.PROVEN and r.relaxed == [], (r.verdict, r.relaxed)


ONE = ("typedef long (*cb7)(long,long,long,long,long,long,long);\nstruct S { cb7 fn; cb7 gn; };\n"
       "long f(struct S *s, long x) { return s->fn(1,2,3,4,5,6,x) + s->gn(6,5,4,3,2,1,x); }\n")
TWO = ("typedef long (*cb7)(long,long,long,long,long,long,long);\n"
       "typedef long (*cb8)(long,long,long,long,long,long,long,long);\nstruct S { cb7 fn; cb8 gn; };\n"
       "long f(struct S *s, long x) { return s->fn(1,2,3,4,5,6,x) + s->gn(6,5,4,3,2,1,x,x); }\n")


def _plan(src: str):
    from types import SimpleNamespace

    from drdoom import contract
    facts = _facts(src)
    ctx = SimpleNamespace(image=SimpleNamespace(arch=X86_64), abi=contract.SYSV)
    return pipeline.make_plan(ctx, facts, {}, {}, "long f(struct S *s, long x)")


def test_the_plan_gives_the_one_pointer_type_and_drops_the_refusal():
    plan = _plan(ONE)
    assert plan.site == SITE7 and abi_facts.POINTER_STACK not in plan.reasons, (plan.site, plan.reasons)


def test_two_pointer_types_keep_the_refusal():
    """Guard: which call instruction is which type the IR doesn't say, so two types give none."""
    plan = _plan(TWO)
    assert plan.site is None and abi_facts.POINTER_STACK in plan.reasons, (plan.site, plan.reasons)


def test_a_pair_with_a_site_type_is_blind_to_random_testing():
    p = verify.Pair.__new__(verify.Pair)
    p.floats, p.sig, p.callee_sigs = None, S(8, [8, 8]), {}
    assert not p.float_blind
    p.site_blind = pipeline.SITE_BLIND
    assert "function pointer" in p.float_blind
