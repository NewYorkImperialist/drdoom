"""In-image address literals on x86-64 (the x86 half of main review 5 F5 and red team R4).

The recompiled x86-64 code is not PIC: `&g` is `mov eax, offset g`, an absolute operand like any number, so
only the C's text literals used to be checked, and an address written as arithmetic (`0x2004 + 0x800 * 4`)
was PROVEN. build.recompile now links the code a second time with the original's symbols moved
(Recompiled.moved); what moves is computed from the original's addresses, and
pipeline.address_literal_problems checks every other in-image constant the recompiled code computes as a
number the C wrote, also one computed from an address of the C's own (a static buffer plus a constant).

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

from drdoom import binfmt, build, contract, pipeline
from drdoom.retuse import moved_constants, placed_constants
from tests.helpers import original
from tests.test_address_literals import check

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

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
    """In an ET_EXEC both versions hold gv's address as an absolute operand; in the recompiled one it moves
    with gv when build.recompile links again, so it is not taken for a number (nor, R4, sent back: the image
    never moves)."""
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", "x86_64-elf")
    rec = build.recompile("extern int gv[4];\nlong f(void) { return (long)&gv[1]; }\n", "f", img.arch,
                          {"gv": img.symbols["gv"]}, base=build.recompile_base(img))
    assert rec.moved is not None and rec.moved != rec.code
    a, r = moved_constants(img.arch, rec.base, rec.code, rec.moved, build.MOVED)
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


# ------------------------------------------------------------------ an address of the recompiled code's own
# A symbol the recompiled object defines itself (a static buffer, the function itself) sits where drdoom links
# that object, so its address plus a constant can be made to land on an address of the original: right only
# at drdoom's layout, exactly like a literal (review of the merge, build-merge.md section 2). A relocation
# against such a symbol was taken for a reference to the original; what the second link moves is.

def _own_plus(img, target, own: str, decl: str):
    """C returning `own` + K where K makes the sum the original's `target` in the recompile (rebuilt until
    the constant stops moving the layout)."""
    k = 0
    for _ in range(4):
        c = f"{decl}long f(void) {{ return (long){own} + ({k:#x}L); }}\n"
        rec = build.recompile(c, "f", img.arch, {}, base=build.recompile_base(img), abi=contract.abi_of(img))
        at = rec.base if own == "&f" else rec.image.symbols[own.lstrip("&")]
        if at + k == target:
            return c
        k = target - at
    raise AssertionError("the layout keeps moving")


OWN = {"buffer": ("buf", "static char buf[16];\n"), "function": ("&f", "long f(void);\n")}


@pytest.mark.parametrize("own", sorted(OWN))
def test_own_symbol_plus_constant_landing_on_the_original_is_sent_back(own):
    img = _so(GV + "long f(void) { return (long)&gv[1]; }\n")
    addr = img.symbols["gv"] + 4
    rep, c = check(img, _own_plus(img, addr, *OWN[own]), "long f(void)")
    sent_back(rep, c, addr)


@pytest.mark.parametrize("own", sorted(OWN))
@pytest.mark.parametrize("target", ARM)
def test_arm64_own_symbol_plus_constant_landing_on_the_original_is_not_certified(target, own):
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", target)
    addr = img.symbols["gv"] + 4
    rep, c = check(img, _own_plus(img, addr, *OWN[own]), "long f(void)")
    not_certified(rep, c)


def test_twin_original_symbol_plus_constant_into_another_object_is_proven():
    """The original's symbols move together: gv + (h - gv) is h wherever the image is loaded."""
    img = _so("int gv[4];\nint h[4];\nlong f(void) { return (long)&h[1]; }\n")
    k = img.symbols["h"] + 4 - img.symbols["gv"]
    rep, c = check(img, f"extern int gv[4];\nlong f(void) {{ return (long)gv + {k:#x}L; }}\n", "long f(void)",
                   ["gv"])
    proven(rep, c)


SWITCH = ("int f(unsigned x, int a) { switch (x) { case 0: return a + 1; case 1: return a * 3; case 2: return a - 7;"
          " case 3: return a ^ 5; case 4: return a << 2; case 5: return a >> 1; case 6: return ~a;"
          " case 7: return a * a; default: return 0; } }\n")


@pytest.mark.parametrize("target", ["x86_64-so", "x86_64-elf", "aarch64-elf"])   # Mach-O: too many paths
def test_twin_own_jump_table_is_proven(target):
    """The recompiled code's own jump table (an absolute address of its own on x86) is no address of the
    original."""
    img = _so(SWITCH) if target == "x86_64-so" else original(SWITCH, target)
    rep, c = check(img, SWITCH, "int f(unsigned x, int a)")
    proven(rep, c)



def _own_plus_opaque(img, target):
    """As _own_plus, with K picked from the C's own table by an index clang can't fold (x * x + x is even, so
    the index is always 0) but the prover can: the sum is computed at run time, not as one constant."""
    k = 0
    for _ in range(4):
        c = (f"static char buf[16];\nstatic const long k[2] = {{{k:#x}L, 0x5L}};\n"
             "long f(long x) { return (long)buf + k[(x * x + x) & 1]; }\n")
        rec = build.recompile(c, "f", img.arch, {}, base=build.recompile_base(img), abi=contract.abi_of(img))
        if rec.image.symbols["buf"] + k == target:
            return c
        k = target - rec.image.symbols["buf"]
    raise AssertionError("the layout keeps moving")


# ------------------------------------------------------------------ the C's own sections, placed symbolically
# (placement.py, assumption A16): its own objects may be anywhere a linker puts them, so a sum that lands on
# the original only at drdoom's layout is a difference, wherever it is formed, and the C is sent back.

OWN_TARGETS = {"x86_64-so": None, "x86_64-elf": "x86_64-elf", "aarch64-elf": "aarch64-elf",
               "aarch64-macho": "aarch64-macho"}


def _img(target: str, src: str) -> binfmt.Image:
    return _so(src) if target == "x86_64-so" else original(src, OWN_TARGETS[target])


def placed_elsewhere(rep, c):
    not_certified(rep, c)
    assert c.kind == "lint" and "placed elsewhere" in c.feedback, (c.kind, c.feedback, rep.detail)


def test_own_symbol_plus_constant_added_at_run_time_is_not_certified():
    """Was the strict xfail `test_limit_own_symbol_plus_constant_added_at_run_time`."""
    img = _so(GV + "long f(long x) { return (long)&gv[1]; }\n")
    rep, c = check(img, _own_plus_opaque(img, img.symbols["gv"] + 4), "long f(long x)")
    not_certified(rep, c)


@pytest.mark.parametrize("target", sorted(OWN_TARGETS))
def test_own_address_plus_run_time_constant_is_sent_back(target):
    img = _img(target, GV + "long f(long x) { return (long)&gv[1]; }\n")
    rep, c = check(img, _own_plus_opaque(img, img.symbols["gv"] + 4), "long f(long x)")
    placed_elsewhere(rep, c)


def _own_pointer_in_rodata(img, target):
    """C whose own read-only table holds `buf + K`, K chosen so that is the original's `target`."""
    k = 0
    for _ in range(4):
        c = (f"static char buf[16];\nstatic char *const p[2] = {{buf + {k:#x}L, buf}};\n"
             "long f(long x) { return (long)p[(x * x + x) & 1]; }\n")
        rec = build.recompile(c, "f", img.arch, {}, base=build.recompile_base(img), abi=contract.abi_of(img))
        if rec.image.symbols["buf"] + k == target:
            return c
        k = target - rec.image.symbols["buf"]
    raise AssertionError("the layout keeps moving")


@pytest.mark.parametrize("target", ["x86_64-so", "x86_64-elf"])
def test_own_pointer_plus_constant_in_own_rodata_is_sent_back(target):
    img = _img(target, GV + "long f(long x) { return (long)&gv[1]; }\n")
    rep, c = check(img, _own_pointer_in_rodata(img, img.symbols["gv"] + 4), "long f(long x)")
    placed_elsewhere(rep, c)


# ------------------------------------------------------------------ numbers in the C's own read-only data
# (placement.own_rodata_problems): checked like the numbers in its code, where the image can move.

PTR_TABLE = GV + "static int *const t[2] = {&gv[0], &gv[1]};\nlong f(long i) { return (long)t[i & 1]; }\n"
GV_LOAD = GV + "int f(long i) { return gv[i & 1]; }\n"


def _numbers(g: int) -> str:
    return f"static const long t[2] = {{{g:#x}L, {g + 4:#x}L}};\n"


def test_own_rodata_number_for_original_pointer_table_is_sent_back():
    img = _so(PTR_TABLE)
    g = img.symbols["gv"]
    rep, c = check(img, _numbers(g) + "long f(long i) { return t[i & 1]; }\n", "long f(long i)")
    sent_back(rep, c, g)


@pytest.mark.parametrize("target", ["x86_64-so", "aarch64-macho"])
def test_own_rodata_numbers_used_as_addresses_are_sent_back(target):
    img = _img(target, GV_LOAD)
    g = img.symbols["gv"]
    rep, c = check(img, _numbers(g) + "int f(long i) { return *(const int *)t[i & 1]; }\n", "int f(long i)")
    sent_back(rep, c, g)


@pytest.mark.parametrize("target", ["x86_64-so", "aarch64-macho"])
def test_own_rodata_symbol_for_original_numbers_is_sent_back(target):
    """R4 in data: the original's table holds gv's addresses as numbers, the C's table names gv."""
    first = _img(target, GV + "long f(long i) { static const long t[2] = {0x1000, 0x1004}; return t[i & 1]; }\n")
    g = first.symbols["gv"]
    img = _img(target, GV + f"long f(long i) {{ static const long t[2] = {{{g:#x}, {g + 4:#x}}}; return t[i & 1]; }}\n")
    assert img.symbols["gv"] == g
    rep, c = check(img, "extern int gv[4];\nstatic int *const t[2] = {&gv[0], &gv[1]};\n"
                        "long f(long i) { return (long)t[i & 1]; }\n", "long f(long i)", ["gv"])
    sent_back(rep, c, g)


@pytest.mark.parametrize("case", ["pointer-table", "load"])
def test_twin_own_rodata_numbers_in_a_fixed_executable_are_proven(case):
    """In an ET_EXEC the numbers and the addresses are equal on every run."""
    img = original(PTR_TABLE if case == "pointer-table" else GV_LOAD, "x86_64-elf")
    g = img.symbols["gv"]
    body = ("long f(long i) { return t[i & 1]; }\n" if case == "pointer-table" else
            "int f(long i) { return *(const int *)t[i & 1]; }\n")
    rep, c = check(img, _numbers(g) + body, "long f(long i)" if case == "pointer-table" else "int f(long i)")
    proven(rep, c)


@pytest.mark.parametrize("target", ["x86_64-so", "aarch64-macho"])
def test_twin_copied_table_of_in_range_numbers_is_proven(target):
    """A table copied from the original whose numbers lie in the image's range (based at 0) is kept: the
    original holds them as plain words of its data."""
    def src(v):
        return f"static const long t[4] = {{{v:#x}, {v + 0x10:#x}, 7, 9}};\nlong f(long i) {{ return t[i & 3]; }}\n"
    first = _img(target, src(0x1100))
    v = next(max(lo, 0x1000) + 0x10 for lo, hi in sorted(first.ranges()) if max(lo, 0x1000) + 0x20 < hi)
    img = _img(target, src(v))
    assert img.ranges() == first.ranges()
    rep, c = check(img, src(v), "long f(long i)")
    proven(rep, c)


@pytest.mark.xfail(strict=True, reason="limit: numbers only, none in the image, added at run time; needs the "
                                       "original image at a symbolic base (x86-literal-gaps design, part 4)")
def test_limit_numbers_only_added_at_run_time():
    img = _so(GV + "long f(long x) { return (long)&gv[1]; }\n")
    a = img.symbols["gv"] + 4
    rep, c = check(img, "static const long t[2] = {-0x100000000L, 5L};\n"
                        f"long f(long x) {{ return {a + 0x100000000:#x}L + t[(x * x + x) & 1]; }}\n",
                   "long f(long x)")
    not_certified(rep, c)


# ------------------------------------------------------------------ from the review of the placement prototype

def test_linker_defined_symbol_is_refused():
    """__ehdr_start is defined by the linker where drdoom links, and moves with no section (review finding 2)."""
    img = _so(GV + "long f(long x) { return (long)&gv[1]; }\n")
    rep, c = check(img, "extern char __ehdr_start[];\nstatic const long k[2] = {0x10L, 0x5L};\n"
                        "long f(long x) { return (long)__ehdr_start + k[(x * x + x) & 1]; }\n", "long f(long x)")
    not_certified(rep, c)
    assert c.kind == "build error" and "__ehdr_start" in c.feedback, (c.kind, c.feedback)


@pytest.mark.parametrize("target", ["x86_64-so", "x86_64-elf"])
def test_word_load_past_a_short_own_section_is_not_certified(target):
    """An 8-byte load from a 3-byte .rodata reads past it (review finding 5)."""
    img = _img(target, "long f(long i) { return 0; }\n")
    rep, c = check(img, "long f(long i) { return *(const long *)(\"ab\" + 8 * i); }\n", "long f(long i)")
    not_certified(rep, c)


@pytest.mark.parametrize("target", ["x86_64-elf", "x86_64-so"])
def test_twin_own_strings_through_a_32_bit_absolute_address_are_proven(target):
    """`movl $.L.str, %eax` (a zero-extended 32-bit own address) reads the C's own string (review finding 6)."""
    src = "int f(int c, int i) { const char *s = c ? \"abcdefgh\" : \"ijklmnop\"; return s[i & 7]; }\n"
    img = _img(target, src)
    rep, c = check(img, src, "int f(int c, int i)")
    proven(rep, c)


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_placed_certificate_rechecks(target):
    """A placed proof's certificate names the placement variables and the A16 assertions, and a fresh z3 still
    answers unsat for the query and sat for the assumptions alone."""
    import z3

    from drdoom.symex import Signature
    from tests.helpers import prove
    img = original(SWITCH, target)
    r = prove(img, "f", SWITCH, Signature(4, [4, 4]))
    assert r.verdict == "PROVEN", (r.verdict, r.reason)
    assert "assumption A16" in r.smt2 and "own0_text_shift" in r.smt2 and "assume_A16_0_text_align" in r.smt2
    assert any(a.startswith("A16.") for a in r.assumptions)

    def answers(text: str) -> list[str]:
        ctx = z3.Context()              # kept alive while z3 runs the script
        out = z3.Z3_eval_smtlib2_string(ctx.ref(), text)
        return [ln.strip() for ln in out.splitlines() if ln.strip() in ("sat", "unsat", "unknown")]
    assert answers(r.smt2) == ["unsat"]
    assert answers(r.assumptions_smt2) == ["sat"]


def test_thread_local_variables_are_not_proven():
    """Thread-local offsets are no addresses: the placement refuses them (review finding 15)."""
    img = original("long f(long x) { return x + 1; }\n", "x86_64-elf")
    rep, c = check(img, "_Thread_local long t;\nlong f(long x) { t = x; return x + 1; }\n", "long f(long x)")
    # build refuses thread-local variables in the C itself now (a build error); the placement's own refusal
    # ("thread-local variables, which the prover does not place") stays behind it
    assert rep.verdict not in pipeline.CERTIFIED, (rep.verdict, rep.detail)
    assert "thread" in rep.detail + " " + (c.feedback or ""), (rep.detail, c.kind, c.feedback)


# ------------------------------------------------------------------ red team of A16
# Each own section's range comes from the relocations the linker applies to the C's object: a placement the
# fields of those relocations still fit is one a linker may pick, and the proof must cover it.

RET0 = "unsigned long f(void) { return 0; }\n"


def _own_address_shifted(n: int, extra: str = "") -> str:
    return (f"{extra}static const char tbl[16] = {{1, 2, 3}};\n"
            f"unsigned long f(void) {{ return {'(unsigned long)gv[0] + ' if extra else ''}((unsigned long)tbl >> {n}); }}\n")


def test_x86_own_address_in_a_zero_extended_field_may_lie_up_to_4_gib():
    """F1: `movl $tbl, %eax` is an R_X86_64_32, which lld links anywhere below 4 GiB (not just below 2 GiB):
    tbl >> 31 is 1 there."""
    rep, c = check(original(RET0, "x86_64-elf"), _own_address_shifted(31), "unsigned long f(void)")
    placed_elsewhere(rep, c)


def test_twin_x86_own_address_in_a_zero_extended_field_stays_below_4_gib():
    rep, c = check(original(RET0, "x86_64-elf"), _own_address_shifted(32), "unsigned long f(void)")
    proven(rep, c)


@pytest.mark.parametrize("target", ARM)
def test_arm64_own_address_may_lie_past_4_gib_of_the_original(target):
    """F2: C that names none of the original's symbols links anywhere: adrp's reach is measured from the
    instruction, not from the original's lowest address."""
    rep, c = check(original(RET0, target), _own_address_shifted(34), "unsigned long f(void)")
    placed_elsewhere(rep, c)


@pytest.mark.parametrize("target", ARM)
def test_twin_arm64_own_address_stays_below_2_48(target):
    rep, c = check(original(RET0, target), _own_address_shifted(48), "unsigned long f(void)")
    proven(rep, c)


@pytest.mark.parametrize("target", ARM)
def test_twin_arm64_code_naming_an_original_symbol_stays_within_adrp_reach_of_it(target):
    """adrp to the original's gv keeps the C's code within 4 GiB of gv, and adrp to its own table keeps the
    table within 4 GiB of the code: the table is below 2**40 (the original is far below that)."""
    src = GV + "unsigned long f(void) { return (unsigned long)gv[0]; }\n"
    rep, c = check(original(src, target), _own_address_shifted(40, "extern int gv[4];\n"), "unsigned long f(void)",
                   ["gv"])
    proven(rep, c)


HELPER = "static long helper(long x) { return x * 3 + 1; }\nlong f(long x) { return helper(x) + 5; }\n"


def _calls_where_drdoom_links_the_helper(target: str) -> binfmt.Image:
    """An original that calls the fixed address where drdoom links the C's own static helper."""
    addr = 0
    for _ in range(4):
        img = original(f"typedef long (*fp)(long);\nlong f(long x) {{ return ((fp){addr:#x}UL)(x) + 5; }}\n", target)
        rec = build.recompile(HELPER, "f", img.arch, {}, base=build.recompile_base(img), abi=contract.abi_of(img))
        if rec.image.symbols["helper"] == addr:
            return img
        addr = rec.image.symbols["helper"]
    raise AssertionError("the layout keeps moving")


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_call_to_an_own_helper_outside_the_function_is_not_certified(target, monkeypatch):
    """F5: the call to the C's own helper was compared at drdoom's address for it, so an original calling
    that fixed address matched for every placement. The helper lint (G24) now turns such C away first; with
    the lint off, the call check behind it must still refuse it."""
    img = _calls_where_drdoom_links_the_helper(target)
    rep, c = check(img, HELPER, "long f(long x)")
    not_certified(rep, c)
    assert "defines another function besides f (helper)" in str(rep), (rep.verdict, rep.detail)
    monkeypatch.setattr(pipeline, "helper_functions", lambda rec, name: [])
    rep, c = check(img, HELPER, "long f(long x)")
    not_certified(rep, c)
    assert "outside the function" in rep.detail, (rep.verdict, rep.detail)


# ------------------------------------------------------------------ red team of A16, round 2 (a16-redteam2.md)

@pytest.mark.parametrize("target", ARM)
def test_arm64_call_out_of_branch_range_gets_a_thunk_not_an_error(target):
    """G3: lld (and ld64) put a range-extension thunk on a bl that doesn't reach, so the call keeps the C's
    code nowhere near the callee: &f >> 28 is not fixed."""
    src = "__attribute__((noinline)) long g(long x) { return x * 7; }\nlong f(long x) { return g(x) + 1; }\n"
    rep, c = check(original(src, target), "long g(long);\nlong f(long x) { return g(x) + 1 + ((unsigned long)&f >> 28); }\n",
                   "long f(long x)", ["g"])
    not_certified(rep, c)


def test_own_string_sharing_an_output_section_with_an_aligned_table_is_not_16_aligned():
    """G4: one distance for the C's whole .rodata made the string as aligned as the 16-aligned table beside
    it; a real link puts the string section (alignment 1) anywhere."""
    img = original("static const long k[2] = {3, 5};\nunsigned long f(long x) { return k[x & 1] + 0; }\n",
                   "x86_64-elf")
    rep, c = check(img, "static const long k[2] = {3, 5};\n"
                        "unsigned long f(long x) { return k[x & 1] + ((unsigned long)\"hello\" & 15); }\n",
                   "unsigned long f(long x)")
    not_certified(rep, c)


NAMES = "const char *const names[2] = {\"hello\", \"world\"};\nlong f(void) { return 0; }\n"
NAMES_REC = "extern const char *const names[2];\nlong f(void) { return names[0] == \"hello\"; }\n"


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf", "aarch64-macho"])
def test_string_literal_whose_address_is_compared_is_in_no_mergeable_section(monkeypatch, target):
    """G2: a linker merges equal string literals across objects (SHF_MERGE), so the C's "hello" could be the
    original's, and A16 says the C's sections overlap nothing. drdoom's object keeps such a literal (whose
    address the C compares) out of mergeable sections, so in any link of it the two are apart."""
    import lief
    seen = []
    real = build._check_object
    monkeypatch.setattr(build, "_check_object", lambda data: (seen.append(data), real(data))[1])
    img = original(NAMES, target)
    build.recompile(NAMES_REC, "f", img.arch, {"names": img.symbols["names"]}, base=build.recompile_base(img),
                    abi=contract.abi_of(img))
    obj = lief.ELF.parse(seen[-1])
    F = lief.ELF.Section.FLAGS
    merged = [s.name for s in obj.sections if s.size and s.flags & F.ALLOC.value and s.flags & F.MERGE.value]
    assert not merged, merged
