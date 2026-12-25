"""Apple arm64 originals: recovered C is compiled for Apple's ABI by retargeting Apple-target IR to ELF
(audit F8, RETURN-WIDTH.md H5). C the retargeted build can't lay out Apple's way is UNSUPPORTED."""

from __future__ import annotations

import dataclasses
import subprocess

import pytest

from drdoom import abi_facts, build, contract, equiv, pipeline
from drdoom.arch import AARCH64, X86_64
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature
from tests.fakes import FakeScribe, answer, fake_analyze
from tests.helpers import original, prove_and_replay

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

S = Signature
APPLE = contract.APPLE_ARM64


# -- abi_of ---------------------------------------------------------------------------------

def test_abi_of_follows_container_and_arch():
    src = "int f(int a) { return a + 1; }\n"
    assert contract.abi_of(original(src, "aarch64-macho")) == "apple-arm64"
    assert contract.abi_of(original(src, "x86_64-elf")) == "sysv"
    assert contract.abi_of(original(src, "aarch64-elf")) == "aapcs64"


# -- the IR rewrite ---------------------------------------------------------------------------

APPLE_IR = """\
; ModuleID = 'f.c'
source_filename = "f.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx13.0.0"

@gv = external global i32, align 4
@st = internal global i32 0, align 4
@.str = private unnamed_addr constant [4 x i8] c"abc\\00", align 1
@def = global i32 3, align 4

define signext i8 @f(i32 noundef %0, i8 noundef zeroext %1, i16 signext %2) #0 {
  %2 = trunc i32 %0 to i8
  %3 = call i32 @g(i8 noundef signext %2) #2
  ret i32 %3
}

define internal i32 @helper(i32 noundef %0) #0 {
  ret i32 %0
}

declare i32 @g(i8 noundef signext) #1
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

attributes #0 = { nounwind "frame-pointer"="non-leaf" "target-cpu"="apple-m1" "target-features"="+aes,+v8a" "tune-cpu"="apple-m5" }
attributes #1 = { "target-cpu"="apple-m1" "target-features"="+reserve-x18,+v8a" }

!llvm.module.flags = !{!0, !1, !2}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"frame-pointer", i32 1}
!2 = !{i32 7, !"PIE Level", i32 2}
"""


ELF = build.ElfTarget("LINUX-DL", "generic", "+neon,+v8a")


def test_retarget_ir_rewrite():
    out = build.retarget_ir(APPLE_IR, ELF)
    assert 'target triple = "aarch64-unknown-linux-gnu"' in out
    assert 'target datalayout = "LINUX-DL"' in out
    assert "apple" not in out
    assert "PIC Level" not in out and "PIE Level" not in out
    assert "!llvm.module.flags = !{!1}" in out
    assert "@gv = external dso_local global i32" in out
    assert "@def = dso_local global i32 3" in out
    assert "@st = internal global" in out and "@.str = private unnamed_addr" in out
    assert "define dso_local signext i8 @f(i32 noundef %0, i8 noundef %1, i16 %2) #0 {" in out
    assert "call i32 @g(i8 noundef signext %2)" in out            # call sites keep Apple's extension
    assert "define internal i32 @helper(" in out
    assert "declare dso_local i32 @g(" in out
    assert "declare void @llvm.memcpy" in out
    assert out.count('"target-cpu"="generic" "target-features"="+reserve-x18,+neon,+v8a"') == 2
    assert "tune-cpu" not in out
    assert build.retarget_ir(out, ELF) == out                   # idempotent


def test_elf_target_matches_the_elf_build():
    elf = build.elf_target(AARCH64)
    assert elf.cpu == "generic" and "+reserve-x18" in elf.features.split(",")
    assert "-outline-atomics" in elf.features.split(",")
    assert elf.datalayout.startswith("e-m:e-")


# -- the guard --------------------------------------------------------------------------------

def _call(args: str) -> str:
    return f"define i32 @f() #0 {{\n  %1 = call i32 @g({args})\n  ret i32 %1\n}}\n"


@pytest.mark.parametrize("ir, bad", [
    (_call(", ".join(["i32 noundef 0"] * 8)), False),
    (_call(", ".join(["i32 noundef 0"] * 9)), True),
    (_call("ptr dead_on_unwind writable sret(%struct.B) align 8 %7, " + ", ".join(["i64 1"] * 8)), False),
    (_call("i32 1, i128 noundef %2, " + ", ".join(["i64 1"] * 5)), True),    # x0, (x1 skipped), x2:x3, x4-x7 + 1
    (_call("i32 1, i128 noundef %2, " + ", ".join(["i64 1"] * 4)), False),
    (_call("[2 x i64] %0, " + ", ".join(["ptr %p"] * 6)), False),
    (_call("[2 x i64] %0, " + ", ".join(["ptr %p"] * 7)), True),
    (_call(", ".join(["double 1.0"] * 9)), True),
    (_call(", ".join(["double 1.0"] * 8) + ", i32 1"), False),
    ("define i64 @f(ptr noundef %0, i64 noundef %1) #0 {\n"
     "  %3 = call i64 (ptr, ...) @g(ptr noundef %0, i64 noundef %1) #4\n  ret i64 %3\n}\n", True),
    ("define i64 @v(i32 noundef %0, ...) #0 {\n  ret i64 0\n}\n", True),
    ("define i32 @f(" + ", ".join(f"i32 noundef %{i}" for i in range(9)) + ") #0 {\n  ret i32 0\n}\n", True),
    ("define i32 @f() #0 {\n  %1 = call i32 %fp(" + ", ".join(["i32 0"] * 9) + ")\n  ret i32 %1\n}\n", True),
    ("define void @f(ptr %0) #0 {\n  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %0, ptr align 8 %0, i64 24, "
     "i1 false), !tbaa.struct !18\n  ret void\n}\n", False),
])
def test_apple_abi_guard(ir, bad):
    problem = build.apple_abi_problem(ir)
    assert bool(problem) == bad, problem
    if bad:
        assert problem.startswith(build.APPLE_STACK_ARGS)


# -- building ---------------------------------------------------------------------------------

def _uses_x18(path) -> bool:
    out = subprocess.run([build.tool("llvm-objdump"), "-d", str(path)], capture_output=True,
                         text=True, check=True).stdout
    return any(r in out for r in ("x18", "w18"))


PRESSURE = ("long f(long *p) {\n  long a[26];\n  for (int i = 0; i < 26; i++) a[i] = p[i] * (2 * i + 3);\n"
            "  long s = 0;\n  for (int i = 0; i < 26; i += 2) s += a[i] * a[i + 1];\n"
            "  long x = 0;\n  for (int i = 0; i < 26; i++) x ^= a[i];\n  p[30] = a[0] ^ a[1] ^ a[2];\n"
            "  return s + x;\n}\n")
UNROLLED = ("long f(long *p) {\n" + "".join(f"  long a{i} = p[{i}] * {2 * i + 3};\n" for i in range(26))
            + "  p[30] = a0 ^ a1 ^ a2;\n  return " + " + ".join(f"a{i} * a{i + 1}" for i in range(0, 26, 2))
            + " + (" + " ^ ".join(f"a{i}" for i in range(26)) + ");\n}\n")


def test_retargeted_build_keeps_x18_reserved():
    rec = build.recompile(UNROLLED, "f", AARCH64, {}, abi=APPLE)
    assert not _uses_x18(rec.path)


def test_retargeted_build_extends_like_apple():
    # Apple callers extend small arguments; Apple callees extend small return values.
    src = "#include <stdint.h>\nint g(int8_t c);\nint f(int x) { return g(x) + 1; }\n"
    linux = build.recompile(src, "f", AARCH64, {"g": 0x1000}, base=0x10_0000)
    apple = build.recompile(src, "f", AARCH64, {"g": 0x1000}, base=0x10_0000, abi=APPLE)
    sxtb = bytes.fromhex("001c0013")                            # sxtb w0, w0
    assert sxtb in apple.code and sxtb not in linux.code
    src = "#include <stdint.h>\nint8_t h(long x) { return (int8_t)(x * 3); }\n"
    apple = build.recompile(src, "h", AARCH64, {}, abi=APPLE)
    assert apple.code[-8:-4] == bytes.fromhex("001d0013")       # sxtb w0, w8 before the ret
    # ... but the recovered function does not rely on its own caller having extended its arguments
    # (the prover can't assume that yet): `b` is masked to 16 bits.
    src = "#include <stdint.h>\nuint32_t k(uint32_t a, uint16_t b) { return a + b; }\n"
    apple = build.recompile(src, "k", AARCH64, {}, abi=APPLE)
    assert apple.code == build.recompile(src, "k", AARCH64, {}).code


def test_retargeted_build_still_hardened():
    src = '#ifdef __APPLE__\nint f(int a) { __asm__("nop"); return a; }\n#else\nint f(int a) { return a; }\n#endif\n'
    build.recompile(src, "f", AARCH64, {})                     # no __APPLE__ on the ELF target
    with pytest.raises(build.BuildError, match="after preprocessing"):
        build.recompile(src, "f", AARCH64, {}, abi=APPLE)
    probe = '#if __has_include("/etc/hosts")\nint f(int a) { return 1; }\n#else\nint f(int a) { return 0; }\n#endif\n'
    with pytest.raises(build.BuildError, match="after preprocessing|opened a file|Permission denied"):
        build.recompile(probe, "f", AARCH64, {}, abi=APPLE)
    # Only clang's own headers: nothing from the macOS SDK.
    with pytest.raises(build.BuildError):
        build.recompile("#include <stdio.h>\nint f(int a) { return a; }\n", "f", AARCH64, {}, abi=APPLE)
    ok = "#include <stdint.h>\n#include <stddef.h>\n#include <stdbool.h>\nint32_t f(int32_t a) { return a + (bool)1; }\n"
    assert build.recompile(ok, "f", AARCH64, {}, abi=APPLE).code


def test_apple_abi_needs_aarch64():
    with pytest.raises(ValueError):
        build.recompile("int f(int a) { return a; }\n", "f", X86_64, {}, abi=APPLE)


def test_globals_are_addressed_directly():
    # A pinned extern global: adrp + ldr from the symbol itself, not through a GOT entry.
    src = "extern int gv;\nint f(int a) { return gv + a; }\n"
    rec = build.recompile(src, "f", AARCH64, {"gv": 0x4000}, base=0x10_0000, abi=APPLE)
    out = subprocess.run([build.tool("llvm-objdump"), "-d", str(rec.path)], capture_output=True,
                         text=True, check=True).stdout
    assert "adrp" in out and ".got" not in out
    assert not any(".got" in s for s in subprocess.run(
        [build.tool("llvm-readelf"), "-S", str(rec.path)], capture_output=True, text=True).stdout.split())


# -- audit F8 demos (aarch64 Mach-O, identical C on both sides, real Apple-compiled callee) ---------

E9B = ("__attribute__((noinline)) int g(signed char c) { return c; }\n"
       "int f(int x) { return g(x) + 1; }\n")
E9B_REC = "int g(signed char c);\nint f(int x) { return g(x) + 1; }\n"


@pytest.fixture(scope="module")
def e9b():
    return original(E9B, "aarch64-macho")


def test_f8_e9b_proven_only_with_apple_abi(e9b):
    """E9b: Apple callers sign-extend a char argument (g relies on it); the Linux build passes x as is.
    Arguments of a callee without a known signature are compared in full."""
    r, diffs, _ = prove_and_replay(e9b, "f", E9B_REC, S(4, [4]), {}, ["g"], fuzz=0, abi="aapcs64")
    assert r.verdict == COUNTEREXAMPLE and diffs, (r.verdict, r.reason, diffs)
    r, _, fuzz_fail = prove_and_replay(e9b, "f", E9B_REC, S(4, [4]), {}, ["g"], fuzz=100)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)


def test_f8_e9b_with_apple_width_signature(e9b):
    # The callee's argument compared at 32 bits (what an Apple callee may read of a char argument).
    callee = {e9b.symbols["g"]: S(4, [4])}
    r, _, _ = prove_and_replay(e9b, "f", E9B_REC, S(4, [4]), callee, ["g"], fuzz=0, abi="aapcs64")
    assert r.verdict == COUNTEREXAMPLE, (r.verdict, r.reason)
    r, _, fuzz_fail = prove_and_replay(e9b, "f", E9B_REC, S(4, [4]), callee, ["g"], fuzz=100)
    assert r.verdict == PROVEN and not fuzz_fail, (r.verdict, r.reason, fuzz_fail)


# g reads every argument: one that ignores a..h lets the compiler leave them unset in the original, which the
# rewrite's zeros then differ from at the call.
E2C = ("__attribute__((noinline)) int g(int a, int b, int c, int d, int e, int f, int g, int h, int j, int k)"
       " { return a + b + c + d + e + f + g + h + j * 100 + k; }\nint f(int x) { return g(0, 0, 0, 0, 0, 0, 0, 0, x, x + 1); }\n")
E2C_REC = "int g(int, int, int, int, int, int, int, int, int, int);\nint f(int x) { return g(0,0,0,0,0,0,0,0,x,x+1); }\n"
E3_REC = "long g(const char *fmt, ...);\nlong f(const char *s, long x) { return g(s, x) + 1; }\n"


@pytest.mark.parametrize("src", [E2C_REC, E3_REC])
def test_f8_stack_and_variadic_arguments_are_unsupported(src):
    """E2c (Apple packs stack ints at 4 bytes) and E3 (Apple variadic arguments go on the stack)."""
    with pytest.raises(build.Unsupported) as ei:
        build.recompile(src, "f", AARCH64, {"g": 0x1000}, abi=APPLE)
    assert ei.value.reason.startswith(build.APPLE_STACK_ARGS)
    assert ei.value.rec.code                                    # still built, for testing
    assert build.recompile(src, "f", AARCH64, {"g": 0x1000}, abi="aapcs64").code   # Linux: no refusal


def test_f8_e2c_pipeline_tests_instead_of_proving(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    from drdoom.persona import Output
    from rich.console import Console
    orig = original(E2C, "aarch64-macho")
    scribe = FakeScribe({"f": [answer("f", E2C_REC, callees_used=["g"])]})
    console = Console(record=True, width=160, color_system=None)
    out = Output("quiet", console=console, err_console=console)
    report = pipeline.run(orig.path, tmp_path / "out", scribe, out, functions=["f"],
                          analyze=fake_analyze(orig, ["g", "f"], calls={"f": ["g"]}, data={}),
                          options=pipeline.Options(timeout_ms=30000, fuzz_proven=20, fuzz_tested=60))
    (f,) = [r for r in report.functions if r.orig_name == "f"]
    # Tested, but the stack arguments (Apple packs them at 4 bytes) are never compared: no TESTED (review E4).
    assert f.verdict == pipeline.UNKNOWN, (f.verdict, f.detail)
    assert "the call to g passes stack arguments in a layout random testing doesn't read" in f.detail, f.detail
    assert f.prover["verdict"] == equiv.UNSUPPORTED
    assert build.APPLE_STACK_ARGS in f.detail


# a64calls red team F1: a variadic callee's arguments go on the stack on Apple arm64, where the prover's
# "stack" relaxation takes them for locals when x7 is unset. The C here declares v fixed and drops x.
E3D = ("#include <stdarg.h>\n__attribute__((noinline)) long v(long n, ...) { va_list ap; va_start(ap, n); "
       "long s = 0; for (long i = 0; i < n; i++) s = s * 7 + va_arg(ap, long); va_end(ap); return s; }\n"
       "long f(long n, long x) { return v(1, x) + 1; }\n")
E3D_REC = "long v(long n);\nlong f(long n, long x) { return v(1) + 1; }\n"


# The label text lives in equiv._relaxation_labels, which this branch doesn't edit: the hunk is in
# spike/patches/burn/apple-stack-equiv.diff for the coordinator to land.
@pytest.mark.xfail(reason="needs the equiv._relaxation_labels hunk in spike/patches/burn/apple-stack-equiv.diff",
                   strict=True)
def test_stack_label_names_apple_variadic_arguments():
    text = equiv._relaxation_labels(AARCH64, S(8, [8, 8]))["stack"]
    assert "Apple arm64" in text and "variadic" in text


@pytest.mark.parametrize("rec, ghidra, who", [
    (E3D_REC, "long v(long n, ...)", "the call to v"),                    # Ghidra knows v is variadic
    ("long v(long n, ...);\nlong f(long n, long x) { return v(1) + 1; }\n", None, None),  # the C does
])
def test_apple_variadic_callee_is_refused_and_not_tested(tmp_path, monkeypatch, rec, ghidra, who):
    """On Apple the plan refuses the call (no PROVEN under "stack"), and random testing, which leaves those
    stack arguments out under "stack", gives no TESTED."""
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    from drdoom.persona import Output
    from rich.console import Console
    orig = original(E3D, "aarch64-macho")
    base = fake_analyze(orig, ["v", "f"], calls={"f": ["v"]}, data={})

    def analyze(binary):
        out = base(binary)
        a = orig.functions["v"].addr
        if ghidra:
            out[a] = dataclasses.replace(out[a], signature=ghidra)
        return out

    scribe = FakeScribe({"f": [answer("f", rec, callees_used=["v"])]})
    console = Console(record=True, width=160, color_system=None)
    out = Output("quiet", console=console, err_console=console)
    report = pipeline.run(orig.path, tmp_path / "out", scribe, out, functions=["f"], analyze=analyze,
                          options=pipeline.Options(timeout_ms=30000, fuzz_proven=20, fuzz_tested=60))
    (f,) = [r for r in report.functions if r.orig_name == "f"]
    assert f.prover["verdict"] == equiv.UNSUPPORTED, (f.verdict, f.detail, f.prover)
    assert (f"{who} is variadic: {abi_facts.APPLE_VARIADIC}" if who else build.APPLE_STACK_ARGS) in f.detail, f.detail
    # Random testing doesn't compare the stack argument the C drops: not TESTED either.
    assert f.verdict == pipeline.UNKNOWN, (f.verdict, f.detail)
    assert "a call to a variadic function may pass arguments on the stack (Apple arm64)" in f.detail, f.detail
