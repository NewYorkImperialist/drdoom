"""The owner-approved persona items (spike/decisions/PERSONA-APPROVED.md), wired into the CLI and MCP output."""

from __future__ import annotations

import io
import json
import re

import pytest
from click.testing import CliRunner
from rich.console import Console

from drdoom import banner, persona
from drdoom.cli import main
from drdoom.persona import LINES, Events, Output

# Character for character as approved. A change here needs the owner's approval first.
APPROVED_RUN_START = [
    "{target} arrives stripped. Doom will restore its names.",
    "Every FUN_ here lives a stolen life. Doom wants the names.",
    "Doom will judge {target}, one function at a time.",
    "{target} is brought before the throne of Doom.",
]
APPROVED_FUNCTION_START = ["Doom tolerates the name {name}. Briefly."]
APPROVED = APPROVED_RUN_START + APPROVED_FUNCTION_START


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def colour_output(mode: str = "normal", seed=0, width: int = 100) -> tuple[Output, Console]:
    c = Console(record=True, width=width, force_terminal=True, color_system="truecolor", file=io.StringIO())
    return Output(mode, console=c, err_console=c, seed=seed), c


def plain_output(mode: str = "normal", seed=0) -> tuple[Output, Console]:
    c = Console(record=True, width=100, color_system=None)
    return Output(mode, console=c, err_console=c, seed=seed), c


def styles_of(c: Console) -> list[str]:
    return [str(seg.style) for seg in c._record_buffer if seg.style is not None]


# -- the approved lines ------------------------------------------------------------------------------------


def test_only_the_approved_lines_are_live():
    assert persona.approved(Events.run_start) == APPROVED_RUN_START
    assert persona.approved(Events.function_start) == APPROVED_FUNCTION_START
    assert persona.all_approved() == APPROVED
    for event in Events:
        if event not in (Events.run_start, Events.function_start):
            assert persona.approved(event) == [], event       # everything else is still a placeholder
    assert persona.CLOSING_LINES == [] and persona.closing_line({"PROVEN": 3}) is None


def test_run_start_line_is_green_and_one_of_the_approved():
    seen = set()
    for seed in range(40):
        out, c = colour_output(seed=seed)
        out.persona(Events.run_start, target="dot8.elf")
        styles = styles_of(c)
        text = c.export_text().strip()
        assert text in {ln.format(target="dot8.elf") for ln in APPROVED_RUN_START}
        assert "green" in styles and not any("italic" in s or "yellow" in s for s in styles)
        seen.add(text)
    assert len(seen) == 4                                     # all four come up


def test_function_start_line_is_rare_and_deterministic():
    names = [f"FUN_{0x401000 + 16 * i:08x}" for i in range(40)]
    picks = persona.rare_picks(names)
    assert 1 <= len(picks) <= persona.RARE_MAX and picks <= set(names)
    assert persona.rare_picks(list(reversed(names))) == picks          # given the list, always the same
    assert persona.rare_picks(names, seed="7") == persona.rare_picks(names, seed="7")
    for n in (0, 1, 2, 3):                                             # a tiny run: never every function
        assert persona.rare_picks(names[:n]) == set()
    for n in range(4, 41):
        assert len(persona.rare_picks(names[:n])) <= min(persona.RARE_MAX, n // 4) < n

    out, c = plain_output(seed=None)                                  # no seed: picked from the list alone
    out.plan_rare(names)
    for n in names:
        out.persona(Events.function_start, name=n)
    lines = c.export_text().splitlines()
    assert lines == [f"  Doom tolerates the name {n}. Briefly." for n in names if n in picks]

    out, c = plain_output()                                            # no plan: no rare lines at all
    for n in names:
        out.persona(Events.function_start, name=n)
    assert c.export_text() == ""


# -- quiet and json carry no persona text and no art ------------------------------------------------------


@pytest.mark.parametrize("mode", ["quiet", "json"])
def test_quiet_and_json_have_no_persona_text_no_art_no_tiles(mode):
    out, c = colour_output(mode)
    out.banner()
    out.run_header("t", "o", "m")
    out.persona(Events.run_start, target="t")
    out.plan_rare(["a", "b", "c", "d", "e", "f", "g", "h"])
    for n in "abcdefgh":
        out.persona(Events.function_start, name=n)
    out.repair_stage(1, 3)
    out.verdict(1, 1, "FUN_1", "f", "PROVEN")
    out.summary({"PROVEN": 3, "BOUNDED": 1})
    text = c.export_text()
    for word in ("Doom", "reforge", "██", "■", "╗"):
        assert word not in text, word
    if mode == "quiet":
        assert "PROVEN 3" in text and "BOUNDED 1" in text      # the plain tally stays


@pytest.mark.parametrize("flag", ["--quiet", "--json"])
def test_decree_says_nothing_in_quiet_or_json(flag):
    r = CliRunner().invoke(main, [flag, "decree", "x.elf"], catch_exceptions=False)
    assert r.exit_code == 0 and "Doom" not in r.output
    if flag == "--json":
        assert json.loads(r.stdout) == {"command": "decree"}
    else:
        assert r.output == ""


# -- banner -----------------------------------------------------------------------------------------------


def test_two_tone_banner_follows_the_approved_mask():
    rows, masks = banner.DRDOOM_ASCII.splitlines(), banner.DRDOOM_MASK.splitlines()
    assert len(rows) == len(masks) == 6
    for row, mask in zip(rows, masks, strict=True):
        assert len(row) == len(mask)
        for ch, m in zip(row, mask, strict=True):
            assert (m == "g") == (ch == "█") and (m == " ") == (ch == " "), (ch, m)
    art = banner.two_tone_art()
    assert art.plain == banner.DRDOOM_ASCII                     # same characters as the plain banner
    styles = {str(s.style) for s in art.spans}
    assert styles == {banner.LETTER_STYLE, banner.SHADOW_STYLE}
    assert banner.banner_panel(two_tone=True).border_style == "green"


def test_banner_is_two_tone_in_colour_and_plain_without():
    c = Console(record=True, width=100, force_terminal=True, color_system="256", file=io.StringIO())
    banner.print_banner(c)
    assert banner.SHADOW_STYLE in {str(s) for s in styles_of(c)}
    for kw in ({"color_system": None}, {"force_terminal": True, "color_system": "256", "no_color": True}):
        c = Console(record=True, width=100, file=io.StringIO(), **kw)
        banner.print_banner(c)
        assert banner.SHADOW_STYLE not in {str(s) for s in styles_of(c)}
        assert banner.DRDOOM_ASCII.splitlines()[0] in c.export_text()


def test_no_color_env_gives_the_plain_banner(monkeypatch):
    monkeypatch.setenv("NO_COLOR", "1")
    c = Console(record=True, width=100, force_terminal=True)
    assert not banner.has_colour(c)


# -- tiles ------------------------------------------------------------------------------------------------


def test_tiles_terminal_look():
    out, c = colour_output(width=80)
    out.summary({"PROVEN": 14, "BOUNDED": 4, "TESTED": 2, "COUNTEREXAMPLE": 1, "UNKNOWN": 1}, cost_usd=0.5)
    lines = [ln for ln in c.export_text(clear=False).splitlines() if ln.strip()]
    assert lines[0] == "  " + " ".join(["██"] * 22)
    assert lines[1] == "  ■ PROVEN 14   ■ BOUNDED 4   ■ TESTED 2   ■ COUNTEREXAMPLE 1   ■ UNKNOWN 1"
    assert lines[2] == "cost $0.5000"
    ansi = c.export_text(styles=True)
    assert "38;2;63;185;80m██" in ansi                          # PROVEN green
    assert "38;2;163;113;247m██" in ansi                        # BOUNDED purple


def test_tiles_wrap_and_scale():
    t = persona.tile_text({"proven": 30}, width=32)              # lower-case keys too
    rows = t.plain.splitlines()
    assert rows[0] == "  " + " ".join(["██"] * 10) and len(rows[0]) <= 32
    assert rows[-1] == "  ■ PROVEN 30" and len(rows) == 4
    t = persona.tile_text({"PROVEN": 500}, width=32)
    rows = t.plain.splitlines()
    assert len([r for r in rows if "██" in r]) <= persona.MAX_TILE_ROWS
    assert "(one tile = up to 7 functions)" in t.plain


def test_no_colour_keeps_the_plain_tally():
    out, c = plain_output()
    out.summary({"PROVEN": 7, "COUNTEREXAMPLE": 1})
    text = c.export_text()
    assert "██" not in text and "PROVEN 7  COUNTEREXAMPLE 1" in text


# -- commands ---------------------------------------------------------------------------------------------


def test_help_hides_decree_and_conquer_keeps_plain_commands():
    text = CliRunner().invoke(main, ["--help"], catch_exceptions=False).output
    assert "decree" not in text and "conquer" not in text
    for command in ("setup", "prove", "mcp", "version"):
        assert f"  {command} " in text


def test_decree_prints_one_approved_line():
    r = CliRunner().invoke(main, ["decree"], catch_exceptions=False)
    assert r.exit_code == 0
    assert r.output.strip() in [ln for ln in APPROVED if "{" not in ln]
    outputs = set()
    for _ in range(60):
        r = CliRunner().invoke(main, ["decree", "zlib.so"], catch_exceptions=False)
        outputs.add(r.output.strip())
    filled = {ln.replace("{target}", "zlib.so").replace("{name}", "zlib.so") for ln in APPROVED}
    assert outputs <= filled and len(outputs) > 1


def test_repair_stage_label_is_reforge_on_screen_only():
    out, c = plain_output()
    out.repair_stage(2, 3)
    assert c.export_text() == "  reforge 2/3\n"
    assert persona.REPAIR_STAGE.format(round=1, total=3) == "reforge 1/3"


def test_setup_error_hook_exists_but_says_nothing():
    assert Events.setup_error in persona.SETUP_ERRORS
    assert LINES[Events.setup_error][0].startswith(persona.PLACEHOLDER)
    out, c = colour_output()
    for event in persona.SETUP_ERRORS:
        out.persona(event)
    assert c.export_text() == ""


def test_no_persona_text_outside_the_approved_lines():
    # Every non-placeholder line in LINES is one of the approved ones.
    live = [ln for lines in LINES.values() for ln in lines if not ln.startswith(persona.PLACEHOLDER)]
    assert sorted(live) == sorted(APPROVED)
    assert not re.search(r"\bDoom\b", persona.REPAIR_STAGE)


# -- plugin closing line ----------------------------------------------------------------------------------


def test_status_result_carries_an_empty_closing_line(tmp_path):
    # The mechanism is approved, no line is: drdoom_status carries `closing_line`, None until one is approved.
    from drdoom import mcp_server
    from tests.helpers import original
    from tests.test_mcp import call, store_for
    from tests.test_prover import TARGET
    x86 = original(TARGET, "x86_64-elf")

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": str(x86.path), "out_dir": "out"})
        return await c.call_tool("drdoom_status", {"binary": str(x86.path)})

    status = call(mcp_server.create_server(store_for(x86, root=tmp_path)), steps)
    data = status.structured_content
    assert "closing_line" in data and data["closing_line"] is None
    assert "Doom" not in json.dumps(data) and "Doom" not in "".join(c.text for c in status.content)
