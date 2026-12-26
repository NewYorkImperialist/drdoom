"""Paths that end in a call that never returns (spike/noreturn-jumps/DESIGN.md).

Originals are dynamically linked ELF executables, so abort and exit are imports bound by name; `die` and
friends are the program's own code, judged by their instructions. The wrong pairs must never be PROVEN.
"""

from __future__ import annotations

import re
import functools
import shutil
import subprocess
import tempfile
from pathlib import Path

import lief
import pytest

from drdoom import binfmt, build, contract, equiv, noreturn, verify
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Signature

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

ARCHES = {"x86_64-elf": X86_64, "aarch64-elf": AARCH64}
# GCC drivers to try per arch, cross compilers first. Plain `gcc` is often clang (macOS) or targets the host's
# arch, so each candidate is probed by _gcc rather than trusted by name.
GCC_CANDIDATES = {"x86_64": ("x86_64-linux-gnu-gcc", "x86_64-elf-gcc", "x86_64-pc-linux-gnu-gcc", "gcc"),
                  "aarch64": ("aarch64-linux-gnu-gcc", "aarch64-elf-gcc", "aarch64-none-elf-gcc", "gcc")}
ELF_MACHINE = {"x86_64": 62, "aarch64": 183}  # e_machine: EM_X86_64, EM_AARCH64


@functools.cache
def _gcc(arch_name: str) -> str | None:
    """A real GCC that compiles to a 64-bit little-endian ELF object for this arch, or None.

    A candidate counts only if `--version` does not mention clang and a trial compile yields an ELF of the
    right machine; cached, so the probe runs once per arch per session.
    """
    for name in GCC_CANDIDATES[arch_name]:
        path = shutil.which(name)
        if not path:
            continue
        try:
            version = subprocess.run([path, "--version"], capture_output=True, text=True, timeout=30).stdout
            if "clang" in version.lower():
                continue
            with tempfile.TemporaryDirectory(prefix="drdoom-gcc-probe-") as d:
                src, obj = Path(d) / "probe.c", Path(d) / "probe.o"
                src.write_text("int probe(int x) { return x + 1; }\n")
                if subprocess.run([path, "-c", "-o", str(obj), str(src)], capture_output=True, timeout=60).returncode:
                    continue
                head = obj.read_bytes()[:20]
        except (OSError, subprocess.SubprocessError):
            continue
        # ELF magic, ELFCLASS64, ELFDATA2LSB, then e_machine (little-endian u16 at offset 18).
        if (len(head) == 20 and head[:6] == b"\x7fELF\x02\x01"
                and int.from_bytes(head[18:20], "little") == ELF_MACHINE[arch_name]):
            return path
    return None

LIB = r"""
void abort(void) { __builtin_trap(); }
void exit(int c) { __builtin_trap(); }
void pthread_exit(void *p) { __builtin_trap(); }
int setjmp(long *b) { return 0; }
void longjmp(long *b, int v) { __builtin_trap(); }
void log_msg(const char *m) {}
void __stack_chk_fail(void) { __builtin_trap(); }
void errx(int s, const char *f, ...) { __builtin_trap(); }
unsigned long __stack_chk_guard = 0x1234567890ab00UL;
void note(const char *m) {}
int observe(int x) { return x; }
"""

PROJ = r"""
extern _Noreturn void abort(void);
extern _Noreturn void exit(int);
extern void log_msg(const char *);
int err_code;
_Noreturn void die(const char *m) { log_msg(m); exit(1); }
void check(int x) { if (x > 5) abort(); }              /* returns for x <= 5 */
const char s_a[] = "a";
const char s_b[] = "b";
"""

DECLS = r"""
extern _Noreturn void abort(void);
extern _Noreturn void exit(int);
extern _Noreturn void pthread_exit(void *);
extern int setjmp(long *);
extern _Noreturn void longjmp(long *, int);
extern void log_msg(const char *);
extern int observe(int);
extern __attribute__((cold)) void note(const char *);
extern _Noreturn void die(const char *);
extern void check(int);
extern int err_code;
extern const char s_a[], s_b[];
"""

# The recovered C's declarations: build refuses attributes in recovered C (build._check_attributes), and the
# cold attribute only moves the original's code.
REC_DECLS = DECLS.replace("__attribute__((cold)) ", "")

CALLEES = {"abort": (0, []), "exit": (0, [4]), "pthread_exit": (0, [8]), "setjmp": (4, [8]),
           "longjmp": (0, [8, 4]), "log_msg": (0, [8]), "observe": (4, [4]), "die": (0, [8]), "check": (0, [4]), "note": (0, [8])}


def _cc(compiler, arch, src: Path, obj: Path, extra=()):
    flags = [*build.COMMON_CFLAGS, "-fno-pic", "-w", *arch.extra_cflags, *extra]
    cmd = [build.clang(), f"--target={arch.clang_target_elf}"] if compiler == "clang" else [_gcc(arch.name)]
    build._run([*cmd, *flags, "-c", "-o", str(obj), str(src)], "compile", workdir=obj.parent, read=(src,))


def _build(fn: str, target: str, compiler: str = "clang", suffix: str = ".c", extra=()) -> binfmt.Image:
    arch = ARCHES[target]
    work = Path(tempfile.mkdtemp(prefix="drdoom-nrj-"))
    (work / "lib.c").write_text(LIB)
    (work / "proj.c").write_text(PROJ)
    (work / f"fn{suffix}").write_text(DECLS + fn if suffix == ".c" else fn)
    _cc("clang", arch, work / "lib.c", work / "lib.o", ("-fPIC",))
    build._run([build.tool("ld.lld"), "-shared", "-o", str(work / "libstub.so"), str(work / "lib.o")], "link",
               workdir=work)
    _cc("clang", arch, work / "proj.c", work / "proj.o")
    if compiler == "clang":
        _cc("clang", arch, work / f"fn{suffix}", work / "fn.o", extra)
    else:
        subprocess.run([_gcc(arch.name), *build.COMMON_CFLAGS, "-fno-pie", "-w", "-c", "-o", str(work / "fn.o"),
                        str(work / "fn.c")], check=True)
    build._run([build.tool("ld.lld"), "--no-pie", "--entry=0", "--dynamic-linker=/lib/ld.so", "-z", "now", "-o",
                str(work / "orig.elf"), str(work / "fn.o"), str(work / "proj.o"), str(work / "libstub.so")], "link",
               workdir=work)
    return binfmt.load(work / "orig.elf")


def _addresses(image: binfmt.Image) -> dict[str, int]:
    plt = lief.parse(str(image.path)).get_section(".plt")
    a = noreturn.Analysis(image, image.functions.values())
    out = dict(image.symbols)
    for addr in range(plt.virtual_address, plt.virtual_address + plt.size, 16):
        if a.import_of(addr):
            out[a.import_of(addr)] = addr
    return out


def _pair(image: binfmt.Image, recovered: str, sig: Signature, func: str = "f") -> verify.Pair:
    at = _addresses(image)
    src = REC_DECLS + recovered
    pinned = {n: a for n, a in at.items() if n != func and re.fullmatch(r"\w+", n) and re.search(rf"\b{n}\b", src)}
    rec = build.recompile(src, func, image.arch, pinned, base=build.recompile_base(image),
                          abi=contract.abi_of(image))
    callees = {at[n]: Signature(r, list(a)) for n, (r, a) in CALLEES.items() if n in at}
    entry, code = image.function_bytes(func)
    return verify.Pair(image, entry, code, rec, sig, callees, func)


INT1 = Signature(4, [4])
VOID1 = Signature(0, [4])

# name -> (signature, original, [wrong recovered C])
CASES = {
    "abort": (INT1, "int f(int x) { if (x < 0) abort(); return x * 3; }", {
        "other inputs": "int f(int x) { if (x <= 0) abort(); return x * 3; }",
        "missing": "int f(int x) { return x * 3; }",
        "returns instead": "int f(int x) { if (x < 0) return 0; return x * 3; }",
        "other callee": "int f(int x) { if (x < 0) exit(1); return x * 3; }",
        "aborts more": "int f(int x) { if (x < 0 || x == 77) abort(); return x * 3; }",
        "extra call": "int f(int x) { if (x < 0) { log_msg(s_a); abort(); } return x * 3; }",
    }),
    "exit": (INT1, "int f(int x) { if (x == 9) exit(2); return x + 1; }", {
        "other argument": "int f(int x) { if (x == 9) exit(3); return x + 1; }",
    }),
    "die": (INT1, "int f(int x) { if (x > 10) die(s_a); return x + 1; }", {
        "other argument": "int f(int x) { if (x > 10) die(s_b); return x + 1; }",
        "missing": "int f(int x) { return x + 1; }",
    }),
    "memory": (INT1, "int f(int n) { if (n > 16) { err_code = 7; abort(); } return n + 1; }", {
        "other value": "int f(int n) { if (n > 16) { err_code = 8; abort(); } return n + 1; }",
        "no store": "int f(int n) { if (n > 16) abort(); return n + 1; }",
        "store on the other path too": "int f(int n) { err_code = 7; if (n > 16) abort(); return n + 1; }",
    }),
    "frame": (VOID1, "void f(int c) { char m[4]; m[0] = (char)c; m[1] = 0; die(m); }", {
        "other bytes": "void f(int c) { char m[4]; m[0] = (char)(c + 1); m[1] = 0; die(m); }",
    }),
    "tail": (VOID1, "void f(int x) { if (x < 0) die(s_a); else err_code = x; }", {
        "other argument": "void f(int x) { if (x < 0) die(s_b); else err_code = x; }",
    }),
    "loop": (Signature(4, [8]),
             "int f(const int *a) { int s = 0; for (int i = 0; i < 3; i++) { if (a[i] < 0) abort(); s += a[i]; }"
             " return s; }", {
        "one check short": "int f(const int *a) { int s = 0; for (int i = 0; i < 3; i++) "
                           "{ if (i < 2 && a[i] < 0) abort(); s += a[i]; } return s; }",
    }),
    # `check` returns for small x: nothing may treat it as never returning.
    "returning callee": (INT1, "int f(int x) { check(x); return x + 1; }", {
        "wrong code after it": "int f(int x) { check(x); return x + 2; }",
        "declared noreturn": "extern _Noreturn void check(int);\nint f(int x) { check(x); __builtin_unreachable(); }",
    }),
}


@pytest.fixture(scope="module", params=list(ARCHES))
def target(request):
    return request.param


@pytest.mark.parametrize("case", list(CASES))
def test_same_code_is_proven(target, case):
    sig, orig, _ = CASES[case]
    pair = _pair(_build(orig, target), orig, sig)
    res = pair.prove()
    assert res.verdict == equiv.PROVEN, res.reason
    rep = pair.fuzz(60)
    assert rep.ok, rep.failure


@pytest.mark.parametrize("case,wrong", [(c, w) for c, v in CASES.items() for w in v[2]])
def test_wrong_code_is_not_proven(target, case, wrong):
    sig, orig, bad = CASES[case]
    res = _pair(_build(orig, target), bad[wrong], sig).prove()
    assert res.verdict not in (equiv.PROVEN, equiv.BOUNDED), (res.verdict, res.reason)


def test_counterexample_replays_and_certificate_says_why(target):
    sig, orig, bad = CASES["abort"]
    image = _build(orig, target)
    pair = _pair(image, bad["returns instead"], sig)
    res = pair.prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, res.reason
    assert any("never returns" in d for d in pair.replay(res.counterexample))
    good = _pair(image, orig, sig).prove()
    assert good.noreturn_facts and "abort is imported" in " ".join(good.noreturn_facts)
    assert "; never returns (A12):" in good.smt2           # the PLT stub, judged by its instructions
    # abort itself, by its name alone (A18): one line, and no A12 line for it; no label.
    head = [ln for ln in good.smt2.split("\n") if ln.startswith(";")]
    assert [ln for ln in head if ln.startswith("; never returns (A18): ")] == \
        [ln for ln in head if ln.startswith("; never returns (A18): abort: abort is imported")], head
    assert len([ln for ln in head if ln.startswith("; never returns (A18): ")]) == 1, head
    assert not any(ln.startswith("; never returns (A12): abort is imported") for ln in head), head
    assert good.noreturn_library == ["abort"] and not good.relaxed
    assert any(x.startswith("A18. ") for x in good.assumptions) and not good.tail_assumed


def test_certificate_names_the_library_function_behind_local_code(target):
    """A path that ends at the program's own die (judged by its instructions, A12) rests on exit never returning
    (by name, A18): both are in the header. A function with no such path has no A18 line."""
    sig, orig, _ = CASES["die"]
    res = _pair(_build(orig, target), orig, sig).prove()
    assert res.verdict == equiv.PROVEN, res.reason
    assert res.noreturn_library == ["exit"]
    # die is code in the binary reached by a call that never returns: checked as a jump target is (red team
    # residuals F1). It keeps its caller's RAX (x86-64 `push rax`) or x29/x30 (arm64) in its frame, where log_msg
    # could see it, so the check is not exact: A17, labelled, naming die as reached by a call.
    assert res.relaxed in ([], [equiv.tail_entry_label(res.tail_assumed)]), res.relaxed
    assert all(ln.startswith("die at 0x") and equiv.A17_CALLED in ln for ln in res.tail_assumed), res.tail_assumed
    assert any(ln.startswith("; never returns (A12): die (") for ln in res.smt2.split("\n")), res.smt2[:2000]
    assert "\n; never returns (A18): exit: exit is imported" in res.smt2
    sig, orig, _ = CASES["returning callee"]
    plain = _pair(_build(orig, target), orig, sig).prove()
    assert plain.verdict == equiv.PROVEN and plain.noreturn_library == [] and "(A18)" not in plain.smt2


def test_stack_protector_is_not_a_counterexample(target):
    """A callee that can write the frame can overwrite the guard, which recompiled C doesn't have."""
    src = "int f(int c) { char m[16]; m[0] = (char)c; m[1] = 0; log_msg(m); return 0; }"
    work = _build(src, target, extra=("-fstack-protector-strong",))
    res = _pair(work, src, INT1).prove()
    assert res.verdict == equiv.UNSUPPORTED and "stack" in res.reason, (res.verdict, res.reason)


def test_recovered_c_need_not_declare_noreturn(target):
    """clang then emits a return after the call; no path reaches it."""
    sig, orig, _ = CASES["exit"]
    plain = "extern void exit(int);\nint f(int x) { if (x == 9) exit(2); return x + 1; }"
    image = _build(orig, target)
    at = _addresses(image)
    rec = build.recompile(plain, "f", image.arch, {"exit": at["exit"]}, base=build.recompile_base(image),
                          abi=contract.abi_of(image))
    entry, code = image.function_bytes("f")
    res = verify.Pair(image, entry, code, rec, sig, {at["exit"]: Signature(0, [4])}).prove()
    assert res.verdict == equiv.PROVEN, res.reason


@pytest.mark.parametrize("src,why", [
    ("long b[64]; int f(int x) { if (setjmp(b)) return 1; if (x) longjmp(b, 1); return 0; }", "returns twice"),
    ("void f(int x) { if (x) pthread_exit(0); err_code = 1; }", "unwinding"),
])
def test_refused(target, src, why):
    res = _pair(_build(src, target), src, VOID1).prove()
    assert res.verdict == equiv.UNSUPPORTED and why in res.reason, (res.verdict, res.reason)


def test_call_to_a_cold_part_is_refused(target):
    src = ('extern void part(void) __asm__("g.cold");\n'
           '__attribute__((noinline)) void part(void) { abort(); }\n'
           "void f(int x) { if (x) part(); err_code = x; }")
    image = _build(src, target)
    entry, code = image.function_bytes("f")
    rec = build.recompile(REC_DECLS + "void f(int x) { err_code = x; }", "f", image.arch,
                          {"err_code": image.symbols["err_code"]}, base=build.recompile_base(image),
                          abi=contract.abi_of(image))
    res = verify.Pair(image, entry, code, rec, VOID1, {}).prove()
    assert res.verdict == equiv.UNSUPPORTED and "cold part" in res.reason, (res.verdict, res.reason)


# A function with a split-off cold part, written out: the part reads a register only the parent sets (r8d /
# w9), so it is no function of its arguments.
SPLIT = {
    "x86_64-elf": """
.text
.globl f
.type f,@function
f:  movl $5, %r8d
    testl %edi, %edi
    js {part}
    leal 1(%rdi), %eax
    retq
.size f, .-f
{symbol}
{part}:
    movl %r8d, err_code(%rip)
    callq abort@PLT
{size}
""",
    "aarch64-elf": """
.text
.globl f
.type f,%function
f:  mov w9, #5
    tbnz w0, #31, {part}
    add w0, w0, #1
    ret
.size f, .-f
{symbol}
{part}:
    adrp x8, err_code
    str w9, [x8, :lo12:err_code]
    bl abort
{size}
""",
}


def _split_asm(target: str, part: str, symbol: bool) -> str:
    kind = "%function" if target == "aarch64-elf" else "@function"
    return SPLIT[target].format(part=part, symbol=f".type {part},{kind}" if symbol else "",
                                size=f".size {part}, .-{part}" if symbol else "")


def test_own_cold_part_is_executed(target):
    image = _build(_split_asm(target, "f.cold", True), target, suffix=".s")
    good = "int f(int x) { if (x < 0) { err_code = 5; abort(); } return x + 1; }"
    pair = _pair(image, good, INT1)
    assert pair.parts
    res = pair.prove()
    assert res.verdict == equiv.PROVEN, res.reason
    assert pair.fuzz(60).ok
    res = _pair(image, good.replace("= 5", "= 6"), INT1).prove()
    assert res.verdict == equiv.COUNTEREXAMPLE, (res.verdict, res.reason)


def test_jump_to_an_unnamed_noreturn_fragment_is_refused(target):
    """No symbol says where the jump lands: it may be a cold part of this function, not a tail call."""
    image = _build(_split_asm(target, ".Lfragment", False), target, suffix=".s")
    res = _pair(image, "int f(int x) { if (x < 0) abort(); return x + 1; }", INT1).prove()
    assert res.verdict == equiv.UNSUPPORTED and "not known to be a function" in res.reason, (res.verdict, res.reason)


def test_runs_reaching_an_unnamed_noreturn_fragment_rule_out_tested(target):
    """Random testing after the refusal above (review F3): the runs stop at the fragment in both versions, as at
    a call that never returns, so recovered C calling it agreed on every run, though the fragment stores a
    register only the original sets. Those runs say nothing now, and rule out TESTED."""
    from drdoom import replay
    # The fragment stores a register no call passes (x86: r10d for SPLIT's r8d), so the calls compare equal.
    image = _build(_split_asm(target, ".Lfragment", False).replace("%r8d", "%r10d"), target, suffix=".s")
    entry, code = image.function_bytes("f")
    rec = build.recompile(REC_DECLS + "extern void FRAG(void);\nint f(int x) { if (x < 0) FRAG(); return x + 1; }",
                          "f", image.arch, {"FRAG": entry + len(code)}, base=build.recompile_base(image),
                          abi=contract.abi_of(image))
    pair = verify.Pair(image, entry, code, rec, INT1, {}, "f")
    assert pair.prove().verdict == equiv.UNSUPPORTED
    rep = pair.fuzz(100)
    assert rep.ok, rep.failure
    assert rep.inconclusive.get(replay.LIMIT_REFUSED, 0) > 0 and rep.refused and not rep.enough, rep.to_dict()


def test_runs_reaching_an_unwinding_callee_rule_out_tested(target):
    """pthread_exit unwinds through f, which the prover refuses; random testing stopped there and agreed."""
    from drdoom import replay
    src = "void f(int x) { if (x) pthread_exit(0); err_code = 1; }"
    pair = _pair(_build(src, target), src, VOID1)
    rep = pair.fuzz(60)
    assert rep.ok, rep.failure
    assert rep.inconclusive.get(replay.LIMIT_REFUSED, 0) > 0 and not rep.enough, rep.to_dict()


def test_runs_reaching_setjmp_rule_out_tested(target):
    """Review R2: random testing models setjmp as a callee that returns once and no callee ever longjmps, so C
    that differs only after a longjmp agreed on every run. If observe longjmps to b, the original returns x
    (longjmp restores the callee-saved register holding it), the recovered C x + 1 (from its volatile slot)."""
    from drdoom import replay
    orig = "long b[64]; int f(int x) { if (setjmp(b)) return x; x = x + 1; observe(x); return x; }"
    rec = "long b[64]; int f(int x) { volatile int v = x; if (setjmp(b)) return v; v = v + 1; observe(v); return v; }"
    pair = _pair(_build(orig, target), rec, INT1)
    res = pair.prove()
    assert res.verdict == equiv.UNSUPPORTED and "returns twice" in res.reason, (res.verdict, res.reason)
    rep = pair.fuzz(200)
    assert rep.ok, rep.failure
    assert rep.refused and not rep.enough, rep.to_dict()
    assert "returns twice" in rep.refused_detail and replay.LIMIT_REFUSED in rep.inconclusive


@pytest.mark.parametrize("target", list(ARCHES))
def test_gcc_cold_part(target):
    arch = ARCHES[target]
    if not _gcc(arch.name):
        pytest.skip(f"no real GCC producing {arch.name} ELF objects (tried {', '.join(GCC_CANDIDATES[arch.name])}; "
                    "clang posing as gcc does not count)")
    src = "int f(int x) { if (x < 0) { note(s_a); err_code += 2; } return x + 1; }"
    image = _build(src, target, compiler="gcc")
    pair = _pair(image, src, INT1)
    if target == "x86_64-elf":
        assert pair.parts, "gcc did not split the function"
    res = pair.prove()
    assert res.verdict == equiv.PROVEN, res.reason
    assert pair.fuzz(60).ok
    res = _pair(image, src.replace("+= 2", "+= 3"), INT1).prove()
    assert res.verdict not in (equiv.PROVEN, equiv.BOUNDED), (res.verdict, res.reason)



# ---------------------------------------------------------------- AL and the direction flag at the last call
# (spike AL/DF design): a call that never returns is compared as its call event alone, so DF and AL must be
# part of that event. exit() runs atexit handlers and flushes stdio with DF as the caller left it; errx() is
# variadic, and reads AL.

X86 = "x86_64-elf"
STD_EXIT = "void f(int x) { __asm__ volatile(\"std\"); exit(x); }"
STD_JMP_EXIT = ".text\n.globl f\n.type f,@function\nf:\n  std\n  jmp exit@PLT\n.size f, .-f\n"
ERRX_V = "extern _Noreturn void errx(int, const char *, ...);\n"
ERRX_FIXED = "extern _Noreturn void errx(int, const char *, int);\n"
ERRX_CALL = "void f(int x) { errx(1, s_a, x); }"


@pytest.mark.parametrize("orig,suffix", [(STD_EXIT, ".c"), (STD_JMP_EXIT, ".s")], ids=["call", "jump"])
def test_direction_flag_at_a_call_that_never_returns_differs(orig, suffix):
    """`std; call exit` (or `std; jmp exit`) vs `call exit`: exit's atexit handlers see DF set in the original."""
    res = _pair(_build(orig, X86, suffix=suffix), "void f(int x) { exit(x); }", VOID1).prove()
    assert res.verdict == equiv.COUNTEREXAMPLE and "direction flag" in res.reason, (res.verdict, res.reason)


def test_al_at_errx_with_no_signature_differs():
    """The original calls errx with AL = 0 (variadic); the rewrite declares it with a fixed third parameter,
    so its AL is whatever RAX held. errx has no signature here (not in CALLEES): the original's count decides."""
    image = _build(ERRX_V + ERRX_CALL, X86)
    res = _pair(image, ERRX_FIXED + ERRX_CALL, VOID1).prove()
    assert res.verdict == equiv.COUNTEREXAMPLE and "AL (the vector-register count" in res.reason, \
        (res.verdict, res.reason)
    same = _pair(image, ERRX_V + ERRX_CALL, VOID1).prove()
    assert same.verdict == equiv.PROVEN and same.relaxed == [], (same.verdict, same.reason, same.relaxed)
