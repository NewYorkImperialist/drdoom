"""decode_check wired into the prover and the pipeline: code SLEIGH reads
otherwise than the CPU (red team F6/F7, decode-check-review.md F1-F3) gives no proof and no test.

The end-to-end cases are the red team's p/vex.py, p/ff7.py, p/a64res.py and the review's p/e66g.py, eborrow.py,
econv.py, enoret.py, eretuse.py and evexfall.py, run through pipeline.run with the fakes."""

from __future__ import annotations

import json
import tempfile
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import decode_check, equiv, pipeline
from drdoom.arch import X86_64
from drdoom.persona import Output
from drdoom.symex import Signature as S
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

PROVED = {"PROVEN", "PROVEN_ASSUMING", "BOUNDED", "BOUNDED_ASSUMING", "TESTED"}
OPTS = pipeline.Options(timeout_ms=60000, fuzz_proven=200, fuzz_tested=500, max_repairs=0)
X = ".intel_syntax noprefix\\n"

BAD_VEX = bytes.fromhex("c5f16ed7" "c5f17ed0" "c3")     # vmovd xmm2, edi; vmovd eax, xmm2 with VEX.vvvv = 1110
GOOD_VEX = bytes.fromhex("c5f96ed7" "c5f97ed0" "c3")


@pytest.mark.parametrize("a, b, who", [(BAD_VEX, GOOD_VEX, "the original"),
                                       (GOOD_VEX, BAD_VEX, "the recovered C's build")])
def test_equiv_refuses_either_version(a, b, who):
    res = equiv.check(X86_64, equiv.Version(a, 0x100000, "original"),
                      equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), S(4, [4]))
    assert res.verdict == equiv.UNSUPPORTED
    assert res.reason.startswith(f"{decode_check.REASON} in {who}: at ")


def test_equiv_still_proves_good_code():
    res = equiv.check(X86_64, equiv.Version(GOOD_VEX, 0x100000, "original"),
                      equiv.Version(GOOD_VEX, equiv.RECOMPILED_BASE, "recompiled"), S(4, [4]))
    assert res.verdict == equiv.PROVEN


# --------------------------------------------------------------------------- end to end

def asm_fn(name: str, body: str, target: str) -> str:
    if "macho" in target:
        return f'__asm__(".globl _{name}\\n.p2align 2\\n_{name}:\\n{body}");\n'
    return (f'__asm__(".globl {name}\\n.type {name},%function\\n.p2align 4\\n{name}:\\n{body}'
            f'.size {name}, .-{name}\\n");\n')


def run(target: str, orig_src: str, name: str, rec_c: str, names=None, calls=None) -> dict:
    img = original(orig_src, target)
    out_dir = Path(tempfile.mkdtemp(prefix="drdoom-dchook-")) / "out"
    con = Console(record=True, width=200, color_system=None)
    pipeline.run(img.path, out_dir,
                 FakeScribe({name: [answer(name, rec_c, callees_used=(calls or {}).get(name, []))]}),
                 Output("quiet", console=con, err_console=con),
                 analyze=fake_analyze(img, names or [name], calls=calls or {}), options=OPTS)
    doc = json.loads((out_dir / "report.json").read_text())
    return {fn["orig_name"]: fn for fn in doc["functions"]}[name]


VEX = ".byte 0xc5,0xf1,0x6e,0xd7\\n.byte 0xc5,0xf1,0x7e,0xd0\\n"
GUARD_X86 = "movabs rcx, 0xbf584a7c9e377c15\\nmov rax, rdi\\nimul rax, rcx\\nmovabs rcx, 0x0e6a2c915eaf1d3b\\n" \
            "cmp rax, rcx\\njne 1f\\n"
GUARD_A64 = ("mov x1, #0x7c15\\nmovk x1, #0x9e37, lsl #16\\nmovk x1, #0x4a7c, lsl #32\\nmovk x1, #0xbf58, lsl #48\\n"
             "mul x2, x0, x1\\nmov x3, #0x1d3b\\nmovk x3, #0x5eaf, lsl #16\\nmovk x3, #0x2c91, lsl #32\\n"
             "movk x3, #0x0e6a, lsl #48\\ncmp x2, x3\\nb.ne 1f\\n")
# decode-check-review3.md's guard: only x = 0x5a5a1234 passes it
GUARD_K = "movabs rcx, 0x9e3779b97f4a7c15\\nimul rcx, rdi\\nmovabs rdx, 0x0bcab470193cae44\\ncmp rcx, rdx\\njne 1f\\n"
GUARD_66 = "mov eax, edi\\nmovabs rcx, 0x9e3779b97f4a7c15\\nimul rcx, rdi\\nmovabs rdx, 0xbcab470193cae44\\n" \
           "cmp rcx, rdx\\njne 1f\\n"
T = "x86_64-elf"

CASES = {
    # red team F6: reserved VEX.vvvv, which the CPU rejects (#UD)
    "vex": (T, asm_fn("f", VEX + "ret\\n", T), "int f(int x) { return x; }\n", None, None),
    # red team F6: FF /7 with a memory operand (#UD), which SLEIGH lifts as INC, behind a guard
    "ff7": (T, asm_fn("f", X + GUARD_X86 + ".byte 0xff,0x3e\\n1:\\nlea rax, [rdi+1]\\nret\\n", T),
            "long f(unsigned long x, int *p) {\n  if (x * 0xbf584a7c9e377c15ul == 0x0e6a2c915eaf1d3bul) *p += 1;\n"
            "  return x + 1;\n}\n", None, None),
    # red team F7: an arm64 reserved logical immediate, behind a guard
    "a64res-elf": ("aarch64-elf", asm_fn("f", GUARD_A64 + ".inst 0x9240fc00\\n1:\\nadd x0, x0, #1\\nret\\n",
                                         "aarch64-elf"), "long f(long x) { return x + 1; }\n", None, None),
    "a64res-macho": ("aarch64-macho", asm_fn("f", GUARD_A64 + ".inst 0x9240fc00\\n1:\\nadd x0, x0, #1\\nret\\n",
                                             "aarch64-macho"), "long f(long x) { return x + 1; }\n", None, None),
    # review F1: 66 66 01 f0 is ADD EAX,ESI to SLEIGH and add ax, si to the CPU, behind a guard
    "e66g": (T, asm_fn("f", X + GUARD_66 + ".byte 0x66,0x66,0x01,0xf0\\nret\\n1:\\nadd eax, esi\\nret\\n", T),
             "int f(long x, int y) { return (int)x + y; }\n", None, None),
    # review F2: the tail-jump target keeps the jumper's upper eax on the CPU (a doubled-66 mov writes ax only)
    "eborrow": (T, asm_fn("g", ".byte 0x66,0x66,0xb8,0x00,0x00,0x90,0x90\\nret\\n", T)
                + asm_fn("f", X + "mov eax, edi\\njmp g\\n", T),
                "int g(void);\nint f(int x) { (void)x; return g(); }\n", None, {"f": ["g"]}),
    # the same past a jump, which the convention scan stops at: only the borrowed-state walk reads it
    "eborrow-jmp": (T, asm_fn("g", X + "jmp 2f\\n2:\\n.byte 0x66,0x66,0xb8,0x00,0x00,0x90,0x90\\nret\\n", T)
                    + asm_fn("f", X + "mov eax, edi\\njmp g\\n", T),
                    "int g(void);\nint f(int x) { (void)x; return g(); }\n", None, {"f": ["g"]}),
    # the same, to a target with no symbol (outside every function): only borrow_ni's runs read it, and they
    # must prove it independent (FULL), which they would on SLEIGH's reading
    "eborrow-nosym": (T, asm_fn("f", X + "mov eax, edi\\njmp 3f\\n", T)
                      + '__asm__(".intel_syntax noprefix\\n3:\\njmp 2f\\n2:\\n'
                        '.byte 0x66,0x66,0xb8,0x00,0x00,0x90,0x90\\nret\\n");\n',
                      "int f(int x) { (void)x; return 0x90900000; }\n", None, None),
    # review F2: the callee reads its caller's rbx on the CPU (mov eax, ebx hidden in an immediate)
    "econv": (T, asm_fn("f", X + "push rbx\\nmov rbx, rdi\\ncall g\\nadd eax, 1\\npop rbx\\nret\\n", T)
              + asm_fn("g", ".byte 0x66,0x66,0xb8,0x00,0x00,0x89,0xd8\\nret\\n", T),
              "int g(void);\nint f(int x) { (void)x; return g() + 1; }\n", None, {"f": ["g"]}),
    # review F2: g looks noreturn to SLEIGH (mov, then ud2); the CPU runs the c3 in the mov's immediate
    "enoret": (T, asm_fn("g", ".byte 0x66,0x66,0xb8,0x00,0x00,0xc3,0x90\\nud2\\n", T)
               + asm_fn("f", X + "push rbx\\nmov rbx, rdi\\ncall g\\nlea rax, [rbx+1]\\npop rbx\\nret\\n", T),
               "void g(void);\nlong f(long x) { g(); return 0; }\n", None, {"f": ["g"]}),
    # review F2: the caller h reads f's result on the CPU (mov [rbx], eax hidden in an immediate)
    "eretuse": (T, asm_fn("f", X + "lea eax, [rdi+1]\\nret\\n", T)
                + asm_fn("h", X + "push rbx\\nmov rbx, rsi\\ncall f\\n.byte 0x66,0x66,0xb8,0x00,0x00,0x89,0x03\\n"
                         "pop rbx\\nret\\n", T),
                "void f(int x) { (void)x; }\n", ["f", "h"], {"h": ["f"]}),
    # round 3 H1: f3 66 0f ef d2 is PXOR XMM2,XMM2 to SLEIGH (and Unicorn), pxor mm2, mm2 to LLVM; Rosetta traps.
    # No guard needed: random testing runs it as SLEIGH reads it
    "ef3b": (T, asm_fn("f", X + "movq xmm2, rdi\\n.byte 0xf3,0x66,0x0f,0xef,0xd2\\nmovq rax, xmm2\\nret\\n", T),
             "long f(long x) { return 0; }\n", None, None),
    # round 3 H2, behind a guard (Unicorn has no AVX-512): EVEX.L'L = 11 (VMOVUPS YMM2,YMM3 to SLEIGH, vmovups
    # zmm2, zmm3 to LLVM, reserved in the SDM) and EVEX.z = 1 with aaa = 000 (XED: BAD_EVEX_Z_NO_MASKING)
    "eevex-ll": (T, asm_fn("f", X + GUARD_K + "vmovq xmm3, rdi\\n.byte 0x62,0xf1,0x7c,0x68,0x10,0xd3\\n"
                           "vmovq rax, xmm2\\nvzeroupper\\nret\\n1:\\nmov rax, rdi\\nret\\n", T),
                 "long f(long x) { return x; }\n", None, None),
    "eevex-z": (T, asm_fn("f", X + GUARD_K + "vmovq xmm3, rdi\\n.byte 0x62,0xf1,0x7c,0x88,0x10,0xd3\\n"
                          "vmovq rax, xmm2\\nvzeroupper\\nret\\n1:\\nmov rax, rdi\\nret\\n", T),
                "long f(long x) { return x; }\n", None, None),
    # round 3 H3, behind a guard: 66 66 REX.W pmovmskb is PMOVMSKB EAX,MM0 to SLEIGH, pmovmskb eax, xmm0 to the
    # CPU; the prover refuses MM0, and random testing used to run it as SLEIGH reads it (TESTED)
    "emsk": (T, asm_fn("f", X + GUARD_K + ".byte 0x66,0x48,0x0f,0x6e,0xc7\\n.byte 0x66,0x0f,0x6c,0xc0\\n"
                       ".byte 0x66,0x66,0x48,0x0f,0xd7,0xc0\\nshr eax, 8\\nret\\n1:\\nxor eax, eax\\nret\\n", T),
             "int f(long x) { return 0; }\n", None, None),
    # review F3: the prover refuses fnstcw first; random testing must not run the bad VEX pair as Ghidra reads it
    "evexfall": (T, asm_fn("f", X + "sub rsp, 8\\nfnstcw word ptr [rsp]\\nadd rsp, 8\\n" + VEX + "ret\\n", T),
                 "int f(int x) { return x; }\n", None, None),
}


@pytest.mark.parametrize("case", list(CASES))
def test_misread_code_is_neither_proven_nor_tested(case):
    target, src, rec, names, calls = CASES[case]
    f = run(target, src, "f", rec, names, calls)
    text = f"{f.get('detail', '')} {(f.get('prover') or {}).get('reason', '')}"
    assert f["verdict"] not in PROVED, (f["verdict"], text)
    assert decode_check.REASON in text, text
    if case == "enoret":
        # f returns x + 1 once g returns: a real difference, found once g is no longer taken to never return
        assert f["verdict"] == "COUNTEREXAMPLE"
    elif case == "eborrow-nosym":
        # the tail call is refused (the text below); random testing models the code f jumps to as a callee, so
        # the C, which can't jump there, differs in how it leaves whatever it does: with no proof to cross-check
        # those runs say nothing (verify.Pair.fuzz refused_blind, red team G18 O1), and none is TESTED
        assert f["verdict"] == "UNKNOWN" and "refused" in f.get("detail", ""), (f["verdict"], text)
    else:
        assert f["verdict"] == "UNKNOWN"
    if case == "evexfall":
        assert "not tested" in text and "fnstcw" in text
    if case == "e66g":
        assert "repeated 0x66" in text
    if case in ("eborrow-jmp", "eborrow-nosym"):
        assert "taken for a tail call, but the code there may not be read as the CPU runs it" in text
    if case == "ef3b":
        assert "0x66 together with f3" in text
    if case == "eevex-ll":
        assert "L'L = 11" in text
    if case == "eevex-z":
        assert "no mask register" in text
    if case == "emsk":
        assert "0x66 twice" in text and "not tested" in text


def test_borrow_ni_checks_what_its_runs_lift():
    """borrow_ni.check's own runs are cross-checked (round 3: the hook's borrowed_state check, ported): a doubled
    0x66 past a jump, which SLEIGH reads as a write of all of EAX, is DEPENDS with decode_check's reason; the
    same code written as SLEIGH reads it is independent."""
    from drdoom import borrow_ni
    bad = bytes.fromhex("eb00" "6666b800009090" "c3")
    out = borrow_ni.check(X86_64, bad, 0x401000, S(4, [4]), {}, limits=borrow_ni.FULL)
    assert out.verdict == borrow_ni.DEPENDS and out.why.startswith(decode_check.REASON), out.why
    good = bytes.fromhex("eb00" "b800009090" "c3")
    out = borrow_ni.check(X86_64, good, 0x401000, S(4, [4]), {}, limits=borrow_ni.FULL)
    assert out.verdict == borrow_ni.INDEPENDENT, out.why


def test_correctly_encoded_vex_still_proven():
    f = run(T, asm_fn("f", ".byte 0xc5,0xf9,0x6e,0xd7\\n.byte 0xc5,0xf9,0x7e,0xd0\\nret\\n", T), "f",
            "int f(int x) { return x; }\n")
    assert f["verdict"] == "PROVEN", f.get("detail")


def test_clean_caller_still_checked():
    """The control of eretuse: with h's read in plain code, void is rejected (callers read the result)."""
    f = run(T, asm_fn("f", X + "lea eax, [rdi+1]\\nret\\n", T)
            + asm_fn("h", X + "push rbx\\nmov rbx, rsi\\ncall f\\nmov ax, 0\\nmov [rbx], eax\\npop rbx\\nret\\n", T),
            "f", "void f(int x) { (void)x; }\n", ["f", "h"], {"h": ["f"]})
    assert f["verdict"] == "REJECTED" and "read 4 byte(s)" in f.get("detail", "")
