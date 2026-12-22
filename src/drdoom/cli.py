"""drdoom command-line interface."""

from __future__ import annotations

from pathlib import Path

import click
from rich.text import Text

from drdoom import __version__
from drdoom import config as _config
from drdoom import setup as _setup
from drdoom.persona import Events, Output

NOT_WIRED = "prove pipeline not wired yet"


@click.group(context_settings={"help_option_names": ["-h", "--help"]})
@click.option("--quiet", is_flag=True, help="Verdict lines only: no banner, no persona lines.")
@click.option("--json", "json_mode", is_flag=True,
              help="Print one JSON document at the end and nothing else.")
@click.version_option(__version__, "-V", "--version", prog_name="drdoom")
@click.pass_context
def main(ctx: click.Context, quiet: bool, json_mode: bool) -> None:
    """drdoom: decompile with an LLM, then prove the C equals the machine code."""
    if quiet and json_mode:
        raise click.UsageError("--quiet and --json are mutually exclusive")
    ctx.obj = Output("json" if json_mode else "quiet" if quiet else "normal")


# -- setup -------------------------------------------------------------------------


def _print_check(out: Output, c: _setup.Check) -> None:
    if out.json:
        return
    line = Text()
    line.append("  ✓ " if c.ok else "  ✗ ", style="bold green" if c.ok else "bold red")
    line.append(f"{c.name:<24}", style="bold")
    if c.detail:
        line.append(c.detail, style="dim" if c.ok else "")
    out.console.print(line, soft_wrap=True)
    if not c.ok and c.hint:
        for h in c.hint.splitlines():
            out.console.print(Text(f"      fix: {h}", style="yellow"), soft_wrap=True)


def _offer_ghidra_download(out: Output, yes: bool) -> tuple[Path, str] | None:
    if out.json and not yes:
        out.info("Ghidra download skipped: --json without --yes")
        return None
    try:
        asset = _setup.latest_release_asset()
    except Exception as e:  # noqa: BLE001 - network/API failure is reported, not raised
        out.error(f"could not look up the latest Ghidra release: {e}")
        return None
    size = f"{asset.size / 1e6:.0f} MB" if asset.size else "unknown size"
    prompt = (f"No Ghidra found. Download {asset.name} ({size}) from the official "
              f"NationalSecurityAgency/ghidra release into {_setup.managed_ghidra_root()}?")
    if not yes:
        try:
            if not click.confirm(prompt, default=False):
                return None
        except click.Abort:
            return None
    out.info(f"Downloading {asset.url}")
    try:
        install, version = _setup.install_ghidra(asset)
    except _setup.SetupError as e:
        out.error(str(e))
        return None
    except Exception as e:  # noqa: BLE001
        out.error(f"Ghidra download failed: {e}")
        return None
    out.info(f"Verified SHA-256 and installed Ghidra {version} at {install}")
    return install, version


@main.command()
@click.option("--ghidra", "ghidra_path", type=click.Path(file_okay=False, path_type=Path),
              help="Use this Ghidra install and save it to the config.")
@click.option("--yes", "-y", is_flag=True, help="Download Ghidra without asking if none is found.")
@click.pass_context
def setup(ctx: click.Context, ghidra_path: Path | None, yes: bool) -> None:
    """Check the toolchain, credentials and Ghidra."""
    out: Output = ctx.obj
    cfg = _config.load()
    out.banner()
    if out.normal:
        out.console.print(Text(f"Config: {_config.config_path()}", style="dim"))
    saved_config = False

    checks, found = _setup.run_checks(str(ghidra_path) if ghidra_path else None, cfg)

    if ghidra_path is not None:
        if found.path:
            cfg.ghidra_dir = str(found.path)
            _config.save(cfg)
            saved_config = True
    elif found.path is None:
        got = _offer_ghidra_download(out, yes)
        if got:
            cfg.ghidra_dir = str(got[0])
            _config.save(cfg)
            saved_config = True
            found = _setup.GhidraFind(got[0], got[1], "download", [])
            checks = [_setup.check_ghidra(found) if c.name == "Ghidra" else c for c in checks]

    for c in checks:
        _print_check(out, c)
    if saved_config:
        out.info(f"Saved ghidra_dir to {_config.config_path()}")
    by_name = {c.name: c for c in checks}
    if not by_name["Ghidra"].ok:
        out.persona(Events.missing_ghidra)
    if not by_name["JDK 21+"].ok:
        out.persona(Events.missing_java)
    if not by_name["Claude credentials"].ok:
        out.persona(Events.missing_credentials)

    ok = all(c.ok for c in checks)
    if not out.json:
        out.console.print()
        out.console.print(Text("All checks passed." if ok else "Some checks failed.",
                               style="bold green" if ok else "bold red"))
    out.emit_json({
        "command": "setup", "ok": ok,
        "checks": [c.to_dict() for c in checks],
        "ghidra_dir": str(found.path) if found.path else None,
        "config_path": str(_config.config_path()), "config_saved": saved_config,
        "messages": out.messages, "errors": out.errors,
    })
    ctx.exit(0 if ok else 1)


# -- prove / conquer ---------------------------------------------------------------


def _default_out_dir(binary: Path) -> Path:
    return Path("drdoom-out") / binary.name


@main.command()
@click.argument("binary", type=click.Path(exists=True, dir_okay=False, path_type=Path))
@click.option("--function", "-f", "functions", multiple=True, metavar="NAME",
              help="Only this function (repeatable). Default: all functions.")
@click.option("--out", "out_dir", type=click.Path(file_okay=False, path_type=Path),
              help="Output directory (default: drdoom-out/<binary name>).")
@click.option("--model", help="Claude model (default: from config).")
@click.pass_context
def prove(ctx: click.Context, binary: Path, functions: tuple[str, ...],
          out_dir: Path | None, model: str | None) -> None:
    """Recover C for BINARY and prove each function equivalent."""
    out: Output = ctx.obj
    cfg = _config.load()
    model = model or cfg.model
    out_dir = out_dir or _default_out_dir(binary)
    out.run_header(str(binary), str(out_dir), model)
    # TODO(pipeline): run the prove pipeline here with (binary, functions, out_dir,
    # model, cfg.effort, out); it reports through out.verdict/out.persona/out.summary.
    out.info(NOT_WIRED)
    out.emit_json({"command": "prove", "status": "not_wired", "binary": str(binary),
                   "functions": list(functions), "out": str(out_dir), "model": model,
                   "verdicts": out.verdicts, "messages": out.messages})


@main.command()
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


@main.command()
@click.pass_context
def version(ctx: click.Context) -> None:
    """Print the drdoom version."""
    out: Output = ctx.obj
    if out.json:
        out.emit_json({"version": __version__})
    else:
        click.echo(f"drdoom {__version__}")
