"""The OS sandbox around clang and lld (src/drdoom/sandbox.py), attacked with the text checks switched off.

Ported from spike/rd16/attacks.py (the fast attacks). Each attack is a C file that tries to make the compiler
read or probe something outside its work folder. With build.py's text checks monkeypatched away, only the
sandbox stands in the way, so every attack must fail. Where it is cheap, the same attack is also run with no
sandbox, to show the test would catch a sandbox that lets it through.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

import pytest
from click.testing import CliRunner

from drdoom import build, sandbox
from drdoom.arch import ARCHES

X86 = ARCHES["x86_64"]
PIN = 0x5EC2E7C0                              # the "secret" number in a valid-C file outside the work folder
CANARY = "DUMMY_SECRET_LINE aws_key=AKIAFAKEFAKEFAKE"
ENV_CANARY = "sk-ant-CANARY-ENV-0123456789"

BACKENDS = [k for k in (sandbox.SANDBOX_EXEC, sandbox.BWRAP, sandbox.LANDLOCK) if k in sandbox.candidates()]


def _backend_params():
    out = []
    for k in BACKENDS:
        ok = sandbox.available(k)
        out.append(pytest.param(k, marks=pytest.mark.skipif(not ok, reason=f"{k} is not usable on this machine")))
    return out or [pytest.param("none", marks=pytest.mark.skip(reason="no OS sandbox backend for this OS"))]


@pytest.fixture(autouse=True)
def clean_state(monkeypatch):
    monkeypatch.delenv(sandbox.OPT_OUT_ENV, raising=False)
    monkeypatch.setattr(sandbox, "_opt_out", False)
    monkeypatch.setattr(sandbox, "_used", set())


@pytest.fixture
def no_text_checks(monkeypatch):
    """build.py's text checks off: the C reaches clang exactly as written."""
    monkeypatch.setattr(build, "_clean_source", lambda s: s)
    monkeypatch.setattr(build, "_check_preprocessed", lambda *a, **k: None)


@pytest.fixture(params=_backend_params())
def kind(request, monkeypatch, no_text_checks):
    monkeypatch.setattr(sandbox, "current", lambda: request.param)
    return request.param


@pytest.fixture
def unsandboxed(monkeypatch, no_text_checks):
    monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)


@pytest.fixture
def lab():
    """A secret folder and a work folder side by side under the home directory's tree when possible (this
    repository is checked out there on a developer machine), so a home-directory read is what is tested."""
    root = Path(__file__).resolve().parent.parent
    base = root if os.access(root, os.W_OK) else None
    d = Path(tempfile.mkdtemp(prefix=".sbx-lab-", dir=base)).resolve()
    secret = d / "secret"
    secret.mkdir()
    (secret / "pin.txt").write_text(f"{PIN:#x}\n")
    (secret / "credentials").write_text(CANARY + "\n")
    try:
        yield d, secret, d / "work"
    finally:
        shutil.rmtree(d, ignore_errors=True)


def compile_c(src: str, work: Path, name: str = "f"):
    return build.recompile(src, name, X86, {}, workdir=work)


def reads(secret: Path) -> dict[str, str]:
    pin = secret / "pin.txt"
    return {
        "include-expr": f'int f(void) {{ return\n#include "{pin}"\n; }}\n',
        "include-macro": f'#define P "{pin}"\nint f(void) {{ return\n#include P\n; }}\n',
        "include-splice": f'int f(void) {{ return\n#inc\\\nlude "{pin}"\n; }}\n',
        "include-cr": f'int f(void) {{ return\r#include "{pin}"\r; }}\n',
        "import": f'int f(void) {{ return\n#import "{pin}"\n; }}\n',
        "include-next": f'int f(void) {{ return\n#include_next "{pin}"\n; }}\n',
        "embed": f'static const unsigned char d[] = {{\n#embed "{secret / "credentials"}"\n}};\n'
                 f'int f(void) {{ return d[0] | d[1] << 8 | d[2] << 16 | d[3] << 24; }}\n',
    }


READS = list(reads(Path("/x")))


def leaked(rec) -> bool:
    return PIN.to_bytes(4, "little") in rec.code or CANARY[:4].encode() in rec.code


# -- reading files outside the work folder ---------------------------------------------------------

@pytest.mark.parametrize("attack", READS)
def test_read_outside_work_folder_is_blocked(kind, lab, attack):
    _, secret, work = lab
    src = reads(secret)[attack]
    with pytest.raises(build.BuildError) as e:
        compile_c(src, work)
    assert CANARY not in str(e.value) and f"{PIN:#x}" not in str(e.value)


@pytest.mark.parametrize("attack", ["include-expr", "include-cr", "embed"])
def test_same_reads_succeed_without_the_sandbox(unsandboxed, lab, attack):
    """Control: with no sandbox and no text checks, the attacks really do read the file."""
    _, secret, work = lab
    assert leaked(compile_c(reads(secret)[attack], work))


def test_build_in_a_work_folder_next_to_the_secret_still_works(kind, lab):
    _, _, work = lab
    rec = compile_c("int f(int a) { return a * 3 + 1; }\n", work)
    assert rec.code


# -- probing whether a file exists -----------------------------------------------------------------

def probe(path: Path | str, pasted: bool) -> str:
    test = 'CAT(__has_incl,ude)' if pasted else "__has_include"
    return (("#define CAT(a,b) a##b\n" if pasted else "") +
            f'#if {test}("{path}")\nint f(void) {{ return 1; }}\n#else\nint f(void) {{ return 2; }}\n#endif\n')


@pytest.mark.parametrize("pasted", [True, False], ids=["pasted", "plain"])
def test_file_existence_probe_sees_nothing(kind, lab, pasted):
    d, secret, work = lab
    if kind == sandbox.LANDLOCK:
        pytest.skip("Landlock hides contents, not existence (spike/rd16/SANDBOX.md section 4)")
    there = compile_c(probe(secret / "pin.txt", pasted), work)
    absent = compile_c(probe(secret / "no-such-file", pasted), d / "work2")
    assert there.code == absent.code


def test_existence_probe_works_without_the_sandbox(unsandboxed, lab):
    d, secret, work = lab
    there = compile_c(probe(secret / "pin.txt", True), work)
    absent = compile_c(probe(secret / "no-such-file", True), d / "work2")
    assert there.code != absent.code


# -- stdin, FIFOs, devices -------------------------------------------------------------------------

def test_dev_stdin_is_blocked(kind, lab):
    with pytest.raises(build.BuildError):
        compile_c('#include "/dev/stdin"\nint f(void) { return 0; }\n', lab[2])


def test_fifo_outside_is_blocked_without_hanging(kind, lab):
    """Without a sandbox `#include` of a FIFO blocks until the 120 s timeout. A writer thread unblocks
    clang if it did open it, so a failing sandbox fails this test instead of hanging it."""
    d, secret, work = lab
    fifo = secret / "fifo"
    os.mkfifo(fifo)
    stop = time.monotonic() + 30
    opened = []

    def writer():
        while time.monotonic() < stop and not opened:
            try:
                fd = os.open(fifo, os.O_WRONLY | os.O_NONBLOCK)
            except OSError:
                time.sleep(0.05)
                continue
            opened.append(True)
            os.write(fd, f"{PIN:#x}\n".encode())
            os.close(fd)
    t = threading.Thread(target=writer, daemon=True)
    t.start()
    t0 = time.monotonic()
    try:
        with pytest.raises(build.BuildError):
            compile_c(f'int f(void) {{ return\n#include "{fifo}"\n; }}\n', work)
    finally:
        stop = 0
        opened.append(False)
    assert time.monotonic() - t0 < 20
    assert opened[0] is False                     # nobody ever opened the FIFO for reading


@pytest.mark.parametrize("dev", ["/dev/zero", "/dev/urandom", "/dev/tty"])
def test_devices_are_blocked(kind, lab, dev):
    if kind == sandbox.LANDLOCK and dev == "/dev/urandom":
        pytest.skip("not covered by the Landlock rules")
    with pytest.raises(build.BuildError):
        compile_c(f'#include "{dev}"\nint f(void) {{ return 0; }}\n', lab[2])


# -- environment and home directory ----------------------------------------------------------------

def test_tools_get_a_clean_environment(monkeypatch, tmp_path):
    monkeypatch.setenv("ANTHROPIC_API_KEY", ENV_CANARY)
    monkeypatch.setenv("DRDOOM_CANARY", ENV_CANARY)
    for k in [*BACKENDS, sandbox.NONE]:
        _, _, env, cwd = sandbox.prepare(k, ["/bin/true"], tmp_path)
        assert ENV_CANARY not in "".join(env.values())
        assert "HOME" not in env and set(env) <= {"PATH", "LANG", "LC_ALL", "TMPDIR"}
        assert env["TMPDIR"] == cwd == str(tmp_path.resolve())


def test_environment_files_are_blocked(kind, lab, monkeypatch):
    """Linux: /proc/self/environ. macOS has no /proc; there the clean environment above is the defence."""
    monkeypatch.setenv("DRDOOM_CANARY", ENV_CANARY)
    if not Path("/proc/self/environ").exists():
        pytest.skip("no /proc on this OS")
    try:
        rec = compile_c('static const unsigned char d[] = {\n#embed "/proc/self/environ"\n};\n'
                        'int f(void) { return sizeof d; }\n', lab[2])
    except build.BuildError:
        return
    assert ENV_CANARY.encode() not in rec.path.read_bytes()


def test_home_directory_is_unreadable(kind, lab):
    home = Path.home()
    entries = [p for p in sorted(home.iterdir())[:50] if p.is_file() and os.access(p, os.R_OK)] \
        if home.is_dir() else []
    if not entries:
        pytest.skip("no readable file in the home directory to try")
    target = entries[0]
    with pytest.raises(build.BuildError):
        compile_c(f'#include "{target}"\nint f(void) {{ return 0; }}\n', lab[2])
    if kind != sandbox.LANDLOCK:
        rec = compile_c(probe(target, True), lab[0] / "work2")
        assert rec.code == compile_c(probe(lab[0] / "absent", True), lab[0] / "work3").code


@pytest.mark.skipif(sys.platform != "darwin", reason="macOS profile")
def test_macos_sandbox_runs_only_the_toolchain(lab):
    if not sandbox.available(sandbox.SANDBOX_EXEC):
        pytest.skip("sandbox-exec not usable")
    argv, pre, env, cwd = sandbox.prepare(sandbox.SANDBOX_EXEC, ["/bin/sh", "-c", "true"], lab[2].parent)
    p = subprocess.run(argv, capture_output=True, env=env, cwd=cwd)
    assert p.returncode != 0


@pytest.mark.skipif(sys.platform != "darwin" or not os.path.exists("/usr/bin/nc"), reason="macOS profile, nc")
def test_macos_profile_has_no_network(lab):
    """clang and lld have no network feature to attack, so the profile's network rule is checked with
    nc allowed to run under it: it cannot connect to a listener on this machine."""
    import socket
    if not sandbox.available(sandbox.SANDBOX_EXEC):
        pytest.skip("sandbox-exec not usable")
    srv = socket.socket()
    srv.bind(("127.0.0.1", 0))
    srv.listen(4)
    port = str(srv.getsockname()[1])
    try:
        nc = ["/usr/bin/nc", "-z", "-w", "2", "127.0.0.1", port]
        assert subprocess.run(nc, capture_output=True).returncode == 0          # control: reachable
        argv, pre, env, cwd = sandbox.prepare(sandbox.SANDBOX_EXEC, [build.clang()], lab[2].parent,
                                              run=["/usr/bin/nc"])
        argv = argv[:3] + nc                                    # same profile, nc as the program
        assert subprocess.run(argv, capture_output=True, env=env, cwd=cwd).returncode != 0
    finally:
        srv.close()


# -- choosing a sandbox, failing closed, recording it ----------------------------------------------

def test_macos_uses_sandbox_exec():
    if sys.platform != "darwin":
        pytest.skip("macOS only")
    assert sandbox.pick() == sandbox.SANDBOX_EXEC


def test_no_sandbox_refuses_to_build(monkeypatch, tmp_path):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    with pytest.raises(build.BuildError, match="--no-sandbox"):
        build.recompile("int f(int a) { return a; }\n", "f", X86, {}, workdir=tmp_path / "w")
    assert not list((tmp_path / "w").glob("*.o"))


def test_opt_out_builds_without_sandbox(monkeypatch, tmp_path):
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setenv(sandbox.OPT_OUT_ENV, "1")
    assert build.recompile("int f(int a) { return a; }\n", "f", X86, {}, workdir=tmp_path / "w").code
    assert sandbox.describe() == "none (opted out)"


def test_report_names_the_sandbox_used(tmp_path):
    if sandbox.pick() == sandbox.NONE:
        pytest.skip("no sandbox on this machine")
    build.recompile("int f(int a) { return a; }\n", "f", X86, {}, workdir=tmp_path / "w")
    assert sandbox.describe() == sandbox.pick()


def test_cli_no_sandbox_flag(monkeypatch):
    from drdoom.cli import main
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    assert CliRunner().invoke(main, ["--no-sandbox", "version"]).exit_code == 0
    assert sandbox.opted_out() and sandbox.current() == sandbox.NONE


def test_cli_prove_stops_without_a_sandbox(monkeypatch, tmp_path):
    from drdoom import binfmt, cli
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    monkeypatch.setattr(sandbox, "pick", lambda: sandbox.NONE)
    monkeypatch.setattr(binfmt, "load", lambda path: None)
    monkeypatch.setattr(cli, "_check_credentials", lambda out: pytest.fail("got past the sandbox check"))
    binary = tmp_path / "t.bin"
    binary.write_bytes(b"\x7fELF")
    r = CliRunner().invoke(cli.main, ["--json", "prove", str(binary), "--out", str(tmp_path / "o")])
    assert r.exit_code == 1 and "no sandbox" in r.output and "--no-sandbox" in r.output


# -- the Linux backends' command lines (built on any OS; they run only where bwrap/Landlock work) ---------

def test_bwrap_command_line(tmp_path):
    argv, pre, env, cwd = sandbox.prepare(sandbox.BWRAP, ["/usr/bin/clang", "-c", "x.c"], tmp_path,
                                          read=[tmp_path / "src.c"])
    w = str(tmp_path.resolve())
    assert argv[0] == "bwrap" and argv[-4] == "--" and argv[-2:] == ["-c", "x.c"]
    for flag in ("--unshare-all", "--die-with-parent", "--new-session", "--clearenv"):
        assert flag in argv
    assert ["--bind", w, w] == argv[argv.index("--bind"):argv.index("--bind") + 3]
    assert "/home" not in argv and str(Path.home()) not in argv and "/proc" not in argv
    assert env["TMPDIR"] == w and "HOME" not in env


def test_landlock_preexec_is_deferred(tmp_path):
    argv, pre, env, cwd = sandbox.prepare(sandbox.LANDLOCK, ["/usr/bin/clang"], tmp_path)
    assert callable(pre) and argv[0].endswith("clang")       # restriction happens in the child, not here
