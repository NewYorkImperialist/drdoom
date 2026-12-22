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
    pinned = {n: orig.symbols[n] for n in pinned_names}
    rec = build.recompile(recovered_c, func, arch, pinned, base=build.recompile_base(orig))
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


def prove_and_replay(orig: binfmt.Image, func: str, recovered_c: str, sig: Signature,
                     callee_sigs: dict[int, Signature], pinned_names: list[str], fuzz: int = 200):
    """Prove, then check the verdict concretely: counterexamples must replay, PROVEN must survive fuzzing.

    Returns (result, replay_diffs, fuzz_failures).
    """
    import random

    from drdoom import replay

    arch = orig.arch
    pinned = {n: orig.symbols[n] for n in pinned_names}
    rec = build.recompile(recovered_c, func, arch, pinned, base=build.recompile_base(orig))
    a_addr, a_code = orig.function_bytes(func)
    res = equiv.check(arch, equiv.Version(a_code, a_addr, f"original {func}"),
                      equiv.Version(rec.code, rec.base, f"recovered {func}"), sig, callee_sigs,
                      rodata=binfmt.merged_rodata(orig, rec.image))
    # Both runs see the same initial memory, as in the prover: both images' read-only segments are mapped
    # in both runs; writable data (globals) comes from the scenario's memory, like the prover's mem0.
    shared = [(s.addr, s.data) for s in (*orig.segments, *rec.image.segments) if not s.writable]
    seg_a = seg_b = shared
    callees = set(callee_sigs)
    replay_diffs, fuzz_fail = [], []
    if res.counterexample is not None:
        sc = replay.scenario_from_counterexample(res.counterexample)
        code = [(a_addr, a_addr + len(a_code)), (rec.base, rec.base + len(rec.code))]
        replay_diffs = replay.run_pair(arch, sig, callee_sigs, callees, seg_a, a_addr, seg_b, rec.base, sc, code)
    if res.verdict == equiv.PROVEN:
        rng = random.Random(f"{arch.name}:{func}")
        for i in range(fuzz):
            sc = replay.random_scenario(arch, rng)
            d = replay.run_pair(arch, sig, callee_sigs, callees, seg_a, a_addr, seg_b, rec.base, sc)
            if d:
                fuzz_fail.append((i, d))
                break
    return res, replay_diffs, fuzz_fail
