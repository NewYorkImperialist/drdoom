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
    with pytest.raises(build.BuildError, match="sandbox") as e:
        build.recompile("int f(int a) { return a; }\n", "f", X86, {}, workdir=tmp_path / "w")
    assert not list((tmp_path / "w").rglob("*.o"))
    # The message goes to the agent: it must not tell it how to switch the sandbox off (the CLI tells the human).
    assert "--no-sandbox" not in str(e.value) and sandbox.OPT_OUT_ENV not in str(e.value)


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


# -- a compromised tool leaves links behind (spike/review/SANDBOX-REVIEW.md H1) --------------------------
# Stand-in for a clang or lld that hostile C took over: after every real tool call, the test plants links in
# the folder that call was allowed to write, under every name drdoom reads or writes there. drdoom's own
# Python (unsandboxed) must not follow them: no file outside is written or read, and no later call is
# granted a folder outside the work folder.

PLANT_NAMES = ["f.c", "f.o", "f.elf", "f.ll", "f.apple.ll", "f.pp.d", "facts.c", "facts.ll", "facts.pp.d"]
ABIS = [("x86_64", ""), ("aarch64", ""), ("aarch64", "apple-arm64")]


def _plant_after_each_call(monkeypatch, target: Path, folder_target: Path, replace: bool) -> list[str]:
    granted: list[str] = []
    real_prepare = sandbox.prepare

    def prepare(kind, cmd, workdir, *a, **k):
        if workdir is not None:
            granted.append(str(Path(workdir).resolve()))
        return real_prepare(kind, cmd, workdir, *a, **k)
    monkeypatch.setattr(sandbox, "prepare", prepare)
    real_run = build._run

    def run(cmd, what, *a, **k):
        n = len(granted)
        try:
            return real_run(cmd, what, *a, **k)
        finally:
            for wd in granted[n:]:
                for name in PLANT_NAMES:
                    p = Path(wd) / name
                    if (p.is_dir() and not p.is_symlink()) or (p.exists() and not replace):
                        continue
                    p.unlink(missing_ok=True)
                    p.symlink_to(target)
                facts = Path(wd) / "facts"
                if not facts.exists():
                    facts.symlink_to(folder_target, target_is_directory=True)
    monkeypatch.setattr(build, "_run", run)
    return granted


@pytest.mark.parametrize("arch,abi", ABIS, ids=["x86_64", "aarch64", "apple-arm64"])
@pytest.mark.parametrize("side", ["write", "read"])
@pytest.mark.parametrize("replace", [True, False], ids=["outputs-replaced", "added"])
def test_links_left_by_a_tool_are_not_followed(kind, lab, monkeypatch, arch, abi, side, replace):
    """`outputs-replaced`: the tool's own output is a link (the build must fail, safely); `added`: links
    under every other name (the build must still work)."""
    d, secret, work = lab
    victim = d / "victim-zshrc"
    victim.write_text("# the user's shell config\n")
    target = victim if side == "write" else secret / "credentials"
    granted = _plant_after_each_call(monkeypatch, target, d, replace)
    errors = []
    src = "#include <stdint.h>\nint64_t f(int64_t a) { return a * 3 + 1; }\n"
    for step in (lambda: build.recompile(src, "f", ARCHES[arch], {}, workdir=work, abi=abi),
                 lambda: build.emit_ir(src, ARCHES[arch], abi, workdir=work / "facts")):
        try:
            out = step()
            blob = out if isinstance(out, str) else out.code.decode("latin-1")
        except (build.BuildError, build.Unsupported) as e:
            blob = str(e)
            errors.append(blob)
        assert CANARY not in blob and "AKIAFAKE" not in blob
    assert victim.read_text() == "# the user's shell config\n"
    assert (secret / "credentials").read_text() == CANARY + "\n"
    root = work.resolve()
    assert granted and all(Path(g).is_relative_to(root) for g in granted), granted
    assert not (d / "facts.c").exists() and not (d / "f.c").exists()
    assert bool(errors) == replace, errors


def test_a_linked_work_folder_is_refused(lab):
    d, secret, work = lab
    work.mkdir()
    elsewhere = d / "elsewhere"
    elsewhere.mkdir()
    (work / "facts").symlink_to(elsewhere, target_is_directory=True)
    with pytest.raises(build.BuildError, match="work folder"):
        build.emit_ir("int f(int a) { return a; }\n", X86, "", workdir=work / "facts")
    assert not list(elsewhere.iterdir())


def test_tool_outputs_must_be_regular_files(lab):
    d, secret, work = lab
    work.mkdir()
    (work / "out.o").symlink_to(secret / "credentials")
    with pytest.raises(build.BuildError, match="not a regular file"):
        build._take(work / "out.o")
    os.mkfifo(work / "fifo")
    with pytest.raises(build.BuildError, match="not a regular file"):
        build._take(work / "fifo")


@pytest.mark.skipif(sys.platform != "darwin", reason="macOS profile")
@pytest.mark.parametrize("make", [["/bin/ln", "-s", "{target}", "{work}/link"], ["/usr/bin/mkfifo", "{work}/fifo"]],
                         ids=["symlink", "fifo"])
def test_macos_profile_refuses_links_and_fifos(lab, make):
    if not sandbox.available(sandbox.SANDBOX_EXEC):
        pytest.skip("sandbox-exec not usable")
    d, secret, work = lab
    work.mkdir()
    argv = [a.format(target=secret / "credentials", work=work) for a in make]
    assert subprocess.run(argv, capture_output=True).returncode == 0          # control: allowed outside
    for p in work.iterdir():
        p.unlink()
    # The profile of a compile call (no `run` list), plus permission to start this one program in it.
    real = os.path.realpath(argv[0])
    profile = sandbox.macos_profile([build.clang()], str(work.resolve())) + \
        f'(allow process-exec (literal "{real}"))\n(allow file-read* (literal "{real}"))\n'
    p = subprocess.run(["/usr/bin/sandbox-exec", "-p", profile, *argv], capture_output=True,
                       env=sandbox.CHILD_ENV, cwd=work)
    assert p.returncode != 0 and not list(work.iterdir())
    control = sandbox.macos_profile([build.clang()], str(work.resolve()), run=[argv[0]])
    if make[0] == "/bin/ln":       # trusted test builds (a `run` list) may still make links: Xcode's ld does
        assert subprocess.run(["/usr/bin/sandbox-exec", "-p", control, *argv], capture_output=True,
                              env=sandbox.CHILD_ENV, cwd=work).returncode == 0


@pytest.mark.skipif(sys.platform != "darwin", reason="macOS profile")
def test_macos_compile_calls_cannot_fork_or_run_other_programs(tmp_path):
    clang = build.clang()
    plain = sandbox.macos_profile([clang], str(tmp_path))
    assert "(allow process-fork)" not in plain
    assert f'(allow process-exec (literal {sandbox._sbpl(os.path.realpath(clang))}))' in plain
    linking = sandbox.macos_profile([clang], str(tmp_path), run=["/usr/bin/true"])
    assert "(allow process-fork)" in linking


# -- #pragma comment(lib) makes lld open a file (H2) ---------------------------------------------------

def test_pragma_comment_lib_is_blocked_by_the_sandbox(kind, lab):
    _, secret, work = lab
    src = f'#pragma comment(lib, "{secret / "credentials"}")\nint f(int a) {{ return a; }}\n'
    try:
        rec = compile_c(src, work)
    except build.BuildError as e:
        assert CANARY not in str(e) and "AKIAFAKE" not in str(e)
    else:
        assert not leaked(rec)


def test_dependent_libraries_are_ignored_by_the_linker(unsandboxed, lab):
    """Unsandboxed and without text checks, lld must not follow `.deplibs`: it would open the file and
    quote its first line in an error."""
    _, secret, work = lab
    src = f'#pragma comment(lib, "{secret / "credentials"}")\nint f(int a) {{ return a; }}\n'
    assert compile_c(src, work).code


# -- memory and processes (M1, L1) ------------------------------------------------------------------------

def _bomb(n: int) -> str:
    defs = ["#define X0 1,"] + [f"#define X{i} X{i - 1} X{i - 1}" for i in range(1, n + 1)]
    return "\n".join(defs) + f"\nstatic const int big[] = {{ X{n} }};\nint f(int a) {{ return big[a]; }}\n"


def test_memory_watchdog_kills_a_tool_past_the_limit(monkeypatch, tmp_path):
    """macOS ignores memory rlimits: the watchdog in build._run must stop a tool that grows past the cap.
    (2^22 initializer elements take clang about 480 MB; the cap here is 128 MiB.)"""
    if sandbox.pick() == sandbox.NONE:
        monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)
    monkeypatch.setattr(build, "TOOL_MAX_MEM", 128 << 20)
    src = tmp_path / "big.c"
    src.write_text(_bomb(22))
    t0 = time.monotonic()
    with pytest.raises(build.BuildError, match="memory"):
        build._run([build.clang(), "--target=x86_64-elf", "-fsyntax-only", str(src)], "compile",
                   own=str(src), workdir=tmp_path, read=(src,))
    assert time.monotonic() - t0 < 30


def _alive(pid: int) -> bool:
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    return True


def test_timeout_kills_the_whole_process_group(monkeypatch, tmp_path):
    monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)
    with pytest.raises(build.BuildError, match="longer than"):
        build._run(["/bin/sh", "-c", "sleep 60 & echo $! > pid; sleep 60"], "tool", timeout=1, workdir=tmp_path)
    pid = int((tmp_path / "pid").read_text())
    deadline = time.monotonic() + 5
    while _alive(pid) and time.monotonic() < deadline:
        time.sleep(0.05)
    assert not _alive(pid)


def test_children_left_behind_are_killed_when_the_tool_exits(monkeypatch, tmp_path):
    monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)
    t0 = time.monotonic()
    build._run(["/bin/sh", "-c", "sleep 60 & echo $! > pid"], "tool", timeout=10, workdir=tmp_path)
    assert time.monotonic() - t0 < 5          # a child holding the output pipe must not hold up the call
    pid = int((tmp_path / "pid").read_text())
    deadline = time.monotonic() + 5
    while _alive(pid) and time.monotonic() < deadline:
        time.sleep(0.05)
    assert not _alive(pid)


def test_tool_output_is_capped(monkeypatch, tmp_path):
    monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)
    monkeypatch.setattr(build, "TOOL_MAX_OUTPUT", 1 << 16)
    with pytest.raises(build.BuildError, match="output"):
        build._run(["/bin/sh", "-c", "head -c 1000000 /dev/zero"], "tool", workdir=tmp_path)
