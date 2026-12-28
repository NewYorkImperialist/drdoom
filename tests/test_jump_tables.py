"""Jump tables Ghidra's switch analysis skips in a stripped binary (gap G18).

In a stripped build of a flattened state machine, Ghidra's constant propagation reaches the dispatch `jmp`
before its switch analyzer does, follows only the loop's first trip and leaves one or two computed references on
the jump. The switch analyzer skips any jump that already has a computed reference, so the function's body
stopped short and its case blocks were code no function owns. drdoom took the jump into them for a tail call
and blamed a correct C (a false COUNTEREXAMPLE). decompile._recover_jump_tables now has the decompiler recover
such tables after auto-analysis and applies Ghidra's own DecompilerSwitchAnalysisCmd, and regrows a body over
code its computed jumps already reach.

One module fixture analyzes x86-64 builds of tests/fixtures/flatten.c four times with real Ghidra: stripped and
unstripped as drdoom did before the fix (cached under ANALYSIS_VERSION 1), and both again now (in the same
project folder, so the old cache must not be reused). Skipped unless PyGhidra and a Ghidra install are found
(see tests/test_decompile.py).

Measured but not tested here: on aarch64 clang -O2 builds the same tables (adr/ldrb/add/br) without the
first-trip problem when the dispatch has a bounds check, and when it has none (every state a constant, as in
mix_flat) neither Ghidra nor its decompiler can bound the table, so this pass does not change it.
"""

from __future__ import annotations

import asyncio
import contextlib
import logging
import re
import struct
import subprocess
from pathlib import Path
from types import SimpleNamespace

import pytest

from drdoom import binfmt, build, gaps
from drdoom import decompile as dc
from drdoom.arch import X86_64
from tests.test_decompile import GHIDRA, needs_ghidra

pytestmark = needs_ghidra

FLATTEN = Path(__file__).parent / "fixtures" / "flatten.c"
FUNCS = ["sum_first", "clamp_flat", "mix_flat", "pick", "twice", "tail_reg", "run_all"]
CLAMP = "#include <stdint.h>\nint clamp_flat(int v, int lo, int hi)\n{\n    if (v < lo)\n        return lo;\n" \
        "    if (v > hi)\n        return hi;\n    return v;\n}\n"
# Tests hi first: differs from the original when lo > hi.
CLAMP_SWAPPED = "#include <stdint.h>\nint clamp_flat(int v, int lo, int hi)\n{\n    if (v > hi)\n" \
                "        return hi;\n    if (v < lo)\n        return lo;\n    return v;\n}\n"
_RECOVERED = re.compile(r"recovered the jump table at (0x[0-9a-f]+)")
_REGREW = re.compile(r"regrew the body of (\S+)")


@contextlib.contextmanager
def _recording(seen: list[int], regrown: list[str] | None = None):
    """Collect the switch addresses _recover_jump_tables reports while analysis runs (and the functions whose
    bodies it regrew)."""
    class H(logging.Handler):
        def emit(self, record):
            msg = record.getMessage()
            if m := _RECOVERED.search(msg):
                seen.append(int(m.group(1), 16))
            if regrown is not None and (m := _REGREW.search(msg)):
                regrown.append(m.group(1))
    logger = logging.getLogger(dc.__name__)
    handler, level = H(), logger.level
    logger.addHandler(handler)
    logger.setLevel(logging.INFO)
    try:
        yield
    finally:
        logger.removeHandler(handler)
        logger.setLevel(level)


def _tables(image: binfmt.Image, name: str) -> dict[int, set[int]]:
    """{jump address: targets} for each `jmp qword ptr [8*reg + table]` in the function, the table read from
    the image: the 8-byte entries from `table` on, while they point into the function."""
    f = image.functions[name]
    code = image.read(f.addr, f.size)
    out: dict[int, set[int]] = {}
    for i in range(len(code) - 6):
        if code[i:i + 2] == b"\xff\x24" and code[i + 2] & 0xC7 == 0xC5:     # SIB: scale 8, no base, disp32
            table = struct.unpack_from("<i", code, i + 3)[0]
            targets = set()
            for k in range(256):
                try:
                    t = struct.unpack("<Q", image.read(table + 8 * k, 8))[0]
                except (KeyError, ValueError):     # past the end of the segment
                    break
                if not f.addr <= t < f.addr + f.size:
                    break
                targets.add(t)
            start = i - 1 if i and code[i - 1] & 0xF0 == 0x40 else i            # a REX prefix
            out[f.addr + start] = targets
    return out


def _inside(addr: int, body) -> bool:
    return any(lo <= addr < hi for lo, hi in body)


def _unlisted(image: binfmt.Image, funcs) -> list[gaps.Gap]:
    """Code bytes no function's body covers (not padding), as drdoom_open reports them."""
    covered = [r for f in funcs.values() for r in f.body]
    return [g for g in gaps.find_gaps(image.read, image.arch.name, gaps.exec_sections(image.path), covered)
            if not g.padding]


def _old_analysis(binary: Path, root: Path):
    """analyze() as drdoom ran it before the fix: no recovery pass, cached under ANALYSIS_VERSION 1."""
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(dc, "ANALYSIS_VERSION", 1)
        mp.setattr(dc, "_recover_jump_tables", lambda *a, **k: 0)
        return dc.analyze(binary, GHIDRA, project_dir=root)


@pytest.fixture(scope="module")
def flat(tmp_path_factory):
    work = tmp_path_factory.mktemp("flatten")
    unstripped = build.build_original(FLATTEN, X86_64, work / "flatten.elf", "elf")
    stripped = build.strip(unstripped, work / "stripped.elf")
    root = work / "projects"
    before = _old_analysis(stripped, root)
    recovered: list[int] = []
    with _recording(recovered):
        after = dc.analyze(stripped, GHIDRA, project_dir=root)
    plain_before = _old_analysis(unstripped, root)
    recovered_unstripped: list[int] = []
    regrown_unstripped: list[str] = []
    with _recording(recovered_unstripped, regrown_unstripped):
        plain = dc.analyze(unstripped, GHIDRA, project_dir=root)
    image = binfmt.load(unstripped)
    return SimpleNamespace(image=image, stripped=stripped, stripped_image=binfmt.load(stripped), root=root,
                           before=before, after=after, plain_before=plain_before, plain=plain,
                           recovered=recovered, recovered_unstripped=recovered_unstripped,
                           regrown_unstripped=regrown_unstripped, at={n: image.functions[n].addr for n in FUNCS})


def test_the_fixture_reproduces_g18_without_the_fix(flat):
    clamp = flat.at["clamp_flat"]
    (targets,) = _tables(flat.image, "clamp_flat").values()
    assert len(targets) >= 6
    assert [t for t in targets if not _inside(t, flat.before[clamp].body)]
    lo, hi = clamp, clamp + flat.image.functions["clamp_flat"].size
    assert [g for g in _unlisted(flat.stripped_image, flat.before) if lo <= g.start < hi]


@pytest.mark.parametrize("name", ["clamp_flat", "mix_flat"])
def test_stripped_body_holds_every_table_target(flat, name):
    body = flat.after[flat.at[name]].body
    tables = _tables(flat.image, name)
    assert tables
    for jump, targets in tables.items():
        assert _inside(jump, body)
        assert all(_inside(t, body) for t in targets), (hex(jump), [hex(t) for t in targets], body)
    # The same body Ghidra gives the unstripped build, where switch analysis ran first.
    assert body == flat.plain[flat.at[name]].body


def test_no_unlisted_code_is_left(flat):
    assert _unlisted(flat.stripped_image, flat.after) == []
    assert _unlisted(flat.image, flat.plain) == []


def test_only_the_skipped_tables_are_recovered(flat):
    sizes = {n: flat.image.functions[n].size for n in FUNCS}
    clamp_jump = next(iter(_tables(flat.image, "clamp_flat")))
    assert clamp_jump in flat.recovered
    for a in flat.recovered:
        assert any(flat.at[n] <= a < flat.at[n] + sizes[n] for n in ("clamp_flat", "mix_flat")), hex(a)


def test_unstripped_build_changes_only_where_ghidra_left_code_out(flat):
    # Ghidra's switch analysis runs first there, so there is no table to recover. Only mix_flat changes: even
    # with symbols, Ghidra leaves the blocks behind its copied one-target dispatch jumps out of the body
    # (constant propagation adds those references after the body is computed), and the pass regrows it.
    assert flat.recovered_unstripped == []
    assert flat.regrown_unstripped == ["mix_flat"]
    assert _unlisted(flat.image, flat.plain_before)
    for n in FUNCS:
        if n != "mix_flat":
            assert flat.plain[flat.at[n]].body == flat.plain_before[flat.at[n]].body, n


@pytest.mark.parametrize("name", ["clamp_flat", "pick", "tail_reg", "twice"])
def test_unstripped_bodies_match_the_symbols(flat, name):
    f = flat.image.functions[name]
    body = flat.plain[f.addr].body
    assert body[0][0] == f.addr and max(hi for _, hi in body) <= f.addr + f.size


@pytest.mark.parametrize("name", ["pick", "tail_reg", "twice"])
def test_resolved_switch_and_single_target_jump_are_unchanged(flat, name):
    a = flat.at[name]
    assert flat.after[a].body == flat.before[a].body == flat.plain[a].body
    assert flat.after[a].callees == flat.before[a].callees


def test_pick_keeps_ghidras_own_switch(flat):
    ((jump, targets),) = _tables(flat.image, "pick").items()
    assert jump not in flat.recovered
    assert all(_inside(t, flat.before[flat.at["pick"]].body) for t in targets)


def test_tail_call_through_a_register_stays_a_tail_call(flat):
    # `jmp rax` to twice: Ghidra calls it a computed call (a tail call), so it isn't a candidate; twice stays
    # its own function and is not pulled into tail_reg.
    t, tw = flat.at["tail_reg"], flat.at["twice"]
    assert tw in flat.after and not _inside(tw, flat.after[t].body)


def test_a_project_cached_by_the_old_analysis_is_analysed_again(flat):
    assert dc.ANALYSIS_VERSION >= 2
    sha = dc.sha256_file(flat.stripped)[:24]       # "u": find_unreferenced, "p": param_id
    old, new = flat.root / f"{sha}-v1up", flat.root / f"{sha}-{dc._settings_tag(True, True)}"
    assert old.is_dir() and new.is_dir() and old != new
    clamp = flat.at["clamp_flat"]
    assert flat.before[clamp].body != flat.after[clamp].body
    assert flat.recovered          # the pass ran for the new tag, not the old project reused


def _prove(flat, tmp_path, monkeypatch, *sources: str) -> list[dict]:
    """drdoom_prove each C for clamp_flat in the stripped build, through an in-process MCP client."""
    from mcp import Client

    from drdoom import mcp_server
    from tests.test_pipeline import FAST
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    stripped = str(flat.stripped)
    store = mcp_server.Store(options=FAST, analyze=lambda b: dc.analyze(b, GHIDRA, project_dir=flat.root),
                             out_root=tmp_path)
    store.open(stripped, "out")        # Ghidra on the main thread (cached by the fixture)
    args = {"binary": stripped, "function": f"{flat.at['clamp_flat']:#x}", "name": "clamp_flat",
            "prototype": "int clamp_flat(int v, int lo, int hi)"}

    async def steps():
        async with Client(mcp_server.create_server(store), raise_exceptions=True) as c:
            await c.call_tool("drdoom_open", {"binary": stripped, "out_dir": "out"})
            return [(await c.call_tool("drdoom_prove", {**args, "c_source": src})).structured_content
                    for src in sources]

    return asyncio.run(steps())


def test_prove_through_mcp_on_the_stripped_build(flat, tmp_path, monkeypatch):
    """End to end: the correct C is PROVEN, and a wrong one still gets a replayed COUNTEREXAMPLE."""
    wrong, right = _prove(flat, tmp_path, monkeypatch, CLAMP_SWAPPED, CLAMP)
    assert wrong["verdict"] == "COUNTEREXAMPLE", wrong
    assert wrong["counterexample"]["replayed"], wrong
    assert right["verdict"] == "PROVEN", right


def test_before_the_fix_the_correct_c_could_not_pass(flat, tmp_path, monkeypatch):
    # The old cached project (Ghidra's short body): the jump into the case blocks looked like a tail call into
    # code inside another function, which the prover refuses. Random testing blamed the correct C for it until
    # its runs that reach such code said nothing (verify.Pair.fuzz refused_blind, red team G18 O1): UNKNOWN now,
    # still no proof.
    monkeypatch.setattr(dc, "ANALYSIS_VERSION", 1)
    monkeypatch.setattr(dc, "_recover_jump_tables", lambda *a, **k: 0)
    (right,) = _prove(flat, tmp_path, monkeypatch, CLAMP)
    assert right["verdict"] == "UNKNOWN" and "refused" in right["message"], right


# -- a table entry into code that is not the switch's function's own (G18-M1) -----------------------------------

# Appended to clang's assembly for flatten.c. victim is a function the program calls through a pointer in .data
# (`callbacks`); last follows it so victim is not in the last bytes of .text. FX instead points the entry into the
# middle of a victim placed last.
_FY_TAIL = """
	.text
	.p2align 4
	.globl	victim
	.type	victim,@function
victim:
	leal	(%rdi,%rdi,2), %eax
	addl	$7, %eax
	retq
	.size	victim, .-victim
	.p2align 4
	.globl	last
	.type	last,@function
last:
	movl	%edi, %eax
	imull	%esi, %eax
	subl	$3, %eax
	retq
	.size	last, .-last

	.data
	.p2align 3
	.globl	callbacks
callbacks:
	.quad	victim
"""
_FX_TAIL = """
	.text
	.globl	victim
	.type	victim,@function
victim:
	leal	(%rdi,%rdi,2), %eax
.Lvmid:
	addl	$7, %eax
	retq
	.size	victim, .-victim
"""


def _flatten_with_table_entry(work: Path, name: str, entry: str, tail: str) -> Path:
    """flatten.c built through clang's assembly, with entry 1 of clamp_flat's jump table (a state its loop never
    reaches) replaced by `entry`, and `tail` appended; linked as build_original links. The unstripped ELF."""
    s = work / f"{name}.s"
    subprocess.run([build.clang(), f"--target={X86_64.clang_target_elf}", *build.COMMON_CFLAGS, "-fno-pic",
                    *X86_64.extra_cflags, "-S", "-o", str(s), str(FLATTEN)], check=True)
    asm = s.read_text()
    head, table = asm.split(".LJTI1_0:\n", 1)
    rows = table.split("\n")
    assert rows[0].strip().startswith(".quad") and rows[1].strip().startswith(".quad"), rows[:2]
    rows[1] = f"\t.quad\t{entry}"
    s.write_text(head + ".LJTI1_0:\n" + "\n".join(rows) + tail)
    obj, elf = work / f"{name}.o", work / f"{name}.elf"
    subprocess.run([build.clang(), f"--target={X86_64.clang_target_elf}", "-c", "-o", str(obj), str(s)], check=True)
    subprocess.run([build.tool("ld.lld"), *build.LLD_FLAGS, "--entry=0", "-o", str(elf), str(obj)], check=True)
    return elf


@pytest.fixture(scope="module")
def foreign(tmp_path_factory):
    work = tmp_path_factory.mktemp("foreign-case")
    out = {}
    for name, entry, tail in (("fy", "victim", _FY_TAIL), ("fx", ".Lvmid", _FX_TAIL)):
        unstripped = _flatten_with_table_entry(work, name, entry, tail)
        stripped = build.strip(unstripped, work / f"{name}-stripped.elf")
        root = work / f"projects-{name}"
        with pytest.MonkeyPatch.context() as mp:       # the G18 pass without the guard (cached under version 98)
            mp.setattr(dc, "ANALYSIS_VERSION", 98)
            mp.setattr(dc, "_keep_foreign_cases", lambda *a, **k: 0)
            mp.setattr(dc, "_foreign", lambda *a, **k: False)
            unguarded = dc.analyze(stripped, GHIDRA, project_dir=root)
        out[name] = SimpleNamespace(image=binfmt.load(unstripped), stripped_image=binfmt.load(stripped),
                                    unguarded=unguarded, after=dc.analyze(stripped, GHIDRA, project_dir=root))
    return SimpleNamespace(**out)


def test_a_function_called_through_a_pointer_is_not_taken_into_the_switch(foreign):
    """FY: entry 1 of clamp_flat's table is victim's entry, and victim's address is in a .data callback table.
    Without the guard victim became part of clamp_flat's body, was never listed, and drdoom_open said the list
    covers all the code. Now victim is a function of its own and clamp_flat's body stays within its symbol."""
    fx = foreign.fy
    victim, clamp = fx.image.functions["victim"], fx.image.functions["clamp_flat"]
    assert _inside(victim.addr, fx.unguarded[clamp.addr].body) and victim.addr not in fx.unguarded
    body = fx.after[clamp.addr].body
    assert not _inside(victim.addr, body) and max(hi for _, hi in body) <= clamp.addr + clamp.size
    assert fx.after[victim.addr].body == [(victim.addr, victim.addr + victim.size)]
    (targets,) = _tables(fx.image, "clamp_flat").values()       # the real cases are still clamp_flat's
    assert all(_inside(t, body) for t in targets)


def test_a_table_entry_into_another_functions_code_stays_unlisted(foreign):
    """FX: entry 1 points into the middle of victim, the last function of .text (which no check can accept as a
    function: Ghidra's check can't read its last 7 bytes and it is a single add+ret behind a lea). Without the guard
    clamp_flat's body took victim's tail, 0x290 bytes away, and the report lost it. Now that tail is no part of
    clamp_flat, and victim's bytes are still reported as unlisted code or are a function of their own."""
    fx = foreign.fx
    victim, clamp = fx.image.functions["victim"], fx.image.functions["clamp_flat"]
    tail = victim.addr + 3
    assert _inside(tail, fx.unguarded[clamp.addr].body)
    body = fx.after[clamp.addr].body
    assert not _inside(tail, body) and max(hi for _, hi in body) <= clamp.addr + clamp.size
    covered_by_victim = victim.addr in fx.after and _inside(tail, fx.after[victim.addr].body)
    left = _unlisted(fx.stripped_image, fx.after)
    assert covered_by_victim or any(g.start <= tail < g.end for g in left)
