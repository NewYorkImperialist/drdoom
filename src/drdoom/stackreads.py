"""Whether a callee in the original binary provably never reads the stack area above its entry stack pointer where
a caller's stack arguments would be (x86-64: from entry sp + 8, past the return address; arm64: from entry sp).

Used for Signature.no_stack_reads: at a call to such a callee, the slots above the caller's stack pointer that no
signature declares are not compared (symex.Executor's stack_bytes, replay.stack_args): what is there is the caller's
own locals, which the callee can't see that way (zlib deflate_stored: correct C was rejected on "call 0 stack
argument 2 (undeclared)" at tr_stored_block, a four-argument callee, because the original used r9 as scratch).

The rule is deliberately narrow, over the P-code of every instruction reachable from the entry (direct jumps
followed wherever they lead, so a tail jump is read as part of the callee). A value is tracked as the entry stack
pointer plus a known constant, as derived from the stack pointer in an unknown way, or as not derived from it. The
answer is False (the slots stay compared) as soon as:
  - a load's address is derived from the stack pointer and may reach the area (an unknown offset counts);
  - a value derived from the stack pointer is written to memory in any form (a STORE, or a COPY or other operation
    into a fixed address: x86 `mov %rsp, sym(%rip)`) or passed to a user-defined operation (memory isn't tracked:
    someone else could load it and follow it), or is in a register other than the stack pointer at a call or a
    return (another function could follow it);
  - a user-defined operation runs while a temporary of the instruction holds such a value, or an instruction
    computes one into a temporary that no operation reads (x86 vpgatherdd leaves its base address so: the decoding
    models the memory access only in part);
  - the stack pointer stops being the entry stack pointer plus a known constant (aligned, loaded from memory);
  - a return goes anywhere but to the return address the function was entered with (in the link register, or
    loaded from the entry stack pointer on x86-64), or with the stack pointer not back at its entry value (past the
    popped return address on x86-64): `push x; ret`, a retpoline thunk and arm64 `ret x16` are jumps to code not
    read; and so a store at an unknown stack address, or at or above the entry stack pointer, refuses;
  - a system call or trap runs (it reads registers, or memory at the stack pointer, that the P-code doesn't pass),
    or any user-defined operation runs while a register other than the stack pointer holds a stack address;
  - code reads a register the decoding doesn't model in full (anything but the general-purpose, vector and x87
    data registers, the status flags and the thread pointer: arm64 nzcv, x86 MXCSR or the x87 data pointer, which
    hardware sets from a stack address unseen), writes a stack-derived value to one, or saves processor state to
    memory (fxsave, xsave);
  - an indirect jump or an indirect call is reached (code not read), or code can't be decoded;
  - at a direct call, the stack pointer is not a known constant at or below the entry, or the called function fails
    the same rule for the area as seen from its own entry. After the call every register but the stack pointer is
    unknown and not derived from it (the called function passed the same rule, so it returned no such value);
  - the walk exceeds its budget (instructions, call depth) or meets recursion.
Every operation on a value derived from the stack pointer gives a value derived from it, comparisons included (a
true/false result carries one bit of it: bits could be put back together into an address), except adding or
subtracting a constant (tracked exactly) and the distance between two exactly tracked ones; and a conditional
branch on such a value refuses (the same bits, carried by where the code goes), as does any operation on it other
than those integer operations (floating point and conversions set status bits the decoding leaves out, which code
can read back: x86 MXCSR's inexact flag, arm64 FPSR; a division can trap). The status flags are left out of
the escape checks (an instruction that moves the stack pointer sets them from it, as `add $8, %rsp` before a ret);
flags the function did not set itself, at its entry and after a call, count as derived, so a branch on them refuses;
so do all the flags of an instruction that sets any flag and writes a derived value to a register or flag,
whatever the decoding writes to them (the hardware may set undefined flags from the value: x86 mul's SF, add's AF, sar's OF).
Trusted: the SLEIGH decoding (as for the prover), and that a called function returns with the stack pointer it was
entered with (the ABI; symex assumes it too).
"""
from __future__ import annotations

import re

import pypcode

from drdoom import binfmt

OP = pypcode.OpCode

MAX_INSNS = 20_000          # instructions read for one question, nested calls included
MAX_DEPTH = 6               # nested direct calls followed

SP = "sp"                   # value kinds: (SP, c) = entry stack pointer + c; SPX = derived from it, offset unknown
SPX = "spx"
RA = "ra"                   # the return address this function was entered with (not derived from the stack pointer)
# The operations a value derived from the stack pointer may go through: integer operations whose every effect the
# decoding states. Floating point and conversions also set status bits the decoding leaves out (x86 MXCSR's inexact
# flag, arm64 FPSR), which code can read back as a plain number; a division can trap. Any other operation on such a
# value refuses.
_PLAIN = frozenset(getattr(OP, n) for n in (
    "INT_ADD", "INT_SUB", "INT_AND", "INT_OR", "INT_XOR", "INT_NEGATE", "INT_2COMP", "INT_LEFT", "INT_RIGHT",
    "INT_SRIGHT", "INT_ZEXT", "INT_SEXT", "SUBPIECE", "PIECE", "INT_MULT", "INT_EQUAL", "INT_NOTEQUAL", "INT_LESS",
    "INT_SLESS", "INT_LESSEQUAL", "INT_SLESSEQUAL", "INT_CARRY", "INT_SCARRY", "INT_SBORROW", "BOOL_NEGATE",
    "BOOL_AND", "BOOL_OR", "BOOL_XOR", "POPCOUNT", "LZCOUNT") if hasattr(OP, n))
# Operations that store hidden processor state (x87/SSE/AVX state, including the x87 data pointer: the address of
# the last x87 memory operand, a stack address after a load there) to memory, where a later load reads it as a
# plain number.
_STATE_SAVES = ("save", "stenv")
# The registers the decoding models in full: general-purpose, vector, x87 data, the status flags and the thread
# pointer (not derived from the stack pointer; a callee locating the caller's frame through it is the frame-access
# assumption in docs/trusted-base.md). Every other register holds state the hardware changes in ways the decoding
# leaves out (arm64 nzcv read by mrs, unconnected to NG/ZR/CY/OV; x86 FPUDataPointer, FPUStatusWord, MXCSR; the
# flags pushf reads): reading one refuses, as does writing a value derived from the stack pointer to one.
_X86_REGS = re.compile(r"(R[A-D]X|R[SD]I|R[SB]P|R(8|9|1[0-5])|RIP|[XYZ]MM\d+|K[0-7]|ST[0-7]|[CPAZSOD]F|[FG]S_OFFSET)$")
_A64_REGS = re.compile(r"([xwqdshbvz]\d+|w?sp|pc|NG|ZR|CY|OV|tmp(NG|ZR|CY|OV)|tpidr_el0|tpidrro_el0)$")
# User-defined operations that enter the kernel or a hypervisor: they may read memory through any register, or
# through the stack pointer itself (a signal return reads its frame there).
_TRAPS = ("syscall", "sysenter", "sysexit", "sysret", "swi", "int", "callsupervisor", "callhypervisor",
          "callsecuremonitor", "software_interrupt", "softwareinterrupt", "trap", "hlt", "halt", "breakpoint")



class _No(Exception):
    """The rule can't show the area is never read."""


def _derived(v) -> bool:
    return v is not None and v != RA


def _exact(v) -> bool:
    return isinstance(v, tuple)


class _Walker:
    def __init__(self, image: binfmt.Image):
        self.arch = image.arch
        self.ctx = pypcode.Context(image.arch.sleigh)
        reg = self.ctx.registers[image.arch.sp]
        self.sp_key = (reg.space.name, reg.offset, reg.size)
        # Where the return address is at entry: in memory at the stack pointer (x86-64), or in the link register.
        self.pushes = image.arch.call_pushes_return
        lr = None if self.pushes else self.ctx.registers.get("x30")
        self.lr_key = None if lr is None else (lr.space.name, lr.offset, lr.size)
        # The status flags. An instruction that moves the stack pointer sets them from it (add $8, %rsp before a
        # ret), so they are left out of the escape checks: one bit is no pointer. They still carry its bits to a
        # branch, so flags this function did not set itself (at entry, and after a call) count as derived from
        # the stack pointer, and a branch on them refuses; compiled code compares before it branches.
        self.flag_keys = frozenset((r.space.name, r.offset, r.size) for r in (
            self.ctx.registers.get(n) for n in ("CF", "PF", "AF", "ZF", "SF", "OF", "NG", "ZR", "CY", "OV",
                                    "tmpNG", "tmpZR", "tmpCY", "tmpOV"))
            if r is not None)
        pat = _X86_REGS if self.pushes else _A64_REGS
        self._modelled = [(r.offset, r.offset + r.size) for n, r in self.ctx.registers.items()
                          if r.space.name == "register" and pat.match(n)]
        self._allowed: dict[tuple, bool] = {}
        self.code = sorted((s.addr, s.addr + len(s.data), s.data) for s in image.segments
                           if s.executable and s.data)
        self._insns: dict[int, tuple[int, list] | None] = {}
        self._memo: dict[tuple[int, int], bool] = {}
        self.budget = MAX_INSNS

    # ---------------------------------------------------------------- decoding
    def insn(self, addr: int) -> tuple[int, list]:
        if addr not in self._insns:
            self._insns[addr] = self._decode(addr)
        got = self._insns[addr]
        if got is None:
            raise _No(f"can't decode {addr:#x}")
        return got

    def _decode(self, addr: int):
        for lo, hi, data in self.code:
            if lo <= addr < hi:
                try:
                    tx = self.ctx.translate(data[addr - lo:min(hi, addr + 16) - lo], addr, max_instructions=1)
                except Exception:  # noqa: BLE001 - undecodable
                    return None
                ops = list(tx.ops)
                if not ops or ops[0].opcode != OP.IMARK:
                    return None
                n = ops[0].inputs[0].size
                if n <= 0 or addr + n > hi:
                    return None
                return n, [op for op in ops[1:] if op.opcode != OP.IMARK]
        return None

    # ---------------------------------------------------------------- the abstract state
    @staticmethod
    def _key(vn) -> tuple[str, int, int]:
        return (vn.space.name, vn.offset, vn.size)

    def modelled(self, k: tuple) -> bool:
        """Whether the register at key k lies inside one the decoding models in full (_X86_REGS, _A64_REGS)."""
        got = self._allowed.get(k)
        if got is None:
            got = self._allowed[k] = any(lo <= k[1] and k[1] + k[2] <= hi for lo, hi in self._modelled)
        return got

    def read(self, st: dict, vn):
        if vn.space.name == "const":
            return None
        k = self._key(vn)
        if k[0] == "register" and not self.modelled(k):
            raise _No(f"a read of processor state the decoding doesn't model (register at {k[1]:#x})")
        if k in st:
            return st[k]
        # A part of, or a register containing, a tracked value derived from the stack pointer.
        for (sp_, off, size), v in st.items():
            if sp_ == k[0] and _derived(v) and off < k[1] + k[2] and k[1] < off + size:
                return SPX
        return None

    def write(self, st: dict, vn, v) -> None:
        k = self._key(vn)
        if k[0] == "register" and not self.modelled(k):
            if _derived(v):
                raise _No(f"a value derived from the stack pointer written to processor state (register at {k[1]:#x})")
            return
        if k[0] not in ("register", "unique"):
            if _derived(v):
                raise _No("a pointer into the stack written to memory")
            return
        for o in [o for o in st if o != k and o[0] == k[0] and o[1] < k[1] + k[2] and k[1] < o[1] + o[2]]:
            if _derived(st[o]) and not (k[1] <= o[1] and o[1] + o[2] <= k[1] + k[2]):
                st[o] = SPX                     # partly overwritten: what is left may still be part of it
            else:
                del st[o]
        if v is None:
            st.pop(k, None)
        else:
            st[k] = v

    @staticmethod
    def join(a: dict, b: dict) -> dict:
        out = {}
        for k in set(a) | set(b):
            va, vb = a.get(k), b.get(k)
            if va == vb:
                if va is not None:
                    out[k] = va
            elif _derived(va) or _derived(vb):
                out[k] = SPX
        return out

    # ---------------------------------------------------------------- the question
    def never_reads(self, entry: int, limit: int, depth: int = 0, stack: tuple = ()) -> bool:
        """No path from `entry` reads at entry sp + limit or above (nor lets a pointer into the stack escape)."""
        key = (entry, limit)
        if key in self._memo:
            return self._memo[key]
        if depth > MAX_DEPTH or entry in stack:
            raise _No("call depth or recursion")
        ok = self._walk(entry, limit, depth, stack + (entry,))
        self._memo[key] = ok
        return ok

    def _escape_check(self, st: dict, where: str) -> None:
        for k, v in st.items():
            if k[0] == "register" and k != self.sp_key and k not in self.flag_keys and _derived(v):
                raise _No(f"a pointer into the stack in a register at {where}")

    def _walk(self, entry: int, limit: int, depth: int, stack: tuple) -> bool:
        first = {self.sp_key: (SP, 0)}
        first.update(dict.fromkeys(self.flag_keys, SPX))
        if self.lr_key is not None:
            first[self.lr_key] = RA
        states: dict[int, dict] = {entry: first}
        todo = [entry]
        while todo:
            addr = todo.pop()
            self.budget -= 1
            if self.budget < 0:
                raise _No("too many instructions")
            n, ops = self.insn(addr)
            for succ, out in self._step(addr, n, ops, dict(states[addr]), limit, depth, stack):
                old = states.get(succ)
                new = out if old is None else self.join(old, out)
                if old is None or new != old:
                    states[succ] = new
                    todo.append(succ)
        return True

    def _step(self, addr: int, n: int, ops: list, st: dict, limit: int, depth: int, stack: tuple):
        """The successors of one instruction with their states. P-code branches inside the instruction (relative,
        in the const space) are followed as a small graph of their own."""
        mask = (1 << (8 * self.arch.pointer_bytes)) - 1
        at: dict[int, dict] = {0: st}
        todo = [0]
        out: list[tuple[int, dict]] = []
        seen_edges = 0
        made, used = set(), set()           # temporaries given a value derived from the stack pointer; temporaries read
        # Status flags the decoding writes; whether it writes a stack-derived value to a register or flag (an
        # address it computes only to load or store through doesn't count: flags don't depend on it).
        flags_set, saw_derived = set(), False
        while todo:
            i = todo.pop()
            s = dict(at[i])
            while i < len(ops):
                op = ops[i]
                seen_edges += 1
                if seen_edges > 10_000:
                    raise _No("instruction p-code loops")
                o = op.opcode
                nxt = None                       # an extra successor index inside the instruction
                if op.output is not None and self._key(op.output) in self.flag_keys:
                    flags_set.add(self._key(op.output))
                if o == OP.CBRANCH and _derived(self.read(s, op.inputs[1])):
                    # A branch on a value derived from the stack pointer (cmov and csel are such branches inside
                    # one instruction) carries part of it into what the code does next: a search by comparisons
                    # can rebuild the address in a register the rule doesn't track.
                    raise _No(f"a branch on a value derived from the stack pointer at {addr:#x}")
                used.update(self._key(v) for v in op.inputs if v.space.name == "unique")
                if o in (OP.BRANCH, OP.CBRANCH) and op.inputs[0].space.name == "const":
                    t = i + op.inputs[0].offset if op.inputs[0].offset < (1 << 63) else \
                        i + op.inputs[0].offset - (1 << 64)
                    if o == OP.BRANCH:
                        nxt, i = t, None
                    else:
                        nxt = t
                elif o in (OP.BRANCH, OP.CBRANCH):
                    out.append((op.inputs[0].offset, dict(s)))
                    if o == OP.BRANCH:
                        i = None
                elif o in (OP.BRANCHIND, OP.CALLIND):
                    raise _No(f"indirect jump or call at {addr:#x}")
                elif o == OP.RETURN:
                    # Only a return to the address this function was entered with, with the stack pointer back
                    # where it was (past the popped return address on x86-64): anything else is a jump to code not
                    # read (`push x; ret`, a retpoline thunk, arm64 `ret x16`).
                    back = self.arch.pointer_bytes if self.pushes else 0
                    if self.read(s, op.inputs[0]) != RA or s.get(self.sp_key) != (SP, back):
                        raise _No(f"a return that may go elsewhere at {addr:#x}")
                    self._escape_check(s, f"the return at {addr:#x}")
                    i = None
                elif o == OP.CALL:
                    self._call(addr, op, s, limit, depth, stack)
                elif o == OP.LOAD:
                    a = self.read(s, op.inputs[1])
                    if a == SPX or (_exact(a) and a[1] + op.output.size > limit):
                        raise _No(f"a read at or above the stack arguments at {addr:#x}")
                    # x86-64: the return address, which no store below may change.
                    ra = self.pushes and a == (SP, 0) and op.output.size == self.arch.pointer_bytes
                    self.write(s, op.output, RA if ra else None)
                elif o == OP.STORE:
                    if _derived(self.read(s, op.inputs[2])):
                        raise _No(f"a pointer into the stack stored to memory at {addr:#x}")
                    # A store at an unknown stack address, or at or above the entry stack pointer (this function's
                    # return address on x86-64, and its callers' frames, return addresses included, when it is
                    # read as a called function), may redirect a return.
                    a = self.read(s, op.inputs[1])
                    if a == SPX or (_exact(a) and a[1] + op.inputs[2].size > 0):
                        raise _No(f"a store that may overwrite a return address at {addr:#x}")
                elif o == OP.CALLOTHER:
                    # A user-defined operation may read memory at an address the P-code computes but doesn't pass
                    # (x86 vpgatherdd: the base address is left in a temporary): any such temporary refuses.
                    if any(_derived(self.read(s, v)) for v in op.inputs[1:]) or \
                            any(k[0] == "unique" and _derived(v) for k, v in s.items()):
                        raise _No(f"a pointer into the stack given to an operation at {addr:#x}")
                    # A system call reads whatever registers its number says, which the P-code doesn't pass
                    # (SLEIGH's syscall() and CallSupervisor() take none).
                    name = str(op).split("=")[-1].strip().split("(")[0].strip().lower()
                    if any(t in name for t in _TRAPS):
                        raise _No(f"a system call or trap ({name}) at {addr:#x}")
                    if any(t in name for t in _STATE_SAVES):
                        raise _No(f"an operation that saves processor state ({name}) at {addr:#x}")
                    self._escape_check(s, f"the operation at {addr:#x}")
                    if op.output is not None:
                        self.write(s, op.output, None)
                elif op.output is not None:
                    v = self._value(o, op, s, mask, addr)
                    self.write(s, op.output, v)
                    if _derived(v) and op.output.space.name == "unique":
                        made.add(self._key(op.output))
                    elif _derived(v):
                        saw_derived = True
                sp = s.get(self.sp_key)
                if not isinstance(sp, tuple):
                    raise _No(f"the stack pointer is no longer a known offset from its entry value at {addr:#x}")
                if nxt is not None:
                    if not 0 <= nxt <= len(ops):
                        raise _No(f"p-code branch out of the instruction at {addr:#x}")
                    old = at.get(nxt)
                    new = dict(s) if old is None else self.join(old, s)
                    if old is None or new != old:
                        at[nxt] = new
                        todo.append(nxt)
                if i is None:
                    break
                i += 1
            if i is not None and i >= len(ops):
                out.append((addr + n, {k: v for k, v in s.items() if k[0] != "unique"}))
        if made - used:
            # An address computed from the stack pointer that no operation reads: the decoding may leave out what
            # uses it (a memory access of an instruction it models only in part).
            raise _No(f"an address computed from the stack pointer is not used at {addr:#x}")
        # An instruction that computes a stack-derived value and sets any status flag may set every flag from it,
        # whatever the decoding says: flags it leaves unwritten (x86 mul sets SF from the result on Intel cores,
        # documented as undefined; add sets AF, which the decoding never writes), and flags documented as
        # undefined that it writes as a constant or as their old value (sar's OF for a count above 1, the PF and
        # AF of andn, bextr and blsr), which another core may compute from the operand.
        rest = self.flag_keys if saw_derived and flags_set else ()
        return [(a, {**{k: v for k, v in s.items() if k[0] != "unique"}, **dict.fromkeys(rest, SPX)})
                for a, s in out]

    def _value(self, o, op, s: dict, mask: int, addr: int):
        ins = [self.read(s, v) for v in op.inputs]
        if o == OP.COPY:
            return ins[0]                        # the return address too (arm64 `ret`: pc = x30)
        if not any(_derived(v) for v in ins):
            return None
        if o not in _PLAIN:
            raise _No(f"a value derived from the stack pointer goes through {o.name} at {addr:#x}")
        if o in (OP.INT_ADD, OP.INT_SUB) and _exact(ins[0]) and op.inputs[1].space.name == "const":
            k = op.inputs[1].offset & mask
            k = k - (mask + 1) if k >> (mask.bit_length() - 1) else k
            return (SP, ins[0][1] + (k if o == OP.INT_ADD else -k))
        if o == OP.INT_ADD and _exact(ins[1]) and op.inputs[0].space.name == "const":
            k = op.inputs[0].offset & mask
            k = k - (mask + 1) if k >> (mask.bit_length() - 1) else k
            return (SP, ins[1][1] + k)
        if o == OP.INT_SUB and _exact(ins[0]) and _exact(ins[1]):
            return None                          # a known distance between two stack addresses, not an address
        return SPX

    def _call(self, addr: int, op, s: dict, limit: int, depth: int, stack: tuple) -> None:
        self._escape_check(s, f"the call at {addr:#x}")
        sp = s.get(self.sp_key)
        if sp is None or sp == SPX or sp[1] > 0:
            raise _No(f"the stack pointer at the call at {addr:#x} is not known")
        target = op.inputs[0]
        if target.space.name != "ram":
            raise _No(f"call at {addr:#x} to no fixed address")
        # The callee's entry sp is sp here (x86's call has pushed the return address in the P-code before the
        # CALL op); a read there at its sp + c lands at this function's entry sp + sp[1] + c.
        if not self.never_reads(target.offset, limit - sp[1], depth + 1, stack):
            raise _No(f"the function called at {addr:#x} may read the area")
        # After the call: the callee returns with sp as it was before the call's push, and (by the rule above)
        # with no pointer into the stack in any register.
        back = sp[1] + (self.arch.pointer_bytes if self.arch.call_pushes_return else 0)
        for k in [k for k in s if k[0] == "register"]:
            del s[k]
        s[self.sp_key] = (SP, back)
        s.update(dict.fromkeys(self.flag_keys, SPX))


_CACHE: dict[int, tuple[binfmt.Image, _Walker]] = {}


def reads_no_incoming_stack(image: binfmt.Image, entry: int) -> bool:
    """True only when the rule above shows that the function at `entry` never reads the area where a caller's stack
    arguments are (nor lets a pointer into the stack escape). False whenever it can't."""
    if image.arch.name not in ("x86_64", "aarch64"):
        return False
    got = _CACHE.get(id(image))
    if got is None or got[0] is not image:
        got = (image, _Walker(image))
        _CACHE.clear()
        _CACHE[id(image)] = got
    w = got[1]
    w.budget = MAX_INSNS
    try:
        return w.never_reads(entry, w.arch.pointer_bytes if w.arch.call_pushes_return else 0)
    except _No:
        return False
