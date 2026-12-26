"""Addresses below 0x1000 written as numbers, in an image linked at 0 (red team P2 on the literal check).

A Mach-O dylib or an ELF shared object is linked at address 0, so its own header sits at 0..0xfff:
`&__dso_handle` (what C++ passes to `__cxa_atexit`, Swift's `#dsohandle`), `__ehdr_start`. At the link
address that is NULL or a small number, which is what a decompiler shows and an LLM writes back; the proof
runs the binary there, so `return 0;` for `return &__dso_handle;` used to be PROVEN, and is wrong once the
loader places the library elsewhere. pipeline.address_literal_problems skips small values (they are
everywhere as numbers), so a small value now counts only where the original computes it relative to its
own code and the recompiled code has the same value as a number at the same kind of place: the returned
value, an argument register of a call to the same target, a memory access (retuse.placed_observations).
Ordinary C's 0, NULL, sizes and offsets have no such counterpart and still pass.
"""

from __future__ import annotations

import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build, pipeline
from tests.helpers import original
from tests.test_address_literals import check

# What clang emits for C++'s and Swift's reference to the handle: a hidden symbol, reached adrp+add / lea.
DSO = 'extern char __dso_handle __attribute__((visibility("hidden")));\n'
EHDR = 'extern char __ehdr_start __attribute__((visibility("hidden")));\n'
C_DSO = "extern char __dso_handle;\n"
# A registration function in the original (as __cxa_atexit is called) and a destructor to register.
REG = ("__attribute__((noinline)) void dt(void *p) { __asm__ volatile(\"\"); }\n"
       "__attribute__((noinline)) int reg(void (*fn)(void *), void *o, void *d) { return fn != 0 && o != d; }\n")
C_REG = "int reg(void (*)(void *), void *, void *);\nvoid dt(void *p);\n"

# About 80 s (a shared object built per case): nightly.
pytestmark = pytest.mark.slow

TARGETS = ["aarch64-macho", "aarch64-so", "x86_64-so"]
TRIPLE = {"aarch64-so": "aarch64-linux-gnu", "x86_64-so": "x86_64-linux-gnu"}


def image(c_source: str, target: str) -> binfmt.Image:
    """The original: a Mach-O dylib (tests.helpers) or an ELF shared object, both linked at 0."""
    if target not in TRIPLE:
        return original(c_source, target)
    work = Path(tempfile.mkdtemp(prefix="drdoom-hdr-")).resolve()
    (work / "s.c").write_text(c_source)
    build._run([build.clang(), f"--target={TRIPLE[target]}", *build.COMMON_CFLAGS, "-fPIC", "-fvisibility=hidden",
                "-c", "-o", str(work / "s.o"), str(work / "s.c")], "compile", workdir=work)
    build._run([build.tool("ld.lld"), "-shared", "-o", str(work / "lib.so"), str(work / "s.o")], "link", workdir=work)
    return binfmt.load(work / "lib.so")


def literal_problems(img, c_source: str, pinned=()) -> list[str]:
    entry, code = img.function_bytes("f")
    pins = {n: (0 if n == "__dso_handle" else img.symbols[n]) for n in pinned}
    rec = build.recompile(c_source, "f", img.arch, pins, workdir=Path(tempfile.mkdtemp(prefix="drdoom-hdr-")),
                          base=build.recompile_base(img))
    return pipeline.address_literal_problems(img, entry, code, c_source, rec)


def sent_back(c, value: int, how: str):
    assert not c.done and c.kind == "lint", (c.kind, c.feedback)
    assert f"the C {how}" in c.feedback and f"{value:#x} as a plain number" in c.feedback, c.feedback
    assert "__dso_handle" in c.feedback, c.feedback


# ------------------------------------------------------------------ sent back

@pytest.mark.parametrize("target", TARGETS)
def test_null_for_the_dso_handle_is_sent_back(target):
    img = image(DSO + "void *f(void) { return &__dso_handle; }\n", target)
    assert not getattr(img, "fixed", False)
    rep, c = check(img, "void *f(void) { return 0; }\n", "void *f(void)")
    sent_back(c, 0, "returns")
    assert rep.verdict not in pipeline.CERTIFIED


@pytest.mark.parametrize("target", TARGETS)
def test_small_number_for_a_header_address_is_sent_back(target):
    sym = "__ehdr_start" if target.endswith("so") else "__dso_handle"
    img = image((EHDR if sym == "__ehdr_start" else DSO) + f"char *f(void) {{ return &{sym} + 0x20; }}\n", target)
    rep, c = check(img, "char *f(void) { return (char *)0x20; }\n", "char *f(void)")
    sent_back(c, 0x20, "returns")


@pytest.mark.parametrize("target", TARGETS)
def test_null_passed_for_the_dso_handle_is_sent_back(target):
    """The C++ static-destructor shape: __cxa_atexit(dtor, obj, &__dso_handle), with NULL for the handle."""
    img = image(DSO + REG + "int f(void *o) { return reg(dt, o, &__dso_handle); }\n", target)
    problems = literal_problems(img, C_REG + "int f(void *o) { return reg(dt, o, 0); }\n", ["reg", "dt"])
    assert len(problems) == 1 and problems[0].startswith("the C passes (in "), problems
    assert "0x0 as a plain number" in problems[0], problems


@pytest.mark.parametrize("target", ["aarch64-macho", "aarch64-so"])
def test_null_on_every_path_for_a_handle_on_one_path_is_sent_back(target):
    img = image(DSO + "void *f(int c) { if (c) return &__dso_handle; return 0; }\n", target)
    problems = literal_problems(img, "void *f(int c) { return 0; }\n")
    assert problems and "returns 0x0" in problems[0], problems


# ------------------------------------------------------------------ ordinary small numbers still pass

ACCEPTED = {
    "handle named": (DSO + "void *f(void) { return &__dso_handle; }\n",
                     C_DSO + "void *f(void) { return &__dso_handle; }\n", ["__dso_handle"]),
    "handle passed": (DSO + REG + "int f(void *o) { return reg(dt, o, &__dso_handle); }\n",
                      C_DSO + C_REG + "int f(void *o) { return reg(dt, o, &__dso_handle); }\n",
                      ["reg", "dt", "__dso_handle"]),
    "handle and NULL args": (
        DSO + REG + "int f(void *o) { return reg(dt, 0, &__dso_handle) + reg(0, o, 0); }\n",
        C_DSO + C_REG + "int f(void *o) { return reg(dt, 0, &__dso_handle) + reg(0, o, 0); }\n",
        ["reg", "dt", "__dso_handle"]),
    "handle or NULL": (DSO + "void *f(int c) { if (c) return &__dso_handle; return 0; }\n",
                       C_DSO + "void *f(int c) { return c ? &__dso_handle : 0; }\n", ["__dso_handle"]),
    "NULL": ("int *f(int *p) { return p ? p + 1 : 0; }\n", "int *f(int *p) { return p ? p + 1 : 0; }\n", []),
    "zero": ("int f(int x) { return x > 3 ? 0 : x; }\n", "int f(int x) { if (x > 3) return 0; return x; }\n", []),
    "small sizes": ("unsigned long f(unsigned long x) { return x * 0x20 + 0x18; }\n",
                    "unsigned long f(unsigned long x) { return (x << 5) + 24; }\n", []),
    "string or NULL": ('const char *f(int x) { return x ? "hi" : 0; }\n',
                       'const char *f(int x) { return x ? "hi" : 0; }\n', []),
    "table": ("static const int t[8] = {3,1,4,1,5,9,2,6};\nint f(unsigned x) { return x < 8 ? t[x] : 0; }\n",
              "static const int t[8] = {3,1,4,1,5,9,2,6};\nint f(unsigned x) { return x < 8 ? t[x] : 0; }\n", []),
    "NULL args": (REG + "int f(void *o) { return reg(0, o, 0) + reg(0, 0, o); }\n",
                  C_REG + "int f(void *o) { return reg(0, o, 0) + reg(0, 0, o); }\n", ["reg"]),
}


@pytest.mark.parametrize("case", sorted(ACCEPTED))
@pytest.mark.parametrize("target", TARGETS)
def test_ordinary_small_numbers_pass(target, case):
    orig, c, pinned = ACCEPTED[case]
    img = image(orig, target)
    assert literal_problems(img, c, pinned) == []
