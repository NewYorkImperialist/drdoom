"""Tail-jump targets: does the code a tail call jumps to depend on state the tail call does not compare?

At a jump out of the function (a tail call) equiv compares only what a call passes: the target, the argument
registers at their declared widths (AL for a variadic callee, the vector argument registers, arm64 x8), every
memory byte outside the jumper's stack window (with the x86-64 return address and the stack arguments above
it), the callee-saved registers, the stack pointer, DF (x86-64) and x30 (arm64). It never looks at what the
target does next. That is sound only if the target reads nothing else: not the registers no call passes
(`LEFTOVER_REGS`, the bytes of a vector register above its argument part, the argument registers past those a
signature declares), and not the jumper's dead stack frame below the stack pointer. At a jump to code that never
returns equiv compares no callee-saved register and no return address (A12), so there those are leftovers too
(symex.noreturn_jump_leftovers). The same holds at a CALL to code that never returns, and there the caller's
frame is still allocated: `check`'s depth enters the code below the caller's entry stack pointer, with that frame
(and the x86-64 return address) in the stack window, leftovers as well (red team residuals F1). The two versions
make that call at different stack pointers, so what the code reads through its stack pointer above its entry,
past the stack arguments its signature declares, is a leftover too (review-call-noreturn N2).

`check` asks Z3 exactly that. It runs the target's code twice with equiv's own executor, from entry states that
agree on everything compared and differ in everything else (the leftover register bytes and every byte of the
stack window below the entry stack pointer are fresh in the second run), and asks equiv's Differ whether the
two runs can differ in anything compared at a return: calls and what each callee sees, the exit kind, the
result at the jumper's declared width, the callee-saved registers, sp, DF, memory outside the window. The
target's own tail jumps go back through the caller's call_refusal, so a chain of tail calls is checked link
by link. No second model of the machine: the same lifting, memory and callee model as the main proof (A1-A11).

verify.Pair uses it in two ways (assumption A17 in equiv.py):
  * a real function entry (`Pair._function_entry`: a function symbol at exactly that address, or with no symbol
    there the entry of a function in Ghidra's list that lies in no other function's body, whose A17 line says
    so) is trusted to behave like the C function it is, as A4 and A10 trust every called function. `check` runs first with a small budget (REFUTER) as a refuter only:
    "depends" refuses the tail call; "independent" or "undecided" accepts it, under A17 when undecided.
  * any other code in the binary (no symbol: GCC's cold parts in a stripped binary) must be proven
    "independent" within FULL's budget, or the tail call is refused.
"""

from __future__ import annotations

import dataclasses
import hashlib
import time
from dataclasses import dataclass

import z3

from drdoom import equiv
from drdoom.arch import Arch
from drdoom.symex import (_CALL_CLOBBERED, OP, FrameEscape, Inputs, Program, ReservedRead, Signature, Unsupported,
                          budget, noreturn_jump_leftovers, register_table, simplify, sp_offset)

# Registers a C function finds holding its caller's leftovers: caller-saved and no argument, and every other
# register a call clobbers (_CALL_CLOBBERED; the SVE bytes above q0-q31 in leftover_bytes). R10 and x18 too: the
# static chain is compared at no tail call, and a C function never reads it (merge4-redteam F5). Not arm64 x8:
# a tail call compares it, or labels it ("x8"); nor the vector argument registers, compared at tail calls.
# arm64 nzcv is the flags read whole (`mrs x0, nzcv`, sysreg3-rereview4 F10): the executor doesn't model it, so
# a read of it before a write is a read of the jumper's flags (_LeftoverRead).
LEFTOVER_REGS = {
    "x86_64": ("RAX", "R10", "R11", "CF", "PF", "AF", "ZF", "SF", "OF", *(f"ZMM{i}" for i in range(8, 32)),
               *(n for n in _CALL_CLOBBERED["x86_64"] if not n.startswith("ZMM"))),
    "aarch64": (*(f"x{i}" for i in range(9, 19)), "NG", "ZR", "CY", "OV", *(f"q{i}" for i in range(16, 32)),
                *_CALL_CLOBBERED["aarch64"], "nzcv"),
}
_LEFT = "which its jumper left there (no call passes it)"
_DEAD_STACK = "the jumper's dead stack below its entry stack pointer"
_CALLER_FRAME = ("its caller's stack frame (with the return address on x86-64), which a call compares only where "
                 "a pointer to it or a stack argument its signature declares is passed, or the dead stack below it")
_SP = ("its stack pointer, and its stack above its entry past the stack arguments its signature declares (its "
       "caller's frame and what lies above it), which the two versions' calls leave at different addresses")
_RELOCATED = ("addresses in its own stack frame that it hands a callee, which differ between the two versions as "
              "numbers (they call it at different stack pointers)")


def leftover_bytes(arch: Arch, regs: dict, variadic: bool, nargs: int | None, junk: tuple = (),
                   narrow: tuple = ()) -> dict[int, str]:
    """Register byte -> what it holds at the target's entry, for every byte a tail call does not compare.
    variadic: AL is the vector-register count (compared). nargs: argument registers past this many are not
    compared either (None: all are). junk: argument registers (integer, vector, x8) holding what an earlier call
    of the jumper left there, which the tail call may leave uncompared (symex._tail_junk); at a jump to code that
    never returns also the registers equiv compares only at an ordinary tail call (symex.noreturn_jump_leftovers:
    the callee-saved registers, arm64 d8-d15 and x30). narrow: (argument register, n) for each argument register
    the tail call compares only in its low n bytes (a declared argument narrower than the register, or none
    declared there), whose other bytes are leftovers too (verify.Pair._narrow_args, red team cert-3 T2)."""
    out: dict[int, str] = {}
    for n in LEFTOVER_REGS[arch.name]:
        r = regs[n]
        lo = r.offset + (1 if n == "RAX" and variadic else 0)     # AL: a variadic callee's vector count
        out.update({b: f"{n}, {_LEFT}" for b in range(lo, r.offset + r.size)})
    if arch.name == "x86_64":                                    # above the 16 bytes of an XMM argument
        for i in range(8):
            r = regs[f"ZMM{i}"]
            out.update({b: f"YMM{i}, {_LEFT}" for b in range(r.offset + 16, r.offset + r.size)})
    else:
        for i in range(8, 16):                                   # q8-q15 keep only their low 64 bits
            r = regs[f"q{i}"]
            out.update({b: f"q{i}, {_LEFT}" for b in range(r.offset + 8, r.offset + 16)})
        for i in range(32):                                      # SVE: the bytes of z0-z31 above q0-q31
            z, q = regs[f"z{i}"], regs[f"q{i}"]
            out.update({b: f"z{i}, {_LEFT}" for b in range(z.offset + q.size, z.offset + z.size)})
    for n in arch.arg_regs[nargs or 0:] if nargs is not None else ():
        r = regs[n]
        out.update({b: f"{n}, an argument register past those its signature declares"
                    for b in range(r.offset, r.offset + r.size)})
    kept = set(noreturn_jump_leftovers(arch))
    for n in junk:
        r = regs[n]
        what = (f"{n}, which its jumper left there (a jump to code that never returns compares no callee-saved "
                "register or return address)" if n in kept else
                f"{n}, which holds what an earlier call of its jumper left there (not compared at the tail call)")
        out.update({b: what for b in range(r.offset, r.offset + r.size)})
    for n, w in narrow:
        r = regs[n]
        what = (f"{n} above its low {w} byte(s), which the tail call does not compare (the argument the target's "
                "signature declares there is narrower)" if w else
                f"{n}, an argument register past those its signature declares")
        out.update({b: what for b in range(r.offset + w, r.offset + r.size) if b not in out})
    return out


@dataclass(frozen=True)
class Budget:
    """Limits of one check. Steps, paths and z3 work decide; the wall clock is a backstop (`backstop` in the
    outcome's stats when it fired)."""
    loop_bound: int
    max_steps: int
    max_paths: int
    path_work: int          # z3 units for all branch checks of one run together
    rlimit: int             # the final query's work budget
    wall_s: float           # both runs and the query together
    cuts_ok: bool           # paths cut at the loop bound are left out (a refuter); else undecided


# A refuter for function entries: small enough that a big target costs seconds, not minutes (zlib's compress2,
# crc32_z, adler32_z and deflateReset all end undecided here). Its answer can only refuse.
REFUTER = Budget(loop_bound=1, max_steps=20_000, max_paths=32, path_work=20_000_000, rlimit=20_000_000,
                 wall_s=120.0, cuts_ok=True)
# A proof for code that is not a function entry: a cold part is short; past this the tail call is refused.
FULL = Budget(loop_bound=4, max_steps=20_000, max_paths=256, path_work=200_000_000, rlimit=200_000_000,
              wall_s=120.0, cuts_ok=False)

INDEPENDENT, DEPENDS, UNDECIDED = "independent", "depends", "undecided"

# The stack window below the target's entry stack pointer (symex.Inputs' default stack_max); a target entered by
# a call gets its caller's frame on top of it (check's depth).
WINDOW = 0x10000


@dataclass
class Outcome:
    verdict: str            # INDEPENDENT, DEPENDS or UNDECIDED
    why: str = ""           # DEPENDS: what differs and on what; UNDECIDED: why there is no answer
    stats: dict = dataclasses.field(default_factory=dict)
    # INDEPENDENT with nothing left out: no path cut, no frame byte or declaration-based comparison skipped (a
    # refuter's INDEPENDENT may leave those out). Then it is a proof, and needs no assumption.
    exact: bool = False


def code_hash(code: bytes, parts=()) -> str:
    """sha256 of the target's bytes and its split-off parts' (the cache key, and the certificate's A17 line)."""
    h = hashlib.sha256(code)
    for a, d in parts:
        h.update(a.to_bytes(8, "little") + hashlib.sha256(d).digest())
    return h.hexdigest()


class _SplitInputs:
    """The second run's inputs: every input of `base` (memory outside the window, callee results, the compared
    registers) except the leftover register bytes and the stack window's initial contents, which are fresh.

    called (a target entered by a call, check's depth): the second run has a stack pointer of its own, `sp0`
    (ni_sp0, as free as A2 lets it be), and its own window below it; both runs' windows are fresh in it, memory
    elsewhere is shared, and `args(rel)` says which bytes at rel above the entry are declared stack arguments:
    those hold the first run's bytes at the same place above its own entry (review-call-noreturn N2)."""

    def __init__(self, base: Inputs, fresh: set[int], called: bool = False, depth: int = 0, args=None):
        self._base = base
        self._fresh = fresh
        self._mine: dict[int, z3.BitVecRef] = {}
        self.window = z3.Array("ni_window", z3.BitVecSort(64), z3.BitVecSort(8))
        self.sp0 = z3.BitVec("ni_sp0", 64) if called else base.sp0
        a = z3.BitVec("ni_a", 64)
        inside = self.in_stack_window(a)
        if called:
            inside = z3.Or(inside, base.in_stack_window(a))
        expr = z3.If(inside, z3.Select(self.window, a), z3.Select(base.mem0, a))
        self.mem_templates = [(a, inside)]      # (Executor._picks_only: where a read lands, not what it holds)
        if called and args is not None:
            rel = a - (self.sp0 - depth)
            expr = z3.If(args(rel), z3.Select(base.mem0, base.sp0 - depth + rel), expr)
            self.mem_templates.append((a, args(rel)))
        self.mem0 = z3.Lambda([a], expr)

    def in_stack_window(self, a: z3.BitVecRef) -> z3.BoolRef:
        return z3.And(z3.ULE(self.sp0 - self._base.stack_max, a), z3.ULT(a, self.sp0))

    def reg_byte(self, off: int) -> z3.BitVecRef:
        if off in self._fresh:
            if off not in self._mine:
                self._mine[off] = z3.BitVec(f"ni_regbyte_{off:x}", 8)
            return self._mine[off]
        return self._base.reg_byte(off)

    def __getattr__(self, name):
        return getattr(self._base, name)


class _OutOfBudget(Exception):
    pass


class _LeftoverRead(Exception):
    """The target reads a leftover register the executor does not model (an AVX-512 mask, say) before writing
    it: its outcome depends on what its jumper left there."""


def _executor(second: bool, deadline: float, path_work: int, left: dict[int, str], code_end: int | None,
              depth: int | None = None, sp_reg=None):
    class _Run(equiv._Executor):
        """One run of the target. Both runs execute the same original code, so A6 holds of the second run's
        accesses as of the first's (the executor states A6 only for tag "A"). The budget is enforced here.
        code_end (a refuter): an indirect jump that can leave the code, through a pointer in writable memory,
        say (sysreg3-rereview4 F7: `push r11; jmp *gp`), is taken as a tail call to that pointer and compared
        like one, instead of being refused as an unbounded jump; the targets inside the code are not followed,
        so it counts as a cut (no exact answer: it can only refuse).

        depth (not None: entered by a call, check's depth): the run enters `depth` bytes below its inputs' sp0
        (the second run's own, _SplitInputs)."""
        frame_seen_from_above = False   # an address above the entry sp points at what the jumper left

        opaque = 0
        entry_depth = depth or 0
        called_depth = depth
        concrete_trips = 0          # cut at the loop bound like any loop (symex CONCRETE_TRIPS: main proofs only)

        def _indirect(self, st, insn, target, tail):
            if code_end is not None and tail and self._moved is None:
                t = simplify(self._addr64(target))
                if not z3.is_bv_value(t):
                    s = budget(z3.Solver(), 2_000_000, max(1, int((deadline - time.monotonic()) * 1000)))
                    s.add(*st.cond, *self.assume, *self.inputs.facts,     # (read-only bytes stated so far: G12)
                          z3.Or(z3.ULT(t, self.p.base), z3.UGE(t, code_end)))
                    if s.check() == z3.sat:
                        self.opaque += 1
                        return ("exit", self._leave(st, t))
            return super()._indirect(st, insn, target, tail)

        def step(self, st, insn, op):
            if time.monotonic() > deadline:
                raise _OutOfBudget("the wall-clock backstop fired")
            try:
                return super().step(st, insn, op)
            except ReservedRead as e:
                # Apple's x18: what the jumper left there, or whatever the kernel put there since. Either way the
                # outcome may depend on it, so refused rather than left undecided (and trusted under A17).
                raise _LeftoverRead(f"x18, which its jumper left there or the kernel zeroed ({e})") from e
            except Unsupported as e:
                # An instruction the executor does not model (an SVE op, say) that is passed a leftover its path
                # has not written: what it does with the jumper's value is unknown, so count it as a read of it
                # (refusing; an unsupported op on anything else stays undecided).
                if op.opcode == OP.CALLOTHER:
                    for vn in op.inputs[1:]:
                        if self._space(vn) != "register":
                            continue
                        for o in range(vn.offset, vn.offset + vn.size):
                            if o in left and o not in st.regs and not (
                                    st.lazy_clobber is not None and o in self._lazy_clobbered):
                                raise _LeftoverRead(f"{left[o].split(',')[0]}, which its jumper left there (no call "
                                                    f"passes it), with an instruction the prover does not model "
                                                    f"({e})") from e
                raise

        def _entry_byte(self, o):
            if depth is not None and sp_reg.offset <= o < sp_reg.offset + sp_reg.size:
                # Entered by a call `depth` bytes below sp0 (check's depth): the stack pointer at entry.
                i = o - sp_reg.offset
                return z3.Extract(8 * i + 7, 8 * i, self.inputs.sp0 - depth)
            if o not in self._entry_readable and o in left:
                raise _LeftoverRead(f"{left[o].split(',')[0]}, which its jumper left there (no call passes it)")
            return super()._entry_byte(o)

        def _path_check(self, s):
            if self.feasible_units >= path_work:
                raise _OutOfBudget(f"branch checks used up {path_work:,} z3 units")
            s.set("timeout", max(1, int((deadline - time.monotonic()) * 1000)))
            return super()._path_check(s)

        if second:
            def _assume_outside_frame(self, st, addr, n=1):
                tag, self.tag = self.tag, "A"
                try:
                    return super()._assume_outside_frame(st, addr, n)
                finally:
                    self.tag = tag
    return _Run


class _Differ(equiv.Differ):
    """equiv's Differ between the two runs. refuting: a frame byte a callee can see is not counted as different
    when neither run wrote it (stale bytes of the window) or when it holds the jumper's RAX untouched in both
    (clang's `push rax` stack adjustment): compiled C reads neither. Only a refuter may leave them out; its
    answer can only refuse."""

    def __init__(self, inputs: Inputs, second: _SplitInputs, arch: Arch, sig: Signature, tail_rax, refuting: bool,
                 saved: tuple = (), who: str = "jumper"):
        super().__init__(inputs, arch, sig, tail_rax)
        self._second = second
        self._refuting = refuting
        self.saved = saved              # registers kept in the frame untouched count as stale (_rax_untouched)
        self.who = who                  # "jumper", or "caller" for code entered by a call (check's depth)
        self.dropped: list = []         # the frame-byte parts left out of the last parts() (refuting)
        # What each part left out of the last parts() holds, by its name (dropped and "stack" twins): the
        # certificate's A17 line says what was left out (red team residuals F2).
        self.reasons: dict[str, str] = {}
        # Entered by a call: the second run has a stack pointer of its own (_SplitInputs), so stack addresses are
        # compared as places relative to each run's own (review-call-noreturn N2).
        self._called = not second.sp0.eq(inputs.sp0)

    def mem_differs(self, ma, mb, probe):
        if not self._called:
            return super().mem_differs(ma, mb, probe)
        return z3.And(z3.Not(self.inputs.in_stack_window(probe)), z3.Not(self._second.in_stack_window(probe)),
                      ma.byte(probe) != mb.byte(probe))

    def _relocated(self, wa, wb) -> bool:
        """Whether the 8-byte words wa (first run) and wb (second run) are the same stack address relative to each
        run's own entry stack pointer (sp0 + c in both, one c): a stack address of its own the target stored, which
        the other version has at its own place. Not any other function of the stack pointer."""
        if not self._called:
            return False
        sp0, sp1 = self.inputs.sp0, self._second.sp0
        c = simplify(z3.substitute(wa, (sp0, z3.BitVecVal(0, 64))))
        if not z3.is_bv_value(c):
            return False
        for w, s in ((wa, sp0), (wb, sp1)):
            if simplify(w - s).eq(c):
                continue
            q = budget(z3.Solver(), 200_000, 1000)
            q.add(w != s + c)
            if q.check() != z3.unsat:
                return False
        return True

    def _frame_pointer_parts(self, k, i, ca, cb, declared, what=""):
        out = super()._frame_pointer_parts(k, i, ca, cb, declared, what)
        if self._called and ca is not None and ca == cb:
            # The same place in each run's frame, which the two versions have at different addresses: a callee
            # that takes the address for a number sees two numbers. Only a refuter leaves that out (A17).
            name = f"call {k} {what or f'argument {i}'}: an address in its own stack frame (entry sp{ca:+d})"
            if not self._refuting:
                return out + [(name, z3.BoolVal(True))]
            self.dropped.append((name, z3.BoolVal(True)))
            self.reasons[name] = _RELOCATED
        return out

    def parts(self, pa, pb):
        self.dropped = []
        self.reasons = {}
        return super().parts(pa, pb)

    def _reason(self, kind: str) -> str:
        """What a byte left out holds, as _unstale's kind names it."""
        if kind == "stale":
            return "frame bytes it never wrote"
        if kind == "relocated":
            return _RELOCATED
        if kind == "RAX":
            return (f"its {self.who}'s RAX, which it stored in its frame untouched (clang's `push rax`), where a "
                    "callee may see it")
        if kind == self.arch.link_reg:
            return (f"its {self.who}'s {kind} (the return address), which it saved in its frame untouched, where a "
                    "callee may see it")
        return (f"its {self.who}'s {kind}, a callee-saved register it saved in its frame untouched, where a callee "
                "may see it")

    def _parts(self, pa, pb):
        out = super()._parts(pa, pb)
        if self._called:
            # The stack pointer at an exit, relative to each run's own entry one.
            sp = self.arch.sp
            name = f"callee-saved {sp}"
            out = [(n, (pa.regs[sp] - self.inputs.sp0) != (pb.regs[sp] - self._second.sp0) if n == name else c)
                   for n, c in out]
        if pa.kind == pb.kind and pa.kind in ("tailcall", "return"):
            out.extend(self._exit_stack_parts(pa, pb))
        return out

    def _exit_stack_parts(self, pa, pb):
        """The window bytes at and above the stack pointer at an exit: where the next code finds its return
        address (x86-64) and stack arguments (sysreg3-rereview4 F7: `push r11; jmp *slot`). Both runs exit with
        the same stack pointer (compared), but these bytes are not memory the Differ compares."""
        sp = self.arch.sp
        d = sp_offset(pa.regs[sp], self.inputs.sp0)
        if d is None or d < -4096:
            return [("stack pointer at the exit (not a known offset from the entry one)", z3.BoolVal(True))]
        sp0, sp1 = self.inputs.sp0, self._second.sp0
        return [(f"stack below the entry stack pointer at the exit (entry sp{x:+d})",
                 pa.mem.byte(sp0 + x) != pb.mem.byte(sp1 + x)) for x in range(d, 0)
                if not simplify(pa.mem.byte(sp0 + x)).eq(simplify(pb.mem.byte(sp1 + x)))]

    def _unstale(self, a, va, vb, b=None, reloc=False):
        """The two runs' bytes at address `a` (the second run's at `b`: its own stack, entered by a call) with the
        window's initial byte there made one value in both runs (stale bytes of the window: neither run wrote
        them), and whether they are then equal ("stale"), hold the jumper's RAX, or a saved register, untouched
        (its name: clang's `push rax`), or bytes of a stack address at the same place in each run's own stack
        (reloc, from _relocated: "relocated"), else ""."""
        b = a if b is None else b
        m = z3.BitVec(f"ni_stale_{a}", 8)
        pairs = [(simplify(z3.Select(self.inputs.mem0, a)), m), (simplify(z3.Select(self._second.window, b)), m),
                 (z3.Select(self._second.mem0, b), m), (simplify(z3.Select(self._second.mem0, b)), m)]
        pairs = list({p[0].get_id(): p for p in pairs}.values())
        sa, sb = simplify(z3.substitute(va, *pairs)), simplify(z3.substitute(vb, *pairs))
        if sa.eq(sb):
            return sa, sb, "stale"
        kind = self._rax_untouched(va, vb)
        return sa, sb, kind or ("relocated" if reloc else "")

    def _result_twins(self, pa, pb, out):
        """equiv's Differ leaves out a void callee's "result" twin when the register held RAX at entry: the
        caller's junk, which no compiler keeps. Here RAX at entry is the jumper's leftover, the very thing under
        test (a target that calls a void function and then returns RAX hands back what its jumper left, if the
        callee leaves RAX alone), so the skip is off. Refuting, such a twin is counted when the callee is
        declared to return nothing: the pre-call values differ only through a leftover, and compiled C reads no
        result of a void callee. (After a callee with no signature it stays a twin: `return g(x)` reads g's
        result; the refuter is then not exact, so a function entry rests on A17.)"""
        named = self.inputs.named
        self.inputs.named = {k: v for k, v in named.items() if k != "RAX"}
        n = len(self.twins)
        try:
            super()._result_twins(pa, pb, out)
        finally:
            self.inputs.named = named
        if self._refuting:
            for t in self.twins[n:]:
                k = int(t.detail.split(":", 1)[0].removeprefix("call ")) if t.key == "result" else None
                sig = pa.events[k].sig if k is not None and k < len(pa.events) else None
                if sig is not None and not sig.ret_bytes and not sig.float_ret and not sig.sret:
                    out.append((t.detail, t.cond))

    def _stack_parts(self, k, ea, eb):
        """Refuting: a stack slot above the stack pointer at a call that the Differ leaves out (Twin "stack":
        the callee is taken to have no stack arguments) is counted where it holds something other than stale
        window bytes or the jumper's RAX untouched: compiled C stores there only values it has, so a leftover
        found there (sysreg3-rereview4 F7: `sub rsp, 8; push r11; call g7`, g7's seventh argument) is one the
        target hands on."""
        n = len(self.twins)
        out = super()._stack_parts(k, ea, eb)
        if not self._refuting or eb.stack_at is None:
            return out
        # The same for a slot compared outright (the target passes on its own last argument register, by the
        # signature it is checked with, so the callee may take stack arguments): a slot holding only stale window
        # bytes or the jumper's RAX untouched (clang's `push rax` that realigns the stack: deflateReset's, coverage
        # gap G8) is left out, any other value is still counted.
        undeclared = [(w, c) for w, c in out if w.startswith(f"call {k} stack argument ") and w.endswith(" (undeclared)")]
        slots = [(w, int(w.split("stack argument ", 1)[1].split(" ", 1)[0]), c) for w, c in undeclared]
        slots += [(t.detail, int(t.detail.split("stack slot ", 1)[1].split(" ", 1)[0]), None)
                  for t in self.twins[n:] if t.key == "stack"]
        out = [(w, c) for w, c in out if not any(w is u for u, _ in undeclared)]
        for name, slot, whole in slots:
            compared = whole is not None
            diffs = []
            kinds = []
            reloc = self._relocated(ea.mem.load(simplify(ea.stack_at + 8 * slot), 8),
                                    eb.mem.load(simplify(eb.stack_at + 8 * slot), 8))
            for i in range(8):
                aa, ab = simplify(ea.stack_at + 8 * slot + i), simplify(eb.stack_at + 8 * slot + i)
                va, vb = ea.mem.load(aa, 1), eb.mem.load(ab, 1)
                if va.eq(vb):
                    continue
                same = aa.eq(ab) or (self._called and sp_offset(aa, self.inputs.sp0) is not None
                                     and sp_offset(aa, self.inputs.sp0) == sp_offset(ab, self._second.sp0))
                sa, sb, stale = self._unstale(aa, va, vb, ab, reloc) if same else (va, vb, "")
                if not stale:
                    diffs.append(sa != sb)
                else:
                    kinds.append(stale)
            if kinds and not diffs:
                if compared:
                    self.dropped.append((name, whole))
                self.reasons[name] = "; ".join(dict.fromkeys(self._reason(k_) for k_ in kinds))
            if diffs:
                out.append((name if compared else
                            f"call {k} stack slot {slot} above the stack pointer (a value handed on there)",
                            z3.Or(*diffs)))
        return out

    def _frame_parts(self, k, ea, eb):
        if ea.frame is not None and eb.frame is not None and ea.frame[0] == eb.frame[0] and \
                ea.frame[2] != eb.frame[2]:
            # equiv.Differ calls the whole frame different when the two versions keep callee-saved registers in
            # different slots (a register-save layout difference between two programs, which no counterexample
            # can show). Here both runs run the same code, and the slots are found by content (symex
            # _visible_frame: bytes of the entry register symbols): the second run's leftover registers are fresh
            # symbols of their own, so its saved slots are never found and the sets differ for every frame that
            # saves one, at a call that compares none (compiled C's `push rbx` before handing vdprintf a va_list
            # into the frame). The sets only name differences; every byte of the frame is still compared below,
            # and a saved register's bytes are left out only by a refuter, under A17, as for any frame.
            eb = dataclasses.replace(eb, frame=(eb.frame[0], eb.frame[1], ea.frame[2]))
        out = super()._frame_parts(k, ea, eb)
        if not self._refuting or ea.frame is None or eb.frame is None:
            return out
        lo = ea.frame[0]
        sp0 = self.inputs.sp0
        stale = {}
        # Stack addresses of its own stored in the frame, word by word (8-byte aligned, as sp0 is).
        reloc = set()
        if self._called:
            ba, bb = dict(zip(range(lo, 0), ea.frame[1])), dict(zip(range(lo, 0), eb.frame[1]))
            for w in range(-((-lo) // 8) * 8 if lo % 8 else lo, 0, 8):
                xs = range(w, w + 8)
                if all(x in ba for x in xs) and any(not ba[x].eq(bb[x]) for x in xs) and self._relocated(
                        z3.Concat(*[ba[x] for x in reversed(xs)]), z3.Concat(*[bb[x] for x in reversed(xs)])):
                    reloc.update(xs)
        for x, va, vb in zip(range(lo, 0), ea.frame[1], eb.frame[1]):
            if va.eq(vb):
                continue
            kind = self._unstale(simplify(sp0 + x), va, vb, simplify(self._second.sp0 + x), x in reloc)[2]
            if kind:
                stale[f"stack frame byte at entry sp{x:+d}"] = kind
        if not stale:
            return out
        keep = [(k_, c) for k_, c in out if not any(k_.endswith(n) for n in stale)]
        for k_, c in out:
            n = next((n for n in stale if k_.endswith(n)), None)
            if n is not None:
                self.dropped.append((k_, c))
                self.reasons[k_] = self._reason(stale[n])
        return keep

    def _rax_untouched(self, va, vb) -> str:
        """The leftover register the two runs' bytes are the same byte of, untouched ("" if none): the jumper's
        RAX (x86-64), or, at a jump to code that never returns, a callee-saved register or x30 (`saved`), which
        compiled C stores in its frame to keep it (`push rbx`, `stp x29, x30, [sp, #-16]!`)."""
        names = (["RAX"] if self.arch.name == "x86_64" else []) + list(self.saved)
        va, vb = simplify(va), simplify(vb)
        for n in names:
            r = self.inputs.regs[n]
            for i in range(r.size):
                if va.eq(simplify(self.inputs.reg_byte(r.offset + i))):
                    return n if vb.eq(simplify(self._second.reg_byte(r.offset + i))) else ""
        return ""


def check(arch: Arch, code: bytes, base: int, sig: Signature, callee_sigs: dict, *, parts=(),
          nargs: int | None = None, variadic: bool = False, rodata=(), readonly=None, images=None,
          call_refusal=None, ends=None, apple: bool = False, tail_rax=None, share_rax: bool = False,
          limits: Budget = FULL, program: Program | None = None, junk: tuple = (), narrow: tuple = (),
          depth: int | None = None, stack_args: tuple = ()) -> Outcome:
    """Whether the code at `base` (`code`, with its split-off `parts`), entered by a tail call, behaves as a
    function of what the tail call compares. sig: the JUMPER's signature (what equiv compares at its return);
    nargs, variadic, junk, narrow: as leftover_bytes. share_rax: RAX is compared at the tail call too (equiv.check's
    tail_rax): all of it is shared. tail_rax: the same question about the target's own tail calls.

    depth: the code is entered this many bytes below the caller's entry stack pointer (sp0), as by a call to code
    that never returns (symex._call; red team residuals F1): the caller's frame between, and on x86-64 the return
    address the call pushed at the bottom of it, are in the stack window, so leftovers too (fresh in the second
    run). None: a tail call at sp0. The window is WINDOW bytes below the entry plus `depth`, so the caller's frame
    is in it at any depth. The two versions call the target at different depths, so its stack pointer, and
    whatever it reads or writes through it, is at a different address in each: the second run gets a stack
    pointer of its own (a free symbol under A2, with its own window, _SplitInputs), memory elsewhere is shared,
    and stack addresses are compared as places relative to each run's own (a target handing a callee one is
    left out only by a refuter: A17). The stack arguments `stack_args` declares (the target's signature: each
    one's width in bytes, in 8-byte slots above the return address), which equiv compares at the call relative
    to the stack pointer, hold the same bytes in both runs relative to each one's entry (review-call-noreturn N2).

    Both runs read the code as SLEIGH does. Every instruction they lifted, whatever the answer (a run that stopped
    early included), is cross-checked against LLVM's decoder (decode_check); a problem is DEPENDS, with a `why`
    that starts with decode_check.REASON: on bytes the CPU runs otherwise the runs may miss a read of the jumper's
    state (a doubled 0x66 that writes only AX where SLEIGH writes EAX: decode-check-review.md F2)."""
    from drdoom import decode_check
    prog_a = program or Program(arch, code, base, parts)
    prog_b = Program(arch, code, base, parts)
    out = _check(arch, code, base, sig, callee_sigs, parts=parts, nargs=nargs, variadic=variadic, rodata=rodata,
                 readonly=readonly, images=images, call_refusal=call_refusal, ends=ends, apple=apple,
                 tail_rax=tail_rax, share_rax=share_rax, limits=limits, prog_a=prog_a, prog_b=prog_b, junk=junk,
                 narrow=narrow, depth=depth, stack_args=stack_args)
    misread = sorted({p.addr: p for ps in decode_check.check_programs([prog_a, prog_b]) for p in ps}.values(),
                     key=lambda p: p.addr)
    if misread:
        return Outcome(DEPENDS, decode_check.reason(misread), out.stats)
    return out


def _check(arch: Arch, code: bytes, base: int, sig: Signature, callee_sigs: dict, *, parts, nargs, variadic,
           rodata, readonly, images, call_refusal, ends, apple, tail_rax, share_rax, limits: Budget,
           prog_a: Program, prog_b: Program, junk: tuple, narrow: tuple = (), depth: int | None = None,
           stack_args: tuple = ()) -> Outcome:
    t0 = time.monotonic()
    deadline = t0 + limits.wall_s
    stats: dict = {}
    # Entered by a call `depth` bytes below sp0: the window covers the caller's frame between and the target's
    # own frame below its entry, however deep the caller's frame (review-call-noreturn N1: with the default 64
    # KiB window a frame deeper than that put the target's entry, and the caller's frame bytes just above it,
    # below the window, where both runs share memory, so a read of them counted as compared).
    inputs = Inputs(arch, list(rodata), stack_max=WINDOW + max(depth or 0, 0), readonly=readonly, images=images)
    regs = register_table(arch)
    left = leftover_bytes(arch, regs, variadic, nargs, junk, narrow)
    fresh = set(left)
    if share_rax:
        r = regs["RAX"]
        fresh -= set(range(r.offset, r.offset + r.size))
    args_at = None
    if depth is not None and stack_args:
        # The declared stack arguments: slot j at ret + 8 * j above the entry stack pointer, its low w bytes (what
        # symex.args_by_signature compares at the call).
        ret = arch.pointer_bytes if arch.call_pushes_return else 0
        slots = [(ret + 8 * j, w) for j, w in enumerate(stack_args)]

        def args_at(rel):
            return z3.Or(*[z3.And(z3.UGE(rel, o), z3.ULT(rel, o + w)) for o, w in slots])
    second = _SplitInputs(inputs, fresh, depth is not None, depth or 0, args_at)
    assume = equiv.assumptions(arch, inputs, images)
    if depth is not None:
        # The second run's stack pointer: aligned, its window and the bytes above it clear of the images (A2).
        assume += [f for n, f in equiv.named_assumptions(arch, second, images) if n.startswith("assume_A2")]
    two = sig.ret_bytes > 8 and not sig.sret
    kw = dict(callee_sigs=callee_sigs, assume=assume, loop_bound=limits.loop_bound, max_steps=limits.max_steps,
              max_paths=limits.max_paths, ret_two_regs=two, call_refusal=call_refusal, ends=ends, apple=apple)
    try:
        end = base + len(code) if limits.cuts_ok else None
        spr = regs[arch.sp]
        ex_a = _executor(False, deadline, limits.path_work, left, end, depth, spr)(prog_a, inputs, "A", **kw)
        paths_a = ex_a.run()
        ex_b = _executor(True, deadline, limits.path_work, left, end, depth, spr)(prog_b, second, "B", **kw)
        paths_b = ex_b.run()
    except _LeftoverRead as e:
        stats["secs"] = round(time.monotonic() - t0, 2)
        return Outcome(DEPENDS, f"it reads {e}", stats)
    except _OutOfBudget as e:
        stats["secs"] = round(time.monotonic() - t0, 2)
        stats["backstop"] = "wall" in str(e)
        return Outcome(UNDECIDED, f"the check ran out of its budget ({e})", stats)
    except equiv.LoopFound as e:
        return Outcome(UNDECIDED, f"a loop the check does not follow ({e})", stats)
    except FrameEscape as e:
        # Its callee may reach the stack through that value, its caller's frame included, which is what its
        # jumper left: counted as a use of a leftover. Undecided, a target trusted under A17 was accepted.
        stats["secs"] = round(time.monotonic() - t0, 2)
        return Outcome(DEPENDS, f"it hands a callee a stack address in another form ({e})", stats)
    except Unsupported as e:
        stats["secs"] = round(time.monotonic() - t0, 2)
        return Outcome(UNDECIDED, str(e), stats)
    stats["paths"] = (len(paths_a), len(paths_b))
    stats["cuts"] = (len(ex_a.cuts), len(ex_b.cuts))
    stated = set(map(id, assume))
    assume = assume + [f for f in inputs.facts if id(f) not in stated]    # read-only bytes the runs read (G12)
    if (ex_a.cuts or ex_b.cuts) and not limits.cuts_ok:
        stats["secs"] = round(time.monotonic() - t0, 2)
        return Outcome(UNDECIDED, f"a path runs past the check's loop bound (K={limits.loop_bound})", stats)
    refuting = limits.cuts_ok
    saved = tuple(n for n in junk if n in set(noreturn_jump_leftovers(arch)))
    differ = _Differ(inputs, second, arch, sig, tail_rax, refuting, saved, "jumper" if depth is None else "caller")
    # Per path pair: (conditions, the parts compared, what only a proof compares: the twins, the frame bytes a
    # refuter leaves out, and what each of those holds). Proving compares both; refuting the first only, then
    # both for an exact answer.
    pairs: list[tuple] = []
    declared = "what a declaration says callees don't read"
    for pa in paths_a:
        for pb in paths_b:
            parts_ = differ.parts(pa, pb)
            extra = differ.dropped + [(t.detail, t.cond) for t in differ.twins]
            pairs.append((pa, pb, parts_, extra, {w: differ.reasons.get(w, declared) for w, _ in extra}))

    def ask(strict: bool):
        disj = [z3.And(*pa.cond, *pb.cond, z3.Or(*[c for _, c in ps + (ex if strict else [])]))
                for pa, pb, ps, ex, _ in pairs if ps or (strict and ex)]
        s = budget(z3.Solver(), limits.rlimit, max(1, int((deadline - time.monotonic()) * 1000)))
        s.add(*assume, z3.Or(*disj) if disj else z3.BoolVal(False))
        return s.check(), s

    # The parts every proof compares first, for the message; a proof (not refuting) then asks with the twins.
    r, s = ask(False)
    if r == z3.unsat and not refuting:
        r, s = ask(True)
    stats["secs"] = round(time.monotonic() - t0, 2)
    stats["result"] = str(r)
    if r == z3.unsat:
        cut = bool(ex_a.cuts or ex_b.cuts or ex_a.opaque or ex_b.opaque)
        loose = refuting and any(ex for _, _, _, ex, _ in pairs)
        # What was left out (red team residuals F2: the line said "frame bytes it never wrote" where it was a
        # saved callee-saved register): the reasons of the parts the strict question found differing, else all.
        why = list(dict.fromkeys(rs[w] for _, _, _, ex, rs in pairs for w, _ in ex))
        if loose and not cut:
            r2, s2 = ask(True)          # what the refuter left out: an exact answer needs no assumption
            stats["strict"] = str(r2)
            loose = r2 != z3.unsat
            if r2 == z3.sat:
                # Each reason the strict question can make differ on its own (unknown: named too), in their
                # order: not the reasons one model happens to make differ, which depend on how z3 found it (a
                # target saving both x19 and x30 was named by either).
                hit = []
                for reason in why:
                    conds = [z3.And(*pa.cond, *pb.cond, c) for pa, pb, _, ex, rs in pairs for w, c in ex
                             if rs[w] == reason]
                    q = budget(z3.Solver(), limits.rlimit, max(1, int((deadline - time.monotonic()) * 1000)))
                    q.add(*assume, z3.Or(*conds))
                    if q.check() != z3.unsat:
                        hit.append(reason)
                why = hit or why
            stats["secs"] = round(time.monotonic() - t0, 2)
        if refuting and (cut or loose):
            left = (["paths past its loop bound"] if ex_a.cuts or ex_b.cuts else []) + \
                (["where an indirect jump lands in its own code"] if ex_a.opaque or ex_b.opaque else []) + \
                (why if loose else [])
            return Outcome(INDEPENDENT, f"it left out {'; '.join(left)}", stats, exact=False)
        return Outcome(INDEPENDENT, "", stats, exact=True)
    if r != z3.sat:
        stats["backstop"] = s.reason_unknown() in ("timeout", "canceled")
        return Outcome(UNDECIDED, f"the solver could not decide it ({s.reason_unknown()})", stats)
    m = s.model()
    # Report a part every proof compares before a twin (FULL counts both), and name the uncompared inputs in
    # the part, or else in the conditions of run B's path (a branch on the jumper's flags).
    for strict in ([False, True] if not refuting else [False]):
        for pa, pb, ps, ex, _ in pairs:
            if not z3.is_true(m.eval(z3.And(*pa.cond, *pb.cond), model_completion=True)):
                continue
            for what, c in (ex if strict else ps):
                if z3.is_true(m.eval(c, model_completion=True)):
                    stats["differs"] = what
                    dead = _DEAD_STACK if depth is None else _CALLER_FRAME
                    who = _culprits(c, left, dead) or _culprits(z3.And(*pb.cond), left, dead) or \
                        "state the tail call does not compare"
                    return Outcome(DEPENDS, f"{_differs_text(what)} (it depends on {who})", stats)
    return Outcome(DEPENDS, "two runs that agree on everything a tail call compares can differ", stats)


def _differs_text(what: str) -> str:
    """The DEPENDS message for the part named `what` (equiv.Differ's name for it). Most names are things ("call 0
    argument 1"): "its <thing> can differ between ...". equiv's layout parts (equiv.LAYOUT) are statements about two
    versions ("call 1: the callee sees stack frames of different sizes (16 vs 32 bytes)"), which read as one here
    only turned into a clause about the two runs."""
    if not what.startswith(equiv.LAYOUT):
        return f"its {what} can differ between two runs that agree on everything a tail call compares"
    what = what[len(equiv.LAYOUT):].replace("the two versions", "the two runs").replace("one version only",
                                                                                         "one run only")
    k, sep, rest = what.partition(" ")
    if k == "call" and sep:
        n, _, rest = rest.partition(" ")
        what = f"at its call {n.rstrip(':')}, {rest}"
    return f"{what}, in two runs that agree on everything a tail call compares"


def _culprits(c: z3.ExprRef, left: dict[int, str], dead: str = _DEAD_STACK) -> str:
    """The uncompared inputs `c` mentions, for the message ("" if none)."""
    names: set[str] = set()
    seen: set[int] = set()
    todo = [c]
    while todo and len(seen) < 200_000:
        e = todo.pop()
        if e.get_id() in seen:
            continue
        seen.add(e.get_id())
        if z3.is_const(e) and e.decl().kind() == z3.Z3_OP_UNINTERPRETED:
            n = e.decl().name()
            if n.startswith("ni_regbyte_"):
                names.add(left.get(int(n[len("ni_regbyte_"):], 16), n).split(",")[0])
            elif n == "ni_window":
                names.add(dead)
            elif n == "ni_sp0":
                names.add(_SP)
        if z3.is_app(e):
            todo.extend(e.children())
        elif z3.is_quantifier(e):
            todo.append(e.body())
    regs = sorted(n for n in names if n not in (dead, _SP))
    out = ([f"{', '.join(regs)}, which its jumper left there (no call passes {'it' if len(regs) == 1 else 'them'})"]
           if regs else []) + ([dead] if dead in names else []) + ([_SP] if _SP in names else [])
    return " and ".join(out)
