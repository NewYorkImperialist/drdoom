"""Coordinator's red team of the X1 fix (tests/test_a6_launder.py): laundering shapes the fix's own tests don't
use. Each original returns x; against `return x + 1` none may be PROVEN or BOUNDED.

  * frame table: the identity table is built in the function's own frame (256 byte stores), so the laundering
    reads go through the store chain, whose address comparisons are equalities with a laundered index;
  * table through a pointer: the read-only table is reached through a pointer loaded from .data, so the index
    is a loaded value plus bits of the stack pointer;
  * nibbles: a 16-entry table indexed by 4-bit pieces of the stack address.

Before the fix (db4c159) nibbles was PROVEN; the other two were already not proven then (kept as guards).
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from tests.test_a6_launder import ENTRY, NOT_PROVED, PLUS_ONE, RETURN, _prove

pytestmark = pytest.mark.slow

FRAME = 0x128       # [rsp+8]: x; [rsp+0x20, +0x120): the table
FRAME_ENTRY = (f" sub rsp, {FRAME}\\n mov [rsp+8], rdi\\n"
               + "".join(f" mov byte ptr [rsp+{0x20 + i}], {i}\\n" for i in range(256))
               + " lea rax, [rsp+8]\\n xor ecx, ecx\\n")
FRAME_STEPS = "".join(f" shl rcx, 8\\n mov rdx, rax\\n shr rdx, {8 * j}\\n movzx edx, dl\\n"
                      " movzx edx, byte ptr [rsp + rdx + 0x20]\\n or rcx, rdx\\n" for j in range(7, -1, -1))
FRAME_TABLE = FRAME_ENTRY + FRAME_STEPS + f" mov rax, [rcx]\\n add rsp, {FRAME}\\n ret\\n"

PTR_DATA = ('".section .rodata\\nident:\\n' + "".join(f".byte {i}\\n" for i in range(256))
            + '.data\\n.p2align 3\\nidentp:\\n.quad ident\\n.text\\n"\n')
PTR_STEPS = " mov rsi, [identp]\\n" + "".join(
    f" shl rcx, 8\\n mov rdx, rax\\n shr rdx, {8 * j}\\n movzx edx, dl\\n movzx edx, byte ptr [rsi + rdx]\\n"
    " or rcx, rdx\\n" for j in range(7, -1, -1))
PTR_TABLE = ENTRY + PTR_STEPS + " mov rax, [rcx]\\n" + RETURN

NIB_DATA = '".section .rodata\\nnib:\\n' + "".join(f".byte {i}\\n" for i in range(16)) + '.text\\n"\n'
NIB_STEPS = "".join(f" shl rcx, 4\\n mov rdx, rax\\n shr rdx, {4 * j}\\n and edx, 15\\n"
                    " movzx edx, byte ptr [nib + rdx]\\n or rcx, rdx\\n" for j in range(15, -1, -1))
NIBBLES = ENTRY + NIB_STEPS + " mov rax, [rcx]\\n" + RETURN

CASES = {"frame table": (FRAME_TABLE, '""\n'), "table through a pointer": (PTR_TABLE, PTR_DATA),
         "nibbles": (NIBBLES, NIB_DATA)}


@pytest.mark.parametrize("name", list(CASES))
def test_more_laundering_shapes_are_not_proven(name):
    body, data = CASES[name]
    r = _prove(body, PLUS_ONE, data)
    assert r.verdict not in NOT_PROVED, (r.verdict, r.relaxed, r.reason)
