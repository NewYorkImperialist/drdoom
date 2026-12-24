"""Floating-point arguments at a call with no signature (round-2 review N7, spike/review/round2/
n7_float_arg_through_pointer.py): the original passes a double in XMM0 / d0 to a function pointer, the
recovered C passes something else (no float anywhere in it, so its signature has nothing to object to).
These were plain PROVEN while the prover compared no vector register at a call; on hardware the callback gets
a different argument. Now a vector argument register the original writes before such a call is compared
(equiv.Differ._float_arg_parts, assumption A14), so each is a COUNTEREXAMPLE.
"""

from __future__ import annotations

import pytest

from drdoom import abi_facts, contract, equiv
from tests.helpers import original, prove

CB = ("#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile(\"\" : \"+r\"(_t)); _t; })\n"
      "__attribute__((noinline)) long cb(double d) { union { double d; long l; } u = {d}; return OPQ(u.l); }\n")
REC = "long f(long x, long (*p)(long)) { return p(x) + 1; }\n"
S = "struct S { long n; double d; };\n"
CASES = {
    # (1) a float instruction computes the argument
    "float_op": (CB + "long f(long x, long (*p)(double)) { return p((double)x * 1.5) + 1; }\n", REC),
    # (2) the bits reach the vector register by a plain move (no float op at all)
    "bits_moved": (CB + "union U { long l; double d; };\n"
                   "long f(long x, long (*p)(double)) { union U u; u.l = x * 3; return p(u.d) + 1; }\n", REC),
    # (3) a double field loaded straight into the register; the recovered C has the wrong callback type
    "field_load": (CB + S + "long f(struct S *s, long (*p)(double)) { return p(s->d) + 1; }\n",
                   S + "long f(struct S *s, long (*p)(struct S *)) { return p(s) + 1; }\n"),
}
TARGETS = ("x86_64-elf", "aarch64-elf", "aarch64-macho")


@pytest.mark.parametrize("case", list(CASES))
@pytest.mark.parametrize("target", TARGETS)
def test_float_argument_through_pointer_is_compared(target, case):
    orig_c, rec_c = CASES[case]
    o = original(orig_c, target)
    facts = abi_facts.facts_of(rec_c, "f", o.arch, contract.abi_of(o))
    sig, reasons = abi_facts.signature(facts.definition, o.arch, contract.abi_of(o))
    assert not reasons and not sig.has_float, (sig, reasons)
    r = prove(o, "f", rec_c, sig)
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason, r.relaxed)
    assert "call 0 vector register" in r.reason, r.reason


def test_same_float_argument_through_pointer_is_proven():
    """The fix compares, it doesn't refuse: the same double passed the same way is still a proof."""
    orig_c = CB + "long f(long x, long (*p)(double)) { return p((double)x * 1.5) + 1; }\n"
    rec_c = "long f(long x, long (*p)(double)) { double d = (double)x; return 1 + p(d * 1.5); }\n"
    for target in ("x86_64-elf", "aarch64-macho"):
        o = original(orig_c, target)
        facts = abi_facts.facts_of(rec_c, "f", o.arch, contract.abi_of(o))
        sig, reasons = abi_facts.signature(facts.definition, o.arch, contract.abi_of(o))
        r = prove(o, "f", rec_c, sig)
        assert r.verdict == equiv.PROVEN, (target, r.verdict, r.reason, r.relaxed)


@pytest.mark.parametrize("target", ("x86_64-elf", "aarch64-macho"))
def test_float_result_of_a_call_with_no_signature_is_shared(target):
    """A callee with no signature (a function pointer here, its type not passed to the prover) returns its
    result in XMM0 / v0 as much as in RAX / x0: the low 8 bytes are the same in both versions (A4), not
    each version's junk, so identical code is a proof (it was a false counterexample)."""
    src = "long f(double (*fp)(double), double x) { return (long)fp(x * 2); }\n"
    o = original(src, target)
    r = prove(o, "f", src, abi_facts.signature(abi_facts.facts_of(src, "f", o.arch, contract.abi_of(o)).definition,
                                               o.arch, contract.abi_of(o))[0])
    assert r.verdict == equiv.PROVEN and not r.relaxed, (r.verdict, r.reason, r.relaxed)
    wrong = "long f(double (*fp)(double), double x) { return (long)fp(x * 2) + (x > 1.0); }\n"
    r = prove(o, "f", wrong, abi_facts.signature(abi_facts.facts_of(wrong, "f", o.arch,
                                                                    contract.abi_of(o)).definition,
                                                 o.arch, contract.abi_of(o))[0])
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason)
