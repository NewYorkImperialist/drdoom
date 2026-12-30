"""The emulator's model of a call matches the prover's (replay review, F1-F14).

Hand-written x86-64 for both versions (assembled with llvm-mc), run through the real verify.Pair with
stand-in images: original at 0x400000, recovered at 0x6000_0000_0000. Each case is one of the review's
repros.
"""

from __future__ import annotations

import subprocess
import tempfile
import time
from pathlib import Path
from types import SimpleNamespace as NS

import pytest

from drdoom import build, equiv, replay, verify
from drdoom.arch import X86_64
from drdoom.symex import Signature

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

A_BASE, B_BASE = 0x400000, 0x6000_0000_0000
H, G, RO = 0x401000, 0x404000, 0x402000          # a callee, a global, read-only data (outside both functions)


def _tool(name: str) -> str:
    try:
        return str(build.tool(name))
    except Exception:  # noqa: BLE001
        pytest.skip(f"{name} not found")


def asm(text: str) -> bytes:
    d = Path(tempfile.mkdtemp(prefix="drdoom-replay-asm-"))
    (d / "x.s").write_text(".intel_syntax noprefix\n.text\n" + text + "\n")
    subprocess.run([_tool("llvm-mc"), "-triple=x86_64-linux-gnu", "-filetype=obj", "-o", str(d / "x.o"),
                    str(d / "x.s")], check=True)
    rel = subprocess.run([_tool("llvm-readelf"), "-r", str(d / "x.o")], capture_output=True, text=True).stdout
    assert "R_X86_64" not in rel, rel       # calls go through `movabs rax, target; call rax`
    subprocess.run([_tool("llvm-objcopy"), "-O", "binary", "--only-section=.text", str(d / "x.o"),
                    str(d / "x.bin")], check=True)
    return (d / "x.bin").read_bytes()


def _seg(addr, data, executable=True):
    return NS(addr=addr, data=data, writable=False, executable=executable)


def pair(a_text: str, b_text: str, sig: Signature, callee_sigs=None, rodata=()) -> verify.Pair:
    ca, cb = asm(a_text), asm(b_text)
    orig = NS(arch=X86_64, segments=[_seg(A_BASE, ca)] + [_seg(a, d, False) for a, d in rodata],
              rodata=list(rodata))
    rec = NS(image=NS(arch=X86_64, segments=[_seg(B_BASE, cb)], rodata=[]), base=B_BASE, code=cb)
    return verify.Pair(orig, A_BASE, ca, rec, sig, callee_sigs or {}, "f")


CALL_H = f"  movabs rax, {H:#x}\n  call rax\n"


# ----------------------------------------------------------------------------------------- F6

INDIRECT_A = """
  push rbx
  mov rax, rdi
  mov edi, esi
  xor r10d, r10d
  call rax
  inc eax
  pop rbx
  ret
"""
INDIRECT_B = """
  push rbx
  mov r11, rdi
  mov edi, esi
  mov r10, -1
  mov rax, 0x1234
  call r11
  inc eax
  pop rbx
  ret
"""


def test_call_through_a_function_pointer_is_a_callee():
    """F6: the emulator used to run whatever bytes were at the pointer; the two versions differ only in
    scratch registers the callee must not rely on, so fuzzing reported a false PROVER_BUG."""
    p = pair(INDIRECT_A, INDIRECT_B, Signature(4, [8, 4]))
    fz = p.fuzz(200)
    assert fz.ok, fz.failure
    assert fz.conclusive >= 190, fz


def test_wrong_result_after_an_indirect_call_is_found():
    p = pair(INDIRECT_A, INDIRECT_A.replace("inc eax", "add eax, 2"), Signature(4, [8, 4]))
    fz = p.fuzz(50)
    assert not fz.ok and fz.failing_run is not None and fz.failing_run < 5, fz
    assert "return value" in fz.failure[0]


def test_indirect_tail_jump_is_a_callee():
    """An indirect jump out of the function is a tail call (symex._indirect -> _tailcall)."""
    a = "  mov rax, rdi\n  mov edi, esi\n  xor r10d, r10d\n  jmp rax\n"
    b = "  mov r11, rdi\n  mov edi, esi\n  mov r10, -1\n  jmp r11\n"
    p = pair(a, b, Signature(4, [8, 4]))
    fz = p.fuzz(100)
    assert fz.ok and fz.conclusive >= 95, fz


# ------------------------------------------------------------------------------------- F14, F1

def test_memory_a_callee_sees_is_compared():
    """F14: g = 1; h(); g = 2 against a version that drops g = 1."""
    a = f"  push rbx\n  mov dword ptr [{G:#x}], 1\n{CALL_H}  mov dword ptr [{G:#x}], 2\n  pop rbx\n  ret\n"
    b = f"  push rbx\n{CALL_H}  mov dword ptr [{G:#x}], 2\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(0, []), {H: Signature(0, [])})
    fz = p.fuzz(20)
    assert not fz.ok and "memory seen by callee" in fz.failure[0], fz
    res = p.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, res
    rr = p.replay_report(res.counterexample)
    assert rr.conclusive and rr.diffs and "memory seen by callee" in rr.diffs[0], rr


def test_callee_changes_memory():
    """F1: the original reads global g after h(), the recovered version before it."""
    a = f"  push rbx\n{CALL_H}  mov eax, dword ptr [{G:#x}]\n  pop rbx\n  ret\n"
    b = f"  push rbx\n  mov ebx, dword ptr [{G:#x}]\n{CALL_H}  mov eax, ebx\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(4, []), {H: Signature(0, [])})
    fz = p.fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz
    # Same reads, different registers: still equal (what h leaves is the same for both versions).
    a2 = f"  push rbx\n{CALL_H}  mov ecx, dword ptr [{G:#x}]\n  mov eax, ecx\n  pop rbx\n  ret\n"
    ok = pair(a, a2, Signature(4, []), {H: Signature(0, [])}).fuzz(100)
    assert ok.ok and ok.conclusive >= 95, ok


def test_counterexample_callee_memory_replays():
    """A counterexample that says what callee k leaves in memory (Scenario.call_mem) replays it."""
    a = f"  push rbx\n{CALL_H}  mov eax, dword ptr [{G:#x}]\n  pop rbx\n  ret\n"
    b = f"  push rbx\n  mov ebx, dword ptr [{G:#x}]\n{CALL_H}  mov eax, ebx\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(4, []), {H: Signature(0, [])})
    cx = equiv.Counterexample({r: 0 for r in X86_64.seeded} | {"RSP": 0x7100_0000_0008}, 0,
                              {G + i: 0 for i in range(4)}, {0: 0}, ["return value"])
    cx.call_mem = {0: {G: 0x2A}}
    rr = p.replay_report(cx)
    assert rr.conclusive and rr.diffs == ["return value: original 0x2a, recovered 0x0"], rr
    # Without it, the callee leaves memory as it was, as before.
    del cx.call_mem
    assert p.replay_report(cx).diffs == []


def test_read_only_data_survives_a_call():
    """S1, replay side: a callee can't change read-only data, so reading it after a call is the same as the
    constant."""
    a = f"  push rbx\n{CALL_H}  mov eax, dword ptr [{RO:#x}]\n  pop rbx\n  ret\n"
    b = f"  push rbx\n{CALL_H}  mov eax, 0x2a\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(4, []), {H: Signature(0, [])}, rodata=[(RO, (42).to_bytes(4, "little"))])
    fz = p.fuzz(50)
    assert fz.ok and fz.conclusive >= 48, fz


# ----------------------------------------------------------------------------------------- F9

def _loop(diff: str = "") -> str:
    return f"""
  mov ecx, edi
  and ecx, 15
  {diff}
  xor eax, eax
1:
  test ecx, ecx
  je 2f
  add eax, 3
  dec ecx
  jmp 1b
2:
  ret
3:
  xor eax, eax
  ret
"""


def test_visit_counts_place_a_difference_inside_or_past_the_loop_bound():
    """F9: after BOUNDED, a fuzz difference within the bound is a prover bug, not 'past the bound'."""
    inside = pair(_loop(), _loop("cmp ecx, 5\n  je 3f"), Signature(4, [4])).fuzz(500)
    assert not inside.ok and inside.max_visits is not None, inside
    assert max(inside.max_visits) <= 9 and inside.within_bound(8), inside
    past = pair(_loop(), _loop("cmp ecx, 13\n  je 3f"), Signature(4, [4])).fuzz(500)
    assert not past.ok and past.max_visits is not None, past
    assert max(past.max_visits) > 9 and not past.within_bound(8), past


def test_execute_counts_instruction_visits():
    code = asm(_loop())
    regs = {r: 0 for r in X86_64.seeded}
    regs.update(RSP=0x7100_0000_0008, RDI=6)
    sc = replay.Scenario(regs, lambda a: 0, [])
    run = replay.execute(X86_64, [(A_BASE, code)], A_BASE, sc, {}, set(), protect=[(A_BASE, A_BASE + len(code))],
                         fixed=[(A_BASE, A_BASE + len(code))], count_visits=True)
    assert run.error is None and run.regs["RAX"] == 18
    assert run.max_visits == 7          # `test ecx, ecx` runs for ecx = 6, 5, ..., 0


# ----------------------------------------------------------------------------------------- F4

def test_calls_past_the_fourth_get_results():
    a = "  push rbx\n" + CALL_H * 5 + "  pop rbx\n  ret\n"
    b = "  push rbx\n" + CALL_H * 5 + "  xor eax, eax\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(8, []), {H: Signature(8, [])})
    fz = p.fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz
    assert len(fz.scenario.call_results) >= 5       # the feedback lists every result used
    cx = equiv.Counterexample({r: 0 for r in X86_64.seeded} | {"RSP": 0x7100_0000_0008}, 0, {},
                              {4: 0x4000000000}, ["return value"])
    rr = p.replay_report(cx)
    assert rr.diffs == ["return value: original 0x4000000000, recovered 0x0"], rr


# ---------------------------------------------------------------------------------------- F10

def test_inconclusive_runs_are_counted_with_reasons():
    """F10: how many runs said something, and why the others didn't."""
    top = "  xor edi, edi\n  mov rax, qword ptr [rdi - 16]\n  ret\n"     # the x86 top page, every run
    p = pair(top, top, Signature(8, [8]))
    fz = p.fuzz(30)
    assert fz.ok and fz.runs == 30 and fz.conclusive <= 1, fz      # (Unicorn very rarely serves the page)
    assert sum(fz.inconclusive.values()) == fz.runs - fz.conclusive
    assert any("top" in why for why in fz.inconclusive), fz.inconclusive
    assert not fz.enough
    d = fz.to_dict()
    assert d["conclusive"] == fz.conclusive and d["inconclusive"] == fz.inconclusive and d["enough"] is False
    cx = equiv.Counterexample({r: 0 for r in X86_64.seeded} | {"RSP": 0x7100_0000_0008}, 0, {}, {}, ["x"])
    rr = p.replay_report(cx)
    assert not rr.conclusive and rr.diffs == [] and "top" in rr.reason, rr


def test_too_few_conclusive_runs_are_not_enough():
    assert verify.MIN_CONCLUSIVE == 50
    assert not verify.FuzzReport(runs=500, conclusive=1).enough
    assert verify.FuzzReport(runs=500, conclusive=50).enough
    assert not verify.FuzzReport(runs=500, conclusive=50, failure=["x"]).enough


# ----------------------------------------------------------------------------------------- F7

def test_whole_visible_frame_is_compared():
    def ver(v):
        return f"""
  sub rsp, 24
  mov dword ptr [rsp+4], {v}
  mov rdi, rsp
{CALL_H}  mov eax, dword ptr [rsp]
  add rsp, 24
  ret
"""
    p = pair(ver(7), ver(8), Signature(4, []), {H: Signature(0, [8])})
    fz = p.fuzz(20)
    assert not fz.ok and "stack frame byte at entry sp" in fz.failure[0], fz
    same = pair(ver(7), ver(7), Signature(4, []), {H: Signature(0, [8])}).fuzz(100)
    assert same.ok and same.conclusive >= 95, same
    assert "never sets this byte" not in fz.failure[0], fz


def test_a_frame_byte_only_the_rewrite_sets_is_a_difference_with_a_note():
    # The rewrite zero-fills a slot the original leaves unset (as `struct S s = {0};` does) before passing the
    # frame to a callee: still a difference, and the text says what to change.
    unset = f"  sub rsp, 24\n  mov rdi, rsp\n{CALL_H}  mov eax, dword ptr [rsp]\n  add rsp, 24\n  ret\n"
    zeroed = unset.replace("  mov rdi, rsp\n", "  mov dword ptr [rsp+4], 0\n  mov rdi, rsp\n")
    fz = pair(unset, zeroed, Signature(4, []), {H: Signature(0, [8])}).fuzz(20)
    assert not fz.ok and "stack frame byte at entry sp" in fz.failure[0], fz
    assert "never sets this byte" in fz.failure[0], fz


def test_a_frame_byte_outside_every_object_passed_is_a_difference_with_a_note():
    # A slot below the object the callee is pointed at (where a compiler keeps a temporary) holds different
    # values: still a difference (the callee can reach it), and the text says it may be a temporary.
    def ver(v):
        return f"""
  sub rsp, 24
  mov dword ptr [rsp], {v}
  lea rdi, [rsp+8]
{CALL_H}  mov eax, dword ptr [rsp]
  add rsp, 24
  ret
"""
    fz = pair(ver(7), ver(8), Signature(4, []), {H: Signature(0, [8])}).fuzz(20)
    frame = [f for f in fz.failure if "stack frame byte at entry sp" in f]
    assert not fz.ok and frame and "outside every object the callee is pointed at" in frame[0], fz


# ------------------------------------------------------------------------------------- F2, F3

def test_caller_saved_registers_are_clobbered_at_calls():
    a = f"  push rbx\n  mov rbx, rdi\n{CALL_H}  mov rax, rbx\n  pop rbx\n  ret\n"
    b = f"  push rbx\n{CALL_H}  mov rax, rdi\n  pop rbx\n  ret\n"
    fz = pair(a, b, Signature(8, [8]), {H: Signature(0, [])}).fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz


def test_stack_below_sp_is_clobbered_at_calls():
    a = f"  push rbx\n  mov rbx, rdi\n{CALL_H}  mov rax, rbx\n  pop rbx\n  ret\n"
    b = (f"  push rbx\n  mov qword ptr [rsp-16], rdi\n{CALL_H}  mov rax, qword ptr [rsp-16]\n"
         "  pop rbx\n  ret\n")
    fz = pair(a, b, Signature(8, [8]), {H: Signature(0, [])}).fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz


# ---------------------------------------------------------------------------------------- F11

def test_return_address_inside_the_code_does_not_cut_the_run():
    code = bytes.fromhex("b801000000" "83c001" "c3")      # mov eax, 1; add eax, 1; ret
    sp = 0x7100_0000_0008
    for ret in (0x5000_0000_0000, A_BASE + 5):
        rb = ret.to_bytes(8, "little")
        regs = {r: 0 for r in X86_64.seeded}
        regs["RSP"] = sp
        sc = replay.Scenario(regs, lambda a, rb=rb: rb[a - sp] if sp <= a < sp + 8 else 0, [],
                             overrides={sp + i: b for i, b in enumerate(rb)})
        rng = [(A_BASE, A_BASE + len(code))]
        run = replay.execute(X86_64, [(A_BASE, code)], A_BASE, sc, {}, set(), protect=rng, fixed=rng,
                             readonly=rng)
        assert run.error is None and run.regs["RAX"] == 2, (hex(ret), run)


# ---------------------------------------------------------------------------------------- F12

def test_x86_store_above_52_bits_makes_the_run_inconclusive():
    code = bytes.fromhex("c70700000000" "8b06" "c3")    # mov dword [rdi], 0; mov eax, [rsi]; ret
    sp, lo = 0x7100_0000_0008, 0x1000_0000_0100
    ret = (0x5000_0000_0000).to_bytes(8, "little")
    pinned = {lo + i: b for i, b in enumerate((0x11223344).to_bytes(4, "little"))}
    rng = [(A_BASE, A_BASE + len(code))]
    for rdi, trusted in ((lo + 0x1000, True), (lo + (1 << 52), False), (lo - (1 << 63), False)):
        regs = {r: 0 for r in X86_64.seeded}
        regs.update(RSP=sp, RDI=rdi, RSI=lo)
        sc = replay.Scenario(regs, lambda a: ret[a - sp] if sp <= a < sp + 8 else pinned.get(a, 0), [],
                             overrides=dict(pinned))
        run = replay.execute(X86_64, [(A_BASE, code)], A_BASE, sc, {}, set(), protect=rng, fixed=rng,
                             readonly=rng)
        if trusted:
            assert run.emulator_limit is None and run.regs["RAX"] & 0xFFFFFFFF == 0x11223344
        else:
            assert run.emulator_limit is not None, hex(rdi)


# ----------------------------------------------------------------------------------------- F5

def test_both_versions_trapping_still_compare_what_happened_before():
    """5a: a store before the divide trap in one version only."""
    a = "  mov dword ptr [rsi], 1\n  mov eax, 100\n  cdq\n  idiv edi\n  ret\n"
    b = "  mov eax, 100\n  cdq\n  idiv edi\n  mov dword ptr [rsi], 1\n  ret\n"
    p = pair(a, b, Signature(4, [4, 8]))
    regs = {r: 0 for r in X86_64.seeded}
    regs.update(RSP=0x7100_0000_0008, RDI=0, RSI=replay.HEAP)
    sc = replay.Scenario(regs, lambda a: 0, [])
    diffs, conclusive = p.run(sc)
    assert conclusive and diffs and diffs[0].startswith("memory at"), diffs


def test_call_before_a_trap_in_one_version_only():
    a = f"  push rbx\n  mov ebx, edi\n{CALL_H}  mov eax, 100\n  cdq\n  idiv ebx\n  pop rbx\n  ret\n"
    b = (f"  push rbx\n  mov ebx, edi\n  mov eax, 100\n  cdq\n  idiv ebx\n  mov ebx, eax\n{CALL_H}"
         "  mov eax, ebx\n  pop rbx\n  ret\n")
    p = pair(a, b, Signature(4, [4]), {H: Signature(0, [])})
    regs = {r: 0 for r in X86_64.seeded}
    regs.update(RSP=0x7100_0000_0008, RDI=0)
    diffs, conclusive = p.run(replay.Scenario(regs, lambda a: 0, []))
    assert conclusive and diffs and diffs[0].startswith("calls"), diffs


# ------------------------------------------- the prover's callee model after the F2/U3 hole fixes (main 537e275)

def test_frame_address_stored_in_the_frame_makes_it_visible():
    """A frame address kept in the live frame lets the callee reach the frame, even with no pointer
    argument (review F2-1): it may change x, so returning the constant x had before the call is wrong."""
    a = f"  sub rsp, 24\n  mov dword ptr [rsp], 0\n  mov qword ptr [rsp+8], rsp\n{CALL_H}" \
        "  mov eax, dword ptr [rsp]\n  add rsp, 24\n  ret\n"
    b = f"  sub rsp, 24\n  mov dword ptr [rsp], 0\n  mov qword ptr [rsp+8], rsp\n{CALL_H}" \
        "  xor eax, eax\n  add rsp, 24\n  ret\n"
    fz = pair(a, b, Signature(4, []), {H: Signature(0, [])}).fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz


def test_callee_writes_the_whole_object_it_is_given():
    """struct { int a, b; } s = {1, 2}; h(&s); return s.b: the callee may change s.b, not only the first 4
    bytes at the pointer."""
    def ver(tail):
        return (f"  sub rsp, 24\n  mov dword ptr [rsp], 1\n  mov dword ptr [rsp+4], 2\n  mov rdi, rsp\n{CALL_H}"
                f"{tail}  add rsp, 24\n  ret\n")
    p = pair(ver("  mov eax, dword ptr [rsp+4]\n"), ver("  mov eax, 2\n"), Signature(4, []), {H: Signature(0, [8])})
    fz = p.fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz


def test_callee_may_overwrite_its_stack_arguments():
    """The ABI gives a callee its stack-argument slots (review F2-3): reading the 7th argument's slot back
    after the call is not the value stored there before."""
    sig7 = Signature(0, [8] * 7)

    def ver(tail):
        return (f"  sub rsp, 24\n  mov qword ptr [rsp], 5\n{CALL_H}{tail}  add rsp, 24\n  ret\n")
    p = pair(ver("  mov rax, qword ptr [rsp]\n"), ver("  mov eax, 5\n"), Signature(8, []), {H: sig7})
    fz = p.fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz


def test_narrow_callee_result_upper_bits():
    """Policy U3 strict (Signature.ret_junk): only the ABI-defined low bytes of a narrow result are shared;
    the bits above differ per version. The declared model zero-extends (or sign-extends, ret_ext)."""
    full = f"  push rbx\n{CALL_H}  pop rbx\n  ret\n"                       # returns all of h's rax
    zext = f"  push rbx\n{CALL_H}  mov eax, eax\n  pop rbx\n  ret\n"
    strict = Signature(4, [], ret_junk=True)
    fz = pair(full, zext, Signature(8, []), {H: strict}).fuzz(20)
    assert not fz.ok and "return value" in fz.failure[0], fz
    assert pair(zext, zext, Signature(8, []), {H: strict}).fuzz(50).ok
    assert pair(full, zext, Signature(8, []), {H: Signature(4, [])}).fuzz(50).ok
    sext = Signature(1, [], ret_abi=4, ret_ext="sext")
    movsx = f"  push rbx\n{CALL_H}  movsx eax, al\n  mov eax, eax\n  pop rbx\n  ret\n"
    assert pair(full, movsx, Signature(8, []), {H: sext}).fuzz(50).ok


# ---------------------------------------------------------------------------------------- MAX_RUN_PAGES

def test_a_run_that_maps_too_many_pages_stops_and_is_compared_only_against_a_small_run():
    """Unicorn's time per mapped page grows with the pages mapped, so a run touching thousands of pages took
    minutes (one random run used all of random testing's reserve). Past MAX_RUN_PAGES the run stops at once.
    Against a version that returned after touching few pages it is a difference (a recovered C that runs away
    writing memory where the original returns, review of 67cdb9a); against one near the cap, or one that also
    stopped, it says nothing. Below the cap nothing changes."""
    # xor eax, eax; loop: test rsi, rsi; je done; add rax, [rdi]; add rdi, 0x1000; dec rsi; jmp loop; done: ret
    code = bytes.fromhex("31c0" "4885f6" "740f" "480307" "4881c700100000" "48ffce" "ebec" "c3")
    sp = 0x7100_0000_0008
    ret = (0x5000_0000_0000).to_bytes(8, "little")
    rng = [(A_BASE, A_BASE + len(code))]

    def run(n: int) -> replay.Run:
        regs = {r: 0 for r in X86_64.seeded}
        regs.update(RSP=sp, RDI=0x2000_0000_0000, RSI=n)
        sc = replay.Scenario(regs, lambda a: ret[a - sp] if sp <= a < sp + 8 else 0, [],
                             overrides={sp + i: b for i, b in enumerate(ret)})
        return replay.execute(X86_64, [(A_BASE, code)], A_BASE, sc, {}, set(), protect=rng, fixed=rng,
                              readonly=rng)

    small = run(100)
    assert small.error is None and small.emulator_limit is None and small.regs["RAX"] == 0, small.error
    assert 100 <= small.demand_pages <= replay.RUNAWAY_PAGES
    t = time.process_time()
    big = run(replay.MAX_RUN_PAGES + 50)
    assert big.limit_kind == replay.LIMIT_PAGES and big.page_capped and big.error is not None and not big.out_of_steps
    assert "pages of memory" in big.error
    assert time.process_time() - t < 60
    # Against the small run, in either order: compared, and a difference.
    for a, b in ((big, small), (small, big)):
        assert replay.inconclusive_reason(a, b) is None
        assert any("one version faulted" in d for d in replay.compare(X86_64, Signature(0, [8, 8]), sp, a, b,
                                                                     lambda _: 0, lambda _: 0))
    # Against a run that also stopped: says nothing.
    assert replay.inconclusive_reason(big, big)[0] == replay.LIMIT_PAGES
    # Against a run that returned after touching more than RUNAWAY_PAGES: says nothing (too near the cap).
    near = run(replay.RUNAWAY_PAGES + 50)
    assert near.error is None and near.demand_pages > replay.RUNAWAY_PAGES
    assert replay.inconclusive_reason(big, near)[0] == replay.LIMIT_PAGES
    assert replay.inconclusive_reason(near, big)[0] == replay.LIMIT_PAGES


def test_a_run_capped_in_one_version_only_withholds_tested():
    """Review of 2c4a903: a run stopped at the page cap in one version only says nothing when the other version
    touched many pages or trapped, but the stopped one may run away writing memory where the other returns. No
    TESTED then, however many other runs agree; both capped, or neither, changes nothing."""
    capped = replay.Run({}, {}, error="stopped after touching more than 2048 pages of memory",
                        emulator_limit="cap", limit_kind=replay.LIMIT_PAGES, demand_pages=replay.MAX_RUN_PAGES)
    big = replay.Run({}, {}, demand_pages=replay.RUNAWAY_PAGES + 1)
    trapped = replay.Run({}, {}, error="divide by zero", fault_kind=replay.FAULT_DIV)
    assert replay.inconclusive_reason(big, capped)[0] == replay.LIMIT_PAGES
    assert "recovered" in replay.runaway_run(big, capped) and "pages" in replay.runaway_run(big, capped)
    assert "original" in replay.runaway_run(capped, trapped) and "divide" in replay.runaway_run(capped, trapped)
    assert replay.runaway_run(capped, capped) == "" and replay.runaway_run(big, trapped) == ""
    # The cap after another limit (limit_kind keeps the first one): still a runaway (review of 9bc0b9a).
    high_then_capped = replay.Run({}, {}, error="stopped", emulator_limit="above 2^52", limit_kind=replay.LIMIT_HIGH,
                                  page_capped=True)
    assert "recovered" in replay.runaway_run(big, high_then_capped)
    rep = verify.FuzzReport(runs=200, conclusive=190)
    assert rep.enough
    rep.runaway, rep.runaway_detail = 1, replay.runaway_run(big, capped)
    assert not rep.enough and rep.to_dict()["runaway"] == 1


def test_frame_temporaries_are_left_out_with_a_label_only_when_asked():
    # Same frame layout, the callee pointed at [rsp+8]; the slot at [rsp] (where a compiler keeps a temporary)
    # holds different values. Strict (after a proof, a counterexample replay): a difference. temp_blind (the
    # pipeline with no proof): agreement, labelled SKIP_FRAME_TEMP, never plain.
    def ver(tmp, field=5):
        return f"""
  sub rsp, 24
  mov dword ptr [rsp], {tmp}
  mov dword ptr [rsp+8], {field}
  lea rdi, [rsp+8]
{CALL_H}  xor eax, eax
  add rsp, 24
  ret
"""
    p = pair(ver(7), ver(8), Signature(4, []), {H: Signature(0, [8])})
    strict = p.fuzz(20)
    assert not strict.ok and "outside every object" in strict.failure[0], strict
    blind = p.fuzz(60, temp_blind=True)
    assert blind.ok and blind.enough and replay.SKIP_FRAME_TEMP in blind.skipped, blind
    assert any("below the lowest frame address" in a for a in blind.assumes), blind.assumes
    assert not getattr(p, "_temp_blind", False)
    # A byte of the object the callee is pointed at still differs either way.
    wrong = pair(ver(7), ver(7, field=6), Signature(4, []), {H: Signature(0, [8])})
    assert not wrong.fuzz(20, temp_blind=True).ok
    # Same frames: no label.
    same = pair(ver(7), ver(7), Signature(4, []), {H: Signature(0, [8])}).fuzz(60, temp_blind=True)
    assert same.ok and replay.SKIP_FRAME_TEMP not in same.skipped, same


def test_frame_temporaries_leave_out_no_field_of_an_object_passed():
    # struct {long tag; long *p; int field;} at [rsp+16] passed by pointer, p pointing at a local above it. An
    # object stops at the stored frame address p, so `field` is outside every object (FrameView.objects), but the
    # callee reads it through the pointer it is given: wrong C there still differs with temp_blind (review of
    # 976da13, where it agreed under the label).
    def ver(field):
        return f"""
  sub rsp, 72
  mov qword ptr [rsp+48], 1
  mov qword ptr [rsp+16], 3
  lea rax, [rsp+48]
  mov qword ptr [rsp+24], rax
  mov dword ptr [rsp+32], {field}
  mov dword ptr [rsp+36], 0
  lea rdi, [rsp+16]
{CALL_H}  xor eax, eax
  add rsp, 72
  ret
"""
    wrong = pair(ver(5), ver(6), Signature(4, []), {H: Signature(0, [8])}).fuzz(20, temp_blind=True)
    assert not wrong.ok and replay.SKIP_FRAME_TEMP not in wrong.skipped, wrong
    same = pair(ver(5), ver(5), Signature(4, []), {H: Signature(0, [8])}).fuzz(60, temp_blind=True)
    assert same.ok and same.enough, same
