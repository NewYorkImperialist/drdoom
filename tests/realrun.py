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
