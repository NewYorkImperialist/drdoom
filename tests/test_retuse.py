"""retuse: how much of a function's return value its callers in the original binary read (return_use)
and depend on (demanded bits)."""

import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build
from drdoom.arch import AARCH64, X86_64
from drdoom.retuse import FULL, CodeRange, DemandAnalysis, address_taken, return_use
from tests.helpers import original

SRC = r"""
int g1, g2, g3;

__attribute__((noinline)) int f_used(int x) { return x * 3 + 1; }
int caller_uses(int x) { return f_used(x) + 2; }

__attribute__((noinline)) int f_ignored(int x) { g1 = x; return x * 7; }
void caller_ignores(int x) { f_ignored(x); g2 = x; }

__attribute__((noinline)) int f_passed(int x) { return x ^ 5; }
__attribute__((noinline)) int mid(int x) { g3 = x; return f_passed(x); }
int top(int x) { return mid(x) - 1; }

__attribute__((noinline)) long f_wide(long x) { return x * 5; }
long caller_wide(long x) { return f_wide(x) + 9; }

__attribute__((noinline)) int f_uncalled(int x) { return x + 1; }
"""


@pytest.fixture(scope="module", params=["aarch64-macho", "x86_64-elf"])
def image(request):
    return original(SRC, request.param)


def use(image, name):
    funcs = {f.addr: CodeRange(f.addr, image.read(f.addr, f.size)) for f in image.functions.values()}
    return return_use(image.arch, image.symbols[name], funcs)


def test_caller_reads_return_value(image):
    u = use(image, "f_used")
    assert u.sites == 1 and u.width == 4


def test_caller_ignores_return_value(image):
    u = use(image, "f_ignored")
    assert u.sites == 1 and u.width == 0


def test_value_passed_up_through_tail_call(image):
    # mid returns f_passed's result unchanged (a tail call); top reads mid's result.
    u = use(image, "f_passed")
    assert u.sites >= 1 and u.width == 4


def test_wide_return(image):
    assert use(image, "f_wide").width == 8


def test_no_callers(image):
    u = use(image, "f_uncalled")
    assert u.sites == 0 and u.width == 0


# ----------------------------------------------------------------------------- demanded bits
#
# Each `f_*` is called once; the caller does one thing with the result. Callers whose own result goes
# up to code we do not see are listed in OPEN with the bits their (unseen) callers demand: 32 for an
# int-returning caller, 0 for a void one.

DEM_SRC = r"""
#include <stdint.h>
#define NI __attribute__((noinline))
uint8_t g8; int g32; uint64_t g64; int gsink;

NI int f_mask(int x) { return x * 3 + 1; }
int c_mask(int x) { return f_mask(x) & 0xff; }

NI int f_all(int x) { return x * 5 + 2; }
int c_all(int x) { return f_all(x) + 2; }

NI uint8_t f_u8(int x) { return x + 7; }
int c_zext(int x) { return f_u8(x); }

NI int f_cmp(int x) { return x * 7; }
int c_cmp(int x) { return (uint8_t)f_cmp(x) == 3 ? 10 : 20; }

NI int use_all(int v) { gsink = v; return 1; }
NI int use_u8(uint8_t v) { return v + 1; }
NI int f_arg(int x) { return x * 9; }
int c_arg(int x) { return use_all(f_arg(x)); }
NI int f_arg8(int x) { return x * 11; }
int c_arg8(int x) { return use_u8(f_arg8(x)); }

NI int f_st8(int x) { return x * 13; }
void c_st8(int x) { g8 = f_st8(x); }
NI int f_st32(int x) { return x * 15; }
void c_st32(int x) { g32 = f_st32(x); }
NI uint64_t f_st64(uint64_t x) { return x * 17; }
void c_st64(uint64_t x) { g64 = f_st64(x); }

NI int f_tail8(int x) { return x * 19; }
NI int mid8(int x) { gsink = x; return f_tail8(x); }
int top8(int x) { return mid8(x) & 0xff; }
NI int f_tail32(int x) { return x * 21; }
NI int mid32(int x) { gsink = x; return f_tail32(x); }
int top32(int x) { return mid32(x) + 1; }

NI int f_unused(int x) { gsink = x; return x * 23; }
void c_unused(int x) { f_unused(x); g32 = x; }

NI uint32_t f_shift(uint32_t x, unsigned n) { return x << (n & 31); }

NI int f_cb(int x) { return x - 1; }
NI int apply(int (*fn)(int), int x) { return fn(x) * 2; }
int c_cb(int x) { return apply(f_cb, x); }
"""

INT_CALLERS = ["c_mask", "c_all", "c_zext", "c_cmp", "c_arg", "c_arg8", "top8", "top32", "c_cb"]
VOID_CALLERS = ["c_st8", "c_st32", "c_st64", "c_unused"]
DEM_TARGETS = {"aarch64-macho": (AARCH64, "macho"), "aarch64-elf": (AARCH64, "elf"),
               "x86_64-elf": (X86_64, "elf")}


@pytest.fixture(scope="module", params=list(DEM_TARGETS))
def dimage(request):
    arch, fmt = DEM_TARGETS[request.param]
    work = Path(tempfile.mkdtemp(prefix="drdoom-demand-"))
    (work / "d.c").write_text(DEM_SRC)
    img = binfmt.load(build.build_original(work / "d.c", arch, work / f"d.{fmt}", fmt))
    img.tag = request.param
    return img


def _funcs(img):
    exe = [(s.addr, s.addr + len(s.data)) for s in img.segments if s.executable]
    return {f.addr: CodeRange(f.addr, img.read(f.addr, f.size)) for f in img.functions.values()
            if f.size and any(lo <= f.addr < hi for lo, hi in exe)}


def demand(img, name, interprocedural=True, extra_open=None):
    opened = {img.symbols[n]: 0xFFFFFFFF for n in INT_CALLERS}
    opened.update({img.symbols[n]: 0 for n in VOID_CALLERS})
    opened.update(extra_open or {})
    an = DemandAnalysis(img.arch, _funcs(img), opened, interprocedural=interprocedural)
    return an.ret_demand(img.symbols[name])


def test_caller_masks_to_8_bits(dimage):
    assert demand(dimage, "f_mask").mask == 0xFF


def test_caller_uses_all_32_bits(dimage):
    assert demand(dimage, "f_all").mask == 0xFFFFFFFF


def test_caller_zero_extends_a_byte(dimage):
    # AAPCS64 (Linux) and SysV callers extend the byte themselves (`and w0, w0, #0xff` / `movzx`), so
    # only the low byte matters. Apple arm64 callers rely on the callee having extended it to 32 bits
    # and use w0 as is: there the callee's bits 8..31 are part of the contract.
    want = 0xFFFFFFFF if dimage.tag == "aarch64-macho" else 0xFF
    assert demand(dimage, "f_u8").mask == want


def test_caller_compares_the_low_byte(dimage):
    assert demand(dimage, "f_cmp").mask == 0xFF


def test_value_passed_to_another_call(dimage):
    assert demand(dimage, "f_arg").mask == 0xFFFFFFFF      # use_all stores all 32 bits
    assert demand(dimage, "f_arg8").mask == 0xFF           # use_u8 (or its caller) uses the low byte
    # Without looking into the callee every argument register counts in full: never less. (An Apple
    # caller extends a uint8_t argument itself, so there the conservative answer for f_arg8 is 8 bits
    # too; an AAPCS64 caller passes w0 untouched and leaves the masking to the callee.)
    for name in ("f_arg", "f_arg8"):
        cons, precise = demand(dimage, name, interprocedural=False).mask, demand(dimage, name).mask
        assert cons & precise == precise
        if dimage.tag == "aarch64-elf":
            assert cons == FULL


@pytest.mark.parametrize("name,want", [("f_st8", 0xFF), ("f_st32", 0xFFFFFFFF), ("f_st64", FULL)])
def test_caller_stores_the_value(dimage, name, want):
    assert demand(dimage, name).mask == want


def test_value_returned_up_to_callers(dimage):
    # mid8/mid32 tail-call f_tail*; top8 keeps the low byte of mid8's result, top32 all of mid32's.
    d8, d32 = demand(dimage, "f_tail8"), demand(dimage, "f_tail32")
    assert d8.mask == 0xFF and d8.sites[0].tail
    assert d32.mask == 0xFFFFFFFF and d32.sites[0].tail
    assert demand(dimage, "mid8").mask == 0xFF


def test_value_unused(dimage):
    d = demand(dimage, "f_unused")
    assert len(d.sites) == 1 and d.mask == 0


def test_open_callers_demand_what_they_are_given(dimage):
    f = dimage.symbols["f_mask"]
    d = demand(dimage, "f_mask", extra_open={f: FULL})
    assert d.open and d.mask == FULL and d.known == 0xFF


def test_argument_demand(dimage):
    an = DemandAnalysis(dimage.arch, _funcs(dimage))
    x, n = an.param_demand(dimage.symbols["f_shift"])[:2]
    assert n == 0x1F and x & 0xFFFFFFFF == 0xFFFFFFFF


def test_address_taken(dimage):
    funcs = _funcs(dimage)
    taken = address_taken(dimage.arch, funcs)
    assert dimage.symbols["f_cb"] in taken
    assert dimage.symbols["f_mask"] not in taken
