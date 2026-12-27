"""Coverage gap G15: random testing retries with small values in memory when too few runs complete.

zlib's slide_hash loops over s->hash_size and s->w_size, read through its argument: with random memory those are
huge, and only 7 of 500 runs completed (UNKNOWN). When fewer than MIN_CONCLUSIVE runs complete, fuzz runs up to
SMALL_RETRY_SHARE more with every word of memory nobody wrote holding two small 4-byte values
(replay.Sampler.small). They are ordinary runs on valid inputs: a difference in one is a real difference, and
they only add completed runs. Guards: a function whose runs complete gets no retries, and a wrong version is
still caught in the retries.
"""

from __future__ import annotations

from drdoom import verify
from drdoom.symex import Signature as S
from tests.helpers import _pair, original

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


def test_a_difference_in_the_retries_is_found():
    rep = _fuzz(WRONG, 60)
    assert not rep.ok, rep.to_dict()


ADD = "long add(long a, long b) { return a + b; }\n"


def test_runs_that_complete_get_no_retries():
    orig = original(ADD, TARGET)
    rep = _pair(orig, "add", ADD, S(8, [8, 8]), {}, []).fuzz(60)
    assert rep.runs == 60 and rep.enough, rep.to_dict()
