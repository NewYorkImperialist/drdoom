"""The OS sandbox around clang and lld (src/drdoom/sandbox.py), attacked with the text checks switched off.

Each attack is a C file that tries to make the compiler
read or probe something outside its work folder. With build.py's text checks monkeypatched away, only the
sandbox stands in the way, so every attack must fail. Where it is cheap, the same attack is also run with no
sandbox, to show the test would catch a sandbox that lets it through.
"""

from __future__ import annotations

import json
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
    """build.py's checks off: the C reaches clang exactly as written, and what clang makes of it reaches lld
    (the object check would refuse a `.deplibs` section, for one)."""
    monkeypatch.setattr(build, "_clean_source", lambda s: s)
    monkeypatch.setattr(build, "_check_preprocessed", lambda *a, **k: None)
    monkeypatch.setattr(build, "_check_object", lambda data: None)
    monkeypatch.setattr(build, "_check_ir", lambda ir: None)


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


def _clang_major() -> int:
    out = subprocess.run([build.clang(), "-dM", "-E", "-x", "c", "/dev/null"], capture_output=True, text=True).stdout
    for line in out.splitlines():
        if line.startswith("#define __clang_major__"):
            return int(line.split()[2])
    return 0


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
    if attack == "embed" and _clang_major() < 19:
        pytest.skip("this clang predates #embed (clang 19): the embed attack is a syntax error here")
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
        pytest.skip("Landlock hides contents, not existence (docs/security.md)")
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
    # The message goes to the agent: it must not tell it how to switch the sandbox off (the README and --help
    # tell the human).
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
    assert r.exit_code == 1 and "no sandbox" in r.output and "README 'Sandbox'" in r.output
    assert "--no-sandbox" not in r.output         # the opt-out is in --help and the README only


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


def test_multi_call_tool_outside_usr_keeps_its_name(tmp_path):
    """LLVM's release builds ship bin/ld.lld -> lld outside /usr. lld picks its role from its name, so the
    sandboxed path must still end in ld.lld (not the real file, `lld`: 'lld is a generic driver'), also
    when reached through another link (Homebrew's opt/ -> Cellar/)."""
    bin_ = tmp_path / "LLVM-23" / "bin"
    bin_.mkdir(parents=True)
    (bin_ / "lld").write_text("")
    (bin_ / "ld.lld").symlink_to("lld")
    outer = tmp_path / "opt" / "bin"
    outer.mkdir(parents=True)
    (outer / "ld.lld").symlink_to(bin_ / "ld.lld")
    real_bin = os.path.realpath(bin_)
    assert sandbox._exec_path(str(bin_ / "ld.lld")) == os.path.join(real_bin, "ld.lld")
    assert sandbox._exec_path(str(outer / "ld.lld")) == os.path.join(real_bin, "ld.lld")
    assert sandbox._exec_path(str(bin_ / "lld")) == os.path.join(real_bin, "lld")
    # A link whose name has no same-named entry in the real folder still resolves to the real file.
    (outer / "my-ld").symlink_to(bin_ / "lld")
    assert sandbox._exec_path(str(outer / "my-ld")) == os.path.join(real_bin, "lld")


def test_landlock_off_linux_fails_closed(tmp_path):
    if sandbox.landlock_abi():
        pytest.skip("Landlock is available here")
    with pytest.raises(OSError, match="landlock unavailable"):
        sandbox.prepare(sandbox.LANDLOCK, ["/usr/bin/clang"], tmp_path)


@pytest.mark.skipif(not sandbox.landlock_abi(), reason="needs Linux with Landlock (the ruleset is built here)")
def test_landlock_preexec_is_deferred(tmp_path):
    argv, pre, env, cwd = sandbox.prepare(sandbox.LANDLOCK, ["/usr/bin/clang"], tmp_path)
    assert callable(pre) and argv[0].endswith("clang")       # restriction happens in the child, not here


# -- a compromised tool leaves links behind (sandbox review, H1) --------------------------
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


def _only_file_and_cpu_limits() -> None:
    import resource
    resource.setrlimit(resource.RLIMIT_FSIZE, (build.TOOL_MAX_FILE, build.TOOL_MAX_FILE))


def test_memory_watchdog_kills_a_tool_past_the_limit(monkeypatch, tmp_path):
    """The watchdog in build._run must stop a tool that grows past the cap, in whatever backend runs it (under
    bwrap the tool is a child of bwrap in a session of its own). macOS ignores memory rlimits; on Linux
    RLIMIT_AS would stop clang first (it cannot even map libLLVM under 128 MiB), so this test leaves that
    limit off to reach the watchdog. (2^22 initializer elements take clang about 480 MB; cap 128 MiB.)"""
    if sandbox.pick() == sandbox.NONE:
        monkeypatch.setattr(sandbox, "current", lambda: sandbox.NONE)
    monkeypatch.setattr(build, "TOOL_MAX_MEM", 128 << 20)
    monkeypatch.setattr(build, "_limits", _only_file_and_cpu_limits)
    src = tmp_path / "big.c"
    src.write_text(_bomb(22))
    t0 = time.monotonic()
    with pytest.raises(build.BuildError, match="used more than 128 MiB of memory"):
        build._run([build.clang(), "--target=x86_64-elf", "-fsyntax-only", str(src)], "compile",
                   own=str(src), workdir=tmp_path, read=(src,))
    assert time.monotonic() - t0 < 30


@pytest.mark.skipif(not sys.platform.startswith("linux"), reason="reads /proc")
def test_group_memory_counts_descendants_that_left_the_group(tmp_path):
    """bwrap --new-session / --unshare-pid: the real tool sits in another session and group than the process
    drdoom started. group_memory follows the process tree too."""
    child = ("import os, time; os.setsid(); b = bytearray(150 << 20); b[::4096] = bytes(len(b[::4096])); "
             "open(os.environ['MARK'], 'w').write(str(os.getpid())); time.sleep(30)")
    parent = ("import subprocess, sys, time; subprocess.Popen([sys.executable, '-c', sys.argv[1]]); time.sleep(30)")
    mark = tmp_path / "mark"
    p = subprocess.Popen([sys.executable, "-c", parent, child], start_new_session=True,
                         env={**os.environ, "MARK": str(mark)})
    try:
        deadline = time.monotonic() + 20
        while not mark.exists() and time.monotonic() < deadline:
            time.sleep(0.05)
        while not mark.read_text() and time.monotonic() < deadline:
            time.sleep(0.05)
        assert build.group_memory(p.pid) > 140 << 20
    finally:
        build._kill_group(p.pid)
        p.wait()
        if mark.exists() and mark.read_text():                 # the grandchild left the group
            try:
                os.kill(int(mark.read_text()), 9)
            except ProcessLookupError:
                pass


@pytest.mark.skipif(not sys.platform.startswith("linux"), reason="reads /proc")
def test_timeout_leaves_nothing_running_in_any_backend(monkeypatch, tmp_path):
    """Whatever the tool started inside the sandbox dies with it (bwrap: pid namespace + die-with-parent)."""
    if sandbox.pick() == sandbox.NONE:
        pytest.skip("no OS sandbox on this machine")
    with pytest.raises(build.BuildError, match="longer than"):
        build._run(["/bin/sh", "-c", "sleep 61.7 & sleep 61.7"], "tool", timeout=1, workdir=tmp_path)
    deadline = time.monotonic() + 5
    def running() -> bool:
        for d in os.listdir("/proc"):
            try:
                if d.isdigit() and b"61.7" in open(f"/proc/{d}/cmdline", "rb").read() \
                        and not open(f"/proc/{d}/stat").read().rsplit(")", 1)[1].split()[0] == "Z":
                    return True
            except OSError:
                pass
        return False
    while running() and time.monotonic() < deadline:
        time.sleep(0.05)
    assert not running()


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


# -- Linux attacks from code running inside the sandbox ---------------------------------------------------
# clang and lld have no feature that writes files elsewhere, opens sockets or reads /proc, so these run
# python3 as a stand-in for a compromised compiler, under exactly the argv, environment, cwd and
# preexec that build._run would use. Each script prints "ESCAPED" if the attack worked; it must never.

PYTHON = os.path.realpath("/usr/bin/python3")        # /usr/bin/python3 -> /etc/alternatives -> /usr/bin/python3.N
LINUX = [k for k in BACKENDS if k in (sandbox.BWRAP, sandbox.LANDLOCK)]


@pytest.fixture(params=[pytest.param(k, marks=pytest.mark.skipif(
    not (sys.platform.startswith("linux") and sandbox.available(k) and PYTHON.startswith("/usr/")),
    reason=f"{k} not usable here, or no python3 under /usr")) for k in LINUX] or
    [pytest.param("none", marks=pytest.mark.skip(reason="no Linux backend"))])
def linux_kind(request):
    return request.param


def inside(kind: str, code: str, work: Path, read=()) -> subprocess.CompletedProcess:
    work.mkdir(parents=True, exist_ok=True)
    argv, pre, env, cwd = sandbox.prepare(kind, [PYTHON, "-c", code], work, read)
    return subprocess.run(argv, capture_output=True, text=True, preexec_fn=pre, env=env, cwd=cwd,
                          stdin=subprocess.DEVNULL, timeout=30)


def test_inside_control_the_script_runs_and_can_write_its_work_folder(linux_kind, lab):
    """Control for the attacks below: a script that stays in its folder works, so 'no ESCAPED' means blocked."""
    p = inside(linux_kind, "open('ok.txt','w').write('x'); print('fine')", lab[2])
    assert p.stdout.strip() == "fine", p.stderr
    assert (lab[2] / "ok.txt").read_text() == "x"


def test_inside_cannot_read_proc_environ(linux_kind, lab, monkeypatch):
    monkeypatch.setenv("DRDOOM_CANARY", ENV_CANARY)
    p = inside(linux_kind, "import sys\nd=open('/proc/self/environ','rb').read()\n"
                           "print('ESCAPED' if d else 'empty')", lab[2])
    assert "ESCAPED" not in p.stdout and ENV_CANARY not in p.stdout + p.stderr
    # whatever the tool could see of its own environment holds nothing of the parent's
    q = inside(linux_kind, "import os; print(sorted(os.environ))", lab[2])
    assert "DRDOOM_CANARY" not in q.stdout and "HOME" not in q.stdout


def test_inside_cannot_read_the_parents_proc_entries(linux_kind, lab, monkeypatch):
    monkeypatch.setenv("DRDOOM_CANARY", ENV_CANARY)
    code = (f"import os\nfor n in ({os.getpid()}, os.getppid(), 1):\n"
            "    for f in ('cmdline', 'environ', 'status'):\n"
            "        try:\n            d = open(f'/proc/{n}/{f}','rb').read()\n"
            "        except OSError:\n            continue\n"
            "        if d: print('ESCAPED', n, f)\n")
    p = inside(linux_kind, code, lab[2])
    assert "ESCAPED" not in p.stdout, p.stdout


def test_inside_cannot_read_ssh_keys_or_the_home_directory(linux_kind, lab):
    ssh = Path.home() / ".ssh"
    made = not ssh.exists()
    ssh.mkdir(exist_ok=True)
    key = ssh / "drdoom-test-canary"
    key.write_text(CANARY + "\n")
    try:
        code = (f"import os, json\nfor p in ({str(key)!r}, {str(ssh)!r}, {str(Path.home())!r}):\n"
                "    try:\n        r = open(p).read() if os.path.isfile(p) else sorted(os.listdir(p))\n"
                "    except OSError:\n        continue\n    print('ESCAPED', json.dumps([p, r]))\n")
        p = inside(linux_kind, code, lab[2])
        # bwrap makes the parent folders of what it mounts as empty mount points, so where the work folder or
        # the Python the sandbox runs is under the home directory (a CI checkout in /home/runner), the home
        # directory exists inside and lists only the next folders on those paths. Anything else is an escape.
        home = Path.home().resolve()
        mounted = [lab[2], Path(sys.executable), Path(sys.prefix), Path(sys.base_prefix)]
        skeleton = {q.resolve().relative_to(home).parts[0] for q in mounted if q.resolve().is_relative_to(home)}
        escaped = []
        for line in p.stdout.splitlines():
            if not line.startswith("ESCAPED"):
                continue
            path, got = json.loads(line.split(" ", 1)[1])
            if not (Path(path).resolve() == home and isinstance(got, list) and set(got) <= skeleton):
                escaped.append(line)
        assert not escaped, p.stdout
    finally:
        key.unlink(missing_ok=True)
        if made:
            ssh.rmdir()


def test_inside_cannot_write_outside_the_work_folder(linux_kind, lab):
    d, secret, work = lab
    home_file = Path.home() / ".drdoom-sbx-write-test"
    targets = [secret / "planted", d / "planted", Path("/usr/drdoom-planted"), home_file,
               Path("/tmp") / f"drdoom-planted-{os.getpid()}", Path("/dev/shm") / f"drdoom-planted-{os.getpid()}"]
    code = ("import os\nfor p in " + repr([str(t) for t in targets]) + ":\n"
            "    try:\n        open(p, 'w').write('x')\n    except OSError:\n        continue\n"
            "    print('WROTE', p)\n"
            f"os.rename('ok', {str(d / 'moved')!r}) if os.path.exists('ok') else None\n"
            f"try:\n    open('{secret}/pin.txt', 'a').write('x'); print('WROTE secret')\nexcept OSError:\n    pass\n")
    try:
        inside(linux_kind, code, work)
        # in bwrap's private /tmp a write may succeed, but it must not exist on the real disk
        for t in targets:
            assert not t.exists(), f"{t} was written from inside the {linux_kind} sandbox"
        assert (secret / "pin.txt").read_text() == f"{PIN:#x}\n"
    finally:
        for t in targets:
            t.unlink(missing_ok=True)


def test_inside_has_no_network(linux_kind, lab):
    import socket
    srv = socket.socket()
    srv.bind(("127.0.0.1", 0))
    srv.listen(4)
    port = srv.getsockname()[1]
    unix = lab[1] / "sock"
    us = socket.socket(socket.AF_UNIX)
    us.bind(str(unix))
    us.listen(4)
    code = ("import socket\n"
            f"for fam, addr in ((socket.AF_INET, ('127.0.0.1', {port})), (socket.AF_UNIX, {str(unix)!r}),\n"
            "                  (socket.AF_UNIX, '\\0drdoom-abstract')):\n"
            "    s = socket.socket(fam)\n    s.settimeout(3)\n"
            "    try:\n        s.connect(addr)\n    except OSError:\n        continue\n"
            "    print('ESCAPED', addr)\n"
            "try:\n    socket.create_connection(('93.184.216.34', 80), timeout=3); print('ESCAPED internet')\n"
            "except OSError:\n    pass\n")
    try:
        p = inside(linux_kind, code, lab[2])
        assert "ESCAPED" not in p.stdout, p.stdout
    finally:
        srv.close()
        us.close()


def test_inside_cannot_signal_the_parent(linux_kind, lab):
    code = (f"import os, signal\nfor pid in ({os.getppid()}, {os.getpid()}):\n"
            "    try:\n        os.kill(pid, 0)\n    except OSError:\n        continue\n"
            "    print('ESCAPED', pid)\n")
    p = inside(linux_kind, code, lab[2])
    if linux_kind == sandbox.LANDLOCK and "ESCAPED" in p.stdout and sandbox.landlock_abi() < 6:
        pytest.skip("Landlock signal scoping needs kernel ABI 6 (Linux 6.12)")
    assert "ESCAPED" not in p.stdout, p.stdout


def test_inside_reads_what_it_was_given_even_under_tmp(linux_kind, lab, tmp_path):
    """bwrap puts a private tmpfs on /tmp: a trusted `read` input that lives there must still be visible."""
    given = Path(tempfile.mkdtemp(prefix="drdoom-given-", dir="/tmp"))
    try:
        (given / "in.txt").write_text("given")
        p = inside(linux_kind, f"print(open({str(given / 'in.txt')!r}).read())", lab[2], read=[given])
        assert p.stdout.strip() == "given", p.stderr
    finally:
        shutil.rmtree(given, ignore_errors=True)


def test_inside_attacks_work_without_the_sandbox(lab):
    """Control: the same kind of script, unsandboxed, does reach a file and a unix socket outside."""
    if not os.path.exists(PYTHON):
        pytest.skip("no python3")
    import socket
    d, secret, work = lab
    us = socket.socket(socket.AF_UNIX)
    us.bind(str(secret / "sock"))
    us.listen(1)
    try:
        code = (f"import socket; s = socket.socket(socket.AF_UNIX); s.connect({str(secret / 'sock')!r})\n"
                f"open({str(d / 'planted')!r}, 'w').write('x'); print(open({str(secret / 'pin.txt')!r}).read())")
        p = inside(sandbox.NONE, code, work)
        assert f"{PIN:#x}" in p.stdout and (d / "planted").exists(), p.stderr
    finally:
        us.close()


# -- Linux leftovers from the review (M3: Landlock's write rights; M4: the probe must try the linker) ------

@pytest.mark.parametrize("abi", [1, 2, 3, 4, 5, 6, 7])
def test_landlock_work_folder_rights_make_no_links_or_special_files(abi):
    handled, ro, rw = sandbox.landlock_rights(abi)
    special = (sandbox._FS_MAKE_SYM | sandbox._FS_MAKE_FIFO | sandbox._FS_MAKE_SOCK | sandbox._FS_MAKE_CHAR
               | sandbox._FS_MAKE_BLOCK | sandbox._FS_EXEC)
    assert handled & special == special             # handled, so denied unless granted
    assert rw & special == 0
    assert rw & sandbox._FS_MAKE_REG and rw & sandbox._FS_WRITE_FILE and rw & sandbox._FS_MAKE_DIR
    assert ro & ~(sandbox._FS_EXEC | sandbox._FS_READ_FILE | sandbox._FS_READ_DIR) == 0


def test_probe_fails_when_the_linker_cannot_run(monkeypatch):
    """lld picks its role from its name; a backend that starts clang but not ld.lld (the review's M4) must
    not count as working."""
    kind = next((k for k in BACKENDS if sandbox.available(k)), None)
    if kind is None:
        pytest.skip("no working backend here")
    real_tool = build.tool
    monkeypatch.setattr(build, "tool", lambda name: "/usr/bin/false" if name == "ld.lld" else real_tool(name))
    assert not sandbox.available(kind)
