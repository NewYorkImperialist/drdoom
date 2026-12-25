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

# The owner's pick for the banner art (spike/decisions/ascii, candidate 02 "Two-tone shadow"): the same letters,
# with each character coloured by this mask. g = the letter blocks, h = their outline, drawn in a darker green
# so the letters stand out. Without colour it is exactly the plain banner above.
DRDOOM_MASK = """\
ggggggh ggggggh ggggggh  ggggggh  ggggggh gggh   gggh
gghhhgghgghhhgghgghhhgghgghhhhgghgghhhhgghggggh ggggh
ggh  gghgggggghhggh  gghggh   gghggh   gghgghgggghggh
ggh  gghgghhhgghggh  gghggh   gghggh   gghgghhgghhggh
gggggghhggh  gghgggggghhhgggggghhhgggggghhggh hhh ggh
hhhhhhh hhh  hhhhhhhhhh  hhhhhhh  hhhhhhh hhh     hhh"""

LETTER_STYLE = "bold bright_green"
SHADOW_STYLE = "green4"
BORDER_STYLE = "green"          # approved: green border (it was yellow)
SUBTITLE = "The world's first formally verifying agentic reverse engineer"


def two_tone_art() -> Text:
    """DRDOOM_ASCII coloured by DRDOOM_MASK."""
    art = Text()
    for i, (row, mask) in enumerate(zip(DRDOOM_ASCII.splitlines(), DRDOOM_MASK.splitlines(), strict=True)):
        if i:
            art.append("\n")
        for ch, m in zip(row, mask, strict=True):
            art.append(ch, style=SHADOW_STYLE if m == "h" else LETTER_STYLE)
    return art


def has_colour(console: Console) -> bool:
    """False when the console prints no colour: not a terminal, NO_COLOR set, or colour turned off."""
    return console.color_system is not None and not console.no_color


def banner_panel(two_tone: bool = False) -> Panel:
    """The banner. `two_tone`: the approved two-tone art; otherwise the plain one-colour art (the fallback
    where colour isn't available)."""
    if two_tone:
        content = two_tone_art()
    else:
        content = Text()
        content.append(DRDOOM_ASCII, style=LETTER_STYLE)
    content.append("\n\n")
    content.append(SUBTITLE, style="dim white")
    content.append("  ")
    content.append(f"v{__version__}", style="bold white")
    return Panel(content, border_style=BORDER_STYLE, padding=(0, 2))


def print_banner(console: Console) -> None:
    console.print(banner_panel(two_tone=has_colour(console)))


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
