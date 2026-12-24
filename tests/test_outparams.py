"""Out-parameters and local buffers: a callee that reads or writes the caller's frame through a pointer
(spike/SOUNDNESS-AUDIT.md F2; the model is spike/rd2/CALLEE-MODELS.md, "frame" policy).

The corpus is spike/rd2/pairs.py: 6 wrong pairs (B*) and 8 correct ones (G*), each on both targets. Each case
is first checked against real execution with the real callee code (tests/realrun.py), so the labels are
ground truth, not opinions. Then:
  * a wrong pair must not be PROVEN;
  * a correct pair must be PROVEN and survive fuzzing (replay writes what the callee leaves in the frame), except
    where the two frames are laid out differently: the frame policy needs the pointer at the same place in
    both versions, so those are UNSUPPORTED (callee summaries would prove them).

Callee bodies hide their results and memory effects from clang with empty `asm` statements (OPQ, ESC);
otherwise clang specialises the original caller to the visible callee body.
"""

from __future__ import annotations

import pytest

from drdoom.equiv import PROVEN, UNSUPPORTED
from drdoom.symex import Signature as S
from tests import realrun
from tests.helpers import _pair, original

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

NI = ("#ifndef OPQ\n#define OPQ(x) ({ __typeof__(x) _t = (x); __asm__ volatile(\"\" : \"+r\"(_t)); _t; })\n"
      "#define ESC(p) __asm__ volatile(\"\" : : \"r\"(p) : \"memory\")\n#endif\n"
      "__attribute__((noinline)) ")

# name: (expect, original C, recovered C, f's signature, {callee: signature}, argument count of f)
CASES = {
    # ---- the audit's F2 demos and four more wrong pairs: must not be PROVEN
    "B1_ignores_write": ("bad",
        NI + "int g(int *p) { int old = *p; *p = 5; return OPQ(old != 7); }\nint f(void) { int x = 0; g(&x); return x; }\n",
        "int g(int *p);\nint f(void) { int x = 0; g(&x); return 0; }\n",
        S(4, []), {"g": S(4, [8])}, 0),
    "B2_hands_other_value": ("bad",
        NI + "int g(int *p) { int old = *p; *p = 5; return OPQ(old != 7); }\nint f(void) { int x = 0; return g(&x) * 2; }\n",
        "int g(int *p);\nint f(void) { int x = 7; return g(&x) * 2; }\n",
        S(4, []), {"g": S(4, [8])}, 0),
    # a callee keeps the pointer; a later callee writes through it
    "B3_escape_later": ("bad",
        "int *saved;\n" + NI + "void reg(int *p) { saved = p; }\n" + NI + "void trigger(void) { *saved = 5; }\n"
        "int f(void) { int v = 0; reg(&v); trigger(); return v; }\n",
        "void reg(int *p);\nvoid trigger(void);\nint f(void) { int v = 0; reg(&v); trigger(); return 0; }\n",
        S(4, []), {"reg": S(0, [8]), "trigger": S(0, [])}, 0),
    "B4_struct_field": ("bad",
        "struct P { int a, b; };\n" + NI + "int sum(struct P *p) { return OPQ(p->a * 3 + p->b); }\n"
        "int f(int x) { struct P p = { x, 1 }; return sum(&p) + 1; }\n",
        "struct P { int a, b; };\nint sum(struct P *p);\nint f(int x) { struct P p = { x, 2 }; return sum(&p) + 1; }\n",
        S(4, [4]), {"sum": S(4, [8])}, 1),
    # the callee writes 8 bytes; the recovered C passes a 4-byte object next to another local
    "B5_undersized_object": ("bad",
        NI + "void get8(long *p) { ESC(p); *p = 0x100000005; }\n"
        + NI + "int use2(int *a, int *b) { return OPQ(*a * 10 + *b); }\n"
        "int f(void) { long v = 0; int w = 3; get8(&v); return use2((int *)&v, &w); }\n",
        "void get8(long *p);\nint use2(int *a, int *b);\n"
        "int f(void) { struct { int v; int w; } s = { 0, 3 }; get8((long *)&s.v); return use2(&s.v, &s.w); }\n",
        S(4, []), {"get8": S(0, [8]), "use2": S(4, [8, 8])}, 0),
    # a pointer into the middle of an array: the callee legitimately reads p[-1]
    "B6_array_middle": ("bad",
        NI + "int h(int *p) { return OPQ(p[-1] * 100 + p[0]); }\n"
        "int f(int x) { int a[2]; a[0] = x; a[1] = 7; return h(&a[1]) + 1; }\n",
        "int h(int *p);\nint f(int x) { int a[2]; a[0] = 7; a[1] = x; return h(&a[0]) + 1; }\n",
        S(4, [4]), {"h": S(4, [8])}, 1),

    # ---- correct rewrites
    "G1_out_if": ("good",
        NI + "int get(int *p) { ESC(p); *p = 42; return OPQ(1); }\nint f(void) { int v; if (get(&v)) return v; return -1; }\n",
        "int get(int *p);\nint f(void) { int v; int ok = get(&v); return ok ? v : -1; }\n",
        S(4, []), {"get": S(4, [8])}, 0),
    "G2_two_outs_reordered": ("good",
        NI + "void get2(int *a, long *b) { ESC(a); ESC(b); *a = 3; *b = 4; }\n"
        "long f(long x) { int v; long w; get2(&v, &w); return v + w + x; }\n",
        "void get2(int *a, long *b);\nlong f(long x) { long w; int v; get2(&v, &w); return x + (w + v); }\n",
        S(8, [8]), {"get2": S(0, [8, 8])}, 1),
    "G3_struct_out": ("good",
        "struct S { int a, b; };\n" + NI + "void fill(struct S *s) { ESC(s); s->a = 6; s->b = 7; }\n"
        "int f(void) { struct S s; fill(&s); return s.a * s.b; }\n",
        "struct S { int a, b; };\nvoid fill(struct S *s);\nint f(void) { struct S s; fill(&s); return s.b * s.a; }\n",
        S(4, []), {"fill": S(0, [8])}, 0),
    # same C semantics, but the recovered version has an extra live local, so the frames differ
    "G4_layout_shift": ("good",
        NI + "int get(int *p) { ESC(p); *p = 42; return OPQ(1); }\n" + NI + "int g2(int *q) { return OPQ(*q + 1); }\n"
        "int f(int x) { int v = x; get(&v); return v; }\n",
        "int get(int *p);\nint g2(int *q);\n"
        "int f(int x) { volatile long pad = x; int v = x; get(&v); return v + (int)(pad - pad); }\n",
        S(4, [4]), {"get": S(4, [8]), "g2": S(4, [8])}, 1),
    "G5_set_then_use": ("good",
        NI + "void set(int *p) { *p += 2; }\n" + NI + "int use(int *p) { return OPQ(*p * 3); }\n"
        "int f(int x) { int v = x; set(&v); return use(&v) + v; }\n",
        "void set(int *p);\nint use(int *p);\nint f(int x) { int v = x; set(&v); int r = use(&v); return v + r; }\n",
        S(4, [4]), {"set": S(0, [8]), "use": S(4, [8])}, 1),
    "G6_array_in": ("good",
        NI + "int sum(const int *a, int n) { int s = 0; for (int i = 0; i < n; i++) s += a[i]; return OPQ(s); }\n"
        "int f(int x) { int a[4] = { x, x + 1, x + 2, x + 3 }; return sum(a, 4); }\n",
        "int sum(const int *a, int n);\nint f(int x) { int a[4]; for (int i = 0; i < 4; i++) a[i] = x + i; return sum(a, 4); }\n",
        S(4, [4]), {"sum": S(4, [8, 4])}, 1),
    # zlib's uncompress: passes the address of a local copy of a parameter
    "G7_uncompress_like": ("good",
        NI + "int inner(unsigned char *d, unsigned long *dl, const unsigned char *s, unsigned long *sl) "
        "{ ESC(sl); *dl = *sl * 2; return OPQ((int)*sl); }\n"
        "int f(unsigned char *d, unsigned long *dl, const unsigned char *s, unsigned long sl) "
        "{ return inner(d, dl, s, &sl); }\n",
        "int inner(unsigned char *d, unsigned long *dl, const unsigned char *s, unsigned long *sl);\n"
        "int f(unsigned char *d, unsigned long *dl, const unsigned char *s, unsigned long sl) "
        "{ unsigned long len = sl; return inner(d, dl, s, &len); }\n",
        S(4, [8, 8, 8, 8]), {"inner": S(4, [8, 8, 8, 8])}, 4),
    # the identical C (the common case when the LLM gets it right)
    "G8_identical_out": ("good",
        NI + "int parse(const char *s, long *out) { ESC(out); *out = s[0] - '0'; return OPQ(s[0] != 0); }\n"
        "long f(const char *s) { long v; if (!parse(s, &v)) return -1; return v * 10; }\n",
        "int parse(const char *s, long *out);\nlong f(const char *s) { long v; if (!parse(s, &v)) return -1; return v * 10; }\n",
        S(8, [8]), {"parse": S(4, [8, 8])}, 1),
}

# More pairs for the parts of the model the corpus doesn't reach: what a callee that saw the frame hands back
# (its result, a pointer it kept) may point into the frame, and a frame address stored inside an object the
# callee gets. name: as CASES, plus the globals the recovered C uses.
EXTRA = {
    "T1_callee_returns_frame_pointer": ("bad",
        NI + "int *pick(int *a) { ESC(a); return OPQ(a); }\n"
        "int f(void) { int a[2] = { 1, 2 }; int *q = pick(a); *q = 5; return a[0]; }\n",
        "int *pick(int *a);\nint f(void) { int a[2] = { 1, 2 }; int *q = pick(a); int r = a[0]; *q = 5; return r; }\n",
        S(4, []), {"pick": S(8, [8])}, 0, []),
    "T1_same": ("good",
        NI + "int *pick(int *a) { ESC(a); return OPQ(a); }\n"
        "int f(void) { int a[2] = { 1, 2 }; int *q = pick(a); *q = 5; return a[0]; }\n",
        "int *pick(int *a);\nint f(void) { int a[2] = { 1, 2 }; int *q = pick(a); *q = 5; return a[0]; }\n",
        S(4, []), {"pick": S(8, [8])}, 0, []),
    "T2_kept_pointer_used_by_caller": ("bad",
        "int *saved;\n" + NI + "void reg(int *p) { saved = p; }\n"
        "int f(void) { int v = 0; reg(&v); *saved = 5; return v; }\n",
        "extern int *saved;\nvoid reg(int *p);\nint f(void) { int v = 0; reg(&v); int old = v; *saved = 5; return old; }\n",
        S(4, []), {"reg": S(0, [8])}, 0, ["saved"]),
    "T3_frame_address_inside_object": ("bad",
        "struct R { int *out; long pad; };\n" + NI + "void submit(struct R *r) { ESC(r); *r->out = 5; }\n"
        "int f(void) { int v = 0; struct R r = { &v, 0 }; submit(&r); return v; }\n",
        "struct R { int *out; long pad; };\nvoid submit(struct R *r);\n"
        "int f(void) { int v = 0; struct R r = { &v, 0 }; submit(&r); return 0; }\n",
        S(4, []), {"submit": S(0, [8])}, 0, []),
    "T3_same": ("good",
        "struct R { int *out; long pad; };\n" + NI + "void submit(struct R *r) { ESC(r); *r->out = 5; }\n"
        "int f(void) { int v = 0; struct R r = { &v, 0 }; submit(&r); return v; }\n",
        "struct R { int *out; long pad; };\nvoid submit(struct R *r);\n"
        "int f(void) { int v = 0; struct R r = { &v, 0 }; submit(&r); return v; }\n",
        S(4, []), {"submit": S(0, [8])}, 0, []),
}

TARGETS = ["aarch64-macho", "x86_64-elf"]

# Correct pairs whose two frames put the passed object at different places: UNSUPPORTED under the frame policy.
LAYOUT_DIFFERS = {("G2_two_outs_reordered", "aarch64-macho"), ("G4_layout_shift", "aarch64-macho"),
                  ("G4_layout_shift", "x86_64-elf")}


def _case(name: str, target: str):
    expect, orig_c, rec_c, sig, callees, nargs, *pins = CASES[name] if name in CASES else EXTRA[name]
    orig = original(orig_c, target)
    callee_sigs = {orig.symbols[n]: s for n, s in callees.items()}
    pair = _pair(orig, "f", rec_c, sig, callee_sigs, list(callees) + (pins[0] if pins else []))
    return expect, pair, sig, nargs


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("name", [n for n, c in {**CASES, **EXTRA}.items() if c[0] == "bad"])
def test_wrong_outparam_pair_is_not_proven(name, target):
    _, pair, sig, nargs = _case(name, target)
    assert realrun.differs(pair, sig.ret_bytes, nargs), "the label is wrong: the versions agree in real execution"
    r = pair.prove()
    assert r.verdict != PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("name", [n for n, c in {**CASES, **EXTRA}.items() if c[0] == "good"])
def test_correct_outparam_pair_is_proven(name, target):
    _, pair, sig, nargs = _case(name, target)
    real = realrun.differs(pair, sig.ret_bytes, nargs)
    assert real is None, f"the label is wrong: {real}"
    r = pair.prove()
    if (name, target) in LAYOUT_DIFFERS:
        assert r.verdict == UNSUPPORTED, (r.verdict, r.reason)
        return
    assert r.verdict == PROVEN, (r.verdict, r.reason)
    rep = pair.fuzz(100, seed=f"{target}:{name}")
    assert rep.ok, (rep.failing_run, rep.failure)


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("name", ["B1_ignores_write", "B2_hands_other_value", "B3_escape_later",
                                  "T1_callee_returns_frame_pointer"])
def test_outparam_counterexample_replays(name, target):
    """Replay writes what the counterexample's callee left in the frame, and compares what a callee reads
    through its pointer, so these counterexamples show up in the emulator too."""
    _, pair, _, _ = _case(name, target)
    r = pair.prove()
    assert r.counterexample is not None, (r.verdict, r.reason)
    assert pair.replay(r.counterexample), r.reason
