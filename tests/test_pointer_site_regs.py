"""Coverage gap G16: calls through a function pointer compared by the C's pointer type, registers too.

inflateEnd's strm->zfree(opaque, ptr) takes two arguments, but the prover compared all six argument registers
(the original left junk in RCX): a false COUNTEREXAMPLE. The pipeline now gives the prover the C's pointer type
at every indirect call of the recompiled code whenever all the C's calls through a pointer have that one
non-variadic type (pipeline.make_plan, Plan.site), stack arguments or not; the registers past it are left out
only under the "site" label, in the prover (equiv.Differ) and in random testing alike (verify.Pair._mark_calls,
replay SKIP_SITE), so a PROVEN_ASSUMING is not contradicted by fuzzing. Guards: two pointer types give no type;
a declared argument that differs is still a difference; an indirect call to a constant address gets no type.
"""

from __future__ import annotations

from drdoom import equiv, verify
from drdoom.arch import X86_64
from drdoom.symex import Signature as S
from tests.helpers import _pair, original
from tests.test_holes_f2 import asm
from tests.test_pointer_site_stack import _plan

T2 = "typedef long (*cb2)(long, long);\nstruct S { cb2 fn; };\n"
# The original passes four arguments to a callback that takes two (junk in RDX and RCX, as a compiler
# that reuses registers leaves); the recovered C calls it by its two-argument type.
ORIG = T2 + ("long f(struct S *s, long a, long b) { "
             "return ((long (*)(long, long, long, long))s->fn)(a, b, a * 3, b * 5) + 1; }\n")
REC = T2 + "long f(struct S *s, long a, long b) { return s->fn(a, b) + 1; }\n"
BAD = T2 + "long f(struct S *s, long a, long b) { return s->fn(b, a) + 1; }\n"
SIG = S(8, [8, 8, 8])
SITE2 = S(8, [8, 8])


def _pair_with_site(rec: str):
    p = _pair(original(ORIG, "x86_64-elf"), "f", rec, SIG, {}, [])
    p.site_sig = SITE2
    return p


def test_registers_past_the_pointer_type_are_left_out_with_the_site_label():
    p = _pair_with_site(REC)
    r = p.prove()
    assert r.verdict == equiv.PROVEN and any("function pointer" in x for x in r.relaxed), (r.verdict, r.reason,
                                                                                           r.relaxed)
    fz = p.fuzz(60)
    assert fz.ok and fz.enough, fz.to_dict()
    assert any("function pointer" in x for x in fz.assumes), fz.assumes


def test_without_the_type_the_junk_registers_are_compared():
    p = _pair(original(ORIG, "x86_64-elf"), "f", REC, SIG, {}, [])
    r = p.prove()
    assert r.verdict == equiv.COUNTEREXAMPLE and "call 0 argument" in r.reason, (r.verdict, r.reason)


def test_a_declared_argument_that_differs_is_still_a_difference():
    p = _pair_with_site(BAD)
    assert p.prove().verdict == equiv.COUNTEREXAMPLE
    assert not p.fuzz(60).ok


ONE = T2 + "long f(struct S *s, long a) { return s->fn(a, 1) + s->fn(2, a); }\n"
TWO = ("typedef long (*cb2)(long, long);\ntypedef long (*cb3)(long, long, long);\n"
       "struct S { cb2 fn; cb3 gn; };\nlong f(struct S *s, long a) { return s->fn(a, 1) + s->gn(2, a, 3); }\n")


def test_the_plan_gives_one_register_only_pointer_type():
    assert _plan(ONE).site == SITE2


def test_two_pointer_types_give_no_type():
    assert _plan(TWO).site is None


def test_a_call_to_a_constant_address_gets_no_type():
    """Both versions call 0x300000 through a register; the original leaves 7 in RCX, the rewrite 9. A type for
    that instruction must not excuse RCX: it is no call through the C's function pointer."""
    def version(rcx: int) -> bytes:
        return asm(f"push rbx; mov ecx, {rcx}; mov eax, 0x300000; call rax; pop rbx; ret")
    b = version(9)
    sites = {a: SITE2 for a in verify.indirect_call_sites(X86_64, b, equiv.RECOMPILED_BASE)}
    assert sites
    r = equiv.check(X86_64, equiv.Version(version(7), 0x100000, "original"),
                    equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), S(8, [8]), site_sigs=sites)
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason, r.relaxed)

