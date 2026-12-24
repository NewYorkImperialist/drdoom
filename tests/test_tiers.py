"""The CI split (tests/conftest.py): shards cover every file once, and tests/durations.json stays in step."""

from __future__ import annotations

from pathlib import Path

import pytest

from tests.conftest import DURATIONS, assign_shards, load_durations, parse_shard

TESTS = Path(__file__).parent


def _slow_files() -> set[str]:
    """Test files that mark the whole module, or some of their tests, slow."""
    return {f"tests/{p.name}" for p in TESTS.glob("test_*.py")
            if p.name != Path(__file__).name and "pytest.mark.slow" in p.read_text()}


@pytest.mark.parametrize("n", [1, 2, 3, 4, 7])
def test_shards_cover_each_file_once(n):
    seconds = load_durations()
    files = sorted(seconds) + ["tests/test_not_timed_yet.py"]
    shard_of = assign_shards(files, seconds, n)
    assert sorted(shard_of) == sorted(files)
    assert set(shard_of.values()) <= set(range(1, n + 1))
    assert assign_shards(list(reversed(files)), seconds, n) == shard_of


@pytest.mark.parametrize("n", [2, 3, 4])
def test_shards_balance_by_time(n):
    """Longest first to the least-loaded shard: no two shards differ by more than the longest file."""
    seconds = load_durations()
    shard_of = assign_shards(seconds, seconds, n)
    loads = [sum(s for f, s in seconds.items() if shard_of[f] == k) for k in range(1, n + 1)]
    assert max(loads) - min(loads) <= max(seconds.values())


@pytest.mark.parametrize("spec", ["0/2", "3/2", "x/2", "2", "1/2/3"])
def test_bad_shard_spec(spec):
    with pytest.raises(pytest.UsageError):
        parse_shard(spec)


def test_durations_lists_every_slow_file():
    """Shards balance by tests/durations.json; a slow file missing from it would be dealt out blind."""
    missing = _slow_files() - set(load_durations())
    assert not missing, (f"add these to {DURATIONS.name} (pytest -m slow --write-durations=PATH, then copy "
                         f"their seconds over): {sorted(missing)}")


def test_durations_names_only_files_that_exist():
    stale = {f for f in load_durations() if not (TESTS.parent / f).exists()}
    assert not stale, f"remove from {DURATIONS.name}: {sorted(stale)}"
