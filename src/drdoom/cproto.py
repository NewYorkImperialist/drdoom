"""C prototype text -> names and rough widths, for text that has no C body behind it.

The prover's signatures for recovered C come from clang's IR of that C (`abi_facts`), never from here. This
module is left for what only exists as text: the name in a prototype (lint), renaming, rewriting Ghidra's
type names into C (`ghidra_to_c`) for callees that were not recovered, and a rough `Signature` of such a
Ghidra prototype (`parse_prototype`), which `pipeline.make_plan` merges with what the C's own calls say.

The parser is deliberately small: it reads the return type and each parameter's type from one prototype
line, LP64 (int 4, long and pointers 8). It does not understand C: a typedef it doesn't know counts as 8
bytes, a struct by value as one 8-byte slot, a struct return as 16 bytes (spike/review/PROVER-REVIEW.md R4,
R6, R7, L2 are what that got wrong when it was the source of truth).

Ghidra's own type names (undefined4, uint, ulong, ...) are understood too.
"""

from __future__ import annotations

import re

from drdoom.symex import Signature

UNKNOWN = 8

# Named types -> width in bytes (LP64). Keywords such as int/char/long are handled separately.
TYPEDEFS: dict[str, int] = {
    "int8_t": 1, "uint8_t": 1, "int16_t": 2, "uint16_t": 2, "int32_t": 4, "uint32_t": 4,
    "int64_t": 8, "uint64_t": 8, "intptr_t": 8, "uintptr_t": 8, "intmax_t": 8, "uintmax_t": 8,
    "size_t": 8, "ssize_t": 8, "ptrdiff_t": 8, "off_t": 8, "wchar_t": 4,
    "bool": 1, "_Bool": 1, "float": 4, "double": 8,
    # Ghidra
    "undefined": 1, "undefined1": 1, "undefined2": 2, "undefined3": 4, "undefined4": 4,
    "undefined5": 8, "undefined6": 8, "undefined7": 8, "undefined8": 8,
    "byte": 1, "sbyte": 1, "uchar": 1, "schar": 1, "char1": 1, "word": 2, "ushort": 2, "dword": 4,
    "uint": 4, "qword": 8, "ulong": 8, "longlong": 8, "ulonglong": 8, "pointer": 8, "addr": 8,
}

GHIDRA_TO_C: dict[str, str] = {
    "undefined": "uint8_t", "undefined1": "uint8_t", "undefined2": "uint16_t", "undefined3": "uint32_t",
    "undefined4": "uint32_t", "undefined5": "uint64_t", "undefined6": "uint64_t",
    "undefined7": "uint64_t", "undefined8": "uint64_t", "byte": "uint8_t", "sbyte": "int8_t",
    "uchar": "uint8_t", "schar": "int8_t", "word": "uint16_t", "ushort": "uint16_t",
    "dword": "uint32_t", "uint": "uint32_t", "qword": "uint64_t", "ulong": "uint64_t",
    "longlong": "int64_t", "ulonglong": "uint64_t", "pointer": "void *", "code": "void",
}

_QUALIFIERS = {"const", "volatile", "restrict", "__restrict", "__restrict__", "static", "extern",
               "inline", "__inline", "register", "auto", "__cdecl", "__stdcall", "__fastcall",
               "__thiscall", "noreturn", "_Noreturn", "__noreturn"}
_IDENT = re.compile(r"[A-Za-z_]\w*")
_ATTRIBUTE = re.compile(r"__attribute__\s*\(\(.*?\)\)")


class PrototypeError(ValueError):
    pass


def _strip_comments(s: str) -> str:
    return re.sub(r"/\*.*?\*/|//[^\n]*", " ", s, flags=re.S)


def _locate(proto: str) -> tuple[str, int, int, int]:
    """(cleaned text, name start, name end, index of the parameter list's '(')."""
    s = _ATTRIBUTE.sub(" ", _strip_comments(proto)).strip().rstrip(";").strip()
    if s.endswith("{"):
        s = s[:-1].rstrip()
    if not s.endswith(")"):
        raise PrototypeError(f"not a function prototype: {proto!r}")
    depth, open_at = 0, None
    for i in range(len(s) - 1, -1, -1):            # the parameter list: the last balanced (...) group
        if s[i] == ")":
            depth += 1
        elif s[i] == "(":
            depth -= 1
            if depth == 0:
                open_at = i
                break
    if open_at is None:
        raise PrototypeError(f"unbalanced parentheses: {proto!r}")
    m = re.search(r"([A-Za-z_]\w*)\s*$", s[:open_at])
    if not m:
        raise PrototypeError(f"no function name in {proto!r}")
    return s, m.start(1), m.end(1), open_at


def split_prototype(proto: str) -> tuple[str, str, list[str]]:
    """(return type text, function name, parameter texts) of one prototype line."""
    s, n0, n1, open_at = _locate(proto)
    name, ret, params_text = s[n0:n1], s[:n0].strip(), s[open_at + 1:-1]
    params, depth, cur = [], 0, []
    for ch in params_text:
        if ch in "([":
            depth += 1
        elif ch in ")]":
            depth -= 1
        if ch == "," and depth == 0:
            params.append("".join(cur).strip())
            cur = []
        else:
            cur.append(ch)
    if "".join(cur).strip():
        params.append("".join(cur).strip())
    if params == ["void"]:
        params = []
    params = [p for p in params if p != "..."]     # variadic arguments are not part of the signature
    return ret, name, params


def type_bytes(text: str, *, is_return: bool = False) -> int:
    """Width of one C type (a parameter may include its name). 0 only for a plain `void` return."""
    t = _ATTRIBUTE.sub(" ", text)
    if "*" in t or "[" in t or "(" in t:            # pointers, arrays, function pointers
        return 8
    words = [w for w in _IDENT.findall(t) if w not in _QUALIFIERS]
    if not words:
        return UNKNOWN
    if words == ["void"]:
        return 0 if is_return else UNKNOWN
    if {"__int128", "__int128_t", "__uint128_t", "undefined16"} & set(words):
        return 16
    if words[0] in ("struct", "union"):
        # A returned struct of unknown size: compare both return registers (RAX:RDX, x0:x1), since one of
        # 9-16 bytes comes back in two. (Smaller or larger structs may then get a false counterexample from
        # the unused second register; exact sizes come with the return-width work.)
        return 16 if is_return else UNKNOWN
    if words[0] == "enum":
        return 4
    if "char" in words:
        return 1
    if "short" in words:
        return 2
    if "long" in words:
        return 8
    if "int" in words or "signed" in words or "unsigned" in words:
        return 4
    for w in words:
        if w in TYPEDEFS:
            return TYPEDEFS[w]
    return UNKNOWN


def parse_prototype(proto: str) -> Signature:
    """`Signature(ret_bytes, arg_bytes)` for a prototype such as `int clamp(int v, int lo, int hi)`.

    Plain `float` and `double` parameters take the vector argument registers in order (x86-64 SysV and
    AAPCS64 alike: XMM i, v i) and a plain float or double result the first one (Signature.float_args,
    float_ret, float_exact). Anything else floating-point (long double, vectors, _Complex, more than eight
    float parameters) leaves float_exact off, so the prover refuses it."""
    ret, _, params = split_prototype(proto)
    # Floating-point parameters travel in vector registers, so they take no integer argument slot.
    ints = [p for p in params if not _is_float(p)]
    fl = [p for p in params if _is_float(p)]
    has_float = any(_is_float(t) or _is_vector(t) for t in [ret, *params])
    exact = (has_float and len(fl) <= 8 and not any(_is_vector(t) or not _scalar_float(t) for t in fl)
             and not _is_vector(ret) and (not _is_float(ret) or _scalar_float(ret)))
    float_ret = ((0, _float_bytes(ret)),) if ret and _is_float(ret) and _scalar_float(ret) else ()
    return Signature(0 if float_ret else type_bytes(ret, is_return=True) if ret else 4,   # implicit int
                     [type_bytes(p) for p in ints], variadic=is_variadic(proto),
                     has_float=has_float, ret_ext=_extension(ret) if ret and not float_ret else "",
                     float_args=tuple((i, _float_bytes(p)) for i, p in enumerate(fl) if _scalar_float(p)),
                     float_ret=float_ret, float_exact=exact)


_SIGNED_TYPEDEFS = {"int8_t", "int16_t", "int32_t", "int64_t", "ssize_t", "ptrdiff_t", "intptr_t"}
_UNSIGNED_TYPEDEFS = {"uint8_t", "uint16_t", "uint32_t", "uint64_t", "size_t", "uintptr_t", "bool", "_Bool",
                      "byte", "uchar", "ushort", "uint", "ulong"}


def _extension(text: str) -> str:
    """"sext" / "zext": how an integer type of this text is extended to a wider register; "" when it isn't
    clear (plain char is signed on some targets and unsigned on others; pointers; unknown typedefs)."""
    t = _ATTRIBUTE.sub(" ", text)
    if any(c in t for c in "*[("):
        return ""
    words = set(_IDENT.findall(t)) - set(_QUALIFIERS)
    if "unsigned" in words or words & _UNSIGNED_TYPEDEFS:
        return "zext"
    if "signed" in words or "short" in words or words & _SIGNED_TYPEDEFS:
        return "sext"
    return ""


def is_variadic(proto: str) -> bool:
    """Whether the prototype's parameter list ends in `...`."""
    s, _, _, open_at = _locate(proto)
    return s[open_at + 1:-1].replace(" ", "").endswith("...")


_VECTOR = re.compile(r"^(__m\d+[a-z]*|u?int\d+x\d+(x\d+)?_t|float\d+x\d+(x\d+)?_t|poly\d+x\d+_t)$")


def _is_vector(param: str) -> bool:
    t = _ATTRIBUTE.sub(" ", param)
    return not any(c in t for c in "*[(") and (any(_VECTOR.match(w) for w in _IDENT.findall(t))
                                               or "vector_size" in param or "_Complex" in t)


# Floating-point type names: C's, clang's extensions, and Ghidra's (floatN is N bytes: float2 half, float10
# x87 extended, float16 binary128; longdouble). Signature review 9 F4: a name missing here hides a float from
# make_plan's gate on Ghidra's prototype and from the callee check.
FLOAT_NAMES = frozenset({"float", "double", "_Float16", "_Float32", "_Float64", "_Float128", "_Float32x",
                         "_Float64x", "_Float128x", "__bf16", "__fp16", "__float128", "__float80", "__ibm128",
                         "float2", "float4", "float8", "float10", "float16", "longdouble"})


def _is_float(param: str) -> bool:
    t = _ATTRIBUTE.sub(" ", param)
    return not any(c in t for c in "*[(") and bool(FLOAT_NAMES & set(_IDENT.findall(t)))


def _scalar_float(param: str) -> bool:
    """A plain `float` or `double` (not long double, Ghidra's x87 float10, _Complex or a vector)."""
    words = set(_IDENT.findall(_ATTRIBUTE.sub(" ", param))) - _QUALIFIERS
    return (_is_float(param) and not _is_vector(param) and "long" not in words
            and not words & {"float10", "longdouble", "_Complex"} and len(words & {"float", "double"}) == 1)


def _float_bytes(param: str) -> int:
    return 8 if "double" in _IDENT.findall(_ATTRIBUTE.sub(" ", param)) else 4


def prototype_name(proto: str) -> str:
    return split_prototype(proto)[1]


def ghidra_to_c(proto: str) -> str:
    """Rewrite Ghidra's type names in a prototype into <stdint.h> C (`undefined4 f(uint x)` ->
    `uint32_t f(uint32_t x)`), so a callee that was not recovered can still be declared extern."""
    s = _ATTRIBUTE.sub(" ", proto).strip().rstrip(";")
    s = re.sub(r"\b(__cdecl|__stdcall|__fastcall|__thiscall|noreturn)\b\s*", "", s)
    return _IDENT.sub(lambda m: GHIDRA_TO_C.get(m.group(0), m.group(0)), s)


def rename(proto: str, new_name: str) -> str:
    """The same prototype with the function's name replaced."""
    s, n0, n1, _ = _locate(proto)
    return s[:n0] + new_name + s[n1:]
