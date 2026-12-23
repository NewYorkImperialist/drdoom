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


# ----------------------------------------------------------------------------- void functions
#
# EVAL.md finding 1: four zlib functions that really are `void` (flush_pending, _tr_init, _tr_flush_bits,
# zmemzero) were refused because the instruction after the call writes eax. x86-64 lifts `mov ...,%eax`
# to `EAX = ...; RAX = zext(EAX)`, and the zext's read of the EAX just written was counted as the caller
# reading the return value. `xor %eax,%eax` (the caller's own `return 0`) reads EAX in P-code too, but its
# result does not depend on it. Each `v_*` below is a small reproduction of one zlib call site; each
# `r_*` twin is the same shape where the caller does read the result, which must still be found.

VOID_SRC = r"""
#define NI __attribute__((noinline))
struct strm { unsigned char *next_out; unsigned avail_out; unsigned long total_out; int pending; };
struct state { struct strm *strm; unsigned char *buf; int pending; unsigned short bi_buf; int bi_valid; };
int gsink;

/* flush_pending: `call; mov 0x..(%rbx),%eax; test %eax,%eax` and `call; xor %eax,%eax; cmp ...` */
NI void v_flush_pending(struct strm *s) { s->total_out += s->pending; s->avail_out -= s->pending; s->pending = 0; }
int c_flush_pending(struct strm *s) { v_flush_pending(s); return s->avail_out; }
int c_flush_pending0(struct strm *s) { v_flush_pending(s); if (s->next_out) gsink = 1; return 0; }

/* _tr_init: `call; xor %eax,%eax; add $8,%rsp; pop %rbx; ret` (deflateResetKeep's `return Z_OK`) */
NI void v_tr_init(struct state *s) { s->bi_buf = 0; s->bi_valid = 0; s->pending = 0; }
int c_tr_init(struct state *s) { s->buf = 0; v_tr_init(s); return 0; }

/* _tr_flush_bits: `call; mov 0x28(%rbx),%ebp; mov 0x20(%r14),%eax; cmp %eax,%ebp` (flush_pending's body) */
NI void v_tr_flush_bits(struct state *s) { if (s->bi_valid >= 8) { s->buf[s->pending++] = (unsigned char)s->bi_buf; s->bi_valid -= 8; } }
void c_tr_flush_bits(struct state *s) {
    struct strm *strm = s->strm;
    v_tr_flush_bits(s);
    unsigned len = s->pending;
    if (len > strm->avail_out) len = strm->avail_out;
    if (len) { strm->avail_out -= len; strm->total_out += len; s->pending -= len; }
}

/* zmemzero: `call; mov %ebp,%eax; ...` (a register copy into eax right after the call) */
NI void v_zmemzero(unsigned char *p, unsigned n) { while (n--) *p++ = 0; }
int c_zmemzero(unsigned char *p, int n) { v_zmemzero(p, n); return n; }

/* twins: same shapes, but the caller reads the result */
NI int r_flush_pending(struct strm *s) { s->avail_out -= s->pending; return s->pending; }
int d_flush_pending(struct strm *s) { int r = r_flush_pending(s); return r ? r : (int)s->avail_out; }
NI int r_tr_init(struct state *s) { s->bi_valid = 0; return s->pending; }
int d_tr_init(struct state *s) { s->buf = 0; return r_tr_init(s) == 0; }
NI int r_tr_flush_bits(struct state *s) { s->bi_valid = 0; return s->pending; }
void d_tr_flush_bits(struct state *s) {
    struct strm *strm = s->strm;
    unsigned len = r_tr_flush_bits(s);
    if (len > strm->avail_out) len = strm->avail_out;
    if (len) { strm->avail_out -= len; strm->total_out += len; s->pending -= len; }
}
NI int r_zmemzero(unsigned char *p, unsigned n) { while (n--) *p++ = 0; return p[0]; }
int d_zmemzero(unsigned char *p, int n) { return r_zmemzero(p, n) + n; }
"""

VOID_FUNCS = ["v_flush_pending", "v_tr_init", "v_tr_flush_bits", "v_zmemzero"]
READ_FUNCS = ["r_flush_pending", "r_tr_init", "r_tr_flush_bits", "r_zmemzero"]


@pytest.fixture(scope="module", params=list(DEM_TARGETS))
def vimage(request):
    arch, fmt = DEM_TARGETS[request.param]
    work = Path(tempfile.mkdtemp(prefix="drdoom-void-"))
    (work / "v.c").write_text(VOID_SRC)
    return binfmt.load(build.build_original(work / "v.c", arch, work / f"v.{fmt}", fmt))


@pytest.mark.parametrize("name", VOID_FUNCS)
def test_void_function_not_read(vimage, name):
    u = return_use(vimage.arch, vimage.symbols[name], _funcs(vimage))
    assert u.sites >= 1 and u.width == 0, [hex(r) for r in u.readers]


@pytest.mark.parametrize("name", READ_FUNCS)
def test_twin_that_reads_is_still_found(vimage, name):
    u = return_use(vimage.arch, vimage.symbols[name], _funcs(vimage))
    assert u.sites == 1 and u.width == 4


# The same rule on hand-assembled callers, for the cases a compiler rarely emits: a write of only the
# low bytes followed by a read of the whole register still reads the callee's upper bytes.

def _x86_caller(after: str) -> dict[int, CodeRange]:
    call = bytes.fromhex("e8") + (0x2000 - 0x1005).to_bytes(4, "little")     # call 0x2000
    return {0x1000: CodeRange(0x1000, call + bytes.fromhex(after) + b"\xc3"),
            0x2000: CodeRange(0x2000, b"\xc3")}


def _a64_caller(*after: int) -> dict[int, CodeRange]:
    words = [0x94000000 | ((0x2000 - 0x1000) >> 2), *after, 0xD65F03C0]       # bl 0x2000; ...; ret
    return {0x1000: CodeRange(0x1000, b"".join(w.to_bytes(4, "little") for w in words)),
            0x2000: CodeRange(0x2000, (0xD65F03C0).to_bytes(4, "little"))}


@pytest.mark.parametrize("after,want", [
    ("8b4330", 0),                 # mov 0x30(%rbx),%eax: written before any read
    ("31c0", 0),                   # xor %eax,%eax: zero, whatever eax held
    ("29c0", 0),                   # sub %eax,%eax
    ("89e8", 0),                   # mov %ebp,%eax
    ("8b4330" "8907", 0),          # mov 0x30(%rbx),%eax; mov %eax,(%rdi): reads only what it wrote
    ("8a03" "8907", 4),            # mov (%rbx),%al; mov %eax,(%rdi): bytes 1-3 are still the callee's
    ("668b03" "8907", 4),          # mov (%rbx),%ax; mov %eax,(%rdi): bytes 2-3 are still the callee's
    ("8a03" "488907", 8),          # mov (%rbx),%al; mov %rax,(%rdi)
    ("8a03" "8807", 0),            # mov (%rbx),%al; mov %al,(%rdi)
    ("31c9" "01c8", 4),            # xor %ecx,%ecx; add %ecx,%eax: eax is read
    ("31c8", 4),                   # xor %ecx,%eax: not a zero idiom
    ("8907", 4),                   # mov %eax,(%rdi)
    ("488907", 8),                 # mov %rax,(%rdi)
])
def test_x86_reads_after_partial_writes(after, want):
    assert return_use(X86_64, 0x1000 + 0x1000, _x86_caller(after)).width == want


@pytest.mark.parametrize("after,want", [
    ((0x52800000,), 0),                    # mov w0, #0
    ((0xB9403260,), 0),                    # ldr w0, [x19, #0x30]
    ((0x4A000000,), 0),                    # eor w0, w0, w0
    ((0x2A1303E0,), 0),                    # mov w0, w19
    ((0x11000400, 0xB9000260), 4),         # add w0, w0, #1; str w0, [x19]
    ((0xB9000260,), 4),                    # str w0, [x19]
    ((0xF9000260,), 8),                    # str x0, [x19]
    ((0xAA0003E1, 0xF9000261), 8),         # mov x1, x0; str x1, [x19]
])
def test_aarch64_reads_after_writes(after, want):
    assert return_use(AARCH64, 0x2000, _a64_caller(*after)).width == want


@pytest.mark.parametrize("name", VOID_FUNCS)
def test_void_function_not_demanded(vimage, name):
    # The demanded-bits analysis kills a register at its write, so only the zero idiom could fool it.
    int_callers = ["c_flush_pending", "c_flush_pending0", "c_tr_init", "c_zmemzero"]
    opened = {vimage.symbols[n]: 0xFFFFFFFF for n in int_callers}
    opened[vimage.symbols["c_tr_flush_bits"]] = 0
    d = DemandAnalysis(vimage.arch, _funcs(vimage), opened).ret_demand(vimage.symbols[name])
    assert d.sites and d.mask == 0
