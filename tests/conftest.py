"""Shared test setup: Mach-O test builds need macOS (Xcode's SDK via xcrun), so skip them elsewhere."""

from __future__ import annotations

import os
import sys

import pytest

MACHO_SKIP = "Mach-O test builds need macOS (the SDK from xcrun)"


def pytest_configure(config):
    _use_session_temp_folder()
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


_SESSION_TMP: str | None = None


def _use_session_temp_folder():
    # Builds without a work folder (build._work_root) and tests/helpers.original make folders with
    # tempfile.mkdtemp and never delete them: one suite run left ~5,000 drdoom-* folders in the user temp
    # folder. Put every temp folder the suite makes inside one folder, removed when the run ends.
    global _SESSION_TMP
    import tempfile
    _SESSION_TMP = tempfile.mkdtemp(prefix="drdoom-tests-")
    tempfile.tempdir = _SESSION_TMP


def pytest_unconfigure(config):
    import shutil
    import tempfile
    if _SESSION_TMP is not None:
        tempfile.tempdir = None
        shutil.rmtree(_SESSION_TMP, ignore_errors=True)
