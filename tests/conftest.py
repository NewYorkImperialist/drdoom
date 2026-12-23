"""Shared test setup: Mach-O test builds need macOS (Xcode's SDK via xcrun), so skip them elsewhere."""

from __future__ import annotations

import sys

import pytest

MACHO_SKIP = "Mach-O test builds need macOS (the SDK from xcrun)"


def pytest_collection_modifyitems(config, items):
    if sys.platform == "darwin":
        return
    skip = pytest.mark.skip(reason=MACHO_SKIP)
    for item in items:
        if "macho" in item.nodeid:
            item.add_marker(skip)
