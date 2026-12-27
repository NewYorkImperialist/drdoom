"""Record a command's terminal output with its timing, as an asciicast v2 file (no asciinema needed).

    python scripts/readme/record.py OUT.cast --cols 100 --rows 40 -- COMMAND ...

The command runs in a pseudo-terminal of that size, so it prints exactly what it prints in a terminal
(colours, live progress lines). Every chunk of output is saved with the time it arrived.
"""

from __future__ import annotations

import argparse
import codecs
import fcntl
import json
import os
import pty
import struct
import subprocess
import sys
import termios
import time


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--cols", type=int, default=100)
    ap.add_argument("--rows", type=int, default=40)
    argv = sys.argv[1:]
    if "--" not in argv:
        ap.error("give the command after --")
    cut = argv.index("--")
    a = ap.parse_args(argv[:cut])
    cmd = argv[cut + 1:]
    master, slave = pty.openpty()
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", a.rows, a.cols, 0, 0))
    env = dict(os.environ, TERM="xterm-256color", COLORTERM="truecolor", COLUMNS=str(a.cols), LINES=str(a.rows))
    env.pop("NO_COLOR", None)
    p = subprocess.Popen(cmd, stdin=slave, stdout=slave, stderr=slave, env=env, close_fds=True)
    os.close(slave)
    t0 = time.monotonic()
    events = []
    dec = codecs.getincrementaldecoder("utf-8")("replace")
    while True:
        try:
            data = os.read(master, 65536)
        except OSError:
            break
        if not data:
            break
        text = dec.decode(data)
        events.append([round(time.monotonic() - t0, 3), "o", text])
        sys.stdout.write(text)
        sys.stdout.flush()
    p.wait()
    with open(a.out, "w") as f:
        f.write(json.dumps({"version": 2, "width": a.cols, "height": a.rows, "exit": p.returncode}) + "\n")
        for e in events:
            f.write(json.dumps(e) + "\n")
    sys.exit(p.returncode)


if __name__ == "__main__":
    main()
