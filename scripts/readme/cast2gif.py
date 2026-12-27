"""Render an asciicast v2 recording (scripts/readme/record.py, mcp_anim.py) as an animated GIF.

    python cast2gif.py IN.cast OUT.gif [--max-gap 1.5] [--hold 6] [--font-size 14]

Needs Pillow and pyte (a terminal emulator), which DrDoom itself doesn't use: install them in a scratch
venv (`uv venv /tmp/gif && VIRTUAL_ENV=/tmp/gif uv pip install pillow pyte`). The output is replayed through
pyte, so cursor movement and live progress lines look as they did in the terminal. Pauses longer than
--max-gap seconds are shortened to it (a run spends most of its time waiting on Ghidra and the solver), and
the last frame is held for --hold seconds.
"""

from __future__ import annotations

import argparse
import json
import re

import pyte
from PIL import Image, ImageDraw, ImageFont

BG = (13, 17, 23)
FG = (230, 237, 243)
NAMED = {"black": (72, 79, 88), "red": (255, 123, 114), "green": (63, 185, 80), "brown": (210, 153, 34),
         "yellow": (210, 153, 34), "blue": (88, 166, 255), "magenta": (188, 140, 255), "cyan": (57, 197, 207),
         "white": (177, 186, 196), "brightblack": (110, 118, 129), "brightred": (255, 161, 152),
         "brightgreen": (86, 211, 100), "brightbrown": (227, 179, 65), "brightyellow": (227, 179, 65),
         "brightblue": (121, 192, 255), "brightmagenta": (210, 168, 255), "brightcyan": (86, 212, 221),
         "brightwhite": (240, 246, 252)}
FONT = "/System/Library/Fonts/Menlo.ttc"          # index 0 regular, 1 bold
FALLBACK = "/System/Library/Fonts/Apple Symbols.ttf"   # glyphs Menlo lacks (Claude Code's "⎿")
_missing: dict[str, bool] = {}


def lacks(font, ch: str) -> bool:
    """Whether `font` draws `ch` as its missing-glyph box."""
    if ch not in _missing:
        tofu = font.getmask("\uffff")
        m = font.getmask(ch)
        _missing[ch] = m.size == tofu.size and bytes(m) == bytes(tofu)
    return _missing[ch]
BLOCKS = "█▀▄"


def colour(c: str, default: tuple[int, int, int], bold: bool = False) -> tuple[int, int, int]:
    if c == "default":
        return default
    if len(c) == 6 and all(ch in "0123456789abcdefABCDEF" for ch in c):
        return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
    if bold and ("bright" + c) in NAMED:
        return NAMED["bright" + c]
    return NAMED.get(c, default)


def render(screen: pyte.Screen, fonts, cw: int, ch: int, pad: int) -> Image.Image:
    """fonts: [regular, bold, fallback]."""
    img = Image.new("RGB", (screen.columns * cw + 2 * pad, screen.lines * ch + 2 * pad), BG)
    d = ImageDraw.Draw(img)
    for y in range(screen.lines):
        row = screen.buffer[y]
        for x in range(screen.columns):
            c = row[x]
            if c.data in ("", " ") and c.bg == "default" and not c.reverse:
                continue
            fg, bg = colour(c.fg, FG, c.bold), colour(c.bg, BG)
            if c.reverse:
                fg, bg = bg, fg
            px, py = pad + x * cw, pad + y * ch
            if bg != BG:
                d.rectangle([px, py, px + cw - 1, py + ch - 1], fill=bg)
            if not c.data.strip():
                continue
            if c.data in BLOCKS:               # block elements fill the cell, so banners and tiles have no seams
                top = py + (ch // 2 if c.data == "▄" else 0)
                bot = py + (ch // 2 if c.data == "▀" else ch) - 1
                d.rectangle([px, top, px + cw - 1, bot], fill=fg)
            else:
                font = fonts[1 if c.bold else 0]
                d.text((px, py + 1), c.data, font=fonts[2] if lacks(font, c.data) else font, fill=fg)
    return img


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("cast")
    ap.add_argument("gif")
    ap.add_argument("--max-gap", type=float, default=1.5)
    ap.add_argument("--hold", type=float, default=6.0)
    ap.add_argument("--font-size", type=int, default=14)
    ap.add_argument("--min-frame", type=float, default=0.08, help="merge output closer together than this")
    ap.add_argument("--command", help="the command line the recording ran, typed out first after a '$ ' prompt")
    ap.add_argument("--rows", type=int, help="screen height (default: the recording's)")
    ap.add_argument("--scrub", action="append", default=[],
                    help="a scratch folder to show as ~/demo (padded with spaces, so boxes keep their width)")
    a = ap.parse_args()
    lines = open(a.cast).read().splitlines()
    head = json.loads(lines[0])
    events = [json.loads(l) for l in lines[1:]]
    for path in a.scrub:
        pat = re.compile(re.escape(path) + r"(\S*)( *)")
        pad = len(path) - len("~/demo")
        for e in events:
            e[2] = pat.sub(lambda m: "~/demo" + m.group(1) + " " * (len(m.group(2)) + pad if m.group(2) else 0), e[2])
    if a.command:                              # type the command, then shift the recording after it
        typed = [[0.6 + 0.04 * i, "o", ch] for i, ch in enumerate(a.command)]
        start = 0.6 + 0.04 * len(a.command) + 0.5
        events = ([[0.0, "o", "\x1b[2m$ \x1b[0m"]] + typed + [[start, "o", "\r\n"]]
                  + [[t + start, k, d] for t, k, d in events])
    screen = pyte.Screen(head["width"], a.rows or head["height"])
    stream = pyte.Stream(screen)
    fonts = [ImageFont.truetype(FONT, a.font_size, index=0), ImageFont.truetype(FONT, a.font_size, index=1),
             ImageFont.truetype(FALLBACK, a.font_size)]
    cw = round(fonts[0].getlength("M"))
    ch = round(a.font_size * 1.3)
    pad = 14
    frames, durations = [], []
    last_t, pending = 0.0, False
    for t, kind, data in events:
        if kind != "o":
            continue
        if pending and t - last_t >= a.min_frame:
            frames.append(render(screen, fonts, cw, ch, pad))
            durations.append(min(t - last_t, a.max_gap))
            last_t, pending = t, False
        stream.feed(data)
        pending = True
    frames.append(render(screen, fonts, cw, ch, pad))
    durations.append(a.hold)
    out_f, out_d = [frames[0]], [durations[0]]          # identical frames merge into the one before
    for f, dur in zip(frames[1:], durations[1:]):
        if f.tobytes() == out_f[-1].tobytes():
            out_d[-1] += dur
        else:
            out_f.append(f)
            out_d.append(dur)
    # One palette for every frame, so colours don't shift: the last frame's colours plus every theme colour
    # at full strength (so the verdict colours stay exact).
    swatch = list(NAMED.values()) + [BG, FG]
    strip = Image.new("RGB", (out_f[0].width, out_f[0].height + 8), BG)
    strip.paste(out_f[-1], (0, 0))
    for i, rgb in enumerate(swatch):
        strip.paste(rgb, (i * 8, out_f[0].height, i * 8 + 8, out_f[0].height + 8))
    base = strip.quantize(colors=255, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE)
    pal = [f.quantize(palette=base, dither=Image.Dither.NONE) for f in out_f]
    pal[0].save(a.gif, save_all=True, append_images=pal[1:], duration=[round(d * 1000) for d in out_d],
                loop=0, optimize=True, disposal=1)
    print(f"{a.gif}: {len(pal)} frames, {sum(out_d):.1f} s, {pal[0].size[0]}x{pal[0].size[1]}")


if __name__ == "__main__":
    main()
