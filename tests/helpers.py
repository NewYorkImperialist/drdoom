"""Test helpers: build an 'original' binary from C, recompile 'recovered' C, run the equivalence check."""

from __future__ import annotations

import tempfile
from pathlib import Path

from drdoom import binfmt, build, equiv
from drdoom.arch import AARCH64, X86_64, Arch
from drdoom.symex import Signature

TARGETS = {"aarch64-macho": (AARCH64, "macho"), "x86_64-elf": (X86_64, "elf")}


def original(c_source: str, target: str) -> binfmt.Image:
    arch, fmt = TARGETS[target]
    work = Path(tempfile.mkdtemp(prefix="drdoom-orig-"))
    src = work / "orig.c"
    src.write_text(c_source)
    out = work / ("orig.dylib" if fmt == "macho" else "orig.elf")
    build.build_original(src, arch, out, fmt)
    return binfmt.load(out)


def prove(orig: binfmt.Image, func: str, recovered_c: str, sig: Signature | None = None,
          callee_sigs: dict[int, Signature] | None = None, pinned_names: list[str] = (),
          timeout_ms: int = 60000) -> equiv.Result:
    arch: Arch = orig.arch
    pinned = {n: orig.functions[n].addr for n in pinned_names if n in orig.functions}
    rec = build.recompile(recovered_c, func, arch, pinned)
    a_addr, a_code = orig.function_bytes(func)
    return equiv.check(
        arch,
        equiv.Version(a_code, a_addr, f"original {func}"),
        equiv.Version(rec.code, rec.base, f"recovered {func}"),
        sig or Signature(),
        callee_sigs,
        rodata=binfmt.merged_rodata(orig, rec.image),
        timeout_ms=timeout_ms,
    )
