"""Startup banner and run header for the drdoom CLI."""

from __future__ import annotations

from rich.console import Console
from rich.panel import Panel
from rich.text import Text

from drdoom import __version__

DRDOOM_ASCII = """\
██████╗ ██████╗ ██████╗  ██████╗  ██████╗ ███╗   ███╗
██╔══██╗██╔══██╗██╔══██╗██╔═══██╗██╔═══██╗████╗ ████║
██║  ██║██████╔╝██║  ██║██║   ██║██║   ██║██╔████╔██║
██║  ██║██╔══██╗██║  ██║██║   ██║██║   ██║██║╚██╔╝██║
██████╔╝██║  ██║██████╔╝╚██████╔╝╚██████╔╝██║ ╚═╝ ██║
╚═════╝ ╚═╝  ╚═╝╚═════╝  ╚═════╝  ╚═════╝ ╚═╝     ╚═╝"""

SUBTITLE = "The world's first formally verifying agentic reverse engineer"


def banner_panel() -> Panel:
    content = Text()
    content.append(DRDOOM_ASCII, style="bold bright_green")
    content.append("\n\n")
    content.append(SUBTITLE, style="dim white")
    content.append("  ")
    content.append(f"v{__version__}", style="bold white")
    return Panel(content, border_style="yellow", padding=(0, 2))


def print_banner(console: Console) -> None:
    console.print(banner_panel())


def run_config_panel(target: str, output_dir: str, model: str) -> Panel:
    body = Text()
    for label, value in (("Target:", target), ("Output:", output_dir), ("Model:", model)):
        if body:
            body.append("\n")
        body.append(f"{label:<8}", style="bold")
        body.append(str(value))
    return Panel(
        body,
        title="[bold white]Run configuration[/bold white]",
        border_style="dim yellow",
        padding=(0, 2),
    )


def print_run_header(console: Console, target: str, output_dir: str, model: str) -> None:
    print_banner(console)
    console.print()
    console.print(run_config_panel(target, output_dir, model))
    console.print()
