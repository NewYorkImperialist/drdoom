"""A frame address handed to a callee in another form (p ^ 1<<63, p + 4 GiB, or the bits of a double) that the callee
hands back to be decoded: the prover read the argument as the stack pointer plus a constant outside the stack window
and left it out, so the call was taken not to see the frame, and a pair returning 9 against 10 was PROVEN with no
label (A19 review 2, on main). Such a call is now UNSUPPORTED."""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.symex import Signature
from tests.helpers import _pair, original

TARGET = "x86_64-elf"
CALLEES = ("__attribute__((noinline)) long get(long h) { long volatile v = h; return v; }\n"
           "__attribute__((noinline)) long use(int *p, int *g) { return p[0] + g[0]; }\n")
ENCODE = {"xor": ("(long)s.hi ^ (1UL << 63)", "h ^ (1UL << 63)"),
          "bias": ("(long)s.hi + 0x100000000L", "h - 0x100000000L")}


@pytest.mark.parametrize("how", sorted(ENCODE))
def test_an_encoded_frame_address_is_not_left_out(how):
    enc, dec = ENCODE[how]
    body = ("struct S { int lo[4]; int hi[4]; };\n"
            "long f(int a, int *g) { struct S s = {{7, a}, {2}}; long h = get(" + enc + "); "
            "return use((int *)(" + dec + ") - 4, g); }\n")
    rec = "long get(long h);\nlong use(int *p, int *g);\n" + body.replace("{7, a}", "{8, a}")
    img = original(CALLEES + body, TARGET)
    sigs = {img.symbols["get"]: Signature(8, [8], no_stack_reads=True),
            img.symbols["use"]: Signature(8, [8, 8], no_stack_reads=True)}
    r = _pair(img, "f", rec, Signature(8, [4, 8]), sigs, ["get", "use"]).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)
