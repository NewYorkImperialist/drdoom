"""User configuration in ``~/.drdoom/config.toml``.

The directory can be moved with the ``DRDOOM_HOME`` environment variable (tests
point it at a temp dir so they never touch the real one).
"""

from __future__ import annotations

import os
import tomllib
from dataclasses import asdict, dataclass
from pathlib import Path

DEFAULT_MODEL = "claude-fable-5-2"
DEFAULT_EFFORT = "high"


def home() -> Path:
    """drdoom's own directory: ``$DRDOOM_HOME`` or ``~/.drdoom``."""
    env = os.environ.get("DRDOOM_HOME")
    return Path(env).expanduser() if env else Path.home() / ".drdoom"


def config_path() -> Path:
    return home() / "config.toml"


@dataclass
class Config:
    ghidra_dir: str | None = None
    model: str = DEFAULT_MODEL
    effort: str = DEFAULT_EFFORT


def load() -> Config:
    """Read the config file; missing file or keys fall back to the defaults."""
    path = config_path()
    if not path.is_file():
        return Config()
    with path.open("rb") as f:
        data = tomllib.load(f)
    cfg = Config()
    if isinstance(data.get("ghidra_dir"), str) and data["ghidra_dir"]:
        cfg.ghidra_dir = data["ghidra_dir"]
    if isinstance(data.get("model"), str) and data["model"]:
        cfg.model = data["model"]
    if isinstance(data.get("effort"), str) and data["effort"]:
        cfg.effort = data["effort"]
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
