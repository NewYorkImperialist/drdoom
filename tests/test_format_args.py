"""printf-family calls with a constant format string (coverage gap G26, drdoom/formats.py).

The fresh-code pilot's tensor_read_data: snprintf(err, n, "invalid tensor read request") with a value the original
computed left in RCX, past snprintf's three named parameters. The format has no conversions, so snprintf never
reads RCX; comparing it gave a false COUNTEREXAMPLE (which replayed: random testing compared the same register).
Now the registers past what the original's format reads are left out, with the label "varargs", by the prover
and by random testing alike.
"""

from __future__ import annotations

import pytest

from drdoom import equiv, formats
from drdoom.arch import X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import original, prove_and_replay

VARARGS = equiv._relaxation_labels(X86_64, S())["varargs"]
SNPRINTF = S(4, [8, 8, 8], variadic=True)
F = S(4, [8, 8, 8])


def orig_src(fmt: str) -> str:
    """f(e, n, x): snprintf(e, n, FMT) with x + 7 in RCX (a value it computed, kept in EBX and returned)."""
    return ("__attribute__((noinline)) int snprintf(char *s, unsigned long n, const char *fmt, ...) "
            "{ if (n) s[0] = fmt[0]; return 0; }\n"
            f"__attribute__((used)) static const char msg[] = \"{fmt}\";\n"
            "__attribute__((naked)) int f(char *e, unsigned long n, long x) { __asm__(\n"
            "  \".intel_syntax noprefix\\n push rbx\\n lea rcx, [rdx + 7]\\n mov ebx, ecx\\n"
            " lea rdx, [rip + msg]\\n xor eax, eax\\n call snprintf\\n mov eax, ebx\\n pop rbx\\n ret\\n"
            " .att_syntax\\n\"); }\n")


DECLS = "int snprintf(char *s, unsigned long n, const char *fmt, ...);\nextern const char msg[];\n"


def prove_f(fmt: str, body: str):
    img = original(orig_src(fmt), "x86_64-elf")
    return prove_and_replay(img, "f", DECLS + body, F, {img.symbols["snprintf"]: SNPRINTF}, ["msg", "snprintf"],
                            fuzz=100)


def test_register_past_a_format_without_conversions_is_not_compared():
    r, replay_diffs, fuzz_fail = prove_f("bad request", "int f(char *e, unsigned long n, long x) "
                                         "{ snprintf(e, n, msg); return (int)(x + 7); }\n")
    assert r.verdict == PROVEN and r.relaxed == [VARARGS], (r.verdict, r.reason, r.relaxed)
    assert any("its format string b'bad request' reads 3 integer argument register(s)" in d
               for d in r.relaxed_detail), r.relaxed_detail
    assert not replay_diffs and not fuzz_fail, (replay_diffs, fuzz_fail)


def test_a_register_the_format_reads_is_still_compared():
    r, replay_diffs, _ = prove_f("bad %ld", "int f(char *e, unsigned long n, long x) "
                                 "{ snprintf(e, n, msg, x); return (int)(x + 7); }\n")
    assert r.verdict == COUNTEREXAMPLE and "call 0 argument 3" in r.reason, (r.verdict, r.reason)
    assert replay_diffs, "the counterexample must replay"


def test_the_same_value_where_the_format_reads_it_proves_without_a_label():
    r, _, fuzz_fail = prove_f("bad %ld", "int f(char *e, unsigned long n, long x) "
                              "{ snprintf(e, n, msg, x + 7); return (int)(x + 7); }\n")
    assert r.verdict == PROVEN and r.relaxed == [], (r.verdict, r.reason, r.relaxed)
    assert not fuzz_fail, fuzz_fail


def test_a_positional_format_keeps_every_register_compared():
    r, _, _ = prove_f("bad %1$s", "int f(char *e, unsigned long n, long x) "
                      "{ snprintf(e, n, msg); return (int)(x + 7); }\n")
    assert r.verdict == COUNTEREXAMPLE and "call 0 argument 3" in r.reason, (r.verdict, r.reason)


@pytest.mark.parametrize("fmt,n", [
    (b"plain", 0), (b"100%%", 0), (b"%d", 1), (b"%s: %s", 2), (b"%-*.*s", 3), (b"%5.2f %d", 1), (b"%Lf", 0),
    (b"%lld %zu %hhx %p %c %n", 6), (b"%m", 0), (b"%#08lx", 1), (b"%.3s", 1),
    (b"%1$d", None), (b"%k", None), (b"%", None), (b"%l", None),
])
def test_integer_args(fmt, n):
    assert formats.integer_args(fmt) == n


def test_registers_read():
    data = {0x1000 + i: b for i, b in enumerate(b"x=%d\0")}
    assert formats.registers_read("snprintf", 3, 0x1000, data.get) == (4, b"x=%d")
    assert formats.registers_read("snprintf@GLIBC_2.2.5", 3, 0x1000, data.get) == (4, b"x=%d")
    assert formats.registers_read("printf", 1, 0x1000, data.get) == (2, b"x=%d")
    assert formats.registers_read("logv", 3, 0x1000, data.get) is None          # not a printf-family name
    assert formats.registers_read("snprintf", 2, 0x1000, data.get) is None      # format past the named ones
    assert formats.registers_read("snprintf", 3, None, data.get) is None        # not a constant
    assert formats.registers_read("snprintf", 3, 0x1001, {0x1001: 0x41}.get) is None   # not terminated
    # The library's named parameters, not the signature's: a signature merged from a call passing six
    assert formats.registers_read("snprintf", 6, 0x1000, data.get) == (4, b"x=%d")
    assert formats.registers_read("__snprintf_chk", 8, 0x1000, data.get) == (6, b"x=%d")


MERGED = S(4, [8, 8, 8, 8, 8, 8], variadic=True)


def prove_merged(fmt: str, body: str):
    """As prove_f, with snprintf's signature merged from every call of it (abi_facts.merge): another call of
    the C passes six arguments, so six look named."""
    img = original(orig_src(fmt), "x86_64-elf")
    return prove_and_replay(img, "f", DECLS + body, F, {img.symbols["snprintf"]: MERGED}, ["msg", "snprintf"],
                            fuzz=100)


def test_a_merged_signature_still_leaves_out_what_the_format_does_not_read():
    """The fresh pilot's tensor_read_data: snprintf(err, err_size, "invalid tensor read request") with junk in
    RCX, and other snprintf calls in the C with more arguments."""
    r, replay_diffs, fuzz_fail = prove_merged("bad request", "int f(char *e, unsigned long n, long x) "
                                              "{ snprintf(e, n, msg); return (int)(x + 7); }\n")
    assert r.verdict == PROVEN and r.relaxed == [VARARGS], (r.verdict, r.reason, r.relaxed)
    assert any("reads 3 integer argument register(s)" in d for d in r.relaxed_detail), r.relaxed_detail
    assert not replay_diffs and not fuzz_fail, (replay_diffs, fuzz_fail)


def test_a_merged_signature_still_compares_what_the_format_reads():
    r, replay_diffs, _ = prove_merged("bad %ld", "int f(char *e, unsigned long n, long x) "
                                      "{ snprintf(e, n, msg, x); return (int)(x + 7); }\n")
    assert r.verdict == COUNTEREXAMPLE and "call 0 argument 3" in r.reason, (r.verdict, r.reason)
    assert replay_diffs, "the counterexample must replay"


# ------------------------------------------------------------------- fixed-most variadic functions (open, ...)

OPEN = S(4, [8, 4], variadic=True)
G = S(4, [8, 8])


def open_src(reg: str) -> str:
    """g(p, x): open(p, 0) with x + 7 in `reg` (a value it computed, kept in EBX and returned)."""
    low = {"rcx": "ecx", "rdx": "edx"}[reg]
    return ("__attribute__((noinline)) int open(const char *p, int flags, ...) { return p[0] + flags; }\n"
            "__attribute__((naked)) int g(const char *p, long x) { __asm__(\n"
            f"  \".intel_syntax noprefix\\n push rbx\\n lea {reg}, [rsi + 7]\\n mov ebx, {low}\\n"
            " xor esi, esi\\n xor eax, eax\\n call open\\n mov eax, ebx\\n pop rbx\\n ret\\n"
            " .att_syntax\\n\"); }\n")


def prove_g(reg: str, decl: str = "int open(const char *p, int flags, ...);\n"):
    img = original(open_src(reg), "x86_64-elf")
    return prove_and_replay(img, "g", decl + "int g(const char *p, long x) { open(p, 0); return (int)(x + 7); }\n",
                            G, {img.symbols["open"]: OPEN}, ["open"], fuzz=100)


def test_a_register_past_what_open_can_read_is_not_compared():
    """The fresh pilot's tensor_read_data again: its first call is open(path, O_RDONLY), with what the original
    computed left in RCX. open reads at most a mode past its two named parameters."""
    r, replay_diffs, fuzz_fail = prove_g("rcx")
    assert r.verdict == PROVEN and r.relaxed == [VARARGS], (r.verdict, r.reason, r.relaxed)
    assert any("open reads at most 3 integer argument register(s)" in d for d in r.relaxed_detail), r.relaxed_detail
    assert not replay_diffs and not fuzz_fail, (replay_diffs, fuzz_fail)


def test_opens_mode_register_is_still_compared():
    r, replay_diffs, _ = prove_g("rdx")
    assert r.verdict == COUNTEREXAMPLE and "call 0 argument 2" in r.reason, (r.verdict, r.reason)
    assert replay_diffs, "the counterexample must replay"


def test_call_reads():
    data = {0x1000 + i: b for i, b in enumerate(b"x=%d\0")}
    arg = {2: 0x1000}.get
    assert formats.call_reads("snprintf", 3, arg, data.get)[0] == 4
    assert formats.call_reads("open", 2, arg, data.get)[0] == 3
    assert formats.call_reads("open@GLIBC_2.2.5", 2, arg, data.get)[0] == 3
    assert formats.call_reads("open", 1, arg, data.get)[0] == 3       # the library's count, not the declaration's
    assert formats.call_reads("openat", 3, arg, data.get)[0] == 4
    assert formats.call_reads("prctl", 1, arg, data.get) is None     # reads as many as its option says
    assert formats.call_reads("logv", 3, arg, data.get) is None
