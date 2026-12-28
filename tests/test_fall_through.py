"""A function that runs on into the next one (G18 red team, G19-L1).

Some functions set something up and simply run on into the next function, with no jump: the last instruction
falls through (or a conditional branch there is not taken). The prover refused that ("jump outside the
function"), random testing took it for a tail call and blamed correct C, and C that calls the next function
failed to build because Ghidra lists no callee for a fall-through. No rewrite could pass.

Now the original running off the end of its code goes to the next address as a jump there would
(symex.Executor.falls_out): a tail call, its target checked as any jump's (borrow_ni), and decompile lists the
function it runs into as a callee, so the C can reach it by name. Falling through is a jump to the next address
on the hardware, so this is the tail-jump comparison already made for `jmp next`.
"""

from __future__ import annotations

from pathlib import Path

import pytest

from drdoom import binfmt, build, equiv
from drdoom import decompile as dc
from drdoom.arch import X86_64
from drdoom.symex import Signature as S
from tests.helpers import original, prove, prove_and_replay
from tests.test_decompile import GHIDRA, needs_ghidra

G_X86 = '".globl g\\n.type g,@function\\ng:\\n lea eax, [rdi+1]\\n ret\\n.size g, .-g\\n.att_syntax\\n");\n'
RUN_ON = {
    "x86_64-elf": ('__asm__(".intel_syntax noprefix\\n.globl f\\n.type f,@function\\nf:\\n lea edi, [rdi+rdi*2]\\n'
                   '.size f, .-f\\n"\n' + G_X86),
    "aarch64-elf": ('__asm__(".globl f\\n.type f,%function\\nf:\\n add w0, w0, w0, lsl #1\\n.size f, .-f\\n"\n'
                    '".globl g\\n.type g,%function\\ng:\\n add w0, w0, #1\\n ret\\n.size g, .-g\\n");\n'),
}
RIGHT = "int g(int);\nint f(int x) { return g(x * 3); }\n"
WRONG = "int g(int);\nint f(int x) { return g(x * 5); }\n"


def _prove(src: str, target: str, c: str, named: bool = True):
    img = original(src, target)
    callees = {img.symbols["g"]: S(4, [4])} if named else {}
    return img, prove(img, "f", c, S(4, [4]), callees, ["g"] if named else [])


@pytest.mark.parametrize("target", sorted(RUN_ON))
def test_running_on_into_the_next_function_is_a_tail_call_to_it(target):
    _, r = _prove(RUN_ON[target], target, RIGHT)
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", sorted(RUN_ON))
def test_the_wrong_argument_to_the_next_function_is_a_counterexample(target):
    _, r = _prove(RUN_ON[target], target, WRONG)
    assert r.verdict == equiv.COUNTEREXAMPLE and "call 0 argument 0" in r.reason, (r.verdict, r.reason)


# The last instruction is a conditional branch back into f; when it is not taken, f runs on into g.
COND = ('__asm__(".intel_syntax noprefix\\n.globl f\\n.type f,@function\\nf:\\n jmp 1f\\n2:\\n ret\\n1:\\n'
        ' lea eax, [rdi+2]\\n test edi, edi\\n jns 2b\\n.size f, .-f\\n"\n' + G_X86)


def test_a_branch_not_taken_at_the_end_runs_on_too_and_testing_agrees():
    img = original(COND, "x86_64-elf")
    c = "int g(int);\nint f(int x) { if (x >= 0) return x + 2; return g(x); }\n"
    r, replayed, fuzz_failures = prove_and_replay(img, "f", c, S(4, [4]), {img.symbols["g"]: S(4, [4])}, ["g"])
    assert r.verdict == equiv.PROVEN and not fuzz_failures, (r.verdict, r.reason, fuzz_failures)
    wrong = "int g(int);\nint f(int x) { if (x >= 0) return x + 2; return g(x + 1); }\n"
    r, replayed, _ = prove_and_replay(img, "f", wrong, S(4, [4]), {img.symbols["g"]: S(4, [4])}, ["g"])
    assert r.verdict == equiv.COUNTEREXAMPLE and replayed, (r.verdict, r.reason, replayed)


def test_running_on_into_code_that_reads_what_f_left_is_refused():
    """The code f runs into adds to EAX, which f set: no C function of what a call passes, as for a jump there."""
    src = ('__asm__(".intel_syntax noprefix\\n.globl f\\n.type f,@function\\nf:\\n mov eax, 5\\n.size f, .-f\\n'
           ' add eax, edi\\n ret\\n.att_syntax\\n");\n')
    img = original(src, "x86_64-elf")
    r = prove(img, "f", "int f(int x) { return x + 5; }\n", S(4, [4]), {}, [])
    assert r.verdict == equiv.UNSUPPORTED and "depends on RAX" in r.reason, (r.verdict, r.reason)


def test_running_on_is_compared_as_the_same_jump_written_out():
    """Running on into code with no name gives what `jmp` to it gives."""
    tail = ' lea eax, [rdi+1]\\n ret\\n.att_syntax\\n");\n'
    run_on = '__asm__(".intel_syntax noprefix\\n.globl f\\n.type f,@function\\nf:\\n lea edi, [rdi+rdi*2]\\n.size f, .-f\\n'
    jump = ('__asm__(".intel_syntax noprefix\\n.globl f\\n.type f,@function\\nf:\\n lea edi, [rdi+rdi*2]\\n jmp 1f\\n'
            '.size f, .-f\\n1:\\n')
    c = "int f(int x) { return x * 3 + 1; }\n"
    a = prove(original(run_on + tail, "x86_64-elf"), "f", c, S(4, [4]), {}, [])
    b = prove(original(jump + tail, "x86_64-elf"), "f", c, S(4, [4]), {}, [])
    assert (a.verdict, a.reason) == (b.verdict, b.reason), ((a.verdict, a.reason), (b.verdict, b.reason))


# -- Ghidra: the function a body runs into is listed as a callee ----------------------------------------------

G19A = """\
__asm__(".intel_syntax noprefix\\n"
".globl caller\\n.type caller,@function\\ncaller:\\n push rbx\\n mov ebx, edi\\n call ut_add\\n add eax, ebx\\n"
" pop rbx\\n ret\\n.size caller, .-caller\\n"
".p2align 4\\n.globl ut_add\\n.type ut_add,@function\\nut_add:\\n mov edx, 1\\n.size ut_add, .-ut_add\\n"
".globl ew_binary\\n.type ew_binary,@function\\new_binary:\\n cmp edx, 1\\n jne 1f\\n lea eax, [rdi + rsi]\\n ret\\n"
"1:\\n mov eax, edi\\n sub eax, esi\\n ret\\n.size ew_binary, .-ew_binary\\n"
".p2align 4\\n.globl ut_sub\\n.type ut_sub,@function\\nut_sub:\\n mov edx, 2\\n jmp ew_binary\\n.size ut_sub, .-ut_sub\\n"
".att_syntax\\n");
int main(void) { return 0; }
"""


@needs_ghidra
def test_ghidra_lists_the_function_a_body_runs_into_as_a_callee(tmp_path):
    src = tmp_path / "g19a.c"
    src.write_text(G19A)
    binary = build.build_original(src, X86_64, tmp_path / "g19a.elf", "elf")
    syms = binfmt.load(binary).functions
    at, ew_at = syms["ut_add"].addr, syms["ew_binary"].addr      # the same addresses in the stripped copy
    for b in (binary, build.strip(binary, tmp_path / "g19a.stripped.elf")):
        funcs = dc.analyze(Path(b), GHIDRA, project_dir=tmp_path / "projects")
        assert at in funcs, (b, sorted(hex(a) for a in funcs))
        if b == binary or ew_at in funcs:
            # Two functions (with symbols): ut_add runs on into ew_binary, which is listed as its callee.
            assert (ew_at, funcs[ew_at].name) in funcs[at].callees, (b, funcs[at].callees)
        else:
            # One (stripped: Ghidra grows ut_add's body over ew_binary's code): nothing runs on past it.
            assert any(lo <= ew_at < hi for lo, hi in funcs[at].body), (b, funcs[at].body)
