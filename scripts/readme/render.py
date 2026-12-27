"""Render the README's terminal pictures (docs/images/*.svg) from a real session transcript.

    uv run python scripts/readme/mcp_session.py WORKDIR      # drives drdoom mcp, writes WORKDIR/transcript.json
    uv run python scripts/readme/render.py WORKDIR           # writes docs/images/*.svg

Every line of tool output shown comes from the transcript (or from `drdoom setup`, run here), copied as it is
or cut, with each cut marked "…". Two edits are made to every text: the scratch folder the run used is shown
as ~/demo, and the home folder as ~. The lines the agent says are not tool output: they stand in for what
Claude would write, and are marked as such in the README. Colours: verdicts PROVEN green, BOUNDED purple,
TESTED yellow, COUNTEREXAMPLE
red, UNSUPPORTED grey. The banner is the CLI's own (drdoom.banner, two-tone as in a colour terminal). The
verdict tiles under the status table come from the CLI's own tile function (drdoom.persona.tile_text), fed
that table's counts: drdoom_status itself returns text without tiles.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path

from rich.console import Console, Group
from rich.panel import Panel
from rich.terminal_theme import TerminalTheme
from rich.text import Text

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
OUT = ROOT / "docs" / "images"
WIDTH = 100

GREEN, PURPLE, YELLOW, RED, GREY = "#3fb950", "#a371f7", "#e3b341", "#f85149", "#8b949e"
DIM, CYAN, WHITE = "#8b949e", "#79c0ff", "#e6edf3"
VERDICT_STYLE = {"PROVEN": GREEN, "BOUNDED": PURPLE, "TESTED": YELLOW, "COUNTEREXAMPLE": RED,
                 "UNSUPPORTED": GREY, "UNKNOWN": GREY, "REJECTED": RED, "todo": DIM}

THEME = TerminalTheme(
    (13, 17, 23), (230, 237, 243),
    [(72, 79, 88), (255, 123, 114), (63, 185, 80), (210, 153, 34), (88, 166, 255), (188, 140, 255),
     (57, 197, 207), (177, 186, 196)],
    [(110, 118, 129), (255, 161, 152), (86, 211, 100), (227, 179, 65), (121, 192, 255), (210, 168, 255),
     (86, 212, 221), (240, 246, 252)])

# Rich's own template, without the web fonts it would fetch (an <img> on GitHub can't load them anyway).
FORMAT = re.sub(r"@font-face \{\{.*?\}\}\s*", "", Console.save_svg.__kwdefaults__["code_format"], flags=re.S)
FORMAT = FORMAT.replace("font-family: Fira Code, monospace;",
                        "font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, \"Liberation Mono\", monospace;")


def scrub(text: str, work: Path) -> str:
    text = text.replace(str(work), "~/demo").replace(str(ROOT), "~/drdoom")
    return text.replace(str(Path.home()), "~")


def verdict_line(line: str) -> Text:
    """A line with each verdict word in its colour."""
    t = Text(line)
    for word, colour in VERDICT_STYLE.items():
        if word == "todo":
            continue
        for m in re.finditer(rf"\b{word}\b(?: \(K=\d+\))?", line):
            t.stylize(f"bold {colour}", m.start(), m.end())
    return t


def save(console: Console, name: str, title: str) -> Path:
    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / f"{name}.svg"
    console.save_svg(str(path), title=title, theme=THEME, code_format=FORMAT, unique_id=f"drdoom-{name}")
    return path


def new_console(width: int = WIDTH) -> Console:
    return Console(record=True, width=width, force_terminal=True, color_system="truecolor", file=open(os.devnull, "w"))


def by_label(log: list[dict], label: str) -> dict:
    (e,) = [e for e in log if e.get("label") == label]
    return e


def lines_of(e: dict, work: Path) -> list[str]:
    return scrub(e["text"], work).splitlines()


def pick(lines: list[str], *starts: str) -> list[str]:
    """The lines that start with one of `starts`, in order (each start matches its first line only)."""
    out = []
    for s in starts:
        out.append(next(l for l in lines if l.startswith(s)))
    return out


# --------------------------------------------------------------------------------------------- pictures

def you(c: Console, text: str) -> None:
    c.print(Text("> ", style=f"bold {DIM}") + Text(text, style=f"bold {WHITE}"))
    c.print()


def agent(c: Console, text: str) -> None:
    for j, piece in enumerate(wrap(text, WIDTH - 2)):
        c.print(Text("● " if j == 0 else "  ", style=WHITE) + Text(piece, style=WHITE), no_wrap=True)


def call(c: Console, tool: str, args: str) -> None:
    c.print(Text("● ", style=GREEN) + Text(f"drdoom - {tool}", style=f"bold {WHITE}") + Text(f" (MCP)({args})", style=DIM))


def wrap(line: str, width: int) -> list[str]:
    """`line` cut at spaces into pieces of at most `width` characters (keeping its leading spaces on the first)."""
    import textwrap
    pad = len(line) - len(line.lstrip(" "))
    return textwrap.wrap(line, width, initial_indent="", subsequent_indent=" " * pad,
                         break_long_words=True, break_on_hyphens=False, drop_whitespace=True) or [""]


def result(c: Console, lines: list[str], width: int = WIDTH) -> None:
    for i, line in enumerate(lines):
        for j, piece in enumerate(wrap(line, width - 5)):
            lead = "  ⎿  " if i == 0 and j == 0 else "     "
            c.print(Text(lead, style=DIM) + verdict_line(piece), no_wrap=True)


def code(c: Console, src: str, mark: str | None = None) -> None:
    for line in src.rstrip().splitlines():
        t = Text("       " + line, style=CYAN)
        if mark and mark in line:
            t.stylize(f"bold {RED}", 7 + line.index(mark), 7 + line.index(mark) + len(mark))
        c.print(t)


def hero(log: list[dict], work: Path) -> Path:
    """The counterexample, the fix and the proof for clamp, as a Claude Code session."""
    c = new_console()
    bug, fixed = by_label(log, "prove clamp (bug)"), by_label(log, "prove clamp (fixed)")
    you(c, "Decompile the stripped binary ~/demo/target with drdoom")
    agent(c, "I'll open it with drdoom, read its rules, and recover each function, callees first.")
    c.print(Text("  … drdoom_open, drdoom_rules, drdoom_function …", style=DIM))
    c.print()
    call(c, "drdoom_prove", 'function: "0x201190", name: "clamp", c_source: …')
    code(c, "if (value > high)\n    return high;\nif (value < low)\n    return low;\nreturn value;", "value > high")
    bl = lines_of(bug, work)
    result(c, [bl[0], *pick(bl, "differs in:", "inputs", "  arg 0", "  arg 1", "  arg 2", "concrete replay",
                             "  return value:")])
    c.print()
    agent(c, "The binary tests the low bound first. Mine tests the high bound first, which differs when low > high.")
    c.print()
    call(c, "drdoom_prove", 'function: "0x201190", name: "clamp", c_source: …')
    code(c, "if (value < low)\n    return low;\nif (value > high)\n    return high;\nreturn value;")
    fl = lines_of(fixed, work)
    result(c, [fl[0], *[l for l in fl[1:] if l.startswith(("The compiled C", "Wrote"))]])
    c.print()
    z3 = next(e for e in log if e.get("command") == "z3 clamp.smt2")
    c.print(Text("$ ", style=DIM) + Text("z3 ~/demo/drdoom-out/target/clamp.smt2", style=WHITE))
    c.print(Text(z3["stdout"].strip(), style=f"bold {GREEN}"))
    return save(c, "hero", "Claude Code + drdoom")


def status(log: list[dict], work: Path) -> Path:
    e = by_label(log, "status target")
    c = new_console()
    lines = lines_of(e, work)
    c.print(Text("● ", style=GREEN) + Text("drdoom - drdoom_status", style=f"bold {WHITE}")
            + Text(' (MCP)(binary: "~/demo/target")', style=DIM))
    for i, line in enumerate(lines):
        if line.startswith("Next:") or line.startswith("Every function is done"):
            continue
        for j, piece in enumerate(wrap(line, WIDTH - 5)):
            lead = "  ⎿  " if i == 0 and j == 0 else "     "
            t = verdict_line(piece)
            if piece.lstrip().startswith("#"):
                t.stylize(f"bold {DIM}")
            c.print(Text(lead, style=DIM) + t, no_wrap=True)
    counts: dict[str, int] = {}
    for f in e["structured"]["functions"]:
        v = f["verdict_text"].split(" (")[0]
        counts[v] = counts.get(v, 0) + 1
    from drdoom import persona
    c.print()
    c.print(persona.tile_text(counts, WIDTH))
    return save(c, "status", "drdoom_status")


def recheck(log: list[dict], work: Path) -> Path:
    c = new_console(124)
    for e in [e for e in log if e.get("label") == "check"]:
        cmd = e["command"]
        shown = cmd.replace("drdoom-out/target", "~/demo/drdoom-out/target")
        c.print(Text("$ ", style=DIM) + Text(shown, style=WHITE))
        out = scrub(e["stdout"], work).rstrip().splitlines()      # stderr holds only progress lines
        if "recheck.py" in cmd:
            # The table and the totals; the notes and the closing "what a pass shows" paragraph are cut.
            top = next(i for i, l in enumerate(out) if l.startswith("file "))
            end = next(i for i, l in enumerate(out) if l.startswith("Notes:"))
            out = ["…"] + out[top:end] + ["…", out[-1]]
        for line in out:
            t = verdict_line(line)
            for word, colour in (("unsat", GREEN), ("OK", GREEN), ("ok", GREEN)):
                for m in re.finditer(rf"\b{word}\b", line):
                    t.stylize(f"bold {colour}", m.start(), m.end())
            c.print(t, overflow="fold")
        c.print()
    return save(c, "recheck", "re-checking the certificates")


def setup_picture(work: Path) -> Path:
    """`drdoom setup`, run here, with the banner as the CLI prints it in a colour terminal."""
    from drdoom import banner
    env = dict(os.environ, NO_COLOR="1", COLUMNS="120", DRDOOM_HOME=str(work / "home"))
    if "DRDOOM_GHIDRA" in os.environ:
        env["GHIDRA_INSTALL_DIR"] = os.environ["DRDOOM_GHIDRA"]
    r = subprocess.run(["uv", "run", "--quiet", "--project", str(ROOT), "drdoom", "--quiet", "setup"],
                       cwd=ROOT, env=env, capture_output=True, text=True, stdin=subprocess.DEVNULL)
    c = new_console(112)
    c.print(Text("$ ", style=DIM) + Text("uv run drdoom setup", style=WHITE))
    c.print(banner.banner_panel(two_tone=True))
    text = r.stdout
    if "DRDOOM_GHIDRA" in os.environ:            # where this machine keeps Ghidra is nobody's business
        g = Path(os.environ["DRDOOM_GHIDRA"])
        text = text.replace(str(g), f"~/{g.name}")
    for line in scrub(text, work).rstrip().splitlines():
        if line.startswith(("Config:", "Saved ghidra_dir")):
            continue
        t = Text(line)
        if "✓" in line:
            t.stylize(f"bold {GREEN}", line.index("✓"), line.index("✓") + 1)
        if line.startswith("All checks passed"):
            t.stylize(f"bold {GREEN}")
        c.print(t, overflow="ellipsis", no_wrap=True)
    return save(c, "setup", "drdoom setup")


def tested(log: list[dict], work: Path) -> Path:
    c = new_console()
    e = by_label(log, "prove dot8")
    call(c, "drdoom_prove", 'binary: "~/demo/dot8", name: "dot_product_8x16", c_source: …')
    lines = lines_of(e, work)
    result(c, [l for l in lines if l.strip()][:4])
    return save(c, "tested", "a TESTED result")


def _indent(lines: list[str]) -> list[str]:
    return [("  ⎿  " if i == 0 else "     ") + l for i, l in enumerate(lines)]


def _section(lines: list[str], start: str, end: str) -> list[str]:
    i = next(n for n, l in enumerate(lines) if l.startswith(start))
    j = next(n for n, l in enumerate(lines) if n > i and l.startswith(end))
    return lines[i:j + 1]


def walkthrough(log: list[dict], work: Path) -> str:
    """The README's plugin walkthrough: a Claude Code session as text, tool results verbatim or cut ("…")."""
    out: list[str] = ["> /drdoom:prove ~/demo/target", ""]

    def tool(name: str, args: str, lines: list[str]) -> None:
        out.append(f"● drdoom - {name} (MCP)({args})")
        out.extend(_indent(lines))
        out.append("")

    def say(text: str) -> None:
        out.append(f"● {text}")
        out.append("")

    def c_source(src: str) -> None:
        out.extend("       " + l for l in src.rstrip().splitlines())

    op = lines_of(by_label(log, "open"), work)
    rows = [l for l in op if re.match(r"^\s+\d+\s+0x", l)]
    head = op[:op.index(next(l for l in op if l.lstrip().startswith("#"))) + 1]
    tool("drdoom_open", 'binary: "~/demo/target"', [*head, *rows[:3], "     …", rows[-1], "", op[-1]])
    rules = by_label(log, "rules")["text"]
    tool("drdoom_rules", "", [rules.splitlines()[0],
                              f"… ({len(rules):,} characters: what the prover compares, how to write C it can prove)"])
    fn = lines_of(by_label(log, "function clamp"), work)
    tool("drdoom_function", 'binary: "~/demo/target", function: "0x201190"',
         [fn[0], "…", *_section(fn, "<ghidra_decompilation>", "</ghidra_decompilation>"),
          "", *_section(fn, "<disassembly>", "</disassembly>"), "…"])
    say("FUN_00201190 clamps its first argument between the other two. Submitting it as clamp.")
    import importlib.util
    spec = importlib.util.spec_from_file_location("mcp_session", Path(__file__).with_name("mcp_session.py"))
    ms = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(ms)
    proto = 'prototype: "int32_t clamp(int32_t value, int32_t low, int32_t high)"'
    out.append(f'● drdoom - drdoom_prove (MCP)(binary: "~/demo/target", function: "0x201190", name: "clamp",')
    out.append(f"    {proto}, c_source:")
    c_source(ms.CLAMP_BUG)
    out.append("  )")
    bug = [l for l in lines_of(by_label(log, "prove clamp (bug)"), work) if l != ""]
    k = bug.index(next(l for l in bug if l.startswith("memory bytes"))) + 1
    bug[k] = ", ".join(bug[k].split(", ")[:2]) + ", …"          # nine zero bytes: two shown
    out.extend(_indent(bug))
    out.append("")
    say("On those inputs low > high. The binary tests the low bound first and my C tests the high bound "
        "first. Swapping the two tests.")
    out.append(f'● drdoom - drdoom_prove (MCP)(binary: "~/demo/target", function: "0x201190", name: "clamp",')
    out.append(f"    {proto}, c_source:")
    c_source(ms.CLAMP_FIXED)
    out.append("  )")
    out.extend(_indent([l for l in lines_of(by_label(log, "prove clamp (fixed)"), work) if l != ""]))
    out.append("")
    out.append("  …")
    out.append("")
    sl = [l for l in lines_of(by_label(log, "prove string_length"), work) if l != ""]
    out.append('● drdoom - drdoom_prove (MCP)(binary: "~/demo/target", function: "0x2012e0", '
               'name: "string_length", …)')
    out.extend(_indent(sl))
    out.append("")
    out.append("  …")
    out.append("")
    st = lines_of(by_label(log, "status target"), work)
    tool("drdoom_status", 'binary: "~/demo/target"', st)
    return "\n".join(l.rstrip() for l in out).rstrip() + "\n"


def tested_md(log: list[dict], work: Path) -> str:
    out = ['● drdoom - drdoom_prove (MCP)(binary: "~/demo/dot8", function: "0x201120", name: "dot_product_8x16",',
           '    prototype: "int32_t dot_product_8x16(const int16_t *a, const int16_t *b)", c_source: …)']
    out.extend(_indent([l for l in lines_of(by_label(log, "prove dot8"), work) if l != ""]))
    return "\n".join(l.rstrip() for l in out) + "\n"


def main() -> None:
    work = Path(sys.argv[1]).resolve()
    log = json.loads((work / "transcript.json").read_text())
    for p in (hero(log, work), status(log, work), recheck(log, work), setup_picture(work)):
        print("wrote", p.relative_to(ROOT))
    (HERE / "walkthrough.txt").write_text(walkthrough(log, work))
    (HERE / "tested.txt").write_text(tested_md(log, work))
    print("wrote scripts/readme/walkthrough.txt and tested.txt (pasted into README.md)")


if __name__ == "__main__":
    main()
