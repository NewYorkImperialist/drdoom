"""Regression tests for the SLEIGH bugs found by checking against real CPUs (spike/SEMANTICS-VALIDATION.md).

Each pair below behaves the same way on hardware (expect PROVEN) or differently (expect COUNTEREXAMPLE).
Before src/drdoom/sleigh_fixes.py, every one of them got the opposite verdict.
"""

import pytest

from drdoom import equiv, replay
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove_and_replay

RET_A64 = 0xd65f03c0


def a64(*words: int) -> bytes:
    return b"".join(w.to_bytes(4, "little") for w in words + (RET_A64,))


def check(arch, a: bytes, b: bytes, sig: S):
    return equiv.check(arch, equiv.Version(a, 0x100000, "original"),
                       equiv.Version(b, equiv.RECOMPILED_BASE, "recompiled"), sig)


LDURSB = 0x38dfd000          # ldursb w0, [x0, #-3]
LDURB = 0x385fd000           # ldurb  w0, [x0, #-3]
LDURB_W8 = 0x385fd008        # ldurb  w8, [x0, #-3]
LDRSB = 0x39c00c00           # ldrsb  w0, [x0, #3]
LDRB_W8 = 0x39400c08         # ldrb   w8, [x0, #3]
SXTB = 0x13001d00            # sxtb   w0, w8
LDRSH = 0x79c00800           # ldrsh  w0, [x0, #4]
LDRH_W8 = 0x79400808         # ldrh   w8, [x0, #4]
SXTH = 0x13003d00            # sxth   w0, w8


def test_ldursb_is_signed():
    """§1.1: SLEIGH zero-extended LDURSB, so `signed char` and `unsigned char` loads were PROVEN equal."""
    r = check(AARCH64, a64(LDURSB), a64(LDURB), S(4, [8]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    assert check(AARCH64, a64(LDURSB), a64(LDURB_W8, SXTB), S(4, [8])).verdict == PROVEN


@pytest.mark.parametrize("load, plain, ext", [(LDRSB, LDRB_W8, SXTB), (LDRSH, LDRH_W8, SXTH)],
                         ids=["ldrsb", "ldrsh"])
def test_signed_load_into_w_zeroes_upper_half(load, plain, ext):
    """§1.1: a write to Wt zeroes bits 63:32; SLEIGH sign-extended to 64 bits (false counterexample)."""
    r = check(AARCH64, a64(load), a64(plain, ext), S(8, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("ldapr, ldar", [(0xb8bfc000, 0x88dffc00), (0x38bfc000, 0x08dffc00),
                                         (0x78bfc000, 0x48dffc00)], ids=["ldapr", "ldaprb", "ldaprh"])
def test_ldapr_w_zeroes_upper_half(ldapr, ldar):
    """§1.2: LDAPR Wt kept the upper half of Xt in SLEIGH; LDAR (correct in SLEIGH) zeroes it."""
    r = check(AARCH64, a64(ldapr), a64(ldar), S(8, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_ldapr_wrong_proven_is_caught():
    """§1.2, the wrong-PROVEN face: code that keeps the pointer's upper half is not an acquire load."""
    keep_upper = (0xb9400008, 0xb3407d00)     # ldr w8, [x0]; bfxil x0, x8, #0, #32
    r = check(AARCH64, a64(0xb8bfc000), a64(*keep_upper), S(8, [8]))
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)


@pytest.mark.parametrize("cset", [0x1a9fa7e0, 0x1a9f17e0], ids=["lt", "eq"])
def test_sbcs_wzr_flags_come_from_the_result(cset):
    """§1.3: with wzr as destination, SLEIGH set Z and cleared N whatever the result."""
    # cmp w2, w2 sets C, so sbcs wzr, w0, w1 compares w0 with w1 exactly as cmp w0, w1 does.
    a = a64(0x6b02005f, 0x7a01001f, cset)
    b = a64(0x6b01001f, cset)
    r = check(AARCH64, a, b, S(4, [4, 4, 4]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_lzcnt_same_register_carry():
    """§1.4: `lzcnt rdi, rdi` sets CF when the source was zero; SLEIGH tested the new value."""
    a = bytes.fromhex("f3480fbdff" "0f92c0" "0fb6c0" "c3")    # lzcnt rdi,rdi; setb al; movzx eax,al; ret
    b = bytes.fromhex("4885ff" "0f94c0" "0fb6c0" "c3")        # test rdi,rdi; sete al; movzx eax,al; ret
    r = check(X86_64, a, b, S(4, [8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_bsf_zero_source_keeps_destination():
    """P3: `bsf` with a zero source leaves the destination as it was (AMD, Intel parts, Rosetta)."""
    a = bytes.fromhex("4889f0" "480fbcc7" "c3")                        # mov rax,rsi; bsf rax,rdi; ret
    b = bytes.fromhex("4889f0" "4885ff" "7405" "f3480fbcc7" "c3")      # mov rax,rsi; test; je 1f; tzcnt; 1: ret
    r = check(X86_64, a, b, S(8, [8, 8]))
    assert r.verdict == PROVEN, (r.verdict, r.reason)


def test_replay_runs_ldapr():
    """§1.6: Unicorn's default AArch64 CPU raised an exception on LDAPR; replay must model a newer CPU."""
    code = a64(0xb8bfc000)
    word = b"\x78\x56\x34\x12"
    sc = replay.Scenario({"x0": 0xFFFF_FFFF_2000_0000, "sp": 0x7000_0000_0000, "x30": 0x5000_0000_0000},
                         lambda a: word[a - 0xFFFF_FFFF_2000_0000] if 0 <= a - 0xFFFF_FFFF_2000_0000 < 4 else 0,
                         [])
    run = replay.execute(AARCH64, [(0x100000, code)], 0x100000, sc, {}, set())
    assert run.error is None, run.error
    assert run.regs["x0"] == 0x12345678


CTZ64_GOOD = ("int f(unsigned long long x) { if (!x) return 64; int n = 0; "
              "if (!(x & 0xffffffffULL)) { n += 32; x >>= 32; } if (!(x & 0xffff)) { n += 16; x >>= 16; } "
              "if (!(x & 0xff)) { n += 8; x >>= 8; } if (!(x & 0xf)) { n += 4; x >>= 4; } "
              "if (!(x & 3)) { n += 2; x >>= 2; } if (!(x & 1)) n += 1; return n; }\n")


def test_tzcnt64_closed_form():
    """64-bit tzcnt through its closed form: proves, survives fuzzing, and a wrong rewrite still replays."""
    orig = original("int f(unsigned long long x) { return x ? __builtin_ctzll(x) : 64; }\n", "x86_64-elf")
    r, _, fuzz_fail = prove_and_replay(orig, "f", CTZ64_GOOD, S(4, [8]), {}, [], fuzz=300)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)
    bad = CTZ64_GOOD.replace("n += 16; x >>= 16;", "n += 15; x >>= 16;")
    r, diffs, _ = prove_and_replay(orig, "f", bad, S(4, [8]), {}, [], fuzz=0)
    assert r.verdict == COUNTEREXAMPLE and diffs, (r.verdict, r.reason)


def test_bsr_closed_form():
    """bsr (what clang emits for 31 - clz without lzcnt) through its closed form, checked by fuzzing too."""
    orig = original("int f(unsigned x) { return x ? 31 - __builtin_clz(x) : -1; }\n", "x86_64-elf")
    good = ("int f(unsigned x) { if (!x) return -1; int n = 0; "
            "if (x >> 16) { n += 16; x >>= 16; } if (x >> 8) { n += 8; x >>= 8; } "
            "if (x >> 4) { n += 4; x >>= 4; } if (x >> 2) { n += 2; x >>= 2; } if (x >> 1) n += 1; return n; }\n")
    r, _, fuzz_fail = prove_and_replay(orig, "f", good, S(4, [4]), {}, [], fuzz=300)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)
