"""``drdoom setup``: check the toolchain and, with consent, fetch Ghidra.

Nothing here modifies an existing Ghidra install. The only things written are
``$DRDOOM_HOME/config.toml`` and, after the user agrees, a fresh Ghidra under
``$DRDOOM_HOME/ghidra/``.
"""

from __future__ import annotations

import contextlib
import hashlib
import importlib
import importlib.util
import io
import json
import os
import platform
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import urllib.request
import zipfile
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Callable

from drdoom import config as _config

GHIDRA_RELEASE_API = "https://api.github.com/repos/NationalSecurityAgency/ghidra/releases/latest"
ASSET_RE = re.compile(r"^ghidra_.+_PUBLIC_.+\.zip$")
SHA256_RE = re.compile(r"SHA-?256[^0-9A-Fa-f]{0,40}([0-9A-Fa-f]{64})", re.IGNORECASE)
USER_AGENT = "drdoom-setup"

ANT_LOGIN_HINT = "ant auth login   # or set ANTHROPIC_API_KEY"
ANT_INSTALL_HINT = "curl -fsSL https://platform.claude.com/install/ant.sh | sh"

PY_MODULES = ("z3", "pypcode", "unicorn", "lief")
SANDBOX_EXEC_PATH = "/usr/bin/sandbox-exec"


# -- the commands a user can paste --------------------------------------------------


def plugin_root() -> str | None:
    """The plugin's folder when drdoom runs as the Claude Code plugin (plugin.json passes it on)."""
    return os.environ.get("DRDOOM_PLUGIN_ROOT") or os.environ.get("CLAUDE_PLUGIN_ROOT") or None


def checkout_root() -> Path | None:
    """The drdoom checkout this code runs from (``uv sync`` installs it editable), else None."""
    root = Path(__file__).resolve().parents[2]
    return root if (root / "pyproject.toml").is_file() and (root / "src" / "drdoom").is_dir() else None


def _uv_command(verb: str, *args: str) -> str | None:
    """``uv <verb> ... --extra ghidra <args>`` for the plugin's environment or this checkout, else None.
    Every route keeps ``--extra ghidra``: uv syncs exactly, so leaving it out uninstalls pyghidra."""
    root = plugin_root()
    if root:
        venv = os.environ.get("UV_PROJECT_ENVIRONMENT")
        env = f"UV_PROJECT_ENVIRONMENT={shlex.quote(venv)} " if venv else ""
        head = f"{env}uv {verb} --frozen --project {shlex.quote(root)}"
    else:
        checkout = checkout_root()
        if checkout is None:
            return None
        head = f"uv {verb} --project {shlex.quote(str(checkout))}"
    return " ".join([head, "--extra", "ghidra", *args])


def _drdoom_on_path() -> bool:
    """Whether typing ``drdoom`` in a terminal runs this drdoom: the ``drdoom`` on PATH is the script this process
    started from, or sits next to this Python (a venv, pipx or ``uv tool`` install)."""
    hit = shutil.which("drdoom")
    if not hit:
        return False
    real = os.path.realpath(hit)
    if sys.argv and sys.argv[0] and os.path.realpath(sys.argv[0]) == real:
        return True
    return os.path.dirname(real) == os.path.dirname(os.path.abspath(sys.executable))


def drdoom_command(*args: str) -> str:
    """How to run ``drdoom <args>`` in a terminal, for the way this drdoom was started: the plugin's ``uv run``
    line, ``uv run --project <checkout>`` from a checkout (no ``drdoom`` on PATH then), plain ``drdoom`` when
    that is this drdoom, else ``<this python> -m drdoom``."""
    cmd = _uv_command("run", "drdoom", *args)
    if cmd:
        return cmd
    head = "drdoom" if _drdoom_on_path() else f"{shlex.quote(sys.executable)} -m drdoom"
    return " ".join([head, *args])


def sync_command() -> str:
    """The ``uv sync`` that installs drdoom's packages, pyghidra included."""
    return _uv_command("sync") or "uv sync --extra ghidra   # in the drdoom checkout"


def package_manager() -> str:
    """"brew" on macOS; on Linux the first of apt, dnf, pacman, zypper, apk that is present; else "other".
    It picks the install commands."""
    if sys.platform == "darwin":
        return "brew"
    if sys.platform.startswith("linux"):
        for pm, tool in (("apt", "apt-get"), ("dnf", "dnf"), ("pacman", "pacman"), ("zypper", "zypper"),
                         ("apk", "apk")):
            if shutil.which(tool):
                return pm
    return "other"


def _linux_commands(package: str) -> dict[str, str]:
    """The install command for `package` with each Linux package manager drdoom knows."""
    return {"apt": f"sudo apt-get install -y {package}", "dnf": f"sudo dnf install -y {package}",
            "pacman": f"sudo pacman -S --needed {package}", "zypper": f"sudo zypper install -y {package}",
            "apk": f"sudo apk add {package}"}


_DISTROS = {"apt": "Debian, Ubuntu", "dnf": "Fedora, RHEL", "pacman": "Arch", "zypper": "openSUSE",
            "apk": "Alpine"}


def _every_distro(package: str) -> str:
    """One line per common distribution, for a Linux whose package manager wasn't recognised."""
    cmds = _linux_commands(package)
    width = max(len(c) for c in cmds.values())
    return "\n".join(f"{cmds[pm]:<{width}}   # {names}" for pm, names in _DISTROS.items())


INSTALL = {
    "clang": {"brew": "brew install llvm", **_linux_commands("clang"),
              "other": "install clang from https://releases.llvm.org"},
    "lld": {"brew": "brew install lld", **_linux_commands("lld"),
            "other": "install lld (the LLVM linker) from https://releases.llvm.org"},
    # llvm-objdump and llvm-mc (decode_check). Ubuntu 26.04's llvm is 21, but 24.04 LTS's is 18: there, LLVM 21
    # from apt.llvm.org, whose tools live in /usr/lib/llvm-21/bin (build.tool looks on PATH, then beside clang).
    "llvm": {"brew": "brew install llvm   # Xcode's LLVM (Apple LLVM) is not enough",
             **_linux_commands("llvm"),
             "apt": "sudo apt-get install -y llvm   # Ubuntu 26.04 (LLVM 21)\n"
                    "wget -qO- https://apt.llvm.org/llvm.sh | sudo bash -s 21 && sudo apt-get install -y llvm-21"
                    "   # Ubuntu 24.04 LTS (its llvm is 18), Debian\n"
                    "export PATH=/usr/lib/llvm-21/bin:$PATH   # with apt.llvm.org's llvm-21",
             "other": "install LLVM (llvm-objdump and llvm-mc) from https://releases.llvm.org"},
    "java": {"brew": "brew install --cask temurin@21", "apt": "sudo apt-get install -y openjdk-21-jdk",
             "dnf": "sudo dnf install -y java-21-openjdk-devel", "pacman": "sudo pacman -S --needed jdk21-openjdk",
             "zypper": "sudo zypper install -y java-21-openjdk-devel", "apk": "sudo apk add openjdk21",
             "other": "install a JDK 21 from https://adoptium.net, or set JAVA_HOME to one"},
    "bubblewrap": {"brew": "/usr/bin/sandbox-exec is missing: it ships with macOS",
                   **_linux_commands("bubblewrap"), "other": _every_distro("bubblewrap")},
    "z3": {"brew": "brew install z3", **_linux_commands("z3"),
           "other": "uv run z3 FILE   (the z3 command comes with uv sync --extra ghidra)"},
}


JAVA_MIN = 21                 # drdoom's own floor; a newer Ghidra can ask for more (`ghidra_java_min`)
LINUX_JVM_ROOT = Path("/usr/lib/jvm")


def install_hint(tool: str, jdk: int = JAVA_MIN) -> str:
    hint = INSTALL[tool][package_manager()]
    return hint.replace("21", str(jdk)) if tool == "java" else hint


class SetupError(Exception):
    pass


@dataclass
class Check:
    name: str
    ok: bool
    detail: str = ""
    hint: str = ""          # the command(s) that fix a failed check, one per line
    note: str = ""          # when the check matters, e.g. "only needed for drdoom prove"
    optional: bool = False  # a failed optional check doesn't fail `drdoom setup`

    def to_dict(self) -> dict:
        return asdict(self)


def _run(cmd: list[str], timeout: float = 15) -> subprocess.CompletedProcess | None:
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    except (OSError, subprocess.SubprocessError):
        return None


def _first_line(text: str) -> str:
    return text.strip().splitlines()[0] if text.strip() else ""


# -- individual checks -----------------------------------------------------------


ARM64_PYTHON = "cpython-3.12-macos-aarch64"     # uv's name for an arm64 CPython 3.12 on macOS
ROSETTA_DETAIL = (f"this Python runs under Rosetta; use an arm64 Python: `uv venv --python "
                  f"/path/to/arm64/python3.12` or `uv python install {ARM64_PYTHON}`")


def _sysctl_int(name: str) -> int | None:
    """``sysctl -n <name>`` as an int, or None when it can't be read (not a Mac, unknown name)."""
    r = _run(["/usr/sbin/sysctl", "-n", name], timeout=5)
    if not r or r.returncode != 0:
        return None
    try:
        return int(r.stdout.strip())
    except ValueError:
        return None


def under_rosetta() -> bool:
    """Whether this Python is an x86_64 build running on an Apple Silicon Mac. uv can pick its own x86_64 Python
    there; packages with native code (cryptography) then fail to import, and the MCP server crashes on start."""
    if sys.platform != "darwin" or platform.machine() != "x86_64":
        return False
    return _sysctl_int("sysctl.proc_translated") == 1 or _sysctl_int("hw.optional.arm64") == 1


def rosetta_hint() -> str:
    """Rebuild drdoom's environment with an arm64 Python (``uv sync --python`` replaces an environment whose
    Python doesn't match)."""
    cmd = (_uv_command("sync", "--python", ARM64_PYTHON)
           or f"uv sync --python {ARM64_PYTHON} --extra ghidra   # in the drdoom checkout")
    return f"{cmd}\n# uv downloads an arm64 Python 3.12 if it has none, and rebuilds the environment with it"


def check_python() -> Check:
    # pyproject.toml's requires-python is ">=3.12,<3.13": a 3.13 interpreter can't install drdoom either.
    v = sys.version_info
    ver = f"{v.major}.{v.minor}.{v.micro}"
    ok = (v.major, v.minor) == (3, 12)
    if ok and under_rosetta():
        return Check("Python 3.12", False, f"{ver}, x86_64: {ROSETTA_DETAIL}", rosetta_hint())
    return Check("Python 3.12", ok, ver, "" if ok else f"uv python install 3.12 && {sync_command()}")


SERVER_IMPORT = "import drdoom.mcp_server"
SERVER_IMPORT_TIMEOUT = 180     # a first import with no bytecode compiled took 23 s on a loaded machine


def _error_line(stderr: str) -> str:
    """The line of a traceback that says what went wrong: its last line."""
    lines = [ln.strip() for ln in stderr.splitlines() if ln.strip()]
    if not lines:
        return ""
    last = lines[-1]
    kind, sep, _ = last.partition(": ")
    if "incompatible architecture" in last and sep and kind.replace(".", "_").isidentifier():
        return f"{kind}: {_short_line(last)}"      # the library and the CPU it was built for, not every path tried
    return last[:400]


def check_server_import(timeout: float = SERVER_IMPORT_TIMEOUT) -> Check:
    """Import the MCP server in a new process of this same Python, as `drdoom mcp` does: the module checks import
    only a few packages, and a broken one (cryptography under Rosetta) passed them while the server crashed."""
    name = "MCP server imports"
    note = "without them the plugin's server (drdoom mcp) crashes on start"
    try:
        r = subprocess.run([sys.executable, "-c", SERVER_IMPORT], capture_output=True, text=True, timeout=timeout,
                           stdin=subprocess.DEVNULL)
    except subprocess.TimeoutExpired:
        return Check(name, False, f"{SERVER_IMPORT} did not finish in {timeout:g} s", sync_command(), note=note)
    except OSError as e:
        return Check(name, False, f"could not start {sys.executable}: {e}", sync_command(), note=note)
    if r.returncode == 0:
        return Check(name, True, f"{SERVER_IMPORT} works")
    why = _error_line(r.stderr) or f"exit code {r.returncode}"
    if under_rosetta():
        return Check(name, False, f"{why}. {ROSETTA_DETAIL[0].upper()}{ROSETTA_DETAIL[1:]}", rosetta_hint(),
                     note=note)
    return Check(name, False, why, f"{sync_command()}\n{_reinstall_command()}   # if that doesn't fix it",
                 note=note)


def _reinstall_command() -> str:
    return _uv_command("sync", "--reinstall") or "uv sync --extra ghidra --reinstall"


# -- compiled packages ----------------------------------------------------------------
# drdoom.build loads lief, z3 and (through symex) pypcode. A wheel built for the other CPU (an
# x86_64 Python under Rosetta with arm64 wheels) or a broken one makes that import raise, so the checks that need
# drdoom.build import it through native_module(), which turns the failure into a failed row instead of a crash.


class ModuleImportError(Exception):
    """A drdoom module could not be imported because a compiled package under it failed to load."""

    def __init__(self, module: str, error: BaseException):
        super().__init__(f"python module {module} does not import: {import_error_text(error)}")
        self.module = module        # the package that failed (lief, z3, ...), or the drdoom module if unknown
        self.error = error


def wrong_arch(error: BaseException) -> bool:
    """Whether an import failure looks like a wheel built for the other CPU."""
    return under_rosetta() or "incompatible architecture" in str(error)


def _short_line(text: str) -> str:
    """The first line of an error, short: a dlopen error lists every path it tried on one long line, so one for a
    wheel built for the other CPU becomes just the library and that fact."""
    m = re.search(r"incompatible architecture \(have '[^']*', need '[^']*'\)", text)
    if m:
        lib = re.search(r"dlopen\(([^,)]+)", text)
        return f"{os.path.basename(lib.group(1))}: {m.group(0)}" if lib else m.group(0)
    line = _first_line(text) or "(no message)"
    return line if len(line) <= 300 else line[:297] + "..."


def import_error_text(error: BaseException) -> str:
    """The error's type and the first line of its message, short."""
    return f"{type(error).__name__}: {_short_line(str(error))}"


def _quiet_import(name: str):
    """importlib.import_module, with what the package prints while failing (z3 prints every path it tried for
    libz3) kept off the setup report: the failed row says it. A module already loaded is just returned."""
    if sys.modules.get(name) is not None:
        return importlib.import_module(name)        # nothing to print: no redirect of another thread's output
    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
        return importlib.import_module(name)


def import_fix(error: BaseException) -> str:
    """The fix for a package that does not import: an arm64 Python when the CPU looks wrong, else uv sync (and a
    reinstall when the package is there but broken)."""
    if wrong_arch(error):
        return rosetta_hint()
    if isinstance(error, ModuleNotFoundError) or str(error).startswith("No module named"):
        return sync_command()
    return f"{sync_command()}\n{_reinstall_command()}   # if that doesn't fix it"


def _culprit(error: BaseException, default: str) -> tuple[str, BaseException]:
    """Which of PY_MODULES made importing `default` fail, and its own error."""
    name = (getattr(error, "name", None) or "").split(".")[0].lstrip("_")
    if name in PY_MODULES:
        return name, error
    tb = error.__traceback__
    frames = []
    while tb is not None:
        frames.append(tb.tb_frame.f_code.co_filename.replace(os.sep, "/"))
        tb = tb.tb_next
    for filename in reversed(frames):
        for mod in PY_MODULES:
            if f"/{mod}/" in filename or filename.endswith(f"/{mod}.py"):
                return mod, error
    for mod in PY_MODULES:
        if sys.modules.get(mod) is not None:
            continue
        try:
            _quiet_import(mod)
        except Exception as e:  # noqa: BLE001 - any failure names the package
            return mod, e
    return default, error


def native_module(name: str):
    """Import drdoom.<name>, which needs compiled packages. Raises ModuleImportError instead of the import error."""
    full = f"drdoom.{name}"
    try:
        return _quiet_import(full)
    except Exception as e:  # noqa: BLE001 - a broken wheel raises OSError, Z3Exception, ...
        module, error = _culprit(e, full)
        raise ModuleImportError(module, error) from e


def import_failure_check(name: str, e: ModuleImportError, note: str = "") -> Check:
    """The failed row for a check that could not run because a compiled package does not import."""
    return Check(name, False, f"not checked: python module {e.module} does not import "
                 f"({import_error_text(e.error)})", import_fix(e.error), note=note)


def _find_tool(name: str) -> str | None:
    """The copy of an LLVM tool that the build will run (build.tool: Homebrew's LLVM under /opt/homebrew or
    /usr/local, else PATH), or None if there is none. Raises ModuleImportError when drdoom.build can't load."""
    build = native_module("build")
    path = build.tool(name)
    if os.path.isabs(path):
        return path if os.access(path, os.X_OK) else None
    return shutil.which(path)


def check_clang() -> Check:
    try:
        path = _find_tool("clang")
    except ModuleImportError as e:
        return import_failure_check("clang", e)
    if not path:
        return Check("clang", False, "not found", install_hint("clang"))
    r = _run([path, "--version"])
    ver = _first_line(r.stdout) if r and r.returncode == 0 else "version unknown"
    return Check("clang", True, f"{path} ({ver})")


def check_lld() -> Check:
    try:
        path = _find_tool("ld.lld")
    except ModuleImportError as e:
        return import_failure_check("ld.lld", e)
    if not path:
        return Check("ld.lld", False, "not found", install_hint("lld"))
    return Check("ld.lld", True, path)


def _llvm_versions(tested) -> str:
    """decode_check.LLVM_TESTED as text: "LLVM 21 or 23"."""
    v = [str(x) for x in sorted(tested)]
    return "LLVM " + (v[0] if len(v) == 1 else ", ".join(v[:-1]) + " or " + v[-1])


def _llvm_disasm_note(tested) -> str:
    want = f" from {_llvm_versions(tested)}" if tested else ""
    return (f"proofs need llvm-objdump and llvm-mc{want}; without them every proof is UNKNOWN "
            "(LLVM's disassembler could not cross-check the code)")


def _llvm_version(path: str) -> str:
    """The LLVM version `path --version` prints ("LLVM 23.1.1", "Apple LLVM 17.0.0"), else its first line."""
    r = _run([path, "--version"])
    if not r or r.returncode != 0:
        return "version unknown"
    m = re.search(r"((?:Apple )?LLVM) version (\S+)", r.stdout)
    return f"{m.group(1)} {m.group(2)}" if m else (_first_line(r.stdout) or "version unknown")


def _check_llvm_disasm(name: str) -> Check:
    """llvm-objdump or llvm-mc, the copy decode_check runs, accepted only if decode_check._tool accepts its
    version (decode_check.LLVM_TESTED): with any other, every proof comes back UNKNOWN."""
    tested = None
    try:
        dc = native_module("decode_check")
        tested = dc.LLVM_TESTED
        path = _find_tool(name)
    except ModuleImportError as e:
        return import_failure_check(name, e, note=_llvm_disasm_note(tested))
    note = _llvm_disasm_note(tested)
    if not path:
        return Check(name, False, "not found", install_hint("llvm"), note=note)
    ver = _llvm_version(path)
    try:
        dc._tool(name)
    except Exception as e:  # noqa: BLE001 - Unavailable, or anything else: proofs would refuse
        return Check(name, False, f"{path} ({ver}): {_short_line(str(e))}", install_hint("llvm"), note=note)
    return Check(name, True, f"{path} ({ver})")


def check_llvm_objdump() -> Check:
    return _check_llvm_disasm("llvm-objdump")


def check_llvm_mc() -> Check:
    return _check_llvm_disasm("llvm-mc")


def check_macos_sdk() -> Check | None:
    if sys.platform != "darwin":
        return None
    r = _run(["xcrun", "--show-sdk-path"])
    if r and r.returncode == 0 and r.stdout.strip():
        return Check("macOS SDK", True, r.stdout.strip())
    return Check("macOS SDK", False, "xcrun --show-sdk-path failed", "xcode-select --install")


def check_modules() -> list[Check]:
    out = []
    for mod in PY_MODULES:
        try:
            m = _quiet_import(mod)
            ver = getattr(m, "__version__", "") or ""
            if not ver and hasattr(m, "get_version_string"):  # z3
                ver = m.get_version_string()
            out.append(Check(f"python module {mod}", True, str(ver)))
        except Exception as e:  # noqa: BLE001 - any import failure is a failed check
            out.append(Check(f"python module {mod}", False, import_error_text(e), import_fix(e)))
    # Only find it: importing pyghidra is not needed to know it's installed.
    if importlib.util.find_spec("pyghidra") is not None:
        out.append(Check("python module pyghidra", True, "installed"))
    else:
        out.append(Check("python module pyghidra", False, "not installed",
                         sync_command(), note="the ghidra extra: runs Ghidra's decompiler"))
    return out


def check_z3_cli() -> Check:
    """The z3 command re-checks certificates by hand (z3 FILE.smt2); drdoom itself uses the Python module."""
    path = shutil.which("z3")
    if not path:
        return Check("z3 command", False, "not on PATH", install_hint("z3"),
                     note="optional: only to re-check certificates by hand", optional=True)
    r = _run([path, "--version"])
    m = re.search(r"\d+\.\d+\.\d+", r.stdout) if r and r.returncode == 0 else None
    return Check("z3 command", True, f"{path} ({m.group(0) if m else 'version unknown'})", optional=True)


_JAVA_VER_RE = re.compile(r'version "(\d+)(?:\.(\d+))?')


def java_major(java: str) -> int | None:
    r = _run([java, "-version"])
    if not r or r.returncode != 0:
        return None
    m = _JAVA_VER_RE.search(r.stderr + r.stdout)
    if not m:
        return None
    major = int(m.group(1))
    if major == 1 and m.group(2):  # "1.8" style
        major = int(m.group(2))
    return major


def ghidra_java_min(install: Path | None) -> int:
    """The oldest JDK the Ghidra at `install` starts with (``application.java.min``), at least JAVA_MIN."""
    if install is not None:
        try:
            text = (install / "Ghidra" / "application.properties").read_text(errors="replace")
        except OSError:
            text = ""
        m = re.search(r"^application\.java\.min=(\d+)\s*$", text, re.M)
        if m:
            return max(JAVA_MIN, int(m.group(1)))
    return JAVA_MIN


def check_java(minimum: int = JAVA_MIN) -> Check:
    name = f"JDK {minimum}+"
    hint = install_hint("java", minimum)
    candidates: list[tuple[str, str]] = []
    if os.environ.get("JAVA_HOME"):
        candidates.append(("JAVA_HOME", str(Path(os.environ["JAVA_HOME"]) / "bin" / "java")))
    if sys.platform == "darwin" and os.access("/usr/libexec/java_home", os.X_OK):
        r = _run(["/usr/libexec/java_home", "-v", f"{minimum}+"])
        if r and r.returncode == 0 and r.stdout.strip():
            candidates.append(("java_home", str(Path(r.stdout.strip()) / "bin" / "java")))
    which = shutil.which("java")
    if which:
        candidates.append(("PATH", which))
    if sys.platform.startswith("linux"):
        # Ghidra's launcher also searches the system's JVM folder when JAVA_HOME and PATH are too old.
        jvms = {os.path.realpath(p): str(p) for p in sorted(LINUX_JVM_ROOT.glob("*/bin/java"))}   # aliases once
        candidates += [(str(LINUX_JVM_ROOT), p) for p in jvms.values()]
    seen = []
    for source, java in candidates:
        major = java_major(java)
        if major is not None and major >= minimum:
            return Check(name, True, f"Java {major} ({java}, via {source})")
        if major is not None:
            seen.append(f"{source}: Java {major}")
        elif source == "PATH" and sys.platform == "darwin" and os.path.realpath(java) == "/usr/bin/java":
            # Apple's /usr/bin/java only says "Unable to locate a Java Runtime" when no JDK is installed.
            seen.append("no JDK is installed (/usr/bin/java is Apple's stub, not a JDK)")
        else:
            seen.append(f"{source}: {java} did not run")
    detail = "; ".join(seen) if seen else "no java found"
    return Check(name, False, detail, hint, note="Ghidra needs it")


# -- disk space --------------------------------------------------------------------


MIN_FREE_BYTES = 2_000_000_000   # about 2 GB: Ghidra's projects and temporary files; on a full disk Ghidra fails
                                 # with an error that doesn't say why
DISK_HINT = ("# free some space on that disk, or put drdoom's folders on another one:\n"
             "export DRDOOM_GHIDRA_PROJECTS=/path/on/another/disk/ghidra-projects   # Ghidra's projects\n"
             "export TMPDIR=/path/on/another/disk/tmp                                # temporary files")


def _disk(path: Path) -> tuple[int, int]:
    """(device, free bytes) of the disk that holds `path`."""
    return path.stat().st_dev, shutil.disk_usage(path).free


def _nearest_existing(path: Path) -> Path:
    for p in (path, *path.parents):
        if p.exists():
            return p
    return path


def _gb(n: int) -> str:
    return f"{n / 1e9:.1f} GB"


def _free_space(paths) -> list[tuple[Path, int]]:
    """(folder, free bytes) for each disk the folders are on, in order; a folder that doesn't exist yet is
    measured at its nearest parent that does. Folders that can't be measured are left out."""
    seen: set[int] = set()
    out = []
    for p in paths:
        p = Path(p).expanduser()
        try:
            dev, free = _disk(_nearest_existing(p))
        except OSError:
            continue
        if dev not in seen:
            seen.add(dev)
            out.append((p, free))
    return out


def disk_space_problem(paths, minimum: int = MIN_FREE_BYTES) -> str | None:
    """What to tell the user when a disk holding one of `paths` has less than `minimum` bytes free, else None.
    Run before Ghidra analysis (with ghidra_work_folders()) and by drdoom setup."""
    low = [f"{p} has {_gb(free)} free" for p, free in _free_space(paths) if free < minimum]
    if not low:
        return None
    return (f"not enough free disk space for Ghidra: {'; '.join(low)}. Ghidra needs about {minimum / 1e9:g} GB "
            "there for its projects and temporary files, and on a full disk it fails with an error that doesn't "
            "say why. Free some space on that disk, or set DRDOOM_GHIDRA_PROJECTS (Ghidra's projects) or TMPDIR "
            "(temporary files) to a folder on another disk.")


def ghidra_work_folders() -> list[Path]:
    """The folders Ghidra analysis writes to: drdoom's Ghidra project folder and the temp folder."""
    folders = []
    try:
        folders.append(_config.ghidra_project_root())
    except (OSError, RuntimeError, ValueError):
        pass          # analysis reports that itself
    folders.append(Path(tempfile.gettempdir()))
    return folders


def check_disk_space() -> Check:
    """Room for Ghidra's projects, temporary files and a Ghidra download (drdoom's home)."""
    folders = [*ghidra_work_folders(), _config.home()]
    problem = disk_space_problem(folders)
    if problem:
        return Check("Disk space", False, problem, DISK_HINT)
    measured = _free_space(folders)
    return Check("Disk space", True, ", ".join(f"{_gb(free)} free in {p}" for p, free in measured) or "not measured")


# -- Ghidra ------------------------------------------------------------------------


def ghidra_version(install: Path) -> str | None:
    """``application.version`` if ``install`` is a Ghidra install dir, else None."""
    props = install / "Ghidra" / "application.properties"
    if not props.is_file():
        return None
    version = "unknown"
    for line in props.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if line.startswith("application.version="):
            version = line.split("=", 1)[1].strip() or "unknown"
    return version


def resolve_ghidra_dir(path: Path) -> tuple[Path, str] | None:
    """Validate ``path`` (or its single Ghidra child dir, for an unzip parent)."""
    path = path.expanduser()
    v = ghidra_version(path)
    if v:
        return path.resolve(), v
    if path.is_dir():
        hits = [(c, ghidra_version(c)) for c in sorted(path.iterdir()) if c.is_dir()]
        hits = [(c, v) for c, v in hits if v]
        if len(hits) == 1:
            return hits[0][0].resolve(), hits[0][1]
    return None


@dataclass
class GhidraFind:
    path: Path | None
    version: str | None
    source: str | None
    rejected: list[str]
    # (source, path, why) for each path that was tried and isn't a Ghidra install, in the order tried
    bad: list[tuple[str, Path, str]] = field(default_factory=list)


def managed_ghidra_root() -> Path:
    return _config.home() / "ghidra"


def find_ghidra(ghidra_arg: str | None, cfg: _config.Config) -> GhidraFind:
    """Search, in order: --ghidra, GHIDRA_INSTALL_DIR, config, $DRDOOM_HOME/ghidra/*."""
    candidates: list[tuple[str, Path]] = []
    if ghidra_arg:
        candidates.append(("--ghidra", Path(ghidra_arg)))
    if os.environ.get("GHIDRA_INSTALL_DIR"):
        candidates.append(("GHIDRA_INSTALL_DIR", Path(os.environ["GHIDRA_INSTALL_DIR"])))
    if cfg.ghidra_dir:
        candidates.append(("config ghidra_dir", Path(cfg.ghidra_dir)))
    root = managed_ghidra_root()
    if root.is_dir():
        for child in sorted(root.iterdir(), reverse=True):
            if child.is_dir() and not child.name.startswith("."):
                candidates.append((str(root), child))
    rejected: list[str] = []
    bad: list[tuple[str, Path, str]] = []
    for source, path in candidates:
        hit = resolve_ghidra_dir(path)
        if hit:
            return GhidraFind(hit[0], hit[1], source, rejected, bad)
        why = _why_not_ghidra(path)
        rejected.append(f"{source}={path} ({why})")
        bad.append((source, path, why))
        if source == "--ghidra":
            break  # an explicit path is not silently replaced by another one
    return GhidraFind(None, None, None, rejected, bad)


def _why_not_ghidra(path: Path) -> str:
    path = path.expanduser()
    if not path.exists():
        return "does not exist"
    if not path.is_dir():
        return "is a file, not a folder"
    return "is not a Ghidra folder: no Ghidra/application.properties"


USER_GHIDRA_SOURCES = ("--ghidra", "GHIDRA_INSTALL_DIR")
CONFIG_GHIDRA_SOURCE = "config ghidra_dir"


def wrong_user_ghidra(found: GhidraFind) -> str | None:
    """Which of --ghidra or GHIDRA_INSTALL_DIR the user set to a path that isn't Ghidra, when no Ghidra was
    found: then setup says so instead of offering a download."""
    if found.path is not None:
        return None
    for source, _path, _why in found.bad:
        if source in USER_GHIDRA_SOURCES:
            return source
    return None


def wrong_config_ghidra(found: GhidraFind, cfg: _config.Config) -> str | None:
    """When no Ghidra was found and the config's ghidra_dir isn't one: "user" if the user set that line, "setup"
    if an earlier drdoom setup saved it (and may replace it). Else None."""
    if found.path is not None or not any(source == CONFIG_GHIDRA_SOURCE for source, _, _ in found.bad):
        return None
    return "setup" if cfg.ghidra_dir == cfg.ghidra_dir_saved_by_setup else "user"


def ghidra_setting_problems(found: GhidraFind, cfg: _config.Config) -> list[str]:
    """One message for each Ghidra path the user gave (--ghidra, GHIDRA_INSTALL_DIR, the config's ghidra_dir)
    that isn't a Ghidra install: what is wrong with it and how to fix it. setup prints them after the check
    list, before any download question. A wrong config line next to a Ghidra that was found is left to
    remember_ghidra's message."""
    out = []
    for source, path, why in found.bad:
        if source == "--ghidra":
            out.append(f"--ghidra {path} {why}. Give the Ghidra folder (the one that holds "
                       "Ghidra/application.properties, or the folder it was unzipped into), or leave --ghidra out "
                       "to have setup offer a download.")
        elif source == "GHIDRA_INSTALL_DIR":
            msg = f"GHIDRA_INSTALL_DIR is set to {path}, which {why}"
            if found.path is None:
                msg += (", so setup doesn't offer a download over it. Point it at your Ghidra folder (`export "
                        "GHIDRA_INSTALL_DIR=/path/to/ghidra_<version>_PUBLIC`), or remove it (`unset "
                        f"GHIDRA_INSTALL_DIR`) and run `{drdoom_command('setup')}` again to download one.")
            else:
                msg += (f": drdoom skips it and uses {found.path}. Point it at a Ghidra folder, or remove it "
                        "(`unset GHIDRA_INSTALL_DIR`).")
            out.append(msg)
        elif source == CONFIG_GHIDRA_SOURCE and found.path is None:
            where = _config.config_path()
            if wrong_config_ghidra(found, cfg) == "setup":
                out.append(f"ghidra_dir = {path} in {where} {why} (an earlier drdoom setup saved it). Setup "
                           "replaces it with the Ghidra it downloads.")
            else:
                out.append(f"ghidra_dir = {path} in {where} {why}. Fix that line, or run "
                           f"`{drdoom_command('setup', '--ghidra', '/path/to/ghidra')}` to use a Ghidra you have. "
                           "A download leaves your line as it is.")
    return out


def check_ghidra(found: GhidraFind) -> Check:
    if found.path:
        return Check("Ghidra", True, f"{found.version} at {found.path} (via {found.source})")
    detail = "; ".join(found.rejected) if found.rejected else "not found"
    hint = (f"{drdoom_command('setup', '--yes')}   # downloads the latest Ghidra release\n"
            f"{drdoom_command('setup', '--ghidra', '/path/to/ghidra')}   # or use one you already have\n"
            "# no network access to github.com? download the ghidra_*_PUBLIC_*.zip from\n"
            "# https://github.com/NationalSecurityAgency/ghidra/releases, unzip it, and use --ghidra")
    if wrong_user_ghidra(found) == "GHIDRA_INSTALL_DIR":
        hint = ("# GHIDRA_INSTALL_DIR is set to a path that isn't Ghidra: fix it, or unset it\n"
                "unset GHIDRA_INSTALL_DIR\n" + hint)
    return Check("Ghidra", False, detail, hint)


def _source_text(source: str | None) -> str:
    if source == "--ghidra":
        return "from --ghidra"
    if source == "download":
        return "downloaded"
    if source and source.startswith("/"):
        return f"found in {source}"
    return f"found via {source}"


@dataclass
class ConfigUpdate:
    saved: bool
    message: str = ""     # what was saved, or why the config was left as it is; "" when nothing to say


def remember_ghidra(cfg: _config.Config, found: GhidraFind, explicit: bool) -> ConfigUpdate:
    """Save the Ghidra that setup found or downloaded as the config's ghidra_dir, so the plugin's MCP server
    (started by Claude Code, which may not see GHIDRA_INSTALL_DIR) and `drdoom mcp` find it.

    `explicit` (--ghidra) always saves, and the path then counts as the user's. Otherwise only an empty
    ghidra_dir, or one an earlier setup saved and nobody has edited since, is replaced: a path the user set
    is never overwritten, even one that is not a Ghidra install."""
    if found.path is None:
        return ConfigUpdate(False)
    new, where = str(found.path), _config.config_path()
    old = cfg.ghidra_dir
    old_hit = resolve_ghidra_dir(Path(old)) if old else None
    same = old_hit is not None and old_hit[0] == found.path
    by_setup = old is not None and old == cfg.ghidra_dir_saved_by_setup
    if explicit:
        if same and cfg.ghidra_dir_saved_by_setup is None:
            return ConfigUpdate(False)
        cfg.ghidra_dir, cfg.ghidra_dir_saved_by_setup = new, None
        _config.save(cfg)
        return ConfigUpdate(True, f"Saved ghidra_dir = {new} to {where} (from --ghidra).")
    if same:
        return ConfigUpdate(False)
    how = _source_text(found.source)
    if old is None or by_setup:
        cfg.ghidra_dir = cfg.ghidra_dir_saved_by_setup = new
        _config.save(cfg)
        if old is None:
            return ConfigUpdate(True, f"Saved ghidra_dir = {new} to {where} ({how}), so the plugin and drdoom mcp "
                                      "find Ghidra without GHIDRA_INSTALL_DIR.")
        return ConfigUpdate(True, f"Updated ghidra_dir in {where}: {old} -> {new} ({how}; an earlier drdoom setup "
                                  "had saved the old one).")
    msg = f"Kept ghidra_dir = {old} in {where}: you set it, so drdoom setup doesn't change it."
    if old_hit is None:
        msg += f" It is not a Ghidra install, so drdoom skips it and uses {new} ({how})."
    else:
        msg += (f" This run uses {new} ({how}); the plugin and drdoom mcp use the config's one unless they see "
                "GHIDRA_INSTALL_DIR.")
    msg += f" To save {new} instead, run `{drdoom_command('setup', '--ghidra', shlex.quote(new))}`."
    return ConfigUpdate(False, msg)


# -- credentials -------------------------------------------------------------------


def ant_has_active_credential(status_output: str) -> bool:
    """True if the ``Credentials`` block of ``ant auth status`` has an (active) row."""
    lines = status_output.splitlines()
    in_block = False
    for line in lines:
        if line.strip().lower().startswith("credentials"):
            in_block = True
            continue
        if in_block:
            if not line.strip():
                break
            if "(active)" in line:
                return True
    return False


CREDENTIALS_NOTE = "only needed for drdoom prove; the plugin and drdoom mcp don't use them"


def check_credentials() -> Check:
    """Optional: only the standalone `drdoom prove` calls the Claude API (it checks again before a run), so
    their absence must not fail `drdoom setup` for plugin and `drdoom mcp` users."""
    c = _check_credentials()
    if not c.ok:
        c.note = CREDENTIALS_NOTE
        c.optional = True
    return c


# -- compiler sandbox ----------------------------------------------------------------


NO_SANDBOX_EFFECT = ("without one drdoom won't compile: every drdoom_prove in the plugin returns SETUP_ERROR "
                     "and drdoom prove stops")
LANDLOCK_EFFECT = ("without it drdoom uses Landlock: the same file rules, but no namespaces, so the compiler can "
                   "still see which files exist outside its folder (not read them)")
APPARMOR_FIX = "sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0"


def _bwrap_installed() -> bool:
    return shutil.which("bwrap") is not None


def _sandbox_probe_tool() -> str | None:
    """The clang the sandbox probe runs (the probe fails without one)."""
    from drdoom import sandbox
    return sandbox._probe_tool()


def _sandbox_exec_present() -> bool:
    return os.path.exists(SANDBOX_EXEC_PATH)


def _userns_blocked_by_apparmor() -> bool:
    """Ubuntu 23.10+ blocks the unprivileged user namespaces bubblewrap needs through AppArmor."""
    from drdoom import sandbox
    return sandbox._sysctl("kernel/apparmor_restrict_unprivileged_userns") == "1"


def check_sandbox() -> Check:
    """Whether clang can run in a sandbox here (drdoom refuses to compile without one unless told to)."""
    from drdoom import sandbox
    name = "Compiler sandbox"
    if sandbox.opted_out():
        return Check(name, True, f"off ({sandbox.OPT_OUT_ENV} or --no-sandbox): compiling without a sandbox")
    # The probe compiles with build's clang: without drdoom.build it would fail quietly and (cached) say no
    # sandbox works, so the import is checked first.
    try:
        native_module("build")
    except ModuleImportError as e:
        return import_failure_check(name, e, note=NO_SANDBOX_EFFECT)
    kind = sandbox.pick()
    if kind != sandbox.NONE:
        detail = (f"{kind}: clang and lld run inside it, so C written for a hostile binary can't read or change "
                  "your files (README: Sandbox)")
        if kind == sandbox.LANDLOCK and shutil.which("bwrap") and not os.environ.get(sandbox.FORCE_ENV):
            detail += (". bubblewrap is installed but does not work here, so this is the Landlock fallback, "
                       "which does not hide whether a file exists")
        return Check(name, True, detail)
    tried = ", ".join(sandbox.candidates()) or "none for this OS"
    if not _sandbox_probe_tool():
        return Check(name, False, f"not tested: the test compiles with clang, which was not found (tried: {tried})",
                     install_hint("clang"), note=NO_SANDBOX_EFFECT)
    if not sys.platform.startswith("linux"):
        if sys.platform == "darwin" and _sandbox_exec_present():
            return Check(name, False, f"none works here: {tried} is present but failed to run clang",
                         sandbox_hint(), note=NO_SANDBOX_EFFECT)
        return Check(name, False, f"none works here (tried: {tried})", sandbox_hint(), note=NO_SANDBOX_EFFECT)
    if not _bwrap_installed():
        landlock = "" if sandbox.landlock_abi() else "; Landlock, the fallback, needs Linux 5.13 or newer"
        return Check(name, False, f"none works here: bubblewrap is not installed{landlock} (tried: {tried})",
                     install_hint("bubblewrap"), note=NO_SANDBOX_EFFECT)
    if _userns_blocked_by_apparmor():
        return Check(name, False, "bubblewrap is installed, but AppArmor blocks the unprivileged user namespaces it "
                     f"needs, as on Ubuntu 23.10+ (tried: {tried})",
                     "# give /usr/bin/bwrap an AppArmor profile that allows userns (README, Sandbox)\n"
                     f"# or, system-wide (turns this Ubuntu protection off for every program): {APPARMOR_FIX}",
                     note=NO_SANDBOX_EFFECT)
    return Check(name, False, f"none works here: bubblewrap is installed but failed (tried: {tried})",
                 "# bubblewrap is installed but does not work here; this shows why:\n"
                 "bwrap --unshare-all --ro-bind / / true",
                 note="unprivileged user namespaces are probably disabled (README, Sandbox); " + NO_SANDBOX_EFFECT)


def check_bubblewrap(kind: str) -> Check | None:
    """On Linux with a working sandbox but no bubblewrap, an optional row suggesting it (Landlock is weaker)."""
    if not sys.platform.startswith("linux") or _bwrap_installed():
        return None
    from drdoom import sandbox
    if kind != sandbox.LANDLOCK:
        return None
    return Check("bubblewrap", False, "not installed", install_hint("bubblewrap"), note=LANDLOCK_EFFECT,
                 optional=True)


def sandbox_checks() -> list[Check]:
    """The sandbox row, plus the optional bubblewrap suggestion on Linux when only Landlock works."""
    from drdoom import sandbox
    main = check_sandbox()
    extra = check_bubblewrap(sandbox.pick()) if main.ok and not sandbox.opted_out() else None
    return [main] + ([extra] if extra else [])


def sandbox_hint() -> str:
    """The fix when no compiler sandbox works. On macOS sandbox-exec ships with the OS, so when it is there it
    failed, and the hint says why instead of calling it missing."""
    if sys.platform == "darwin" and _sandbox_exec_present():
        return f"{SANDBOX_EXEC_PATH} is there but failed: {sandbox_exec_failure()}"
    if sys.platform == "darwin":
        return f"{SANDBOX_EXEC_PATH} is missing: it ships with macOS"
    if sys.platform.startswith("linux") and shutil.which("bwrap"):
        from drdoom import sandbox
        if sandbox._sysctl("kernel/apparmor_restrict_unprivileged_userns") == "1":
            return ("# bubblewrap is installed, but AppArmor blocks the user namespaces it needs (Ubuntu 23.10+)\n"
                    "# give /usr/bin/bwrap an AppArmor profile with `userns,` (README: Sandbox)")
        return ("# bubblewrap is installed but does not work here; this shows why:\n"
                "bwrap --unshare-all --ro-bind / / true")
    return install_hint("bubblewrap")


def sandbox_exec_failure() -> str:
    """Why sandbox-exec, which is present, failed drdoom's probe: no clang to probe with, sandbox-exec unable
    to apply any profile (as inside another sandbox), or clang failing under drdoom's profile."""
    from drdoom import sandbox
    try:
        build = native_module("build")
    except ModuleImportError as e:
        return f"not checked: {e}"
    cc = build.clang()
    if not ((os.path.isabs(cc) and os.path.exists(cc)) or shutil.which(cc)):
        return "the check runs clang inside it, and clang was not found"
    r = _run([SANDBOX_EXEC_PATH, "-p", "(version 1)(allow default)", "/usr/bin/true"])
    if r is None:
        return "it could not be started"
    if r.returncode != 0:
        why = _first_line(r.stderr) or f"exit code {r.returncode}"
        return f"it can't apply a sandbox here ({why}); is drdoom itself running inside another sandbox?"
    with tempfile.TemporaryDirectory(prefix="drdoom-sbx-") as work:
        src = Path(work) / "ok.c"
        src.write_text("int f(void) { return 1; }\n")
        try:
            argv, pre, env, cwd = sandbox.prepare(sandbox.SANDBOX_EXEC, [cc, "-fsyntax-only", "-ffreestanding",
                                                                       str(src)], Path(work))
            p = subprocess.run(argv, capture_output=True, text=True, stdin=subprocess.DEVNULL, preexec_fn=pre,
                               env=env, cwd=cwd, timeout=30)
        except (OSError, subprocess.SubprocessError) as e:
            return f"clang could not be started inside it ({e})"
    if p.returncode != 0:
        return f"clang failed inside drdoom's sandbox profile ({_first_line(p.stderr) or p.returncode})"
    return "clang runs inside it, but the linker (ld.lld) or the file-access check failed"


def _check_credentials() -> Check:
    name = "Claude credentials"
    for var in ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN"):
        if os.environ.get(var):
            return Check(name, True, f"{var} is set")
    ant = shutil.which("ant")
    if not ant:
        return Check(name, False, "no ANTHROPIC_API_KEY and no ant CLI",
                     f"{ANT_INSTALL_HINT}\n{ANT_LOGIN_HINT}")
    r = _run([ant, "auth", "status"], timeout=20)
    # Don't trust the exit code: read the Credentials block.
    if r and ant_has_active_credential(r.stdout + "\n" + r.stderr):
        return Check(name, True, "ant auth status shows an active credential")
    return Check(name, False, "ant auth status shows no active credential", ANT_LOGIN_HINT)


# -- Ghidra download ---------------------------------------------------------------


def _http_get_json(url: str) -> dict:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT,
                                               "Accept": "application/vnd.github+json"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)


def _http_download(url: str, dest: Path,
                   progress: Callable[[int, int | None], None] | None = None) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=60) as resp, dest.open("wb") as f:
        total = resp.headers.get("Content-Length")
        total_n = int(total) if total and total.isdigit() else None
        done = 0
        while chunk := resp.read(1 << 20):
            f.write(chunk)
            done += len(chunk)
            if progress:
                progress(done, total_n)


@dataclass
class ReleaseAsset:
    tag: str
    name: str
    url: str
    size: int
    sha256s: set[str]


def latest_release_asset() -> ReleaseAsset:
    rel = _http_get_json(GHIDRA_RELEASE_API)
    zips = [a for a in rel.get("assets", []) if ASSET_RE.match(a.get("name", ""))]
    if len(zips) != 1:
        raise SetupError(f"expected one ghidra_*_PUBLIC_*.zip asset in {rel.get('tag_name')}, "
                         f"found {len(zips)}")
    a = zips[0]
    hashes = {h.lower() for h in SHA256_RE.findall(rel.get("body") or "")}
    return ReleaseAsset(rel.get("tag_name", "?"), a["name"], a["browser_download_url"],
                        int(a.get("size") or 0), hashes)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        while chunk := f.read(1 << 20):
            h.update(chunk)
    return h.hexdigest()


def _safe_extract(zpath: Path, dest: Path) -> None:
    dest = dest.resolve()
    with zipfile.ZipFile(zpath) as zf:
        for info in zf.infolist():
            target = (dest / info.filename).resolve()
            if not target.is_relative_to(dest):
                raise SetupError(f"refusing unsafe path in zip: {info.filename}")
            mode = (info.external_attr >> 16) & 0o170000
            if mode == 0o120000:
                raise SetupError(f"refusing symlink in zip: {info.filename}")
            if info.is_dir():
                target.mkdir(parents=True, exist_ok=True)
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            with zf.open(info) as src, target.open("wb") as out:
                shutil.copyfileobj(src, out)
            perm = (info.external_attr >> 16) & 0o777
            if perm:
                os.chmod(target, perm)


def install_ghidra(asset: ReleaseAsset,
                   progress: Callable[[int, int | None], None] | None = None) -> tuple[Path, str]:
    """Download ``asset``, verify its SHA-256 against the release notes, unzip it.

    Returns (install dir, version). Raises SetupError without installing anything
    if the release publishes no hash or the hash does not match.
    """
    if not asset.sha256s:
        raise SetupError(f"release {asset.tag} publishes no SHA-256; refusing to install")
    root = managed_ghidra_root()
    root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="drdoom-ghidra-") as td:
        zpath = Path(td) / asset.name
        _http_download(asset.url, zpath, progress)
        digest = sha256_file(zpath)
        if digest not in asset.sha256s:
            raise SetupError(f"SHA-256 mismatch for {asset.name}: got {digest}, release notes "
                             f"list {', '.join(sorted(asset.sha256s))}; refusing to install")
        staging = Path(tempfile.mkdtemp(prefix=".staging-", dir=root))
        try:
            _safe_extract(zpath, staging)
            hit = resolve_ghidra_dir(staging)
            if not hit:
                raise SetupError(f"{asset.name} does not contain a Ghidra install")
            extracted, version = hit
            final = root / extracted.name
            if final.exists():
                existing = resolve_ghidra_dir(final)
                if existing:
                    return existing
                raise SetupError(f"{final} exists and is not a Ghidra install; remove it first")
            extracted.rename(final)
        finally:
            shutil.rmtree(staging, ignore_errors=True)
    return final.resolve(), version


# -- whole report ------------------------------------------------------------------


def _guarded(name: str, check: Callable[[], Check | list[Check] | None]) -> list[Check]:
    """Run one check; a check that raises becomes its failed row, so `drdoom setup` reports rows and never a
    traceback."""
    try:
        got = check()
    except ModuleImportError as e:
        return [import_failure_check(name, e)]
    except Exception as e:  # noqa: BLE001 - a crashing check is a failed check
        return [Check(name, False, f"the check failed: {import_error_text(e)}",
                      f"{sync_command()}\n{_reinstall_command()}   # if that doesn't fix it")]
    if got is None:
        return []
    return got if isinstance(got, list) else [got]


def run_checks(ghidra_arg: str | None, cfg: _config.Config) -> tuple[list[Check], GhidraFind]:
    checks = _guarded("Python 3.12", check_python)
    checks += _guarded("clang", check_clang)
    checks += _guarded("ld.lld", check_lld)
    checks += _guarded("llvm-objdump", check_llvm_objdump)
    checks += _guarded("llvm-mc", check_llvm_mc)
    checks += _guarded("macOS SDK", check_macos_sdk)
    checks += _guarded("Python modules", check_modules)
    checks += _guarded("MCP server imports", check_server_import)
    found = find_ghidra(ghidra_arg, cfg)
    checks += _guarded(f"JDK {JAVA_MIN}+", lambda: check_java(ghidra_java_min(found.path)))
    checks += _guarded("Ghidra", lambda: check_ghidra(found))
    checks += _guarded("Compiler sandbox", sandbox_checks)
    checks += _guarded("Disk space", check_disk_space)
    checks += _guarded("Claude credentials", check_credentials)
    checks += _guarded("z3 command", check_z3_cli)
    return checks, found


def missing(checks: list[Check]) -> list[Check]:
    """The failed checks that fail `drdoom setup`."""
    return [c for c in checks if not c.ok and not c.optional]


def platform_summary() -> str:
    return f"{platform.system()} {platform.machine()}, Python {platform.python_version()}"
