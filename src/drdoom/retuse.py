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
from typing import Callable

import pypcode

from . import decode_check
from .arch import Arch

MAX_SCAN = 32                 # instructions to scan after each call
_STOP = {pypcode.OpCode.BRANCH, pypcode.OpCode.CBRANCH, pypcode.OpCode.BRANCHIND,
         pypcode.OpCode.CALL, pypcode.OpCode.CALLIND}


@dataclass(frozen=True)
class CodeRange:
    """One function's code: the contiguous range holding its entry, and in `more` the other ranges of its body
    (Ghidra's bodies need not be contiguous: case blocks placed after another function, cold blocks). Every
    piece is the function's code: call sites in any of them count, and a jump into any of them stays inside."""
    start: int
    code: bytes               # the caller's bytes, starting at `start`
    more: tuple["CodeRange", ...] = ()    # the body's other ranges, disjoint from this one and each other

    @property
    def pieces(self) -> tuple["CodeRange", ...]:
        return (self, *self.more)

    def holds(self, addr: int) -> bool:
        """`addr` is in one of the function's ranges."""
        return self.start <= addr < self.start + len(self.code) or \
            any(p.start <= addr < p.start + len(p.code) for p in self.more)


def body_range(entry: int, pieces: list[tuple[int, bytes]]) -> CodeRange | None:
    """A function's CodeRange from its body's ranges as (start, code): overlapping or adjacent ranges merged (no
    byte is swept twice), the one holding `entry` first. None when no range holds it."""
    merged: list[tuple[int, bytearray]] = []
    for lo, code in sorted(((lo, bytes(c)) for lo, c in pieces if c), key=lambda t: t[0]):
        if merged and lo <= merged[-1][0] + len(merged[-1][1]):
            plo, pc = merged[-1]
            pc.extend(code[plo + len(pc) - lo:])
        else:
            merged.append((lo, bytearray(code)))
    rngs = [CodeRange(lo, bytes(c)) for lo, c in merged]
    head = next((r for r in rngs if r.start <= entry < r.start + len(r.code)), None)
    if head is None:
        return None
    return CodeRange(head.start, head.code, tuple(r for r in rngs if r is not head))


@dataclass
class ReturnUse:
    width: int                # bytes of the return register some caller reads (0: no caller reads it)
    sites: int                # direct call sites found
    readers: list[int]        # addresses of the call sites whose caller reads the value
    unreadable: str = ""      # why the answer is "all of it": LLVM decodes some code otherwise (`unreadable`)


def unreadable(arch: Arch, functions: dict[int, CodeRange], skip: int | None = None) -> str:
    """Why the binary's code can't be read as SLEIGH reads it ('' when it can): decode_check's problems in
    any function but `skip`'s (the function asked about, whose own code the proof and the testing check). Any
    other function counts, as a call can hide in bytes SLEIGH misreads (decode-check-review.md F2:
    `66 66 b8 00 00 89 03` is a mov of an immediate to SLEIGH and `mov ax, 0; mov [rbx], eax` to the CPU,
    which reads the callee's result). Each answer here is then the safe one: every byte is read. The whole
    binary goes to LLVM once (decode_check.check_functions remembers the answer). Only `skip`'s own ranges at
    or above its entry are left out: those are what the proof and the testing read as its code
    (pipeline.function_code). Its ranges below the entry count like any other function's, and so do the gaps
    between its ranges, which can hold another function (a caller whose misread bytes could hide a call)."""
    probs = decode_check.check_functions(arch, [(p.start, p.code) for r in functions.values() for p in r.pieces])
    own = functions.get(skip) if skip is not None else None
    if own is not None:
        mine = [(max(p.start, skip), p.start + len(p.code)) for p in own.pieces if p.start + len(p.code) > skip]
        probs = [p for p in probs if p.why.startswith(decode_check.UNAVAILABLE)
                 or not any(lo <= p.addr < hi for lo, hi in mine)]
    return decode_check.reason(probs, "the binary's code") if probs else ""


class _Lifter:
    def __init__(self, arch: Arch, reg: str | None = None):
        self.arch = arch
        self.ctx = pypcode.Context(arch.sleigh)
        ret = self.ctx.registers[reg or arch.ret_reg]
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

    def _ret_bytes(self, vn) -> set[int]:
        """Offsets (from the register's low end) of the return register's bytes this varnode covers."""
        if vn.space.name != "register":
            return set()
        return {b - self.ret_lo for b in range(max(vn.offset, self.ret_lo), min(vn.offset + vn.size, self.ret_hi))}

    def after_call(self, rng: CodeRange, call_end: int) -> str | int:
        """Scan from call_end: bytes read (int > 0), 'written', 'returned', or 'unknown'.

        A read counts only the bytes the caller has not overwritten since the call: on x86-64
        `mov ...,%eax` lifts to `EAX = ...; RAX = zext(EAX)`, and the zext reads the EAX just written,
        not the callee's value. The count is from the register's low end to the highest such byte read.
        `xor %eax,%eax` (a caller's own `return 0`) gives 0 whatever eax held: not a read."""
        sub = CodeRange(call_end, rng.code[call_end - rng.start:])
        size = self.ret_hi - self.ret_lo
        written: set[int] = set()            # bytes of the return register overwritten since the call
        for n, (_, _, ops) in enumerate(self.insns(sub)):
            if n >= MAX_SCAN:
                return "unknown"
            for op in ops:
                if not _zero_idiom(op):
                    fresh = set().union(*(self._ret_bytes(v) for v in op.inputs)) - written
                    if fresh:
                        return max(fresh) + 1
                if op.opcode == pypcode.OpCode.RETURN:
                    return "returned"
                if op.output is not None and self._ret_extent(op.output):
                    written |= self._ret_bytes(op.output)
                    if len(written) == size:
                        return "written"
                    continue                       # partial write: keep looking for a read of the rest
                if op.opcode in _STOP:
                    return "unknown"
        return "unknown"


# Ops whose result is the same constant whenever both inputs are the same varnode (x ^ x, x - x, x < x,
# ...): `xor %eax,%eax` and `sub %eax,%eax` (and the flags the latter computes) do not read eax's value.
_SAME_INPUT_CONST = {pypcode.OpCode.INT_XOR, pypcode.OpCode.INT_SUB, pypcode.OpCode.INT_EQUAL,
                     pypcode.OpCode.INT_NOTEQUAL, pypcode.OpCode.INT_LESS, pypcode.OpCode.INT_SLESS,
                     pypcode.OpCode.INT_LESSEQUAL, pypcode.OpCode.INT_SLESSEQUAL, pypcode.OpCode.INT_SBORROW}


def _zero_idiom(op) -> bool:
    """`x ^ x`, `x - x` and the like: a constant, so the op does not read x's value."""
    if op.opcode not in _SAME_INPUT_CONST or len(op.inputs) != 2:
        return False
    a, b = op.inputs
    return a.space.name == b.space.name and a.offset == b.offset and a.size == b.size and a.space.name != "const"


def _call_sites(lifter: _Lifter, rng: CodeRange, target: int):
    """(site, end, tail, piece) for direct calls to `target` in any of `rng`'s pieces (the piece holding the
    call); tail = a jump to it (tail call)."""
    for piece in rng.pieces:
        for addr, length, ops in lifter.insns(piece):
            for op in ops:
                if op.opcode not in (pypcode.OpCode.CALL, pypcode.OpCode.BRANCH):
                    continue
                dest = op.inputs[0]
                if dest.space.name != "ram" or dest.offset != target:
                    continue
                tail = op.opcode == pypcode.OpCode.BRANCH
                if tail and rng.holds(target):
                    continue                       # a jump inside the caller is not a call
                yield addr, addr + length, tail, piece


def return_use(arch: Arch, target: int, functions: dict[int, CodeRange], depth: int = 2,
               noreturn: Callable[[int], bool] | None = None, reg: str | None = None) -> ReturnUse:
    """How many bytes of `target`'s return value its direct callers read (scanning all `functions`).

    `functions` maps each function entry in the binary to its code. Callers that return the value
    straight away are followed through their own call sites, up to `depth` levels. `noreturn(addr)`: the
    code at addr never returns (noreturn.py). The bytes after a call to such a target are not read: they are
    not the caller's continuation (often they are the next function's code). `reg`: another result register
    to ask about instead (arch.ret_reg2: the second half of a 9-16 byte result; signature review 9 F1).
    """
    lifter = _Lifter(arch, reg)
    why = unreadable(arch, functions, skip=target)
    if why:
        return ReturnUse(lifter.ret_hi - lifter.ret_lo, 0, [], why)
    return _use(lifter, target, functions, depth, set(), noreturn)


def _use(lifter: _Lifter, target: int, functions: dict[int, CodeRange], depth: int,
         seen: set[int], noreturn: Callable[[int], bool] | None = None) -> ReturnUse:
    seen = seen | {target}
    width, sites, readers = 0, 0, []
    try:
        ends = bool(noreturn is not None and noreturn(target))
    except Exception:  # noqa: BLE001 - no answer: it may return
        ends = False
    for entry, rng in functions.items():
        for site, end, tail, piece in _call_sites(lifter, rng, target):
            sites += 1
            if ends:
                continue                           # nothing comes back: the bytes after the call aren't its result
            r = "returned" if tail else lifter.after_call(piece, end)
            if r == "returned" and depth > 0 and entry not in seen:
                up = _use(lifter, entry, functions, depth - 1, seen, noreturn)
                r = up.width or "unknown"
            if isinstance(r, int):
                width = max(width, r)
                readers.append(site)
    return ReturnUse(width, sites, readers)


# =========================================================================== demanded bits
#
# `return_use` answers "does any caller read the return register, and how many bytes of it". That is
# enough to catch a wrong `void`, but not a too-narrow return type, and "bytes read" over-counts: an
# arm64 caller of a `uint8_t` function reads all of w0 and then masks it with `and w0, w0, #0xff`.
#
# The *demanded bits* of a value are the bits that can affect anything observable later (memory,
# calls, branches, the function's own result...). They are computed by a backward bit-level liveness
# analysis over the caller's P-code: start from what is observable at the exits and walk back, op by
# op, asking for each op "which input bits can change the demanded output bits?". `x & 0xff` needs only
# the low 8 bits of x; `x + y` needs every bit of x and y up to the highest demanded output bit (carries
# move up, never down); a comparison or a 64-bit store needs every bit. Any op the analysis does not
# understand demands all of its inputs, so the result is an over-approximation: bits outside the
# demanded mask provably cannot affect the caller's behaviour.

FULL = (1 << 64) - 1
MAX_DEPTH = 6                 # levels of "the caller returns the value straight up" followed

_OP = pypcode.OpCode
_ADDLIKE = {_OP.INT_ADD, _OP.INT_SUB, _OP.INT_MULT, _OP.INT_2COMP}
_BITWISE = {_OP.INT_XOR, _OP.INT_NEGATE, _OP.COPY, _OP.CAST}


def _low(nbits: int) -> int:
    return (1 << nbits) - 1


def _upto(mask: int) -> int:
    """Every bit up to (and including) the highest set bit of `mask`."""
    return _low(mask.bit_length())


def mask_width(mask: int) -> int:
    """Bytes of the register covered by `mask` counting from the low end (0x1ff -> 2)."""
    return (mask.bit_length() + 7) // 8


class _St:
    """Liveness state: demanded-bit mask per byte of register/unique space (`full`: every byte of every
    register is demanded unless overridden, used after an indirect jump to an unknown place)."""

    __slots__ = ("full", "m")

    def __init__(self, full: bool = False, m: dict | None = None):
        self.full = full
        self.m = m if m is not None else {}

    def copy(self) -> "_St":
        return _St(self.full, dict(self.m))

    def byte(self, key) -> int:
        v = self.m.get(key)
        return v if v is not None else (0xFF if self.full and key[0] == "register" else 0)

    def get(self, vn) -> int:
        sp = vn.space.name
        if sp not in ("register", "unique"):
            return 0
        out = 0
        for i in range(vn.size):
            out |= self.byte((sp, vn.offset + i)) << (8 * i)
        return out

    def kill(self, vn) -> None:
        sp = vn.space.name
        if sp in ("register", "unique"):
            for i in range(vn.size):
                self.m[(sp, vn.offset + i)] = 0

    def add(self, vn, mask: int) -> None:
        sp = vn.space.name
        if sp not in ("register", "unique") or not mask:
            return
        for i in range(vn.size):
            b = (mask >> (8 * i)) & 0xFF
            if b:
                k = (sp, vn.offset + i)
                self.m[k] = self.byte(k) | b

    def join(self, other: "_St") -> "_St":
        out = _St(self.full or other.full, {})
        for k in set(self.m) | set(other.m):
            out.m[k] = self.byte(k) | other.byte(k)
        return out

    def same(self, other: "_St") -> bool:
        if self.full != other.full:
            return False
        return all(self.byte(k) == other.byte(k) for k in set(self.m) | set(other.m))


def _demand_inputs(op, d: int) -> list[int]:
    """Bits of each input of a data op that can affect the demanded bits `d` of its output."""
    ins = op.inputs
    sizes = [8 * v.size for v in ins]
    full_in = [_low(s) for s in sizes]
    oc = op.opcode
    if d == 0 or _zero_idiom(op):                   # nothing demanded, or `x ^ x`: a constant
        return [0] * len(ins)
    const = [v.space.name == "const" for v in ins]
    if oc in _BITWISE:
        return [d & full_in[0]] + [0] * (len(ins) - 1)
    if oc == _OP.INT_ZEXT:
        return [d & full_in[0]]
    if oc == _OP.INT_SEXT:
        m = d & full_in[0]
        if d >> sizes[0]:
            m |= 1 << (sizes[0] - 1)                 # the sign bit fills the demanded upper bits
        return [m]
    if oc == _OP.SUBPIECE:
        return [(d << (8 * ins[1].offset)) & full_in[0], 0]
    if oc == _OP.PIECE:                              # PIECE(hi, lo): lo is the low part
        return [(d >> sizes[1]) & full_in[0], d & full_in[1]]
    if oc in (_OP.INT_AND, _OP.INT_OR):
        if const[1] or const[0]:
            ci, vi = (1, 0) if const[1] else (0, 1)
            c = ins[ci].offset
            keep = c if oc == _OP.INT_AND else ~c   # AND with 0 / OR with 1: that bit is fixed
            out = [0, 0]
            out[vi] = d & keep & full_in[vi]
            return out
        return [d & full_in[0], d & full_in[1]]
    if oc == _OP.INT_XOR:
        return [d & full_in[0], d & full_in[1]]
    if oc in _ADDLIKE:
        return [_upto(d) & f for f in full_in]
    if oc == _OP.INT_LEFT and const[1]:
        return [(d >> ins[1].offset) & full_in[0], 0]
    if oc == _OP.INT_LEFT:
        return [_upto(d) & full_in[0], full_in[1]]
    if oc in (_OP.INT_RIGHT, _OP.INT_SRIGHT) and const[1]:
        k = ins[1].offset
        m = (d << k) & full_in[0]
        if oc == _OP.INT_SRIGHT and k and (d >> max(sizes[0] - k, 0)):
            m |= 1 << (sizes[0] - 1)
        return [m, 0]
    return full_in                                   # comparisons, carries, division, loads, ...


class _Func:
    """One function's instructions (every piece of its body), lifted once."""

    def __init__(self, lifter: _Lifter, rng: CodeRange, entry: int):
        self.rng = rng
        self.entry = entry
        self.spans = [(p.start, p.start + len(p.code)) for p in rng.pieces]
        self.insns = sorted((i for p in rng.pieces for i in lifter.insns(p)), key=lambda i: i[0])
        self.index = {a: i for i, (a, _, _) in enumerate(self.insns)}
        self.preds: dict[int, set[int]] = {a: set() for a, _, _ in self.insns}
        for i, (a, n, ops) in enumerate(self.insns):
            if a + n in self.preds:
                self.preds[a + n].add(a)
            for op in ops:
                if op.opcode in (_OP.BRANCH, _OP.CBRANCH) and op.inputs[0].space.name == "ram":
                    t = op.inputs[0].offset
                    if t in self.preds:
                        self.preds[t].add(a)

    def inside(self, addr: int) -> bool:
        for lo, hi in self.spans:
            if lo <= addr < hi:
                return True
        return False


@dataclass
class SiteDemand:
    caller: int               # entry of the calling function
    site: int                 # address of the call (or tail-call jump)
    mask: int                 # bits of the return register this caller demands
    tail: bool = False        # a tail call: the caller returns the value, so its own callers decide
    note: str = ""


@dataclass
class DemandedBits:
    mask: int                 # bits of the return register some caller may depend on
    known: int                # the union over the known direct call sites only
    sites: list[SiteDemand]
    open: bool                # callers we cannot see (exported, address taken, ...) or the analysis gave up
    reasons: list[str]

    @property
    def width(self) -> int:
        return mask_width(self.mask)


class DemandAnalysis:
    """Demanded bits of return values (callers' side) and of arguments (callees' side) in one binary.

    `functions` maps entry -> code. `open_callers`: entries that may be called from code we cannot see
    (exported symbols, functions whose address escapes). Either a set (those callers demand the whole
    register) or a dict entry -> the mask assumed for the unseen callers (e.g. the ABI width of a type
    taken from a header, or of the recovered prototype if the user accepts that assumption).
    `interprocedural`: at a direct call to a known function, demand only the registers that callee's
    own code can depend on (its live-in bits), instead of every argument register in full.
    """

    def __init__(self, arch: Arch, functions: dict[int, CodeRange], open_callers=frozenset(),
                 interprocedural: bool = True, max_depth: int = MAX_DEPTH,
                 noreturn: Callable[[int], bool] | None = None):
        self.arch = arch
        self.lifter = _Lifter(arch)
        self.regs = self.lifter.ctx.registers
        self.functions = functions
        self.open_callers = dict(open_callers) if isinstance(open_callers, dict) else \
            {e: FULL for e in open_callers}
        self.interprocedural = interprocedural
        self.max_depth = max_depth
        # `noreturn(addr)`: the code at addr never returns (noreturn.py, from the original's evidence). A call to
        # it ends the path: the bytes after it are not this function's continuation (often the next function).
        self.noreturn = noreturn
        self._funcs: dict[int, _Func] = {}
        self._live: dict[tuple[int, int], tuple[dict, dict]] = {}
        self._ret: dict[int, DemandedBits] = {}
        self._entry: dict[int, _St] = {}
        self._busy: set[int] = set()
        self._nr: dict[int, bool] = {}
        self._unread: dict = {}                      # `unreadable` by skipped entry (shared by `with_open`)
        self._ret_vn = self.regs[arch.ret_reg]
        arg = list(arch.arg_regs)
        if arch.name == "x86_64":
            arg.append("AL")                         # variadic calls pass the vector-register count in AL
        self._arg_vns = [self.regs[r] for r in arg]
        self._clobber = [self.regs[r] for r in (*arch.caller_saved, *arch.flags)]
        self._keep = [self.regs[r] for r in arch.callee_saved]

    # -- queries -----------------------------------------------------------------------------

    def with_open(self, open_callers) -> "DemandAnalysis":
        """The same analysis with other open callers. What does not depend on them (the lifted code, the
        liveness of each function for a given demand on its result, the callees' live-in registers) is
        shared, so asking about several sets of open callers lifts and analyses each function once."""
        other = DemandAnalysis.__new__(DemandAnalysis)
        other.__dict__.update(self.__dict__)
        other.open_callers = dict(open_callers) if isinstance(open_callers, dict) else \
            {e: FULL for e in open_callers}
        other._ret = {}
        other._busy = set()
        return other

    def callers(self, target: int) -> set[int]:
        """Entries of the functions with a direct call or tail call to `target`."""
        return {e for e in self.functions if any(True for _ in self._sites_in(self._func(e), target))}

    def transitive_callers(self, target: int) -> set[int]:
        """Every function from which a chain of direct calls and tail calls reaches `target`."""
        out, todo = set(), [target]
        while todo:
            for c in self.callers(todo.pop()):
                if c not in out:
                    out.add(c)
                    todo.append(c)
        out.discard(target)
        return out

    def never_returns(self, target: int | None) -> bool:
        if target is None or self.noreturn is None:
            return False
        if target not in self._nr:
            try:
                self._nr[target] = bool(self.noreturn(target))
            except Exception:  # noqa: BLE001 - no answer: the call may return
                self._nr[target] = False
        return self._nr[target]

    def unreadable(self, skip: int | None = None) -> str:
        """`unreadable` for the analysed functions: when not '', the answers that rest on them are the safe
        ones. A function's demanded result skips its own code; the registers a function reads do not."""
        if skip not in self._unread:
            self._unread[skip] = unreadable(self.arch, self.functions, skip)
        return self._unread[skip]

    def ret_demand(self, target: int, depth: int = 0) -> DemandedBits:
        """Union of the bits of `target`'s return value that its callers demand."""
        if target in self._ret:
            return self._ret[target]
        if self.unreadable(target):
            return DemandedBits(FULL, FULL, [], True, [self.unreadable(target)])
        if self.never_returns(target):
            # Nothing comes back from it, so no caller can read a result.
            return DemandedBits(0, 0, [], False, ["it never returns"])
        if target in self._busy or depth > self.max_depth:
            why = "recursive call chain" if target in self._busy else "call chain too deep"
            return DemandedBits(FULL, FULL, [], True, [why])
        self._busy.add(target)
        try:
            sites, reasons = [], []
            for entry in self.functions:
                f = self._func(entry)
                for site, tail in self._sites_in(f, target):
                    if tail:
                        up = self.ret_demand(entry, depth + 1)
                        sites.append(SiteDemand(entry, site, up.mask, True, "returned to its own callers"))
                    else:
                        sites.append(SiteDemand(entry, site, self._after_call(entry, site, depth)))
            known = 0
            for s in sites:
                known |= s.mask
            is_open = target in self.open_callers
            mask = known
            if is_open:
                mask |= self.open_callers[target]
                reasons.append(f"callers outside the analysed code (exported or address taken) assumed "
                               f"to demand {self.open_callers[target]:#x}")
            res = DemandedBits(mask, known, sites, is_open, reasons)
        finally:
            self._busy.discard(target)
        if depth == 0:              # deeper results may contain cut-offs that depend on the current chain
            self._ret[target] = res
        return res

    def param_demand(self, entry: int) -> list[int]:
        """Bits of each argument register (in `arch.arg_regs` order) the function's code can depend on."""
        st = self._entry_state(entry)
        return [st.get(self.regs[r]) for r in self.arch.arg_regs]

    # -- the liveness analysis ----------------------------------------------------------------

    def _func(self, entry: int) -> _Func:
        if entry not in self._funcs:
            self._funcs[entry] = _Func(self.lifter, self.functions[entry], entry)
        return self._funcs[entry]

    def _sites_in(self, f: _Func, target: int):
        for a, n, ops in f.insns:
            for op in ops:
                if op.opcode in (_OP.CALL, _OP.BRANCH, _OP.CBRANCH) and \
                        op.inputs[0].space.name == "ram" and op.inputs[0].offset == target:
                    tail = op.opcode != _OP.CALL
                    if tail and f.inside(target):
                        continue                     # a jump inside the function, not a call
                    yield a, tail
                    break

    def _after_call(self, entry: int, site: int, depth: int) -> int:
        """Demanded bits of the return register just after the call at `site`. They can depend on
        what the caller's own callers demand of *its* result: only ask when it makes a difference."""
        lo = self._site_masks(entry, 0)[site]
        hi = self._site_masks(entry, FULL)[site]
        if lo == hi:
            return lo
        up = self.ret_demand(entry, depth + 1)
        return self._site_masks(entry, up.mask)[site]

    def _site_masks(self, entry: int, ret_mask: int) -> dict[int, int]:
        return self._liveness(entry, ret_mask)[1]

    def _entry_state(self, entry: int) -> _St:
        if entry not in self._entry:
            if entry in self._busy or entry not in self.functions or self.unreadable():
                return self._all_args()
            self._busy.add(entry)
            try:
                states, _ = self._liveness(entry, FULL)
                self._entry[entry] = states.get(entry, _St())
            finally:
                self._busy.discard(entry)
        return self._entry[entry]

    def _all_args(self) -> _St:
        st = _St()
        for vn in self._arg_vns:
            st.add(vn, _low(8 * vn.size))
        return st

    def _call_demand(self, target: int | None) -> _St:
        """Registers a call to `target` may read (beyond the stack pointer)."""
        if target is not None and self.interprocedural and target in self.functions:
            return self._entry_state(target)
        return self._all_args()

    def _exit_state(self, ret_mask: int) -> _St:
        st = _St()
        for vn in self._keep:
            st.add(vn, _low(8 * vn.size))
        st.add(self._ret_vn, ret_mask)
        return st

    def _tail_state(self, target: int | None) -> _St:
        if self.never_returns(target):
            return self._call_demand(target).copy()       # nothing returns to this function's caller
        st = self._exit_state(0).join(self._call_demand(target))
        return st

    def _liveness(self, entry: int, ret_mask: int) -> tuple[dict[int, _St], dict[int, int]]:
        """Fixpoint of the backward analysis: (state at each instruction's start, demanded bits of the
        return register after each direct call in the function)."""
        key = (entry, ret_mask)
        if key in self._live:
            return self._live[key]
        f = self._func(entry)
        states: dict[int, _St] = {}
        work = [a for a, _, _ in reversed(f.insns)]
        queued = set(work)
        while work:
            a = work.pop()
            queued.discard(a)
            i = f.index[a]
            new, _ = self._insn(f, i, states, ret_mask)
            old = states.get(a)
            if old is None or not new.same(old):
                states[a] = new
                for p in f.preds.get(a, ()):
                    if p not in queued:
                        queued.add(p)
                        work.append(p)
        sites: dict[int, int] = {}
        for i, (a, _, ops) in enumerate(f.insns):
            if any(op.opcode == _OP.CALL for op in ops):
                _, after = self._insn(f, i, states, ret_mask)
                if after is not None:
                    sites[a] = after
        self._live[key] = (states, sites)
        return states, sites

    def _insn(self, f: _Func, i: int, states: dict[int, _St], ret_mask: int) -> tuple[_St, int | None]:
        """State at the start of instruction i, and (for a call) the return register's demanded bits
        right after the call op."""
        a, n, ops = f.insns[i]
        nxt = a + n

        def at(addr: int) -> _St:
            if f.inside(addr):
                return states.get(addr, _St())
            if self.never_returns(f.entry):
                # No path of a function that never returns runs past its end (noreturn.py counts such a path
                # as "may return"): what follows its last instruction is a trap's or a noreturn call's.
                return _St()
            return _St(full=True)                    # falls out of the known code

        exit_st = at(nxt)
        k = len(ops)
        before: list[_St | None] = [None] * k + [exit_st]
        after_call: int | None = None
        for _ in range(k + 2):                       # internal (p-code relative) branches: iterate
            changed = False
            for j in range(k - 1, -1, -1):
                op = ops[j]
                oc = op.opcode

                def rel(off: int) -> _St:
                    t = j + (off if off < (1 << 31) else off - (1 << 32))
                    return before[t] if 0 <= t <= k and before[t] is not None else (
                        exit_st if t >= k else _St())

                nxt_st = before[j + 1] if before[j + 1] is not None else _St()
                if oc == _OP.BRANCH:
                    dest = op.inputs[0]
                    if dest.space.name == "const":
                        st = rel(dest.offset).copy()
                    elif f.inside(dest.offset):
                        st = at(dest.offset).copy()
                    else:
                        st = self._tail_state(dest.offset)
                elif oc == _OP.CBRANCH:
                    dest = op.inputs[0]
                    if dest.space.name == "const":
                        taken = rel(dest.offset)
                    elif f.inside(dest.offset):
                        taken = at(dest.offset)
                    else:
                        taken = self._tail_state(dest.offset)
                    st = nxt_st.join(taken)
                    st.add(op.inputs[1], _low(8 * op.inputs[1].size))
                elif oc == _OP.RETURN:
                    st = self._exit_state(ret_mask)
                    st.add(op.inputs[0], _low(8 * op.inputs[0].size))
                elif oc == _OP.BRANCHIND:
                    if self.never_returns(f.entry):
                        # In a function that never returns, an indirect jump is a trap (x86 ud2 lifts to one)
                        # or a tail call to a noreturn import: nothing comes back, so only the arguments the
                        # callee may read are demanded, as at a call to an unknown target.
                        st = self._all_args()
                        st.add(self.regs[self.arch.sp], FULL)
                    else:
                        st = _St(full=True)
                elif oc in (_OP.CALL, _OP.CALLIND):
                    tgt = op.inputs[0].offset if oc == _OP.CALL and op.inputs[0].space.name == "ram" else None
                    if self.never_returns(tgt):
                        nxt_st = _St()                    # the path ends at the call: nothing after it runs
                    if oc == _OP.CALL and j + 1 <= k:
                        after_call = self._ret_mask_of(nxt_st)
                    st = nxt_st.copy()
                    for vn in self._clobber:
                        st.kill(vn)
                    st = st.join(self._call_demand(tgt))
                    for vn in op.inputs:
                        st.add(vn, _low(8 * vn.size))
                    st.add(self.regs[self.arch.sp], FULL)
                elif oc == _OP.STORE:
                    st = nxt_st.copy()
                    for vn in op.inputs[1:]:
                        st.add(vn, _low(8 * vn.size))
                elif oc == _OP.LOAD:
                    st = nxt_st.copy()
                    out = op.output
                    st.kill(out)
                    st.add(op.inputs[1], _low(8 * op.inputs[1].size))
                elif oc == _OP.CALLOTHER:             # unknown side effects: demand every input
                    st = nxt_st.copy()
                    if op.output is not None:
                        st.kill(op.output)
                    for vn in op.inputs[1:]:
                        st.add(vn, _low(8 * vn.size))
                elif op.output is not None:
                    st = nxt_st.copy()
                    out = op.output
                    if out.space.name in ("register", "unique"):
                        d = nxt_st.get(out)
                        st.kill(out)
                    else:                             # a direct write to memory
                        d = _low(8 * out.size)
                    for vn, m in zip(op.inputs, _demand_inputs(op, d)):
                        st.add(vn, m)
                else:
                    st = nxt_st.copy()
                    for vn in op.inputs:
                        st.add(vn, _low(8 * vn.size))
                if before[j] is None or not st.same(before[j]):
                    before[j] = st
                    changed = True
            if not changed:
                break
        return before[0] if k else exit_st, after_call

    def _ret_mask_of(self, st: _St) -> int:
        vn = self._ret_vn
        out = 0
        for i in range(vn.size):
            out |= st.byte(("register", vn.offset + i)) << (8 * i)
        return out


def demanded_bits(arch: Arch, target: int, functions: dict[int, CodeRange], open_callers=frozenset(),
                  interprocedural: bool = True, noreturn: Callable[[int], bool] | None = None) -> DemandedBits:
    """Bits of `target`'s return register its callers (in `functions`) may depend on; see DemandAnalysis."""
    return DemandAnalysis(arch, functions, open_callers, interprocedural, noreturn=noreturn).ret_demand(target)


def address_taken(arch: Arch, functions: dict[int, CodeRange],
                  data: list[tuple[int, bytes]] = ()) -> set[int]:
    """Function entries whose address is used as a value: computed in code (lea / adr / adrp+add, any
    non-branch use of the constant) or stored as a pointer in `data` (raw little-endian 8-byte words).
    Their callers are not all visible as direct calls, so their return value must count as demanded.
    `data` must be data sections only (not file headers or Mach-O __LINKEDIT, whose symbol tables and
    program headers hold function addresses that are not pointers). Mach-O chained-fixup pointers are
    not decoded here: pass already-rebased data."""
    lifter = _Lifter(arch)
    entries = set(functions)
    found: set[int] = set()
    for piece in (p for r in functions.values() for p in r.pieces):
        consts: dict[tuple[str, int, int], int] = {}
        for _, _, ops in lifter.insns(piece):
            for op in ops:
                if op.opcode in (_OP.CALL, _OP.BRANCH, _OP.CBRANCH):
                    continue
                vals = []
                for vn in op.inputs:
                    if vn.space.name == "const":
                        vals.append(vn.offset)
                    elif (vn.space.name, vn.offset, vn.size) in consts:
                        vals.append(consts[(vn.space.name, vn.offset, vn.size)])
                    else:
                        vals.append(None)
                v = None
                if op.opcode == _OP.COPY and vals[0] is not None:
                    v = vals[0]
                elif op.opcode in (_OP.INT_ADD, _OP.INT_OR) and None not in vals:
                    v = (vals[0] + vals[1]) if op.opcode == _OP.INT_ADD else (vals[0] | vals[1])
                    v &= FULL
                elif op.opcode == _OP.INT_ZEXT and vals[0] is not None:
                    v = vals[0]
                for c in vals:
                    if c in entries:
                        found.add(c)
                if op.output is not None:
                    key = (op.output.space.name, op.output.offset, op.output.size)
                    if v is not None:
                        consts[key] = v
                        if v in entries:
                            found.add(v)
                    else:
                        consts.pop(key, None)
    for base, blob in data:
        for off in range(0, len(blob) - 7, 4 if arch.name == "aarch64" else 1):
            v = int.from_bytes(blob[off:off + 8], "little")
            if v in entries:
                found.add(v)
    return found

# =========================================================================== constants in code

_SHIFT = 0x4000_0000          # a second, page-aligned placement of the code, far from the first
_FOLD = {_OP.INT_ADD: lambda a, b: a + b, _OP.INT_SUB: lambda a, b: a - b, _OP.INT_OR: lambda a, b: a | b,
         _OP.INT_AND: lambda a, b: a & b, _OP.INT_XOR: lambda a, b: a ^ b,
         _OP.INT_LEFT: lambda a, b: a << b if b < 64 else 0}
_COMPARE = {_OP.INT_EQUAL, _OP.INT_NOTEQUAL, _OP.INT_LESS, _OP.INT_SLESS, _OP.INT_LESSEQUAL, _OP.INT_SLESSEQUAL,
            _OP.INT_CARRY, _OP.INT_SCARRY, _OP.INT_SBORROW}


def _code_values(lifter: _Lifter, start: int, code: bytes, split: set[int] | None = None,
                 used: bool | set[int] | frozenset[int] = False) -> set[int]:
    """Values the code at `start` uses or computes from constants alone (linear sweep): constant operands,
    direct memory addresses, and what COPY/extension/ADD/SUB/OR/AND/XOR/shift-left make of them (arm64
    movz+movk, adrp+add). A register keeps its constant into the following instructions until it is written
    with something else.

    `used`: leave out the steps of building one wider constant in a register, keeping the finished value.
    A run of two or more instructions that each write only that register (`_build_step`), from constants
    and, after the first, that register's own value, ends with the only value of the run any other
    instruction can read: none of them branches or faults, and each intermediate value is overwritten by the
    next one in the run before anything else reads it. Instructions in between that neither read nor write
    the register and do not branch, call or return leave the run open (clang schedules other work between
    the movz and the movk: `mov x9, #0x4ec5; mov x8, x0; movk x9, ...`). The steps left out are the
    intermediate values
    and the run's constant operands: `mov x8, #0x4ec5; movk x8, #0xc4ec, lsl #16` counts as 0xc4ec4ec5
    only, not 0x4ec5, the mask or 0xc4ec0000 (red team cert-3: clang's halves of a magic number taken for
    addresses in a Mach-O dylib linked at 0). The finished value counts also with its top byte cleared, the
    address an arm64 load or store through it reaches (top-byte ignore). A run of one instruction counts in
    full, as without `used`. The steps are left out only while the finished value goes nowhere but into a
    multiply, a comparison, a memory address, a call's argument or the return value (`_confined`): that is
    how a division's magic number is used, and none of these computes anything from it in this code.
    Otherwise (copied, added, ORed, shifted, stored) arithmetic this sweep does not follow could recover a
    step from it (red team N1: an address as the low half of a wider number, ORed with a term that is always
    0 and taken modulo the rest), so the run counts in full, as without `used`. `used` may also be a set of
    numbers (the original's own): a run that finishes with one of them leaves its steps out wherever the
    value goes, as the original has that number too, however it built it.

    `split`, if given, also receives the numbers the code compares an unknown value with in pieces: for a
    value x + d (x unknown, d built from constant adds and subtracts) compared with a constant c, the number
    c - d that x itself is compared with (`sub x8, x0, #0x220, lsl #12; cmp x8, #0x168` compares x0 with
    0x220168), and -d (`x - V` in a range check `x - V < n` holds the number V)."""
    theirs = used if isinstance(used, (set, frozenset)) else frozenset()
    used = used is True or isinstance(used, (set, frozenset))
    vals: set[int] = set()
    known: dict[tuple[str, int, int], int] = {}
    offs: dict[tuple[str, int, int], int] = {}          # varnode -> d: it holds (an unknown value) + d

    def value(vn) -> int | None:
        if vn.space.name == "const":
            return vn.offset & FULL
        for (sp, off, size), v in known.items():       # the varnode itself, or a part of a known register (w0)
            if sp == vn.space.name and off <= vn.offset and vn.offset + vn.size <= off + size:
                return (v >> (8 * (vn.offset - off))) & _low(8 * vn.size)
        return None

    def offset(vn) -> int:
        """d where vn holds an unknown + d (0 when nothing is known); the low part of a register keeps it."""
        for (sp, off, size), d in offs.items():
            if sp == vn.space.name and off == vn.offset and vn.size <= size:
                return d & _low(8 * vn.size)
        return 0

    # `used`: the runs of building steps in progress, by register: (what its first instruction added, run
    # length, the register's value after the run so far, what all its instructions added, index of its first)
    runs: dict[tuple[str, int, int], tuple[set[int], int, int, set[int], int]] = {}
    insns = list(lifter.insns(CodeRange(start, code)))

    def end_run(reg, after: int) -> None:
        """The run building `reg` ended before instruction `after`."""
        first, n, last, every, begin = runs.pop(reg)
        if n == 1:
            vals.update(first)
        else:
            vals.update((last, last & _low(56)))       # and as an arm64 address: the top byte is ignored (TBI)
            if last not in theirs and not _confined(lifter, insns, begin, after, reg):
                vals.update(every)

    def overlap(a, b) -> bool:
        return a[0] == b[0] and a[1] < b[1] + b[2] and b[1] < a[1] + a[2]

    for at, (_, _, ops) in enumerate(insns):
        for k in [k for k in known if k[0] == "unique"]:
            del known[k]
        for k in [k for k in offs if k[0] == "unique"]:
            del offs[k]
        step = _build_step(ops) if used else None
        added: set[int] = set()                         # what this instruction adds to vals
        for op in ops:
            ins = []
            for i, vn in enumerate(op.inputs):
                if i == 0 and op.opcode in (_OP.LOAD, _OP.STORE):
                    ins.append(None)                    # the address space's id, not a value of the code
                    continue
                if vn.space.name in ("const", "ram"):
                    added.add(vn.offset & FULL)
                ins.append(value(vn))
            if op.output is not None and op.output.space.name == "ram":
                added.add(op.output.offset & FULL)      # a direct store (x86 `mov [abs], reg`)
            d = None
            if split is not None and len(ins) == 2:
                if op.opcode in _COMPARE and (ins[0] is None) != (ins[1] is None):
                    x, c = (0, ins[1]) if ins[0] is None else (1, ins[0])
                    split.add((c - offset(op.inputs[x])) & _low(8 * op.inputs[x].size))
                elif op.opcode in (_OP.INT_ADD, _OP.INT_SUB) and ins[0] is None and ins[1] is not None:
                    d = offset(op.inputs[0]) + (ins[1] if op.opcode == _OP.INT_ADD else -ins[1])
                elif op.opcode == _OP.INT_ADD and ins[1] is None and ins[0] is not None:
                    d = offset(op.inputs[1]) + ins[0]
                if d is not None and op.output is not None:
                    split.add(-d & _low(8 * op.output.size))
            elif split is not None and op.opcode in (_OP.COPY, _OP.INT_ZEXT) and ins and ins[0] is None:
                d = offset(op.inputs[0]) or None
            out = op.output
            if out is None or out.space.name not in ("register", "unique"):
                continue
            key = (out.space.name, out.offset, out.size)
            v = None
            if op.opcode in (_OP.COPY, _OP.INT_ZEXT) and ins and ins[0] is not None:
                v = ins[0]
            elif op.opcode in _FOLD and len(ins) == 2 and None not in ins:
                v = _FOLD[op.opcode](*ins)
            # a write to one register also changes the registers overlapping it
            for k in [k for k in known if k[0] == key[0] and k[1] < key[1] + key[2] and key[1] < k[1] + k[2]]:
                del known[k]
            for k in [k for k in offs if k[0] == key[0] and k[1] < key[1] + key[2] and key[1] < k[1] + k[2]]:
                del offs[k]
            if v is not None:
                v &= _low(8 * out.size)
                known[key] = v
                added.add(v)
            elif d:
                offs[key] = d & _low(8 * out.size)
        if step is not None and step[0] in known:
            reg, reads = step
            r = runs.get(reg)
            for other in [o for o in runs if o != reg and overlap(o, reg)]:
                end_run(other, at)
            if r is not None and reads:
                runs[reg] = (r[0], r[1] + 1, known[reg], r[3] | added, r[4])   # the next step
                continue
            if r is not None:
                end_run(reg, at)
            runs[reg] = (added, 1, known[reg], set(added), at)
            continue
        if runs:
            flow = any(op.opcode in _FLOW for op in ops)
            touched = [(vn.space.name, vn.offset, vn.size) for op in ops
                       for vn in (*op.inputs, *([op.output] if op.output is not None else []))
                       if vn.space.name == "register"]
            for reg in [r for r in runs if flow or any(overlap(r, t) for t in touched)]:
                end_run(reg, at)
        vals.update(added)
    for reg in list(runs):
        end_run(reg, len(insns))
    return vals


# P-code that leaves the straight line: a run of building steps does not continue past it.
_FLOW = {_OP.BRANCH, _OP.CBRANCH, _OP.BRANCHIND, _OP.CALL, _OP.CALLIND, _OP.RETURN, _OP.CALLOTHER}


# Where a value may go without anything recovering its parts: a multiply's operand, a comparison (flags only).
_SINKS = {_OP.INT_MULT, *_COMPARE}


def _confined(lifter: _Lifter, insns: list, first: int, after: int, reg: tuple[str, int, int]) -> bool:
    """Whether the value a run of building steps (`_code_values`, instructions first..after-1) leaves in `reg`
    is used only as a multiply's operand, in a comparison or as a memory address: every instruction that may
    read it, from `after` on until one writes all of `reg` (linear sweep, through branches and returns; and
    from the target of any jump back to before the run up to the run), reads it only into those, also
    through P-code temporaries. Left in an argument register at a call or in the return register at a
    return, it also stays as it is: the proof then needs the original to pass or return the same number,
    and nothing in this code computes with it. A memory address yields what memory holds, not arithmetic on
    the value (which is itself checked in full); a multiply is how a division's magic number is used (an
    opaque factor of 1 would hide anything, as any untracked arithmetic does: red team P1). A store of the
    value is not among these (it may be loaded back and computed with)."""
    lo, hi = reg[1], reg[1] + reg[2]
    run_at = insns[first][0]
    code_lo = insns[0][0]

    def reads(vn) -> bool:
        return vn.space.name == "register" and vn.offset < hi and lo < vn.offset + vn.size

    def harmless(ops) -> bool:
        tainted: set[int] = set()                     # temporaries holding something computed from the value
        for op in ops:
            hit = [k for k, vn in enumerate(op.inputs)
                   if reads(vn) or (vn.space.name == "unique" and vn.offset in tainted)]
            out = op.output
            if out is not None and out.space.name == "unique":
                tainted.discard(out.offset)
            if not hit or op.opcode in _SINKS or (op.opcode in (_OP.LOAD, _OP.STORE) and hit == [1]):
                continue
            if out is not None and out.space.name == "unique" and op.opcode not in (_OP.LOAD, _OP.STORE):
                tainted.add(out.offset)
                continue
            return False
        return True

    back = None
    for addr, _, ops in insns[after:]:
        if not harmless(ops):
            return False
        for op in ops:
            if op.opcode in (_OP.BRANCH, _OP.CBRANCH) and op.inputs[0].space.name == "ram" \
                    and code_lo <= op.inputs[0].offset < run_at:
                back = op.inputs[0].offset if back is None else min(back, op.inputs[0].offset)
        if not any(op.opcode == _OP.CBRANCH for op in ops) and any(
                op.output is not None and op.output.space.name == "register"
                and op.output.offset <= lo and hi <= op.output.offset + op.output.size for op in ops):
            break                                     # written whole: the value is gone
    if back is not None:
        for addr, _, ops in insns[:first]:
            if addr >= back and not harmless(ops):
                return False
    return True


_BUILD_OPS = {_OP.COPY, _OP.INT_ZEXT, *_FOLD}


def _build_step(ops) -> tuple[tuple[str, int, int], bool] | None:
    """(register, whether it reads it) when an instruction's P-code only writes that one register (and
    temporaries) from constants and the register's own value (arm64 movz, movk; `_code_values`'s `used`)."""
    reg = None
    for op in ops:
        out = op.output
        if op.opcode not in _BUILD_OPS or out is None:
            return None
        if out.space.name == "register":
            if reg is not None and reg != (out.space.name, out.offset, out.size):
                return None
            reg = (out.space.name, out.offset, out.size)
        elif out.space.name != "unique":
            return None
    if reg is None:
        return None
    reads = False
    for op in ops:
        for vn in op.inputs:
            if vn.space.name == "register":
                if vn.offset != reg[1] or vn.size > reg[2]:     # another register, or more than this one
                    return None
                reads = True
            elif vn.space.name not in ("const", "unique"):
                return None
    return reg, reads


def _moved(code: bytes, start: int, fields) -> bytes:
    """The code with `_SHIFT` added to each absolute address field [(address, size)] in it: the bytes the
    linker would have written had every symbol been `_SHIFT` higher."""
    buf = bytearray(code)
    for addr, size in fields:
        off = addr - start
        if 0 <= off and off + size <= len(buf):
            v = (int.from_bytes(buf[off:off + size], "little") + _SHIFT) & _low(8 * size)
            buf[off:off + size] = v.to_bytes(size, "little")
    return bytes(buf)


def placed_constants(arch: Arch, start: int, code: bytes, moving=(), split: bool = False,
                     used: bool | frozenset[int] = False):
    """(absolute, relative): values the code computes from constants that are the same wherever the code is
    placed (immediates, movz/movk), and those that move with it (PC-relative: lea [rip+..], adr, adrp+add).
    Found by lifting the code at `start` and again at `start` + a large page-aligned shift.

    `moving`: [(address, size)] of the absolute address fields in the code that a relocation fills in (a
    symbol's address in `mov eax, offset g`, the loader's text relocations); in the second lift they move
    with the code, so what is computed from them counts as relative too: only numbers stay absolute.
    `split`: also return a third set, the absolute numbers the code compares with in pieces (_code_values).
    `used`: leave out the steps of building a wider constant (_code_values; True, or the original's numbers)."""
    lifter = _Lifter(arch)
    s_here, s_there = (set(), set()) if split else (None, None)
    here = _code_values(lifter, start, code, s_here, used)
    there = _code_values(lifter, start + _SHIFT, _moved(code, start, moving), s_there, used)
    out = here & there, {v for v in here if (v + _SHIFT) & FULL in there}
    return (*out, s_here & s_there) if split else out


def moved_constants(arch: Arch, start: int, code: bytes, moved: bytes, by: int,
                    used: bool | frozenset[int] = False) -> tuple[set[int], set[int]]:
    """(fixed, moving) for code linked twice at `start`, the second time (`moved`) with the symbols it
    references from elsewhere `by` higher (build.Recompiled.moved): values computed without them, the same in
    both (numbers, and addresses of the code's own objects), and values that move with them."""
    lifter = _Lifter(arch)
    here, there = _code_values(lifter, start, code, used=used), _code_values(lifter, start, moved, used=used)
    return here & there, {v for v in here if (v + by) & FULL in there}


# =========================================================================== values where they are seen

def _observed(lifter: _Lifter, start: int, code: bytes) -> tuple[dict[tuple, int], dict[int, int]]:
    """Values the code at `start` returns, passes to a call and accesses memory at, where a straight-line
    sweep knows them from constants alone: ({(offset of the instruction, kind, register or index): value},
    {offset of a call: its target}). kind is "ret" (the return register at a return), "arg" (each integer
    argument register at a direct call, or a jump out of the code: a tail call) or "mem" (a load's or store's
    address). Folds like `_code_values` (COPY/extension/ADD/SUB/OR/AND/XOR/shift-left, plus `x ^ x` and
    `x - x` = 0), but forgets every register where another path may join (a branch target in the code, the
    instruction after a return or jump) and after a call, so a value is reported only where this code itself
    just computed it on the way to that use."""
    end = start + len(code)
    insns = list(lifter.insns(CodeRange(start, code)))
    joins = set()
    for _, _, ops in insns:
        for op in ops:
            if op.opcode in (_OP.BRANCH, _OP.CBRANCH) and op.inputs[0].space.name == "ram":
                joins.add(op.inputs[0].offset)
    regs = [(r, lifter.ctx.registers[r]) for r in lifter.arch.arg_regs]
    ret_name = lifter.arch.ret_reg
    ret = lifter.ctx.registers[ret_name]
    known: dict[tuple[str, int, int], int] = {}

    def value(sp: str, off: int, size: int) -> int | None:
        if sp == "const":
            return off & FULL
        for (s, o, n), v in known.items():
            if s == sp and o <= off and off + size <= o + n:
                return (v >> (8 * (off - o))) & _low(8 * size)
        return None

    def val(vn) -> int | None:
        return value(vn.space.name, vn.offset, vn.size)

    seen: dict[tuple, int] = {}
    targets: dict[int, int] = {}
    cut = False                                  # the previous instruction did not fall through
    for addr, _, ops in insns:
        if cut or addr in joins:
            known.clear()
        cut = False
        for k in [k for k in known if k[0] == "unique"]:
            del known[k]
        site = addr - start
        n_mem = 0
        for op in ops:
            if op.opcode in (_OP.LOAD, _OP.STORE):
                v = val(op.inputs[1])
                if v is not None:
                    seen[(site, "mem", n_mem)] = v
                n_mem += 1
            tail = (op.opcode == _OP.BRANCH and op.inputs[0].space.name == "ram"
                    and not start <= op.inputs[0].offset < end)
            if op.opcode == _OP.CALL or tail:
                targets[site] = op.inputs[0].offset
                for name, r in regs:
                    v = value("register", r.offset, r.size)
                    if v is not None:
                        seen[(site, "arg", name)] = v
            if op.opcode == _OP.RETURN:
                v = value("register", ret.offset, ret.size)
                if v is not None:
                    seen[(site, "ret", ret_name)] = v
            if op.opcode in (_OP.CALL, _OP.CALLIND):
                known.clear()                    # what the callee leaves is unknown
            if op.opcode in (_OP.BRANCH, _OP.BRANCHIND, _OP.RETURN):
                cut = True
            out = op.output
            if out is None or out.space.name not in ("register", "unique"):
                continue
            key = (out.space.name, out.offset, out.size)
            ins = [val(vn) for vn in op.inputs]
            v = None
            if _zero_idiom(op) and op.opcode in (_OP.INT_XOR, _OP.INT_SUB):
                v = 0
            elif op.opcode in (_OP.COPY, _OP.INT_ZEXT) and ins and ins[0] is not None:
                v = ins[0]
            elif op.opcode in _FOLD and len(ins) == 2 and None not in ins:
                v = _FOLD[op.opcode](*ins)
            for k in [k for k in known if k[0] == key[0] and k[1] < key[1] + key[2] and key[1] < k[1] + k[2]]:
                del known[k]
            if v is not None:
                known[key] = v & _low(8 * out.size)
    return seen, targets


def _classify(here: tuple[dict, dict], there: tuple[dict, dict], by: int) -> set[tuple[tuple, int, bool]]:
    """{(where, value, moves)} from two sweeps of one code placed `by` apart (or with the symbols it
    references `by` apart): where = ("ret",), ("arg", call target in the first, register) or ("mem",);
    moves = the value is `by` higher in the second (computed relative to the code or those symbols), else
    the same in both (a number). Values that differ otherwise are left out."""
    (seen, targets), (seen2, _) = here, there
    out = set()
    for key, v in seen.items():
        w = seen2.get(key)
        if w is None or w not in (v, (v + by) & FULL):
            continue
        site, kind, reg = key
        where = ("arg", targets.get(site), reg) if kind == "arg" else (kind,)
        out.add((where, v, w != v))
    return out


def placed_observations(arch: Arch, start: int, code: bytes, moving=()) -> set[tuple[tuple, int, bool]]:
    """`_classify` of what the code at `start` returns, passes to calls and accesses memory at (`_observed`),
    lifted where it is and `_SHIFT` higher, as `placed_constants`; `moving` as there."""
    lifter = _Lifter(arch)
    return _classify(_observed(lifter, start, code),
                     _observed(lifter, start + _SHIFT, _moved(code, start, moving)), _SHIFT)


def moved_observations(arch: Arch, start: int, code: bytes, moved: bytes, by: int) -> set[tuple[tuple, int, bool]]:
    """The same for code linked twice at `start`, the second time with the symbols it references `by` higher
    (`moved_constants`)."""
    lifter = _Lifter(arch)
    return _classify(_observed(lifter, start, code), _observed(lifter, start, moved), by)
