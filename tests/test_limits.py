"""Size and time limits on hostile inputs (security review F5): each failure says what to do."""

from __future__ import annotations

import struct
import time
from pathlib import Path

import pytest

from drdoom import binfmt, pipeline
from drdoom.arch import X86_64
from tests.helpers import original
from tests.test_prover import TARGET


@pytest.fixture(scope="module")
def elf():
    return original(TARGET, "x86_64-elf").path


def _patch_last_load(src: Path, dst: Path, memsz: int) -> Path:
    data = bytearray(src.read_bytes())
    phoff, = struct.unpack_from("<Q", data, 0x20)
    phentsize, phnum = struct.unpack_from("<HH", data, 0x36)
    loads = [phoff + i * phentsize for i in range(phnum) if struct.unpack_from("<I", data, phoff + i * phentsize)[0] == 1]
    struct.pack_into("<Q", data, loads[-1] + 40, memsz)            # p_memsz
    dst.write_bytes(bytes(data))
    return dst


def test_a_segment_asking_for_terabytes_is_refused_quickly(elf, tmp_path):
    bad = _patch_last_load(elf, tmp_path / "huge.elf", 0x1000_0000_0000)      # 16 TiB of zero fill
    t = time.monotonic()
    with pytest.raises(ValueError, match="MiB"):
        binfmt.load(bad)
    assert time.monotonic() - t < 5


def test_a_moderately_large_bss_still_loads(elf, tmp_path):
    ok = _patch_last_load(elf, tmp_path / "bss.elf", 32 << 20)
    assert max(len(s.data) for s in binfmt.load(ok).segments) >= 32 << 20


def test_file_size_limit(elf, monkeypatch):
    monkeypatch.setattr(binfmt, "MAX_FILE_BYTES", 1000)
    with pytest.raises(ValueError, match="larger than"):
        binfmt.load(elf)


def _img(rodata):
    return binfmt.Image(Path("x"), X86_64, [], rodata)


def test_merged_rodata_merges_overlaps_and_adjacent_runs():
    a = _img([(0x100, b"abcd"), (0x200, b"zz")])
    b = _img([(0x102, b"cdef"), (0x104, b"ef"), (0x202, b"y")])
    assert binfmt.merged_rodata(a, b) == [(0x100, b"abcdef"), (0x200, b"zzy")]
    with pytest.raises(ValueError, match="0x103"):
        binfmt.merged_rodata(a, _img([(0x102, b"cX")]))


def test_merged_rodata_is_not_per_byte():
    big = _img([(0x10_0000, bytes(range(256)) * (16 << 12))])       # 16 MiB
    t = time.monotonic()
    (run,) = binfmt.merged_rodata(big, big)
    assert len(run[1]) == 16 << 20 and time.monotonic() - t < 1.0


def test_c_source_size_is_capped_in_the_lint():
    from drdoom.scribe import ScribeOutput, ScribeRequest
    req = ScribeRequest(arch="x86_64", entry=0x1000, decompiled="", disassembly="", callees=(),
                        data_refs=(), strings=())
    huge = "int f(void) { return 0; }\n" + "/*" + "x" * pipeline.MAX_C_SOURCE + "*/\n"
    res = ScribeOutput(name="f", prototype="int f(void)", c_source=huge, globals=[], callees_used=[], notes="")
    (problem,) = pipeline.lint(req, res)
    assert "limit" in problem and f"{pipeline.MAX_C_SOURCE:,}" in problem
