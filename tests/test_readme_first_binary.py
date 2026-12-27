"""The README's "Your first binary" step: its build commands work as written and make the binary it describes."""

from __future__ import annotations

import re
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

CHECKOUT = Path(__file__).resolve().parents[1]
README = (CHECKOUT / "README.md").read_text()


def first_binary_commands() -> dict[str, str]:
    """{"macOS": command, "Linux": command} from the sh block after "Your first binary"."""
    section = README.split("**Your first binary.**", 1)[1]
    block = re.search(r"```sh\n(.*?)```", section, re.S).group(1)
    joined = block.replace("\\\n", " ")
    out = {}
    for line in joined.splitlines():
        cmd, _, comment = line.partition("#")
        out[comment.strip().split(":")[0]] = " ".join(cmd.split())
    return out


def test_the_first_binary_step_is_in_the_quick_start():
    quick = README.split("### Quick start", 1)[1].split("\n## ", 1)[0]
    assert "**Your first binary.**" in quick
    assert set(first_binary_commands()) == {"macOS", "Linux"}
    assert (CHECKOUT / "examples" / "target.c").is_file()


def _run_in(tmp_path: Path, cmd: str) -> None:
    (tmp_path / "examples").mkdir(exist_ok=True)
    shutil.copy(CHECKOUT / "examples" / "target.c", tmp_path / "examples" / "target.c")
    r = subprocess.run(cmd, shell=True, cwd=tmp_path, capture_output=True, text=True, timeout=120)
    assert r.returncode == 0, r.stderr


@pytest.mark.skipif(sys.platform != "darwin" or not shutil.which("clang"), reason="needs macOS and clang")
def test_the_macos_command_builds_an_arm64_dylib(tmp_path):
    from drdoom import binfmt
    _run_in(tmp_path, first_binary_commands()["macOS"])
    image = binfmt.load(tmp_path / "target.dylib")
    assert image.arch.name == "aarch64"


@pytest.mark.skipif(not (shutil.which("clang") and shutil.which("ld.lld")), reason="needs clang and ld.lld")
def test_the_linux_command_builds_an_x86_64_elf(tmp_path):
    from drdoom import binfmt
    _run_in(tmp_path, first_binary_commands()["Linux"])
    image = binfmt.load(tmp_path / "target.elf")
    assert image.arch.name == "x86_64"
