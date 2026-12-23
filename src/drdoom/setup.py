"""``drdoom setup``: check the toolchain and, with consent, fetch Ghidra.

Nothing here modifies an existing Ghidra install. The only things written are
``$DRDOOM_HOME/config.toml`` and, after the user agrees, a fresh Ghidra under
``$DRDOOM_HOME/ghidra/``.
"""

from __future__ import annotations

import hashlib
import importlib
import importlib.util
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
from dataclasses import asdict, dataclass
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


def drdoom_command(*args: str) -> str:
    """How to run ``drdoom <args>`` in a terminal, for the way this drdoom was started: the plugin's ``uv run``
    line, ``uv run --project <checkout>`` from a checkout (no ``drdoom`` on PATH then), else plain ``drdoom``."""
    return _uv_command("run", "drdoom", *args) or " ".join(["drdoom", *args])


def sync_command() -> str:
    """The ``uv sync`` that installs drdoom's packages, pyghidra included."""
    return _uv_command("sync") or "uv sync --extra ghidra   # in the drdoom checkout"


def package_manager() -> str:
    """"brew" on macOS, "apt" or "dnf" on Linux when present, else "other": picks the install commands."""
    if sys.platform == "darwin":
        return "brew"
    if sys.platform.startswith("linux"):
        for pm, tool in (("apt", "apt-get"), ("dnf", "dnf")):
            if shutil.which(tool):
                return pm
    return "other"


INSTALL = {
    "clang": {"brew": "brew install llvm", "apt": "sudo apt-get install -y clang",
              "dnf": "sudo dnf install -y clang",
              "other": "install clang from https://releases.llvm.org"},
    "lld": {"brew": "brew install lld", "apt": "sudo apt-get install -y lld",
            "dnf": "sudo dnf install -y lld",
            "other": "install lld (the LLVM linker) from https://releases.llvm.org"},
    "java": {"brew": "brew install --cask temurin@21", "apt": "sudo apt-get install -y openjdk-21-jdk",
             "dnf": "sudo dnf install -y java-21-openjdk-devel",
             "other": "install a JDK 21 from https://adoptium.net, or set JAVA_HOME to one"},
    "bubblewrap": {"brew": "/usr/bin/sandbox-exec is missing: it ships with macOS",
                   "apt": "sudo apt-get install -y bubblewrap", "dnf": "sudo dnf install -y bubblewrap",
                   "other": "install bubblewrap (bwrap) from your distribution"},
    "z3": {"brew": "brew install z3", "apt": "sudo apt-get install -y z3", "dnf": "sudo dnf install -y z3",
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


def check_python() -> Check:
    v = sys.version_info
    ok = v >= (3, 12)
    return Check("Python >= 3.12", ok, f"{v.major}.{v.minor}.{v.micro}",
                 "" if ok else f"uv python install 3.12 && {sync_command()}")


def _find_tool(preferred: str, name: str) -> str | None:
    if os.access(preferred, os.X_OK):
        return preferred
    return shutil.which(name)


def check_clang() -> Check:
    path = _find_tool("/opt/homebrew/opt/llvm/bin/clang", "clang")
    if not path:
        return Check("clang", False, "not found", install_hint("clang"))
    r = _run([path, "--version"])
    ver = _first_line(r.stdout) if r and r.returncode == 0 else "version unknown"
    return Check("clang", True, f"{path} ({ver})")


def check_lld() -> Check:
    path = _find_tool("/opt/homebrew/opt/lld/bin/ld.lld", "ld.lld")
    if not path:
        return Check("ld.lld", False, "not found", install_hint("lld"))
    return Check("ld.lld", True, path)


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
            m = importlib.import_module(mod)
            ver = getattr(m, "__version__", "") or ""
            if not ver and hasattr(m, "get_version_string"):  # z3
                ver = m.get_version_string()
            out.append(Check(f"python module {mod}", True, str(ver)))
        except Exception as e:  # noqa: BLE001 - any import failure is a failed check
            out.append(Check(f"python module {mod}", False, f"{type(e).__name__}: {e}", sync_command()))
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
    rejected = []
    for source, path in candidates:
        hit = resolve_ghidra_dir(path)
        if hit:
            return GhidraFind(hit[0], hit[1], source, rejected)
        rejected.append(f"{source}={path} ({_why_not_ghidra(path)})")
        if source == "--ghidra":
            break  # an explicit path is not silently replaced by another one
    return GhidraFind(None, None, None, rejected)


def _why_not_ghidra(path: Path) -> str:
    path = path.expanduser()
    if not path.exists():
        return "does not exist"
    if not path.is_dir():
        return "is a file, not a folder"
    return "is not a Ghidra folder: no Ghidra/application.properties"


USER_GHIDRA_SOURCES = ("--ghidra", "GHIDRA_INSTALL_DIR")


def wrong_user_ghidra(found: GhidraFind) -> str | None:
    """Which of --ghidra or GHIDRA_INSTALL_DIR the user set to a path that isn't Ghidra, when no Ghidra was
    found: then setup says so instead of offering a download."""
    if found.path is not None:
        return None
    for r in found.rejected:
        source = r.split("=", 1)[0]
        if source in USER_GHIDRA_SOURCES:
            return source
    return None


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


def check_sandbox() -> Check:
    """Whether clang can run in a sandbox here (drdoom refuses to compile without one unless told to)."""
    from drdoom import sandbox
    name = "Compiler sandbox"
    if sandbox.opted_out():
        return Check(name, True, f"off ({sandbox.OPT_OUT_ENV} or --no-sandbox): compiling without a sandbox")
    kind = sandbox.pick()
    if kind != sandbox.NONE:
        detail = (f"{kind}: clang and lld run inside it, so C written for a hostile binary can't read or change "
                  "your files (README: Sandbox)")
        if kind == sandbox.LANDLOCK and shutil.which("bwrap") and not os.environ.get(sandbox.FORCE_ENV):
            detail += (". bubblewrap is installed but does not work here, so this is the Landlock fallback, "
                       "which does not hide whether a file exists")
        return Check(name, True, detail)
    tried = ", ".join(sandbox.candidates()) or "none for this OS"
    note = "drdoom won't compile without one"
    if sys.platform.startswith("linux"):
        note += "; if bwrap is installed, unprivileged user namespaces may be disabled"
    return Check(name, False, f"none works here (tried: {tried}; the probe also needs clang)",
                 sandbox_hint(), note=note)


def sandbox_hint() -> str:
    """The fix when no compiler sandbox works. On macOS sandbox-exec ships with the OS, so when it is there it
    failed, and the hint says why instead of calling it missing."""
    if sys.platform == "darwin" and os.path.exists(SANDBOX_EXEC_PATH):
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
    from drdoom import build, sandbox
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


def run_checks(ghidra_arg: str | None, cfg: _config.Config) -> tuple[list[Check], GhidraFind]:
    checks = [check_python(), check_clang(), check_lld()]
    sdk = check_macos_sdk()
    if sdk:
        checks.append(sdk)
    checks += check_modules()
    found = find_ghidra(ghidra_arg, cfg)
    checks.append(check_java(ghidra_java_min(found.path)))
    checks.append(check_ghidra(found))
    checks.append(check_sandbox())
    checks.append(check_credentials())
    checks.append(check_z3_cli())
    return checks, found


def missing(checks: list[Check]) -> list[Check]:
    """The failed checks that fail `drdoom setup`."""
    return [c for c in checks if not c.ok and not c.optional]


def platform_summary() -> str:
    return f"{platform.system()} {platform.machine()}, Python {platform.python_version()}"
