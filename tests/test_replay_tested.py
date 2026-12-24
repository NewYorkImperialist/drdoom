"""Wrong TESTED verdicts from state random testing did not compare (TESTED red team, spike/patches/burn/
tested-redteam.md). Each original differs from the recovered C on hardware; the prover says so (COUNTEREXAMPLE)
or refuses, but an instruction it leaves UNSUPPORTED (pmaddwd, a NEON op) let random testing stand in, and
random testing agreed on every run.

T1: the x86 direction flag, at the exit and at each call (the ABI requires it clear at both; equiv compares it).
T2: x86 float control state that outlives the function: MXCSR, the x87 control word, the x87 stack.
"""

from __future__ import annotations

import json
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import equiv, pipeline
from drdoom.persona import Output
from drdoom.symex import Signature
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import _pair, original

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
    "fxrstor": (X + "push rbp\\nmov rbp, rsp\\nsub rsp, 1024\\nand rsp, -64\\nfxsave [rsp]\\n"
                "mov dword ptr [rsp+24], 0x7F80\\nfxrstor [rsp]\\nmov rsp, rbp\\npop rbp\\nlea eax, [rdi+1]\\nret\\n",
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

