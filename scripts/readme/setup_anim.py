"""Make docs/images/setup.gif: `drdoom setup`, animated. The banner wipes in from the left, then the checks come in one at a time.

    uv run python scripts/readme/setup_anim.py WORKDIR         # writes WORKDIR/setup.cast
    python scripts/readme/cast2gif.py WORKDIR/setup.cast docs/images/setup.gif \
        --command "uv run drdoom setup" --min-frame 0.02 --hold 6

The text is the same as in setup.svg (render.setup_picture): `drdoom setup` run here, with folder names
shortened the same way. Only the timing is made up: the real command prints its checks together at the
end, so the pauses are set for watching.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

from rich.text import Text

sys.path.insert(0, str(Path(__file__).resolve().parent))
from render import GREEN, ROOT, new_console, scrub  # noqa: E402

WIDTH = 112
WIPE_STEP = 4          # columns revealed per banner frame
WIPE_DT = 0.035
LINE_DT = 0.13


def cells(console, renderable) -> list[list[tuple[str, object]]]:
    """Each screen line of `renderable` as a list of (character, style)."""
    out = []
    for line in console.render_lines(renderable, console.options.update(width=WIDTH), pad=True):
        row = []
        for seg in line:
            if seg.control:
                continue
            row.extend((ch, seg.style) for ch in seg.text)
        out.append(row)
    return out


def ansi(console, row: list[tuple[str, object]]) -> str:
    """Characters with their styles, as escape codes."""
    out = []
    for ch, style in row:
        out.append(style.render(ch, color_system=console.color_system) if style else ch)
    return "".join(out)


def setup_lines(work: Path) -> list[Text]:
    env = dict(os.environ, NO_COLOR="1", COLUMNS="120", DRDOOM_HOME=str(work / "home"))
    if "DRDOOM_GHIDRA" in os.environ:
        env["GHIDRA_INSTALL_DIR"] = os.environ["DRDOOM_GHIDRA"]
    r = subprocess.run(["uv", "run", "--quiet", "--project", str(ROOT), "drdoom", "--quiet", "setup"],
                       cwd=ROOT, env=env, capture_output=True, text=True, stdin=subprocess.DEVNULL)
    text = r.stdout
    if "DRDOOM_GHIDRA" in os.environ:            # where this machine keeps Ghidra is nobody's business
        g = Path(os.environ["DRDOOM_GHIDRA"])
        text = text.replace(str(g), f"~/{g.name}")
    out = []
    for line in scrub(text, work).rstrip().splitlines():
        if line.startswith(("Config:", "Saved ghidra_dir")):
            continue
        t = Text(line[:WIDTH - 1] + "…" if len(line) > WIDTH else line)
        if "✓" in line:
            t.stylize(f"bold {GREEN}", line.index("✓"), line.index("✓") + 1)
        if line.startswith("All checks passed"):
            t.stylize(f"bold {GREEN}")
        out.append(t)
    return out


def main() -> None:
    from drdoom import banner
    work = Path(sys.argv[1]).resolve()
    work.mkdir(parents=True, exist_ok=True)
    c = new_console(WIDTH)
    panel = cells(c, banner.banner_panel(two_tone=True))
    body = [cells(c, t)[0] for t in setup_lines(work)]
    top = 2                                    # cast2gif types the command on row 1
    events: list[list] = []
    t = 0.2
    for right in range(WIPE_STEP, WIDTH + WIPE_STEP, WIPE_STEP):
        left = right - WIPE_STEP
        chunk = "".join(f"\x1b[{top + i};{left + 1}H" + ansi(c, row[left:right]) for i, row in enumerate(panel))
        events.append([round(t, 3), "o", chunk])
        t += WIPE_DT
    t += 0.4
    events.append([round(t, 3), "o", f"\x1b[{top + len(panel)};1H"])
    for row in body:
        line = "".join(ch for ch, _ in row).rstrip()
        t += 0.5 if line.startswith(("All checks", "Optional")) else LINE_DT
        events.append([round(t, 3), "o", ansi(c, row[:len(line)]) + "\r\n"])
    height = 1 + len(panel) + len(body) + 1
    cast = work / "setup.cast"
    with open(cast, "w") as f:
        f.write(json.dumps({"version": 2, "width": WIDTH, "height": height}) + "\n")
        for e in events:
            f.write(json.dumps(e) + "\n")
    print(cast)


if __name__ == "__main__":
    main()
