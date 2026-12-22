"""The recompile step is hardened against C that tries to escape it (security review F2)."""

import pytest

from drdoom import build
from drdoom.arch import AARCH64

OK = "#include <stdint.h>\nint32_t f(int32_t a) { return a + 1; }\n"


def test_plain_c_builds():
    assert build.recompile(OK, "f", AARCH64, {}).code


@pytest.mark.parametrize("src", [
    '#define A(x) __as##x\nint f(int a) { A(m__)("nop"); return a; }\n',      # asm built by token pasting
    '#define B(x) __buil##x\nint f(int a) { return B(tin_bswap32)(a); }\n',     # builtin built the same way
    '#if __has_include("/etc/hosts")\nint f(int a) { return 1; }\n#else\nint f(int a) { return 0; }\n#endif\n',
])
def test_hidden_asm_builtins_and_probes_are_rejected(src):
    with pytest.raises(build.BuildError, match="after preprocessing"):
        build.recompile(src, "f", AARCH64, {})


def test_stdin_is_not_the_parents():
    # In the MCP server stdin is the protocol pipe; the compiler must see /dev/null (empty), not hang.
    src = '#include "/dev/stdin"\n' + OK
    assert build.recompile(src, "f", AARCH64, {}).code


def test_comments_mentioning_asm_are_fine():
    assert build.recompile("/* no asm or __builtin_ here */\n" + OK, "f", AARCH64, {}).code


def test_offsetof_is_allowed():
    # stddef.h's offsetof expands to __builtin_offsetof: plain C, not a forbidden builtin.
    src = "#include <stddef.h>\nstruct s { int a; int b; };\nint f(int a) { return a + (int)offsetof(struct s, b); }\n"
    assert build.recompile(src, "f", AARCH64, {}).code
