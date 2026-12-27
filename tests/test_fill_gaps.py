"""Functions nothing references in a stripped binary: tiny leafs, and the rest of a run whose first try failed (G19).

decompile._fill_gaps makes functions in executable bytes no function covers. It used to try only the first
instruction of each undefined run, with Ghidra's PseudoDisassembler.isValidSubroutine, and never again. Found by
experiment with Ghidra 12.1.4 on these fixtures:

  - The first byte of each code section: the ELF program and section headers refer to it, Ghidra's operand-reference
    analyzer disassembles there but makes no function, so it is not undefined and was never a candidate. A leaf
    there that nothing calls (`lea rax,[rdi+1]; ret` first in .text) was lost.
  - The last bytes of a code section: isValidSubroutine first reads the 8 bytes at the entry (to reject zero fill)
    and returns false when that read runs off the end of the block, so a function in its last 7 bytes always
    failed.
  - A run whose first function fails (one that never returns, like `for (;;);`): the rest of the run was never
    tried. In the mixed fixture this lost inc, sum and pick on x86-64 and every function on arm64, and on x86-64
    the old filler made a function in the middle of pick (a jump-table case block).

Code still left without a function must show up as unlisted code in drdoom_open (gaps.find_gaps over the
function bodies), which also needs the code ranges of a binary with no section table (gaps.exec_sections then
uses the executable segments).

One module fixture builds the sources below for x86-64 and arm64 ELF, strips them, and analyzes each with real
Ghidra twice: with the three new paths turned off (cached under ANALYSIS_VERSION 2, as before the fix) and as drdoom
does now. Skipped unless PyGhidra and a Ghidra install are found (see tests/test_decompile.py).
"""

from __future__ import annotations

import subprocess
from pathlib import Path
from types import SimpleNamespace

import pytest

from drdoom import binfmt, build, gaps, mcp_server
from drdoom import decompile as dc
from drdoom.arch import AARCH64, X86_64
from tests.test_decompile import GHIDRA, needs_ghidra
from tests.test_mcp import call
from tests.test_mcp_ux import isolated_home  # noqa: F401 - autouse: a temporary DRDOOM_HOME
from tests.test_pipeline import FAST

pytestmark = needs_ghidra

# Only tiny leafs, nothing calls any of them: the first starts .text, the last ends it.
LEAFS = """\
long inc(long x) { return x + 1; }
long dbl(long x) { return x * 2; }
int neg(int x) { return -x; }
long add(long a, long b) { return a + b; }
"""

# Tiny and normal functions, a jump table, functions no check can accept (spin never returns, trap is a trap
# instruction), and text placed in .text.
MIXED = """\
const char blob[64] __attribute__((section(".text"), aligned(16))) =
    "Usage: tool [-v] FILE\\n\\xc3 not code, just text in .text\\n";

void spin(void) { for (;;) ; }

long inc(long x) { return x + 1; }

int sum(const int *a, int n)
{
    int s = 0;
    for (int i = 0; i < n; i++)
        s += a[i] * (i + 1);
    return s;
}

int pick(int k, int x)
{
    switch (k) {
    case 0: return x + 11;
    case 1: return x * 7;
    case 2: return 13 * x + 1;
    case 3: return x >> 3;
    case 4: return x * x;
    case 5: return x ^ 29;
    case 6: return 3 - x;
    default: return -1;
    }
}

int use(int k, int x) { return pick(k, x) + (int)inc(x); }

void trap(void) { __builtin_trap(); }

long dec(long x) { return x - 1; }

int neg(int x) { return -x; }
"""

# A tiny function at the end of .text that is not a leaf: the fallback for the last 7 bytes must turn it down.
SPIN_LAST = """\
long inc(long x) { return x + 1; }
void spin(void) { for (;;) ; }
"""

SOURCES = {"leafs": LEAFS, "mixed": MIXED, "spin_last": SPIN_LAST}
ARCHS = {"x86_64": X86_64, "aarch64": AARCH64}
UNFINDABLE = {"spin", "trap"}          # never return: no check accepts them, and they must be reported


def _before(binary: Path, root: Path):
    """analyze() as drdoom ran it before the fix: none of the three new candidate paths (nor G20's orphan candidates:
    Ghidra's check alone), cached under version 2."""
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(dc, "ANALYSIS_VERSION", 2)
        mp.setattr(dc, "_orphan_section_starts", lambda *a, **k: [])
        mp.setattr(dc, "_short_leaf", lambda *a, **k: False)
        mp.setattr(dc, "_next_start", lambda *a, **k: None)
        mp.setattr(dc, "_orphan_entries", lambda *a, **k: [])
        mp.setattr(dc, "_is_subroutine", lambda program, pd, a, existing, *rest: pd.isValidSubroutine(a, existing))
        return dc.analyze(binary, GHIDRA, project_dir=root)


@pytest.fixture(scope="module", params=list(ARCHS))
def built(request, tmp_path_factory):
    arch = ARCHS[request.param]
    work = tmp_path_factory.mktemp(f"fill-gaps-{request.param}")
    out = {}
    for name, src in SOURCES.items():
        c = work / f"{name}.c"
        c.write_text(src)
        unstripped = build.build_original(c, arch, work / f"{name}.elf", "elf")
        stripped = build.strip(unstripped, work / f"{name}-stripped.elf")
        root = work / f"projects-{name}"
        out[name] = SimpleNamespace(
            image=binfmt.load(unstripped), stripped=stripped, stripped_image=binfmt.load(stripped),
            before=_before(stripped, root) if name != "spin_last" else None,
            after=dc.analyze(stripped, GHIDRA, project_dir=root))
    # The leafs again with no section table at all: Ghidra's blocks are then the segments.
    bare = work / "leafs-bare.elf"
    subprocess.run([build.tool("llvm-objcopy"), "--strip-sections", str(out["leafs"].stripped), str(bare)],
                   check=True)
    out["bare"] = SimpleNamespace(image=out["leafs"].image, stripped=bare, stripped_image=binfmt.load(bare),
                                  before=None, after=dc.analyze(bare, GHIDRA, project_dir=work / "projects-bare"))
    return SimpleNamespace(arch=request.param, **out)


def _syms(image) -> dict[int, tuple[str, int]]:
    """Function symbols of the unstripped build: address -> (name, size)."""
    return {f.addr: (n, f.size) for n, f in image.functions.items()}


def _found(fx) -> dict[str, int]:
    """name -> entry for each function analyze() found at a symbol's address."""
    syms = _syms(fx.image)
    return {syms[e][0]: e for e in fx.after if e in syms}


def _unlisted(fx, funcs) -> list[gaps.Gap]:
    """Code bytes no function's body covers (not padding), as drdoom_open reports them."""
    covered = [r for f in funcs.values() for r in f.body]
    return [g for g in gaps.find_gaps(fx.stripped_image.read, fx.stripped_image.arch.name,
                                      gaps.exec_sections(fx.stripped), covered) if not g.padding]


def _assert_only_real_starts(fx, funcs) -> None:
    """Every function starts at a function symbol and its body stays inside that symbol: none in data (blob has a
    data symbol, not a function one) and none in the middle of another function."""
    syms = _syms(fx.image)
    for e, f in funcs.items():
        assert e in syms, f"function at {e:#x} is not at a function symbol: {f.body}"
        name, size = syms[e]
        assert all(e <= lo and hi <= e + size for lo, hi in f.body), (name, f.body)


def test_without_the_fix_the_fixtures_reproduce_g19(built):
    leafs, mixed = built.leafs, built.mixed
    syms = _syms(leafs.image)
    assert set(leafs.before) < set(syms)
    first = min(syms)
    assert first not in leafs.before                                    # the leaf that starts .text
    if built.arch == "x86_64":
        assert max(syms) not in leafs.before                            # the leaf in the last 7 bytes
    assert _unlisted(leafs, leafs.before)
    m = {n: f.addr for n, f in mixed.image.functions.items()}
    assert m["inc"] not in mixed.before and m["sum"] not in mixed.before    # hidden behind spin


def test_a_binary_of_only_tiny_leafs_lists_every_one(built):
    fx = built.leafs
    syms = _syms(fx.image)
    assert set(fx.after) == set(syms)
    for e, (name, size) in syms.items():
        assert fx.after[e].body == [(e, e + size)], name
    assert _unlisted(fx, fx.after) == []


def test_without_a_section_table_every_leaf_is_listed_too(built):
    fx = built.bare
    syms = _syms(fx.image)
    assert set(fx.after) == set(syms)
    assert gaps.exec_sections(fx.stripped) and _unlisted(fx, fx.after) == []


def test_tiny_and_normal_functions_are_found_and_only_at_real_starts(built):
    fx = built.mixed
    _assert_only_real_starts(fx, fx.after)
    names = set(fx.image.functions) - {"blob"}
    assert set(_found(fx)) == names - UNFINDABLE
    pick = fx.image.functions["pick"]
    assert fx.after[pick.addr].body[0][0] == pick.addr


def test_the_old_filler_made_a_function_inside_pick_on_x86(built):
    if built.arch != "x86_64":
        pytest.skip("on arm64 the old filler found no function at all in this layout")
    fx = built.mixed
    pick = fx.image.functions["pick"]
    assert [e for e in fx.before if pick.addr < e < pick.addr + pick.size]


def test_runs_left_without_a_function_are_reported_as_unlisted_code(built):
    fx = built.mixed
    left = _unlisted(fx, fx.after)
    for name in sorted(UNFINDABLE | {"blob"}):
        sym = fx.image.functions.get(name)
        addr = sym.addr if sym else fx.image.symbols[name]
        assert any(g.start <= addr < g.end for g in left), (name, hex(addr), left)
    # Nothing else is left out: every other gap is one of those.
    starts = sorted(f.addr for n, f in fx.image.functions.items() if n not in UNFINDABLE | {"blob"})
    for g in left:
        assert not any(g.start <= a < g.end for a in starts), (g, [hex(a) for a in starts])


def test_a_trailing_function_that_never_returns_is_not_taken_for_a_leaf(built):
    fx = built.spin_last
    syms = {n: f.addr for n, f in fx.image.functions.items()}
    assert set(fx.after) == {syms["inc"]}
    left = _unlisted(fx, fx.after)
    assert len(left) == 1 and left[0].start <= syms["spin"] < left[0].end


def test_drdoom_open_names_the_code_ghidra_found_no_function_in(built, tmp_path):
    fx = built.mixed
    store = mcp_server.Store(options=FAST, analyze=lambda b, *a, **k: fx.after, out_root=tmp_path)
    binary = str(fx.stripped)

    async def steps(c):
        return await c.call_tool("drdoom_open", {"binary": binary, "out_dir": "out"})
    opened = call(mcp_server.create_server(store), steps)
    msg = opened.structured_content["message"]
    assert "of unlisted code" in msg
    spin = fx.image.functions["spin"].addr
    rows = opened.structured_content["gaps"]
    assert any(int(r["start"], 16) <= spin < int(r["end"], 16) for r in rows)
    assert len(opened.structured_content["functions"]) <= len(fx.after)
