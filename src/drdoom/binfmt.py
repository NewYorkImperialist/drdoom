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
    writable: bool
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


def _load_elf(path: Path, b: lief.ELF.Binary, arch: Arch) -> Image:
    segs, total = [], [0]
    for s in b.segments:
        if s.type != lief.ELF.Segment.TYPE.LOAD:
            continue
        data = _segment_bytes(path, s.virtual_address, s.content, s.virtual_size, total)
        segs.append(Segment(s.virtual_address, data,
                            bool(s.flags & lief.ELF.Segment.FLAGS.W),
                            bool(s.flags & lief.ELF.Segment.FLAGS.X)))
    rodata = []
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


def _load_macho(path: Path, b: lief.MachO.Binary, arch: Arch) -> Image:
    segs, rodata, total = [], [], [0]
    text_sections = []
    for seg in b.segments:
        if seg.name == "__PAGEZERO" or seg.virtual_size == 0:
            continue
        data = _segment_bytes(path, seg.virtual_address, seg.content, seg.virtual_size, total)
        prot = seg.init_protection
        segs.append(Segment(seg.virtual_address, data, bool(prot & 2), bool(prot & 4)))
        for sec in seg.sections:
            if sec.name in ("__text", "__stubs", "__stub_helper"):
                text_sections.append((sec.virtual_address, sec.virtual_address + sec.size))
            elif not (prot & 2) and sec.size and sec.name not in ("__unwind_info", "__eh_frame"):
                rodata.append((sec.virtual_address, bytes(sec.content)))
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
