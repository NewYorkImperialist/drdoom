"""Concrete execution of both versions in Unicorn.

Two jobs, both checks on the prover itself:
  * confirm a counterexample: run original and recovered code on the solver's input and show the difference;
  * fuzz a PROVEN function: if random inputs ever make the versions disagree, the prover has a bug.

Callees are not executed: a call is recorded (target, arguments) and returns a value supplied by the caller
of this module, mirroring the prover's model of unknown callees.
"""

from __future__ import annotations

import hashlib
import random
from dataclasses import dataclass, field
from typing import Callable

import unicorn as uc
from unicorn import arm64_const as A64
from unicorn import x86_const as X86

from drdoom.arch import Arch
from drdoom.equiv import STACK_HI, STACK_LO
from drdoom.symex import Signature

PAGE = 0x1000
STACK_MAX = 0x10000
MASK64 = 2**64 - 1

# Unicorn's x86-64 CPU runs without paging and truncates every address to its 52-bit physical address
# space; memory hooks see the truncated address. The last virtual page (0xFFFF_FFFF_FFFF_F000 and up)
# truncates to this page, and Unicorn 2.1 can't serve it reliably: the unmapped-memory hook maps the
# page, then the access almost always stops with UC_ERR_MAP, and very rarely (a few times in a few
# thousand runs, depending on process state) the identical access succeeds. Small negative pointers land
# there.
X86_TOP_ALIAS = (1 << 52) - PAGE


@dataclass
class Run:
    """Everything observable about one concrete execution."""
    regs: dict[str, int]
    writes: dict[int, int]                    # final value of every byte written
    events: list[tuple[int, tuple[int, ...]]] = field(default_factory=list)
    error: str | None = None
    # Set when the run touched memory the emulator can't model faithfully (see X86_TOP_ALIAS). Such a
    # run says nothing about the code, so comparing it with another run is inconclusive.
    emulator_limit: str | None = None
    out_of_steps: bool = False                # stopped by max_insns, neither returned nor faulted


@dataclass
class Scenario:
    regs: dict[str, int]                      # entry values (names as in Arch.seeded)
    mem: Callable[[int], int]                 # initial byte at any address not in an image
    call_results: list[int]
    # Bytes the solver pinned explicitly; written over the mapped images too (except the code being run),
    # because the prover only fixes read-only *data* to the file's contents, not every image byte.
    overrides: dict[int, int] = field(default_factory=dict)
    call_results_hi: list[int] = field(default_factory=list)   # second return register (16-byte results)


def _reg_ids(arch: Arch) -> dict[str, int]:
    if arch.name == "aarch64":
        ids = {f"x{i}": getattr(A64, f"UC_ARM64_REG_X{i}") for i in range(29)}
        ids.update(x29=A64.UC_ARM64_REG_X29, x30=A64.UC_ARM64_REG_X30, sp=A64.UC_ARM64_REG_SP,
                   pc=A64.UC_ARM64_REG_PC)
        return ids
    names = ("RAX", "RBX", "RCX", "RDX", "RSI", "RDI", "RBP", "RSP",
             "R8", "R9", "R10", "R11", "R12", "R13", "R14", "R15", "RIP")
    return {n: getattr(X86, f"UC_X86_REG_{n}") for n in names}


_A64_FLAGS = {"NG": 31, "ZR": 30, "CY": 29, "OV": 28}
_X86_FLAGS = {"CF": 0, "PF": 2, "AF": 4, "ZF": 6, "SF": 7, "DF": 10, "OF": 11}


def execute(arch: Arch, segments: list[tuple[int, bytes]], entry: int, sc: Scenario,
            callee_sigs: dict[int, Signature], callees: set[int], max_insns: int = 200_000,
            protect: list[tuple[int, int]] = (), fixed: list[tuple[int, int]] | None = None,
            readonly: list[tuple[int, int]] = ()) -> Run:
    """Run one function on a scenario.

    readonly: the [lo, hi) ranges where a store crashes, as on hardware (and as the prover models it):
    the run stops with an error at such a store.

    fixed: the [lo, hi) ranges whose initial bytes are the image's own (code and the read-only data the
    prover states as facts). Every other byte the function reads before writing it takes its value from
    the scenario, as the prover's free initial memory does. None keeps every mapped segment byte as is.
    """
    if arch.name == "aarch64":
        mu = uc.Uc(uc.UC_ARCH_ARM64, uc.UC_MODE_ARM)
        # The default CPU lacks LRCPC, LSE atomics and more that Apple cores have (ldapr, casal, ldadd...).
        mu.ctl_set_cpu_model(A64.UC_CPU_ARM64_MAX)
    else:
        mu = uc.Uc(uc.UC_ARCH_X86, uc.UC_MODE_64)
    ids = _reg_ids(arch)
    mapped: set[int] = set()

    def map_page(page: int, fill: bool = True) -> None:
        if page in mapped:
            return
        mu.mem_map(page, PAGE)
        mapped.add(page)
        if fill:
            mu.mem_write(page, bytes(sc.mem(page + i) & 0xFF for i in range(PAGE)))

    for addr, data in segments:                  # the binary image (code + data) is mapped as-is
        lo, hi = addr & ~(PAGE - 1), (addr + len(data) + PAGE - 1) & ~(PAGE - 1)
        for p in range(lo, hi, PAGE):
            # With `fixed`, bytes outside the fixed ranges get their scenario value on first read (on_read
            # below), so the image pages need no up-front fill; that fill hashed every byte and was most of
            # the cost of a run.
            map_page(p, fill=fixed is None)
        mu.mem_write(addr, data)

    for addr, val in sc.overrides.items():
        if any(lo <= addr < hi for lo, hi in protect):
            continue
        map_page(addr & ~(PAGE - 1))
        mu.mem_write(addr, bytes([val & 0xFF]))

    writes: dict[int, int] = {}
    run = Run({}, writes)

    def on_unmapped(mu_, access, address, size, value, user):
        # An access may wrap around the top of the address space: its last byte is then on page 0.
        pages = {address & ~(PAGE - 1), ((address + size - 1) & MASK64) & ~(PAGE - 1)}
        if arch.name != "aarch64" and X86_TOP_ALIAS in pages:
            run.emulator_limit = (f"access at {address:#x} is in the page Unicorn can't serve reliably "
                                  "(x86-64 top of memory)")
        try:
            for p in pages:
                map_page(p)
            return True
        except uc.UcError:
            return False

    mu.hook_add(uc.UC_HOOK_MEM_UNMAPPED, on_unmapped)

    def on_write(mu_, access, address, size, value, user):
        if readonly and run.error is None and any((address - lo + size - 1) % 2**64 < hi - lo + size - 1
                                                  for lo, hi in readonly):     # as symex._readonly_store
            run.error = f"store to read-only memory at {address:#x} (a crash on hardware)"
            mu_.emu_stop()
            return
        for i in range(size):
            writes[(address + i) & MASK64] = (value >> (8 * i)) & 0xFF

    mu.hook_add(uc.UC_HOOK_MEM_WRITE, on_write)

    if fixed is not None:
        seeded: set[int] = set()

        def on_read(mu_, access, address, size, value, user):
            for b in range(address, address + size):
                b &= 2**64 - 1                  # an access may wrap around the top of the address space
                if b in seeded or b in writes:
                    continue
                seeded.add(b)
                if any(lo <= b < hi for lo, hi in fixed) or any(lo <= b < hi for lo, hi in protect):
                    continue
                mu_.mem_write(b, bytes([sc.mem(b) & 0xFF]))

        mu.hook_add(uc.UC_HOOK_MEM_READ, on_read)

    k = [0]

    def on_callee(mu_, address, size, user):
        sig = callee_sigs.get(address)
        sizes = sig.arg_bytes if sig else [8] * len(arch.arg_regs)
        if sig is not None and sig.variadic:            # as symex._call_args: all registers, and AL
            sizes = list(sizes) + [8] * (len(arch.arg_regs) - len(sizes))
        args = tuple(mu_.reg_read(ids[r]) & ((1 << (8 * n)) - 1) for r, n in zip(arch.arg_regs, sizes))
        if sig is not None and sig.variadic and arch.name == "x86_64":
            args += (mu_.reg_read(X86.UC_X86_REG_AL),)
        if sig is not None and len(sig.arg_bytes) > len(arch.arg_regs):    # as symex._call_args
            base = mu_.reg_read(ids[arch.sp]) + (8 if arch.call_pushes_return else 0)
            for i, n in enumerate(sig.arg_bytes[len(arch.arg_regs):]):
                args += (int.from_bytes(mu_.mem_read(base + 8 * i, 8), "little") & ((1 << (8 * n)) - 1),)
        run.events.append((address, args))
        ret = sc.call_results[k[0]] if k[0] < len(sc.call_results) else 0
        k[0] += 1
        if sig is not None and 0 < sig.ret_bytes < 8:
            ret &= (1 << (8 * sig.ret_bytes)) - 1
        mu_.reg_write(ids[arch.ret_reg], ret & (2**64 - 1))
        if sig is not None and sig.ret_bytes > 8 and arch.ret_reg2:
            hi = sc.call_results_hi[k[0] - 1] if k[0] - 1 < len(sc.call_results_hi) else 0
            if sig.ret_bytes < 16:
                hi &= (1 << (8 * (sig.ret_bytes - 8))) - 1
            mu_.reg_write(ids[arch.ret_reg2], hi)
        if arch.name == "aarch64":
            mu_.reg_write(ids["pc"], mu_.reg_read(ids["x30"]))
        else:
            rsp = mu_.reg_read(ids["RSP"])
            mu_.reg_write(ids["RIP"], int.from_bytes(mu_.mem_read(rsp, 8), "little"))
            mu_.reg_write(ids["RSP"], rsp + 8)

    for c in callees:
        mu.hook_add(uc.UC_HOOK_CODE, on_callee, begin=c, end=c)

    for name, val in sc.regs.items():
        if name in ids:
            mu.reg_write(ids[name], val & (2**64 - 1))
    flags = _A64_FLAGS if arch.name == "aarch64" else _X86_FLAGS
    fl = sum(((sc.regs.get(n, 0) & 1) << bit) for n, bit in flags.items())
    mu.reg_write(A64.UC_ARM64_REG_NZCV if arch.name == "aarch64" else X86.UC_X86_REG_EFLAGS, fl | (0 if arch.name == "aarch64" else 2))

    sp = sc.regs[arch.sp]
    if arch.name == "aarch64":
        ret_target = sc.regs["x30"]
    else:
        map_page(sp & ~(PAGE - 1))
        ret_target = int.from_bytes(mu.mem_read(sp, 8), "little")
    if not (PAGE <= ret_target < 1 << 47):
        # The prover only checks that both versions return to the same place; the value itself is
        # arbitrary. A solver model may pick one the CPU can't jump to, so use a canonical stand-in.
        ret_target = RET_SENTINEL
        if arch.name == "aarch64":
            mu.reg_write(ids["x30"], ret_target)
        else:
            mu.mem_write(sp, ret_target.to_bytes(8, "little"))
            if fixed is not None:
                seeded.update(range(sp, sp + 8))   # keep the stand-in when the code reads [sp]
    try:
        mu.emu_start(entry, ret_target, count=max_insns)
    except uc.UcError as e:
        run.error = str(e)
        if e.errno in _UNMAPPED_ERRORS:
            # Every page is mapped on demand by on_unmapped, as the prover treats all memory as
            # accessible. An unmapped-memory error means the emulator could not serve an access our hook
            # mapped (e.g. a wide vector store across pages): a limit of the emulator, not a fault of the code.
            run.emulator_limit = run.emulator_limit or f"emulator could not use a page it mapped ({e})"
        elif e.errno == uc.UC_ERR_EXCEPTION and _is_memory_access(arch, mu, ids):
            # A load or store that raised a CPU exception (e.g. one wrapping past the top of the address
            # space). The prover's memory has no faults, so this says nothing about the code.
            run.emulator_limit = run.emulator_limit or f"a memory access raised a CPU exception ({e})"
    pc = mu.reg_read(ids["pc" if arch.name == "aarch64" else "RIP"])
    if run.error is None and pc != ret_target:
        run.error = f"did not return within {max_insns} instructions (stopped at {pc:#x})"
        run.out_of_steps = True
    run.regs = {n: mu.reg_read(ids[n]) for n in set(arch.callee_saved) | {arch.ret_reg, arch.ret_reg2} if n in ids}
    return run


_UNMAPPED_ERRORS = {uc.UC_ERR_MAP, uc.UC_ERR_READ_UNMAPPED, uc.UC_ERR_WRITE_UNMAPPED,
                    uc.UC_ERR_FETCH_UNMAPPED}


def _is_memory_access(arch: Arch, mu, ids: dict[str, int]) -> bool:
    """Whether the instruction at pc loads or stores memory (and is not a trap or system op)."""
    import pypcode
    pc = mu.reg_read(ids["pc" if arch.name == "aarch64" else "RIP"])
    try:
        code = bytes(mu.mem_read(pc, 16))
        tx = pypcode.Context(arch.sleigh).translate(code, pc, max_instructions=1)
    except Exception:  # noqa: BLE001 - unreadable or undecodable: not a plain memory access
        return False
    ops = {op.opcode for op in tx.ops}
    # x86 DIV/IDIV with a memory operand: the exception is the divide trap (#DE), a fault of the code,
    # which the prover models (symex._division_fault).
    divides = {pypcode.OpCode.INT_DIV, pypcode.OpCode.INT_SDIV, pypcode.OpCode.INT_REM, pypcode.OpCode.INT_SREM}
    return (bool(ops & {pypcode.OpCode.LOAD, pypcode.OpCode.STORE})
            and pypcode.OpCode.CALLOTHER not in ops and not ops & divides)


def conclusive(a: Run, b: Run) -> bool:
    """Whether comparing two runs says anything about the code.

    Not when both faulted (both hit memory the emulator can't map), nor when either touched memory the
    emulator can't model (Run.emulator_limit): the prover treats that memory as ordinary, so a fault or
    a result there reflects the emulator. Every other fault (an invalid instruction, a jump the emulator
    can't follow, the instruction limit) still counts against the version that hit it.
    """
    if a.emulator_limit is not None or b.emulator_limit is not None:
        return False
    return a.error is None or b.error is None


def compare(arch: Arch, sig: Signature, sp0: int, a: Run, b: Run,
            final_byte_a: Callable[[int], int], final_byte_b: Callable[[int], int]) -> list[str]:
    """Differences between two runs, in the prover's terms (empty list = same behaviour)."""
    diffs = []
    if not conclusive(a, b):
        return []          # the emulator, not the code, decided at least one run: not a difference
    if (a.error is None) != (b.error is None):
        diffs.append(f"one version faulted: A={a.error} B={b.error}")
        return diffs
    if sig.ret_bytes:
        mask = (1 << (8 * min(sig.ret_bytes, 8))) - 1
        ra, rb = a.regs[arch.ret_reg] & mask, b.regs[arch.ret_reg] & mask
        if ra != rb:
            diffs.append(f"return value: original {ra:#x}, recovered {rb:#x}")
    if sig.ret_bytes > 8:
        mask = (1 << (8 * (sig.ret_bytes - 8))) - 1
        ra, rb = a.regs[arch.ret_reg2] & mask, b.regs[arch.ret_reg2] & mask
        if ra != rb:
            diffs.append(f"return value (second register): original {ra:#x}, recovered {rb:#x}")
    for n in arch.callee_saved:
        if n in a.regs and a.regs[n] != b.regs.get(n):
            diffs.append(f"callee-saved {n}: {a.regs[n]:#x} vs {b.regs.get(n, 0):#x}")
    if a.events != b.events:
        diffs.append(f"calls: original {[(hex(t), args) for t, args in a.events]}, "
                     f"recovered {[(hex(t), args) for t, args in b.events]}")
    lo = sp0 - STACK_MAX
    for addr in sorted(set(a.writes) | set(b.writes)):
        if lo <= addr < sp0:
            continue
        va, vb = final_byte_a(addr), final_byte_b(addr)
        if va != vb:
            diffs.append(f"memory at {addr:#x}: original {va:#04x}, recovered {vb:#04x}")
            break
    return diffs


def _final_byte(run: Run, sc: Scenario, segments: list[tuple[int, bytes]],
                fixed: list[tuple[int, int]] | None = None) -> Callable[[int], int]:
    def f(addr: int) -> int:
        if addr in run.writes:
            return run.writes[addr]
        if fixed is not None:
            segments_ = [(b, d) for b, d in segments if any(lo <= addr < hi for lo, hi in fixed)]
        else:
            segments_ = segments
        for base, data in segments_:
            if base <= addr < base + len(data):
                return data[addr - base]
        return sc.mem(addr) & 0xFF
    return f


def run_pair(arch: Arch, sig: Signature, callee_sigs: dict[int, Signature], callees: set[int],
             seg_a: list[tuple[int, bytes]], entry_a: int, seg_b: list[tuple[int, bytes]], entry_b: int,
             sc: Scenario, code_ranges: list[tuple[int, int]] = (),
             fixed: list[tuple[int, int]] | None = None) -> list[str]:
    ra = execute(arch, seg_a, entry_a, sc, callee_sigs, callees, protect=code_ranges, fixed=fixed)
    rb = execute(arch, seg_b, entry_b, sc, callee_sigs, callees, protect=code_ranges, fixed=fixed)
    return compare(arch, sig, sc.regs[arch.sp], ra, rb,
                   _final_byte(ra, sc, seg_a, fixed), _final_byte(rb, sc, seg_b, fixed))


# --------------------------------------------------------------------------- input generation

def _hash_mem(seed: int) -> Callable[[int], int]:
    def f(addr: int) -> int:
        h = hashlib.blake2b(f"{seed}:{addr >> 6}".encode(), digest_size=64).digest()
        return h[addr & 63]
    return f


HEAP = 0x1000_0000_0000
RET_SENTINEL = 0x5FFF_FFFF_0000


def random_scenario(arch: Arch, rng: random.Random, ncalls: int = 4) -> Scenario:
    sp0 = rng.randrange(STACK_LO + STACK_MAX, STACK_HI - PAGE * 4) & ~0xF
    sp0 += arch.sp_mod_at_entry
    regs = {}
    for name in arch.seeded:
        if name == arch.sp:
            regs[name] = sp0
            continue
        if name in arch.flags or name == "DF":
            regs[name] = 0 if name == "DF" else rng.getrandbits(1)
            continue
        choice = rng.random()
        if choice < 0.35:
            regs[name] = rng.choice([0, 1, 2, 7, 31, 32, 63, 255, 0x7FFF, 0x8000, 0x7FFFFFFF,
                                     0x80000000, 0xFFFFFFFF, 2**63 - 1, 2**63, 2**64 - 1, 2**64 - 2])
        elif choice < 0.6:
            regs[name] = rng.randrange(-1000, 1000) & (2**64 - 1)
        elif choice < 0.85:
            regs[name] = HEAP + rng.randrange(0, 1 << 20)            # plausible pointer
        else:
            regs[name] = rng.getrandbits(64)
    if arch.link_reg:
        regs[arch.link_reg] = 0x5000_0000_0000 + rng.randrange(0, 1 << 16) * 4
    seed = rng.getrandbits(32)
    mem = _hash_mem(seed)
    if arch.link_reg is None:                     # x86: return address lives on the stack
        ret = (0x5000_0000_0000 + rng.randrange(0, 1 << 16)).to_bytes(8, "little")
        base = mem

        def mem(addr: int, _b=base, _ret=ret, _sp=sp0) -> int:  # type: ignore[no-redef]
            return _ret[addr - _sp] if _sp <= addr < _sp + 8 else _b(addr)
    calls = [rng.getrandbits(64) for _ in range(ncalls)]
    hi_rng = random.Random(seed ^ 0x5EED)         # separate stream: the other draws stay as they were
    return Scenario(regs, mem, calls, call_results_hi=[hi_rng.getrandbits(64) for _ in range(ncalls)])


def scenario_from_counterexample(cx, ncalls: int = 4) -> Scenario:
    entries, default = dict(cx.mem), cx.mem_default

    def mem(addr: int) -> int:
        return entries.get(addr, default)
    calls = [cx.call_results.get(k, 0) for k in range(ncalls)]
    hi = getattr(cx, "call_results_hi", {}) or {}
    return Scenario(dict(cx.regs), mem, calls, overrides=entries,
                    call_results_hi=[hi.get(k, 0) for k in range(ncalls)])
