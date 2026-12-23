"""Compile C: test binaries for the spike, and recovered C pinned to the original binary's addresses."""

from __future__ import annotations

import functools
import os
import re
import shutil
import subprocess
import tempfile
import unicodedata
from dataclasses import dataclass
from pathlib import Path

from drdoom import binfmt, sandbox
from drdoom.contract import APPLE_ARM64
from drdoom.arch import Arch
from drdoom.equiv import RECOMPILED_BASE

LLVM_BIN = Path("/opt/homebrew/opt/llvm/bin")
LLD = Path("/opt/homebrew/opt/lld/bin/ld.lld")

# Flags shared by original test builds and recompiled functions, so "same compiler" is a fair claim.
COMMON_CFLAGS = ["-O2", "-ffreestanding", "-fno-stack-protector", "-fno-asynchronous-unwind-tables",
                 "-fno-unwind-tables", "-fno-exceptions"]
# No auto-vectorization on our side: vector code is slow to prove and the recovered C never needs it.
RECOMPILE_CFLAGS = ["-fno-pic", "-fno-builtin", "-fno-inline-functions", "-fno-vectorize", "-fno-slp-vectorize"]


class BuildError(Exception):
    def __init__(self, msg: str, log: str = ""):
        super().__init__(f"{msg}\n{log}" if log else msg)
        self.msg = msg
        self.log = log


class Unsupported(Exception):
    """The C built, but drdoom can't compile it the way the original's ABI requires, so a proof would not
    mean anything. `rec` is still built (with the nearest ABI drdoom has) for differential testing."""

    def __init__(self, reason: str, rec: "Recompiled"):
        super().__init__(reason)
        self.reason = reason
        self.rec = rec


def tool(name: str) -> str:
    """An LLVM tool: Homebrew's copy on macOS, else the one on PATH (Linux distributions)."""
    for p in (LLVM_BIN / name, LLD if name == "ld.lld" else None):
        if p is not None and p.exists():
            return str(p)
    return shutil.which(name) or name


def clang() -> str:
    return tool("clang")


def macos_sdk() -> str:
    p = subprocess.run(["xcrun", "--show-sdk-path"], capture_output=True, text=True)
    return p.stdout.strip()


# Test dylibs (build_original 'macho', trusted test sources only) link with Xcode's ld, found here outside
# the sandbox (`xcrun -f ld`) and passed to clang, because the /usr/bin/ld shim runs xcodebuild through sh.
@functools.lru_cache(maxsize=None)
def _apple_linker(sdk: str) -> tuple[str, tuple[str, ...]]:
    """(linker path, paths the sandboxed build may read) for linking a test dylib against `sdk`."""
    p = subprocess.run(["xcrun", "-f", "ld"], capture_output=True, text=True)
    ld = p.stdout.strip() or "/usr/bin/ld"
    toolchain = str(Path(ld).parent.parent)                  # <toolchain>/usr/bin/ld -> <toolchain>/usr
    return ld, tuple(x for x in (sdk, toolchain) if x and os.path.exists(x))


TOOL_TIMEOUT_S = 120                  # wall clock per clang / lld call
PREPROCESS_TIMEOUT_S = 20             # preprocessing takes milliseconds; a FIFO hang must not hold a lock
TOOL_MAX_FILE = 64 << 20              # largest file a tool may write (a huge static array, #embed, ...)
TOOL_MAX_MEM = 4 << 30                # address space per tool (Linux; macOS does not enforce RLIMIT_AS)


def _limits() -> None:                # runs in the child before exec
    import resource
    resource.setrlimit(resource.RLIMIT_FSIZE, (TOOL_MAX_FILE, TOOL_MAX_FILE))
    resource.setrlimit(resource.RLIMIT_CPU, (TOOL_TIMEOUT_S, TOOL_TIMEOUT_S))
    try:
        # On macOS RLIMIT_AS is RLIMIT_RSS, which the kernel ignores and setrlimit refuses to lower: keep
        # the other limits and the wall-clock timeout there. An exception here would fail every build.
        resource.setrlimit(resource.RLIMIT_AS, (TOOL_MAX_MEM, TOOL_MAX_MEM))
    except (ValueError, OSError):
        pass


# -- compiler output ----------------------------------------------------------------------------
# It goes back to the agent (or the API) and into report.json, so only what is about the candidate's
# own file is kept: a diagnostic located in any other file can quote that file's lines.

MAX_LOG = 4000                        # characters of filtered compiler output kept
MAX_LOG_LINE = 400                    # characters per line
_DIAG = re.compile(r"^(?P<file>[^\s:][^:\n]*?):\d+(?::\d+)?: "
                   r"(?:fatal error|error|warning|note|remark): ")
_ABS_DIR = re.compile(r"(?<![\w.~-])/(?:[^\s/:'\"`()<>]+/)+")   # an absolute directory prefix


def _printable(s: str) -> str:
    """Controls (ESC, BEL, C1) and characters that hide or reorder text escaped; newlines and tabs kept."""
    out = []
    for ch in s:
        o = ord(ch)
        if ch in "\n\t":
            out.append(ch)
        elif o < 0x20 or 0x7F <= o <= 0x9F:
            out.append(f"\\x{o:02x}")
        elif o > 0x7F and (unicodedata.category(ch) in ("Cf", "Co", "Cn", "Zl", "Zp")):
            out.append(f"\\u{{{o:04x}}}")
        else:
            out.append(ch)
    return "".join(out)


def filter_log(raw: str, own: str | None = None) -> str:
    """Compiler/linker output made safe to show and store: diagnostics located in files other than `own`
    (the candidate's source) dropped with their quoted lines, directory prefixes of host paths removed,
    control and hidden characters escaped, lines and the total capped."""
    own_dir = str(Path(own).parent) + os.sep if own else None
    kept: list[str] = []
    keep, omitted = True, 0
    for line in raw.splitlines():
        m = _DIAG.match(line)
        if m:
            keep = own is None or m.group("file") == own
            omitted += not keep
        elif line.startswith("In file included from") or line.startswith("                 from "):
            continue
        elif line[:1] not in (" ", "\t", ""):
            keep = True                                  # ld.lld:, clang:, ">>> ", "N errors generated."
        if not keep:
            continue
        if own_dir:
            line = line.replace(own_dir, "")
        line = _ABS_DIR.sub("", line)
        if len(line) > MAX_LOG_LINE:
            line = line[:MAX_LOG_LINE] + f" ... ({len(line) - MAX_LOG_LINE} more characters)"
        kept.append(line)
    if omitted:
        kept.append(f"({omitted} diagnostic(s) located in other files omitted)")
    text = _printable("\n".join(kept))
    if len(text) > MAX_LOG:
        text = text[:MAX_LOG] + f"\n... ({len(text) - MAX_LOG} more characters)"
    return text


def summarize_log(log: str, max_lines: int = 5, width: int = 200) -> str:
    """The error lines of a (filtered) log, for report.json: no quoted source, a few lines at most."""
    errors = [ln for ln in log.splitlines() if re.search(r"\b(?:fatal error|error): ", ln)]
    if not errors:
        errors = [ln for ln in log.splitlines() if ln.strip()][:1]
    out = [ln[:width] for ln in errors[:max_lines]]
    if len(errors) > max_lines:
        out.append(f"... and {len(errors) - max_lines} more errors")
    return "\n".join(out)


def _run(cmd: list[str], what: str, own: str | None = None, stdin: str | None = None,
         timeout: float = TOOL_TIMEOUT_S, workdir: Path | None = None, read: tuple = (),
         run: tuple = ()) -> str:
    """Run a tool in the OS sandbox (`sandbox.py`): it may read the toolchain, `read` and `workdir`
    (default: the folder of `own`), write only `workdir`, and start only the toolchain and `run`."""
    try:
        kind = sandbox.current()
    except sandbox.SandboxUnavailable as e:
        raise BuildError(f"{what} failed: {e}", "") from None
    if workdir is None and own is not None:
        workdir = Path(own).parent
    argv, pre, env, cwd = sandbox.prepare(kind, cmd, workdir, read, run, _limits)
    sandbox.note_used(kind)
    # stdin from /dev/null: `#include "/dev/stdin"` must not read the MCP server's protocol pipe.
    # (`stdin` text is only for drdoom's own probes.)
    try:
        p = subprocess.run(argv, capture_output=True, text=True, errors="replace", timeout=timeout,
                           preexec_fn=pre, env=env, cwd=cwd,
                           **({"input": stdin} if stdin is not None else {"stdin": subprocess.DEVNULL}))
    except subprocess.TimeoutExpired:
        raise BuildError(f"{what} failed: took longer than {timeout:g} s", "") from None
    if p.returncode != 0:
        raise BuildError(f"{what} failed", filter_log(p.stderr, own))
    return p.stdout


# Checked on the preprocessed source, so macros and token pasting can't hide them.
_PROBE = re.compile(r"\b__has_(?:include|include_next|embed)\b")
# Builtins are left to the lint (a proof rule, not a security one): none of them can read files.
_PP_FORBIDDEN = re.compile(r"\b(?:__asm__|__asm|asm)\b|\.incbin\b|\b__has_(?:include|embed)\b")


def build_original(src: Path, arch: Arch, out: Path, fmt: str) -> Path:
    """Build a test binary in the format real targets use: 'macho' (arm64 dylib) or 'elf' (static exe)."""
    out.parent.mkdir(parents=True, exist_ok=True)
    work, src_abs, out_abs = out.parent.resolve(), src.resolve(), out.resolve()
    if fmt == "macho":
        target = "arm64-apple-macos13" if arch.name == "aarch64" else "x86_64-apple-macos13"
        sdk = macos_sdk()
        ld, read = _apple_linker(sdk)
        _run([clang(), "-isysroot", sdk, "-target", target, *COMMON_CFLAGS, "-dynamiclib", f"--ld-path={ld}",
              "-o", str(out_abs), str(src_abs)], "compile (Mach-O)", workdir=work, read=(src_abs, *read),
             run=(ld,))
    elif fmt == "elf":
        obj = out_abs.with_suffix(".o")
        _run([clang(), f"--target={arch.clang_target_elf}", *COMMON_CFLAGS, "-fno-pic",
              *arch.extra_cflags, "-c", "-o", str(obj), str(src_abs)], "compile (ELF)", workdir=work,
             read=(src_abs,))
        _run([tool("ld.lld"), "--no-pie", "-static", "--entry=0", "-o", str(out_abs), str(obj)], "link (ELF)",
             workdir=work)
    else:
        raise ValueError(fmt)
    return out


def strip(binary: Path, out: Path) -> Path:
    strip_tool = tool("llvm-strip")
    shutil.copy(binary, out)
    _run([strip_tool, "-x" if binary.suffix == ".dylib" else "--strip-all", str(out.resolve())], "strip",
         workdir=out.parent.resolve())
    return out


def recompile_base(original: binfmt.Image) -> int:
    """Where to link recovered code: just above the original image, so PC-relative references to its
    globals stay in range (x86-64 rel32: +-2 GiB; AArch64 ADRP: +-4 GiB) without overlapping it."""
    end = max(hi for _, hi in original.ranges())
    return (end + 0x10_0000 + 0xFFFF) & ~0xFFFF


@dataclass
class Recompiled:
    image: binfmt.Image
    code: bytes
    base: int
    path: Path


def recompile(c_source: str, func: str, arch: Arch, pinned: dict[str, int],
              workdir: Path | None = None, base: int = RECOMPILED_BASE, abi: str = "") -> Recompiled:
    """Compile one function's C in its own translation unit and link it at `base`.

    `pinned` maps every external symbol the C uses (callees, globals) to its address in the original binary,
    so the recompiled code calls and reads exactly what the original does.

    `abi` is the original's calling convention (`contract.abi_of`). "apple-arm64" compiles the C for Apple's
    arm64 target and retargets the IR to ELF (`_compile_apple_arm64`); anything else (or "") compiles
    straight for `arch.clang_target_elf`. Raises `Unsupported` (with the built code) when the C needs an
    Apple ABI rule the retargeted build can't follow.
    """
    c_source = _clean_source(c_source)
    work = Path(workdir or tempfile.mkdtemp(prefix="drdoom-"))
    work.mkdir(parents=True, exist_ok=True)
    work = work.resolve()                 # the tools run with the work folder as their current directory
    src = work / f"{func}.c"
    src.write_text(c_source)
    obj = work / f"{func}.o"
    exe = work / f"{func}.elf"
    unsupported = None
    if abi == "apple-arm64":
        if arch.name != "aarch64":
            raise ValueError(f"abi {abi!r} needs an aarch64 original, not {arch.name}")
        unsupported = _compile_apple_arm64(src, obj, work, arch)
    else:
        cflags = frontend_flags(arch, abi)
        _check_preprocessed(cflags, src, c_source)
        _run([*cflags, "-c", "-o", str(obj), str(src)], "compile recovered C", own=str(src))
    cmd = [tool("ld.lld"), "--no-pie", "-static", f"--entry={func}", f"-Ttext={base:#x}",
           f"--image-base={base - 0x1000:#x}", "-o", str(exe), str(obj)]
    for name, addr in sorted(pinned.items()):
        cmd.append(f"--defsym={name}={addr:#x}")
    _run(cmd, "link recovered C", own=str(src))
    image = binfmt.load(exe)
    if func not in image.functions:
        raise BuildError(f"function {func!r} not found after linking", "")
    addr, code = image.function_bytes(func)
    rec = Recompiled(image, code, addr, exe)
    if unsupported:
        raise Unsupported(unsupported, rec)
    return rec


_PASTE_IN_DEFINE = re.compile(r"^[ \t]*#[ \t]*define\b[^\n]*##", re.M)


def _clean_source(c_source: str) -> str:
    """Windows line endings normalised; characters that make the text check and clang disagree about where
    a line or directive starts rejected (a lone carriage return hid an #include from earlier checks)."""
    c_source = c_source.replace("\r\n", "\n")
    for ch, name in (("\r", "a carriage return not followed by a newline"), ("\0", "a NUL byte"),
                     ("\f", "a form feed")):
        if ch in c_source:
            raise BuildError(f"the C contains {name}, which is not allowed", "")
    # Token pasting in a macro can build `__has_include` out of pieces, a file-existence probe that leaves no
    # trace in the dependency list or the preprocessed text. Recovered C has no use for it.
    if _PASTE_IN_DEFINE.search(c_source.replace("\\\n", "")):
        raise BuildError("the C uses ## (token pasting) in a #define, which is not allowed", "")
    return c_source


@functools.lru_cache(maxsize=None)
def _resource_include(cc: str) -> Path:
    """clang's own header folder (stdint.h, stddef.h, stdbool.h): the only files a candidate may open."""
    out = _run([cc, "-print-resource-dir"], "query clang's resource folder").strip()
    return Path(out).resolve() / "include"


def _dependencies(deps: Path) -> list[str]:
    """The files a Makefile-style dependency list (clang -MD -MT drdoom) names, in order."""
    text = deps.read_text(errors="replace").replace("\\\n", " ")
    _, _, rest = text.partition(": ")
    files, cur, i = [], "", 0
    while i < len(rest):
        ch = rest[i]
        if ch == "\\" and i + 1 < len(rest) and rest[i + 1] in " #":
            cur += rest[i + 1]
            i += 2
            continue
        if ch.isspace():
            if cur:
                files.append(cur)
            cur = ""
        else:
            cur += ch
        i += 1
    if cur:
        files.append(cur)
    return files


def _check_opened_files(cc: str, src: Path, deps: Path) -> None:
    """Every file the preprocessor opened (#include, #embed, however spelled) must be the candidate itself
    or one of clang's own headers. This asks clang what it read instead of guessing from the text."""
    allowed = _resource_include(cc)
    own = src.resolve()
    for f in _dependencies(deps):
        p = Path(f) if Path(f).is_absolute() else (src.parent / f)
        p = p.resolve()
        if p == own or p.is_relative_to(allowed):
            continue
        raise BuildError("the C opened a file other than itself and the compiler's own headers, which is not "
                         "allowed (only <stdint.h>, <stddef.h> and <stdbool.h> may be included)", "")


def _check_preprocessed(cflags: list[str], src: Path, c_source: str) -> None:
    deps = src.with_suffix(".pp.d")
    deps.unlink(missing_ok=True)
    pre = _run([*cflags, "-E", "-P", "-MD", "-MF", str(deps), "-MT", "drdoom", str(src)],
               "preprocess recovered C", own=str(src), timeout=PREPROCESS_TIMEOUT_S)
    if not deps.exists():
        raise BuildError("preprocess recovered C failed: no dependency list", "")
    _check_opened_files(cflags[0], src, deps)
    # Include probes are evaluated by the preprocessor and vanish from its output: check the raw text too.
    m = _PP_FORBIDDEN.search(pre) or _PROBE.search(c_source.replace("\\\n", ""))
    if m:
        raise BuildError(f"after preprocessing, the C uses {m.group(0)!r}, which is not allowed "
                         "(no inline assembly or include probes)", "")


def frontend_flags(arch: Arch, abi: str = "") -> list[str]:
    """The clang command (without inputs and outputs) that compiles recovered C for the original's ABI:
    Apple's arm64 target for "apple-arm64" (its IR is then retargeted), else `arch.clang_target_elf`."""
    if abi == APPLE_ARM64:
        if arch.name != "aarch64":
            raise ValueError(f"abi {abi!r} needs an aarch64 original, not {arch.name}")
        return [clang(), *_APPLE_DRIVER, *COMMON_CFLAGS, *RECOMPILE_CFLAGS, *arch.extra_cflags,
                "-ferror-limit=20", "-fno-color-diagnostics"]
    return [clang(), f"--target={arch.clang_target_elf}", *COMMON_CFLAGS, *RECOMPILE_CFLAGS,
            *arch.extra_cflags, "-ferror-limit=20", "-fno-color-diagnostics"]


def emit_ir(c_source: str, arch: Arch, abi: str = "", workdir: Path | None = None, stem: str = "facts") -> str:
    """clang's LLVM IR for untrusted C, before any optimisation pass: the ABI as the frontend lowered it
    (`abi_facts` reads it). Same compiler, flags and checks as `recompile` (clean text, preprocessed text,
    opened files, no inline assembly), for the same target (Apple arm64 for "apple-arm64")."""
    c_source = _clean_source(c_source)
    work = Path(workdir or tempfile.mkdtemp(prefix="drdoom-"))
    work.mkdir(parents=True, exist_ok=True)
    src = work / f"{stem}.c"
    src.write_text(c_source)
    front = frontend_flags(arch, abi)
    _check_preprocessed(front, src, c_source)
    ll = work / f"{stem}.ll"
    _run([*front, "-Xclang", "-disable-llvm-passes", "-fno-discard-value-names", "-S", "-emit-llvm",
          "-o", str(ll), str(src)], "compile recovered C to LLVM IR", own=str(src))
    ir = ll.read_text()
    if _IR_ASM.search(ir):
        raise BuildError("the compiled C contains inline assembly, which is not allowed", "")
    return ir


# ------------------------------------------------------------------ Apple arm64 by IR retargeting
#
# Apple's arm64 ABI differs from Linux AAPCS64 at call boundaries: callers extend char/short arguments to
# 32 bits and callees rely on it, callees extend small return values, stack arguments are packed at their
# natural size, and variadic arguments always go on the stack. The frontend records the first two in the
# IR (signext/zeroext attributes), so compiling the C for the Apple target and handing the IR to the ELF
# backend gives code that follows them while ELF linking and loading stay as they are. The last two are
# decided by the backend from the triple, so C that needs them is refused (`apple_abi_problem`).

APPLE_ARM64_TARGET = "arm64-apple-macos13"
RETARGET_TRIPLE = "aarch64-unknown-linux-gnu"
# No config file (Homebrew's adds -isysroot to the macOS SDK) and no system headers: like the ELF build,
# only clang's own freestanding headers (stdint.h, stddef.h, stdbool.h) are found.
_APPLE_DRIVER = ["--no-default-config", "-nostdlibinc", "-target", APPLE_ARM64_TARGET]
_IR_ASM = re.compile(r'^module asm\b|\basm\s+(?:sideeffect\s+|alignstack\s+|inteldialect\s+|unwind\s+)*"',
                     re.M)


def _compile_apple_arm64(src: Path, obj: Path, work: Path, arch: Arch) -> str | None:
    """C -> Apple-target IR (frontend only) -> retargeted IR -> ELF object (optimised once, here).
    Returns why the code can't follow Apple's ABI, or None."""
    front = frontend_flags(arch, APPLE_ARM64)
    _check_preprocessed(front, src, src.read_text())
    apple_ll = work / f"{src.stem}.apple.ll"
    _run([*front, "-Xclang", "-disable-llvm-passes", "-S", "-emit-llvm", "-o", str(apple_ll), str(src)],
         "compile recovered C", own=str(src))
    ir = apple_ll.read_text()
    if _IR_ASM.search(ir):
        raise BuildError("the compiled C contains inline assembly, which is not allowed", "")
    problem = apple_abi_problem(ir)
    ll = work / f"{src.stem}.ll"
    ll.write_text(retarget_ir(ir, elf_target(arch)))
    _run([clang(), f"--target={arch.clang_target_elf}", *COMMON_CFLAGS, *RECOMPILE_CFLAGS, "-ffixed-x18",
          "-mno-outline-atomics", "-Wno-unused-command-line-argument", "-fno-color-diagnostics",
          "-c", "-o", str(obj), str(ll)], "compile recovered C (retargeted IR)", workdir=work)
    return problem


@dataclass(frozen=True)
class ElfTarget:
    """What clang's ELF build of recovered arm64 C puts in its IR, for `retarget_ir` to copy."""
    datalayout: str
    cpu: str
    features: str


@functools.lru_cache(maxsize=None)
def elf_target(arch: Arch) -> ElfTarget:
    """Asked from clang (not hard-coded: these change between LLVM versions) with the ELF build's flags."""
    out = _run([clang(), f"--target={RETARGET_TRIPLE}", *COMMON_CFLAGS, *RECOMPILE_CFLAGS, *arch.extra_cflags,
                "-mno-outline-atomics", "-S", "-emit-llvm", "-o", "-", "-x", "c", "-"],
               "query the ELF target", stdin="void f(void) {}\n")
    dl = re.search(r'^target datalayout = "([^"\n]*)"', out, re.M)
    cpu = re.search(r'"target-cpu"="([^"\n]*)"', out)
    feats = re.search(r'"target-features"="([^"\n]*)"', out)
    if not (dl and cpu and feats):
        raise BuildError("could not read clang's ELF target settings", out[-2000:])
    return ElfTarget(dl.group(1), cpu.group(1), feats.group(1))


_LINKAGE = (r"(?:private|internal|available_externally|linkonce_odr|linkonce|weak_odr|weak|common|appending|"
            r"extern_weak|external)")
# Intrinsics (`@llvm.*`) are not symbols and stay as they are.
_FUNC_HEAD = re.compile(rf"^(define|declare)(\s+{_LINKAGE}(?=\s))?+(?=\s)(?!\s+(?:dso_local|dso_preemptable)\b)"
                        r"(?![^\n]*\s@llvm\.)", re.M)
_GLOBAL_HEAD = re.compile(rf"^(@(?:\"[^\"\n]*\"|[-\w.$]+)\s*=)(\s+{_LINKAGE}(?=\s))?+(?=\s)"
                          rf"(?!\s+(?:dso_local|dso_preemptable)\b)", re.M)
_LOCAL = re.compile(r"\s+(?:private|internal)$")


def retarget_ir(ir: str, elf: ElfTarget) -> str:
    """Make Apple-target IR compile as ELF code that addresses memory the way the original does.

    - triple and data layout -> Linux (the layout differs in symbol mangling, Mach-O's leading `_`);
    - each function's CPU and features -> the ELF build's (generic arm64, x18 reserved, no outline
      atomics; no Apple tuning), so code generation matches the ELF build apart from the ABI and uses
      no instructions beyond the base architecture the lifter models;
    - drop the `PIC Level` / `PIE Level` module flags (Darwin code is always PIC; ours links static);
    - mark every non-local function and global `dso_local`, else references to externs go through the
      GOT, unlike the original's direct `adrp`;
      (a function's own feature list replaces the command line's, so `-ffixed-x18` alone would not
      reach it: `+reserve-x18` is added if the ELF list lacks it);
    - drop `signext`/`zeroext` from the parameters of definitions, so recovered functions extend their
      own small arguments instead of relying on Apple callers having done it. The prover leaves an
      argument's upper bits free (it has no "callers extend" assumption yet), so code that relies on it
      would be rejected; not relying on it is correct under either ABI. Call sites (the arguments this
      code passes) and return values keep Apple's extension.
    """
    ir = re.sub(r'^target triple = "[^"\n]*"', f'target triple = "{RETARGET_TRIPLE}"', ir, flags=re.M)
    ir = re.sub(r'^target datalayout = "[^"\n]*"', f'target datalayout = "{elf.datalayout}"', ir, flags=re.M)
    dropped = set(re.findall(r'^(![0-9]+) = !\{i32 [0-9]+, !"(?:PIC|PIE) Level", [^\n]*\}\n', ir, re.M))
    if dropped:
        ir = re.sub(r'^(![0-9]+) = !\{i32 [0-9]+, !"(?:PIC|PIE) Level", [^\n]*\}\n', "", ir, flags=re.M)

        def flags(m: re.Match) -> str:
            keep = [x.strip() for x in m.group(1).split(",") if x.strip() and x.strip() not in dropped]
            return "!llvm.module.flags = !{" + ", ".join(keep) + "}"
        ir = re.sub(r"^!llvm\.module\.flags = !\{([^}\n]*)\}", flags, ir, flags=re.M)

    def mark(m: re.Match) -> str:
        linkage = m.group(2) or ""
        return m.group(0) if _LOCAL.search(linkage) else f"{m.group(1)}{linkage} dso_local"
    ir = _FUNC_HEAD.sub(mark, ir)
    ir = _GLOBAL_HEAD.sub(mark, ir)

    out, pos = [], 0
    for m in _DEFINE.finditer(ir):
        i = m.end() - 1
        j = _balanced(ir, i)
        out += [ir[pos:i], re.sub(r"\s+(?:signext|zeroext)\b", "", ir[i:j])]
        pos = j
    ir = "".join(out) + ir[pos:]

    feats = elf.features if "+reserve-x18" in elf.features.split(",") else f"+reserve-x18,{elf.features}"
    ir = re.sub(r'"target-features"="[^"\n]*"', lambda _m: f'"target-features"="{feats}"', ir)
    ir = re.sub(r'"target-cpu"="[^"\n]*"', lambda _m: f'"target-cpu"="{elf.cpu}"', ir)
    return re.sub(r' "tune-cpu"="[^"\n]*"', "", ir)


APPLE_STACK_ARGS = ("Apple arm64 passes these arguments on the stack differently from the build drdoom can "
                    "make; not proven yet")
_GPR_MAX = 8                 # x0-x7
_FPR_MAX = 8                 # v0-v7


def _balanced(s: str, i: int) -> int:
    """Index just past the bracket group opening at s[i]."""
    depth = 0
    for j in range(i, len(s)):
        c = s[j]
        if c in "([{<":
            depth += 1
        elif c in ")]}>":
            depth -= 1
            if depth == 0:
                return j + 1
    raise ValueError("unbalanced brackets in IR")


def _split_top(s: str) -> list[str]:
    parts, depth, cur = [], 0, []
    for c in s:
        if c in "([{<":
            depth += 1
        elif c in ")]}>":
            depth -= 1
        if c == "," and depth == 0:
            parts.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
    if "".join(cur).strip():
        parts.append("".join(cur).strip())
    return parts


_SCALAR_FP = re.compile(r"(?:half|bfloat|float|double|fp128|x86_fp80|ppc_fp128)\b")


def _registers(args: list[str]) -> tuple[int, int]:
    """(integer registers, FP/SIMD registers) an argument list needs, rounding up for anything unclear."""
    gpr = fpr = 0
    for a in args:
        if a == "..." or re.search(r"\bsret\b", a):          # sret pointer: x8, not an argument register
            continue
        if a.startswith("["):
            m = re.match(r"\[\s*(\d+)\s+x\s+(\S+?)\s*\]", a)
            n, elt = (int(m.group(1)), m.group(2)) if m else (8, "i64")
            if _SCALAR_FP.match(elt) or elt.startswith("<"):
                fpr += n
            else:
                gpr += n + (gpr % 2 if n == 2 else 0)
        elif a.startswith("<") or _SCALAR_FP.match(a):
            fpr += 1
        elif a.startswith("{"):
            gpr += max(1, len(_split_top(a[1:_balanced(a, 0) - 1])))
        else:
            m = re.match(r"i(\d+)\b", a)
            n = max(1, -(-int(m.group(1)) // 64)) if m else 1
            gpr += n + (gpr % 2 if n == 2 else 0)               # 16-byte values take an even register pair
    return gpr, fpr


_CALL = re.compile(r"\b(?:call|invoke)\b(.*?)\s([@%](?:\"[^\"\n]*\"|[-\w.$]+))\(")
_DEFINE = re.compile(r"^define\b[^\n]*?\s(@(?:\"[^\"\n]*\"|[-\w.$]+))\(", re.M)


def apple_abi_problem(ir: str) -> str | None:
    """Why IR compiled for Apple arm64 can't be retargeted faithfully, or None.

    Variadic calls and definitions (Apple puts every variadic argument on the stack) and argument lists
    that spill to the stack (Apple packs small stack arguments at their natural size) are what the ELF
    backend lays out differently.
    """
    sites: list[tuple[str, str, str]] = []            # (what, name, argument list)
    for m in _DEFINE.finditer(ir):
        i = m.end() - 1
        sites.append(("definition of", m.group(1), ir[i + 1:_balanced(ir, i) - 1]))
    for line in ir.splitlines():
        if not line.startswith(" "):                  # instructions are indented; strings can't span lines
            continue
        for m in _CALL.finditer(line):
            name = m.group(2)
            if name.startswith("@llvm."):
                continue
            i = m.end() - 1
            args = line[i + 1:_balanced(line, i) - 1]
            if "..." in m.group(1):
                return f"{APPLE_STACK_ARGS} (variadic call to {name.lstrip('@%')})"
            sites.append(("call to", name, args))
    for what, name, args in sites:
        parts = _split_top(args)
        if "..." in parts:
            return f"{APPLE_STACK_ARGS} (variadic {what.split()[0]} {name.lstrip('@%')})"
        gpr, fpr = _registers(parts)
        if gpr > _GPR_MAX or fpr > _FPR_MAX:
            return f"{APPLE_STACK_ARGS} ({what} {name.lstrip('@%')} has stack arguments)"
    return None
