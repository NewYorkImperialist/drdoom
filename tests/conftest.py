"""Shared test setup: Mach-O test builds need macOS (Xcode's SDK via xcrun), so skip them elsewhere."""

from __future__ import annotations

import os
import sys

import pytest

MACHO_SKIP = "Mach-O test builds need macOS (the SDK from xcrun)"


def pytest_configure(config):
    # build.py refuses to compile without an OS sandbox. On a machine with none (Linux without bubblewrap
    # or Landlock), run the rest of the suite unsandboxed; tests/test_sandbox.py skips its attacks there.
    from drdoom import sandbox
    if sandbox.pick() == sandbox.NONE:
        os.environ[sandbox.OPT_OUT_ENV] = "1"


def pytest_collection_modifyitems(config, items):
    if sys.platform == "darwin":
        return
    skip = pytest.mark.skip(reason=MACHO_SKIP)
    for item in items:
        if "macho" in item.nodeid:
            item.add_marker(skip)
