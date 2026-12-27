"""Wrong TESTED verdicts from what the emulator can't see (red team merge-3, spike/patches/burn/merge3-redteam.md).

F1: Unicorn runs code as the kernel (x86 ring 0, arm64 EL1), with no system calls and its own CPU's ids: syscall
and sysenter do nothing, privileged instructions (mov cr0, cli, wrmsr, mrs sctlr_el1, msr daifset) just run, and
cpuid or midr_el1 give the emulator's values. An original using them was TESTED against C that does none of it.
Now a run that reaches such an instruction stops there and says nothing (replay.LIMIT_MACHINE), any such run rules
out TESTED (FuzzReport.machine), and when the prover refused machine state, or the original has a system
instruction anywhere, random testing doesn't stand in for the proof at all (pipeline.machine_refusal).
"""

from __future__ import annotations

import json
import random
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import equiv, pipeline, replay, symex, verify
from drdoom.arch import AARCH64, X86_64
from drdoom.persona import Output
from drdoom.symex import Signature
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import _pair, original
from tests.test_pipeline import good
from tests.test_pipeline import run as run_pipeline
from tests.test_pipeline import x86  # noqa: F401 - fixture
from tests.test_system_writes import PAC_CLANG, PLUS1_A64, a64_asm

# TESTED needs verify.MIN_CONCLUSIVE (50) conclusive runs: 60 agreeing runs gave TESTED before the fixes.
OPTIONS = pipeline.Options(timeout_ms=60000, fuzz_proven=20, fuzz_tested=60, max_repairs=0)
X = ".intel_syntax noprefix\\n"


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


INC = "int f(int x) { return x + 1; }\n"
LINC = "long f(long x) { return x + 1; }\n"
# (target, original's assembly, recovered C): each was TESTED, 500 of 500 runs agreeing (red team p/priv.py).
F1_CASES = {
    "x86-syscall": ("x86_64-elf", X + "mov eax, 39\\nsyscall\\nret\\n", "int f(void) { return 39; }\n"),
    "x86-cr0": ("x86_64-elf", X + "mov rax, cr0\\nlea eax, [rdi+1]\\nret\\n", INC),
    "x86-cli": ("x86_64-elf", X + "cli\\nlea eax, [rdi+1]\\nret\\n", INC),
    "x86-wrmsr": ("x86_64-elf", X + "mov ecx, 0x10\\nxor eax, eax\\nxor edx, edx\\nwrmsr\\nlea eax, [rdi+1]\\nret\\n", INC),
    "x86-cpuid": ("x86_64-elf", X + "push rbx\\nmov eax, 1\\ncpuid\\npop rbx\\nret\\n", "int f(void) { return 0x306c4; }\n"),
    "a64-sctlr": ("aarch64-elf", "mrs x1, sctlr_el1\\nadd x0, x0, #1\\nret\\n", LINC),
    "a64-daifset": ("aarch64-elf", "msr daifset, #2\\nadd x0, x0, #1\\nret\\n", LINC),
    "a64-midr": ("aarch64-elf", "mrs x0, midr_el1\\nret\\n", "long f(void) { return 0xf0510; }\n"),
}
SIGS = {INC: Signature(4, [4]), LINC: Signature(8, [8])}


@pytest.mark.slow
@pytest.mark.parametrize("case", sorted(F1_CASES))
def test_f1_machine_state_is_never_tested(tmp_path, case):
    target, body, rec = F1_CASES[case]
    f = verdict(target, asm_fn("f", body), rec, tmp_path)
    assert f["verdict"] == pipeline.UNKNOWN, (f["verdict"], f["detail"])
    assert f["fuzz"]["system"] and "random testing can't test" in f["detail"], f["detail"]


@pytest.mark.parametrize("case", sorted(F1_CASES))
def test_f1_runs_reaching_a_system_instruction_say_nothing(case):
    """The replay half on its own: every run stops at the instruction, says nothing and rules out TESTED."""
    target, body, rec = F1_CASES[case]
    img = original(asm_fn("f", body), target)
    pair = _pair(img, "f", rec, SIGS.get(rec, Signature(4 if rec.startswith("int") else 8, [])), {}, [])
    rep = pair.fuzz(60)
    assert rep.ok and rep.machine == rep.runs == 60 and rep.conclusive == 0 and not rep.enough, rep.to_dict()
    assert rep.inconclusive == {replay.LIMIT_MACHINE: 60} and "the original version ran" in rep.machine_detail
    assert pair.system_instruction()


# Only x = 0xcd1698158a71780f takes the syscall (x * K == C): the sampler draws constants from the code, not this.
GUARDED = X + ("movabs rcx, 0xbf584a7c9e377c15\\nmov rax, rdi\\nimul rax, rcx\\nmovabs rcx, 0x0e6a2c915eaf1d3b\\n"
               "cmp rax, rcx\\njne 1f\\nmov eax, 39\\nsyscall\\n1:\\nlea rax, [rdi+1]\\nret\\n")


def test_f1_a_guarded_system_instruction_is_found_in_the_code():
    """No random run reaches the syscall (x is never the constant), but the original has one."""
    img = original(asm_fn("f", GUARDED), "x86_64-elf")
    pair = _pair(img, "f", LINC, Signature(8, [8]), {}, [])
    rep = pair.fuzz(60)
    assert rep.enough and not rep.machine, rep.to_dict()            # what random testing alone would say
    assert pair.system_instruction().startswith("the original: SYSCALL at "), pair.system_instruction()


@pytest.mark.slow
def test_f1_a_guarded_system_instruction_is_not_tested(tmp_path):
    f = verdict("x86_64-elf", asm_fn("f", GUARDED), LINC, tmp_path)
    assert f["verdict"] == pipeline.UNKNOWN and f["fuzz"]["system"], (f["verdict"], f["detail"])


def no_proof(monkeypatch, reason: str):
    monkeypatch.setattr(verify.Pair, "prove", lambda self, *a, **k: equiv.Result(equiv.UNSUPPORTED, reason))
    monkeypatch.setattr(verify.Pair, "fuzz", lambda self, runs=200, seed=None, **k: verify.FuzzReport(runs=60,
                                                                                                 conclusive=60))


@pytest.mark.slow
@pytest.mark.parametrize("reason, machine", [
    ("reads CR0, a system register the prover does not model (a counter, an id or a status register: one value "
     "shared by both versions would hide a difference)", True),
    ("writes IF, a system register the prover does not model", True),
    ("CALLOTHER wrmsr at 0x201129 (WRMSR )", True),
    ("CALLOTHER cpuid_Version_info at 0x201126 (CPUID )", True),
    ("CALLOTHER drdoom_refused: msr daifset,#0x2: writes a system register, which the prover does not model at "
     "0x210120 (msr DAIFSet, #0x2)", True),
    ("CALLOTHER drdoom_refused: wbinvd: writes back and invalidates the caches (a fault in user mode), which the "
     "prover does not model at 0x201126 (WBINVD )", True),
    ("CALLOTHER rdtsc at 0x201126 (RDTSC )", True),
    # Not machine state: a vector op the emulator runs as the chip does, and a layout the prover can't read.
    ("CALLOTHER pmaddwd at 0x201126 (PMADDWD XMM0, XMM1)", False),
    ("the C's float layout differs from Ghidra's", False),
])
def test_f1_no_tested_fallback_when_the_prover_refused_machine_state(x86, tmp_path, monkeypatch, reason, machine):
    """The pipeline half on its own: random testing that agrees on every run still gives no TESTED when what the
    prover refused is machine state."""
    no_proof(monkeypatch, reason)
    report, _, _ = run_pipeline(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    if machine:
        assert f.verdict == pipeline.UNKNOWN and f.fuzz["system"] == reason, (f.verdict, f.detail)
        assert "that is machine state, which random testing can't test" in f.detail, f.detail
        assert pipeline.verdict_text(f) == "UNKNOWN (uses machine state random testing can't test)"
    else:
        assert f.verdict == pipeline.TESTED and "system" not in f.fuzz, (f.verdict, f.detail)


def test_f1_machine_runs_in_the_fuzz_report_rule_out_tested(x86, tmp_path, monkeypatch):
    monkeypatch.setattr(verify.Pair, "prove", lambda self, *a, **k: equiv.Result(equiv.UNKNOWN, "timeout"))
    monkeypatch.setattr(verify.Pair, "fuzz", lambda self, runs=200, seed=None, **k: verify.FuzzReport(
        runs=200, conclusive=190, inconclusive={replay.LIMIT_MACHINE: 10}, machine=10,
        machine_detail="the original version ran SYSCALL at 0x10: a system call"))
    report, _, _ = run_pipeline(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.UNKNOWN and "in 10 of 200 runs random testing reached a system" in f.detail
    assert f.fuzz["machine"] == 10 and not f.fuzz["enough"]


X86_SYSTEM = {"syscall": "0f05", "sysenter": "0f34", "int 0x80": "cd80", "cpuid": "0fa2", "rdtsc": "0f31",
              "mov rax, cr0": "0f20c0", "cli": "fa", "wrmsr": "0f30", "mov ax, cs": "668cc8", "pushfq": "9c"}
X86_USER = {"mov rax, fs:[0x28]": "64488b042528000000", "int3": "cc", "ud2": "0f0b", "ret": "c3",
            "lea eax, [rdi+1]": "8d4701", "div ecx": "f7f1"}
A64_SYSTEM = {"svc #0": "d4000001", "mrs x1, sctlr_el1": "d5381001", "msr daifset, #2": "d50342df",
              "mrs x0, midr_el1": "d5380000", "mrs x0, cntvct_el0": "d53be040"}
A64_USER = {"mrs x0, tpidr_el0": "d53bd040", "mrs x0, nzcv": "d53b4200", "msr nzcv, x0": "d51b4200",
            "dc civac, x0": "d50b7e20", "add x0, x0, #1": "91000400", "ret": "d65f03c0", "brk #1": "d4200020"}


def a64(word: str) -> bytes:
    return int(word, 16).to_bytes(4, "little")


def test_f1_system_instructions_are_recognised():
    for text, code in X86_SYSTEM.items():
        assert replay.machine_instruction(X86_64, 0x1000, bytes.fromhex(code)), text
    for text, code in X86_USER.items():
        assert replay.machine_instruction(X86_64, 0x1000, bytes.fromhex(code)) is None, text
    for text, word in A64_SYSTEM.items():
        assert replay.machine_instruction(AARCH64, 0x1000, a64(word)), text
    for text, word in A64_USER.items():
        assert replay.machine_instruction(AARCH64, 0x1000, a64(word)) is None, text


def _execute(arch, code: bytes, seed: int = 1) -> replay.Run:
    sc = replay.random_scenario(arch, random.Random(seed))
    return replay.execute(arch, [(0x10000, code)], 0x10000, sc, {}, set(), readonly=[(0x10000, 0x10000 + len(code))])


def test_f1_the_hooks_stop_a_run_and_leave_faults_as_they_were(monkeypatch):
    run = _execute(X86_64, bytes.fromhex("b827000000" "0f05" "c3"))      # mov eax, 39; syscall; ret
    assert run.machine and "SYSCALL at 0x10005" in run.machine, run.machine
    assert replay.inconclusive_reason(run, run)[0] == replay.LIMIT_MACHINE
    assert replay.compare(X86_64, Signature(4, []), 0, run, _execute(X86_64, bytes.fromhex("b827000000c3")),
                          lambda a: 0, lambda a: 0) == []
    # Exceptions that are no system call still end the run as a fault, as they did with no interrupt hook.
    run = _execute(X86_64, bytes.fromhex("31c9" "f7f1" "c3"))            # xor ecx, ecx; div ecx; ret
    assert run.machine is None and run.fault_kind == replay.FAULT_DIV and "UC_ERR_EXCEPTION" in run.error
    run = _execute(X86_64, bytes.fromhex("cc" "c3"))                     # int3
    assert run.machine is None and "UC_ERR_EXCEPTION" in run.error
    run = _execute(AARCH64, a64("d4200020") + a64("d65f03c0"))          # brk #1
    assert run.machine is None and "UC_ERR_EXCEPTION" in run.error
    # The interrupt and syscall hooks on their own (the instruction check switched off).
    monkeypatch.setattr(replay, "machine_reason", lambda *a: None)
    monkeypatch.setattr(replay, "_CODE_FACTS", {})
    for code, seen in ((bytes.fromhex("0f05c3"), "syscall"), (bytes.fromhex("0f34c3"), "sysenter"),
                       (bytes.fromhex("cd80c3"), "software interrupt (0x80)")):
        run = _execute(X86_64, code)
        assert run.machine and seen in run.machine, (code.hex(), run.machine, run.error)
    run = _execute(AARCH64, a64("d4000001") + a64("d65f03c0"))          # svc #0
    assert run.machine and "software interrupt (0x2)" in run.machine, run.machine


# F5: replay decided call or jump from the return address on the stack (x86) or in x30 (arm64) and the call
# instruction before it, without checking that the call ran. An original that pushes a return point and jumps,
# with a dead `call tgt` just before the return point, was a jump to the prover (refused: tgt reads a register
# its jumper left) and a call to random testing, which then never asked the jump question: TESTED for C that
# calls tgt with that register holding whatever its own caller left. Now a transfer is a call only when the last
# block the code ran ended with that call instruction (replay.execute's called()).
F5_CASES = {
    "x86_64-elf": (asm_fn("tgt", X + "lea rax, [r11 + 1]\\nret\\n")
                   + asm_fn("f", X + "mov r11, rdi\\nlea rax, [rip + 1f]\\npush rax\\njmp tgt\\ncall tgt\\n1:\\n"
                                 "add rax, 1\\nret\\n")),
    "aarch64-elf": (asm_fn("tgt", "add x0, x9, #1\\nret\\n")
                    + asm_fn("f", "str x30, [sp, #-16]!\\nmov x9, x0\\nadr x30, 1f\\nb tgt\\nbl tgt\\n1:\\n"
                                  "add x0, x0, #1\\nldr x30, [sp], #16\\nret\\n")),
}
F5_C = "long tgt(long a);\nlong f(long x) { return tgt(x) + 1; }\n"


@pytest.mark.slow
@pytest.mark.parametrize("target", sorted(F5_CASES))
def test_f5_a_jump_dressed_as_a_call_is_not_tested(tmp_path, target):
    f = verdict(target, F5_CASES[target], F5_C, tmp_path, calls={"f": ["tgt"]})
    assert f["verdict"] != pipeline.TESTED, (f["verdict"], f["detail"])
    assert f["fuzz"]["refused"] == f["fuzz"]["runs"], f["fuzz"]


@pytest.mark.parametrize("target", sorted(F5_CASES))
def test_f5_random_testing_takes_the_jump_for_a_jump(target):
    img = original(F5_CASES[target], target)
    pair = _pair(img, "f", F5_C, Signature(8, [8]), {}, ["tgt"])
    tgt = img.symbols["tgt"]
    assert pair.target_refusal(tgt, True) and pair.target_refusal(tgt, False) is None
    rep = pair.fuzz(60)
    assert rep.refused == 60 and not rep.enough and "reached" in rep.refused_detail, rep.to_dict()


# S2 (spike/patches/burn/source-holes-review.md): C with a float signature for an integer function. Ghidra's
# prototype and the C disagree about floats, so the prover is skipped (pipeline.make_plan), and random testing
# compared only xmm0 / d0, which neither version touches: TESTED, 500 of 500, for C that reads its argument
# from the wrong register and leaves the result register as it was. Now random testing also watches the integer
# result register Ghidra's prototype names (verify.Pair.watch_ret): different values there rule out TESTED.
@pytest.mark.slow
@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_s2_a_float_signature_for_an_integer_function_is_not_tested(tmp_path, target):
    img = original("long f(long x) { return x * 3; }\n", target)
    out = tmp_path / "out"
    con = Console(record=True, width=200, color_system=None)
    scribe = FakeScribe({"f": [answer("f", "double f(double x) { return x; }\n")]})
    pipeline.run(img.path, out, scribe, Output("quiet", console=con, err_console=con),
                 analyze=fake_analyze(img, ["f"], calls={}, data={}), options=OPTIONS)
    (f,) = [fn for fn in json.loads((out / "report.json").read_text())["functions"] if fn["orig_name"] == "f"]
    assert f["verdict"] != pipeline.TESTED, (f["verdict"], f["detail"])
    assert "returns an integer in" in f["fuzz"]["float_blind"], f["fuzz"]


# The recovered C's own system instruction counts too (Pair.system_instruction): a guarded cycle-counter read
# that no random run reaches (only x = 0xcd1698158a71780f takes it) still rules out TESTED. (In the pipeline
# scribe refuses `__builtin_` names and build every header with an intrinsic; Pair takes the C as built.)
GUARD_C = "(unsigned long)x * 0xbf584a7c9e377c15ul == 0x0e6a2c915eaf1d3bul"
COUNTER_C = "long f(long x) { if (" + GUARD_C + ") return (long)__builtin_readcyclecounter(); return x + 1; }\n"


@pytest.mark.parametrize("target, mnem", [("x86_64-elf", "RDTSC"), ("aarch64-elf", "mrs x0, cntvct_el0")])
def test_f1_a_guarded_system_instruction_in_the_c_is_found(target, mnem):
    img = original(LINC, target)
    pair = _pair(img, "f", COUNTER_C, Signature(8, [8]), {}, [])
    rep = pair.fuzz(60)
    assert rep.enough and not rep.machine, rep.to_dict()            # what random testing alone would say
    found = pair.system_instruction()
    assert found.startswith(f"the recovered C: {mnem}"), found


# F4 (red team merge-4, spike/patches/burn/merge4-redteam.md): instructions that machines run differently, the
# emulator being one of them. Unicorn runs pointer authentication with the keys off (every pac / aut hint and
# retaa / retab a no-op), keeps no memory tags and has no shadow stack. The prover refuses return-address signing
# that does not pair up (symex._PAC_NO), and sleigh_fixes the rest, but random testing then agreed on every run:
# TESTED for originals that trap or fault on hardware with the keys on. Now execute checks the pairing as it runs
# (a failed check, or a return to a signed address, stops the run: LIMIT_MACHINE), the other instructions stop a
# run as system instructions do (replay.ONE_MACHINE), and the pipeline gives no TESTED when the prover refused one.
def macho_fn(name: str, body: str) -> str:
    """A C file holding one Mach-O function written in assembly."""
    return f'__asm__(".globl _{name}\\n.p2align 2\\n_{name}:\\n{body}");\n'


PAUTH = ".arch_extension pauth\\n"          # retab in an ELF build (Mach-O arm64 takes it as it is)
F4_PAC = {   # tests/test_system_writes.py PAC_BAD: the prover refuses them all ("cannot match")
    "aut-unsigned": "autiasp\\nadd w0, w0, #1\\nret\\n",
    "sign-no-aut": "pacibsp\\nadd w0, w0, #1\\nret\\n",
    "retab-unsigned": PAUTH + "add w0, w0, #1\\nretab\\n",
}
F4_PAIRED = {  # signed and checked with the same key and stack pointer: PROVEN, and random testing runs it
    "aarch64-elf": "paciasp\\nstr x30, [sp, #-16]!\\nadd w0, w0, #1\\nldr x30, [sp], #16\\nautiasp\\nret\\n",
    "aarch64-macho": "pacibsp\\nstp x29, x30, [sp, #-16]!\\nadd w0, w0, #1\\nldp x29, x30, [sp], #16\\nretab\\n",
}
F4_RDSSP = X + "xor eax, eax\\nrdsspd eax\\ntest eax, eax\\njz 1f\\nmov eax, 2\\nret\\n1:\\nlea eax, [rdi + 1]\\nret\\n"
F4_TARGETS = ("aarch64-elf", "aarch64-macho")


def f4_source(target: str, body: str) -> str:
    return macho_fn("f", body) if target.endswith("macho") else asm_fn("f", body)


@pytest.mark.parametrize("target", F4_TARGETS)
@pytest.mark.parametrize("case", sorted(F4_PAC))
def test_f4_return_address_signing_that_does_not_pair_up_stops_every_run(target, case):
    img = original(f4_source(target, F4_PAC[case]), target)
    pair = _pair(img, "f", INC, Signature(4, [4]), {}, [])
    res = pair.prove()
    assert res.verdict == equiv.UNSUPPORTED and symex._PAC_NO in res.reason, (res.verdict, res.reason)
    rep = pair.fuzz(60)
    assert rep.ok and rep.machine == 60 and not rep.enough, rep.to_dict()
    assert replay.PAC_RETURN in rep.machine_detail, rep.machine_detail
    assert pipeline.machine_refusal(AARCH64, res) == res.reason


@pytest.mark.parametrize("target", F4_TARGETS)
def test_f4_paired_return_address_signing_is_proven_and_runs(target):
    img = original(f4_source(target, F4_PAIRED[target]), target)
    pair = _pair(img, "f", INC, Signature(4, [4]), {}, [])
    assert pair.prove().verdict == equiv.PROVEN
    rep = pair.fuzz(60)
    assert rep.ok and rep.enough and not rep.machine, rep.to_dict()


def test_f4_a_reserved_nop_with_a_register_operand_stops_every_run():
    img = original(asm_fn("f", F4_RDSSP), "x86_64-elf")
    pair = _pair(img, "f", INC, Signature(4, [4]), {}, [])
    res = pair.prove()
    assert res.verdict == equiv.UNSUPPORTED and "(NOP EAX)" in res.reason, res.reason
    rep = pair.fuzz(60)
    assert rep.ok and rep.machine == 60 and not rep.enough, rep.to_dict()
    assert replay.RESERVED_NOP in rep.machine_detail, rep.machine_detail
    assert pipeline.machine_refusal(X86_64, res) == res.reason
    assert pair.system_instruction().startswith("the original: NOP EAX at "), pair.system_instruction()


A64_ONE_MACHINE = {"pacia x0, x1": ("dac10020", replay.PAC), "autda x0, x1": ("dac11820", replay.PAC),
                   "stg x0, [x1]": ("d9200820", replay.MTE), "irg x0, x0": ("9ac01000", replay.MTE)}
# Return-address signing is checked as it runs (on_pac), not refused on sight: paired, it is PROVEN.
A64_PAC_RET = {"paciasp": "d503233f", "autiasp": "d50323bf", "pacibsp": "d503237f", "retab": "d65f0fff",
               "xpaclri": "d50320ff"}


def test_f4_instructions_machines_run_differently_are_recognised():
    assert replay.machine_reason("x86_64", "NOP", "EAX") == replay.RESERVED_NOP
    for body in ("", "dword ptr [RAX]", "word ptr [RAX + RAX*0x1]"):        # compilers' padding
        assert replay.machine_reason("x86_64", "NOP", body) is None, body
    for text, (word, why) in A64_ONE_MACHINE.items():
        found = replay.machine_instruction(AARCH64, 0x1000, a64(word))
        assert found and found.endswith(why), (text, found)
    for text, word in A64_PAC_RET.items():
        assert replay.machine_instruction(AARCH64, 0x1000, a64(word)) is None, text


# Each run on its own (execute): clang's pac-ret code (tests/test_system_writes.py PAC_CLANG, every key and return)
# and a strip of a return address that is then returned to or checked run to the end; what doesn't pair up stops.
PAC_RUNS = [f"{sign}; " + body.replace("RET", ret) for body, _ in PAC_CLANG.values()
            for sign, ret in (("paciasp", "autiasp; ret"), ("pacibsp", "autibsp; ret"), ("pacibsp", "retab"),
                              ("paciasp", "retaa"))]
PAC_RUNS += ["pacibsp; autibsp; xpaclri; " + PLUS1_A64, "paciasp; xpaclri; " + PLUS1_A64,
             "bti c; paciasp; nop; csdb; autiasp; " + PLUS1_A64]
PAC_STOPS = {"autiasp; " + PLUS1_A64: "autiasp", "paciasp; " + PLUS1_A64: "a signed address",
             "add w0, w0, #1; retab": "retab", "paciasp; add w0, w0, #1; retab": "retab",
             "paciaz; add w0, w0, #1; autiasp; ret": "autiasp",
             "paciasp; sub sp, sp, #16; autiasp; add sp, sp, #16; " + PLUS1_A64: "autiasp"}


@pytest.mark.parametrize("text", PAC_RUNS)
def test_f4_paired_return_address_signing_runs_to_the_end(text):
    run = _execute(AARCH64, a64_asm(text))
    assert run.machine is None and run.error is None, (run.machine, run.error)


@pytest.mark.parametrize("text", sorted(PAC_STOPS))
def test_f4_return_address_signing_that_does_not_pair_up_stops_the_run(text):
    run = _execute(AARCH64, a64_asm(text))
    assert run.machine and PAC_STOPS[text] in run.machine and replay.PAC_RETURN in run.machine, run.machine
    assert replay.inconclusive_reason(run, run)[0] == replay.LIMIT_MACHINE


@pytest.mark.parametrize("reason, why", [
    ("autiasp at 0x210120: pointer authentication the prover cannot match (x30 is not the return address signed "
     "with key A and this stack pointer)", replay.PAC_RETURN),
    ("ret  at 0x210128: pointer authentication the prover cannot match (a signed return address is in x30, the "
     "target at a return before it is authenticated)", replay.PAC_RETURN),
    ("CALLOTHER drdoom_refused: pacia x0,x1: pointer authentication of a pointer other than the return address, "
     "which the prover does not model (Ghidra lifts it without the signature) at 0x210120 (pacia x0, x1)",
     replay.PAC),
    ("CALLOTHER drdoom_refused: stg x0,[x0]: memory tagging (MTE), which the prover does not model (Ghidra drops "
     "the tags) at 0x210120 (stg x0, [x0])", replay.MTE),
    ("CALLOTHER drdoom_refused: msr daifset,#0x2: writes a system register, which the prover does not model at "
     "0x210120 (msr DAIFSet, #0x2)", ""),
])
def test_f4_the_prover_refusing_what_machines_run_differently_is_machine_state(reason, why):
    res = equiv.Result(equiv.UNSUPPORTED, reason)
    assert pipeline._machine_refusal(AARCH64, res) == (reason, why)


@pytest.mark.slow
@pytest.mark.parametrize("reason", [
    "retab at 0x2d4: pointer authentication the prover cannot match (x30 is not the return address signed with "
    "key B and this stack pointer)",
    "CALLOTHER drdoom_refused: nop eax: a reserved NOP with a register operand, which some cores run as another "
    "instruction (rdsspd reads the shadow-stack pointer) at 0x201122 (NOP EAX)",
])
def test_f4_no_tested_fallback_when_the_prover_refused_what_machines_run_differently(x86, tmp_path, monkeypatch,
                                                                                    reason):
    no_proof(monkeypatch, reason)
    report, _, _ = run_pipeline(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.UNKNOWN and f.fuzz["system"] == reason, (f.verdict, f.detail)
    assert "that differs between machines, which random testing can't test: the emulator is one of them" \
        in f.detail, f.detail
    assert pipeline.verdict_text(f) == "UNKNOWN (uses machine state random testing can't test)"


@pytest.mark.slow
def test_f4_an_instruction_machines_run_differently_found_in_the_code_is_said_so(x86, tmp_path, monkeypatch):
    found = f"the original: stg x0, [x0] at 0x210120: {replay.MTE}"
    no_proof(monkeypatch, "the C's float layout differs from Ghidra's")
    monkeypatch.setattr(verify.Pair, "system_instruction", lambda self: found)
    report, _, _ = run_pipeline(x86, ["rotl32"], {"rotl32": [good("rotl32")]}, tmp_path)
    (f,) = report.functions
    assert f.verdict == pipeline.UNKNOWN and f.fuzz["system"] == found, (f.verdict, f.detail)
    assert ("the code runs an instruction that differs between machines (the original: stg x0, [x0] at 0x210120), "
            f"which random testing can't test: the emulator is one of them ({replay.MTE})") in f.detail, f.detail


F4_E2E = {**{f"{case}-{t}": (t, f4_source(t, body), INC) for case, body in F4_PAC.items() for t in F4_TARGETS},
          "rdsspd-x86_64-elf": ("x86_64-elf", asm_fn("f", F4_RDSSP), INC)}


@pytest.mark.slow
@pytest.mark.parametrize("case", sorted(F4_E2E))
def test_f4_what_machines_run_differently_is_never_tested(tmp_path, case):
    target, src, rec = F4_E2E[case]
    f = verdict(target, src, rec, tmp_path)
    assert f["verdict"] == pipeline.UNKNOWN, (f["verdict"], f["detail"])
    if f["fuzz"] is None:
        # The decode check stops it first (LLVM reads f3 0f 1e c8 as rdsspd where Ghidra reads a NOP): random
        # testing, which runs the code as Ghidra reads it, never runs, which is as good (no TESTED either).
        assert case == "rdsspd-x86_64-elf", f["detail"]
        assert "not tested: random testing runs the code as Ghidra reads it" in f["detail"] \
            and "rdsspd" in f["detail"], f["detail"]
        return
    assert f["fuzz"]["system"] and "the emulator is one of them" in f["detail"], f["detail"]
