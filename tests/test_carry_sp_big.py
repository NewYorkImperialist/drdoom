"""Coverage gap G10: a big stored value taken for a stored frame pointer.

fill_window (zlib pilot) was refused with "before call 6 a pointer into this function's own stack frame is stored
to memory the callee can read": the value stored was its hash-chain update, an if-then-else over every earlier
store for each byte it loads, more than the 20000 subterms _may_carry_sp walks before answering "yes, too big to
tell". Executor._carries_sp now walks terms of any size (each subterm once, kept across questions). Guard: a big
value with the stack pointer in it is still refused.
"""

from __future__ import annotations

import z3

from drdoom import equiv, symex
from drdoom.arch import X86_64
from tests.test_holes_f2 import asm

# 40 stores through one pointer, then 10 loads through another: each loaded byte is an if-then-else over the 320
# stored bytes, so their sum has more than 25000 if-then-else subterms in value positions. The sum goes to memory
# through a third pointer, then a call.
STORES = "; ".join(f"mov qword ptr [rdi + {8 * k}], rdx" for k in range(40))
LOADS = "mov rax, qword ptr [rsi]; " + "; ".join(f"add rax, qword ptr [rsi + {8 * k}]" for k in range(1, 10))
CALL = "sub rsp, 8; movabs r11, 0x5000; call r11; add rsp, 8; ret"


def _check(extra: str = ""):
    code = asm(f"{STORES}; {LOADS}; {extra}mov qword ptr [rcx], rax; {CALL}")
    return equiv.check(X86_64, equiv.Version(code, 0x100000, "original"),
                       equiv.Version(code, equiv.RECOMPILED_BASE, "recompiled"), symex.Signature(0, [8, 8, 8, 8]),
                       callee_sigs={0x5000: symex.Signature(0, [], trusted=True)})


def test_the_old_walk_gave_up_on_this_value(monkeypatch):
    """What the test is about: the stored sum is past _may_carry_sp's limit (so the old answer was "yes")."""
    seen = []
    orig = symex.Executor._check_call

    def spy(self, st, *a, **k):
        if self.tag == "A":
            seen.extend(sv for _, sv, _ in st.mem.stores)
        return orig(self, st, *a, **k)
    monkeypatch.setattr(symex.Executor, "_check_call", spy)
    _check()
    sp0 = z3.BitVec("in_RSP", 64)
    assert any(symex._may_carry_sp(sv, sp0) for sv in seen)                     # gave up: "too big to tell"
    assert not any(symex._may_carry_sp(sv, sp0, limit=10**7) for sv in seen)    # walked in full: no stack pointer


def test_a_big_stored_value_without_the_stack_pointer_is_proven():
    r = _check()
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)


def test_a_big_stored_value_with_the_stack_pointer_is_still_refused():
    r = _check("add rax, rsp; ")
    assert r.verdict == equiv.UNSUPPORTED and "own stack frame is stored" in r.reason, (r.verdict, r.reason)
