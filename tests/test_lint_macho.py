"""Halves of a wide constant are not addresses (red team cert-3, the aarch64-macho side note to T3).

arm64 builds a wide number 16 bits at a time: `mov x8, #0x4ec5; movk x8, #0xc4ec, lsl #16; ...` is how clang
divides by 13 (a multiply by 0x4ec4ec4ec4ec4ec5). A small Mach-O dylib is linked at address 0, so the first
half, 0x4ec5, falls inside its image, and the literal-address check (pipeline.address_literal_problems) used
to send correct C back as if it computed that address. The halves exist only between the instructions that
build the number: no instruction but the next `movk` reads them. Only the finished number counts now; a
number the code really uses (as a pointer, an operand, a return value) is checked as before.
"""

from __future__ import annotations

import tempfile
from pathlib import Path

import pytest

from drdoom import build, pipeline
from drdoom.arch import AARCH64
from drdoom.retuse import placed_constants
from tests.helpers import original

# The original divides with udiv: no magic number of its own that could excuse the C's.
UDIV64 = (".p2align 2\n{f}:\n mov x9, #13\n udiv x0, x0, x9\n ret\n", "unsigned long f(unsigned long x)",
          "unsigned long f(unsigned long x) { return x / 13; }\n")
UDIV32 = (".p2align 2\n{f}:\n mov w9, #13\n udiv w0, w0, w9\n ret\n", "unsigned f(unsigned x)",
          "unsigned f(unsigned x) { return x / 13; }\n")


def _asm_original(body: str, target: str):
    f = "_f" if target.endswith("macho") else "f"
    head = f".globl {f}\\n" + ("" if target.endswith("macho") else f".type {f}, %function\\n")
    tail = "" if target.endswith("macho") else f".size {f}, .-{f}\\n"
    return original(f'__asm__("{head}{body.format(f=f).encode("unicode_escape").decode()}{tail}");\n', target)


def literal_problems(img, c_source: str, func: str = "f") -> list[str]:
    entry, code = img.function_bytes(func)
    rec = build.recompile(c_source, func, img.arch, {}, workdir=Path(tempfile.mkdtemp(prefix="drdoom-mlint-")),
                          base=build.recompile_base(img))
    return pipeline.address_literal_problems(img, entry, code, c_source, rec)


@pytest.mark.parametrize("case", [UDIV64, UDIV32], ids=["64-bit", "32-bit"])
@pytest.mark.parametrize("target", ["aarch64-macho", "aarch64-elf"])
def test_division_by_a_constant_is_not_a_literal_address(target, case):
    body, _, c = case
    img = _asm_original(body, target)
    assert literal_problems(img, c) == []


def test_the_magic_number_half_lies_in_the_macho_image():
    """The premise of the test above: on Mach-O the first half of /13's magic number is an in-image address."""
    img = _asm_original(UDIV64[0], "aarch64-macho")
    assert any(lo <= 0x4ec5 < hi for lo, hi in img.ranges())


GV = "int gv[4];\n"


@pytest.mark.parametrize("target", ["aarch64-macho", "aarch64-elf"])
def test_store_through_a_hard_coded_address_is_still_sent_back(target):
    img = original(GV + "void f(int v) { gv[2] = v; }\n", target)
    addr = img.symbols["gv"] + 8
    problems = literal_problems(img, f"void f(int v) {{ *(int *){addr:#x} = v; }}\n")
    assert problems and f"{addr:#x}" in problems[0], problems


def test_hard_coded_address_built_from_halves_is_still_sent_back():
    """An address above 0xffff takes movz + movk; the finished value is what the code returns, and it counts."""
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", "aarch64-elf")
    addr = img.symbols["gv"] + 4
    assert addr > 0xffff
    problems = literal_problems(img, f"long f(void) {{ return {addr:#x}L; }}\n")
    assert problems and f"{addr:#x}" in problems[0], problems


@pytest.mark.parametrize("target", ["aarch64-macho", "aarch64-elf"])
def test_hard_coded_address_with_a_tag_in_the_top_byte_is_still_sent_back(target):
    """arm64 ignores the top byte of an address: 0x01000000_00000000 | addr loads from addr. Written as one
    literal (not in the image), it is built in halves; those are left out, its top-byte-cleared value is not."""
    img = original(GV + "int f(void) { return gv[1]; }\n", target)
    addr = img.symbols["gv"] + 4
    problems = literal_problems(img, f"int f(void) {{ return *(int *){(1 << 56) | addr:#x}L; }}\n")
    assert problems and f"{addr:#x}" in problems[0], problems


@pytest.mark.parametrize("target", ["aarch64-macho", "aarch64-elf"])
def test_literal_address_plus_a_far_offset_is_still_sent_back(target):
    """A literal the C writes is matched against every value as before, halves included: clang builds
    addr + 2^40 from addr up, so the C's in-image literal is still found in the code."""
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", target)
    addr = img.symbols["gv"] + 4
    problems = literal_problems(img, f"long f(void) {{ return {addr:#x}L + 0x10000000000L; }}\n")
    assert problems and f"{addr:#x}" in problems[0], problems


def test_x86_hard_coded_address_is_still_sent_back():
    """x86-64 builds a number in one instruction; the check there still fires. (The original loads gv
    relative to its code, mov eax, [rip+gv+4], so the number is not the original's own.)"""
    img = original(GV + "int f(void) { return gv[1]; }\n", "x86_64-elf")
    addr = img.symbols["gv"] + 4
    problems = literal_problems(img, f"int f(void) {{ return *(int *){addr:#x}L; }}\n")
    assert problems and f"{addr:#x}" in problems[0], problems


# ------------------------------------------------------------- the rule itself, on hand-assembled code
# Encodings (llvm-mc, arm64): movz/movk build x8 = 0x0000_0000_c4ec_4ec5 (x9 with a 0x1_0000 half).
MOVZ_X8 = bytes.fromhex("a8d889d2")         # mov  x8, #0x4ec5
MOVK_X8 = bytes.fromhex("889db8f2")         # movk x8, #0xc4ec, lsl #16
LDR_X0 = bytes.fromhex("000140f9")          # ldr  x0, [x8]
CBZ_X0 = bytes.fromhex("400000b4")          # cbz  x0, .+8
MOVZ_W8 = bytes.fromhex("a8d88952")         # mov  w8, #0x4ec5
MOVK_W8 = bytes.fromhex("88d8a972")         # movk w8, #0x4ec4, lsl #16
MOVZ_X9 = bytes.fromhex("a9d889d2")         # mov  x9, #0x4ec5
MOVK_X9 = bytes.fromhex("2900a0f2")         # movk x9, #0x1, lsl #16
RET = bytes.fromhex("c0035fd6")


def _fixed(code: bytes, used: bool) -> set[int]:
    return placed_constants(AARCH64, 0x100000, code, used=used)[0]


@pytest.mark.parametrize("code,dropped,kept", [
    (MOVZ_X8 + MOVK_X8 + LDR_X0 + RET, {0x4ec5, 0xc4ec0000}, {0xc4ec4ec5}),
    (MOVZ_W8 + MOVK_W8 + RET, {0x4ec5, 0x4ec40000}, {0x4ec44ec5}),
    (MOVZ_X9 + MOVK_X9 + RET, {0x4ec5, 0x10000}, {0x14ec5}),
])
def test_halves_that_only_build_a_wider_number_are_not_used_values(code, dropped, kept):
    assert dropped <= _fixed(code, used=False)          # every value, as before (the original's side)
    assert not dropped & _fixed(code, used=True) and kept <= _fixed(code, used=True)


@pytest.mark.parametrize("code", [
    MOVZ_X8 + LDR_X0 + MOVK_X8 + RET,                 # read between the halves: an address the code uses
    MOVZ_X8 + CBZ_X0 + MOVK_X8 + LDR_X0 + RET,        # a branch between them: one path loads from 0x4ec5
])
def test_a_half_the_code_can_read_still_counts(code):
    assert 0x4ec5 in _fixed(code, used=True)


# ------------------------------------------------- red team N1: steps of a number that goes on into arithmetic
# The halves are dead, but they were also the only trace of an address hidden as the low part of a wider
# number: `k = (3 << 32) + A + z` (z always 0, opaque to clang) then `k % (3 << 32)` is A again, through a
# remainder the constant folding does not follow. So the steps are left out only while the finished number
# goes into a multiply (a division's magic number), a comparison, a memory address, a call or the return
# value, or is a number the original has too.
ORR_X0 = bytes.fromhex("00fd00aa")          # orr   x0, x8, x0, lsl #63
UMULH_X0 = bytes.fromhex("007cc89b")        # umulh x0, x0, x8
CMP_X8 = bytes.fromhex("1f0008eb")          # cmp   x0, x8
STR_X8 = bytes.fromhex("e80300f9")          # str   x8, [sp]
ADD_X0 = bytes.fromhex("0000088b")          # add   x0, x0, x8
MOV_X0_X8 = bytes.fromhex("e00308aa")       # mov   x0, x8
MOVZ_X0 = bytes.fromhex("a0d889d2")         # mov   x0, #0x4ec5
MOVK_X0 = bytes.fromhex("809db8f2")         # movk  x0, #0xc4ec, lsl #16
HALVES = {0x4ec5, 0xc4ec0000}


@pytest.mark.parametrize("use", [ORR_X0, STR_X8, ADD_X0, MOV_X0_X8], ids=["orr", "store", "add", "copy"])
def test_steps_count_when_the_number_goes_on_into_arithmetic(use):
    assert HALVES <= _fixed(MOVZ_X8 + MOVK_X8 + use + RET, used=True)


@pytest.mark.parametrize("code", [MOVZ_X8 + MOVK_X8 + UMULH_X0 + RET, MOVZ_X8 + MOVK_X8 + CMP_X8 + RET,
                                  MOVZ_X8 + MOVK_X8 + LDR_X0 + RET, MOVZ_X0 + MOVK_X0 + RET],
                         ids=["multiply", "compare", "address", "returned"])
def test_steps_are_left_out_when_the_number_is_only_multiplied_compared_or_returned(code):
    vals = _fixed(code, used=True)
    assert not HALVES & vals and 0xc4ec4ec5 in vals


def test_steps_are_left_out_for_a_number_the_original_has():
    code = MOVZ_X8 + MOVK_X8 + ADD_X0 + RET
    assert not HALVES & placed_constants(AARCH64, 0x100000, code, used=frozenset({0xc4ec4ec5}))[0]


@pytest.mark.parametrize("target", ["aarch64-so", "aarch64-elf", "aarch64-macho"])
def test_address_as_the_low_part_of_a_wider_number_is_sent_back(target):
    """Red team N1. In the shared object (linked at 0, loaded anywhere) A = &gv[1] is 0x302cc, the 32-bit
    prefix of the run building (3 << 32) + A; ac100b1 dropped it and the C was PROVEN. (On Mach-O clang
    happens to put an instruction inside the run, so the lone first half counted anyway.)"""
    from tests.test_lint_header import image
    src = GV + "int f(unsigned long x) { return gv[1]; }\n"
    img = image(src, target) if target.endswith("-so") else original(src, target)
    addr = img.symbols["gv"] + 4
    c = (f"int f(unsigned long x) {{ unsigned long k = {(3 << 32) + addr:#x}UL + ((x * x - x) << 63); "
         f"return *(int *)(k % 0x300000000UL); }}\n")
    problems = literal_problems(img, c)
    assert problems and f"{addr:#x}" in problems[0], problems


def test_wide_number_the_original_builds_another_way_is_not_an_address():
    """The original builds 0x1234_0000_4ec5 high half first, clang low half first: 0x4ec5 (in the Mach-O
    image) is a step only clang's code has, and the number it builds is the original's own."""
    img = _asm_original(".p2align 2\n{f}:\n mov x8, #0x123400000000\n movk x8, #0x4ec5\n add x0, x0, x8\n ret\n",
                        "aarch64-macho")
    assert literal_problems(img, "unsigned long f(unsigned long x) { return x + 0x123400004ec5UL; }\n") == []


# ------------------------------------------- the steps need not be adjacent: clang schedules other work between
MOV_X9_X0 = bytes.fromhex("e90300aa")       # mov   x9, x0


def test_steps_with_an_unrelated_instruction_between_them_are_left_out():
    vals = _fixed(MOVZ_X8 + MOV_X9_X0 + MOVK_X8 + UMULH_X0 + RET, used=True)
    assert not HALVES & vals and 0xc4ec4ec5 in vals


def test_division_in_a_loop_is_not_a_literal_address():
    """clang -O2 hoists /13's magic number out of the loop and puts `mov x8, x0; mov x0, xzr` between its
    movz and first movk; the lone movz (0x4ec5, inside the Mach-O image) used to count in full."""
    img = _asm_original(".p2align 2\n{f}:\n mov x0, #0\n ret\n", "aarch64-macho")
    c = "unsigned long f(unsigned long x) { unsigned long s = 0; while (x) { s += x % 13; x /= 13; } return s; }\n"
    assert literal_problems(img, c) == []
