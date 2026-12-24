"""Shared test setup.

- Mach-O test builds need macOS (Xcode's SDK via xcrun), so they skip elsewhere.
- Tiers: files marked `slow` (`pytestmark = pytest.mark.slow`) run nightly in CI, the rest on every push.
  `--fast-file-budget=S` fails the run when a test file outside the slow tier took more than S seconds, so a
  slow file can't sit in the fast tier unnoticed.
- `--shard=I/N` keeps whole test files for shard I of N (1-based). Files are dealt out by their seconds in
  tests/durations.json, longest first, each to the shard with the least time so far. The split depends only
  on the selected files and that table, so the N shards together run every selected test exactly once.
  `--write-durations=PATH` writes such a table (seconds per file) from the current run.
"""

from __future__ import annotations

import json
import os
import sys
from collections import defaultdict
from pathlib import Path

import pytest

MACHO_SKIP = "Mach-O test builds need macOS (the SDK from xcrun)"
DURATIONS = Path(__file__).with_name("durations.json")
# Seconds assumed for a test file that tests/durations.json doesn't list yet.
DEFAULT_FILE_SECONDS = 60.0

_file_seconds: dict[str, float] = defaultdict(float)
_slow_ids: set[str] = set()
_fast_files: set[str] = set()
_over_budget: list[tuple[str, float]] = []


def pytest_addoption(parser):
    g = parser.getgroup("drdoom")
    g.addoption("--shard", default=None, metavar="I/N",
                help="run only shard I of N (1-based): whole files, balanced by tests/durations.json")
    g.addoption("--fast-file-budget", type=float, default=None, metavar="SECONDS",
                help="fail the run if a test file outside the slow tier took longer than this")
    g.addoption("--write-durations", default=None, metavar="PATH",
                help="write the seconds each test file took to PATH (JSON), the format of tests/durations.json")


def pytest_configure(config):
    _use_session_temp_folder()
    # build.py refuses to compile without an OS sandbox. On a machine with none (Linux without bubblewrap
    # or Landlock), run the rest of the suite unsandboxed; tests/test_sandbox.py skips its attacks there.
    from drdoom import sandbox
    if sandbox.pick() == sandbox.NONE:
        os.environ[sandbox.OPT_OUT_ENV] = "1"


def file_of(nodeid: str) -> str:
    return nodeid.split("::", 1)[0]


def parse_shard(spec: str) -> tuple[int, int]:
    try:
        i, n = (int(x) for x in spec.split("/"))
    except ValueError:
        raise pytest.UsageError(f"--shard={spec}: want I/N, e.g. 2/4") from None
    if not 1 <= i <= n:
        raise pytest.UsageError(f"--shard={spec}: want I/N with 1 <= I <= N")
    return i, n


def assign_shards(files, seconds: dict[str, float], n: int) -> dict[str, int]:
    """File -> shard (1-based): longest file first, each to the least-loaded shard (ties: the lowest shard)."""
    load = [0.0] * n
    out = {}
    for f in sorted(set(files), key=lambda f: (-seconds.get(f, DEFAULT_FILE_SECONDS), f)):
        k = min(range(n), key=lambda j: (load[j], j))
        out[f] = k + 1
        load[k] += seconds.get(f, DEFAULT_FILE_SECONDS)
    return out


def load_durations() -> dict[str, float]:
    return json.loads(DURATIONS.read_text()) if DURATIONS.exists() else {}


# trylast: after `-m` and `-k` have deselected, so shards balance only what will run.
@pytest.hookimpl(trylast=True)
def pytest_collection_modifyitems(config, items):
    if sys.platform != "darwin":
        skip = pytest.mark.skip(reason=MACHO_SKIP)
        for item in items:
            if "macho" in item.nodeid:
                item.add_marker(skip)
    _slow_ids.update(it.nodeid for it in items if it.get_closest_marker("slow"))
    spec = config.getoption("--shard")
    if not spec:
        return
    i, n = parse_shard(spec)
    shard_of = assign_shards([file_of(it.nodeid) for it in items], load_durations(), n)
    keep = [it for it in items if shard_of[file_of(it.nodeid)] == i]
    drop = [it for it in items if shard_of[file_of(it.nodeid)] != i]
    if drop:
        config.hook.pytest_deselected(items=drop)
    items[:] = keep


def pytest_runtest_logreport(report):
    f = file_of(report.nodeid)
    _file_seconds[f] += report.duration
    if report.nodeid not in _slow_ids:
        _fast_files.add(f)


@pytest.hookimpl(tryfirst=True)
def pytest_sessionfinish(session):
    config = session.config
    path = config.getoption("--write-durations")
    if path:
        table = {f: round(s, 1) for f, s in sorted(_file_seconds.items())}
        Path(path).write_text(json.dumps(table, indent=1) + "\n")
    budget = config.getoption("--fast-file-budget")
    if budget is None:
        return
    _over_budget[:] = sorted((f, s) for f, s in _file_seconds.items() if f in _fast_files and s > budget)
    if _over_budget and session.exitstatus == pytest.ExitCode.OK:
        session.exitstatus = pytest.ExitCode.TESTS_FAILED


def pytest_terminal_summary(terminalreporter, config):
    if not _over_budget:
        return
    budget = config.getoption("--fast-file-budget")
    terminalreporter.section("fast tier over budget", red=True)
    for f, s in _over_budget:
        terminalreporter.write_line(f"{f}: {s:.0f} s, budget {budget:.0f} s. Mark the file slow "
                                    "(pytestmark = pytest.mark.slow) or make it faster.")


_SESSION_TMP: str | None = None


def _use_session_temp_folder():
    # Builds without a work folder (build._work_root) and tests/helpers.original make folders with
    # tempfile.mkdtemp and never delete them: one suite run left ~5,000 drdoom-* folders in the user temp
    # folder. Put every temp folder the suite makes inside one folder, removed when the run ends.
    global _SESSION_TMP
    import tempfile
    _SESSION_TMP = tempfile.mkdtemp(prefix="drdoom-tests-")
    tempfile.tempdir = _SESSION_TMP


def pytest_unconfigure(config):
    import shutil
    import tempfile
    if _SESSION_TMP is not None:
        tempfile.tempdir = None
        shutil.rmtree(_SESSION_TMP, ignore_errors=True)
