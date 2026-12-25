"""Where drdoom writes its outputs, confined (security review F3).

An `OutDir` is a trusted base directory (the working directory, or one the user chose on the command
line) plus path components below it that are checked: no component may be a symbolic link or anything
but a directory, so an archive that ships `drdoom-out/<binary> -> ../../src` can't redirect writes.
Files are written to a temp file in the same directory and renamed over the target (atomic, and a
symlink at the target is replaced, not followed). File names are single plain components.

Tool arguments (the MCP `out_dir`) can only name a relative folder under the root (`relative_parts`).
The check-then-write is not proof against another local process racing to swap a directory for a
link at the same moment; that is outside the threat model (files planted before the run).
"""

from __future__ import annotations

import errno
import fcntl
import os
import re
import secrets
import stat
from pathlib import Path
from typing import Sequence

DEFAULT_ROOT = "drdoom-out"
MAX_NAME_BYTES = 200           # a file or folder name (file systems allow 255)
MAX_STEM = 64                  # file stems derived from function names (plus an address suffix if needed)
LOCK_FILE = "drdoom.lock"      # the lock file one drdoom session (plugin or CLI) holds in an output folder


class OutputError(Exception):
    """An output path drdoom refuses to use; the message says what to do instead."""


class OutputLocked(OutputError):
    """Another process (or another open file in this one) holds the folder's lock; `holder` is what its lock
    file says (printable ASCII, cut short)."""

    def __init__(self, path: Path, holder: str):
        super().__init__(f"{path} is locked by another drdoom session ({holder or 'no details'})")
        self.path, self.holder = path, holder


def check_name(name: str, what: str = "file name") -> str:
    """`name` if it is one plain path component drdoom may create, else OutputError."""
    if not isinstance(name, str) or not name or name in (".", ".."):
        raise OutputError(f"{what} {name!r} is empty or a relative reference")
    if any(c in name for c in "/\\\0"):
        raise OutputError(f"{what} {name!r} contains a path separator or NUL")
    if name.startswith("."):
        raise OutputError(f"{what} {name!r} starts with '.'; drdoom does not create hidden files")
    if len(name.encode("utf-8", "surrogateescape")) > MAX_NAME_BYTES:
        raise OutputError(f"{what} {name[:40]!r}... is longer than {MAX_NAME_BYTES} bytes")
    return name


def relative_parts(arg: str) -> list[str]:
    """The components of a tool-supplied output folder, which must stay under the output root."""
    if not isinstance(arg, str) or "\0" in arg or "\\" in arg:
        raise OutputError(f"out_dir {arg!r} must be a folder name using '/' between parts, without NUL or '\\'")
    if arg.startswith(("/", "~")) or re.match(r"^[A-Za-z]:", arg):
        raise OutputError(f"out_dir {arg!r} is an absolute path; give a folder name relative to the output "
                          "root (e.g. \"mybinary\"), or start the server with --out-root to move the root")
    parts = [p for p in arg.split("/") if p not in ("", ".")]
    if not parts:
        raise OutputError(f"out_dir {arg!r} names no folder; give one, e.g. \"mybinary\"")
    for p in parts:
        if p == "..":
            raise OutputError(f"out_dir {arg!r} uses '..'; it must stay under the output root")
        check_name(p, "out_dir part")
    return parts


def component(name: str) -> str:
    """A file or folder name made from an untrusted string (e.g. the binary's file name)."""
    s = re.sub(r"[/\\\0]|[\x00-\x1f\x7f]", "_", name).lstrip(".")
    s = ("_" + s) if name.startswith(".") else s
    s = s or "_"
    while len(s.encode("utf-8", "surrogateescape")) > MAX_NAME_BYTES:
        s = s[:-1]
    return s


def file_stem(name: str) -> str:
    """A short ASCII identifier for `<stem>.c`: no separators, dots, Unicode look-alikes or huge names."""
    s = re.sub(r"[^A-Za-z0-9_]", "_", name)[:MAX_STEM]
    return s if s and not s[0].isdigit() else f"f_{s}"[:MAX_STEM]


class OutDir:
    """A confined output directory: `base` (trusted, as given) / `parts` (checked on every use)."""

    def __init__(self, base: Path | str, parts: Sequence[str] = ()):
        self.base = Path(base)
        self.parts = [check_name(p, "output folder") for p in parts]

    @classmethod
    def trusted(cls, path: Path | str) -> "OutDir":
        """A directory the user named themselves (e.g. `drdoom prove --out DIR`): used as given."""
        return cls(Path(os.path.realpath(os.path.expanduser(str(path)))))

    @classmethod
    def default(cls, binary_name: str, cwd: Path | None = None) -> "OutDir":
        """`<cwd>/drdoom-out/<binary name>`, with `drdoom-out` and below checked."""
        base = Path(os.path.realpath(cwd or os.getcwd()))
        return cls(base, [DEFAULT_ROOT, component(binary_name)])

    @property
    def path(self) -> Path:
        return self.base.joinpath(*self.parts)

    def __str__(self) -> str:
        return str(self.path)

    def __eq__(self, other: object) -> bool:
        return isinstance(other, OutDir) and self.path == other.path

    def __hash__(self) -> int:
        return hash(self.path)

    def _dir(self, sub: str | None = None, create: bool = True) -> Path | None:
        parts = [*self.parts, *([check_name(sub, "output folder")] if sub else [])]
        d = self.base
        if create:
            d.mkdir(parents=True, exist_ok=True)
        for part in parts:
            d = d / part
            try:
                st = os.lstat(d)
            except FileNotFoundError:
                if not create:
                    return None
                try:
                    os.mkdir(d, 0o755)
                except FileExistsError:
                    pass
                st = os.lstat(d)
            if stat.S_ISLNK(st.st_mode):
                raise OutputError(f"{d} is a symbolic link; drdoom does not write through links. Remove it, "
                                  "or choose another output directory.")
            if not stat.S_ISDIR(st.st_mode):
                raise OutputError(f"{d} exists and is not a directory; remove it or choose another output "
                                  "directory.")
        return d

    def check(self) -> None:
        """Check the components that already exist (no link, nothing but directories) without creating any:
        refuse a planted link before work whose output may never be written."""
        self._dir(create=False)

    def ensure(self) -> Path:
        """Create the directory (checking every component) and return its path."""
        d = self._dir()
        assert d is not None
        return d

    def file(self, name: str, sub: str | None = None) -> Path:
        """Where `name` is (or would be) written; nothing is checked or created."""
        return self.path.joinpath(*([sub] if sub else []), name)

    def write_text(self, name: str, text: str, sub: str | None = None) -> Path:
        """Write `name` atomically: a new temp file (O_EXCL, O_NOFOLLOW) renamed over the target."""
        return self.write_bytes(name, text.encode("utf-8"), sub)

    def write_bytes(self, name: str, data: bytes, sub: str | None = None) -> Path:
        """Write `name` atomically: a new temp file (O_EXCL, O_NOFOLLOW) renamed over the target."""
        check_name(name)
        d = self._dir(sub)
        assert d is not None
        tmp = d / f".{name}.{secrets.token_hex(6)}.tmp"
        fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW | getattr(os, "O_CLOEXEC", 0),
                     0o644)
        try:
            with os.fdopen(fd, "wb") as f:
                f.write(data)
            os.replace(tmp, d / name)
        except BaseException:
            try:
                os.unlink(tmp)
            except OSError:
                pass
            raise
        return d / name

    def read_text(self, name: str, max_bytes: int = 64 << 20, sub: str | None = None) -> str | None:
        """`name`'s text, or None if it is missing, a link, not a regular file, or larger than `max_bytes`.
        Opened with O_NONBLOCK, so a FIFO planted under the name can't hang the read (security review S8);
        any other failure to read it is an OutputError."""
        check_name(name)
        d = self._dir(sub, create=False)
        if d is None:
            return None
        path = d / name
        try:
            fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | getattr(os, "O_CLOEXEC", 0))
        except (FileNotFoundError, NotADirectoryError):
            return None
        except OSError as e:
            if e.errno in (errno.ELOOP, errno.EMLINK, errno.ENXIO, errno.EOPNOTSUPP):
                return None                   # a link (O_NOFOLLOW), or a socket or device
            raise OutputError(f"could not read {path}: {e.strerror or e}") from None
        try:
            st = os.fstat(fd)             # before fdopen, which refuses a directory without closing the fd
            if not stat.S_ISREG(st.st_mode) or st.st_size > max_bytes:
                return None               # a directory, FIFO, socket or device, or too large
            with os.fdopen(fd, "rb", closefd=False) as f:
                return f.read(max_bytes + 1)[:max_bytes].decode("utf-8", "replace")
        except OSError as e:
            raise OutputError(f"could not read {path}: {e.strerror or e}") from None
        finally:
            os.close(fd)

    def lock(self, name: str, text: str) -> int:
        """An exclusive lock on the folder: `name` in it, created if missing and never opened through a link,
        locked with flock and holding `text` (who holds it). The lock lasts until the returned descriptor is
        closed (or the process ends). OutputLocked if another open file holds it."""
        check_name(name)
        d = self.ensure()
        try:
            fd = os.open(d / name, os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW | os.O_NONBLOCK | getattr(os, "O_CLOEXEC", 0),
                         0o644)
        except OSError as e:
            raise OutputError(f"could not open {d / name} to lock the folder ({e.strerror or e}); if it is a link "
                              "or not a file, remove it") from None
        try:
            if not stat.S_ISREG(os.fstat(fd).st_mode):
                raise OutputError(f"{d / name} is not a regular file; remove it")
            try:
                fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                raw = os.pread(fd, 400, 0).decode("ascii", "replace")
                holder = ", ".join(" ".join(ln.split()) for ln in raw.splitlines() if ln.strip())
                raise OutputLocked(d, "".join(ch for ch in holder if " " <= ch <= "~")[:200]) from None
            os.ftruncate(fd, 0)
            os.pwrite(fd, text.encode("ascii", "replace"), 0)
        except BaseException:
            os.close(fd)
            raise
        return fd

    def move(self, name: str, sub: str | None, new_name: str, new_sub: str | None) -> Path:
        """Rename `name` (in `sub`) to `new_name` (in `new_sub`), replacing what is there; a link is moved
        itself, never followed."""
        check_name(name)
        check_name(new_name)
        src = self._dir(sub, create=False)
        if src is None:
            raise OutputError(f"{self.path} has no folder {sub!r}")
        dst = self._dir(new_sub)
        assert dst is not None
        os.replace(src / name, dst / new_name)
        return dst / new_name

    def unlink(self, name: str, sub: str | None = None) -> None:
        """Remove `name` if present (a link is removed itself, never its target)."""
        check_name(name)
        d = self._dir(sub, create=False)
        if d is not None:
            try:
                os.unlink(d / name)
            except FileNotFoundError:
                pass
