"""Bytes of the code sections that no listed function covers, and whether each run is only padding.

drdoom_open lists the functions Ghidra found. Between them there are usually a few bytes the compiler or linker
put there to align the next function (nop, int3, zero fill). Reporting each such gap as padding, and anything
else as unlisted code, lets the agent tell whether the list covers the whole binary.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

ARM64_NOP = bytes.fromhex("1f2003d5")         # d503201f, little-endian
ARM64_TRAP_FILL = bytes.fromhex("d4d4d4d4")   # lld's fill between aarch64 input sections
MAX_SHOWN = 20                                # gaps listed by name in a result; the rest are counted


@dataclass
class Gap:
    start: int
    end: int
    padding: bool
    kinds: tuple[str, ...] = ()               # for padding: "nop", "int3", "zero bytes", "trap fill"

    @property
    def size(self) -> int:
        return self.end - self.start

    @property
    def text(self) -> str:
        if self.padding:
            return f"padding ({_bytes(self.size)} of {'/'.join(self.kinds)})"
        return f"unlisted code ({_bytes(self.size)})"

    def to_dict(self) -> dict:
        return {"start": f"{self.start:#x}", "end": f"{self.end:#x}", "size": self.size,
                "kind": "padding" if self.padding else "unlisted code", "text": self.text}


def exec_sections(path: Path) -> list[tuple[int, int]]:
    """[start, end) of every section that holds instructions (ELF SHF_EXECINSTR, Mach-O instruction
    sections), from the file's own section table. An ELF file with no section table (`llvm-objcopy
    --strip-sections`, sstrip) gives its executable PT_LOAD segments instead, so code no function covers is still
    reported."""
    import lief
    b = lief.parse(str(path))
    out: list[tuple[int, int]] = []
    if isinstance(b, lief.ELF.Binary):
        for s in b.sections:
            if s.has(lief.ELF.Section.FLAGS.EXECINSTR) and s.type != lief.ELF.Section.TYPE.NOBITS and s.size:
                out.append((s.virtual_address, s.virtual_address + s.size))
        if not any(s.type != lief.ELF.Section.TYPE.SHT_NULL_ for s in b.sections):
            for seg in b.segments:
                if seg.type == lief.ELF.Segment.TYPE.LOAD and seg.has(lief.ELF.Segment.FLAGS.X) \
                        and seg.physical_size:
                    out.append((seg.virtual_address, seg.virtual_address + seg.physical_size))
    elif isinstance(b, lief.MachO.Binary):
        instr = (lief.MachO.Section.FLAGS.PURE_INSTRUCTIONS, lief.MachO.Section.FLAGS.SOME_INSTRUCTIONS)
        for s in b.sections:
            if s.size and any(s.has(f) for f in instr):
                out.append((s.virtual_address, s.virtual_address + s.size))
    return sorted(out)


def _x86_nop_len(data: bytes, i: int) -> int:
    """Length of the x86 nop (90, prefixed 90, or 0f 1f /0 in any of its forms) at data[i], else 0."""
    j = i
    while j < len(data) and data[j] in (0x66, 0x2E) and j - i < 14:
        j += 1
    if j < len(data) and data[j] == 0x90:
        return j + 1 - i
    if j + 2 >= len(data) or data[j] != 0x0F or data[j + 1] != 0x1F:
        return 0
    modrm = data[j + 2]
    mod, reg, rm = modrm >> 6, (modrm >> 3) & 7, modrm & 7
    if reg != 0:
        return 0
    n = j + 3
    if mod != 3 and rm == 4:                  # SIB byte
        if n >= len(data):
            return 0
        if mod == 0 and data[n] & 7 == 5:
            n += 4
        n += 1
    if mod == 0 and rm == 5:
        n += 4
    elif mod == 1:
        n += 1
    elif mod == 2:
        n += 4
    return n - i if n <= len(data) else 0


def padding_kinds(data: bytes, arch: str) -> tuple[str, ...] | None:
    """The kinds of padding instruction `data` is made of, or None if anything in it is not padding."""
    kinds: list[str] = []

    def add(k: str) -> None:
        if k not in kinds:
            kinds.append(k)
    if not data:
        return None
    if arch == "aarch64":
        if len(data) % 4:
            return None
        for i in range(0, len(data), 4):
            w = data[i:i + 4]
            if w == ARM64_NOP:
                add("nop")
            elif w == b"\0\0\0\0":
                add("zero bytes")
            elif w == ARM64_TRAP_FILL:
                add("trap fill")
            else:
                return None
        return tuple(kinds)
    if arch == "x86_64":
        i = 0
        while i < len(data):
            if data[i] == 0xCC:
                add("int3")
                i += 1
            elif data[i] == 0:
                add("zero bytes")
                i += 1
            elif (n := _x86_nop_len(data, i)):
                add("nop")
                i += n
            else:
                return None
        return tuple(kinds)
    return None


def find_gaps(read, arch: str, sections: list[tuple[int, int]],
              covered: list[tuple[int, int]]) -> list[Gap]:
    """Every run of section bytes that no range in `covered` holds. `read(addr, n)` gives the bytes."""
    spans = sorted((lo, hi) for lo, hi in covered if hi > lo)
    gaps: list[Gap] = []
    for s_lo, s_hi in sections:
        pos = s_lo
        for lo, hi in spans + [(s_hi, s_hi)]:
            if hi <= pos:
                continue
            lo = max(lo, pos)
            if lo > pos and pos < s_hi:
                end = min(lo, s_hi)
                try:
                    kinds = padding_kinds(read(pos, end - pos), arch)
                except KeyError:
                    kinds = None
                gaps.append(Gap(pos, end, kinds is not None, kinds or ()))
            pos = max(pos, hi)
            if pos >= s_hi:
                break
    return gaps


def warning(gaps: list[Gap]) -> str:
    """One line for the CLI when the code sections hold unlisted code (what `summary` says in drdoom_open, short),
    else ""."""
    code = [g for g in gaps if not g.padding]
    if not code:
        return ""
    at = ", ".join(f"{g.start:#x}-{g.end:#x}" for g in code[:3]) + (", ..." if len(code) > 3 else "")
    return (f"the code sections hold {len(code)} run{'s' if len(code) != 1 else ''} of unlisted code "
            f"({_bytes(sum(g.size for g in code))} in all, at {at}). Ghidra found no function there, so the "
            "results don't cover that code.")


def unlisted(path: Path, image, funcs) -> list[Gap]:
    """The runs of unlisted code (not padding) in `path`'s code sections, outside every body in `funcs`
    ({entry: DecompiledFunction}); [] when the file's code sections can't be read."""
    try:
        sections = exec_sections(path)
    except Exception:  # noqa: BLE001 - lief raises many kinds; no section table, no gap report
        return []
    if not sections:
        return []
    bodies = [r for f in funcs.values() for r in f.body]
    return [g for g in find_gaps(image.read, image.arch.name, sections, bodies) if not g.padding]


def _bytes(n: int) -> str:
    return f"{n} byte{'s' if n != 1 else ''}"


def summary(gaps: list[Gap], thunks: int) -> str:
    """One paragraph for drdoom_open and drdoom_status: padding is counted, unlisted code is named."""
    stubs = (f" {thunks} thunk{'s' if thunks != 1 else ''} or import stub{'s' if thunks != 1 else ''} "
             "(they only jump to another function) are left out of the list." if thunks else "")
    if not gaps:
        return "The listed functions cover every byte of the code sections." + stubs
    pad = [g for g in gaps if g.padding]
    code = [g for g in gaps if not g.padding]
    kinds = "/".join(dict.fromkeys(k for g in pad for k in g.kinds))
    pad_text = (f"{len(pad)} gap{'s' if len(pad) != 1 else ''} of padding ({_bytes(sum(g.size for g in pad))} of "
                f"{kinds} in all)") if pad else ""
    if not code:
        return (f"Between the listed functions the code sections hold only padding: {pad_text}. The list covers all "
                "the code." + stubs)
    shown = "; ".join(f"{g.start:#x}-{g.end:#x}: {g.text}" for g in code[:MAX_SHOWN])
    more = f"; and {len(code) - MAX_SHOWN} more (see `gaps`)" if len(code) > MAX_SHOWN else ""
    return (f"Between the listed functions the code sections hold {len(code)} run{'s' if len(code) != 1 else ''} of "
            f"unlisted code ({_bytes(sum(g.size for g in code))} in all"
            + (f"; besides {pad_text}" if pad else "") + "). Ghidra found no function there, so the results don't "
            f"cover that code: {shown}{more}." + stubs)
