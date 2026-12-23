"""The second replay review (spike/review/REPLAY-FIX-REVIEW.md): each repro in spike/review/replayfix/ as a test.

Hand-written x86-64 through the real verify.Pair (the stand-in images of tests/test_replay_model.py), and
replay.execute on hand-made scenarios.
"""

from __future__ import annotations

import random

from drdoom import replay
from drdoom.arch import X86_64
from drdoom.symex import Signature
from tests.test_replay_model import A_BASE, pair

SP = 0x7100_0000_0008
RET = (0x5000_0000_0000).to_bytes(8, "little")


def _run_x86(code_text: str, regs: dict[str, int], mem=lambda a: 0x77, overrides=None, rodata=()):
    from tests.test_replay_model import asm
    code = asm(code_text)
    rng = [(A_BASE, A_BASE + len(code))]
    sp = regs.get("RSP", SP)
    full = {r: 0 for r in X86_64.seeded}
    full.update(RSP=sp, **regs)
    sc = replay.Scenario(full, lambda a: RET[a - sp] if sp <= a < sp + 8 else mem(a), [],
                         overrides=dict(overrides or {}))
    segs = [(A_BASE, code)] + [(a, d) for a, d in rodata]
    ro = rng + [(a, a + len(d)) for a, d in rodata]
    return replay.execute(X86_64, segs, A_BASE, sc, {}, set(), protect=rng, fixed=ro, readonly=ro)


# ------------------------------------------------------------------------------------------ X5 / X8 / X11

# int second(struct node *n) { return n->next->v; }
CHASE = "  mov rax, qword ptr [rdi]\n  mov eax, dword ptr [rax+8]\n  ret\n"


def test_pointer_chasing_code_keeps_its_conclusive_runs():
    """X5: a pointer loaded from memory nobody wrote is not a reason to drop the run (was 0 of 500 on x86)."""
    fz = pair(CHASE, CHASE, Signature(4, [8])).fuzz(200)
    assert fz.ok, fz.failure
    assert fz.conclusive >= 150, fz


def test_difference_after_a_loaded_pointer_is_found():
    """X8: return c ? 0 : n->next->v + 1, recovered with + 2. The difference is only on the path that follows
    a loaded pointer; the runs there must be compared, not dropped."""
    a = ("  xor eax, eax\n  test esi, esi\n  jne 1f\n  mov rax, qword ptr [rdi]\n  mov eax, dword ptr [rax+8]\n"
         "  inc eax\n1:\n  ret\n")
    b = a.replace("inc eax", "add eax, 2")
    fz = pair(a, b, Signature(4, [8, 4])).fuzz(500)
    assert not fz.ok and "return value" in fz.failure[0], fz


def test_high_address_that_aliases_nothing_is_conclusive():
    """A store and a load through the same address above 2^52 (the emulator cuts it to 52 bits, but nothing
    else in the run uses that cut page): an ordinary access."""
    hi = 0x1234_5000_0000_0100
    run = _run_x86("  mov dword ptr [rdi], 0x5a5a\n  mov eax, dword ptr [rdi]\n  ret\n", {"RDI": hi})
    assert run.error is None and run.emulator_limit is None, run
    assert run.regs["RAX"] & 0xFFFFFFFF == 0x5A5A


def test_two_full_addresses_cut_to_one_page_are_inconclusive():
    lo = replay.HEAP + 0x100
    run = _run_x86("  mov dword ptr [rdi], 0\n  mov eax, dword ptr [rsi]\n  ret\n",
                   {"RDI": lo + (3 << 52), "RSI": lo})
    assert run.emulator_limit is not None and run.limit_kind == replay.LIMIT_HIGH, run


def test_high_address_cut_into_a_pinned_byte_or_an_image_is_inconclusive():
    lo = replay.HEAP + 0x100
    run = _run_x86("  mov eax, dword ptr [rdi]\n  ret\n", {"RDI": lo + (1 << 52)}, overrides={lo: 0x11})
    assert run.emulator_limit is not None, run
    ro = 0x402000
    run = _run_x86("  mov eax, dword ptr [rdi]\n  ret\n", {"RDI": ro + (5 << 52)}, rodata=[(ro, bytes(16))])
    assert run.emulator_limit is not None, run


def test_store_to_read_only_plus_2_52_is_not_a_read_only_crash():
    """X11a: the read-only check runs on the full address; the cut one lands on read-only data, which is
    aliasing (inconclusive), not a crash the prover would never see."""
    ro = 0x402000
    run = _run_x86("  mov dword ptr [rdi], 0\n  ret\n", {"RDI": ro + (1 << 52)}, rodata=[(ro, bytes(16))])
    assert run.fault_kind is None, run
    assert run.emulator_limit is not None, run
    real = _run_x86("  mov dword ptr [rdi], 0\n  ret\n", {"RDI": ro}, rodata=[(ro, bytes(16))])
    assert real.fault_kind == replay.FAULT_RO and real.emulator_limit is None, real


def test_store_to_frame_plus_2_52_is_inconclusive():
    """X11b: a cut address in the frame window is checked too."""
    run = _run_x86("  mov dword ptr [rdi], 0\n  mov eax, dword ptr [rsp-0x20]\n  ret\n",
                   {"RDI": SP - 0x20 + (1 << 52)})
    assert run.emulator_limit is not None, run


def test_counterexample_pinned_above_2_52_stays_inconclusive():
    hi = 0x1234_5000_0000_0100
    run = _run_x86("  mov eax, dword ptr [rdi]\n  ret\n", {"RDI": hi}, overrides={hi: 0x11})
    assert run.emulator_limit is not None, run


def test_unwritten_memory_holds_pointer_like_words():
    """Random memory gives canonical user-space pointers (below 2^47) much of the time, so code that follows
    a loaded pointer reaches ordinary memory; the other words keep full 64-bit variety."""
    sc = replay.random_scenario(X86_64, random.Random(7))
    words = [int.from_bytes(bytes(sc.mem(a + i) for i in range(8)), "little")
             for a in range(replay.HEAP, replay.HEAP + 8 * 2000, 8)]
    low = sum(1 for w in words if 0 < w < 1 << 47)
    assert low >= len(words) // 2, low
    assert sum(1 for w in words if w >> 52) >= len(words) // 5
    other = replay.random_scenario(X86_64, random.Random(8))
    assert any(sc.mem(a) != other.mem(a) for a in range(replay.HEAP, replay.HEAP + 64))
