"""Functions whose Ghidra body is more than one range (red-team finding O2, case FR).

A jump table's case blocks can sit after another function, so the body of the function they belong to is two
ranges or more (G18's jump-table recovery makes such bodies common). The return-width check (review M3) and the
never-returns analysis it uses read call sites from function bodies. They used to read only the range holding each
function's entry: `call wide; shr $32, %rax` in a later range was invisible, and `int wide(long)` came out
"PROVEN (assumes return type int)" instead of rejected. Every range counts now, and the same call site in a
function of its own (red-team case T4) is the control.

The binary is assembly, so each function's ranges are exactly what the test needs; the function list is a fake
Ghidra (no Ghidra needed).
"""

from __future__ import annotations

import dataclasses
import json
import tempfile
from pathlib import Path

import pytest
from rich.console import Console

from drdoom import noreturn, pipeline, retuse
from drdoom.arch import X86_64
from drdoom.persona import Output
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original

# disp's case block (disp_far) comes after mid, so disp's body is [disp, end of disp) + [disp_far, disp_far_end).
# disp2 calls wide2 in its first range and jumps to its second range, which uses the upper half of the result.
ASM = r"""
__asm__(
".text\n"
".globl wide\n.type wide,@function\n"
"wide:\n  leaq (%rdi,%rdi), %rax\n  retq\n"
".size wide, .-wide\n"
".globl wide2\n.type wide2,@function\n"
"wide2:\n  leaq (%rdi,%rdi), %rax\n  retq\n"
".size wide2, .-wide2\n"
".globl disp\n.type disp,@function\n"
"disp:\n  testl %edi, %edi\n  jne disp_far\n  movl $5, %eax\n  retq\n"
".size disp, .-disp\n"
".globl disp2\n.type disp2,@function\n"
"disp2:\n  pushq %rbx\n  callq wide2\n  jmp disp2_far\n"
".size disp2, .-disp2\n"
".globl mid\n.type mid,@function\n"
"mid:\n  leal (%rdi,%rdi,2), %eax\n  addl %esi, %eax\n  retq\n"
".size mid, .-mid\n"
".globl disp_far\n"
"disp_far:\n  pushq %rbx\n  callq wide\n  shrq $32, %rax\n  popq %rbx\n  retq\n"
".globl disp_far_end\n"
"disp_far_end:\n  int3\n"
".globl disp2_far\n"
"disp2_far:\n  shrq $32, %rax\n  popq %rbx\n  retq\n"
".globl disp2_far_end\n"
"disp2_far_end:\n  int3\n"
);
"""
NAMES = ["wide", "wide2", "disp", "disp2", "mid"]


@pytest.fixture(scope="module")
def img():
    return original(ASM, "x86_64-elf")


def _span(img, name: str) -> tuple[int, int]:
    return img.symbols[name], img.symbols[name] + img.functions[name].size


def multi_range(img) -> dict:
    """Ghidra's view (case FR): disp and disp2 own their far case blocks as a second body range."""
    funcs = fake_analyze(img, NAMES, calls={"disp": ["wide"], "disp2": ["wide2"]}, data={})(img.path)
    for name in ("disp", "disp2"):
        far = (img.symbols[f"{name}_far"], img.symbols[f"{name}_far_end"])
        f = funcs[img.symbols[name]]
        funcs[f.entry] = dataclasses.replace(f, body=[_span(img, name), far])
    return funcs


def separate(img) -> dict:
    """The control (case T4): the same case block is a function of its own."""
    funcs = fake_analyze(img, NAMES, calls={"disp2": ["wide2"]}, data={})(img.path)
    lo, hi = img.symbols["disp_far"], img.symbols["disp_far_end"]
    funcs[lo] = dataclasses.replace(funcs[img.symbols["disp"]], name="caseD_0", entry=lo, body=[(lo, hi)],
                                    callees=[(img.symbols["wide"], "wide")])
    return funcs


@pytest.mark.parametrize("view", [multi_range, separate])
def test_a_call_site_in_any_body_range_is_seen(img, view):
    look = pipeline.return_use_lookup(img, view(img))
    wide = img.symbols["wide"]
    u = look(wide)
    assert (u.sites, u.width, u.readers) == (1, 8, [img.symbols["disp_far"] + 1]), u
    # The caller returns the upper half of wide's result: its own callers (unseen) get it, and no label on
    # them ("callers use only the low 4 bytes") would be enough.
    r = look.return_label(wide, 4)
    assert retuse.mask_width(r.full.known) == 8 and r.chain == [], (r.seen, r.full)


def test_demand_follows_a_jump_into_another_range_of_the_body(img):
    """disp2's jump to its second range stays inside disp2 (it used to be taken for a tail call, after which
    nothing reads the result register), so the shift there demands the upper half of wide2's result."""
    look = pipeline.return_use_lookup(img, multi_range(img))
    r = look.return_label(img.symbols["wide2"], 4)
    assert retuse.mask_width(r.full.known) == 8 and r.chain == [], (r.seen, r.full)
    assert [s.caller for s in r.full.sites] == [img.symbols["disp2"]]


def test_overlapping_and_repeated_ranges_are_read_once(img):
    funcs = multi_range(img)
    f = funcs[img.symbols["disp"]]
    lo, hi = img.symbols["disp_far"], img.symbols["disp_far_end"]
    funcs[f.entry] = dataclasses.replace(f, body=list(f.body) + [(lo, hi), (lo + 1, hi), (lo, lo + 1)])
    look = pipeline.return_use_lookup(img, funcs)
    u = look(img.symbols["wide"])
    assert (u.sites, u.width) == (1, 8), u
    assert len(look.return_label(img.symbols["wide"], 4).seen.sites) == 1


def test_body_range_merges_and_puts_the_entrys_range_first():
    r = retuse.body_range(0x20, [(0x40, b"\x90" * 4), (0x10, b"\x90" * 8), (0x18, b"\xc3" * 16),
                                 (0x42, b"\x90" * 4), (0x50, b"")])
    assert (r.start, len(r.code)) == (0x10, 0x18)
    assert [(p.start, len(p.code)) for p in r.more] == [(0x40, 6)]
    assert r.holds(0x45) and not r.holds(0x46) and not r.holds(0x30)
    assert retuse.body_range(0x30, [(0x10, b"\x90")]) is None


def test_misread_code_in_any_range_makes_the_answers_safe():
    """decode_check's problems (decode-check-review.md F2: a read of the result hidden in a doubled-0x66
    immediate) count in every range of every caller. The asking function's own code is left out only where the
    proof and the testing read it: its ranges at or above its entry, not below the entry nor the gaps between."""
    bad = b"\x66\x66\xb8\x00\x00\x89\x03\xc3"
    own = retuse.CodeRange(0x1000, b"\xc3")
    for more, skipped in (((0x2000, bad),), True), (((0x0f00, bad),), False):
        fs = {0x1000: retuse.CodeRange(0x1000, b"\xc3", tuple(retuse.CodeRange(a, c) for a, c in more))}
        assert retuse.unreadable(X86_64, fs) != ""
        assert (retuse.unreadable(X86_64, fs, skip=0x1000) == "") is skipped
    other = {0x1000: own, 0x3000: retuse.CodeRange(0x3000, b"\xc3", (retuse.CodeRange(0x2000, bad),))}
    assert retuse.unreadable(X86_64, other, skip=0x1000) != ""
    # A gap between the asking function's ranges can hold another function: misread bytes there still count.
    gap = {0x1000: retuse.CodeRange(0x1000, b"\xc3", (retuse.CodeRange(0x3000, b"\xc3"),)),
           0x2000: retuse.CodeRange(0x2000, bad)}
    assert retuse.unreadable(X86_64, gap, skip=0x1000) != ""


# ------------------------------------------------------------------------------------------- end to end

NARROW = "int wide(long x)\n{\n    return (int)(x * 2);\n}\n"
WIDE = "long wide(long x)\n{\n    return x * 2;\n}\n"
FAST = pipeline.Options(timeout_ms=None, fuzz_proven=20, fuzz_tested=20, max_repairs=0)


def _run(img, funcs: dict, c_source: str) -> dict:
    out_dir = Path(tempfile.mkdtemp(prefix="drdoom-o2-")) / "out"
    console = Console(record=True, width=200, color_system=None)
    pipeline.run(img.path, out_dir, FakeScribe({"wide": [answer("wide", c_source)]}),
                 Output("quiet", console=console, err_console=console), analyze=lambda _: funcs, options=FAST,
                 functions=["wide"])
    doc = json.loads((out_dir / "report.json").read_text())
    return next(f for f in doc["functions"] if f["orig_name"] == "wide")


def _rounds(fn: dict) -> str:
    return " | ".join(f"{r['stage']} {r['outcome']}: {r['detail']}" for r in fn["rounds"])


@pytest.mark.parametrize("view", [multi_range, separate])
def test_narrow_return_type_is_rejected_wherever_the_caller_is(img, view):
    """FR: `int wide(long)` holds only in the low 4 bytes, and disp's second range uses all 8. Rejected, as in
    T4 (the same caller as a function of its own); before the fix FR was PROVEN (assumes return type int)."""
    fn = _run(img, view(img), NARROW)
    assert fn["verdict"] not in pipeline.CERTIFIED, (fn["verdict"], fn["label"], _rounds(fn))
    assert "callers in the original binary depend on 8 byte(s) of the return register" in _rounds(fn), _rounds(fn)


def test_full_width_return_type_is_proven(img):
    fn = _run(img, multi_range(img), WIDE)
    assert fn["verdict"] == pipeline.PROVEN, (fn["verdict"], fn["label"], _rounds(fn))


# ------------------------------------------------------------------------------------------- never returns

def test_functions_from_bodies_keeps_every_range():
    class F:
        def __init__(self, name, body):
            self.name, self.body = name, body
    fs = noreturn.functions_from_bodies({0x1004: F("f", [(0x1000, 0x1002), (0x1004, 0x1010), (0x1040, 0x1048),
                                                         (0x1044, 0x1050), (0x1050, 0x1058)]),
                                         0x2000: F("g", [(0x1f00, 0x1f10)])})
    assert [(f.name, f.addr, f.size, f.more) for f in fs] == [("f", 0x1004, 12, ((0x1000, 0x1002),
                                                                                (0x1040, 0x1058)))]


def test_never_returns_through_a_far_body_range():
    """f jumps to its second range, past g: 80 bytes of nops and a ud2. Read as f's own code, f never returns;
    as a tail call to unknown code, the 64 bytes examined there run out first ("may return")."""
    from tests.test_noreturn import _image
    far = 0x10
    code = b"\xeb" + bytes([far - 2]) + b"\xc3" * (far - 2) + b"\x90" * 80 + b"\x0f\x0b"
    image = _image(code, {"f": (0, 2), "g": (2, 1)})

    class F:
        def __init__(self, name, body):
            self.name, self.body = name, body
    single = noreturn.Analysis(image, [noreturn.binfmt.Function("f", 0x1000, 2),
                                       noreturn.binfmt.Function("g", 0x1002, 1)])
    assert not single.never_returns(0x1000)
    funcs = {0x1000: F("f", [(0x1000, 0x1002), (0x1000 + far, 0x1000 + len(code))]),
             0x1002: F("g", [(0x1002, 0x1003)])}
    a = noreturn.Analysis(image, noreturn.functions_from_bodies(funcs))
    assert a.never_returns(0x1000), a.decision(0x1000).reason
    assert not a.never_returns(0x1002)
    assert a.decision(0x1000 + far).name == "f+0x10"


def test_a_return_in_a_far_body_range_still_returns():
    from tests.test_noreturn import _image
    code = b"\xeb\x0e" + b"\xc3" * 14 + b"\xc3"          # f: jmp far ; g: ret ... ; far: ret
    image = _image(code, {"f": (0, 2), "g": (2, 1)})

    class F:
        def __init__(self, name, body):
            self.name, self.body = name, body
    a = noreturn.Analysis(image, noreturn.functions_from_bodies(
        {0x1000: F("f", [(0x1000, 0x1002), (0x1010, 0x1011)]), 0x1002: F("g", [(0x1002, 0x1003)])}))
    d = a.decision(0x1000)
    assert not d.never_returns and "return instruction at 0x1010" in d.reason, d.reason
