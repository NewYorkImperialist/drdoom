"""``drdoom setup``: check the toolchain and, with consent, fetch Ghidra.

Nothing here modifies an existing Ghidra install. The only things written are
``$DRDOOM_HOME/config.toml`` and, after the user agrees, a fresh Ghidra under
``$DRDOOM_HOME/ghidra/``.
"""

from __future__ import annotations

import hashlib
import importlib
import json
import os
import platform
import re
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


class SetupError(Exception):
    pass


@dataclass
class Check:
    name: str
    ok: bool
    detail: str = ""
    hint: str = ""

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
                 "" if ok else "uv python install 3.12 && uv sync")


def _find_tool(preferred: str, name: str) -> str | None:
    if os.access(preferred, os.X_OK):
        return preferred
    return shutil.which(name)


def check_clang() -> Check:
    path = _find_tool("/opt/homebrew/opt/llvm/bin/clang", "clang")
    if not path:
        return Check("clang", False, "not found", "brew install llvm")
    r = _run([path, "--version"])
    ver = _first_line(r.stdout) if r and r.returncode == 0 else "version unknown"
    return Check("clang", True, f"{path} ({ver})")


def check_lld() -> Check:
    path = _find_tool("/opt/homebrew/opt/lld/bin/ld.lld", "ld.lld")
    if not path:
        return Check("ld.lld", False, "not found", "brew install lld")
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
            out.append(Check(f"python module {mod}", False, f"{type(e).__name__}: {e}", "uv sync"))
    return out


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


def check_java() -> Check:
    hint = "brew install --cask temurin@21   (or set JAVA_HOME to a JDK 21+)"
    candidates: list[tuple[str, str]] = []
    if os.environ.get("JAVA_HOME"):
        candidates.append(("JAVA_HOME", str(Path(os.environ["JAVA_HOME"]) / "bin" / "java")))
    if sys.platform == "darwin" and os.access("/usr/libexec/java_home", os.X_OK):
        r = _run(["/usr/libexec/java_home", "-v", "21+"])
        if r and r.returncode == 0 and r.stdout.strip():
            candidates.append(("java_home", str(Path(r.stdout.strip()) / "bin" / "java")))
    which = shutil.which("java")
    if which:
        candidates.append(("PATH", which))
    seen = []
    for source, java in candidates:
        major = java_major(java)
        if major is not None and major >= 21:
            return Check("JDK 21+", True, f"Java {major} ({java}, via {source})")
        seen.append(f"{source}: {'Java ' + str(major) if major else 'unusable'}")
    detail = "; ".join(seen) if seen else "no java found"
    return Check("JDK 21+", False, detail, hint)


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
        rejected.append(f"{source}={path} (no Ghidra/application.properties)")
        if source == "--ghidra":
            break  # an explicit path is not silently replaced by another one
    return GhidraFind(None, None, None, rejected)


def check_ghidra(found: GhidraFind) -> Check:
    if found.path:
        return Check("Ghidra", True, f"{found.version} at {found.path} (via {found.source})")
    detail = "; ".join(found.rejected) if found.rejected else "not found"
    return Check("Ghidra", False, detail,
                 "drdoom setup (offers a download)  or  drdoom setup --ghidra PATH")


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


def check_credentials() -> Check:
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
    checks.append(check_java())
    found = find_ghidra(ghidra_arg, cfg)
    checks.append(check_ghidra(found))
    checks.append(check_credentials())
    return checks, found


def platform_summary() -> str:
    return f"{platform.system()} {platform.machine()}, Python {platform.python_version()}"
