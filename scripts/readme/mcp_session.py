"""Drive `drdoom mcp` over stdio JSON-RPC, the way Claude Code does, and save every tool result.

The README's "In action" section and the SVGs in docs/images/ come from the transcript this writes. The C
submitted here is written by hand, standing in for what Claude would write; every result that comes back is
DrDoom's real output. No model and no API key are used.

    uv run python scripts/readme/mcp_session.py WORKDIR

WORKDIR gets the binaries, DrDoom's output (WORKDIR/drdoom-out) and transcript.json. Needs clang, ld.lld,
llvm-strip (Homebrew's llvm is found too) and a Ghidra that `drdoom setup` or GHIDRA_INSTALL_DIR points at.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent


def tool(name: str) -> str:
    for d in ("/opt/homebrew/opt/llvm/bin", "/usr/local/opt/llvm/bin"):
        if Path(d, name).exists():
            return str(Path(d, name))
    found = shutil.which(name)
    if not found:
        raise SystemExit(f"{name} not found")
    return found


def build(work: Path, stem: str, src: Path, entry: str = "0") -> Path:
    """`src` as a stripped static x86-64 ELF: the README's Linux build of examples/target.c, then llvm-strip.
    `entry`: the ELF entry point (Ghidra finds no function in a stripped binary whose one function nothing
    calls, unless it is the entry point)."""
    obj, elf, stripped = work / f"{stem}.o", work / f"{stem}.elf", work / stem
    subprocess.run([tool("clang"), "--target=x86_64-linux-gnu", "-O2", "-ffreestanding", "-fno-pic",
                    "-c", str(src), "-o", str(obj)], check=True)
    subprocess.run([tool("ld.lld"), f"--entry={entry}", "-o", str(elf), str(obj)], check=True)
    subprocess.run([tool("llvm-strip"), str(elf), "-o", str(stripped)], check=True)
    return stripped


class Client:
    """A minimal MCP client: newline-delimited JSON-RPC on the server's stdin and stdout."""

    def __init__(self, work: Path):
        env = dict(os.environ, DRDOOM_HOME=str(work / "home"))
        if "DRDOOM_GHIDRA" in os.environ:
            env["GHIDRA_INSTALL_DIR"] = os.environ["DRDOOM_GHIDRA"]
        self.p = subprocess.Popen(
            ["uv", "run", "--quiet", "--project", str(ROOT), "--extra", "ghidra", "drdoom", "mcp",
             "--out-root", str(work / "drdoom-out")],
            cwd=work, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, bufsize=1)
        self.next_id = 0
        self.log: list[dict] = []

    def send(self, msg: dict) -> None:
        self.p.stdin.write(json.dumps(msg) + "\n")
        self.p.stdin.flush()

    def request(self, method: str, params: dict) -> dict:
        self.next_id += 1
        rid = self.next_id
        self.send({"jsonrpc": "2.0", "id": rid, "method": method, "params": params})
        while True:
            line = self.p.stdout.readline()
            if not line:
                raise RuntimeError("the server closed its output")
            msg = json.loads(line)
            if msg.get("id") == rid:
                if "error" in msg:
                    raise RuntimeError(msg["error"])
                return msg["result"]

    def call(self, name: str, args: dict, label: str = "") -> dict:
        t0 = time.monotonic()
        res = self.request("tools/call", {"name": name, "arguments": args})
        seconds = round(time.monotonic() - t0, 1)
        text = "\n".join(c["text"] for c in res.get("content", []) if c.get("type") == "text")
        entry = {"label": label, "tool": name, "arguments": args, "seconds": seconds,
                 "is_error": res.get("isError", False), "text": text, "structured": res.get("structuredContent")}
        self.log.append(entry)
        print(f"--- {label or name} ({seconds}s)\n{text[:2500]}\n", flush=True)
        return entry

    def close(self) -> None:
        self.p.stdin.close()
        self.p.wait(timeout=60)


# Claude's part, written by hand from drdoom_function's disassembly. The first clamp has a planted bug: it
# tests the upper bound first, which reads as correct and differs only when low > high.
CLAMP_BUG = """#include <stdint.h>

int32_t clamp(int32_t value, int32_t low, int32_t high)
{
    if (value > high)
        return high;
    if (value < low)
        return low;
    return value;
}
"""
CLAMP_FIXED = """#include <stdint.h>

int32_t clamp(int32_t value, int32_t low, int32_t high)
{
    if (value < low)
        return low;
    if (value > high)
        return high;
    return value;
}
"""
STR_LEN = """#include <stddef.h>

size_t string_length(const char *s)
{
    size_t n = 0;
    while (s[n] != '\\0')
        n++;
    return n;
}
"""
SCALED = """#include <stdint.h>

extern int32_t clamp(int32_t value, int32_t low, int32_t high);

int32_t scale_and_clamp(int32_t x)
{
    return clamp(x * 3, -100, 100) + 1;
}
"""
# The rest of target.c, done off screen. copy_bytes is left out: on this build its loop is vectorized, and on
# 2026-12-24 its proof was still running after 15 minutes, so it stays "todo" in the status table.
REST = {
    1: ("absolute_difference", "uint32_t absolute_difference(uint32_t a, uint32_t b)",
        "{\n    return a > b ? a - b : b - a;\n}\n"),
    2: ("rotate_left_32", "uint32_t rotate_left_32(uint32_t x, uint32_t n)",
        "{\n    n &= 31;\n    return (x << n) | (x >> ((32 - n) & 31));\n}\n"),
    3: ("is_power_of_two", "int32_t is_power_of_two(uint64_t x)",
        "{\n    return x != 0 && (x & (x - 1)) == 0;\n}\n"),
    4: ("saturate_to_int16", "int16_t saturate_to_int16(int32_t v)",
        "{\n    if (v > 32767)\n        return 32767;\n    if (v < -32768)\n        return -32768;\n"
        "    return (int16_t)v;\n}\n"),
    5: ("move_point", "void move_point(struct point *p, int32_t dx, int32_t dy)",
        "{\n    p->x += dx;\n    p->y += dy;\n    if (p->x < 0)\n        p->flags |= 1;\n}\n"),
    6: ("header_checksum", "uint32_t header_checksum(const uint8_t *b)",
        "{\n    return (uint32_t)b[0] + 3u * b[1] + 5u * b[2] + 7u * b[3]\n"
        "         + ((uint32_t)b[4] << 8) + ((uint32_t)b[5] << 16) + (uint32_t)(b[6] ^ b[7]);\n}\n"),
    7: ("next_state", "int32_t next_state(int32_t state, int32_t event)",
        "{\n    switch (state) {\n    case 0: return event == 1 ? 1 : 0;\n"
        "    case 1: return event == 2 ? 2 : (event == 9 ? 0 : 1);\n    case 2: return event == 3 ? 3 : 5;\n"
        "    case 3: return event == 4 ? 4 : 2;\n    case 4: return 0;\n    case 5: return event == 0 ? 0 : 5;\n"
        "    case 6: return event & 7;\n    default: return -1;\n    }\n}\n"),
    9: ("add_to_counter", "int32_t add_to_counter(int32_t by)",
        "{\n    counter += by;\n    return counter;\n}\n"),
    11: ("hash_bytes", "uint32_t hash_bytes(const uint8_t *p, uint32_t n)",
         "{\n    uint32_t h = 0;\n    for (uint32_t i = 0; i < n; i++)\n        h = h * 31 + p[i];\n"
         "    return h;\n}\n"),
}
POINT = ("#include <stddef.h>\n\nstruct point {\n    int32_t x, y;\n    int16_t flags;\n};\n"
         "_Static_assert(offsetof(struct point, x) == 0, \"x\");\n"
         "_Static_assert(offsetof(struct point, y) == 4, \"y\");\n"
         "_Static_assert(offsetof(struct point, flags) == 8, \"flags\");\n\n")

DOT8 = """#include <stdint.h>

int32_t dot_product_8x16(const int16_t *a, const int16_t *b)
{
    uint32_t sum = 0;
    for (int i = 0; i < 8; i++)
        sum += (uint32_t)((int32_t)a[i] * (int32_t)b[i]);
    return (int32_t)sum;
}
"""


def checks(work: Path) -> list[dict]:
    """Re-check clamp's certificate the way the README tells a reader to: plain z3, then recheck.py."""
    out = work / "drdoom-out" / "target"
    z3 = shutil.which("z3") or str(ROOT / ".venv" / "bin" / "z3")
    runs = [("z3 clamp.smt2", [z3, "clamp.smt2"], out),
            ("z3 clamp.lemmas.smt2 | sort | uniq -c", ["sh", "-c", f"'{z3}' clamp.lemmas.smt2 | sort | uniq -c"], out),
            ("z3 string_length.smt2", [z3, "string_length.smt2"], out),
            # Two files, not the whole folder: on 2026-12-24 the folder took over 15 minutes (hash_bytes).
            ("uv run python recheck/recheck.py clamp.smt2 string_length.smt2",
             ["uv", "run", "--quiet", "--project", str(ROOT), "python", str(ROOT / "recheck" / "recheck.py"),
              "clamp.smt2", "string_length.smt2"], out)]
    log = []
    for shown, argv, cwd in runs:
        r = subprocess.run(argv, cwd=cwd, capture_output=True, text=True)
        log.append({"label": "check", "command": shown, "exit": r.returncode, "stdout": r.stdout, "stderr": r.stderr})
        print(f"--- $ {shown} (exit {r.returncode})\n{r.stdout}{r.stderr}", flush=True)
    return log


def main() -> None:
    work = Path(sys.argv[1]).resolve()
    work.mkdir(parents=True, exist_ok=True)
    if sys.argv[2:] == ["--checks-only"]:
        log = json.loads((work / "transcript.json").read_text())
        log = [e for e in log if e.get("label") != "check"] + checks(work)
        (work / "transcript.json").write_text(json.dumps(log, indent=1))
        return
    target = str(build(work, "target", ROOT / "examples" / "target.c"))
    dot = str(build(work, "dot8", HERE / "dot8.c", entry="dot8"))
    c = Client(work)
    init = c.request("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                    "clientInfo": {"name": "readme-demo", "version": "0"}})
    c.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
    tools = c.request("tools/list", {})
    c.log.append({"label": "tools", "server": init.get("serverInfo"), "names": [t["name"] for t in tools["tools"]]})

    opened = c.call("drdoom_open", {"binary": target}, "open")
    funcs = opened["structured"]["functions"]
    # Functions are laid out in source order, so the n-th entry by address is target.c's n-th function.
    by_addr = sorted((int(f["entry"], 16) for f in funcs))
    clamp, scaled, strlen = (f"{by_addr[i]:#x}" for i in (0, 8, 10))
    c.call("drdoom_rules", {}, "rules")
    c.call("drdoom_function", {"binary": target, "function": clamp}, "function clamp")
    proto = "int32_t clamp(int32_t value, int32_t low, int32_t high)"
    c.call("drdoom_prove", {"binary": target, "function": clamp, "name": "clamp", "prototype": proto,
                            "c_source": CLAMP_BUG}, "prove clamp (bug)")
    c.call("drdoom_prove", {"binary": target, "function": clamp, "name": "clamp", "prototype": proto,
                            "c_source": CLAMP_FIXED}, "prove clamp (fixed)")
    c.call("drdoom_function", {"binary": target, "function": scaled}, "function scaled_clamp")
    c.call("drdoom_prove", {"binary": target, "function": scaled, "name": "scale_and_clamp",
                            "prototype": "int32_t scale_and_clamp(int32_t x)", "c_source": SCALED,
                            "callees_used": ["clamp"]}, "prove scale_and_clamp")
    c.call("drdoom_function", {"binary": target, "function": strlen}, "function str_len")
    c.call("drdoom_prove", {"binary": target, "function": strlen, "name": "string_length",
                            "prototype": "size_t string_length(const char *s)", "c_source": STR_LEN},
           "prove string_length")
    for i, (name, proto, body) in REST.items():
        entry = f"{by_addr[i]:#x}"
        fn = c.call("drdoom_function", {"binary": target, "function": entry}, f"extra function {name}")
        head = "#include <stdint.h>\n\n" + (POINT if name == "move_point" else "")
        globs = None
        if name == "add_to_counter":
            refs = fn["text"].split("<data_refs>", 1)[1].split("</data_refs>", 1)[0]
            addr = re.search(r"0x[0-9a-f]+", refs).group(0)
            head += "extern int32_t counter;\n\n"
            globs = [{"name": "counter", "address": addr}]
        args = {"binary": target, "function": entry, "name": name, "prototype": proto,
                "c_source": head + proto + "\n" + body}
        if globs:
            args["globals"] = globs
        c.call("drdoom_prove", args, f"extra prove {name}")
    c.call("drdoom_status", {"binary": target}, "status target")

    o = c.call("drdoom_open", {"binary": dot}, "open dot8")
    entry = o["structured"]["next"]
    c.call("drdoom_function", {"binary": dot, "function": entry}, "function dot8")
    c.call("drdoom_prove", {"binary": dot, "function": entry, "name": "dot_product_8x16",
                            "prototype": "int32_t dot_product_8x16(const int16_t *a, const int16_t *b)",
                            "c_source": DOT8}, "prove dot8")
    c.call("drdoom_status", {"binary": dot}, "status dot8")
    c.close()
    c.log += checks(work)
    (work / "transcript.json").write_text(json.dumps(c.log, indent=1))
    print("wrote", work / "transcript.json")


if __name__ == "__main__":
    main()
