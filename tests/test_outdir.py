"""Output confinement (security review F3): outputs stay under a fixed root, never through symlinks."""

from __future__ import annotations

import os

import pytest

from drdoom import outdir
from drdoom.outdir import OutDir, OutputError


def test_writes_are_atomic_and_land_under_the_root(tmp_path):
    out = OutDir(tmp_path, ["drdoom-out", "bin"])
    p = out.write_text("clamp.c", "int x;\n")
    assert p == tmp_path / "drdoom-out" / "bin" / "clamp.c" and p.read_text() == "int x;\n"
    out.write_text("clamp.c", "int y;\n")
    assert p.read_text() == "int y;\n"
    assert sorted(os.listdir(p.parent)) == ["clamp.c"]          # no temp files left behind
    assert out.read_text("clamp.c") == "int y;\n"
    out.unlink("clamp.c")
    out.unlink("clamp.c")                                        # missing is fine
    assert not p.exists()


def test_attempts_subdirectory(tmp_path):
    out = OutDir(tmp_path, ["o"])
    assert out.write_text("f.c", "x", sub="attempts") == tmp_path / "o" / "attempts" / "f.c"


@pytest.mark.parametrize("planted", ["drdoom-out", "drdoom-out/bin"])
def test_a_symlinked_directory_is_refused(tmp_path, planted):
    victim = tmp_path / "project"
    victim.mkdir()
    (victim / "main.c").write_text("original\n")
    root = tmp_path / "cwd"
    link = root / planted
    link.parent.mkdir(parents=True, exist_ok=True)
    os.symlink(victim, link)
    out = OutDir(root, ["drdoom-out", "bin"])
    with pytest.raises(OutputError, match="symbolic link"):
        out.write_text("main.c", "attacker\n")
    with pytest.raises(OutputError, match="symbolic link"):
        out.ensure()
    assert (victim / "main.c").read_text() == "original\n"


def test_a_symlinked_file_is_replaced_not_followed(tmp_path):
    victim = tmp_path / "victim.c"
    victim.write_text("original\n")
    out = OutDir(tmp_path, ["o"])
    out.ensure()
    os.symlink(victim, tmp_path / "o" / "main.c")
    out.write_text("main.c", "new\n")
    assert victim.read_text() == "original\n"
    assert not (tmp_path / "o" / "main.c").is_symlink()
    os.symlink(victim, tmp_path / "o" / "report.json")
    assert out.read_text("report.json") is None                 # reads don't follow links either


@pytest.mark.parametrize("name", ["", ".", "..", "../x.c", "a/b.c", "a\\b.c", "x\0.c", ".bashrc", "x" * 300])
def test_bad_file_names_are_refused(tmp_path, name):
    with pytest.raises(OutputError):
        OutDir(tmp_path, ["o"]).write_text(name, "x")


@pytest.mark.parametrize("arg,parts", [("mybin", ["mybin"]), ("runs/one", ["runs", "one"]),
                                       ("./a//b/", ["a", "b"])])
def test_relative_out_dir_arguments(arg, parts):
    assert outdir.relative_parts(arg) == parts


@pytest.mark.parametrize("arg", ["/etc", "~/x", "../x", "a/../../b", "a/\0", "", ".", "C:\\x", "a\\..\\b",
                                 ".hidden"])
def test_escaping_out_dir_arguments_are_refused(arg):
    with pytest.raises(OutputError):
        outdir.relative_parts(arg)


def test_file_stems_are_short_ascii_identifiers():
    assert outdir.file_stem("clamp") == "clamp"
    assert outdir.file_stem("../../.bashrc") == "_______bashrc"
    s = outdir.file_stem("маin" + "é" * 300)
    assert s.isascii() and s.isidentifier() and len(s) <= outdir.MAX_STEM
    assert outdir.file_stem("9lives")[0] == "f" and outdir.file_stem("") == "f_"


def test_component_from_binary_name():
    assert outdir.component(".evil") == "_evil" and outdir.component("a.out") == "a.out"
    assert outdir.component("x\0y") == "x_y"
