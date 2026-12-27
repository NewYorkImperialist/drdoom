"""Output layer: verdict lines, persona lines, summaries, and the JSON mode.

Persona text lives in ``LINES``. The project owner approves each character line
personally before it ships (the record is spike/decisions/PERSONA-APPROVED.md).
Approved lines are marked ``# approved``; every other entry is a neutral
placeholder marked ``# TODO-approve``. Placeholders (lines that start with
``[placeholder]``) are never printed, so until a line is approved ``persona()``
prints nothing for its event. Approved lines are shown in green.

Rare events (``RARE``) speak for only a few functions per run: ``plan_rare``
picks them from the run's function list, deterministically.

Doom speaks on setup errors only (missing Java, Ghidra, sandbox, ...), never on
PROVER_BUG, FAILED, REFUSED or other results where DrDoom was wrong or failed.

Modes:
- ``normal``: banner, coloured verdict lines, approved persona lines, summary.
- ``quiet``: verdict lines, errors and the summary; no banner, no persona lines.
- ``json``: nothing while running; the command ends with one JSON document from
  ``emit_json``.
"""

from __future__ import annotations

import enum
import hashlib
import json
import random
import sys
from collections.abc import Iterable
from typing import Any

import click
from rich.console import Console
from rich.text import Text

from drdoom import banner as _banner


class Events(enum.StrEnum):
    run_start = "run_start"
    function_start = "function_start"
    proven = "proven"
    bounded = "bounded"
    tested = "tested"
    counterexample = "counterexample"
    repair_round = "repair_round"
    unsupported = "unsupported"
    run_summary = "run_summary"
    # errors (Doom speaks on setup errors only: SETUP_ERRORS)
    missing_ghidra = "missing_ghidra"
    missing_java = "missing_java"
    missing_credentials = "missing_credentials"
    setup_error = "setup_error"           # any other setup problem (sandbox, pyghidra, disk space, `drdoom setup`)
    bad_binary = "bad_binary"
    rate_limited = "rate_limited"
    solver_timeout = "solver_timeout"


# Format fields (e.g. {name}) are filled from persona(**fmt); unknown fields are left as-is.
# Approved lines are copied character for character from spike/decisions/PERSONA-APPROVED.md.
LINES: dict[Events, list[str]] = {
    Events.run_start: [
        "{target} arrives stripped. Doom will restore its names.",  # approved
        "Every FUN_ here lives a stolen life. Doom wants the names.",  # approved
        "Doom will judge {target}, one function at a time.",  # approved
        "{target} is brought before the throne of Doom.",  # approved
    ],
    Events.function_start: [
        "Doom tolerates the name {name}. Briefly.",  # approved (rare: see RARE)
    ],
    Events.proven: [
        "[placeholder] proof complete",  # TODO-approve
    ],
    Events.bounded: [
        "[placeholder] equivalence holds within the bound",  # TODO-approve
    ],
    Events.tested: [
        "[placeholder] tests passed, no proof yet",  # TODO-approve
    ],
    Events.counterexample: [
        "[placeholder] counterexample found",  # TODO-approve
    ],
    Events.repair_round: [
        "[placeholder] repair round {round}",  # TODO-approve
    ],
    Events.unsupported: [
        "[placeholder] function not supported yet",  # TODO-approve
    ],
    Events.run_summary: [
        "[placeholder] run finished",  # TODO-approve
    ],
    Events.missing_ghidra: [
        "[placeholder] Ghidra not found",  # TODO-approve
    ],
    Events.missing_java: [
        "[placeholder] JDK 21+ not found",  # TODO-approve
    ],
    Events.missing_credentials: [
        "[placeholder] no Claude credentials",  # TODO-approve
    ],
    Events.setup_error: [
        "[placeholder] setup problem",  # TODO-approve
    ],
    Events.bad_binary: [
        "[placeholder] could not read the binary",  # TODO-approve
    ],
    Events.rate_limited: [
        "[placeholder] rate limited, waiting",  # TODO-approve
    ],
    Events.solver_timeout: [
        "[placeholder] solver timed out",  # TODO-approve
    ],
}

VERDICT_STYLES: dict[str, str] = {
    "PROVEN": "bold green",
    "BOUNDED": "bold yellow",
    "TESTED": "bold cyan",
    "COUNTEREXAMPLE": "bold red",
    "UNSUPPORTED": "dim",
    "UNKNOWN": "dim",
    "FAILED": "bold red",
    "REFUSED": "bold magenta",
    "PROVER_BUG": "bold white on red",
}

# Setup errors: the only errors Doom may speak on (once their lines are approved).
SETUP_ERRORS = frozenset({Events.missing_ghidra, Events.missing_java, Events.missing_credentials,
                          Events.setup_error})

# Events approved as rare: spoken for only a few functions per run (at most RARE_MAX, and at most one function
# in RARE_EVERY, so never every function), picked by plan_rare.
RARE = frozenset({Events.function_start})
RARE_MAX = 3
RARE_EVERY = 4

PERSONA_STYLE = "green"                # approved: Doom lines in green (they were italic yellow)

# The on-screen stage label for a repair round (approved). JSON and data files keep "repairs".
REPAIR_STAGE = "reforge {round}/{total}"

# The plugin's closing line: approved as a mechanism (one line at the end of a run, carried in the drdoom_status
# result, shown once by Claude), but no line is approved yet, so this stays empty and closing_line() is None.
CLOSING_LINES: list[str] = []

# Verdict tiles (approved terminal look: a coloured block per function with gaps, legend below in upper-case
# verdict names). PROVEN green, BOUNDED purple; the other colours follow the `tiles-terminal` preview.
TILE = "██"
TILE_STYLES: dict[str, str] = {
    "PROVEN": "#3fb950",
    "BOUNDED": "#a371f7",
    "TESTED": "#e3b341",
    "COUNTEREXAMPLE": "#f85149",
}
TILE_OTHER = "#8b949e"                 # every other verdict
MAX_TILE_ROWS = 8                      # more functions than fit: one tile stands for several

MODES = ("normal", "quiet", "json")
PLACEHOLDER = "[placeholder]"          # a line not approved yet: never printed


class _KeepMissing(dict):
    def __missing__(self, key: str) -> str:
        return "{" + key + "}"


def format_line(event: Events | str, index: int = 0, **fmt: Any) -> str:
    lines = LINES[Events(event)]
    return lines[index % len(lines)].format_map(_KeepMissing(fmt))


def approved(event: Events | str) -> list[str]:
    """The approved lines of an event (placeholders left out)."""
    return [ln for ln in LINES[Events(event)] if not ln.startswith(PLACEHOLDER)]


def all_approved() -> list[str]:
    """Every approved line, in LINES order (what `drdoom decree` draws from)."""
    return [ln for event in Events for ln in approved(event)]


def rare_picks(names: Iterable[str], seed: str = "") -> set[str]:
    """The few functions of a run that get a rare line: at most RARE_MAX, and at most one in RARE_EVERY (none in a
    run of fewer than RARE_EVERY functions). The same names (and seed) always give the same picks."""
    unique = sorted(set(names))
    k = min(RARE_MAX, len(unique) // RARE_EVERY)
    ranked = sorted(unique, key=lambda n: hashlib.sha256(f"{seed}\0{n}".encode()).digest())
    return set(ranked[:k])


def closing_line(counts: dict[str, int] | None = None) -> str | None:
    """The plugin's closing line for a finished run, or None. None until a closing line is approved
    (CLOSING_LINES is empty)."""
    return CLOSING_LINES[0] if CLOSING_LINES else None


def tile_text(counts: dict[str, int], width: int) -> Text:
    """Verdict tiles: one coloured block per function, a gap between blocks, wrapped to `width` columns, and the
    legend below (upper-case verdict names with their counts). PROVEN, BOUNDED, TESTED, COUNTEREXAMPLE first."""
    norm: dict[str, int] = {}
    for name, n in counts.items():
        norm[name.upper()] = norm.get(name.upper(), 0) + n
    order = [k for k in TILE_STYLES if norm.get(k, 0) > 0]
    order += [k for k, n in norm.items() if k not in order and n > 0]
    per_row = max(1, (width - 2) // (len(TILE) + 1))
    total = sum(norm[k] for k in order)
    each = max(1, -(-total // (per_row * MAX_TILE_ROWS)))    # functions per tile
    tiles = [k for k in order for _ in range(-(-norm[k] // each))]
    out = Text()
    for start in range(0, len(tiles), per_row):
        out.append("  ")
        for k in tiles[start:start + per_row]:
            out.append(TILE, style=TILE_STYLES.get(k, TILE_OTHER))
            out.append(" ")
        out.rstrip()
        out.append("\n")
    out.append("  ")
    for i, k in enumerate(order):
        if i:
            out.append("   ")
        out.append("■ ", style=TILE_STYLES.get(k, TILE_OTHER))
        out.append(f"{k} {norm[k]}")
    if each > 1:
        out.append(f"\n  (one tile = up to {each} functions)", style="dim")
    return out


def _money(usd: float) -> str:
    return f"${usd:,.4f}" if usd < 1 else f"${usd:,.2f}"


class Output:
    """All user-facing output of a run goes through one of these."""

    def __init__(self, mode: str = "normal", console: Console | None = None,
                 err_console: Console | None = None, seed: int | str | None = None) -> None:
        if mode not in MODES:
            raise ValueError(f"unknown output mode {mode!r}")
        self.mode = mode
        self.console = console or Console(highlight=False)
        self.err_console = err_console or Console(stderr=True, highlight=False)
        self.seed = seed
        self._rng = random.Random(seed)     # which approved line an event shows (seed None: differs per run)
        self._rare: set[str] = set()         # function names that get a rare line this run (plan_rare)
        # Collected for json mode; the command decides what goes into emit_json.
        self.verdicts: list[dict[str, Any]] = []
        self.messages: list[str] = []
        self.errors: list[str] = []
        self.emitted = False

    @property
    def normal(self) -> bool:
        return self.mode == "normal"

    @property
    def json(self) -> bool:
        return self.mode == "json"

    # -- pieces -----------------------------------------------------------------

    def banner(self) -> None:
        if self.normal:
            _banner.print_banner(self.console)

    def run_header(self, target: str, output_dir: str, model: str) -> None:
        if self.normal:
            _banner.print_run_header(self.console, target, output_dir, model)

    def plan_rare(self, names: Iterable[str]) -> None:
        """Pick the few functions of this run that get a rare line (RARE), from the run's function names."""
        self._rare = rare_picks(names, "" if self.seed is None else str(self.seed))

    def persona(self, event: Events | str, **fmt: Any) -> None:
        """A character line. Shown only in normal mode, and only once the line is approved. A rare event speaks
        only for the functions plan_rare picked (`name`)."""
        if not self.normal:
            return
        event = Events(event)
        lines = approved(event)
        if not lines or (event in RARE and fmt.get("name") not in self._rare):
            return
        line = lines[0] if len(lines) == 1 else self._rng.choice(lines)
        self.console.print(Text("  " + line.format_map(_KeepMissing(fmt)), style=PERSONA_STYLE))

    def repair_stage(self, round: int, total: int) -> None:
        """The on-screen stage label of a repair round ("reforge N/3"); normal mode only."""
        if self.normal:
            self.console.print(Text("  " + REPAIR_STAGE.format(round=round, total=total), style="dim"))

    def verdict(self, index: int, total: int, orig_name: str, new_name: str,
                verdict: str, detail: str = "", *, cost_usd: float | None = None) -> None:
        """One line per function. ``cost_usd`` is the running total so far, if known."""
        verdict = verdict.upper()
        self.verdicts.append({
            "index": index, "total": total, "orig_name": orig_name,
            "new_name": new_name, "verdict": verdict, "detail": detail,
        })
        if self.json:
            return
        width = len(str(total))
        line = Text()
        line.append(f"[{index:>{width}}/{total}] ", style="dim")
        line.append(orig_name)
        if new_name and new_name != orig_name:
            line.append(" -> ", style="dim")
            line.append(new_name, style="bold")
        line.append("  ")
        line.append(f"{verdict:<14}", style=VERDICT_STYLES.get(verdict, "bold"))
        if detail:
            line.append(" " + detail, style="dim")
        if cost_usd is not None:
            line.append(f"  ({_money(cost_usd)} so far)", style="dim")
        self.console.print(line)

    def info(self, msg: str) -> None:
        self.messages.append(msg)
        if not self.json:
            self.console.print(Text(msg))

    def warning(self, msg: str) -> None:
        """A caveat about the results (normal and quiet mode, on stderr). Not collected for json mode: the command
        puts what it is about in a structured field instead."""
        if msg and not self.json:
            line = Text("warning: ", style="bold yellow")
            line.append(msg)
            self.err_console.print(line, soft_wrap=True)

    def error(self, msg: str) -> None:
        self.errors.append(msg)
        if not self.json:
            line = Text("error: ", style="bold red")
            line.append(msg)
            self.err_console.print(line)

    def summary(self, counts: dict[str, int], cost_usd: float | None = None,
                tokens: dict[str, int] | None = None) -> dict[str, Any]:
        """Print the end-of-run tally (not in json mode) and return it as a dict."""
        data: dict[str, Any] = {"counts": dict(counts), "cost_usd": cost_usd,
                                "tokens": dict(tokens) if tokens else None}
        if self.json:
            return data
        self.console.print()
        if self.normal and _banner.has_colour(self.console) and any(counts.values()):
            self.console.print(tile_text(counts, self.console.width))
        else:
            self._counts_line(counts)
        extra = []
        if cost_usd is not None:
            extra.append(f"cost {_money(cost_usd)}")
        if tokens:
            extra.append(", ".join(f"{k} {v:,}" for k, v in tokens.items()) + " tokens")
        if extra:
            self.console.print(Text("  ".join(extra), style="dim"))
        return data

    def _counts_line(self, counts: dict[str, int]) -> None:
        """The plain tally: quiet mode, and where there is no colour for tiles."""
        line = Text()
        for name, n in counts.items():
            if line:
                line.append("  ")
            line.append(f"{name.upper()} ", style=VERDICT_STYLES.get(name.upper(), "bold"))
            line.append(str(n))
        self.console.print(line)

    def emit_json(self, obj: Any) -> None:
        """Print the single JSON document of a json-mode run (no-op otherwise)."""
        if not self.json:
            return
        if self.emitted:
            raise RuntimeError("emit_json called twice")
        self.emitted = True
        click.echo(json.dumps(obj, indent=2, default=str), file=sys.stdout)
