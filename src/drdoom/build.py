"""Compile C: test binaries for the spike, and recovered C pinned to the original binary's addresses."""

from __future__ import annotations

import ctypes
import errno
import functools
import hashlib
import os
import re
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import threading
import time
import unicodedata
from dataclasses import dataclass
from pathlib import Path

import lief

from drdoom import binfmt, sandbox, scribe
from drdoom.contract import APPLE_ARM64
from drdoom.arch import Arch
from drdoom.equiv import RECOMPILED_BASE

# Homebrew's LLVM and lld: /opt/homebrew on Apple silicon, /usr/local on Intel Macs.
LLVM_BIN = next((p for p in (Path("/opt/homebrew/opt/llvm/bin"), Path("/usr/local/opt/llvm/bin")) if p.exists()),
                Path("/opt/homebrew/opt/llvm/bin"))
LLD = next((p for p in (Path("/opt/homebrew/opt/lld/bin/ld.lld"), Path("/usr/local/opt/lld/bin/ld.lld"))
            if p.exists()), Path("/opt/homebrew/opt/lld/bin/ld.lld"))

# Flags shared by original test builds and recompiled functions, so "same compiler" is a fair claim.
COMMON_CFLAGS = ["-O2", "-ffreestanding", "-fno-stack-protector", "-fno-asynchronous-unwind-tables",
                 "-fno-unwind-tables", "-fno-exceptions"]
# No auto-vectorization on our side: vector code is slow to prove and the recovered C never needs it.
# The dialect is pinned, not left to clang's default: scribe's candidate check tokenizes the C as gnu17 does
# (scribe.C_STD: no C23 digit separators, GNU raw strings, no trigraphs), and must agree with clang about
# where every literal and comment ends.
RECOMPILE_CFLAGS = ["-std=gnu17", "-fno-pic", "-fno-builtin", "-fno-inline-functions", "-fno-vectorize",
                    "-fno-slp-vectorize"]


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
    """An LLVM tool: Homebrew's copy on macOS, else the one on PATH (Linux distributions), else the one
    installed next to the clang on PATH. Debian and Ubuntu put only some tools on PATH under their own names
    (clang, ld.lld); llvm-strip, llvm-readelf, llvm-objcopy and the like live in /usr/lib/llvm-<N>/bin, where
    /usr/bin/clang leads, and on PATH only as llvm-strip-<N>."""
    for p in (LLVM_BIN / name, LLD if name == "ld.lld" else None):
        if p is not None and p.exists():
            return str(p)
    found = shutil.which(name)
    if found:
        return found
    cc = shutil.which("clang")
    if cc and name != "clang":
        beside = Path(os.path.realpath(cc)).parent / name
        if os.access(beside, os.X_OK):
            return str(beside)
    return name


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
TOOL_MAX_MEM = 4 << 30                # address space per tool (Linux rlimit) and memory per tool call (watchdog)
TOOL_MAX_OUTPUT = 64 << 20            # bytes of a tool's stdout kept (the preprocessed text); more fails the call
TOOL_MAX_STDERR = 1 << 20             # bytes of its stderr kept (filter_log keeps far less)
WATCH_INTERVAL_S = 0.1                # how often the watchdog measures a running tool
# ld.lld for recovered C. No dependent libraries: `#pragma comment(lib, "<path>")` records a path in the
# object, and lld would open it and quote its first line in an error (spike/review/SANDBOX-REVIEW.md H2).
LLD_FLAGS = ["--no-pie", "-static", "--no-dependent-libraries"]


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
    """Run a tool in the OS sandbox (`sandbox.py`): it may read the toolchain, `read` and `workdir`, write
    only `workdir` (None: nothing), and start only the toolchain and `run`. `own` (the candidate's source)
    picks the diagnostics kept in the log. The tool runs in its own process group, which is killed when
    it exits (nothing it started outlives it), at the timeout, or when the group's memory passes
    TOOL_MAX_MEM (macOS enforces no memory rlimit)."""
    try:
        kind = sandbox.current()
    except sandbox.SandboxUnavailable as e:
        raise BuildError(f"{what} failed: {e}", "") from None
    argv, pre, env, cwd = sandbox.prepare(kind, cmd, workdir, read, run, _limits)
    sandbox.note_used(kind)
    # stdin from /dev/null: `#include "/dev/stdin"` must not read the MCP server's protocol pipe.
    # (`stdin` text is only for drdoom's own probes.)
    rc, out, err, problem = _supervise(argv, pre, env, cwd, stdin, timeout)
    if problem:
        raise BuildError(f"{what} failed: {problem}", "")
    if rc != 0:
        raise BuildError(f"{what} failed", filter_log(err, own))
    return out


class _Drain(threading.Thread):
    """Reads a pipe to its end, keeping the first `cap` bytes (the rest is read and dropped, so the
    writer never blocks); `over` says some was dropped."""

    def __init__(self, pipe, cap: int):
        super().__init__(daemon=True)
        self.pipe, self.cap, self.over = pipe, cap, False
        self.chunks: list[bytes] = []
        self.size = 0
        self.start()

    def run(self) -> None:
        try:
            while chunk := self.pipe.read1(1 << 16):
                if self.size + len(chunk) > self.cap:
                    self.over = True
                    chunk = chunk[:max(0, self.cap - self.size)]
                self.chunks.append(chunk)
                self.size += len(chunk)
        except (OSError, ValueError):
            pass

    def text(self) -> str:
        return b"".join(self.chunks).decode("utf-8", errors="replace")


def _feed(pipe, data: bytes) -> None:
    try:
        pipe.write(data)
        pipe.close()
    except (OSError, ValueError):
        pass


def _supervise(argv: list[str], pre, env: dict[str, str], cwd: str, stdin: str | None,
               timeout: float) -> tuple[int, str, str, str]:
    """-> (exit status, stdout, stderr, why it was stopped or "")."""
    p = subprocess.Popen(argv, stdin=subprocess.PIPE if stdin is not None else subprocess.DEVNULL,
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, preexec_fn=pre, env=env, cwd=cwd,
                         start_new_session=True)
    out, err = _Drain(p.stdout, TOOL_MAX_OUTPUT), _Drain(p.stderr, TOOL_MAX_STDERR)
    if stdin is not None:
        threading.Thread(target=_feed, args=(p.stdin, stdin.encode()), daemon=True).start()
    problem = ""
    deadline = time.monotonic() + timeout
    try:
        while True:
            try:
                p.wait(timeout=WATCH_INTERVAL_S)
                break
            except subprocess.TimeoutExpired:
                pass
            if time.monotonic() > deadline:
                problem = f"took longer than {timeout:g} s"
            elif out.over:
                problem = f"wrote more than {TOOL_MAX_OUTPUT >> 20} MiB of output"
            elif group_memory(p.pid) > TOOL_MAX_MEM:
                problem = f"used more than {TOOL_MAX_MEM >> 20} MiB of memory"
            if problem:
                break
    finally:
        _kill_group(p.pid)                 # also whatever the tool started and left running
        p.wait()
        out.join(2)
        err.join(2)
        for f in (p.stdout, p.stderr, p.stdin):
            if f is not None:
                try:
                    f.close()
                except OSError:
                    pass
    if out.over and not problem:
        problem = f"wrote more than {TOOL_MAX_OUTPUT >> 20} MiB of output"
    return p.returncode, out.text(), err.text(), problem


def _kill_group(pgid: int) -> None:
    try:
        os.killpg(pgid, signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        pass


@functools.lru_cache(maxsize=None)
def _libsystem():
    lib = ctypes.CDLL("/usr/lib/libSystem.B.dylib", use_errno=True)
    lib.proc_listpids.argtypes = [ctypes.c_uint32, ctypes.c_uint32, ctypes.c_void_p, ctypes.c_int]
    lib.proc_pid_rusage.argtypes = [ctypes.c_int, ctypes.c_int, ctypes.c_void_p]
    return lib


_PROC_PGRP_ONLY = 2
_RUSAGE_INFO_V0 = 0


def group_memory(pgid: int) -> int:
    """Bytes of memory used by the processes in group `pgid`: on macOS their physical footprint (what
    jetsam counts, compressed and swapped pages included), on Linux their resident sets, descendants
    that left the group (bwrap's tool) included; 0 elsewhere."""
    if sys.platform == "darwin":
        lib = _libsystem()
        pids = (ctypes.c_int * 1024)()
        n = lib.proc_listpids(_PROC_PGRP_ONLY, pgid, pids, ctypes.sizeof(pids))
        total = 0
        info = (ctypes.c_uint64 * 32)()    # rusage_info_v0: uuid (2 words), then ri_phys_footprint is word 9
        for pid in pids[:max(0, n) // ctypes.sizeof(ctypes.c_int)]:
            if pid > 0 and lib.proc_pid_rusage(pid, _RUSAGE_INFO_V0, info) == 0:
                total += info[9]
        return total
    if sys.platform.startswith("linux"):
        # The tool's group, plus everything below it in the process tree: bwrap's --new-session and
        # --unshare-pid put the real tool in a session and group of its own, so the group alone would see
        # only bwrap's few hundred KiB (and a runaway clang would never be stopped).
        page = os.sysconf("SC_PAGE_SIZE")
        procs: dict[int, tuple[int, int, int]] = {}                  # pid -> (ppid, pgrp, resident pages)
        for d in os.listdir("/proc"):
            if not d.isdigit():
                continue
            try:
                with open(f"/proc/{d}/stat") as f:
                    fields = f.read().rsplit(")", 1)[1].split()      # state, ppid, pgrp, ...
                with open(f"/proc/{d}/statm") as f:
                    procs[int(d)] = (int(fields[1]), int(fields[2]), int(f.read().split()[1]))
            except (OSError, ValueError, IndexError):
                continue
        counted = {pid for pid, (_, grp, _) in procs.items() if grp == pgid}
        counted.add(pgid)
        kids: dict[int, list[int]] = {}
        for pid, (ppid, _, _) in procs.items():
            kids.setdefault(ppid, []).append(pid)
        todo = list(counted)
        while todo:
            for kid in kids.get(todo.pop(), ()):
                if kid not in counted:
                    counted.add(kid)
                    todo.append(kid)
        return sum(procs[pid][2] for pid in counted if pid in procs) * page
    return 0


# -- work folders ----------------------------------------------------------------------------------
# A compromised clang or lld can leave anything in the folder it may write: a link to ~/.zshrc where drdoom
# will write the retargeted IR, a link to a key file where drdoom will read the IR, a `facts` link that would
# make the next call's work folder a bigger one (spike/review/SANDBOX-REVIEW.md H1). So no tool ever writes
# the folder drdoom keeps a build's files in (`_work_root`): each tool call writes into a new folder of its
# own inside it (`_produce`), drdoom reads the one output it expects from there without following links and
# only if it is a regular file (`_take`), keeps its own copy, and removes the tool's folder. Later tool calls
# read only drdoom's copies.

def _work_root(workdir: Path | None) -> Path:
    """The folder for one build's files (created if missing). A work folder that is itself a link is
    refused: a link planted there would move the build, and its grants, somewhere else."""
    if workdir is None:
        return Path(tempfile.mkdtemp(prefix="drdoom-")).resolve()
    p = Path(workdir)
    p.parent.mkdir(parents=True, exist_ok=True)
    try:
        os.mkdir(p, 0o700)
    except FileExistsError:
        pass
    if not stat.S_ISDIR(os.lstat(p).st_mode):
        raise BuildError(f"the work folder {p.name!r} is a link or a file, not a folder; refusing to use it", "")
    return p.resolve()


def _take(path: Path, limit: int = TOOL_MAX_FILE) -> bytes:
    """A file a tool wrote, read without following links, and only if it is a regular file with no other
    names (not a link, FIFO, socket, device or hard link)."""
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC)
    except FileNotFoundError:
        raise BuildError(f"{path.name} was not written", "") from None
    except OSError as e:
        if e.errno == errno.ELOOP:
            raise BuildError(f"{path.name} is not a regular file (a link)", "") from None
        raise BuildError(f"could not read {path.name}: {e.strerror}", "") from None
    try:
        st = os.fstat(fd)
        if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:
            raise BuildError(f"{path.name} is not a regular file", "")
        if st.st_size > limit:
            raise BuildError(f"{path.name} is larger than {limit >> 20} MiB", "")
        chunks, size = [], 0
        while chunk := os.read(fd, 1 << 20):
            size += len(chunk)
            if size > limit:
                raise BuildError(f"{path.name} is larger than {limit >> 20} MiB", "")
            chunks.append(chunk)
        return b"".join(chunks)
    finally:
        os.close(fd)


def _put(path: Path, data: bytes) -> None:
    """Write one of drdoom's own files: a new file (an old one is replaced, not followed)."""
    try:
        os.unlink(path)
    except FileNotFoundError:
        pass
    except OSError as e:
        raise BuildError(f"could not replace {path.name}: {e.strerror}", "") from None
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW | os.O_CLOEXEC, 0o600)
    with os.fdopen(fd, "wb") as f:
        f.write(data)


def _produce(root: Path, out_name: str, cmd, what: str, inputs: tuple[Path, ...], own: str | None = None,
             timeout: float = TOOL_TIMEOUT_S) -> tuple[bytes, str]:
    """Run `cmd(out_path)` in a new folder inside `root` that only this call may write, reading `inputs`
    (drdoom's own files). -> (the bytes of `out_name`, which it must write there; its stdout). The folder
    goes afterwards, with whatever else the tool left in it."""
    step = Path(tempfile.mkdtemp(prefix=f"{Path(out_name).stem}-", dir=root))
    try:
        stdout = _run(cmd(step / out_name), what, own=own, timeout=timeout, workdir=step, read=inputs)
        try:
            return _take(step / out_name), stdout
        except BuildError as e:
            raise BuildError(f"{what} failed: {e.msg}", "") from None
    finally:
        shutil.rmtree(step, ignore_errors=True)


# Checked on the preprocessed source, so macros and token pasting can't hide them.
_PROBE = re.compile(r"\b__has_(?:include|include_next|embed)\b")
# Builtins are left to the lint (a proof rule, not a security one): none of them can read files.
_PP_FORBIDDEN = re.compile(r"\b(?:__asm__|__asm|asm)\b|\.incbin\b|\b__has_(?:include|embed)\b|"
                           r"^[ \t]*#[ \t]*pragma\b|\b_Pragma\b|\b__pragma\b", re.M)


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
        _run([tool("ld.lld"), *LLD_FLAGS, "--entry=0", "-o", str(out_abs), str(obj)], "link (ELF)",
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


# How far the second link of recovered code moves the original's symbols (Recompiled.moved): page-aligned
# (arm64 adrp), and small, so every branch and PC-relative reference still reaches.
MOVED = 0x10_0000


@dataclass
class Recompiled:
    image: binfmt.Image
    code: bytes
    base: int
    path: Path
    # The function's code linked again with every pinned symbol (the original's) MOVED higher, at the same
    # place: what changes is computed from the original's addresses, what stays is the C's own numbers and
    # addresses of its own objects (pipeline.address_literal_problems). None if that link differs otherwise.
    moved: bytes | None = None
    # The frontend's IR the object was compiled from (value names kept): `abi_facts` reads the function's
    # ABI from it, so the facts and the code come from one compile and no text can make them disagree.
    ir: str = ""
    # The recompiled object's own sections, and the function's code linked a third time with each of them moved
    # by its own distance (placement.py, assumption A16): what moves with a section is an address in it. None
    # when that link failed or can't be read (own_error says why): then there is no proof.
    own: "placement.OwnLayout | None" = None
    own_error: str = ""
    # The C's own read-only sections in the `moved` link: {name: bytes}. A word that differs from the first
    # link by MOVED is an address of the original's (a pinned symbol) stored in the C's own data.
    moved_rodata: dict[str, bytes] | None = None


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
    work = _work_root(workdir)            # no tool writes here: see `_produce`
    src = work / f"{func}.c"
    _put(src, c_source.encode())
    obj = work / f"{func}.o"
    exe = work / f"{func}.elf"
    unsupported = None
    if abi == "apple-arm64":
        if arch.name != "aarch64":
            raise ValueError(f"abi {abi!r} needs an aarch64 original, not {arch.name}")
        unsupported, ir = _compile_apple_arm64(src, obj, work, arch)
    else:
        cflags = frontend_flags(arch, abi)
        _check_preprocessed(cflags, src, c_source)
        # The object can't show inline assembly (it is just instructions there): check the frontend's IR. The
        # object is compiled from that IR (the -O2 passes run there, as in a compile straight from the C), so
        # the checks and the ABI facts (`Recompiled.ir`) see the very code that is linked.
        ir = _frontend_ir(cflags, src, work, ("-fno-discard-value-names",))
        _check_ir(ir)
        ll = work / f"{src.stem}.ll"
        _put(ll, significant_addresses(ir).encode())
        data, _ = _produce(work, obj.name, lambda out: [*cflags, "-Wno-unused-command-line-argument", "-c",
                                                        "-o", str(out), str(ll)],
                           "compile recovered C", (ll,), own=str(src))
        _check_object(data)
        _put(obj, data)

    # Every undefined symbol must be pinned: one the linker defines itself (__ehdr_start, __executable_start,
    # __bss_start, ...) sits where drdoom links, and moves with none of the sections (placement review
    # finding 2), so an address computed from it would be one of the C's own that the prover can't place.
    stray = sorted(set(_undefined(obj)) - set(pinned))
    if stray:
        raise BuildError(f"the C uses {_printable(stray[0])[:60]!r}, which is neither defined in it nor one of "
                         "the original's symbols it was given (a symbol the linker makes up); use the "
                         "original's symbols only", "")

    def link(out: Path, pins: dict[str, int] = pinned, starts: dict[str, int] | None = None,
             relocs: bool = False) -> list[str]:
        # --no-relax: lld turns arm64 adrp+add into adr+nop when the target is near, which would make the
        # links with moved sections (Recompiled.moved, .own) differ in instructions, not just constants.
        # relocs: keep the relocations lld applied in the output (--emit-relocs, non-allocated sections only:
        # the code and data are the same), for the ranges of the C's own sections (_own_layout).
        place = [f"--section-start={n}={a:#x}" for n, a in starts.items()] if starts else [f"-Ttext={base:#x}"]
        cmd = [tool("ld.lld"), *LLD_FLAGS, "--no-relax", *(["--emit-relocs"] if relocs else []), f"--entry={func}",
               *place, f"--image-base={base - 0x1000:#x}", "-o", str(out), str(obj)]
        return cmd + [f"--defsym={name}={addr:#x}" for name, addr in sorted(pins.items())]
    data, _ = _produce(work, exe.name, link, "link recovered C", (obj,), own=str(src))
    _put(exe, data)
    moved_exe = work / f"{func}.moved.elf"
    try:
        moved_pins = {n: a + MOVED for n, a in pinned.items()}
        mdata, _ = _produce(work, moved_exe.name, lambda out: link(out, moved_pins), "link recovered C again",
                            (obj,), own=str(src))
        _put(moved_exe, mdata)
    except BuildError:
        moved_exe = None
    image = binfmt.load(exe)
    if func not in image.functions:
        raise BuildError(f"function {func!r} not found after linking", "")
    addr, code = image.function_bytes(func)
    own, own_error = _own_layout(work, exe, image, func, link, obj, src)
    # intermediates (MCP sessions keep every round's folder); the object stays when the A16 header names it
    for f in ((work / f"{func}.ll",) if own is not None else (obj, work / f"{func}.ll")):
        f.unlink(missing_ok=True)
    moved = moved_rodata = None
    if moved_exe is not None:
        try:
            other = binfmt.load(moved_exe)
            if func in other.functions and other.functions[func].addr == addr \
                    and other.functions[func].size == len(code):
                moved = other.function_bytes(func)[1]
                moved_rodata = {s.name: s.data for s in _sections(moved_exe) if s.data is not None}
        except Exception:  # noqa: BLE001 - no second view: the literal check falls back to the C's text
            moved = moved_rodata = None
        moved_exe.unlink(missing_ok=True)
    rec = Recompiled(image, code, addr, exe, moved, ir=ir, own=own, own_error=own_error, moved_rodata=moved_rodata)
    if unsupported:
        raise Unsupported(unsupported, rec)
    return rec


def _undefined(obj: Path) -> list[str]:
    """The names of the undefined (non-local) symbols of an object file."""
    b = lief.ELF.parse(str(obj))
    if b is None:
        raise BuildError(f"could not read {obj.name}", "")
    return [s.name for s in b.symbols if s.name and s.shndx == 0 and s.binding != lief.ELF.Symbol.BINDING.LOCAL]


@dataclass(frozen=True)
class _Section:
    name: str
    addr: int
    size: int
    align: int
    writable: bool
    executable: bool
    tls: bool
    data: bytes | None          # read-only contents (None: writable, code or NOBITS)


_SHF_TLS = 0x400


def _sections(path: Path) -> list[_Section]:
    """Every allocated, non-empty section of a linked recompile, by address."""
    b = lief.ELF.parse(str(path))
    if b is None:
        raise BuildError(f"could not read {path.name}", "")
    F = lief.ELF.Section.FLAGS
    out = []
    for s in b.sections:
        if not s.flags & F.ALLOC.value or not s.size:
            continue
        w, x = bool(s.flags & F.WRITE.value), bool(s.flags & F.EXECINSTR.value)
        nobits = s.type == lief.ELF.Section.TYPE.NOBITS
        out.append(_Section(s.name, s.virtual_address, s.size, s.alignment or 1, w, x, bool(s.flags & _SHF_TLS),
                            None if (w or x or nobits) else bytes(s.content)))
    return sorted(out, key=lambda s: s.addr)


def _own_layout(work: Path, exe: Path, image: binfmt.Image, func: str, link, obj: Path, src: Path):
    """placement.OwnLayout for the linked `exe`: its own sections, and the function's code from a link with
    each moved by placement.section_delta(k). -> (layout or None, why not)."""
    from drdoom import placement
    try:
        secs = _sections(exe)
    except BuildError as e:
        return None, e.msg
    if any(s.tls for s in secs):
        # Thread-local offsets are no addresses, and lld lays .tbss over the next section (review finding 15).
        return None, "the recompiled C has thread-local variables, which the prover does not place"
    if len(secs) > placement.MAX_SECTIONS:
        return None, (f"the recompiled C has {len(secs)} sections of its own; the prover places at most "
                      f"{placement.MAX_SECTIONS}")
    starts = {s.name: s.addr + placement.section_delta(k) for k, s in enumerate(secs)}
    if len(starts) != len(secs):
        return None, "the recompiled C has two sections of the same name"
    out = work / f"{func}.own.elf"     # kept, with the object: what the A16 header lines come from
    try:
        data, _ = _produce(work, out.name, lambda o: link(o, starts=starts, relocs=True),
                           "link recovered C with its sections moved", (obj,), own=str(src))
        _put(out, data)
        moved = {s.name: s for s in _sections(out)}
        img = binfmt.load(out)
        relocs = _relocations(out, [s.name for s in secs], moved)
        hashes = (hashlib.sha256(_take(obj)).hexdigest(), hashlib.sha256(data).hexdigest())
    except (BuildError, ValueError) as e:
        out.unlink(missing_ok=True)
        return None, f"linking the recompiled C with its own sections moved failed: {getattr(e, 'msg', e)}"
    try:
        least = _least_input_alignment(obj)
    except BuildError as e:
        return None, e.msg
    own = []
    for k, s in enumerate(secs):
        m = moved.get(s.name)
        if m is None or m.addr != starts[s.name] or m.size != s.size:
            return None, f"the recompiled C's own {_printable(s.name)[:40]} did not move as asked"
        # The distance is aligned only as much as the least aligned input section that can be in this output
        # section (one of the same kind): a linker aligns each input section by itself, and with one
        # distance per output section the output's alignment (the most aligned input's) would hold for all
        # (red team of A16, round 2, G4). Capped at a page: drdoom claims no more.
        align = min(s.align, least.get((s.writable, s.executable), 1), placement.MAX_ALIGN)
        own.append(placement.OwnSection(s.name, s.addr, s.size, align, placement.section_delta(k), s.writable,
                                        s.executable, s.data, m.data))
    first = image.functions[func]
    text = next((o for o in own if o.executable and o.addr <= first.addr < o.addr + o.size), None)
    if func not in img.functions or text is None:
        return None, "the function is missing from the link with its sections moved"
    maddr, mcode = img.function_bytes(func)
    if maddr != first.addr + text.delta or len(mcode) != first.size:
        return None, "the function did not move with its code section"
    return placement.OwnLayout(own, mcode, relocs, obj.name, hashes[0], out.name, hashes[1]), ""


_SHN_ABS = 0xFFF1


def _least_input_alignment(obj: Path) -> dict[tuple[bool, bool], int]:
    """{(writable, executable): the smallest alignment of the object's allocated, non-empty sections of that
    kind}: the input sections lld may put in an output section of that kind."""
    b = lief.ELF.parse(str(obj))
    if b is None:
        raise BuildError(f"could not read {obj.name}", "")
    F = lief.ELF.Section.FLAGS
    out: dict[tuple[bool, bool], int] = {}
    for s in b.sections:
        if not s.flags & F.ALLOC.value or not s.size:
            continue
        key = (bool(s.flags & F.WRITE.value), bool(s.flags & F.EXECINSTR.value))
        out[key] = min(out.get(key, 1 << 62), max(s.alignment, 1))
    return out


def _relocations(path: Path, names: list[str], moved: dict[str, _Section]) -> list:
    """The relocations lld applied in a link made with relocs=True, as placement.OwnReloc: the field's own
    section (index in `names`) and offset there, and what it points at (an own section and the offset there
    plus the addend, or a fixed address: an original's symbol the C was given). Fields in sections that are
    not allocated (none, with drdoom's flags) are left out; a field or target in an allocated section that is
    not one of the C's own can't be placed: BuildError."""
    from drdoom import placement
    b = lief.ELF.parse(str(path))
    if b is None:
        raise BuildError(f"could not read {path.name}", "")
    index = {n: k for k, n in enumerate(names)}
    sections = list(b.sections)
    out = []
    for r in b.relocations:
        if r.purpose != lief.ELF.Relocation.PURPOSE.NONE:      # dynamic or PLT ones: none in a static link
            continue
        applied = r.section
        if applied is None or not applied.flags & lief.ELF.Section.FLAGS.ALLOC.value:
            continue
        src = index.get(applied.name)
        if src is None:
            raise BuildError(f"a relocation in {_printable(applied.name)[:40]}, which is not one of the C's own "
                             "sections", "")
        at = r.address - moved[applied.name].addr
        sym = r.symbol
        shndx = sym.shndx if sym is not None else 0
        value = (sym.value if sym is not None else 0) + r.addend
        kind = r.type.name if hasattr(r.type, "name") else str(r.type)
        if shndx in (0, _SHN_ABS):          # a fixed address (a pinned symbol of the original, or none)
            out.append(placement.OwnReloc(kind, src, at, None, value))
            continue
        name = sections[shndx].name if shndx < len(sections) else ""
        dst = index.get(name)
        if dst is None:
            raise BuildError(f"a relocation against {_printable(name)[:40]}, which is not one of the C's own "
                             "sections", "")
        out.append(placement.OwnReloc(kind, src, at, dst, value - moved[name].addr))
    return out


SPLICE_WITH_SPACE = re.compile(r"\\[ \t\v\f]+(?:\r\n|\n|\r)")
SPLICE_WITH_SPACE_MSG = ("the C has a backslash followed by spaces or tabs at the end of a line, which is not "
                         "allowed; to continue a line, end it with the backslash, else remove the backslash")
_PRAGMA = re.compile(r"\b(?:pragma|_Pragma|__pragma)\b")


def _clean_source(c_source: str) -> str:
    """Windows line endings normalised; characters that make the text check and clang disagree about where
    a line or directive starts rejected (a lone carriage return hid an #include from earlier checks)."""
    c_source = c_source.replace("\r\n", "\n")
    for ch, name in (("\r", "a carriage return not followed by a newline"), ("\0", "a NUL byte"),
                     ("\f", "a form feed")):
        if ch in c_source:
            raise BuildError(f"the C contains {name}, which is not allowed", "")
    bad = scribe.non_ascii_problem(c_source)
    if bad:
        raise BuildError(bad.replace("c_source has", "the C has", 1), "")
    # clang splices a line at a backslash followed by spaces or tabs and then a newline (with a warning); the
    # checks here and in scribe join only a backslash right before the newline.
    if SPLICE_WITH_SPACE.search(c_source):
        raise BuildError(SPLICE_WITH_SPACE_MSG, "")
    # Token pasting in a macro can build `__has_include` out of pieces, a file-existence probe that leaves no
    # trace in the preprocessed text. Recovered C has no use for it. Refused anywhere, comments and strings
    # included, like pragmas: a #define can be spelled `%:define`, `#/**/define`, ..., and `%:%:` is `##`.
    joined = c_source.replace("\\\n", "")
    if "##" in joined or "%:%:" in joined:
        raise BuildError("the C uses ## (token pasting), which is not allowed; recovered C needs no token "
                         "pasting (remove ## from comments and strings too)", "")
    # Pragmas run inside clang, some while preprocessing (before the checks on the preprocessed text): the
    # `comment(lib, "<path>")` pragma makes lld open a file and quote it, `GCC dependency` probes whether a
    # file exists, `clang __debug` crashes or spins clang. Refused by name anywhere, comments included, so
    # no spelling of the directive (`%:pragma`, `#/**/pragma`, `_Pragma(...)` through a macro) gets past.
    m = _PRAGMA.search(joined)
    if m:
        raise BuildError(f"the C uses {m.group(0)!r} (a pragma), which is not allowed; recovered C needs no "
                         "pragmas (remove the word from comments too)", "")
    bad = _refused_directive(scribe._directive_text(c_source))
    if bad:
        raise BuildError(bad, "")
    bad = _build_dependent(c_source) or _thread_local(c_source)
    if bad:
        raise BuildError(bad, "")
    return c_source


def _build_dependent(text: str, after: str = "") -> str | None:
    """`__FILE__`, `__DATE__`, `__TIME__` and the like (scribe.BUILD_DEPENDENT_WORD) outside comments and
    literals: C that tests one can be proven for drdoom's build (its long file path, today's date) and differ
    in the user's own build with the same compiler and flags."""
    m = scribe.BUILD_DEPENDENT_WORD.search(scribe._code_text(text))
    if m:
        return (f"{after}the C uses {m.group(0)}, which is not allowed: its value depends on where or when the C "
                "is built, not on the C")
    return None


def _thread_local(text: str, after: str = "") -> str | None:
    """`_Thread_local`, `__thread`, ... (scribe.THREAD_LOCAL_WORD) outside comments and literals."""
    m = scribe.THREAD_LOCAL_WORD.search(scribe._code_text(text))
    if m:
        return f"{after}the C uses {m.group(0)} (thread-local storage), which is not allowed: {scribe.THREAD_LOCAL_WHY}"
    return None


# Directives that open a file (#import, #include_next, #embed) or put the C's text into the object (#ident,
# #sccs: a .comment string). scribe.check refuses them; the build does too, in the raw text (scribe's lexer)
# and in what clang's -E run says it did (`_check_preprocessed`: -dI prints every #include, #import and
# #include_next it ran, -dE every #embed, and #ident and #sccs come out as #ident).
_REFUSED_DIRECTIVE = re.compile(r"^[ \t\v\f]*+#[ \t\v\f]*+(ident|sccs|import|embed|include_next)\b", re.M)


def _refused_directive(text: str) -> str | None:
    m = _REFUSED_DIRECTIVE.search(text)
    if m:
        return (f"the C uses #{m.group(1)}, which is not allowed (recovered C needs only #include of the four "
                "allowed headers, #define, #undef and #if/#ifdef/#ifndef/#elif/#else/#endif)")
    return None


@functools.lru_cache(maxsize=None)
def _embed_flags(cc: str) -> tuple[str, ...]:
    """`-Xclang -dE` (print each #embed in -E output) if this clang has it (19 and later, as #embed itself;
    in an older one `#embed` is a syntax error). Asked without the sandbox: the query reads no input."""
    try:
        p = subprocess.run([cc, "-Xclang", "-dE", "-E", "-x", "c", "-"], capture_output=True, text=True,
                           timeout=30, stdin=subprocess.DEVNULL, env=sandbox.CHILD_ENV)
    except (OSError, subprocess.SubprocessError):
        return ()
    return ("-Xclang", "-dE") if p.returncode == 0 else ()


@functools.lru_cache(maxsize=None)
def _resource_include(cc: str) -> Path:
    """clang's own header folder (stdint.h, stddef.h, stdbool.h, stdarg.h): the only files a candidate may
    open, and the only folder its #include searches (`frontend_flags`). Asked without the sandbox: the query
    reads no input (like `clang --version`), and the folder goes into report.json's flags even when
    compiling is refused."""
    try:
        p = subprocess.run([cc, "-print-resource-dir"], capture_output=True, text=True, timeout=30,
                           stdin=subprocess.DEVNULL, env=sandbox.CHILD_ENV)
    except (OSError, subprocess.SubprocessError) as e:
        raise BuildError(f"query clang's resource folder failed: {e}", "") from None
    out = p.stdout.strip()
    if p.returncode != 0 or not out:
        raise BuildError("query clang's resource folder failed", filter_log(p.stderr))
    return Path(out).resolve() / "include"


def _header_flags(cc: str) -> list[str]:
    """Search clang's own freestanding headers and nothing else: no /usr/include (a distribution's clang
    finds the C library's stdint.h there, which the opened-files check then refuses), no SDK."""
    try:
        return ["-nostdinc", "-isystem", str(_resource_include(cc))]
    except BuildError:
        return ["-nostdinc"]              # then <stdint.h> is "not found", which says what is wrong


def _dependencies(deps: str | Path) -> list[str]:
    """The files a Makefile-style dependency list (clang -MD -MT drdoom) names, in order."""
    if isinstance(deps, Path):
        deps = _take(deps).decode(errors="replace")
    text = deps.replace("\\\n", " ")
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


# The headers a candidate may open, in clang's own header folder: the four it may include, the pieces
# clang's stddef.h is split into (__stddef_size_t.h, ..., which of them depends on the __need_* macros), and
# the pieces clang's stdarg.h (macros only: va_list and va_start, va_arg, va_end, va_copy as the
# __builtin_va_* builtins) includes since clang 18.
_OPENABLE_HEADER = re.compile(r"(?:stdint|stddef|stdbool|stdarg|__stddef_\w+|__stdarg_(?:header_macro|"
                              r"__gnuc_va_list|va_list|va_arg|__va_copy|va_copy))\.h")


def _check_opened_files(cc: str, src: Path, deps: str, cwd: Path) -> None:
    """Every file the preprocessor opened (#include, #embed, however spelled) must be the candidate itself
    or clang's own <stdint.h>, <stddef.h>, <stdbool.h> or <stdarg.h> (with the files those include). Not the
    rest of clang's header folder: its intrinsics headers declare vector types and builtins the C may not
    use. This asks clang what it read instead of guessing from the text. `deps` is the dependency list's
    text; relative names in it are relative to `cwd`, the tool's folder."""
    allowed = _resource_include(cc)
    own = src.resolve()
    for f in _dependencies(deps):
        p = Path(f) if Path(f).is_absolute() else (cwd / f)
        p = p.resolve()
        if p == own or (p.parent == allowed and _OPENABLE_HEADER.fullmatch(p.name)):
            continue
        raise BuildError("the C opened a file other than itself and the compiler's own <stdint.h>, <stddef.h>, "
                         "<stdbool.h> and <stdarg.h>, which is not allowed (only those four headers may be "
                         "included)", "")


def _check_preprocessed(cflags: list[str], src: Path, c_source: str) -> None:
    """Preprocess `src` (drdoom's own file) in a folder of its own and check what clang opened and the
    preprocessed text."""
    step = Path(tempfile.mkdtemp(prefix=f"{src.stem}.pp-", dir=src.parent))
    try:
        deps_file = step / f"{src.stem}.pp.d"
        pre = _run([*cflags, "-E", "-P", "-dI", *_embed_flags(cflags[0]), "-MD", "-MF", str(deps_file),
                    "-MT", "drdoom", str(src)],
                   "preprocess recovered C", own=str(src), timeout=PREPROCESS_TIMEOUT_S, workdir=step,
                   read=(src,))
        try:
            deps = _take(deps_file).decode(errors="replace")
        except BuildError as e:
            raise BuildError(f"preprocess recovered C failed: no dependency list ({e.msg})", "") from None
    finally:
        shutil.rmtree(step, ignore_errors=True)
    _check_opened_files(cflags[0], src, deps, step)
    bad = _refused_directive(pre)
    if bad:
        raise BuildError(bad.replace("the C uses", "after preprocessing, the C uses", 1), "")
    # Include probes are evaluated by the preprocessor and vanish from its output: check the raw text too.
    m = _PP_FORBIDDEN.search(pre) or _PROBE.search(c_source.replace("\\\n", ""))
    if m:
        raise BuildError(f"after preprocessing, the C uses {m.group(0)!r}, which is not allowed "
                         "(no inline assembly, include probes or pragmas)", "")
    # The macros are gone after preprocessing (`_clean_source` checks the raw text); __PRETTY_FUNCTION__ and
    # __builtin_FILE() are not.
    bad = _build_dependent(pre, "after preprocessing, ") or _thread_local(pre, "after preprocessing, ")
    if bad:
        raise BuildError(bad, "")
    _check_attributes(pre, c_source)


def _check_attributes(pre: str, c_source: str) -> None:
    """No attributes (they reach the object as sections, constructors, llvm.used, aliases, ...).

    `[[`: searched in the preprocessed text, because a macro can put the two `[` side by side (`#define E`,
    then `[E[gnu::section(".x")]]`) where the raw text has none. Two `[` tokens in a row only ever begin an
    attribute in C (C23 6.7.13.1), so this is sound and never fires on indexing: `a[b[i]]` has a token between
    them. Literals are emptied first (scribe's lexer) and `<:` is the digraph for `[` (kept as spelled in
    clang's -E output). The allowed headers have no `[[`.

    `__attribute__`, `__attribute`, `__declspec`: searched as words in the raw text, also lexed. With `##`
    refused (`_clean_source`) no macro can build the word, so every use is spelled out there. Not in the
    preprocessed text: clang's stddef.h declares max_align_t with one."""
    if scribe._DOUBLE_BRACKET.search(scribe._code_text(pre).replace("<:", "[")):
        raise BuildError("after preprocessing, the C uses a [[...]] attribute, which is not allowed "
                         "(recovered C needs no attributes)", "")
    if scribe.ambiguous_raw_prefix(c_source):
        raise BuildError("the C has a raw string prefix (R\") right after a $ or a non-ASCII character, which "
                         "is not allowed", "")
    m = scribe._ATTRIBUTE_WORD.search(scribe._code_text(c_source))
    if m:
        raise BuildError(f"the C uses {m.group(0)!r} (an attribute), which is not allowed "
                         "(recovered C needs no attributes)", "")


# What attributes make, checked where it lands, so no spelling of them matters (the text checks above go
# through a lexer that imitates clang's, and a disagreement hid attributes from them before).
# The sections clang -O2 puts plain C in, in an ELF relocatable object (sections a function or variable is
# given its own, by `section` or `retain`, have other names). The merge sections are named by entry size.
_OBJECT_SECTION = re.compile(r"|\.(?:text|data|bss|rodata)|\.rodata\.(?:cst\d+|str\d+\.\d+)"
                             r"|\.rela?\.(?:text|data|rodata)"
                             r"|\.(?:comment|note\.GNU-stack|llvm_addrsig|symtab|strtab|shstrtab)")
_SHF_GNU_RETAIN = 0x200000
# Thread-local storage (scribe.THREAD_LOCAL_WORD says why it is refused): its relocations on x86-64 (TPOFF32,
# GOTTPOFF, TLSGD, TLSLD, DTPOFF32, GOTPC32_TLSDESC, TLSDESC_CALL, ...) and arm64 (TLSLE_*, TLSIE_*, TLSDESC_*,
# TLSGD_*, TLSLD_*), by lief's names.
_TLS_RELOCATION = re.compile(r"TLS|TPOFF|TPREL|DTPMOD|DTPOFF|DTPREL")
# In the frontend's IR (before any pass: -O2 drops a constructor that does nothing): a section, the lists
# that keep or run a function (`used`, `constructor`, `destructor`), an alias or ifunc.
_IR_ATTRIBUTE = re.compile(r'\bsection "|^@llvm\.(?:used|compiler\.used|global_ctors|global_dtors)\b|'
                           r"^@(?:\"[^\"\n]*\"|[-\w.$]+)\s*=\s*(?:\w+\s+)*?(?:alias|ifunc)\b", re.M)
# A thread-local global (`@t = internal thread_local global i64 0`, `thread_local(initialexec)`), defined or
# declared: the keyword comes before `global`/`constant` and any initializer, so a string can't fake it.
_IR_THREAD_LOCAL = re.compile(r"^@(?:\"[^\"\n]*\"|[-\w.$]+)\s*=\s*(?:\w+\s+)*?thread_local\b", re.M)


def _check_object(data: bytes) -> None:
    """The compiled object holds only the sections plain C makes, none kept by `retain`, and no ifunc."""
    obj = lief.ELF.parse(data)
    if obj is None:
        raise BuildError("could not read the compiled object", "")
    for sec in obj.sections:
        if not _OBJECT_SECTION.fullmatch(sec.name) or sec.flags & _SHF_GNU_RETAIN:
            raise BuildError(f"the compiled object has a section {sec.name[:40]!r} that plain C doesn't make, "
                             "which is not allowed (recovered C needs no attributes)", "")
    for sym in obj.symbols:
        if sym.type == lief.ELF.Symbol.TYPE.GNU_IFUNC:
            raise BuildError("the compiled object has an ifunc, which is not allowed (recovered C needs no "
                             "attributes)", "")
        if sym.type == lief.ELF.Symbol.TYPE.TLS:
            raise BuildError(f"the compiled object has a thread-local variable, which is not allowed: "
                             f"{scribe.THREAD_LOCAL_WHY}", "")
    for rel in obj.relocations:
        if _TLS_RELOCATION.search(str(rel.type).rpartition(".")[2]):
            raise BuildError(f"the compiled object has a thread-local storage relocation, which is not allowed: "
                             f"{scribe.THREAD_LOCAL_WHY}", "")


def _frontend_ir(front: list[str], src: Path, work: Path, extra: tuple[str, ...] = (),
                 what: str = "compile recovered C") -> str:
    """clang's LLVM IR for `src`, before any pass: what the C asked for, inline assembly and attributes
    included, before -O2 can drop any of it."""
    data, _ = _produce(work, f"{src.stem}.frontend.ll", lambda out: [*front, "-Xclang", "-disable-llvm-passes",
                       *extra, "-S", "-emit-llvm", "-o", str(out), str(src)], what, (src,), own=str(src))
    return data.decode(errors="replace")


# `unnamed_addr` on a global's definition: the frontend's mark that its address is not significant. Only the
# leading keywords, before the type and initializer (so a string's bytes can't match).
_GLOBAL_UNNAMED = re.compile(r"^(@(?:\"[^\"\n]*\"|[-\w.$]+)\s*=\s*(?:\w+\s+)*?)unnamed_addr\s+", re.M)


def significant_addresses(ir: str) -> str:
    """The frontend's IR with no global marked `unnamed_addr`. clang marks every string literal so (C lets
    equal literals share storage), and LLVM puts such globals in mergeable sections (SHF_MERGE), which a
    linker merges with equal bytes of other objects: the C's "hello" may then be the original's, though A16
    says the C's sections overlap nothing (red team of A16, round 2, G2). Without the mark, -O2 (GlobalOpt)
    marks again only the globals whose address nothing in the code observes (never compared, never
    escaping), so a merge can't change what the code does; the others go to sections no linker merges. The
    compiler's own constant pools (.rodata.cst*, whose addresses the C never sees) stay mergeable. The
    claim is about this build of the C, where equal literals are apart."""
    return _GLOBAL_UNNAMED.sub(r"\1", ir)


def _check_ir(ir: str) -> None:
    """No inline assembly, and nothing only an attribute makes, in the frontend's IR. Run on every route:
    the object can't show inline assembly (it is just instructions there)."""
    if _IR_ASM.search(ir):
        raise BuildError("the compiled C contains inline assembly, which is not allowed", "")
    m = _IR_ATTRIBUTE.search(ir)
    if m:
        raise BuildError(f"the compiled C has {m.group(0).strip()[:40]!r}, which plain C doesn't make and is not "
                         "allowed (recovered C needs no attributes)", "")
    if _IR_THREAD_LOCAL.search(ir):
        raise BuildError(f"the compiled C has a thread-local variable, which is not allowed: {scribe.THREAD_LOCAL_WHY}",
                         "")


def frontend_flags(arch: Arch, abi: str = "") -> list[str]:
    """The clang command (without inputs and outputs) that compiles recovered C for the original's ABI:
    Apple's arm64 target for "apple-arm64" (its IR is then retargeted), else `arch.clang_target_elf`."""
    if abi == APPLE_ARM64:
        if arch.name != "aarch64":
            raise ValueError(f"abi {abi!r} needs an aarch64 original, not {arch.name}")
        return [clang(), *_APPLE_DRIVER, *_header_flags(clang()), *COMMON_CFLAGS, *RECOMPILE_CFLAGS,
                *arch.extra_cflags, "-ferror-limit=20", "-fno-color-diagnostics"]
    return [clang(), f"--target={arch.clang_target_elf}", *_header_flags(clang()), *COMMON_CFLAGS,
            *RECOMPILE_CFLAGS, *arch.extra_cflags, "-ferror-limit=20", "-fno-color-diagnostics"]


def emit_ir(c_source: str, arch: Arch, abi: str = "", workdir: Path | None = None, stem: str = "facts") -> str:
    """clang's LLVM IR for untrusted C, before any optimisation pass: the ABI as the frontend lowered it
    (`abi_facts` reads it). Same compiler, flags and checks as `recompile` (clean text, preprocessed text,
    opened files, no inline assembly), for the same target (Apple arm64 for "apple-arm64")."""
    c_source = _clean_source(c_source)
    work = _work_root(workdir)            # no tool writes here: see `_produce`
    src = work / f"{stem}.c"
    _put(src, c_source.encode())
    front = frontend_flags(arch, abi)
    _check_preprocessed(front, src, c_source)
    ir = _frontend_ir(front, src, work, ("-fno-discard-value-names",), "compile recovered C to LLVM IR")
    _check_ir(ir)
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
# only clang's own freestanding headers (stdint.h, stddef.h, stdbool.h, stdarg.h) are found. No blocks:
# clang turns them on for Darwin targets (`^(int x) { ... }` compiled), and plain C has none (off on ELF).
_APPLE_DRIVER = ["--no-default-config", "-nostdlibinc", "-target", APPLE_ARM64_TARGET, "-fno-blocks"]
_IR_ASM = re.compile(r'^module asm\b|\basm\s+(?:sideeffect\s+|alignstack\s+|inteldialect\s+|unwind\s+)*"',
                     re.M)


def _compile_apple_arm64(src: Path, obj: Path, work: Path, arch: Arch) -> tuple[str | None, str]:
    """C -> Apple-target IR (frontend only) -> retargeted IR -> ELF object (optimised once, here).
    Returns (why the code can't follow Apple's ABI, or None; the Apple-target IR)."""
    front = frontend_flags(arch, APPLE_ARM64)
    _check_preprocessed(front, src, _take(src).decode())
    ir = _frontend_ir(front, src, work, ("-fno-discard-value-names",))
    _check_ir(ir)
    problem = apple_abi_problem(ir)
    ll = work / f"{src.stem}.ll"
    _put(ll, significant_addresses(retarget_ir(ir, elf_target(arch))).encode())
    data, _ = _produce(work, obj.name, lambda out: [
        clang(), f"--target={arch.clang_target_elf}", *COMMON_CFLAGS, *RECOMPILE_CFLAGS, "-ffixed-x18",
        "-mno-outline-atomics", "-Wno-unused-command-line-argument", "-fno-color-diagnostics",
        "-c", "-o", str(out), str(ll)], "compile recovered C (retargeted IR)", (ll,))
    _check_object(data)
    _put(obj, data)
    return problem, ir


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
