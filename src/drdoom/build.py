"""Compile C: test binaries for the spike, and recovered C pinned to the original binary's addresses."""

from __future__ import annotations

import re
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
# No auto-vectorization on our side: vector code is slow to prove and the recovered C never needs it.
RECOMPILE_CFLAGS = ["-fno-pic", "-fno-builtin", "-fno-inline-functions", "-fno-vectorize", "-fno-slp-vectorize"]


class BuildError(Exception):
    def __init__(self, msg: str, log: str = ""):
        super().__init__(f"{msg}\n{log}" if log else msg)
        self.msg = msg
        self.log = log


def clang() -> str:
    c = LLVM_BIN / "clang"
    return str(c) if c.exists() else (shutil.which("clang") or "clang")


def macos_sdk() -> str:
    p = subprocess.run(["xcrun", "--show-sdk-path"], capture_output=True, text=True)
    return p.stdout.strip()


TOOL_TIMEOUT_S = 120                  # wall clock per clang / lld call
TOOL_MAX_FILE = 64 << 20              # largest file a tool may write (a huge static array, #embed, ...)


def _limits() -> None:                # runs in the child before exec
    import resource
    resource.setrlimit(resource.RLIMIT_FSIZE, (TOOL_MAX_FILE, TOOL_MAX_FILE))
    resource.setrlimit(resource.RLIMIT_CPU, (TOOL_TIMEOUT_S, TOOL_TIMEOUT_S))


def _run(cmd: list[str], what: str) -> str:
    # stdin from /dev/null: `#include "/dev/stdin"` must not read the MCP server's protocol pipe.
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, stdin=subprocess.DEVNULL,
                           timeout=TOOL_TIMEOUT_S, preexec_fn=_limits)
    except subprocess.TimeoutExpired:
        raise BuildError(f"{what} failed: took longer than {TOOL_TIMEOUT_S} s", "") from None
    if p.returncode != 0:
        raise BuildError(f"{what} failed", p.stderr[-4000:])
    return p.stdout


# Checked on the preprocessed source, so macros and token pasting can't hide them.
_PROBE = re.compile(r"\b__has_(?:include|include_next|embed)\b")
# Builtins are left to the lint (a proof rule, not a security one): none of them can read files.
_PP_FORBIDDEN = re.compile(r"\b(?:__asm__|__asm|asm)\b|\.incbin\b|\b__has_(?:include|embed)\b")


def build_original(src: Path, arch: Arch, out: Path, fmt: str) -> Path:
    """Build a test binary in the format real targets use: 'macho' (arm64 dylib) or 'elf' (static exe)."""
    out.parent.mkdir(parents=True, exist_ok=True)
    if fmt == "macho":
        target = "arm64-apple-macos13" if arch.name == "aarch64" else "x86_64-apple-macos13"
        _run([clang(), "-isysroot", macos_sdk(), "-target", target, *COMMON_CFLAGS, "-dynamiclib",
              "-o", str(out), str(src)], "compile (Mach-O)")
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


def recompile_base(original: binfmt.Image) -> int:
    """Where to link recovered code: just above the original image, so PC-relative references to its
    globals stay in range (x86-64 rel32: +-2 GiB; AArch64 ADRP: +-4 GiB) without overlapping it."""
    end = max(hi for _, hi in original.ranges())
    return (end + 0x10_0000 + 0xFFFF) & ~0xFFFF


@dataclass
class Recompiled:
    image: binfmt.Image
    code: bytes
    base: int
    path: Path


def recompile(c_source: str, func: str, arch: Arch, pinned: dict[str, int],
              workdir: Path | None = None, base: int = RECOMPILED_BASE) -> Recompiled:  # noqa: E501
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
    cflags = [clang(), f"--target={arch.clang_target_elf}", *COMMON_CFLAGS, *RECOMPILE_CFLAGS,
              *arch.extra_cflags, "-ferror-limit=20", "-fno-color-diagnostics"]
    pre = _run([*cflags, "-E", "-P", str(src)], "preprocess recovered C")
    # Include probes are evaluated by the preprocessor and vanish from its output: check the raw text too.
    m = _PP_FORBIDDEN.search(pre) or _PROBE.search(c_source.replace("\\\n", ""))
    if m:
        raise BuildError(f"after preprocessing, the C uses {m.group(0)!r}, which is not allowed "
                         "(no inline assembly or include probes)", "")
    _run([*cflags, "-c", "-o", str(obj), str(src)], "compile recovered C")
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
