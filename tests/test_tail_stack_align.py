"""A tail-call target's alignment `push rax` seen as an undeclared stack argument (coverage gap G8, zlib pilot).

deflateInit2_ (8 parameters) tail-calls deflateReset, which starts `push rbp; push rbx; push rax` and calls
deflateResetKeep without setting R9. The pipeline's strict pass gives a callee whose prototype is not proven all
six argument registers, so R9 counts as the target passing its own last parameter on, and the run of slots above
the stack pointer at that call is compared outright as undeclared stack arguments (equiv.Differ._stack_parts). Slot
0 is the `push rax` slot: it holds the jumper's RAX, a leftover, so the target check called the target "not a C
function". A refuter already leaves out a slot holding the jumper's RAX untouched when the slot is a "stack" twin
(compiled C stores there only values it has); it now does the same for a slot compared outright, so a function entry
rests on A17 (with the reason in its line) instead of being refused. Guards: a slot holding another leftover (R10)
is still a dependence, and the full check (code with no symbol) still compares the slot.
"""

from __future__ import annotations

import pytest

from drdoom import borrow_ni
from drdoom.arch import X86_64
from drdoom.symex import Signature as S
from tests.helpers import tail_target
from tests.test_holes_f2 import asm

JUMPER = S(8, [8] * 8)          # the jumper takes stack arguments, as deflateInit2_ does


def _check(code: str, refute: bool):
    return tail_target(X86_64, asm(code), sig=JUMPER, nargs=None, refute=refute)


PUSH_RAX = "push rax; movabs r11, 0x5000; call r11; pop rcx; ret"


def test_refuter_leaves_out_the_jumpers_rax_in_an_undeclared_stack_argument():
    out = _check(PUSH_RAX, refute=True)
    assert out.verdict == borrow_ni.INDEPENDENT and not out.exact, out
    assert "push rax" in out.why, out.why


@pytest.mark.parametrize("code", ["push r10; movabs r11, 0x5000; call r11; pop rcx; ret",
                                  "sub rsp, 8; mov qword ptr [rsp], r10; movabs r11, 0x5000; call r11; "
                                  "add rsp, 8; ret"])
def test_refuter_still_counts_another_leftover_in_that_slot(code):
    out = _check(code, refute=True)
    assert out.verdict == borrow_ni.DEPENDS and "R10" in out.why, out


def test_full_check_still_compares_the_slot():
    out = _check(PUSH_RAX, refute=False)
    assert out.verdict == borrow_ni.DEPENDS and "stack argument 0" in out.why and "RAX" in out.why, out
