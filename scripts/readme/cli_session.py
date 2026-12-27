"""Run the real `drdoom prove` CLI on a stripped build of examples/target.c, with hand-written C in Claude's place.

The README's CLI animation (docs/images/cli.gif) is a recording of this run. Everything printed is DrDoom's
own CLI output: Ghidra's analysis, the checks, the proofs, the verdicts. The one difference from a real run is
where the C comes from: instead of calling the Claude API, a stand-in returns C written by hand (the same C as
mcp_session.py: clamp first with a planted bug, then fixed when the counterexample comes back). No model and
no API key are used, so the run costs nothing.

    uv run --extra ghidra python scripts/readme/cli_session.py WORKDIR

Run it under scripts/readme/record.py to capture the terminal output with its timing.
"""

from __future__ import annotations

import importlib.util
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("mcp_session", HERE / "mcp_session.py")
ms = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ms)

from drdoom import cli  # noqa: E402
from drdoom.scribe import ScribeRequest, ScribeResult  # noqa: E402

# name -> (prototype, first answer, answer after a counterexample)
HAND = {
    "clamp": ("int32_t clamp(int32_t value, int32_t low, int32_t high)", ms.CLAMP_BUG, ms.CLAMP_FIXED),
    "string_length": ("size_t string_length(const char *s)", ms.STR_LEN, ms.STR_LEN),
}


class HandScribe:
    """Stands in for drdoom.scribe.Scribe: returns the C above, keyed by entry address. No API calls."""

    def __init__(self, names: dict[int, str]):
        self.names = names
        self.model = "none (C written by hand)"
        self.effort = "none"
        self.calls: list = []

    @property
    def total_cost_usd(self) -> float:
        return 0.0

    def _answer(self, request: ScribeRequest, attempt: int) -> ScribeResult:
        name = self.names[request.entry]
        proto, first, fixed = HAND[name]
        return ScribeResult(name=name, prototype=proto, c_source=first if attempt == 0 else fixed, globals=[],
                            callees_used=[], notes="Written by hand for the README recording.",
                            entry=request.entry, model=self.model, calls=[],
                            transcript=[{"role": "user", "content": "(hand-written)"}])

    def recover(self, request: ScribeRequest) -> ScribeResult:
        return self._answer(request, 0)

    def repair(self, request: ScribeRequest, previous: ScribeResult, feedback: str) -> ScribeResult:
        return self._answer(request, 1)


def entries(elf: Path) -> dict[str, int]:
    """Function name -> address, from the unstripped build (the stripped one has the same layout)."""
    out = subprocess.run([ms.tool("llvm-nm"), "--defined-only", str(elf)], capture_output=True, text=True,
                         check=True).stdout
    return {parts[2]: int(parts[0], 16) for parts in (l.split() for l in out.splitlines())
            if len(parts) == 3 and parts[1] in "Tt"}


def main() -> None:
    work = Path(sys.argv[1]).resolve()
    work.mkdir(parents=True, exist_ok=True)
    target = ms.build(work, "target", ms.ROOT / "examples" / "target.c")
    syms = entries(work / "target.elf")
    names = {syms["clamp"]: "clamp", syms["str_len"]: "string_length"}
    cli._check_credentials = lambda out: None                  # no API is called: see HandScribe
    cli._make_scribe = lambda model, effort: HandScribe(names)
    args = ["prove", "target", "--out", "drdoom-out/target"]
    for addr in names:
        args += ["-f", f"{addr:#x}"]
    import os
    os.chdir(work)
    cli.main(args, prog_name="drdoom")


if __name__ == "__main__":
    main()
