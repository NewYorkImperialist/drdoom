"""scribe.check enforces the prompt's rules on attributes, vector types and struct layout asserts
(prompts/scribe_system.md rules 8 and 9). Offline: no clang, no network."""

from __future__ import annotations

import pytest

from drdoom import scribe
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


def test_plain_c_passes():
    assert problems(HEAD + BODY) == []


# --- attributes ---------------------------------------------------------------------------------


@pytest.mark.parametrize("src", [
    "__attribute__((noinline)) " + BODY,
    "__attribute__ ((noreturn)) " + BODY,
    "__attribute((noinline)) " + BODY,                         # clang accepts the short spelling too
    "__attri\\\nbute__((noinline)) " + BODY,                    # line splice
    "#define NI __attribute__((noinline))\nNI " + BODY,         # through a macro
    "typedef struct { uint32_t a; } __attribute__((packed)) P;\n" + BODY,
    "__declspec(noinline) " + BODY,
    "[[gnu::noinline]] " + BODY,
    "[ [noreturn] ] " + BODY,
    "[/* */[nodiscard]] " + BODY,
    "<:<:gnu::noinline:>:> " + BODY,                            # digraphs for [[ and ]]
    "#define ATTR [[gnu::noinline]]\nATTR " + BODY,
    'static const char *s = "/*"; __attribute__((noinline)) uint32_t h(void); const char *t = "*/";\n'
    + BODY,                                                     # a "/*" in a string must not hide code
])
def test_attributes_are_refused(src):
    p = problems(HEAD + src)
    assert any("attribute" in m and "not allowed" in m for m in p), p


@pytest.mark.parametrize("src", [
    "/* __attribute__((noinline)) and [[noreturn]] in a comment */\n" + BODY,
    "// __declspec(noinline)\n" + BODY,
    "uint32_t f(uint32_t x) { uint32_t a[4] = {0}; uint32_t i[2] = {1, 2}; return a[i[x & 1]] + x; }\n",
    "uint32_t f(uint32_t x) { return x > 3 ? 1 : 0; }\n",
    "#if __has_attribute(noinline)\n#endif\n" + BODY,
])
def test_no_false_attribute_alarm(src):
    assert not any("attribute" in m for m in problems(HEAD + src)), problems(HEAD + src)


# --- vector types -------------------------------------------------------------------------------


@pytest.mark.parametrize("src, word", [
    ("typedef uint32_t v4 __attribute__((vector_size(16)));\n", "vector_size"),
    ("typedef float f4 __attribute__((ext_vector_type(4)));\n", "ext_vector_type"),
    ("__Uint32x4_t v;\n", "__Uint32x4_t"),          # aarch64 builtin NEON types need no header
    ("__Float32x4_t v;\n", "__Float32x4_t"),
    ("float32x4_t v;\n", "float32x4_t"),
    ("uint8x16x2_t v;\n", "uint8x16x2_t"),
    ("__m128i v;\n", "__m128i"),
    ("__m256 v;\n", "__m256"),
    ("__SVInt32_t v;\n", "__SVInt32_t"),
    ("svuint8_t v;\n", "svuint8_t"),
])
def test_vector_types_are_refused(src, word):
    p = problems(HEAD + src + BODY)
    assert any("vector" in m and word in m for m in p), p


@pytest.mark.parametrize("header", ["arm_neon.h", "immintrin.h", "xmmintrin.h", "arm_sve.h"])
def test_vector_headers_are_refused(header):
    p = problems(f"#include <{header}>\n" + HEAD + BODY)
    assert any(header in m and "not allowed" in m for m in p), p


def test_stdarg_passes():
    src = ("#include <stdarg.h>\n" + HEAD + "uint32_t f(uint32_t x, ...) { va_list ap, aq; va_start(ap, x);"
           " va_copy(aq, ap); uint32_t y = va_arg(ap, uint32_t) + va_arg(aq, uint32_t); va_end(aq); va_end(ap);"
           " return x + y; }\n")
    assert problems(src) == []


def test_stdarg_lets_no_other_header_in():
    p = problems("#include <stdarg.h>\n#include <xmmintrin.h>\n" + HEAD + BODY)
    assert any("xmmintrin.h" in m and "not allowed" in m for m in p), p
    assert not any("<stdarg.h> is not allowed" in m for m in p), p


@pytest.mark.parametrize("call", ["__builtin_popcount(x)", "__builtin_bswap32(x)", "__builtin_ctz(x | 1)"])
def test_other_builtins_are_still_refused(call):
    p = problems("#include <stdarg.h>\n" + HEAD + f"uint32_t f(uint32_t x) {{ return {call}; }}\n")
    assert any("builtins" in m and "not allowed" in m for m in p), p


def test_vector_like_names_that_are_not_vectors_pass():
    src = HEAD + "uint32_t f(uint32_t x) { uint32_t m128 = x, vec = 2, size_x4 = 3; return m128 + vec + size_x4; }\n"
    assert problems(src) == []


# --- struct layout asserts ----------------------------------------------------------------------

S = "struct hdr { uint32_t magic; uint16_t len; uint8_t kind; uint8_t pad[1]; };\n"
A_MAGIC = '_Static_assert(offsetof(struct hdr, magic) == 0, "magic");\n'
A_LEN = '_Static_assert(offsetof(struct hdr, len) == 4, "len");\n'
A_KIND = '_Static_assert(offsetof(struct hdr, kind) == 6, "kind");\n'
USE = "uint32_t f(const struct hdr *h) { return h->magic + h->len; }\n"


def layout(m: list[str]) -> list[str]:
    return [x for x in m if "offsetof" in x]


def missing(message: str) -> list[str]:
    """The field names a layout message lists (it ends with "missing: a, b")."""
    return message.rsplit("missing: ", 1)[1].split(", ")


def test_struct_fields_used_need_asserts():
    p = layout(problems(HEAD + S + USE))
    assert len(p) == 1, p
    assert "struct hdr" in p[0] and missing(p[0]) == ["magic", "len"], p     # kind is unused: not required


def test_struct_with_asserts_passes():
    assert layout(problems(HEAD + S + A_MAGIC + A_LEN + USE)) == []


def test_one_missing_assert_is_named():
    p = layout(problems(HEAD + S + A_MAGIC + A_KIND + USE))
    assert len(p) == 1 and missing(p[0]) == ["len"], p


def test_static_assert_spelling_and_dot_access():
    src = (HEAD + S + 'static_assert(offsetof(struct hdr, magic) == 0, "");\n' + A_LEN
           + "uint32_t f(struct hdr *h) { struct hdr c; c.magic = h->len; return c.magic; }\n")
    assert layout(problems(src)) == []


def test_typedef_struct_names_are_accepted():
    src = (HEAD + "typedef struct { uint32_t a; uint64_t b; } pair_t;\n"
           + '_Static_assert(offsetof(pair_t, b) == 8, "b");\n'
           + "uint64_t f(pair_t *p) { return p->b; }\n")
    assert layout(problems(src)) == []
    src2 = (HEAD + "typedef struct pair { uint32_t a; uint64_t b; } pair_t;\n"
            + '_Static_assert(offsetof(struct pair, b) == 8, "b");\n'
            + "uint64_t f(pair_t *p) { return p->b; }\n")
    assert layout(problems(src2)) == []
    src3 = (HEAD + "typedef struct pair pair_t;\nstruct pair { uint32_t a; uint64_t b; };\n"
            + '_Static_assert(offsetof(pair_t, b) == 8, "b");\n'
            + "uint64_t f(pair_t *p) { return p->b; }\n")
    assert layout(problems(src3)) == []


def test_typedef_struct_missing_assert_uses_typedef_name():
    src = HEAD + "typedef struct { uint32_t a; uint64_t b; } pair_t;\nuint64_t f(pair_t *p) { return p->b; }\n"
    p = layout(problems(src))
    assert len(p) == 1 and "offsetof(pair_t, " in p[0] and missing(p[0]) == ["b"], p


def test_assert_for_the_wrong_struct_does_not_count():
    src = (HEAD + "struct a { uint32_t x; uint32_t y; };\nstruct b { uint32_t z; uint32_t y2; };\n"
           + '_Static_assert(offsetof(struct b, z) == 0, "");\n'
           + "uint32_t f(struct a *p) { return p->x; }\n")
    p = layout(problems(src))
    assert len(p) == 1 and "struct a" in p[0] and missing(p[0]) == ["x"], p


def test_several_declarators_pointers_arrays_and_function_pointers():
    src = (HEAD + "struct n { struct n *next, *prev; uint8_t tag[4]; uint32_t (*cb)(uint32_t); "
           "const char *const name; };\n"
           + "uint32_t f(struct n *p) { return p->next->prev->tag[1] + p->cb(1) + (uint32_t)(uintptr_t)p->name; }\n")
    p = layout(problems(src))
    assert len(p) == 1 and missing(p[0]) == ["next", "prev", "tag", "cb", "name"], p


def test_bit_fields_need_no_assert():
    src = (HEAD + "struct flags { uint32_t on : 1; uint32_t mode : 3; uint32_t rest; };\n"
           + '_Static_assert(offsetof(struct flags, rest) == 4, "");\n'
           + "uint32_t f(struct flags *p) { return p->on + p->mode + p->rest; }\n")
    assert layout(problems(src)) == []


def test_union_members_at_offset_zero_need_no_assert_but_nested_struct_fields_do():
    src = (HEAD + "union u { uint32_t w; uint8_t b[4]; struct { uint16_t lo; uint16_t hi; }; };\n"
           + "uint32_t f(union u *p) { return p->w + p->b[1] + p->lo + p->hi; }\n")
    p = layout(problems(src))
    assert len(p) == 1 and "union u" in p[0] and missing(p[0]) == ["lo", "hi"], p


def test_anonymous_member_fields_belong_to_the_outer_struct():
    src = (HEAD + "struct o { uint32_t kind; union { uint32_t i; uint64_t l; }; };\n"
           + '_Static_assert(offsetof(struct o, kind) == 0, "");\n'
           + '_Static_assert(offsetof(struct o, i) == 8, "");\n'
           + "uint64_t f(struct o *p) { return p->kind + p->i; }\n")
    assert layout(problems(src)) == []


def test_nested_struct_fields_accept_a_path_in_offsetof():
    src = (HEAD + "struct in { uint32_t a; uint32_t b; };\nstruct out { uint64_t x; struct in s; };\n"
           + '_Static_assert(offsetof(struct out, s) == 8, "");\n'
           + '_Static_assert(offsetof(struct out, s.b) == 12, "");\n'
           + "uint32_t f(struct out *p) { return p->s.b; }\n")
    assert layout(problems(src)) == []


def test_untagged_struct_variable_is_asked_for_a_name():
    src = HEAD + "struct { uint32_t a; uint32_t b; } *gp;\nuint32_t f(uint32_t x) { return gp->b + x; }\n"
    p = layout(problems(src))
    assert len(p) == 1 and "tag" in p[0] and missing(p[0]) == ["b"], p


def test_struct_defined_but_fields_unused_needs_nothing():
    src = HEAD + S + "uint32_t f(const struct hdr *h) { return h != 0; }\n"
    assert layout(problems(src)) == []


def test_field_names_in_comments_strings_and_numbers_are_not_uses():
    src = (HEAD + "struct t { uint32_t e5; uint32_t h; };\n"
           + "uint32_t f(struct t *p) { /* p->h */ double d = 1.e5; (void)d; (void)p; return 0; }\n")
    assert layout(problems(src)) == []


def test_layout_messages_say_what_to_add():
    p = layout(problems(HEAD + S + USE))
    assert "_Static_assert(offsetof(struct hdr, " in p[0], p


def test_assert_through_an_unresolved_type_name_is_not_reported_missing():
    src = (HEAD + "struct p { uint32_t a; uint64_t b; };\ntypedef struct p P1;\ntypedef P1 P2;\n"
           + '_Static_assert(offsetof(P2, b) == 8, "b");\n'
           + "uint64_t f(struct p *q) { return q->b; }\n")
    assert layout(problems(src)) == []


def test_qualified_typedef_of_a_tag_is_a_name_for_it():
    src = (HEAD + "struct p { uint32_t a; uint64_t b; };\ntypedef const struct p CP;\n"
           + '_Static_assert(offsetof(CP, b) == 8, "b");\n'
           + "uint64_t f(const struct p *q) { return q->b; }\n")
    assert layout(problems(src)) == []


def test_a_name_shared_with_a_union_member_is_not_required():
    """`u.d` may be the union's member (offset 0), not the struct's: not certain, so not reported."""
    src = (HEAD + "struct D { double d; long l; };\nunion U { double d; long l; };\n"
           + "long f(long x) { union U u; u.l = x; struct D r = { u.d, x }; return r.l; }\n")
    assert layout(problems(src)) == []


def test_a_name_in_two_structs_needs_an_assert_in_one_of_them():
    two = HEAD + "struct a { uint32_t k; uint32_t n; };\nstruct b { uint64_t k; uint32_t n; };\n"
    use = "uint32_t f(struct a *p) { return p->n; }\n"
    assert {m.split(",")[0] for m in layout(problems(two + use))} == {
        "add _Static_assert(offsetof(struct a", "add _Static_assert(offsetof(struct b"}
    assert layout(problems(two + '_Static_assert(offsetof(struct a, n) == 4, "");\n' + use)) == []


def test_asserts_written_through_a_macro_are_not_second_guessed():
    src = (HEAD + S + "#define AT(T, f, o) _Static_assert(offsetof(T, f) == (o), #f)\n"
           + "AT(struct hdr, magic, 0);\nAT(struct hdr, len, 4);\n" + USE)
    assert layout(problems(src)) == []


# --- volatile, inline assembly and builtins in their other spellings (security review 7, S9) -------------


@pytest.mark.parametrize("src, word", [
    ("uint32_t f(uint32_t x) { __volatile__ uint32_t y = x; return y; }\n", "volatile"),
    ("uint32_t f(uint32_t x) { __volatile uint32_t y = x; return y; }\n", "volatile"),
    ("uint32_t f(uint32_t x) { __asm(\"nop\"); return x; }\n", "inline assembly"),
    ("uint32_t f(uint32_t x) { __asm__ __volatile__(\"nop\"); return x; }\n", "inline assembly"),
    ("uint32_t f(uint32_t x) { return __sync_fetch_and_add(&x, 1); }\n", "atomic builtins"),
    ("uint32_t f(uint32_t x) { __sync_synchronize(); return x; }\n", "atomic builtins"),
    ("uint32_t f(uint32_t x) { return __atomic_load_n(&x, 5); }\n", "atomic builtins"),
    ("uint32_t f(uint32_t x) { __atomic_thread_fence(5); return x; }\n", "atomic builtins"),
    ("uint32_t f(_Atomic uint32_t *p) { return __c11_atomic_load(p, 5); }\n", "atomic builtins"),
    ("uint32_t f(uint32_t x) { return __scoped_atomic_load_n(&x, 5, 0); }\n", "atomic builtins"),
])
def test_other_spellings_of_volatile_asm_and_atomic_builtins_are_refused(src, word):
    p = problems(HEAD + src)
    assert f"c_source uses {word}, which is not allowed" in p, p


def test_names_like_volatile_or_atomic_that_are_not_them_pass():
    src = HEAD + ("uint32_t f(uint32_t x) { uint32_t volatile_count = x, sync_flag = 1, atomic_x = 2, "
                  "my__atomic_y = 3; return volatile_count + sync_flag + atomic_x + my__atomic_y; }\n")
    assert problems(src) == []
