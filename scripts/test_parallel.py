"""Run the test suite as several pytest processes at once, one test file per process.

    uv run python scripts/test_parallel.py -j 3                 # everything, three files at a time
    uv run python scripts/test_parallel.py -j 3 -m "not slow"   # extra arguments go to every pytest run
    uv run python scripts/test_parallel.py -j 2 tests/test_recursion.py tests/test_loops.py

Every file runs in its own new pytest process, the longest files first (seconds from the last run here,
kept in .drdoom/test-durations.json, else tests/durations.json), and the next file starts as soon as a
process is free. The tests themselves are the same as in a plain `pytest` run: the same files, options and
fixtures, each file in one process as in a serial run. A fresh process per file also keeps memory down: one
long serial run grows to 1-2 GB, as caches and the solver's memory build up over thousands of tests.

Guards for a machine with little memory and disk (8 GB, swap on a nearly full disk):
- a new file starts only while the machine has --start-mem GB of memory free (else it waits for one to end);
- the whole run stops (exit 3) if free disk falls below --min-disk GB, before swap fills the disk.

Prints each file's result as it ends, then the failures (the tail of each failed file's output) and the
totals. Exit status: 0 if every file passed, 1 if any test failed, 3 if the disk guard stopped the run.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOCAL_TABLE = ROOT / ".drdoom" / "test-durations.json"
CI_TABLE = ROOT / "tests" / "durations.json"
DEFAULT_SECONDS = 60.0
OK_CODES = (0, 5)           # 5: no test selected in that file (e.g. -m slow on a fast file)


def free_disk_gb(path: Path = ROOT) -> float:
    return shutil.disk_usage(path).free / 2**30


def free_mem_gb() -> float:
    """Memory the system can hand out without swapping: free + inactive + speculative pages (macOS),
    MemAvailable (Linux)."""
    if sys.platform == "darwin":
        out = subprocess.run(["vm_stat"], capture_output=True, text=True).stdout
        page = int(re.search(r"page size of (\d+)", out).group(1))
        pages = {m.group(1): int(m.group(2)) for m in re.finditer(r"Pages (\w+):\s+(\d+)", out)}
        return sum(pages.get(k, 0) for k in ("free", "inactive", "speculative")) * page / 2**30
    try:
        for line in Path("/proc/meminfo").read_text().splitlines():
            if line.startswith("MemAvailable:"):
                return int(line.split()[1]) / 2**20
    except OSError:
        pass
    return float("inf")


def load_seconds() -> dict[str, float]:
    table: dict[str, float] = {}
    for path in (CI_TABLE, LOCAL_TABLE):            # the local table (this machine) wins
        try:
            table.update(json.loads(path.read_text()))
        except (OSError, ValueError):
            pass
    return table


def summary_counts(log: str) -> dict[str, int]:
    """pytest's last line, '3 passed, 1 skipped in 2.0s' -> {'passed': 3, 'skipped': 1}."""
    lines = [ln for ln in log.splitlines() if ln.strip()]
    for ln in reversed(lines[-5:]):
        found = re.findall(r"(\d+) (passed|failed|errors?|skipped|xfailed|xpassed|deselected)", ln)
        if found:
            return {k if not k.startswith("error") else "error": int(n) for n, k in found}
    return {}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("-j", "--jobs", type=int, default=3, help="pytest processes at once (default 3)")
    ap.add_argument("--start-mem", type=float, default=1.5, metavar="GB",
                    help="start another file only while this much memory is free (default 1.5)")
    ap.add_argument("--min-disk", type=float, default=1.2, metavar="GB",
                    help="stop the run if free disk falls below this (default 1.2)")
    ap.add_argument("--logs", type=Path, default=None, help="folder for each file's output (default: a new temp folder)")
    args, rest = ap.parse_known_args(argv)
    given = [a for a in rest if a.endswith(".py") and Path(a).is_file()]
    passthrough = [a for a in rest if a not in given]
    files = [Path(a).resolve().relative_to(ROOT).as_posix() for a in given]
    if not files:
        files = sorted(f"tests/{p.name}" for p in (ROOT / "tests").glob("test_*.py"))
    seconds = load_seconds()
    todo = sorted(files, key=lambda f: (-seconds.get(f, DEFAULT_SECONDS), f))
    logs = args.logs or Path(tempfile.mkdtemp(prefix="drdoom-parallel-"))
    logs.mkdir(parents=True, exist_ok=True)
    print(f"{len(todo)} files, {args.jobs} at a time; output in {logs}", flush=True)

    running: dict[str, tuple[subprocess.Popen, float, Path]] = {}
    results: dict[str, tuple[int, float, dict[str, int]]] = {}
    measured: dict[str, float] = {}
    stopped = ""
    t0 = time.monotonic()
    try:
        while todo or running:
            for f, (p, start, log) in list(running.items()):
                if p.poll() is None:
                    continue
                del running[f]
                text = log.read_text(errors="replace")
                took = time.monotonic() - start
                results[f] = (p.returncode, took, summary_counts(text))
                dfile = log.with_suffix(".durations.json")
                try:
                    measured.update(json.loads(dfile.read_text()))
                except (OSError, ValueError):
                    pass
                mark = "ok  " if p.returncode in OK_CODES else "FAIL"
                counts = ", ".join(f"{n} {k}" for k, n in results[f][2].items())
                print(f"{mark} {took:7.0f}s  {f}  ({counts or f'exit {p.returncode}'})", flush=True)
            if free_disk_gb() < args.min_disk:
                stopped = f"free disk fell below {args.min_disk} GB"
                break
            while todo and len(running) < args.jobs and (not running or free_mem_gb() >= args.start_mem):
                f = todo.pop(0)
                log = logs / (f.replace("/", "_") + ".log")
                cmd = [sys.executable, "-m", "pytest", "-q", "-p", "no:cacheprovider",
                       f"--write-durations={log.with_suffix('.durations.json')}", *passthrough, f]
                with open(log, "w") as fh:
                    p = subprocess.Popen(cmd, cwd=ROOT, stdout=fh, stderr=subprocess.STDOUT)
                running[f] = (p, time.monotonic(), log)
            time.sleep(1)
    except KeyboardInterrupt:
        stopped = "interrupted"
    if stopped:
        # SIGINT first, so each pytest removes its temp folder (tests/conftest.py), then SIGKILL.
        for p, _, _ in running.values():
            p.send_signal(signal.SIGINT)
        deadline = time.monotonic() + 20
        for p, _, _ in running.values():
            try:
                p.wait(max(0.1, deadline - time.monotonic()))
            except subprocess.TimeoutExpired:
                p.kill()
        print(f"\nSTOPPED: {stopped}; {len(running)} files cut short, {len(todo)} not started", flush=True)

    if measured:
        try:
            table = json.loads(LOCAL_TABLE.read_text())
        except (OSError, ValueError):
            table = {}
        table.update(measured)
        LOCAL_TABLE.parent.mkdir(exist_ok=True)
        LOCAL_TABLE.write_text(json.dumps(dict(sorted(table.items())), indent=1) + "\n")

    failed = [f for f, (rc, _, _) in results.items() if rc not in OK_CODES]
    for f in failed:
        log = logs / (f.replace("/", "_") + ".log")
        print(f"\n==== {f} ({log})")
        print("\n".join(log.read_text(errors="replace").splitlines()[-40:]))
    total: dict[str, int] = {}
    for _, _, counts in results.values():
        for k, n in counts.items():
            total[k] = total.get(k, 0) + n
    wall = time.monotonic() - t0
    cpu = sum(took for _, took, _ in results.values())
    print(f"\n{', '.join(f'{n} {k}' for k, n in total.items())} in {wall:.0f} s "
          f"({wall / 60:.0f} min; {cpu / 60:.0f} min of file time); {len(failed)} files failed")
    if stopped:
        return 3
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
