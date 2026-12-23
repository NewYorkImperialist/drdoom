"""User configuration in ``~/.drdoom/config.toml``.

The directory can be moved with the ``DRDOOM_HOME`` environment variable (tests
point it at a temp dir so they never touch the real one).
"""

from __future__ import annotations

import os
import secrets
import tomllib
from dataclasses import asdict, dataclass
from pathlib import Path

DEFAULT_MODEL = "claude-opus-5-5"
DEFAULT_EFFORT = "high"


def home() -> Path:
    """drdoom's own directory: ``$DRDOOM_HOME`` or ``~/.drdoom``."""
    env = os.environ.get("DRDOOM_HOME")
    return Path(env).expanduser() if env else Path.home() / ".drdoom"


def config_path() -> Path:
    return home() / "config.toml"


def report_key() -> bytes:
    """This machine's key for signing the MCP server's report.json (created on first use, mode 0600).

    A report.json is only restored if it carries a valid signature, so one planted in the output
    directory (by an archive, say) can't set verdicts, names or prototypes."""
    path = home() / "report.key"
    path.parent.mkdir(parents=True, exist_ok=True)
    nofollow = getattr(os, "O_NOFOLLOW", 0)
    try:
        fd = os.open(path, os.O_RDONLY | nofollow)
    except FileNotFoundError:
        key = secrets.token_bytes(32)
        try:
            fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL | nofollow, 0o600)
        except FileExistsError:          # another process made it first
            return report_key()
        with os.fdopen(fd, "wb") as f:
            f.write(key)
        return key
    with os.fdopen(fd, "rb") as f:
        key = f.read(64)
    if len(key) < 32:
        raise RuntimeError(f"{path} is damaged: delete it (earlier report.json files will then not be restored)")
    return key


def ghidra_settings_root() -> Path:
    """Where Ghidra keeps its settings, log and plugin cache while drdoom runs it (``<home>/ghidra-settings``),
    so drdoom never edits the user's own Ghidra settings (recent projects, last opened project)."""
    return (home() / "ghidra-settings").absolute()


def _ghidra_ok(p: Path) -> bool:
    """Ghidra refuses a project path with any element starting with '.' (e.g. ~/.drdoom)."""
    return not any(part.startswith(".") for part in p.parts)


def ghidra_project_root() -> Path:
    """Where Ghidra's cached analysis projects go: a path Ghidra accepts.

    ``$DRDOOM_GHIDRA_PROJECTS`` if set, else ``<home>/ghidra-projects`` when that has no dot element,
    else the platform cache directory, else a private per-user directory under the temp dir.
    """
    import sys
    import tempfile
    env = os.environ.get("DRDOOM_GHIDRA_PROJECTS")
    candidates = [Path(env).expanduser()] if env else []
    candidates.append(home() / "ghidra-projects")
    if sys.platform == "darwin":
        candidates.append(Path.home() / "Library" / "Caches" / "drdoom" / "ghidra-projects")
    xdg = os.environ.get("XDG_CACHE_HOME")
    if xdg:
        candidates.append(Path(xdg).expanduser() / "drdoom" / "ghidra-projects")
    for c in candidates:
        c = c.absolute()
        if _ghidra_ok(c):
            return c
    if env:
        raise ValueError(f"DRDOOM_GHIDRA_PROJECTS={env} has a path element starting with '.', "
                         "which Ghidra refuses")
    base = Path(tempfile.gettempdir()).resolve() / f"drdoom-{os.getuid()}"
    base.mkdir(mode=0o700, exist_ok=True)
    st = base.stat()
    if st.st_uid != os.getuid() or st.st_mode & 0o077:
        raise RuntimeError(f"{base} is not a private directory owned by you; set DRDOOM_GHIDRA_PROJECTS")
    root = base / "ghidra-projects"
    if not _ghidra_ok(root):
        raise RuntimeError("no Ghidra-compatible project directory found; set DRDOOM_GHIDRA_PROJECTS")
    return root


@dataclass
class Config:
    ghidra_dir: str | None = None
    model: str = DEFAULT_MODEL
    effort: str = DEFAULT_EFFORT
    # The ghidra_dir that `drdoom setup` saved on its own (found or downloaded). While ghidra_dir still
    # equals it, setup may replace it; a ghidra_dir the user set or edited is never replaced.
    ghidra_dir_saved_by_setup: str | None = None


_STR_KEYS = ("ghidra_dir", "model", "effort", "ghidra_dir_saved_by_setup")
_COMMENTS = {"ghidra_dir_saved_by_setup": "# the ghidra_dir drdoom setup saved itself: while ghidra_dir equals it, "
                                          "drdoom setup may update it (edit ghidra_dir and setup leaves it alone)"}


def load() -> Config:
    """Read the config file; missing file or keys fall back to the defaults."""
    path = config_path()
    if not path.is_file():
        return Config()
    with path.open("rb") as f:
        data = tomllib.load(f)
    cfg = Config()
    for key in _STR_KEYS:
        if isinstance(data.get(key), str) and data[key]:
            setattr(cfg, key, data[key])
    return cfg


def _toml_str(value: str) -> str:
    out = ['"']
    for ch in value:
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\t":
            out.append("\\t")
        elif ord(ch) < 0x20 or ord(ch) == 0x7F:
            out.append(f"\\u{ord(ch):04x}")
        else:
            out.append(ch)
    out.append('"')
    return "".join(out)


def dumps(cfg: Config) -> str:
    lines = ["# drdoom configuration (written by drdoom; safe to edit)"]
    for key, value in asdict(cfg).items():
        if value is None:
            continue
        if key in _COMMENTS:
            lines.append(_COMMENTS[key])
        lines.append(f"{key} = {_toml_str(str(value))}")
    return "\n".join(lines) + "\n"


def save(cfg: Config) -> Path:
    """Write the config file atomically and return its path."""
    path = config_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".toml.tmp")
    tmp.write_text(dumps(cfg), encoding="utf-8")
    tmp.replace(path)
    return path
