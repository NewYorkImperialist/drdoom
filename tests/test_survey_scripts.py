"""The prover-only survey scripts (spike/zlib, spike/lzma, spike/survey3) still run on current code.

Each is imported and run on one small function, x86_64-elf, with the smallest settings: the original library
is built in the compiler sandbox from the vendored source, the function is recompiled, proved and fuzzed.
The vendored sources are not in git (each script's docstring says where to put them); a test whose source is
missing is skipped. Slow: each builds a whole library first (zlib ~10 s, liblzma ~1 min).
"""

from __future__ import annotations

import importlib
import sys
from contextlib import contextmanager
from pathlib import Path

import pytest

SPIKE = Path(__file__).resolve().parent.parent / "spike"


@contextmanager
def survey_script(folder: str):
    """spike/<folder>/survey.py imported as `survey`, with its folder first on sys.path: the spawned workers
    unpickle `survey._worker` by name, so they must find the same file."""
    d = str(SPIKE / folder)
    saved = sys.modules.pop("survey", None)
    sys.path.insert(0, d)
    importlib.invalidate_caches()
    try:
        yield importlib.import_module("survey")
    finally:
        sys.path.remove(d)
        sys.modules.pop("survey", None)
        if saved is not None:
            sys.modules["survey"] = saved


def _one(report: dict, name: str) -> dict:
    rows = report["functions"]
    assert [r["name"] for r in rows] == [name], rows
    return rows[0]


def test_sample_counts_are_prefixes_of_one_order():
    with survey_script("zlib") as s:
        names = [f"f{i}" for i in range(50)]
        assert s.sample_spec("3") == 3 and s.sample_spec("0.3") == 0.3
        three, five = s.take_sample(names, 3), s.take_sample(names, 5)
        assert len(three) == 3 and three < five
        assert s.take_sample(names, None) == s.take_sample(names, 1.0) == set(names)
        assert s.take_sample(names, 1) != set(names)
        with pytest.raises(Exception):
            s.sample_spec("0")


@pytest.mark.slow
def test_zlib_survey_one_function(tmp_path, monkeypatch):
    with survey_script("zlib") as s:
        if not s.VENDOR.is_dir():
            pytest.skip(f"zlib source not at {s.VENDOR}")
        monkeypatch.setattr(s, "OUT", tmp_path)
        [report] = s.main(["--target", "x86_64-elf", "--functions", "zlibVersion", "--jobs", "1",
                           "--wall-s", "120", "--fuzz", "2"])
        assert _one(report, "zlibVersion")["verdict"] in ("PROVEN", "BOUNDED")
        assert (tmp_path / "x86_64-elf.only.json").exists()


@pytest.mark.slow
def test_lzma_survey_one_function(tmp_path, monkeypatch):
    with survey_script("lzma") as s:
        if not s.VENDOR.is_dir():
            pytest.skip(f"xz source not at {s.VENDOR}")
        monkeypatch.setattr(s, "OUT", tmp_path)
        [report] = s.main(["--target", "x86_64-elf", "--functions", "lzma_version_number", "--jobs", "1",
                           "--wall-s", "120", "--fuzz", "2"])
        assert _one(report, "lzma_version_number")["verdict"] in ("PROVEN", "BOUNDED")


@pytest.mark.slow
def test_survey3_one_function(tmp_path, monkeypatch):
    with survey_script("survey3") as s:
        monkeypatch.setattr(s, "LIB", "jsmn")
        if not s.vendor().is_dir():
            pytest.skip(f"jsmn source not at {s.vendor()}")
        monkeypatch.setattr(s, "OUT", tmp_path)
        [report] = s.main(["--lib", "jsmn", "--target", "x86_64-elf", "--functions", "jsmn_init", "--jobs", "1",
                           "--wall-s", "120", "--fuzz", "2"])
        assert _one(report, "jsmn_init")["verdict"] in ("PROVEN", "BOUNDED")
