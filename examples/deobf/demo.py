"""The deobfuscation demo, live: C a blind Claude run wrote for scrambled functions, checked against the machine code.

    uv run python examples/deobf/demo.py                    # both targets, 2,000 random runs per wrong rewrite
    uv run python examples/deobf/demo.py --runs 500 --target x86_64-elf

We scrambled five small functions by hand (source/obfuscated.c; examples/deobf/README.md). One Claude run, told never to
read that source, wrote C for them from the stripped binary (source/claude-<name>.c: below a header comment, the C
exactly as that run submitted it).
For four of them, and each target, this builds the original from source/obfuscated.c the way examples/generate.py does
and runs:

  * DrDoom's pipeline (pipeline.run, as examples/generate.py runs it) on Claude's C: PROVEN, and the certificate it
    wrote re-checked with the z3 command;
  * the pipeline on a believable wrong rewrite we wrote (source/wrong-<name>.c): COUNTEREXAMPLE, with the input and the
    emulator's replay of both versions on it;
  * DrDoom's random testing alone on the wrong rewrite (verify.Pair.fuzz, the testing the pipeline does when it has no
    proof), --runs times.

The fifth function, a multiply hidden in a formula of ANDs and ORs, is not run: in the blind run its check took about
32 minutes and the prover gave no answer (README, "What this shows, and what it doesn't").

Needs what examples/generate.py needs (clang, ld.lld, and Xcode's SDK for the arm64 Mach-O); no Ghidra, no model,
no API key. Nothing is written outside a temporary folder (and the --json file, if you name one). The times printed
are wall-clock times on this machine.
"""

from __future__ import annotations

import argparse
import json
import os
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
from rich.markup import escape                  # noqa: E402

from drdoom import pipeline                     # noqa: E402

NAMES = {"x86_64-elf": "Intel Linux (x86-64 ELF)", "aarch64-macho": "Apple Silicon (arm64 Mach-O)"}
TRIGGERS = (0x3FFFFFFF, 0x40000001, 0xBFFFFFFF, 0xC0000001)    # the four a with a * a == 0x80000001 (mod 2^32)
KEY, WRONG_KEY = 0xE66B7A5D, 0xE66B7B5D


def _s32(v: int) -> int:
    return v - (1 << 32) if v >> 31 else v


# name: (what the scrambling is, the C's parameters (name, signed), what the wrong rewrite is, does the
# counterexample land where the wrong rewrite is wrong?)
CASES = {
    "add_or_magic": ("a + b behind three branches that look dead", [("a", False), ("b", False)],
                     "return a + b", lambda v: v[0] in TRIGGERS),
    "check_key": ("a key check whose constants are computed at run time", [("key", False)],
                  "key == 0xe66b7b5d, one bit off", lambda v: v[0] in (KEY, WRONG_KEY)),
    "add32": ("a 32-bit add, widened, as two layers of AND/OR/XOR identities", [("a", True), ("b", True)],
              "(int64_t)a + b, added in 64 bits", lambda v: not -2**31 <= _s32(v[0]) + _s32(v[1]) < 2**31),
    "clamp_i32": ("a clamp flattened into a six-state dispatcher loop", [("value", True), ("lo", True), ("hi", True)],
                  "the two tests in the other order", lambda v: _s32(v[1]) > _s32(v[2])),
}
WHERE = {"add_or_magic": "a is one of the four values in Claude's list", "check_key": "key is one of the two keys",
         "add32": "the 32-bit sum overflows", "clamp_i32": "lo > hi"}
con = Console(highlight=False, soft_wrap=True)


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


def z3_cli(path: Path) -> str | None:
    z3 = shutil.which("z3")
    if z3 is None:
        return None
    try:
        return subprocess.run([z3, str(path)], capture_output=True, text=True, timeout=600).stdout.strip()
    except subprocess.TimeoutExpired:
        return "(no answer from the z3 command in 10 minutes)"


def code_size(code: bytes, arch) -> int:
    """The function's bytes without the alignment padding after it (an arm64 Mach-O symbol's size runs to the next
    symbol, nops included)."""
    pad = b"\x1f\x20\x03\xd5" if arch.name == "aarch64" else b"\xcc"
    while code.endswith(pad):
        code = code[:-len(pad)]
    return len(code)


def shown_args(name: str, cx, arch) -> tuple[str, list[int]]:
    params = CASES[name][1]
    vals = [cx.regs.get(r, 0) & 0xFFFFFFFF for r in arch.arg_regs[:len(params)]]
    text = ", ".join(f"{p} = {_s32(v)}" if signed else f"{p} = {v:#x}" for (p, signed), v in zip(params, vals))
    return text, vals


def run_case(name: str, target: str, runs: int, images, work: Path) -> dict:
    arch_tag = "x86_64" if target.startswith("x86") else "arm64"
    examples = gen.deobf_examples(target)
    claude = next(e for e in examples if e.directory == f"deobf/{name}-claude-{arch_tag}")
    wrong = next(e for e in examples if e.directory == f"deobf/{name}-wrong-{arch_tag}")
    image = images[(claude.source, target)]
    what, _, wrong_text, lands = CASES[name]
    out: dict = {"case": name, "target": target}

    rep, proof, total, prove_s = timed_pipeline(claude, image, work / f"{name}-claude-{arch_tag}")
    arch = proof.pair.arch
    out.update(orig_bytes=code_size(proof.pair.code, arch), claude_bytes=code_size(proof.pair.rec.code, arch),
               claude=rep.verdict, claude_shown=pipeline.verdict_text(rep),
               claude_prove_s=prove_s, claude_total_s=total)
    con.print(f"  [bold]{name}[/bold]: {what}; the scrambled function is {out['orig_bytes']} bytes, Claude's C "
              f"compiles to {out['claude_bytes']}")
    con.print(f"    Claude's C ... [bold green]{pipeline.verdict_text(rep)}[/bold green]   "
              f"(proof {prove_s:.1f} s, whole check {total:.1f} s)")
    if name == "clamp_i32":
        con.print("      (before the G18 fix, DrDoom wrongly rejected this correct C on the stripped binary, in the "
                  "blind run; README)")
    fz = rep.fuzz or {}
    answer = z3_cli(Path(rep.certificate)) if rep.certificate else None
    out.update(cross_check=f"{fz.get('conclusive')}/{fz.get('runs')}", z3=answer)
    con.print(f"      cross-check: {fz.get('conclusive')} of {fz.get('runs')} random runs agree; z3 command on the "
              f"certificate: {answer if answer is not None else '(no z3 on PATH; try `uv run z3`)'}")

    rep_w, proof_w, total_w, prove_w = timed_pipeline(wrong, image, work / f"{name}-wrong-{arch_tag}")
    out.update(wrong=rep_w.verdict, wrong_prove_s=prove_w, wrong_total_s=total_w)
    con.print(f"    wrong rewrite ({escape(wrong_text)}) ... [bold red]{pipeline.verdict_text(rep_w)}[/bold red]   "
              f"(proof {prove_w:.1f} s, whole check {total_w:.1f} s)")
    cx = proof_w.res.counterexample
    text, vals = shown_args(name, cx, proof_w.pair.arch)
    out.update(input=text, lands=bool(lands(vals)), replayed=bool((rep_w.counterexample or {}).get("replayed")))
    con.print(f"      input: {text}" + (f"   ({WHERE[name]})" if out["lands"] else ""))
    con.print(f"      emulator replay: {'; '.join(rep_w.counterexample['replay'])}")

    con.print(f"    random testing alone, {runs:,} runs on the wrong rewrite ... ", end="")
    t = time.perf_counter()
    fr = proof_w.pair.fuzz(runs)
    out.update(fuzz_runs=fr.runs, fuzz_conclusive=fr.conclusive, fuzz_found=bool(fr.failure),
               fuzz_run=fr.failing_run + 1 if fr.failure else None, fuzz_s=time.perf_counter() - t)
    said = (f"difference at run {out['fuzz_run']}" if fr.failure
            else f"[bold]no difference[/bold] ({fr.conclusive} of {fr.runs} runs completed)")
    con.print(f"{said}   ({out['fuzz_s']:.1f} s)")
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--runs", type=int, default=2000, help="random-testing runs on each wrong rewrite (default 2000)")
    ap.add_argument("--target", choices=sorted(NAMES), action="append",
                    help="only this target (repeatable); default both")
    ap.add_argument("--json", type=Path, help="also write the measured numbers to this file")
    args = ap.parse_args()
    targets = args.target or ["x86_64-elf", "aarch64-macho"]
    if "aarch64-macho" in targets and sys.platform != "darwin":
        con.print("arm64 Mach-O needs macOS (Xcode's SDK); running x86-64 only")
        targets = [t for t in targets if t != "aarch64-macho"]

    con.print("[bold]examples/deobf[/bold]: small functions we scrambled by hand. A Claude run told not to read "
              "the source wrote\nreadable C for them from the stripped binary; DrDoom checks that C, and a believable "
              "wrong rewrite of each.")
    work = Path(tempfile.mkdtemp(prefix="drdoom-deobf-"))
    os.environ["DRDOOM_HOME"] = str(work / "home")
    results = []
    try:
        chosen = [e for t in targets for e in gen.deobf_examples(t)]
        images = gen.build_originals(chosen, work)
        for t in targets:
            con.print(f"\n[bold]{NAMES[t]}[/bold]")
            results += [run_case(name, t, args.runs, images, work) for name in CASES]
    finally:
        shutil.rmtree(work, ignore_errors=True)

    con.print("\n[bold]Summary[/bold]: on each wrong rewrite, random testing alone, and the time DrDoom's proof step took "
              "to find an input")
    for name in CASES:
        rows = [r for r in results if r["case"] == name]
        said = "; ".join(f"{'x86-64' if r['target'].startswith('x86') else 'arm64'} "
                         + (f"found at run {r['fuzz_run']}" if r["fuzz_found"] else f"nothing in {r['fuzz_runs']:,} runs")
                         + f", DrDoom {r['wrong_prove_s']:.1f} s" for r in rows)
        con.print(f"  {name:<13} {said}")
    con.print("  hidden multiply: not run here (README: Claude's C is a * b; no proof, a solver limit)")
    if args.json:
        args.json.write_text(json.dumps(results, indent=1) + "\n")
    ok = all(r["claude"] in (pipeline.PROVEN, pipeline.PROVEN_ASSUMING) and r["z3"] in ("unsat", None)
             and r["wrong"] == pipeline.COUNTEREXAMPLE and r["replayed"] and r["lands"] for r in results)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
