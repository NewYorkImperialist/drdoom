"""Run clang and lld in an OS sandbox: they see the toolchain and one work folder, nothing else, no network.

The C that drdoom compiles is written by a model that a hostile binary can steer, so the compiler's file
access is the boundary that matters (`#include "/any/path"` is a file read). The text checks in `build.py`
stay as a second layer that gives the model useful feedback.

Backends, picked in this order by `pick()` after a real probe:
  sandbox-exec   macOS. A generated SBPL profile (`macos_profile`): deny by default; read and run only the
                 toolchain's own folders and the system libraries dyld needs; write only the work folder;
                 any other read fails with "no such file", so a probe cannot tell an existing file from a
                 missing one; no network.
  bwrap          Linux, bubblewrap: new user, mount, pid, net, ipc, uts namespaces; only the toolchain
                 (read-only) and the work folder (read-write) exist.
  landlock       Linux fallback through ctypes, no extra binary (kernel >= 5.13): same file rules, no
                 namespaces, so file *existence* outside stays visible.
The Linux backends were reviewed and tested on Linux 6.18 / Ubuntu 24.04, and CI attacks each one with
tests/test_sandbox.py; the macOS one is what tests/test_sandbox.py attacks on a Mac.

Fail closed: when no backend works, `current()` raises `SandboxUnavailable`, unless the user opted out
(`drdoom --no-sandbox`, `allow_unsandboxed()`, or DRDOOM_NO_SANDBOX=1 in the environment). The opt-out
turns the sandbox off: the tools then run as the user, behind the text checks only.
"""

from __future__ import annotations

import ctypes
import errno as _errno
import functools
import os
import shutil
import subprocess
import sys
import tempfile
import weakref
from pathlib import Path
from typing import Callable, Iterable

SANDBOX_EXEC = "sandbox-exec"
BWRAP = "bwrap"
LANDLOCK = "landlock"
NONE = "none"
OPT_OUT_ENV = "DRDOOM_NO_SANDBOX"
ENOENT = _errno.ENOENT

# Only these reach the tools. No HOME, no API keys, no user settings.
CHILD_ENV = {"PATH": "/usr/bin:/bin", "LANG": "C", "LC_ALL": "C"}

_opt_out = False
_used: set[str] = set()


class SandboxUnavailable(Exception):
    pass


def allow_unsandboxed(on: bool = True) -> None:
    """The user's explicit opt-out (`--no-sandbox`): compile without a sandbox."""
    global _opt_out
    _opt_out = on


def opted_out() -> bool:
    return _opt_out or os.environ.get(OPT_OUT_ENV, "").strip().lower() in ("1", "true", "yes")


FORCE_ENV = "DRDOOM_SANDBOX"          # bwrap | landlock: try only that backend (testing a fallback)


def candidates() -> tuple[str, ...]:
    if sys.platform == "darwin":
        found: tuple[str, ...] = (SANDBOX_EXEC,)
    elif sys.platform.startswith("linux"):
        found = (BWRAP, LANDLOCK)
    else:
        return ()
    forced = os.environ.get(FORCE_ENV, "").strip().lower()
    return (forced,) if forced in found else found


@functools.lru_cache(maxsize=None)
def pick() -> str:
    """The first backend that passes its probe on this machine, or NONE."""
    for kind in candidates():
        if available(kind):
            return kind
    return NONE


def current() -> str:
    """The backend to run tools in now. Raises SandboxUnavailable when there is none and no opt-out."""
    if opted_out():
        return NONE
    kind = pick()
    if kind == NONE:
        raise SandboxUnavailable(unavailable_message())
    return kind


def unavailable_message() -> str:
    """Why compiling is refused. It reaches the agent (through build errors and the plugin's SETUP_ERROR),
    so it never says how to switch the sandbox off: that is only in the README and `--help`, for the human."""
    tried = ", ".join(candidates()) or "none for this OS"
    hint = ""
    if (shutil.which(BWRAP) and _sysctl("kernel/apparmor_restrict_unprivileged_userns") == "1"
            and sys.platform.startswith("linux")):
        hint = (" (bubblewrap is installed, but this system blocks unprivileged user namespaces through "
                "AppArmor, as Ubuntu 23.10+ does; the README section 'Sandbox' says what the user can do.)")
    return ("no sandbox for the compiler is available on this machine (tried: " + tried + "). drdoom "
            "compiles C that a hostile binary can influence, so it refuses to run clang unsandboxed. "
            "Stop and tell the user: the compiler sandbox is unavailable (see README 'Sandbox')." + hint)


def _sysctl(name: str) -> str:
    try:
        return Path("/proc/sys", name).read_text().strip()
    except OSError:
        return ""


def describe() -> str:
    """For report.json: the sandbox the tools of this process ran in."""
    if not _used:
        try:
            return current()
        except SandboxUnavailable:
            return "unavailable"
    kinds = sorted(_used)
    return ", ".join(k if k != NONE else "none (opted out)" for k in kinds)


# ---------------------------------------------------------------------------------- common entry point

def _prefix(exe: str) -> str:
    """<prefix>/bin/tool -> <prefix>, through symlinks (Homebrew's opt/ links point into Cellar/)."""
    return str(Path(os.path.realpath(exe)).parent.parent)


def _exec_path(exe: str) -> str:
    """The path to start `exe` by inside a Linux sandbox. Not the fully resolved path: LLVM's tools are
    multi-call binaries that pick their role from argv[0] (/usr/bin/ld.lld -> .../lld), so the link's own
    name must survive. Follow the symlink chain only until it lands under /usr, which every backend
    exposes (CI links /opt/homebrew/opt/lld/bin/ld.lld to /usr/bin/ld.lld); else use the real path, under
    the tool's own name when a link in the real folder carries it (LLVM's release builds and Homebrew's
    Cellar: bin/ld.lld -> lld), since that folder is the one the sandbox exposes."""
    p, seen = os.path.abspath(exe), 0
    while seen < 16:
        if p.startswith("/usr/") and os.path.realpath(p).startswith("/usr/"):
            return p                 # (/usr/bin/x -> /etc/alternatives/x -> /usr/... is not inside /usr)
        if not os.path.islink(p):
            break
        p = os.path.normpath(os.path.join(os.path.dirname(p), os.readlink(p)))
        seen += 1
    real = os.path.realpath(exe)
    named = os.path.join(os.path.dirname(real), os.path.basename(os.path.abspath(exe)))
    if named != real and os.path.realpath(named) == real:
        return named
    return real


def toolchain_roots(cmd: list[str]) -> list[str]:
    """Read-only folders a tool needs besides the system: its own install prefix and, on macOS, the
    prefixes of the libraries it loads outside /usr and /System (Homebrew's LLVM loads z3 and zstd)."""
    roots = {_prefix(cmd[0])}
    if sys.platform == "darwin":
        roots.update(_macho_lib_prefixes(os.path.realpath(cmd[0])))
    return sorted(r for r in roots if r not in ("/", "/usr"))


_LOAD_DYLIB_CMDS = {0xC, 0x20, 0x80000018, 0x8000001F, 0x80000023}   # load, lazy, weak, reexport, upward


def _macho_dylibs(path: str) -> list[str]:
    """The install names a Mach-O file loads (its LC_LOAD_DYLIB family), read from the load commands."""
    import struct
    try:
        with open(path, "rb") as f:
            data = f.read(1 << 20)
    except OSError:
        return []
    magic = data[:4]
    if magic in (b"\xca\xfe\xba\xbe", b"\xca\xfe\xba\xbf"):                # fat: use every slice
        n = struct.unpack(">I", data[4:8])[0]
        wide = magic == b"\xca\xfe\xba\xbf"
        out: list[str] = []
        for i in range(min(n, 8)):
            if wide:
                off = struct.unpack(">Q", data[8 + 32 * i + 8:8 + 32 * i + 16])[0]
            else:
                off = struct.unpack(">I", data[8 + 20 * i + 8:8 + 20 * i + 12])[0]
            with open(path, "rb") as f:
                f.seek(off)
                out += _macho_thin_dylibs(f.read(1 << 20))
        return out
    return _macho_thin_dylibs(data)


def _macho_thin_dylibs(data: bytes) -> list[str]:
    import struct
    if data[:4] not in (b"\xcf\xfa\xed\xfe", b"\xce\xfa\xed\xfe"):
        return []
    ncmds = struct.unpack("<I", data[16:20])[0]
    off = 32 if data[:4] == b"\xcf\xfa\xed\xfe" else 28
    out = []
    for _ in range(ncmds):
        if off + 8 > len(data):
            break
        cmd, size = struct.unpack("<II", data[off:off + 8])
        if cmd in _LOAD_DYLIB_CMDS and off + 12 <= len(data):
            name_off = struct.unpack("<I", data[off + 8:off + 12])[0]
            raw = data[off + name_off:off + size]
            out.append(raw.split(b"\0", 1)[0].decode(errors="replace"))
        if size < 8:
            break
        off += size
    return out


@functools.lru_cache(maxsize=None)
def _macho_lib_prefixes(exe: str) -> frozenset[str]:
    """Install prefixes (<prefix>/lib/libX.dylib -> <prefix>) of every library outside the system that
    `exe` loads, transitively. @rpath/@loader_path names resolve to the tool's own lib folder."""
    prefixes: set[str] = set()
    seen: set[str] = set()
    todo = [exe]
    own_lib = str(Path(exe).parent.parent / "lib")
    while todo:
        f = todo.pop()
        if f in seen or len(seen) > 200:
            continue
        seen.add(f)
        for name in _macho_dylibs(f):
            if name.startswith(("@rpath/", "@loader_path/", "@executable_path/")):
                name = os.path.join(own_lib, name.split("/", 1)[1])
            if not name.startswith("/") or name.startswith(("/usr/lib/", "/System/")):
                continue
            real = os.path.realpath(name)
            if os.path.exists(real):
                prefixes.add(str(Path(real).parent.parent))
                prefixes.add(str(Path(name).parent.parent))      # the symlinked spelling dyld opens
                todo.append(real)
    return frozenset(prefixes)


def prepare(kind: str, cmd: list[str], workdir: Path | None, read: Iterable[str | Path] = (),
            run: Iterable[str | Path] = (), base_preexec: Callable[[], None] | None = None
            ) -> tuple[list[str], Callable[[], None] | None, dict[str, str], str]:
    """-> (argv, preexec_fn, env, cwd) for subprocess.run.

    `workdir` is the one folder the tool may write (None: none). `read` adds files or folders it may read
    (trusted inputs outside the work folder: test sources, an SDK). `run` adds programs it may start
    (the system linker for test dylibs). `base_preexec` (resource limits) runs in the child as before.
    """
    wd = str(Path(workdir).resolve()) if workdir is not None else None
    read = [os.path.realpath(p) for p in read]
    run = [str(p) for p in run]
    env = dict(CHILD_ENV, TMPDIR=wd or "/tmp")
    cwd = wd or "/"
    if kind == NONE:
        return list(cmd), base_preexec, env, cwd
    if kind == SANDBOX_EXEC:
        profile = macos_profile(cmd, wd, read, run)
        return ["/usr/bin/sandbox-exec", "-p", profile, *cmd], base_preexec, env, cwd
    if kind in (BWRAP, LANDLOCK):
        # by its real path: a symlink to it (CI links /opt/homebrew/opt/lld/bin/ld.lld) is not in the sandbox
        cmd = [_exec_path(cmd[0]), *cmd[1:]]
    if kind == BWRAP:
        return bwrap_cmd(cmd, wd, read, env), base_preexec, env, cwd
    if kind == LANDLOCK:
        roots = ["/usr", *toolchain_roots(cmd), *read]
        # Everything that allocates, opens files or loads libraries happens here, in the parent. The forked
        # child runs only a few raw system calls (`landlock_enforce`, `seccomp_install`): after fork() in a
        # threaded program, Python code in the child can deadlock on a lock another thread held (malloc
        # arenas, the import lock, ctypes' dlopen), and `preexec_fn` is documented as unsafe for that reason.
        ruleset = landlock_ruleset(ro=roots + ["/lib", "/lib64", "/etc/ld.so.cache"], rw=[wd] if wd else [])
        filt = seccomp_filter()
        libc, nr_restrict = _libc(), _NR[os.uname().machine][2]

        def pre() -> None:
            if base_preexec:
                base_preexec()
            landlock_enforce(libc, ruleset, nr_restrict)
            seccomp_install(libc, filt)
        # the ruleset fd is closed when the caller drops `pre` (after the tool has been started)
        weakref.finalize(pre, os.close, ruleset)
        return list(cmd), pre, env, cwd
    raise ValueError(kind)


def note_used(kind: str) -> None:
    _used.add(kind)


def available(kind: str) -> bool:
    """A real probe: start a tool under the backend and check it ran (and was denied a file outside)."""
    try:
        return _probe(kind)
    except Exception:  # noqa: BLE001 - any failure means "not usable"
        return False


def _probe_tool() -> str | None:
    from drdoom import build                         # late: build imports this module
    exe = build.clang()
    return exe if os.path.isabs(exe) and os.path.exists(exe) else shutil.which(exe)


def _probe(kind: str) -> bool:
    if kind == SANDBOX_EXEC and not os.path.exists("/usr/bin/sandbox-exec"):
        return False
    if kind == BWRAP and not shutil.which("bwrap"):
        return False
    if kind == LANDLOCK and not landlock_abi():
        return False
    cc = _probe_tool()
    if not cc:
        return False
    with tempfile.TemporaryDirectory(prefix="drdoom-sbx-") as outside, \
            tempfile.TemporaryDirectory(prefix="drdoom-sbx-") as work:
        secret = Path(outside) / "secret.h"
        secret.write_text("int probe_marker;\n")
        good, bad = Path(work) / "ok.c", Path(work) / "bad.c"
        good.write_text("int f(void) { return 1; }\n")
        bad.write_text(f'#include "{secret}"\nint f(void) {{ return probe_marker; }}\n')
        for src, want in ((good, 0), (bad, 1)):
            cmd = [cc, "-fsyntax-only", "-ffreestanding", str(src)]
            argv, pre, env, cwd = prepare(kind, cmd, Path(work))
            p = subprocess.run(argv, capture_output=True, stdin=subprocess.DEVNULL, preexec_fn=pre,
                               env=env, cwd=cwd, timeout=30)
            if (p.returncode != 0) != bool(want):
                return False
        # The linker too: lld picks its role from its name, which a backend can lose (review M4).
        # (No lld installed at all is left to the link step, which says so.)
        from drdoom import build
        ld = build.tool("ld.lld")
        if (os.path.isabs(ld) and os.path.exists(ld)) or shutil.which(ld):
            argv, pre, env, cwd = prepare(kind, [ld, "--version"], Path(work))
            p = subprocess.run(argv, capture_output=True, stdin=subprocess.DEVNULL, preexec_fn=pre, env=env,
                               cwd=cwd, timeout=30)
            if p.returncode != 0:
                return False
    return True


# ---------------------------------------------------------------------------------- macOS sandbox-exec

def _sbpl(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def _ancestors(paths: Iterable[str]) -> list[str]:
    out: set[str] = set()
    for p in paths:
        out.update(str(a) for a in Path(p).parents)
    return sorted(out)


def macos_profile(cmd: list[str], workdir: str | None, read: list[str] = (), run: list[str] = ()) -> str:
    """The SBPL profile for one tool call (later rules win in SBPL, so the allows come last):

    - run: the toolchain prefixes, plus `run` (Xcode's ld for test dylibs);
    - read: the toolchain, the system libraries and dyld shared cache, Rosetta's runtime (an x86-64
      Python starts universal tools as x86-64), clang's Homebrew config folder, the work folder, `read`;
    - stat only: the folders above those (path walking);
    - every other read fails with ENOENT, the answer for a missing file, so `__has_include` and the
      error text of a refused `#include` cannot tell whether a file exists;
    - write: the work folder and /dev/null, but never a symlink, FIFO, socket or device (a compromised
      tool could leave one for drdoom's own Python to follow; symlinks are allowed with a `run` list,
      which only trusted test builds use); no network, no mach services, no signals to other processes;
    - fork and exec: a call with no `run` list (everything that compiles untrusted C) may run only the tool
      itself and may not fork; with a `run` list, the toolchain and those programs.
    """
    tools = toolchain_roots(cmd)
    system_read = ["/usr/lib", "/System/Library", "/System/Volumes/Preboot/Cryptexes", "/System/Cryptexes",
                   "/Library/Apple/System/Library", "/Library/Apple/usr/libexec/oah", "/private/var/db/dyld",
                   "/private/var/db/timezone", "/opt/homebrew/etc/clang", "/usr/local/etc/clang"]
    run_all = sorted({*run, *(os.path.realpath(p) for p in run)})
    readable = [*tools, *system_read, *read, *run_all, *([workdir] if workdir else [])]

    def match(paths: Iterable[str]) -> str:
        return " ".join(f"({'subpath' if os.path.isdir(p) else 'literal'} {_sbpl(p)})" for p in paths)
    if run_all:
        runnable, fork = match([*tools, *run_all]), ["(allow process-fork)"]
    else:
        exe = os.path.realpath(cmd[0])
        inside = any(exe == t or exe.startswith(t.rstrip("/") + "/") for t in tools)
        runnable, fork = (f"(literal {_sbpl(exe)})" if inside else ""), []
    lines = ["(version 1)", "(deny default)",
             # reads outside fail with "no such file", the same answer as for a path that does not exist,
             # so `__has_include` and failed opens cannot tell whether a file is there
             f"(deny file-read* (with errno {ENOENT}))",
             "(deny network*)", *fork,
             # an allow rule with no filter allows everything: only emit it with at least one path
             *([f"(allow process-exec {runnable})"] if runnable else []),
             # dyld lists "/" while looking for its shared cache
             f'(allow file-read* {match(readable)} (literal "/") (literal "/dev/null"))']
    meta = set(_ancestors([*readable, cmd[0], *run_all]))
    meta.update(("/tmp", "/var", "/etc", "/dev"))
    lines.append(f"(allow file-read-metadata {' '.join(f'(literal {_sbpl(p)})' for p in sorted(meta))})")
    if workdir:
        lines.append(f"(allow file-write* (subpath {_sbpl(workdir)}) (literal \"/dev/null\"))")
    else:
        lines.append('(allow file-write* (literal "/dev/null"))')
    # Xcode's ld (test dylibs, the only calls with a `run` list, trusted sources only) links libLTO.dylib
    # into its folder, so those calls may still make symlinks.
    nodes = ["FIFO", "SOCKET", "CHARACTER-DEVICE", "BLOCK-DEVICE", *([] if run_all else ["SYMLINK"])]
    lines.append(f"(deny file-write-create {' '.join(f'(vnode-type {n})' for n in nodes)})")
    lines.append("(allow sysctl-read)")
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------------------------- Linux bubblewrap
# Reviewed, and tested on Linux 6.18 / Ubuntu 24.04 (CI runs tests/test_sandbox.py with each Linux backend).

def bwrap_cmd(cmd: list[str], workdir: str | None, read: Iterable[str] = (),
              env: dict[str, str] | None = None) -> list[str]:
    b = ["bwrap", "--unshare-all", "--die-with-parent", "--new-session", "--cap-drop", "ALL", "--clearenv"]
    for k, v in (env or CHILD_ENV).items():
        if k == "TMPDIR":
            v = workdir or "/tmp"
        b += ["--setenv", k, v]
    b += ["--tmpfs", "/tmp"]                # first: a `read` or work folder under /tmp is mounted on top of it
    for r in ["/usr", *toolchain_roots(cmd), *read]:
        if os.path.exists(r):
            b += ["--ro-bind", r, r]
    for link in ("bin", "sbin", "lib", "lib64", "lib32"):     # usr-merged systems: /lib -> usr/lib
        if os.path.islink(f"/{link}"):
            b += ["--symlink", os.readlink(f"/{link}"), f"/{link}"]
    if workdir:
        b += ["--bind", workdir, workdir, "--chdir", workdir]
    return b + ["--", *cmd]


# ---------------------------------------------------------------------------------- Linux Landlock (ctypes)

_NR = {"x86_64": (444, 445, 446), "aarch64": (444, 445, 446)}         # create_ruleset, add_rule, restrict_self
_FS_EXEC, _FS_WRITE_FILE, _FS_READ_FILE, _FS_READ_DIR = 1, 2, 4, 8
_FS_MAKE_CHAR, _FS_MAKE_DIR, _FS_MAKE_REG, _FS_MAKE_SOCK = 1 << 6, 1 << 7, 1 << 8, 1 << 9
_FS_MAKE_FIFO, _FS_MAKE_BLOCK, _FS_MAKE_SYM = 1 << 10, 1 << 11, 1 << 12
_FS_REFER, _FS_TRUNCATE, _FS_IOCTL_DEV = 1 << 13, 1 << 14, 1 << 15
_NET_BIND, _NET_CONNECT = 1, 2


def landlock_abi() -> int:
    if not sys.platform.startswith("linux") or os.uname().machine not in _NR:
        return 0
    libc = ctypes.CDLL(None, use_errno=True)
    v = libc.syscall(_NR[os.uname().machine][0], None, 0, 1)
    return v if v > 0 else 0


def landlock_rights(abi: int) -> tuple[int, int, int]:
    """(rights handled, rights on read-only paths, rights on the work folder) for a Landlock ABI. Every
    right the ABI knows is handled (denied unless granted). The work folder gets no symlink, FIFO, socket or
    device creation (a compromised tool could leave one for drdoom's Python to follow) and no execute."""
    fs_all = 0x1FFF | (_FS_REFER if abi >= 2 else 0) | (_FS_TRUNCATE if abi >= 3 else 0) \
        | (_FS_IOCTL_DEV if abi >= 5 else 0)
    ro = _FS_EXEC | _FS_READ_FILE | _FS_READ_DIR
    rw = fs_all & ~(_FS_EXEC | _FS_MAKE_SYM | _FS_MAKE_FIFO | _FS_MAKE_SOCK | _FS_MAKE_CHAR | _FS_MAKE_BLOCK)
    return fs_all, ro, rw


@functools.lru_cache(maxsize=None)
def _libc() -> ctypes.CDLL:
    return ctypes.CDLL(None, use_errno=True)


class _RulesetAttr(ctypes.Structure):
    _fields_ = [("handled_access_fs", ctypes.c_uint64), ("handled_access_net", ctypes.c_uint64),
                ("scoped", ctypes.c_uint64)]


class _PathBeneath(ctypes.Structure):
    _fields_ = [("allowed_access", ctypes.c_uint64), ("parent_fd", ctypes.c_int32)]
    _pack_ = 1


def landlock_ruleset(ro: list[str], rw: list[str]) -> int:
    """Build a Landlock ruleset and return its file descriptor (not enforced yet: `landlock_enforce` does
    that in the child). Handles all FS rights the kernel's ABI knows; ABI >= 4 also handles TCP bind/connect,
    so the tool cannot open TCP sockets. Run in the parent: the caller closes the descriptor."""
    abi = landlock_abi()                # 0 off Linux or on an unknown machine: checked before _NR is indexed
    if not abi:
        raise OSError("landlock unavailable")
    libc = _libc()
    nr_create, nr_add, _ = _NR[os.uname().machine]
    fs_all, ro_rights, rw_rights = landlock_rights(abi)
    net_all = (_NET_BIND | _NET_CONNECT) if abi >= 4 else 0
    scoped = 3 if abi >= 6 else 0           # abstract unix sockets + signals outside the domain
    attr = _RulesetAttr(fs_all, net_all, scoped)
    size = ctypes.sizeof(attr) if abi >= 6 else (16 if abi >= 4 else 8)
    fd = libc.syscall(nr_create, ctypes.byref(attr), size, 0)
    if fd < 0:
        raise OSError(ctypes.get_errno(), "landlock_create_ruleset")
    try:
        for paths, acc in ((ro, ro_rights), (rw, rw_rights)):
            for p in paths:
                if not os.path.exists(p):
                    continue
                pfd = os.open(p, os.O_PATH | os.O_CLOEXEC)
                a = acc & fs_all
                if not os.path.isdir(p):                   # directory-only rights are EINVAL on a file
                    a &= _FS_EXEC | _FS_WRITE_FILE | _FS_READ_FILE | _FS_TRUNCATE | _FS_IOCTL_DEV
                r = libc.syscall(nr_add, fd, 1, ctypes.byref(_PathBeneath(a, pfd)), 0)
                os.close(pfd)
                if r < 0:
                    raise OSError(ctypes.get_errno(), f"landlock_add_rule {p}")
    except BaseException:
        os.close(fd)
        raise
    return fd


def landlock_enforce(libc: ctypes.CDLL, ruleset: int, nr_restrict: int) -> None:
    """Call in the child before exec. Irreversible. Only system calls: no allocation of files or libraries."""
    libc.prctl(38, 1, 0, 0, 0)               # PR_SET_NO_NEW_PRIVS
    if libc.syscall(nr_restrict, ruleset, 0) < 0:
        raise OSError(ctypes.get_errno(), "landlock_restrict_self")


def landlock_apply(ro: list[str], rw: list[str]) -> None:
    """Build and enforce in this process (tests, and callers that are not about to fork)."""
    fd = landlock_ruleset(ro, rw)
    try:
        landlock_enforce(_libc(), fd, _NR[os.uname().machine][2])
    finally:
        os.close(fd)


# ---------------------------------------------------------------------------------- seccomp: no sockets

_SOCKET_NR = {"x86_64": (0xC000003E, 41), "aarch64": (0xC00000B7, 198)}     # (AUDIT_ARCH_*, __NR_socket)


class _SockFprog(ctypes.Structure):
    _fields_ = [("len", ctypes.c_ushort), ("filter", ctypes.c_void_p)]


def seccomp_filter() -> tuple[ctypes.Array, _SockFprog]:
    """The filter program, built in the parent: wrong architecture -> kill; socket -> EACCES; everything else
    allowed. Keep the result alive while it is in use."""
    import struct
    arch, nr = _SOCKET_NR[os.uname().machine]
    prog = [(0x20, 0, 0, 4),                      # ld  arch
            (0x15, 1, 0, arch),                   # jeq arch ? skip the kill
            (0x06, 0, 0, 0x80000000),             # SECCOMP_RET_KILL_PROCESS
            (0x20, 0, 0, 0),                      # ld  syscall number
            (0x15, 0, 1, nr),                     # jeq socket ? next : skip
            (0x06, 0, 0, 0x00050000 | _errno.EACCES),
            (0x06, 0, 0, 0x7FFF0000)]             # SECCOMP_RET_ALLOW
    raw = ctypes.create_string_buffer(b"".join(struct.pack("<HBBI", *i) for i in prog))
    return raw, _SockFprog(len(prog), ctypes.addressof(raw))


def seccomp_install(libc: ctypes.CDLL, filt: tuple[ctypes.Array, _SockFprog]) -> None:
    """Call in the child before exec: two prctl calls."""
    libc.prctl(38, 1, 0, 0, 0)                    # PR_SET_NO_NEW_PRIVS
    if libc.prctl(22, 2, ctypes.byref(filt[1]), 0, 0) != 0:        # PR_SET_SECCOMP, SECCOMP_MODE_FILTER
        raise OSError(ctypes.get_errno(), "seccomp filter")


def seccomp_no_sockets() -> None:
    """Install the filter in this process. socket() then fails with EACCES, for every family: clang and lld
    never open one, and Landlock alone leaves path-based unix sockets and UDP open."""
    seccomp_install(_libc(), seccomp_filter())
