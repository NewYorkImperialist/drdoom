"""A call through a struct field taken for a possible self-call (coverage gap G2, zlib pilot).

deflateEnd calls `strm->zfree(strm->opaque, ...)` five times. The recompiled version gets no A6 facts (its
accesses must add no assumption), so the memory model keeps the branches where `strm + 0x48` lands on one of its
own stack slots, which hold constants: the return addresses of its earlier calls. Executor._read_only_target took
the target for "made of constants and read-only data" on those branches, and with zlib's 9 KB of read-only data
the solver could not rule out an entry within its budget: "the function calls itself other than by a direct call".
Such a byte is loaded from the stack, writable memory, through a pointer the function didn't compute from its stack
pointer: the documented assumption already takes such a pointer not to reach the function itself, so those
branches are no longer followed. Guards: a call through a read-only table holding the function's own entry is
still refused (tests/test_sysreg3_fixes.py), and a table in the function's own frame read at a computed index
(a pointer computed from the stack pointer) is still followed.
"""

from __future__ import annotations

import pytest

from drdoom import equiv, symex
from drdoom.arch import X86_64
from drdoom.equiv import check
from drdoom.symex import Signature as S
from tests.helpers import prove
from tests.test_holes_f2 import asm as x86_asm

pytestmark = pytest.mark.slow  # ~2.5-3.5 min, over the fast tier's 3-minute file budget on CI

# A big constant table, as zlib's crc tables are: the read-only facts every query carries.
TABLE = "const unsigned long long big_table[1200] = {" + ", ".join(str(i * 2654435761 % 2**64) for i in range(1200)) + "};\n" \
        "unsigned long long look(unsigned i) { return big_table[i % 1200]; }\n"

STRUCT = """typedef struct { void *pad[7]; void *state; void *(*zalloc)(void *, unsigned, unsigned);
                 void (*zfree)(void *, void *); void *opaque; } z;
"""
END = STRUCT + """int end(z *s) {
    if (!s || !s->zfree) return -2;
    void **st = s->state;
    if (st[2]) s->zfree(s->opaque, st[2]);
    if (st[3]) s->zfree(s->opaque, st[3]);
    s->zfree(s->opaque, st);
    s->state = 0;
    return 0;
}
"""


def _pointer_calls(monkeypatch) -> dict:
    """{executor tag: number of pointer calls taken for read-only-made targets}, recorded at may_call."""
    seen: dict = {}
    orig = symex.Executor.may_call

    def may_call(self, entries):
        seen[self.tag] = len(self.pointer_calls)
        return orig(self, entries)
    monkeypatch.setattr(symex.Executor, "may_call", may_call)
    return seen


def test_calls_through_a_struct_field_are_ordinary_calls(monkeypatch):
    from tests.helpers import original
    img = original(TABLE + END, "x86_64-elf")
    seen = _pointer_calls(monkeypatch)
    r = prove(img, "end", END, S(4, [8]))
    assert "calls itself" not in r.reason and r.verdict != equiv.UNSUPPORTED, (r.verdict, r.reason)
    assert seen.get("B") == 0 and seen.get("A") == 0, seen


# ---- guards: what can reach the function itself is still asked about

G = 0x200000


def test_a_table_in_its_own_frame_is_still_followed(monkeypatch):
    """The function keeps {its own entry, another function} in its frame and calls through [rsp + 8*(n & 1)]: a
    pointer computed from its stack pointer, so the slots it reads are followed (the target is taken as made of
    constants and asked about), in both versions. Never PROVEN (as before the change: the prover finds the
    difference the call of the original's entry makes)."""
    def version(frame: int) -> bytes:
        return x86_asm(f"test rdi, rdi; jnz 1f; xor eax, eax; ret; 1: sub rsp, {frame}; "
                       "mov rax, 0x100000; mov qword ptr [rsp], rax; mov rax, 0x300000; mov qword ptr [rsp+8], rax; "
                       "lea rdi, [rdi - 1]; mov eax, edi; and eax, 1; call qword ptr [rsp + 8*rax]; "
                       f"add rsp, {frame}; ret")
    seen = _pointer_calls(monkeypatch)
    r = check(X86_64, equiv.Version(version(24), 0x100000, "original"),
              equiv.Version(version(40), equiv.RECOMPILED_BASE, "recompiled"), S(8, [8]),
              rodata=[(G, b"\0" * 8)])
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)
    assert seen.get("A") == 1 and seen.get("B") == 1, seen
