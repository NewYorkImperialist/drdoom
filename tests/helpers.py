"""Test helpers: build an 'original' binary from C, recompile 'recovered' C, run the equivalence check."""

from __future__ import annotations

import subprocess
import sys
import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build, contract, equiv, verify
from drdoom.arch import AARCH64, X86_64, Arch
from drdoom.symex import Signature

TARGETS = {"aarch64-macho": (AARCH64, "macho"), "x86_64-elf": (X86_64, "elf"),
           "aarch64-elf": (AARCH64, "elf")}


def clang_major() -> int:
    """For tests whose premise is what a newer compiler emits (Ubuntu 24.04's default clang is 18)."""
    out = subprocess.run([build.clang(), "-dM", "-E", "-x", "c", "/dev/null"], capture_output=True, text=True).stdout
    for line in out.splitlines():
        if line.startswith("#define __clang_major__"):
            return int(line.split()[2])
    return 0


def original(c_source: str, target: str) -> binfmt.Image:
    arch, fmt = TARGETS[target]
    if fmt == "macho" and sys.platform != "darwin":
        pytest.skip("Mach-O test builds need macOS (the SDK from xcrun)")
    work = Path(tempfile.mkdtemp(prefix="drdoom-orig-"))
    src = work / "orig.c"
    src.write_text(c_source)
    out = work / ("orig.dylib" if fmt == "macho" else "orig.elf")
    build.build_original(src, arch, out, fmt)
    return binfmt.load(out)


def _pair(orig: binfmt.Image, func: str, recovered_c: str, sig: Signature | None,
          callee_sigs: dict[int, Signature] | None, pinned_names, abi: str | None = None) -> verify.Pair:
    """abi: as `build.recompile`; None = the original's own (`contract.abi_of`), as the pipeline does."""
    pinned = {n: orig.symbols[n] for n in pinned_names}
    rec = build.recompile(recovered_c, func, orig.arch, pinned, base=build.recompile_base(orig),
                          abi=contract.abi_of(orig) if abi is None else abi)
    a_addr, a_code = orig.function_bytes(func)
    return verify.Pair(orig, a_addr, a_code, rec, sig or Signature(), callee_sigs or {}, func)


def prove(orig: binfmt.Image, func: str, recovered_c: str, sig: Signature | None = None,
          callee_sigs: dict[int, Signature] | None = None, pinned_names: list[str] = (),
          timeout_ms: int | None = None, abi: str | None = None) -> equiv.Result:
    return _pair(orig, func, recovered_c, sig, callee_sigs, pinned_names, abi).prove(timeout_ms)


def prove_and_replay(orig: binfmt.Image, func: str, recovered_c: str, sig: Signature,
                     callee_sigs: dict[int, Signature], pinned_names: list[str], fuzz: int = 200,
                     abi: str | None = None):
    """Prove, then check the verdict concretely: counterexamples must replay, PROVEN must survive fuzzing.

    Returns (result, replay_diffs, fuzz_failures), with the same concrete setup the pipeline uses
    (verify.Pair).
    """
    pair = _pair(orig, func, recovered_c, sig, callee_sigs, pinned_names, abi)
    res = pair.prove()
    replay_diffs = pair.replay(res.counterexample) if res.counterexample is not None else []
    fuzz_fail = []
    if res.verdict == equiv.PROVEN:
        rep = pair.fuzz(fuzz, seed=f"{orig.arch.name}:{func}")
        if not rep.ok:
            fuzz_fail.append((rep.failing_run, rep.failure, rep.scenario))
    return res, replay_diffs, fuzz_fail
