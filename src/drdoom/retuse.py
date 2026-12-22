"""How much of a function's return value do its callers in the original binary actually use?

The prover compares the return value only at the width of the recovered prototype. If the recovered
prototype says `void` (Ghidra often does, e.g. for a function that returns the global it updates), the
return register is never compared, and a rewrite that drops the result could be PROVEN. So before
trusting a prototype we look at every direct call site in the original: if a caller reads the return
register after the call before overwriting it, the function returns (at least) that many bytes.

The scan is linear from the instruction after the call: it follows fall-through only, and stops at the
first branch, call or return. A return right after the call (the caller passes the value straight up)
is followed one level further through the caller's own call sites. Anything the scan can't see (an
indirect use, a value read after a branch) is not counted, so the result is a lower bound: it can turn
a wrong `void` into a repair, never reject a prototype that the callers' code contradicts.
"""

from __future__ import annotations

from dataclasses import dataclass

import pypcode

from .arch import Arch

MAX_SCAN = 32                 # instructions to scan after each call
_STOP = {pypcode.OpCode.BRANCH, pypcode.OpCode.CBRANCH, pypcode.OpCode.BRANCHIND,
         pypcode.OpCode.CALL, pypcode.OpCode.CALLIND}


@dataclass(frozen=True)
class CodeRange:
    start: int
    code: bytes               # the caller's bytes, starting at `start`


@dataclass
class ReturnUse:
    width: int                # bytes of the return register some caller reads (0: no caller reads it)
    sites: int                # direct call sites found
    readers: list[int]        # addresses of the call sites whose caller reads the value


class _Lifter:
    def __init__(self, arch: Arch):
        self.arch = arch
        self.ctx = pypcode.Context(arch.sleigh)
        ret = self.ctx.registers[arch.ret_reg]
        self.ret_lo, self.ret_hi = ret.offset, ret.offset + ret.size

    def insns(self, rng: CodeRange):
        """Linear sweep: (address, length, ops) for each instruction in the range."""
        off = 0
        while off < len(rng.code):
            addr = rng.start + off
            try:
                tx = self.ctx.translate(rng.code, base_address=addr, offset=off, max_instructions=1)
            except Exception:                     # undecodable bytes (padding, data): skip a byte/word
                off += 4 if self.arch.name == "aarch64" else 1
                continue
            ops = [op for op in tx.ops if op.opcode != pypcode.OpCode.IMARK]
            length = next((op.inputs[0].size for op in tx.ops if op.opcode == pypcode.OpCode.IMARK), 0)
            if length <= 0:
                break
            yield addr, length, ops
            off += length

    def _ret_extent(self, vn) -> int:
        """Bytes of the return register this varnode covers, counted from its low end (0: none)."""
        if vn.space.name != "register":
            return 0
        lo, hi = vn.offset, vn.offset + vn.size
        if hi <= self.ret_lo or lo >= self.ret_hi:
            return 0
        return min(hi, self.ret_hi) - self.ret_lo

    def after_call(self, rng: CodeRange, call_end: int) -> str | int:
        """Scan from call_end: bytes read (int > 0), 'written', 'returned', or 'unknown'."""
        sub = CodeRange(call_end, rng.code[call_end - rng.start:])
        for n, (_, _, ops) in enumerate(self.insns(sub)):
            if n >= MAX_SCAN:
                return "unknown"
            for op in ops:
                width = max((self._ret_extent(v) for v in op.inputs), default=0)
                if width:
                    return width
                if op.opcode == pypcode.OpCode.RETURN:
                    return "returned"
                if op.output is not None and self._ret_extent(op.output) and \
                        op.output.offset <= self.ret_lo and op.output.offset + op.output.size >= self.ret_hi:
                    return "written"
                if op.output is not None and self._ret_extent(op.output):
                    continue                       # partial write: keep looking for a read of the rest
                if op.opcode in _STOP:
                    return "unknown"
        return "unknown"


def _call_sites(lifter: _Lifter, rng: CodeRange, target: int):
    """(site, end, tail) for direct calls to `target` inside `rng`; tail = a jump to it (tail call)."""
    end_of_range = rng.start + len(rng.code)
    for addr, length, ops in lifter.insns(rng):
        for op in ops:
            if op.opcode not in (pypcode.OpCode.CALL, pypcode.OpCode.BRANCH):
                continue
            dest = op.inputs[0]
            if dest.space.name != "ram" or dest.offset != target:
                continue
            tail = op.opcode == pypcode.OpCode.BRANCH
            if tail and rng.start <= target < end_of_range:
                continue                           # a jump inside the caller is not a call
            yield addr, addr + length, tail


def return_use(arch: Arch, target: int, functions: dict[int, CodeRange], depth: int = 2) -> ReturnUse:
    """How many bytes of `target`'s return value its direct callers read (scanning all `functions`).

    `functions` maps each function entry in the binary to its code. Callers that return the value
    straight away are followed through their own call sites, up to `depth` levels.
    """
    lifter = _Lifter(arch)
    return _use(lifter, target, functions, depth, set())


def _use(lifter: _Lifter, target: int, functions: dict[int, CodeRange], depth: int,
         seen: set[int]) -> ReturnUse:
    seen = seen | {target}
    width, sites, readers = 0, 0, []
    for entry, rng in functions.items():
        for site, end, tail in _call_sites(lifter, rng, target):
            sites += 1
            r = "returned" if tail else lifter.after_call(rng, end)
            if r == "returned" and depth > 0 and entry not in seen:
                up = _use(lifter, entry, functions, depth - 1, seen)
                r = up.width or "unknown"
            if isinstance(r, int):
                width = max(width, r)
                readers.append(site)
    return ReturnUse(width, sites, readers)
