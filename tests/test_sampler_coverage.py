"""Random testing finds differences that show only at a constant of the code, at aliasing or neighbouring pointer
arguments, or at memory words that are zero or a constant (replay.Sampler).

Each wrong pair below slipped through 200 runs of the old sampler (independent pointers, hashed memory, only the
fixed special values). Every check runs the normal 200 runs of verify.Pair.fuzz with a fixed seed, so it is
deterministic. Measured over 400-600 scenarios per case and target, 2-10% of runs catch each case (the
weakest, a pointer to the next 24-byte struct, about 2.5%), so another seed misses one in 200 runs with
probability up to about 1e-2, and in the 500 runs of a TESTED verdict up to about 3e-6.
"""

from __future__ import annotations

import random

import pytest

from drdoom import replay
from drdoom.arch import X86_64
from drdoom.symex import Signature
from tests.helpers import _pair, original

TARGETS = ["x86_64-elf", "aarch64-elf"]
RUNS = 200
SEED = "sampler-coverage"

MAGIC = "int f(int x) { return x * 3; }\n"
MAGIC_REC = "int f(int x) { return x == 0x12345678 ? 0 : x * 3; }\n"
STRUCT = "struct s { long a, b, c; };\n"
COPY = "void f(long *a, long *b) { *a = *b + 1; }\n"


def word(sc, addr: int, n: int = 8) -> int:
    """The n bytes of the scenario's memory at addr (memory the functions below read and never write)."""
    return int.from_bytes(bytes(sc.mem((addr + i) % 2**64) for i in range(n)), "little")


# name: (original C, recovered C, signature, the input that shows the difference). A failure must be at that
# input, not some other one (an emulator artifact would not count). a: the argument register values.
WRONG = {
    # A constant only the recovered C compares with.
    "magic_in_rewrite": (MAGIC, MAGIC_REC, Signature(4, [4]), lambda sc, a: a[0] % 2**32 == 0x12345678),
    # A constant only the original compares with.
    "magic_in_original": (MAGIC_REC, MAGIC, Signature(4, [4]), lambda sc, a: a[0] % 2**32 == 0x12345678),
    # A small constant outside the special values.
    "small_magic": (MAGIC, "int f(int x) { return x == 5 ? 0 : x * 3; }\n", Signature(4, [4]),
                    lambda sc, a: a[0] % 2**32 == 5),
    # A 64-bit constant (x86 movabs, arm64 mov / movk).
    "magic64": ("long f(long x) { return x + 1; }\n",
                "long f(long x) { return x == 0x123456789abcdefL ? 0 : x + 1; }\n", Signature(8, [8]),
                lambda sc, a: a[0] == 0x123456789abcdef),
    # Pointer arguments that alias, or point at the next element.
    "alias": (COPY, "void f(long *a, long *b) { if (a == b) { *a = 0; return; } *a = *b + 1; }\n",
              Signature(0, [8, 8]), lambda sc, a: a[0] == a[1]),
    "alias_adjacent": (COPY, "void f(long *a, long *b) { if (a + 1 == b) { *a = 0; return; } *a = *b + 1; }\n",
                       Signature(0, [8, 8]), lambda sc, a: a[1] == a[0] + 8),
    "alias_next_struct": (STRUCT + "long f(struct s *a, struct s *b) { return a->a; }\n",
                          STRUCT + "long f(struct s *a, struct s *b) { return a + 1 == b ? 0 : a->a; }\n",
                          Signature(8, [8, 8]), lambda sc, a: a[1] == a[0] + 24),
    # A struct field the sampler never sets that is zero, all ones, or a constant.
    "field_zero": (STRUCT + "long f(struct s *p) { return p->a; }\n",
                   STRUCT + "long f(struct s *p) { return p->c == 0 ? 0 : p->a; }\n", Signature(8, [8]),
                   lambda sc, a: word(sc, a[0] + 16) == 0),
    "field_magic": (STRUCT + "long f(struct s *p) { return p->a; }\n",
                    STRUCT + "long f(struct s *p) { return p->c == 0x1234567 ? 0 : p->a; }\n", Signature(8, [8]),
                    lambda sc, a: word(sc, a[0] + 16) == 0x1234567),
    "field_all_ones": (STRUCT + "long f(struct s *p) { return p->a; }\n",
                       STRUCT + "long f(struct s *p) { return p->c == -1 ? 0 : p->a; }\n", Signature(8, [8]),
                       lambda sc, a: word(sc, a[0] + 16) == 2**64 - 1),
    "int_field_magic": ("struct t { int a, b, c, d; };\nint f(struct t *p) { return p->a; }\n",
                        "struct t { int a, b, c, d; };\nint f(struct t *p) { return p->d == 0x5eed ? 0 : p->a; }\n",
                        Signature(4, [8]), lambda sc, a: word(sc, a[0] + 12, 4) == 0x5eed),
}

# Pairs that behave the same, with the same constants, pointers and fields: no false difference.
SAME = {
    "magic": (MAGIC_REC, "int f(int x) { if (x == 0x12345678) return 0; return 3 * x; }\n", Signature(4, [4])),
    "alias": (COPY, "void f(long *a, long *b) { long t = *b; *a = t + 1; }\n", Signature(0, [8, 8])),
    "field": (STRUCT + "long f(struct s *p) { return p->c == 0 ? p->b : p->a; }\n",
              STRUCT + "long f(struct s *p) { long c = p->c; if (!c) return p->b; return p->a; }\n",
              Signature(8, [8])),
}


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("case", sorted(WRONG))
def test_difference_found_within_the_normal_runs(case, target):
    orig_c, rec_c, sig, trigger = WRONG[case]
    p = _pair(original(orig_c, target), "f", rec_c, sig, {}, [])
    assert not p.fuzz(RUNS, seed=SEED).ok
    # The same scenarios as fuzz draws, all of them: one must show the difference at its own input. (fuzz stops
    # at the first difference, which may come from another input: on x86 a pointer above 2^52 reads its 52-bit
    # cut; on arm64, before the fix for loads in the last KiB of memory, an emulator artifact.)
    rng = random.Random(SEED)
    for _ in range(RUNS):
        sc = replay.random_scenario(p.arch, rng)
        diffs = p._run_u3(sc)[0]
        if diffs and trigger(sc, [sc.regs[r] for r in p.arch.arg_regs]):
            return
    pytest.fail(f"{case}: no run differs at the input that shows the difference")


@pytest.mark.parametrize("target", TARGETS)
@pytest.mark.parametrize("case", sorted(SAME))
def test_no_false_difference(case, target):
    orig_c, rec_c, sig = SAME[case]
    fz = _pair(original(orig_c, target), "f", rec_c, sig, {}, []).fuzz(RUNS, seed=SEED)
    assert fz.ok, (case, fz.failure)
    assert fz.conclusive >= RUNS // 2 and not fz.assumes


def test_constants_from_both_versions():
    """code_constants sees both versions' code: the original's constant and the rewrite's."""
    img = original("int f(int x) { return x == 0x1111 ? 1 : x; }\n", "x86_64-elf")
    p = _pair(img, "f", "int f(int x) { return x == 0x2222 ? 1 : x; }\n", Signature(4, [4]), {}, [])
    consts, _ = replay.code_constants(p.arch, p.segments, replay._merge(p.code_ranges))
    assert {v for v, _ in consts} >= {0x1111, 0x2222}
    only_rec, _ = replay.code_constants(p.arch, p.segments, [(p.rec.base, p.rec.base + len(p.rec.code))])
    assert 0x1111 not in {v for v, _ in only_rec}


def test_same_seed_same_scenario():
    """The part drawn from the code is a function of the seed and the code: two scenarios from the same seed,
    run on the same pair, end up the same."""
    img = original(STRUCT + "long f(struct s *a, struct s *b) { return a->c == 0x77 ? b->a : a->a; }\n",
                   "x86_64-elf")
    p = _pair(img, "f", STRUCT + "long f(struct s *a, struct s *b) { return a->c == 0x77 ? b->a : a->a; }\n",
              Signature(8, [8, 8]), {}, [])
    r1, r2 = random.Random(3), random.Random(3)
    for _ in range(40):
        a, b = replay.random_scenario(p.arch, r1), replay.random_scenario(p.arch, r2)
        p.run(a)
        p.run(b)
        assert a.regs == b.regs and a.call_results[:4] == b.call_results[:4]
        assert all(a.mem(x) == b.mem(x) for x in range(replay.HEAP, replay.HEAP + 256))
        assert a.sampler is None and b.sampler is None


def test_unbound_scenario_is_the_old_one():
    """Before the code is known (no execute yet), a scenario's registers and memory are random_scenario's own:
    the code-driven modes only replace values."""
    sc = replay.random_scenario(X86_64, random.Random(11))
    seed = sc.sampler.seed
    assert all(sc.mem(a) == replay._hash_byte(seed, a) for a in range(replay.HEAP, replay.HEAP + 128))
