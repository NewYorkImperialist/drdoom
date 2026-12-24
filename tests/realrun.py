"""Ground truth for out-parameter tests: run the original and the recompiled function in Unicorn with the REAL
callee code (no callee model) on random inputs, and say whether they ever behave differently.

Ported from spike/rd2/realrun.py. Both images are mapped; the recompiled function calls the original's callees
at their pinned addresses, so the callee code is the same in both runs, and both runs start with the same
leftover stack bytes. Compared: the return value at the declared width, faults, and every writable-data byte
of the original image (globals a callee may have written).
"""

from __future__ import annotations

import random

import unicorn as uc
from unicorn import arm64_const as A
from unicorn import x86_const as X

PAGE = 0x1000
SENT = 0x5FFF_FFFF_0000
HEAP = 0x1000_0000_0000


def _run(pair, entry: int, regs: dict[str, int], stack_fill: bytes, steps: int = 200_000) -> dict:
    a64 = pair.arch.name == "aarch64"
    mu = uc.Uc(uc.UC_ARCH_ARM64, uc.UC_MODE_ARM) if a64 else uc.Uc(uc.UC_ARCH_X86, uc.UC_MODE_64)
    if a64:
        mu.ctl_set_cpu_model(A.UC_CPU_ARM64_MAX)
    mapped: set[int] = set()

    def mp(lo: int, hi: int) -> None:
        for p in range(lo & ~(PAGE - 1), (hi + PAGE - 1) & ~(PAGE - 1), PAGE):
            if p not in mapped:
                mu.mem_map(p, PAGE)
                mapped.add(p)
    for im in (pair.original, pair.rec.image):
        for s in im.segments:
            mp(s.addr, s.addr + len(s.data))
            mu.mem_write(s.addr, s.data)
    sp = 0x7000_0010_0000 + (0 if a64 else 8)
    mp(sp - 0x20000, sp + 0x1000)
    mu.mem_write(sp - 0x20000, stack_fill)
    mp(SENT, SENT + PAGE)
    mp(HEAP, HEAP + 0x10000)
    if a64:
        mu.reg_write(A.UC_ARM64_REG_CPACR_EL1, 0x300000)
        for k, v in regs.items():
            mu.reg_write(getattr(A, f"UC_ARM64_REG_{k.upper()}"), v)
        mu.reg_write(A.UC_ARM64_REG_SP, sp)
        mu.reg_write(A.UC_ARM64_REG_X30, SENT)
    else:
        for k, v in regs.items():
            mu.reg_write(getattr(X, f"UC_X86_REG_{k.upper()}"), v)
        mu.mem_write(sp, SENT.to_bytes(8, "little"))
        mu.reg_write(X.UC_X86_REG_RSP, sp)
    err = None
    try:
        mu.emu_start(entry, SENT, count=steps)
    except uc.UcError as e:
        err = str(e)
    ret = mu.reg_read(A.UC_ARM64_REG_X0 if a64 else X.UC_X86_REG_RAX)
    data = b"".join(bytes(mu.mem_read(s.addr, len(s.data))) for s in pair.original.segments if s.writable)
    return {"ret": ret, "data": data, "error": err}


def differs(pair, ret_bytes: int, nargs: int, runs: int = 60, seed: int = 1) -> str | None:
    """The first input on which the two versions differ with the real callees, described; None if none."""
    rng = random.Random(seed)
    names = [n.lower() for n in pair.arch.arg_regs[:nargs]]
    mask = (1 << (8 * min(ret_bytes, 8))) - 1
    for r in range(runs):
        vals = [rng.choice([0, 1, 2, 5, 7, 41, 0xff, 0x1ff, 0x7fffffff, 2**64 - 1, rng.getrandbits(32),
                            rng.getrandbits(64), HEAP + 0x100 * rng.randrange(16)]) for _ in names]
        regs = dict(zip(names, vals))
        fill = rng.randbytes(0x20000)
        oa = _run(pair, pair.entry, regs, fill)
        ob = _run(pair, pair.rec.base, regs, fill)
        what = []
        if (oa["error"] is None) != (ob["error"] is None):
            what.append(f"fault {oa['error']} vs {ob['error']}")
        if ret_bytes and (oa["ret"] & mask) != (ob["ret"] & mask):
            what.append(f"ret {oa['ret'] & mask:#x} vs {ob['ret'] & mask:#x}")
        if oa["data"] != ob["data"]:
            what.append("globals differ")
        if what:
            return f"run {r} args {[hex(v) for v in vals]}: " + ", ".join(what)
    return None


# --------------------------------------------------------------------------- the real CPU (floats)

NATIVE_BASE = 0x2000_0000_0000         # where native_differs maps the lowest segment


def _can_run(arch_name: str) -> bool:
    import platform
    import subprocess
    import sys
    if sys.platform != "darwin":
        return platform.machine() in (("aarch64", "arm64") if arch_name == "aarch64" else ("x86_64", "AMD64"))
    if arch_name == "x86_64":
        return True                    # natively or under Rosetta 2
    r = subprocess.run(["sysctl", "-n", "hw.optional.arm64"], capture_output=True, text=True, check=False)
    return r.stdout.strip() == "1"


def native_differs(pair, proto: str, inputs: list[tuple[int, ...]], decls: str = "") -> str | None:
    """Run the original and the recompiled function on this machine's CPU (arm64 natively on Apple silicon,
    x86-64 natively or under Rosetta 2) with each input (one bit pattern per parameter of `proto`, a C
    prototype; `decls` defines any struct it names), and describe the first input where the bytes they return
    differ; None if none does. Both images are mapped at the same offset from their link addresses, so
    PC-relative references between them (constants, calls from the recompiled code into the original's
    callees) still land where they did; code holding an absolute data address (x86-64 ELF test builds are
    non-PIC) can't run here (Rosetta 2 maps nothing below 0x10000000, where those images are linked). Floating-point control registers are the process defaults (round to
    nearest even, no flush-to-zero: assumption A13). Skips (pytest.skip) when the CPU can't run the code."""
    import shutil
    import subprocess
    import sys
    import tempfile
    from pathlib import Path

    import pytest

    from drdoom import cproto

    arch = pair.arch.name
    if not _can_run(arch):
        pytest.skip(f"this machine cannot run {arch} code")
    cc = shutil.which("clang") or shutil.which("cc")
    if cc is None:
        pytest.skip("no C compiler for the native harness")
    ret, _, params = cproto.split_prototype(proto)
    segs = [(s.addr, bytes(s.data), s.executable) for im in (pair.original, pair.rec.image) for s in im.segments
            if s.data]
    lo = min(a for a, _, _ in segs) & ~0x3FFF
    hi = (max(a + len(d) for a, d, _ in segs) + 0x3FFF) & ~0x3FFF
    delta = NATIVE_BASE - lo
    arrays, table = [], []
    for i, (a, d, x) in enumerate(segs):
        arrays.append(f"static const unsigned char S{i}[] = {{{','.join(str(b) for b in d)}}};")
        table.append(f"{{{a:#x}ULL, S{i}, sizeof S{i}, {int(x)}}}")
    ptype = ", ".join(params) or "void"
    loads = "\n".join(f"    {p.rsplit(' ', 1)[0] if ' ' in p.strip() else p} a{j}; memcpy(&a{j}, &in[{j}], sizeof a{j});"
                      for j, p in enumerate(params))
    names = ", ".join(f"a{j}" for j in range(len(params)))
    src = f"""#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <sys/mman.h>
#if defined(__APPLE__) && defined(__aarch64__)
#include <libkern/OSCacheControl.h>
#endif
{decls}
typedef {ret} (*F)({ptype});
{chr(10).join(arrays)}
static const struct {{ unsigned long long addr; const unsigned char *d; unsigned long n; int x; }} SEG[] = {{{", ".join(table)}}};
static void out({ret} r) {{
    unsigned char b[sizeof r]; memcpy(b, &r, sizeof r);
    for (unsigned long i = sizeof r; i-- > 0;) printf("%02x", b[i]);
    printf(" ");
}}
int main(void) {{
    unsigned long long delta = {delta:#x}ULL, lo = {lo:#x}ULL + delta, len = {hi - lo:#x}ULL;
    if (mmap((void *)lo, len, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON | MAP_FIXED, -1, 0) == MAP_FAILED)
        return 2;
    for (unsigned i = 0; i < sizeof SEG / sizeof SEG[0]; i++) memcpy((void *)(SEG[i].addr + delta), SEG[i].d, SEG[i].n);
    for (unsigned i = 0; i < sizeof SEG / sizeof SEG[0]; i++) if (SEG[i].x) {{
        unsigned long long a = (SEG[i].addr + delta) & ~0x3FFFULL, e = (SEG[i].addr + delta + SEG[i].n + 0x3FFF) & ~0x3FFFULL;
        if (mprotect((void *)a, e - a, PROT_READ | PROT_EXEC)) return 3;
#if defined(__APPLE__) && defined(__aarch64__)
        sys_icache_invalidate((void *)a, e - a);
#endif
    }}
    F fa = (F)({pair.entry:#x}ULL + delta), fb = (F)({pair.rec.base:#x}ULL + delta);
    unsigned long long in[{max(1, len(params))}];
    for (;;) {{
        for (unsigned j = 0; j < {len(params)}; j++) if (scanf("%llx", &in[j]) != 1) return 0;
        if ({len(params)} == 0 && scanf("%llx", &in[0]) != 1) return 0;
{loads}
        out(fa({names})); out(fb({names})); printf("\\n"); fflush(stdout);
    }}
}}
"""
    work = Path(tempfile.mkdtemp(prefix="drdoom-native-"))
    (work / "h.c").write_text(src)
    exe = work / "h"
    flags = ["-arch", "arm64" if arch == "aarch64" else "x86_64"] if sys.platform == "darwin" else []
    subprocess.run([cc, "-O1", "-w", *flags, str(work / "h.c"), "-o", str(exe)], check=True, capture_output=True,
                   timeout=300)
    lines = "".join(" ".join(f"{v:x}" for v in (case or (0,))) + "\n" for case in inputs)
    p = subprocess.run([str(exe)], input=lines, capture_output=True, text=True, timeout=600, check=False)
    rows = p.stdout.splitlines()
    if p.returncode != 0 or len(rows) != len(inputs):
        raise RuntimeError(f"native harness failed (exit {p.returncode}, {len(rows)} of {len(inputs)} runs): "
                           f"{p.stderr[-500:]}")
    for case, row in zip(inputs, rows):
        ra, rb = row.split()
        if ra != rb:
            return f"input {[hex(v) for v in case]}: original {ra}, recompiled {rb}"
    return None
