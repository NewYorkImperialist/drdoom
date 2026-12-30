"""A prover counterexample that differs only in a stack-frame slot below everything a callee is pointed at (where
compilers keep temporaries) goes on to random testing with no proof, which labels the result (replay.SKIP_FRAME_TEMP):
correct C was sent back over a spill slot (zlib deflate_stored). Any other difference is still the counterexample.

Through pipeline.check_candidate (tests/test_types_from_ir.check), as the real tool does.
"""
from __future__ import annotations

from drdoom import equiv, pipeline, replay, verify
from drdoom.symex import Signature
from tests.helpers import _pair, original
from tests.test_types_from_ir import check

# s.t sits below s.x, the only thing use() is pointed at, and is written but never read back (the store stays:
# s escapes). The two versions leave a different value there (7 vs 8) and behave the same unless use() reads
# below its pointer.
ORIG = ("__attribute__((noinline)) void use(int *p) { p[1] += 1; }\n"
        "struct S { long t; int x[4]; };\n"
        "int f(int a) { struct S s = {0, {a, 0, 0, 0}}; s.t = 7; use(s.x); "
        "return s.x[0]; }\n")
REC = ("#include <stddef.h>\nvoid use(int *p);\n"
       "struct S { long t; int x[4]; };\n"
       "_Static_assert(offsetof(struct S, t) == 0, \"t\");\n"
       "_Static_assert(offsetof(struct S, x) == 8, \"x\");\n"
       "int f(int a) { struct S s = {0, {a, 0, 0, 0}}; s.t = 8; use(s.x); "
       "return s.x[0]; }\n")
# A field of the object use() is pointed at differs: a real difference, whatever the temporaries.
WRONG = REC.replace("{a, 0, 0, 0}", "{a, 1, 0, 0}")
LABEL = verify.SKIP_LABELS[replay.SKIP_FRAME_TEMP]


def test_counterexample_only_in_frame_temporaries_is_checked_by_labelled_testing():
    img = original(ORIG, "x86_64-elf")
    p = _pair(img, "f", REC, Signature(4, [4]), {img.symbols["use"]: Signature(0, [8])}, ["use"])
    r = p.prove(60_000)
    assert r.verdict == equiv.COUNTEREXAMPLE and "stack frame byte" in r.reason, (r.verdict, r.reason)
    assert "outside every object" in p.frame_temps_only(r.counterexample)

    rep, c = check("x86_64-elf", ORIG, REC, "int f(int a)", {"use": "void use(int *p)"})
    assert c.done and rep.verdict == pipeline.TESTED, (rep.verdict, rep.detail, rep.prover)
    assert LABEL in rep.assumes and rep.label, (rep.assumes, rep.label)
    assert rep.counterexample is None and rep.prover["verdict"] == equiv.COUNTEREXAMPLE
    assert "stack frame byte" in rep.prover["frame_temporaries"], rep.prover
    assert rep.detail.startswith("prover COUNTEREXAMPLE only in a stack-frame slot"), rep.detail


def test_counterexample_with_another_difference_still_goes_back():
    img = original(ORIG, "x86_64-elf")
    p = _pair(img, "f", WRONG, Signature(4, [4]), {img.symbols["use"]: Signature(0, [8])}, ["use"])
    r = p.prove(60_000)
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason)
    assert p.frame_temps_only(r.counterexample) == ""

    rep, c = check("x86_64-elf", ORIG, WRONG, "int f(int a)", {"use": "void use(int *p)"})
    assert not c.done and c.kind == "counterexample", (rep.verdict, rep.detail)
    assert rep.counterexample and rep.counterexample["source"] == "prover", rep.counterexample


# Review of 567e42d: the temporary always differs, and the C also writes a global on one rare input. The first
# counterexample differs only in the temporary; asking again with those bytes left out finds the global.
ORIG_G = "int g;\n" + ORIG
RARE = REC.replace("void use(int *p);\n", "void use(int *p);\nextern int g;\n").replace(
    "use(s.x); ", "if ((unsigned)a * 0x9E3779B1u == 0x12345678u) g = 1; use(s.x); ")


def test_a_rarer_difference_behind_a_frame_temporary_still_goes_back():
    rep, c = check("x86_64-elf", ORIG_G, RARE, "int f(int a)", {"use": "void use(int *p)"}, globals_=["g"])
    assert not c.done and c.kind == "counterexample", (rep.verdict, rep.detail, rep.prover)
    cx = rep.counterexample
    assert cx["source"] == "prover" and any("memory" in d for d in [cx["differs"], *cx["replay"]]), cx
    # Whichever model the first query gives, the one with the temporaries left out names the global.
    img = original(ORIG_G, "x86_64-elf")
    p = _pair(img, "f", RARE, Signature(4, [4]), {img.symbols["use"]: Signature(0, [8])}, ["use", "g"])
    r = p.prove(60_000, frame_temp_blind=True)
    assert r.verdict == equiv.COUNTEREXAMPLE and "memory" in r.reason and "frame" not in r.reason, (r.verdict, r.reason)


def test_the_prover_leaves_out_only_bytes_below_every_pointer_when_asked():
    from tests.test_replay_model import CALL_H, H, pair

    def ver(tmp, field=5):
        return (f"  sub rsp, 24\n  mov dword ptr [rsp], {tmp}\n  mov dword ptr [rsp+8], {field}\n"
                f"  lea rdi, [rsp+8]\n{CALL_H}  xor eax, eax\n  add rsp, 24\n  ret\n")
    temp = pair(ver(7), ver(8), Signature(4, []), {H: Signature(0, [8])})
    assert temp.prove(60_000).verdict == equiv.COUNTEREXAMPLE
    assert temp.prove(60_000, frame_temp_blind=True).verdict == equiv.PROVEN
    field = pair(ver(7), ver(7, 6), Signature(4, []), {H: Signature(0, [8])})
    r = field.prove(60_000, frame_temp_blind=True)
    assert r.verdict == equiv.COUNTEREXAMPLE and "stack frame byte at entry sp-16" in r.reason, (r.verdict, r.reason)
