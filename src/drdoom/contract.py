"""Calling-convention facts about the original binary that decide how recovered code is built and compared.

`abi_of`, and what policy U3 (spike/RETURN-WIDTH-PLAN.md) needs: the bytes a declared type guarantees per
ABI for return values and arguments, and the label text for verdicts that rely on a declared type.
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


# ------------------------------------------------------------------------------ return and argument widths
#
# Policy U3 (spike/RETURN-WIDTH-PLAN.md): the full register is compared first. Only if that fails, and the
# declared type says the differing bits are junk, is the function proven again at the declared width, and the
# verdict then carries a label naming the type it relies on. Never plain PROVEN.

PROVEN_ASSUMING, BOUNDED_ASSUMING = "PROVEN_ASSUMING", "BOUNDED_ASSUMING"


def strict_ret_bytes(declared: int) -> int:
    """Bytes of the return registers compared first: all of RAX/x0, and RDX/x1 too for a 9-16 byte value."""
    return 16 if declared > 8 else 8


def ret_bytes(declared: int, abi: str) -> int:
    """The bytes of the return value a declared type guarantees. Apple arm64 callees extend char/short
    results to 32 bits and Apple callers rely on it; Linux arm64 and x86-64 promise only the type's width."""
    if abi == APPLE_ARM64 and 0 < declared < 4:
        return 4
    return declared


def arg_bytes(declared: int, abi: str) -> int:
    """The bytes of a register argument a declared parameter type covers. Apple arm64 and x86-64 (clang)
    callers extend char/short arguments to 32 bits and callees rely on it; Linux arm64 does not."""
    if abi in (APPLE_ARM64, SYSV) and 0 < declared < 4:
        return 4
    return declared


def bits_text(nbytes: int, regs: tuple[str, ...]) -> str:
    """'bits 0..31 of RAX' for 4 bytes; two registers for 9-16 bytes; 'nothing in RAX' for 0."""
    if nbytes <= 0:
        return f"nothing in {regs[0]}"
    if nbytes <= 8:
        return f"bits 0..{8 * nbytes - 1} of {regs[0]}"
    return f"bits 0..63 of {regs[0]} and bits 0..{8 * (nbytes - 8) - 1} of {regs[1]}"


def label(verdict: str, assumes: list[str]) -> str:
    """'PROVEN (assumes return type int)' for PROVEN_ASSUMING; the verdict itself when nothing is assumed."""
    base = {PROVEN_ASSUMING: "PROVEN", BOUNDED_ASSUMING: "BOUNDED"}.get(verdict, verdict)
    return f"{base} (assumes {'; '.join(assumes)})" if assumes else verdict


def bounded_text(k: int) -> str:
    """The one wording of what BOUNDED (K=k) covers, used in every result, header and feedback."""
    # About the original's runs (equiv._original_bound), counted per instruction (symex.Executor._goto): nested
    # loops multiply, so "each loop runs at most K" alone would overstate it (loops-redteam F2).
    return (f"proven for every input on which no instruction of the original runs more than {k + 1} times (each "
            f"loop at most {k} iteration{'s' if k != 1 else ''}, an inner loop's counted over all trips of the outer "
            "one; where both versions call themselves, in each recursive call on its own); inputs that run longer "
            "are not covered by the proof")
