"""Holes in what the recovered C may say (spike/patches/burn/merge3-redteam.md F2-F4).

F2: C that reads the build's file name, date or time can be PROVEN for drdoom's build (a long absolute path,
today's date) and behave differently when the user compiles the saved `.c` with the same clang and flags.
F3: the ABI facts came from a second compile of the C, which C could tell apart from the one that built the
object.
F4: the prover gives both versions one thread pointer, and lld puts the C's own thread-local variable at the
offset the original's has, so C updating a private copy was PROVEN to update the program's variable.
"""

from __future__ import annotations

import subprocess

import pytest
from rich.console import Console

from drdoom import abi_facts, build, pipeline, scribe
from drdoom.arch import AARCH64, X86_64
from drdoom.persona import Output
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import TARGETS, original

OPTIONS = pipeline.Options(max_repairs=0, timeout_ms=60000, fuzz_proven=50, fuzz_tested=200)


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def run(target: str, orig_c: str, rec_c: str, tmp_path) -> pipeline.FunctionReport:
    img = original(orig_c, target)
    con = Console(record=True, width=200, color_system=None)
    rep = pipeline.run(img.path, tmp_path / "out", FakeScribe({"f": [answer("f", rec_c)]}),
                       Output("quiet", console=con, err_console=con), functions=["f"],
                       analyze=fake_analyze(img, ["f"], calls={}, data={}), options=OPTIONS)
    return next(x for x in rep.functions if x.orig_name == "f")


def scribe_problems(c_source: str) -> list[str]:
    req = scribe.ScribeRequest(arch="aarch64", entry=0x1000, decompiled="", disassembly="", callees=(),
                               data_refs=(), strings=(), original_name="f")
    out = scribe.ScribeOutput.model_validate({"name": "f", "prototype": "long f(long x)", "c_source": c_source,
                                              "globals": [], "callees_used": [], "notes": ""})
    return scribe.check(req, out)


# -- F2: __FILE__, __DATE__, __TIME__ and the like ---------------------------------------------------------

BUILD_DEPENDENT = {
    "file-length": "long f(long x) { return sizeof(__FILE__) > 8 ? x + 1 : 0; }\n",
    "file-absolute": "long f(long x) { return __FILE__[0] == '/' ? x + 1 : 0; }\n",
    "file-name": "long f(long x) { return sizeof(__FILE_NAME__) == 4 ? x + 1 : 0; }\n",
    "base-file": "long f(long x) { return sizeof(__BASE_FILE__) > 20 ? x + 1 : 0; }\n",
    "date": "long f(long x) { return (__DATE__[0] == 'D' && __DATE__[1] == 'e') ? x + 1 : x - 1; }\n",
    "time": "long f(long x) { return __TIME__[0] <= '2' ? x + 1 : x - 1; }\n",
    "timestamp": "long f(long x) { return sizeof(__TIMESTAMP__) == 25 ? x + 1 : 0; }\n",
    "through-macro": "#define WHERE __FILE__\nlong f(long x) { return sizeof(WHERE) > 8 ? x + 1 : 0; }\n",
    "in-directive": "#ifdef __DATE__\nlong f(long x) { return x + 1; }\n#endif\n",
    "spliced": "long f(long x) { return sizeof(__FI\\\nLE__) > 8 ? x + 1 : 0; }\n",
    "builtin": "long f(long x) { return sizeof(*__builtin_FILE()) ? x + 1 : 0; }\n",
    "builtin-name": "long f(long x) { return __builtin_FILE_NAME()[0] == 'f' ? x + 1 : 0; }\n",
    # Not a macro: `(unnamed at <full path>:1:20)` for the enum (source-holes review S1).
    "pretty-function": ("static long g(enum { A } e) { return sizeof(__PRETTY_FUNCTION__) > 60; }\n"
                        "long f(long x) { return g(0) ? x + 1 : 0; }\n"),
    "pretty-function-struct": ("static long g(__typeof__((struct { int a; } *)0) p) "
                               "{ return sizeof(__PRETTY_FUNCTION__) > 60; }\n"
                               "long f(long x) { return g(0) ? x + 1 : 0; }\n"),
    "funcsig": "long f(long x) { return sizeof(__FUNCSIG__) > 60 ? x + 1 : 0; }\n",
}
ORIG_PLUS_ONE = "long f(long x) { return x + 1; }\n"


@pytest.mark.parametrize("src", BUILD_DEPENDENT.values(), ids=BUILD_DEPENDENT)
def test_build_dependent_words_are_refused_by_scribe(src):
    assert any("depends on where or when the C is built" in p for p in scribe_problems(src)), scribe_problems(src)


@pytest.mark.parametrize("src", BUILD_DEPENDENT.values(), ids=BUILD_DEPENDENT)
def test_build_dependent_words_are_refused_by_the_build(src):
    """Again in the build (and so in `pipeline.lint`, which runs `_clean_source`), whatever scribe says."""
    with pytest.raises(build.BuildError, match="depends on where or when the C is built"):
        build._clean_source(src)
    with pytest.raises(build.BuildError, match="depends on where or when the C is built"):
        build.recompile(src, "f", X86_64, {})


@pytest.mark.parametrize("case,word", [("builtin", "__builtin_FILE"), ("pretty-function", "__PRETTY_FUNCTION__")])
def test_builtin_file_is_refused_after_preprocessing(case, word, monkeypatch):
    """The macros vanish in clang's -E output, the builtins and __PRETTY_FUNCTION__ don't: the preprocessed
    check sees them even if the raw-text check missed one."""
    real = build._build_dependent
    monkeypatch.setattr(build, "_build_dependent", lambda text, after="": real(text, after) if after else None)
    with pytest.raises(build.BuildError, match=f"after preprocessing, the C uses {word}"):
        build.emit_ir(BUILD_DEPENDENT[case], AARCH64)


@pytest.mark.parametrize("src", [
    '/* __FILE__ and __DATE__ */ long f(long x) { return x + 1; }\n',
    '// built on __DATE__ at __TIME__\nlong f(long x) { return x + 1; }\n',
    'static const char *s = "__FILE__ __TIMESTAMP__";\nlong f(long x) { return x + s[0]; }\n',
    "long my__FILE__(void);\nlong __FILE__x;\nlong f(long x) { return x + 1; }\n",   # other words
    # Fixed by the text, so allowed: the line, the counter, the include level, and the plain function name
    # (only the name, even with an unnamed type in the signature).
    "long f(long x) { return x + __LINE__ + __COUNTER__ + __INCLUDE_LEVEL__; }\n",
    "static long g(enum { A } e) { return sizeof(__func__) + sizeof(__FUNCTION__); }\n"
    "long f(long x) { return x + g(0); }\n",
])
def test_comments_strings_and_deterministic_macros_pass(src):
    assert not any("depends on where" in p for p in scribe_problems(src))
    assert build.recompile(src, "f", X86_64, {}).code


@pytest.mark.parametrize("target", list(TARGETS))
@pytest.mark.parametrize("case", ["file-length", "date", "pretty-function"])
def test_build_dependent_c_is_not_proven(target, case, tmp_path):
    """The red team's reproducer (p/macros.py) and the review's (S1, p/pretty.py): PROVEN on every route
    before the refusal. Built by the user as `clang -c f.c`, the file-length and pretty-function versions
    return 0."""
    f = run(target, ORIG_PLUS_ONE, BUILD_DEPENDENT[case], tmp_path)
    assert f.verdict == pipeline.REJECTED, (f.verdict, f.detail)
    assert "depends on where or when the C is built" in f.detail


# -- F3: the ABI facts and the code come from one compile ---------------------------------------------------
# The facts were read from a second compile of the C under the name facts.c. With F2's macros the C could be
# `double f(double)` there and `long f(long)` in the object: random testing then compared only the float
# registers, and C returning x where the original returns 3x was TESTED (500 of 500 runs agree).

SPLIT = ("typedef __typeof__(_Generic((char (*)[sizeof(__FILE_NAME__)])0, char (*)[8]: (double)0, "
         "default: (long)0)) T;\nT f(T x) { return x; }\n")


@pytest.fixture
def no_build_dependent_check(monkeypatch):
    """As if a way to see the file name got past F2's refusal."""
    monkeypatch.setattr(scribe, "BUILD_DEPENDENT_WORD", __import__("re").compile(r"(?!)"))


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
def test_facts_describe_the_built_object(arch, tmp_path, no_build_dependent_check):
    rec = build.recompile(SPLIT, "f", arch, {}, workdir=tmp_path / "w")
    facts = abi_facts.facts_of(SPLIT, "f", arch, "", "T f(T x)", workdir=tmp_path / "w" / "facts", ir=rec.ir)
    assert facts.definition.ret.cls == "int" and not facts.definition.has_float, facts.definition
    assert facts.claimed is not None and not abi_facts.mismatches(facts.claimed, facts.definition)


def test_facts_refuse_a_definition_the_prototype_compile_does_not_reproduce(tmp_path):
    """The prototype field's own compile must give the definition the object was built from."""
    rec = build.recompile("long f(long x) { return x; }\n", "f", X86_64, {}, workdir=tmp_path / "w")
    with pytest.raises(abi_facts.FactsError, match="different definition"):
        abi_facts.facts_of("double f(double x) { return x; }\n", "f", X86_64, "", "double f(double x)",
                           workdir=tmp_path / "facts", ir=rec.ir)


# A split on the full path: the prototype field's compile is <work>/facts/f.c, the object's <work>/f.c, six
# characters shorter, so exactly one of the two sees `sizeof(__FILE__) % 12 < 6` (an integer constant
# expression: no VLA type for _Generic to miss) and makes T double. Facts read from that compile instead of
# the object's IR would describe one prototype or the other without noticing the difference.
PATH_SPLIT = ("typedef __typeof__(_Generic((char (*)[sizeof(__FILE__) % 12 < 6 ? 1 : 2])0, char (*)[1]: (double)0, "
              "default: (long)0)) T;\nT f(T x) { return x; }\n")


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
def test_a_definition_that_differs_between_the_compiles_is_refused(arch, tmp_path, no_build_dependent_check):
    rec = build.recompile(PATH_SPLIT, "f", arch, {}, workdir=tmp_path / "w")
    with pytest.raises(abi_facts.FactsError, match="different definition"):
        abi_facts.facts_of(PATH_SPLIT, "f", arch, "", "T f(T x)", workdir=tmp_path / "w" / "facts", ir=rec.ir)


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
def test_definition_facts_come_from_the_objects_ir(arch, tmp_path):
    """The definition and call facts are the IR's, whatever the C text handed to facts_of says (here a
    different function, with no prototype field, so no second compile can stand in)."""
    rec = build.recompile("long g(long);\nlong f(long x) { return g(x); }\n", "f", arch, {"g": 0x50_0000},
                          workdir=tmp_path / "w", base=0x40_0000)
    facts = abi_facts.facts_of("double f(double x) { return x; }\n", "f", arch, "", None,
                               workdir=tmp_path / "facts", ir=rec.ir)
    assert facts.definition.ret.cls == "int" and not facts.definition.has_float, facts.definition
    assert [c.callee for c in facts.calls] == ["g"], facts.calls


@pytest.mark.parametrize("target", list(TARGETS))
def test_c_that_splits_on_its_path_is_rejected(target, tmp_path, no_build_dependent_check):
    f = run(target, "long f(long x) { return x * 3; }\n", PATH_SPLIT, tmp_path)
    assert f.verdict == pipeline.REJECTED, (f.verdict, f.detail)
    assert "different definition" in f.detail, f.detail


@pytest.mark.parametrize("target", list(TARGETS))
def test_c_that_tells_the_compiles_apart_is_not_tested(target, tmp_path, no_build_dependent_check):
    """The red team's reproducer (p/split.py): TESTED on both ELF routes before."""
    f = run(target, "long f(long x) { return x * 3; }\n", SPLIT, tmp_path)
    assert f.verdict == pipeline.COUNTEREXAMPLE, (f.verdict, f.detail)


# -- F4: thread-local storage -------------------------------------------------------------------------------

TLS_ORIG = "__thread long counter;\nlong f(long x) { counter += x; return counter; }\n"
THREAD_LOCAL = {
    "c11": "static _Thread_local long t;\nlong f(long x) { t += x; return t; }\n",
    "gnu": "static __thread long t;\nlong f(long x) { t += x; return t; }\n",
    "c23": "static thread_local long t;\nlong f(long x) { t += x; return t; }\n",
    "extern": "extern __thread long counter;\nlong f(long x) { counter += x; return counter; }\n",
    "macro": "#define TL _Thread_local\nstatic TL long t;\nlong f(long x) { t += x; return t; }\n",
    "model": 'static __attribute__((tls_model("local-exec"))) long t;\nlong f(long x) { t += x; return t; }\n',
}
TLS_WHY = "thread-local"


@pytest.mark.parametrize("src", THREAD_LOCAL.values(), ids=THREAD_LOCAL)
def test_thread_local_is_refused_by_scribe(src):
    assert any("thread-local storage" in p for p in scribe_problems(src)), scribe_problems(src)


@pytest.mark.parametrize("src", THREAD_LOCAL.values(), ids=THREAD_LOCAL)
def test_thread_local_is_refused_by_the_build(src):
    with pytest.raises(build.BuildError, match=TLS_WHY):
        build._clean_source(src)


@pytest.fixture
def no_thread_local_text_check(monkeypatch):
    """The IR and object checks on their own, as if a spelling got past the text checks."""
    monkeypatch.setattr(scribe, "THREAD_LOCAL_WORD", __import__("re").compile(r"(?!)"))


@pytest.mark.parametrize("abi", ["", "apple-arm64"])
@pytest.mark.parametrize("case", ["c11", "extern"])
def test_thread_local_is_refused_in_the_ir(case, abi, no_thread_local_text_check):
    with pytest.raises(build.BuildError, match="compiled C has a thread-local variable"):
        build.recompile(THREAD_LOCAL[case], "f", AARCH64, {}, abi=abi)
    with pytest.raises(build.BuildError, match="compiled C has a thread-local variable"):
        build.emit_ir(THREAD_LOCAL[case], X86_64)


def test_a_string_naming_thread_local_is_not_refused():
    src = 'static const char *s = "thread_local _Thread_local";\nlong f(long x) { return x + s[0]; }\n'
    assert not any("thread-local" in p for p in scribe_problems(src))
    assert build.recompile(src, "f", X86_64, {}).code


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
@pytest.mark.parametrize("case", ["c11", "extern"])
def test_thread_local_is_refused_in_the_object(arch, case, tmp_path):
    """The last layer: an object with a thread-local symbol, section or relocation."""
    src = tmp_path / "t.c"
    src.write_text(THREAD_LOCAL[case])
    obj = tmp_path / "t.o"
    subprocess.run([build.clang(), f"--target={arch.clang_target_elf}", *build.COMMON_CFLAGS, "-fno-pic", "-c",
                    "-o", str(obj), str(src)], check=True)
    with pytest.raises(build.BuildError, match="thread-local variable" if case == "extern" else "'.tbss'"):
        build._check_object(obj.read_bytes())


def _tls_object(arch, src_text: str, tmp_path, hide_symbols: bool = False) -> bytes:
    """An ELF object of `src_text` with its thread-local sections renamed to their plain twins (so the section
    check passes) and, with `hide_symbols`, its TLS symbols retyped as plain objects: what is left of the
    thread-local storage for the check under test to find."""
    import lief
    src = tmp_path / "t.c"
    src.write_text(src_text)
    obj = tmp_path / "t.o"
    subprocess.run([build.clang(), f"--target={arch.clang_target_elf}", *build.COMMON_CFLAGS, "-fno-pic", "-c",
                    "-o", str(obj), str(src)], check=True)
    elf = lief.ELF.parse(str(obj))
    for sec in elf.sections:
        if sec.name in (".tdata", ".tbss"):
            sec.name = {".tdata": ".data", ".tbss": ".bss"}[sec.name]
    if hide_symbols:
        for sym in elf.symbols:
            if sym.type == lief.ELF.Symbol.TYPE.TLS:
                sym.type = lief.ELF.Symbol.TYPE.OBJECT
    out = tmp_path / "t2.o"
    elf.write(str(out))
    data = out.read_bytes()
    again = lief.ELF.parse(data)
    assert not {sec.name for sec in again.sections} & {".tdata", ".tbss"}
    return data


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
def test_tls_relocations_are_refused_on_their_own(arch, tmp_path):
    """No TLS section or symbol left, only the relocations (local-exec for t, initial-exec for counter)."""
    data = _tls_object(arch, "static __thread long t;\nextern __thread long counter;\n"
                             "long f(long x) { t += x; return t + counter; }\n", tmp_path, hide_symbols=True)
    import lief
    elf = lief.ELF.parse(data)                      # kept: lief's iterators don't hold the binary alive
    assert not any(s.type == lief.ELF.Symbol.TYPE.TLS for s in elf.symbols)
    with pytest.raises(build.BuildError, match="thread-local storage relocation"):
        build._check_object(data)


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
def test_tls_symbols_are_refused_on_their_own(arch, tmp_path):
    """A thread-local variable no code uses: a TLS symbol and nothing else (no relocation)."""
    data = _tls_object(arch, "__thread long t = 3;\nlong f(long x) { return x; }\n", tmp_path)
    import lief
    elf = lief.ELF.parse(data)
    assert not any(build._TLS_RELOCATION.search(str(r.type)) for r in elf.relocations)
    with pytest.raises(build.BuildError, match="compiled object has a thread-local variable"):
        build._check_object(data)


def test_tls_relocation_names():
    """Every TLS relocation type lief names on x86-64 and arm64 matches, and the ordinary ones don't."""
    import lief
    names = [n for n in dir(lief.ELF.Relocation.TYPE) if n.startswith(("X86_64_", "AARCH64_"))]
    tls = [n for n in names if any(k in n for k in ("TLS", "TPOFF", "TPREL", "DTPMOD", "DTPOFF"))]
    assert {"X86_64_TPOFF32", "X86_64_GOTTPOFF", "X86_64_TLSGD", "X86_64_TLSLD", "X86_64_DTPOFF32",
            "X86_64_GOTPC32_TLSDESC", "AARCH64_TLSLE_ADD_TPREL_HI12", "AARCH64_TLSIE_ADR_GOTTPREL_PAGE21",
            "AARCH64_TLSDESC_CALL", "AARCH64_TLSGD_ADR_PAGE21"} <= set(tls)
    assert all(build._TLS_RELOCATION.search(n) for n in tls)
    for plain in ("X86_64_PC32", "X86_64_PLT32", "X86_64_32S", "X86_64_64", "AARCH64_CALL26", "AARCH64_JUMP26",
                  "AARCH64_ADR_PREL_PG_HI21", "AARCH64_ADD_ABS_LO12_NC", "AARCH64_LDST64_ABS_LO12_NC"):
        assert plain in names and not build._TLS_RELOCATION.search(plain), plain


@pytest.mark.parametrize("target", list(TARGETS))
def test_private_thread_local_is_not_proven(target, tmp_path):
    """The red team's reproducer (p/tlsrun.py): PROVEN on both ELF routes before (the Apple route gave a
    counterexample: its TLS goes through a __tlv_get_addr call)."""
    f = run(target, TLS_ORIG, THREAD_LOCAL["c11"], tmp_path)
    assert f.verdict == pipeline.REJECTED, (f.verdict, f.detail)
    assert "thread-local storage" in f.detail
