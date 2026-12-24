"""The version is written once, in pyproject.toml; everything else must agree with it.

drdoom.__version__ comes from the installed package's metadata, so it disagrees with pyproject.toml
only when the environment is stale (re-run uv sync after a bump). plugin.json can't read pyproject, so
it repeats the version and this test checks it. uv.lock records the version too (`uv lock` updates it),
and the plugin starts the server with `uv run --frozen`, which uses the lock as it is."""

import importlib.metadata
import json
import tomllib
from pathlib import Path

import drdoom

ROOT = Path(__file__).resolve().parent.parent


def pyproject_version() -> str:
    return tomllib.loads((ROOT / "pyproject.toml").read_text())["project"]["version"]


def test_package_version_matches_pyproject():
    want = pyproject_version()
    assert importlib.metadata.version("drdoom") == want
    assert drdoom.__version__ == want


def test_plugin_manifests_match_pyproject():
    want = pyproject_version()
    plugin = json.loads((ROOT / ".claude-plugin" / "plugin.json").read_text())
    assert plugin["version"] == want
    market = json.loads((ROOT / ".claude-plugin" / "marketplace.json").read_text())
    for entry in [market, *market.get("plugins", [])]:
        if "version" in entry:                # marketplace.json may leave the version to plugin.json
            assert entry["version"] == want, entry.get("name")


def test_lockfile_matches_pyproject():
    lock = tomllib.loads((ROOT / "uv.lock").read_text())
    (own,) = [p for p in lock["package"] if p["name"] == "drdoom"]
    assert own["version"] == pyproject_version()
