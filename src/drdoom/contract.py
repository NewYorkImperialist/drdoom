"""Calling-convention facts about the original binary that decide how recovered code is built and compared.

For now only `abi_of`. The rest of the return-width plan (spike/RETURN-WIDTH-PLAN.md section 1: the bits a
declared type guarantees per ABI, and the label text for verdicts that rely on a declared type) lands here
later.
"""

from __future__ import annotations

from drdoom import binfmt

APPLE_ARM64, AAPCS64, SYSV = "apple-arm64", "aapcs64", "sysv"


def abi_of(image: binfmt.Image) -> str:
    """The calling convention the original's code follows: "apple-arm64" (arm64 Mach-O), "aapcs64" (arm64
    ELF, Linux) or "sysv" (x86-64; Apple's x86-64 convention is treated as SysV)."""
    if image.arch.name == "aarch64":
        return APPLE_ARM64 if image.fmt == "macho" else AAPCS64
    return SYSV
