"""Which functions in a binary never return to their caller, and why.

A compiler puts nothing after a call to a function that never returns (`abort`, `longjmp`, an error helper
that ends in one): no `ret`, often not even padding, so the next function's code follows the call. A
prover that does not know this walks off the end of the function. This module answers "does the callee at
this address never return?" for the original binary, with the evidence for each answer, so the symbolic
executor can end a path at such a call (spike/noreturn/DESIGN.md).

Sound in one direction only, the one that matters: "never returns" is claimed only when it is certain,
because a wrong claim would let the prover ignore code that runs after a call that does return. Every
doubt (an indirect jump, code it can't decode, a path that runs off the end of the function, a tail call to
something unknown) answers "may return", which costs only a proof, never a wrong one.

Two sources of "never returns":

  (a) Imports, by name: a call through an import stub or a GOT slot that the dynamic loader binds to a
      symbol this binary does not define, whose name is in KNOWN. Each entry cites the noreturn attribute
      in glibc 2.39's and/or the macOS 26.2 SDK's headers, or, for the few runtime entry points no header
      marks (`__stack_chk_fail`, `__chk_fail`, `_Unwind_Resume`), the implementation that never returns.
      A function the binary defines itself is never trusted by name, even if it is called `abort`: its
      code decides (a test build or a static binary may define a stub `abort` that returns).
  (b) Code: a function is noreturn when no return instruction is reachable from its entry, and every
      path ends in a trap instruction (ud2/ud1/hlt, brk/udf; not the debugger traps int3 and brk #0xf000,
      which a debugger continues past), or a call or tail call to a noreturn function, or loops forever.
      This is a greatest fixed point over the call graph: assume every analysed function never returns,
      then drop each one with a path to a return (or to anything unknown), until nothing changes. A
      function in a cycle of calls none of which can return (mutual recursion with no way out) is
      noreturn, which is true: it recurses until it runs out of stack. Soundness argument: take the
      shortest invocation of a marked function that does return; its return is reached only through a
      call or tail call to a marked function that returned, and that invocation is strictly shorter.

What it assumes (the same as the prover's trusted base, plus the names):
  * A callee returns, if it returns, to the address after its call (the ABI; symex assumes the same).
  * Code is not modified at run time; the bytes are the image's (binfmt, relocations applied).
  * An import slot holds what the dynamic loader binds to it (the program doesn't write its own GOT), and a
    symbol with a name in KNOWN is that library function (C, POSIX and the C++ ABI reserve these names; this
    is assumption A18 in equiv.py, and each certificate names the library functions it relies on).

Indirect calls are assumed to return (that only adds paths). A call through a PLT slot bound to a symbol the
binary itself defines and exports may reach another library's definition (ELF symbol interposition), or the
one right here, so it "may return" whatever its name or its local code says. Direct calls are not
interposable.
"""

from __future__ import annotations

import bisect
import re
from dataclasses import dataclass, field
from typing import Iterable

import lief
import pypcode

from drdoom import binfmt, decode_check
from drdoom.arch import Arch
from drdoom.scribe import shown_name

OP = pypcode.OpCode
MAX_INSNS = 20000          # instructions examined per function before giving up ("may return")
STUB_BYTES = 64            # code at a call target outside every known function: examine this much
_MASK64 = (1 << 64) - 1


# =========================================================================== (a) known library functions

@dataclass(frozen=True)
class Known:
    name: str                 # symbol name without the Mach-O leading underscore
    glibc: str = ""           # declaration with its noreturn attribute in glibc 2.39's (or GCC 14's) headers
    apple: str = ""           # ... in the macOS 26.2 SDK (Xcode) headers
    runtime: str = ""         # no header marks it: the implementations that never return
    # It leaves by unwinding the stack through the caller's frame with the unwind tables (C++ exceptions,
    # glibc's pthread_exit): the unwinder reads the caller's saved registers and return address, which a
    # call event does not compare (spike/noreturn/DESIGN.md: such ends are refused for now).
    unwinds: bool = False

    def citation(self) -> str:
        parts = []
        if self.glibc:
            parts.append(f"GNU (glibc 2.39, GCC 14): {self.glibc}")
        if self.apple:
            parts.append(f"Apple (macOS 26.2 SDK): {self.apple}")
        if self.runtime:
            parts.append(f"no header attribute; {self.runtime}")
        return "; ".join(parts)


_DEAD2 = " (sys/cdefs.h: #define __dead2 __attribute__((__noreturn__)))"
_CXXABI_APPLE = ("<c++/v1/cxxabi.h>: extern _LIBCXXABI_FUNC_VIS _LIBCXXABI_NORETURN void {} "
                 "(_LIBCXXABI_NORETURN is __attribute__((noreturn)))")
_CXXABI_GNU = "libstdc++ <cxxabi.h> (GCC 14): void {} __attribute__((__noreturn__))"

KNOWN: dict[str, Known] = {k.name: k for k in [
    Known("abort", "<stdlib.h>: extern void abort (void) __THROW __attribute__ ((__noreturn__))",
          "<_abort.h>: void abort(void) __cold __dead2" + _DEAD2),
    Known("exit", "<stdlib.h>: extern void exit (int __status) __THROW __attribute__ ((__noreturn__))",
          "<_stdlib.h>: void exit(int) __dead2" + _DEAD2),
    Known("_Exit", "<stdlib.h>: extern void _Exit (int __status) __THROW __attribute__ ((__noreturn__))",
          "<_stdlib.h>, <unistd.h>: void _Exit(int) __dead2" + _DEAD2),
    Known("quick_exit", "<stdlib.h>: extern void quick_exit (int __status) __THROW __attribute__ ((__noreturn__))",
          "<_stdlib.h>: void quick_exit(int) __dead2" + _DEAD2),
    Known("_exit", "<unistd.h>: extern void _exit (int __status) __attribute__ ((__noreturn__))",
          "<unistd.h>: void _exit(int) __dead2" + _DEAD2),
    Known("longjmp", "<setjmp.h>: extern void longjmp (struct __jmp_buf_tag __env[1], int __val) __THROWNL "
          "__attribute__ ((__noreturn__))", "<setjmp.h>: extern void longjmp(jmp_buf, int) __dead2" + _DEAD2),
    Known("_longjmp", "<setjmp.h>: extern void _longjmp (struct __jmp_buf_tag __env[1], int __val) __THROWNL "
          "__attribute__ ((__noreturn__))", "<setjmp.h>: void _longjmp(jmp_buf, int) __dead2" + _DEAD2),
    Known("siglongjmp", "<setjmp.h>: extern void siglongjmp (sigjmp_buf __env, int __val) __THROWNL "
          "__attribute__ ((__noreturn__))", "<setjmp.h>: void siglongjmp(sigjmp_buf, int) __dead2" + _DEAD2),
    Known("__longjmp_chk", "<bits/setjmp2.h> (longjmp under _FORTIFY_SOURCE): extern void __longjmp_chk "
          "(struct __jmp_buf_tag __env[1], int __val) __THROWNL __attribute__ ((__noreturn__))"),
    Known("__assert_fail", "<assert.h>: extern void __assert_fail (const char *__assertion, const char *__file, "
          "unsigned int __line, const char *__function) __THROW __attribute__ ((__noreturn__))"),
    Known("__assert_perror_fail", "<assert.h>: extern void __assert_perror_fail (int __errnum, const char *__file, "
          "unsigned int __line, const char *__function) __THROW __attribute__ ((__noreturn__))"),
    Known("__assert", "<assert.h>: extern void __assert (const char *__assertion, const char *__file, int __line) "
          "__THROW __attribute__ ((__noreturn__))"),
    Known("__assert_rtn", apple="<_assert.h>: void __assert_rtn(const char *, const char *, int, const char *) "
          "__dead2 __cold __disable_tail_calls" + _DEAD2),
    Known("pthread_exit", "<pthread.h>: extern void pthread_exit (void *__retval) __attribute__ ((__noreturn__))",
          "<pthread/pthread.h>: void pthread_exit(void * _Nullable) __dead2" + _DEAD2, unwinds=True),
    Known("thrd_exit", "<threads.h>: extern void thrd_exit (int __res) __attribute__ ((__noreturn__))", unwinds=True),
    Known("err", "<err.h>: extern void err (int __status, const char *__format, ...) __attribute__ ((__noreturn__, "
          "__format__ (__printf__, 2, 3))) __COLD", "<err.h>: void err(int, const char *, ...) __cold __dead2"
          " __printflike(2, 3)" + _DEAD2),
    Known("verr", "<err.h>: extern void verr (int __status, const char *__format, __gnuc_va_list) __attribute__ "
          "((__noreturn__, __format__ (__printf__, 2, 0))) __COLD", "<err.h>: void verr(int, const char *, "
          "__darwin_va_list) __cold __dead2 __printflike(2, 0)" + _DEAD2),
    Known("errx", "<err.h>: extern void errx (int __status, const char *__format, ...) __attribute__ "
          "((__noreturn__, __format__ (__printf__, 2, 3))) __COLD", "<err.h>: void errx(int, const char *, ...) "
          "__cold __dead2 __printflike(2, 3)" + _DEAD2),
    Known("verrx", "<err.h>: extern void verrx (int __status, const char *, __gnuc_va_list) __attribute__ "
          "((__noreturn__, __format__ (__printf__, 2, 0))) __COLD", "<err.h>: void verrx(int, const char *, "
          "__darwin_va_list) __cold __dead2 __printflike(2, 0)" + _DEAD2),
    Known("errc", apple="<err.h>: void errc(int, int, const char *, ...) __cold __dead2 __printflike(3, 4)" + _DEAD2),
    Known("verrc", apple="<err.h>: void verrc(int, int, const char *, __darwin_va_list) __cold __dead2 "
          "__printflike(3, 0)" + _DEAD2),
    Known("__stack_chk_fail", runtime="glibc debug/stack_chk_fail.c defines it `void __attribute__ ((noreturn)) "
          "__stack_chk_fail (void)` (it calls __fortify_fail); compilers emit it as the stack protector's failure "
          "call with nothing after it"),
    Known("__chk_fail", runtime="glibc debug/chk_fail.c defines it `void __attribute__ ((noreturn)) __chk_fail "
          "(void)` (the _FORTIFY_SOURCE failure call)"),
    Known("_Unwind_Resume", runtime="libgcc's unwind.inc ends it in uw_install_context (which jumps to the "
          "landing pad) after gcc_assert (code == _URC_INSTALL_CONTEXT), and LLVM libunwind's UnwindLevel1.c "
          "ends it in _LIBUNWIND_ABORT(\"_Unwind_Resume() can't return\")", unwinds=True),
    Known("__cxa_throw", _CXXABI_GNU.format("__cxa_throw(void*, std::type_info*, void (*)(void *))"),
          _CXXABI_APPLE.format("__cxa_throw(void *, std::type_info *, void (*)(void *))"), unwinds=True),
    Known("__cxa_rethrow", _CXXABI_GNU.format("__cxa_rethrow()"), _CXXABI_APPLE.format("__cxa_rethrow()"), unwinds=True),
    Known("__cxa_bad_cast", _CXXABI_GNU.format("__cxa_bad_cast()"), _CXXABI_APPLE.format("__cxa_bad_cast(void)"), unwinds=True),
    Known("__cxa_bad_typeid", _CXXABI_GNU.format("__cxa_bad_typeid()"),
          _CXXABI_APPLE.format("__cxa_bad_typeid(void)"), unwinds=True),
    Known("__cxa_throw_bad_array_new_length", _CXXABI_GNU.format("__cxa_throw_bad_array_new_length()"),
          _CXXABI_APPLE.format("__cxa_throw_bad_array_new_length(void)"), unwinds=True),
    Known("_ZSt9terminatev", "(std::terminate) libstdc++ <exception> (GCC 14): void terminate() "
          "_GLIBCXX_USE_NOEXCEPT __attribute__ ((__noreturn__,__cold__))",
          "(std::terminate) <c++/v1/__exception/terminate.h>: [[__noreturn__]] void terminate() _NOEXCEPT"),
]}


# =========================================================================== decisions (the evidence)

def shown(name: str, addr: int | None = None) -> str:
    """A function's or import's name from the binary as drdoom's text may show it (reasons, refusals and the
    certificate's "never returns (A12)" and "(A18)" lines, which the agent reads): `scribe.shown_name`, so
    FUN_<addr> in place of a name that is not a plain identifier of at most 40 characters. An import has no
    address of its own: such a name is replaced by a description."""
    if addr is not None:
        return shown_name(name, addr)
    return name if name and shown_name(name, 0) == name else "an import whose name is not shown"


def _shown_library(path: str) -> str:
    """The library an import is bound from, as shown: the file name, if shown_name keeps it."""
    base = path.rsplit("/", 1)[-1]
    return f" from {base}" if base and shown_name(base, 0) == base else ""


@dataclass(frozen=True)
class PathEnd:
    """How one path of a noreturn function ends."""
    kind: str                 # "trap" | "call" | "tailcall"
    site: int                 # address of the instruction
    what: str                 # the trap instruction, or the callee's name
    callee: int | str | None = None    # the callee's key (code address, or import name)


@dataclass(frozen=True)
class Decision:
    key: int | str            # code address, or the import's name
    name: str
    never_returns: bool
    kind: str                 # "code" (judged by its instructions) | "import" (judged by its name)
    reason: str               # one plain sentence: why
    ends: tuple[PathEnd, ...] = ()       # code that never returns: how each path ends
    blockers: tuple[str, ...] = ()       # code that may return: what was found (the first one is the reason)
    insns: int = 0                       # instructions examined (code)
    relies_on: tuple = ()                # keys of the callees whose never returning this decision uses
    # Some path leaves by unwinding the stack (Known.unwinds, directly or through a callee) rather than by
    # ending the program or a longjmp: see Known.unwinds.
    unwinds: bool = False
    library: str = ""                    # import: the library it is bound from (Mach-O), if known


@dataclass(frozen=True)
class NoReturnCall:
    """A call (or tail call) inside a function whose callee never returns: the path ends there."""
    site: int
    tail: bool
    callee: int | str
    name: str


@dataclass(frozen=True)
class _Slot:
    name: str                 # symbol the loader binds to the slot
    imported: bool            # the binary does not define it
    library: str = ""


# =========================================================================== reading the image

def _import_slots(image: binfmt.Image) -> dict[int, _Slot]:
    """Pointer slots the dynamic loader fills with a symbol's address: {slot address: symbol}."""
    if not image.path.is_file():
        return {}
    try:
        b = lief.parse(str(image.path))
    except Exception:  # noqa: BLE001 - no slots known: every call through one may return
        return {}
    if b is None:
        return {}
    if isinstance(b, lief.MachO.FatBinary):
        b = b.at(0)
    slots: dict[int, _Slot] = {}
    if isinstance(b, lief.ELF.Binary):
        for r in b.relocations:
            kind = str(r.type).rsplit(".", 1)[-1]        # e.g. X86_64_JUMP_SLOT, AARCH64_GLOB_DAT
            pointer = kind.endswith(("_JUMP_SLOT", "_GLOB_DAT")) or kind in ("X86_64_64", "AARCH64_ABS64")
            if not pointer or not r.has_symbol or not r.symbol.name or r.addend:
                continue
            slots[r.address] = _Slot(r.symbol.name, imported=r.symbol.shndx == 0)
    elif isinstance(b, lief.MachO.Binary):
        binds = []
        if b.has_dyld_chained_fixups:
            binds += list(b.dyld_chained_fixups.bindings)
        if b.has_dyld_info:
            binds += list(b.dyld_info.bindings)
        defined = {s.name for s in b.symbols if s.value and s.name}
        for bi in binds:
            if not bi.has_symbol or not bi.symbol.name or getattr(bi, "addend", 0):
                continue
            raw = bi.symbol.name
            name = raw[1:] if raw.startswith("_") else raw
            lib = bi.library.name if getattr(bi, "has_library", False) and bi.library is not None else ""
            # A bind to a symbol this image defines (weak coalescing, flat namespace) is not an import.
            slots[bi.address] = _Slot(name, imported=raw not in defined, library=lib)
    return slots


@dataclass
class _Insn:
    addr: int
    length: int
    ops: list
    trap: str                 # the trap instruction's text, "" if not a trap
    relative: bool            # has P-code branches inside the instruction
    debug_trap: str = ""      # a debugger trap a debugger continues past (brk #0xf000)


def _is_trap(arch: Arch, mnem: str, body: str) -> bool:
    m = mnem.lower()
    if arch.name == "x86_64":
        # ud2/ud1/ud0 raise #UD; hlt is privileged and faults in user code. int3 is a debugger trap that
        # resumes after the instruction, so it is not one.
        return m in ("ud2", "ud1", "ud0", "hlt")
    if m == "udf":
        return True
    if m == "brk":
        # brk #0xf000 is __builtin_debugtrap (debuggers step past it); other immediates are traps
        # (clang's __builtin_trap is brk #0x1, GCC's brk #0x3e8).
        try:
            return int(body.strip().lstrip("#"), 0) != 0xF000
        except ValueError:
            return False
    return False


class _Decoder:
    def __init__(self, image: binfmt.Image):
        self.arch = image.arch
        self.ctx = pypcode.Context(image.arch.sleigh)
        self.code = sorted((s.addr, s.addr + len(s.data), s.data) for s in image.segments
                           if s.executable and s.data)
        self._cache: dict[int, _Insn | None] = {}
        self.checked = decode_check.Checked(image.arch)      # every decoded instruction, for LLVM to confirm

    def segment(self, addr: int) -> tuple[int, int, bytes] | None:
        for lo, hi, data in self.code:
            if lo <= addr < hi:
                return lo, hi, data
        return None

    def insn(self, addr: int) -> _Insn | None:
        if addr not in self._cache:
            self._cache[addr] = self._decode(addr)
        return self._cache[addr]

    def _decode(self, addr: int) -> _Insn | None:
        seg = self.segment(addr)
        if seg is None:
            return None
        lo, hi, data = seg
        chunk = data[addr - lo:min(hi, addr + 16) - lo]
        try:
            tx = self.ctx.translate(chunk, addr, max_instructions=1)
        except Exception:  # noqa: BLE001 - undecodable: "may return"
            return None
        ops = list(tx.ops)
        if not ops or ops[0].opcode != OP.IMARK:
            return None
        length = ops[0].inputs[0].size
        if length <= 0 or addr + length > hi:
            return None
        self.checked.note(addr, length, lo, data)
        body = [op for op in ops[1:] if op.opcode != OP.IMARK]
        trap = debug = ""
        # Traps lift as an indirect jump to a user-op result (ud2, brk, udf) or a jump to themselves (hlt).
        if any(op.opcode == OP.BRANCHIND or (op.opcode == OP.BRANCH and op.inputs[0].space.name == "ram"
                                             and op.inputs[0].offset == addr) for op in body):
            d = self.ctx.disassemble(chunk, addr, max_instructions=1).instructions
            if d:
                text = f"{d[0].mnem} {d[0].body}".strip().lower()
                if _is_trap(self.arch, d[0].mnem, d[0].body):
                    trap = text
                elif d[0].mnem.lower() == "brk":
                    debug = text
        relative = any(op.opcode in (OP.BRANCH, OP.CBRANCH) and op.inputs[0].space.name == "const"
                       for op in body)
        return _Insn(addr, length, body, trap, relative, debug)


# =========================================================================== (b) the code analysis

@dataclass
class _Region:
    start: int
    lo: int
    hi: int
    name: str                 # function name, "f+0x10" inside one, "stub for abort", "code at 0x..."
    unnamed: bool = False     # code outside every known function: `name` is drdoom's own "code at 0x..."
    stub_of: str = ""         # the import this code only jumps to: `name` is drdoom's own "stub for <import>"
    more: tuple[tuple[int, int], ...] = ()    # the function's other body ranges [lo, hi) (BodyFunction.more)

    def inside(self, t: int) -> bool:
        return self.lo <= t < self.hi or any(lo <= t < hi for lo, hi in self.more)

    @property
    def label(self) -> str:
        """The region as text shows it: names from the binary only as `shown` allows (a symbol may be named
        "code at ..." or "stub for ..." too: only the flags say the name is drdoom's)."""
        n = self.name
        if self.unnamed:
            return n
        if self.stub_of:
            n = f"stub for {shown(self.stub_of)}"
        elif (m := re.fullmatch(r"(.*)\+(0x[0-9a-f]+)", n, re.S)) and self.start - int(m.group(2), 16) == self.lo:
            n = f"{shown(m.group(1), self.lo)}+{m.group(2)}"
        else:
            n = shown(n, self.start)
        return f"{n} ({self.start:#x})"


@dataclass
class _Walk:
    ends: list[PathEnd] = field(default_factory=list)
    blockers: list[str] = field(default_factory=list)
    callees: set = field(default_factory=set)          # every callee key met (direct or resolved)
    targets: set[int] = field(default_factory=set)     # direct branch targets inside the region
    insns: int = 0
    decoded: set[int] = field(default_factory=set)     # the instructions the walk read


def _val(state: dict, vn):
    """What a varnode holds, if the tracker knows: ("c", constant) or ("s", slot address) for the value
    read from a fixed memory address."""
    sp = vn.space.name
    if sp == "const":
        return ("c", vn.offset)
    if sp == "ram":
        return ("s", vn.offset) if vn.size == 8 else None
    return state.get((sp, vn.offset, vn.size))


def _write(state: dict, vn, value) -> None:
    sp, lo, hi = vn.space.name, vn.offset, vn.offset + vn.size
    for k in [k for k in state if k[0] == sp and k[1] < hi and lo < k[1] + k[2]]:
        del state[k]
    if value is not None:
        state[(sp, vn.offset, vn.size)] = value


def _eval(state: dict, op) -> None:
    """Constant and slot tracking, just enough for stubs (adrp/ldr/br, jmp [rip+x]) and calls through a GOT
    slot. Anything else makes its output unknown."""
    o, out = op.opcode, op.output
    if out is None:
        return
    v = None
    ins = op.inputs
    if o == OP.COPY:
        v = _val(state, ins[0])
    elif o in (OP.INT_ADD, OP.INT_SUB):
        a, b = _val(state, ins[0]), _val(state, ins[1])
        if a and b and a[0] == b[0] == "c":
            mask = (1 << (out.size * 8)) - 1
            v = ("c", (a[1] + b[1] if o == OP.INT_ADD else a[1] - b[1]) & mask)
    elif o == OP.INT_ZEXT:
        a = _val(state, ins[0])
        v = a if a and a[0] == "c" else None
    elif o == OP.LOAD:
        a = _val(state, ins[1])
        if a and a[0] == "c" and out.size == 8:
            v = ("s", a[1] & _MASK64)
    _write(state, out, v)


class Analysis:
    """Which code addresses and imports never return, with the evidence. Build with `analyze`."""

    def __init__(self, image: binfmt.Image, functions: Iterable[binfmt.Function]):
        self.image = image
        self.arch = image.arch
        self.dec = _Decoder(image)
        self.slots = _import_slots(image)
        self.decisions: dict[int | str, Decision] = {}
        for sl in self.slots.values():
            if sl.imported and sl.name not in self.decisions:
                self.decisions[sl.name] = self._import_decision(sl)
        functions = list(functions)
        fs = sorted({(f.addr, f.addr + f.size, f.name) for f in functions if f.size > 0})
        self._funcs = fs
        self._starts = [f[0] for f in fs]
        self._entries = {lo: (lo, hi, name) for lo, hi, name in fs}
        # A function's other body ranges (BodyFunction): code of that function too, so a walk follows a jump into
        # them instead of taking it for a tail call. Only code no entry's range holds is found through them.
        self._more: dict[int, tuple[tuple[int, int], ...]] = {}
        for f in functions:
            more = tuple((lo, hi) for lo, hi in getattr(f, "more", ()) if hi > lo)
            if f.size > 0 and more and f.addr in self._entries:
                self._more[f.addr] = tuple(sorted(set(self._more.get(f.addr, ()) + more)))
        self._pieces = sorted((lo, hi, e) for e, more in self._more.items() for lo, hi in more)
        self._piece_starts = [p[0] for p in self._pieces]
        self._regions: dict[int, _Region] = {}
        self._prepass: dict[int, _Walk] = {}
        self._final: dict[int, _Walk] = {}
        self._prefilled = False               # every function's code checked by LLVM at the first decision

    # ---- regions: where code starts and how far it may be examined
    def _region(self, t: int) -> _Region | None:
        if t in self._regions:
            return self._regions[t]
        r = None
        j = bisect.bisect_right(self._piece_starts, t) - 1
        owner = self._pieces[j][2] if j >= 0 and t < self._pieces[j][1] else None
        if t in self._entries:
            lo, hi, name = self._entries[t]
            r = _Region(t, lo, hi, name, more=self._more.get(t, ()))
        else:
            i = bisect.bisect_right(self._starts, t) - 1
            if i >= 0 and t < self._funcs[i][1]:
                lo, hi, name = self._funcs[i]
                r = _Region(t, lo, hi, f"{name}+{t - lo:#x}", more=self._more.get(lo, ()))
            elif owner is not None:             # in another range of a function's body
                lo, hi, name = self._entries[owner]
                r = _Region(t, lo, hi, f"{name}+{t - lo:#x}", more=self._more[owner])
            else:
                seg = self.dec.segment(t)
                if seg is not None:
                    hi = min(seg[1], t + STUB_BYTES)
                    if i + 1 < len(self._starts):
                        hi = min(hi, self._starts[i + 1])
                    r = _Region(t, t, hi, f"code at {t:#x}", unnamed=True)
        if r is not None:
            self._regions[t] = r
        return r

    def _name(self, key) -> str:
        """The callee as text shows it (`shown`)."""
        if isinstance(key, str):
            return f"the import {shown(key)}"
        r = self._regions.get(key)
        return r.label if r is not None else f"{key:#x}"

    def _slot_key(self, slot: int):
        """The callee key for a jump or call through `slot`: the import's name, or None (unknown)."""
        s = self.slots.get(slot)
        return s.name if s is not None and s.imported else None

    def _import_decision(self, s: _Slot) -> Decision:
        k = KNOWN.get(s.name)
        lib, name = _shown_library(s.library), shown(s.name)
        if k is None:
            return Decision(s.name, s.name, False, "import", f"{name} is imported{lib} and is not on the list "
                            "of library functions declared noreturn", library=s.library)
        return Decision(s.name, s.name, True, "import", f"{name} is imported{lib} and declared noreturn ("
                        f"{k.citation()})", library=s.library, unwinds=k.unwinds)

    # ---- one walk over a region, given the callees assumed never to return
    def _walk(self, start: int, never: set, prepass: bool = False) -> _Walk:
        reg = self._regions[start]
        w = _Walk()
        targets = set() if prepass else self._prepass[start].targets
        seen: set[int] = set()
        stack: list[tuple[int, dict]] = [(start, {})]

        def jump(t: int, site: int, tail_kind: str) -> None:
            if reg.inside(t):
                w.targets.add(t)
                stack.append((t, {}))
                return
            r = self._region(t)
            if r is None:
                w.blockers.append(f"the jump at {site:#x} goes to {t:#x}, which is not code in this binary")
                return
            w.callees.add(t)
            self._note_callee(t, prepass)
            if t in never:
                w.ends.append(PathEnd(tail_kind, site, self._name(t), t))
            else:
                w.blockers.append(f"the tail call at {site:#x} goes to {self._name(t)}, which may return")

        def indirect(v, site: int, call: bool) -> bool:
            """Handle an indirect call or jump; True when the path ends here."""
            if v is not None and v[0] == "c":
                t = v[1] & _MASK64
                if call:
                    return direct_call(t, site)
                if reg.inside(t):              # computed jump inside: its target's tracker state is unknown
                    w.blockers.append(f"indirect jump at {site:#x}")
                    return True
                jump(t, site, "tailcall")
                return True
            key = self._slot_key(v[1]) if v is not None and v[0] == "s" else None
            if key is None:
                if not call:
                    what = (f"through the slot at {v[1]:#x}, which holds no import drdoom can name"
                            if v is not None else "(target unknown)")
                    w.blockers.append(f"indirect jump at {site:#x} {what}")
                    return True
                return False                    # an indirect call to something unknown: assume it returns
            w.callees.add(key)
            if self.decisions[key].never_returns:
                w.ends.append(PathEnd("call" if call else "tailcall", site,
                                      f"{self._name(key)} (through the slot at {v[1]:#x})", key))
                return True
            if not call:
                w.blockers.append(f"the tail call at {site:#x} goes to {self._name(key)}, which may return")
                return True
            return False

        def direct_call(t: int, site: int) -> bool:
            r = self._region(t)
            if r is None:
                return False                    # not code we know: assume it returns
            w.callees.add(t)
            self._note_callee(t, prepass)
            if t in never:
                w.ends.append(PathEnd("call", site, self._name(t), t))
                return True
            return False

        while stack:
            addr, state = stack.pop()
            if addr in seen:
                continue
            seen.add(addr)
            w.insns += 1
            if w.insns > MAX_INSNS:
                w.blockers.append(f"more than {MAX_INSNS} instructions (not analysed further)")
                break
            insn = self.dec.insn(addr)
            if insn is None:
                w.blockers.append(f"cannot decode the instruction at {addr:#x}")
                continue
            w.decoded.add(addr)
            if insn.trap:
                w.ends.append(PathEnd("trap", addr, insn.trap))
                continue
            if insn.debug_trap:
                w.blockers.append(f"the debugger trap `{insn.debug_trap}` at {addr:#x} (a debugger continues "
                                  "past it)")
                continue
            track = not insn.relative and not prepass
            st = dict(state) if track else {}
            ops = insn.ops
            todo, done_idx, falls = [0], set(), False
            while todo:
                i = todo.pop()
                if i in done_idx:
                    continue
                done_idx.add(i)
                if i >= len(ops):
                    falls = True
                    continue
                op = ops[i]
                o = op.opcode
                tgt = op.inputs[0] if op.inputs else None
                if o in (OP.BRANCH, OP.CBRANCH) and tgt.space.name == "const":
                    bits = tgt.size * 8                # a signed op offset in the constant's width
                    rel = tgt.offset & ((1 << bits) - 1)
                    rel = rel - (1 << bits) if rel >= 1 << (bits - 1) else rel
                    todo.append(i + rel)
                    if o == OP.CBRANCH:
                        todo.append(i + 1)
                    continue
                if o == OP.RETURN:
                    w.blockers.append(f"return instruction at {addr:#x}")
                    continue
                if o == OP.BRANCH:
                    jump(tgt.offset, addr, "tailcall")
                    continue
                if o == OP.CBRANCH:
                    jump(tgt.offset, addr, "tailcall")
                    todo.append(i + 1)
                    continue
                if o == OP.BRANCHIND:
                    indirect(_val(st, tgt) if track else None, addr, call=False)
                    continue
                if o == OP.CALL:
                    if tgt.space.name == "ram" and direct_call(tgt.offset, addr):
                        continue
                    st.clear()
                    todo.append(i + 1)
                    continue
                if o == OP.CALLIND:
                    if indirect(_val(st, tgt) if track else None, addr, call=True):
                        continue
                    st.clear()
                    todo.append(i + 1)
                    continue
                if track:
                    _eval(st, op)
                todo.append(i + 1)
            if falls:
                nxt = addr + insn.length
                if not reg.inside(nxt):
                    w.blockers.append(f"the code at {addr:#x} runs past the end of {reg.label} (to {nxt:#x})")
                    continue
                # Straight-line code keeps what the tracker knows (P-code temporaries end with their instruction);
                # a branch target, which other paths also reach, starts with nothing known.
                carry = {k: v for k, v in st.items() if k[0] != "unique"} \
                    if track and nxt not in targets and nxt != start else {}
                stack.append((nxt, carry))
        return w

    def _note_callee(self, t: int, prepass: bool) -> None:
        if prepass and t not in self._prepass:
            self._pending.append(t)

    # ---- the fixed point
    def _solve(self, start: int) -> None:
        """Decide `start` and every code address it can reach through calls and jumps (not yet decided)."""
        if self._region(start) is None:
            return
        if not self._prefilled:
            self._prefilled = True
            ranges = []
            for lo, hi, _ in self._funcs + self._pieces:
                try:
                    ranges.append((lo, self.image.read(lo, hi - lo)))
                except Exception:  # noqa: BLE001 - bytes the image can't give: checked when a walk decodes them
                    pass
            self.dec.checked.prefill(ranges)
        self._pending = [start]
        new: list[int] = []
        while self._pending:
            t = self._pending.pop()
            if t in self._prepass or t in self.decisions:
                continue
            self._prepass[t] = self._walk(t, set(), prepass=True)
            new.append(t)
        # Code LLVM decodes otherwise than SLEIGH (a doubled 0x66 that hides a ret inside a mov's immediate,
        # decode-check-review.md F2) may return: the prepass reads all a later walk can (and more).
        misread = {}
        for t in new:
            probs = self.dec.checked.problems(self._prepass[t].decoded)
            if probs:
                misread[t] = f"{decode_check.REASON}: {probs[0]}"
        # Greatest fixed point: everything new is assumed to never return until a walk finds a way out.
        never = {k for k, d in self.decisions.items() if d.never_returns and isinstance(k, int)} | \
            (set(new) - set(misread))
        changed = True
        while changed:
            changed = False
            for t in new:
                if t in never and self._walk(t, never).blockers:
                    never.discard(t)
                    changed = True
        for t in new:
            # A few instructions that only jump to an import are that import's stub (binfmt names Mach-O
            # __stubs as one function, sub_<address>, and ELF .plt not at all).
            reg = self._regions[t]
            w = self._walk(t, never)
            imps = {k for k in w.callees if isinstance(k, str)}
            unnamed = t not in self._entries or re.fullmatch(r"sub_[0-9a-f]+", reg.name)
            if unnamed and w.callees == imps and len(imps) == 1 and w.insns <= 6:
                reg.stub_of = imps.pop()
                reg.name, reg.unnamed = f"stub for {reg.stub_of}", False
        for t in new:                     # again, now that the stubs have names
            self._final[t] = self._walk(t, never)
        # Which of them may leave by unwinding (least fixed point: only what an unwinding callee implies).
        unwinds: set[int] = set()

        def unwinding(k) -> bool:
            if k in unwinds:
                return True
            d = self.decisions.get(k)
            return d is not None and d.unwinds
        grew = True
        while grew:
            grew = False
            for t in new:
                if t in never and t not in unwinds and any(unwinding(e.callee) for e in self._final[t].ends):
                    unwinds.add(t)
                    grew = True
        for t in new:
            w = self._final[t]
            reg = self._regions[t]
            if t in never:
                assert not w.blockers
                relies = tuple(dict.fromkeys(e.callee for e in w.ends if e.callee is not None))
                self.decisions[t] = Decision(t, reg.name, True, "code", self._because(reg.label, w),
                                             tuple(w.ends), (), w.insns, relies, unwinds=t in unwinds)
            else:
                # A return instruction is the plainest reason; otherwise the first thing found.
                blockers = sorted(w.blockers, key=lambda b: not b.startswith("return instruction"))
                if t in misread:
                    blockers.insert(0, misread[t])
                self.decisions[t] = Decision(t, reg.name, False, "code", f"{reg.label} may return: "
                                             f"{blockers[0]}", (), tuple(blockers), w.insns)

    def _because(self, label: str, w: _Walk) -> str:
        parts = []
        for e in w.ends:
            if e.kind == "trap":
                parts.append(f"the trap instruction `{e.what}` at {e.site:#x}")
            else:
                parts.append(f"{'a tail call' if e.kind == 'tailcall' else 'a call'} to {e.what} at {e.site:#x}")
        ends = ", ".join(dict.fromkeys(parts)) if parts else "a loop with no way out"
        return (f"{label} never returns: no return instruction is reachable from its entry, every "
                f"path ends in {ends} or loops, and no jump goes anywhere unknown ({w.insns} instructions "
                "examined)")

    # ---- queries
    def decision(self, key: int | str) -> Decision | None:
        """The decision for a code address (any call target) or an import name; None if `key` is not code."""
        if isinstance(key, str):
            return self.decisions.get(key)
        if key not in self.decisions:
            self._solve(key)
        return self.decisions.get(key)

    def never_returns(self, key: int | str) -> bool:
        d = self.decision(key)
        return d is not None and d.never_returns

    def never_returns_slot(self, slot: int) -> bool:
        """For a call through a pointer slot (x86-64 `call [rip+GOT]`, built with -fno-plt)."""
        key = self._slot_key(slot)
        return key is not None and self.decisions[key].never_returns

    def chain(self, key: int | str) -> list[Decision]:
        """The decisions a certificate records for `key`: its own, then each one it relies on (breadth first,
        each once)."""
        out, seen, todo = [], set(), [key]
        while todo:
            k = todo.pop(0)
            if k in seen:
                continue
            seen.add(k)
            d = self.decision(k)
            if d is None:
                continue
            out.append(d)
            todo.extend(d.relies_on)
        return out

    def why(self, key: int | str) -> list[str]:
        """The chain of reasons a certificate records: this decision, then each callee it relies on."""
        return [d.reason for d in self.chain(key)]

    def noreturn_calls(self, entry: int) -> list[NoReturnCall]:
        """The calls and tail calls inside the function at `entry` whose callee never returns: where the
        prover ends a path. (For any function, including ones that return on other paths.)"""
        if self.decision(entry) is None:
            return []
        w = self._final[entry]
        return [NoReturnCall(e.site, e.kind == "tailcall", e.callee, e.what)
                for e in w.ends if e.kind != "trap"]

    def noreturn_callee_names(self, entry: int) -> list[str]:
        """Names of the callees of `entry` that never return: what the recovered C may declare _Noreturn."""
        names = []
        for c in self.noreturn_calls(entry):
            names.append(self._source_name(c.callee) or self.decisions[c.callee].name)
        return sorted(set(names))

    def import_of(self, addr: int) -> str:
        """The import a stub at `addr` jumps to ("" if `addr` is not an import stub): how the prover tells a
        call to `setjmp` (RETURNS_TWICE) from other calls."""
        if self.decision(addr) is None:
            return ""
        r = self._regions.get(addr)
        return r.stub_of if r is not None else ""

    def _source_name(self, key) -> str:
        """The name the C source calls: a function's own name, or for an import stub (code that is not a
        known function and only jumps to an import) the import's."""
        if isinstance(key, str):
            return key
        return self.import_of(key) or (self._entries[key][2] if key in self._entries else "")


# Functions that return twice (`returns_twice`): a later longjmp resumes after their call, in the function
# that called them. Ending a path at longjmp is sound only if the function did not call one of these (the
# second return is a path symex does not model): spike/noreturn/DESIGN.md, "setjmp".
RETURNS_TWICE = frozenset({"setjmp", "_setjmp", "sigsetjmp", "__sigsetjmp", "savectx", "vfork", "getcontext"})


# =========================================================================== what the prover asks

# A part a compiler split off a function: GCC's hot/cold partitioning names it f.cold (f.cold.N in some
# versions). It is not a function: the parent jumps into it, at any of several places, with its own registers
# and stack frame, and it may jump back.
_SPLIT = re.compile(r"(.+?)\.cold(?:\.\d+)?")


def split_parent(name: str) -> str | None:
    """The function `name` is a split-off part of, else None."""
    m = _SPLIT.fullmatch(name)
    return m.group(1) if m else None


class PathEnds:
    """The questions the prover asks about an address the code calls or jumps to (spike/noreturn-jumps/
    DESIGN.md). Every answer comes from the ORIGINAL binary, and both versions get the same one: recovered C
    reaches its callees at their addresses in the original."""

    def __init__(self, image: binfmt.Image, analysis: Analysis | None = None):
        self.image = image
        self.analysis = analysis if analysis is not None else Analysis(image, image.functions.values())
        self._symbols = {f.addr: f.name for f in image.functions.values()}
        self._parts = sorted((f.addr, f.addr + f.size, f.name) for f in image.functions.values()
                             if f.size > 0 and split_parent(f.name) is not None)

    def cold_parts(self, entry: int) -> tuple[tuple[int, bytes], ...]:
        """(address, bytes) of the parts split off the function at `entry`, found by symbol name. The prover
        executes them as part of the function. (A name shared by two static functions can only make it follow
        a jump into the other one's part, which is what the machine does too: never a wrong proof.)"""
        names = {f.name for f in self.image.functions.values() if f.addr == entry}
        return tuple((lo, self.image.read(lo, hi - lo)) for lo, hi, name in self._parts
                     if split_parent(name) in names)

    def split_part(self, addr: int) -> str:
        """The split part holding `addr` ("" if none): never a callee."""
        return next((name for lo, hi, name in self._parts if lo <= addr < hi), "")

    def decision(self, addr: int) -> Decision | None:
        """Why the code at `addr` never returns; None if it may return (or nothing is known)."""
        try:
            d = self.analysis.decision(addr)
        except Exception:  # noqa: BLE001 - no answer: it may return, so no path ends there
            return None
        return d if d is not None and d.never_returns else None

    def stops_at(self, addr: int) -> bool:
        """For the concrete runs: stop at a call to `addr`, as the proof's paths end there."""
        return not self.split_part(addr) and self.decision(addr) is not None

    def returns_twice(self, addr: int) -> str:
        """The name of the returns-twice function (setjmp, vfork...) at `addr`, else ""."""
        try:
            name = self.analysis.import_of(addr) or self._symbols.get(addr, "")
        except Exception:  # noqa: BLE001
            name = self._symbols.get(addr, "")
        return name if name in RETURNS_TWICE else ""

    def name_of(self, addr: int) -> str:
        """The import or symbol name at `addr` ("" if unknown)."""
        return self.analysis.import_of(addr) or self._symbols.get(addr, "")

    def function_at(self, addr: int) -> bool:
        """Whether `addr` is certainly the entry of a function: an import's stub, or a function in the
        binary's own symbol table that is not a split part. What a JUMP must land on to count as a call."""
        if self.analysis.import_of(addr):
            return True
        return addr in self._symbols and not self.split_part(addr)

    def why(self, addr: int) -> list[str]:
        return self.analysis.why(addr)

    def assumed(self, addrs: Iterable[int]) -> tuple[list[str], list[tuple[str, str]]]:
        """What paths that end at calls or jumps to `addrs` rest on (Analysis.chain), each once: (the reasons of
        the code judged by its instructions never to return, assumption A12 in equiv.py; [(name, reason)] of the
        imported library functions taken to never return by their name alone, KNOWN, assumption A18, sorted by
        name). One code reason may name a library function too (a stub's tail call to the import): A18 covers
        that function's part."""
        code: dict[str, None] = {}
        library: dict[str, str] = {}
        for addr in sorted(addrs):
            for d in self.analysis.chain(addr):
                if d.kind == "import":
                    library.setdefault(shown(d.key), d.reason)
                else:
                    code.setdefault(d.reason, None)
        return list(code), sorted(library.items())

    def describe(self, addr: int) -> str:
        """The code at `addr` as refusal messages name it: its import or symbol name as `shown` allows, with
        the address."""
        try:
            imp = self.analysis.import_of(addr)
            r = None if imp else self.analysis._region(addr)
        except Exception:  # noqa: BLE001
            imp, r = "", None
        if imp:
            return f"{shown(imp)} ({addr:#x})"
        if r is not None:
            return r.label
        name = self._symbols.get(addr, "")
        return f"{shown(name, addr)} ({addr:#x})" if name else f"{addr:#x}"

    shown_name = staticmethod(shown)       # for symex, which does not import this module


def analyze(image: binfmt.Image, functions: Iterable[binfmt.Function] | None = None) -> Analysis:
    """Decide which of `functions` (default: the image's symbols) never return. Other call targets (stubs,
    code inside a function) are decided on demand by `Analysis.decision`."""
    a = Analysis(image, image.functions.values() if functions is None else functions)
    for lo, _, _ in a._funcs:
        a.decision(lo)
    return a


@dataclass
class BodyFunction(binfmt.Function):
    """A function whose body has more code than [addr, addr + size): `more` holds its other ranges [lo, hi)."""
    more: tuple[tuple[int, int], ...] = ()


def functions_from_bodies(funcs: dict) -> list[binfmt.Function]:
    """Function records from Ghidra's function list (decompile.DecompiledFunction: entry -> body ranges): the
    part of the range holding each entry from the entry on, and every other range of the body (with the part of
    the entry's range before the entry) in `more`, merged where ranges overlap or touch. A jump into any of them
    stays in the function; a jump anywhere else is a tail call."""
    out = []
    for entry, f in funcs.items():
        merged: list[list[int]] = []
        for lo, hi in sorted((lo, hi) for lo, hi in getattr(f, "body", ()) or () if hi > lo):
            if merged and lo <= merged[-1][1]:
                merged[-1][1] = max(merged[-1][1], hi)
            else:
                merged.append([lo, hi])
        head = next(((lo, hi) for lo, hi in merged if lo <= entry < hi), None)
        if head is None:
            continue
        more = [(lo, hi) for lo, hi in merged if (lo, hi) != head]
        if head[0] < entry:
            more.append((head[0], entry))
        out.append(BodyFunction(getattr(f, "name", f"sub_{entry:x}"), entry, head[1] - entry, tuple(sorted(more))))
    return out


# =========================================================================== the recovered C's declarations

_COMMENTS = re.compile(r"//[^\n]*|/\*.*?\*/", re.S)
_NORETURN_MARK = re.compile(r"\b_Noreturn\b|\bnoreturn\b|__noreturn__|\[\[\s*(?:__)?noreturn(?:__)?\s*\]\]|\b__dead2\b")
_CALLEE = re.compile(r"([A-Za-z_]\w*)\s*\(")
_NOT_NAMES = {"__attribute__", "__attribute", "__declspec", "noreturn", "__noreturn__", "_Noreturn",
              "__printflike", "__format__", "format", "__cold", "__dead2", "__THROW", "__nonnull"}


def declared_noreturn(c_source: str) -> set[str]:
    """Function names the C declares noreturn (_Noreturn, noreturn, __attribute__((noreturn)), [[noreturn]],
    __dead2). A lint input, not a proof input: the prover never trusts these (see check_declarations)."""
    names = set()
    text = _COMMENTS.sub(" ", c_source)
    for stmt in re.split(r"[;{}]", text):
        if not _NORETURN_MARK.search(stmt):
            continue
        cands = [m.group(1) for m in _CALLEE.finditer(stmt) if m.group(1) not in _NOT_NAMES]
        if cands:
            names.add(cands[0])
    return names


def check_declarations(c_source: str, analysis: Analysis, pinned: dict[str, int]) -> list[str]:
    """Problems with the recovered C's noreturn declarations: a callee declared noreturn that the original's
    code does not show to be noreturn. Clang emits nothing after a call to such a callee, so the recompiled
    function would run off its end where the original continues: the declaration must go (or be proven)."""
    problems = []
    for name in sorted(declared_noreturn(c_source)):
        addr = pinned.get(name)
        if addr is None:
            continue                      # defined in the C itself, or not a callee: its own code decides
        if not analysis.never_returns(addr):
            d = analysis.decision(addr)
            why = d.reason if d is not None else f"{addr:#x} is not code in the original"
            problems.append(f"the C declares {name} noreturn, but the original binary does not show that it "
                            f"never returns ({why})")
    return problems
