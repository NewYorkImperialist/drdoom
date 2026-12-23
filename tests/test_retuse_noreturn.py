"""retuse after calls that never return (spike/noreturn/DESIGN.md, "Related fixes").

The compiler puts nothing after a call to a function that never returns: the bytes after it are the next
function's, or unreachable. retuse must not read them as the caller using the callee's result, and must not
treat the end of the caller's code there as "anything may be read next". It skips such calls only when
noreturn.py shows, from the original's code, that the callee never returns.

The functions are written in assembly so that the bytes after each call are exactly what the test needs.
"""

from __future__ import annotations

import pytest

from drdoom import noreturn, pipeline
from drdoom.retuse import CodeRange, DemandAnalysis, mask_width, return_use
from tests.fakes import fake_analyze
from tests.helpers import original

ASM = {
    "x86_64-elf": r"""
int g32;
__asm__(
".text\n"
".globl fatal\n.type fatal,@function\n"
"fatal:\n  movl %edi, g32(%rip)\n  ud2\n"
".size fatal, .-fatal\n"
".globl maybe\n.type maybe,@function\n"
"maybe:\n  movl %edi, %eax\n  ret\n"
".size maybe, .-maybe\n"
".globl f_val\n.type f_val,@function\n"
"f_val:\n  leal 1(%rdi), %eax\n  ret\n"
".size f_val, .-f_val\n"
/* calls fatal; the bytes after the call store eax */
".globl caller_a\n.type caller_a,@function\n"
"caller_a:\n  pushq %rax\n  callq fatal\n  movl %eax, g32(%rip)\n  popq %rcx\n  retq\n"
".size caller_a, .-caller_a\n"
/* the same after a call that returns: the store really reads maybe's result */
".globl caller_c\n.type caller_c,@function\n"
"caller_c:\n  pushq %rax\n  callq maybe\n  movl %eax, g32(%rip)\n  popq %rcx\n  retq\n"
".size caller_c, .-caller_c\n"
/* keeps f_val's whole rax in rbx; on one path its low half goes to fatal, whose call ends the code */
".globl caller_b\n.type caller_b,@function\n"
"caller_b:\n  pushq %rbx\n  callq f_val\n  movq %rax, %rbx\n  testl %ebx, %ebx\n  js 1f\n"
"  movl %ebx, g32(%rip)\n  popq %rbx\n  retq\n"
"1:\n  movl %ebx, %edi\n  callq fatal\n"
".size caller_b, .-caller_b\n"
);
""",
    "aarch64-elf": r"""
int g32;
__asm__(
".text\n"
".globl fatal\n.type fatal,%function\n"
"fatal:\n  adrp x8, g32\n  str w0, [x8, :lo12:g32]\n  brk #1\n"
".size fatal, .-fatal\n"
".globl maybe\n.type maybe,%function\n"
"maybe:\n  ret\n"
".size maybe, .-maybe\n"
".globl f_val\n.type f_val,%function\n"
"f_val:\n  add w0, w0, #1\n  ret\n"
".size f_val, .-f_val\n"
".globl caller_a\n.type caller_a,%function\n"
"caller_a:\n  stp x29, x30, [sp, #-16]!\n  bl fatal\n  adrp x8, g32\n  str w0, [x8, :lo12:g32]\n"
"  ldp x29, x30, [sp], #16\n  ret\n"
".size caller_a, .-caller_a\n"
".globl caller_c\n.type caller_c,%function\n"
"caller_c:\n  stp x29, x30, [sp, #-16]!\n  bl maybe\n  adrp x8, g32\n  str w0, [x8, :lo12:g32]\n"
"  ldp x29, x30, [sp], #16\n  ret\n"
".size caller_c, .-caller_c\n"
".globl caller_b\n.type caller_b,%function\n"
"caller_b:\n  stp x29, x30, [sp, #-32]!\n  str x19, [sp, #16]\n  bl f_val\n  mov x19, x0\n"
"  tbnz w19, #31, 1f\n  adrp x8, g32\n  str w19, [x8, :lo12:g32]\n  ldr x19, [sp, #16]\n"
"  ldp x29, x30, [sp], #32\n  ret\n"
"1:\n  mov w0, w19\n  bl fatal\n"
".size caller_b, .-caller_b\n"
);
""",
}
NAMES = ["fatal", "maybe", "f_val", "caller_a", "caller_c", "caller_b"]


@pytest.fixture(scope="module", params=list(ASM))
def nimage(request):
    img = original(ASM[request.param], request.param)
    an = noreturn.analyze(img)
    assert an.never_returns(img.symbols["fatal"]), an.decision(img.symbols["fatal"]).reason
    assert not an.never_returns(img.symbols["maybe"])
    return img, an


def _ranges(img):
    return {img.symbols[n]: CodeRange(img.symbols[n], img.read(img.symbols[n], img.functions[n].size))
            for n in NAMES}


def test_bytes_after_a_call_that_never_returns_are_not_a_read(nimage):
    img, an = nimage
    fatal = img.symbols["fatal"]
    assert return_use(img.arch, fatal, _ranges(img)).width == 4          # without the analysis: misread
    u = return_use(img.arch, fatal, _ranges(img), noreturn=an.never_returns)
    assert u.sites == 2 and u.width == 0 and u.readers == []      # caller_a and caller_b


def test_a_call_that_returns_is_still_scanned(nimage):
    img, an = nimage
    u = return_use(img.arch, img.symbols["maybe"], _ranges(img), noreturn=an.never_returns)
    assert u.sites == 1 and u.width == 4


def test_demand_ends_at_a_call_that_never_returns(nimage):
    """caller_b keeps f_val's whole return register in a callee-saved register, and its code ends with the call
    to fatal. Read as falling off the end (anything may be read next), all 8 bytes look demanded; the path
    really ends at the call, and only the low 4 bytes are used."""
    img, an = nimage
    f_val = img.symbols["f_val"]
    before = DemandAnalysis(img.arch, _ranges(img)).ret_demand(f_val)
    assert mask_width(before.known) == 8, hex(before.known)
    after = DemandAnalysis(img.arch, _ranges(img), noreturn=an.never_returns).ret_demand(f_val)
    assert after.known == 0xFFFFFFFF, hex(after.known)
    assert DemandAnalysis(img.arch, _ranges(img), noreturn=an.never_returns).ret_demand(
        img.symbols["fatal"]).mask == 0


def test_pipeline_lookup_uses_the_noreturn_analysis(nimage):
    """The pipeline's lookup (void check and M3 label check) builds the noreturn analysis from Ghidra's function
    list and passes it to retuse."""
    img, _ = nimage
    funcs = fake_analyze(img, NAMES, calls={}, data={})(img.path)
    look = pipeline.return_use_lookup(img, funcs)
    assert look(img.symbols["fatal"]).width == 0
    assert look(img.symbols["maybe"]).width == 4
    # Code in the binary uses only the low 4 bytes (caller_b also returns rax unchanged, so its own unseen
    # callers get all 8: that is the label check's `full` side, not code in the binary).
    assert look.return_label(img.symbols["f_val"], 4).seen.known == 0xFFFFFFFF
