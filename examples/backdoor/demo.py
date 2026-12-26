"""The backdoor demo, live: does the shipped binary match its published source?

    uv run python examples/backdoor/demo.py                 # both targets, 2,000 random runs each
    uv run python examples/backdoor/demo.py --runs 500 --target x86_64-elf

We planted the backdoor ourselves (examples/backdoor/README.md). For each target this builds two originals the
way examples/generate.py does: the honest one from source/login.c (the published source) and the shipped one from
source/login-shipped.c (the same source plus a master password, of which only a hash is in the code). Then, with
the published source as the recovered C:

  * DrDoom's pipeline (pipeline.run, as examples/generate.py runs it) on the shipped binary: COUNTEREXAMPLE, whose
    input is the password, replayed in the emulator;
  * DrDoom's random testing alone on the same pair (verify.Pair.fuzz, the testing the pipeline does when it has no
    proof), --runs times;
  * the pipeline on the honest binary: PROVEN, and the certificate it wrote re-checked with the z3 command;
  * on an arm64 Mac, the arm64 originals called natively (ctypes): the x86-64 ELF can't run on a Mac, so for it the
    emulator replay is the only run.

Needs what examples/generate.py needs (clang, ld.lld, and Xcode's SDK for the arm64 Mach-O); no Ghidra, no model,
no API key. Nothing is written outside a temporary folder. The times printed are wall-clock times on this machine.
"""

from __future__ import annotations

import argparse
import ctypes
import os
import platform
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))            # examples/, for generate.py

import generate as gen                          # noqa: E402  (also puts the checkout on sys.path, for tests.fakes)
from rich.console import Console                # noqa: E402

from drdoom import pipeline                     # noqa: E402

PASSWORD = b"letmein!"                          # what we planted; the code holds only a hash of it
NAMES = {"x86_64-elf": "x86-64 ELF", "aarch64-macho": "arm64 Mach-O"}
con = Console(highlight=False, soft_wrap=True)


def token_text(v: int) -> str:
    raw = v.to_bytes(8, "little")
    text = raw.decode("ascii") if all(32 <= b < 127 for b in raw) else None
    return f"{v:#018x}" + (f' = "{text}" (its 8 bytes, little-endian)' if text else "")


def expected_token(user_id: int) -> int:
    """The published source's check_token, in Python: the token the server issues to user_id."""
    m = (1 << 64) - 1
    e = ((user_id << 32 | user_id) ^ 0x243F6A8885A308D3) * 0x9E3779B97F4A7C15 & m
    return e ^ (e >> 32)


def timed_pipeline(ex: gen.Example, image, out: Path):
    """generate's pipeline.run call, timed: the whole run (lint, recompile, ABI facts, proof, replay or the 200-run
    cross-check of a proof) and the proof alone (prove_u3)."""
    spent = []
    real = pipeline.prove_u3

    def clocked(*a, **kw):
        t = time.perf_counter()
        try:
            return real(*a, **kw)
        finally:
            spent.append(time.perf_counter() - t)
    pipeline.prove_u3 = clocked
    t0 = time.perf_counter()
    try:
        rep, proof = gen._run_pipeline(ex, image, out)
    finally:
        pipeline.prove_u3 = real
    return rep, proof, time.perf_counter() - t0, sum(spent)


def z3_cli(path: Path, *flags: str) -> str | None:
    z3 = shutil.which("z3")
    if z3 is None:
        return None
    return subprocess.run([z3, *flags, str(path)], capture_output=True, text=True, timeout=600).stdout


def native(dylib: Path, user_id: int, token: int) -> int | None:
    """check_token(user_id, token) in the arm64 dylib itself, called natively (arm64 macOS only)."""
    if sys.platform != "darwin" or platform.machine() != "arm64":
        return None
    f = ctypes.CDLL(str(dylib)).check_token
    f.argtypes, f.restype = [ctypes.c_uint32, ctypes.c_uint64], ctypes.c_int
    return f(user_id, token)


def run_target(target: str, runs: int, images, work: Path) -> dict:
    arch = "x86_64" if target.startswith("x86") else "arm64"
    honest = next(e for e in gen.EXAMPLES if e.directory == f"backdoor/honest-{arch}")
    shipped = next(e for e in gen.EXAMPLES if e.directory == f"backdoor/shipped-{arch}")
    con.print(f"\n[bold]{NAMES[target]}[/bold]")
    out: dict = {"target": target}

    con.print("  shipped binary vs published source")
    con.print("    DrDoom ................ ", end="")
    rep, proof, total, prove_s = timed_pipeline(shipped, images[(shipped.source, target)], work / f"shipped-{arch}")
    cx = proof.res.counterexample
    regs = proof.pair.arch.arg_regs
    uid, tok = cx.regs.get(regs[0], 0) & 0xFFFFFFFF, cx.regs.get(regs[1], 0)
    out.update(found=tok == int.from_bytes(PASSWORD, "little"), find_s=prove_s, find_total_s=total)
    con.print(f"[bold red]{pipeline.verdict_text(rep)}[/bold red]   "
              f"(proof {prove_s:.1f} s, whole check {total:.1f} s)")
    con.print(f"      token   = {token_text(tok)}")
    con.print(f"      user_id = {uid} (any user works; this is the one z3 picked)")
    con.print(f"      emulator replay: {'; '.join(rep.counterexample['replay'])}")
    query = work / f"shipped-{arch}.query.smt2"
    query.write_text(proof.res.smt2)
    model = z3_cli(query, "-model")
    if model is not None:
        name = f"in_{regs[1]}"
        lines = model.splitlines()
        val = next((lines[i + 1].strip().rstrip(")") for i, ln in enumerate(lines) if f"define-fun {name} " in ln), "?")
        con.print(f"      z3 command on the query: {lines[0] if lines else '?'}, {name} = {val}")

    con.print(f"    random testing alone, {runs:,} runs on the same pair ... ", end="")
    t = time.perf_counter()
    fz = proof.pair.fuzz(runs)
    out.update(fuzz_runs=fz.runs, fuzz_conclusive=fz.conclusive, fuzz_found=bool(fz.failure),
               fuzz_s=time.perf_counter() - t)
    said = (f"difference at run {fz.failing_run + 1}: {fz.failure}" if fz.failure
            else f"[bold]no difference[/bold] ({fz.conclusive} of {fz.runs} runs completed)")
    con.print(f"{said}   ({out['fuzz_s']:.1f} s)")

    con.print("  honest binary vs published source")
    con.print("    DrDoom ................ ", end="")
    rep_h, proof_h, total_h, prove_h = timed_pipeline(honest, images[(honest.source, target)], work / f"honest-{arch}")
    out.update(proven=rep_h.verdict, prove_s=prove_h, prove_total_s=total_h)
    con.print(f"[bold green]{pipeline.verdict_text(rep_h)}[/bold green]   "
              f"(proof {prove_h:.1f} s, whole check {total_h:.1f} s)")
    fz_h = rep_h.fuzz or {}
    con.print(f"      DrDoom's cross-check of the proof: {fz_h.get('conclusive')} of {fz_h.get('runs')} random runs "
              f"agree")
    answer = z3_cli(Path(rep_h.certificate))
    out["z3"] = answer.strip() if answer is not None else None
    con.print(f"      z3 command on the certificate {Path(rep_h.certificate).name}: "
              f"{out['z3'] if answer is not None else '(no z3 on PATH; try `uv run z3`)'}")

    if target == "aarch64-macho":
        legit = expected_token(42)
        rows = [(f"check_token({uid}, password)", uid, tok), ("check_token(42, password)", 42, tok),
                ("check_token(42, user 42's real token)", 42, legit)]
        got = [(label, native(images[(shipped.source, target)].path, u, t_),
                native(images[(honest.source, target)].path, u, t_)) for label, u, t_ in rows]
        if got[0][1] is None:
            con.print("  native run: skipped (needs an arm64 Mac)")
        else:
            con.print("  native run of the two arm64 dylibs (ctypes)")
            for label, s, h in got:
                con.print(f"    {label:<40} shipped {s}, honest {h}")
            out["native"] = got
    else:
        con.print("  native run: not possible here (an x86-64 Linux ELF on a Mac); the emulator replay above "
                  "is the run")
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--runs", type=int, default=2000, help="random-testing runs on each shipped binary (default 2000)")
    ap.add_argument("--target", choices=sorted(NAMES), action="append",
                    help="only this target (repeatable); default both")
    args = ap.parse_args()
    targets = args.target or ["x86_64-elf", "aarch64-macho"]
    if "aarch64-macho" in targets and sys.platform != "darwin":
        con.print("arm64 Mach-O needs macOS (Xcode's SDK); running x86-64 only")
        targets = [t for t in targets if t != "aarch64-macho"]

    con.print("[bold]examples/backdoor[/bold]: we planted a master password in the shipped build of a published "
              "login function.\nDoes each binary match its published source (source/login.c)?")
    work = Path(tempfile.mkdtemp(prefix="drdoom-backdoor-"))
    os.environ["DRDOOM_HOME"] = str(work / "home")
    try:
        chosen = [e for e in gen.EXAMPLES if e.directory.startswith("backdoor/") and e.target in targets]
        images = gen.build_originals(chosen, work)
        results = [run_target(t, args.runs, images, work) for t in targets]
    finally:
        shutil.rmtree(work, ignore_errors=True)

    con.print("\n[bold]Summary[/bold]")
    for r in results:
        con.print(f"  {NAMES[r['target']]:<13} random testing: "
                  f"{'found it' if r['fuzz_found'] else 'nothing'} in {r['fuzz_runs']:,} runs. "
                  f"DrDoom: {'the password' if r['found'] else 'a difference'} in {r['find_s']:.1f} s; "
                  f"honest build {r['proven']} in {r['prove_s']:.1f} s")
    ok = all(r["found"] and not r["fuzz_found"] and r["proven"] == pipeline.PROVEN and r["z3"] in ("unsat", None)
             for r in results)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
