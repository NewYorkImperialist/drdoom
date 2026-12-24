"""z3 and Ghidra's JVM in one process (`drdoom mcp`, `drdoom prove`): JPype runs Python's garbage collector on
JVM threads, which frees z3 terms there while the prover uses z3 on another thread. z3 allows that only when
told to (`Z3_enable_concurrent_dec_ref`); without it the process segfaults."""

from __future__ import annotations

import subprocess
import sys

import pytest

from tests.test_decompile import GHIDRA, needs_ghidra

pytestmark = pytest.mark.slow  # CI runs this file nightly, in shards (.github/workflows/slow.yml)

SCRIPT = """
import faulthandler, sys, threading, gc
faulthandler.enable()
from drdoom import decompile
import drdoom.symex                      # what a proof imports
import z3
decompile.start_ghidra(sys.argv[1])
from java.lang import StringBuilder, System

threads = set()
gc.callbacks.append(lambda phase, info: threads.add(threading.get_ident()))
x, keep = z3.BitVec("x", 64), []
for i in range(60_000):
    node = [z3.simplify(z3.Extract(31, 0, x + i) * 3 + j) for j in range(4)]
    node.append(node)                    # a cycle: only the collector frees these
    if i % 20 == 0:
        keep.append(StringBuilder("y" * 100_000))
        if len(keep) > 200:
            keep.clear()
            System.gc()
print("survived", len(threads))
"""


@needs_ghidra
def test_collecting_z3_terms_on_a_jvm_thread_does_not_crash():
    p = subprocess.run([sys.executable, "-c", SCRIPT, str(GHIDRA)], capture_output=True, text=True, timeout=600)
    assert p.returncode == 0 and "survived" in p.stdout, (p.returncode, p.stdout[-500:], p.stderr[-3000:])
