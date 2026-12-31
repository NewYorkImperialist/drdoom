"""The second replay review: each of its repros as a test.

Hand-written x86-64 through the real verify.Pair (the stand-in images of tests/test_replay_model.py), and
replay.execute on hand-made scenarios.
"""

from __future__ import annotations

import random

import pytest

from drdoom import equiv, replay, verify
from drdoom.arch import X86_64
from drdoom.symex import Signature
from tests.test_replay_model import A_BASE, CALL_H, H, pair

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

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


# ------------------------------------------------------------------------------------------------------ X1

ONE_HALF, THREE = 0x3FF8000000000000, 0x4008000000000000


def _with_floats(p, **layout):
    p.floats = replay.FloatLayout(**layout)
    return p


def test_float_arguments_are_seeded():
    """X1: int gt(double x) { return x > 1.5; } recovered as return 0 passed every run: x was always 0.0."""
    a = f"  movabs rax, {ONE_HALF:#x}\n  movq xmm1, rax\n  xor eax, eax\n  ucomisd xmm0, xmm1\n  seta al\n  ret\n"
    b = "  xor eax, eax\n  ret\n"
    fz = pair(a, b, Signature(4, [], has_float=True)).fuzz(200)
    assert not fz.ok and "return value" in fz.failure[0], fz


TWICE = "  cvtsi2sd xmm0, rdi\n  addsd xmm0, xmm0\n  ret\n"
THRICE = f"  cvtsi2sd xmm0, rdi\n  movabs rax, {THREE:#x}\n  movq xmm1, rax\n  mulsd xmm0, xmm1\n  ret\n"


def test_float_result_is_compared():
    """X1: double twice(long a) { return a * 2.0; } recovered as a * 3.0."""
    p = _with_floats(pair(TWICE, THRICE, Signature(0, [8], has_float=True)), ret=((0, 8),))
    fz = p.fuzz(100)
    assert not fz.ok and "float return value" in fz.failure[0], fz


def test_float_function_without_a_float_layout_is_not_enough():
    """Until float results are compared, a function with floats is never TESTED."""
    fz = pair(TWICE, THRICE, Signature(0, [8], has_float=True)).fuzz(100)
    assert fz.ok and fz.conclusive >= 50 and fz.float_blind and not fz.enough, fz
    assert fz.to_dict()["float_blind"]
    blind = _with_floats(pair(TWICE, TWICE, Signature(0, [8], has_float=True)), ret=((0, 8),),
                         blind="a call through a function pointer passes floating-point arguments").fuzz(60)
    assert blind.ok and not blind.enough, blind
    assert not verify.FuzzReport(runs=500, conclusive=500, float_blind="x").enough


def test_correct_float_code_agrees():
    """double half(double x): x / 2 and x * 0.5 give the same bits on every input, NaN included."""
    a = "  movabs rax, 0x4000000000000000\n  movq xmm1, rax\n  divsd xmm0, xmm1\n  ret\n"
    b = "  movabs rax, 0x3FE0000000000000\n  movq xmm1, rax\n  mulsd xmm0, xmm1\n  ret\n"
    p = _with_floats(pair(a, b, Signature(0, [], has_float=True)), ret=((0, 8),))
    fz = p.fuzz(200)
    assert fz.ok and fz.enough, fz
    wrong = "  movabs rax, 0x401C000000000000\n  movq xmm1, rax\n  mulsd xmm0, xmm1\n  ret\n"   # x * 7
    fz = _with_floats(pair(a, wrong, Signature(0, [], has_float=True)), ret=((0, 8),), args=((0, 8),)).fuzz(200)
    assert not fz.ok and "float return value" in fz.failure[0], fz
    assert fz.failure[-1].startswith("float argument registers at entry: xmm0 = "), fz.failure


def test_float_argument_to_a_callee_is_compared():
    """h(x * 2.0) against h(x * 3.0)."""
    a = f"  push rbx\n  addsd xmm0, xmm0\n{CALL_H}  pop rbx\n  ret\n"
    b = (f"  push rbx\n  movabs rax, {THREE:#x}\n  movq xmm1, rax\n  mulsd xmm0, xmm1\n{CALL_H}"
         "  pop rbx\n  ret\n")
    hs = {H: Signature(0, [], has_float=True)}
    p = _with_floats(pair(a, b, Signature(0, [], has_float=True), hs), callee_args={H: ((0, 8),)})
    fz = p.fuzz(100)
    assert not fz.ok and "calls" in fz.failure[0], fz
    same = _with_floats(pair(a, a, Signature(0, [], has_float=True), hs), callee_args={H: ((0, 8),)}).fuzz(60)
    assert same.enough, same


def test_x86_mxcsr_starts_at_its_default():
    # Read from the run's state: a stmxcsr would stop the run (review H3, test_replay_holes2).
    run = _run_x86("  ret\n", {})
    assert run.error is None and run.fp_exit[0] == 0x1F80 & 0xFFC0 and run.flags_exit == 0, run
    run = _run_x86("  stmxcsr dword ptr [rsp-8]\n  mov eax, dword ptr [rsp-8]\n  ret\n", {})
    assert run.machine and replay.SSE_FLAGS in run.machine, run


def test_float_registers_get_varied_values():
    import math
    import struct
    rng = random.Random(3)
    seen = set()
    for _ in range(400):
        sc = replay.random_scenario(X86_64, rng)
        bits = sc.vregs[0] & (2**64 - 1)
        d = struct.unpack("<d", bits.to_bytes(8, "little"))[0]
        seen.add("nan" if math.isnan(d) else "inf" if math.isinf(d) else "-0" if bits == 1 << 63 else
                 "0" if bits == 0 else "sub" if 0 < abs(d) < 2.2250738585072014e-308 else
                 "neg" if d < 0 else "pos")
        assert set(range(8)) <= set(sc.vregs)
    assert seen >= {"nan", "inf", "-0", "0", "sub", "neg", "pos"}, seen


def _facts(src: str, func: str = "f"):
    from drdoom import abi_facts
    return abi_facts.facts_of(src, func, X86_64)


def test_float_layout_from_the_c():
    src = ("double g(double, float);\nlong k(long);\n"
           "double f(double a, float b, long n) { return g(a * 2, b) + k(n); }\n")
    lay = verify.float_layout(_facts(src), X86_64, {"g": 0x401000, "k": 0x402000})
    assert lay.ret == ((0, 8),) and lay.callee_args == {0x401000: ((0, 8), (1, 4))} and not lay.blind, lay
    assert lay.args == ((0, 8), (1, 4)), lay
    ptr = "long f(double (*fp)(double), double x) { return (long)fp(x); }\n"
    lay = verify.float_layout(_facts(ptr), X86_64, {})
    assert lay.ret == () and "function pointer" in lay.blind, lay
    x87 = "long double f(long double x) { return x * 2; }\n"
    assert verify.float_layout(_facts(x87), X86_64, {}).blind
    plain = "long f(long x) { return x + 1; }\n"
    ghidra = ["Ghidra's analysis of the original machine code gives this function floating-point or vector values"]
    assert not verify.float_layout(_facts(plain), X86_64, {}).blind
    assert "Ghidra" in verify.float_layout(_facts(plain), X86_64, {}, ghidra).blind


def test_wrong_double_result_is_a_counterexample_not_tested():
    """X1 through pipeline.check_candidate: double half(double x) { return x / 2; } recovered as x * 7 + 1 was
    TESTED."""
    from drdoom import pipeline
    from tests.test_types_from_ir import check
    orig = "double f(double x) { return x / 2; }\n"
    rep, _ = check("x86_64-elf", orig, "double f(double x) { return x * 7 + 1; }\n", "double f(double x)")
    assert rep.verdict == pipeline.COUNTEREXAMPLE, (rep.verdict, rep.detail)
    # The prover models doubles now: its counterexample, and a proof for the twin.
    assert "floating-point return value" in rep.counterexample["differs"], rep.counterexample
    twin, _ = check("x86_64-elf", orig, "double f(double x) { return x * 0.5; }\n", "double f(double x)")
    assert twin.verdict == pipeline.PROVEN, (twin.verdict, twin.detail)


def test_wrong_double_result_is_never_tested_when_the_prover_gives_up(monkeypatch):
    """The same with the prover giving up (forced): prove_u3's pair carries no float layout, so fuzzing can't
    compare the double and the verdict is UNKNOWN, never TESTED."""
    import z3

    from drdoom import equiv, pipeline
    from tests.test_types_from_ir import check
    monkeypatch.setattr(equiv, "_fp_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_main_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_pair_check", lambda s: z3.unknown)     # the per-pair split asks through it
    orig = "double f(double x) { return x / 2; }\n"
    for rec in ("double f(double x) { return x * 7 + 1; }\n", "double f(double x) { return x * 0.5; }\n"):
        rep, _ = check("x86_64-elf", orig, rec, "double f(double x)")
        assert rep.verdict in (pipeline.UNKNOWN, pipeline.COUNTEREXAMPLE), (rep.verdict, rep.detail)
        assert rep.verdict == pipeline.COUNTEREXAMPLE or "not compared" in rep.detail, rep.detail


def test_float_value_left_uncompared_is_unknown_not_tested(monkeypatch):
    """When the prover gives up (forced here: it proves this identical pair), fuzzing that can't compare a
    float value gives UNKNOWN, not TESTED."""
    import z3

    from drdoom import equiv, pipeline
    from tests.test_types_from_ir import check
    monkeypatch.setattr(equiv, "_fp_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_main_check", lambda s: z3.unknown)
    monkeypatch.setattr(equiv, "_pair_check", lambda s: z3.unknown)     # the per-pair split asks through it
    src = "long f(double (*fp)(double), double x) { return (long)fp(x * 2); }\n"
    rep, _ = check("x86_64-elf", src, src, "long f(double (*fp)(double), double x)")
    assert rep.verdict == pipeline.UNKNOWN, (rep.verdict, rep.detail)
    assert "floating-point values are not compared" in rep.detail, rep.detail
    assert pipeline.verdict_text(rep) == "UNKNOWN (floating-point values not compared)"


# ---------------------------------------------------------------------------------------------------- X2

def _obj(frame: int, off: int, b: int, tail: str = "  xor eax, eax\n") -> str:
    """struct { int a, b; } s = {1, b} at rsp+off in a frame of `frame` bytes; h(&s); then `tail`."""
    return (f"  sub rsp, {frame}\n  mov dword ptr [rsp+{off}], 1\n  mov dword ptr [rsp+{off + 4}], {b}\n"
            f"  lea rdi, [rsp+{off}]\n{CALL_H}{tail}  add rsp, {frame}\n  ret\n")


HS = {H: Signature(0, [8])}


def test_whole_object_is_compared_when_the_frames_differ():
    """X2: same offset from the entry sp (frames of 24 and 40 bytes): only 4 bytes were compared, so a wrong
    s.b passed."""
    fz = pair(_obj(24, 0, 2), _obj(40, 16, 3), Signature(4, []), HS).fuzz(50)
    assert not fz.ok and "call 0" in fz.failure[0] and "calls:" not in fz.failure[0], fz


def test_object_at_another_offset_is_compared_by_place():
    """X2: the struct at sp0-24 in one version and sp0-40 in the other. A wrong s.b is a difference in the
    object, not in the raw frame address passed to h; the correct pair agrees."""
    fz = pair(_obj(24, 0, 2), _obj(40, 0, 3), Signature(4, []), HS).fuzz(50)
    assert not fz.ok and "call 0" in fz.failure[0] and "calls:" not in fz.failure[0], fz
    ok = pair(_obj(24, 0, 2), _obj(40, 0, 2), Signature(4, []), HS).fuzz(100)
    assert ok.ok and ok.enough, ok


def test_callee_writes_follow_the_object_not_the_frame_offset():
    """Reading s.b back after h(&s): the callee's bytes must land on s.b in both versions, wherever s is."""
    tail = "  mov eax, dword ptr [rsp+{}]\n"
    fz = pair(_obj(24, 0, 2, tail.format(4)), _obj(40, 8, 2, tail.format(12)), Signature(4, []), HS).fuzz(100)
    assert fz.ok and fz.enough, fz
    wrong = pair(_obj(24, 0, 2, tail.format(4)), _obj(40, 8, 2, "  mov eax, 2\n"), Signature(4, []), HS).fuzz(50)
    assert not wrong.ok and "return value" in wrong.failure[0], wrong


def test_correct_c_with_another_frame_layout_agrees():
    """X2 through the real C build: an extra volatile local moves the struct passed to h."""
    from tests.helpers import _pair, original
    orig = original("struct S { int a, b; };\n"
                    "__attribute__((noinline)) void h(struct S *p) { __asm__ volatile(\"\" :: \"r\"(p) : \"memory\"); }\n"
                    "int f(int x) { struct S s = {x, 2}; h(&s); return s.a; }\n", "x86_64-elf")
    rec = ("struct S { int a, b; };\nvoid h(struct S *);\n"
           "int f(int x) { volatile int pad = 0; struct S s = {x, 2}; h(&s); return s.a + pad; }\n")
    p = _pair(orig, "f", rec, Signature(4, [4]), {orig.symbols["h"]: Signature(0, [8])}, ["h"])
    fz = p.fuzz(100)
    assert fz.ok and fz.enough, fz


# ---------------------------------------------------------------------------------------------------- X3

STRAY = """
  sub rsp, 24
  lea rsi, [rsp+8]
  mov dword ptr [rsi], 5
  mov edi, 1
{call}  mov eax, dword ptr [rsp+8]
  add rsp, 24
  ret
"""
NO_STRAY = STRAY.replace("  lea rsi, [rsp+8]\n  mov dword ptr [rsi], 5\n", "  mov dword ptr [rsp+8], 5\n")


def test_frame_address_in_an_undeclared_register_of_one_version_only():
    """X3: h(int) can't see rsi; only the original leaves a frame address there. Not a difference."""
    fz = pair(STRAY.format(call=CALL_H), NO_STRAY.format(call=CALL_H), Signature(4, []),
              {H: Signature(0, [4])}).fuzz(100)
    assert fz.ok and fz.enough, fz


def test_frame_address_in_an_undeclared_register_of_both_versions_is_still_written():
    """When both versions leave the address there, the callee may still use it (review R8): returning the
    value stored before the call is wrong."""
    b = STRAY.replace("  mov eax, dword ptr [rsp+8]\n", "  mov eax, 5\n")
    fz = pair(STRAY.format(call=CALL_H), b.format(call=CALL_H), Signature(4, []), {H: Signature(0, [4])}).fuzz(50)
    assert not fz.ok and "return value" in fz.failure[0], fz


# ------------------------------------------------------------------------------------------------ X7, X10

TWO_PTRS = "  push rbx\n  mov rbx, rsi\n{nop}  call rdi\n  mov edi, {arg}\n  call rbx\n  pop rbx\n  ret\n"


def test_two_calls_through_pointers_agree():
    """X7: void f(void (*p)(void), void (*q)(int)) { p(); q(1); }. The second call has no Signature, so all
    argument registers are compared; the ones the code doesn't set hold what the first callee left, which is
    the same in both versions (it was per-version junk: a difference on every run)."""
    a, b = TWO_PTRS.format(nop="", arg=1), TWO_PTRS.format(nop="  nop\n", arg=1)
    fz = pair(a, b, Signature(0, [8, 8])).fuzz(100)
    assert fz.ok and fz.enough, fz
    wrong = pair(a, TWO_PTRS.format(nop="", arg=2), Signature(0, [8, 8])).fuzz(50)
    assert not wrong.ok and "calls" in wrong.failure[0], wrong


def test_pointer_call_returning_two_registers():
    """X10: struct pair f(struct pair (*fp)(void)) { return fp(); }, as a tail call and as call + ret. A callee
    with no Signature leaves the second result register shared by both versions, like the first."""
    tail_a, tail_b = "  mov rax, rdi\n  jmp rax\n", "  mov r11, rdi\n  jmp r11\n"
    call_a = "  push rbx\n  call rdi\n  pop rbx\n  ret\n"
    call_b = "  push rbx\n  mov r11, rdi\n  call r11\n  pop rbx\n  ret\n"
    for a, b in ((tail_a, tail_b), (call_a, call_b)):
        fz = pair(a, b, Signature(16, [8])).fuzz(60)
        assert fz.ok and fz.enough, fz
    wrong = pair(call_a, "  push rbx\n  call rdi\n  inc rdx\n  pop rbx\n  ret\n", Signature(16, [8])).fuzz(30)
    assert not wrong.ok and "second register" in wrong.failure[0], wrong


def test_float_argument_the_original_never_sets_is_not_compared():
    """The original compiler knew h ignores its second double and left xmm1 as it was (W8c: a struct member the
    callee never reads); the recovered C sets it. Not a difference. The other way round it is: the recovered
    version doesn't pass what the original does. A float argument of the function itself, passed on
    unchanged, is still compared."""
    sets_both = f"  push rbx\n  movapd xmm1, xmm0\n{CALL_H}  pop rbx\n  ret\n"
    sets_one = f"  push rbx\n  nop\n{CALL_H}  pop rbx\n  ret\n"
    hs = {H: Signature(0, [], has_float=True)}

    def fz(a, b, **layout):
        return _with_floats(pair(a, b, Signature(0, [], has_float=True), hs),
                            callee_args={H: ((0, 8), (1, 8))}, **layout).fuzz(60)
    r = fz(sets_one, sets_both)
    assert r.ok and r.enough, r
    r = fz(sets_both, sets_one)
    assert not r.ok and "calls" in r.failure[0], r
    times3 = (f"  push rbx\n  movabs rax, {THREE:#x}\n  movq xmm2, rax\n  mulsd xmm0, xmm2\n{CALL_H}"
              "  pop rbx\n  ret\n")
    r = fz(sets_one, times3, args=((0, 8),))
    assert not r.ok and "calls" in r.failure[0], r


# ------------------------------------------- counterexample replay (test_outparams B3_escape_later, main 04c0261)

def test_escape_later_counterexample_replays():
    """int v = 0; reg(&v); trigger(); return v: the second callee, which sees the frame only because the first
    kept &v, writes v. The model the solver picked in the full suite (call 1 writes sp0-4 = 253) must replay,
    also when the model's memory array pins bytes neither version reads: above 2^52 or on the x86 top page."""
    from drdoom import equiv
    from tests.test_outparams import _case
    _, p, _, _ = _case("B3_escape_later", "x86_64-elf")
    regs = {r: 0 for r in X86_64.seeded}
    regs.update(RAX=8, RSP=0x7058_0000_0008)
    for mem in ({}, {0x0010_0000_0000_0040: 7}, {0xFFFF_FFFF_FFFF_FFF0: 7}, {0x8000_0000_0000_0000: 1}):
        cx = equiv.Counterexample(dict(regs), 0, dict(mem), {0: 0, 1: 0}, ["return value"], {0: 0, 1: 0},
                                  {0: {-8: 0}, 1: {-4: 253}})
        rr = p.replay_report(cx)
        assert rr.conclusive and rr.diffs and rr.diffs[0] == "return value: original 0xfd, recovered 0x0", \
            (mem, rr)


def test_pinned_byte_above_2_52_that_the_run_reads_stays_inconclusive():
    hi = 0x0010_0000_0000_0100
    run = _run_x86("  mov eax, dword ptr [rdi]\n  ret\n", {"RDI": hi}, overrides={hi: 0x11})
    assert run.emulator_limit is not None, run
    near = _run_x86("  mov eax, dword ptr [rdi]\n  ret\n", {"RDI": hi + 0x40}, overrides={hi: 0x11})
    assert near.emulator_limit is not None, near          # the same page: its bytes can't be trusted either


# ----------------------------------------------- vector accesses across a page the emulator maps mid-access

COPY = "void copy_bytes(unsigned char *d, const unsigned char *s, int n) { for (int i = 0; i < n; i++) d[i] = s[i]; }\n"


def test_vector_copy_across_pages_runs_to_the_end():
    """clang's vectorised byte copy on arm64 (ldp/stp q): an access crossing into a page the unmapped-memory
    hook maps in the middle of the access stopped Unicorn with UC_ERR_WRITE_UNMAPPED, "emulator could not use
    a page it mapped" (copy_bytes in a real plugin run: 71 of 200 runs). The run goes on, and copies right."""
    from tests.helpers import _pair, original
    from drdoom.arch import AARCH64
    o = original(COPY, "aarch64-elf")
    p = _pair(o, "copy_bytes", COPY, Signature(0, [8, 8, 4]), {}, [])
    d0, s0, n = 0x1000_000C_1627, 0x1000_000E_809E, 0x11610
    regs = {r: 0 for r in AARCH64.seeded}
    regs.update(sp=0x7100_0000_0000, x0=d0, x1=s0, x2=n, x30=0x5000_0000_0000)

    def mem(a):
        return (a * 7 + (a >> 8)) & 0xFF
    run = replay.execute(p.arch, p.segments, p.entry, replay.Scenario(regs, mem, []), {}, set(),
                         protect=p.code_ranges, fixed=p.fixed, readonly=p.readonly)
    assert run.error is None and run.emulator_limit is None, run.error
    assert all(run.writes.get(d0 + i) == mem(s0 + i) for i in range(n))
    fz = p.fuzz(30)
    assert fz.ok and replay.LIMIT_MAP not in fz.inconclusive, fz


# ------------------------------------------------------------------------------------------ tail call result

# zlib compress: `mov r8d, -1; jmp compress2` in both versions (found re-measuring zlib).
COMPRESS = f"  mov r8d, -1\n  movabs rax, {H:#x}\n  jmp rax\n"


def test_tail_called_int_callee_leaves_no_return_value_difference():
    """The strict pass compares the whole return register and gives the `int` callee per-version junk above its
    low 4 bytes (ret_junk). The prover compares no return value at a tail-call exit (the callee returns
    straight to the caller), so replay must not either: this was PROVEN, then a difference on every run."""
    for csig in (Signature(4, [8] * 5, ret_junk=True), Signature(4, [8] * 5)):
        fz = pair(COMPRESS, COMPRESS, Signature(8, [8, 8, 8, 8]), {H: csig}).fuzz(50, seed="tailcall")
        assert fz.ok and fz.enough, (csig, fz)


def test_tail_call_with_other_arguments_still_differs():
    wrong = COMPRESS.replace("-1", "-2")
    fz = pair(COMPRESS, wrong, Signature(8, [8, 8, 8, 8]), {H: Signature(4, [8] * 5, ret_junk=True)}).fuzz(30)
    assert not fz.ok and "calls" in fz.failure[0], fz


def test_call_then_return_of_the_junk_still_differs():
    """Not a tail call: the function itself returns the callee's whole register, junk included (the prover's
    strict model says COUNTEREXAMPLE too)."""
    code = f"  push rbx\n  mov r8d, -1\n  movabs rax, {H:#x}\n  call rax\n  pop rbx\n  ret\n"
    fz = pair(code, code, Signature(8, [8, 8, 8, 8]), {H: Signature(4, [8] * 5, ret_junk=True)}).fuzz(30)
    assert not fz.ok and "return value" in fz.failure[0], fz


# ------------------------------------------------------------------------------------------ Part B: A10

# long f(long (*g)(long, ...), long a): g(h(a)), with g called through a pointer (no signature).
PTR_AFTER_H = ("  push rbx\n  mov rbx, rdi\n  mov rdi, rsi\n" + CALL_H + "  mov rdi, rax\n{setup}  call rbx\n"
               "  pop rbx\n  ret\n")


def _ptr_after_h(setup_b: str, h_sig=Signature(8, [8])):
    sigs = {H: h_sig} if h_sig is not None else {}
    return pair(PTR_AFTER_H.format(setup=""), PTR_AFTER_H.format(setup=setup_b), Signature(8, [8, 8]), sigs)


def test_register_an_earlier_call_left_is_not_compared_at_a_call_with_no_signature():
    """RSI at the call through g is what h left there in the original (CLOBBER, assumption A10): the prover
    leaves it out, so replay must too (the rewrite sets it to 5)."""
    p = _ptr_after_h("  mov esi, 5\n")
    assert p.prove().verdict == equiv.PROVEN
    fz = p.fuzz(60)
    assert fz.ok and fz.enough, fz


def test_second_result_register_after_a_declared_8_byte_callee_is_not_compared():
    """RDX after h, whose signature gives an 8-byte result (CLOBBER2: the prover leaves it out, labelled)."""
    p = _ptr_after_h("  mov edx, 5\n")
    r = p.prove()
    assert r.verdict == equiv.PROVEN and r.relaxed, (r.verdict, r.relaxed)
    fz = p.fuzz(60)
    assert fz.ok and fz.enough, fz


def test_second_result_register_of_a_callee_with_no_signature_is_compared():
    """RDX after h with no signature may be part of h's result (RESULT2): compared, as by the prover."""
    p = _ptr_after_h("  mov edx, 5\n", h_sig=None)
    assert p.prove().verdict == equiv.COUNTEREXAMPLE
    fz = p.fuzz(30)
    assert not fz.ok and "calls" in fz.failure[0], fz


def test_register_set_after_the_earlier_call_is_compared():
    p = _ptr_after_h("  mov rdi, 5\n")
    fz = p.fuzz(30)
    assert not fz.ok and "calls" in fz.failure[0], fz


def test_untouched_register_past_the_functions_own_parameters_is_not_compared():
    """A call through a pointer: RSI still holds the caller's value and f declares one parameter (ENTRY: the
    prover leaves it out, labelled "entry")."""
    a = "  push rbx\n  call rdi\n  pop rbx\n  ret\n"
    b = "  push rbx\n  mov esi, 5\n  call rdi\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(8, [8]))
    r = p.prove()
    assert r.verdict == equiv.PROVEN and r.relaxed, (r.verdict, r.relaxed)
    fz = p.fuzz(60)
    assert fz.ok and fz.enough, fz
    p = pair(a, b, Signature(8, [8, 8]))           # a declared parameter passed straight through: compared
    fz = p.fuzz(30)
    assert not fz.ok and "calls" in fz.failure[0], fz


# ------------------------------------------------------------------------------------------ Part B: export

def test_stack_argument_slot_a_callee_leaves_replays():
    """h declares a 7th argument (a stack slot) and may overwrite it; the original reads it back
    (tests/test_counterexample_export.py): the exported args_out must reach the replay."""
    a = f"  sub rsp, 8\n  mov qword ptr [rsp], 5\n{CALL_H}  mov rax, qword ptr [rsp]\n  add rsp, 8\n  ret\n"
    b = f"  sub rsp, 8\n  mov qword ptr [rsp], 5\n{CALL_H}  mov eax, 5\n  add rsp, 8\n  ret\n"
    p = pair(a, b, Signature(8, []), {H: Signature(0, [8] * 7)})
    res = p.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    want = int.from_bytes(bytes(res.counterexample.args_out[0][i] for i in range(8)), "little")
    rr = p.replay_report(res.counterexample)
    assert rr.conclusive and rr.diffs and f"original {want:#x}, recovered 0x5" in rr.diffs[0], (want, rr)


def test_junk_above_a_narrow_result_replays_per_version():
    a = f"  push rbx\n{CALL_H}  pop rbx\n  ret\n"
    b = f"  push rbx\n{CALL_H}  mov eax, eax\n  pop rbx\n  ret\n"
    p = pair(a, b, Signature(8, []), {H: Signature(4, [], ret_junk=True)})
    res = p.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)
    cx = res.counterexample
    low = cx.call_results.get(0, 0) & 0xFFFFFFFF
    want = (cx.ret_junk["original"][0] & 0xFFFFFFFF) << 32 | low
    rr = p.replay_report(cx)
    assert rr.conclusive and rr.diffs and f"original {want:#x}, recovered {low:#x}" in rr.diffs[0], (want, rr)


# ------------------------------------------------------------------------- arm64 loads at the top of memory

# GCC's `ldr w0, [x0]; add w0, w0, #1; ret` (assert_nonnull) and clang's `ldr w8, [x0]; add w0, w8, #1; ret`.
LOAD_INTO_BASE = bytes.fromhex("000040b9" "00040011" "c0035fd6")
LOAD_ELSEWHERE = bytes.fromhex("080040b9" "00050011" "c0035fd6")
A64_CODE = 0x210000


def _a64_load(code: bytes, x0: int, mem) -> replay.Run:
    from drdoom.arch import AARCH64
    regs = {n: 0 for n in AARCH64.seeded}
    regs.update(sp=0x7FF0_0000_0000, x0=x0, x30=0x5000_0000_0000)
    return replay.execute(AARCH64, [(A64_CODE, code)], A64_CODE, replay.Scenario(regs, mem, []), {}, set(),
                          protect=[(A64_CODE, A64_CODE + len(code))], fixed=[(A64_CODE, A64_CODE + len(code))])


def test_arm64_load_in_the_last_kib_reads_its_own_address():
    """Unicorn 2.1 gives the read hook address 0xFFFF_FFFF_FFFF_FFFF for a load in the last KiB of the address
    space whose page the unmapped-memory hook maps during the load. on_read then seeded page 0, raised there,
    and the access restart ran the load again: `ldr w0, [x0]` loaded from the value it had loaded, a false
    difference from fuzzing a PROVEN pair."""
    def mem(a):
        return (a * 0x9E3779B1 >> 13) & 0xFF
    for x0 in (0xFFFF_FFFF_FFFF_FEDD, 0xFFFF_FFFF_FFFF_FC00, 0xFFFF_FFFF_FFFF_FFF0, 0xFFFF_FFFF_FFFF_FFFC):
        want = (int.from_bytes(bytes(mem((x0 + i) % 2**64) for i in range(4)), "little") + 1) & 0xFFFF_FFFF
        for code in (LOAD_INTO_BASE, LOAD_ELSEWHERE):
            run = _a64_load(code, x0, mem)
            assert run.error is None and run.emulator_limit is None, (hex(x0), run.error)
            assert run.regs["x0"] & 0xFFFF_FFFF == want, hex(x0)


@pytest.mark.parametrize("engine", ["old", "vtlb"])
def test_no_access_restart_that_would_run_a_completed_load_again(engine, monkeypatch):
    """When one of our memory hooks raised, the instruction may have completed: the access restart runs it again
    only when that changes nothing (replay._rerun_safe). Here the scenario's memory raises once inside on_read,
    as on_read's seeding of an unmapped page does: the load into another register is run again and is right,
    the load into its own base register is not run again and the run is inconclusive, not a wrong value.
    The vtlb engine restarts no instruction: it hands anything unusual to the old engine, which runs the
    whole scenario again from the start. That second run doesn't raise (this memory raises once), so both
    loads come out right there."""
    import unicorn as uc
    monkeypatch.setattr(replay, "ENGINE", engine)
    x0 = replay.HEAP + 0x40
    seen: set[int] = set()
    raised: list[int] = []

    def mem(a):
        if a == x0 and a in seen and not raised:
            raised.append(a)
            raise uc.UcError(uc.UC_ERR_WRITE_UNMAPPED)
        seen.add(a)
        return a & 0xFF

    want = (int.from_bytes(bytes((x0 + i) & 0xFF for i in range(4)), "little") + 1) & 0xFFFF_FFFF
    for code, rerun in ((LOAD_ELSEWHERE, True), (LOAD_INTO_BASE, False)):
        seen.clear()
        raised.clear()
        run = _a64_load(code, x0, mem)
        assert raised, "the scenario's memory never raised inside the read hook"
        if rerun or engine == "vtlb":
            assert run.error is None and run.emulator_limit is None and run.regs["x0"] & 0xFFFF_FFFF == want
        else:
            assert run.emulator_limit is not None and run.limit_kind == replay.LIMIT_MAP, run.error
            assert not replay.conclusive(run, run)


def test_rerun_safe():
    a64, x86 = "AARCH64:LE:64:v8A", "x86:LE:64:default"
    cases = [(a64, "000040b9", False),      # ldr w0, [x0]
             (a64, "080040b9", True),       # ldr w8, [x0]
             (a64, "208440f8", False),      # ldr x0, [x1], #8 (writeback)
             (a64, "200440ad", True),       # ldp q0, q1, [x1]
             (x86, "8b07", True),           # mov eax, [rdi]
             (x86, "488b3f", False),        # mov rdi, [rdi]
             (x86, "830001", False),        # add dword [rax], 1
             (x86, "53", False)]            # push rbx
    for sleigh, code, safe in cases:
        assert replay._rerun_safe(sleigh, 0x1000, bytes.fromhex(code)) is safe, code
