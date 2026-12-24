"""Addresses written as plain numbers in the recovered C (spike/review/BINFMT-REVIEW.md, F5).

The recompiled function runs against the original at the original's link address, so C that writes an address
of the original as a number can be proven equal although it is wrong once the loader places the binary
somewhere else (ASLR): the original computes the address relative to its own code, the number stays put. The
candidate check sends such C back for repair (use the symbol or global instead), unless the original's code
has the same number as an absolute constant (a non-PIC binary, which is only ever loaded at that address).
"""

from __future__ import annotations

import tempfile
from pathlib import Path

import pytest

from drdoom import build, pipeline
from drdoom.arch import AARCH64, X86_64
from drdoom.retuse import placed_constants
from drdoom.scribe import DataRef, ScribeRequest, ScribeResult
from tests.helpers import original

FAST = pipeline.Options(timeout_ms=None, fuzz_proven=20, fuzz_tested=20, max_repairs=0)
GV = "int gv[4];\n"


def check(img, rec_c, prototype, globals_=(), func="f"):
    entry, code = img.function_bytes(func)
    request = ScribeRequest(arch=img.arch.name, entry=entry, decompiled="", disassembly="", callees=(),
                            data_refs=tuple(DataRef(img.symbols[g], g, "16 bytes") for g in globals_),
                            original_name=func)
    result = ScribeResult(name=func, prototype=prototype, c_source=rec_c,
                          globals=[{"name": g, "address": f"{img.symbols[g]:#x}"} for g in globals_],
                          callees_used=[], notes="")
    ctx = pipeline.CheckContext(img, build.recompile_base(img), Path(tempfile.mkdtemp(prefix="drdoom-lit-")), FAST)
    rep = pipeline.FunctionReport(entry, func, name=func, prototype=prototype)
    c = pipeline.check_candidate(ctx, rep, 0, request, result, code, {})
    return rep, c


def assert_sent_back(c, addr, name):
    assert not c.done and c.kind == "lint", (c.kind, c.feedback)
    assert f"{addr:#x}" in c.feedback and name in c.feedback, c.feedback
    assert "extern" in c.feedback, c.feedback


# arm64 code reaches its globals relative to its own address (adrp + add), on Mach-O and ELF alike.
ARM = ["aarch64-macho", "aarch64-elf"]


@pytest.mark.parametrize("target", ARM)
def test_returned_address_written_as_a_number_is_sent_back(target):
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", target)
    addr = img.symbols["gv"] + 4
    rep, c = check(img, f"long f(void) {{ return {addr:#x}L; }}\n", "long f(void)")
    assert_sent_back(c, addr, "gv")
    assert rep.verdict not in pipeline.CERTIFIED


@pytest.mark.parametrize("target", ARM)
def test_store_through_an_address_written_as_a_number_is_sent_back(target):
    img = original(GV + "void f(int v) { gv[2] = v; }\n", target)
    addr = img.symbols["gv"] + 8
    _, c = check(img, f"void f(int v) {{ *(int *){addr} = v; }}\n", "void f(int v)")
    assert_sent_back(c, addr, "gv")


@pytest.mark.parametrize("target", ARM)
def test_the_global_itself_is_proven(target):
    """The twin: the same function written with the global."""
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", target)
    rep, c = check(img, "extern int gv[4];\nlong f(void) { return (long)&gv[1]; }\n", "long f(void)", ["gv"])
    assert c.done and rep.verdict == pipeline.PROVEN, (rep.verdict, c.kind, c.feedback, rep.detail)


def test_same_absolute_constant_in_the_original_is_kept():
    """x86-64 test binaries are built without PIC, so the original itself holds &gv[1] as an absolute immediate
    (`mov eax, imm32`): that binary can't be loaded anywhere else, and the number is the original's own."""
    img = original(GV + "long f(void) { return (long)&gv[1]; }\n", "x86_64-elf")
    addr = img.symbols["gv"] + 4
    absolute, _ = placed_constants(img.arch, *img.function_bytes("f"))
    assert addr in absolute
    rep, c = check(img, f"long f(void) {{ return {addr:#x}L; }}\n", "long f(void)")
    assert c.done and rep.verdict == pipeline.PROVEN, (rep.verdict, c.kind, c.feedback, rep.detail)


def test_number_that_never_appears_as_a_constant_is_not_flagged():
    """An arm64 dylib starts at address 0, so ordinary numbers fall inside it. `x * 0x4000` compiles to a shift
    in both versions: the number never becomes a constant in the code, and isn't an address."""
    img = original("int f(int x) { return x * 0x4000 + 1; }\n", "aarch64-macho")
    lo, hi = min(r[0] for r in img.ranges()), max(r[1] for r in img.ranges())
    assert lo <= 0x4000 < hi
    rep, c = check(img, "int f(int x) { return x * 0x4000 + 1; }\n", "int f(int x)")
    assert c.done and rep.verdict == pipeline.PROVEN, (rep.verdict, c.kind, c.feedback, rep.detail)


@pytest.mark.parametrize("arch,code,start,absolute,relative", [
    # lea rax,[rip+0x1000]; mov eax,0x201234
    (X86_64, "488d0500100000b834122000", 0x201000, 0x201234, 0x202007),
    # adrp x0,#0x1000 (page 0x100000); add x0,x0,#0x10; movz x1,#0x1234; movk x1,#0x20,lsl #16
    (AARCH64, "0000009000400091814682d20104a0f2", 0x100000, 0x201234, 0x100010),
])
def test_placed_constants_tells_absolute_from_pc_relative(arch, code, start, absolute, relative):
    a, r = placed_constants(arch, start, bytes.fromhex(code))
    assert absolute in a and absolute not in r
    assert relative in r and relative not in a


# ------------------------------------------------------------------ GCC red team R4: the other direction
# The original returns a plain number that happens to equal g's link address (a PIE is modelled at its link
# address, so small numbers do); the recovered C names g instead. Equal only at the link address. (A number the
# original only compares with can be split across instructions, `sub x8, x0, #0x220, lsl #12; cmp x8, #0x168`,
# and is not seen: retuse.placed_constants finds values the code builds, not ones it compares in pieces.)

R4_REC = "extern char g[64];\nunsigned long f(void) { return (unsigned long)g; }\n"
R4_PROTO = "unsigned long f(void)"


def _r4_original(target):
    """An original whose number is g's own address (rebuilt until the constant's encoding stops moving g)."""
    addr = 0x1000
    for _ in range(4):
        img = original(f"char g[64];\nunsigned long f(void) {{ return {addr:#x}; }}\n", target)
        if img.symbols["g"] == addr:
            return img, addr
        addr = img.symbols["g"]
    raise AssertionError(f"g keeps moving: {addr:#x}")


@pytest.mark.parametrize("target", ARM)
def test_r4_number_in_the_original_recovered_as_a_symbol_is_sent_back(target):
    img, addr = _r4_original(target)
    rep, c = check(img, R4_REC, R4_PROTO, ["g"])
    assert not c.done and c.kind == "lint", (c.kind, rep.verdict, c.feedback)
    assert f"{addr:#x}" in c.feedback and "plain number" in c.feedback, c.feedback


@pytest.mark.parametrize("target", ARM)
def test_r4_twin_the_number_kept_as_a_number_is_proven(target):
    img, addr = _r4_original(target)
    rep, c = check(img, f"unsigned long f(void) {{ return {addr:#x}UL; }}\n", R4_PROTO)
    # The C's number is the original's own absolute constant: kept (the original is no more movable).
    assert c.done and rep.verdict == pipeline.PROVEN, (c.kind, rep.verdict, c.feedback)


@pytest.mark.parametrize("target", ARM)
def test_r4_twin_symbol_in_both_is_proven(target):
    img = original("char g[64];\n" + R4_REC.split("\n", 1)[1], target)
    rep, c = check(img, R4_REC, R4_PROTO, ["g"])
    assert c.done and rep.verdict == pipeline.PROVEN, (c.kind, rep.verdict, c.feedback)
