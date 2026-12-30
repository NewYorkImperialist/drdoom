"""Coverage gap G15: random testing retries with small values in memory when too few runs complete.

zlib's slide_hash loops over s->hash_size and s->w_size, read through its argument: with random memory those are
huge, and only 7 of 500 runs completed (UNKNOWN). When fewer than MIN_CONCLUSIVE runs complete, fuzz runs up to
SMALL_RETRY_SHARE more with every word of memory nobody wrote holding two small 4-byte values
(replay.Sampler.small). They are ordinary runs on valid inputs: a difference in one is a real difference, and
they only add completed runs. Guards: a function whose runs complete gets no retries, and a wrong version is
still caught in the retries.

Red team R1: small memory used to be ONE word repeated at every address, so a rewrite reading the field 8 bytes
on, or a byte as signed, agreed on every small run, and a function whose ordinary runs never ran its loop body
ended TESTED on the small runs alone. Each 4-byte value is now drawn for its own address (replay._small_block)
and includes 0, top-bit bytes and small negatives; the verdict text says how many agreeing runs were small.
"""

from __future__ import annotations

import json

import pytest

from drdoom import pipeline, replay, verify
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

pytestmark = pytest.mark.slow  # ~9 min (random testing of loops); CI runs it nightly (.github/workflows/slow.yml)

SLIDE = """typedef struct { unsigned short *head; unsigned hash_size, w_size; } st;
void slide(st *s) {
    unsigned n = s->hash_size, w = s->w_size;
    unsigned short *p = s->head + n;
    do { unsigned m = *--p; *p = (unsigned short)(m >= w ? m - w : 0); } while (--n);
}
"""
WRONG = SLIDE.replace("m - w : 0", "m - w : 1")
TARGET = "x86_64-elf"


def _fuzz(src: str, runs: int):
    orig = original(SLIDE, TARGET)
    return _pair(orig, "slide", src, S(0, [8]), {}, []).fuzz(runs)


def test_loops_over_size_fields_complete_with_small_memory(monkeypatch):
    monkeypatch.setattr(verify, "SMALL_RETRY_SHARE", 0.0)
    before = _fuzz(SLIDE, 60)
    assert before.conclusive < verify.MIN_CONCLUSIVE, before.to_dict()
    monkeypatch.setattr(verify, "SMALL_RETRY_SHARE", 1.5)
    after = _fuzz(SLIDE, 60)
    assert after.ok and after.conclusive >= verify.MIN_CONCLUSIVE and after.runs > 60, after.to_dict()


def test_small_runs_start_before_the_planned_runs_end(monkeypatch):
    """G29: when the first EARLY_SMALL_AFTER runs mostly go to the step limit, every other run after them is
    small, so a check whose time ends before the planned runs (zlib's slide_hash: 177 of 500) still gets them.
    With no retries after the planned runs, all small runs here come from the early switch."""
    monkeypatch.setattr(verify, "SMALL_RETRY_SHARE", 0.0)
    rep = _fuzz(SLIDE, 40)
    assert rep.runs == 40 and rep.small > 0 and rep.ok, rep.to_dict()
    monkeypatch.setattr(verify, "EARLY_SMALL_AFTER", 10**9)
    assert _fuzz(SLIDE, 40).small == 0


def test_a_difference_in_the_retries_is_found():
    rep = _fuzz(WRONG, 60)
    assert not rep.ok, rep.to_dict()


ADD = "long add(long a, long b) { return a + b; }\n"


def test_runs_that_complete_get_no_retries():
    orig = original(ADD, TARGET)
    rep = _pair(orig, "add", ADD, S(8, [8, 8]), {}, []).fuzz(60)
    assert rep.runs == 60 and rep.enough, rep.to_dict()


def test_small_memory_differs_by_address_and_has_top_bit_bytes():
    blocks = [replay._small_block(7, b) for b in range(64)]
    words = [int.from_bytes(d[i:i + 8], "little") for d in blocks for i in range(0, 64, 8)]
    halves = [int.from_bytes(d[i:i + 4], "little") for d in blocks for i in range(0, 64, 4)]
    assert len(set(words)) > 0.9 * len(words)                      # fields 8 bytes apart don't alias
    assert sum(1 <= v <= 64 for v in halves) > 0.6 * len(halves)   # still mostly small sizes
    assert any(v == 0 for v in halves) and any(0x80 <= v <= 0xFF for v in halves)
    assert any(v >= 0xFFFF_FFC0 for v in halves[0::2])             # small negatives, in low halves
    assert max(words) < 1 << 40                                    # a loaded pointer stays in range
    assert replay._small_block(8, 0) != replay._small_block(7, 0)  # and per run


# The red team's reproducer: the prover gives up on the original
# (pmaddwd), its ordinary runs complete only when the loop runs zero times, and the rewrite reads p->b (offset 16)
# instead of p->a (offset 8), or a byte signed instead of unsigned. On hardware: 0xa0 vs 0xe0.
R1_ORIG = r"""
struct s { unsigned n; unsigned m; long a; long b; };
long f(struct s *p) {
    __asm__ volatile("pmaddwd %%xmm2, %%xmm3" ::: "xmm3");
    long acc = 0;
    for (unsigned i = 0; i < p->n; i++)
        for (unsigned j = 0; j < p->m; j++) { acc = acc * 31 + p->a; if (!acc) break; }
    return acc;
}
"""
R1_REC = r"""
#include <stddef.h>
struct s { unsigned n; unsigned m; long a; long b; };
_Static_assert(offsetof(struct s, n) == 0, "n");
_Static_assert(offsetof(struct s, m) == 4, "m");
_Static_assert(offsetof(struct s, a) == 8, "a");
_Static_assert(offsetof(struct s, b) == 16, "b");
long f(struct s *p) {
    long acc = 0;
    for (unsigned i = 0; i < p->n; i++)
        for (unsigned j = 0; j < p->m; j++) { acc = acc * 31 + p->b; if (!acc) break; }
    return acc;
}
"""
R1_SIGN_ORIG = R1_ORIG.replace("long a; long b;", "unsigned char c[8]; long b;").replace("p->a", "p->c[0]")
R1_SIGN_REC = R1_REC.replace("long a; long b;", "unsigned char c[8]; long b;").replace(
    'offsetof(struct s, a) == 8, "a"', 'offsetof(struct s, c) == 8, "c"').replace("p->b;", "(signed char)p->c[0];")


def test_r1_a_rewrite_reading_the_next_field_is_not_tested(monkeypatch, tmp_path):
    from rich.console import Console
    from drdoom.persona import Output
    from tests.fakes import FakeScribe, answer, fake_analyze
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    img = original(R1_ORIG, TARGET)
    out = tmp_path / "out"
    con = Console(record=True, width=200, color_system=None)
    pipeline.run(img.path, out, FakeScribe({"f": [answer("f", R1_REC)]}), Output("quiet", console=con, err_console=con),
                 analyze=fake_analyze(img, ["f"], calls={}, data={}),
                 options=pipeline.Options(max_repairs=0, fuzz_tested=500))
    (f,) = [fn for fn in json.loads((out / "report.json").read_text())["functions"] if fn["orig_name"] == "f"]
    assert f["verdict"] != "TESTED", (f["verdict"], f["detail"])


def test_r1_a_rewrite_reading_a_byte_signed_is_not_tested():
    img = original(R1_SIGN_ORIG, TARGET)
    rep = _pair(img, "f", R1_SIGN_REC, S(8, [8]), {}, []).fuzz(500)
    assert not (rep.ok and rep.enough), rep.to_dict()


def test_the_agree_text_says_how_many_runs_were_small():
    fz = verify.FuzzReport(runs=300, conclusive=60, small=20)
    assert pipeline.runs_agree_text(fz) == \
        "60 of 300 random runs ran to completion and agree (20 of them with small values in memory)"
    assert "small" not in pipeline.runs_agree_text(verify.FuzzReport(runs=200, conclusive=200))


def test_small_retry_starts_for_runs_stopped_at_the_page_cap():
    """A loop over a size field read from made-up memory touches page after page until the page cap stops it
    (replay.MAX_RUN_PAGES): small values help there as with huge sizes that run out of steps."""
    may = verify.Pair._small_may_help
    assert may(verify.FuzzReport(runs=200, conclusive=9, inconclusive={replay.LIMIT_PAGES: 191}))
    assert may(verify.FuzzReport(runs=200, conclusive=9, inconclusive={replay.LIMIT_PAGES: 100,
                                                                      replay.LIMIT_TOP_PAGE: 91}))
    assert not may(verify.FuzzReport(runs=200, conclusive=9, inconclusive={replay.LIMIT_TOP_PAGE: 191}))
    assert not may(verify.FuzzReport(runs=200, conclusive=60, inconclusive={replay.LIMIT_PAGES: 140}))


def test_callees_leave_small_values_in_a_small_run():
    """In a small run what callees leave in memory is small too (a count read again after each call to free),
    the same in both versions (it depends on the scenario, the call and the address only)."""
    import random
    from drdoom.arch import X86_64
    small = replay.random_scenario(X86_64, random.Random(5), small=True)
    plain = replay.random_scenario(X86_64, random.Random(5))
    assert small.call_mem_small and not plain.call_mem_small
    addr = replay.HEAP + 0x40
    got = bytes(small.callee_byte(3, addr + i) for i in range(64))
    assert got == replay._small_block(small.call_mem_seed ^ (3 * 0x9E3779B1), addr >> 6)
    assert got == bytes(small.callee_byte(3, addr + i) for i in range(64))
    halves = [int.from_bytes(got[i:i + 4], "little") for i in range(0, 64, 4)]
    assert sum(v <= 64 for v in halves) >= 8
    assert plain.callee_byte(3, addr) == replay._hash_byte(plain.call_mem_seed ^ (3 * 0x9E3779B1), addr)
