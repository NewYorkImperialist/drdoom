"""A frame address handed to a callee in another form (p ^ 1<<63, p + 4 GiB, or the bits of a double) that the callee
hands back to be decoded: the prover read the argument as the stack pointer plus a constant outside the stack window
and left it out, so the call was taken not to see the frame, and a pair returning 9 against 10 was PROVEN with no
label (A19 review 2, on main). The first fix still let p ^ 0x5555... (no constant offset at all) and p + 64 (just
above the entry stack pointer) through: 7 against 8 PROVEN, on x86-64 and arm64 (its review). Any argument computed
from the stack pointer that is not a plain address in the frame now makes the call UNSUPPORTED."""

from __future__ import annotations

import pytest

from drdoom import equiv
from drdoom.symex import Signature
from tests.helpers import _pair, original

CALLEES = ("__attribute__((noinline)) long get(long h) { long volatile v = h; return v; }\n"
           "__attribute__((noinline)) long use(int *p, int *g) { return p[0] + g[0]; }\n")
ENCODE = {"xor": ("(long)s.hi ^ (1UL << 63)", "h ^ (1UL << 63)"),
          "bias": ("(long)s.hi + 0x100000000L", "h - 0x100000000L"),
          "xor5555": ("(long)s.hi ^ 0x5555555555555555L", "h ^ 0x5555555555555555L"),
          "plus64": ("(long)s.hi + 64", "h - 64")}


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
@pytest.mark.parametrize("how", sorted(ENCODE))
def test_an_encoded_frame_address_is_not_left_out(how, target):
    enc, dec = ENCODE[how]
    body = ("struct S { int lo[4]; int hi[4]; };\n"
            "long f(int a, int *g) { struct S s = {{7, a}, {2}}; long h = get(" + enc + "); "
            "return use((int *)(" + dec + ") - 4, g); }\n")
    rec = "long get(long h);\nlong use(int *p, int *g);\n" + body.replace("{7, a}", "{8, a}")
    img = original(CALLEES + body, target)
    sigs = {img.symbols["get"]: Signature(8, [8], no_stack_reads=True),
            img.symbols["use"]: Signature(8, [8, 8], no_stack_reads=True)}
    r = _pair(img, "f", rec, Signature(8, [4, 8]), sigs, ["get", "use"]).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


@pytest.mark.parametrize("how", ["xor5555", "plus64"])
def test_a_callee_that_decodes_an_address_itself_is_not_left_out(how):
    """The simpler form: the callee is handed the encoded value and decodes it itself."""
    enc, dec = ENCODE[how]
    callee = ("__attribute__((noinline)) long use(long h, int *g) { int *p = (int *)(" + dec + ") - 4; "
              "return p[0] + g[0]; }\n")
    body = ("struct S { int lo[4]; int hi[4]; };\n"
            "long f(int a, int *g) { struct S s = {{7, a}, {2}}; return use(" + enc + ", g); }\n")
    rec = "long use(long h, int *g);\n" + body.replace("{7, a}", "{8, a}")
    img = original(callee + body, "x86_64-elf")
    sigs = {img.symbols["use"]: Signature(8, [8, 8], no_stack_reads=True)}
    r = _pair(img, "f", rec, Signature(8, [4, 8]), sigs, ["use"]).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


STACK_ARG = {
    "ninth": ("long f(long a, long b, long c, long d, long e, long f_, long h, long i, long j) { return g(&j); }\n",
              Signature(8, [8] * 9)),
    "struct_field": ("struct B { long a, b, c; };\nlong f(struct B s) { return g(&s.b); }\n", Signature(8, [])),
}


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
@pytest.mark.parametrize("case", sorted(STACK_ARG))
def test_the_address_of_a_stack_argument_is_still_proven(case, target):
    """The address of a parameter passed on the stack (a 9th argument, a field of a struct passed by value on
    x86-64) is the entry stack pointer plus a constant >= 0. The stricter rule refused these, which main proved
    (review of 0958af1): now the callee sees the whole frame, compared byte by byte."""
    src, sig = STACK_ARG[case]
    callee = "__attribute__((noinline)) long g(void *x) { return *(long volatile *)x; }\n"
    img = original(callee + src, target)
    sigs = {img.symbols["g"]: Signature(8, [8], no_stack_reads=True)}
    r = _pair(img, "f", "long g(void *x);\n" + src, sig, sigs, ["g"]).prove(60_000)
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_a_callee_handed_a_stack_argument_address_sees_the_frame(target):
    """From &j the callee can reach the frame (p - 64), so a frame byte that differs is not left out."""
    src = ("long f(long a, long b, long c, long d, long e, long f_, long h, long i, long j) "
           "{ long volatile loc = 7 + a; (void)loc; return g(&j); }\n")
    callee = "__attribute__((noinline)) long g(void *x) { return *(long volatile *)x; }\n"
    img = original(callee + src, target)
    sigs = {img.symbols["g"]: Signature(8, [8], no_stack_reads=True)}
    r = _pair(img, "f", "long g(void *x);\n" + src.replace("7 + a", "8 + a"), Signature(8, [8] * 9), sigs,
              ["g"]).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


ID = "__attribute__((noinline)) long id(long x) { long volatile v = x; return v; }\n"
BACK = {
    # handed sp0 + 4 (inside the return address slot) and hands it back
    "handed": (ID, "long id(long x);\n", "long q = (long)__builtin_frame_address(0) + 12; long r = id(q);"),
    # handed sp0 + 8 and hands back 4 bytes less
    "less4": ("__attribute__((noinline)) long id(long x) { long volatile v = x - 4; return v; }\n", "long id(long x);\n",
              "long q = (long)__builtin_frame_address(0) + 16; long r = id(q); q -= 4;"),
    # the frame is already visible from an earlier call (main too)
    "visible": ("__attribute__((noinline)) void g(long *p) { *(long volatile *)p += 0; }\n" + ID,
                "void g(long *p);\nlong id(long x);\n",
                "long loc = a; g(&loc); long q = (long)__builtin_frame_address(0) + 12; long r = id(q) + (loc - a);"),
    # read from the frame by the callee (main too)
    "stored": ("__attribute__((noinline)) long get(long *p) { return *(long volatile *)p; }\n", "long get(long *p);\n",
               "long q = (long)__builtin_frame_address(0) + 12; long s = q; long r = get(&s);"),
}


@pytest.mark.parametrize("case", sorted(BACK))
def test_a_result_inside_the_return_address_slot_is_not_ruled_out(case):
    """A callee handed (or able to read) an address at or above the entry stack pointer may hand back one inside
    the return address slot; the fact (A7) that no callee does was applied, and a pair returning 1 against 2 on
    hardware was PROVEN (review of 9ce9035; the last two forms on main too)."""
    callees, decls, pre = BACK[case]
    body = "long f(long a, long c) { " + pre + " return r == q ? a : c; }\n"
    rec = "long f(long a, long c) { " + pre + " return r == q ? a + 1 : c; }\n"
    img = original(callees + body, "x86_64-elf")
    names = [n for n in ("g", "id", "get") if n in img.symbols and n + "(" in callees]
    sigs = {img.symbols[n]: Signature(8, [8], no_stack_reads=True) for n in names}
    r = _pair(img, "f", decls + rec, Signature(8, [8, 8]), sigs, names).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


# A callee handed a stack argument's address that hands back an address in a saved register's slot or below the
# stack pointer at the call: f(100, 200) returns 100 against 101 on hardware (x86-64 native, arm64 in Unicorn),
# and the pair was PROVEN with no label, since the other A7 facts still applied to such a call (review of
# 4b570d3; main found the difference). (target, K, Q, H): id adds K to what it is handed, frame + H.
OTHER_SLOTS = {
    "saved_rbp": ("x86_64-elf", -12, 4, 16),
    "below_sp": ("x86_64-elf", -272, -256, 16),
    "saved_x19": ("aarch64-elf", -4, 44, 48),
}


@pytest.mark.parametrize("case", sorted(OTHER_SLOTS))
def test_no_other_a7_fact_for_a_callee_handed_a_stack_argument_address(case):
    target, k, q, h = OTHER_SLOTS[case]
    callee = ("__attribute__((noinline)) long id(long x) { long volatile v = x + (%d); return v; }\n" % k)
    pre = ("long q = (long)__builtin_frame_address(0) + (%d); long r = id((long)__builtin_frame_address(0) + %d);"
           % (q, h))
    body = "long f(long a, long c) { " + pre + " return r == q ? a : c; }\n"
    rec = "long f(long a, long c) { " + pre + " return r == q ? a + 1 : c; }\n"
    img = original(callee + body, target)
    r = _pair(img, "f", "long id(long x);\n" + rec, Signature(8, [8, 8]),
              {img.symbols["id"]: Signature(8, [8], no_stack_reads=True)}, ["id"]).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


# A stack address that reaches a callee without being computed from the stack pointer: a callee that saw the frame
# hands back &loc, f moves it by a constant and passes it on (or stores it where the next callee reads it). The
# next callee may hand back what it was given, yet A7 ruled that out: f(100, 200) returns 100 against 101 natively
# and in Unicorn, PROVEN here and on main (review of ba7f03b). (target, K, H, pin): sub adds K; frame + H.
HANDED_ON = {
    "ret_slot_x86": ("x86_64-elf", -8, 12, True),
    "below_sp_x86": ("x86_64-elf", -272, -256, True),
    "below_sp_arm": ("aarch64-elf", -272, -256, True),
    "saved_slot_arm": ("aarch64-elf", -8, 8, True),
    "unpinned_x86": ("x86_64-elf", -8, 12, False),
}
ID2 = "__attribute__((noinline)) long id(long x) { long volatile v = x; return v; }\n"


def _handed_on(k, h, pin, stored=False):
    sub = ("__attribute__((noinline)) long get(long *x) { return *(long volatile *)x + 8; }\n" if stored else
           "__attribute__((noinline)) long sub(long x) { long volatile v = x + (%d); return v; }\n" % k)
    call = "long volatile s = q - 8; long r = get((long *)&s);" if stored else "long r = sub(q - (%d));" % k
    pre = ("long volatile loc = a; long volatile p = id((long)&loc); "
           + ("if (p != (long)&loc) return 5; " if pin else "")
           + "long d = (long)__builtin_frame_address(0) + (%d) - (long)&loc; long q = p + d; " % h + call)
    decls = "long id(long x);\n" + ("long get(long *x);\n" if stored else "long sub(long x);\n")
    return ID2 + sub, decls, pre


def _prove_handed_on(target, callees, decls, pre):
    body = "long f(long a, long c) { " + pre + " return r == q ? a : c; }\n"
    rec = "long f(long a, long c) { " + pre + " return r == q ? a + 1 : c; }\n"
    img = original(callees + body, target)
    names = [n for n in ("id", "sub", "get") if n in img.symbols and n + "(" in callees]
    sigs = {img.symbols[n]: Signature(8, [8], no_stack_reads=True) for n in names}
    return _pair(img, "f", decls + rec, Signature(8, [8, 8]), sigs, names).prove(60_000)


@pytest.mark.parametrize("case", sorted(HANDED_ON))
def test_a_frame_address_handed_back_then_passed_on_is_not_ruled_out(case):
    target, k, h, pin = HANDED_ON[case]
    r = _prove_handed_on(target, *_handed_on(k, h, pin))
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_a_frame_address_handed_back_then_stored_is_not_ruled_out(target):
    r = _prove_handed_on(target, *_handed_on(0, -272, True, stored=True))
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


# Review of b5a4a08: the same, passed on as the bits of a double (in XMM0 / d0). The range check keeps the
# compiler using p (a pin lets it fold p back into &loc); the arm64 ninth argument keeps a copy of p out of x8.
VECTOR_HANDED_ON = {"ret_slot_x86": ("x86_64-elf", 9), "below_sp_x86": ("x86_64-elf", -272),
                    "below_sp_arm": ("aarch64-elf", -272)}


@pytest.mark.parametrize("case", sorted(VECTOR_HANDED_ON))
def test_a_frame_address_handed_back_then_passed_on_in_a_vector_register_is_not_ruled_out(case):
    target, h = VECTOR_HANDED_ON[case]
    n = 6 if target.startswith("x86") else 9
    ps = ",".join("long z%d" % i for i in range(n))
    zs = "0," * (n - 1) + ("0," if n == 6 else "1,")
    sub = ("__attribute__((noinline)) long sub(%s,double x) { long volatile s = %s; (void)s; "
           "long volatile v = __builtin_bit_cast(long, x); return v; }\n" % (ps, "|".join("z%d" % i for i in range(n))))
    pre = ("long volatile loc = a; long p = id((long)&loc); "
           "long q = p + ((long)__builtin_frame_address(0) + (%d) - (long)&loc); "
           "if ((unsigned long)(p - (long)&loc) > 6) return 5; "
           "long r = sub(%s __builtin_bit_cast(double, q));" % (h, zs))
    body = "long f(long a, long c) { " + pre + " return r == q ? a : c; }\n"
    rec = "long f(long a, long c) { " + pre + " return r == q ? a + 1 : c; }\n"
    img = original(ID2 + sub + body, target)
    sigs = {img.symbols["id"]: Signature(8, [8], no_stack_reads=True),
            img.symbols["sub"]: Signature(8, [8] * n, has_float=True, float_args=((0, 8),), float_exact=True,
                                          no_stack_reads=True)}
    r = _pair(img, "f", "long id(long x);\nlong sub(%s,double x);\n" % ps + rec, Signature(8, [8, 8]), sigs,
              ["id", "sub"]).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


# Review of 51bf276: the address left in memory by the first callee (in the caller's own out-parameter, or in a
# global), not stored by the function itself, and read back by a later callee.
LEFT = {"out_x86_ret": ("x86_64-elf", 12, False), "out_x86_rbp": ("x86_64-elf", 4, False),
        "out_arm": ("aarch64-elf", 12, False), "global_x86": ("x86_64-elf", 12, True)}


@pytest.mark.parametrize("case", sorted(LEFT))
def test_a_frame_address_a_callee_left_in_memory_is_not_ruled_out(case):
    target, h, glob = LEFT[case]
    if glob:
        callees = ("long G;\n__attribute__((noinline)) void put(long *p, long d) { *(long volatile *)&G = (long)p + d; }\n"
                   "__attribute__((noinline)) long get(void) { return *(long volatile *)&G; }\n")
        decls = "extern long G;\nvoid put(long *p, long d);\nlong get(void);\n"
        pre = "put((long *)&loc, q - (long)&loc); long r = get();"
        sigs = {"put": Signature(0, [8, 8], no_stack_reads=True), "get": Signature(8, [], no_stack_reads=True)}
    else:
        callees = ("__attribute__((noinline)) void put(long *p, long d, long *out) { *(long volatile *)out = (long)p + d; }\n"
                   "__attribute__((noinline)) long get(long *s) { return *(long volatile *)s; }\n")
        decls = "void put(long *p, long d, long *out);\nlong get(long *s);\n"
        pre = "long out; put((long *)&loc, q - (long)&loc, &out); long r = get(&out);"
        sigs = {"put": Signature(0, [8, 8, 8], no_stack_reads=True), "get": Signature(8, [8], no_stack_reads=True)}
    pre = "long volatile loc = a; long q = (long)__builtin_frame_address(0) + (%d); " % h + pre
    body = "long f(long a, long c) { " + pre + " return r == q ? a : c; }\n"
    rec = "long f(long a, long c) { " + pre + " return r == q ? a + 1 : c; }\n"
    img = original(callees + body, target)
    r = _pair(img, "f", decls + rec, Signature(8, [8, 8]), {img.symbols[n]: s for n, s in sigs.items()},
              list(sigs)).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)


# The first call that sees the frame, handed the address of a local holding fp + h (inside the saved rbp / x29
# slot): the slot address is stored where the callee reads it, so it was given as much as an argument and may come
# back. It was taken as not given, A7 ruled the result out of the slot, and a pair returning 100 against 101 on
# hardware was PROVEN with no label, here and on main (review of 166d3b5).
STORED = {"x86_rbp": ("x86_64-elf", 4), "arm_fp": ("aarch64-elf", 4), "arm_lr": ("aarch64-elf", 12)}


@pytest.mark.parametrize("case", sorted(STORED))
def test_a_slot_address_stored_for_the_callee_counts_as_given(case):
    target, h = STORED[case]
    callee = "__attribute__((noinline)) long get(long *p) { return *(long volatile *)p; }\n"
    pre = "long q = (long)__builtin_frame_address(0) + (%d); long s = q; long r = get(&s);" % h
    body = "long f(long a, long c) { " + pre + " return r == q ? a : c; }\n"
    rec = "long f(long a, long c) { " + pre + " return r == q ? a + 1 : c; }\n"
    img = original(callee + body, target)
    sig = Signature(8, [8], no_stack_reads=True)
    r = _pair(img, "f", "long get(long *p);\n" + rec, Signature(8, [8, 8]), {img.symbols["get"]: sig},
              ["get"]).prove(60_000)
    assert r.verdict not in (equiv.PROVEN, equiv.BOUNDED), (r.verdict, r.reason)
