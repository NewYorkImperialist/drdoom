"""noreturn.py: which functions never return, decided soundly (only when certain), with the evidence."""

from __future__ import annotations

import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build, noreturn
from drdoom.arch import AARCH64, X86_64
from tests.helpers import original

# Imports: abort declared noreturn (so the compiler leaves nothing after the call, as with real headers);
# exit and puts declared plainly, so the compiler keeps the code after `exit` and only the analysis's list of
# library functions knows that exit never returns.
IMPORTS = r"""
extern _Noreturn void abort(void);
extern void exit(int);
extern int puts(const char *);
int g;
void (*hook)(void);
#define NI __attribute__((noinline))

NI void fail(int x) { g = x; abort(); }                              /* ends in abort */
NI void die(const char *m) { for (;;) { puts(m); exit(1); } }        /* loops calling a noreturn import */
NI void spin(void) { for (;;) { if (puts("x") < 0) exit(2); } }      /* loops forever or exits */
NI void maybe(int c) { if (c) abort(); g = 1; }                      /* returns when c == 0 */
NI int check(int x) { if (x < 0) fail(x); return x * 2; }            /* calls a noreturn local, else returns */
NI void via_hook(void) { g = 2; hook(); }                            /* tail call through a pointer */
NI void ping(int n);
NI void pong(int n) { g = n; ping(n + 1); }                          /* mutual recursion, no way out */
NI void ping(int n) { if (n > 1000) abort(); pong(n + 1); }
NI void odd(int n);
NI void even(int n) { if (n == 0) return; odd(n - 1); }              /* mutual recursion that returns */
NI void odd(int n) { if (n == 0) abort(); even(n - 1); }
NI void trap(int x) { g = x; __builtin_trap(); }
NI void debugtrap(int x) { g = x; __builtin_debugtrap(); }          /* a debugger continues past it */
extern _Noreturn void pthread_exit(void *);
NI void thrower(void *e) { pthread_exit(e); }           /* leaves by unwinding (glibc's forced unwind) */
NI void wraps(void *e) { g = 3; thrower(e); }
"""

EXPECTED = {"fail": True, "die": True, "spin": True, "maybe": False, "check": False, "via_hook": False,
            "ping": True, "pong": True, "even": False, "odd": False, "trap": True, "debugtrap": False,
            "thrower": True, "wraps": True}

SHARED = {"x86_64-elf-shared": X86_64, "aarch64-elf-shared": AARCH64}


def _shared_elf(c_source: str, arch, extra: tuple[str, ...] = ("-fvisibility=hidden",)) -> binfmt.Image:
    """A shared ELF object: its libc calls go through PLT stubs bound by the dynamic loader (imports). With
    hidden visibility the object's own calls are direct (not interposable)."""
    work = Path(tempfile.mkdtemp(prefix="drdoom-noret-"))
    src, obj, out = work / "lib.c", work / "lib.o", work / "lib.so"
    src.write_text(c_source)
    build._run([build.clang(), f"--target={arch.clang_target_elf}", *build.COMMON_CFLAGS, "-fPIC", *extra,
                *arch.extra_cflags, "-c", "-o", str(obj), str(src)], "compile (shared ELF)", workdir=work,
               read=(src,))
    build._run([build.tool("ld.lld"), "-shared", "-z", "now", "-o", str(out), str(obj)], "link (shared ELF)",
               workdir=work)
    return binfmt.load(out)


def _build(c_source: str, target: str) -> binfmt.Image:
    if target in SHARED:
        return _shared_elf(c_source, SHARED[target])
    return original(c_source, target)


@pytest.fixture(scope="module", params=["aarch64-macho", "x86_64-elf-shared", "aarch64-elf-shared"])
def lib(request):
    image = _build(IMPORTS, request.param)
    return image, noreturn.analyze(image)


def _addr(image, name):
    return image.functions[name].addr


@pytest.mark.parametrize("name", sorted(EXPECTED))
def test_decisions(lib, name):
    image, a = lib
    d = a.decision(_addr(image, name))
    assert d is not None and d.kind == "code"
    assert d.never_returns is EXPECTED[name], d.reason


def test_import_by_name_with_citation(lib):
    image, a = lib
    d = a.decision("abort")
    assert d.never_returns and d.kind == "import"
    assert "__noreturn__" in d.reason and "<stdlib.h>" in d.reason
    puts = a.decision("puts")
    assert puts is not None and not puts.never_returns


def test_abort_at_the_end(lib):
    image, a = lib
    fail = _addr(image, "fail")
    d = a.decision(fail)
    assert [e.kind for e in d.ends] in (["call"], ["tailcall"])
    # The chain a certificate records: fail -> the abort stub -> the import and its header attribute.
    why = a.why(fail)
    assert why[0].startswith("fail (")
    assert any("stub for abort" in w for w in why)
    assert "declared noreturn" in why[-1] and why[-1].startswith("abort is imported")
    assert a.noreturn_callee_names(fail) == ["abort"]


def test_assumed_splits_code_from_library_names(lib):
    """What a certificate lists for paths that end at fail, die and trap: the code judged by its instructions
    (A12 lines: fail, die, trap and the stubs) and, by name alone, the library functions abort and exit (one A18
    line each, sorted), each once."""
    image, a = lib
    ends = noreturn.PathEnds(image, a)
    code, library = ends.assumed({_addr(image, n) for n in ("fail", "die", "trap")})
    assert [name for name, _ in library] == ["abort", "exit"], library
    assert all(why.startswith(f"{name} is imported") and "declared noreturn" in why for name, why in library)
    assert not any(" is imported" in why for why in code), code
    assert any(why.startswith("fail (") for why in code) and any(why.startswith("die (") for why in code), code
    assert any("trap instruction" in why for why in code), code
    assert len(code) == len(set(code))
    assert ends.assumed({_addr(image, "trap")}) == ([a.why(_addr(image, "trap"))[0]], [])
    # The same reasons as the chain a certificate recorded before (why), split in two.
    both = {w for n in ("fail", "die", "trap") for w in a.why(_addr(image, n))}
    assert both == set(code) | {why for _, why in library}


def test_loop_ending_in_exit(lib):
    image, a = lib
    d = a.decision(_addr(image, "die"))
    assert any("exit" in e.what for e in d.ends)
    assert a.noreturn_callee_names(_addr(image, "die")) == ["exit"]


def test_returning_path_is_the_evidence(lib):
    image, a = lib
    d = a.decision(_addr(image, "maybe"))
    assert "return instruction" in d.blockers[0]
    # The abort call inside it still ends that path (what the prover uses at the call site).
    assert [c.name for c in a.noreturn_calls(_addr(image, "maybe"))] and \
        all("abort" in c.name for c in a.noreturn_calls(_addr(image, "maybe")))


def test_call_to_noreturn_local(lib):
    image, a = lib
    calls = a.noreturn_calls(_addr(image, "check"))
    assert len(calls) == 1 and calls[0].callee == _addr(image, "fail") and not calls[0].tail
    assert a.noreturn_callee_names(_addr(image, "check")) == ["fail"]


def test_indirect_jump_may_return(lib):
    image, a = lib
    d = a.decision(_addr(image, "via_hook"))
    assert any("indirect jump" in b for b in d.blockers), d.blockers


def test_mutual_recursion(lib):
    image, a = lib
    ping, pong = a.decision(_addr(image, "ping")), a.decision(_addr(image, "pong"))
    assert _addr(image, "pong") in ping.relies_on or _addr(image, "ping") in pong.relies_on
    odd = a.decision(_addr(image, "odd"))
    assert "may return" in odd.reason


def test_trap(lib):
    image, a = lib
    d = a.decision(_addr(image, "trap"))
    assert [e.kind for e in d.ends] == ["trap"]
    assert d.ends[0].what.startswith(("ud2", "brk"))


def test_never_returns_on_call_targets(lib):
    """The prover asks by call target: the stub address the code calls."""
    image, a = lib
    d = a.decision(_addr(image, "fail"))
    target = d.ends[0].callee
    assert isinstance(target, int) and a.never_returns(target)
    assert not a.never_returns(_addr(image, "maybe"))
    assert not a.never_returns(0x7)            # not code


def test_unwinding_ends_are_marked(lib):
    """abort ends the program; pthread_exit (like a C++ throw) may leave by unwinding through the caller's
    frame (the prover refuses those ends for now), and so does a function that ends in one."""
    image, a = lib
    assert not a.decision(_addr(image, "fail")).unwinds
    assert a.decision(_addr(image, "thrower")).never_returns and a.decision(_addr(image, "thrower")).unwinds
    assert a.decision(_addr(image, "wraps")).unwinds
    assert a.decision("pthread_exit").unwinds and not a.decision("abort").unwinds
    assert noreturn.KNOWN["__cxa_throw"].unwinds and noreturn.KNOWN["_Unwind_Resume"].unwinds


def test_import_of_stub(lib):
    image, a = lib
    stub = a.decision(_addr(image, "fail")).ends[0].callee
    assert a.import_of(stub) == "abort"
    assert a.import_of(_addr(image, "fail")) == ""


# --------------------------------------------------------------------------- local definitions, by their code

def test_local_abort_that_returns_is_not_trusted_by_name():
    """A test harness (or the survey's) may define stub libc functions that return. Their code decides."""
    image = original("int g;\nvoid abort(void) { g = 7; }\n"
                     "__attribute__((noinline)) void fail(int x) { g = x; abort(); }\n", "x86_64-elf")
    a = noreturn.analyze(image)
    for name in ("abort", "fail"):
        d = a.decision(_addr(image, name))
        assert d.kind == "code" and not d.never_returns, d.reason


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf", "aarch64-macho"])
def test_local_abort_that_traps(target):
    image = original("int g;\n__attribute__((noinline)) _Noreturn void abort(void) { __builtin_trap(); }\n"
                     "__attribute__((noinline)) void fail(int x) { g = x; abort(); }\n"
                     "__attribute__((noinline)) int check(int x) { if (x < 0) fail(x); return x + 1; }\n", target)
    a = noreturn.analyze(image)
    assert a.never_returns(_addr(image, "abort"))
    assert a.never_returns(_addr(image, "fail"))
    assert not a.never_returns(_addr(image, "check"))
    assert [c.name for c in a.noreturn_calls(_addr(image, "check"))] == [f"fail ({_addr(image, 'fail'):#x})"]
    assert "trap instruction" in a.why(_addr(image, "fail"))[-1]


def test_mutual_recursion_static_elf():
    image = original("int g;\n#define NI __attribute__((noinline))\nNI void ping(int n);\n"
                     "NI void pong(int n) { g = n; ping(n + 1); }\nNI void ping(int n) { g = -n; pong(n * 3); }\n",
                     "x86_64-elf")
    a = noreturn.analyze(image)
    assert a.never_returns(_addr(image, "ping")) and a.never_returns(_addr(image, "pong"))


def test_interposable_call_may_return():
    """In a shared ELF object, a call to an exported function goes through a PLT slot that another library's
    definition can take over: whatever the local code does, the call may return."""
    image = _shared_elf(IMPORTS, X86_64, extra=())
    a = noreturn.analyze(image)
    assert a.never_returns(_addr(image, "fail"))          # its own code ends in abort
    check = a.decision(_addr(image, "check"))
    assert not check.never_returns and a.noreturn_calls(_addr(image, "check")) == []


# --------------------------------------------------------------------------- the recovered C's declarations

def test_declared_noreturn():
    c = ("extern _Noreturn void a(int);\nvoid b(void) __attribute__((__noreturn__));\n"
         "[[noreturn]] void c(void);\n__attribute__((noreturn)) void d(const char *, ...);\n"
         "extern void e(int) __dead2;\nvoid f(void); /* noreturn in a comment */\nint g(int x) { return x; }\n")
    assert noreturn.declared_noreturn(c) == {"a", "b", "c", "d", "e"}


def test_check_declarations(lib):
    image, a = lib
    pinned = {n: _addr(image, n) for n in ("fail", "maybe")}
    c = "extern _Noreturn void fail(int);\nextern _Noreturn void maybe(int);\nint f(int x) { fail(x); }\n"
    problems = noreturn.check_declarations(c, a, pinned)
    assert len(problems) == 1 and "maybe" in problems[0] and "return instruction" in problems[0]


def test_known_list_cites_a_source():
    for k in noreturn.KNOWN.values():
        assert k.glibc or k.apple or k.runtime, k.name
        assert "noreturn" in k.citation() or "never" in k.citation() or "abort" in k.citation().lower() \
            or "uw_install_context" in k.citation(), k.name


# --------------------------------------------------------------------------- hand-made x86-64 code

def _image(code: bytes, funcs: dict[str, tuple[int, int]]) -> binfmt.Image:
    """Code at 0x1000 with the given functions (name -> (offset, size)); no file, so no import slots."""
    return binfmt.Image(Path("/nonexistent/handmade"), X86_64, [binfmt.Segment(0x1000, code, False, True)], [],
                        {n: binfmt.Function(n, 0x1000 + o, s) for n, (o, s) in funcs.items()})


@pytest.mark.parametrize("code, want, evidence", [
    (b"\xf4", True, "trap instruction `hlt`"),
    (b"\x0f\x0b", True, "trap instruction `ud2`"),
    (b"\xcc", False, "return instruction"),                      # int3: a debugger resumes after it
    (b"\xff\xe0", False, "indirect jump at 0x1000 (target unknown)"),
    (b"\x06", False, "cannot decode"),
    (b"\xe9" + (0x900000 - 0x1005).to_bytes(4, "little"), False, "not code in this binary"),
    (b"\xeb\xfe", True, "loops"),                                # jmp $: an endless loop never returns
    (b"\x90", False, "runs past the end"),
])
def test_single_instructions(code, want, evidence):
    a = noreturn.analyze(_image(code, {"f": (0, len(code))}))
    d = a.decision(0x1000)
    assert d.never_returns is want and evidence in d.reason, d.reason


def test_call_that_returns_then_runs_off_the_end():
    """The survey's case: a call at the very end to a callee that does return (a stub). The code after the
    call is the next function: may return."""
    # f: call g ; (the next function, here int3 padding) ... g: ret. (A call to the very next instruction
    # would be SLEIGH's push-and-jump idiom instead of a call.)
    code = b"\xe8\x0b\x00\x00\x00" + b"\xcc" * 11 + b"\xc3"
    a = noreturn.analyze(_image(code, {"f": (0, 5), "g": (0x10, 1)}))
    d = a.decision(0x1000)
    assert not d.never_returns and "runs past the end of f" in d.reason, d.reason
    assert not a.never_returns(0x1010)


def test_jump_into_another_function():
    """A jump to code inside another function (a shared error tail) is judged from that address."""
    code = b"\xe9\x01\x00\x00\x00" + b"\xc3" + b"\x0f\x0b"          # f: jmp g+1 ; g: ret ; ud2
    a = noreturn.analyze(_image(code, {"f": (0, 5), "g": (5, 3)}))
    assert a.never_returns(0x1000)
    assert not a.never_returns(0x1005)
    assert a.decision(0x1006).name == "g+0x1"


def test_functions_from_bodies():
    class F:
        def __init__(self, name, body):
            self.name, self.body = name, body
    fs = noreturn.functions_from_bodies({0x1004: F("f", [(0x1000, 0x1002), (0x1004, 0x1010)]),
                                         0x2000: F("g", [])})
    assert [(f.name, f.addr, f.size) for f in fs] == [("f", 0x1004, 12)]
