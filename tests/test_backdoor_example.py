"""examples/backdoor: the checked-in files say what examples/backdoor/README.md says, and the demo still works.

test_examples.py re-checks the certificates and queries with z3 (every examples/ folder with a verdict.json, the
backdoor's four included). Here: the claims the README makes about them, then one live run of DrDoom's pipeline on a
freshly built shipped x86-64 binary, as examples/generate.py runs it, which must find the planted password again.
"""

from __future__ import annotations

import difflib
import importlib.util
import json
import re
import sys
from pathlib import Path

import pytest

BACKDOOR = Path(__file__).resolve().parent.parent / "examples" / "backdoor"
PASSWORD = b"letmein!"
TOKEN = int.from_bytes(PASSWORD, "little")          # 0x216e69656d74656c
ARCHES = ("x86_64", "arm64")


def verdict(folder: str) -> dict:
    return json.loads((BACKDOOR / folder / "verdict.json").read_text())


def planted_hash(token: int) -> int:
    """The planted check in source/login-shipped.c, in Python."""
    h = token * 0xFF51AFD7ED558CCD & (1 << 64) - 1
    return h ^ (h >> 33)


def test_shipped_source_is_the_published_source_plus_the_planted_lines():
    pub = (BACKDOOR / "source" / "login.c").read_text().splitlines()
    shipped = (BACKDOOR / "source" / "login-shipped.c").read_text().splitlines()
    changes = [ln for ln in difflib.ndiff(pub, shipped) if ln[:2] in ("- ", "+ ")]
    assert changes and all(ln.startswith("+ ") for ln in changes), changes
    added = "\n".join(ln[2:] for ln in changes)
    assert "PLANTED" in added
    # Only the hash is in the code: neither the password nor its 64-bit value.
    (stored,) = re.findall(r"h == (0x[0-9a-f]+)u", added)
    assert int(stored, 16) == planted_hash(TOKEN)
    text = "\n".join(shipped).lower()
    assert PASSWORD.decode() not in text and f"{TOKEN:x}" not in text


@pytest.mark.parametrize("arch", ARCHES)
def test_both_builds_are_checked_against_the_published_source(arch):
    published = (BACKDOOR / "source" / "login.c").read_text()
    for kind, source in (("honest", "login.c"), ("shipped", "login-shipped.c")):
        doc = verdict(f"{kind}-{arch}")
        assert doc["source"] == f"examples/backdoor/source/{source}"
        # The recovered C is the published source, as the pipeline saved it (after its one-line drdoom comment).
        assert (BACKDOOR / f"{kind}-{arch}" / "check_token.c").read_text().split("\n", 1)[1] == published
    shipped_code = bytes.fromhex(verdict(f"shipped-{arch}")["original_bytes"])
    assert shipped_code != bytes.fromhex(verdict(f"honest-{arch}")["original_bytes"])
    assert PASSWORD not in shipped_code and TOKEN.to_bytes(8, "little") not in shipped_code


@pytest.mark.parametrize("arch", ARCHES)
def test_honest_build_is_proven(arch):
    doc = verdict(f"honest-{arch}")
    assert doc["verdict"] == "PROVEN" and doc["shown"] == "PROVEN"
    assert doc["fuzz"]["failure"] is None and doc["fuzz"]["conclusive"] == doc["fuzz"]["runs"] == 200


@pytest.mark.parametrize("arch", ARCHES)
def test_shipped_build_counterexample_is_the_password_and_random_testing_missed_it(arch):
    doc = verdict(f"shipped-{arch}")
    assert doc["verdict"] == "COUNTEREXAMPLE"
    token_arg = doc["counterexample"]["arguments"][1]
    assert token_arg.endswith(f"({TOKEN:#x})"), token_arg
    assert doc["replay"] == ["return value: original 0x1, recovered 0x0"] and doc["replay_conclusive"] is True
    rt = doc["random_testing"]
    assert rt["runs"] == rt["conclusive"] == 2000 and rt["failure"] is None and not rt["inconclusive"]


def _generate():
    """examples/generate.py as a module (registered first: its dataclass needs to find its own module)."""
    name = "examples_generate"
    if name not in sys.modules:
        spec = importlib.util.spec_from_file_location(name, BACKDOOR.parent / "generate.py")
        sys.modules[name] = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(sys.modules[name])
    return sys.modules[name]


def test_pipeline_finds_the_password_in_a_fresh_shipped_build(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    gen = _generate()
    (ex,) = [e for e in gen.EXAMPLES if e.directory == "backdoor/shipped-x86_64"]
    images = gen.build_originals([ex], tmp_path)
    rep, proof = gen._run_pipeline(ex, images[(ex.source, ex.target)], tmp_path / "out")
    assert rep.verdict == "COUNTEREXAMPLE" and rep.counterexample["replayed"]
    cx = proof.res.counterexample
    assert cx.regs["RSI"] == TOKEN
    assert rep.counterexample["replay"] == ["return value: original 0x1, recovered 0x0"]
