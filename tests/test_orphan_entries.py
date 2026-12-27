"""Functions whose code Ghidra already disassembled outside any function (G20).

In a stripped binary Ghidra follows every pointer into a code section and disassembles there, but makes no function
(a pointer is not a call). decompile._fill_gaps used to try only undefined bytes, with
PseudoDisassembler.isValidSubroutine(a, False), so it lost three kinds of function. Found by experiment with Ghidra
12.1.4 on Lua 5.4 (lua_gc, resume, f_parser and ~45 library functions on x86-64; str_find, str_format, gmatch,
math_fmod, iter_aux* and others on arm64) and reproduced by the fixture below:

  - A function reached only through a pointer: a table of {name, function} pairs (Lua's luaL_Reg; `ops` here) or an
    address passed as an argument (`apply(cb, x)`). Its entry is already an instruction, so it was never a
    candidate. On arm64 this lost cb too.
  - A function whose own code runs into such instructions (`dispatch`, Lua's lua_gc): Ghidra's address-table
    analysis took its switch table (a run of code addresses in .rodata) for a table of pointers and disassembled the
    case blocks, so the head of dispatch is undefined but Ghidra's check fails where the default case joins the case
    blocks' shared tail. The G19 sweep (`_next_start`) stops at its computed jump.
  - A helper two such functions both tail-jump to (`iter_strict` and `iter_lax` jumping to `iter_helper`, as Lua's
    iter_auxstrict and iter_auxlax jump to iter_aux): once the first is a function its body holds the helper, and the
    second runs into that body. `_split_tail` makes the helper a function of its own.

What must not become a function: the case blocks of a switch Ghidra could not bound (`unbounded`: no range check,
the default is unreachable, so the decompiler finds no table; Lua's propagatemark), which on x86-64 are orphan code
reached through the table its `jmp [table + rcx*8]` reads. Without `_computed_jump_tables` each case block became a
function. They stay unlisted code, reported as such.

One module fixture builds the source for x86-64 and arm64 ELF, strips it, and analyzes it with real Ghidra twice:
as G19 did (cached under ANALYSIS_VERSION 3, no orphan candidates, Ghidra's check alone) and as drdoom does now.
Every function is checked against the unstripped build's symbols. Skipped unless PyGhidra and a Ghidra install are
found (see tests/test_decompile.py).
"""

from __future__ import annotations

from types import SimpleNamespace

import pytest

from drdoom import binfmt, build, gaps
from drdoom import decompile as dc
from drdoom.arch import AARCH64, X86_64
from tests.test_decompile import GHIDRA, needs_ghidra
from tests.test_fill_gaps import _assert_only_real_starts, _syms

pytestmark = needs_ghidra

SOURCE = """\
typedef int (*fn)(int);
struct reg { const char *name; fn f; };

static int helper(int x, int mode);

int op_neg(int x) { return -x * 3 + 1; }
int op_sq(int x) { return x * x - 7; }
int op_tri(int x)
{
    int s = 0;
    for (int i = 1; i <= x; i++)
        s += i;
    return s;
}
int wrap_a(int x) { return helper(x, 1); }
int wrap_b(int x) { return helper(x, 2); }

static __attribute__((noinline)) int helper(int x, int mode)
{
    int s = 0;
    for (int i = 0; i < x; i++)
        s += (i ^ mode) * (mode + 3);
    return s;
}

const struct reg ops[] = {
    {"neg", op_neg}, {"sq", op_sq}, {"tri", op_tri}, {"a", wrap_a}, {"b", wrap_b}, {0, 0},
};

int count_ops(int x)
{
    int n = 0;
    for (const struct reg *r = ops; r->name; r++)
        n += r->f(x + n);
    return n;
}

__attribute__((noinline)) int apply(fn f, int x) { return f(x) + f(x + 1); }

int cb(int x) { return (x << 3) ^ 0x55; }

int use_cb(int x) { return apply(cb, x) * 5; }

__attribute__((noinline)) int sel(int k, int x)
{
    switch (k) {
    case 0: return x - 4;
    case 1: return x * 11;
    case 2: return 5 * x + 2;
    case 3: return x >> 2;
    case 4: return x * x - 1;
    case 5: return x ^ 77;
    case 6: return 9 - x;
    case 7: return x | 0x10;
    default: return 0;
    }
}

int call_sel(int k, int x) { return sel(k, x) * 3; }

int dispatch(int k, int x, int *out)
{
    int r;
    switch (k) {
    case 0: r = x + 11; break;
    case 1: r = x * 7; break;
    case 2: r = 13 * x + 1; break;
    case 3: r = x >> 3; break;
    case 4: r = x * x; break;
    case 5: r = x ^ 29; break;
    case 6: r = 3 - x; break;
    case 7: r = x | 0x40; break;
    case 8: r = (x & 0xff) + 9; break;
    default: r = -x; break;
    }
    *out = r;
    return r * 5 + k;
}

__attribute__((noinline)) int unbounded(int k, int x)
{
    switch (k) {
    case 0: return x + 21;
    case 1: return x * 9;
    case 2: return 17 * x + 5;
    case 3: return x >> 5;
    case 4: return x * x + x;
    case 5: return x ^ 0x3c;
    default: __builtin_unreachable();
    }
}

int call_unbounded(int k, int x) { return unbounded(k, x) + 1; }

static __attribute__((noinline)) int iter_helper(int x, int strict)
{
    int s = 0;
    for (int i = 0; i < x; i++)
        s += strict ? i * i : i;
    return s;
}
static int iter_strict(int x) { return iter_helper(x, 1); }
static int iter_lax(int x) { return iter_helper(x, 0); }

int iter_pick(int strict, int x) { return apply(strict ? iter_strict : iter_lax, x); }
"""

ARCHS = {"x86_64": X86_64, "aarch64": AARCH64}
# Lost before the fix on both targets: reached only through a pointer, or a helper only those tail-jump to.
LOST_BEFORE = {"op_sq", "op_tri", "wrap_a", "wrap_b", "iter_strict", "iter_lax", "iter_helper"}


def _g19_is_subroutine(program, pd, a, existing, exec_set, monitor, created):
    return pd.isValidSubroutine(a, existing) or dc._short_leaf(program, pd, a)


def _before(binary, root):
    """analyze() as drdoom ran it after G19: no orphan candidates, Ghidra's check alone, cached under version 3."""
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(dc, "ANALYSIS_VERSION", 3)
        mp.setattr(dc, "_orphan_entries", lambda *a, **k: [])
        mp.setattr(dc, "_is_subroutine", _g19_is_subroutine)
        return dc.analyze(binary, GHIDRA, project_dir=root)


@pytest.fixture(scope="module", params=list(ARCHS))
def built(request, tmp_path_factory):
    arch = ARCHS[request.param]
    work = tmp_path_factory.mktemp(f"orphan-entries-{request.param}")
    c = work / "orphan.c"
    c.write_text(SOURCE)
    unstripped = build.build_original(c, arch, work / "orphan.elf", "elf")
    stripped = build.strip(unstripped, work / "orphan-stripped.elf")
    root = work / "projects"
    return SimpleNamespace(arch=request.param, image=binfmt.load(unstripped), stripped=stripped,
                           stripped_image=binfmt.load(stripped), root=root,
                           before=_before(stripped, root), after=dc.analyze(stripped, GHIDRA, project_dir=root))


def _names(fx, funcs) -> set[str]:
    syms = _syms(fx.image)
    return {syms[e][0] for e in funcs if e in syms}


def _unlisted(fx, funcs) -> list[gaps.Gap]:
    covered = [r for f in funcs.values() for r in f.body]
    return [g for g in gaps.find_gaps(fx.stripped_image.read, fx.stripped_image.arch.name,
                                      gaps.exec_sections(fx.stripped), covered) if not g.padding]


def test_without_the_fix_the_fixture_reproduces_g20(built):
    before = _names(built, built.before)
    assert not LOST_BEFORE & before, LOST_BEFORE & before
    if built.arch == "x86_64":
        assert "dispatch" not in before                  # its head runs into the case blocks Ghidra disassembled
    else:
        assert "cb" not in before                         # address passed as an argument
    assert _unlisted(built, built.before)


def test_every_function_is_found_and_only_at_real_starts(built):
    _assert_only_real_starts(built, built.after)
    assert _names(built, built.after) == set(built.image.functions)


def test_the_switch_whose_cases_were_orphan_code_owns_them(built):
    d = built.image.functions["dispatch"]
    body = sorted(built.after[d.addr].body)
    assert body[0][0] == d.addr and sum(hi - lo for lo, hi in body) == d.size


def test_a_shared_tail_becomes_its_own_function(built):
    syms = {n: f for n, f in built.image.functions.items()}
    helper = syms["iter_helper"]
    assert built.after[helper.addr].body[0][0] == helper.addr
    for name in ("iter_strict", "iter_lax"):
        f = syms[name]
        assert all(f.addr <= lo and hi <= f.addr + f.size for lo, hi in built.after[f.addr].body), name


def test_the_cases_of_an_unbounded_switch_stay_unlisted_code(built):
    """No function at a case block of `unbounded`; on x86-64 the cases are orphan code no function owns, and the
    unlisted-code warning names them. On arm64 the cases are a table of offsets Ghidra's own analysis follows."""
    u = built.image.functions["unbounded"]
    left = _unlisted(built, built.after)
    if built.arch == "x86_64":
        after = min(f.addr for f in built.image.functions.values() if f.addr > u.addr)    # the gap ends in padding
        assert len(left) == 1 and u.addr < left[0].start < u.addr + u.size <= left[0].end <= after, left
    else:
        assert left == []


def test_without_the_table_check_the_cases_become_functions(built, tmp_path):
    """The guard is what keeps the case blocks out: the same analysis with `_computed_jump_tables` turned off makes
    a function at each case block of `unbounded` (x86-64, where the table holds absolute addresses)."""
    if built.arch != "x86_64":
        pytest.skip("arm64 switch tables hold offsets: Ghidra makes no pointer to a case block")
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(dc, "_computed_jump_tables", lambda program: set())
        funcs = dc.analyze(built.stripped, GHIDRA, project_dir=tmp_path)
    u = built.image.functions["unbounded"]
    assert [e for e in funcs if u.addr < e < u.addr + u.size]
