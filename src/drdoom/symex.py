"""Symbolic execution of P-code into Z3.

One function is executed from its entry over every path to an exit (return or tail call). The result is
a list of paths, each with a path condition and the observable effects the equivalence check compares.

Soundness notes (the trusted base, see equiv.py for the assumptions):
  * Instruction semantics are Ghidra's SLEIGH specifications, via pypcode.
  * Memory is total: every address holds a byte; faults are not modelled.
  * Callees are unknown: a call is an observable event, and what it returns is a fresh value shared by both
    versions (sound because a call whose inputs differ already counts as a behavioural difference).
  * A callee overwrites the bytes below the stack pointer at the call (its own frame): fresh per version.
  * A callee given a pointer into this function's frame (in any argument register, a declared stack argument,
    or stored anywhere in the live frame) can read and write the whole live frame, from the stack pointer at
    the call up to the entry stack pointer, saved-register slots included (the "frame" model):
    the bytes it can see are compared, and what it leaves there is shared by
    both versions. That needs the two frames laid out alike where the callee looks.
"""

from __future__ import annotations

import re
import time
from dataclasses import dataclass, field

import pypcode
import z3
from z3 import z3core as _z3c

from drdoom import checkbudget, floatsem, sleigh_fixes
from drdoom.arch import Arch

# With Ghidra's JVM in the process (`drdoom mcp`, `drdoom prove`), JPype runs Python's garbage collector on JVM
# threads, so z3 terms are freed there while the prover uses z3 on its own thread. z3 makes that safe only when
# asked (the frees are queued); without this the process segfaults. Set before any term exists.
_z3c.Z3_enable_concurrent_dec_ref(z3.main_ctx().ref())

OP = pypcode.OpCode
BV64 = z3.BitVecSort(64)
MEM_SORT = z3.ArraySort(BV64, z3.BitVecSort(8))


def noreturn_jump_leftovers(arch: Arch) -> tuple[str, ...]:
    """The registers equiv compares at an ordinary tail call but not at a jump to code that never returns (A12,
    Differ._parts' "noreturn" exit): the callee-saved registers but the stack pointer, arm64's d8-d15, and the
    return address register. The target finds them as its jumper left them, so its check (borrow_ni) takes them
    for leftovers, as symex._call passes them in its `junk` (red team cert-3 T6)."""
    return (tuple(n for n in arch.callee_saved if n != arch.sp) + tuple(arch.vector_callee_saved)
            + ((arch.link_reg,) if arch.link_reg else ()))


# call_refusal's `depth` at a call to code that never returns whose stack frame has no known size (a dynamic
# allocation before it): the check of the target can't place its caller's frame (verify.Pair._borrow_refusal).
UNKNOWN_DEPTH = -1


class Unsupported(Exception):
    """The function uses something the prover does not model yet (the verdict drops to testing)."""


class ReservedRead(Unsupported):
    """A read of Apple's reserved x18 (Executor._step): borrow_ni counts it as a read of a leftover."""


class FrameEscape(Unsupported):
    """A call handed a value computed from the stack pointer that is not a plain address in the frame
    (Executor._frame_pointers). borrow_ni counts it as a use of a leftover, refusing: taken as undecided, a target
    trusted under A17 was accepted though it passed on an address into its caller's frame."""


# Read-only data stated lazily (Inputs.note_read; coverage gap G12). False: every byte, as before (tests).
LAZY_RODATA = True
# Most read-only bytes one read whose range is wide or unknown gets stated, from its lowest address (or its
# constant part) on.
RO_WINDOW = 0x10000
# Most subterms _bv_range looks at for one address, and how deep it follows them (a loop that adds to a pointer
# each time round, unrolled with a call in it, makes a chain of terms deeper than Python's recursion limit).
RANGE_BUDGET = 4000
RANGE_DEPTH = 200


def _bv_range(e: z3.ExprRef, memo: dict, budget: list, depth: int = 0) -> tuple[int, int]:
    """(lo, hi), unsigned: every value the bit-vector term e can take lies in [lo, hi]. The whole range when it
    can't tell (a wrap-around, an input, anything it doesn't know, a term deeper than RANGE_DEPTH)."""
    top = (1 << e.size()) - 1
    k = e.get_id()
    hit = memo.get(k)
    if hit is not None:
        return hit
    budget[0] -= 1
    r = (0, top)
    if budget[0] < 0 or depth > RANGE_DEPTH:
        return r
    if z3.is_bv_value(e):
        r = (e.as_long(), e.as_long())
    elif z3.is_app(e):
        kind, kids = e.decl().kind(), e.children()

        def R(x):
            return _bv_range(x, memo, budget, depth + 1)
        if kind == z3.Z3_OP_BADD:
            rs = [R(x) for x in kids]
            lo, hi = sum(x[0] for x in rs), sum(x[1] for x in rs)
            if hi <= top:
                r = (lo, hi)
        elif kind == z3.Z3_OP_BMUL:
            lo = hi = 1
            for x in kids:
                a, b = R(x)
                lo, hi = lo * a, hi * b
            if hi <= top:
                r = (lo, hi)
        elif kind in (z3.Z3_OP_BSHL, z3.Z3_OP_BLSHR) and z3.is_bv_value(kids[1]):
            s = kids[1].as_long()
            a, b = R(kids[0])
            if kind == z3.Z3_OP_BLSHR:
                r = (a >> s, b >> s)
            elif s < e.size() and (b << s) <= top:
                r = (a << s, b << s)
        elif kind == z3.Z3_OP_BAND:
            r = (0, min(R(x)[1] for x in kids))
        elif kind in (z3.Z3_OP_BOR, z3.Z3_OP_BXOR):
            r = (0, (1 << max(R(x)[1] for x in kids).bit_length()) - 1)
        elif kind == z3.Z3_OP_ZERO_EXT:
            r = R(kids[0])
        elif kind == z3.Z3_OP_CONCAT:
            lo = hi = 0
            for x in kids:              # most significant first: concatenation is monotone in each part
                a, b = R(x)
                lo, hi = (lo << x.size()) | a, (hi << x.size()) | b
            r = (lo, hi)
        elif kind == z3.Z3_OP_EXTRACT:
            h, l = e.params()
            a, b = R(kids[0])
            if b >> (h + 1) == 0:
                r = (a >> l, b >> l)
        elif kind == z3.Z3_OP_ITE:
            a, b = R(kids[1])
            c, d = R(kids[2])
            r = (min(a, c), max(b, d))
        elif kind in (z3.Z3_OP_BUREM, z3.Z3_OP_BUREM_I) and z3.is_bv_value(kids[1]) and kids[1].as_long():
            r = (0, kids[1].as_long() - 1)
        elif kind in (z3.Z3_OP_BUDIV, z3.Z3_OP_BUDIV_I) and z3.is_bv_value(kids[1]) and kids[1].as_long():
            a, b = R(kids[0])
            c = kids[1].as_long()
            r = (a // c, b // c)
    memo[k] = r
    return r


# How many times a path may enter one instruction in a loop whose trip count it already fixes (no symbolic
# decision between two entries): past the loop bound, up to this many (Executor._goto). The step limit still holds.
CONCRETE_TRIPS = 257


_byte_misses = 0                # Memory.byte lookups not in a cache (how often the budget is looked at)


class OutOfTime(Unsupported):
    """The check's time budget (checkbudget.Clock), or the slice of it this pass had, ran out during an executor
    run (G17). An Unsupported, so every caller treats it as a refusal; equiv's rung search stops at the bound
    below instead."""


class LoopFound(Exception):
    """The function contains a loop (Phase 0 proves loop-free code only)."""


# --------------------------------------------------------------------------- program (decoded code)

@dataclass
class Insn:
    addr: int
    length: int
    ops: list


class Program:
    """Lazily lifted instructions of one function, keyed by address."""

    def __init__(self, arch: Arch, code: bytes, base: int, parts: tuple = ()):
        """parts: (address, bytes) of the function's split-off cold parts (noreturn.PathEnds.cold_parts):
        a jump into one stays inside the function."""
        self.parts = tuple(parts)
        self.arch = arch
        self.code = code
        self.base = base
        self.ctx = pypcode.Context(arch.sleigh)
        self._cache: dict[int, Insn] = {}
        self._mnems: dict[int, str] = {}

    def _chunk(self, addr: int) -> tuple[int, bytes] | None:
        for base, code in ((self.base, self.code), *self.parts):
            if base <= addr < base + len(code):
                return base, code
        return None

    def contains(self, addr: int) -> bool:
        return self._chunk(addr) is not None

    def insn(self, addr: int) -> Insn:
        if addr not in self._cache:
            if not self.contains(addr):
                raise Unsupported(f"jump outside the function to {addr:#x}")
            base, code = self._chunk(addr)
            try:
                tx = self.ctx.translate(code, addr, offset=addr - base, max_instructions=1)
            except (pypcode.BadDataError, pypcode.UnimplError) as e:
                raise Unsupported(f"cannot lift instruction at {addr:#x}: {e}") from e
            ops = list(tx.ops)
            assert ops and ops[0].opcode == OP.IMARK
            length = ops[0].inputs[0].size
            body = ops[1:]
            if self.arch.name in sleigh_fixes.ARCHES:
                d = self.ctx.disassemble(code, addr, offset=addr - base, max_instructions=1)
                if d.instructions:
                    ins = d.instructions[0]
                    body = sleigh_fixes.patch(self.arch.name, ins.mnem, ins.body, body, self.ctx.registers)
            self._cache[addr] = Insn(addr, length, body)
        return self._cache[addr]

    def mnem(self, addr: int) -> str:
        if addr not in self._mnems:
            base, code = self._chunk(addr)          # the function or one of its split-off parts
            d = self.ctx.disassemble(code, addr, offset=addr - base, max_instructions=1)
            self._mnems[addr] = d.instructions[0].mnem.lower() if d.instructions else "?"
        return self._mnems[addr]

    def disasm(self, addr: int) -> str:
        base, code = self._chunk(addr)
        d = self.ctx.disassemble(code, addr, offset=addr - base, max_instructions=1)
        ins = d.instructions[0]
        return f"{ins.mnem} {ins.body}"


# --------------------------------------------------------------------------- shared symbolic inputs

@dataclass(frozen=True)
class _Space:
    name: str


@dataclass(frozen=True)
class RegRef:
    """A register as (offset, size) in the register space; safe to keep after its pypcode Context is gone."""
    offset: int
    size: int
    space: _Space = _Space("register")


def register_table(arch: Arch) -> dict[str, RegRef]:
    ctx = pypcode.Context(arch.sleigh)
    return {name: RegRef(vn.offset, vn.size) for name, vn in ctx.registers.items()}


# Registers that are not inputs (Arch.seeded) but may be read before they are written, as one value shared
# by both versions for the whole run: constants of the thread or the machine. Any other register read before
# it is written (a counter like cntvct_el0, an id like midr_el1, nzcv as a whole) is refused: one shared
# value, unchanged across calls, would make the two versions agree where the hardware does not.
CONSTANT_REGS = {
    "aarch64": ("tpidr_el0", "tpidrro_el0", "dczid_el0", "cntfrq_el0", "fpcr"),
    "x86_64": ("FS_OFFSET", "GS_OFFSET", "CS", "DS", "ES", "FS", "GS", "SS"),
}
# Families of ordinary registers read at entry (the caller's values): vector and floating-point registers.
_VECTOR_FAMILIES = {"aarch64": re.compile(r"q\d+"), "x86_64": re.compile(r"ZMM\d+")}


def readable_at_entry(arch: Arch, regs: dict[str, RegRef]) -> frozenset[int]:
    """Register-space byte offsets the executor may read before writing them (Inputs.reg_byte)."""
    names = [*arch.seeded, *arch.flags, *CONSTANT_REGS.get(arch.name, ())]
    fam = _VECTOR_FAMILIES.get(arch.name)
    if fam is not None:
        names += [n for n in regs if fam.fullmatch(n)]
    out = set()
    for n in names:
        if n in regs:
            vn = regs[n]
            out.update(range(vn.offset, vn.offset + vn.size))
    return frozenset(out)


# Registers code may write (Executor.write; any other write is refused): the machine
# state the prover models. SLEIGH lifts writes of system state as plain register writes too (x86 segment
# registers by mov, pop or lfs/lgs/lss, XCR0 by xsetbv, CR0 and DRn by mov, clts or lmsw, IF by cli/sti, AC by
# clac/stac, TF, NT, ID, VIF, VIP, IOPL and RF by popfq, SSP by incssp/rstorssp). Taken as ordinary registers,
# code that traps or changes the machine for everything after it would prove equal to code that does neither.
_WRITABLE = {
    "aarch64": (*(f"x{i}" for i in range(31)), "sp", "pc", "NG", "ZR", "CY", "OV",
                *(f"z{i}" for i in range(32)), *(f"p{i}" for i in range(16))),
    "x86_64": ("RAX", "RBX", "RCX", "RDX", "RSI", "RDI", "RBP", "RSP", *(f"R{i}" for i in range(8, 16)), "RIP",
               "CF", "PF", "AF", "ZF", "SF", "OF", "DF", *(f"ZMM{i}" for i in range(32)), *(f"K{i}" for i in range(8))),
}
# Modelled registers a call clobbers besides arch.caller_saved, flags and vector_caller_saved (Executor._call):
# SysV makes ZMM16-31 and the AVX-512 mask registers caller-saved, AAPCS64 the SVE predicates (and the z bytes
# above each q register, clobbered in _call). Kept across a call, a value there would prove equal to a spilled one.
_CALL_CLOBBERED = {
    "aarch64": tuple(f"p{i}" for i in range(16)),
    "x86_64": (*(f"ZMM{i}" for i in range(16, 32)), *(f"K{i}" for i in range(8))),
}
# arm64 pointer authentication of the return address (pac-ret, arm64e). Ghidra lifts the hints as no-ops and
# retaa/retab as ret, which is right only when signing and authenticating pair up. A sign makes x30 the
# uninterpreted PAC(x30, c), one function per key and modifier kind: the sp forms sign with sp = sp0 + c (sp0 is
# one value in a run, so this is a function of x30 and c), the z forms with 0 (c = 0). An authentication needs
# x30 to be exactly that term for the same key, kind and c, and gives back the plain value; anything else is
# refused, and so is a signed value used before it is authenticated (Executor._pac_escape): on PAC hardware the
# authentication fails (a trap) and the signed value is another number than the plain one.
_PAC_SIGN = {"paciasp": ("a", True), "pacibsp": ("b", True), "paciaz": ("a", False), "pacibz": ("b", False)}
_PAC_AUTH = {"autiasp": ("a", True), "autibsp": ("b", True), "autiaz": ("a", False), "autibz": ("b", False),
             "retaa": ("a", True), "retab": ("b", True)}
_PAC_FN = {(k, sp): z3.Function(f"drdoom_pac_i{k}{'sp' if sp else 'z'}", z3.BitVecSort(64), z3.BitVecSort(64),
                                z3.BitVecSort(64))
           for k in "ab" for sp in (True, False)}
_PAC_NO = "pointer authentication the prover cannot match"
_SIGNED_WALK = 4096                 # nodes Executor._holds_signed visits before it answers "maybe signed"


def _pac_term(t: z3.ExprRef) -> bool:
    """t is a PAC_key(...) application."""
    return z3.is_app(t) and any(t.decl().eq(f) for f in _PAC_FN.values())


# SLEIGH's own temporaries: registers its instruction semantics use for intermediate values. Lifting every
# instruction the prover tests lift, and clang's output for the repository's C, writes tmpCY..tmpZR, TMPD1
# (TMPZ1) and xmmTmp1/2 only; the rest are declared by the same specifications for the same purpose. Reading
# one before writing it is refused (readable_at_entry), so a value can only pass through them.
_SCRATCH = {
    "aarch64": ("shift_carry", "tmpCY", "tmpOV", "tmpNG", "tmpZR", "glob_mask32", "glob_mask64", "VecMemAddr",
                "VectorSelem", "VecRegAddr", "tmp_ldWn", "tmp_ldXn", "tmp_stWn", "tmp_stXn",
                *(f"TMPZ{i}" for i in range(1, 7))),
    "x86_64": ("xmmTmp1", "xmmTmp2", "BCST64", "ZmmResult", "ZmmMask"),
}


# Apple arm64 reserves x18 (the platform register): the kernel zeroes it on system calls and on preemption, so
# a value written there may be gone at any instruction (measured on an M1, merge4-redteam F1).
_APPLE_RESERVED = {"aarch64": ("x18",)}


def writable_registers(arch: Arch, regs: dict[str, RegRef], apple: bool = False) -> frozenset[int]:
    """Register-space byte offsets code may write (_WRITABLE, _SCRATCH; on Apple not _APPLE_RESERVED)."""
    out = set()
    skip = _APPLE_RESERVED.get(arch.name, ()) if apple else ()
    for n in (*_WRITABLE.get(arch.name, ()), *_SCRATCH.get(arch.name, ())):
        if n in skip:
            continue
        if n in regs:
            vn = regs[n]
            out.update(range(vn.offset, vn.offset + vn.size))
    return frozenset(out)


def _register_name(regs: dict[str, RegRef], offset: int, size: int, byte: int) -> str:
    """The register written at (offset, size), or the smallest one holding `byte`."""
    exact = [n for n, r in regs.items() if (r.offset, r.size) == (offset, size)]
    if exact:
        return sorted(exact)[0]
    names = sorted((r.size, n) for n, r in regs.items() if r.offset <= byte < r.offset + r.size)
    return names[0][1] if names else f"register byte {byte:#x}"


def system_write(regs: dict[str, RegRef], writable: frozenset[int], offset: int, size: int) -> str | None:
    """The register a write to (offset, size) changes that code may not write (writable_registers), or None."""
    bad = next((b for b in range(offset, offset + size) if b not in writable), None)
    return None if bad is None else _register_name(regs, offset, size, bad)


class Inputs:
    """Symbolic inputs shared by both versions: entry registers, initial memory, callee results."""

    def __init__(self, arch: Arch, rodata: list[tuple[int, bytes]], stack_max: int = 0x10000,
                 readonly: list[tuple[int, int]] | None = None, placement=None,
                 images: list[tuple[int, int]] | None = None):
        """placement: placement.Placement, the recompiled code's own sections at symbolic addresses
        (assumption A16; None: at drdoom's addresses, given as rodata like the original's). images: the
        original's segments (equiv.check's `images`), where A16 puts none of the C's own sections."""
        self.arch = arch
        self.placement = placement
        self.images = _merge_ranges(list(images or []))
        self.regs = register_table(arch)
        self.named: dict[str, z3.BitVecRef] = {}
        self._byte_owner: dict[int, tuple[z3.BitVecRef, int]] = {}
        for name in arch.seeded:
            vn = self.regs[name]
            bv = z3.BitVec(f"in_{name}", vn.size * 8)
            self.named[name] = bv
            for i in range(vn.size):
                self._byte_owner[vn.offset + i] = (bv, i)
        # Vector registers (floating-point arguments, SIMD values): one named input each (in_XMM0, in_q0), shared
        # by both versions. Kept apart from `named` (the integer registers every counterexample lists).
        self.vectors: dict[str, z3.BitVecRef] = {}
        for name in arch.vector_regs:
            vn = self.regs[name]
            bv = z3.BitVec(f"in_{name}", vn.size * 8)
            self.vectors[name] = bv
            for i in range(vn.size):
                self._byte_owner[vn.offset + i] = (bv, i)
        self._anon: dict[int, z3.BitVecRef] = {}
        self.stack_max = stack_max
        self.sp0 = self.named[arch.sp]
        # A6b's switch (Executor._assume_outside_frame): each A6b condition is `a6b_off or c`. The proof asserts
        # not a6b_off; equiv asks again with it true to tell whether the proof needs A6b (then labelled "dead").
        self.a6b_off = z3.Bool("drdoom_a6b_off")
        self.rodata = rodata
        # [lo, hi) ranges a store crashes on (read-only data, code): the rodata itself unless given.
        self.readonly = _merge_ranges(readonly if readonly is not None
                                      else [(a, a + len(d)) for a, d in rodata if d])
        self.mem0_raw = z3.Array("mem0", BV64, z3.BitVecSort(8))
        self.mem0 = self.mem0_raw
        # The stack-range tests the memory model builds after a call (Memory._base_byte), as built and as
        # simplified: ac_keys.key -> (condition, the addresses it tests). They pick which byte a load reads: the
        # walks that ask whether a value is computed from the stack pointer (Executor._picks_only) skip them
        # unless an address they test is laundered.
        self.mem_conds: dict[int, tuple[z3.BoolRef, tuple]] = {}
        self.ac_keys = ACKeys()
        # Initial memory built as a lambda over an address variable (borrow_ni's second run: its own stack
        # window, else shared memory): (variable, a condition of its body). A read of it becomes, once
        # simplified, an if-then-else on that condition at the read's address (Executor._picks_only).
        self.mem_templates: list[tuple[z3.BitVecRef, z3.BoolRef]] = []
        # Read-only data is stated as facts about initial memory rather than built in as a chain of stores:
        # same meaning, but symbolic loads stay small instead of expanding into nested if-then-elses. One fact
        # per byte, stated only for the bytes some read of initial memory may land on (note_read; coverage gap
        # G12: OpenSSL's 712,918 read-only bytes made every solver call carry 712,918 facts, 7-9 GB). A fact
        # left out only leaves initial memory less constrained: every unsat answer stands, so no proof rests
        # on a fact it doesn't state. equiv.check states more where a counterexample's model reads a byte that
        # contradicts the image (_rodata_refinement).
        self.facts: list[z3.BoolRef] = []           # in the order stated (Executor._path_solver adds them so)
        self.fact_addrs: list[int] = []
        self._stated: set[int] = set()
        self._ro = sorted((a, a + len(d), d) for a, d in rodata if d)
        self.rounds = 0                             # equiv._rodata_refinement's rounds so far
        self._noted: dict[int, z3.ExprRef] = {}     # the addresses note_read has seen
        if not LAZY_RODATA:
            self.state_all()
        else:
            # Two images disagreeing about a byte: stated at once, so the contradiction is in every query (a proof
            # resting on assumptions no input satisfies is caught: equiv._assumptions_hold).
            seen: dict[int, int] = {}
            for a, d in rodata:
                for i, byte in enumerate(d):
                    if seen.setdefault(a + i, byte) != byte:
                        self._state_byte_all(a + i)
        # What call k leaves, keyed by (myself, k): myself is True for a call of the function to itself (A15,
        # Executor._call, CallEvent.myself), whose symbols are named self<k>_... instead of call<k>_..., so a
        # certificate shows which calls the induction covers (certificate format 3, cert-redteam.md C4). Keyed
        # by the kind too, so that a self-call never reuses the symbol an ordinary call at the same index made
        # on another path (cert-writer-review 1.4): both versions share a symbol only for calls of one kind.
        self._call_results: dict[tuple[bool, int], z3.BitVecRef] = {}
        self._call_results_hi: dict[tuple[bool, int], z3.BitVecRef] = {}
        self._call_fresults: dict[tuple[bool, int, int], z3.BitVecRef] = {}
        self._call_mems: dict[tuple[bool, int], z3.ArrayRef] = {}
        self._frame_outs: dict[tuple[bool, int], z3.ArrayRef] = {}
        self._args_outs: dict[tuple[bool, int], z3.ArrayRef] = {}
        # A19: the floors some call left frame bytes out below (offsets from the entry stack pointer).
        self.ft_floors: set[int] = set()

    @staticmethod
    def _call_name(k: int, what: str, myself: bool) -> str:
        return f"{'self' if myself else 'call'}{k}_{what}"

    def reg_byte(self, off: int) -> z3.BitVecRef:
        if off in self._byte_owner:
            bv, i = self._byte_owner[off]
            return z3.Extract(8 * i + 7, 8 * i, bv)
        if off not in self._anon:
            self._anon[off] = z3.BitVec(f"in_regbyte_{off:x}", 8)
        return self._anon[off]

    def ft_symbol(self, floor: int) -> z3.BitVecRef:
        """A19: the name a certificate gives the floor `floor` (negative): ftfloor_<-floor>, defined by the
        assumption assume_A19_ftfloor_<-floor>."""
        return z3.BitVec(f"ftfloor_{-floor}", 64)

    def call_result(self, k: int, myself: bool = False) -> z3.BitVecRef:
        """What call k returns (myself: a call of the function to itself, see _call_results)."""
        if (myself, k) not in self._call_results:
            self._call_results[(myself, k)] = z3.BitVec(self._call_name(k, "ret", myself), 64)
        return self._call_results[(myself, k)]

    def call_result_hi(self, k: int, myself: bool = False) -> z3.BitVecRef:
        """The second return register of call k, for callees returning 9-16 bytes."""
        if (myself, k) not in self._call_results_hi:
            self._call_results_hi[(myself, k)] = z3.BitVec(self._call_name(k, "ret_hi", myself), 64)
        return self._call_results_hi[(myself, k)]

    def call_fresult(self, k: int, i: int, myself: bool = False) -> z3.BitVecRef:
        """The floating-point result call k leaves in vector register i (Signature.float_ret), shared by both
        versions: 64 bits, of which the declared width is used."""
        if (myself, k, i) not in self._call_fresults:
            self._call_fresults[(myself, k, i)] = z3.BitVec(self._call_name(k, f"fret{i}", myself), 64)
        return self._call_fresults[(myself, k, i)]

    def call_mem(self, k: int, myself: bool = False) -> z3.ArrayRef:
        if (myself, k) not in self._call_mems:
            self._call_mems[(myself, k)] = z3.Array(self._call_name(k, "mem", myself), BV64, z3.BitVecSort(8))
        return self._call_mems[(myself, k)]

    def frame_out(self, k: int, myself: bool = False) -> z3.ArrayRef:
        """What callee k left in the caller's frame, indexed by offset from the entry stack pointer. Shared by
        both versions; used only when the callee could see the frame (a pointer into it was passed)."""
        if (myself, k) not in self._frame_outs:
            self._frame_outs[(myself, k)] = z3.Array(self._call_name(k, "frame_out", myself), BV64,
                                                     z3.BitVecSort(8))
        return self._frame_outs[(myself, k)]

    def args_out(self, k: int, myself: bool = False) -> z3.ArrayRef:
        """What callee k left in its declared stack-argument slots (the ABI gives them to the callee), indexed
        by offset from the first slot. Shared by both versions: the callee's inputs are compared."""
        if (myself, k) not in self._args_outs:
            self._args_outs[(myself, k)] = z3.Array(self._call_name(k, "stack_args_out", myself), BV64,
                                                    z3.BitVecSort(8))
        return self._args_outs[(myself, k)]

    def in_stack_window(self, a: z3.BitVecRef) -> z3.BoolRef:
        return z3.And(z3.ULE(self.sp0 - self.stack_max, a), z3.ULT(a, self.sp0))

    def rodata_value(self, addr: int) -> int | None:
        for a, data in self.rodata:
            if a <= addr < a + len(data):
                return data[addr - a]
        return None

    def _state_byte_all(self, addr: int) -> None:
        """The fact of every image's byte at addr (more than one when images overlap)."""
        for a, data in self.rodata:
            if a <= addr < a + len(data):
                self.facts.append(z3.Select(self.mem0_raw, z3.BitVecVal(addr, 64)) == z3.BitVecVal(data[addr - a], 8))
                self.fact_addrs.append(addr)
        self._stated.add(addr)

    def state(self, lo: int, hi: int) -> None:
        """State the read-only bytes in [lo, hi) not stated yet."""
        for a, b, _ in self._ro:
            for addr in range(max(a, lo), min(b, hi)):
                if addr not in self._stated:
                    self._state_byte_all(addr)

    def state_all(self) -> None:
        for a, b, _ in self._ro:
            self.state(a, b)

    def note_read(self, a: z3.BitVecRef) -> None:
        """A read of initial memory at `a` was built: state the read-only bytes it may land on. Its range by
        _bv_range; one it can't bound (an address computed from a pointer) lands on read-only data only through
        that pointer, and gets the bytes from its constant part on, if that is in read-only data (a table at a
        computed index), at most RO_WINDOW of them, as does a bounded range wider than that."""
        if not self._ro:
            return
        k = a.get_id()
        if k in self._noted:
            return
        self._noted[k] = a          # (kept alive, so the id stays its own)
        if z3.is_bv_value(a):
            v = a.as_long()
            self.state(v, v + 1)
            return
        lo, hi = _bv_range(a, {}, [RANGE_BUDGET])
        if hi - lo >= 2**64 - 1:
            _, off = _split(simplify(a))
            if not any(x <= off < y for x, y, _ in self._ro):
                return
            lo, hi = off, 2**64 - 1         # the window from the constant part on
        self.state(lo, min(hi + 1, lo + RO_WINDOW))



# Where replay places the stack (equiv.STACK_LO), and where counterexamples prefer it. Not an assumption any
# more: A2 allows any aligned stack pointer outside the images (main review 5, F4).
STACK_FLOOR = 0x7000_0000_0000
# Bytes above the entry stack pointer A2 keeps clear of the images too: the caller's frame, stack arguments.
STACK_ABOVE = 0x10000


def _merge_ranges(ranges: list[tuple[int, int]]) -> list[tuple[int, int]]:
    out: list[list[int]] = []
    for lo, hi in sorted(r for r in ranges if r[1] > r[0]):
        if out and lo <= out[-1][1]:
            out[-1][1] = max(out[-1][1], hi)
        else:
            out.append([lo, hi])
    return [(lo, hi) for lo, hi in out]


# --------------------------------------------------------------------------- term caches
# Most of symbolic execution is z3's Python wrapper creating objects, so the
# hottest pure functions are memoised. Each cache keeps its inputs alive, so an id is never reused while its
# entry exists; z3 hash-conses terms, so equal terms share an id. They only skip work: every term is the one
# the plain call would build. equiv.check clears them per proof, so a proof builds its terms in the same
# order whatever the process proved before (term order can change how much work the solver needs).
_SIMPLIFY: dict[int, tuple] = {}
_JOIN: dict[tuple, tuple] = {}
_CACHE_MAX = 500_000


def clear_caches() -> None:
    _SIMPLIFY.clear()
    _JOIN.clear()


def simplify(e: z3.ExprRef) -> z3.ExprRef:
    """simplify(e), memoised by term."""
    k = e.get_id()
    hit = _SIMPLIFY.get(k)
    if hit is not None:
        return hit[1]
    out = z3.simplify(e)
    if len(_SIMPLIFY) >= _CACHE_MAX:
        _SIMPLIFY.clear()
    _SIMPLIFY[k] = (e, out)
    return out


def join_bytes(parts: list[z3.BitVecRef]) -> z3.BitVecRef:
    """_join_bytes(parts), memoised on the identity of the part objects: a register's byte list holds the
    same objects until the next write, and registers are read far more often than written."""
    key = tuple(map(id, parts))
    hit = _JOIN.get(key)
    if hit is not None:
        return hit[1]
    out = _join_bytes(parts)
    if len(_JOIN) >= _CACHE_MAX:
        _JOIN.clear()
    _JOIN[key] = (tuple(parts), out)
    return out


def _join_bytes(parts: list[z3.BitVecRef]) -> z3.BitVecRef:
    """Concatenate little-endian bytes, merging adjacent extracts of one value back into that value.

    z3.simplify would turn concat(extract(63,8,x+5), extract(7,0,x+5)) into concat(extract(63,8,x+5),
    extract(7,0,x)+5), which hides that the result is just x+5 (and makes addresses opaque to the solver).
    """
    runs: list[list] = []                      # [expr, hi, lo] with expr = None for opaque parts
    for p in parts:                            # least significant first
        if z3.is_app_of(p, z3.Z3_OP_EXTRACT):
            hi, lo = p.params()
            src = p.arg(0)
            if runs and runs[-1][0] is not None and runs[-1][0].eq(src) and runs[-1][1] + 1 == lo:
                runs[-1][1] = hi
                continue
            runs.append([src, hi, lo])
        else:
            runs.append([None, p, None])
    pieces = []
    for src, hi, lo in runs:
        if src is None:
            pieces.append(hi)
        elif lo == 0 and hi == src.size() - 1:
            pieces.append(src)
        else:
            pieces.append(z3.Extract(hi, lo, src))
    if len(pieces) == 1:
        return pieces[0] if not z3.is_app_of(pieces[0], z3.Z3_OP_EXTRACT) else simplify(pieces[0])
    return simplify(z3.Concat(*reversed(pieces)))


# --------------------------------------------------------------------------- memory

def _mem_ite(inputs: "Inputs", addrs: tuple, c: z3.BoolRef, t: z3.BitVecRef, e: z3.BitVecRef) -> z3.BitVecRef:
    """If(c, t, e), one of the memory model's own choices of where a byte comes from, c comparing the addresses
    addrs (Inputs.mem_conds)."""
    inputs.mem_conds[inputs.ac_keys.key(c)] = (c, addrs)
    sc = simplify(c)                # as it stands in a loaded value once that is simplified
    inputs.mem_conds[inputs.ac_keys.key(sc)] = (sc, addrs)
    return z3.If(c, t, e)


class Memory:
    """Byte memory: a base (initial memory or the world after a call) plus the stores made since.

    After a call (prev = the memory the callee saw), a byte in the caller's stack window is
      * below the stack pointer at the call: fresh, separately in each version. The callee's own frame
        overwrote it (review P1; e.g. an x86 red-zone value kept across a call is gone);
      * in the live frame [frame_lo, 0) (offsets from the entry stack pointer), when the callee could see the
        frame (F2): what the callee left there, shared by both versions, saved-register slots included (a
        version that restores a register from a slot the other doesn't use is still caught, since both
        restore from the same shared bytes);
      * in the callee's declared stack-argument slots, when it could not see the frame: what the callee left
        there, shared by both versions (the ABI gives those slots to the callee; review F2-3);
      * anywhere else in the window: its pre-call value.
    Every byte outside the window comes from the callee's (unknown, shared) memory effect. Values are looked
    up lazily so no lambdas are needed.
    """

    def __init__(self, inputs: Inputs, base: z3.ArrayRef | None = None,
                 prev: "Memory | None" = None, stores: tuple = (), below: tuple | None = None,
                 frame: tuple | None = None, argout: tuple | None = None, kept: int = 0):
        self.inputs = inputs
        self.base = inputs.mem0 if base is None else base
        self.prev = prev                     # pre-call memory when base is a call's memory effect
        self.stores = stores                 # ((addr, byte, split addr), ...) newest last
        self.below = below                   # after a call: (stack pointer at the call, this version's fresh bytes)
        # After a call that saw the frame: (frame_lo, outputs, floor, declared). floor (A19, else None): below
        # it the callee wrote nothing but `declared`, its declared stack-argument slots.
        self.frame = frame
        self.argout = argout                 # after a call with stack arguments: (first slot, bytes, outputs)
        # In a recursive function: bytes from the entry stack pointer up that the callee leaves alone (x86-64:
        # this function's return address; A15).
        self.kept = kept
        # byte() memo: simplified address id -> (address, value). Every field above is fixed when the Memory is
        # made (store and after_call build new ones), so byte(a) depends on a alone.
        self._bytes: dict[int, tuple] = {}

    def store(self, addr: z3.BitVecRef, value: z3.BitVecRef, nbytes: int) -> "Memory":
        new = list(self.stores)
        for i in range(nbytes):
            a = simplify(addr + i)
            new.append((a, z3.Extract(8 * i + 7, 8 * i, value) if nbytes > 1 else value, _split(a)))
        return Memory(self.inputs, self.base, self.prev, tuple(new), self.below, self.frame, self.argout, self.kept)

    def after_call(self, k: int, sp_call: z3.BitVecRef, tag: str, frame_lo: int | None = None,
                   args_at: z3.BitVecRef | None = None, args_bytes: int = 0, kept: int = 0,
                   myself: bool = False, ft: tuple | None = None) -> "Memory":
        """The memory after call k, made by version `tag` with the stack pointer sp_call at the call.
        frame_lo: the callee could see the live frame [frame_lo, 0) (offsets from the entry stack pointer).
        args_at, args_bytes: the callee's declared stack-argument slots (used when it could not see the frame).
        myself: call k is a call of the function to itself (its symbols are self<k>_...).
        ft: CallEvent.ft (A19)."""
        below = (simplify(sp_call), z3.Array(f"{tag}_call{k}_below", BV64, z3.BitVecSort(8)))
        frame = None if frame_lo is None else (frame_lo, self.inputs.frame_out(k, myself),
                                               *(ft[:2] if ft else (None, frozenset())))
        argout = None
        if frame is None and args_bytes > 0 and args_at is not None:
            at = simplify(args_at)
            argout = (at, sp_offset(at, self.inputs.sp0), args_bytes, self.inputs.args_out(k, myself))
        return Memory(self.inputs, self.inputs.call_mem(k, myself), self, (), below, frame, argout, kept)

    def byte(self, a: z3.BitVecRef) -> z3.BitVecRef:
        a = simplify(a)
        hit = self._bytes.get(a.get_id())    # a Memory never changes: same address, same byte
        if hit is not None:
            return hit[1]
        global _byte_misses
        _byte_misses += 1
        if not _byte_misses & 255 and checkbudget.current().expired():
            # One load through a long chain of symbolic stores can take minutes (the fresh pilot's st_scan_dir
            # ran an hour past its budget inside one): the executor's own check every 64 steps is too coarse.
            raise OutOfTime(checkbudget.current().text())
        concrete = a.as_long() if z3.is_bv_value(a) else None
        base, off = _split(a)
        # Store-chain lookup: nest Ifs oldest -> newest so the newest store is outermost. Two addresses
        # with the same symbolic base (or both constant) are equal exactly when their offsets are.
        # If(a == sa, sv, expr) is built through the C API: the same terms z3.If and == make (the operands
        # already have equal sorts, 64-bit addresses and 8-bit bytes), without the wrapper's checks. Python
        # evaluates `a == sa` as sa.__eq__(a) when sa is a numeral and a is not (BitVecNumRef subclasses
        # BitVecRef), so the operands are swapped then, as z3.If(a == sa, ...) would have them.
        expr = self._overlay(a, base, off, self._base_byte(a, concrete))
        self._bytes[a.get_id()] = (a, expr)
        return expr

    def _overlay(self, a: z3.BitVecRef, base, off: int, expr: z3.BitVecRef) -> z3.BitVecRef:
        """`expr` (the byte at `a` before this Memory's stores; `base`, `off`: `_split(a)`) with the stores
        laid over it."""
        ctx = a.ctx
        cref, aa = ctx.ref(), a.as_ast()
        for sa, sv, (sbase, soff) in self.stores:     # oldest first, so the newest ends up outermost
            if sbase == base:
                if soff == off:
                    expr = sv
                continue
            if sbase is None:                         # (base is not None here: they differ)
                c = z3.BoolRef(_z3c.Z3_mk_eq(cref, sa.as_ast(), aa), ctx)
            else:
                c = z3.BoolRef(_z3c.Z3_mk_eq(cref, aa, sa.as_ast()), ctx)
            expr = z3.BitVecRef(_z3c.Z3_mk_ite(cref, c.as_ast(), sv.as_ast(), expr.as_ast()), ctx)
        return expr

    def _base_byte(self, a: z3.BitVecRef, concrete: int | None) -> z3.BitVecRef:
        if self.prev is None:
            if concrete is not None:
                v = self.inputs.rodata_value(concrete)
                if v is not None:
                    return z3.BitVecVal(v, 8)
            self.inputs.note_read(a)
            pl = self.inputs.placement
            if pl is not None and concrete is None and pl.mentions_own(a):
                v = pl.view(a, self.base)
                if v is not None:
                    return v                # the C's own read-only data, wherever it is placed
                # An address computed from an own address in another shape (`movl $.L.str` then a cmov:
                # review finding 6): the C's read-only data there as placed, else initial memory. Addresses
                # not computed from own addresses (the original's tables, pointers) read initial memory even
                # where an own section may sit: in both versions alike, so that only adds differences.
                return pl.chain(a, z3.Select(self.base, a))
            return z3.Select(self.base, a)
        inp = self.inputs
        sp_call, fresh = self.below
        off, call_off = sp_offset(a, inp.sp0), sp_offset(sp_call, inp.sp0)
        if off is not None and 0 <= off < self.kept:
            return self.prev.byte(a)
        if off is not None and call_off is not None:
            # Both are the entry stack pointer plus a small constant: decided here (no wrap-around under A2).
            if not -inp.stack_max <= off < 0:
                return z3.Select(self.base, a)
            if off < call_off:
                return z3.Select(fresh, a)
            if self.frame is not None and off >= self.frame[0]:
                floor, declared = self.frame[2], self.frame[3]
                if floor is not None and off < floor and off not in declared:
                    return self.prev.byte(a)            # A19: the callee wrote nothing here
                return z3.Select(self.frame[1], z3.BitVecVal(off, 64))
            if self.argout is not None and self.argout[1] is not None:
                rel = off - self.argout[1]
                if 0 <= rel < self.argout[2]:
                    return z3.Select(self.argout[3], z3.BitVecVal(rel, 64))
                return self.prev.byte(a)
            if self.argout is None:
                return self.prev.byte(a)
        inp.note_read(a)
        expr = _mem_ite(inp, (a,), inp.in_stack_window(a), self.prev.byte(a), z3.Select(self.base, a))
        if self.frame is not None:
            d = simplify(a - inp.sp0)
            floor, declared = self.frame[2], self.frame[3]
            seen = z3.And(d >= (self.frame[0] if floor is None else floor), d < 0)
            if declared and floor is not None:
                seen = z3.Or(seen, *[d == x for x in sorted(declared)])
            expr = _mem_ite(inp, (a,), seen, z3.Select(self.frame[1], d), expr)
        if self.argout is not None:
            rel = simplify(a - self.argout[0])
            expr = _mem_ite(inp, (a, self.argout[0]), z3.ULT(rel, self.argout[2]), z3.Select(self.argout[3], rel),
                            expr)
        if self.kept:
            expr = _mem_ite(inp, (a,), z3.And(z3.UGE(a, inp.sp0), z3.ULT(a, inp.sp0 + self.kept)),
                            self.prev.byte(a), expr)
        below = z3.And(z3.ULE(inp.sp0 - inp.stack_max, a), z3.ULT(a, sp_call))
        return _mem_ite(inp, (a, sp_call), below, z3.Select(fresh, a), expr)

    def load(self, a: z3.BitVecRef, nbytes: int) -> z3.BitVecRef:
        pl = self.inputs.placement
        if pl is not None and self.prev is None and nbytes in (4, 8):
            a = simplify(a)
            if not z3.is_bv_value(a) and pl.mentions_own(a) and self._stores_miss_own():
                # An aligned word of the C's own read-only data as one term (a jump table entry is
                # `entry + own_text_shift`, which the jump's enumeration can take apart).
                w = pl.view_word(a, nbytes)
                if isinstance(w, tuple):        # (inside the section, the word there)
                    inside, word = w
                    # Outside the section (or straddling its end): initial memory, unconstrained there, under
                    # the stores made so far (review finding 1: they may hit exactly that address).
                    rest = []
                    for i in range(nbytes):
                        ai = simplify(a + i)
                        rest.append(self._overlay(ai, *_split(ai), z3.Select(self.base, ai)))
                    return simplify(z3.If(inside, word, join_bytes(rest)))
                if w is not None:
                    return w
        parts = [self.byte(a + i) for i in range(nbytes)]
        return join_bytes(parts)

    def _stores_miss_own(self) -> bool:
        """Every store so far is in the stack window or at a constant address in the original's image, where
        A16 puts none of the C's own sections (so a load from those sections sees their contents)."""
        inp = self.inputs
        for _, _, (base, off) in self.stores:
            if base is None:
                if not any(lo <= off < hi for lo, hi in inp.images):
                    return False
            elif base == inp.sp0.get_id():
                off = off - 2**64 if off >= 2**63 else off
                if not -inp.stack_max <= off < STACK_ABOVE:
                    return False
            else:
                return False
        return True


def sp_offset(a: z3.BitVecRef, sp0: z3.BitVecRef) -> int | None:
    """c when a is syntactically sp0 + c (or sp0) for a constant |c| < 2**32, else None. Under A2 such an
    address never wraps around, so comparisons between them can be decided on c."""
    base, off = _split(simplify(a))
    if base != sp0.get_id():
        return None
    off = off - 2**64 if off >= 2**63 else off
    return off if abs(off) < 2**32 else None


def _split(a: z3.BitVecRef) -> tuple[int | None, int]:
    """a as (id of a symbolic base term or None for a constant, constant offset mod 2**64)."""
    if z3.is_bv_value(a):
        return None, a.as_long()
    if z3.is_app_of(a, z3.Z3_OP_BADD) and a.num_args() == 2:
        x, y = a.arg(0), a.arg(1)
        if z3.is_bv_value(x):
            return y.get_id(), x.as_long()
        if z3.is_bv_value(y):
            return x.get_id(), y.as_long()
    return a.get_id(), 0


# --------------------------------------------------------------------------- state and results

@dataclass
class CallEvent:
    target: z3.BitVecRef            # concrete address for direct calls
    args: list[z3.BitVecRef]
    mem: Memory                     # memory the callee can see
    tail: bool = False
    # Arguments that point into this function's frame: {argument index: offset from the entry stack
    # pointer}. Indices count the argument registers (all of them, at full width), then the stack slots.
    frame_ptrs: dict[int, int] = field(default_factory=dict)
    # When the callee can see the frame (F2): (frame_lo, the bytes at offsets frame_lo..-1 at the call, the
    # offsets of the bytes that hold an entry callee-saved register or the link register). The callee may
    # change every byte, those included; the offsets only tell the comparison which differences are a
    # register-save layout difference (UNSUPPORTED) rather than a counterexample.
    frame: tuple[int, tuple, frozenset] | None = None
    # The frame is visible only because a frame address is stored in it (no argument points into it and no
    # earlier callee saw it): review F2-1.
    frame_stored_only: bool = False
    # The callee was handed, or can read in the frame, the entry stack pointer plus a constant >= 0 (a stack
    # argument's address, or the return address slot itself): it may hand back an address in that slot.
    above: bool = False
    # Offsets of the frame addresses this function stored where the callee can read them (_check_frame_escapes):
    # given to it as much as an argument is, so it may hand back the slot one points into (review of 166d3b5).
    stored_given: frozenset = frozenset()
    # A19, where it leaves frame bytes out at this call: (floor, declared, kept). floor: the lowest frame offset
    # handed out by now (Executor._frame_floor); declared: the offsets of the callee's declared stack-argument
    # slots; kept: those and the A11 bytes' slots. Bytes below floor and outside kept are not compared.
    ft: tuple[int, frozenset, frozenset] | None = None
    # A call whose callee has no signature (Part B item 1): where each argument register's value comes from
    # in this version, one entry per register of Arch.arg_regs (None when the callee has a signature):
    #   ENTRY    no byte of it was written since entry: the caller's value, a parameter or the caller's junk;
    #   CLOBBER  exactly what an earlier call left in a register that never carries a result (assumption A10);
    #   CLOBBER2 the same for the second result register, after a callee whose untrusted signature gives a
    #            result of at most 8 bytes or returns its struct through memory (leaving it out trusts that
    #            declaration: labelled, unless the other version passes on what the same call left there);
    #   RESULT2  the same for the second result register, after a callee with no signature or with only a
    #            call-site one (it may hold part of that callee's result: left out only when the other version
    #            passes on what the same call left there);
    #   SET      anything else.
    # Only the original's entries matter (equiv.Differ): they say what the callee can rely on.
    reg_origin: tuple[str, ...] | None = None
    # A call whose callee's signature (or call-site type) is variadic: the same origins, for every argument
    # register (reg_origin stays None). Of the registers past the named parameters only the ones the callee
    # is passed are arguments, which its arguments decide at run time (a format string, a count): equiv.Differ
    # leaves junk there out with the label "varargs".
    var_origin: tuple[str, ...] | None = None
    # Of a CLOBBER/CLOBBER2/RESULT2 register: {argument register index: (index of the call that left it, target,
    # chain)}. chain: the calls the register has stayed untouched across, oldest first, each as (call index,
    # the register's value just before that call, whether the call is direct). A callee may leave such a
    # register unchanged (compilers that allocate registers across functions, e.g. GCC's -fipa-ra, rely on it):
    # then it still holds the value before the first of those calls (equiv.Differ, the "clobber" label).
    clobbered_by: dict = field(default_factory=dict)
    # The callee's signature in this version (Executor.callee_sigs; None when it has none).
    sig: "Signature | None" = None
    # A call through a function pointer whose type the recovered C gives (Part B item 2, Executor.site_sigs):
    # that Signature; args were read by it. None otherwise.
    site: "Signature | None" = None
    # What another version's call-site Signature needs to read this event's arguments its way
    # (equiv.Differ): every argument register at full width, x86-64 AL zero-extended (else None), and the
    # address of the first stack-argument slot.
    raw: tuple = ()
    al: "z3.BitVecRef | None" = None
    stack_at: "z3.BitVecRef | None" = None
    # arm64: x8 at the call (the struct-return pointer, read by a callee that returns a struct through memory),
    # whether the callee is declared sret, and x8's origin as reg_origin gives it. Every callee gets x8, as
    # every argument register: a declaration that it returns no struct is not trusted (equiv labels it), even
    # for a callee whose recovered C was proven (Signature.trusted; review PARTB R2).
    # A frame address in x8 is in frame_ptrs under the key SRET_PTR.
    sret_ptr: "z3.BitVecRef | None" = None
    sret_declared: bool = False
    # A call whose stack arguments no signature fully describes (no signature, a call-site one, a variadic
    # callee, a signature not trusted; Part B item 4, review H3): the byte offsets from stack_at, past the
    # declared slots, that this version stored to at a constant offset from the stack pointer, in the run of
    # 8-byte slots that starts at the first undeclared slot (up to STACK_RUN_GAP empty slots in a row allowed,
    # for alignment padding; below the entry stack pointer; a longer run than MAX_STACK_RUN slots is refused).
    # None otherwise. stack_last: the origin (as reg_origin) of the last argument
    # register; stack_full: the signature makes the callee take stack arguments (a plain one declares some; a
    # call-site or variadic one declares every argument register). They say whether the callee can have
    # stack arguments at all without a struct passed in memory (equiv.Differ).
    stack_bytes: "frozenset[int] | None" = None
    stack_last: str = ""
    stack_full: bool = False
    sret_origin: str = ""
    sret_by: tuple | None = None        # x8's (call index, target, chain) when sret_origin is CLOBBER
    noreturn: bool = False              # the callee never returns: the path ends at this call
    # A call of the function to itself (A15): what it returns and leaves are the symbols self<k>_... (Inputs).
    myself: bool = False
    # A direct call, for each result register whose value after the call is the callee's result as both
    # versions share it (Inputs.call_result / call_result_hi): (register, chain as in clobbered_by ending with
    # this call, that result variable). A callee that returns nothing may leave the register unchanged instead
    # (interprocedural register allocation): equiv.Differ's "result" label.
    ret_pre: tuple = ()
    # Vector argument registers (Arch.vector_arg_regs) at the call: their whole
    # values, their origins (as reg_origin, ENTRY / CLOBBER / SET) and clobbered_by entries; the float and
    # double arguments the callee's signature (or call-site type) declares, as Signature.float_args; whether
    # there is such a signature; and whether the callee is an x86-64 variadic one (it may read XMM i when
    # i < AL). equiv.Differ compares the declared ones at their width.
    vraw: tuple = ()
    # x86-64: the direction flag at an ordinary call (the ABI requires it clear there; equiv.Differ compares it).
    # A tail call's is compared at the exit instead (equiv._Executor). None on arm64 and at tail calls.
    df: "z3.BitVecRef | None" = None
    vorigin: tuple = ()
    vby: dict = field(default_factory=dict)
    fdecl: tuple = ()
    fsig: bool = False
    fvariadic: bool = False
    # The floating-point operations this version ran before the call, one set per segment: entry to call 0,
    # call 0 to call 1, ..., the last call to this one (State.fops). The exception flags the callee sees are
    # the flags at entry, then each segment's operations and each earlier callee in turn (a callee may set,
    # clear or restore them): the same segments give the same flags.
    fops: tuple = ()


ENTRY, CLOBBER, CLOBBER2, RESULT2, SET = "entry", "clobber", "clobber2", "result2", "set"
# A vector register untouched since a call's floating-point result went into its low bytes (the rest is what
# that call left: junk, as for CLOBBER).
FRESULT = "fresult"
INLINE_MARGIN = 0x1000              # stack left free below the deepest unrolled self-call's stack pointer
MAX_STACK_RUN = 128                 # most undeclared stack-argument slots compared at one call (more: refused)
STACK_RUN_GAP = 3                   # most empty slots in a row in that run (padding for a 32-byte alignment)
SRET_PTR = -1                       # CallEvent.frame_ptrs key of x8 (the arm64 struct-return pointer)
SRET_REG = {"aarch64": "x8"}        # where the struct-return pointer goes when it isn't an argument register
STATIC_CHAIN = -2                   # CallEvent.frame_ptrs key of the static-chain register
# GCC's static chain (nested functions get their parent's frame through it); Apple reserves x18, so it never
# holds a frame address there.
STATIC_CHAIN_REG = {"x86_64": "R10", "aarch64": "x18"}


@dataclass
class PathResult:
    cond: list[z3.BoolRef]
    kind: str                       # "return" | "tailcall" | "fault" (x86 divide trap) | "noreturn"
    regs: dict[str, z3.BitVecRef]  # final values of the registers the check compares
    ret_target: z3.BitVecRef | None
    mem: Memory
    events: list[CallEvent]
    trace: list[int]
    # (condition, calls made so far) for each store on this path that may hit read-only memory, in order:
    # on hardware the first one that does crashes the program there (equiv.Differ compares the crashes).
    ro_faults: list[tuple[z3.BoolRef, int]] = field(default_factory=list)
    # The last `facts` entries of cond are A7 facts about what callees returned (Executor._handed_back_facts),
    # not conditions this path's own code tests.
    facts: int = 0
    # (address, bytes) of every load and store on this path (replayable.prefer: where a model may point).
    accesses: list[tuple[z3.BitVecRef, int]] = field(default_factory=list)
    # At the exit, where each vector result register's value comes from: {register: (ENTRY / CLOBBER / FRESULT /
    # SET, (call index, target, chain) as CallEvent.clobbered_by, or None)} (equiv.Differ: a value a callee left
    # there is junk, unless that callee kept it: the "clobber" label).
    vorigin: dict = field(default_factory=dict)
    fops: tuple = ()                    # the segments at the exit, the last one since the last call (CallEvent.fops)


class FloatOp:
    """A floating-point operation as it bears on the exception flags (State.fops): the instruction's mnemonic,
    the P-code op, its result size and its operand terms. Two equal ones raise the same flags (the flags are
    a function of the operation and its operands under A13's fixed mode); equality is on the operands' z3 ids
    (hash-consed: the same term in both versions), and the terms are kept so that no id is reused."""
    __slots__ = ("key", "terms")

    def __init__(self, mnem: str, name: str, size: int, terms: list) -> None:
        self.terms = tuple(terms)
        self.key = (mnem, name, size, tuple(t.get_id() for t in self.terms))

    def __eq__(self, other) -> bool:
        return isinstance(other, FloatOp) and self.key == other.key

    def __hash__(self) -> int:
        return hash(self.key)

    def __repr__(self) -> str:
        return f"FloatOp{self.key[:3]}"


# User ops that set arm64's cumulative saturation flag FPSR.QC when they saturate (recorded as FloatOps).
QC_USEROPS = frozenset({"NEON_uqsub", "NEON_uqxtn", "NEON_uqxtn2"})
# P-code float ops that never raise an exception flag (they only touch the sign bit).
_NO_FLAGS = frozenset({OP.FLOAT_NEG, OP.FLOAT_ABS})


@dataclass
class State:
    regs: dict[int, z3.BitVecRef]
    uniq: dict[int, z3.BitVecRef]
    mem: Memory
    addr: int
    idx: int
    cond: list[z3.BoolRef]
    events: list[CallEvent]
    trace: list[int]
    visited: dict[int, int]             # instruction address -> times entered on this path
    cut: bool = False                   # went past the loop bound: this path is left out of the proof
    # Symbolic decisions so far (forks: both states count the one that split them), and their count at each
    # instruction's last entry: a loop that makes none between two entries runs a trip count the path already
    # fixes, and is followed past the loop bound (Executor._goto, CONCRETE_TRIPS).
    forks: int = 0
    fork_at: dict = field(default_factory=dict)
    ro_faults: list[tuple[z3.BoolRef, int]] = field(default_factory=list)   # as PathResult
    frame_visible: bool = False         # a callee was given a pointer into the frame (it may have kept it)
    # Ids of terms that may hold an address in this function's frame although they are not computed from
    # the entry stack pointer: what a callee that could see the frame returned or left in memory.
    tainted: frozenset = frozenset()
    # At the first call that saw the frame, the frame bytes holding an entry callee-saved or link register
    # ({offset: (register id, byte index)}). At the exit, what such callees returned is kept off the slots the
    # function restores a register from (A7; _handed_back_facts).
    entry_regs_at: dict = field(default_factory=dict)
    # (id of a callee's result variable, bytes) of each of the ORIGINAL's accesses at exactly that address
    # (_handed_back_facts). The recompiled version's accesses are never recorded: its C must add no assumption.
    exact_access: frozenset = frozenset()
    # What the last call left in each argument register: {register: (value, CLOBBER / CLOBBER2 / RESULT2 / SET, call
    # index, target)} (CallEvent.reg_origin).
    clobbers: dict = field(default_factory=dict)
    accesses: list = field(default_factory=list)    # as PathResult.accesses
    # Every floating-point operation that may raise an exception flag (or arm64's saturation flag QC) run on
    # this path since the last call (FloatOp; the flags are sticky, so a set), and the sets of the earlier
    # segments, one per call (CallEvent.fops; equiv.Differ labels "fpflags" where the versions' differ).
    fops: frozenset = frozenset()
    fsegs: tuple = ()
    # Self-calls being executed in place (Executor self_mode "inline"): where each open activation returns to,
    # outermost first.
    returns: tuple = ()
    # Frame bytes that held a signed return address when a callee could see the frame: {offset: (PAC function,
    # modifier, byte index, last such call)} (Executor._unsigned_slot); what that callee left there is
    # authenticated as the signed value (Executor._return_address_auth).
    pac_saved: dict = field(default_factory=dict)
    # A19: a callee seen to reach below a pointer it is given was called on this path: nothing is left out now.
    ft_off: bool = False
    lazy_clobber: int | None = None     # the last call's index: Executor._unset_byte

    def fork(self) -> "State":
        self.forks += 1
        return State(dict(self.regs), dict(self.uniq), self.mem, self.addr, self.idx,
                     list(self.cond), list(self.events), list(self.trace), dict(self.visited),
                     ro_faults=list(self.ro_faults), frame_visible=self.frame_visible, tainted=self.tainted,
                     entry_regs_at=self.entry_regs_at, exact_access=self.exact_access,
                     clobbers=dict(self.clobbers), accesses=list(self.accesses), fops=self.fops,
                     fsegs=self.fsegs, returns=self.returns, pac_saved=self.pac_saved, ft_off=self.ft_off,
                     lazy_clobber=self.lazy_clobber, forks=self.forks, fork_at=dict(self.fork_at))


@dataclass
class Signature:
    ret_bytes: int = 8                         # 0 = void; 9-16 = two registers (RAX:RDX, x0:x1)
    arg_bytes: list[int] = field(default_factory=list)
    # A callee declared with `...`: every argument register past the named ones may carry a value, so all
    # are compared at 8 bytes (plus AL, the vector-register count, on x86-64).
    variadic: bool = False
    # A float, double or vector parameter or return value anywhere (in a vector register, or x87, ...).
    has_float: bool = False
    # As a callee's signature: how its result register is modelled when ret_bytes leaves part of it unused
    # (0 < ret_bytes < 8, or 8 < ret_bytes < 16 for the second register; policy U3, review H1/H2).
    #   ret_abi: bytes of the result register the ABI makes the callee define (Apple arm64: 4 for a char or
    #     short result, which the callee extends); 0 = ret_bytes.
    #   ret_ext: "sext" / "zext": how the callee extends the low ret_bytes up to ret_abi (the IR's signext /
    #     zeroext); "" = not known.
    #   ret_junk: the strict model. The low ret_abi bytes are one unknown shared by both versions (not trusted
    #     to be the declared extension), and the bits above are separate unknowns in each version. False: the
    #     declared model, which trusts the prototype: the low ret_bytes extended to ret_abi as ret_ext says
    #     (when not known, the low ret_abi bytes stay as the callee returns them), zero above. A proof that
    #     needs it says so in its label.
    #   trusted: the signature of a recovered callee whose own proof bounds what the original reads to these
    #     arguments and stack slots (pipeline.caller_signature: PROVEN, and its C makes no call). x8 is not
    #     among what that bounds (CallEvent.sret_ptr).
    # A struct returned through a hidden pointer (Part B item 4; ret_bytes is its size): x86-64 passes the
    # pointer in RDI (the first argument register, counted in arg_bytes) and hands it back in RAX; AAPCS64
    # passes it in x8 (not an argument register: not in arg_bytes) and leaves x0 undefined. No second result
    # register.
    sret: bool = False
    # The floating-point values in vector registers, as ((vector register index,
    # width in bytes), ...): index i is Arch.vector_arg_regs[i] (XMM i, v i). float_args: the float and double
    # arguments; float_ret: the result's float parts (one, or several: an arm64 homogeneous aggregate in v0-v3,
    # an x86-64 struct of two doubles in XMM0 and XMM1; a struct of a long and a double has an integer part in
    # ret_bytes too). float_exact: they describe every floating-point value of the signature (only scalar
    # float and double parts in vector registers). A has_float signature without it is refused (vector types,
    # x87 long double, binary128, half precision, a float on the stack, or a signature whose float parts were
    # not kept); see float_refused.
    float_args: tuple = ()
    float_ret: tuple = ()
    float_exact: bool = False
    ret_abi: int = field(default=0, compare=False)
    ret_ext: str = field(default="", compare=False)
    ret_junk: bool = field(default=False, compare=False)
    trusted: bool = field(default=False, compare=False)
    # As a callee's signature: the callee's machine code in the original provably never reads above its entry
    # stack pointer where a caller's stack arguments would be, nor lets a pointer into the stack escape
    # (stackreads.reads_no_incoming_stack). The slots above the stack pointer at a call to it that no signature
    # declares are then not compared (CallEvent.stack_bytes, replay's stack_args): they are the caller's own
    # locals, which the callee can't see that way (zlib deflate_stored at tr_stored_block).
    no_stack_reads: bool = field(default=False, compare=False)


def float_refused(sig: Signature | None) -> bool:
    """A signature with floating-point values the prover can't compare (see Signature.float_exact)."""
    return sig is not None and sig.has_float and not sig.float_exact


def args_by_signature(arch: Arch, sig: Signature | None, regs, al, load) -> list[z3.BitVecRef]:
    """A call's arguments as `sig` declares them (None: every argument register at 8 bytes): regs, the argument
    registers' values at full width; al(), x86-64 AL zero-extended to 64 bits; load(i, nbytes), stack slot i.
    Only the declared width counts, but every argument stays 64 bits wide: the two versions may call
    different targets at the same call index (one with a signature, one without), and their arguments must
    still be comparable."""
    names = arch.arg_regs
    sizes = sig.arg_bytes if sig else [8] * len(names)
    if sig is not None and sig.variadic:
        sizes = list(sizes) + [8] * (len(names) - len(sizes))
    out = [z3.ZeroExt(64 - n * 8, z3.Extract(n * 8 - 1, 0, v)) if n < 8 else v for v, n in zip(regs, sizes)]
    if sig is not None and sig.variadic and arch.name == "x86_64":
        out.append(al())
    # Arguments past the registers sit in 8-byte stack slots from the stack pointer at the call (above the
    # return address on x86-64, which `call` has already pushed; a tail call's stack has the caller's return
    # address in the same place).
    if sig is not None and len(sig.arg_bytes) > len(names):
        for i, n in enumerate(sig.arg_bytes[len(names):]):
            v = load(i, n)
            out.append(z3.ZeroExt(64 - n * 8, v) if n < 8 else v)
    return out


def apple_stack_args_differ(arch: Arch, sig: Signature) -> bool:
    """Whether Apple arm64's layout of `sig`'s stack arguments (each at its natural size and alignment) can differ
    from the 8-byte slots args_by_signature reads (red team residuals F3): a stack argument other than an 8-byte
    integer (narrower, wider, or a float or vector anywhere in the signature). All 8-byte integers: the same."""
    extra = sig.arg_bytes[len(arch.arg_regs):]
    return bool(extra) and (sig.has_float or any(w != 8 for w in extra))


def site_register_count(arch: Arch, sig: Signature) -> int:
    """How many argument registers `sig` declares (all of them for a variadic callee)."""
    return len(arch.arg_regs) if sig.variadic else min(len(sig.arg_bytes), len(arch.arg_regs))


def callee_result(v: z3.BitVecRef, nbytes: int, sig: Signature, junk: z3.BitVecRef | None,
                  abi: int = 0) -> z3.BitVecRef:
    """A callee's 64-bit result register from the shared unknown v, for a result of `nbytes` (< 8) bytes:
    the strict model (sig.ret_junk; `junk` is this version's unknown for the bits above `abi` bytes) or the
    declared one (see Signature)."""
    abi = max(abi, nbytes)
    if sig.ret_junk:
        defined = z3.Extract(8 * abi - 1, 0, v)
        return defined if abi >= 8 else z3.Concat(z3.Extract(63 - 8 * abi, 0, junk), defined)
    low = z3.Extract(8 * nbytes - 1, 0, v)
    if abi > nbytes:
        if sig.ret_ext in ("sext", "zext"):
            low = (z3.SignExt if sig.ret_ext == "sext" else z3.ZeroExt)(8 * (abi - nbytes), low)
        else:
            # The extension is not known (plain char, whose signedness depends on the target; an unknown
            # typedef): the bits the callee defines stay as it returns them, shared (review H2).
            low = z3.Extract(8 * abi - 1, 0, v)
    return z3.ZeroExt(64 - 8 * abi, low) if abi < 8 else low


# --------------------------------------------------------------------------- executor

# Solver budgets are counted in z3 resource units ("rlimit"), not seconds, so the same function explores
# the same paths, and gets the same verdict, on a fast or a busy machine. (With a 2 s timeout, load turned
# answers into "unknown", both sides of a branch were kept, and loop proofs could blow up.) Measured on the
# x86-64 prover tests (about 5M units per CPU second on an M1): the hardest
# feasibility check used ~110k units, the hardest jump-table enumeration ~108k. Counts are reproducible for a
# fixed z3 build in a fresh process; other z3 versions can need several times more or less.
# The wall-clock limit is only a far-off backstop for a solver that stops counting; when it fires the answer
# depends on load, and equiv reports it as such.
FEASIBLE_RLIMIT = 2_000_000
# All branch-pruning checks of one executor run together (~40 CPU s on an M1). Past it the run stops asking
# and keeps both sides of every branch, as an unknown answer does: loop-heavy functions (zlib longest_match:
# 317 of 325 checks used up their 2M) then fail fast, and the same way every time, instead of grinding on.
FEASIBLE_TOTAL_RLIMIT = 200_000_000
ENUM_RLIMIT = 10_000_000
BACKSTOP_MS = 30 * 60_000


def budget(s: z3.Solver, rlimit: int, backstop_ms: int | None = None) -> z3.Solver:
    """Give solver s a work budget of `rlimit` units per check (z3 counts it from the start of each check)
    and the wall-clock backstop. z3 takes both as unsigned 32-bit numbers."""
    s.set("rlimit", max(1, min(int(checkbudget.rlimit(rlimit)), 2**32 - 1)))
    s.set("timeout", max(1, min(int(backstop_ms or BACKSTOP_MS), 2**32 - 1)))
    return s


def _work(s: z3.Solver) -> int:
    """z3's resource counter (shared by every solver of the context): the difference around a check is the
    work that check did."""
    try:
        return int(s.statistics().get_key_value("rlimit count"))
    except (z3.Z3Exception, KeyError):
        return 0


def hit_backstop(s: z3.Solver, seconds: float, backstop_ms: int | None = None) -> bool:
    """Whether s's last `unknown`, after a check that took `seconds`, came from the wall clock (not
    reproducible) rather than its work budget. z3 says `timeout` for the wall clock, but `canceled` both for
    it and, sometimes, for a used-up budget: then only a check that ran about as long as the backstop counts."""
    try:
        why = s.reason_unknown()
    except z3.Z3Exception:
        return False
    return why == "timeout" or (why == "canceled" and seconds * 1000 >= 0.95 * (backstop_ms or BACKSTOP_MS))

# The largest live frame a callee may see (F2): every byte of it is compared at the call.
MAX_VISIBLE_FRAME = 4096


# Most new subterms Executor._carries_sp walks for one question before answering "too big to tell" (yes).
CARRY_WALK_LIMIT = 2_000_000


def _may_carry_sp(e: z3.ExprRef, sp0: z3.ExprRef, limit: int = 20000, picks=None) -> bool:
    """Whether the value e may be computed from the entry stack pointer: sp0 occurs in it, through the
    conditions of if-then-elses too (a cmov or setcc per bit of a stack address rebuilds it; red team 2 X1),
    except conditions that only pick which byte a load reads: picks(c) (Executor._picks_only), or without it
    equalities of values none of which is laundered. Reads of memory at entry or after a call (array selects)
    give what the memory holds: by assumption A6 (equiv.assumptions) no pointer into this function's frame;
    but a read at a laundered address, computed from sp0 other than as sp0 plus an offset, gives a value
    computed from it (a table lookup, X1). True if e is too big to tell. (Executor._carries_sp is the same
    walk, exact for terms of any size.)"""

    def launders(idx):
        return _may_carry_sp(idx, sp0, limit, picks) and all(
            _may_carry_sp(simplify(idx - b), sp0, limit, picks) for b in _realigned(sp0))

    def picks_only(c):
        ops = _equality_operands(c, sp0.size())
        return ops is not None and not any(launders(a) for a in ops)

    picks = picks or picks_only
    seen, todo = set(), [e]
    while todo:
        x = todo.pop()
        xid = x.get_id()
        if xid in seen:
            continue
        seen.add(xid)
        if len(seen) > limit:
            return True
        if x.eq(sp0):
            return True
        if z3.is_select(x):
            # Executor._launders: a read at an address computed from sp0 other than sp0 plus an offset
            if launders(x.arg(1)):
                return True
            continue
        if z3.is_app_of(x, z3.Z3_OP_ITE) and picks(x.arg(0)):
            todo.extend((x.arg(1), x.arg(2)))
            continue
        todo.extend(x.children())
    return False


def _equality_operands(c: z3.BoolRef, width: int) -> list | None:
    """The operands of c if it is built (and, or, not) from equalities of `width`-bit values only, else None."""
    out, todo = [], [c]
    while todo:
        x = todo.pop()
        if z3.is_true(x) or z3.is_false(x):
            continue
        if z3.is_and(x) or z3.is_or(x) or z3.is_not(x):
            todo.extend(x.children())
            continue
        if z3.is_eq(x) and x.num_args() == 2 and z3.is_bv(x.arg(0)) and x.arg(0).size() == width:
            out.extend((x.arg(0), x.arg(1)))
            continue
        return None
    return out


class ACKeys:
    """Keys equal for terms that differ only in the order of the arguments of and/or (z3's simplify orders them
    by term id, which depends on what was built before), for one check (Inputs.ac_keys). Each term gets a small
    number once: its operator (with its parameters: which bits an extract takes, how far an extension goes),
    and its arguments' numbers, sorted under and/or. A term's number is remembered, the term kept alive so its
    id is not reused, so a condition over a large shared address costs only its new parts. (The fresh pilot's
    st_scan_dir: the keys were nested tuples rebuilt for every load and hashed as trees, minutes for one load
    of an address shared many times over: 40 s for five keys on an address built in 18 rounds.)"""

    def __init__(self):
        self.nodes: dict[int, tuple[z3.ExprRef, int]] = {}     # term id -> (term, its number)
        self.numbers: dict[tuple, int] = {}                    # (operator, parameters, argument numbers) -> number

    def key(self, e: z3.ExprRef) -> int:
        hit = self.nodes.get(e.get_id())
        if hit is not None:
            return hit[1]
        todo = [e]
        while todo:
            x = todo[-1]
            xid = x.get_id()
            if xid in self.nodes:
                todo.pop()
                continue
            if x.num_args() == 0:
                sig: tuple = ("leaf", xid)
            else:
                kids = x.children()
                missing = [k for k in kids if k.get_id() not in self.nodes]
                if missing:
                    todo.extend(missing)
                    continue
                nums = [self.nodes[k.get_id()][1] for k in kids]
                if z3.is_and(x) or z3.is_or(x):
                    nums.sort()
                d = x.decl()
                sig = (d.kind(), d.name(), tuple(str(p) for p in d.params()), *nums)
            todo.pop()
            self.nodes[xid] = (x, self.numbers.setdefault(sig, len(self.numbers)))
        return self.nodes[e.get_id()][1]


def _realigned(sp0: z3.BitVecRef) -> tuple:
    """The entry stack pointer and the stack pointer realigned down from it (a frame aligned for vectors or a
    page): the bases a read of the stack is at, plus an offset."""
    return (sp0, sp0 & -16, sp0 & -32, sp0 & -64, sp0 & -4096)


def _leaf_ids(e: z3.ExprRef, limit: int = 20000) -> frozenset | None:
    """Ids of the constants and arrays e's value is built from: an array read adds its array and its
    address's leaves, an if-then-else its condition's leaves too (red team 2 X1, V1b: a pointer a callee handed
    back, re-encoded through a table or a cmov per bit, is still built from it). None if e is too big to
    tell."""
    seen, todo, out = set(), [e], set()
    while todo:
        x = todo.pop()
        xid = x.get_id()
        if xid in seen:
            continue
        seen.add(xid)
        if len(seen) > limit:
            return None
        if z3.is_select(x):
            out.add(x.arg(0).get_id())
            todo.append(x.arg(1))       # a table read at an address built from a leaf (red team 2 X1, V1b)
            continue
        if x.num_args() == 0:
            out.add(xid)
            continue
        todo.extend(x.children())
    return frozenset(out)




def _frame_reads(e: z3.ExprRef, arrays: set[int], limit: int = 20000) -> set[int] | None:
    """Offsets x with Select(A, x) in e for a constant x and A one of `arrays` (callee frame outputs); None
    if e is too big to look through."""
    out: set[int] = set()
    seen: set[int] = set()
    todo = [e]
    while todo:
        t = todo.pop()
        i = t.get_id()
        if i in seen:
            continue
        seen.add(i)
        if len(seen) > limit:
            return None
        if z3.is_select(t) and t.arg(0).get_id() in arrays and z3.is_bv_value(t.arg(1)):
            c = t.arg(1).as_long()
            out.add(c - 2**64 if c >= 2**63 else c)
            continue
        todo.extend(t.children())
    return out


def _enum_check(s: z3.Solver):
    """Solver check for jump-table enumeration (a seam for tests that inject `unknown`)."""
    return s.check()


_RESULT_NAME = re.compile(r"(?:call|self)(\d+)_ret(_hi)?")    # Inputs.call_result / call_result_hi


class Executor:
    # How far below inputs.sp0 the code is entered (borrow_ni.check of a target reached by a call: its caller's
    # frame lies between). 0 for a function proven on its own.
    entry_depth = 0
    # Whether a call handed the entry stack pointer plus a constant c >= 0 (an address among this function's
    # stack arguments) is compared with the whole frame visible to the callee (_frame_pointers). borrow_ni's runs
    # refuse it instead: there, what lies above the entry stack pointer is what the jumper left.
    frame_seen_from_above = True
    _frame_from_above = False
    _stored_given: frozenset = frozenset()
    # Most entries of one instruction a path that fixes its trip count is followed to past the loop bound
    # (_goto; 0: cut at the bound as any other), and whether a path of this run was (equiv.check runs the bound
    # again without it when this run ends too big: following such loops never costs a verdict the cut gave).
    concrete_trips = CONCRETE_TRIPS
    extended = False
    # Code borrow_ni's check entered by a call `called_depth` bytes below sp0 (None: not entered by a call): a jump
    # from it to code that never returns passes that on (review-call-noreturn N2's finding 4: at depth 0 it was lost).
    called_depth: int | None = None
    # The original function in equiv.check: running on past the end of its code (no jump, no return: the last
    # instruction falls through, or a conditional branch there is not taken) goes to the next address as a jump
    # there would, and is compared as one (_leave: a tail call, the target checked as any jump's; G19-L1, a
    # function that runs on into the next one). Off elsewhere (the recompiled code, borrow_ni's target runs):
    # running off the end there stays refused.
    falls_out = False

    def __init__(self, program: Program, inputs: Inputs, tag: str,
                 callee_sigs: dict[int, Signature] | None = None,
                 max_paths: int = 256, max_steps: int = 20000,
                 assume: list[z3.BoolRef] | None = None, loop_bound: int = 0, ret_two_regs: bool = False,
                 site_sigs: dict[int, Signature] | None = None,
                 call_refusal: "Callable[[int], str | None] | None" = None, ends=None,
                 self_sig: Signature | None = None, self_target: int | None = None, self_mode: str = "call",
                 placement=None, apple: bool = False,
                 frame_temps: "Callable[[int], bool] | None" = None):
        """frame_temps: assumption A19 is on; a direct call target -> whether its code is seen to reach below a
        pointer it is given (belowptr.py), after which nothing is left out on that path. None: A19 is off.

        apple: the code runs on Apple arm64, where x18 is reserved (a write to it is refused).

        placement: placement.Placement when this is the recompiled code whose own sections are placed
        (assumption A16): its constants and direct addresses that are addresses in its own sections are read as
        placed there (drdoom's address plus the section's variable).

        self_sig, self_target, self_mode: a call to this code's own entry (equiv.py, assumption A15).
        "call": an ordinary call event, to self_target (the ORIGINAL's entry, in both versions) with signature
        self_sig; what equiv must then check is recorded (self_calls, writes_above, abi_breaks). "inline": the
        call is executed like a jump, and the matching return comes back here (bounded by loop_bound).
        Without self_sig a self-call is a call like any other.

        ends: noreturn.PathEnds for the original binary. With it, a path ends at a call that never returns
        (PathResult kind "noreturn"). Without it, every call returns.

        loop_bound K: each path may enter an instruction at most K+1 times. A path that would go past
        that is cut (its condition goes to `cuts`, and the proof leaves those inputs out). K = 0 means
        loop-free only: the first back edge raises LoopFound.

        ret_two_regs: also record the second return register at exit (9-16 byte return values). Off by
        default: in loops that register can hold a large expression nobody compares.

        site_sigs: {address of a call-through-pointer instruction in this code: the Signature of the pointer's
        type} (Part B item 2): such a call's arguments are read by it, unless the target is a known callee."""
        self.ret_two_regs = ret_two_regs
        self.p = program
        self.loop_bound = loop_bound
        self.cuts: list[list[z3.BoolRef]] = []
        self.looped = False             # some path entered an instruction twice
        self._solver: z3.Solver | None = None
        self.backstop = False           # a check hit the wall-clock backstop (equiv reports it)
        self.feasible_units = 0         # z3 work spent on feasibility checks in this run
        self.feasible_checks = 0
        self.feasible_capped = False    # FEASIBLE_TOTAL_RLIMIT ran out: later pruning checks were skipped
        self.assume = assume or []
        self.arch = program.arch
        self.inputs = inputs
        self.tag = tag
        self.regs = inputs.regs
        self._entry_readable = readable_at_entry(self.arch, self.regs)
        self.apple = apple
        self._writable = writable_registers(self.arch, self.regs, apple)
        # Apple: the register bytes of x18 ([lo, hi)), whose reads are refused too (_step; review S2).
        self._reserved = [(self.regs[n].offset, self.regs[n].offset + self.regs[n].size)
                          for n in _APPLE_RESERVED.get(self.arch.name, ()) if n in self.regs] if apple else []
        self._write_ok: set[tuple[int, int]] = set()       # (offset, size) already checked against _writable
        # Bytes a call clobbers besides those Executor._call writes: {offset: (value name, byte index, size)}.
        self._lazy_clobbered: dict[int, tuple[str, int, int]] = {}
        for n in _CALL_CLOBBERED.get(self.arch.name, ()):
            r = self.regs[n]
            self._lazy_clobbered.update({r.offset + i: (n, i, r.size) for i in range(r.size)})
        if self.arch.name == "aarch64":     # SVE (AAPCS64): the bytes of z0-z31 above q0-q31, z8-z15 included
            for i in range(32):
                z, q = self.regs[f"z{i}"], self.regs[f"q{i}"]
                n = z.size - q.size
                self._lazy_clobbered.update({z.offset + q.size + j: (f"z{i}_hi", j, n) for j in range(n)})
        self.callee_sigs = callee_sigs or {}
        self.self_sig, self.self_mode = self_sig, self_mode
        self.self_target = program.base if self_target is None else self_target
        if self_sig is not None and self_mode == "call":
            self.callee_sigs = {**self.callee_sigs, self.self_target: self_sig}
        self.self_calls = 0             # self-calls modelled as call events
        self.called: set[int] = set()   # constant targets of the other calls (equiv: a self-call it missed)
        # Calls whose target is not a constant but is read from read-only data (a const table of function
        # pointers at a computed index): (path condition, guard, target) for equiv to ask whether the target can
        # be either version's entry (may_call; review-sysreg3-rest S1). See _read_only_target.
        self.pointer_calls: list[tuple[tuple, z3.BoolRef, z3.BitVecRef]] = []
        self.writes_above = False       # a store through the stack pointer at or above its entry value
        self.abi_breaks: list[tuple[list, z3.BoolRef]] = []   # (path condition, "doesn't return as called")
        self.site_sigs = site_sigs or {}
        # A direct call target -> why the prover can't model a call to it (None: it can): a function that
        # returns twice (setjmp), a callee that breaks the calling convention (verify.Pair.call_refusal).
        self.call_refusal = call_refusal
        self.frame_temps = frame_temps
        self.ends = ends
        self.noreturn_targets: set[int] = set()     # the never-returning callees some path ended at
        self.max_paths = max_paths
        self.max_steps = max_steps
        self._undefined = 0             # undefined values made so far (sleigh_fixes.UNDEFINED)
        self.float_ops = 0              # floating-point P-code ops executed (equiv picks its solver by it)
        self.placement = placement
        self._moved: Program | None = None      # the code in placement's third link
        self._out_shift: tuple | None = None    # (output varnode, section) of the op being stepped
        if placement is not None and placement.text is not None:
            if placement.moved_program is None:     # one per proof: lifting contexts are slow to make
                t = placement.layout.sections[placement.text]
                placement.moved_program = Program(program.arch, placement.layout.moved_code, program.base + t.delta)
            self._moved = placement.moved_program

    # ---- varnode access
    def _space(self, vn) -> str:
        return vn.space.name

    def read(self, st: State, vn, shift: int | None = None) -> z3.BitVecRef:
        """shift: the own section (placement) the varnode's constant or direct address lies in."""
        space = self._space(vn)
        if shift is not None and space == "ram":
            return st.mem.load(z3.BitVecVal(vn.offset, 64) + self.placement.shifted(shift, 64), vn.size)
        if shift is not None and space == "const":
            return z3.BitVecVal(vn.offset, vn.size * 8) + self.placement.shifted(shift, vn.size * 8)
        if space == "const":
            return z3.BitVecVal(vn.offset, vn.size * 8)
        if space == "register":
            parts = [st.regs[o] if o in st.regs else self._unset_byte(st, o)
                     for o in range(vn.offset, vn.offset + vn.size)]
            return join_bytes(parts)
        if space == "unique":
            parts = []
            for o in range(vn.offset, vn.offset + vn.size):
                if o not in st.uniq:
                    raise Unsupported(f"read of undefined temporary unique[{vn.offset:x}]")
                parts.append(st.uniq[o])
            return join_bytes(parts)
        if space == "ram":
            return st.mem.load(z3.BitVecVal(vn.offset, 64), vn.size)
        raise Unsupported(f"varnode in space {space}")

    def _unset_byte(self, st: State, o: int) -> z3.BitVecRef:
        """A register byte this path hasn't written since entry, or since the last call clobbered it."""
        hit = self._lazy_clobbered.get(o) if st.lazy_clobber is not None else None
        if hit is None:
            return self._entry_byte(o)
        name, i, size = hit
        v = z3.BitVec(f"{self.tag}_clobber{st.lazy_clobber}_{name}", 8 * size)
        b = st.regs[o] = z3.Extract(8 * i + 7, 8 * i, v)
        return b

    def _entry_byte(self, o: int) -> z3.BitVecRef:
        if o not in self._entry_readable:
            names = sorted((r.size, n) for n, r in self.regs.items() if r.offset <= o < r.offset + r.size)
            what = names[0][1] if names else f"register byte {o:#x}"
            raise Unsupported(f"reads {what}, a system register the prover does not model (a counter, an id or "
                              "a status register: one value shared by both versions would hide a difference)")
        return self.inputs.reg_byte(o)

    def write(self, st: State, vn, value: z3.BitVecRef) -> None:
        value = simplify(value)
        assert value.size() == vn.size * 8, (value.size(), vn.size)
        space = self._space(vn)
        if space == "register":
            if (vn.offset, vn.size) not in self._write_ok:
                bad = system_write(self.regs, self._writable, vn.offset, vn.size)
                if bad is not None and self.apple and any(
                        self.regs[n].offset <= vn.offset < self.regs[n].offset + self.regs[n].size
                        for n in _APPLE_RESERVED.get(self.arch.name, ())):
                    # "a system register": pipeline.machine_refusal then keeps random testing (whose emulator
                    # keeps x18) from standing in for the proof.
                    raise Unsupported(f"writes {bad}, the platform register Apple reserves, as good as a system "
                                      "register: the kernel zeroes it at any moment, so a value kept there can be "
                                      "lost")
                if bad is not None:
                    raise Unsupported(f"writes {bad}, a system register the prover does not model")
                self._write_ok.add((vn.offset, vn.size))
            target = st.regs
        elif space == "unique":
            target = st.uniq
        elif space == "ram":            # a store to a fixed address (e.g. x86 RIP-relative)
            addr = z3.BitVecVal(vn.offset, 64)
            if self._out_shift is not None and vn is self._out_shift[0]:
                addr = simplify(addr + self.placement.shifted(self._out_shift[1], 64))
            self._readonly_store(st, addr, vn.size)
            st.mem = st.mem.store(addr, value, vn.size)
            return
        else:
            raise Unsupported(f"write to space {space}")
        # Bytes are kept as raw extracts of the whole value: simplifying each byte on its own lets z3 push
        # the extract into arithmetic (x+1 -> extract(x)+1), and the reassembled value then no longer
        # simplifies back to x+1, which makes addresses opaque to the solver.
        for i in range(vn.size):
            target[vn.offset + i] = z3.Extract(8 * i + 7, 8 * i, value) if vn.size > 1 else value

    def reg(self, st: State, name: str) -> z3.BitVecRef:
        return self.read(st, self.regs[name])

    def set_reg(self, st: State, name: str, value: z3.BitVecRef) -> None:
        self.write(st, self.regs[name], value)

    # ---- driver
    def run(self) -> list[PathResult]:
        self._extra_exits: list[PathResult] = []
        self._carry_cache: dict[int, tuple[z3.ExprRef, bool]] = {}
        self._launder_cache: dict[int, tuple[z3.ExprRef, bool]] = {}
        self._pick_cache: dict[int, tuple[z3.ExprRef, bool]] = {}
        self.a6_conds: dict[int, z3.BoolRef] = {}      # the A6 conditions put on paths (_assume_outside_frame)
        self.a6b_used = False                          # an A6b condition was put on a path (_assume_outside_frame)
        self._leaf_cache: dict[int, tuple[z3.ExprRef, frozenset | None]] = {}
        self._saved_ids: set[int] | None = None
        self._q_bases: set[int] | None = None
        self._signed = False            # some path signed the return address (_return_address_auth)
        self._signed_bytes: dict[int, tuple] = {}
        self._sp_base = self.inputs.sp0.get_id()
        entry = self.p.base
        st0 = State({}, {}, Memory(self.inputs), entry, 0, [], [], [entry], {entry: 1})
        work = [st0]
        done: list[PathResult] = []
        steps = 0
        clock = checkbudget.current()
        while work:
            st = work.pop()
            while True:
                if st.cut:
                    self.cuts.append(list(st.cond))
                    if len(done) + len(self.cuts) > self.max_paths:
                        raise self._too_big(f"more than {self.max_paths} paths")
                    break
                steps += 1
                if steps > self.max_steps:
                    raise self._too_big("step limit reached")
                if not steps & 63 and clock.expired():
                    raise OutOfTime(clock.text())
                insn = self.p.insn(st.addr)
                if st.idx == 0 and self.arch.name == "aarch64":
                    self._return_address_auth(st, insn)
                if st.idx >= len(insn.ops):           # fall through to the next instruction
                    nxt = insn.addr + insn.length
                    if self.falls_out and not self.p.contains(nxt):
                        done.append(self._leave(st, z3.BitVecVal(nxt, 64)))
                        if len(done) > self.max_paths:
                            raise self._too_big(f"more than {self.max_paths} paths")
                        break
                    self._goto(st, nxt)
                    continue
                if st.idx == 0 and self.arch.name == "aarch64":
                    self._note_saturating(st, insn)
                op = insn.ops[st.idx]
                if self._signed:
                    self._pac_escape(st, insn, op)
                try:
                    outcome = self.step(st, insn, op)
                except z3.Z3Exception as e:
                    # The budget's interrupt reached a solver push or call between checks (z3 raises "canceled"
                    # there instead of answering unknown): out of time, as at the step count above.
                    if clock.expired():
                        raise OutOfTime(clock.text()) from e
                    raise
                if outcome is None:
                    st.idx += 1
                    continue
                kind, payload = outcome
                if kind == "fork":
                    work.extend(payload)
                    break
                if kind == "exit":
                    done.append(payload)
                    if len(done) > self.max_paths:
                        raise self._too_big(f"more than {self.max_paths} paths")
                    break
                if kind == "goto":
                    continue
        done.extend(self._extra_exits)
        if len(done) > self.max_paths:
            raise self._too_big(f"more than {self.max_paths} paths")
        return done

    def _return_address_auth(self, st: State, insn: Insn) -> None:
        """arm64 pac-ret: sign, authenticate (retaa/retab before their return) or strip x30 (_PAC_SIGN)."""
        m = self.p.mnem(insn.addr)
        sign, auth = _PAC_SIGN.get(m), _PAC_AUTH.get(m)
        if m == "xpaclri" or sign or auth:
            x30 = simplify(self.reg(st, "x30"))
        if m == "xpaclri":
            if _pac_term(x30):
                self.set_reg(st, "x30", x30.arg(0))
            elif not (x30.eq(self.inputs.named["x30"]) or (z3.is_bv_value(x30) and x30.as_long() < 1 << 48)):
                # On PAC hardware xpaclri clears the bits above the address size of whatever x30 holds; it is a
                # no-op only on a canonical address (sysreg2-review C).
                raise Unsupported(f"xpaclri at {insn.addr:#x}: {_PAC_NO} (x30 is neither a signed return "
                                  "address nor one known to be canonical)")
            return
        if not (sign or auth):
            return
        key, by_sp = sign or auth
        c = sp_offset(self.reg(st, self.arch.sp), self.inputs.sp0) if by_sp else 0
        if c is None:
            raise Unsupported(f"{m} at {insn.addr:#x}: {_PAC_NO} (a stack pointer that isn't a constant offset "
                              "from its entry value)")
        fn = _PAC_FN[key, by_sp]
        if sign:
            # The entry return address, or one a bl wrote: canonical, as authentication needs (it fails on
            # another value, a signed one included).
            if not (x30.eq(self.inputs.named["x30"]) or (z3.is_bv_value(x30) and x30.as_long() < 1 << 48)):
                raise Unsupported(f"{m} at {insn.addr:#x}: {_PAC_NO} (x30 is not a return address)")
            self._signed = True
            self.set_reg(st, "x30", fn(x30, z3.BitVecVal(c, 64)))
            return
        if not (_pac_term(x30) and x30.decl().eq(fn) and z3.is_true(simplify(x30.arg(1) == c))):
            raise Unsupported(f"{m} at {insn.addr:#x}: {_PAC_NO} (x30 is not the return address signed with "
                              f"key {key.upper()} and {'this stack pointer' if by_sp else 'modifier 0'})")
        self.set_reg(st, "x30", x30.arg(0))

    def _holds_signed(self, st: State, vn) -> bool:
        """Some byte of the register or temporary vn is part of a signed return address."""
        space = self._space(vn)
        if space not in ("register", "unique"):
            return False
        src = st.regs if space == "register" else st.uniq
        for o in range(vn.offset, vn.offset + vn.size):
            b = src.get(o)
            if b is None:
                continue
            hit = self._signed_bytes.get(id(b))
            if hit is None:
                todo, seen, found = [b], set(), False
                while todo and not found:                   # through extracts, concats and ifs only
                    t = todo.pop()
                    if t.get_id() in seen:
                        continue
                    seen.add(t.get_id())
                    if len(seen) > _SIGNED_WALK:
                        found = True        # gave up: maybe signed (sysreg2-review E), so the use is refused
                        break
                    found = _pac_term(t)
                    if z3.is_app_of(t, z3.Z3_OP_EXTRACT) or z3.is_app_of(t, z3.Z3_OP_CONCAT):
                        todo.extend(t.children())
                    elif z3.is_app_of(t, z3.Z3_OP_ITE):
                        todo.extend(t.children()[1:])
                hit = self._signed_bytes[id(b)] = (b, found)
            if hit[1]:
                return True
        return False

    def _pac_escape(self, st: State, insn: Insn, op) -> None:
        """Refuse a signed return address used before it is authenticated: in anything but a move, a load or a
        store to this function's own frame, or in the registers a call or a return hands over."""
        o, ins = op.opcode, op.inputs
        what = None
        if o == OP.COPY:
            return
        if o == OP.LOAD:
            what = "used as an address" if self._holds_signed(st, ins[1]) else None
        elif o == OP.STORE:
            if self._holds_signed(st, ins[1]):
                what = "used as an address"
            elif self._holds_signed(st, ins[2]):
                off = sp_offset(self._addr64(self.read(st, ins[1])), self.inputs.sp0)
                what = None if off is not None and off + ins[2].size <= 0 else "stored outside the stack frame"
        elif o in (OP.CALL, OP.CALLIND, OP.RETURN) or (
                o == OP.BRANCH and self._space(ins[0]) == "ram" and not self.p.contains(ins[0].offset)):
            names = [*self.arch.arg_regs, *self.arch.vector_arg_regs, "x30"]     # a jump out: a tail call
            bad = [n for n in names if self._holds_signed(st, self.regs[n])]
            if any(self._holds_signed(st, v) for v in ins):
                bad.append("the target")
            what = f"in {', '.join(bad)} at a {'return' if o == OP.RETURN else 'call'}" if bad else None
        elif any(self._holds_signed(st, v) for v in ins):
            what = "computed with or compared"
        if what:
            raise Unsupported(f"{self.p.disasm(insn.addr)} at {insn.addr:#x}: {_PAC_NO} (a signed return "
                              f"address is {what} before it is authenticated)")

    def _note_saturating(self, st: State, insn: Insn) -> None:
        """arm64 instructions that sleigh_fixes rebuilds as plain P-code but that set FPSR.QC when they saturate
        (sqneg, sqabs, suqadd, usqadd): recorded as a FloatOp on the registers the instruction reads, as the
        saturating user ops are (QC_USEROPS), so the flags rule (A13, "fpflags") sees them."""
        m = self.p.mnem(insn.addr)
        if m not in sleigh_fixes._A64_SAT_UNARY:
            return
        seen, written, terms = set(), [], []
        for op in insn.ops:
            for v in op.inputs:
                if self._space(v) == "register" and (v.offset, v.size) not in seen and not any(
                        lo <= v.offset and v.offset + v.size <= hi for lo, hi in written):
                    seen.add((v.offset, v.size))
                    terms.append(self.read(st, v))
            if op.output is not None and self._space(op.output) == "register":
                written.append((op.output.offset, op.output.offset + op.output.size))
        st.fops = st.fops | {FloatOp(m, "QC", 0, terms)}

    def _too_big(self, what: str) -> Unsupported:
        if self.feasible_capped:
            what += (f" (branch pruning stopped after its work budget of {FEASIBLE_TOTAL_RLIMIT:,} z3 units, "
                     f"{self.feasible_checks} checks)")
        return Unsupported(what)

    def _goto(self, st: State, addr: int) -> None:
        n = st.visited.get(addr, 0)
        if n:
            self.looped = True
            if not self.loop_bound:
                raise LoopFound(f"back edge to {addr:#x}")
            # Past the bound, a path that made no symbolic decision since it last entered `addr` goes on (up to
            # CONCRETE_TRIPS entries): its trip count is already fixed (a constant, or one its path condition
            # pins), so following it adds steps, not paths, and covers inputs the cut would leave out (coverage
            # gap G3: init_block's loops of 143, 15 and 10 trips). Not at the entry: an unrolled self-call.
            if n > self.loop_bound:
                if not (addr != self.p.base and n < self.concrete_trips and st.fork_at.get(addr) == st.forks):
                    st.cut = True
                    return
                self.extended = True
        st.addr, st.idx = addr, 0
        st.uniq = {}
        st.visited[addr] = n + 1
        st.fork_at[addr] = st.forks
        st.trace.append(addr)

    # ---- one P-code op
    def step(self, st: State, insn: Insn, op):
        if self._moved is not None:
            shifts = self.placement.shifts(insn, self._moved.insn(insn.addr + (self._moved.base - self.p.base)).ops)
            if any(shifts):
                sh = shifts[next(i for i, x in enumerate(insn.ops) if x is op)]
                if sh:
                    saved = self._out_shift
                    self._out_shift = (op.output, sh[-1]) if -1 in sh else None
                    try:
                        return self._step(st, insn, op, lambda i: self.read(st, op.inputs[i], sh.get(i)))
                    finally:
                        self._out_shift = saved
        return self._step(st, insn, op, None)

    def _step(self, st: State, insn: Insn, op, r):
        """step(), with `r(i)` reading input i (placed operands shifted: step)."""
        o = op.opcode
        ins = op.inputs
        out = op.output
        if self._reserved and any(v.space.name == "register" and v.offset < hi and lo < v.offset + v.size
                                  for v in ins for lo, hi in self._reserved):
            # Not one value through the run: the kernel may zero it between any two instructions, so an input
            # shared by both versions would hide a difference ("a system register": pipeline.machine_refusal then
            # keeps random testing, whose emulator keeps x18, from standing in for the proof).
            raise ReservedRead("reads x18, the platform register Apple reserves, as good as a system register: the "
                              "kernel zeroes it at any moment, so it holds no value the code can rely on")
        if r is None:
            r = lambda i: self.read(st, ins[i])  # noqa: E731

        if o == OP.COPY:
            self.write(st, out, r(0))
        elif o == OP.LOAD:
            addr = self._addr64(r(1))
            st.accesses.append((addr, out.size))
            self._assume_outside_frame(st, addr, out.size)
            self.write(st, out, st.mem.load(addr, out.size))
        elif o == OP.STORE:
            addr = self._addr64(r(1))
            st.accesses.append((addr, ins[2].size))
            self._assume_outside_frame(st, addr, ins[2].size)
            self._readonly_store(st, addr, ins[2].size)
            self._note_store_above(st, addr, ins[2].size)
            st.mem = st.mem.store(addr, r(2), ins[2].size)
        elif o in _BINOPS:
            a, b = r(0), r(1)
            if o in (OP.INT_DIV, OP.INT_SDIV) and self.arch.name == "x86_64":
                self._division_fault(st, insn, o, a, b)
            self.write(st, out, _BINOPS[o](a, b))
        elif o in _CMPOPS:
            self.write(st, out, _bool(_CMPOPS[o](r(0), r(1))))
        elif o == OP.INT_ZEXT:
            self.write(st, out, z3.ZeroExt(out.size * 8 - ins[0].size * 8, r(0)))
        elif o == OP.INT_SEXT:
            self.write(st, out, z3.SignExt(out.size * 8 - ins[0].size * 8, r(0)))
        elif o == OP.INT_2COMP:
            self.write(st, out, -r(0))
        elif o == OP.INT_NEGATE:
            self.write(st, out, ~r(0))
        elif o in (OP.INT_LEFT, OP.INT_RIGHT, OP.INT_SRIGHT):
            self.write(st, out, _shift(o, r(0), r(1)))
        elif o == OP.INT_CARRY:
            a, b = r(0), r(1)
            n = a.size()
            self.write(st, out, _bool(z3.Extract(n, n, z3.ZeroExt(1, a) + z3.ZeroExt(1, b)) == 1))
        elif o == OP.INT_SCARRY:
            a, b = r(0), r(1)
            s = a + b
            self.write(st, out, _bool(z3.And(_sign(a) == _sign(b), _sign(s) != _sign(a))))
        elif o == OP.INT_SBORROW:
            a, b = r(0), r(1)
            s = a - b
            self.write(st, out, _bool(z3.And(_sign(a) != _sign(b), _sign(s) != _sign(a))))
        elif o == OP.BOOL_NEGATE:
            self.write(st, out, _bool(r(0) == 0))
        elif o == OP.BOOL_AND:
            self.write(st, out, _bool(z3.And(r(0) != 0, r(1) != 0)))
        elif o == OP.BOOL_OR:
            self.write(st, out, _bool(z3.Or(r(0) != 0, r(1) != 0)))
        elif o == OP.BOOL_XOR:
            self.write(st, out, _bool(z3.Xor(r(0) != 0, r(1) != 0)))
        elif o == OP.SUBPIECE:
            v = r(0)
            shift = ins[1].offset * 8
            width = out.size * 8
            if shift + width > v.size():
                v = z3.ZeroExt(shift + width - v.size(), v)
            self.write(st, out, z3.Extract(shift + width - 1, shift, v))
        elif o == OP.PIECE:
            self.write(st, out, z3.Concat(r(0), r(1)))
        elif o == OP.POPCOUNT:
            v = r(0)
            bits = [z3.ZeroExt(out.size * 8 - 1, z3.Extract(i, i, v)) for i in range(v.size())]
            self.write(st, out, z3.Sum(bits) if len(bits) > 1 else bits[0])
        elif o == OP.LZCOUNT:
            v = r(0)
            n = v.size()
            expr = z3.BitVecVal(n, out.size * 8)
            for i in range(n):          # highest set bit wins: build from bit 0 upwards
                expr = z3.If(z3.Extract(i, i, v) == 1, z3.BitVecVal(n - 1 - i, out.size * 8), expr)
            self.write(st, out, expr)
        elif o == OP.BRANCH:
            return self._branch(st, insn, op, ins[0])
        elif o == OP.CBRANCH:
            return self._cbranch(st, insn, op)
        elif o == OP.BRANCHIND:
            return self._indirect(st, insn, r(0), tail=True)
        elif o == OP.RETURN:
            if st.returns:
                return self._return_inlined(st, self._addr64(r(0)))
            return ("exit", self._exit(st, "return", ret_target=r(0)))
        elif o == OP.CALL:
            if self._space(ins[0]) != "ram":
                raise Unsupported("CALL to a non-ram target")
            if self._inlines(z3.BitVecVal(ins[0].offset, 64)):
                return self._enter(st, insn)
            return self._call(st, z3.BitVecVal(ins[0].offset, 64))
        elif o == OP.CALLIND:
            target = self._addr64(r(0))
            if self._inlines(target):
                return self._enter(st, insn)
            return self._call(st, target, self.site_sigs.get(insn.addr))
        elif o == OP.CALLOTHER:
            name = ins[0].getUserDefinedOpName() if hasattr(ins[0], "getUserDefinedOpName") else "?"
            if name == sleigh_fixes.UNDEFINED and out is not None:
                # A result the CPU leaves undefined (sleigh_fixes): fresh for every execution, and separate in
                # each version, so nothing proven can depend on it.
                self._undefined += 1
                self.write(st, out, z3.BitVec(f"{self.tag}_undefined{self._undefined}_{insn.addr:x}", out.size * 8))
                return None
            if name == floatsem.FMA and out is not None and len(ins) == 4:
                self.float_ops += 1
                st.fops = st.fops | {FloatOp(self.p.mnem(insn.addr), name, out.size, [r(1), r(2), r(3)])}
                try:
                    v = floatsem.fma(self.arch.name, r(1), r(2), r(3), out.size)
                except floatsem.FloatUnsupported as e:
                    raise Unsupported(f"floating point at {insn.addr:#x} ({self.p.disasm(insn.addr)}): {e}") from e
                self.write(st, out, v)
                self._zero_vector_upper(st, out)
                return None
            impl = USEROPS.get(name)
            if impl is None or out is None:
                raise Unsupported(f"CALLOTHER {name} at {insn.addr:#x} ({self.p.disasm(insn.addr)})")
            args = [r(i) for i in range(1, len(ins))]
            if name in QC_USEROPS:
                # Saturating: sets FPSR.QC when it saturates (sticky, readable like the exception flags).
                st.fops = st.fops | {FloatOp(self.p.mnem(insn.addr), name, out.size, args)}
            self.write(st, out, impl(out.size, *args))
            self._zero_vector_upper(st, out)
        elif o in floatsem.FLOAT_OPS and out is not None:
            self.float_ops += 1
            if o not in _NO_FLAGS:
                st.fops = st.fops | {FloatOp(self.p.mnem(insn.addr), o.name, out.size,
                                             [r(i) for i in range(len(ins))])}
            try:
                v = floatsem.op(self.arch.name, o, [r(i) for i in range(len(ins))], out.size,
                                lambda n: self._undefined_value(insn, n))
            except floatsem.FloatUnsupported as e:
                raise Unsupported(f"floating point at {insn.addr:#x} ({self.p.disasm(insn.addr)}): {e}") from e
            self.write(st, out, v)
        elif o.name.startswith("FLOAT_"):
            raise Unsupported(f"floating point ({o.name}) at {insn.addr:#x}")
        else:
            raise Unsupported(f"P-code op {o.name} at {insn.addr:#x}")
        return None

    def _undefined_value(self, insn: Insn, nbits: int) -> z3.BitVecRef:
        """A value the CPU leaves undefined: fresh for every execution and separate in each version."""
        self._undefined += 1
        return z3.BitVec(f"{self.tag}_undefined{self._undefined}_{insn.addr:x}", nbits)

    def _division_fault(self, st: State, insn: Insn, o, a: z3.BitVecRef, b: z3.BitVecRef) -> None:
        """x86 DIV/IDIV divide a double-width value and trap (#DE) on a zero divisor or a quotient that
        doesn't fit the half-width destination; Z3's division never traps. Fork a "fault" exit for the
        inputs that trap; this path continues for the rest. (Ghidra lifts only DIV/IDIV with INT_DIV/SDIV
        in 64-bit code.)"""
        n = a.size() // 2
        if o == OP.INT_DIV:
            q = z3.UDiv(a, b)
            overflow = z3.Extract(a.size() - 1, n, q) != 0
        else:
            q = a / b
            overflow = z3.SignExt(n, z3.Extract(n - 1, 0, q)) != q
        cond = simplify(z3.Or(b == 0, overflow))
        if z3.is_false(cond):
            return
        fault = st.fork()
        fault.cond.append(cond)
        self._extra_exits.append(self._exit(fault, "fault", None))
        st.cond.append(z3.Not(cond))

    def _zero_vector_upper(self, st: State, out) -> None:
        """arm64: a write to a B/H/S/D vector register zeroes the rest of the 128-bit Q register. SLEIGH
        lifts the 64-bit and scalar forms of the user ops as `d0 = NEON_...(...)`, which writes only the
        low bytes (review R9)."""
        if self.arch.name != "aarch64" or self._space(out) != "register" or out.size >= 16:
            return
        if self._q_bases is None:
            self._q_bases = {self.regs[f"q{i}"].offset for i in range(32) if f"q{i}" in self.regs}
        if out.offset in self._q_bases:
            for i in range(out.offset + out.size, out.offset + 16):
                st.regs[i] = z3.BitVecVal(0, 8)

    def _addr64(self, v: z3.BitVecRef) -> z3.BitVecRef:
        return v if v.size() == 64 else z3.ZeroExt(64 - v.size(), v)

    # ---- control flow
    def _branch(self, st: State, insn: Insn, op, target_vn):
        if self._space(target_vn) == "const":                  # P-code relative jump inside the instruction
            # A signed offset in the constant's own width: pypcode gives 4-byte constants, so a jump back
            # by 6 ops is 0xfffffffa (x86 bsf/bsr/tzcnt/pext/pdep loop this way).
            bits = target_vn.size * 8
            rel = target_vn.offset & ((1 << bits) - 1)
            if rel >= 1 << (bits - 1):
                rel -= 1 << bits
            st.idx += rel
            if st.idx < 0:
                raise Unsupported("negative P-code relative branch")
            return ("goto", None)
        addr = target_vn.offset
        if self.p.contains(addr):
            self._goto(st, addr)
            return ("goto", None)
        return ("exit", self._leave(st, z3.BitVecVal(addr, 64)))

    def _cbranch(self, st: State, insn: Insn, op):
        cond = simplify(self.read(st, op.inputs[1]) != 0)
        if z3.is_true(cond):
            return self._branch(st, insn, op, op.inputs[0])
        if z3.is_false(cond):
            return None
        if self._skips_rest_of_insn(insn, op, st.idx):
            return self._merge_conditional_tail(st, insn, cond)
        if self.looped and self.loop_bound:
            # Inside loops, unrolling multiplies paths that can't happen (e.g. a vector loop entered for
            # n < 4): drop a side the path condition rules out. Unknown keeps both sides.
            if not self._feasible(st, cond, optional=True):
                return None
            if not self._feasible(st, z3.Not(cond), optional=True):
                return self._branch(st, insn, op, op.inputs[0])
        taken = st.fork()
        taken.cond.append(cond)
        st.cond.append(z3.Not(cond))
        st.idx += 1
        res = self._branch(taken, insn, op, op.inputs[0])
        if res[0] == "exit":
            self._extra_exits.append(res[1])
            return ("fork", [st])
        return ("fork", [taken, st])

    # Ops that may run in a conditionally skipped instruction tail and still be merged with If: no control
    # flow, no stores (memory is not merged), no calls.
    _MERGE_BLOCKERS = frozenset({OP.BRANCH, OP.CBRANCH, OP.BRANCHIND, OP.CALL, OP.CALLIND, OP.RETURN,
                                 OP.STORE, OP.CALLOTHER})

    def _skips_rest_of_insn(self, insn: Insn, op, idx: int) -> bool:
        """A CBRANCH to the next instruction that only skips register writes later in the same instruction
        (x86 CMOVcc is lifted this way). Forking there would double the paths at every cmov."""
        target = op.inputs[0]
        if self._space(target) != "ram" or target.offset != insn.addr + insn.length:
            return False
        tail = insn.ops[idx + 1:]
        return bool(tail) and all(t.opcode not in self._MERGE_BLOCKERS and
                                  (t.output is None or self._space(t.output) in ("register", "unique"))
                                  for t in tail)

    def _merge_conditional_tail(self, st: State, insn: Insn, taken: z3.BoolRef):
        """Run the rest of the instruction, then keep each register it wrote as If(taken, old, new)."""
        written = []
        for t in insn.ops[st.idx + 1:]:
            if t.output is not None and self._space(t.output) == "register" and \
                    (t.output.offset, t.output.size) not in [(w.offset, w.size) for w in written]:
                written.append(t.output)
        old = [self.read(st, vn) for vn in written]
        for t in insn.ops[st.idx + 1:]:
            if self._signed:
                self._pac_escape(st, insn, t)
            if self.step(st, insn, t) is not None:          # excluded by _skips_rest_of_insn
                raise Unsupported(f"control flow in a conditional instruction tail at {insn.addr:#x}")
        new = [self.read(st, vn) for vn in written]
        for vn, a, b in zip(written, old, new):
            self.write(st, vn, z3.If(taken, a, b))
        st.idx = len(insn.ops) - 1                          # the caller's +1 falls through to the next insn
        return None

    def _path_solver(self) -> z3.Solver:
        if self._solver is None:
            self._solver = budget(z3.Solver(), FEASIBLE_RLIMIT)
            self._solver.add(*self.assume)
            self._facts_added = 0
        facts = self.inputs.facts
        if len(facts) > self._facts_added:      # read-only bytes stated since (Inputs.note_read)
            self._solver.add(*facts[self._facts_added:])
            self._facts_added = len(facts)
        return self._solver

    def _path_check(self, s: z3.Solver):
        """s.check() on the path solver, counted against this run's feasibility work (FEASIBLE_TOTAL_RLIMIT)."""
        r0, t0 = _work(s), time.monotonic()
        r = s.check()
        self.feasible_units += _work(s) - r0
        self.feasible_checks += 1
        if r == z3.unknown and hit_backstop(s, time.monotonic() - t0):
            self.backstop = True        # unknown is handled soundly, but this run's outcome depends on load
        return r

    def _feasible(self, st: State, extra: z3.BoolRef, optional: bool = False) -> bool:
        """Can this path continue with `extra`? (unknown: yes.) An optional check (branch pruning, where
        "yes" only keeps a path) is skipped, answering yes, once this run's checks have used up
        FEASIBLE_TOTAL_RLIMIT; the others (where "yes" refuses the proof) are always asked."""
        if optional and self.feasible_units >= FEASIBLE_TOTAL_RLIMIT:
            self.feasible_capped = True
            return True
        if checkbudget.current().expired():
            # This run's solver was given its work budget before the budget ran out, and z3 neither counts nor
            # stops for the time it takes to take in a large path condition.
            raise OutOfTime(checkbudget.current().text())
        s = self._path_solver()
        s.push()
        s.add(*st.cond, extra)
        r = self._path_check(s)
        s.pop()
        return r != z3.unsat

    def _indirect(self, st: State, insn: Insn, target: z3.BitVecRef, tail: bool):
        target = simplify(self._addr64(target))
        if self._moved is not None:
            return self._indirect_placed(st, insn, target)
        if z3.is_bv_value(target):
            addr = target.as_long()
            if self.p.contains(addr):
                self._goto(st, addr)
                return ("goto", None)
            return ("exit", self._leave(st, target))
        if self._through_pointer(st, target):
            return ("exit", self._leave(st, target))
        # Jump table: enumerate the feasible targets under the path condition.
        s = budget(z3.Solver(), ENUM_RLIMIT)
        s.add(*st.cond)
        s.add(self._assumptions_for_enum())
        targets = []
        while len(targets) < 512:
            t0 = time.monotonic()
            res = _enum_check(s)
            secs = time.monotonic() - t0
            if res == z3.unsat:
                break
            if res != z3.sat:
                # Stopping here would drop the remaining targets, and the inputs reaching them, from the
                # proof: the paths would no longer cover every input.
                why = ("the wall-clock backstop fired: depends on machine load, not reproducible"
                       if hit_backstop(s, secs) else f"{res}, work budget {ENUM_RLIMIT:,} units")
                raise Unsupported(f"jump-table targets at {insn.addr:#x}: the solver gave up ({why})")
            v = s.model().eval(target, model_completion=True).as_long()
            targets.append(v)
            s.add(target != v)
        if len(targets) >= 512:
            raise Unsupported("unbounded indirect jump")
        forks = []
        for v in targets:
            f = st.fork()
            f.cond.append(target == v)
            if self.p.contains(v):
                self._goto(f, v)
                forks.append(f)
            else:
                self._extra_exits.append(self._leave(f, z3.BitVecVal(v, 64)))
        return ("fork", forks)

    def _indirect_placed(self, st: State, insn: Insn, target: z3.BitVecRef):
        """An indirect jump in code whose own sections are placed (A16). A target built from the code's placed
        address (an own jump table's entry, `entry + own_text_shift`) is enumerated as an offset from it: every
        target is that offset plus the code's distance, so this covers them all, and each must be in the
        function. A target not built from it (a pointer, the original's table, a number) is enumerated as
        before (review finding 12), but may not be in the C's code at drdoom's layout: that is the C's own
        code only where drdoom links it."""
        pl = self.placement
        sec = pl.layout.sections[pl.text]
        if pl.text in pl.own_vars(target):
            rel = simplify(target - pl.vars[pl.text])
            forks = []
            for v in self._enumerate(st, insn, rel):
                if not self.p.contains(v):
                    raise Unsupported(f"indirect jump at {insn.addr:#x} to an address computed from the C's own code "
                                      "that is not in the function")
                f = st.fork()
                f.cond.append(rel == v)
                self._goto(f, v)                # an offset of drdoom's layout of the placed code
                forks.append(f)
            return ("fork", forks)

        def elsewhere(v: int) -> None:
            if sec.addr <= v < sec.addr + sec.size:
                raise Unsupported(f"indirect jump at {insn.addr:#x} to {v:#x}, which is the C's own code only where "
                                  "drdoom links it (an address not computed from the code's own address)")

        if z3.is_bv_value(target):
            elsewhere(target.as_long())
            return ("exit", self._leave(st, target))
        if self._through_pointer(st, target):
            return ("exit", self._leave(st, target))
        for v in (values := self._enumerate(st, insn, target)):
            elsewhere(v)
        forks = []
        for v in values:
            f = st.fork()
            f.cond.append(target == v)
            self._extra_exits.append(self._leave(f, z3.BitVecVal(v, 64)))
        return ("fork", forks)

    def _through_pointer(self, st: State, target: z3.BitVecRef) -> bool:
        """Whether an indirect jump to `target` (not a constant) is a tail call through a function pointer the
        caller handed over: the target is, as it stands, an argument register's entry value or bytes of memory
        read at an address made of constants plus at most one such pointer (a field of a struct passed in, a
        global's field, one read through another: `s->ops->f`). Then it is a jump out of the function (A15's
        assumption for calls through a pointer not known at proof time: it lands in neither version's code),
        compared as a tail call. Not a target read from read-only data (a jump table, enumerated), nor one
        with any arithmetic on the value itself, a selection (if-then-else), an index (`tbl[i]`), the stack
        pointer, the return address or another register: those can be the function's own code (a jump table,
        a computed goto's label, a return) and are enumerated as before (R2: cJSON_free's
        `jmp *global_hooks.deallocate` was refused as an unbounded indirect jump)."""
        if st.returns or self._read_only_target(target, st=st) is not None:
            return False
        inp = self.inputs
        args = {inp.named[n].get_id() for n in self.arch.arg_regs if n in inp.named}
        mems = {inp.mem0_raw.get_id()} | {m.get_id() for m in inp._call_mems.values()}

        def addr_ok(a: z3.ExprRef) -> bool:
            terms = a.children() if z3.is_app_of(a, z3.Z3_OP_BADD) else [a]
            ptrs = [x for x in terms if not z3.is_bv_value(x)]
            return len(ptrs) <= 1 and all(value_ok(x) for x in ptrs)

        def value_ok(e: z3.ExprRef) -> bool:
            if z3.is_const(e) and not z3.is_bv_value(e):
                return e.get_id() in args
            if z3.is_select(e):
                return e.arg(0).get_id() in mems and addr_ok(e.arg(1))
            if z3.is_app_of(e, z3.Z3_OP_CONCAT) or z3.is_app_of(e, z3.Z3_OP_EXTRACT):
                return all(value_ok(c) for c in e.children())
            return False
        return value_ok(target)

    def _enumerate(self, st: State, insn: Insn, what: z3.BitVecRef) -> list[int]:
        """The values `what` can take on this path, for an indirect jump (at most 511)."""
        s = budget(z3.Solver(), ENUM_RLIMIT)
        s.add(*st.cond)
        s.add(self._assumptions_for_enum())
        seen: list[int] = []
        while len(seen) < 512:
            t0 = time.monotonic()
            res = _enum_check(s)
            secs = time.monotonic() - t0
            if res == z3.unsat:
                break
            if res != z3.sat:
                why = ("the wall-clock backstop fired: depends on machine load, not reproducible"
                       if hit_backstop(s, secs) else f"{res}, work budget {ENUM_RLIMIT:,} units")
                raise Unsupported(f"jump-table targets at {insn.addr:#x}: the solver gave up ({why})")
            v = s.model().eval(what, model_completion=True).as_long()
            seen.append(v)
            s.add(what != v)
        if len(seen) >= 512:
            raise Unsupported("unbounded indirect jump")
        return seen

    def _assumptions_for_enum(self):
        both = [*self.assume, *self.inputs.facts]
        return z3.And(*both) if both else z3.BoolVal(True)

    # ---- calls and exits

    def _call_args(self, st: State, target: z3.BitVecRef, site: Signature | None = None) -> list[z3.BitVecRef]:
        sig = self._callee_sig(simplify(target)) or site
        if self.apple and self.arch.name == "aarch64" and sig is not None and apple_stack_args_differ(self.arch, sig):
            # Apple arm64 packs named stack arguments at their natural size and alignment (an int at [sp], the
            # next at [sp+4]); args_by_signature reads 8-byte slots, which would compare the wrong bytes there
            # (red team residuals F3). Refused, as build.apple_abi_problem refuses such calls in the C. Stack
            # arguments that are all 8-byte integers sit in 8-byte slots under both layouts, so those stay.
            t = simplify(target)
            who = f"{t.as_long():#x}" if z3.is_bv_value(t) else "a function pointer"
            raise Unsupported(f"a call to {who} whose signature passes arguments on the stack, which Apple arm64 "
                              "packs at their natural size: the prover does not model that layout")
        base = self.reg(st, self.arch.sp) + (8 if self.arch.call_pushes_return else 0)
        return args_by_signature(self.arch, sig, [self.reg(st, n) for n in self.arch.arg_regs],
                                 lambda: z3.ZeroExt(56, self.reg(st, "AL")),
                                 lambda i, n: st.mem.load(base + 8 * i, n))

    def _callee_sig(self, t: z3.BitVecRef) -> Signature | None:
        return self.callee_sigs.get(t.as_long()) if z3.is_bv_value(t) else None

    def _reg_origins(self, st: State, sig: Signature | None) -> tuple[tuple[str, ...] | None, dict,
                                                                         tuple[str, ...] | None]:
        """CallEvent.reg_origin (None when the callee has a signature), .clobbered_by and .var_origin (None
        unless `sig` is variadic) for a call to a callee with signature `sig`."""
        out, by = [], {}
        for i, name in enumerate(self.arch.arg_regs):
            kind, who = self._origin(st, name)
            out.append(kind)
            if who is not None:
                by[i] = who
        return (tuple(out) if sig is None else None), by, (tuple(out) if sig is not None and sig.variadic else None)

    def _origin(self, st: State, name: str) -> tuple[str, tuple | None]:
        """(ENTRY / CLOBBER / CLOBBER2 / RESULT2 / SET, (call index, target, chain) of the call that left it) for
        register `name` (CallEvent.clobbered_by)."""
        vn = self.regs[name]
        if not any(o in st.regs for o in range(vn.offset, vn.offset + vn.size)):
            return ENTRY, None
        hit = st.clobbers.get(name)
        if hit is not None and hit[1] != SET and self.reg(st, name).get_id() == hit[0].get_id():
            return hit[1], (hit[2], hit[3], hit[4])
        return SET, None

    def _chain(self, st: State, name: str, k: int, direct: bool) -> tuple:
        """The chain (CallEvent.clobbered_by) register `name` will have after call k, if left untouched."""
        cur = self.reg(st, name)
        hit = st.clobbers.get(name)
        if hit is not None and hit[1] != SET and cur.get_id() == hit[0].get_id():
            return hit[4] + ((k, cur, direct),)
        return ((k, cur, direct),)

    def _stack_run(self, st: State, at: z3.BitVecRef, first: int) -> frozenset[int]:
        """CallEvent.stack_bytes: the byte offsets from `at` (the first stack-argument slot) this version stored
        to, at a constant offset from the same base, in the run of 8-byte slots from slot `first`: up to
        STACK_RUN_GAP empty slots in a row allowed (alignment padding, up to a 32-byte alignment), ending at
        this function's entry stack pointer (nothing above it is an argument). A run that reaches
        MAX_STACK_RUN slots is refused, rather than cut short with no label (review PARTB R4). Stores since
        entry, across calls: a slot stored for an earlier call only adds a comparison."""
        bid, boff = _split(simplify(at))
        top = sp_offset(at, self.inputs.sp0)
        end = first + MAX_STACK_RUN
        if top is not None and top < 0:
            end = min(end, max(first, -top // 8))
        lo, hi = 8 * first, 8 * end
        stored: set[int] = set()
        m = st.mem
        while m is not None:
            for _, _, (sbase, soff) in m.stores:
                d = (soff - boff) % 2**64
                if sbase == bid and lo <= d < hi:
                    stored.add(d)
            m = m.prev
        out: set[int] = set()
        empty = 0
        for slot in range(first, end):
            hit = {d for d in stored if 8 * slot <= d < 8 * slot + 8}
            if hit:
                out |= hit
                empty = 0
            else:
                empty += 1
                if empty > STACK_RUN_GAP:
                    break
        else:
            if end == first + MAX_STACK_RUN:
                raise Unsupported(f"a call may pass more than {MAX_STACK_RUN} undeclared stack-argument slots, "
                                  "which the prover does not compare")
        return frozenset(out)

    def _sret_ptr(self, st: State, sig: Signature | None) -> tuple:
        """(x8, declared sret, origin, clobbered_by entry) at a call to a callee with signature `sig` (None: no
        signature), arm64 only: any callee may return a struct through x8, whatever its declaration says. Also
        one whose recovered C was proven (Signature.trusted): that proof bounds what the recovered callee reads,
        not what the original one does, which may pass x8 on (review PARTB R2). (None, False, "", None) on
        x86-64."""
        reg = SRET_REG.get(self.arch.name)
        if reg is None:
            return None, False, "", None
        origin, by = self._origin(st, reg)
        return self.reg(st, reg), sig is not None and sig.sret, origin, by

    def _ends_here(self, t: z3.BitVecRef, jump: bool) -> bool:
        """Whether a call (or a jump out of the function) to `t` ends the path: the callee never returns, on
        the original's evidence. Refuses the targets for which neither "it returns" nor "it ends the path" can
        be trusted."""
        if self.ends is None or not z3.is_bv_value(t):
            return False
        addr = t.as_long()
        how = "jump" if jump else "call"
        if self.ends.split_part(addr):
            # Never a path's end: a split-off cold part is not a function. verify.Pair.call_refusal refuses the
            # call or jump (by its .cold name, or as an address inside a known function past its entry).
            return False
        twice = self.ends.returns_twice(addr)
        if twice:
            # A name on noreturn.RETURNS_TWICE, so a plain one; shown as names from the binary are, all the same.
            raise Unsupported(f"{how} to {self.ends.shown_name(twice, addr)}, which returns twice; the second "
                              "return is not modelled")
        d = self.ends.decision(addr)
        if d is None:
            return False
        if d.unwinds:
            raise Unsupported(f"{how} to {self.ends.describe(addr)}, which leaves by unwinding the stack through this "
                              "function; the unwind tables and saved registers it reads are not compared")
        if jump and not self.ends.function_at(addr):
            raise Unsupported(f"jump to {addr:#x}, which never returns but is not known to be a function's entry "
                              "(no symbol): it may be a cold part of this function, which reads more than a call "
                              "does")
        self.noreturn_targets.add(addr)
        return True

    def _leave(self, st: State, target: z3.BitVecRef) -> PathResult:
        """A jump out of the function: a tail call, or the end of the path at a callee that never returns."""
        t = simplify(target)
        if st.returns:
            # As _tailcall: the open activations' frames would still be live below this one.
            raise Unsupported("a jump out of the function inside a recursive call that is being unrolled")
        if self._signed:
            # Every jump out (b, a taken cbz/tbz/b.cond, br; _pac_escape sees only the plain b) hands the callee
            # what a call does, and x30 is where it returns to (merge4-redteam F3, sysreg2-review B).
            bad = [n for n in (*self.arch.arg_regs, *self.arch.vector_arg_regs, "x30")
                   if self._holds_signed(st, self.regs[n])]
            if bad:
                raise Unsupported(f"a jump out of the function to {t}: {_PAC_NO} (a signed return address is in "
                                  f"{', '.join(bad)} at a tail call before it is authenticated)")
        if self._ends_here(t, jump=True):
            return self._call(st, t, noreturn_tail=True)[1]
        return self._tailcall(st, target)

    @staticmethod
    def _flag_segments(st: State) -> tuple:
        """CallEvent.fops for a call now: the segments so far, this one closed (the next starts empty)."""
        st.fsegs = st.fsegs + (st.fops,)
        st.fops = frozenset()
        return st.fsegs

    def _vector_args(self, st: State, sig: Signature | None) -> dict:
        """CallEvent's vector-argument fields for a call to a callee with signature (or call-site type) `sig`."""
        regs = self.arch.vector_arg_regs
        if not regs:
            return {}
        origin, by = [], {}
        for i, name in enumerate(regs):
            kind, who = self._origin(st, name)
            origin.append(kind)
            if who is not None:
                by[i] = who
        return dict(vraw=tuple(self.reg(st, n) for n in regs), vorigin=tuple(origin), vby=by,
                    fdecl=tuple(sig.float_args) if sig is not None else (), fsig=sig is not None,
                    fvariadic=sig is not None and sig.variadic and self.arch.name == "x86_64")

    # ---- recursion (equiv.py assumption A15)

    def _is_self(self, target: z3.BitVecRef) -> bool:
        t = simplify(target)
        return self.self_sig is not None and z3.is_bv_value(t) and t.as_long() == self.p.base

    def _read_only_target(self, t: z3.BitVecRef, limit: int = 20000,
                          st: State | None = None) -> tuple[z3.BoolRef, z3.BitVecRef] | None:
        """For a call target `t` that is not a constant: (guard, value) when what `t` evaluates to is made only
        of constants, the C's own placement shifts (A16) and reads of read-only data at an address whose
        constant part lies in it (`tbl[i]` with tbl a const table; the index may come from anywhere), else None
        (a pointer passed in, or loaded from writable memory or through a pointer passed in: A15's assumption).
        guard: those reads are inside read-only data with known contents (Inputs.facts); value: `t` with each
        such read taken from initial memory, which holds that data. (After a call the model reads memory
        outside the stack from the callee's memory effect, which may differ from initial memory there; real
        read-only data is the same before and after the call, so the value is the real target where the guard
        holds.) The branch conditions of if-then-elses and the addresses of the reads are kept as they are.

        A byte the memory model reads from one of this function's own stack slots only where a pointer it did not
        compute from its stack pointer (an argument, a field loaded through one) happens to equal that slot's
        address (or the address of one of several slots holding the same byte) is a byte loaded from writable
        memory, the stack: like any pointer loaded from writable memory, the documented assumption takes it not
        to reach the function itself, so it is not followed (coverage gap G2: the recompiled deflateEnd's
        `strm->zfree(...)`, whose stack slots hold the return addresses of its calls, was refused as a possible
        self-call; that version gets no A6 facts, so the alias stays open there). Not when `st` says the pointer
        may hold a frame address a callee handed back (A7), nor for a value wider than a byte (a selection the
        code computes, not a memory byte)."""
        inp = self.inputs
        sp0 = inp.sp0

        def frame_alias(c: z3.ExprRef) -> bool:
            if z3.is_or(c) and c.num_args():
                # z3 merges the slots that hold the same byte: each of them an alias
                return all(frame_alias(d) for d in c.children())
            if not z3.is_eq(c) or c.num_args() != 2:
                return False
            x, y = c.arg(0), c.arg(1)
            if not (z3.is_bv(x) and z3.is_bv(y)):
                return False
            cx, cy = _may_carry_sp(x, sp0, picks=self._picks_only), _may_carry_sp(y, sp0, picks=self._picks_only)
            if cx == cy:
                return False
            ptr = y if cx else x
            return not (st is not None and self._may_hold_frame_address(st, ptr))
        ranges = [(a, a + len(d)) for a, d in inp.rodata if d]
        pl = self.placement
        shifts = set(pl.ids) if pl is not None else set()
        mems = {inp.mem0_raw.get_id()} | {m.get_id() for m in inp._call_mems.values()}
        memo: dict[int, tuple | None] = {}

        def in_ro(a: z3.BitVecRef) -> z3.BoolRef:
            return z3.Or(*[z3.And(z3.UGE(a, lo), z3.ULT(a, hi)) for lo, hi in ranges])

        def walk(e: z3.ExprRef):
            k = e.get_id()
            if k in memo:
                return memo[k]
            if len(memo) > limit:
                raise OverflowError
            if z3.is_bv_value(e) or z3.is_true(e) or z3.is_false(e):
                r = (z3.BoolVal(True), e)
            elif z3.is_const(e):
                r = (z3.BoolVal(True), e) if k in shifts else None
            elif z3.is_select(e):
                arr, a = e.arg(0), e.arg(1)
                _, off = _split(simplify(a))
                r = None
                if arr.get_id() in mems and any(lo <= off < hi for lo, hi in ranges):
                    inp.note_read(a)
                    r = (in_ro(a), z3.Select(inp.mem0_raw, a))
            elif z3.is_app_of(e, z3.Z3_OP_ITE):
                stack_byte = e.arg(1).size() == 8 and frame_alias(e.arg(0))
                x, y = (None if stack_byte else walk(e.arg(1))), walk(e.arg(2))
                if x is None and y is None:
                    r = None
                else:
                    gx, vx = x if x is not None else (z3.BoolVal(False), e.arg(1))
                    gy, vy = y if y is not None else (z3.BoolVal(False), e.arg(2))
                    r = (z3.If(e.arg(0), gx, gy), z3.If(e.arg(0), vx, vy))
            elif z3.is_app(e) and e.num_args():
                parts = [walk(c) for c in e.children()]
                r = None if any(p is None for p in parts) else \
                    (z3.And(*[g for g, _ in parts]), e.decl()(*[v for _, v in parts]))
            else:
                r = None
            memo[k] = r
            return r

        if not ranges and not shifts:
            return None
        try:
            r = walk(t)
        except OverflowError:
            # Too big to take apart: asked as it stands (initial memory unconstrained outside read-only data, so
            # a pointer loaded from anywhere may be refused: never a wrong proof).
            return z3.BoolVal(True), t
        return None if r is None else (simplify(r[0]), simplify(r[1]))

    def may_call(self, entries: list[z3.BitVecRef]) -> bool:
        """Whether a call recorded in pointer_calls may reach one of `entries` (unknown: yes)."""
        for cond, guard, t in self.pointer_calls:
            s = self._path_solver()
            s.push()
            s.add(*cond, guard, z3.Or(*[t == e for e in entries]))
            r = self._path_check(s)
            s.pop()
            if r != z3.unsat:
                return True
        return False

    def _inlines(self, target: z3.BitVecRef) -> bool:
        return self.self_mode == "inline" and self._is_self(target)

    def _enter(self, st: State, insn: Insn):
        """Execute a self-call: what the CPU does (the return address is already pushed, or in x30)."""
        c = sp_offset(self.reg(st, self.arch.sp), self.inputs.sp0)
        if c is None:
            raise Unsupported("recursive call with a stack pointer that isn't a constant offset from its entry")
        if c < -(self.inputs.stack_max - INLINE_MARGIN):
            # Refused, not cut: BOUNDED's wording promises every input within the loop bound.
            raise Unsupported("unrolled recursive calls would leave the stack window")
        st.returns = st.returns + (insn.addr + insn.length,)
        self._goto(st, self.p.base)
        return ("goto", None)

    def _return_inlined(self, st: State, target: z3.BitVecRef):
        """The return of an inlined activation: it must go back to its caller."""
        back = st.returns[-1]
        pl = self.placement
        # The return address the call left is the placed code's (the pushed or linked constant is placed).
        expect = (z3.BitVecVal(back, 64) + pl.vars[pl.text]) if self._moved is not None else back
        if self._feasible(st, target != expect):
            raise Unsupported("an unrolled recursive call may not return to its caller (its return address may be "
                              "overwritten, e.g. by a callee that can reach the frame)")
        st.returns = st.returns[:-1]
        self._goto(st, back)
        return ("goto", None)

    def _check_self_call(self, st: State, args: list[z3.BitVecRef]) -> None:
        """What a self-call must satisfy to be an instance of the claim being proven."""
        sig = self.self_sig
        if sig.variadic or sig.sret or sig.ret_bytes > 8 or len(sig.arg_bytes) > len(self.arch.arg_regs):
            raise Unsupported("recursive call of a function that is variadic, returns a struct or more than 8 "
                              "bytes, or takes arguments on the stack")
        if any(n > 8 for n in sig.arg_bytes):
            raise Unsupported("recursive call of a function with an argument wider than 8 bytes")
        if self.arch.name == "x86_64" and self._feasible(st, self.reg(st, "DF") != 0):
            # The claim is for entry states with DF clear (A5), so the nested call's must be one too.
            raise Unsupported("recursive call with the direction flag possibly set")
        if sig.has_float:
            # The self-call model (A15) was written for integer arguments and results; the floats rules (A14)
            # at a self-call are not checked against it.
            raise Unsupported("recursive call of a function with a floating-point parameter or result")
        if st.frame_visible:
            raise Unsupported("recursive call after a callee that could reach this function's stack frame")
        c = sp_offset(self.reg(st, self.arch.sp), self.inputs.sp0)
        if c is None or c > 0 or c % self.arch.stack_align:
            # The claim is for an ABI-aligned entry stack pointer (A2), so the callee's must be one too.
            raise Unsupported("recursive call with a stack pointer that isn't an ABI-aligned constant offset "
                              "from its entry")
        for v in args:
            if self._carries_sp(v) and (sp_offset(v, self.inputs.sp0) is not None
                                        or self._may_point_into_frame(st, v)):
                raise Unsupported("recursive call passed a pointer into this function's own stack frame")

    def _note_store_above(self, st: State, addr: z3.BitVecRef, n: int) -> None:
        """A store through the stack pointer at or above its entry value writes the caller's frame. After a
        self-call the model keeps the caller's frame, so a function that does this can't use the rule."""
        if self.self_sig is None or self.self_mode != "call" or self.writes_above or not self._carries_sp(addr):
            return
        c = sp_offset(addr, self.inputs.sp0)
        if c is not None:
            self.writes_above = c + n > 0
        else:
            self.writes_above = self._feasible(st, z3.Not(self.inputs.in_stack_window(addr + (n - 1))))

    def _note_abi_break(self, st: State, kind: str, regs: dict, target) -> None:
        """When this exit doesn't leave the callee-saved registers, the stack pointer and the return address as
        it found them, or (x86-64) leaves DF set (equiv asks whether that can happen; the self-call model
        assumes it can't)."""
        sp0, sp, named = self.inputs.sp0, self.arch.sp, self.inputs.named
        bad = [regs[n] != named[n] for n in self.arch.callee_saved if n != sp]
        # arm64 d8-d15 (the low 8 bytes of q8-q15) too: after a self-call the model keeps them, as for any callee.
        bad += [regs[n] != z3.Extract(63, 0, self.inputs.vectors["q" + n[1:]])
                for n in self.arch.vector_callee_saved]
        if self.arch.name == "x86_64":
            # The ABI requires DF clear at a return and a tail call; the self-call model keeps DF across the call.
            bad.append(self.reg(st, "DF") != 0)
        pushed = self.arch.pointer_bytes if self.arch.call_pushes_return and kind == "return" else 0
        bad.append(regs[sp] != sp0 + pushed)
        if self.arch.link_reg:
            link = self.arch.link_reg
            bad.append((target if kind == "return" else self.reg(st, link)) != named[link])
        elif kind == "return":
            bad.append(target != Memory(self.inputs).load(sp0, self.arch.pointer_bytes))
        cond = simplify(z3.Or(*bad))
        if not z3.is_false(cond):
            self.abi_breaks.append((list(st.cond), cond))

    def _call(self, st: State, target: z3.BitVecRef, site: Signature | None = None,
              noreturn_tail: bool = False) -> tuple | None:
        """A call event and what the callee does to this function's state. For a callee that never returns,
        only the event: -> ("exit", the path's result). noreturn_tail: a jump (not a call) to such a callee."""
        k = len(st.events)
        t = simplify(target)
        myself = self._is_self(t)
        if myself:
            t = target = z3.BitVecVal(self.self_target, 64)     # both versions: "a call of the original"
        elif z3.is_bv_value(t):
            self.called.add(t.as_long())
        else:
            ro = self._read_only_target(t, st=st)
            if ro is not None:
                self.pointer_calls.append((tuple(st.cond), *ro))
        noreturn = noreturn_tail or self._ends_here(t, jump=False)
        csig = self._callee_sig(t)
        # A call-site type is for a call through a pointer: not when the callee has a signature of its own, nor
        # when the target is a known constant (an indirect instruction to a fixed address, such as a call through
        # an address table, is no call through the C's function pointer; coverage gap G16).
        site = site if csig is None and not z3.is_bv_value(t) else None
        args = self._call_args(st, target, site)
        origin, clobbered_by, var_origin = self._reg_origins(st, csig or site)
        x8, x8_declared, x8_origin, x8_by = self._sret_ptr(st, csig or site)
        vec = self._vector_args(st, csig or site)
        # A jump frees this function's frame, so it is checked as a tail call is, with the same leftovers.
        off = sp_offset(self.reg(st, self.arch.sp), self.inputs.sp0)
        if noreturn_tail and off != -self.entry_depth:
            # equiv compares no stack pointer at such an exit (A12), and the target check takes what is at and
            # above it for the caller's memory: a jump with this function's frame still allocated hands the
            # target that frame where its return address and stack arguments belong (review-stack-fix S2).
            # (entry_depth: code the target check entered by a call, whose own entry is below sp0.)
            raise Unsupported(f"jump to {t.as_long():#x}, which never returns, with this function's stack frame still "
                              "allocated (the stack pointer is not its entry value): the target would read that "
                              "frame as its return address and stack arguments, which are not compared")
        # A call to code that never returns, in the binary: as at such a jump, equiv compares no callee-saved
        # register and no return address there (A12), so the target is checked as a jump target is, entered
        # `depth` bytes below this function's entry stack pointer (its frame, and on x86-64 the return address
        # the call pushes, are leftovers too: borrow_ni.check's depth; the other version makes the call at
        # another stack pointer, which the check's second run gets: review-call-noreturn N2). A function's own
        # call is not checked so (A15). Red team residuals F1.
        depth = None
        if noreturn_tail:
            depth = self.called_depth
        elif noreturn and z3.is_bv_value(t) and not myself:
            depth = UNKNOWN_DEPTH if off is None else -off     # (x86-64: the CALL op has pushed already)
        # At a jump to code that never returns equiv compares no callee-saved register and no return address
        # (A12), which the target inherits from its jumper as they are: leftovers too (red team cert-3 T6).
        junk = (self._tail_junk(csig or site, origin, vec, x8_origin) + noreturn_jump_leftovers(self.arch)
                if noreturn_tail or depth is not None else ())
        self._check_call(st, t, k, args, tail=noreturn_tail, site=site, junk=junk, depth=depth)
        if myself:
            self._check_self_call(st, args)
            self.self_calls += 1
        if myself:
            x8, x8_origin, x8_by = None, "", None   # not an argument of this function (equiv checks that)
        sp_call = self.reg(st, self.arch.sp)
        at = sp_call + (self.arch.pointer_bytes if self.arch.call_pushes_return else 0)
        raw = tuple(self.reg(st, n) for n in self.arch.arg_regs)
        al = z3.ZeroExt(56, self.reg(st, "AL")) if self.arch.name == "x86_64" else None
        stack_bytes, stack_last, stack_full = None, "", False
        dsig = csig or site
        if (csig is None or csig.variadic or not csig.trusted) and not (csig is not None and csig.no_stack_reads):
            # No signature, a call-site one, a variadic callee, or a signature its own proof doesn't bound (a
            # prototype from Ghidra or from unproven C may miss a stack parameter: review H3), unless the callee's
            # machine code never reads where stack arguments are (Signature.no_stack_reads).
            nregs = len(self.arch.arg_regs)
            first = max(0, len(dsig.arg_bytes) - nregs) if dsig is not None else 0
            stack_bytes = self._stack_run(st, at, first)
            stack_last = self._origin(st, self.arch.arg_regs[-1])[0]
            # Whether the signature makes the callee take stack arguments by itself. A plain one only when it
            # declares some (the pipeline's strict pass widens every untrusted callee to all the registers).
            fixed = csig is not None and not csig.variadic
            stack_full = dsig is not None and (len(dsig.arg_bytes) > nregs if fixed else len(dsig.arg_bytes) >= nregs)
        # A self-call reads only its declared arguments (equiv checks that), so it can't reach this frame
        # through another register or a frame slot; _check_self_call refused the arguments that could.
        # A callee that saw the frame may have left any frame address (the return address slot or a saved
        # register's included) wherever a later callee can read it, in its own out-parameter or a global, not
        # only where this function stored it: so every later call may hand one back, and no A7 fact holds for
        # it (review of 51bf276: put(&loc, d, &out); get(&out), 100 vs 101 on hardware, PROVEN here and on main).
        self._frame_from_above = st.frame_visible and self.frame_seen_from_above and not myself
        self._stored_given = frozenset()
        ptrs = {} if myself else self._frame_pointers(st, k, args, x8)
        frame = None
        stored = (not myself and not ptrs and not st.frame_visible
                  and (self._frame_from_above or self._frame_address_stored(st, k, sp_call)))
        if ptrs or st.frame_visible or stored:
            frame = self._visible_frame(st, k, sp_call, ptrs)
            if not st.frame_visible:
                ids = self._saved_ids
                st.entry_regs_at = {x: (b.arg(0).get_id(), b.params()[1] // 8)
                                    for x, b in zip(range(frame[0], 0), frame[1])
                                    if z3.is_app_of(b, z3.Z3_OP_EXTRACT) and b.arg(0).get_id() in ids}
            st.frame_visible = True
        ft = None
        if self.frame_temps is not None and frame is not None and not myself:
            if z3.is_bv_value(t) and self.frame_temps(t.as_long()):
                st.ft_off = True
            if not st.ft_off and self._hidden_frame_address(st):
                st.ft_off = True
            if not st.ft_off and not st.pac_saved:
                ft = self._frame_floor(st, frame[0], ptrs, simplify(at), csig or site, stack_bytes)
                if ft is not None:
                    self.inputs.ft_floors.add(ft[0])
        st.events.append(CallEvent(simplify(target), args, st.mem, frame_ptrs=ptrs, frame=frame, ft=ft,
                                   frame_stored_only=stored, above=self._frame_from_above,
                                   stored_given=self._stored_given, reg_origin=origin,
                                   clobbered_by=clobbered_by,
                                   var_origin=var_origin, site=site, raw=raw, al=al, stack_at=simplify(at), sret_ptr=x8,
                                   sret_declared=x8_declared, sret_origin=x8_origin, stack_bytes=stack_bytes,
                                   stack_last=stack_last, stack_full=stack_full, sret_by=x8_by, sig=csig,
                                   fops=self._flag_segments(st), noreturn=noreturn, myself=myself,
                                   df=self.reg(st, "DF") if self.arch.name == "x86_64" else None, **vec))
        if noreturn:
            # The path ends here: nothing the callee would do to this function's state matters, and the bytes
            # after the call are never looked at.
            return ("exit", self._exit(st, "noreturn", None))
        if frame is None:
            # The ABI gives the callee its stack-argument slots, and it may overwrite them (review F2-3): the
            # declared ones get what the callee left. Undeclared slots keep their values (an assumption: compiled
            # code never reads its outgoing argument area back after a call).
            nregs = len(self.arch.arg_regs)
            dsig = csig or site
            nstack = max(0, len(dsig.arg_bytes) - nregs) if dsig is not None else 0
            # In a recursive function, no callee writes the return address this function returns through
            # (A15; x86-64). The calling-discipline check reads it back.
            kept = (self.arch.pointer_bytes
                    if self.self_sig is not None and self.self_mode == "call" and self.arch.call_pushes_return else 0)
            st.mem = st.mem.after_call(k, sp_call, self.tag, args_at=at, args_bytes=8 * nstack, kept=kept,
                                       myself=myself)
        else:
            st.mem = st.mem.after_call(k, sp_call, self.tag, frame[0], myself=myself, ft=ft)
            self._resign_slots(st, k)
        if frame is not None:
            # This callee could see the frame, so what it returns or leaves in memory may be an address in it.
            inp, me = self.inputs, myself
            st.tainted = st.tainted | {x.get_id() for x in (inp.call_mem(k, me), inp.frame_out(k, me),
                                                            inp.call_result(k, me), inp.call_result_hi(k, me))}
            st.tainted = st.tainted | {inp.call_fresult(k, i, me).get_id()
                                       for i, _ in self._float_results(csig or site)}
        sp = self.arch.sp
        if self.arch.call_pushes_return:          # the callee's `ret` pops what `call` pushed
            self.set_reg(st, sp, self.reg(st, sp) + 8)
        sig, rsig = csig, csig or site      # a call-site type doesn't narrow the result (not trusted)
        direct = z3.is_bv_value(t)
        tracked = set(self.arch.arg_regs) | {SRET_REG.get(self.arch.name)}
        chains = {name: self._chain(st, name, k, direct) for name in self.arch.caller_saved if name in tracked}
        chains[self.arch.ret_reg] = self._chain(st, self.arch.ret_reg, k, direct)
        for name in self.arch.vector_arg_regs:
            chains[name] = self._chain(st, name, k, direct)
        # Not the call-site type's: it would make the recovered code's vector result registers its own junk where
        # the original's (no signature) hold the shared result, a false difference at the next call (G16).
        fret = self._float_results(sig)
        if direct:
            # What a callee that returns nothing would leave in the result registers: their values before the
            # call, if it doesn't touch them (CallEvent.ret_pre). Not for a callee whose own proof shows it
            # returns a value (Signature.trusted).
            pre = []
            if not (sig is not None and sig.trusted and sig.ret_bytes > 0):
                if not (sig is not None and sig.sret and self.arch.name != "x86_64"):
                    pre.append((self.arch.ret_reg, chains[self.arch.ret_reg], self.inputs.call_result(k, myself)))
                if sig is not None and sig.ret_bytes > 8 and not sig.sret and self.arch.ret_reg2:
                    pre.append((self.arch.ret_reg2, chains[self.arch.ret_reg2],
                                self.inputs.call_result_hi(k, myself)))
            if not (sig is not None and sig.trusted):
                for i, _ in fret:
                    name = self.arch.vector_arg_regs[i]
                    pre.append((name, chains[name], self.inputs.call_fresult(k, i, myself)))
            st.events[-1].ret_pre = tuple(pre)
        for name in self.arch.caller_saved:
            vn = self.regs[name]
            v = z3.BitVec(f"{self.tag}_clobber{k}_{name}", vn.size * 8)
            # What the callee leaves, not a write by this code (Apple's x18 may change though code can't write it).
            st.regs.update({vn.offset + i: z3.Extract(8 * i + 7, 8 * i, v) for i in range(vn.size)})
            if name in self.arch.arg_regs or name == SRET_REG.get(self.arch.name):
                kind = CLOBBER
                if name == self.arch.ret_reg2:
                    # May hold the second half of the callee's result unless its signature says it has none.
                    # SET: a declared 16-byte result, modelled below (shared by both versions).
                    if sig is not None and sig.ret_bytes > 8 and not sig.sret:
                        kind = SET
                    elif rsig is None or (rsig.ret_bytes > 8 and not rsig.sret):
                        kind = RESULT2
                    else:
                        kind = CLOBBER2
                st.clobbers[name] = (v, kind, k, t, chains[name])
        for name in self.arch.flags:
            self.set_reg(st, name, z3.BitVec(f"{self.tag}_clobber{k}_{name}", 8))
        for name in self.arch.vector_caller_saved:
            vn = self.regs[name]
            self.set_reg(st, name, z3.BitVec(f"{self.tag}_clobber{k}_{name}", vn.size * 8))
        for name in self.arch.vector_callee_saved:
            # arm64: a callee keeps only the low 8 bytes of v8-v15 (d8-d15); the rest is its junk.
            vn = self.regs[name]
            q = self.regs["q" + name[1:]]
            self.write(st, RegRef(vn.offset + vn.size, q.size - vn.size),
                       z3.BitVec(f"{self.tag}_clobber{k}_{q_name(name)}_hi", 8 * (q.size - vn.size)))
        # _CALL_CLOBBERED: dropped here, made on first read (_unset_byte), as the same per-call values.
        for o in self._lazy_clobbered:
            st.regs.pop(o, None)
        st.lazy_clobber = k
        for name in self.arch.vector_arg_regs:
            st.clobbers[name] = (self.reg(st, name), CLOBBER, k, t, chains[name])
        for i, w in fret:
            # The callee's floating-point result: the low bytes of the register, shared by both versions (A4);
            # the rest stays this version's junk.
            name = self.arch.vector_arg_regs[i]
            cur = self.reg(st, name)
            res = z3.Extract(8 * w - 1, 0, self.inputs.call_fresult(k, i, myself))
            self.set_reg(st, name, z3.Concat(z3.Extract(cur.size() - 1, 8 * w, cur), res))
            st.clobbers[name] = (self.reg(st, name), FRESULT, k, t, chains[name])
        if sig is not None and sig.sret:
            # x86-64 hands the pointer back in RAX (a function of the compared RDI: shared); arm64 leaves x0
            # undefined (it keeps this version's clobber value). Nothing in the second result register.
            if self.arch.name == "x86_64":
                self.set_reg(st, self.arch.ret_reg, self.inputs.call_result(k, myself))
            return
        ret = self.inputs.call_result(k, myself)
        if myself and sig.ret_bytes == 0:       # a void self-call: whatever it leaves is this version's own
            ret = z3.BitVec(f"{self.tag}_call{k}_ret_junk", 64)
        if sig is not None and 0 < sig.ret_bytes < 8:
            ret = callee_result(ret, sig.ret_bytes, sig, z3.BitVec(f"{self.tag}_call{k}_ret_junk", 64), sig.ret_abi)
        self.set_reg(st, self.arch.ret_reg, ret)
        if sig is not None and sig.ret_bytes > 8 and self.arch.ret_reg2:
            hi, n = self.inputs.call_result_hi(k, myself), sig.ret_bytes - 8
            if n < 8:
                hi = callee_result(hi, n, sig, z3.BitVec(f"{self.tag}_call{k}_ret_hi_junk", 64))
            self.set_reg(st, self.arch.ret_reg2, hi)
        return None

    def _float_results(self, rsig: Signature | None) -> tuple[tuple[int, int], ...]:
        """(vector register index, bytes) of a callee's floating-point result: its signature's, or, for a
        callee with no signature, the low 8 bytes of every vector result register (XMM0-1 / v0-v3), as both
        integer result registers are its result then (A4, A14)."""
        if rsig is not None:
            return rsig.float_ret
        return tuple((i, 8) for i in range(len(self.arch.vector_ret_regs)))

    def _check_call(self, st: State, t: z3.BitVecRef, k: int, args: list[z3.BitVecRef],
                    tail: bool = False, site: Signature | None = None, junk: tuple = (),
                    depth: int | None = None) -> None:
        """Refuse calls the prover can't compare soundly (shared by calls, indirect calls and tail calls).

        - A direct call that call_refusal refuses (setjmp-like, or a callee breaking the convention; at a call or
          jump to code that never returns, `depth` not None, code that uses what its caller left: _call).
        - A callee with floating-point or vector values (SOUNDNESS-AUDIT F5).
        - At a tail call, a pointer into this function's own frame in any argument (registers at full
          width, stack slots): the frame is gone once the callee runs. (At other calls, _frame_pointers
          handles such arguments with the frame model.)
        - A pointer into this function's own frame stored to memory outside the frame (e.g. a global): the
          callee would reach the frame without being passed a pointer to it (review R3)."""
        if self.call_refusal is not None and z3.is_bv_value(t):
            if depth is not None:
                why = self.call_refusal(t.as_long(), tail, junk, depth)
            elif tail:
                why = self.call_refusal(t.as_long(), tail, junk) if junk else self.call_refusal(t.as_long(), tail)
            else:
                why = self.call_refusal(t.as_long())
            if why:
                raise Unsupported(f"call {k} to {t.as_long():#x}: {why}")
        callee = self.callee_sigs.get(t.as_long()) if z3.is_bv_value(t) else None
        if float_refused(callee):
            raise Unsupported(f"call to {t.as_long():#x} passes or returns floating-point or vector values the "
                              "prover does not model (vector types, long double, a float on the stack, or a "
                              "signature whose float parts are not known)")
        if callee is None and float_refused(site):
            raise Unsupported(f"call {k} through a function pointer passes or returns floating-point or vector "
                              "values (its type in the recovered C) the prover does not model")
        if tail and st.frame_visible:
            # An earlier callee could reach the frame and may have kept a pointer into it (or handed one back,
            # which may be among the arguments): the tail call frees the frame (review F2-4).
            raise Unsupported(f"tail call {k} after a callee that could reach this function's stack frame (it "
                              "may hold a pointer into the frame, which the tail call leaves dangling)")
        if tail:
            nregs = len(self.arch.arg_regs)
            vals = [self.reg(st, r) for r in self.arch.arg_regs] + list(args[nregs:])
            x8 = self._sret_ptr(st, callee or site)[0]
            if x8 is not None:
                vals.append(x8)             # reported as the last index
            chain = STATIC_CHAIN_REG.get(self.arch.name)
            if chain is not None:
                vals.append(self.reg(st, chain))
            for i, v in enumerate(vals):
                if self._may_point_into_frame(st, v):
                    raise Unsupported(f"tail call {k} passes argument {i}, a pointer into this function's own "
                                      "stack frame, which is gone once the callee runs")
        for sa, sv, _ in st.mem.stores:
            if not self._carries_sp(sv):
                continue
            if not self._carries_sp(sa) or self._feasible(st, z3.Not(self.inputs.in_stack_window(sa))):
                raise Unsupported(f"before call {k} a pointer into this function's own stack frame is stored "
                                  "to memory the callee can read (e.g. a global); the prover does not model "
                                  "what the callee does with it yet")

    def _frame_pointers(self, st: State, k: int, args: list[z3.BitVecRef],
                        x8: z3.BitVecRef | None = None) -> dict[int, int]:
        """{argument index: c} for the arguments of call k that are the entry stack pointer plus a constant c
        inside the stack window: pointers to this function's locals. Every argument register counts, at full
        width whatever the prototype says (a guessed or K&R prototype can hide one; review R8), then the
        stack-passed arguments. A value that may point into the frame at an offset that isn't a constant is
        not modelled: Unsupported."""
        nregs = len(self.arch.arg_regs)
        vals = list(enumerate([self.reg(st, r) for r in self.arch.arg_regs] + list(args[nregs:])))
        if x8 is not None:                  # arm64: the struct-return pointer (Part B item 4)
            vals.append((SRET_PTR, x8))
        chain = STATIC_CHAIN_REG.get(self.arch.name)
        if chain is not None:               # a frame address there may reach the callee (review H4)
            vals.append((STATIC_CHAIN, self.reg(st, chain)))
        out = {}
        for i, v in vals:
            if not self._carries_sp(v):
                if self.frame_seen_from_above and self._may_hold_frame_address(st, v):
                    # Built from what a callee that saw the frame handed back (p = id(&loc); ... p + d): not
                    # computed from the stack pointer, yet any frame address, the return address slot or a saved
                    # register's included. A7 must not rule out that this callee hands back what it was given
                    # (review of ba7f03b: 100 vs 101 on hardware, PROVEN here and on main).
                    self._frame_from_above = True
                continue
            c = self._frame_offset(st, v)
            if c is not None and -self.inputs.stack_max <= c < 0:
                out[i] = c
                continue
            if c is not None and c >= 0 and self.frame_seen_from_above:
                # At or above the entry stack pointer: this function's stack arguments (&j of a 7th+ parameter,
                # a field of a struct passed by value) or the return address. The callee may still decode the
                # frame from it (p - 64), so it sees the whole frame, compared byte by byte, as when a frame
                # address is stored where it can read it (review of 0958af1: refused, main proved these).
                self._frame_from_above = True
                continue
            if c is None and self._may_point_into_frame(st, v):
                raise Unsupported(f"call {k} passes argument {i}, a pointer into this function's own stack "
                                  "frame at an offset the prover can't pin down; the prover does not model "
                                  "that yet")
            # Anything else computed from the stack pointer is a frame address the callee may decode: p ^ 1<<63 or
            # p + 4 GiB (A19 review 2), p ^ 0x5555... or p + 64 just above the entry stack pointer (review of
            # 0458d67). Left out, the call was taken not to see the frame, and pairs returning 9 vs 10 or 7 vs 8
            # were PROVEN. Whether the value could land in the frame by itself doesn't matter: the callee can
            # undo the encoding.
            where = f"the stack pointer plus {c:#x}" if c is not None else "a value computed from the stack pointer"
            raise FrameEscape(f"call {k} passes argument {i}, {where}, not a plain address in this function's stack "
                              "frame (a frame address in another form?); the prover does not model that")
        for n in self.arch.vector_arg_regs:
            v = self.reg(st, n)
            for j in range(0, v.size(), 64):
                part = simplify(z3.Extract(min(j + 63, v.size() - 1), j, v))
                if not self._carries_sp(part):
                    if self.frame_seen_from_above and self._may_hold_frame_address(st, part):
                        # As for an integer argument: a frame address a callee that saw the frame handed back,
                        # passed on as the bits of a double (review of b5a4a08: 100 vs 101 on hardware, PROVEN).
                        self._frame_from_above = True
                    continue
                raise Unsupported(f"call {k} may be passed a value computed from the stack pointer in {n}, a "
                                  "vector register; the prover does not model that")
        return out

    def _hidden_frame_address(self, st: State) -> bool:
        """A19: whether this call is handed a value that may be a frame address the floor can't see: built from a
        callee's output (Executor._may_hold_frame_address) in an argument register (x8, x18 or R10 too), in a
        stored byte (a stack argument, or memory the callee can read), or a frame address in a vector register.
        A callee that returns the pointer it is given, or leaves it in memory, lets the function hand out an
        address below the floor in a way _frame_floor doesn't count (review of A19: 7 vs 8 PROVEN_ASSUMING).
        Then nothing is left out on this path from here on."""
        extra = ("x8", "x18") if self.arch.name == "aarch64" else ("R10",)
        for n in (*self.arch.arg_regs, *extra):
            if self._may_hold_frame_address(st, self.reg(st, n)):
                return True
        for n in self.arch.vector_arg_regs:
            v = self.reg(st, n)
            for i in range(0, v.size(), 64):
                chunk = simplify(z3.Extract(min(i + 63, v.size() - 1), i, v))
                if self._carries_sp(chunk) or self._may_hold_frame_address(st, chunk):
                    return True
        m = st.mem
        while m is not None:
            if any(self._may_hold_frame_address(st, sv) for _, sv, _ in m.stores):
                return True
            m = m.prev
        return False

    def _frame_floor(self, st: State, lo: int, ptrs: dict[int, int], at: z3.BitVecRef, sig,
                     stack_bytes) -> tuple[int, frozenset, frozenset] | None:
        """A19's floor at a call that sees the frame [lo, 0): CallEvent.ft, or None when nothing is left out.
        The floor is the lowest offset of any frame address the function has handed out by now: in an argument
        of this or an earlier call, or stored anywhere, ever (overwritten stores count). A stored value computed
        from the stack pointer whose offset isn't known gives None."""
        sp0 = self.inputs.sp0
        found = [c for ev in st.events for c in ev.frame_ptrs.values()] + list(ptrs.values())
        m = st.mem
        while m is not None:
            for _, sv, _ in m.stores:
                if not self._carries_sp(sv):
                    continue
                c = sp_offset(sv.arg(0) if z3.is_app_of(sv, z3.Z3_OP_EXTRACT) else sv, sp0)
                if c is None:
                    return None
                found.append(c)
            m = m.prev
        found = [c for c in found if c < 0]
        if not found or min(found) <= lo:
            return None
        declared: set[int] = set()
        kept: set[int] = set()
        nstack = max(0, len(sig.arg_bytes) - len(self.arch.arg_regs)) if sig is not None else 0
        if nstack or stack_bytes:
            base = sp_offset(at, sp0)
            if base is None:
                base = self._frame_offset(st, at)
            if base is None:
                return None
            declared = set(range(base, base + 8 * nstack))
            kept = declared | {base + 8 * (d // 8) + j for d in (stack_bytes or ()) for j in range(8)}
        return min(found), frozenset(declared), frozenset(kept)

    def _frame_address_stored(self, st: State, k: int, sp_call: z3.BitVecRef) -> bool:
        """Whether a byte of the live frame, from the stack pointer at call k (above the pushed return address
        on x86-64) up to the entry stack pointer, may hold an address in this function's frame (review F2-1).

        Such a byte is readable by the callee whatever its prototype says: it may sit in a stack-argument
        slot the prototype doesn't declare (a fallback or Ghidra signature with too few parameters, a 7th+
        variadic argument), or inside an object the callee reaches. So the callee may reach the frame, and
        the frame model has to be used. Conservative: a frame address kept in a local that nothing passes
        also counts."""
        sp0 = self.inputs.sp0
        lo = None
        m = st.mem
        while m is not None:
            for sa, sv, (sbase, soff) in m.stores:
                if not self._carries_sp(sv):
                    continue
                if lo is None:
                    call_off = sp_offset(sp_call, sp0)
                    if call_off is None:
                        call_off = self._frame_offset(st, sp_call)
                        if call_off is None:
                            return True        # _visible_frame refuses it
                    lo = call_off + (self.arch.pointer_bytes if self.arch.call_pushes_return else 0)
                c = sp_offset(sa, sp0)
                if c is None:
                    return True                # a store this function can't place: assume it is in the frame
                if lo <= c < 0 and self._carries_sp(st.mem.byte(sp0 + c)):
                    return True
            m = m.prev
        return False

    def _frame_offset(self, st: State, v: z3.BitVecRef) -> int | None:
        """c if v equals sp0 + c for one constant c on this path (syntactically, or by the solver: e.g.
        `orr x1, x19, #4` on an aligned frame address), else None."""
        d = simplify(v - self.inputs.sp0)
        if not z3.is_bv_value(d):
            s = self._path_solver()
            s.push()
            try:
                s.add(*st.cond)
                if self._path_check(s) != z3.sat:      # always asked: None can refuse the proof
                    return None
                c0 = s.model().eval(d, model_completion=True)
                s.add(d != c0)
                if self._path_check(s) != z3.unsat:
                    return None
                d = c0
            finally:
                s.pop()
        c = d.as_long()
        return c - 2**64 if c >= 2**63 else c

    def _visible_frame(self, st: State, k: int, sp_call: z3.BitVecRef,
                       ptrs: dict[int, int]) -> tuple[int, tuple, frozenset]:
        """(frame_lo, bytes, saved): the live frame callee k can see, from the stack pointer at the call
        (above the pushed return address on x86-64) up to the entry stack pointer; its bytes now; and the
        offsets of the bytes that hold the entry values of callee-saved registers or the link register.
        Those offsets are found by content, so a C local holding such a value (`__builtin_frame_address(1)`)
        is among them (review F2-2): they only classify differences (equiv.Differ), and the callee may
        write them like any other frame byte."""
        call_off = sp_offset(sp_call, self.inputs.sp0)
        if call_off is None:
            call_off = self._frame_offset(st, sp_call)
            if call_off is None:
                raise Unsupported(f"at call {k}, which can see this function's stack frame, the stack pointer "
                                  "is not a constant offset from its entry value")
        lo = call_off + (self.arch.pointer_bytes if self.arch.call_pushes_return else 0)
        for i, c in ptrs.items():
            if c < lo:
                raise Unsupported(f"call {k} passes argument {i}, a pointer below the stack pointer")
        if -lo > MAX_VISIBLE_FRAME:
            raise Unsupported(f"call {k} can see a {-lo}-byte stack frame (the prover compares at most "
                              f"{MAX_VISIBLE_FRAME})")
        if lo >= 0:
            return 0, (), frozenset()
        self._check_frame_escapes(st, k, lo)
        sp0 = self.inputs.sp0
        before = tuple(self._unsigned_slot(st, k, x, st.mem.byte(sp0 + x)) for x in range(lo, 0))
        if self._saved_ids is None:
            names = [n for n in self.arch.callee_saved if n != self.arch.sp] + [self.arch.link_reg]
            self._saved_ids = {self.inputs.named[n].get_id() for n in names if n in self.inputs.named}
        saved = frozenset(x for x, b in zip(range(lo, 0), before)
                          if z3.is_app_of(b, z3.Z3_OP_EXTRACT) and b.arg(0).get_id() in self._saved_ids)
        return lo, before, saved

    def _unsigned_slot(self, st: State, k: int, x: int, b: z3.BitVecRef) -> z3.BitVecRef:
        """Frame byte x as callee k sees it: a byte of a signed return address as the plain one, the way the
        recovered version saves it (st.pac_saved remembers the slot). A callee reads its caller's save slots
        only out of bounds, and the bytes it leaves there are shared (equiv A-callee), as for a plain x30."""
        prev = st.pac_saved.get(x)
        if z3.is_app_of(b, z3.Z3_OP_EXTRACT) and _pac_term(b.arg(0)):
            t = b.arg(0)
            st.pac_saved = {**st.pac_saved, x: (t.decl(), t.arg(1), b.params()[1] // 8, k)}
            return z3.Extract(b.params()[0], b.params()[1], t.arg(0))
        if prev is not None:
            if b.eq(z3.Select(self.inputs.frame_out(prev[3], st.events[prev[3]].myself), z3.BitVecVal(x, 64))):
                st.pac_saved = {**st.pac_saved, x: (*prev[:3], k)}
            else:
                st.pac_saved = {n: v for n, v in st.pac_saved.items() if n != x}
        return b

    def _resign_slots(self, st: State, k: int) -> None:
        """After frame-seeing callee k: a slot that held a signed return address holds it again. The callee saw
        the plain value (_unsigned_slot) and, as A7 has it, left the slot as it was, so on hardware the slot is
        signed: it is PAC(what callee k left there). Without this the slot read as a plain value, so returning
        without authenticating, authenticating twice, or handing the value out proved (sysreg2-review A). The
        bytes of a slot only partly seen get values of this version's own."""
        if not st.pac_saved:
            return
        whole = {x for x, (_, _, i, kk) in st.pac_saved.items()
                 if i == 0 and kk == k and all(st.pac_saved.get(x + j, (None,) * 4)[2:] == (j, k) for j in range(8))}
        part = set(st.pac_saved) - {x + j for x in whole for j in range(8)}
        for x in sorted(whole):
            f, mod = st.pac_saved[x][:2]
            out_k = self.inputs.frame_out(k, st.events[k].myself)
            left = join_bytes([z3.Select(out_k, z3.BitVecVal(x + j, 64)) for j in range(8)])
            st.mem = st.mem.store(self.inputs.sp0 + x, f(left, mod), 8)
        for x in sorted(part):
            st.mem = st.mem.store(self.inputs.sp0 + x, z3.BitVec(f"{self.tag}_pac_partial{k}_{-x}", 8), 1)
        st.pac_saved = {}

    def _check_frame_escapes(self, st: State, k: int, lo: int) -> None:
        """A callee that can see the frame reads every byte of it, including any frame address stored there
        (`r.out = &v; submit(&r);`). That is fine while the address points into the part it can see, which
        both versions must lay out alike anyway; one this function can't place, or one below the stack
        pointer, is not modelled."""
        m = st.mem
        while m is not None:
            for _, sv, _ in m.stores:
                if not self._carries_sp(sv):
                    if self._may_hold_frame_address(st, sv):
                        self._frame_from_above = True   # as in _frame_pointers: built from a callee's result
                    continue
                src = sv.arg(0) if z3.is_app_of(sv, z3.Z3_OP_EXTRACT) else sv
                c = sp_offset(src, self.inputs.sp0)
                if c is None or c < lo:
                    raise Unsupported(f"before call {k}, a pointer into this function's own stack frame that the "
                                      "prover can't place is stored where the callee can read it")
                if c >= 0:
                    self._frame_from_above = True   # the callee can read it: _handed_back_facts (review of 9ce9035)
                self._stored_given = self._stored_given | {c}
            m = m.prev

    def _may_hold_frame_address(self, st: State, e: z3.BitVecRef) -> bool:
        """Whether e may be an address in this function's frame although it isn't computed from the entry
        stack pointer: it is built from what a callee that could see the frame returned or left in memory."""
        if not st.tainted:
            return False
        key = e.get_id()
        hit = self._leaf_cache.get(key)
        if hit is None:
            hit = (e, _leaf_ids(e))
            self._leaf_cache[key] = hit
        return hit[1] is None or bool(hit[1] & st.tainted)

    def _carries_sp(self, e: z3.BitVecRef) -> bool:
        """_may_carry_sp(e), exact for terms of any size: every subterm's answer is kept (_carry_cache), so the
        big values the memory model builds (each load an if-then-else over the stores before it) are walked once
        across all the questions about them. _may_carry_sp's own size limit (answering yes past 20000 subterms)
        made fill_window's hash-chain stores look like stored frame pointers (coverage gap G10). Past
        CARRY_WALK_LIMIT new subterms in one question the answer is still yes (too big to tell)."""
        cache, sp0 = self._carry_cache, self.inputs.sp0
        hit = cache.get(e.get_id())
        if hit is not None:
            return hit[1]
        todo, fresh = [(e, False)], 0
        while todo:
            x, expanded = todo.pop()
            xid = x.get_id()
            if xid in cache:
                continue
            if x.eq(sp0):
                cache[xid] = (x, True)          # keep x alive so its id stays unique
                continue
            if z3.is_select(x):
                # A read of memory: what the memory holds (A6), unless its address is computed from the entry
                # stack pointer other than as the stack pointer plus an offset (_launders: red team 2 X1).
                if not expanded:
                    todo.append((x, True))
                    if x.arg(1).get_id() not in cache:
                        todo.append((x.arg(1), False))
                    continue
                cache[xid] = (x, cache[x.arg(1).get_id()][1] and self._launders(x.arg(1)))
                continue
            if z3.is_app_of(x, z3.Z3_OP_ITE) and self._picks_only(x.arg(0)):
                kids = (x.arg(1), x.arg(2))
            else:
                kids = x.children()
            if expanded:
                cache[xid] = (x, any(cache[k.get_id()][1] for k in kids))
                continue
            fresh += 1
            if fresh > CARRY_WALK_LIMIT:
                return True
            todo.append((x, True))
            todo.extend((k, False) for k in kids if k.get_id() not in cache)
        return cache[e.get_id()][1]

    def _picks_only(self, c: z3.BoolRef) -> bool:
        """Whether an if-then-else with condition c is built from its branches only, not from c (the walks of
        _carries_sp and _may_carry_sp). An if-then-else is built from its condition too (red team 2 X1, V1: a
        cmov per bit of a stack address rebuilds it from 64 conditions), except when c compares values none of
        which is laundered (_launders: each is computed from the stack pointer as sp0, or sp0 realigned, plus an
        offset, or not from it at all), and c is either
          * built from equalities only (a store chain's address comparisons, Memory._overlay, which z3 rewrites
            when it simplifies a loaded value). Such a condition says at most that the stack pointer equals a
            value not computed from it (v - u for sp0 + u == v) or what its low bits are (two realignments):
            a branch it picks that equals a frame address there is a value not computed from the stack pointer
            pointing into the frame, a pointer plus an offset, what A6 states no pointer does. An ordering
            comparison would not do: 64 of them find the stack pointer by bisection;
          * or one of the memory model's own stack-range tests: after a call (Memory._base_byte,
            Inputs.mem_conds, as built or simplified, up to the order of and/or arguments), or in a lambda
            initial memory (borrow_ni's second run, Inputs.mem_templates). They pick which byte a load reads (the
            load put A6 on its address if that isn't computed from the stack pointer, and the tests are false
            then). Each tests one address against a window of fixed width at the stack pointer; finding the stack
            pointer with such tests would take about 2**48 of them, where an ordering comparison takes 64."""
        hit = self._pick_cache.get(c.get_id())
        if hit is None:
            ops = _equality_operands(c, self.inputs.sp0.size())
            if ops is None:
                ops = self._mem_cond_address(c)
            out = ops is not None and not any(self._launders(a) for a in ops)
            hit = self._pick_cache[c.get_id()] = (c, out)
        return hit[1]

    def _mem_cond_address(self, c: z3.BoolRef) -> tuple | None:
        """The addresses c tests if it is one of the memory model's stack-range tests (Inputs.mem_conds,
        Inputs.mem_templates) or built from them with and, or, not (z3 merges two nested tests that pick the
        same byte into one disjunction); else None."""
        m = self.inputs.mem_conds.get(self.inputs.ac_keys.key(c))
        if m is not None:
            return m[1]
        if self.inputs.mem_templates:
            t = self._template_address(c)
            if t is not None:
                return t
        if (z3.is_and(c) or z3.is_or(c) or z3.is_not(c)) and c.num_args():
            out = ()
            for k in c.children():
                a = self._mem_cond_address(k)
                if a is None:
                    return None
                out += a
            return out
        return None

    def _template_address(self, c: z3.BoolRef) -> tuple | None:
        """(a,) if c is one of Inputs.mem_templates' conditions at the address a (one of c's subterms), as a read
        of that lambda memory at a leaves it once simplified; else None."""
        seen, todo, cands = set(), [c], []
        while todo:
            x = todo.pop()
            if x.get_id() in seen or len(seen) > 200:
                continue
            seen.add(x.get_id())
            if z3.is_bv(x) and x.size() == self.inputs.sp0.size() and not z3.is_bv_value(x):
                cands.append(x)
            todo.extend(x.children())
        keys = self.inputs.ac_keys
        want = keys.key(c)
        for x in cands:
            for var, tmpl in self.inputs.mem_templates:
                if keys.key(simplify(z3.substitute(tmpl, (var, x)))) == want:
                    return (x,)
        return None

    def _launders(self, idx: z3.BitVecRef) -> bool:
        """Whether a read at idx, an address computed from the entry stack pointer, gives a value computed from
        the stack pointer too: unless idx is the stack pointer (or the stack pointer rounded down to an
        alignment, a realigned frame) plus an offset not computed from it, a read of the stack itself, which
        gives what the memory holds (A6). An original can rebuild a frame address byte by byte through a
        256-byte identity table, read-only or filled in by other code (red team 2 X1): with such reads taken for
        leaves, A6 put "outside the stack window" on that address, which is its own slot, the original's path
        became impossible, and any rewrite was PROVEN."""
        hit = self._launder_cache.get(idx.get_id())
        if hit is None:
            out = self._carries_sp(idx) and all(self._carries_sp(simplify(idx - base))
                                                for base in _realigned(self.inputs.sp0))
            hit = self._launder_cache[idx.get_id()] = (idx, out)     # idx kept alive: its id stays unique
        return hit[1]

    def _assume_outside_frame(self, st: State, addr: z3.BitVecRef, n: int = 1) -> None:
        """Assumption A6: an address not computed from the entry stack pointer (a pointer argument, a
        pointer loaded from memory or returned by a callee, plus any offset) does not point into this
        function's stack window, nor (x86-64) at the return address its call pushed. Without it the
        solver can aim e.g. strm->state at the function's own spill slots, which no real caller can do.

        Not for values a callee that could see the frame handed back: those may be frame addresses (A7).

        The original's accesses only (Executor tag "A"): the versions share their inputs, so a fact from the
        recovered C's accesses would let it make an access A6 rules out exactly where it misbehaves, and those
        inputs would never be compared (IDENTICAL-CX.md, a6_vacuous.py). A6 so assumes the original doesn't
        reach into its own stack window through a pointer it didn't compute from the stack pointer."""
        if self.tag != "A" or z3.is_bv_value(addr):
            return
        if self._carries_sp(addr):
            # Maybe a frame address (computed from the stack pointer, or loaded after a callee that could see the
            # frame): A6 says nothing; A6b keeps it out of the dead stack unless it is sp0 plus a constant, which
            # the model places exactly (and which stack probes below sp use).
            if sp_offset(addr, self.inputs.sp0) is None:
                self._assume_not_dead_stack(st, addr, n)
            return
        if self._may_hold_frame_address(st, addr):
            # A7 constrains what such a callee hands back (_handed_back_facts), never this function's own
            # accesses: an access past a handed-back pointer (a buffer overflow) may land anywhere (review H0).
            # The original's access at exactly the address it returned is taken to be to the object it handed
            # back: noted, so that object is kept off the saved-register slots as a whole (A7). Only the
            # original's: the recovered C could otherwise pick the assumption that hides its own difference
            # (round 2, N2a).
            if self.tag == "A" and z3.is_const(addr) and addr.decl().kind() == z3.Z3_OP_UNINTERPRETED \
                    and _RESULT_NAME.fullmatch(addr.decl().name()) is not None:
                st.exact_access = st.exact_access | {(addr.get_id(), n)}
            self._assume_not_dead_stack(st, addr, n)
            return
        if n > 1:
            # No byte of the access, not just its first: one starting just below the window would otherwise read
            # bytes a callee's frame overwrote (fresh in each version). Byte addr+i (mod 2**64, i < n) is in
            # [sp0 - stack_max, sp0) exactly when addr - (sp0 - stack_max - n + 1) < stack_max + n - 1 modulo
            # 2**64 (as _readonly_store): this also catches an access that wraps past the top of memory onto a
            # window that starts at address 0 (A2 allows sp0 == stack_max; arm64's 16-aligned sp0 can be it).
            inp = self.inputs
            c = z3.Not(z3.ULT(addr - (inp.sp0 - (inp.stack_max + n - 1)), inp.stack_max + n - 1))
        else:
            c = z3.Not(self.inputs.in_stack_window(addr))
        if self.arch.call_pushes_return:
            sp0 = self.inputs.sp0
            c = z3.And(c, z3.Not(z3.And(z3.UGE(addr, sp0), z3.ULT(addr, sp0 + self.arch.pointer_bytes))))
        self.a6_conds[c.get_id()] = c       # equiv._a6_vacuous: a path A6 alone makes impossible is refused
        st.cond.append(c)

    def _assume_not_dead_stack(self, st: State, addr: z3.BitVecRef, n: int) -> None:
        """Assumption A6b, for an address A6 leaves alone because it may be a frame address (computed from the
        stack pointer other than as sp0 plus a constant, or built from what a callee that could see the frame
        returned or left in memory): no byte of the original's access lies in the stack window below the stack
        pointer now, less the red zone (a6b_red). Every object a C function can reach lives in the live frame
        [sp now, sp0) or above it, or just below it in the red zone; below that are the leftovers of finished calls, and
        reaching them is undefined in C (a use after return, an underflow of a local). Without it the solver aims
        a pointer the original loads after a call (stacky->stack after memcpy(&local, ...)) at those leftovers,
        which differ between the builds: a false difference on identical code (A6b design note).

        The original's accesses only, as A6. Each condition is `a6b_off or c` (Inputs.a6b_off): equiv proves
        with a6b_off false and labels the proof ("dead") only when it is unsat no longer with a6b_off true. Put in
        a6_conds too, so a path A6b alone makes impossible is refused (equiv._a6_vacuous). Nothing when the
        stack pointer now isn't sp0 plus a constant the window holds."""
        inp, red = self.inputs, a6b_red(self.arch, self.apple, bool(st.events))
        off = sp_offset(self.reg(st, self.arch.sp), inp.sp0)
        if off is None or not -inp.stack_max + red < off <= 0:
            return
        lo = inp.sp0 - inp.stack_max
        width = inp.stack_max + off - red              # [lo, lo + width) = [sp0 - stack_max, sp now - red)
        # Byte addr+i (mod 2**64, i < n) is in [lo, lo + width) exactly when addr - (lo - n + 1) < width + n - 1
        # modulo 2**64 (as A6's n > 1 case).
        c = z3.Or(inp.a6b_off, z3.Not(z3.ULT(addr - (lo - (n - 1)), z3.BitVecVal(width + n - 1, 64))))
        self.a6_conds[c.get_id()] = c
        self.a6b_used = True
        st.cond.append(c)

    def _readonly_store(self, st: State, addr: z3.BitVecRef, n: int) -> None:
        """Record when this n-byte store hits read-only data or code: a crash on hardware, where the
        model would otherwise let it overwrite bytes the proof assumes never change."""
        # The C's own read-only sections as placed, for both versions: as with the unplaced proof's `readonly`,
        # both run in one program that holds the original and the recompiled code.
        placed = self.inputs.placement.readonly_spans() if self.inputs.placement is not None else []
        if placed and not self._off_placed(addr, n):
            hit = simplify(z3.Or(*[z3.ULT(addr - (start - (n - 1)), size + n - 1) for start, size in placed]))
            if not z3.is_false(hit):
                st.ro_faults.append((hit, len(st.events)))
        ranges = self.inputs.readonly
        if not ranges:
            return
        # Byte addr+i (mod 2**64) is in [lo, hi) for some i < n exactly when addr - (lo - n + 1) < hi - lo + n - 1
        # modulo 2**64: this also catches a store that wraps past the top of memory onto low addresses.
        spans = [((lo - n + 1) % 2**64, hi - lo + n - 1) for lo, hi in ranges]
        if z3.is_bv_value(addr):
            a = addr.as_long()
            if any((a - start) % 2**64 < size for start, size in spans):
                st.ro_faults.append((z3.BoolVal(True), len(st.events)))
            return
        base, off = _split(addr)
        if base is not None and base == self._sp_base:
            off = off - 2**64 if off >= 2**63 else off
            if -self.inputs.stack_max <= off and off + n <= STACK_ABOVE:
                return                  # in the stack window or just above it: no image there (assumption A2)
        hit = simplify(z3.Or(*[z3.ULT(addr - start, size) for start, size in spans]))
        if not z3.is_false(hit):
            st.ro_faults.append((hit, len(st.events)))

    def _off_placed(self, addr: z3.BitVecRef, n: int) -> bool:
        """A store that A16 keeps off the C's own sections: in the stack window or just above it (A2), or at a
        constant address inside the original's image."""
        base, off = _split(addr)
        if base is not None and base == self._sp_base:
            off = off - 2**64 if off >= 2**63 else off
            return -self.inputs.stack_max <= off and off + n <= STACK_ABOVE
        if base is None:
            return any(lo <= off and off + n <= hi for lo, hi in self.inputs.images)
        return False

    def _may_point_into_frame(self, st: State, v: z3.BitVecRef) -> bool:
        """Whether v could be an address in this function's stack window on this path. Values not
        computed from the entry stack pointer can't be (assumption A6), which skips the solver."""
        if not self._carries_sp(v):
            return False
        return self._feasible(st, self.inputs.in_stack_window(v))

    def _observed_regs(self, st: State) -> dict[str, z3.BitVecRef]:
        names = set(self.arch.callee_saved) | {self.arch.ret_reg}
        names |= set(self.arch.vector_ret_regs) | set(self.arch.vector_callee_saved)
        if self.ret_two_regs and self.arch.ret_reg2:
            names.add(self.arch.ret_reg2)
        return {n: self.reg(st, n) for n in sorted(names)}

    def _exit(self, st: State, kind: str, ret_target: z3.BitVecRef | None) -> PathResult:
        regs = self._observed_regs(st)
        if kind == "tailcall" and self.arch.link_reg:
            # arm64: the tail callee returns to x30 (equiv compares it; sysreg2-review B).
            regs[self.arch.link_reg] = self.reg(st, self.arch.link_reg)
        target = None if ret_target is None else simplify(self._addr64(ret_target))
        # A path that ends at a call that never returns never comes back to a self-call site: not checked.
        if self.self_sig is not None and self.self_mode == "call" and kind not in ("fault", "noreturn"):
            self._note_abi_break(st, kind, regs, target)
        facts = self._handed_back_facts(st, kind, regs, target)
        vorigin = {}
        for name in self.arch.vector_ret_regs:
            how, who = self._origin(st, name)
            vorigin[name] = (how, who)
        return PathResult(list(st.cond) + facts, kind, regs, target, st.mem, list(st.events), list(st.trace),
                          list(st.ro_faults), facts=len(facts), accesses=st.accesses, vorigin=vorigin,
                          fops=st.fsegs + (st.fops,))

    def _handed_back_facts(self, st: State, kind: str, regs: dict, target) -> list[z3.BoolRef]:
        """A7 for the address a callee that saw the frame returns (its result register, and the second one):
        it doesn't point below the stack pointer at the call (into the callee's own frame, gone once it
        returns), nor (x86-64) at the return address this function's call pushed, nor at a slot where this
        function saved a register. A slot counts as one only if, at the first call that saw the frame, it held
        the entry value of a callee-saved or link register R, and R's value at this exit (the return target
        for the link register) is read back from it. A C local that merely holds such a value (a
        `__builtin_frame_address(1)`, review F2-2) is not restored into R. Nor does a slot count whose address
        that callee, or an earlier one, was given, as an argument or stored where it can read it (it may hand that
        back: review L1, review of 166d3b5).

        These constrain the callee's result only, never this function's accesses through it, which may land
        anywhere, save slots included (review H0). Pointers a callee leaves in memory are not constrained."""
        # Not a callee that never returns: it hands nothing back, and a fact about its (shared) result variable
        # would constrain the other version's call of the same index.
        seen = [(k, ev) for k, ev in enumerate(st.events)
                if ev.frame is not None and not ev.tail and not ev.noreturn]
        if not seen:
            return []
        slots: list[tuple[int, int]] = []
        if st.entry_regs_at and kind == "return":
            outs = {self.inputs.frame_out(k, ev.myself).get_id() for k, ev in seen}
            finals = dict(regs)
            if self.arch.link_reg and target is not None:
                finals[self.arch.link_reg] = target
            for name, v in finals.items():
                r = self.inputs.named.get(name)
                if r is None:
                    continue
                read = _frame_reads(v, outs)
                if read is None:
                    continue
                rid = r.get_id()
                slots += [(x, x + 1) for x in read if st.entry_regs_at.get(x, (None,))[0] == rid]
        inp, out, given, above = self.inputs, [], set(), False
        sp0 = inp.sp0
        for k, ev in seen:
            # An address stored where the callee reads it is given as much as an argument (review of 166d3b5:
            # s = fp + 4; get(&s) handed back the saved rbp / x29 slot, 100 vs 101 on hardware, PROVEN on main).
            given |= set(ev.frame_ptrs.values()) | ev.stored_given
            # A callee handed (or able to read) an address at or above the entry stack pointer may hand back one
            # inside the return address slot: sp0 + 4 itself, or sp0 + 8 less 4 (review of 9ce9035).
            above = above or ev.above
            if above:
                # Nor any other fact: such a callee may hand back a saved register's slot or an address below the
                # stack pointer at the call just as well (review of 4b570d3). Main took a call handed only such an
                # address not to see the frame, and so assumed nothing about its result either.
                continue
            # The whole slot of a register whose slot address a callee was given.
            gave = {st.entry_regs_at[c][0] for c in given if c in st.entry_regs_at}
            mine = [(lo, hi) for lo, hi in _merge_ranges([(x, y) for x, y in slots
                                                          if st.entry_regs_at[x][0] not in gave])]
            if self.arch.call_pushes_return and 0 not in given:
                mine.append((0, self.arch.pointer_bytes))
            for v in (inp.call_result(k, ev.myself), inp.call_result_hi(k, ev.myself)):
                out.append(z3.Not(z3.And(z3.ULE(sp0 - inp.stack_max, v), z3.ULT(v, sp0 + ev.frame[0]))))
                # The address itself: strictly inside a slot only. Its first byte is the one-past-the-end
                # pointer of the object below it, which C allows and mempcpy-like callees return (round 2, N1).
                out += [z3.Not(z3.And(z3.ULT(sp0 + lo, v), z3.ULT(v, sp0 + hi))) for lo, hi in mine if hi - lo > 1]
                # The object the original accesses at exactly that address (n bytes from it) is one the callee
                # handed back, so it doesn't overlap a slot either (A7: the original doesn't overflow at exactly
                # a returned pointer). Facts come from the original's accesses only (_assume_outside_frame).
                widths = {n for i, n in st.exact_access if i == v.get_id()}
                out += [z3.Not(z3.And(z3.ULT(v, sp0 + hi), z3.ULT(sp0 + lo, v + n)))
                        for lo, hi in mine for n in sorted(widths)]
        return out

    def _tail_junk(self, sig: Signature | None, origin, vec: dict, x8_origin: str) -> tuple:
        """The argument registers holding what an earlier call left there at a jump out of the function to a
        callee with signature `sig` (`origin`, `vec`, `x8_origin`: the call event's fields), which equiv's Differ
        may leave uncompared there (_skip's CLOBBER: A10, unlabelled where the versions' values before that call
        agree): the target check takes them for leftovers too (review-borrow-f B4; at a jump to code that never
        returns as well, red team cert-3 T5). Integer: a callee with no signature (past a variadic callee's named
        parameters _skip leaves them out only with the "varargs" label). Vector: a register no signature
        declares a float argument in, unless the callee is variadic on x86-64 (each XMM i is then compared where
        AL > i) (_float_arg_parts)."""
        fdecl = {i for i, _ in sig.float_args} if sig is not None else set()
        return tuple([n for n, o in zip(self.arch.arg_regs, origin or ()) if o in (CLOBBER, CLOBBER2)]
                     + [n for i, (n, o) in enumerate(zip(self.arch.vector_arg_regs, vec.get("vorigin", ())))
                        if o == CLOBBER and i not in fdecl and not vec.get("fvariadic")]
                     + (["x8"] if x8_origin == CLOBBER and "x8" in self.regs else []))

    def _tailcall(self, st: State, target: z3.BitVecRef) -> PathResult:
        if st.returns:
            raise Unsupported("a tail call inside a recursive call that is being unrolled")
        args = self._call_args(st, target)
        t = simplify(target)
        csig = self._callee_sig(t)
        origin, clobbered_by, var_origin = self._reg_origins(st, csig)
        x8, x8_declared, x8_origin, x8_by = self._sret_ptr(st, csig)
        vec = self._vector_args(st, csig)
        # Argument registers holding what an earlier call left there, which equiv's Differ may leave uncompared
        # at this tail call (_skip's CLOBBER: A10, unlabelled where the versions' values before that call agree):
        # the target check takes them for leftovers too (review-borrow-f B4).
        # Integer: a callee with no signature (past a variadic callee's named parameters _skip leaves them out
        # only with the "varargs" label). Vector: a register no signature declares a float argument in, unless
        # the callee is variadic on x86-64 (each XMM i is then compared where AL > i) (_float_arg_parts).
        junk = self._tail_junk(csig, origin, vec, x8_origin)
        self._check_call(st, t, len(st.events), args, tail=True, junk=junk)
        raw = tuple(self.reg(st, n) for n in self.arch.arg_regs)
        al = z3.ZeroExt(56, self.reg(st, "AL")) if self.arch.name == "x86_64" else None
        st.events.append(CallEvent(t, args, st.mem, tail=True, reg_origin=origin, clobbered_by=clobbered_by,
                                   var_origin=var_origin,
                                   sret_ptr=x8, sret_declared=x8_declared, sret_origin=x8_origin, sret_by=x8_by,
                                   sig=csig, raw=raw, al=al, fops=self._flag_segments(st), **vec))
        return self._exit(st, "tailcall", None)


# --------------------------------------------------------------------------- op tables

def q_name(name: str) -> str:
    """The arm64 Q register of a D/S register name (d8 -> q8)."""
    return "q" + name[1:]


def _bool(c: z3.BoolRef) -> z3.BitVecRef:
    return z3.If(c, z3.BitVecVal(1, 8), z3.BitVecVal(0, 8))


def _sign(v: z3.BitVecRef) -> z3.BitVecRef:
    n = v.size()
    return z3.Extract(n - 1, n - 1, v)


def _shift(o, v: z3.BitVecRef, amt: z3.BitVecRef) -> z3.BitVecRef:
    n, m = v.size(), amt.size()
    w = max(n, m)
    if o == OP.INT_SRIGHT:
        vv = z3.SignExt(w - n, v) if w > n else v
    else:
        vv = z3.ZeroExt(w - n, v) if w > n else v
    aa = z3.ZeroExt(w - m, amt) if w > m else amt
    if o == OP.INT_LEFT:
        res = vv << aa
    elif o == OP.INT_RIGHT:
        res = z3.LShR(vv, aa)
    else:
        res = vv >> aa
    return z3.Extract(n - 1, 0, res)


_BINOPS = {
    OP.INT_ADD: lambda a, b: a + b,
    OP.INT_SUB: lambda a, b: a - b,
    OP.INT_MULT: lambda a, b: a * b,
    OP.INT_DIV: lambda a, b: z3.UDiv(a, b),
    OP.INT_SDIV: lambda a, b: a / b,
    OP.INT_REM: lambda a, b: z3.URem(a, b),
    OP.INT_SREM: lambda a, b: z3.SRem(a, b),
    OP.INT_AND: lambda a, b: a & b,
    OP.INT_OR: lambda a, b: a | b,
    OP.INT_XOR: lambda a, b: a ^ b,
}

_CMPOPS = {
    OP.INT_EQUAL: lambda a, b: a == b,
    OP.INT_NOTEQUAL: lambda a, b: a != b,
    OP.INT_LESS: lambda a, b: z3.ULT(a, b),
    OP.INT_LESSEQUAL: lambda a, b: z3.ULE(a, b),
    OP.INT_SLESS: lambda a, b: a < b,
    OP.INT_SLESSEQUAL: lambda a, b: a <= b,
}


# --------------------------------------------------------------------------- SLEIGH user-defined ops
# Ghidra models some SIMD instructions as named CALLOTHER ops instead of P-code. Each entry gives exact
# lane-wise semantics (per the Arm ARM) so those instructions can be proven rather than skipped.

def _lanes(v: z3.BitVecRef, esize: int) -> list[z3.BitVecRef]:
    bits = esize * 8
    return [z3.Extract(i * bits + bits - 1, i * bits, v) for i in range(v.size() // bits)]


def _widening_mul(signed: bool):
    def impl(out_bytes: int, a: z3.BitVecRef, b: z3.BitVecRef, esize: z3.BitVecRef) -> z3.BitVecRef:
        e = esize.as_long()                    # source element size in bytes; results are 2*e wide
        ext = z3.SignExt if signed else z3.ZeroExt
        prods = [ext(e * 8, x) * ext(e * 8, y) for x, y in zip(_lanes(a, e), _lanes(b, e))]
        res = z3.Concat(*reversed(prods)) if len(prods) > 1 else prods[0]
        if res.size() != out_bytes * 8:
            raise Unsupported(f"widening multiply: {res.size()} bits vs {out_bytes * 8}-bit output")
        return res
    return impl


def _join_lanes(lanes: list[z3.BitVecRef], out_bytes: int, what: str) -> z3.BitVecRef:
    res = z3.Concat(*reversed(lanes)) if len(lanes) > 1 else lanes[0]
    if res.size() != out_bytes * 8:
        raise Unsupported(f"{what}: {res.size()} bits vs {out_bytes * 8}-bit output")
    return res


def _uqsub_lanes(out_bytes: int, a: z3.BitVecRef, b: z3.BitVecRef, e: int, what: str) -> z3.BitVecRef:
    """Lane-wise unsigned saturating subtract: a - b, or 0 where b > a."""
    lanes = [z3.If(z3.ULT(x, y), z3.BitVecVal(0, e * 8), x - y) for x, y in zip(_lanes(a, e), _lanes(b, e))]
    return _join_lanes(lanes, out_bytes, what)


def _neon_uqsub(out_bytes: int, a: z3.BitVecRef, b: z3.BitVecRef, esize: z3.BitVecRef | None = None):
    # UQSUB Vd.<T>, Vn.<T>, Vm.<T>; the scalar form (UQSUB Hd, Hn, Hm) has no element-size operand.
    e = esize.as_long() if esize is not None else a.size() // 8
    return _uqsub_lanes(out_bytes, a, b, e, "NEON_uqsub")


def _sat_narrow_unsigned(x: z3.BitVecRef) -> z3.BitVecRef:
    """Unsigned value of 2h bits -> h bits, saturating at 2**h - 1."""
    h = x.size() // 2
    return z3.If(z3.ULE(x, z3.BitVecVal((1 << h) - 1, x.size())), z3.Extract(h - 1, 0, x),
                 z3.BitVecVal((1 << h) - 1, h))


def _sat_narrow_signed(x: z3.BitVecRef) -> z3.BitVecRef:
    """Signed value of 2h bits -> h bits, saturating at -2**(h-1) and 2**(h-1) - 1."""
    h, n = x.size() // 2, x.size()
    hi, lo = (1 << (h - 1)) - 1, -(1 << (h - 1))
    return z3.If(x > z3.BitVecVal(hi, n), z3.BitVecVal(hi, h),
                 z3.If(x < z3.BitVecVal(lo, n), z3.BitVecVal(lo & ((1 << h) - 1), h), z3.Extract(h - 1, 0, x)))


def _neon_uqxtn(upper: bool):
    """UQXTN Vd.<Tb>, Vn.<Ta>: each source element (esize bytes) narrowed to half its width with unsigned
    saturation. UQXTN2 writes the narrowed elements to the upper half and keeps the lower half of Vd."""
    def impl(out_bytes: int, dest: z3.BitVecRef, src: z3.BitVecRef, esize: z3.BitVecRef | None = None) -> z3.BitVecRef:
        # The scalar form (UQXTN Bd, Hn) has no element-size operand: the source is one element.
        e = esize.as_long() if esize is not None else src.size() // 8
        narrowed = [_sat_narrow_unsigned(x) for x in _lanes(src, e)]
        if upper:
            narrowed = _lanes(z3.Extract(dest.size() // 2 - 1, 0, dest), e // 2) + narrowed
        return _join_lanes(narrowed, out_bytes, "NEON_uqxtn2" if upper else "NEON_uqxtn")
    return impl


def _packssdw(out_bytes: int, a: z3.BitVecRef, b: z3.BitVecRef) -> z3.BitVecRef:
    """PACKSSDW: the dwords of a, then those of b, each narrowed to a word with signed saturation."""
    return _join_lanes([_sat_narrow_signed(x) for x in _lanes(a, 4) + _lanes(b, 4)], out_bytes, "packssdw")


def _psubusw(out_bytes: int, a: z3.BitVecRef, b: z3.BitVecRef) -> z3.BitVecRef:
    """PSUBUSW: word-wise unsigned saturating subtract a - b."""
    return _uqsub_lanes(out_bytes, a, b, 2, "psubusw")


def _pshuflw(out_bytes: int, dest: z3.BitVecRef, src: z3.BitVecRef, imm: z3.BitVecRef) -> z3.BitVecRef:
    """PSHUFLW: the low four words picked from src's low four by 2-bit fields of imm; the high four copied."""
    words, k = _lanes(src, 2), imm.as_long()
    return _join_lanes([words[(k >> (2 * i)) & 3] for i in range(4)] + words[4:], out_bytes, "pshuflw")


USEROPS = {
    "NEON_umull": _widening_mul(signed=False),   # UMULL Vd.<2T>, Vn.<T>, Vm.<T> (lower halves)
    "NEON_smull": _widening_mul(signed=True),    # SMULL
    "NEON_uqsub": _neon_uqsub,                   # UQSUB (vector and scalar)
    "NEON_uqxtn": _neon_uqxtn(upper=False),      # UQXTN Vd.<Tb>, Vn.<Ta>
    "NEON_uqxtn2": _neon_uqxtn(upper=True),      # UQXTN2
    "packssdw": _packssdw,                       # x86 SSE2
    "psubusw": _psubusw,                         # x86 SSE2
    "pshuflw": _pshuflw,                         # x86 SSE2
}


# --------------------------------------------------------------------------- callees that break the convention

_CALLEE_SAVED_GPR = {"aarch64": tuple(f"x{i}" for i in range(19, 29)),
                     "x86_64": ("RBX", "RBP", "R12", "R13", "R14", "R15")}
SCAN_INSNS = 64                     # instructions scanned from a callee's entry
# A6b's margin below the stack pointer (Executor._assume_not_dead_stack): the red zone, where code may keep a local
# below sp. SysV x86-64 and Apple arm64 have 128 bytes; Linux arm64 (AAPCS64) has none: a signal handler may
# overwrite anything below sp there. Only before the path's first call: a call overwrites what lies below sp (an
# x86-64 call pushes its return address there), and clang and GCC use the red zone only in functions that make no
# calls, so after one nothing of the function's own is below sp.
def a6b_red(arch: Arch, apple: bool, called: bool) -> int:
    return 0 if called or not (arch.name == "x86_64" or apple) else 128

# Bytes below sp that the ABI keeps from signal handlers: SysV x86-64's red zone (GCC saves callee-saved registers
# there in leaf functions). AAPCS64 promises none on Linux, so none is assumed for aarch64.
_RED_ZONE = {"x86_64": 128}


def convention_breaks(arch: Arch, code: bytes, base: int, regs: dict | None = None,
                       stack_args: bool | None = None, misread: list | None = None) -> list[str]:
    """What a callee's code does, from its entry up to its first branch, call or return, that a function
    following the C calling convention never does (main review 5, F6; LLVM's machine outliner makes such
    fragments: OUTLINED_FUNCTION_N): loses the entry value of a callee-saved register (changes it while no
    stack slot of its own frame holds that value, or returns with it changed), or writes the caller's frame
    (memory at or above its entry stack pointer, past the return address on x86-64), or reads it when it takes
    no stack arguments. stack_args: whether the callee's signature declares stack arguments (None: no
    signature). Those live in the caller's frame and belong to the callee, so with stack_args nothing there
    counts; with None only writes do. The prover models every callee as a C function, so a call to such code is
    refused. Straight-line code only: a fragment with a branch before the break is not seen (no worse than
    before).

    Saves are followed by value, not by instruction pattern, so x86 push/pop, arm64 stp/ldp (pre-index, post-index
    and offset forms), str/ldr and mov to a stack slot all count. Each stack slot (an sp offset) remembers which
    register's entry value it holds; a later store over it, or sp moving above it (past the red zone), forgets
    it; a store through an sp-derived address whose offset is not known forgets every slot. A load from a slot
    brings the value back, so `pop` into another register moves the entry value there and does not restore the
    register it came from. At a call, slots below sp are forgotten (the callee may write them); at a return,
    every callee-saved register must hold its own entry value.

    misread: if given, gets decode_check's problems with the instructions the scan read (code LLVM decodes
    otherwise can hide a break: decode-check-review.md F2)."""
    regs = regs or register_table(arch)
    prog = Program(arch, code, base)
    sp = regs[arch.sp]
    saved_names = _CALLEE_SAVED_GPR.get(arch.name, ())
    csaved = {n: regs[n] for n in saved_names if n in regs}
    floor = 8 if arch.call_pushes_return else 0      # x86-64: [rsp] holds the return address
    red = _RED_ZONE.get(arch.name, 0)

    def key(vn):
        return (vn.space.name, vn.offset, vn.size)

    sp_key = key(sp)
    # Facts about varnodes (register facts persist across instructions, unique ones are dropped after each):
    off: dict = {sp_key: 0}          # varnode key -> the sp offset (from entry sp) it holds
    wild: set = set()                 # varnode keys holding an sp-derived value whose offset is not known
    entry: dict = {key(r): n for n, r in csaved.items()}   # varnode key -> callee-saved register whose entry value it holds
    consts: dict = {}                 # varnode key -> the constant it holds (arm64 `add sp, sp, #16` goes through one)
    # sp offset -> (size, entry-value register or None, sp offset or None, wild): what a stack slot holds
    slots: dict = {}
    escaped = False                   # an sp-derived value was stored where it is not followed: loads may return one
    ever_saved: set[str] = set()
    out: list[str] = []

    def overlap(k1, k2) -> bool:
        return k1[0] == k2[0] and k1[1] < k2[1] + k2[2] and k2[1] < k1[1] + k1[2]

    def forget(k):
        for d in (off, entry, consts):
            for kk in [kk for kk in d if overlap(kk, k)]:
                del d[kk]
        for kk in [kk for kk in wild if overlap(kk, k)]:
            wild.discard(kk)

    def off_of(vn):
        return None if vn is None or vn.space.name == "const" else off.get(key(vn))

    def is_sp(vn) -> bool:             # holds an sp-derived value (offset known or not)
        return vn is not None and vn.space.name != "const" and (key(vn) in off or key(vn) in wild)

    def const(vn):
        if vn.space.name != "const":
            return consts.get(key(vn))
        return vn.offset if vn.offset < 1 << 63 else vn.offset - (1 << 64)

    def kill_slots(lo, hi):
        for a in [a for a, s in slots.items() if a < hi and lo < a + s[0]]:
            del slots[a]

    def held(n) -> bool:               # n's entry value is still somewhere it can be restored from
        if entry.get(key(csaved[n])) == n:
            return True
        return any(t == n and a + s <= 0 for a, (s, t, _, _) in slots.items())

    def check(at, returning=False):
        for n, r in csaved.items():
            if returning:
                if entry.get(key(r)) != n:
                    out.append(f"returns with callee-saved {n} changed, at {at:#x} ({prog.disasm(at)})")
                    return
            elif not held(n):
                why = ("while no stack slot holds its entry value (its saved copy was overwritten or freed)"
                       if n in ever_saved else "without saving it")
                out.append(f"changes callee-saved {n} {why}, at {at:#x} ({prog.disasm(at)})")
                return

    addr = base
    for _ in range(SCAN_INSNS):
        if not prog.contains(addr):
            break
        try:
            insn = prog.insn(addr)
        except Unsupported:
            break
        stop = returning = False
        for op in insn.ops:
            o, ins, out_vn = op.opcode, op.inputs, op.output
            if o in (OP.BRANCH, OP.CBRANCH, OP.BRANCHIND, OP.CALL, OP.CALLIND, OP.RETURN):
                if o in (OP.CALL, OP.CALLIND):    # the callee may write anything below sp
                    kill_slots(-(1 << 64), off[sp_key])
                returning = o == OP.RETURN
                stop = True
                break
            v_off, v_wild, v_entry, v_const = None, False, None, None    # what the op's output holds
            if o == OP.COPY:
                v_off, v_entry, v_const = off_of(ins[0]), entry.get(key(ins[0])), const(ins[0])
                v_wild = is_sp(ins[0]) and v_off is None
            elif o in (OP.INT_ADD, OP.INT_SUB) and any(is_sp(i) for i in ins):
                b, c = off_of(ins[0]), const(ins[1])
                if o == OP.INT_ADD and b is None:        # x86 [rsp + 8] lifts as INT_ADD 0x8, RSP
                    b, c = off_of(ins[1]), const(ins[0])
                if b is not None and c is not None:
                    v_off = b + c if o == OP.INT_ADD else b - c
                else:
                    v_wild = True
            elif o == OP.LOAD:
                a = off_of(ins[1])
                if a is not None and a >= floor and stack_args is False:
                    out.append(f"reads the caller's stack frame (sp{a:+d} at entry) at {addr:#x} ({prog.disasm(addr)})")
                s = slots.get(a) if a is not None else None
                if s is not None and s[0] == out_vn.size:
                    v_entry, v_off, v_wild = s[1], s[2], s[3]
                elif escaped or any((y[2] is not None or y[3]) and (
                        a is None and is_sp(ins[1]) or a is not None and x < a + out_vn.size and a < x + y[0])
                        for x, y in slots.items()):
                    v_wild = True                       # may read back an sp-derived value
            elif o == OP.STORE:
                a, val = off_of(ins[1]), ins[2]
                if a is not None:
                    if a >= floor and not stack_args:
                        out.append(f"writes the caller's stack frame (sp{a:+d} at entry) at {addr:#x} "
                                   f"({prog.disasm(addr)})")
                    kill_slots(a, a + val.size)
                    t = entry.get(key(val))
                    if t is not None and val.size != csaved[t].size:
                        t = None
                    if t is not None or is_sp(val):
                        slots[a] = (val.size, t, off_of(val), is_sp(val) and off_of(val) is None)
                    if t is not None:
                        ever_saved.add(t)
                else:
                    if is_sp(ins[1]) or escaped:          # may land on any slot
                        slots.clear()
                    if is_sp(val):
                        escaped = True
            elif any(is_sp(i) for i in ins):
                v_wild = True
                if o == OP.CALLOTHER and out_vn is None:  # a user op with an sp-derived operand may write memory
                    slots.clear()
                    escaped = True
            if out_vn is not None:
                k = key(out_vn)
                if out_vn.space.name == "register" and overlap(k, sp_key):
                    if k != sp_key or v_off is None:
                        stop = True                       # sp no longer known: stop following the frame
                        break
                    off[sp_key] = v_off
                    continue
                forget(k)
                if v_off is not None:
                    off[k] = v_off
                elif v_wild:
                    wild.add(k)
                if v_entry is not None:
                    entry[k] = v_entry
                if v_const is not None:
                    consts[k] = v_const
        if not out:
            kill_slots(-(1 << 64), off[sp_key] - red)     # freed: sp moved above them (past the red zone)
            check(addr, returning)
        if stop or out:
            break
        for d in (off, entry, consts):
            for kk in [kk for kk in d if kk[0] == "unique"]:
                del d[kk]
        for kk in [kk for kk in wild if kk[0] == "unique"]:
            wild.discard(kk)
        addr += insn.length
    if misread is not None:
        from drdoom import decode_check
        misread.extend(decode_check.check_programs([prog])[0])
    return out
