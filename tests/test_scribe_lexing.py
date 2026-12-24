"""scribe.check reads the candidate C the way clang's tokenizer does, in the language mode the build pins, so
a word the check searches for can't hide in what it takes for a literal, a comment or a directive's text.
Offline: no clang, no network (the build-side halves of these are in tests/test_build.py)."""

from __future__ import annotations

import time

import pytest

from drdoom import build, pipeline, scribe
from drdoom.scribe import Callee, DataRef, ScribeRequest

HEAD = "#include <stdint.h>\n#include <stddef.h>\n"
BODY = "uint32_t f(uint32_t x) { return x + 1; }\n"


def request() -> ScribeRequest:
    return ScribeRequest(arch="aarch64", entry=0x1000, decompiled="", disassembly="",
                         callees=(Callee(0x2000, "g", "uint32_t g(uint32_t x)"),),
                         data_refs=(DataRef(0x3000, "DAT_3000", "uint32_t"),), strings=(),
                         original_name="FUN_1000")


def problems(c_source: str) -> list[str]:
    out = scribe.ScribeOutput.model_validate({
        "name": "f", "prototype": "uint32_t f(uint32_t x)", "c_source": c_source, "globals": [],
        "callees_used": [], "notes": ""})
    return scribe.check(request(), out)


# --- the lexer follows the pinned language mode (security review 7, S2) --------------------------------

SECOND = "#define SECOND(a, b) b\n"


def test_the_lexer_and_the_build_use_the_same_c_dialect():
    assert f"-std={scribe.C_STD}" in build.RECOMPILE_CFLAGS


@pytest.mark.parametrize("src, word", [
    # gnu17 has no digit separators: `0'a'` is the number 0, then the character literal 'a'. Read as the
    # C23 number `0'a` instead, the `'` after it opened a literal that hid the rest of the line.
    (SECOND + "SECOND(0'a', __attribute__((noinline, used, section(\".text.evil\")))) int f(int x) "
              "{ return x + 1; }\n", "__attribute__"),
    (SECOND + "int f(int x) { SECOND(0'a', volatile) int y = x; return SECOND(0'a', __builtin_popcount)(y); }\n",
     "volatile"),
    (SECOND + "int f(int x) { SECOND(0'a', volatile) int y = x; return SECOND(0'a', __builtin_popcount)(y); }\n",
     "builtins"),
    (SECOND + "typedef int SECOND(0'a', __attribute__((vector_size(16)))) v4;\n"
              "int f(int x) { v4 a = {x, x, x, x}; a = a * a; return a[0] + a[3]; }\n", "vector_size"),
])
def test_no_digit_separators_in_gnu17(src, word):
    p = problems("#include <stdint.h>\n" + src)
    assert any(word in m for m in p), p


@pytest.mark.parametrize("src", [
    "uint32_t f(uint32_t x) { return x + 'a; }\n",                       # ' with no closing quote
    "uint32_t f(uint32_t x) { return x + \"a; }\n",
    "uint32_t f(uint32_t x) { return x + '\\'; }\n",                     # the quote is escaped
    "#define Z \"x\\\\\n\n" + BODY,                                       # "x\ then a newline: no escape
])
def test_unterminated_literals_are_refused(src):
    p = problems(HEAD + src)
    assert any("unterminated" in m for m in p), p


def test_escaped_newline_does_not_continue_a_string():
    # Spliced, `"x\\` + newline + newline is `"x\` + newline: clang ends the (unterminated) string at the
    # newline, so the next line is code, not more string.
    src = HEAD + "#define Z \"x\\\\\n\n#define A __attribute__((used))\n" + BODY
    assert "__attribute__" in scribe._code_text(src)
    assert any("__attribute__" in m for m in problems(src))


@pytest.mark.parametrize("src", [
    "uint32_t f(uint32_t x) { return x + 'a' + '\\'' + '\\\\' + L'b' + u'c' + U'd' + u8'e'; }\n",
    "uint32_t f(uint32_t x) { const char *s = \"a\\\"b\\\\\" \"it's\"; return x + (uint32_t)s[0]; }\n",
    "uint32_t f(uint32_t x) { return x + 0x1fu + 07 + 1000000ull + (uint32_t)(1e-5 + 0x1p+3 + 1.e5); }\n",
    "/* it's fine: don't worry */\n// can't hurt\n" + BODY,
    "uint32_t f(uint32_t x) { const char *s = R\"d(a \"quoted\" ' text)d\"; return x + (uint32_t)s[0]; }\n",
])
def test_benign_literals_pass(src):
    assert problems(HEAD + src) == []


# --- directives are found in the tokenized text (security review 7, S3) --------------------------------


@pytest.mark.parametrize("src", [
    # A "/*" ... "*/" string pair read as one comment hid the #include between them.
    'static const char *const hide_a = "/*";\n#include <emmintrin.h>\nstatic const char *const hide_b = "*/";\n',
    "static const int hide_a = '/*';\n#include <emmintrin.h>\nstatic const int hide_b = '*/';\n",
    'static const char *const hide_a = "//", *hide_b = "/*";\n#include <emmintrin.h>\n// */\n',
])
def test_comment_markers_in_literals_hide_no_directive(src):
    p = problems(HEAD + src + BODY)
    assert any("emmintrin.h" in m and "not allowed" in m for m in p), p


@pytest.mark.parametrize("src", [
    "/* a comment\n   over two lines */ #pragma once\n",        # clang: the # starts its line, a directive
    '#define S "%:"\n%:include "/etc/hosts"\n',
    "/* \" */\n#include <emmintrin.h>\n",                        # a quote in a comment opens no string
])
def test_directives_after_comments_and_literals_are_seen(src):
    assert any("not allowed" in m for m in problems(HEAD + src + BODY))


@pytest.mark.parametrize("src", [
    'static const char *const s = "#include <emmintrin.h> /*";\n',
    "static const char *const s = R\"x(\n#include <emmintrin.h>\n)x\";\n",   # inside a raw string: no directive
    "#define HASH(x) #x\n#if defined(HASH) /* # */\n#endif\n",
])
def test_no_directive_inside_literals(src):
    assert problems(HEAD + src + BODY) == []


# --- a line splice with white space before the newline (security review 7, S4) -------------------------


@pytest.mark.parametrize("src", [
    '_Pra\\ \ngma("GCC dependency \\"/etc/hosts\\"")\n',
    '#if __has_inc\\ \nlude("/etc/hosts")\n#endif\n',
    "#inc\\\t\nlude <emmintrin.h>\n",
    "#define X 1 \\\f\n+ 2\n",
])
def test_splice_with_white_space_is_refused(src):
    p = problems(HEAD + src + BODY)
    assert any("backslash followed by spaces or tabs" in m for m in p), p


def test_plain_line_splices_pass():
    assert problems(HEAD + "#define ADD(a, b) \\\n    ((a) + \\\n     (b))\n"
                    "uint32_t f(uint32_t x) { return ADD(x, 1); }\n") == []


# --- no regex here is quadratic: inputs near the size limit take well under a second (review 7, S6) ------

N = pipeline.MAX_C_SOURCE - 1024


@pytest.mark.parametrize("body", [
    "\n" * N + "x",                                   # each line start used to scan every newline after it
    "\v" * N + "x",
    "\n \t" * (N // 3) + "x",
    "struct" + " " * N + "x;",                         # struct/union/enum head: two \s* around an empty \w*
    "typedef struct a" + " " * N + "x",
    "struct x " * (N // 9),
    "struct " * (N // 7) + "{",
    "/*" * (N // 2),
    ("\\" + " " * 50) * (N // 51),
    "#" + " " * N + "x",
    "." + " " * N + "x",
    "[" + " " * N,
    "R\"(" * (N // 3),
    "_Static_assert(offsetof(" * (N // 24),
], ids=["newlines", "vtabs", "blank-lines", "struct-ws", "typedef-ws", "many-struct", "many-struct-brace",
        "comments", "splice-ws", "hash-ws", "member-ws", "bracket-ws", "raw", "asserts"])
def test_checks_take_linear_time(body):
    src = "uint32_t f(uint32_t x) { return x; }\n" + body
    assert len(src) <= pipeline.MAX_C_SOURCE
    t = time.perf_counter()
    problems(src)
    assert time.perf_counter() - t < 1.0


def test_a_null_directive_does_not_swallow_the_next_line():
    # `#` alone is the null directive; reading on past its newline took the next line as its text.
    p = problems(HEAD + "#\n#include <emmintrin.h>\n" + BODY)
    assert any("emmintrin.h" in m and "not allowed" in m for m in p), p


# --- raw strings as clang reads them (review of the attribute check, section 3) ------------------------
# clang takes `"` as a raw-string delimiter character, and `$` continues an identifier: a lexer that disagreed
# read a comment (or a string) where clang sees code, and hid an attribute or a vector type in it.

RAW_HIDES = [
    'static const char s[] = R""(/*)"";\n[[gnu::used, gnu::section(".x")]] static int g = 1;\n'
    'static const char t[] = R""(*/)"";\n',
    'static const char s[] = R""(/*)"";\n__attribute__((used, section(".x"))) static int g = 1;\n'
    'static const char t[] = R""(*/)"";\n',
    'static const char s[] = R""(/*)"";\ntypedef int v4 __attribute__((vector_size(16)));\n'
    'static const char t[] = R""(*/)"";\n',
    '#if 0\n$R"x(\n#endif\n__attribute__((used, section(".x"))) static int g = 1;\n#if 0\n)x"\n#endif\n',
    '#if 0\n\u00e9R"x(\n#endif\n__attribute__((used, section(".x"))) static int g = 1;\n#if 0\n)x"\n#endif\n',
]
RAW_IDS = ["quote-delimiter-brackets", "quote-delimiter-attribute", "quote-delimiter-vector", "dollar-prefix",
           "non-ascii-prefix"]


@pytest.mark.parametrize("src", RAW_HIDES, ids=RAW_IDS)
def test_raw_strings_hide_no_attribute(src):
    p = problems(HEAD + src + BODY)
    assert any("attribute" in m and "not allowed" in m for m in p), p


def test_a_number_after_a_dollar_hides_nothing():
    # clang: identifier `$1`, `.`, `__attribute__`; a pp-number `1.__attribute__` would hide the word
    p = problems(HEAD + "#define X $1.__attribute__((section(\".x\")))\n" + BODY)
    assert any("attribute" in m and "not allowed" in m for m in p), p


@pytest.mark.parametrize("src", [
    'static const char s[] = R""(x)"";\n',
    'static const char s[] = R"!#(a)b"c)!#";\n',
    "static const char s[] = u8R\"(\n/* not a comment */\n)\";\n",
])
def test_raw_strings_clang_accepts_still_lex(src):
    assert problems(HEAD + src + BODY) == []


@pytest.mark.parametrize("word", ["__seg_gs", "__seg_fs"])
def test_x86_segment_qualifiers_are_refused(word):
    # clang predefines them as __attribute__((address_space(256))) and (257) on x86
    p = problems(HEAD + f"uint32_t f(uint32_t x) {{ return *(uint32_t {word} *)(uintptr_t)x; }}\n")
    assert any(word in m and "not allowed" in m for m in p), p
