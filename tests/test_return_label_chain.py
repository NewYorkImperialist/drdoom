"""The return-type label check (review M3) when the result is passed up to callers outside the binary
(spike/review/PRECISION2.md, problem 1).

A proof that holds only in the declared width of the return value ("assumes return type int") is rejected when
code in the original binary uses more bytes of the return register than that. When the extra bytes only travel
up, unchanged, as the return value of functions whose callers can't be seen (exported functions), no code in
the binary uses them. Those proofs are kept, with a label that names the functions the value is passed up
through. They are never plain PROVEN.

The functions are shaped like zlib's deflateInit2_ / deflateInit_ / compress2 / compress
(spike/review/precision2/repro_m3.py): `inner` takes enough arguments that some go on the stack, so `mid` must
`call` it (no tail call) and returns its whole return register; `mid` is the function under test; `top` tests
the low 4 bytes of mid's result and returns it unchanged on its error path.
"""

from __future__ import annotations

import json
import tempfile
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import pipeline
from drdoom.persona import Output
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

# x86-64: two of inner's 8 arguments go on the stack. arm64: two of its 10.
INNER = {
    "x86_64-elf": ("__attribute__((noinline)) int inner(void *p, int level, int m, int w, int ml, int st,\n"
                   "                                    const char *v, int sz) {\n"
                   "  return (p == 0) ? -2 : (v == 0 || sz != 112) ? -6 : level + m + w + ml + st;\n}\n"),
    "aarch64-elf": ("__attribute__((noinline)) int inner(void *p, int level, int m, int w, int ml, int st,\n"
                    "                                    const char *v, int sz, int a9, int a10) {\n"
                    "  return (p == 0) ? -2 : (v == 0 || sz != 112) ? -6 : level + m + w + ml + st + a9 - a10;\n}\n"),
}
MID = {
    "x86_64-elf": ("int inner(void *p, int level, int m, int w, int ml, int st, const char *v, int sz);\n"
                   "__attribute__((noinline)) int mid(void *p, int level, const char *v, int sz) {\n"
                   "  return inner(p, level, 8, 15, 8, 0, v, sz);\n}\n"),
    "aarch64-elf": ("int inner(void *p, int level, int m, int w, int ml, int st, const char *v, int sz, int a9,\n"
                    "          int a10);\n"
                    "__attribute__((noinline)) int mid(void *p, int level, const char *v, int sz) {\n"
                    "  return inner(p, level, 8, 15, 8, 0, v, sz, 3, 1);\n}\n"),
}
TOP = ("__attribute__((noinline)) int other(void *p, long n) { return (int)n + (p != 0); }\n"
       "__attribute__((noinline)) int top(void *p, int level, long n) {\n"
       "  int err = mid(p, level, \"1.3.1\", 112);\n"
       "  if (err) return err;\n"
       "  return other(p, n);\n}\n")
# Visible code that really uses all 8 bytes of mid's return register: it stores them.
READ8 = ("void use8(void *p, int level, long *out) {\n"
         "  *out = ((long (*)(void *, int, const char *, int))mid)(p, level, \"x\", 112);\n}\n")
# A chain of three: top2 calls top and returns its result unchanged on one path, and tail_top is a tail call to
# top (zlib's compress: `mov r8d,-1; jmp compress2`).
CHAIN = ("__attribute__((noinline)) int top2(void *p, int level, long n) {\n"
         "  int r = top(p, level, n);\n"
         "  if (r < 0) return r;\n"
         "  return other(p, r);\n}\n"
         "int tail_top(void *p, int level) { return top(p, level, 7); }\n")

FAST = pipeline.Options(timeout_ms=None, fuzz_proven=20, fuzz_tested=20, max_repairs=0)


def run_mid(target: str, extra: str, names: list[str], calls: dict[str, list[str]]) -> dict:
    proto = MID[target].split(";\n", 1)[0] + ";\n"
    src = INNER[target] + MID[target][len(proto):] + TOP + extra
    img = original(src, target)
    out_dir = Path(tempfile.mkdtemp(prefix="drdoom-m3chain-")) / "out"
    console = Console(record=True, width=200, color_system=None)
    scribe = FakeScribe({"mid": [answer("mid", MID[target].replace("__attribute__((noinline)) ", ""),
                                         callees_used=["inner"])]})
    calls = {"mid": ["inner"], "top": ["mid", "other"], **calls}
    pipeline.run(img.path, out_dir, scribe, Output("quiet", console=console, err_console=console),
                 analyze=fake_analyze(img, names, calls=calls, data={}), options=FAST, functions=["mid"])
    doc = json.loads((out_dir / "report.json").read_text())
    return next(f for f in doc["functions"] if f["orig_name"] == "mid")


def _rounds(fn: dict) -> str:
    return " | ".join(f"{r['stage']} {r['outcome']}: {r['detail']}" for r in fn["rounds"])


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_result_passed_up_to_unseen_callers_is_kept_with_a_label(target):
    """top passes mid's whole return register up as its own result, and nothing in the binary reads the upper
    4 bytes. The proof in the low 4 bytes is kept, labelled with both assumptions."""
    fn = run_mid(target, "", ["inner", "mid", "other", "top"], {})
    assert fn["verdict"] == pipeline.PROVEN_ASSUMING, (fn["verdict"], fn["label"], _rounds(fn))
    label = fn["label"]
    assert label.startswith("PROVEN (assumes ") and "return type int" in label, label
    assert "callers of top use only the low 4 byte(s)" in label, label
    assert any("callers of top use only the low 4 byte(s)" in a for a in fn["assumes"]), fn["assumes"]
    assert "; ASSUMES (not checked): callers of top use only the low 4 byte(s)" in \
        Path(fn["certificate"]).read_text()


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_result_used_in_full_by_code_in_the_binary_is_still_rejected(target):
    """The twin: use8 stores all 8 bytes of mid's return register. The assumption is checkably false, so the
    candidate is rejected (as before), even though top's unseen callers are also on the chain."""
    fn = run_mid(target, READ8, ["inner", "mid", "other", "top", "use8"], {"use8": ["mid"]})
    assert fn["verdict"] not in pipeline.CERTIFIED, (fn["verdict"], fn["label"])
    text = _rounds(fn)
    assert "code in the original binary uses 8 byte(s) of the return register" in text, text


def test_three_level_chain_names_every_function_the_value_is_passed_up_through():
    """mid -> top -> top2 (a call, returned unchanged on one path) and mid -> top -> tail_top (a tail call): the
    label names top, top2 and tail_top."""
    fn = run_mid("x86_64-elf", CHAIN, ["inner", "mid", "other", "top", "top2", "tail_top"],
                 {"top2": ["top", "other"], "tail_top": ["top"]})
    assert fn["verdict"] == pipeline.PROVEN_ASSUMING, (fn["verdict"], fn["label"], _rounds(fn))
    assert "callers of tail_top, top, top2 use only the low 4 byte(s)" in fn["label"], fn["label"]


# top returns the upper half of mid's whole return register: its unseen callers would need more than the low 4
# bytes of mid's result even if they used only the low 4 bytes of top's. No label would be enough.
SHIFT = ("__attribute__((noinline)) int top_hi(void *p, int level) {\n"
         "  long r = ((long (*)(void *, int, const char *, int))mid)(p, level, \"x\", 112);\n"
         "  return (int)(r >> 32);\n}\n")


def test_result_shifted_down_before_it_is_passed_up_is_rejected():
    fn = run_mid("x86_64-elf", SHIFT, ["inner", "mid", "other", "top", "top_hi"], {"top_hi": ["mid"]})
    assert fn["verdict"] not in pipeline.CERTIFIED, (fn["verdict"], fn["label"])
    text = _rounds(fn)
    assert "callers in the original binary depend on 8 byte(s) of the return register" in text, text


# f returns g(a) + 1, and g is recovered as unsigned char. The upper bytes of g's result reach only f's result,
# but f's prototype (Ghidra's: undefined4) returns 4 bytes, so "f's callers use only its low byte" would
# contradict it: rejected (review M3 stays fixed; tests/test_holes_u3.py has the pipeline case).
def test_label_that_contradicts_the_passing_functions_prototype_is_not_offered():
    img = original("__attribute__((noinline)) int g(int a) { return a * 300; }\n"
                   "int f(int a) { return g(a) + 1; }\n", "x86_64-elf")
    funcs = fake_analyze(img, ["g", "f"], calls={"f": ["g"]}, data={})(img.path)
    look = pipeline.return_use_lookup(img, funcs)
    r = look.return_label(img.symbols["g"], 1)
    assert r.used <= 1 and r.passed_up, (r.seen, r.full)
    assert [n for _, n in r.chain] == ["f"] and [(n, b) for _, n, b in r.wider] == [("f", 4)]
