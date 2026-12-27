"""The patch-diff demo, live: which functions did a security fix change, and what input shows the change?

    uv run python examples/patchdiff/demo.py                  # both targets, 2,000 random runs on the changed one
    uv run python examples/patchdiff/demo.py --target x86_64-elf --runs 500

cJSON 1.7.18 fixed CVE-2024-31755 in cJSON_SetValuestring (examples/patchdiff/README.md). For each target this
builds both releases the way examples/generate.py does, then, for each function generate.py has an example of,
hands DrDoom's pipeline (pipeline.run, as generate.py runs it) the 1.7.18 machine code as the original and the
function's 1.7.17 source as the recovered C:

  * PROVEN: the release didn't change what the function does (the certificate is re-checked with the z3 command);
  * COUNTEREXAMPLE: it did, and the input the solver found shows how, replayed in the emulator;
  * on the changed function, DrDoom's random testing alone on the same pair (verify.Pair.fuzz), --runs times;
  * on an arm64 Mac, cJSON_SetValuestring of both arm64 builds called natively (ctypes, in a child process, since
    one of them is expected to crash). The x86-64 build is a Linux program and can't run on a Mac.

Needs what examples/generate.py needs (clang, ld.lld, and Xcode's SDK for the arm64 Mach-O); no Ghidra, no model,
no API key. Nothing is written outside a temporary folder. The times printed are wall-clock times on this machine.
"""

from __future__ import annotations

import argparse
import os
import platform
import shutil
import subprocess
import sys
import tempfile
import textwrap
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))            # examples/, for generate.py

import generate as gen                          # noqa: E402  (also puts the checkout on sys.path)
from rich.console import Console                # noqa: E402

from drdoom import binfmt, build, pipeline, replay  # noqa: E402
from patchdiff import cjson                     # noqa: E402

NAMES = {"x86_64-elf": "x86-64 ELF", "aarch64-macho": "arm64 Mach-O"}
CHANGED = next(f.name for f in cjson.FUNCTIONS if f.changed)
con = Console(highlight=False, soft_wrap=True)


def timed_pipeline(ex: gen.Example, image, out: Path):
    """generate's pipeline.run call, timed: the whole run and the proof alone (prove_u3)."""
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
    return subprocess.run([z3, str(path)], capture_output=True, text=True, timeout=600).stdout.strip()


def read_le(cx, addr: int, n: int) -> int:
    """n bytes of the counterexample's starting memory at addr, little-endian."""
    return int.from_bytes(bytes(cx.mem.get(addr + i, cx.mem_default) for i in range(n)), "little")


def call_text(image: binfmt.Image, target: int, args: tuple[int, ...]) -> str:
    name = {a: n for n, a in image.symbols.items()}.get(target)
    if name is None:
        return f"a function pointer ({target:#x})"
    return f"strlen({'NULL' if args[0] == 0 else hex(args[0])})" if name == "strlen" else f"{name}({args[0]:#x}, ...)"


def describe_counterexample(proof, image: binfmt.Image) -> list[str]:
    """The solver's input and what each version does with it, in words (from the emulator's replay)."""
    cx = proof.res.counterexample
    r0, r1 = proof.pair.arch.arg_regs[:2]
    obj, vs = cx.regs.get(r0, 0), cx.regs.get(r1, 0)
    typ, ovs = read_le(cx, obj + 24, 4), read_le(cx, obj + 32, 8)
    lines = [f"input: valuestring = {vs:#x}{' (NULL)' if vs == 0 else ''}; object = {obj:#x}, an item of type "
             f"{typ:#x}{' (cJSON_String)' if typ & 0xff == 0x10 else ''} whose own valuestring is {ovs:#x}"]
    _, ra, rb = proof.pair._run(replay.scenario_from_counterexample(cx))
    for who, run in (("1.7.18 machine code", ra), ("1.7.17 source     ", rb)):
        if run.events:
            more = len(run.events) - 1
            did = f"calls {call_text(image, *run.events[0])} first" + (f" ({more} more call{'s' if more > 1 else ''} after it)" if more else "")
        else:
            did = "calls nothing"
        lines.append(f"{who}: {did}; returns {run.regs.get(proof.pair.arch.ret_reg, 0):#x}")
    return lines


def where_runs_differ(pair, image: binfmt.Image, scenario) -> str:
    """The calls and arguments in which random testing's two runs differ, when they make the same calls."""
    _, ra, rb, _ = pair._run_u3(scenario)
    if len(ra.events) != len(rb.events) or any(a[0] != b[0] for a, b in zip(ra.events, rb.events)):
        return ""
    names = {a: n for n, a in image.symbols.items()}
    parts = [f"argument {j + 1} ({pair.arch.arg_regs[j]}) of call {i + 1} of {len(ra.events)}, "
             + (f"to {names[a[0]]}" if a[0] in names else "a call through a function pointer")
             for i, (a, b) in enumerate(zip(ra.events, rb.events)) for j, (x, y) in enumerate(zip(a[1], b[1]))
             if x != y]
    return "; ".join(parts)


NATIVE = textwrap.dedent("""\
    import ctypes, sys
    class Item(ctypes.Structure):
        _fields_ = [("next", ctypes.c_void_p), ("prev", ctypes.c_void_p), ("child", ctypes.c_void_p),
                    ("type", ctypes.c_int), ("valuestring", ctypes.c_char_p), ("valueint", ctypes.c_int),
                    ("valuedouble", ctypes.c_double), ("string", ctypes.c_char_p)]
    f = ctypes.CDLL(sys.argv[1]).cJSON_SetValuestring
    f.argtypes, f.restype = [ctypes.POINTER(Item), ctypes.c_char_p], ctypes.c_char_p
    buf = ctypes.create_string_buffer(b"apple", 16)
    item = Item(type=16)
    item.valuestring = ctypes.cast(buf, ctypes.c_char_p)
    r = f(ctypes.byref(item), None if sys.argv[2] == "NULL" else sys.argv[2].encode())
    print("NULL" if r is None else '"' + r.decode() + '"')
""")


def native(dylib: Path, value: str) -> str | None:
    """cJSON_SetValuestring(item, value) in the arm64 dylib itself, item a string item holding "apple"; in a
    child process, which may crash (arm64 macOS only)."""
    if sys.platform != "darwin" or platform.machine() != "arm64":
        return None
    p = subprocess.run([sys.executable, "-I", "-c", NATIVE, str(dylib), value], capture_output=True, text=True,
                       timeout=60)
    if p.returncode < 0:
        import signal
        return f"crashed ({signal.Signals(-p.returncode).name})"
    return f"returned {p.stdout.strip()}" if p.returncode == 0 else f"failed: {p.stderr.strip()[-200:]}"


def run_target(target: str, runs: int, images, old_image: binfmt.Image, work: Path) -> dict:
    arch = "x86_64" if target.startswith("x86") else "arm64"
    chosen = [e for e in gen.EXAMPLES if e.directory.startswith(f"patchdiff/{arch}/")]
    new_image = images[(cjson.release(cjson.NEW), target)]
    same = [n for n in new_image.functions if n in old_image.functions
            and new_image.function_bytes(n)[1] == old_image.function_bytes(n)[1]]
    con.print(f"\n[bold]{NAMES[target]}[/bold]  (bytes: {len(new_image.functions) - len(same)} of "
              f"{len(new_image.functions)} functions differ between the two builds)")
    out: dict = {"target": target, "functions": {}}
    for ex in chosen:
        f = cjson.BY_NAME[ex.function]
        bytes_same = ex.function in same
        con.print(f"  {ex.function:<27} source {'changed' if f.changed else 'same   '}  "
                  f"bytes {'same  ' if bytes_same else 'differ'}  ", end="")
        rep, proof, total, prove_s = timed_pipeline(ex, new_image, work / arch / ex.function)
        style = "bold red" if rep.verdict == pipeline.COUNTEREXAMPLE else "bold green"
        con.print(f"[{style}]{pipeline.verdict_text(rep)}[/{style}]  (proof {prove_s:.1f} s, whole check "
                  f"{total:.1f} s)")
        row = {"verdict": rep.verdict, "prove_s": prove_s, "total_s": total, "bytes_same": bytes_same}
        if rep.verdict in pipeline.CERTIFIED:
            answer = z3_cli(Path(rep.certificate))
            row["z3"] = answer
            con.print(f"      z3 command on the certificate: {answer if answer is not None else '(no z3 on PATH)'}")
        if rep.verdict == pipeline.COUNTEREXAMPLE:
            cx = proof.res.counterexample
            row["valuestring"] = cx.regs.get(proof.pair.arch.arg_regs[1], 0)
            for line in describe_counterexample(proof, new_image):
                con.print(f"      {line}")
            con.print(f"      emulator replay: {'; '.join(rep.counterexample['replay'])[:200]} ...")
            con.print(f"    random testing alone, {runs:,} runs on the same pair ... ", end="")
            t = time.perf_counter()
            fz = proof.pair.fuzz(runs)
            row.update(fuzz_runs=fz.runs, fuzz_s=time.perf_counter() - t, fuzz_found=bool(fz.failure))
            if fz.failure:
                vs = fz.scenario.regs.get(proof.pair.arch.arg_regs[1], 0)
                row["fuzz_null"] = vs == 0
                what = ("valuestring = NULL: the same case" if vs == 0 else
                        f"valuestring = {vs:#x}, not NULL, so not the fix's case")
                con.print(f"a difference at run {fz.failing_run + 1} ({what})   ({row['fuzz_s']:.1f} s)")
                where = "" if vs == 0 else where_runs_differ(proof.pair, new_image, fz.scenario)
                if where:
                    row["fuzz_where"] = where
                    con.print(f"      both make the same calls; they differ only in {where}")
                con.print(f"      {'; '.join(fz.failure)[:200]} ...")
            else:
                con.print(f"no difference ({fz.conclusive} of {fz.runs} runs completed)   ({row['fuzz_s']:.1f} s)")
        out["functions"][ex.function] = row
    if target == "aarch64-macho":
        old_dylib = old_image.path
        rows = [(v, native(old_dylib, v), native(new_image.path, v)) for v in ("pie", "NULL")]
        if rows[0][1] is None:
            con.print("  native run: skipped (needs an arm64 Mac)")
        else:
            con.print('  native run of cJSON_SetValuestring(item, value) in both arm64 builds, item holding "apple"')
            for v, o, n in rows:
                shown = '"pie"' if v == "pie" else "NULL"
                con.print(f"    value = {shown:<6} 1.7.17: {o:<20} 1.7.18: {n}")
            out["native"] = rows
    else:
        con.print("  native run: not possible here (an x86-64 Linux program on a Mac); the emulator replay above is "
                  "the run")
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--runs", type=int, default=2000, help="random-testing runs on the changed function (default 2000)")
    ap.add_argument("--target", choices=sorted(NAMES), action="append",
                    help="only this target (repeatable); default both")
    args = ap.parse_args()
    targets = args.target or ["x86_64-elf", "aarch64-macho"]
    if "aarch64-macho" in targets and sys.platform != "darwin":
        con.print("arm64 Mach-O needs macOS (Xcode's SDK); running x86-64 only")
        targets = [t for t in targets if t != "aarch64-macho"]

    con.print("[bold]examples/patchdiff[/bold]: cJSON 1.7.18 fixed CVE-2024-31755 in cJSON_SetValuestring.\n"
              "Each line checks a function's 1.7.17 source against its 1.7.18 machine code. PROVEN: the release "
              "didn't change\nwhat it does. COUNTEREXAMPLE: it did, and the input shows how.")
    work = Path(tempfile.mkdtemp(prefix="drdoom-patchdiff-"))
    os.environ["DRDOOM_HOME"] = str(work / "home")
    t0 = time.perf_counter()
    try:
        chosen = [e for e in gen.EXAMPLES if e.directory.startswith("patchdiff/") and e.target in targets]
        images = gen.build_originals(chosen, work)
        results = []
        for t in targets:
            arch, fmt = gen.TARGETS[t]
            src = cjson.amalgamate(cjson.release(cjson.OLD), work / "old" / "cjson-1.7.17.c")
            old = binfmt.load(build.build_original(
                src, arch, work / "old" / t / ("cjson-1.7.17.dylib" if fmt == "macho" else "cjson-1.7.17.elf"), fmt))
            results.append(run_target(t, args.runs, images, old, work))
    finally:
        shutil.rmtree(work, ignore_errors=True)

    con.print(f"\n[bold]Summary[/bold] ({time.perf_counter() - t0:.0f} s in all)")
    for r in results:
        fs = r["functions"]
        proven = [n for n, x in fs.items() if x["verdict"] == pipeline.PROVEN]
        c = fs[CHANGED]
        fuzz = (f"no difference in {c.get('fuzz_runs', 0):,} runs" if not c.get("fuzz_found") else
                f"the NULL input at run {c['fuzz_runs']}" if c.get("fuzz_null") else
                f"stopped at run {c['fuzz_runs']} on a difference that isn't the fix's case")
        con.print(f"  {NAMES[r['target']]:<13} PROVEN unchanged: {len(proven)} of {len(fs) - 1}. {CHANGED}: "
                  f"{c['verdict']}, valuestring = {c.get('valuestring', 0):#x}, in {c['prove_s']:.1f} s. "
                  f"Random testing: {fuzz}")
    ok = all(all(x["verdict"] == pipeline.PROVEN and x.get("z3") in ("unsat", None)
                 for n, x in r["functions"].items() if n != CHANGED)
             and r["functions"][CHANGED]["verdict"] == pipeline.COUNTEREXAMPLE
             and r["functions"][CHANGED]["valuestring"] == 0 for r in results)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
