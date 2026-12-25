"""equiv._assumption_text: the assumptions recorded with a proof, whole, for the proof's architecture. Text that
applies only to x86-64 is left out on arm64 by clause, never by line, so no arm64 assumption loses a part."""

from __future__ import annotations

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64


def by_number(arch) -> dict[str, str]:
    return {t.split(".", 1)[0]: t for t in equiv._assumption_text(arch)}


def test_every_assumption_is_one_entry():
    x86 = by_number(X86_64)
    assert list(x86) == [f"A{i}" for i in range(1, len(x86) + 1)], list(x86)
    assert all("\n" not in t and "  " not in t for t in x86.values())


def test_arm64_a7_and_a8_are_complete():
    a = by_number(AARCH64)
    a7 = a["A7"]
    assert a7.startswith("A7. A callee that may reach the caller's frame"), a7
    assert "(into its own frame), or at a slot the caller saved a register in (one holding the register's entry " \
           "value at the call, from which the register is restored at exit), past the first byte (which is the " \
           "one-past-the-end pointer of the object below, allowed in C), unless it or an earlier callee was given " \
           "that slot's address; nor does the object the original accesses at exactly that address overlap such a " \
           "slot (the original doesn't overflow" in a7, a7
    assert "saved-register slots included, and leaves the same bytes there in both versions." in a7, a7
    assert a["A8"].endswith("(compiled code never reads its outgoing argument area back)."), a["A8"]


def test_x86_only_text_is_left_out_on_arm64_and_kept_on_x86():
    a, x = by_number(AARCH64), by_number(X86_64)
    assert not any("x86-64" in t for t in a.values()), [t for t in a.values() if "x86-64" in t]
    assert "A5" not in a and x["A5"].startswith("A5. (x86-64)")
    assert a["A3"].endswith("(callers don't pass pointers into a callee's future frame)."), a["A3"]
    assert "nor, on x86-64, at the return address the call pushed" in x["A3"]
    assert "that return address (x86-64) or at a slot the caller saved" in x["A7"]
    assert set(x) - set(a) == {"A5"}


def test_a6_is_per_byte_and_its_x86_clause_is_left_out_on_arm64():
    a, x = by_number(AARCH64), by_number(X86_64)
    assert "touch no byte of the function's stack window, unless a callee" in a["A6"], a["A6"]
    assert "nor (x86-64) the return address its call pushed" in x["A6"], x["A6"]


def test_float_assumptions_are_per_architecture():
    """A13 (the default floating-point mode) and A14 (floats at calls) name only the proof's own architecture's
    registers and rules."""
    a, x = by_number(AARCH64), by_number(X86_64)
    assert "FPCR = 0 on arm64" in a["A13"] and "MXCSR" not in a["A13"] and "Rosetta" not in a["A13"]
    assert "MXCSR = 0x1F80 on x86-64" in x["A13"] and "FPCR" not in x["A13"] and "M1" not in x["A13"]
    assert "XMM" not in a["A14"] and "d8-d15" in a["A14"] and "(arguments v0-v7, results v0-v3)" in a["A14"]
    assert "v0-v7" not in x["A14"] and "d8-d15" not in x["A14"] and "when AL > i" in x["A14"]
    assert "(arguments XMM0-7, results XMM0-1)" in x["A14"]
    for t in (*a.values(), *x.values()):
        # " ." only as stray punctuation, not in an ellipsis.
        assert "  " not in t and " ," not in t and " ." not in t.replace(" ...", "") and " ;" not in t, t


def test_library_functions_that_never_return_are_their_own_assumption():
    """A18: an import trusted by its name to never return, apart from A12's code judged by its instructions. Like
    A17, it is stated only in a proof that uses it."""
    for arch in (X86_64, AARCH64):
        assert "A18" not in by_number(arch)
        t = {x.split(".", 1)[0]: x for x in equiv._assumption_text(arch, ("A17", "A18"))}
        assert list(t) == [f"A{i}" for i in range(1, 19) if not (i == 5 and arch is AARCH64)], list(t)
        assert t["A18"].startswith("A18. An imported function whose name is on noreturn.py's list"), t["A18"]
        assert "Stated only" not in t["A18"] and "one line each" in t["A18"]
        assert "abort" not in t["A12"] and "A18" in t["A12"], t["A12"]
