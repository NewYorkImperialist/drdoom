"""Random testing with no proof to cross-check does not blame correct C for code the prover refused (red team
G18, O1).

f jumps into the middle of h for a negative x. The prover refuses that jump (code inside another function may
read what its jumper left), so the pipeline falls back to random testing. The runs model the jump's target as a
callee, as they do every transfer out of the code; a rewrite can't jump there, so on those runs it differs in the
calls whatever it does, and correct C was reported as a COUNTEREXAMPLE. With no proof to cross-check
(verify.Pair.fuzz refused_blind, as the pipeline runs it) such a run says nothing and rules out TESTED; after a
proof the difference still counts.
"""

from __future__ import annotations

from drdoom import equiv
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

ORIG = ('__asm__(".intel_syntax noprefix\\n.globl h\\n.type h,@function\\nh:\\n nop\\nh_mid:\\n lea eax, [rdi+1]\\n'
        ' ret\\n.size h, .-h\\n"\n'
        '".globl f\\n.type f,@function\\nf:\\n test edi, edi\\n js h_mid\\n lea eax, [rdi+2]\\n ret\\n'
        '.size f, .-f\\n.att_syntax\\n");\n')
RIGHT = "int f(int x) { return x < 0 ? x + 1 : x + 2; }\n"
WRONG_ELSEWHERE = "int f(int x) { return x < 0 ? x + 1 : x + 3; }\n"


def _pair_for(c: str):
    img = original(ORIG, "x86_64-elf")
    return _pair(img, "f", c, S(4, [4]), {}, [])


def test_the_prover_refuses_the_jump_into_h():
    r = _pair_for(RIGHT).prove()
    assert r.verdict == equiv.UNSUPPORTED and "inside h" in r.reason, (r.verdict, r.reason)


def test_correct_c_is_not_blamed_with_no_proof_to_cross_check():
    rep = _pair_for(RIGHT).fuzz(200, refused_blind=True)
    assert rep.ok, rep.failure
    assert rep.refused and "inside h" in rep.refused_detail, rep.to_dict()
    assert not rep.enough, rep.to_dict()            # never TESTED


def test_a_difference_where_the_original_runs_its_own_code_still_counts():
    rep = _pair_for(WRONG_ELSEWHERE).fuzz(200, refused_blind=True)
    assert not rep.ok and rep.failure, rep.to_dict()


def test_after_a_proof_the_difference_still_counts():
    """The cross-check after PROVEN (refused_blind off) keeps every difference: it is what finds the prover's
    mistakes."""
    rep = _pair_for(RIGHT).fuzz(200)
    assert not rep.ok, rep.to_dict()
