"""A best-effort search for a callee in the original binary that reads or writes below a pointer it is given.

Used by assumption A19 (equiv.py): at a call to such a callee, and at every later call of the path, no frame byte
is left out. This is a REFUTER, not a proof. True means "seen to reach below"; False means only "not seen": A19 is
still assumed. It does not follow indirect jumps or calls (imported functions, through their PLT stub), pointers
the callee loads from memory other than its own stack, pointers a call returns, or pointers passed on the stack.
Code it can't decode, or that is past its step or call-depth budget, counts as reaching below.

Forward dataflow over the P-code from the entry (direct jumps and calls followed). A value is an argument pointer
plus a known offset, the callee's stack pointer plus one, or a constant. An unknown index added to a pointer keeps
the pointer's offset (p[i] is taken to stay at or above p); subtracting an unknown, or masking low bits off
(aligning down), counts as going below.
"""
from __future__ import annotations

from drdoom import binfmt
from drdoom.stackreads import OP, _No, _Walker

MAX_STEPS = 20_000
MAX_DEPTH = 4
MIN_OFF = -4096             # offsets are clamped here, so a decreasing loop converges


class _Found(Exception):
    pass


class _Scan:
    def __init__(self, image: binfmt.Image):
        self.arch = image.arch
        self.walk = _Walker(image)
        self.bits = 8 * image.arch.pointer_bytes
        self.steps = 0
        self.sp = self._reg(image.arch.sp)
        names = list(image.arch.arg_regs)
        names += ["x8", "x18"] if image.arch.name == "aarch64" else ["R10"]
        self.args = [self._reg(n) for n in names]
        self.saved = {self._reg(n) for n in image.arch.callee_saved}

    def _reg(self, name: str) -> tuple:
        r = self.walk.ctx.registers[name]
        return (r.space.name, r.offset, r.size)

    def _signed(self, v: int, size: int) -> int:
        return v - (1 << 8 * size) if v >> (8 * size - 1) else v

    def _read(self, st: dict, vn):
        if vn.space.name == "const":
            return ("k", self._signed(vn.offset & ((1 << 8 * vn.size) - 1), vn.size))
        return st.get((vn.space.name, vn.offset, vn.size))

    def _write(self, st: dict, vn, v) -> None:
        k = (vn.space.name, vn.offset, vn.size)
        for o in [o for o in st if o[0] == k[0] and o[1] < k[1] + k[2] and k[1] < o[1] + o[2]]:
            del st[o]
        if v is not None:
            st[k] = v

    def _value(self, op, st: dict):
        o = op.opcode
        ins = [self._read(st, v) for v in op.inputs]
        if o == OP.COPY:
            return ins[0]
        if o not in (OP.INT_ADD, OP.INT_SUB, OP.INT_AND):
            return None
        a, b = ins
        if o != OP.INT_SUB and (a is None or a[0] == "k"):
            a, b = b, a
        if a is None:
            return None
        if a[0] == "k":
            if b is None or b[0] != "k":
                return None
            x, y = a[1], b[1]
            return ("k", x + y if o == OP.INT_ADD else x - y if o == OP.INT_SUB else x & y)
        kind, off = a
        if o == OP.INT_ADD:
            if b is None:
                return a
            return (kind, max(MIN_OFF, off + b[1])) if b[0] == "k" else None
        if o == OP.INT_SUB:
            if b is None:
                return (kind, MIN_OFF) if kind == "p" else None
            return (kind, max(MIN_OFF, off - b[1])) if b[0] == "k" else None
        if b is not None and b[0] == "k" and b[1] < -1:       # x & -16: rounds down
            return (kind, max(MIN_OFF, off + b[1] + 1))
        return None

    @staticmethod
    def _join(a: dict, b: dict) -> dict:
        out = {}
        for k, va in a.items():
            vb = b.get(k)
            if va == vb:
                out[k] = va
            elif vb is not None and va[0] == vb[0] and va[0] != "k":
                out[k] = (va[0], min(va[1], vb[1]))
        return out

    def run(self, entry: int, first: dict, depth: int) -> None:
        states = {entry: first}
        todo = [entry]
        while todo:
            addr = todo.pop()
            self.steps += 1
            if self.steps > MAX_STEPS:
                raise _Found                        # not read to the end: nothing is left out
            try:
                n, ops = self.walk.insn(addr)
            except _No:
                raise _Found from None
            for succ, out in self._step(addr, n, ops, dict(states[addr]), depth):
                old = states.get(succ)
                new = out if old is None else self._join(old, out)
                if old is None or new != old:
                    states[succ] = new
                    todo.append(succ)

    def _step(self, addr: int, n: int, ops: list, st: dict, depth: int):
        out = []
        i = 0
        # Branches inside the instruction (cmov, rep) are read straight through: every op once.
        while i < len(ops):
            op = ops[i]
            o = op.opcode
            if o in (OP.BRANCH, OP.CBRANCH) and op.inputs[0].space.name != "const":
                out.append((op.inputs[0].offset, self._clean(st)))
                if o == OP.BRANCH:
                    return out
            elif o in (OP.BRANCHIND, OP.RETURN):
                return out
            elif o in (OP.CALL, OP.CALLIND):
                if o == OP.CALL and op.inputs[0].space.name == "ram":
                    if depth >= MAX_DEPTH:
                        raise _Found
                    self.run(op.inputs[0].offset, self._clean(st), depth + 1)
                sp = st.get(self.sp)
                st_new = {k: v for k, v in st.items() if k[0] == "unique" or k[0] == "m" or k in self.saved}
                if sp is not None and sp[0] == "s":
                    st_new[self.sp] = ("s", sp[1] + (self.arch.pointer_bytes if self.arch.call_pushes_return else 0))
                st = st_new
            elif o in (OP.LOAD, OP.STORE):
                a = self._read(st, op.inputs[1])
                if a is not None and a[0] == "p" and a[1] < 0:
                    raise _Found
                slot = ("m", a[1]) if a is not None and a[0] == "s" else None
                if o == OP.LOAD:
                    self._write(st, op.output, st.get(slot) if slot else None)
                elif slot:
                    v = self._read(st, op.inputs[2])
                    if v is None:
                        st.pop(slot, None)
                    else:
                        st[slot] = v
            elif op.output is not None:
                self._write(st, op.output, self._value(op, st))
            i += 1
        out.append((addr + n, self._clean(st)))
        return out

    @staticmethod
    def _clean(st: dict) -> dict:
        return {k: v for k, v in st.items() if k[0] != "unique"}


def reaches_below_argument(image: binfmt.Image, entry: int) -> bool:
    """Whether the code at `entry` is seen to read or write below one of its argument registers' values."""
    if image.arch.name not in ("x86_64", "aarch64"):
        return True
    s = _Scan(image)
    first = {k: ("p", 0) for k in s.args}
    first[s.sp] = ("s", 0)
    try:
        s.run(entry, first, 0)
    except _Found:
        return True
    return False
