"""ELF loader model (spike/review/BINFMT-REVIEW.md, F1-F4, F6, F7): which bytes are facts and which ranges a
store crashes in, as the dynamic loader leaves memory before any code runs.

Every fact must come from a mapped, non-writable PT_LOAD segment (by address, never via section headers),
with every byte a dynamic relocation writes either resolved exactly (RELATIVE, at the link address) or left
unknown. Bytes whose protection depends on the system (the RELRO tail on 16/64 KiB-page aarch64) are
neither facts nor crash ranges.
"""
from __future__ import annotations

import re
import struct
import sys
import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build
from drdoom.equiv import PROVEN
from drdoom.symex import Signature as S
from tests.helpers import _pair, clang_major, original

# The text-relocation proofs take most of this file's time; CI runs them nightly (.github/workflows/slow.yml).
SLOW = pytest.mark.slow

TARGET = {"x86_64": "x86_64-linux-gnu", "aarch64": "aarch64-linux-gnu"}
P64K = ["-z", "common-page-size=65536", "-z", "max-page-size=65536"]   # RELRO padded to 64 KiB

TABLE = """
extern void *malloc(unsigned long);
int a(int x) { return x + 1; }
int b(int x) { return x * 3; }
struct E { long id; int (*fn)(int); };
const struct E T[2] = {{3, a}, {5, b}};
void *(*const ext[1])(unsigned long) = {malloc};
const long nums[4] = {0x1111, 0x2222, 0x3333, 0x4444};
long f(void) { return T[1].id + nums[2]; }
"""


def _build(srcs: list[tuple[str, str]], ldflags: list[str], target: str = "x86_64-linux-gnu",
           shared: bool = True) -> Path:
    """Compile each (C source, cflags) for `target` and link them with ld.lld."""
    work = Path(tempfile.mkdtemp(prefix="drdoom-elf-")).resolve()
    objs = []
    for i, (code, cflags) in enumerate(srcs):
        (work / f"s{i}.c").write_text(code)
        build._run([build.clang(), f"--target={target}", "-O1", *cflags.split(), "-c", "-o", str(work / f"s{i}.o"),
                    str(work / f"s{i}.c")], "compile", workdir=work)
        objs.append(str(work / f"s{i}.o"))
    out = work / ("lib.so" if shared else "exe")
    build._run([build.tool("ld.lld"), *(["-shared"] if shared else []), *ldflags, "-o", str(out), *objs], "link",
               workdir=work)
    return out


def _table_so(arch: str = "x86_64", ldflags: list[str] = ()) -> Path:
    return _build([(TABLE, "-fPIC -fvisibility=hidden")], list(ldflags), TARGET[arch])


def _seg(im: binfmt.Image, addr: int) -> binfmt.Segment:
    return next(s for s in im.segments if s.addr <= addr < s.addr + len(s.data))


def _known(im: binfmt.Image, addr: int, n: int) -> bytes | None:
    for a, d in im.rodata:
        if a <= addr and addr + n <= a + len(d):
            return d[addr - a:addr - a + n]
    return None


def _overlaps_rodata(im: binfmt.Image, addr: int, n: int) -> bool:
    return any(a < addr + n and addr < a + len(d) for a, d in im.rodata)


def _q(v: int) -> bytes:
    return v.to_bytes(8, "little")


def _facts_are_mapped_read_only(im: binfmt.Image) -> None:
    """Every fact is the loaded byte of a non-writable segment."""
    for a, d in im.rodata:
        seg = _seg(im, a)
        assert not seg.writable, f"fact run {a:#x}+{len(d)} in a writable segment"
        assert im.read(a, len(d)) == d, f"fact run {a:#x} differs from the mapped bytes"


# --- raw ELF editing (what a hostile or unusual binary can look like) ---------------------------------

PT_LOAD, PT_DYNAMIC, PT_GNU_STACK, PT_GNU_RELRO = 1, 2, 0x6474E551, 0x6474E552


def _phdrs(b: bytes) -> list[tuple[int, list[int]]]:
    """(file offset of the header, [p_type, p_flags, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_align])"""
    phoff, = struct.unpack_from("<Q", b, 0x20)
    entsize, num = struct.unpack_from("<HH", b, 0x36)
    return [(phoff + i * entsize, list(struct.unpack_from("<IIQQQQQQ", b, phoff + i * entsize)))
            for i in range(num)]


def _set_phdr(b: bytearray, at: int, ph: list[int]) -> None:
    struct.pack_into("<IIQQQQQQ", b, at, *ph)


def _dyn(b: bytes) -> list[tuple[int, int, int]]:
    """(file offset, tag, value) of each dynamic entry."""
    ph = next(p for _, p in _phdrs(b) if p[0] == PT_DYNAMIC)
    out = []
    for off in range(ph[2], ph[2] + ph[5], 16):
        tag, val = struct.unpack_from("<QQ", b, off)
        out.append((off, tag, val))
        if tag == 0:
            break
    return out


def _vaddr_to_off(b: bytes, va: int) -> int:
    for _, p in _phdrs(b):
        if p[0] == PT_LOAD and p[3] <= va < p[3] + p[5]:
            return va - p[3] + p[2]
    raise KeyError(hex(va))


def _edit(path: Path, fn) -> Path:
    b = bytearray(path.read_bytes())
    fn(b)
    out = path.with_name("edited-" + path.name)
    out.write_bytes(bytes(b))
    return out


# --- F1: text relocations ------------------------------------------------------------------------------

TR_DATA = ('__attribute__((visibility("hidden"))) extern int a(int);\n'
           '__attribute__((visibility("hidden"))) extern int gv[2];\n'
           '__attribute__((visibility("hidden"))) void *const rtab[2] = {a, gv};\n')
TR_CODE = ('__attribute__((visibility("hidden"))) int a(int x) { return x + 1; }\n'
           '__attribute__((visibility("hidden"))) int gv[2];\n'
           '__attribute__((visibility("hidden"))) extern void *const rtab[2];\n'
           'long g0(void) { return (long)rtab[0]; }\n')


def _textrel_so(arch: str) -> Path:
    """rtab in .rodata (a -fno-pic object): RELATIVE text relocations, allowed by -z notext."""
    return _build([(TR_DATA, "-fno-pic"), (TR_CODE, "-fPIC")], ["-z", "notext"], TARGET[arch])


@SLOW
@pytest.mark.parametrize("arch", ["x86_64", "aarch64"])
def test_textrel_in_rodata_is_resolved(arch):
    """The file holds placeholders (zero) in rtab; the loader writes &a and &gv there."""
    im = binfmt.load(_textrel_so(arch))
    assert _known(im, im.symbols["rtab"], 16) == _q(im.symbols["a"]) + _q(im.symbols["gv"])
    _facts_are_mapped_read_only(im)


@SLOW
@pytest.mark.parametrize("arch", ["x86_64", "aarch64"])
def test_textrel_wrong_claim_is_not_proven(arch):
    """Was PROVEN: g0() == 0 (the file's placeholder), and the true answer got a COUNTEREXAMPLE."""
    im = binfmt.load(_textrel_so(arch))
    wrong = _pair(im, "g0", "long g0(void) { return 0; }\n", S(8, []), {}, []).prove()
    assert wrong.verdict != PROVEN, (wrong.verdict, wrong.reason)
    right = _pair(im, "g0", "extern int a(int);\nlong g0(void) { return (long)a; }\n", S(8, []), {}, ["a"]).prove()
    assert right.verdict == PROVEN, (right.verdict, right.reason)


def test_symbol_textrel_in_rodata_is_unknown():
    """R_X86_64_64 against an import in .rodata: no file byte says where ext_fn is."""
    data = "extern int ext_fn(int);\nvoid *const stab[2] = {ext_fn, 0};\n"
    im = binfmt.load(_build([(data, "-fno-pic"), ("long one(void) { return 1; }\n", "-fPIC")], ["-z", "notext"]))
    assert not _overlaps_rodata(im, im.symbols["stab"], 8)
    assert _known(im, im.symbols["stab"] + 8, 8) == _q(0)
    _facts_are_mapped_read_only(im)


TRTEXT = "__attribute__((visibility(\"%s\"))) int gv[2];\nlong g(void) { return (long)&gv[1]; }\n"


@SLOW
def test_relative_textrel_in_code_is_patched():
    """movabs rax, imm64 with R_X86_64_RELATIVE: the loader writes &gv[1] into the instruction."""
    im = binfmt.load(_build([(TRTEXT % "hidden", "-fno-pic -mcmodel=large")], ["-z", "notext"]))
    wrong = _pair(im, "g", "long g(void) { return 0; }\n", S(8, []), {}, []).prove()
    assert wrong.verdict != PROVEN, (wrong.verdict, wrong.reason)
    right = _pair(im, "g", "extern int gv[2];\nlong g(void) { return (long)&gv[1]; }\n", S(8, []), {},
                  ["gv"]).prove()
    assert right.verdict == PROVEN, (right.verdict, right.reason)


def test_symbol_textrel_in_code_is_refused():
    """R_X86_64_64 against a preemptible symbol in code: the instruction's bytes are unknown until load."""
    so = _build([(TRTEXT % "default", "-fno-pic -mcmodel=large")], ["-z", "notext"])
    with pytest.raises(ValueError, match="text relocation"):
        binfmt.load(so)


# --- F4: facts come from mapped, read-only segments ----------------------------------------------------

def _rodata_shdr(b: bytes) -> int:
    shoff, = struct.unpack_from("<Q", b, 0x28)
    shentsize, shnum, shstrndx = struct.unpack_from("<HHH", b, 0x3A)
    strtab, = struct.unpack_from("<Q", b, shoff + shstrndx * shentsize + 0x18)
    for i in range(shnum):
        h = shoff + i * shentsize
        name, = struct.unpack_from("<I", b, h)
        if bytes(b[strtab + name:]).split(b"\0")[0] == b".rodata":
            return h
    raise KeyError(".rodata")


def test_section_header_offset_is_not_trusted():
    """Was: .rodata's facts read at sh_offset (here: the ELF header) while the loader maps the real bytes."""
    so = _table_so()
    lied = _edit(so, lambda b: struct.pack_into("<Q", b, _rodata_shdr(b) + 0x18, 0))
    im = binfmt.load(lied)
    assert _known(im, im.symbols["nums"], 32) == b"".join(_q(v) for v in (0x1111, 0x2222, 0x3333, 0x4444))
    _facts_are_mapped_read_only(im)


def test_omagic_single_writable_segment_has_no_facts():
    """ld -N: one RWX segment. .rodata's section flags say read-only, but nothing protects it."""
    exe = _build([(TABLE, "-fPIC -fvisibility=hidden")], ["-N", "-z", "undefs", "-e", "f", "--no-pie"],
                 shared=False)
    im = binfmt.load(exe)
    assert not _overlaps_rodata(im, im.symbols["nums"], 32)
    _facts_are_mapped_read_only(im)


def test_page_shared_with_writable_segment_has_no_facts():
    """ld -n packs segments into one page: the loader maps the data segment's page (rw-) over .rodata."""
    src = "const long nums[4] = {1, 2, 3, 4};\nlong gw[2] = {1, 2};\nlong f(int i) { return nums[i] + gw[i]; }\n"
    im = binfmt.load(_build([(src, "-fno-pic")], ["-n", "-e", "f", "--no-pie"], shared=False))
    assert not _overlaps_rodata(im, im.symbols["nums"], 32)
    assert _seg(im, im.symbols["nums"]).writable
    _facts_are_mapped_read_only(im)


def test_overlapping_load_segments_are_refused():
    so = _table_so()

    def overlap(b):
        loads = [(at, p) for at, p in _phdrs(b) if p[0] == PT_LOAD]
        (at, p), first = loads[1], loads[0][1]
        p[3] = p[4] = first[3]
        _set_phdr(b, at, p)
    with pytest.raises(ValueError, match="overlap"):
        binfmt.load(_edit(so, overlap))


def test_big_endian_elf_is_refused():
    so = _build([(TABLE, "-fPIC")], [], "aarch64_be-linux-gnu")
    with pytest.raises(ValueError, match="little-endian"):
        binfmt.load(so)


# --- F2: page size --------------------------------------------------------------------------------------

def test_aarch64_relro_tail_is_neither_fact_nor_crash_range():
    """lld pads RELRO to 4 KiB: on a 16/64 KiB-page aarch64 kernel none of this small RELRO is protected."""
    im = binfmt.load(_table_so("aarch64"))
    t = im.symbols["T"]
    assert _seg(im, t).writable
    assert not _overlaps_rodata(im, t, 32)
    _facts_are_mapped_read_only(im)


def test_aarch64_relro_padded_to_64k_is_read_only():
    im = binfmt.load(_table_so("aarch64", P64K))
    t = im.symbols["T"]
    assert not _seg(im, t).writable
    assert _known(im, t, 32) == _q(3) + _q(im.symbols["a"]) + _q(5) + _q(im.symbols["b"])


def test_aarch64_page_size_bounded_by_layout():
    """Laid out for 16 KiB pages (address and offset agree modulo 16 KiB, not 64): a 64 KiB kernel can't map
    it as described, so RELRO padded to 16 KiB is read-only."""
    im = binfmt.load(_table_so("aarch64", ["-z", "common-page-size=16384", "-z", "max-page-size=16384"]))
    assert binfmt._elf_page(__import__("lief").parse(str(im.path)), im.arch) == 0x4000
    assert not _seg(im, im.symbols["T"]).writable
    assert _known(im, im.symbols["T"], 8) == _q(3)


def test_x86_64_relro_tail_is_read_only():
    """x86-64 pages are always 4 KiB."""
    im = binfmt.load(_table_so("x86_64"))
    assert not _seg(im, im.symbols["T"]).writable
    assert _known(im, im.symbols["T"], 8) == _q(3)


def test_store_into_aarch64_relro_tail_is_not_proven():
    """Was PROVEN by 'both crash': storing x and storing x + 1 into T[0].id. On a 16 KiB kernel the page is
    writable and the two leave different memory."""
    lib = ("struct E { long id; int (*fn)(int); };\nint a(int x) { return x + 1; }\n"
           "const struct E T[2] = {{3, a}, {5, a}};\n"
           "__attribute__((visibility(\"default\"))) int f(long x) { *(volatile long *)&T[0].id = x; return 0; }\n")
    im = binfmt.load(_build([(lib, "-fPIC -fvisibility=hidden")], [], TARGET["aarch64"]))
    rec = ("struct E { long id; int (*fn)(int); };\nextern const struct E T[2];\n"
           "int f(long x) { *(volatile long *)&T[0].id = x + 1; return 0; }\n")
    res = _pair(im, "f", rec, S(4, [8]), {}, ["T"]).prove()
    assert res.verdict != PROVEN, (res.verdict, res.reason)


# --- F3: relocation tables and types binfmt doesn't understand -------------------------------------------

def _retag(old: int, new: int):
    def fn(b):
        off = next(o for o, tag, _ in _dyn(b) if tag == old)
        struct.pack_into("<Q", b, off, new)
    return fn


def test_unknown_dynamic_tag_fails_closed():
    """An unknown tag may name a relocation table binfmt can't read (DT_AARCH64_AUTH_RELR here): RELRO bytes
    are then unknown, but stay a crash range. .rodata (no text relocations) keeps its facts."""
    im = binfmt.load(_edit(_table_so(), _retag(0x6FFFFFF9, 0x70000012)))    # DT_RELACOUNT -> AUTH_RELR
    t = im.symbols["T"]
    assert not _overlaps_rodata(im, t, 32)
    assert not _seg(im, t).writable
    assert _known(im, im.symbols["nums"], 8) == _q(0x1111)


def test_unknown_dynamic_tag_with_textrel_is_refused():
    so = _edit(_textrel_so("x86_64"), _retag(0x6FFFFFF9, 0x70000012))
    with pytest.raises(ValueError, match="relocation"):
        binfmt.load(so)


def test_unknown_relocation_type_fails_closed():
    def retype(b):
        dyn = {tag: val for _, tag, val in _dyn(b)}
        off = _vaddr_to_off(b, dyn[7])                       # first Elf64_Rela of DT_RELA
        struct.pack_into("<I", b, off + 8, 38)               # r_info type: R_X86_64_RELATIVE64 (x32 only)
    im = binfmt.load(_edit(_table_so(), retype))
    assert not _overlaps_rodata(im, im.symbols["T"], 32)
    assert not _seg(im, im.symbols["T"]).writable


@pytest.mark.skipif(clang_major() < 19, reason="clang < 19 builds no PAuth-ABI signed relative relocations")
def test_auth_relr_slots_are_not_facts():
    """PAuth ABI: DT_AARCH64_AUTH_RELR slots hold addend + signing schema in the file, a signed pointer at
    run time. LIEF doesn't decode the table."""
    src = "int a(int x) { return x + 1; }\nint (*const fp[3])(int) = {a, a, a};\nlong g(void) { return (long)fp[1]; }\n"
    try:
        so = _build([(src, "-fPIC -fvisibility=hidden")], ["-z", "pack-relative-relocs", *P64K],
                    "aarch64-linux-pauthtest")
    except build.BuildError as e:
        pytest.skip(f"no PAuth ABI toolchain: {e.msg}")
    im = binfmt.load(so)
    assert not _overlaps_rodata(im, im.symbols["fp"], 24)
    _facts_are_mapped_read_only(im)


def test_tlsdesc_slot_is_16_bytes():
    """R_AARCH64_TLSDESC fills two words (resolver, argument); the second was stated as a fact."""
    src = "__thread int tv = 7;\nint *tvaddr(void) { return &tv; }\n"
    so = _build([(src, "-fPIC")], ["-z", "now", *P64K], TARGET["aarch64"])
    im = binfmt.load(so)
    slots = [a for a, t in _readelf_relocs(so) if t == "R_AARCH64_TLSDESC"]
    assert slots
    for a in slots:
        assert not _seg(im, a).writable
        assert not _overlaps_rodata(im, a, 16)


# --- relocation table encodings (decoded by binfmt itself, checked against llvm-readelf) --------------------

BIG = ("".join(f"int f{i}(int x) {{ return x + {i}; }}\n" for i in range(40))
       + "extern int ext_data[4];\nextern int imp(int);\n"
       + "struct R { long k; void *p; };\n"
       + "const struct R big[40] = {" + ", ".join(f"{{{i}, f{i}}}" for i in range(40)) + "};\n"
       + "void *const mixed[6] = {ext_data, &ext_data[2], imp, f1, 0, (char *)big + 3};\n")

ENCODINGS = [("x86_64", []), ("x86_64", ["-z", "rel"]), ("x86_64", ["-z", "pack-relative-relocs"]),
             ("x86_64", ["--pack-dyn-relocs=android"]), ("x86_64", ["--pack-dyn-relocs=android+relr"]),
             ("x86_64", ["-z", "now"]), ("aarch64", P64K), ("aarch64", [*P64K, "--pack-dyn-relocs=android"]),
             ("aarch64", [*P64K, "-z", "pack-relative-relocs"]), ("aarch64", [*P64K, "--apply-dynamic-relocs"])]


def _readelf_relocs(path: Path) -> set[tuple[int, str]]:
    out = build._run([build.tool("llvm-readelf"), "-rW", str(path)], "readelf", workdir=path.parent)
    rs = set()
    for line in out.splitlines():
        p = line.split()
        if len(p) >= 3 and re.fullmatch(r"[0-9a-f]{8,16}", p[0]) and p[2].startswith("R_"):
            rs.add((int(p[0], 16), p[2]))
        elif p and line[0] == " " and re.fullmatch(r"[0-9a-f]{16}", p[0]):     # RELR: one address per line
            rs.add((int(p[0], 16), "RELR"))
        elif len(p) >= 3 and p[0].endswith(":") and re.fullmatch(r"[0-9a-f]{16}", p[2]):
            rs.add((int(p[2], 16), "RELR"))
    return rs


@pytest.mark.parametrize("arch,flags", ENCODINGS, ids=[f"{a}{''.join(f)}" for a, f in ENCODINGS])
def test_relocation_encodings(arch, flags):
    so = _build([(BIG, "-fPIC -fvisibility=hidden")], flags, TARGET[arch])
    im = binfmt.load(so)
    _facts_are_mapped_read_only(im)
    big = im.symbols["big"]
    # every RELATIVE slot resolved at its link address, every constant kept
    want = b"".join(_q(i) + _q(im.symbols[f"f{i}"]) for i in range(40))
    assert _known(im, big, 40 * 16) == want
    mixed = im.symbols["mixed"]
    for k in range(3):                                      # imports: unknown
        assert not _overlaps_rodata(im, mixed + 8 * k, 8)
    assert _known(im, mixed + 24, 24) == _q(im.symbols["f1"]) + _q(0) + _q(big + 3)
    # binfmt's own decoding finds every slot llvm-readelf lists
    slots = {a for a, _ in _readelf_relocs(so)}
    relocs, problems, _, _ = _decode(so)
    assert not problems, problems
    mine = {r[0] for r in relocs}
    assert slots == mine, (sorted(slots - mine)[:5], sorted(mine - slots)[:5])


def _decode(path: Path):
    """binfmt's own decoding of the dynamic relocation tables."""
    import lief
    b = lief.parse(str(path))
    return binfmt._elf_dynamic_relocations(b, binfmt._arch_of(b), binfmt._reader(binfmt._elf_loads(path, b)))


# --- F6: more than one PT_GNU_RELRO -------------------------------------------------------------------------

def _second_relro(lo_delta: int, size: int | None):
    """Turn PT_GNU_STACK (after PT_GNU_RELRO in lld's order) into a second PT_GNU_RELRO."""
    def fn(b):
        relro = next(p for _, p in _phdrs(b) if p[0] == PT_GNU_RELRO)
        at, st = next((at, p) for at, p in _phdrs(b) if p[0] == PT_GNU_STACK)
        new = list(relro)
        new[3] = new[4] = relro[3] + lo_delta
        new[2] = relro[2] + lo_delta
        if size is not None:
            new[5] = new[6] = size
        _set_phdr(b, at, new)
    return fn


def test_last_relro_is_the_one_glibc_protects():
    """glibc and musl keep only the last PT_GNU_RELRO; here it covers 8 bytes, so nothing is protected."""
    im = binfmt.load(_edit(_table_so(), _second_relro(0, 8)))
    assert _seg(im, im.symbols["T"]).writable
    assert not _overlaps_rodata(im, im.symbols["T"], 32)


def test_two_identical_relro_segments():
    im = binfmt.load(_edit(_table_so(), _second_relro(0, None)))
    assert not _seg(im, im.symbols["T"]).writable
    assert _known(im, im.symbols["T"], 8) == _q(3)


# --- F7: Mach-O high8-tagged rebases -------------------------------------------------------------------------

def test_macho_high8_rebase_is_resolved():
    if sys.platform != "darwin" or not build.macos_sdk():
        pytest.skip("Mach-O test builds need macOS (the SDK from xcrun)")
    im = original("int gv[4] = {1, 2, 3, 4};\nchar *const tagged = (char *)gv + (0x5aUL << 56);\n"
                  "long f(void) { return (long)tagged; }\n", "aarch64-macho")
    assert _known(im, im.symbols["tagged"], 8) == _q((0x5A << 56) | im.symbols["gv"])


# --- F5: addresses written as plain numbers (the link-address assumption) ----------------------------------

def test_address_literals_flag_link_addresses_elf():
    """Recovered C that returns an original address as a number is PROVEN at the link address, but wrong under
    a load slide. binfmt flags such literals so a proof can say it depends on the link address."""
    im = binfmt.load(_table_so())
    t, a = im.symbols["T"], im.symbols["a"]
    src = (f"long f(void) {{ return {t + 8:#x}; }}  /* {a:#x} in a comment */\n"
           f"long g(void) {{ return {a}UL; }}\nconst char *s = \"{t:#x}\";\n"
           "long h(int i) { return i * 3 + 100 + 0xdeadbeefcafe; }\n")
    hits = binfmt.address_literals(src, im)
    assert [v for _, v, _ in hits] == [t + 8, a], hits


def test_address_literals_flag_link_addresses_macho():
    if sys.platform != "darwin" or not build.macos_sdk():
        pytest.skip("Mach-O test builds need macOS (the SDK from xcrun)")
    im = original("int gv[4];\nint a(int x) { return x + 1; }\nlong h(void) { return (long)&gv[1]; }\n",
                  "aarch64-macho")
    hits = binfmt.address_literals(f"long f(void) {{ return {im.symbols['a']:#x}; }}\n"
                                   f"long h(void) {{ return {im.symbols['gv'] + 4:#x}; }}\n"
                                   "int k(int x) { return x + 4 + 0x10; }\n", im)
    assert [v for _, v, _ in hits] == [im.symbols["a"], im.symbols["gv"] + 4], hits
