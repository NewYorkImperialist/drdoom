"""C that defines a helper function besides the one it recovers is rejected before proving (fresh pilot, G24).

Recovered C is compiled with -fno-inline-functions, so a helper (static, static inline or global) stays code of
its own and the function calls it, where the original (one function: the compiler folded the helper in) makes no
such call. The check could only end in a counterexample about a call the user's model can't place (ascon_permute
in the fresh pilot). pipeline.helper_functions finds such helpers in the frontend's IR, kept only if the linked
image still has their code; the pipeline rejects the C with a message that says to write one function.
"""

from __future__ import annotations

import json
import tempfile
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import build, pipeline
from drdoom.arch import AARCH64, X86_64
from drdoom.persona import Output
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original

PINNED = {"g": 0x401000, "gv": 0x402000}
SHAPES = {
    "plain": ("int g(int); extern int gv; int f(int x) { return g(x) + gv; }\n", []),
    "self-call": ("int f(int x) { return x > 0 ? f(x - 1) + 2 : 0; }\n", []),
    "static helper": ("static int h(int x) { return x * 3; } int f(int x) { return h(x) + 1; }\n", ["h"]),
    "static inline helper": ("static inline int h(int x) { return x * 3; } int f(int x) { return h(x) + 1; }\n",
                             ["h"]),
    "global helper": ("int h(int x) { return x * 3; } int f(int x) { return h(x) + 1; }\n", ["h"]),
}


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
@pytest.mark.parametrize("shape", sorted(SHAPES))
def test_helpers_the_build_keeps_are_found(arch, shape):
    src, expected = SHAPES[shape]
    rec = build.recompile(src, "f", arch, PINNED, base=0x10000000)
    assert pipeline.helper_functions(rec, "f") == expected


def test_the_pipeline_rejects_c_with_a_helper_before_proving():
    img = original("int f(int x) { return x * 3 + 1; }\n", "x86_64-elf")
    out_dir = Path(tempfile.mkdtemp(prefix="drdoom-helper-")) / "out"
    con = Console(record=True, width=200, color_system=None)
    c = "static int h(int x) { return x * 3; }\nint f(int x) { return h(x) + 1; }\n"
    pipeline.run(img.path, out_dir, FakeScribe({"f": [answer("f", c)]}), Output("quiet", console=con, err_console=con),
                 analyze=fake_analyze(img, ["f"], calls={}),
                 options=pipeline.Options(timeout_ms=60000, fuzz_proven=50, fuzz_tested=100, max_repairs=0))
    doc = json.loads((out_dir / "report.json").read_text())
    (fn,) = [f for f in doc["functions"] if f["orig_name"] == "f"]
    assert fn["verdict"] != "PROVEN", fn
    text = json.dumps(fn)
    assert "defines another function besides f (h)" in text and "one function" in text, text
    assert "declare that function" in text, text
