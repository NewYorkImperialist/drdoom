"""Gaps between the listed functions in the code sections: padding (nop, int3, zero fill) or unlisted code."""

from __future__ import annotations

import subprocess

import pytest

from drdoom import build, gaps, mcp_server
from tests.fakes import fake_analyze
from tests.helpers import original
from tests.test_mcp import call
from tests.test_mcp_ux import isolated_home  # noqa: F401 - autouse: a temporary DRDOOM_HOME
from tests.test_pipeline import ALL, FAST
from tests.test_prover import TARGET

NOP = bytes.fromhex("1f2003d5")


def reader(base: int, data: bytes):
    def read(addr: int, n: int) -> bytes:
        return data[addr - base:addr - base + n]
    return read


def test_arm64_nop_gap_is_padding():
    # f1 at 0x400-0x404, 15 nops, f2 at 0x440-0x450: the gap the arm64 spike run asked about.
    data = b"\xc0\x03\x5f\xd6" + NOP * 15 + b"\xc0\x03\x5f\xd6" * 4
    [g] = gaps.find_gaps(reader(0x400, data), "aarch64", [(0x400, 0x450)], [(0x400, 0x404), (0x440, 0x450)])
    assert (g.start, g.end, g.padding) == (0x404, 0x440, True)
    assert g.text == "padding (60 bytes of nop)"


def test_arm64_gap_with_an_instruction_is_unlisted_code():
    data = b"\xc0\x03\x5f\xd6" + NOP * 3 + b"\x00\x04\x00\x91" + NOP * 4 + b"\xc0\x03\x5f\xd6"
    [g] = gaps.find_gaps(reader(0x400, data), "aarch64", [(0x400, 0x428)], [(0x400, 0x404), (0x424, 0x428)])
    assert not g.padding and g.text == "unlisted code (32 bytes)"


@pytest.mark.parametrize("hexbytes, kinds", [
    ("90", ("nop",)), ("cccccc", ("int3",)), ("6690", ("nop",)), ("0f1f00", ("nop",)), ("0f1f4000", ("nop",)),
    ("0f1f440000", ("nop",)), ("660f1f440000", ("nop",)), ("0f1f8000000000", ("nop",)),
    ("0f1f840000000000", ("nop",)), ("662e0f1f840000000000", ("nop",)), ("66662e0f1f840000000000", ("nop",)),
    ("0f1f4000cc00", ("nop", "int3", "zero bytes"))])
def test_x86_padding_forms(hexbytes, kinds):
    assert gaps.padding_kinds(bytes.fromhex(hexbytes), "x86_64") == kinds


@pytest.mark.parametrize("hexbytes", ["c3", "4889f8", "0f1f", "0f1f48", "90c3"])
def test_x86_code_is_not_padding(hexbytes):
    assert gaps.padding_kinds(bytes.fromhex(hexbytes), "x86_64") is None


def test_summary_says_whether_the_list_is_complete():
    pad = gaps.Gap(0x404, 0x440, True, ("nop",))
    code = gaps.Gap(0x500, 0x520, False)
    assert gaps.summary([pad], 0) == ("Between the listed functions the code sections hold only padding: 1 gap of "
                                      "padding (60 bytes of nop in all). The list covers all the code.")
    s = gaps.summary([pad, code], 2)
    assert "1 run of unlisted code (32 bytes in all; besides 1 gap of padding" in s
    assert "0x500-0x520: unlisted code (32 bytes)" in s and "0x404" not in s
    assert "2 thunks or import stubs" in s
    assert gaps.summary([], 0) == "The listed functions cover every byte of the code sections."


@pytest.fixture(scope="module")
def x86():
    return original(TARGET, "x86_64-elf")


def _open(x86, tmp_path, names):
    store = mcp_server.Store(analyze=fake_analyze(x86, names), options=FAST, out_root=tmp_path)

    async def steps(c):
        o = await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "o"})
        return o, await c.call_tool("drdoom_status", {"binary": str(x86.path)})
    return call(mcp_server.create_server(store), steps)


def test_open_reports_alignment_between_all_functions_as_padding(x86, tmp_path):
    every = sorted(x86.functions, key=lambda n: x86.functions[n].addr)
    opened, status = _open(x86, tmp_path, every)
    assert opened.structured_content["gaps"] == []                 # only unlisted code is listed
    assert opened.structured_content["padding_gaps"]["count"] > 0
    assert "hold only padding" in opened.structured_content["message"]
    assert "The list covers all the code." in status.structured_content["coverage"]


def test_open_reports_functions_ghidra_did_not_list_as_unlisted_code(x86, tmp_path):
    opened, _ = _open(x86, tmp_path, ALL)          # is_pow2, sat16, ... are left out of the analysis
    rows = opened.structured_content["gaps"]
    pow2 = x86.functions["is_pow2"].addr
    hit = [r for r in rows if int(r["start"], 16) <= pow2 < int(r["end"], 16)]
    assert hit and hit[0]["size"] == int(hit[0]["end"], 16) - int(hit[0]["start"], 16)
    assert "of unlisted code" in opened.structured_content["message"]
    assert f"{hit[0]['start']}-{hit[0]['end']}: unlisted code" in opened.structured_content["message"]


def test_an_elf_without_a_section_table_reports_its_executable_segments(x86, tmp_path):
    # llvm-objcopy --strip-sections drops the section table. The gap report then had no code range at all, so
    # drdoom_open said nothing about code no function covers (G19). lld puts .text alone in its R+X segment.
    bare = tmp_path / "no-sections.elf"
    subprocess.run([build.tool("llvm-objcopy"), "--strip-sections", str(x86.path), str(bare)], check=True)
    assert gaps.exec_sections(bare) == gaps.exec_sections(x86.path) != []
    store = mcp_server.Store(analyze=fake_analyze(x86, ALL), options=FAST, out_root=tmp_path)

    async def steps(c):
        return await c.call_tool("drdoom_open", {"binary": str(bare), "out_dir": "o"})
    opened = call(mcp_server.create_server(store), steps)
    pow2 = x86.functions["is_pow2"].addr
    assert any(int(r["start"], 16) <= pow2 < int(r["end"], 16) for r in opened.structured_content["gaps"])
    assert "of unlisted code" in opened.structured_content["message"]


def test_the_cli_warning_line_names_the_first_runs_of_unlisted_code():
    pad = gaps.Gap(0x10, 0x20, True, ("nop",))
    code = [gaps.Gap(0x100 * i, 0x100 * i + 0x10, False) for i in range(1, 6)]
    assert gaps.warning([]) == gaps.warning([pad]) == ""
    one = gaps.warning([pad, code[0]])
    assert one == ("the code sections hold 1 run of unlisted code (16 bytes in all, at 0x100-0x110). Ghidra found "
                   "no function there, so the results don't cover that code.")
    many = gaps.warning([pad, *code])
    assert "5 runs of unlisted code (80 bytes in all, at 0x100-0x110, 0x200-0x210, 0x300-0x310, ...)" in many


def test_unlisted_runs_skip_padding_and_need_a_section_table(x86, tmp_path):
    funcs = fake_analyze(x86, ALL)(x86.path)
    runs = gaps.unlisted(x86.path, x86, funcs)
    pow2 = x86.functions["is_pow2"].addr
    assert runs and all(not g.padding for g in runs) and any(g.start <= pow2 < g.end for g in runs)
    assert gaps.unlisted(x86.path, x86, fake_analyze(x86, sorted(x86.functions))(x86.path)) == []
    junk = tmp_path / "junk.bin"
    junk.write_bytes(b"not an executable")
    assert gaps.unlisted(junk, x86, funcs) == []
