"""The recompile step is hardened against C that tries to escape it (security review F2)."""

import subprocess

import pytest
from pathlib import Path

from drdoom import build, pipeline, sandbox
from drdoom.arch import AARCH64

OK = "#include <stdint.h>\nint32_t f(int32_t a) { return a + 1; }\n"


@pytest.fixture
def text_checks_only(monkeypatch):
    """No OS sandbox, so these tests see the text checks (the second layer) on their own. The sandbox
    hides the files first when it runs; tests/test_sandbox.py attacks it with the text checks off."""
    monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)


def _EACCES() -> str:
    """Landlock cannot hide that a file exists: a probe of a file outside the work folder is refused with
    "Permission denied" (the other backends say "file not found"). Either way the build fails closed."""
    return "|Permission denied" if sandbox.pick() == sandbox.LANDLOCK else ""


def test_plain_c_builds():
    assert build.recompile(OK, "f", AARCH64, {}).code


@pytest.mark.parametrize("src", [
    '#define A(x) __as##x\nint f(int a) { A(m__)("nop"); return a; }\n',      # asm built by token pasting
    '#if __has_include("/etc/hosts")\nint f(int a) { return 1; }\n#else\nint f(int a) { return 0; }\n#endif\n',
])
def test_hidden_asm_and_probes_are_rejected(src):
    with pytest.raises(build.BuildError, match="after preprocessing|token pasting|opened a file" + _EACCES()):
        build.recompile(src, "f", AARCH64, {})


def test_stdin_is_not_the_parents(text_checks_only):
    # In the MCP server stdin is the protocol pipe; the compiler must see /dev/null (empty), not hang. The
    # include itself is then refused: /dev/stdin is not one of the compiler's own headers.
    src = '#include "/dev/stdin"\n' + OK
    with pytest.raises(build.BuildError, match="opened a file"):
        build.recompile(src, "f", AARCH64, {})


# -- file reads the text check missed (spike/rd16/SANDBOX.md): ask clang what it opened ------------------

SECRET = "int secret_value = 42;\n"


@pytest.fixture
def outside(tmp_path):
    f = tmp_path / "outside" / "secret.h"
    f.parent.mkdir()
    f.write_text(SECRET)
    return f


def _clang_major() -> int:
    out = subprocess.run([build.clang(), "-dM", "-E", "-x", "c", "/dev/null"], capture_output=True, text=True).stdout
    return next((int(ln.split()[2]) for ln in out.splitlines() if ln.startswith("#define __clang_major__")), 0)


@pytest.mark.parametrize("make", [
    lambda p: f'#include "{p}"\n' + OK,                                          # plain absolute include
    lambda p: f'const char *s = "/*";\n#include "{p}"\n' + OK,                   # /* inside a string literal
    lambda p: f'#define P "{p}"\n#include P\n' + OK,                             # include through a macro
    lambda p: f'static const unsigned char b[] = {{\n#embed "{p}"\n}};\n' + OK,   # #embed (C23)
], ids=["absolute", "comment_in_string", "macro", "embed"])
def test_including_a_file_outside_is_refused(outside, tmp_path, make, text_checks_only, request, monkeypatch):
    if "embed" in request.node.callspec.id:
        if _clang_major() < 19:
            pytest.skip("this clang predates #embed (clang 19): `#embed` is just a syntax error here, no file is read")
        monkeypatch.setattr(build, "_refused_directive", lambda text: None)   # the opened-files check on its own
    with pytest.raises(build.BuildError, match="opened a file") as e:
        build.recompile(make(outside), "f", AARCH64, {}, workdir=tmp_path / "work")
    assert "secret" not in str(e.value) and "42" not in e.value.log


# -- directives scribe refuses, refused by the build too (red team: spike/patches/burn/attr-redteam.md) -----

REFUSED_DIRECTIVES = {
    "ident": '#ident "x"\n' + OK,
    "sccs": '#sccs "x"\n' + OK,
    "import": "#import <stdint.h>\n" + OK,
    "include_next": "#include_next <stdint.h>\n" + OK,
    "embed": "static const unsigned char b[] = {\n#embed __FILE__ limit(4)\n};\n" + OK,
    "digraph": '%:ident "x"\n' + OK,
    "comment": "#/* */import <stdint.h>\n" + OK,
    "splice": "#emb\\\ned __FILE__\n" + OK,
}


@pytest.mark.parametrize("name", REFUSED_DIRECTIVES)
def test_refused_directives_are_refused_by_the_build(name):
    # Each compiles (the file it opens is the C itself or an allowed header), so only the name check stops it.
    with pytest.raises(build.BuildError, match=r"uses #(ident|sccs|import|embed|include_next), which is not"):
        build.recompile(REFUSED_DIRECTIVES[name], "f", AARCH64, {})


@pytest.mark.parametrize("name", ["ident", "sccs", "import", "include_next", "embed"])
@pytest.mark.parametrize("abi", ["", "apple-arm64"])
def test_refused_directives_are_seen_in_the_preprocessed_text(name, abi, monkeypatch):
    # The second look: what clang's -E run says it ran (-dI, -dE), with the raw-text check off.
    if name == "embed" and _clang_major() < 19:
        pytest.skip("this clang predates #embed (clang 19)")
    monkeypatch.setattr(build, "_clean_source", lambda s: s)
    with pytest.raises(build.BuildError, match=rf"after preprocessing, the C uses #{'ident' if name == 'sccs' else name}"):
        build.recompile(REFUSED_DIRECTIVES[name], "f", AARCH64, {}, abi=abi)


# -- the ELF route checks the frontend's IR too: the object can't show inline assembly ----------------------

PAST_THE_TEXT_CHECKS = {
    "inline-asm": "int f(int a) { __asm__ volatile(\"nop\"); return a + 1; }\n",
    "module-asm": '__asm__(".globl drdoom_x");\nint f(int a) { return a + 1; }\n',
    "used": "static int g(int a) __attribute__((used));\nstatic int g(int a) { return a; }\n"
            "int f(int a) { return a + 1; }\n",
    "alias": "int f(int a) { return a + 1; }\nint g(int a) __attribute__((alias(\"f\")));\n",
}


@pytest.mark.parametrize("arch_name", ["x86_64", "aarch64"])
@pytest.mark.parametrize("name", PAST_THE_TEXT_CHECKS)
def test_elf_route_checks_the_frontend_ir(name, arch_name, monkeypatch):
    # As if a text check had a gap (the preprocessed-text checks off): the IR check still refuses it.
    from drdoom.arch import ARCHES
    monkeypatch.setattr(build, "_check_preprocessed", lambda *a, **k: None)
    with pytest.raises(build.BuildError, match="inline assembly|plain C doesn't make"):
        build.recompile(PAST_THE_TEXT_CHECKS[name], "f", ARCHES[arch_name], {})


# -- no blocks on the Apple route: clang turns them on for Darwin targets -----------------------------------

BLOCKS = {
    "literal": "int f(int a) { int (^b)(int) = ^(int x) { return x + 1; }; return b(a); }\n",
    "type": "typedef int (^blk)(int);\nint f(int a) { blk b = 0; return a + (b == 0); }\n",
}


@pytest.mark.parametrize("abi", ["", "apple-arm64"])
@pytest.mark.parametrize("name", BLOCKS)
def test_blocks_do_not_compile(name, abi):
    with pytest.raises(build.BuildError, match="compile recovered C failed"):
        build.recompile(BLOCKS[name], "f", AARCH64, {}, abi=abi)
    assert "-fno-blocks" in build.frontend_flags(AARCH64, "apple-arm64")


def test_lone_carriage_return_is_refused(outside, tmp_path):
    # A lone \r ends a line for clang but not for a line-based text check: it hid an #include.
    src = f'int g(void) {{ return 1; }}\r#include "{outside}"\r' + OK
    with pytest.raises(build.BuildError, match="carriage return"):
        build.recompile(src, "f", AARCH64, {}, workdir=tmp_path / "work")


def test_windows_line_endings_are_fine():
    assert build.recompile(OK.replace("\n", "\r\n"), "f", AARCH64, {}).code


def test_token_pasted_include_probe_is_refused():
    src = ('#define CAT(a, b) a##b\n#if CAT(__has_incl, ude)("/etc/hosts")\nint f(int a) { return 1; }\n'
           '#else\nint f(int a) { return 0; }\n#endif\n')
    with pytest.raises(build.BuildError, match="token pasting"):
        build.recompile(src, "f", AARCH64, {})


def test_dependency_list_parsing(tmp_path):
    d = tmp_path / "x.d"
    d.write_text("drdoom: a.c /x/with\\ space.h \\\n  /y/z.h\n")
    assert build._dependencies(d) == ["a.c", "/x/with space.h", "/y/z.h"]


def test_comments_mentioning_asm_are_fine():
    assert build.recompile("/* no asm or __builtin_ here */\n" + OK, "f", AARCH64, {}).code


def test_offsetof_is_allowed():
    # stddef.h's offsetof expands to __builtin_offsetof.
    src = "#include <stddef.h>\nstruct s { int a; int b; };\nint f(int a) { return a + (int)offsetof(struct s, b); }\n"
    assert build.recompile(src, "f", AARCH64, {}).code


# -- what the compiler says goes back to the agent and into report.json: filtered and capped ----------


@pytest.mark.parametrize("sandboxed", [False, True], ids=["text-checks-only", "sandbox"])
def test_diagnostics_from_other_files_are_dropped(tmp_path, monkeypatch, sandboxed):
    # The lint blocks this include; build.recompile is the second line of defence. The compiler reports
    # errors *inside* the included file, quoting its lines: none of that may come back.
    if not sandboxed:
        monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)
    elif sandbox.pick() == sandbox.NONE:
        pytest.skip("no OS sandbox on this machine")
    secret = tmp_path / "secret.txt"
    secret.write_text("DUMMY_SECRET_LINE_1 aws_key=AKIAFAKEFAKEFAKE;\n")
    work = tmp_path / "work"
    src = f'#include "{secret}"\n' + OK
    with pytest.raises(build.BuildError) as ei:
        build.recompile(src, "f", AARCH64, {}, workdir=work)
    log = ei.value.log
    assert "DUMMY_SECRET" not in log and "AKIAFAKE" not in log
    assert str(tmp_path) not in log and str(work) not in log     # no host paths
    # Refused before compiling (the file is not one of clang's headers), or its diagnostics dropped, or
    # (in the sandbox) the file is not there at all.
    assert "opened a file" in str(ei.value) or "omitted" in log or (sandboxed and ("file not found" in log or "Permission denied" in log))


def test_own_diagnostics_are_kept_without_the_work_directory(tmp_path):
    work = tmp_path / "work"
    with pytest.raises(build.BuildError) as ei:
        build.recompile("int f(int a) { return a + ; }\n", "f", AARCH64, {}, workdir=work)
    log = ei.value.log
    assert "f.c:1:" in log and "error:" in log and "return a + ;" in log
    assert str(work) not in log and str(tmp_path) not in log


def test_filter_log_escapes_controls_and_caps_length():
    own = "/w/f.c"
    raw = (f"{own}:1:2: error: bad \x1b]0;pwned\x07 thing\u202e\n"
           "  1 | int x\x1b[2J;\n"
           f"/elsewhere/a.h:3:1: error: SECRET_IN_HEADER\n    3 | SECRET_IN_HEADER\n      | ^\n"
           f"In file included from {own}:1:\n"
           f"ld.lld: error: undefined symbol: g\n>>> referenced by f.c\n>>>    /w/f.o:(f)\n"
           + f"{own}:9:1: error: {'x' * 10_000}\n")
    log = build.filter_log(raw, own)
    assert "\x1b" not in log and "\x07" not in log and "\u202e" not in log
    assert "SECRET_IN_HEADER" not in log and "/elsewhere" not in log and "/w/" not in log
    assert "f.c:1:2: error: bad" in log and "undefined symbol: g" in log and "f.o:(f)" in log
    assert len(log) <= build.MAX_LOG + 100


def test_summary_is_short_error_lines_only():
    log = "f.c:1:2: error: first\n  1 | code\n    | ^\nf.c:2:1: warning: w\n" + "".join(
        f"f.c:{i}:1: error: e{i}\n" for i in range(3, 20))
    s = build.summarize_log(log)
    assert s.startswith("f.c:1:2: error: first") and "code" not in s and "warning" not in s
    assert s.count("\n") < 8 and "more" in s


def test_child_limits_include_address_space(monkeypatch):
    import resource
    calls = {}
    monkeypatch.setattr(resource, "setrlimit", lambda what, lim: calls.__setitem__(what, lim))
    build._limits()
    assert calls[resource.RLIMIT_FSIZE][0] == build.TOOL_MAX_FILE
    assert calls[resource.RLIMIT_CPU][0] == build.TOOL_TIMEOUT_S
    assert calls[resource.RLIMIT_AS][0] == build.TOOL_MAX_MEM


def test_child_limits_survive_a_refused_address_space_limit(monkeypatch):
    import resource

    def setrlimit(what, lim):
        if what == resource.RLIMIT_AS:
            raise ValueError("not allowed")
    monkeypatch.setattr(resource, "setrlimit", setrlimit)
    build._limits()                  # must not raise: an exception here would fail every build


def test_tools_fall_back_to_path(monkeypatch, tmp_path):
    # Linux has no Homebrew: the tools must come from PATH.
    monkeypatch.setattr(build, "LLVM_BIN", tmp_path / "none")
    monkeypatch.setattr(build, "LLD", tmp_path / "none" / "ld.lld")
    monkeypatch.setattr(build.shutil, "which", lambda name: f"/usr/bin/{name}")
    assert build.tool("ld.lld") == "/usr/bin/ld.lld"
    assert build.clang() == "/usr/bin/clang"


def test_tools_missing_from_path_come_from_clangs_own_folder(monkeypatch, tmp_path):
    # Debian/Ubuntu: /usr/bin/clang -> ../lib/llvm-21/bin/clang, and llvm-strip is only in that folder
    # (on PATH as llvm-strip-21). The tool must be the one installed with that clang.
    llvm = tmp_path / "usr" / "lib" / "llvm-21" / "bin"
    llvm.mkdir(parents=True)
    for name in ("clang", "llvm-strip"):
        (llvm / name).write_text("#!/bin/sh\n")
        (llvm / name).chmod(0o755)
    (llvm / "llvm-readelf").write_text("not executable\n")
    (tmp_path / "usr" / "bin").mkdir()
    (tmp_path / "usr" / "bin" / "clang").symlink_to("../lib/llvm-21/bin/clang")
    monkeypatch.setattr(build, "LLVM_BIN", tmp_path / "none")
    monkeypatch.setattr(build, "LLD", tmp_path / "none" / "ld.lld")
    monkeypatch.setattr(build.shutil, "which",
                        lambda name: str(tmp_path / "usr" / "bin" / "clang") if name == "clang" else None)
    assert build.tool("llvm-strip") == str(llvm.resolve() / "llvm-strip")
    assert build.tool("llvm-readelf") == "llvm-readelf"      # not executable: not a tool
    assert build.tool("llvm-mc") == "llvm-mc"                # not installed anywhere: the bare name, which fails


# -- pragmas (spike/review/SANDBOX-REVIEW.md H2): refused before clang runs, however they are spelled ------
# `#pragma comment(lib, "<path>")` makes lld open a file and quote its first line; `#pragma GCC dependency`
# is a file-existence oracle evaluated by the preprocessor itself; `#pragma clang __debug ...` crashes or
# spins clang. Recovered C needs none of them.

@pytest.mark.parametrize("make", [
    lambda p: f'#pragma comment(lib, "{p}")\n' + OK,
    lambda p: '_Pragma("comment(lib, \\"' + str(p) + '\\")")\n' + OK,
    lambda p: f'#define P(x) _Pragma(#x)\nP(comment(lib, "{p}"))\n' + OK,
    lambda p: f'#pragma GCC dependency "{p}"\n' + OK,
    lambda p: f'%:pragma GCC dependency "{p}"\n' + OK,                      # digraph for #
    lambda p: f'#/* */pragma GCC dependency "{p}"\n' + OK,                  # comment between # and pragma
    lambda p: f'#pra\\\ngma GCC dependency "{p}"\n' + OK,                    # line splice
    lambda p: "#pragma clang __debug crash\n" + OK,
    lambda p: "#pragma clang __debug overflow_stack\n" + OK,
    lambda p: "#pragma clang __debug llvm_fatal_error\n" + OK,
], ids=["comment-lib", "_Pragma", "_Pragma-macro", "gcc-dependency", "digraph", "comment", "splice",
        "debug-crash", "debug-overflow-stack", "debug-fatal-error"])
def test_pragmas_are_refused(outside, tmp_path, make, text_checks_only):
    with pytest.raises(build.BuildError, match="pragma") as e:
        build.recompile(make(outside), "f", AARCH64, {}, workdir=tmp_path / "work")
    assert "secret" not in str(e.value) and "42" not in e.value.log


def test_gcc_dependency_is_no_existence_oracle(outside, tmp_path, text_checks_only):
    errors = []
    for i, p in enumerate((outside, outside.with_name("missing.h"))):
        with pytest.raises(build.BuildError) as e:
            build.recompile(f'#pragma GCC dependency "{p}"\n' + OK, "f", AARCH64, {}, workdir=tmp_path / f"w{i}")
        errors.append(str(e.value))
    assert errors[0] == errors[1]


def test_link_ignores_dependent_libraries():
    assert "--no-dependent-libraries" in build.LLD_FLAGS


# -- headers: only clang's own freestanding ones, never the system's (Ubuntu's clang found /usr/include) ----

@pytest.mark.parametrize("arch_name,abi", [("x86_64", ""), ("aarch64", ""), ("aarch64", "apple-arm64")])
def test_only_clangs_own_header_folder_is_searched(arch_name, abi):
    """The include search list (clang -### shows the folders the driver adds) holds clang's resource
    folder and nothing else: no /usr/include, /usr/local/include or SDK, on any OS."""
    import shlex
    import subprocess
    from drdoom.arch import ARCHES
    flags = build.frontend_flags(ARCHES[arch_name], abi)
    p = subprocess.run([*flags, "-###", "-c", "-x", "c", "/dev/null", "-o", "/dev/null"], capture_output=True,
                       text=True, stdin=subprocess.DEVNULL)
    cc1 = shlex.split(next(ln for ln in p.stderr.splitlines() if '"-cc1"' in ln))
    own = build._resource_include(build.clang())
    dirs = [cc1[i + 1] for i, a in enumerate(cc1[:-1])
            if a in ("-isystem", "-internal-isystem", "-internal-externc-isystem", "-I", "-idirafter",
                     "-iquote", "-isysroot")]
    assert dirs and all(Path(d).resolve() == own for d in dirs), dirs


def test_header_folder_lookup_needs_no_sandbox(monkeypatch):
    # frontend_flags goes into report.json's build record, which is written even when compiling is refused.
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    build._resource_include.cache_clear()
    try:
        assert "-nostdinc" in build.frontend_flags(AARCH64)
    finally:
        build._resource_include.cache_clear()


# -- the C dialect is pinned (security review 7, S2; rd11b): scribe's lexer assumes gnu17 ----------------

@pytest.mark.parametrize("arch_name,abi", [("x86_64", ""), ("aarch64", ""), ("aarch64", "apple-arm64")])
def test_recompile_pins_gnu17(arch_name, abi):
    from drdoom.arch import ARCHES
    flags = build.frontend_flags(ARCHES[arch_name], abi)
    assert [f for f in flags if f.startswith("-std=")] == ["-std=gnu17"]


def test_gnu17_has_no_digit_separators():
    # As scribe's lexer reads it: `0'a'` is the number 0 and then the character literal 'a' (in C23 the `'`
    # would be a digit separator and the next `'` would open a literal running to the end of the line).
    src = "#define SECOND(a, b) b\nint f(int x) { return SECOND(0'a', x) + 1; }\n"
    assert build.recompile(src, "f", AARCH64, {}).code


# -- of clang's own headers only the three allowed ones open (security review 7, S3) ----------------------

@pytest.mark.parametrize("header,arch_name", [("emmintrin.h", "x86_64"), ("immintrin.h", "x86_64"),
                                              ("arm_neon.h", "aarch64"), ("stdatomic.h", "aarch64"),
                                              ("float.h", "aarch64")])
def test_other_compiler_headers_are_refused(header, arch_name, text_checks_only):
    from drdoom.arch import ARCHES
    with pytest.raises(build.BuildError, match="opened a file other than itself"):
        build.recompile(f"#include <{header}>\n" + OK, "f", ARCHES[arch_name], {})


def test_the_allowed_headers_and_what_they_include_open():
    src = ("#define __need_wint_t\n#include <stddef.h>\n#include <stdint.h>\n#include <stddef.h>\n"
           "#include <stdbool.h>\nstruct s { int a; int b; };\n"
           "int32_t f(int32_t a) { bool t = a > 0; return a + (int32_t)offsetof(struct s, b) + t; }\n")
    assert build.recompile(src, "f", AARCH64, {}).code


VARIADIC = ("#include <stdarg.h>\n#include <stdint.h>\n"
            "int64_t f(int32_t n, ...) { va_list ap, aq; va_start(ap, n); va_copy(aq, ap); int64_t s = 0;"
            " for (int32_t i = 0; i < n; i++) s += va_arg(ap, int64_t); s += va_arg(aq, int64_t);"
            " va_end(aq); va_end(ap); return s; }\n")


@pytest.mark.parametrize("arch_name", ["aarch64", "x86_64"])
def test_stdarg_and_what_it_includes_open(arch_name):
    from drdoom.arch import ARCHES
    assert build.recompile(VARIADIC, "f", ARCHES[arch_name], {}).code


def test_stdarg_opens_no_other_compiler_header(text_checks_only):
    from drdoom.arch import ARCHES
    with pytest.raises(build.BuildError, match="opened a file other than itself"):
        build.recompile("#include <xmmintrin.h>\n" + VARIADIC, "f", ARCHES["x86_64"], {})


# -- a backslash, then spaces or tabs, then a newline is a line splice to clang (it only warns), but the text
# checks joined only a backslash right before the newline (security review 7, S4). Refused outright. -------

SPLICE_WS = [
    '_Pra\\ \ngma("GCC dependency \\"/etc/hosts\\"")\n' + OK,
    '#if __has_inc\\ \nlude("/etc/hosts")\nint f(int a) { return 1; }\n#else\nint f(int a) { return 0; }\n#endif\n',
    "#define CAT(a,b) a#\\ \n#b\n" + OK,
    "#define X 1 \\\t\n+ 2\n" + OK,
    "#define X 1 \\\v\n+ 2\n" + OK,
    "#define X 1 \\ \r\n+ 2\n" + OK,
]


@pytest.mark.parametrize("src", SPLICE_WS, ids=["_Pragma", "__has_include", "paste", "tab", "vtab", "crlf"])
def test_splice_with_white_space_is_refused(src, text_checks_only):
    with pytest.raises(build.BuildError, match="backslash followed by spaces or tabs"):
        build.recompile(src, "f", AARCH64, {})


def test_splice_with_white_space_is_no_existence_oracle(outside, tmp_path, text_checks_only):
    errors = []
    for i, p in enumerate((outside, outside.with_name("missing.h"))):
        with pytest.raises(build.BuildError) as e:
            build.recompile(f'_Pra\\ \ngma("GCC dependency \\"{p}\\"")\n' + OK, "f", AARCH64, {},
                            workdir=tmp_path / f"w{i}")
        errors.append(str(e.value))
    assert errors[0] == errors[1]


def test_plain_line_splices_still_build():
    src = "#include <stdint.h>\n#define ADD(a, b) \\\n    ((a) + \\\n     (b))\nint32_t f(int32_t a) { return ADD(a, 1); }\n"
    assert build.recompile(src, "f", AARCH64, {}).code


def test_setup_problem_check_joins_splices_like_clang():
    from drdoom import mcp_server
    check = pipeline.Check(False, "build error", "BUILD ERROR: the C opened a file other than itself and the "
                           "compiler's own <stdint.h>, <stddef.h>, <stdbool.h> and <stdarg.h>, which is not "
                           "allowed")
    clean = "#include <stdint.h>\nint f(int x) { return x; }\n"
    assert mcp_server.build_setup_problem(check, '#inc\\ \nlude "/etc/hosts"\n' + clean) is None
    assert "not your C" in mcp_server.build_setup_problem(check, clean)


@pytest.mark.parametrize("body", ["\n" * 200_000 + "x", "#define A " + " " * 200_000 + "#",
                                  ("\\" + " " * 50) * 4000, "_Pragma" * 30_000])
def test_text_checks_take_linear_time(body):
    import time
    t = time.perf_counter()
    try:
        build._clean_source(OK + body)
    except build.BuildError:
        pass
    assert time.perf_counter() - t < 1.0


# -- token pasting in every spelling: the ## check read only `#define` written plainly ---------------------

@pytest.mark.parametrize("define", ["#define CAT(a, b) a%:%:b\n", "%:define CAT(a, b) a##b\n",
                                    "#/**/define CAT(a, b) a##b\n", "#\vdefine CAT(a, b) a##b\n",
                                    "# /*\n*/ define CAT(a, b) a##b\n"],
                         ids=["digraph-paste", "digraph-define", "comment", "vtab", "comment-newline"])
def test_token_pasting_is_refused_however_spelled(define, outside, tmp_path, text_checks_only):
    errors = []
    for i, p in enumerate((outside, outside.with_name("missing.h"))):
        src = (define + f'#if CAT(__has_incl, ude)("{p}")\nint f(int a) {{ return 1; }}\n'
               "#else\nint f(int a) { return 0; }\n#endif\n")
        with pytest.raises(build.BuildError, match="token pasting") as e:
            build.recompile(src, "f", AARCH64, {}, workdir=tmp_path / f"w{i}")
        errors.append(str(e.value))
    assert errors[0] == errors[1]


# -- attributes: a macro can put the two `[` of a C23 [[...]] attribute side by side, which the candidate
# check (raw text) can't see, and they reached the IR as a section, a constructor or llvm.used (red team). --

ATTRIBUTE_BYPASS = [
    '#define E\nint g [E[gnu::section(".evil")]] = 1;\nint f(void) { return g; }\n',
    '#define L [\nint g L L gnu::section(".evil") ] ] = 1;\nint f(void) { return g; }\n',
    "#define E\n[E[gnu::constructor]] int f(void) { return 0; }\n",
    "#define E\n[E[gnu::used, gnu::retain]] static int q = 3;\nint f(void) { return 0; }\n",
    "#define E\n#define LB <:\nint g LB E<:gnu::section(\".evil\"):>:> = 1;\nint f(void) { return g; }\n",
    '#define A __attribute__\nA((constructor)) int f(void) { return 0; }\n',
    '__attribute((section(".evil"))) int g = 1;\nint f(void) { return g; }\n',
]


@pytest.mark.parametrize("src", ATTRIBUTE_BYPASS, ids=["empty-macro", "bracket-macro", "constructor", "used",
                                                       "digraphs", "attribute-macro", "short-spelling"])
@pytest.mark.parametrize("step", ["recompile", "emit_ir"])
def test_attributes_are_refused_after_preprocessing(src, step):
    with pytest.raises(build.BuildError, match="attribute"):
        if step == "recompile":
            build.recompile(src, "f", AARCH64, {})
        else:
            build.emit_ir(src, AARCH64)


@pytest.mark.parametrize("src", [
    "int f(int *a, int *b, int i) { return a[b[i]] + a[ b [ i ] ]; }\n",
    "#define AT(p, i) (p)[i]\nint f(int *a, int *b, int i) { return AT(a, AT(b, i)); }\n",
    "#define IX [\nint f(int *a, int *b, int i) { return a IX b IX i ] ]; }\n",
    'int f(int i) { const char *s = "[[x]] __attribute__ __declspec"; return s[i] + "[" [0] + \'[\'; }\n',
    "int f(int *a, int i) { return a<:a<:i:>:>; }\n",
    "#include <stddef.h>\nint f(int i) { return (int)sizeof(max_align_t) + i; }\n",   # its header has one
])
def test_no_false_attribute_alarm_after_preprocessing(src):
    assert build.recompile(src, "f", AARCH64, {}).code


# -- the text checks' lexer must read raw strings as clang does, and what attributes make is refused in the
# compiled object whatever their spelling (review of the attribute check, section 3) ----------------------

RAW_HIDES = [
    'static const char s[] = R""(/*)"";\n[[gnu::used, gnu::section(".x")]] static int g = 1;\n'
    'static const char t[] = R""(*/)"";\nint f(void) { return g + s[0] + t[0]; }\n',
    'static const char s[] = R""(/*)"";\n__attribute__((used, section(".x"))) static int g = 1;\n'
    'static const char t[] = R""(*/)"";\nint f(void) { return g + s[0] + t[0]; }\n',
    '#if 0\n$R"x(\n#endif\n__attribute__((used, section(".x"))) static int g = 1;\n#if 0\n)x"\n#endif\n'
    "int f(void) { return g; }\n",
]


@pytest.mark.parametrize("src", RAW_HIDES, ids=["brackets", "attribute", "dollar"])
def test_raw_strings_hide_no_attribute_from_the_build(src):
    with pytest.raises(build.BuildError, match="attribute|raw string prefix"):
        build.recompile(src, "f", AARCH64, {})


@pytest.mark.parametrize("word", ["__seg_gs", "__seg_fs"])
def test_x86_segment_qualifiers_are_refused_by_the_build(word):
    from drdoom.arch import ARCHES
    with pytest.raises(build.BuildError, match=word):
        build.recompile(f"int f(long p) {{ return *(int {word} *)p; }}\n", "f", ARCHES["x86_64"], {})


@pytest.fixture
def no_attribute_text_check(monkeypatch):
    """The object check on its own, as if a spelling got past the text checks."""
    monkeypatch.setattr(build, "_check_attributes", lambda pre, c_source: None)


OBJECT_EFFECTS = {
    "section": '__attribute__((section(".x"))) int g = 1;\nint f(void) { return g; }\n',
    "text-section": '__attribute__((section(".text.x"))) int f(void) { return 1; }\n',
    # calling out: -O2 drops a constructor it can run at compile time
    "constructor": "extern void ext(void);\n__attribute__((constructor)) void init(void) { ext(); }\n"
                   "int f(void) { return 0; }\n",
    "destructor": "extern void ext(void);\n__attribute__((destructor)) void fini(void) { ext(); }\n"
                  "int f(void) { return 0; }\n",
    "retain": "__attribute__((used, retain)) static int q = 3;\nint f(void) { return 0; }\n",
    "ifunc": "static int impl(void) { return 1; }\nstatic void *pick(void) { return (void *)impl; }\n"
             "int g(void) __attribute__((ifunc(\"pick\")));\nint f(void) { return g(); }\n",
}


@pytest.mark.parametrize("src", OBJECT_EFFECTS.values(), ids=OBJECT_EFFECTS.keys())
@pytest.mark.parametrize("arch_name", ["aarch64", "x86_64"])
def test_what_attributes_make_is_refused_in_the_object(src, arch_name, no_attribute_text_check, monkeypatch):
    from drdoom.arch import ARCHES
    monkeypatch.setattr(build, "_check_ir", lambda ir: None)      # the object check on its own
    with pytest.raises(build.BuildError, match="compiled object"):
        build.recompile(src, "f", ARCHES[arch_name], {"ext": 0x1000})


def test_a_library_named_in_the_object_is_refused(monkeypatch):
    monkeypatch.setattr(build, "_clean_source", lambda s: s)         # the pragma word check off
    monkeypatch.setattr(build, "_check_preprocessed", lambda *a, **k: None)
    with pytest.raises(build.BuildError, match="compiled object has a section '.deplibs'"):
        build.recompile('#pragma comment(lib, "m")\n' + OK, "f", AARCH64, {})


def test_what_attributes_make_is_refused_in_the_apple_object(no_attribute_text_check, monkeypatch):
    monkeypatch.setattr(build, "_check_ir", lambda ir: None)      # the object check on its own
    src = '__attribute__((section("__DATA,__x"))) int g = 1;\nint f(void) { return g; }\n'   # Mach-O spelling
    with pytest.raises(build.BuildError, match="compiled object"):
        build.recompile(src, "f", AARCH64, {}, abi="apple-arm64")


@pytest.mark.parametrize("src", [OBJECT_EFFECTS[k] for k in ("section", "constructor", "ifunc")],
                         ids=["section", "constructor", "ifunc"])
def test_what_attributes_make_is_refused_in_the_ir(src, no_attribute_text_check):
    with pytest.raises(build.BuildError, match="compiled C"):
        build.emit_ir(src, AARCH64)


# Plain C that puts something in every section clang -O2 makes for it: constants of each size, strings
# (narrow and wide), a jump table, read-only pointers (relocated), data, bss, thread-locals, a variadic.
PLAIN_SECTIONS = r"""#include <stdint.h>
#include <stddef.h>
#include <stdarg.h>
extern _Thread_local int tl;
_Thread_local int tl2 = 3;
_Thread_local int tl3;
static const char *msg = "hello";
const uint32_t *wide = (const uint32_t *)U"wide";
const uint16_t *wide16 = (const uint16_t *)u"w16";
static const uint32_t tbl[8] = {1, 2, 3, 4, 5, 6, 7, 8};
double dd = 3.5;
int gdata = 5;
int gbss;
const int *const pp = &gdata;
float fk(float x) { return x * 1.25f + 3.0f; }
double dk(double x) { return x * 1.2345 + dd; }
int sw(int x) { switch (x) { case 0: return 3; case 1: return 7; case 2: return 9; case 3: return 11;
                             case 4: return 13; case 5: return 2; case 6: return 99; default: return 0; } }
int v(int n, ...) { va_list ap; va_start(ap, n); int r = va_arg(ap, int); va_end(ap); return r; }
__int128 m(__int128 a, __int128 b) { return a * b; }
long f(int i) {
    static const char *t[] = {"a", "bb", "ccc"};
    struct { long a[8]; } s = {{1, 2, 3, 4, 5, 6, 7, 8}};
    tl3 = i;
    return t[i & 1][0] + msg[0] + wide[0] + wide16[0] + tbl[i & 7] + s.a[i & 7] + *pp + gbss + tl + tl2 + sw(i)
           + v(1, i) + (long)fk((float)i) + (long)dk(i) + (long)m(i, 3);
}
"""


@pytest.mark.parametrize("arch_name,abi", [("aarch64", ""), ("x86_64", ""), ("aarch64", "apple-arm64")])
def test_plain_c_sections_are_not_refused(arch_name, abi):
    from drdoom.arch import ARCHES
    try:
        # x86 -fno-pic code reaches its data with 32-bit absolute addresses: link it low
        assert build.recompile(PLAIN_SECTIONS, "f", ARCHES[arch_name], {"tl": 0x1000}, base=0x40_0000,
                               abi=abi).code
    except build.Unsupported:
        assert abi
    assert build.emit_ir(PLAIN_SECTIONS, ARCHES[arch_name], abi)
