"""Turn the real MCP session transcript (mcp_session.py) into a terminal recording of the plugin route.

    uv run python scripts/readme/mcp_anim.py WORKDIR OUT.cast
    python scripts/readme/cast2gif.py OUT.cast docs/images/plugin.gif     # Pillow + pyte, scratch venv

It replays the same exchange as docs/images/hero.svg, one step at a time: the request, the C submitted for
clamp with a planted bug, DrDoom's COUNTEREXAMPLE, the fixed C, DrDoom's PROVEN, and z3 re-checking the
certificate. Every DrDoom line is copied from transcript.json (cut lines marked "…"); the request, the agent's
sentences and the C stand in for what Claude would type, and the C was written by hand. Pauses are chosen
for reading, not the run's real timing (the real seconds of each call are in transcript.json).
"""

from __future__ import annotations

import importlib.util
import json
import os
import sys
from pathlib import Path

from rich.console import Console
from rich.text import Text

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("render", HERE / "render.py")
r = importlib.util.module_from_spec(spec)
spec.loader.exec_module(r)

COLS, ROWS = 100, 44


class Rec:
    def __init__(self) -> None:
        self.c = Console(record=True, width=COLS, force_terminal=True, color_system="truecolor",
                         file=open(os.devnull, "w"))
        self.t = 0.0
        self.events: list[list] = []

    def flush(self, after: float) -> None:
        """Emit what was printed since the last flush, then wait `after` seconds."""
        text = self.c.export_text(styles=True, clear=True).replace("\n", "\r\n")
        if text:
            self.events.append([round(self.t, 3), "o", text])
        self.t += after

    def type(self, prefix: Text, text: str, style: str) -> None:
        self.c.print(prefix, end="")
        self.flush(0.4)
        for ch in text:
            self.c.print(Text(ch, style=style), end="")
            self.flush(0.035)
        self.c.print()
        self.flush(0.6)


def main() -> None:
    work = Path(sys.argv[1]).resolve()
    out = Path(sys.argv[2])
    log = json.loads((work / "transcript.json").read_text())
    bug, fixed = r.by_label(log, "prove clamp (bug)"), r.by_label(log, "prove clamp (fixed)")
    rec = Rec()
    c = rec.c
    rec.type(Text("> ", style=f"bold {r.DIM}"), "Decompile the stripped binary ~/demo/target with drdoom",
             f"bold {r.WHITE}")
    c.print()
    r.agent(c, "I'll open it with drdoom, read its rules, and recover each function, callees first.")
    rec.flush(0.8)
    c.print(Text("  … drdoom_open, drdoom_rules, drdoom_function …", style=r.DIM))
    c.print()
    rec.flush(1.0)
    r.call(c, "drdoom_prove", 'function: "0x201190", name: "clamp", c_source: …')
    r.code(c, "if (value > high)\n    return high;\nif (value < low)\n    return low;\nreturn value;", "value > high")
    rec.flush(1.6)
    bl = r.lines_of(bug, work)
    r.result(c, [bl[0], *r.pick(bl, "differs in:", "inputs", "  arg 0", "  arg 1", "  arg 2", "concrete replay",
                                 "  return value:")])
    c.print()
    rec.flush(4.0)
    r.agent(c, "The binary tests the low bound first. Mine tests the high bound first, which differs when low > high.")
    c.print()
    rec.flush(2.0)
    r.call(c, "drdoom_prove", 'function: "0x201190", name: "clamp", c_source: …')
    r.code(c, "if (value < low)\n    return low;\nif (value > high)\n    return high;\nreturn value;")
    rec.flush(1.6)
    fl = r.lines_of(fixed, work)
    r.result(c, [fl[0], *[l for l in fl[1:] if l.startswith(("The compiled C", "Wrote"))]])
    c.print()
    rec.flush(3.0)
    z3 = next(e for e in log if e.get("command") == "z3 clamp.smt2")
    rec.type(Text("$ ", style=r.DIM), "z3 ~/demo/drdoom-out/target/clamp.smt2", r.WHITE)
    c.print(Text(z3["stdout"].strip(), style=f"bold {r.GREEN}"))
    rec.flush(0.0)
    with out.open("w") as f:
        f.write(json.dumps({"version": 2, "width": COLS, "height": ROWS}) + "\n")
        for e in rec.events:
            f.write(json.dumps(e) + "\n")
    print("wrote", out, f"({rec.t:.1f} s)")


if __name__ == "__main__":
    main()
