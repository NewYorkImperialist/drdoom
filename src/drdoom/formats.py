"""How many integer-register arguments a printf-family call's format string reads (coverage gap G26).

A variadic callee's registers past its named parameters are arguments only as far as its own arguments say:
for printf and its relatives, the format string. When the original passes a constant format (bytes in
read-only data), the conversions in it say how many variadic arguments the callee reads; the argument
registers past those hold nothing it reads, whatever the original left there (equiv.Differ and replay leave
them out with the label "varargs", whose assumption already states that variadic callees read no more
variadic arguments than the original passes them).

C library functions whose variadic part has a fixed most (open's mode, fcntl's and ioctl's one argument:
FIXED_VARARGS) are treated the same way, without a format (call_reads).

Only formats read with certainty count: a positional argument (`%1$d`), a conversion this module does not know,
an unterminated string, or a callee name not in PRINTF_FORMAT gives None, and every register stays compared.
Floating-point conversions read vector registers (or, for long double on x86-64, the stack), never an integer
register; `*` as a width or precision reads one integer argument.
"""

from __future__ import annotations

from typing import Callable

# Callee name -> index of its format parameter (C library printf family, glibc's fortified _chk variants and
# BSD err/warn). The scanf family is left out: its `*` means "read no argument".
PRINTF_FORMAT = {
    "printf": 0, "fprintf": 1, "dprintf": 1, "sprintf": 1, "snprintf": 2, "asprintf": 1,
    "syslog": 1, "err": 1, "errx": 1, "warn": 0, "warnx": 0,
    "__printf_chk": 1, "__fprintf_chk": 2, "__dprintf_chk": 2, "__sprintf_chk": 3, "__snprintf_chk": 4,
    "__asprintf_chk": 2, "__syslog_chk": 2,
}

MAX_FORMAT = 4096               # bytes read looking for the terminating NUL
_FLAGS = b"-+ #0'I"
_LENGTHS = (b"hh", b"ll", b"h", b"l", b"L", b"q", b"j", b"z", b"Z", b"t")
_INT_CONV = b"diouxXcCsSpn"
_FLOAT_CONV = b"aAeEfFgG"


def integer_args(fmt: bytes) -> int | None:
    """Integer-register arguments the conversions of `fmt` (without its NUL) read, or None when not certain."""
    n, i, end = 0, 0, len(fmt)
    while i < end:
        if fmt[i] != 0x25:          # '%'
            i += 1
            continue
        i += 1
        if i < end and fmt[i] == 0x25:
            i += 1
            continue
        while i < end and fmt[i] in _FLAGS:
            i += 1
        if i < end and fmt[i] == 0x2A:          # '*' width
            n, i = n + 1, i + 1
        else:
            while i < end and 0x30 <= fmt[i] <= 0x39:
                i += 1
        if i < end and fmt[i] == 0x24:          # '$': positional, not followed here
            return None
        if i < end and fmt[i] == 0x2E:          # '.' precision
            i += 1
            if i < end and fmt[i] == 0x2A:
                n, i = n + 1, i + 1
            else:
                while i < end and 0x30 <= fmt[i] <= 0x39:
                    i += 1
        for ln in _LENGTHS:
            if fmt.startswith(ln, i):
                i += len(ln)
                break
        if i >= end:
            return None
        c = fmt[i]
        i += 1
        if c in _INT_CONV:
            n += 1
        elif c in _FLOAT_CONV or c == 0x6D:     # 'm' (glibc: strerror(errno)) reads no argument
            continue
        else:
            return None
    return n


def read_format(addr: int, byte_at: Callable[[int], int | None]) -> bytes | None:
    """The NUL-terminated string at `addr` from byte_at (None for a byte that is not read-only data), or None."""
    out = bytearray()
    for a in range(addr, addr + MAX_FORMAT):
        b = byte_at(a)
        if b is None:
            return None
        if b == 0:
            return bytes(out)
        out.append(b)
    return None


def registers_read(name: str, named: int, fmt_addr: int | None, byte_at: Callable[[int], int | None]
                   ) -> tuple[int, bytes] | None:
    """(how many integer argument registers a call to the printf-family callee `name` reads: its named
    parameters as the C library defines them (the format is the last of them in every function here) plus what
    its format asks for, the format) when the format is a constant string in read-only data and certain; None
    otherwise, and when the call's signature (`named` parameters) doesn't reach the format. Not the signature's
    count: a callee's signature merges every call of it (abi_facts.merge), so one call passing more arguments
    makes them look named (the fresh pilot's tensor_read_data). fmt_addr: the format argument's value at the
    call (None if not constant)."""
    idx = PRINTF_FORMAT.get(name.split("@")[0])     # an ELF import may carry its symbol version
    if idx is None or idx >= named or fmt_addr is None:
        return None
    fmt = read_format(fmt_addr, byte_at)
    if fmt is None:
        return None
    n = integer_args(fmt)
    return None if n is None else (idx + 1 + n, fmt)


# Variadic C library functions whose variadic part has a fixed most: callee name -> integer argument registers
# read at most, named parameters included, as the C library defines them (not as the recovered C declares
# them, so a declaration with fewer named parameters can't leave one out). open/openat read the mode only with
# O_CREAT or O_TMPFILE, fcntl and ioctl one argument for some commands, sem_open/mq_open the mode and a value or
# attributes only with O_CREAT.
FIXED_VARARGS = {
    "open": 3, "open64": 3, "openat": 4, "openat64": 4, "fcntl": 3, "fcntl64": 3, "ioctl": 3,
    "sem_open": 4, "mq_open": 4,
}


def call_reads(name: str, named: int, arg: Callable[[int], int | None], byte_at: Callable[[int], int | None]
               ) -> tuple[int, str] | None:
    """(how many integer argument registers a call to the variadic C library function `name` reads, why) when
    that is certain: a FIXED_VARARGS function, or a printf-family one whose format is a constant string in
    read-only data (registers_read); None otherwise. named: the parameters the call's signature names; arg(i):
    argument i's value at the call when constant, else None."""
    base = name.split("@")[0]       # an ELF import may carry its symbol version
    most = FIXED_VARARGS.get(base)
    if most is not None:
        n = max(most, named)
        return n, f"{base} reads at most {n} integer argument register(s) in all"
    idx = PRINTF_FORMAT.get(base)
    if idx is None or idx >= named:
        return None
    got = registers_read(name, named, arg(idx), byte_at)
    if got is None:
        return None
    return got[0], f"its format string {got[1][:80]!r} reads {got[0]} integer argument register(s) in all"
