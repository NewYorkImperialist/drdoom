"""drdoom: proof-carrying decompilation."""

from importlib.metadata import PackageNotFoundError, version

# pyproject.toml is the one place the version is written; .claude-plugin/plugin.json repeats it, and
# tests/test_version.py fails if the two disagree.
try:
    __version__ = version("drdoom")
except PackageNotFoundError:        # run from a source tree that was never installed
    __version__ = "0+unknown"
