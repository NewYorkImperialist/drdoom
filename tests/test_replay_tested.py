"""Wrong TESTED verdicts from state random testing did not compare (TESTED red team, spike/patches/burn/
tested-redteam.md). Each original differs from the recovered C on hardware; the prover says so (COUNTEREXAMPLE)
or refuses, but an instruction it leaves UNSUPPORTED (pmaddwd, a NEON op) let random testing stand in, and
random testing agreed on every run.

T1: the x86 direction flag, at the exit and at each call (the ABI requires it clear at both; equiv compares it).
T2: x86 float control state that outlives the function: MXCSR, the x87 control word, the x87 stack.
T3: arm64 callees keep only the low halves of q8-q15.
T4: stack arguments only the original passes (the prover's A11 run of slots above the stack pointer).
"""

from __future__ import annotations

import json
import random
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import equiv, pipeline, replay
from drdoom.arch import AARCH64
from drdoom.persona import Output
from drdoom.symex import Signature
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import _pair, original
from tests.test_system_writes import PAC_CLANG, a64_asm

OPTIONS = pipeline.Options(timeout_ms=60000, fuzz_proven=20, fuzz_tested=60, max_repairs=0)
X = ".intel_syntax noprefix\\n"
INC = "int f(int x) { return x + 1; }\n"
LINC = "long f(long x) { return x + 1; }\n"
PMADDWD = "pmaddwd xmm2, xmm3\\n"          # a vector CALLOTHER the prover leaves UNSUPPORTED


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def asm_fn(name: str, body: str) -> str:
    """A C file holding one ELF function written in assembly (body: lines joined by \\n escapes)."""
    return (f'__asm__(".globl {name}\\n.type {name},%function\\n.p2align 4\\n{name}:\\n{body}'
            f'.size {name}, .-{name}\\n");\n')


def verdict(target: str, orig_src: str, rec_c: str, tmp_path: Path, calls: dict | None = None) -> dict:
    """The pipeline's report.json entry for `f`: the original built from orig_src, the scribe answering rec_c."""
    img = original(orig_src, target)
    out = tmp_path / "out"
    con = Console(record=True, width=200, color_system=None)
    scribe = FakeScribe({"f": [answer("f", rec_c, callees_used=(calls or {}).get("f", []))]})
    pipeline.run(img.path, out, scribe, Output("quiet", console=con, err_console=con),
                 analyze=fake_analyze(img, ["f"], calls=calls or {}, data={}), options=OPTIONS)
    (f,) = [fn for fn in json.loads((out / "report.json").read_text())["functions"] if fn["orig_name"] == "f"]
    return f


def fuzz(target: str, orig_src: str, rec_c: str, sig: Signature, callees=(), runs: int = 60,
         callee_sigs: dict[str, Signature] | None = None):
    """(the prover's result, the fuzz report) for `f`; callee_sigs: by name."""
    img = original(orig_src, target)
    sigs = {img.symbols[n]: s for n, s in (callee_sigs or {}).items()}
    pair = _pair(img, "f", rec_c, sig, sigs, list(callees))
    return pair.prove(), pair.fuzz(runs)


# ------------------------------------------------------------------------------------------- T1

G = "__attribute__((noinline)) int g(int x) { return x * 3; }\n"
G_C = "int g(int);\nint f(int x) { return g(x) + 1; }\n"
T1 = {   # (original, recovered C, callees, the difference random testing reports)
    "exit": (asm_fn("f", X + PMADDWD + "std\\nlea eax, [rdi+1]\\nret\\n"), INC, (),
             "direction flag (DF) at the exit"),
    "call": (G + asm_fn("f", X + "push rbx\\n" + PMADDWD + "std\\ncall g\\ncld\\npop rbx\\ninc eax\\nret\\n"), G_C,
             ("g",), "call 0 direction flag (DF)"),
}
T1_CLEARED = asm_fn("f", X + PMADDWD + "std\\ncld\\nlea eax, [rdi+1]\\nret\\n")


@pytest.mark.parametrize("case", sorted(T1))
def test_t1_the_direction_flag_is_compared(case):
    src, rec, callees, diff = T1[case]
    res, rep = fuzz("x86_64-elf", src, rec, Signature(4, [4]), callees)
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any(diff in d for d in rep.failure), rep.to_dict()


def test_t1_a_direction_flag_cleared_again_is_no_difference():
    res, rep = fuzz("x86_64-elf", T1_CLEARED, INC, Signature(4, [4]))
    assert rep.ok and rep.enough, rep.to_dict()


@pytest.mark.slow
@pytest.mark.parametrize("case", sorted(T1))
def test_t1_a_direction_flag_left_set_is_not_tested(tmp_path, case):
    src, rec, callees, _ = T1[case]
    f = verdict("x86_64-elf", src, rec, tmp_path, calls={"f": list(callees)} if callees else None)
    assert f["verdict"] != pipeline.TESTED, (f["verdict"], f["detail"])


# ------------------------------------------------------------------------------------------- T2
# x86 float control state that outlives the function: MXCSR (SSE rounding, masks, flush-to-zero), the x87 control
# word and the x87 stack (TOP). The prover refuses each; random testing now compares them at the exit and at each
# call (their control bits: the exception flags are left out, as the prover's A8 leaves them).
T2 = {
    "ldmxcsr": (X + "push 0x7F80\\nldmxcsr [rsp]\\nadd rsp, 8\\nlea eax, [rdi+1]\\nret\\n", "MXCSR"),
    "fldcw": (X + "push 0x0C7F\\nfldcw [rsp]\\nadd rsp, 8\\nlea eax, [rdi+1]\\nret\\n", "x87 control word"),
    "fld1-left": (X + "fld1\\nlea eax, [rdi+1]\\nret\\n", "x87 stack"),
    # The header written by hand, not by fxsave: a store of MXCSR stops the run (review H3, test_replay_holes2).
    # The x87 control word as at entry, every x87 register empty, MXCSR 0x7F80; the register images are junk.
    "fxrstor": (X + "push rbp\\nmov rbp, rsp\\nsub rsp, 1024\\nand rsp, -64\\nmov qword ptr [rsp], 0x37F\\n"
                "mov qword ptr [rsp+8], 0\\nmov qword ptr [rsp+16], 0\\nmov qword ptr [rsp+24], 0x7F80\\n"
                "fxrstor [rsp]\\nmov rsp, rbp\\npop rbp\\nlea eax, [rdi+1]\\nret\\n",
                "MXCSR"),
    "ldmxcsr-at-a-call": (X + "push rbx\\npush 0x7F80\\nldmxcsr [rsp]\\nadd rsp, 8\\ncall g\\npush 0x1F80\\n"
                          "ldmxcsr [rsp]\\nadd rsp, 8\\npop rbx\\ninc eax\\nret\\n", "call 0 MXCSR"),
}
T2_RESTORED = {  # changed and put back: no difference (and an x87 push popped again)
    "ldmxcsr": X + "push 0x7F80\\nldmxcsr [rsp]\\nmov dword ptr [rsp], 0x1F80\\nldmxcsr [rsp]\\nadd rsp, 8\\n"
                   "lea eax, [rdi+1]\\nret\\n",
    "fld1-fstp": X + "fld1\\nfstp st(0)\\nlea eax, [rdi+1]\\nret\\n",
}


@pytest.mark.parametrize("case", sorted(T2))
def test_t2_float_control_state_is_compared(case):
    body, diff = T2[case]
    call = "call" in case
    src = (G if call else "") + asm_fn("f", body)
    res, rep = fuzz("x86_64-elf", src, G_C if call else INC, Signature(4, [4]), ("g",) if call else ())
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any(diff in d for d in rep.failure), rep.to_dict()


@pytest.mark.parametrize("case", sorted(T2_RESTORED))
def test_t2_float_control_state_put_back_is_no_difference(case):
    res, rep = fuzz("x86_64-elf", asm_fn("f", T2_RESTORED[case]), INC, Signature(4, [4]))
    assert rep.ok and rep.enough, rep.to_dict()


@pytest.mark.slow
@pytest.mark.parametrize("case", ["ldmxcsr", "fldcw", "fld1-left"])
def test_t2_float_control_state_left_changed_is_not_tested(tmp_path, case):
    f = verdict("x86_64-elf", asm_fn("f", T2[case][0]), INC, tmp_path)
    assert f["verdict"] != pipeline.TESTED, (f["verdict"], f["detail"])


# ------------------------------------------------------------------------------------------- T3
# arm64: AAPCS64 makes a callee keep only d8-d15, the low halves of q8-q15. A callee stub kept the whole of them,
# so an original that parks a value in the upper half of v8 across a call agreed with C that keeps it properly.
G64 = "__attribute__((noinline)) long g(long x) { return x * 3; }\n"
Q8_C = "long g(long);\nlong f(long x) { g(x); return x; }\n"
NEON = "urecpe v16.4s, v17.4s\\n"           # a NEON op the prover leaves UNSUPPORTED (v16: no argument)


def q8_body(lane: str) -> str:
    return (NEON + "stp x29, x30, [sp, #-32]!\\nstr d8, [sp, #16]\\n" + f"mov v8.d[{lane}], x0\\nbl g\\n"
            f"mov x0, v8.d[{lane}]\\n" + "ldr d8, [sp, #16]\\nldp x29, x30, [sp], #32\\nret\\n")


def test_t3_the_upper_half_of_q8_does_not_survive_a_call():
    res, rep = fuzz("aarch64-elf", G64 + asm_fn("f", q8_body("1")), Q8_C, Signature(8, [8]), ("g",))
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any("return value" in d for d in rep.failure), rep.to_dict()


def test_t3_the_lower_half_of_q8_does():
    res, rep = fuzz("aarch64-elf", G64 + asm_fn("f", q8_body("0")), Q8_C, Signature(8, [8]), ("g",))
    assert rep.ok and rep.enough, rep.to_dict()


@pytest.mark.slow
def test_t3_a_value_kept_in_the_upper_half_of_q8_is_not_tested(tmp_path):
    f = verdict("aarch64-elf", G64 + asm_fn("f", q8_body("1")), Q8_C, tmp_path, calls={"f": ["g"]})
    assert f["verdict"] != pipeline.TESTED, (f["verdict"], f["detail"])


# ------------------------------------------------------------------------------------------- T4
# Stack arguments only the original passes: the callee's signature (merged from the C's own calls) gave none, so
# neither version's were read. Now random testing compares the run of slots the original stored above the stack
# pointer at a call no trusted signature describes, as the prover does (assumption A11, equiv._stack_parts).
V = ("#include <stdarg.h>\n__attribute__((noinline)) long v(int n, ...) { va_list ap; va_start(ap, n); long s = 0;"
     " for (int i = 0; i < n; i++) s = s * 31 + va_arg(ap, long); va_end(ap); return s; }\n")
UNDECIDED = {"x86_64-elf": '__asm__ volatile("pmaddwd %%xmm3, %%xmm2" ::: "xmm2");',
             "aarch64-elf": '__asm__ volatile("urecpe v16.4s, v17.4s" ::: "v16");'}
# Not v0-v7: an arm64 original that writes a vector argument register before a call to a callee with no signature
# or a variadic one, where the C leaves another value, gets no TESTED (replay.dropped_vector_args, review S3).
# The original passes eight values to v; the C only those that go in the argument registers (x86 5, arm64 7).
# Not as tail calls: a tail jump to v is refused (its prologue spills the argument registers).
T4_C = {"x86_64-elf": "long v(int n, ...);\nlong f(long a) { return v(8, a, a, a, a, a) - 1; }\n",
        "aarch64-elf": "long v(int n, ...);\nlong f(long a) { return v(8, a, a, a, a, a, a, a + 1) - 1; }\n"}
V_SIG = {"v": Signature(8, [4], variadic=True)}
T4_SAME = "long v(int n, ...);\nlong f(long a) { return v(8, a, a, a, a, a, a, a + 1, a + 2) - 1; }\n"


def t4_original(target: str) -> str:
    return V + "long f(long a) { " + UNDECIDED[target] + " return v(8, a, a, a, a, a, a, a + 1, a + 2) - 1; }\n"


@pytest.mark.parametrize("target", sorted(T4_C))
def test_t4_stack_arguments_only_the_original_passes_are_compared(target):
    res, rep = fuzz(target, t4_original(target), T4_C[target], Signature(8, [8]), ("v",), callee_sigs=V_SIG)
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any("stack argument" in d for d in rep.failure), rep.to_dict()


@pytest.mark.parametrize("target", sorted(T4_C))
def test_t4_the_same_stack_arguments_are_no_difference(target):
    res, rep = fuzz(target, t4_original(target), T4_SAME, Signature(8, [8]), ("v",), callee_sigs=V_SIG)
    assert rep.ok and rep.enough, rep.to_dict()


@pytest.mark.slow
@pytest.mark.parametrize("target", sorted(T4_C))
def test_t4_c_that_drops_variadic_stack_arguments_is_not_tested(tmp_path, target):
    f = verdict(target, t4_original(target), T4_C[target], tmp_path, calls={"f": ["v"]})
    assert f["verdict"] != pipeline.TESTED, (f["verdict"], f["detail"])


# Where the original leaves its last argument register unset, a slot it stored above the stack pointer is likely a
# local: left out, as the prover leaves it, and the verdict says so when the versions differ there (label "stack").
LOCAL = (G64 + asm_fn("f", X + "push rbx\\nsub rsp, 16\\nmov qword ptr [rsp], 5\\nmov rbx, rdi\\n" + PMADDWD
                      + "call g\\nmov rax, rbx\\nadd rsp, 16\\npop rbx\\nret\\n"))


def test_t4_a_local_above_the_stack_pointer_is_left_out_with_a_label():
    res, rep = fuzz("x86_64-elf", LOCAL, Q8_C, Signature(8, [8]), ("g",))
    assert rep.ok and rep.enough and "stack" in rep.skipped, rep.to_dict()
    assert any("callees read no stack argument" in a for a in rep.assumes), rep.assumes


# =========================================================== red team 2 (spike/patches/burn/tested-redteam2.md)
# ------------------------------------------------------------------------------------------- R1
# Return-address signing with a signed copy: execute tracked a signature by x30's value, so a check (or strip)
# of x30 used it up while a signed copy was still live on the stack or in another register, and the return to
# that copy went unnoticed. The prover refuses these (symex._PAC_NO), but only its first refusal is reported:
# an earlier undecided instruction (urecpe) hid it. Now execute signs for real, as hardware with the keys on:
# x30 gets a signed value, the copies carry it, a check gives back the plain value, and a return to a signed
# value stops the run (LIMIT_MACHINE).
URECPE = "urecpe v1.2s, v1.2s\\n"
PAC_COPIES = {
    "save-check-reload": "paciasp; sub sp, sp, #16; str x30, [sp]; add sp, sp, #16; autiasp; sub sp, sp, #16; "
                         "ldr x30, [sp]; add sp, sp, #16; add w0, w0, #1; ret",
    "copy-check-ret-x9": "paciasp; mov x9, x30; autiasp; add w0, w0, #1; ret x9",
    "save-strip-reload": "paciasp; mov x9, x30; xpaclri; mov x30, x9; add w0, w0, #1; ret",
    "strip-check": "paciasp; xpaclri; autiasp; add w0, w0, #1; ret",
}


def a64_execute(text: str, seed: int = 1) -> replay.Run:
    code = a64_asm(text)
    sc = replay.random_scenario(AARCH64, random.Random(seed))
    return replay.execute(AARCH64, [(0x10000, code)], 0x10000, sc, {}, set(), readonly=[(0x10000, 0x10000 + len(code))])


@pytest.mark.parametrize("case", sorted(PAC_COPIES))
def test_r1_a_return_to_a_signed_copy_stops_the_run(case):
    run = a64_execute(PAC_COPIES[case])
    assert run.machine and replay.PAC_RETURN in run.machine, (run.machine, run.error)


@pytest.mark.parametrize("case", sorted(PAC_COPIES))
def test_r1_an_earlier_undecided_instruction_does_not_hide_it(case):
    body = URECPE + PAC_COPIES[case].replace("; ", "\\n") + "\\n"
    res, rep = fuzz("aarch64-elf", asm_fn("f", body), INC, Signature(4, [4]))
    assert res.verdict == equiv.UNSUPPORTED and "urecpe" in res.reason.lower(), (res.verdict, res.reason)
    assert rep.machine == rep.runs and not rep.enough, rep.to_dict()


@pytest.mark.parametrize("name", sorted(PAC_CLANG))
@pytest.mark.parametrize("sign, ret", [("paciasp", "autiasp; ret"), ("pacibsp", "retab")], ids=["a", "retab"])
def test_r1_clang_pac_ret_code_still_runs(name, sign, ret):
    run = a64_execute(f"{sign}; " + PAC_CLANG[name][0].replace("RET", ret))
    assert run.machine is None and run.error is None, (run.machine, run.error)


def test_r1_clang_pac_ret_code_behind_an_undecided_instruction_is_still_tested():
    body = URECPE + "paciasp\\nstr x30, [sp, #-16]!\\nadd w0, w0, #1\\nldr x30, [sp], #16\\nautiasp\\nret\\n"
    res, rep = fuzz("aarch64-elf", asm_fn("f", body), INC, Signature(4, [4]))
    assert res.verdict == equiv.UNSUPPORTED and rep.ok and rep.enough and not rep.machine, rep.to_dict()


@pytest.mark.slow
def test_r1_a_signed_copy_behind_an_undecided_instruction_is_not_tested(tmp_path):
    body = URECPE + PAC_COPIES["copy-check-ret-x9"].replace("; ", "\\n") + "\\n"
    f = verdict("aarch64-elf", asm_fn("f", body), INC, tmp_path)
    assert f["verdict"] == pipeline.UNKNOWN, (f["verdict"], f["detail"])


# ------------------------------------------------------------------------------------------- R2
# The x87 tag word: a register left full outlives the function (the ABI wants the x87 stack empty at calls and
# returns; the caller's next push overflows into it). fp_state compared only the stack top, and Unicorn starts
# every tag full (0x5555), which is what MMX leaves. Runs now start with every tag empty (0xffff) and compare
# which registers are full.
R2 = {
    "fld1-fincstp": X + "fld1\\nfincstp\\nlea eax, [rdi+1]\\nret\\n",
    "mmx-no-emms": X + PMADDWD + "movd mm0, edi\\nmovd eax, mm0\\nadd eax, 1\\nret\\n",
}
R2_EMPTY = {"mmx-emms": X + PMADDWD + "movd mm0, edi\\nmovd eax, mm0\\nemms\\nadd eax, 1\\nret\\n"}


@pytest.mark.parametrize("case", sorted(R2))
def test_r2_x87_registers_left_full_are_compared(case):
    res, rep = fuzz("x86_64-elf", asm_fn("f", R2[case]), INC, Signature(4, [4]))
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any("x87 registers in use" in d for d in rep.failure), rep.to_dict()


@pytest.mark.parametrize("case", sorted(R2_EMPTY))
def test_r2_x87_registers_emptied_again_are_no_difference(case):
    res, rep = fuzz("x86_64-elf", asm_fn("f", R2_EMPTY[case]), INC, Signature(4, [4]))
    assert rep.ok and rep.enough, rep.to_dict()


# ------------------------------------------------------------------------------------------- R3
# Sticky floating-point exception flags the original sets (by writing them, or by an operation that raises
# them) and the C doesn't: the prover leaves them uncompared only under the label "fpflags" (A13); random
# testing dropped both the comparison and the label. Now it reads the flags at each call and at the exit, and
# a TESTED verdict where they differed carries that label.
R3 = {
    "x86_64-elf mxcsr-flag": ("x86_64-elf", X + "push 0x1F81\\nldmxcsr [rsp]\\npop rax\\nlea eax, [rdi+1]\\nret\\n"),
    "x86_64-elf x87-divide-by-zero": ("x86_64-elf", X + "fldz\\nfld1\\nfdivrp st(1), st(0)\\nfstp st(0)\\n"
                                                    "lea eax, [rdi+1]\\nret\\n"),
    "aarch64-elf invalid": ("aarch64-elf", URECPE + "fmov d2, xzr\\nfdiv d2, d2, d2\\nadd w0, w0, #1\\nret\\n"),
}


@pytest.mark.parametrize("case", sorted(R3))
def test_r3_exception_flags_the_original_sets_are_labelled(case):
    target, body = R3[case]
    res, rep = fuzz(target, asm_fn("f", body), INC, Signature(4, [4]))
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert rep.ok and rep.enough and "fpflags" in rep.skipped, rep.to_dict()
    assert any("floating-point exception flags" in a for a in rep.assumes), rep.assumes


def test_r3_no_flags_no_label():
    res, rep = fuzz("x86_64-elf", asm_fn("f", X + PMADDWD + "lea eax, [rdi+1]\\nret\\n"), INC, Signature(4, [4]))
    assert rep.ok and rep.enough and "fpflags" not in rep.skipped, rep.to_dict()


# ------------------------------------------------------------------------------------------- R4
# Stack arguments the original stores where the rewrite's own run can't reach: the C's frame is shallower (its
# one stack argument, aligned by a push, puts the next slot at its entry stack pointer), or the C tail-calls (its
# callee loads the function's own incoming stack arguments). The comparison skipped a slot the rewrite's run
# didn't hold; now the rewrite's memory is read at every slot the original stored, wherever it lies, also at
# tail calls, and a slot missing from it is never taken for agreement.
R4 = {   # (original's call, the C's call): the C drops the last variadic value
    "shallow-frame": ("v(7, a, a, a, a, a, a + 1, a + 2) - 1", "v(7, a, a, a, a, a, a + 1) - 1"),
    "c-tail-call": ("v(6, a, a, a, a, a, a + 1)", "v(6, a, a, a, a, a)"),
}


@pytest.mark.parametrize("case", sorted(R4))
def test_r4_stack_arguments_where_the_rewrite_has_none_are_compared(case):
    orig, rec = R4[case]
    src = V + "long f(long a) { " + UNDECIDED["x86_64-elf"] + f" return {orig}; }}\n"
    res, rep = fuzz("x86_64-elf", src, f"long v(int n, ...);\nlong f(long a) {{ return {rec}; }}\n",
                    Signature(8, [8]), ("v",), callee_sigs=V_SIG)
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any("stack argument" in d for d in rep.failure), rep.to_dict()


def test_r4_a_slot_missing_from_the_rewrite_is_not_agreement():
    sa = replay.StackArgs({0: MASK8}, {0: 1}, replay.SET, False)
    run = lambda st: replay.Run(regs={}, writes={}, events=[(0x10, ())], stack_args=st)  # noqa: E731
    assert replay._stack_arg_diffs(AARCH64, Signature(8, [8]), run({0: sa}), run({})) != []
    assert replay._stack_arg_diffs(AARCH64, Signature(8, [8]),
                                   run({0: sa}), run({0: replay.StackArgs({}, {}, replay.SET, False)})) != []


MASK8 = (1 << 64) - 1


# ------------------------------------------------------------------------------------------- R5
# A run of undeclared stack-argument slots is read up to the prover's MAX_STACK_RUN (128 slots), and one that
# reaches it makes the run inconclusive (the prover refuses), instead of being cut at 16 slots with no label.
def test_r5_the_run_goes_as_far_as_the_provers():
    from drdoom import symex
    assert replay.STACK_RUN_SLOTS == symex.MAX_STACK_RUN


def test_r5_a_run_past_the_provers_limit_says_nothing():
    from tests.test_holes_f2 import asm as x86_asm
    from drdoom.arch import X86_64
    n = replay.STACK_RUN_SLOTS + 2
    code = x86_asm(f"sub rsp, {8 * n + 8}; " + "; ".join(f"mov qword ptr [rsp + {8 * i}], rcx" for i in range(n))
                   + f"; mov rax, 0x200000; call rax; add rsp, {8 * n + 8}; ret")
    sc = replay.random_scenario(X86_64, random.Random(1))
    run = replay.execute(X86_64, [(0x10000, code)], 0x10000, sc, {}, {0x200000})
    assert run.emulator_limit and "undeclared stack-argument slots" in run.emulator_limit, (run.emulator_limit,
                                                                                              run.error)
    assert replay.inconclusive_reason(run, run) is not None


# ------------------------------------------------------------------------------------------- tail calls
# The rewrite tail-calls g (it passes only register arguments): its callee then loads the function's own incoming
# stack arguments, which are compared with what the original stored for the call (as the prover does: eb.stack_at).
G10 = ("__attribute__((noinline)) int g(int a, int b, int c, int d, int e, int f, int g, int h, int j, int k)"
       " { return a + b + c + d + e + f + g + h + j * 100 + k; }\n")
G8_C = "int g(int, int, int, int, int, int, int, int);\nint f(int x) { return g(0, 0, 0, 0, 0, 0, 0, 0); }\n"
TAIL_C = {"x86_64-elf": "int g(int, int, int, int, int, int);\nint f(int x) { return g(0, 0, 0, 0, 0, 0); }\n",
          "aarch64-elf": G8_C, "aarch64-macho": G8_C}
UNDECIDED_ANY = {**UNDECIDED, "aarch64-macho": UNDECIDED["aarch64-elf"]}


@pytest.mark.parametrize("target", sorted(TAIL_C))
def test_t4_a_rewrite_that_tail_calls_is_compared(target):
    orig = G10 + ("int f(int x) { " + UNDECIDED_ANY[target] + " return g(0, 0, 0, 0, 0, 0, 0, 0, x, x + 1); }\n")
    res, rep = fuzz(target, orig, TAIL_C[target], Signature(4, [4]), ("g",))
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any("(undeclared)" in d for d in rep.failure), rep.to_dict()


# ------------------------------------------------------------------------------------------- Apple arm64
# Apple arm64 packs named stack arguments at their natural size and passes every variadic argument on the stack,
# so random testing reads the run from the stack pointer byte by byte (replay.PACKED), and only when the C passes
# nothing on the stack: otherwise its build lays those out the Linux way (build.Unsupported) and the same bytes
# mean different arguments (test_apple_abi E2C), and each such call makes the verdict UNKNOWN instead.
G10_ORIG = G10 + ("int f(int x) { __asm__ volatile(\"urecpe v2.4s, v3.4s\" ::: \"v2\");"
                  " return g(0, 0, 0, 0, 0, 0, 0, 0, x, x + 1); }\n")
G10_C = ("int g(int, int, int, int, int, int, int, int, int, int);\n"
         "int f(int x) { return g(0, 0, 0, 0, 0, 0, 0, 0, x, x + 1); }\n")


def test_t4_apple_packed_stack_arguments_only_the_original_passes_are_compared():
    # j and k share the first 8 bytes above sp (4 bytes each); x7 is set (h = 0), so they are compared outright.
    res, rep = fuzz("aarch64-macho", G10_ORIG, G8_C, Signature(4, [4]), ("g",))
    assert res.verdict == equiv.UNSUPPORTED, (res.verdict, res.reason)
    assert not rep.ok and any("stack bytes 0-7 (undeclared)" in d for d in rep.failure), rep.to_dict()


def test_t4_apple_stack_arguments_the_linux_build_lays_out_differently_are_not_read():
    # E2C: the same C, built the Linux way (j and k in two 8-byte slots): no false counterexample.
    from drdoom import build, contract, verify
    img = original(G10_ORIG, "aarch64-macho")
    with pytest.raises(build.Unsupported) as ei:
        build.recompile(G10_C, "f", img.arch, {"g": img.symbols["g"]}, base=build.recompile_base(img),
                        abi=contract.APPLE_ARM64)
    a_addr, a_code = img.function_bytes("f")
    pair = verify.Pair(img, a_addr, a_code, ei.value.rec, Signature(4, [4]), {}, "f")
    assert pair.stack_layout == replay.NOT_READ
    rep = pair.fuzz(60)
    assert rep.ok, rep.to_dict()


def test_t4_apple_variadic_arguments_the_c_drops_are_read():
    # Apple passes all eight variadic arguments on the stack and leaves x1-x7 unset; the C declares v with one
    # fixed argument and passes nothing on the stack, so the bytes are read (PACKED). The original leaves x7
    # unset: left out with the "stack" label, as the prover does.
    orig = V + ("long f(long a) { __asm__ volatile(\"urecpe v2.4s, v3.4s\" ::: \"v2\");"
                " return v(8, a, a, a, a, a, a, a + 1, a + 2) - 1; }\n")
    res, rep = fuzz("aarch64-macho", orig, "long v(int n);\nlong f(long a) { return v(8) - 1; }\n",
                    Signature(8, [8]), ("v",), callee_sigs=V_SIG)
    assert "stack" in rep.skipped or not rep.ok, rep.to_dict()
