"""drdoom command-line interface."""

from __future__ import annotations

from pathlib import Path

import click
from rich.text import Text

from drdoom import __version__
from drdoom import config as _config
from drdoom import persona as _persona
from drdoom import sandbox as _sandbox
from drdoom import setup as _setup
from drdoom.persona import Events, Output

NOT_WIRED = "conquer (whole-program mode) is not wired yet"
NO_SANDBOX_HELP = ("Run clang and lld without the OS sandbox (macOS sandbox-exec, Linux bubblewrap or "
                   "Landlock). Without it a hostile binary may make the compiler read your files: use it "
                   "only for binaries you trust. Same as DRDOOM_NO_SANDBOX=1.")


@click.group(context_settings={"help_option_names": ["-h", "--help"]})
@click.option("--quiet", is_flag=True, help="Verdict lines only: no banner, no persona lines.")
@click.option("--json", "json_mode", is_flag=True,
              help="Print one JSON document at the end and nothing else.")
@click.option("--no-sandbox", "no_sandbox", is_flag=True, help=NO_SANDBOX_HELP)
@click.version_option(__version__, "-V", "--version", prog_name="drdoom")
@click.pass_context
def main(ctx: click.Context, quiet: bool, json_mode: bool, no_sandbox: bool) -> None:
    """drdoom: decompile with an LLM, then prove the C equals the machine code.

    Start with `drdoom setup`: it checks clang, lld, Java, Ghidra and the compiler sandbox, and prints the
    command that fixes anything missing. The Claude Code plugin and `drdoom mcp` need no API key; `drdoom
    prove` calls the Claude API itself, so it needs Claude API credentials (`ant auth login` or
    ANTHROPIC_API_KEY)."""
    if quiet and json_mode:
        raise click.UsageError("--quiet and --json are mutually exclusive")
    if no_sandbox:
        _sandbox.allow_unsandboxed()
    ctx.obj = Output("json" if json_mode else "quiet" if quiet else "normal")


# -- setup -------------------------------------------------------------------------


def _print_check(out: Output, c: _setup.Check) -> None:
    if out.json:
        return
    line = Text()
    if c.ok:
        line.append("  ✓ ", style="bold green")
    elif c.optional:
        line.append("  - ", style="bold yellow")
    else:
        line.append("  ✗ ", style="bold red")
    line.append(f"{c.name:<24}", style="bold")
    if c.detail:
        line.append(c.detail, style="dim" if c.ok else "")
    if not c.ok and c.note:
        line.append(f"  ({c.note})", style="dim")
    out.console.print(line, soft_wrap=True)


def _print_fixes(out: Output, checks: list[_setup.Check]) -> None:
    """What is missing, and the command that fixes each, after the check list."""
    if out.json:
        return
    need = _setup.missing(checks)
    extra = [c for c in checks if not c.ok and c.optional]
    out.console.print()
    if not need:
        out.console.print(Text("All checks passed.", style="bold green"))
    else:
        n = len(need)
        out.console.print(Text(f"Missing {n} thing{'s' if n > 1 else ''}. To fix:",
                               style="bold red"))
        _print_fix_list(out, need)
    if extra:
        out.console.print(Text("Optional:", style="bold yellow"))
        _print_fix_list(out, extra)
    if need:
        out.console.print(Text(f"Then run {_setup.drdoom_command('setup')} again.", style="dim"),
                          soft_wrap=True)


def _print_fix_list(out: Output, checks: list[_setup.Check]) -> None:
    width = max(len(c.name) for c in checks) + 2
    first_with: dict[str, str] = {}     # a fix already printed -> the row it was printed for
    for c in checks:
        lines = c.hint.splitlines() or ["(no automatic fix: see the line above)"]
        if c.hint and c.hint in first_with:     # e.g. one arm64 rebuild fixes every module row
            lines = [f"(same fix as {first_with[c.hint]})"]
        elif c.hint:
            first_with[c.hint] = c.name
        for i, h in enumerate(lines):
            label = c.name if i == 0 else ""
            out.console.print(Text(f"  {label:<{width}}{h}", style="yellow"), soft_wrap=True)


def _say(out: Output, message: str) -> None:
    """A message with paths or a command to copy: kept for --json, printed unwrapped otherwise."""
    if not message:
        return
    out.messages.append(message)
    if not out.json:
        out.console.print(Text(message), soft_wrap=True)


def _offer_ghidra_download(out: Output, yes: bool, instead: bool = False) -> tuple[Path, str] | None:
    """Ask before downloading Ghidra (--yes: don't ask). `instead`: the user's own ghidra_dir is wrong, so the
    question offers the download as the other way out."""
    if out.json and not yes:
        out.info("Ghidra download skipped: --json without --yes")
        return None
    try:
        asset = _setup.latest_release_asset()
    except Exception as e:  # noqa: BLE001 - network/API failure is reported, not raised
        out.error(f"could not look up the latest Ghidra release: {e}")
        return None
    size = f"{asset.size / 1e6:.0f} MB" if asset.size else "unknown size"
    where = (f"{asset.name} ({size}) from the official NationalSecurityAgency/ghidra release into "
             f"{_setup.managed_ghidra_root()}")
    prompt = f"Download {where} instead?" if instead else f"No Ghidra found. Download {where}?"
    if not yes:
        try:
            if not click.confirm(prompt, default=False):
                return None
        except click.Abort:
            return None
    _say(out, f"Downloading {asset.url}")
    try:
        install, version = _setup.install_ghidra(asset)
    except _setup.SetupError as e:
        out.error(str(e))
        return None
    except Exception as e:  # noqa: BLE001
        out.error(f"Ghidra download failed: {e}")
        return None
    _say(out, f"Verified SHA-256 and installed Ghidra {version} at {install}")
    return install, version


@main.command()
@click.option("--ghidra", "ghidra_path", type=click.Path(file_okay=False, path_type=Path),
              help="Use this Ghidra install and save it to the config.")
@click.option("--yes", "-y", is_flag=True, help="Download Ghidra without asking if none is found.")
@click.pass_context
def setup(ctx: click.Context, ghidra_path: Path | None, yes: bool) -> None:
    """Start here: check the tools, Ghidra, sandbox and credentials."""
    out: Output = ctx.obj
    cfg = _config.load()
    out.banner()
    if out.normal:
        out.console.print(Text(f"Config: {_config.config_path()}", style="dim"), soft_wrap=True)

    checks, found = _setup.run_checks(str(ghidra_path) if ghidra_path else None, cfg)

    # Saved so the plugin's MCP server (started by Claude Code, maybe without this shell's environment) and
    # `drdoom mcp` find it; a ghidra_dir the user set is never replaced.
    update = _setup.remember_ghidra(cfg, found, explicit=ghidra_path is not None)

    # The results come first; the download question after them, so the user sees what else is missing.
    for c in checks:
        _print_check(out, c)
    _say(out, update.message)
    # A Ghidra path the user gave that isn't Ghidra: what is wrong with it and how to fix it.
    for problem in _setup.ghidra_setting_problems(found, cfg):
        _say(out, problem)

    # No download when the user pointed --ghidra or GHIDRA_INSTALL_DIR somewhere wrong: the message above and the
    # fix list say how to fix it. A wrong ghidra_dir of their own gets the download as the other way out.
    if found.path is None and _setup.wrong_user_ghidra(found) is None:
        got = _offer_ghidra_download(out, yes, instead=_setup.wrong_config_ghidra(found, cfg) == "user")
        if got:
            found = _setup.GhidraFind(got[0], got[1], "download", [])
            ghidra_check = _setup.check_ghidra(found)
            checks = [ghidra_check if c.name == "Ghidra" else c for c in checks]
            _print_check(out, ghidra_check)
            minimum = _setup.ghidra_java_min(found.path)
            if minimum > _setup.JAVA_MIN:      # the Ghidra just downloaded may need a newer JDK
                java = _setup.check_java(minimum)
                checks = [java if c.name.startswith("JDK ") else c for c in checks]
                _print_check(out, java)
            update = _setup.remember_ghidra(cfg, found, explicit=False)
            _say(out, update.message)
    ok = not _setup.missing(checks)
    if not ok:
        out.persona(Events.setup_error)      # hook only: no line approved yet, so nothing prints
    _print_fixes(out, checks)
    out.emit_json({
        "command": "setup", "ok": ok,
        "checks": [c.to_dict() for c in checks],
        "missing": [{"name": c.name, "fix": c.hint.splitlines(), "note": c.note}
                    for c in _setup.missing(checks)],
        "ghidra_dir": str(found.path) if found.path else None,
        "config_path": str(_config.config_path()), "config_saved": update.saved,
        "config_message": update.message or None,
        "messages": out.messages, "errors": out.errors,
    })
    ctx.exit(0 if ok else 1)


# -- prove / conquer ---------------------------------------------------------------


def _default_out_dir(binary: Path):
    from drdoom.outdir import OutDir
    return OutDir.default(binary.name)


class _Abort(Exception):
    """A setup problem that stops `prove` before any function is attempted."""


def _make_scribe(model: str, effort: str | None):
    """The Claude client for a run (tests replace this with a fake)."""
    from drdoom.scribe import Scribe
    try:
        return Scribe(model=model, effort=effort)
    except ValueError as e:
        raise _Abort(str(e)) from e


def _make_analyzer(cfg: _config.Config, out: Output):
    """`binary -> {entry: DecompiledFunction}` using the configured Ghidra (tests replace this)."""
    from functools import partial

    from drdoom import decompile
    found = _setup.find_ghidra(None, cfg)
    if found.path is None:
        out.persona(Events.missing_ghidra)
        raise _Abort(f"no Ghidra install found: run `{_setup.drdoom_command('setup')}` "
                     "(or set GHIDRA_INSTALL_DIR)")
    if not decompile.pyghidra_available():
        out.persona(Events.setup_error)
        raise _Abort(f"pyghidra is not installed: run `{_setup.sync_command()}`")
    problem = _setup.disk_space_problem(_setup.ghidra_work_folders())
    if problem:
        out.persona(Events.setup_error)
        raise _Abort(problem)
    return partial(decompile.analyze, ghidra_dir=found.path,
                   project_dir=_config.ghidra_project_root())


def _check_sandbox() -> str:
    """The compiler sandbox this run will use; stops the run when there is none and no --no-sandbox."""
    try:
        return _sandbox.current()
    except _sandbox.SandboxUnavailable as e:
        raise _Abort(str(e)) from e


def _check_credentials(out: Output) -> None:
    c = _setup.check_credentials()
    if not c.ok:
        out.persona(Events.missing_credentials)
        raise _Abort(f"no Claude credentials ({c.detail}). Log in with `ant auth login`, "
                     "or set ANTHROPIC_API_KEY, then run this again.")


@main.command(short_help="Recover C for BINARY and prove it (needs an API key).")
@click.argument("binary", type=click.Path(exists=True, dir_okay=False, path_type=Path))
@click.option("--function", "-f", "functions", multiple=True, metavar="NAME",
              help="Only this function (repeatable; Ghidra name, symbol or hex address). "
                   "Default: every function except thunks and import stubs, which are never proved.")
@click.option("--out", "out_dir", type=click.Path(file_okay=False, path_type=Path),
              help="Output directory (default: drdoom-out/<binary name>).")
@click.option("--model", help="Claude model (default: from config).")
@click.option("--loop-bound", "loop_bound", type=click.IntRange(min=0), metavar="K",
              help="Prove functions with loops for up to K iterations of each loop (BOUNDED). "
                   "Default 8; 0 = no loop proofs (loops are only tested).")
@click.option("--max-functions", "max_functions", type=click.IntRange(min=0), metavar="N",
              help="Refuse to start when more than N functions would be proved (default 200; 0 = no "
                   "limit). Each function can take up to 4 API calls.")
@click.option("--check-budget", "check_budget", type=click.FloatRange(min=0), metavar="SECONDS",
              help="CPU seconds for checking one answer (proving and random testing together); 0 = no limit. "
                   "Default 900, or $DRDOOM_CHECK_BUDGET.")
@click.pass_context
def prove(ctx: click.Context, binary: Path, functions: tuple[str, ...],
          out_dir: Path | None, model: str | None, loop_bound: int | None,
          max_functions: int | None, check_budget: float | None) -> None:
    """Recover C for BINARY and prove each function equivalent (needs Claude API credentials)."""
    from drdoom import binfmt, pipeline

    out: Output = ctx.obj
    cfg = _config.load()
    model = model or cfg.model
    options = pipeline.Options()
    if loop_bound is not None:
        options.loop_bound = loop_bound
    if max_functions is not None:
        options.max_functions = max_functions
    if check_budget is not None:
        options.check_budget_s = check_budget or None
    from drdoom.outdir import OutDir, OutputError
    out_dir = OutDir.trusted(out_dir) if out_dir else _default_out_dir(binary)
    out.run_header(str(binary), str(out_dir), model)
    doc: dict = {"command": "prove", "binary": str(binary), "functions": list(functions),
                 "out": str(out_dir), "model": model}
    code = 0
    try:
        try:
            binfmt.load(binary)
        except Exception as e:  # noqa: BLE001 - lief raises many kinds
            out.persona(Events.bad_binary)
            raise _Abort(f"could not read {binary}: {e}") from e
        try:
            doc["sandbox"] = _check_sandbox()
        except _Abort:
            out.persona(Events.setup_error)
            raise
        _check_credentials(out)
        scribe = _make_scribe(model, cfg.effort)
        analyze = _make_analyzer(cfg, out)
        report = pipeline.run(binary, out_dir, scribe, out, functions=functions, analyze=analyze,
                              options=options)
        doc["sandbox"] = _sandbox.describe()
        doc.update(status="ok", report=report.to_dict(), summary={
            "counts": report.counts, "cost_usd": report.cost_usd, "tokens": report.tokens})
        if any(f.verdict == pipeline.PROVER_BUG for f in report.functions):
            code = 1
    except (_Abort, pipeline.PipelineError, OutputError) as e:
        out.error(str(e))
        doc["status"] = "error"
        code = 1
    doc.update(verdicts=out.verdicts, messages=out.messages, errors=out.errors)
    out.emit_json(doc)
    ctx.exit(code)


@main.command(hidden=True)      # a stub: kept out of --help until whole-program mode is wired
@click.argument("binary", type=click.Path(exists=True, dir_okay=False, path_type=Path))
@click.pass_context
def conquer(ctx: click.Context, binary: Path) -> None:
    """Recover and prove a whole program (not wired yet)."""
    out: Output = ctx.obj
    cfg = _config.load()
    out_dir = _default_out_dir(binary)
    out.run_header(str(binary), str(out_dir), cfg.model)
    # TODO(pipeline): whole-program mode.
    out.info(NOT_WIRED)
    out.emit_json({"command": "conquer", "status": "not_wired", "binary": str(binary),
                   "messages": out.messages})


@main.command(hidden=True)      # an easter egg: kept out of --help
@click.argument("name", required=False)
@click.pass_context
def decree(ctx: click.Context, name: str | None) -> None:
    """Print one random approved persona line. NAME fills a line's {target} or {name}; without NAME only lines
    that need neither are drawn. Prints nothing with --quiet; --json carries no line."""
    out: Output = ctx.obj
    lines = _persona.all_approved()
    if name is None:
        lines = [ln for ln in lines if "{" not in ln]
    else:
        lines = [ln.replace("{target}", name).replace("{name}", name) for ln in lines]
    if out.json:
        out.emit_json({"command": "decree"})
    elif out.normal and lines:
        import random
        out.console.print(Text(random.choice(lines), style=_persona.PERSONA_STYLE), soft_wrap=True)


@main.command("mcp")
@click.option("--ghidra", "ghidra_path", type=click.Path(file_okay=False, path_type=Path),
              help="Ghidra install to use (default: GHIDRA_INSTALL_DIR, then the config).")
@click.option("--out-root", "out_root", type=click.Path(file_okay=False, path_type=Path),
              help="Directory all outputs go under (default: ./drdoom-out). Tool calls can only pick a "
                   "folder inside it.")
@click.option("--no-sandbox", "no_sandbox", is_flag=True, help=NO_SANDBOX_HELP)
def mcp_command(ghidra_path: Path | None, out_root: Path | None, no_sandbox: bool) -> None:
    """Serve drdoom's tools over MCP (stdio) for Claude Code, Codex, Cursor or any MCP client.

    The client's agent writes the C; drdoom analyzes, checks and proves it. No API key needed.
    Logs go to stderr; stdout carries only the MCP protocol."""
    from drdoom import mcp_server
    if no_sandbox:
        _sandbox.allow_unsandboxed()
    try:
        _sandbox.current()
    except _sandbox.SandboxUnavailable as e:
        # The server still starts, so the agent can analyze; every compile reports this same error.
        click.echo(f"drdoom: {e}", err=True)
    if _sandbox.opted_out():
        click.echo("drdoom: compiling without a sandbox (--no-sandbox)", err=True)
    mcp_server.main(ghidra_dir=str(ghidra_path) if ghidra_path else None,
                    out_root=str(out_root) if out_root else None)


@main.command()
@click.pass_context
def version(ctx: click.Context) -> None:
    """Print the drdoom version."""
    out: Output = ctx.obj
    if out.json:
        out.emit_json({"version": __version__})
    else:
        click.echo(f"drdoom {__version__}")
