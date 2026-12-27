"""examples/patchdiff: building cJSON and cutting one function's C out of it (shared by examples/generate.py,
examples/patchdiff/demo.py and tests/test_patchdiff_example.py).

The originals are cJSON.c of each release, built the way DrDoom's tests build real targets (build.build_original,
clang -O2): one file made of source/libc.h, the release's cJSON.h and its cJSON.c (see `amalgamate`).

The C that each check uses is the 1.7.17 source of one function, copied from source/cjson-1.7.17/cJSON.c without
any change, after a header with the declarations it needs (`recovered_c`). DrDoom compiles and checks one function
at a time, and the recompile doesn't inline other functions of the C, so the small helpers that the function calls
in cJSON.c (and that clang inlined into it in the original) are written into the header as macros with the same
code. The test checks that the function's text is the release's own.
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOURCE = HERE / "source"
OLD, NEW = "1.7.17", "1.7.18"
LIBC_INCLUDES = ("string", "stdio", "math", "stdlib", "ctype", "limits", "float")


def release(version: str) -> Path:
    return SOURCE / f"cjson-{version}"


def amalgamate(version_dir: Path, out: Path) -> Path:
    """One C file to build a release from: source/libc.h, then the release's cJSON.c with its C library includes
    left out (libc.h declares what they did) and its #include "cJSON.h" replaced by that file's text. The build
    reads only one file, so the header has to be in it."""
    text = (version_dir / "cJSON.c").read_text()
    text, n = re.subn(rf'^#include <(?:{"|".join(LIBC_INCLUDES)})\.h>\n', "", text, flags=re.M)
    if n != len(LIBC_INCLUDES):
        raise ValueError(f"{version_dir}: expected {len(LIBC_INCLUDES)} C library includes, found {n}")
    if text.count('#include "cJSON.h"\n') != 1:
        raise ValueError(f'{version_dir}: expected one #include "cJSON.h"')
    text = text.replace('#include "cJSON.h"\n', (version_dir / "cJSON.h").read_text())
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text((SOURCE / "libc.h").read_text() + "\n" + text)
    return out


def function_text(version: str, name: str) -> str:
    """The definition of public function `name` in that release's cJSON.c, as written there."""
    text = (release(version) / "cJSON.c").read_text()
    found = re.findall(rf"^CJSON_PUBLIC\([^)]*\) ?{re.escape(name)}\(.*?^\}}\n", text, re.M | re.S)
    if len(found) != 1:
        raise ValueError(f"{name}: {len(found)} definitions in cJSON {version}")
    return found[0]


HEADER = """\
/* The declarations this function needs, from cJSON.h and cJSON.c (MIT licence). */
#include <stddef.h>

#define CJSON_PUBLIC(type) type
#define CJSON_CDECL
#define INT_MAX 2147483647
#define INT_MIN (-INT_MAX - 1)
#define cJSON_String (1 << 4)
#define cJSON_IsReference 256

typedef int cJSON_bool;

typedef struct cJSON
{
    struct cJSON *next;
    struct cJSON *prev;
    struct cJSON *child;
    int type;
    char *valuestring;
    int valueint;
    double valuedouble;
    char *string;
} cJSON;
_Static_assert(offsetof(struct cJSON, next) == 0, "next");
_Static_assert(offsetof(struct cJSON, prev) == 8, "prev");
_Static_assert(offsetof(struct cJSON, child) == 16, "child");
_Static_assert(offsetof(struct cJSON, type) == 24, "type");
_Static_assert(offsetof(struct cJSON, valuestring) == 32, "valuestring");
_Static_assert(offsetof(struct cJSON, valueint) == 40, "valueint");
_Static_assert(offsetof(struct cJSON, valuedouble) == 48, "valuedouble");
_Static_assert(offsetof(struct cJSON, string) == 56, "string");

/* static in cJSON.c: the C reads the original's copy, at its address */
typedef struct internal_hooks
{
    void *(CJSON_CDECL *allocate)(size_t size);
    void (CJSON_CDECL *deallocate)(void *pointer);
    void *(CJSON_CDECL *reallocate)(void *pointer, size_t size);
} internal_hooks;
_Static_assert(offsetof(struct internal_hooks, allocate) == 0, "allocate");
_Static_assert(offsetof(struct internal_hooks, deallocate) == 8, "deallocate");
_Static_assert(offsetof(struct internal_hooks, reallocate) == 16, "reallocate");
extern internal_hooks global_hooks;

size_t strlen(const char *s);
char *strcpy(char *dst, const char *src);
void *memcpy(void *dst, const void *src, size_t n);

"""

# The helpers a function calls in cJSON.c, as macros with the same code (they are functions there, inlined by
# clang into the function in the original).
MACROS = {
    "cJSON_IsString": """\
/* cJSON_IsString(item) from cJSON.c, as a macro */
#define cJSON_IsString(item) ((item) != NULL && ((item)->type & 0xFF) == cJSON_String)
""",
    "cJSON_strdup": """\
/* cJSON_strdup(string, hooks) from cJSON.c, as a macro (a GNU statement expression) */
#define cJSON_strdup(string, hooks) ({ \\
    const unsigned char *strdup_string = (string); \\
    unsigned char *strdup_copy = NULL; \\
    if (strdup_string != NULL) \\
    { \\
        size_t strdup_length = strlen((const char*)strdup_string) + sizeof(""); \\
        strdup_copy = (unsigned char*)(hooks)->allocate(strdup_length); \\
        if (strdup_copy != NULL) \\
        { \\
            memcpy(strdup_copy, strdup_string, strdup_length); \\
        } \\
    } \\
    strdup_copy; })
""",
    "cJSON_free": """\
/* cJSON_free(object) from cJSON.c, as a macro */
#define cJSON_free(object) (global_hooks.deallocate(object))
""",
}


@dataclass(frozen=True)
class Function:
    name: str
    prototype: str                  # the C's prototype, as the model would give it
    ghidra: str                     # the original's prototype as Ghidra would print it (the stand-in's)
    changed: bool                   # whether 1.7.18 changed the function's source
    helpers: tuple[str, ...] = ()   # keys of MACROS
    calls: dict[str, str] = field(default_factory=dict)    # callee -> its prototype as Ghidra would print it
    data: tuple[str, ...] = ()      # globals the function reads or writes


FUNCTIONS = [
    Function("cJSON_DetachItemViaPointer", "cJSON *cJSON_DetachItemViaPointer(cJSON *parent, cJSON *item)",
             "undefined8 cJSON_DetachItemViaPointer(undefined8 parent, undefined8 item)", changed=False),
    Function("cJSON_GetStringValue", "char *cJSON_GetStringValue(const cJSON *item)",
             "undefined8 cJSON_GetStringValue(undefined8 item)", changed=False, helpers=("cJSON_IsString",)),
    Function("cJSON_SetNumberHelper", "double cJSON_SetNumberHelper(cJSON *object, double number)",
             "double cJSON_SetNumberHelper(undefined8 object, double number)", changed=False),
    Function("cJSON_SetValuestring", "char *cJSON_SetValuestring(cJSON *object, const char *valuestring)",
             "undefined8 cJSON_SetValuestring(undefined8 object, undefined8 valuestring)", changed=True,
             helpers=("cJSON_strdup", "cJSON_free"),
             calls={"strlen": "ulong strlen(char *s)", "strcpy": "char * strcpy(char *dst, char *src)",
                    "memcpy": "void * memcpy(void *dst, void *src, ulong n)"},
             data=("global_hooks",)),
]
BY_NAME = {f.name: f for f in FUNCTIONS}


def recovered_c(name: str, version: str = OLD) -> str:
    """The C DrDoom checks for `name`: HEADER, the macros for its helpers, and its definition from that release."""
    f = BY_NAME[name]
    return HEADER + "".join(MACROS[h] + "\n" for h in f.helpers) + function_text(version, name)
