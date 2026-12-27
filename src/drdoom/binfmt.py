"""Load ELF / Mach-O binaries into a flat Image: mapped bytes, read-only data ranges, function symbols."""

from __future__ import annotations

import bisect
import re
import struct
from dataclasses import dataclass, field
from pathlib import Path

import lief

from drdoom.arch import AARCH64, X86_64, Arch

# Limits on what a (possibly hostile) binary can make drdoom allocate (security review F5). Segments are
# held as bytes, so zero fill (.bss, p_memsz > p_filesz) is materialized: a 1 KB file could ask for TiB.
MAX_FILE_BYTES = 512 << 20            # the binary file itself
MAX_ZERO_FILL = 256 << 20             # memory a segment declares beyond the bytes it has in the file
MAX_MAPPED = 1 << 30                  # all loaded segments together


def _mib(n: int) -> str:
    return f"{n / (1 << 20):,.0f} MiB"


def _segment_bytes(path: Path, addr: int, content, virtual_size: int, total: list[int]) -> bytes:
    """A segment's bytes, zero-filled to its memory size, after checking the size limits."""
    filesz = len(content)
    size = max(virtual_size, filesz)
    if size - filesz > MAX_ZERO_FILL:
        raise ValueError(f"{path.name}: the segment at {addr:#x} declares {_mib(size)} of memory but only "
                         f"{_mib(filesz)} is in the file; drdoom zero-fills at most {_mib(MAX_ZERO_FILL)} per "
                         "segment. The file is corrupt or built to exhaust memory.")
    total[0] += size
    if total[0] > MAX_MAPPED:
        raise ValueError(f"{path.name}: its segments need more than {_mib(MAX_MAPPED)} of memory together, "
                         "more than drdoom loads.")
    return bytes(content).ljust(size, b"\0")


@dataclass
class Segment:
    addr: int
    data: bytes
    writable: bool        # writable while the code runs: after the loader's fixups and its re-protection
    executable: bool


@dataclass
class Function:
    name: str
    addr: int
    size: int


@dataclass
class Image:
    path: Path
    arch: Arch
    segments: list[Segment]
    rodata: list[tuple[int, bytes]]          # read-only, non-code bytes (jump tables, constants, strings)
    functions: dict[str, Function] = field(default_factory=dict)
    symbols: dict[str, int] = field(default_factory=dict)   # every named symbol (functions and data)
    fmt: str = "elf"                         # container format: "elf" or "macho"
    # The loader maps the image only at its link address (an ELF ET_EXEC, a Mach-O executable without
    # MH_PIE): there a symbol's address and the same number are equal on every run.
    fixed: bool = False
    # [(address, size)] of code bytes the loader rewrites with an address that moves with the image (text
    # relocations, written here at the link address): an absolute operand there is not a plain number.
    moving: tuple[tuple[int, int], ...] = ()
    # Every 8-byte slot the loader rewrites with an address that moves with the image (ELF RELATIVE, Mach-O
    # rebases), code or data, written here at the link address: a word there is a pointer, not a number.
    relocated: frozenset[int] = frozenset()
    # [lo, hi) of the sections that hold the program's own data (constants, strings, tables, variables), not
    # the loader's tables (.dynsym, .rela.dyn, .hash, .dynamic, notes, unwind tables, the GOT), whose words
    # include every exported symbol's address as a number. Read from the section headers.
    program_data: tuple[tuple[int, int], ...] = ()
    # Addresses known to be function entries, where `functions` holds more (Mach-O: every symbol in __text cuts
    # a function, a local label inside hand-written code too). None: every entry of `functions` is one (ELF,
    # where a function symbol has STT_FUNC and a size).
    entries: frozenset[int] | None = None

    def holds_plain(self, value: int, width: int) -> bool:
        """Whether the original's read-only program data holds `value` as a plain number: a `width`-byte word
        (4 or 8) at an address aligned to its width, inside program_data, and in no slot the loader relocates.
        A search of the bytes, per value asked (callers ask only about a few)."""
        if not 0 <= value < 1 << (8 * width):
            return False
        needle = value.to_bytes(width, "little")
        for addr, data in self.rodata:
            i = data.find(needle)
            while i >= 0:
                a = addr + i
                if a % width == 0 and self._in_program_data(a, width) and not self._relocated_at(a, width):
                    return True
                i = data.find(needle, i + 1)
        return False

    def _in_program_data(self, a: int, n: int) -> bool:
        i = bisect.bisect_right(self.program_data, (a, float("inf"))) - 1
        return i >= 0 and self.program_data[i][0] <= a and a + n <= self.program_data[i][1]

    def _relocated_at(self, a: int, n: int) -> bool:
        return any(s in self.relocated for s in range(a - 7, a + n))

    def read(self, addr: int, n: int) -> bytes:
        for s in self.segments:
            if s.addr <= addr and addr + n <= s.addr + len(s.data):
                off = addr - s.addr
                return s.data[off:off + n]
        raise KeyError(f"{addr:#x}+{n} not mapped in {self.path.name}")

    def ranges(self) -> list[tuple[int, int]]:
        return [(s.addr, s.addr + len(s.data)) for s in self.segments if s.data]

    def function_bytes(self, name: str) -> tuple[int, bytes]:
        f = self.functions[name]
        return f.addr, self.read(f.addr, f.size)

    def function_at(self, addr: int) -> Function | None:
        for f in self.functions.values():
            if f.addr == addr:
                return f
        return None


def _arch_of(binary: lief.Binary) -> Arch:
    if isinstance(binary, lief.ELF.Binary):
        m = binary.header.machine_type
        if m == lief.ELF.ARCH.AARCH64:
            return AARCH64
        if m == lief.ELF.ARCH.X86_64:
            return X86_64
    elif isinstance(binary, lief.MachO.Binary):
        c = binary.header.cpu_type
        if c == lief.MachO.Header.CPU_TYPE.ARM64:
            return AARCH64
        if c == lief.MachO.Header.CPU_TYPE.X86_64:
            return X86_64
    raise ValueError(f"unsupported binary architecture: {binary.header}")


def load(path: str | Path) -> Image:
    path = Path(path)
    size = path.stat().st_size
    if size > MAX_FILE_BYTES:
        raise ValueError(f"{path.name} is {_mib(size)}, larger than the {_mib(MAX_FILE_BYTES)} drdoom loads")
    binary = lief.parse(str(path))
    if binary is None:
        raise ValueError(f"not an ELF or Mach-O binary: {path}")
    if isinstance(binary, lief.MachO.FatBinary):
        binary = binary.at(0)
    arch = _arch_of(binary)
    if isinstance(binary, lief.ELF.Binary):
        return _load_elf(path, binary, arch)
    return _load_macho(path, binary, arch)


# The page sizes a kernel for the architecture may run with: aarch64 Linux kernels are built with 4, 16 or
# 64 KiB pages (Asahi and Fedora on Apple silicon: 16; some RHEL and Grace kernels: 64).
PAGE_SIZES = {"x86_64": (0x1000,), "aarch64": (0x1000, 0x4000, 0x10000)}


def _align_down(v: int, p: int) -> int:
    return v & ~(p - 1)


def _align_up(v: int, p: int) -> int:
    return (v + p - 1) & ~(p - 1)


def _merge(iv) -> list[tuple[int, int]]:
    out: list[list[int]] = []
    for lo, hi in sorted((lo, hi) for lo, hi in iv if hi > lo):
        if out and lo <= out[-1][1]:
            out[-1][1] = max(out[-1][1], hi)
        else:
            out.append([lo, hi])
    return [(lo, hi) for lo, hi in out]


class _Holes:
    """[lo, hi) ranges whose loaded bytes are unknown: cut out of read-only data."""

    def __init__(self, iv=()):
        self.iv = _merge(iv)
        self.his = [hi for _, hi in self.iv]

    def overlaps(self, lo: int, hi: int) -> bool:
        i = bisect.bisect_right(self.his, lo)
        return i < len(self.iv) and self.iv[i][0] < hi

    def cut(self, addr: int, data: bytes) -> list[tuple[int, bytes]]:
        """`data` (at `addr`) minus the holes: the runs of known bytes."""
        end = addr + len(data)
        runs, pos = [], addr
        for lo, hi in self.iv[bisect.bisect_right(self.his, addr):]:
            if lo >= end:
                break
            if lo > pos:
                runs.append((pos, data[pos - addr:lo - addr]))
            pos = max(pos, hi)
        if pos < end:
            runs.append((pos, data[pos - addr:]))
        return runs


def _patch(segs: list[Segment], values: dict[int, int]) -> None:
    """Write the loader's resolved 8-byte pointer values into the segments' bytes."""
    for s in segs:
        hits = [(a, v) for a, v in values.items() if s.addr <= a and a + 8 <= s.addr + len(s.data)]
        if hits:
            buf = bytearray(s.data)
            for a, v in hits:
                buf[a - s.addr:a - s.addr + 8] = v.to_bytes(8, "little")
            s.data = bytes(buf)


# --- ELF ---------------------------------------------------------------------------------------------------
#
# What a fact may come from: the bytes the loader maps (PT_LOAD, by address; section headers only say which
# parts are data) in memory that is read-only when the code runs, after every dynamic relocation has been
# applied. A relocation binfmt resolves exactly (RELATIVE: the image at its link address) is written into
# the bytes; every other relocated slot is unknown. The relocation tables are decoded here from the dynamic
# section, as the loader reads them, and anything binfmt doesn't understand (a dynamic tag, a relocation
# type, a malformed table) fails closed.

def _elf_page(b: lief.ELF.Binary, arch: Arch) -> int:
    """The largest page size the binary can run with: a loader maps whole pages, so a segment is mapped as
    its program header describes only when its address and file offset agree modulo the page size (glibc
    also refuses p_align below its page size). drdoom assumes the binary is loaded as described; bytes whose
    protection depends on the page size are treated as for the largest one (RELRO's end rounded down
    furthest, pages shared with writable segments widest)."""
    loads = [s for s in b.segments if s.type == lief.ELF.Segment.TYPE.LOAD]
    sizes = PAGE_SIZES[arch.name]
    return max([p for p in sizes if all((s.virtual_address - s.file_offset) % p == 0 for s in loads)],
               default=sizes[0])


def _elf_loader(b: lief.ELF.Binary) -> str | None:
    """Who applies the relocations and re-protects RELRO: "ld.so" (an executable with PT_INTERP, or a
    shared library), "self" (a static PIE: DF_1_PIE without PT_INTERP, it relocates itself) or None (a
    static executable: nobody relocates it)."""
    types = {s.type for s in b.segments}
    if lief.ELF.Segment.TYPE.INTERP in types:
        return "ld.so"
    if b.header.file_type == lief.ELF.Header.FILE_TYPE.DYN and lief.ELF.Segment.TYPE.DYNAMIC in types:
        flags1 = b.get(lief.ELF.DynamicEntry.TAG.FLAGS_1)
        return "self" if flags1 is not None and flags1.has(lief.ELF.DynamicEntryFlags.FLAG.PIE) else "ld.so"
    return None


def _elf_relro(b: lief.ELF.Binary, page: int) -> tuple[int, int] | None:
    """The [lo, hi) range that is read-only on every system once the dynamic loader has relocated, if any.

    glibc's and musl's ld.so re-protect the (last) PT_GNU_RELRO of the executable they start and of every
    library they load, as [align_down(lo, P), align_down(end, P)) for the run-time page size P. P is not in
    the file: hi rounds the end down to `page`, the largest one the binary can run with (`_elf_page`), so
    the tail of a RELRO padded only to 4 KiB (lld's default) in an aarch64 binary laid out for 64 KiB pages
    (lld's and GNU ld's default) is writable to drdoom. bionic protects
    every PT_GNU_RELRO and rounds the end up instead; that extra part stays writable to drdoom too (a store
    into memory that may be writable must never count as a certain crash). A static executable has no
    loader: glibc's static startup re-protects RELRO, musl's and a bare `_start` don't, so it stays writable,
    and so does a static PIE (it relocates itself)."""
    relro = [s for s in b.segments if s.type == lief.ELF.Segment.TYPE.GNU_RELRO]
    if not relro or _elf_loader(b) != "ld.so":
        return None
    lo = relro[-1].virtual_address
    hi = _align_down(lo + relro[-1].virtual_size, page)
    return (lo, hi) if hi > lo else None


def _elf_loads(path: Path, b: lief.ELF.Binary) -> list[Segment]:
    """The PT_LOAD segments as the file declares them (before RELRO and relocations)."""
    segs, total = [], [0]
    for s in b.segments:
        if s.type != lief.ELF.Segment.TYPE.LOAD:
            continue
        data = _segment_bytes(path, s.virtual_address, s.content, s.virtual_size, total)
        segs.append(Segment(s.virtual_address, data, bool(s.flags & lief.ELF.Segment.FLAGS.W),
                            bool(s.flags & lief.ELF.Segment.FLAGS.X)))
    spans = sorted((s.addr, s.addr + len(s.data)) for s in segs if s.data)
    for (_, z0), (a1, _) in zip(spans, spans[1:]):
        if a1 < z0:
            raise ValueError(f"{path.name}: its PT_LOAD segments overlap at {a1:#x}, so which bytes are mapped "
                             "there depends on the loader. The file is corrupt or crafted; drdoom refuses it.")
    return segs


def _reader(segs: list[Segment]):
    def read(addr: int, n: int) -> bytes:
        for s in segs:
            if s.addr <= addr and addr + n <= s.addr + len(s.data):
                return s.data[addr - s.addr:addr - s.addr + n]
        raise KeyError(f"{addr:#x}+{n} not mapped")
    return read


DT_NULL, DT_PLTRELSZ, DT_RELA, DT_RELASZ, DT_RELAENT = 0, 2, 7, 8, 9
DT_SYMTAB, DT_SYMENT, DT_REL, DT_RELSZ, DT_RELENT, DT_PLTREL = 6, 11, 17, 18, 19, 20
DT_TEXTREL, DT_JMPREL, DT_FLAGS, DT_RELRSZ, DT_RELR, DT_RELRENT = 22, 23, 30, 35, 36, 37
DT_ANDROID_REL, DT_ANDROID_RELSZ, DT_ANDROID_RELA, DT_ANDROID_RELASZ = 0x6000000F, 0x60000010, 0x60000011, 0x60000012
DT_ANDROID_RELR, DT_ANDROID_RELRSZ, DT_ANDROID_RELRENT = 0x6FFFE000, 0x6FFFE001, 0x6FFFE003
DF_TEXTREL = 0x4

# Dynamic tags whose meaning binfmt knows: the relocation tables it decodes, and tags that add no relocation
# (hashes, versions, flags, ...). Any other tag may name a table binfmt can't read (DT_AARCH64_AUTH_RELR,
# prelink's DT_GNU_CONFLICT, ...) or change what the loader writes (DT_AARCH64_MEMTAG_GLOBALS tags
# pointers), so it fails closed.
_DT_KNOWN = set(range(0, 38)) | {
    0x6FFFFEF5, 0x6FFFFEF6, 0x6FFFFEF7,                 # GNU_HASH, TLSDESC_PLT, TLSDESC_GOT
    0x6FFFFFF0, 0x6FFFFFF9, 0x6FFFFFFA, 0x6FFFFFFB,     # VERSYM, RELACOUNT, RELCOUNT, FLAGS_1
    0x6FFFFFFC, 0x6FFFFFFD, 0x6FFFFFFE, 0x6FFFFFFF,     # VERDEF, VERDEFNUM, VERNEED, VERNEEDNUM
    0x6FFFFDF4, 0x6FFFFDF5, 0x6FFFFDF8, 0x6FFFFDFC,     # GNU_FLAGS_1, GNU_PRELINKED, CHECKSUM, FEATURE_1
    0x6FFFFDFD, 0x6FFFFDFE, 0x6FFFFDFF, 0x6FFFFEFF,     # POSFLAG_1, SYMINSZ, SYMINENT, SYMINFO
    0x6FFFFEFA, 0x6FFFFEFB, 0x6FFFFEFC,                 # CONFIG, AUDIT, DEPAUDIT
    0x7FFFFFFD, 0x7FFFFFFF,                             # AUXILIARY, FILTER
    DT_ANDROID_REL, DT_ANDROID_RELSZ, DT_ANDROID_RELA, DT_ANDROID_RELASZ,
    DT_ANDROID_RELR, DT_ANDROID_RELRSZ, DT_ANDROID_RELRENT,
}
_DT_KNOWN_ARCH = {
    "x86_64": {0x70000000, 0x70000001, 0x70000003},     # X86_64_PLT, PLTSZ, PLTENT (IBT PLT)
    # AARCH64_BTI_PLT, PAC_PLT, VARIANT_PCS, MEMTAG_MODE, MEMTAG_HEAP, MEMTAG_STACK
    "aarch64": {0x70000001, 0x70000003, 0x70000005, 0x70000009, 0x7000000B, 0x7000000C},
}
_DT_RELOC = {DT_PLTRELSZ, DT_RELA, DT_RELASZ, DT_RELAENT, DT_REL, DT_RELSZ, DT_RELENT, DT_PLTREL, DT_JMPREL,
             DT_RELRSZ, DT_RELR, DT_RELRENT, DT_ANDROID_REL, DT_ANDROID_RELSZ, DT_ANDROID_RELA,
             DT_ANDROID_RELASZ, DT_ANDROID_RELR, DT_ANDROID_RELRSZ, DT_ANDROID_RELRENT, DT_SYMTAB, DT_SYMENT}

# Relocation types binfmt understands, per architecture: (no-op types, RELATIVE, COPY, {type: bytes written})
# for the types whose loaded value is unknown (symbol addresses, TLS, IRELATIVE, PAuth-signed pointers).
_RELOC_TYPES = {
    "x86_64": ({0}, 8, 5, {1: 8, 2: 4, 6: 8, 7: 8, 10: 4, 11: 4, 12: 2, 13: 2, 14: 1, 15: 1, 16: 8, 17: 8,
                           18: 8, 24: 8, 32: 4, 33: 8, 36: 16, 37: 8}),
    "aarch64": ({0, 256}, 1027, 1024, {257: 8, 258: 4, 259: 2, 260: 8, 261: 4, 262: 2, 1025: 8, 1026: 8,
                                       1028: 8, 1029: 8, 1030: 8, 1031: 16, 1032: 8, 0x244: 8, 0x411: 8}),
}
MAX_RELOCS = 1 << 22          # more than any real library has; beyond it binfmt fails closed


class _Incomplete(Exception):
    """A relocation table binfmt can't decode: which bytes the loader writes is not known."""


def _sleb_reader(raw: bytes, pos: int):
    def sleb() -> int:
        nonlocal pos
        result = shift = 0
        while True:
            if pos >= len(raw) or shift > 70:
                raise _Incomplete("truncated APS2 table")
            byte = raw[pos]
            pos += 1
            result |= (byte & 0x7F) << shift
            shift += 7
            if not byte & 0x80:
                return result - (1 << shift) if byte & 0x40 else result
    return sleb


def _aps2(raw: bytes, rela: bool) -> list[tuple[int, int, int | None, int]]:
    """Android's packed relocations (DT_ANDROID_REL/RELA), decoded as bionic's packed_reloc_iterator does."""
    if raw[:4] != b"APS2":
        raise _Incomplete("DT_ANDROID_REL(A) table without the APS2 magic")
    sleb = _sleb_reader(raw, 4)
    n, off = sleb(), sleb()
    if not 0 <= n <= MAX_RELOCS:
        raise _Incomplete("APS2 relocation count out of range")
    out, info, addend = [], 0, 0
    while len(out) < n:
        size, flags = sleb(), sleb()
        if size <= 0 or len(out) + size > n or flags & ~0xF:
            raise _Incomplete("malformed APS2 group")
        by_info, by_delta, by_addend, has_addend = flags & 1, flags & 2, flags & 4, flags & 8
        if has_addend and not rela:
            raise _Incomplete("APS2 addend in a REL table")
        delta = sleb() if by_delta else 0
        if by_info:
            info = sleb()
        if has_addend and by_addend:
            addend += sleb()
        elif not has_addend:
            addend = 0
        for _ in range(size):
            off += delta if by_delta else sleb()
            if not by_info:
                info = sleb()
            if has_addend and not by_addend:
                addend += sleb()
            out.append((off % 2**64, info & 0xFFFFFFFF, addend % 2**64 if rela else None, (info >> 32) & 0xFFFFFFFF))
    return out


def _relr(raw: bytes, relative: int) -> list[tuple[int, int, int | None, int]]:
    """RELR: an address, then bitmaps of the 63 slots after it; every slot is RELATIVE with the addend in place."""
    out, where = [], 0
    for (e,) in struct.iter_unpack("<Q", raw):
        if not e & 1:
            out.append((e, relative, None, 0))
            where = e + 8
        else:
            bits, i = e >> 1, 0
            while bits:
                if bits & 1:
                    out.append((where + 8 * i, relative, None, 0))
                bits >>= 1
                i += 1
            where += 63 * 8
        if len(out) > MAX_RELOCS:
            raise _Incomplete("too many RELR relocations")
    return out


def _elf_dynamic(b: lief.ELF.Binary, read) -> list[tuple[int, int]]:
    """The dynamic section's (tag, value) entries, read from the mapped bytes at PT_DYNAMIC as the loader
    does."""
    dyn = [s for s in b.segments if s.type == lief.ELF.Segment.TYPE.DYNAMIC]
    if not dyn:
        return []
    if len(dyn) > 1:
        raise _Incomplete("more than one PT_DYNAMIC")
    try:
        raw = read(dyn[0].virtual_address, dyn[0].physical_size)
    except KeyError:
        raise _Incomplete("PT_DYNAMIC is not in a loaded segment") from None
    entries = []
    for tag, val in struct.iter_unpack("<QQ", raw[:len(raw) & ~15]):
        if tag == DT_NULL:
            return entries
        entries.append((tag, val))
    raise _Incomplete("the dynamic section has no DT_NULL")


def _elf_dynamic_relocations(b: lief.ELF.Binary, arch: Arch, read) \
        -> tuple[list, list[str], bool, dict[int, int]]:
    """Every dynamic relocation the loader applies: ([(slot, type, addend or None if in place, symbol)],
    reasons the list may be incomplete, whether the file asks for text relocations, the dynamic tags)."""
    try:
        dyn = _elf_dynamic(b, read)
    except _Incomplete as e:
        return [], [str(e)], True, {}      # can't even tell whether code is relocated
    tags: dict[int, int] = {}
    problems = []
    for tag, val in dyn:
        if tag not in _DT_KNOWN and tag not in _DT_KNOWN_ARCH[arch.name]:
            problems.append(f"unknown dynamic tag {tag:#x}")
        if tag in _DT_RELOC and tags.get(tag, val) != val:
            problems.append(f"dynamic tag {tag:#x} given twice")
        tags[tag] = val
    textrel = DT_TEXTREL in tags or bool(tags.get(DT_FLAGS, 0) & DF_TEXTREL)
    relative = _RELOC_TYPES[arch.name][1]
    relocs: list = []

    def table(addr_tag: int, size_tag: int, ent: int | None = None, ent_tag: int | None = None) -> bytes | None:
        if addr_tag not in tags:
            return None
        if size_tag not in tags:
            raise _Incomplete(f"dynamic tag {addr_tag:#x} without its size")
        size = tags[size_tag]
        if ent is not None and (tags.get(ent_tag, ent) != ent or size % ent):
            raise _Incomplete(f"relocation table {addr_tag:#x} with an unexpected entry size")
        if ent is not None and size // ent > MAX_RELOCS:
            raise _Incomplete("too many relocations")
        try:
            return read(tags[addr_tag], size)
        except KeyError:
            raise _Incomplete(f"relocation table {addr_tag:#x} is not in a loaded segment") from None

    def rela(raw: bytes) -> list:
        return [(o, i & 0xFFFFFFFF, a % 2**64, i >> 32) for o, i, a in struct.iter_unpack("<QQq", raw)]

    def rel(raw: bytes) -> list:
        return [(o, i & 0xFFFFFFFF, None, i >> 32) for o, i in struct.iter_unpack("<QQ", raw)]

    try:
        if (raw := table(DT_RELA, DT_RELASZ, 24, DT_RELAENT)) is not None:
            relocs += rela(raw)
        if (raw := table(DT_REL, DT_RELSZ, 16, DT_RELENT)) is not None:
            relocs += rel(raw)
        if DT_JMPREL in tags:
            kind = tags.get(DT_PLTREL)
            if kind not in (DT_RELA, DT_REL):
                raise _Incomplete("DT_JMPREL without a valid DT_PLTREL")
            raw = table(DT_JMPREL, DT_PLTRELSZ, 24 if kind == DT_RELA else 16)
            relocs += rela(raw) if kind == DT_RELA else rel(raw)
        for a, s, e in ((DT_RELR, DT_RELRSZ, DT_RELRENT), (DT_ANDROID_RELR, DT_ANDROID_RELRSZ, DT_ANDROID_RELRENT)):
            if (raw := table(a, s, 8, e)) is not None:
                relocs += _relr(raw, relative)
        if (raw := table(DT_ANDROID_RELA, DT_ANDROID_RELASZ)) is not None:
            relocs += _aps2(raw, True)
        if (raw := table(DT_ANDROID_REL, DT_ANDROID_RELSZ)) is not None:
            relocs += _aps2(raw, False)
    except _Incomplete as e:
        problems.append(str(e))
    if len(relocs) > MAX_RELOCS:
        problems.append("too many relocations")
        relocs = []
    return relocs, problems, textrel, tags


def _elf_fixups(arch: Arch, relocs: list, tags: dict[int, int], read, applied: bool) \
        -> tuple[dict[int, int], list[tuple[int, int, str]], list[str]]:
    """({slot: value} for the relocations resolved at the link address, [(lo, hi, type)] ranges whose loaded
    value is unknown, problems). RELATIVE resolves to its addend (the image at its link address, as
    everything else drdoom does assumes; REL, RELR and APS2-REL keep the addend in place, so the file bytes
    are already right) when something applies the relocations at all."""
    nop, relative, copy, widths = _RELOC_TYPES[arch.name]
    resolved, unknown, problems = {}, [], []
    for slot, typ, addend, sym in relocs:
        if typ in nop:
            continue
        if typ == relative and applied:
            if addend is not None:
                resolved[slot] = addend
            continue
        if typ == relative or typ in widths:
            unknown.append((slot, slot + (8 if typ == relative else widths[typ]), f"type {typ}"))
        elif typ == copy:
            try:
                # glibc copies at most the executable's own symbol size (st_size, 16 bytes into Elf64_Sym)
                size = int.from_bytes(read(tags[DT_SYMTAB] + tags.get(DT_SYMENT, 24) * sym + 16, 8), "little")
            except KeyError:
                problems.append("a COPY relocation whose symbol size can't be read")
                size = 16
            unknown.append((slot, slot + size, "COPY"))
        else:
            if len(problems) < 8:
                problems.append(f"relocation type {typ} at {slot:#x}")
            unknown.append((slot, slot + 16, f"type {typ}"))
    return resolved, unknown, problems


def _unshare_pages(segs: list[Segment], page: int) -> list[Segment]:
    """Read-only data on a page that a writable segment also maps is writable: the loader maps whole pages,
    so a later mapping of the writable segment's page replaces the read-only bytes (and their protection).
    Linkers don't do this (they start every segment on a fresh page) except for -n / -N links."""
    wpages = _Holes((_align_down(s.addr, page), _align_up(s.addr + len(s.data), page))
                    for s in segs if s.writable and s.data)
    out = []
    for s in segs:
        end = s.addr + len(s.data)
        if s.writable or s.executable or not wpages.overlaps(s.addr, end):
            out.append(s)
            continue
        cuts = {s.addr, end} | {min(max(x, s.addr), end) for lo, hi in wpages.iv for x in (lo, hi)}
        for a, z in zip(sorted(cuts), sorted(cuts)[1:]):
            out.append(Segment(a, s.data[a - s.addr:z - s.addr], wpages.overlaps(a, z), False))
    return out


def _load_elf(path: Path, b: lief.ELF.Binary, arch: Arch) -> Image:
    if b.header.identity_class != lief.ELF.Header.CLASS.ELF64 or b.header.identity_data != lief.ELF.Header.ELF_DATA.LSB:
        raise ValueError(f"{path.name}: drdoom reads only 64-bit little-endian ELF files")
    page = _elf_page(b, arch)
    loads = _elf_loads(path, b)
    read = _reader(loads)
    loader = _elf_loader(b)
    relocs, problems, textrel, tags = _elf_dynamic_relocations(b, arch, read)
    resolved, unknown, more = _elf_fixups(arch, relocs, tags, read, applied=loader is not None)
    problems += more
    relro = _elf_relro(b, page)
    segs = []
    for s in loads:
        start, end = s.addr, s.addr + len(s.data)
        if s.writable and relro and relro[0] < end and start < relro[1]:
            # Split off the part the loader makes read-only.
            cuts = sorted({start, end, max(start, relro[0]), min(end, relro[1])})
            for a, z in zip(cuts, cuts[1:]):
                segs.append(Segment(a, s.data[a - start:z - start], not relro[0] <= a < relro[1], s.executable))
        else:
            segs.append(s)
    segs = _unshare_pages(segs, page)
    ro = [s for s in segs if not s.writable]
    # Code the loader rewrites with a value no file holds can't be lifted (text relocations in code).
    for lo, hi, what in unknown:
        for s in segs:
            if s.executable and s.addr < hi and lo < s.addr + len(s.data):
                raise ValueError(
                    f"{path.name}: the loader rewrites code here: a text relocation ({what}) at {lo:#x} puts a "
                    "value no file holds into an executable segment. drdoom can't lift code whose bytes are "
                    "only known at load time, so it refuses binaries with such relocations (DT_TEXTREL).")
    if problems and textrel:
        raise ValueError(f"{path.name}: has text relocations (DT_TEXTREL) and a relocation table drdoom can't "
                         f"fully read ({problems[0]}), so any read-only byte, code included, may be rewritten "
                         "at load time. drdoom refuses it.")
    # A resolved slot is written into the bytes when it lies in one segment (code included, for the
    # lifter); one that straddles segments is unknown instead.
    _patch(segs, resolved)
    for a in resolved:
        if not any(s.addr <= a and a + 8 <= s.addr + len(s.data) for s in segs):
            unknown.append((a, a + 8, "RELATIVE"))
    moving = _in_code(segs, resolved)
    holes = [(lo, hi) for lo, hi, _ in unknown]
    # .dynamic: the loader writes into it (DT_DEBUG; glibc also relocates d_ptr in place).
    holes += [(s.virtual_address, s.virtual_address + s.virtual_size) for s in b.segments
              if s.type == lief.ELF.Segment.TYPE.DYNAMIC]
    holes = _Holes(holes)
    rodata = []
    in_relro = {id(s) for s in ro if relro and relro[0] <= s.addr < relro[1]}
    if not problems:          # else a table binfmt can't read may relocate any of RELRO: no facts there
        for s in ro:
            if id(s) in in_relro:
                rodata += holes.cut(s.addr, s.data)
    for sec in b.sections:
        flags = sec.flags
        alloc = bool(flags & lief.ELF.Section.FLAGS.ALLOC.value)
        write = bool(flags & lief.ELF.Section.FLAGS.WRITE.value)
        execi = bool(flags & lief.ELF.Section.FLAGS.EXECINSTR.value)
        if not (alloc and not write and not execi and sec.type != lief.ELF.Section.TYPE.NOBITS and sec.size):
            continue
        # The section only says which addresses are data; the bytes are what the loader maps there.
        for s in ro:
            if id(s) in in_relro:
                continue
            lo, hi = max(sec.virtual_address, s.addr), min(sec.virtual_address + sec.size, s.addr + len(s.data))
            if lo < hi:
                rodata += holes.cut(lo, s.data[lo - s.addr:hi - s.addr])
    funcs, syms = {}, {}
    for sym in b.symbols:
        if sym.name and sym.value:
            syms[sym.name] = sym.value
        if sym.type == lief.ELF.Symbol.TYPE.FUNC and sym.value and sym.size:
            funcs[sym.name] = Function(sym.name, sym.value, sym.size)
    return Image(path, arch, segs, rodata, funcs, syms, "elf",
                 fixed=b.header.file_type == lief.ELF.Header.FILE_TYPE.EXEC, moving=moving,
                 relocated=frozenset(resolved), program_data=_elf_program_data(b))


# The loader's sections and unwind tables among an ELF's allocated, non-code PROGBITS sections.
_ELF_NOT_PROGRAM_DATA = (".eh_frame", ".gcc_except_table", ".note", ".got", ".dynamic", ".interp")


def _elf_program_data(b: lief.ELF.Binary) -> tuple[tuple[int, int], ...]:
    """Image.program_data of an ELF: its allocated, non-code PROGBITS sections that hold the program's data
    (.rodata, .data.rel.ro, .data, ...), not the loader's (.dynsym, .rela.dyn and .hash are not PROGBITS)."""
    F = lief.ELF.Section.FLAGS
    return tuple(_merge((s.virtual_address, s.virtual_address + s.size) for s in b.sections
                        if s.type == lief.ELF.Section.TYPE.PROGBITS and s.flags & F.ALLOC.value
                        and not s.flags & F.EXECINSTR.value and s.size
                        and not s.name.startswith(_ELF_NOT_PROGRAM_DATA)))


def _in_code(segs: list[Segment], slots) -> tuple[tuple[int, int], ...]:
    """The 8-byte fixup slots among `slots` that lie in executable segments."""
    return tuple(sorted((a, 8) for a in slots
                        if any(s.executable and s.addr <= a and a + 8 <= s.addr + len(s.data) for s in segs)))


SG_READ_ONLY = 0x10    # Mach-O segment flag: dyld write-protects the segment after its fixups


def _macho_writable(seg: lief.MachO.SegmentCommand) -> bool:
    """`__DATA_CONST` (and `__AUTH_CONST`) has initprot rw- so dyld can apply fixups, plus SG_READ_ONLY:
    dyld makes it read-only before any code runs."""
    return bool(seg.init_protection & 2) and not (seg.flags & SG_READ_ONLY)


_CHAINED_PTR_64, _CHAINED_PTR_64_OFFSET = 2, 6     # dyld_chained_ptr_64_rebase (target: vmaddr / offset)


def _macho_fixups(b: lief.MachO.Binary) -> tuple[dict[int, int], set[int]]:
    """Pointer slots dyld writes at load time: ({slot: value} for rebases resolved at the link address, the
    slots whose loaded value is unknown). In the file these slots hold chained-fixup encodings (or, with
    LC_DYLD_INFO, values the loader overwrites), never the loaded pointer.

    Resolved: non-auth rebases in the DYLD_CHAINED_PTR_64 / _64_OFFSET formats (arm64 and x86-64),
    decoded here and checked against LIEF's own target. Unknown: binds (imported symbols), arm64e and other
    formats (auth pointers carry a signature no file holds), and every LC_DYLD_INFO fixup."""
    resolved, unknown = {}, set()
    chained = b.dyld_chained_fixups if b.has_dyld_chained_fixups else None
    formats = {}
    if chained is not None:
        unknown.update(bi.address for bi in chained.bindings)
        for st in chained.chained_starts_in_segments:
            if st.segment is not None:
                formats[st.segment.name] = int(st.pointer_format)
    if b.has_dyld_info:
        unknown.update(bi.address for bi in b.dyld_info.bindings)
    for r in b.relocations:
        a = r.address
        fmt = formats.get(r.segment.name) if r.has_segment else None
        if chained is None or r.origin != lief.MachO.Relocation.ORIGIN.CHAINED_FIXUPS \
                or fmt not in (_CHAINED_PTR_64, _CHAINED_PTR_64_OFFSET):
            unknown.add(a)
            continue
        seg = r.segment
        off = a - seg.virtual_address
        raw = int.from_bytes(bytes(seg.content[off:off + 8]).ljust(8, b"\0"), "little")
        target = (raw & (2**36 - 1)) + (b.imagebase if fmt == _CHAINED_PTR_64_OFFSET else 0)
        value = (((raw >> 36) & 0xFF) << 56) | target         # LIEF's target includes the high8 byte
        if raw >> 63 or value != r.target:
            unknown.add(a)
            continue
        resolved[a] = value
    for a in unknown:
        resolved.pop(a, None)
    return resolved, unknown


def _load_macho(path: Path, b: lief.MachO.Binary, arch: Arch) -> Image:
    segs, rodata, total = [], [], [0]
    text_sections = []
    resolved, unknown = _macho_fixups(b)
    ro_sections = []
    for seg in b.segments:
        if seg.name == "__PAGEZERO" or seg.virtual_size == 0:
            continue
        data = _segment_bytes(path, seg.virtual_address, seg.content, seg.virtual_size, total)
        writable = _macho_writable(seg)
        segs.append(Segment(seg.virtual_address, data, writable, bool(seg.init_protection & 4)))
        for sec in seg.sections:
            if sec.name in ("__text", "__stubs", "__stub_helper"):
                text_sections.append((sec.virtual_address, sec.virtual_address + sec.size))
            elif not writable and sec.size and sec.name not in ("__unwind_info", "__eh_frame"):
                ro_sections.append((segs[-1], sec.virtual_address, sec.size))
    _patch(segs, resolved)
    # Read-only data is known content, except the slots dyld fills with values no file holds.
    holes = _Holes((u, u + 8) for u in unknown)
    for s, addr, size in ro_sections:
        off = addr - s.addr
        rodata += holes.cut(addr, s.data[off:off + size])
    # Mach-O symbols carry no size: derive it from the next function start (or the end of __text).
    starts = sorted({f.address for f in b.functions} | {
        s.value for s in b.symbols
        if s.type == lief.MachO.Symbol.TYPE.SECTION and any(lo <= s.value < hi for lo, hi in text_sections)})
    names = {}
    for s in b.symbols:
        if s.value in starts and s.name and any(lo <= s.value < hi for lo, hi in text_sections):
            names.setdefault(s.value, s.name[1:] if s.name.startswith("_") else s.name)
    ends = sorted(hi for _, hi in text_sections)
    funcs = {}
    for i, a in enumerate(starts):
        nxt = starts[i + 1] if i + 1 < len(starts) else None
        sec_end = next((hi for lo, hi in text_sections if lo <= a < hi), ends[-1] if ends else a)
        end = min(nxt, sec_end) if nxt is not None else sec_end
        name = names.get(a, f"sub_{a:x}")
        funcs[name] = Function(name, a, end - a)
    syms = {(s.name[1:] if s.name.startswith("_") else s.name): s.value
            for s in b.symbols if s.name and s.value}
    pie = bool(b.header.flags & 0x200000)                 # MH_PIE
    # Function entries (review-borrow-f B3): an external symbol (N_EXT), or a local one in LC_FUNCTION_STARTS
    # that the code before it does not run into. ld64 lists every symbol in __text in LC_FUNCTION_STARTS, a
    # local label inside hand-written code too, so that alone tells nothing; a label the previous function falls
    # through to is no entry. (A label after the previous code's last jump or return still counts.) The other
    # symbols still cut `funcs` (sizes).
    text_base = next((s.virtual_address for s in b.segments if s.name == "__TEXT"), 0)
    starts_cmd = {text_base + off for off in b.function_starts.functions} if b.has_function_starts else set()
    external = {s.value for s in b.symbols if s.type == lief.MachO.Symbol.TYPE.SECTION and s.raw_type & 0x01}
    entries = frozenset(a for a in starts if a in external or (a in starts_cmd and not _falls_into(segs, arch, a)))
    return Image(path, arch, segs, rodata, funcs, syms, "macho",
                 fixed=b.header.file_type == lief.MachO.Header.FILE_TYPE.EXECUTE and not pie,
                 moving=_in_code(segs, resolved), relocated=frozenset(resolved),
                 program_data=_macho_program_data(b), entries=entries)


def _falls_into(segs: list[Segment], arch: Arch, addr: int) -> bool:
    """arm64: whether the instruction before `addr` (past nop padding) can run on into it: anything but a return,
    an unconditional branch or a trap. Other architectures: False (not checked)."""
    if arch.name != "aarch64":
        return False
    seg = next((s for s in segs if s.addr <= addr - 4 and addr <= s.addr + len(s.data)), None)
    a = addr - 4
    while seg is not None and a >= seg.addr:
        w = int.from_bytes(seg.data[a - seg.addr:a - seg.addr + 4], "little")
        if w == 0xD503201F:                                 # nop (alignment padding)
            a -= 4
            continue
        return not (w & 0xFFFFFC1F == 0xD65F0000            # ret Xn
                    or w in (0xD65F0BFF, 0xD65F0FFF)        # retaa, retab
                    or w & 0xFC000000 == 0x14000000         # b
                    or w & 0xFFFFFC1F == 0xD61F0000         # br Xn
                    or w & 0xFEFFF800 == 0xD61F0800         # braa/brab/braaz/brabz
                    or w & 0xFFE0001F == 0xD4200000         # brk
                    or w & 0xFFFF0000 == 0)                 # udf
    return False


# Mach-O sections that hold code, the loader's pointers or unwind tables rather than the program's data.
_MACHO_NOT_PROGRAM_DATA = ("__text", "__stubs", "__stub_helper", "__auth_stubs", "__unwind_info", "__eh_frame",
                           "__got", "__la_symbol_ptr", "__auth_got", "__nl_symbol_ptr")


def _macho_program_data(b: lief.MachO.Binary) -> tuple[tuple[int, int], ...]:
    """Image.program_data of a Mach-O: its sections but code, stubs, GOTs and unwind tables. The program's
    constants sit in __TEXT,__const, inside the executable segment, so sections are picked by name."""
    return tuple(_merge((s.virtual_address, s.virtual_address + s.size) for seg in b.segments
                        if seg.name != "__LINKEDIT" for s in seg.sections
                        if s.size and s.name not in _MACHO_NOT_PROGRAM_DATA))


# Comments, string and character literals (skipped), and integer literals (checked).
_C_TOKENS = re.compile(r"""//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'"""
                       r"|\b(0[xX][0-9a-fA-F]+|0[bB][01]+|[0-9]+)[uUlL]*\b", re.S)


def address_literals(c_source: str, image: Image) -> list[tuple[str, int, str]]:
    """Integer literals in C that look like addresses in `image`: [(literal, value, what it points at)].

    A proof runs the original at its link address (docs/trusted-base.md), so C that writes such an address
    as a number can be PROVEN although it is wrong once the loader slides the image (ASLR). Flagged: a value
    equal to a symbol's address, or one of at least 0x1000 inside a loaded segment (smaller values are
    ordinary constants far too often; arm64 dylibs start at address 0). A detector, not a proof: an address
    computed from smaller numbers is not seen."""
    names = {}
    for n, a in image.symbols.items():
        names.setdefault(a, n)
    hits = []
    for m in _C_TOKENS.finditer(c_source):
        lit = m.group(1)
        if lit is None:
            continue
        try:
            v = int(lit, 0) if lit[:2].lower() in ("0x", "0b") or lit[0] != "0" else int(lit, 8)
        except ValueError:                  # "08": not valid C either
            continue
        if v in names:
            hits.append((m.group(0), v, names[v]))
        elif v >= 0x1000 and any(lo <= v < hi for lo, hi in image.ranges()):
            hits.append((m.group(0), v, f"inside the image's memory at {v:#x}"))
    return hits


def merged_rodata(*images: Image) -> list[tuple[int, bytes]]:
    """All images' read-only data as sorted, non-overlapping runs (overlapping copies must agree).

    Works on whole intervals (one entry per byte cost ~120 MiB of RAM per MiB of rodata)."""
    runs: list[tuple[int, bytearray]] = []
    for addr, data in sorted(((a, d) for im in images for a, d in im.rodata if d), key=lambda r: r[0]):
        if runs and addr <= runs[-1][0] + len(runs[-1][1]):
            start, buf = runs[-1]
            off = addr - start
            n = min(len(buf) - off, len(data))
            if buf[off:off + n] != data[:n]:
                i = next(k for k in range(n) if buf[off + k] != data[k])
                raise ValueError(f"conflicting read-only data at {addr + i:#x}")
            buf.extend(data[n:])
        else:
            runs.append((addr, bytearray(data)))
    return [(a, bytes(d)) for a, d in runs]
