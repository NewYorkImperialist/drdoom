"""Test helpers: build an 'original' binary from C, recompile 'recovered' C, run the equivalence check."""

from __future__ import annotations

import sys
import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build, equiv, verify
from drdoom.arch import AARCH64, X86_64, Arch
from drdoom.symex import Signature

TARGETS = {"aarch64-macho": (AARCH64, "macho"), "x86_64-elf": (X86_64, "elf")}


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
          callee_sigs: dict[int, Signature] | None, pinned_names) -> verify.Pair:
    pinned = {n: orig.symbols[n] for n in pinned_names}
    rec = build.recompile(recovered_c, func, orig.arch, pinned, base=build.recompile_base(orig))
    a_addr, a_code = orig.function_bytes(func)
    return verify.Pair(orig, a_addr, a_code, rec, sig or Signature(), callee_sigs or {}, func)


def prove(orig: binfmt.Image, func: str, recovered_c: str, sig: Signature | None = None,
          callee_sigs: dict[int, Signature] | None = None, pinned_names: list[str] = (),
          timeout_ms: int = 60000) -> equiv.Result:
    return _pair(orig, func, recovered_c, sig, callee_sigs, pinned_names).prove(timeout_ms)


def prove_and_replay(orig: binfmt.Image, func: str, recovered_c: str, sig: Signature,
                     callee_sigs: dict[int, Signature], pinned_names: list[str], fuzz: int = 200):
    """Prove, then check the verdict concretely: counterexamples must replay, PROVEN must survive fuzzing.

    Returns (result, replay_diffs, fuzz_failures), with the same concrete setup the pipeline uses
    (verify.Pair).
    """
    pair = _pair(orig, func, recovered_c, sig, callee_sigs, pinned_names)
    res = pair.prove()
    replay_diffs = pair.replay(res.counterexample) if res.counterexample is not None else []
    fuzz_fail = []
    if res.verdict == equiv.PROVEN:
        rep = pair.fuzz(fuzz, seed=f"{orig.arch.name}:{func}")
        if not rep.ok:
            fuzz_fail.append((rep.failing_run, rep.failure, rep.scenario))
    return res, replay_diffs, fuzz_fail
