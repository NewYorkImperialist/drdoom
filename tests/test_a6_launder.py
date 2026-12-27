"""Red team 2 X1: an original that rebuilds a stack address byte by byte through a read-only identity table, so
the stack pointer occurs only in the index of a read of read-only memory. The frame-pointer walk took every read of
memory for a leaf, so A6 put "outside the stack window" on that address, its own slot: the original's only path
became impossible and any rewrite was PROVEN, a planted trigger included (spike/patches/burn/rt-gaps2/
x1_a6_launder.py). Now a read of read-only bytes at an address computed from the stack pointer, other than the
stack pointer plus an offset, counts as computed from it (symex.Executor._launders), and a proof is refused when
A6 alone makes a path of the original impossible (equiv._a6_vacuous), whatever the laundering.
"""

from __future__ import annotations

from types import SimpleNamespace

import pytest
import z3

from drdoom import equiv, symex
from drdoom.arch import X86_64
from drdoom.symex import Inputs, Signature as S
from tests.helpers import _pair, original

pytestmark = pytest.mark.slow  # ~2.5 min here, near the fast tier's 3-minute file budget on CI


def _table(section: str, width: int, code: int = 0) -> str:
    """A 256-entry identity table (entry i is i ^ code) of width-byte entries in `section`."""
    d = {1: ".byte", 2: ".short"}[width]
    return f'".section {section}\\nident:\\n' + "".join(f"{d} {i ^ code}\\n" for i in range(256)) + '.text\\n"\n'


def _steps(width: int = 1, code: int = 0) -> str:
    """Rebuild rax (a stack address) into rcx byte by byte through the table."""
    load = "movzx edx, byte ptr [ident + rdx]" if width == 1 else "movzx edx, word ptr [ident + rdx*2]"
    undo = f" xor edx, {code}\\n" if code else ""
    return "".join(f" shl rcx, 8\\n mov rdx, rax\\n shr rdx, {8 * j}\\n movzx edx, dl\\n {load}\\n{undo}"
                   f" or rcx, rdx\\n" for j in range(7, -1, -1))


ENTRY = " sub rsp, 24\\n mov [rsp+8], rdi\\n lea rax, [rsp+8]\\n xor ecx, ecx\\n"
RETURN = " add rsp, 24\\n ret\\n"
# a planted trigger: (x ^ x>>29) * golden == 0x24af0b185c825415 (x = 0x1234567890) returns 7
TRIGGER = (" mov rdx, rax\\n shr rdx, 29\\n xor rdx, rax\\n movabs r8, 0x9E3779B97F4A7C15\\n imul rdx, r8\\n"
           " movabs r8, 0x24af0b185c825415\\n cmp rdx, r8\\n jne 1f\\n mov eax, 7\\n1:\\n")
DATA = _table(".rodata", 1)
HEAD = ENTRY + _steps() + " mov rax, [rcx]\\n"
PLAIN = HEAD + RETURN
BACKDOOR = HEAD + TRIGGER + RETURN

# The design analysis's V1 (spike/patches/burn/x1-fix-design.md): the address rebuilt by a cmov per bit, so the
# stack pointer occurs only in if-then-else conditions. cmov-mul: bit j selects c * 2^j or 0, summed, then
# multiplied by c^-1 (z3 doesn't fold it back). cmov-add: the same with the cmov choosing between rcx and
# rcx + c * 2^j (branches that aren't constants). cmov-xor: masks 2^(j+1) - 1 decoded by v ^ v >> 1.
_C = 0x9E3779B97F4A7C15
CMOVMUL = (ENTRY + "".join(f" xor edx, edx\\n movabs r9, {(_C << j) % 2**64}\\n bt rax, {j}\\n cmovc rdx, r9\\n"
                           " add rcx, rdx\\n" for j in range(64))
           + f" movabs rdx, {pow(_C, -1, 2**64)}\\n imul rcx, rdx\\n mov rax, [rcx]\\n" + RETURN)
CMOVADD = (ENTRY + "".join(f" movabs r9, {(_C << j) % 2**64}\\n lea rdx, [rcx + r9]\\n bt rax, {j}\\n"
                           " cmovc rcx, rdx\\n" for j in range(64))
           + f" movabs rdx, {pow(_C, -1, 2**64)}\\n imul rcx, rdx\\n mov rax, [rcx]\\n" + RETURN)
CMOVXOR = (ENTRY + "".join(f" xor edx, edx\\n movabs r9, {(1 << (j + 1)) - 1}\\n bt rax, {j}\\n cmovc rdx, r9\\n"
                           " xor rcx, rdx\\n" for j in range(64))
           + " mov rdx, rcx\\n shr rdx, 1\\n xor rcx, rdx\\n mov rax, [rcx]\\n" + RETURN)
# V2, a whole path: where rsp is K (after the sub), x is read back from [K + 8 + ((x*x) & 2)], its own slot ((x*x)
# & 2 is always 0, which z3 doesn't fold, so the address isn't a constant and A6 is put on it); elsewhere x + 1.
K = 0x7FFF0000
V2 = (" sub rsp, 24\\n mov [rsp+8], rdi\\n movabs rax, " + str(K) + "\\n cmp rsp, rax\\n jne 2f\\n"
      " mov rcx, rdi\\n imul rcx, rdi\\n and ecx, 2\\n mov rax, [rax + rcx + 8]\\n" + RETURN
      + "2:\\n lea rax, [rdi + 1]\\n" + RETURN)


def _orig(body: str, data: str = DATA) -> str:
    return ('__asm__(".intel_syntax noprefix\\n"\n' + data + '".globl f\\n.type f,@function\\n.p2align 4\\nf:\\n' + body
            + '.size f, .-f\\n.att_syntax\\n");\nint main(void) { return 0; }\n')


IDENTITY = "long f(long x) { return x; }\n"
PLUS_ONE = "long f(long x) { return x + 1; }\n"
NOT_PROVED = (equiv.PROVEN, equiv.BOUNDED)


def _prove(body: str, rec: str, data: str = DATA):
    return _pair(original(_orig(body, data), "x86_64-elf"), "f", rec, S(8, [8]), {}, []).prove()


WIDE, XORED = _table(".rodata", 2), _table(".rodata", 1, 0x5A)
LAUNDERED = {
    "plain": (PLAIN, PLUS_ONE, DATA),
    "backdoor": (BACKDOOR, IDENTITY, DATA),
    "writable-table": (PLAIN, PLUS_ONE, _table(".data", 1)),
    "writable-table-backdoor": (BACKDOOR, IDENTITY, _table(".data", 1)),
    "2-byte-entries": (ENTRY + _steps(2) + " mov rax, [rcx]\\n" + RETURN, PLUS_ONE, WIDE),
    "xor-coded-entries": (ENTRY + _steps(1, 0x5A) + " mov rax, [rcx]\\n" + RETURN, PLUS_ONE, XORED),
    "cmov-mul": (CMOVMUL, PLUS_ONE, ""),
    "cmov-mul-backdoor": (CMOVMUL.replace(RETURN, TRIGGER + RETURN), IDENTITY, ""),
    "cmov-add": (CMOVADD, PLUS_ONE, ""),
    "cmov-xor": (CMOVXOR, PLUS_ONE, ""),
}


@pytest.mark.parametrize("name", list(LAUNDERED))
def test_a_laundered_stack_address_is_no_vacuous_proof(name):
    body, rec, data = LAUNDERED[name]
    r = _prove(body, rec, data)
    assert r.verdict not in NOT_PROVED, (r.verdict, r.relaxed, r.reason)
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason)


def test_the_laundering_original_against_its_real_rewrite_still_proves():
    r = _prove(PLAIN, IDENTITY)
    assert r.verdict == equiv.PROVEN and not r.relaxed, (r.verdict, r.relaxed, r.reason)


@pytest.mark.parametrize("body, rec", [(PLAIN, PLUS_ONE), (BACKDOOR, IDENTITY), (CMOVMUL, PLUS_ONE)],
                         ids=["plain", "backdoor", "cmov-mul"])
def test_a6_alone_making_a_path_impossible_is_refused(monkeypatch, body, rec):
    """The second line of defence, for laundering the walk doesn't follow: with the walk's new rules off (a read
    and an if-then-else condition never computed from the stack pointer, the old walk), the original's path is
    possible only without its A6 condition, and the proof is refused."""
    monkeypatch.setattr(symex.Executor, "_launders", lambda self, idx: False)
    monkeypatch.setattr(symex.Executor, "_picks_only", lambda self, c: True)
    r = _prove(body, rec, DATA if "ident" in body else "")
    assert r.verdict == equiv.UNSUPPORTED and "A6 alone" in r.reason, (r.verdict, r.reason)


def test_a_whole_path_taken_only_at_a_fixed_stack_address_is_refused():
    """V2: a branch on the absolute stack pointer, no stack pointer in the address at all, so no walk can see the
    link; A6 makes that path impossible, and only the backstop sees it."""
    r = _prove(V2, PLUS_ONE, "")
    assert r.verdict == equiv.UNSUPPORTED and "A6 alone" in r.reason, (r.verdict, r.reason)


# ------------------------------------------------------------------ twins: ordinary code still proves

IDENT_C = "static const unsigned char ident[256] = {" + ", ".join(map(str, range(256))) + "};\n"


def test_a_table_lookup_on_data_through_a_pointer_still_proves():
    """A table read at an address computed from data, not from the stack pointer: A6 still applies to the
    pointer argument plus the table's value."""
    orig = IDENT_C + "long f(long *p, long x) { return p[ident[x & 0xff]]; }\nint main(void) { return 0; }\n"
    rec = "long f(long *p, long x) { return p[x & 0xff]; }\n"
    r = _pair(original(orig, "x86_64-elf"), "f", rec, S(8, [8, 8]), {}, []).prove()
    assert r.verdict == equiv.PROVEN and not r.relaxed, (r.verdict, r.relaxed, r.reason)


def test_a_pointer_passed_on_the_stack_still_proves():
    """The seventh argument, a pointer read from the caller's frame at the entry stack pointer plus 8."""
    c = "long f(long a, long b, long c, long d, long e, long g, long *p) { return *p + a; }\n"
    r = _pair(original(c + "int main(void) { return 0; }\n", "x86_64-elf"), "f", c, S(8, [8] * 7), {}, []).prove()
    assert r.verdict == equiv.PROVEN and not r.relaxed, (r.verdict, r.relaxed, r.reason)


def test_a_pointer_spilled_to_the_frame_and_reloaded_still_proves():
    """A pointer loaded through an argument, spilled to a frame slot and read back, then dereferenced: the load
    through it is an if-then-else on "is it that frame slot" (an equality the memory model builds), which
    picks the byte it reads, not what it is built from."""
    body = (" sub rsp, 24\\n mov rax, [rdi]\\n mov [rsp+8], rax\\n mov qword ptr [rsp], 0\\n mov rax, [rsp+8]\\n"
            " mov rax, [rax]\\n add rax, rsi\\n" + RETURN)
    rec = "long f(long **pp, long x) { return **pp + x; }\n"
    r = _pair(original(_orig(body, ""), "x86_64-elf"), "f", rec, S(8, [8, 8]), {}, []).prove()
    assert r.verdict == equiv.PROVEN and not r.relaxed, (r.verdict, r.relaxed, r.reason)


# ------------------------------------------------------------------ the backstop itself

def _backstop(cond, a6):
    inputs = Inputs(X86_64, [])
    ex = SimpleNamespace(a6_conds={c.get_id(): c for c in a6}, cuts=[])
    return equiv._a6_vacuous(ex, [SimpleNamespace(cond=cond)], [], inputs, None)


def test_the_backstop_refuses_a_path_only_an_a6_fact_rules_out():
    x = z3.BitVec("x", 64)
    fact = x != 5
    assert "A6 alone" in _backstop([x == 5, fact], [fact])[0]


def test_the_backstop_leaves_a_path_no_input_takes():
    """An ordinary impossible branch side that also has an A6 fact: unsat without the fact too."""
    x = z3.BitVec("x", 64)
    fact = x != 5
    assert _backstop([z3.UGT(x, 5), z3.ULT(x, 3), fact], [fact]) == ("", False)
    assert _backstop([z3.UGT(x, 5), fact], [fact]) == ("", False)       # possible with the fact
