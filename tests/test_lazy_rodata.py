"""Coverage gap G12: read-only data stated lazily.

Every byte of read-only data was one fact in every solver call (OpenSSL: 712,918 facts, 7-9 GB). Now a byte is
stated only where some read of initial memory may land (symex.Inputs.note_read), and equiv.check states more when
a difference's model reads a byte not stated against the image (_rodata_refinement; every byte after
RODATA_ROUNDS). Leaving a fact out only leaves initial memory less constrained, so an unsat answer stands; what a
sat answer gives is checked against the image before it counts (a counterexample, or the assumptions' consistency).

Gain: a function next to a 150 KB const table is proven (and refuted) in seconds, with a handful of facts.
Guards: a difference only an unstated byte could make is not reported (refined away, then PROVEN); a real
difference at a byte outside the first window is found and replays; a model of the assumptions that contradicts
an unstated byte is no witness.
"""

from __future__ import annotations

import z3

from drdoom import equiv, symex
from drdoom.arch import X86_64
from drdoom.symex import Signature as S
from tests.helpers import original, prove, prove_and_replay

WORDS = 150_000 // 8
BIG = ("const unsigned long long big_table[%d] = {" % WORDS
       + ", ".join(str((i * 2654435761) % 2**64) for i in range(WORDS)) + "};\n"
       "unsigned long long look(unsigned i) { return big_table[i %% %d]; }\n" % WORDS)
SMALL = "const unsigned char tbl[16] = {3,1,4,1,5,9,2,6,5,3,5,8,9,7,9,3};\n"
F = SMALL + "int f(unsigned i, int x) { return tbl[i & 15] + x * 2; }\n"
F_BAD = SMALL + "int f(unsigned i, int x) { return tbl[i & 15] + x * 2 + (i == 7); }\n"


def _facts_seen(monkeypatch) -> list:
    seen = []
    orig = equiv._assumptions_hold

    def spy(assume, timeout_ms=None, inputs=None):
        if inputs is not None:
            seen.append(len(inputs.facts))
        return orig(assume, timeout_ms, inputs)
    monkeypatch.setattr(equiv, "_assumptions_hold", spy)
    return seen


def test_a_function_next_to_a_big_table_needs_only_the_bytes_it_reads(monkeypatch):
    img = original(BIG + F, "x86_64-elf")
    seen = _facts_seen(monkeypatch)
    r = prove(img, "f", F, S(4, [4, 4]))
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    assert seen and seen[-1] < 1000, seen           # not the 150,000 bytes of big_table
    r = prove(img, "f", F_BAD, S(4, [4, 4]))
    assert r.verdict == equiv.COUNTEREXAMPLE, (r.verdict, r.reason)


# A 4 KB table whose bytes are i % 0x50: never 0x55, and 0x4f only at indices 0x4f, 0x9f, ... With RO_WINDOW
# shrunk to 0x100, a read at index i & 0xfff first gets only its first 256 bytes stated.
T = ("const unsigned char t[4096] = {" + ", ".join(str(i % 0x50) for i in range(4096)) + "};\n")
NEVER = T + "int g(unsigned i) { return t[i & 0xfff] == 0x55; }\n"
ZERO = T + "int g(unsigned i) { return 0; }\n"
HIGH = T + "int g(unsigned i) { return t[i & 0xfff] == 0x4f && (i & 0xfff) > 0x800; }\n"


def test_a_difference_only_an_unstated_byte_could_make_is_not_reported(monkeypatch):
    monkeypatch.setattr(symex, "RO_WINDOW", 0x100)
    rounds = []
    orig = equiv._rodata_refinement

    def spy(inputs, m, query):
        out = orig(inputs, m, query)
        rounds.append(out)
        return out
    monkeypatch.setattr(equiv, "_rodata_refinement", spy)
    img = original(NEVER, "x86_64-elf")
    r = prove(img, "g", ZERO, S(4, [4]))
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    assert True in rounds, rounds                   # a model against the image was asked again, not reported


def test_a_real_difference_past_the_first_window_is_found_and_replays(monkeypatch):
    monkeypatch.setattr(symex, "RO_WINDOW", 0x100)
    img = original(HIGH, "x86_64-elf")
    r, diffs, _ = prove_and_replay(img, "g", ZERO, S(4, [4]), {}, [])
    assert r.verdict == equiv.COUNTEREXAMPLE and diffs, (r.verdict, r.reason, diffs)


def test_a_model_against_an_unstated_byte_is_no_witness():
    inp = symex.Inputs(X86_64, [(0x200000, b"\x07")])
    assert not inp.facts                            # nothing read yet: nothing stated
    claim = z3.Select(inp.mem0_raw, z3.BitVecVal(0x200000, 64)) == 5
    ok, why, _ = equiv._assumptions_hold([claim], None, inp)
    assert not ok and "contradict" in why, why
    ok, _, _ = equiv._assumptions_hold([z3.Select(inp.mem0_raw, z3.BitVecVal(0x200000, 64)) == 7], None, inp)
    assert ok


def test_a_read_at_an_unbounded_index_states_the_window_from_the_table_on():
    """Review of G12: a read whose range can't be bounded (a table at a 64-bit index) got one byte stated, not
    the window, so a jump table's entries were unconstrained (an "unbounded indirect jump" refusal)."""
    inp = symex.Inputs(X86_64, [(0x200000, bytes(range(256)) * 512)])
    x = z3.BitVec("x", 64)
    inp.note_read(z3.BitVecVal(0x200010, 64) + x * 8)
    assert len(inp.facts) == symex.RO_WINDOW and min(inp.fact_addrs) == 0x200010, len(inp.facts)


def test_a_fact_stated_but_not_in_the_query_does_not_count_as_held():
    inp = symex.Inputs(X86_64, [(0x200000, b"\x07")])
    inp.state(0x200000, 0x200001)                  # stated, but not part of the query below
    claim = z3.Select(inp.mem0_raw, z3.BitVecVal(0x200000, 64)) == 5
    s = z3.Solver()
    s.add(claim)
    assert s.check() == z3.sat
    assert equiv._rodata_mismatch(inp, s.model(), [claim]) == [0x200000]
    assert equiv._rodata_mismatch(inp, s.model(), [claim, *inp.facts]) == []


def test_a_nicer_model_against_the_image_is_not_the_counterexample(monkeypatch):
    """Guard (review of G12): the model reported is chosen after the verdict (_friendly_model, replayable.prefer);
    one that reads an unstated byte with a value the image doesn't have is dropped for the checked one."""
    inp = symex.Inputs(X86_64, [(0x200000, b"\x07")])
    y = z3.BitVec("y", 8)
    fs = [z3.Select(inp.mem0_raw, z3.BitVecVal(0x200000, 64)) == y]

    def model(v: int) -> z3.ModelRef:
        s = z3.Solver()
        s.add(*fs, y == v)
        assert s.check() == z3.sat
        return s.model()
    checked, bad, good = model(7), model(5), model(7)
    assert equiv._image_checked(inp, bad, checked, fs) is checked
    assert equiv._image_checked(inp, good, checked, fs) is good
    calls = []
    orig = equiv._image_checked

    def spy(inputs, m, checked, query):
        calls.append(1)
        return orig(inputs, m, checked, query)
    monkeypatch.setattr(equiv, "_image_checked", spy)
    r = prove(original(F, "x86_64-elf"), "f", F_BAD, S(4, [4, 4]))
    assert r.verdict == equiv.COUNTEREXAMPLE and len(calls) == 2, (r.verdict, calls)


def test_a_deep_address_term_is_the_whole_range_not_a_crash():
    """A pointer stepped once per pass of an unrolled loop with calls in it makes a chain of terms deeper than
    Python's recursion limit (fresh corpus, ut_adam_free: drdoom FAILED with RecursionError). Past RANGE_DEPTH the
    range is the whole range, as for anything _bv_range can't tell; a shallow term keeps its precise range."""
    x = z3.BitVec("x", 64)
    t = z3.ZeroExt(56, z3.Extract(7, 0, x))
    assert symex._bv_range(t + 16, {}, [symex.RANGE_BUDGET]) == (16, 255 + 16)
    deep = t
    for i in range(5000):
        deep = (deep + 8) ^ z3.BitVecVal(i, 64)   # no rewrite flattens this
    assert symex._bv_range(deep, {}, [10**6]) == (0, 2**64 - 1)
