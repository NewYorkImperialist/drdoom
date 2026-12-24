"""In-image address literals on x86-64 (the x86 half of main review 5 F5 and red team R4).

The recompiled x86-64 code is not PIC: `&g` is `mov eax, offset g`, an absolute operand like any number, so
only the C's text literals used to be checked, and an address written as arithmetic (`0x2004 + 0x800 * 4`)
was PROVEN. build.recompile now keeps the linker's relocations (--emit-relocs); a field with a relocation
holds a symbol's address, and pipeline.address_literal_problems checks every other absolute in-image constant
the recompiled code computes as a number the C wrote.

The mirror case (R4): the original uses a plain number that equals a symbol's address and the C names the
symbol, which agree only at the link address. That matters where the image can move (an ET_DYN), not in an
x86-64 ET_EXEC, whose `mov edi, offset g` is an absolute operand too and is loaded only at its link address.
The original's plain numbers include those it compares with in pieces (`add rdi, -V; cmp rdi, 1000`; arm64
`sub x8, x0, #V_hi, lsl #12; cmp x8, #V_lo`).

Each wrong pair (must not be certified) comes with correct twins that must still be PROVEN.
"""

from __future__ import annotations

import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build, pipeline
from drdoom.retuse import placed_constants
from tests.helpers import original
from tests.test_address_literals import check

X86 = "x86_64-linux-gnu"


def _so(c_source: str, cflags: tuple[str, ...] = ("-fPIC", "-fvisibility=hidden"), ldflags=()) -> binfmt.Image:
    """An x86-64 shared object (ET_DYN: the loader may place it anywhere)."""
    work = Path(tempfile.mkdtemp(prefix="drdoom-x86lit-")).resolve()
    (work / "s.c").write_text(c_source)
    build._run([build.clang(), f"--target={X86}", *build.COMMON_CFLAGS, *cflags, "-c", "-o", str(work / "s.o"),
                str(work / "s.c")], "compile", workdir=work)
    build._run([build.tool("ld.lld"), "-shared", *ldflags, "-o", str(work / "lib.so"), str(work / "s.o")], "link",
               workdir=work)
    return binfmt.load(work / "lib.so")


def not_certified(rep, c):
    assert not (c.done and rep.verdict in pipeline.CERTIFIED), (rep.verdict, c.kind, c.feedback, rep.detail)


def sent_back(rep, c, addr):
    not_certified(rep, c)
    assert c.kind == "lint" and f"{addr:#x}" in c.feedback, (c.kind, c.feedback)


def proven(rep, c):
    assert c.done and rep.verdict == pipeline.PROVEN, (rep.verdict, c.kind, c.feedback, rep.detail)


# ------------------------------------------------------------------ F5: an address written as arithmetic

F5_FORMS = {
    "sum": lambda a: f"{a - 0x2000:#x}L + 0x800 * 4",
    "quotient": lambda a: f"{a * 3:#x}L / 3",
    "shift": lambda a: f"0x{a:x}0L >> 4",
    "or": lambda a: f"({a & ~0xff:#x}L | {a & 0xff:#x})",
}
GV = "int gv[4];\n"


@pytest.mark.parametrize("form", sorted(F5_FORMS))
def test_f5_returned_address_as_arithmetic_in_a_shared_object(form):
    """The .so reaches gv relative to its code (lea rax, [rip+gv+4]); the C's number stays put."""
    img = _so(GV + "long f(void) { return (long)&gv[1]; }\n")
    addr = img.symbols["gv"] + 4
    rep, c = check(img, f"long f(void) {{ return {F5_FORMS[form](addr)}; }}\n", "long f(void)")
    sent_back(rep, c, addr)
    assert "computes" in c.feedback or "writes" in c.feedback, c.feedback


@pytest.mark.parametrize("form", sorted(F5_FORMS))
def test_f5_load_through_arithmetic_address_in_an_executable(form):
    """Even a non-PIE original loads gv relative to its code (mov eax, [rip+gv+4]): a number there is not
    the original's own."""
    img = original(GV + "int f(void) { return gv[1]; }\n", "x86_64-elf")
    addr = img.symbols["gv"] + 4
    rep, c = check(img, f"int f(void) {{ return *(int *)({F5_FORMS[form](addr)}); }}\n", "int f(void)")
    sent_back(rep, c, addr)


def test_f5_store_through_arithmetic_address():
    img = _so(GV + "void f(int v) { gv[2] = v; }\n")
    addr = img.symbols["gv"] + 8
    rep, c = check(img, f"void f(int v) {{ *(int *)({addr - 0x1000:#x}L + 0x1000) = v; }}\n", "void f(int v)")
    sent_back(rep, c, addr)


def test_store_through_a_literal_address_is_sent_back():
    """x86's `mov dword ptr [abs], edi` writes the address as the P-code's output, not an input: it was not
    seen even when the C wrote it as one literal."""
    img = _so(GV + "void f(int v) { gv[2] = v; }\n")
    addr = img.symbols["gv"] + 8
    rep, c = check(img, f"void f(int v) {{ *(int *){addr:#x}L = v; }}\n", "void f(int v)")
    sent_back(rep, c, addr)


def test_f5_twin_global_with_arithmetic_index_is_proven():
    """Arithmetic on the global's own symbol is fine: &gv[0] + (0x800 * 4 - 0x1ffc) / 4 is &gv[1]."""
    img = _so(GV + "long f(void) { return (long)&gv[1]; }\n")
    rep, c = check(img, "extern int gv[4];\nlong f(void) { return (long)(gv + (0x800 * 4 - 0x1ffc) / 4); }\n",
                   "long f(void)", ["gv"])
    proven(rep, c)


def test_f5_twin_global_in_an_executable_is_proven():
    """In an ET_EXEC both versions hold gv's address as an absolute operand; the recompiled one has a
    relocation against gv, so it is not taken for a number (nor, R4, sent back: the image never moves)."""
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", "x86_64-elf")
    rec = build.recompile("extern int gv[4];\nlong f(void) { return (long)&gv[1]; }\n", "f", img.arch,
                          {"gv": img.symbols["gv"]}, base=build.recompile_base(img))
    assert any(absolute for _, _, absolute in rec.relocs), rec.relocs
    a, r = placed_constants(img.arch, rec.base, rec.code, [(x, n) for x, n, ab in rec.relocs if ab])
    assert img.symbols["gv"] + 4 in r and img.symbols["gv"] + 4 not in a
    rep, c = check(img, "extern int gv[4];\nlong f(void) { return (long)&gv[1]; }\n", "long f(void)", ["gv"])
    proven(rep, c)


def test_f5_twin_number_the_executable_itself_holds_is_kept():
    """The ET_EXEC original's own `mov eax, offset gv+4` is absolute: the C's computed number is no more
    movable than that binary (which never moves)."""
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", "x86_64-elf")
    addr = img.symbols["gv"] + 4
    rep, c = check(img, f"long f(void) {{ return {addr - 0x2000:#x}L + 0x800 * 4; }}\n", "long f(void)")
    proven(rep, c)


def test_f5_twin_ordinary_numbers_are_not_flagged():
    """Small constants outside the image, and arithmetic the original does the same way."""
    img = _so("long f(long x) { return x * 0x10001 + 0x7fff0000; }\n")
    rep, c = check(img, "long f(long x) { return x * 0x10001 + 0x7fff0000; }\n", "long f(long x)")
    proven(rep, c)


# ------------------------------------------------------------------ text relocations in the original's code
# movabs rax, imm64 with R_X86_64_RELATIVE (-z notext): the loader writes &gv[1] into the instruction, so the
# original's absolute operand moves with the image and is not a number the C may copy.

TRTEXT = "__attribute__((visibility(\"hidden\"))) int gv[2];\nlong f(void) { return (long)&gv[1]; }\n"


def _textrel():
    return _so(TRTEXT, ("-fno-pic", "-mcmodel=large"), ("-z", "notext"))


def test_textrel_operand_written_as_number_is_sent_back():
    img = _textrel()
    entry, code = img.function_bytes("f")
    assert any(entry <= a < entry + len(code) for a, _ in img.moving), img.moving
    addr = img.symbols["gv"] + 4
    rep, c = check(img, f"long f(void) {{ return {addr:#x}L; }}\n", "long f(void)")
    sent_back(rep, c, addr)


def test_textrel_twin_global_is_proven():
    img = _textrel()
    rep, c = check(img, "extern int gv[2];\nlong f(void) { return (long)&gv[1]; }\n", "long f(void)", ["gv"])
    proven(rep, c)


# ------------------------------------------------------------------ R4: a plain number recovered as a symbol

R4_REC = "extern char g[64];\nunsigned long f(void) { return (unsigned long)g; }\n"
R4_PROTO = "unsigned long f(void)"


def _fixpoint(make):
    """An original whose number is g's own address (rebuilt until the constant's encoding stops moving g)."""
    addr = 0x1000
    for _ in range(4):
        img = make(addr)
        if img.symbols["g"] == addr:
            return img, addr
        addr = img.symbols["g"]
    raise AssertionError(f"g keeps moving: {addr:#x}")


def _r4_so(body):
    return _fixpoint(lambda a: _so("char g[64];\n" + body.replace("ADDR", f"{a:#x}")))


def test_r4_number_in_a_shared_object_recovered_as_a_symbol_is_sent_back():
    img, addr = _r4_so("unsigned long f(void) { return ADDR; }\n")
    rep, c = check(img, R4_REC, R4_PROTO, ["g"])
    sent_back(rep, c, addr)
    assert "plain number" in c.feedback, c.feedback


def test_r4_twin_number_kept_as_a_number_is_proven():
    img, addr = _r4_so("unsigned long f(void) { return ADDR; }\n")
    rep, c = check(img, f"unsigned long f(void) {{ return {addr:#x}UL; }}\n", R4_PROTO)
    proven(rep, c)


def test_r4_twin_symbol_in_both_is_proven():
    img = _so("char g[64];\n" + R4_REC.split("\n", 1)[1])
    rep, c = check(img, R4_REC, R4_PROTO, ["g"])
    proven(rep, c)


def test_r4_twin_symbol_for_an_executables_absolute_operand_is_proven():
    """An ET_EXEC's absolute operand may be a symbol's address; that image is never moved, so naming the
    symbol is as good as the number (no R4 rejection)."""
    img, addr = _fixpoint(lambda a: original(f"char g[64];\nunsigned long f(void) {{ return {a:#x}; }}\n",
                                             "x86_64-elf"))
    rep, c = check(img, R4_REC, R4_PROTO, ["g"])
    proven(rep, c)


# The R4 gap where the compared constant is split: `x - V < 1000` compiles to `add rdi, -V; cmp rdi, 1000`, so V
# itself is never an operand. placed_constants(split=True) finds V (and V + 1000) from the pieces.
R4_RANGE_PROTO = "int f(unsigned long x)"


def test_r4_range_check_split_into_add_and_cmp_is_sent_back():
    img, addr = _r4_so("int f(unsigned long x) { return x - ADDR < 1000; }\n")
    entry, code = img.function_bytes("f")
    absolute, _, split = placed_constants(img.arch, entry, code, split=True)
    assert addr not in absolute and addr in split, (hex(addr), sorted(map(hex, absolute)))
    rep, c = check(img, "extern char g[64];\nint f(unsigned long x) { return x - (unsigned long)g < 1000; }\n",
                   R4_RANGE_PROTO, ["g"])
    sent_back(rep, c, addr)


def test_r4_twin_range_check_with_the_number_is_proven():
    img, addr = _r4_so("int f(unsigned long x) { return x - ADDR < 1000; }\n")
    rep, c = check(img, f"int f(unsigned long x) {{ return x - {addr:#x}UL < 1000; }}\n", R4_RANGE_PROTO)
    proven(rep, c)


def test_r4_twin_range_check_on_the_symbol_is_proven():
    img = _so("char g[64];\nint f(unsigned long x) { return x - (unsigned long)g < 1000; }\n")
    rep, c = check(img, "extern char g[64];\nint f(unsigned long x) { return x - (unsigned long)g < 1000; }\n",
                   R4_RANGE_PROTO, ["g"])
    proven(rep, c)


# arm64's form of the same gap (the comment in tests/test_address_literals.py): an equality whose constant
# is too wide for one cmp, `sub x8, x0, #hi, lsl #12; cmp x8, #lo`.

ARM = ["aarch64-macho", "aarch64-elf"]


def _r4_arm(target, body):
    """The number is &g[0x24] (g itself may sit at a page boundary, which one cmp can hold)."""
    img, a = _fixpoint(lambda a: original("char g[64];\n" + body.replace("ADDR", f"{a + 0x24:#x}"), target))
    return img, a + 0x24


@pytest.mark.parametrize("target", ARM)
def test_r4_arm64_equality_split_into_sub_and_cmp_is_sent_back(target):
    img, addr = _r4_arm(target, "int f(unsigned long x) { return x == ADDR; }\n")
    entry, code = img.function_bytes("f")
    absolute, _, split = placed_constants(img.arch, entry, code, split=True)
    if addr > 0xffff:       # the ELF image (at 0x200000): sub+cmp. A dylib's 0x4024 fits one mov instead.
        assert addr not in absolute and addr in split, (hex(addr), sorted(map(hex, absolute)))
    rep, c = check(img, "extern char g[64];\nint f(unsigned long x) { return x == (unsigned long)&g[0x24]; }\n",
                   R4_RANGE_PROTO, ["g"])
    sent_back(rep, c, addr)


@pytest.mark.parametrize("target", ARM)
def test_r4_arm64_twin_equality_with_the_number_is_proven(target):
    img, addr = _r4_arm(target, "int f(unsigned long x) { return x == ADDR; }\n")
    rep, c = check(img, f"int f(unsigned long x) {{ return x == {addr:#x}UL; }}\n", R4_RANGE_PROTO)
    proven(rep, c)
