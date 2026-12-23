"""Output layer: verdict lines, persona lines, summaries, and the JSON mode.

Persona text lives in ``LINES``. Every entry is a neutral placeholder marked
``# TODO-approve``: the project owner approves each character line personally
before it ships, so nothing here is final dialogue. Placeholders (lines that
start with ``[placeholder]``) are never printed, so until a line is approved
``persona()`` prints nothing for its event.

Modes:
- ``normal``: banner, coloured verdict lines, approved persona lines, summary.
- ``quiet``: verdict lines, errors and the summary; no banner, no persona lines.
- ``json``: nothing while running; the command ends with one JSON document from
  ``emit_json``.
"""

from __future__ import annotations

import enum
import json
import sys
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
    # errors
    missing_ghidra = "missing_ghidra"
    missing_java = "missing_java"
    missing_credentials = "missing_credentials"
    bad_binary = "bad_binary"
    rate_limited = "rate_limited"
    solver_timeout = "solver_timeout"


# Placeholders only. Format fields (e.g. {name}) are filled from persona(**fmt);
# unknown fields are left as-is.
LINES: dict[Events, list[str]] = {
    Events.run_start: [
        "[placeholder] run starting on {target}",  # TODO-approve
    ],
    Events.function_start: [
        "[placeholder] starting function {name}",  # TODO-approve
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

MODES = ("normal", "quiet", "json")
PLACEHOLDER = "[placeholder]"          # a line not approved yet: never printed


class _KeepMissing(dict):
    def __missing__(self, key: str) -> str:
        return "{" + key + "}"


def format_line(event: Events | str, index: int = 0, **fmt: Any) -> str:
    lines = LINES[Events(event)]
    return lines[index % len(lines)].format_map(_KeepMissing(fmt))


def _money(usd: float) -> str:
    return f"${usd:,.4f}" if usd < 1 else f"${usd:,.2f}"


class Output:
    """All user-facing output of a run goes through one of these."""

    def __init__(self, mode: str = "normal", console: Console | None = None,
                 err_console: Console | None = None) -> None:
        if mode not in MODES:
            raise ValueError(f"unknown output mode {mode!r}")
        self.mode = mode
        self.console = console or Console(highlight=False)
        self.err_console = err_console or Console(stderr=True, highlight=False)
        self._rotation: dict[Events, int] = {}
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

    def persona(self, event: Events | str, **fmt: Any) -> None:
        """A character line. Shown only in normal mode, and only once the line is approved."""
        if not self.normal:
            return
        event = Events(event)
        i = self._rotation.get(event, 0)
        self._rotation[event] = i + 1
        line = format_line(event, i, **fmt)
        if line.startswith(PLACEHOLDER):
            return
        self.console.print(Text("  " + line, style="italic yellow"))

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
        line = Text()
        for name, n in counts.items():
            if line:
                line.append("  ")
            line.append(f"{name.upper()} ", style=VERDICT_STYLES.get(name.upper(), "bold"))
            line.append(str(n))
        self.console.print(line)
        extra = []
        if cost_usd is not None:
            extra.append(f"cost {_money(cost_usd)}")
        if tokens:
            extra.append(", ".join(f"{k} {v:,}" for k, v in tokens.items()) + " tokens")
        if extra:
            self.console.print(Text("  ".join(extra), style="dim"))
        return data

    def emit_json(self, obj: Any) -> None:
        """Print the single JSON document of a json-mode run (no-op otherwise)."""
        if not self.json:
            return
        if self.emitted:
            raise RuntimeError("emit_json called twice")
        self.emitted = True
        click.echo(json.dumps(obj, indent=2, default=str), file=sys.stdout)
