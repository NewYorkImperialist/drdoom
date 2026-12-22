"""Compile C: test binaries for the spike, and recovered C pinned to the original binary's addresses."""

from __future__ import annotations

import shutil
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

from drdoom import binfmt
from drdoom.arch import Arch
from drdoom.equiv import RECOMPILED_BASE

LLVM_BIN = Path("/opt/homebrew/opt/llvm/bin")
LLD = Path("/opt/homebrew/opt/lld/bin/ld.lld")

# Flags shared by original test builds and recompiled functions, so "same compiler" is a fair claim.
COMMON_CFLAGS = ["-O2", "-ffreestanding", "-fno-stack-protector", "-fno-asynchronous-unwind-tables",
                 "-fno-unwind-tables", "-fno-exceptions"]
RECOMPILE_CFLAGS = ["-fno-pic", "-fno-builtin", "-fno-inline-functions"]


class BuildError(Exception):
    def __init__(self, msg: str, log: str = ""):
        super().__init__(msg)
        self.log = log


def clang() -> str:
    c = LLVM_BIN / "clang"
    return str(c) if c.exists() else (shutil.which("clang") or "clang")


def _run(cmd: list[str], what: str) -> None:
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode != 0:
        raise BuildError(f"{what} failed", p.stderr[-4000:])


def build_original(src: Path, arch: Arch, out: Path, fmt: str) -> Path:
    """Build a test binary in the format real targets use: 'macho' (arm64 dylib) or 'elf' (static exe)."""
    out.parent.mkdir(parents=True, exist_ok=True)
    if fmt == "macho":
        target = "arm64-apple-macos13" if arch.name == "aarch64" else "x86_64-apple-macos13"
        _run([clang(), "-target", target, *COMMON_CFLAGS, "-dynamiclib", "-nostdlib",
              "-Wl,-undefined,dynamic_lookup", "-o", str(out), str(src)], "compile (Mach-O)")
    elif fmt == "elf":
        obj = out.with_suffix(".o")
        _run([clang(), f"--target={arch.clang_target_elf}", *COMMON_CFLAGS, "-fno-pic",
              *arch.extra_cflags, "-c", "-o", str(obj), str(src)], "compile (ELF)")
        _run([str(LLD), "--no-pie", "-static", "--entry=0", "-o", str(out), str(obj)], "link (ELF)")
    else:
        raise ValueError(fmt)
    return out


def strip(binary: Path, out: Path) -> Path:
    tool = LLVM_BIN / "llvm-strip"
    shutil.copy(binary, out)
    _run([str(tool), "-x" if binary.suffix == ".dylib" else "--strip-all", str(out)], "strip")
    return out


@dataclass
class Recompiled:
    image: binfmt.Image
    code: bytes
    base: int
    path: Path


def recompile(c_source: str, func: str, arch: Arch, pinned: dict[str, int],
              workdir: Path | None = None, base: int = RECOMPILED_BASE) -> Recompiled:
    """Compile one function's C in its own translation unit and link it at `base`.

    `pinned` maps every external symbol the C uses (callees, globals) to its address in the original binary,
    so the recompiled code calls and reads exactly what the original does.
    """
    work = Path(workdir or tempfile.mkdtemp(prefix="drdoom-"))
    work.mkdir(parents=True, exist_ok=True)
    src = work / f"{func}.c"
    src.write_text(c_source)
    obj = work / f"{func}.o"
    exe = work / f"{func}.elf"
    _run([clang(), f"--target={arch.clang_target_elf}", *COMMON_CFLAGS, *RECOMPILE_CFLAGS,
          *arch.extra_cflags, "-c", "-o", str(obj), str(src)], "compile recovered C")
    cmd = [str(LLD), "--no-pie", "-static", f"--entry={func}", f"-Ttext={base:#x}",
           f"--image-base={base - 0x1000:#x}", "-o", str(exe), str(obj)]
    for name, addr in sorted(pinned.items()):
        cmd.append(f"--defsym={name}={addr:#x}")
    _run(cmd, "link recovered C")
    image = binfmt.load(exe)
    if func not in image.functions:
        raise BuildError(f"function {func!r} not found after linking", "")
    addr, code = image.function_bytes(func)
    return Recompiled(image, code, addr, exe)
