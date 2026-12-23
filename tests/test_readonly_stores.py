"""Item 2c: a store into read-only data or code crashes on hardware, so the prover must not let it land.

Each version records, per path, the condition under which a store hits a read-only range (and how many
calls it had made by then). Both versions crash at the same point -> equal (only the calls before the
crash are observable); one crashes and the other doesn't -> a difference. The replay treats such a store
as a crash too, so counterexamples reproduce.
"""
from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove_and_replay

TABLE = 0x300000
RO = [(TABLE, bytes([7, 0, 0, 0, 9, 0, 0, 0]))]


def _a64(*words: int) -> bytes:
    return b"".join(w.to_bytes(4, "little") for w in words)


def _check(arch, a: bytes, b: bytes, sig):
    return equiv.check(arch, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), sig, rodata=RO)


# x86-64: mov dword [rdi], 0 ; mov eax, [0x300000] ; ret   vs   load first, then store.
X86_STORE_LOAD = bytes.fromhex("c70700000000" "8b042500003000" "c3")
X86_LOAD_STORE = bytes.fromhex("8b042500003000" "c70700000000" "c3")
# arm64: mov x8,#0x300000 ; str wzr,[x0] ; ldr w0,[x8] ; ret   vs   ldr w9,[x8] ; str wzr,[x0] ; mov w0,w9
A64_STORE_LOAD = _a64(0xd2a00608, 0xb900001f, 0xb9400100, 0xd65f03c0)
A64_LOAD_STORE = _a64(0xd2a00608, 0xb9400109, 0xb900001f, 0x2a0903e0, 0xd65f03c0)


@pytest.mark.parametrize("arch,a,b", [(X86_64, X86_STORE_LOAD, X86_LOAD_STORE),
                                      (AARCH64, A64_STORE_LOAD, A64_LOAD_STORE)], ids=["x86_64", "aarch64"])
def test_store_into_table_crashes_in_both_orders(arch, a, b):
    """Was a false alarm: the model let *p = 0 overwrite the table when p points at it, so the two orders
    returned different values. On hardware both crash there (before or after the load), so they agree."""
    r = _check(arch, a, b, S(4, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_store_into_table_vs_none_differs():
    """A always writes into the table (always crashes); B returns 0: a difference, never vacuously PROVEN."""
    a = bytes.fromhex("c704250000300001000000" "31c0" "c3")   # mov dword [0x300000], 1 ; xor eax,eax ; ret
    b = bytes.fromhex("31c0" "c3")
    r = _check(X86_64, a, b, S(4, []))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


def test_crash_before_vs_after_call_differs():
    """Both crash on the same store, but A calls the callee first: the call is observable, so they differ."""
    # A: push rbx ; mov rbx, rdi ; movabs r11, 0x200000 ; call r11 ; mov dword [rbx], 0 ; xor eax,eax ; pop rbx ; ret
    a = bytes.fromhex("53" "4889fb" "49bb0000200000000000" "41ffd3" "c70300000000" "31c0" "5b" "c3")
    # B: push rbx ; mov rbx, rdi ; mov dword [rdi], 0 ; movabs r11, 0x200000 ; call r11 ; xor eax,eax ; pop rbx ; ret
    b = bytes.fromhex("53" "4889fb" "c70700000000" "49bb0000200000000000" "41ffd3" "31c0" "5b" "c3")
    r = _check(X86_64, a, b, S(4, [8]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-macho"])
def test_rewrite_of_const_table_is_a_crash(target):
    """Was wrongly PROVEN: the original rewrites a const table entry with its own value, so the model's
    memory never changes, but on hardware the store crashes every time. The recovery just returns. The
    counterexample must reproduce in the emulator, which now treats the store as a crash."""
    orig = original("static const int T[4] = {1, 2, 3, 4};\n"
                    "int f(int i) { volatile int *q = (volatile int *)T; q[0] = q[0]; return i; }\n", target)
    res, diffs, _ = prove_and_replay(orig, "f", "int f(int i) { return i; }\n", S(4, [4]), {}, [], fuzz=20)
    assert res.verdict == COUNTEREXAMPLE, (res.verdict, res.reason)
    assert diffs, "the counterexample must reproduce in the emulator"
    assert any("fault" in d for d in diffs), diffs


def test_store_wrapping_past_top_of_memory_hits_low_read_only_range():
    """arm64 Mach-O code starts at address 0. An 8-byte store at 2**64 - 4 wraps onto bytes 0-3, the same
    bytes the two 4-byte stores of the other version reach: both crash, so they agree (a missed wrap made
    only the split version crash)."""
    a = bytes.fromhex("48c70700000000" "c3")                    # mov qword [rdi], 0 ; ret
    b = bytes.fromhex("c70700000000" "c7470400000000" "c3")     # mov dword [rdi], 0 ; mov dword [rdi+4], 0 ; ret
    r = equiv.check(X86_64, equiv.Version(a, 0x100000, "original"),
                    equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), S(0, [8]), rodata=[(0, bytes(16))])
    assert r.verdict == PROVEN, (r.verdict, r.reason)
