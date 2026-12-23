"""Load ELF / Mach-O binaries into a flat Image: mapped bytes, read-only data ranges, function symbols."""

from __future__ import annotations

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


PAGE = 0x1000          # smallest page size: the loader re-protects whole pages, rounding RELRO's end down


def _known_runs(addr: int, data: bytes, unknown: set[int], width: int = 8) -> list[tuple[int, bytes]]:
    """`data` (at `addr`) minus the `width`-byte slots starting at `unknown`: the runs of known bytes."""
    end = addr + len(data)
    runs, pos = [], addr
    for u in sorted(u for u in unknown if addr - width < u < end):
        lo, hi = max(u, addr), min(u + width, end)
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


def _elf_relro(b: lief.ELF.Binary) -> tuple[int, int] | None:
    """The [lo, hi) range the dynamic loader makes read-only after relocating (PT_GNU_RELRO), if one does.

    ld.so (glibc, musl, bionic) re-protects PT_GNU_RELRO of the executable it starts and of every library
    it loads, rounding the end down to a page. A static executable has no loader: glibc's static startup
    re-protects it, musl's and a bare `_start` don't, so there it stays writable (as before), and so does a
    static PIE (DF_1_PIE without PT_INTERP: it relocates itself). Assumes 4 KiB pages: on a 16/64 KiB-page
    aarch64 kernel the loader leaves the last partial page writable, which only matters to code that stores
    into const data."""
    relro = [s for s in b.segments if s.type == lief.ELF.Segment.TYPE.GNU_RELRO]
    if len(relro) != 1:
        return None
    types = {s.type for s in b.segments}
    loaded_by_ld_so = lief.ELF.Segment.TYPE.INTERP in types
    if not loaded_by_ld_so and b.header.file_type == lief.ELF.Header.FILE_TYPE.DYN \
            and lief.ELF.Segment.TYPE.DYNAMIC in types:
        flags1 = b.get(lief.ELF.DynamicEntry.TAG.FLAGS_1)
        loaded_by_ld_so = not (flags1 is not None and flags1.has(lief.ELF.DynamicEntryFlags.FLAG.PIE))
    if not loaded_by_ld_so:
        return None
    lo = relro[0].virtual_address
    hi = (lo + relro[0].virtual_size) & ~(PAGE - 1)
    return (lo, hi) if hi > lo else None


_ELF_RELATIVE = {lief.ELF.Relocation.TYPE.X86_64_RELATIVE, lief.ELF.Relocation.TYPE.AARCH64_RELATIVE}


def _elf_relro_fixups(b: lief.ELF.Binary, lo: int, hi: int) -> tuple[dict[int, int], set[int]]:
    """Dynamic relocations inside [lo, hi): ({slot: value} for the ones resolved at the link address, the
    slots whose loaded value is unknown). RELATIVE resolves to its addend (the image at its link address,
    as everything else drdoom does assumes; REL/RELR keep the addend in place, so the file bytes are already
    right). Symbol relocations (GOT entries, pointers to imports), IRELATIVE, TLS and the rest: unknown."""
    resolved, unknown = {}, set()
    for r in b.relocations:
        if r.purpose == lief.ELF.Relocation.PURPOSE.OBJECT or not lo - 8 < r.address < hi:
            continue
        if r.type in _ELF_RELATIVE and r.is_rela:
            resolved[r.address] = r.addend % 2**64
        elif not (r.type in _ELF_RELATIVE and r.encoding in (lief.ELF.Relocation.ENCODING.REL,
                                                              lief.ELF.Relocation.ENCODING.RELR)):
            unknown.add(r.address)
    # .dynamic sits in RELRO and the loader writes into it (DT_DEBUG; glibc also relocates d_ptr in place).
    for s in b.segments:
        if s.type == lief.ELF.Segment.TYPE.DYNAMIC:
            unknown.update(range(s.virtual_address, s.virtual_address + s.virtual_size, 8))
    return resolved, unknown


def _load_elf(path: Path, b: lief.ELF.Binary, arch: Arch) -> Image:
    segs, total = [], [0]
    relro = _elf_relro(b)
    for s in b.segments:
        if s.type != lief.ELF.Segment.TYPE.LOAD:
            continue
        data = _segment_bytes(path, s.virtual_address, s.content, s.virtual_size, total)
        w, x = bool(s.flags & lief.ELF.Segment.FLAGS.W), bool(s.flags & lief.ELF.Segment.FLAGS.X)
        start, end = s.virtual_address, s.virtual_address + len(data)
        if w and relro and relro[0] < end and start < relro[1]:
            # Split off the part the loader makes read-only.
            cuts = sorted({start, end, max(start, relro[0]), min(end, relro[1])})
            for a, z in zip(cuts, cuts[1:]):
                segs.append(Segment(a, data[a - start:z - start], not relro[0] <= a < relro[1], x))
        else:
            segs.append(Segment(start, data, w, x))
    rodata = []
    if relro:
        resolved, unknown = _elf_relro_fixups(b, *relro)
        _patch(segs, resolved)
        for s in segs:
            if not s.writable and relro[0] <= s.addr < relro[1]:
                rodata += _known_runs(s.addr, s.data, unknown)
    for sec in b.sections:
        flags = sec.flags
        alloc = bool(flags & lief.ELF.Section.FLAGS.ALLOC.value)
        write = bool(flags & lief.ELF.Section.FLAGS.WRITE.value)
        execi = bool(flags & lief.ELF.Section.FLAGS.EXECINSTR.value)
        if alloc and not write and not execi and sec.type != lief.ELF.Section.TYPE.NOBITS and sec.size:
            rodata.append((sec.virtual_address, bytes(sec.content)))
    funcs, syms = {}, {}
    for sym in b.symbols:
        if sym.name and sym.value:
            syms[sym.name] = sym.value
        if sym.type == lief.ELF.Symbol.TYPE.FUNC and sym.value and sym.size:
            funcs[sym.name] = Function(sym.name, sym.value, sym.size)
    return Image(path, arch, segs, rodata, funcs, syms, "elf")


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
        if raw >> 63 or target != r.target:
            unknown.add(a)
            continue
        resolved[a] = (((raw >> 36) & 0xFF) << 56) | target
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
    for s, addr, size in ro_sections:
        off = addr - s.addr
        rodata += _known_runs(addr, s.data[off:off + size], unknown)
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
    return Image(path, arch, segs, rodata, funcs, syms, "macho")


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
