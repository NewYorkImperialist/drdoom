"""ABI facts of recovered C, read from clang's LLVM IR instead of from prototype text.

The prover needs to know which registers carry a function's arguments and result, and the same for every
call it makes. `cproto` guessed that from the prototype's words, and the guess was wrong in ways that hide
differences (spike/review/PROVER-REVIEW.md R4-R7, L2): a `typedef double real` hid a float, a 16-byte struct
passed by value took one register instead of two, a struct of doubles counted as integers, every struct
return was 16 bytes, and nothing checked the prototype against the C.

clang has already decided all of this when it writes IR: the `define` line of the recovered function and
each `call` in its body carry the lowered types (`{ i64, i32 }`, `[2 x i64]`, `i128`, `double`,
`byval(%struct.T)`, `sret(%struct.T)`, the `...` of a variadic call, the function-pointer type of an
indirect call). A small allocator turns those IR parameter lists into registers and stack slots (x86-64
SysV, AAPCS64; Apple arm64's differences are modelled from its own target's IR but untested against real
Apple binaries).

The C is untrusted: `build.emit_ir` compiles it with recompile's compiler, flags and checks.

API: `facts_of` (compile and read), `analyze_ir` (read IR you already have), `mismatches` (the prototype
field against the definition, as repair feedback), `signature` (onto the prover's `Signature`, plus the
reasons it can't be exact), `merge`.

Ported from the RD19 spike (spike/rd19/ctypes_clang.py on the rd/types-from-clang branch).
"""

from __future__ import annotations

import re
from dataclasses import asdict, dataclass, field
from pathlib import Path

from drdoom import build, cproto, noreturn
from drdoom import scribe as _scribe
from drdoom.arch import Arch
from drdoom.contract import APPLE_ARM64
from drdoom.symex import Signature

FLOAT_KINDS = ("float", "vector", "x87")
CLAIMED = "__drdoom_claimed"            # the prototype field, declared under this name next to the C
# The reason for a call to a variadic callee on Apple arm64 (here for the C's own calls, pipeline.make_plan for a
# callee Ghidra's prototype calls variadic): random testing can't compare those stack arguments either
# (verify.float_layout).
APPLE_VARIADIC = "Apple arm64 passes variadic arguments on the stack (not proven yet)"
APPLE_UNTESTED = ("Apple arm64: facts come from clang's Apple-target IR; Apple's own argument rules (char/short "
                  "extension, packed stack arguments, variadic arguments on the stack) are modelled but not "
                  "tested against real Apple binaries")


class FactsError(Exception):
    """The IR doesn't hold what is needed (no definition of the function, a type the reader can't size).

    Its text goes to the model as feedback, outside the binary-data markers, and may quote the IR, whose
    global and type names can be the binary's own (a callee declared with the name under <callees>): every
    IR name in it goes through `shown_ir`."""

    def __init__(self, msg: str):
        super().__init__(shown_ir(msg))


# An IR name in text: `@name`, `%name` or a quoted `@"..."` (cut off by a length limit, maybe unclosed).
_IR_NAME = re.compile(r'([@%])("(?:[^"\\]|\\.)*"?|[\w.$-]+)')
NAME_NOT_SHOWN = "<name not shown>"


def shown_ir(text: str) -> str:
    """`text` with every IR name that scribe.shown_name would not show (over 40 characters, or any character
    outside [A-Za-z0-9_.$@], so any quoted name) replaced by NAME_NOT_SHOWN."""
    def one(m: re.Match) -> str:
        name = m.group(2)
        return m.group(0) if _scribe.shown_name(name, 0) == name else m.group(1) + NAME_NOT_SHOWN
    return _IR_NAME.sub(one, text)


def shown_callee(name: str | None, addr: int | None = None) -> str:
    """A callee's name from the C (the IR's) as text outside the binary-data markers may name it: the
    name itself when scribe.shown_name allows it, else FUN_<addr>, or a description without the name when
    the address is not known."""
    if name and addr is not None:
        return _scribe.shown_name(name, addr)
    if name and _scribe.shown_name(name, 0) == name:
        return name
    return "a callee whose name is too long or unusual to show"


# --------------------------------------------------------------------------- LLVM IR types

@dataclass
class Ty:
    kind: str            # void int fp ptr vec arr struct named other
    bits: int = 0        # int width
    name: str = ""       # fp name / named struct name
    n: int = 0           # vec / arr element count
    elem: "Ty | None" = None
    elems: tuple = ()
    packed: bool = False

    def __str__(self) -> str:
        if self.kind == "int":
            return f"i{self.bits}"
        if self.kind in ("fp", "other"):
            return self.name
        if self.kind == "named":
            # As the IR spells it: quoted unless plain, so shown_ir sees the whole name.
            return f"%{self.name}" if re.fullmatch(r"[\w.$-]+", self.name, re.A) else f'%"{self.name}"'
        if self.kind == "arr":
            return f"[{self.n} x {self.elem}]"
        if self.kind == "vec":
            return f"<{self.n} x {self.elem}>"
        if self.kind == "struct":
            inner = ", ".join(str(e) for e in self.elems)
            return f"<{{ {inner} }}>" if self.packed else f"{{ {inner} }}"
        return self.kind


_FP = {"half": 2, "bfloat": 2, "float": 4, "double": 8, "x86_fp80": 16, "fp128": 16, "ppc_fp128": 16}
_NAME = r'(?:"[^"]*"|[\w.$-]+)'
_TYPE_WORD = re.compile(r"(?:void|ptr|label|metadata|token|i\d+|" + "|".join(_FP) + r")\b")


def _skip_ws(s: str, i: int) -> int:
    while i < len(s) and s[i].isspace():
        i += 1
    return i


def _balanced(s: str, i: int) -> int:
    """Index of the bracket closing the one at s[i]."""
    pairs = {"(": ")", "[": "]", "{": "}", "<": ">"}
    stack = [pairs[s[i]]]
    j = i + 1
    while j < len(s) and stack:
        c = s[j]
        if c == '"':
            j = s.index('"', j + 1)
        elif c in pairs:
            stack.append(pairs[c])
        elif c == stack[-1]:
            stack.pop()
        j += 1
    if stack:
        raise FactsError("unbalanced brackets in IR")
    return j - 1


def _skip_attrs(s: str, i: int) -> int:
    """Skip linkage, calling-convention, fast-math and attribute words (with their arguments) before a type."""
    while True:
        i = _skip_ws(s, i)
        if i < len(s) and s[i].isdigit():                  # `align 8`, `cc 10`
            i += len(re.match(r"\d+", s[i:]).group(0))
            continue
        m = re.match(r"[A-Za-z_][\w.]*", s[i:])
        if not m or _TYPE_WORD.match(s, i):
            return i
        i += m.end()
        j = _skip_ws(s, i)
        if j < len(s) and s[j] == "(":
            i = _balanced(s, j) + 1


def parse_type(s: str, i: int = 0) -> tuple[Ty, int]:
    i = _skip_ws(s, i)
    if s.startswith("<{", i):
        j = _balanced(s, i)
        return Ty("struct", elems=tuple(_split_types(s[i + 2:j - 1])), packed=True), j + 1
    if s[i] == "{":
        j = _balanced(s, i)
        return Ty("struct", elems=tuple(_split_types(s[i + 1:j]))), j + 1
    if s[i] in "<[":
        j = _balanced(s, i)
        m = re.match(r"\s*(?:vscale\s*x\s*)?(\d+)\s*x\s*(.*)", s[i + 1:j], re.S)
        if not m:
            raise FactsError(f"cannot parse IR type {s[i:j + 1]!r}")
        kind = "vec" if s[i] == "<" else "arr"
        return Ty(kind, n=int(m.group(1)), elem=parse_type(m.group(2))[0]), j + 1
    if s[i] == "%":
        m = re.match("%(" + _NAME + ")", s[i:])
        return Ty("named", name=m.group(1).strip('"')), i + m.end()
    m = re.match(r"[A-Za-z_]\w*", s[i:])
    if not m:
        raise FactsError(f"cannot parse IR type at {s[i:i + 30]!r}")
    w = m.group(0)
    i += len(w)
    if w == "void":
        return Ty("void"), i
    if w in _FP:
        return Ty("fp", name=w), i
    if w == "ptr":
        m2 = re.match(r"\s*addrspace\(\d+\)", s[i:])
        return Ty("ptr"), i + (m2.end() if m2 else 0)
    if re.fullmatch(r"i\d+", w):
        return Ty("int", bits=int(w[1:])), i
    return Ty("other", name=w), i


def _split_top(s: str) -> list[str]:
    out, depth, cur, i = [], 0, [], 0
    while i < len(s):
        c = s[i]
        if c == '"':
            j = s.index('"', i + 1)
            cur.append(s[i:j + 1])
            i = j + 1
            continue
        if c in "([{<":
            depth += 1
        elif c in ")]}>":
            depth -= 1
        if c == "," and depth == 0:
            out.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    if "".join(cur).strip():
        out.append("".join(cur).strip())
    return out


def _split_types(s: str) -> list[Ty]:
    return [parse_type(p)[0] for p in _split_top(s)]


@dataclass
class IRParam:
    ty: Ty
    attrs: dict = field(default_factory=dict)   # byval/sret -> Ty; signext/zeroext/inreg/dead_on_return -> True
    value: str = ""                              # the IR value (call sites) or parameter name (definitions)


def _parse_param(text: str) -> IRParam:
    ty, i = parse_type(text)
    rest = text[i:]
    attrs: dict = {}
    for m in re.finditer(r"\b(byval|sret|byref)\(", rest):
        attrs[m.group(1)] = parse_type(rest[m.end():_balanced(rest, m.end() - 1)])[0]
    for w in ("signext", "zeroext", "inreg", "dead_on_return"):
        if re.search(rf"\b{w}\b", rest):
            attrs[w] = True
    m = re.search(r"\balignstack\((\d+)\)", rest)
    if m:
        attrs["alignstack"] = int(m.group(1))
    m = re.search(r"([%@]" + _NAME + r"|[-\w.+]+)\s*$", rest.strip())
    return IRParam(ty, attrs, m.group(1) if m else "")


def _ret_attrs(text: str) -> dict:
    return {w: True for w in ("signext", "zeroext", "inreg") if re.search(rf"\b{w}\b", text)}


@dataclass
class IRFunc:
    name: str
    ret: Ty
    ret_attrs: dict
    params: list[IRParam]
    varargs: bool
    is_def: bool
    body: list[str] = field(default_factory=list)
    groups: tuple[str, ...] = ()     # the attribute groups (`#1`) after the parameter list


@dataclass
class IRCall:
    callee: str | None       # None: an indirect call (through a function pointer)
    ret: Ty
    ret_attrs: dict
    params: list[IRParam]
    varargs: bool            # the call's function type ends in `...`
    fixed: int               # IR parameters before the `...`
    groups: tuple[str, ...] = ()     # the call site's attribute groups (`#3`)


_CALL_HEAD = re.compile(r"\s*(?:%" + _NAME + r"\s*=\s*)?(?:tail |musttail |notail )?call\b")


class IRModule:
    def __init__(self, text: str):
        self.types: dict[str, Ty | None] = {}
        self.funcs: dict[str, IRFunc] = {}
        self.attr_groups: dict[str, str] = {}       # "#3" -> "nobuiltin returns_twice ..."
        self._parse(text)

    def has_attr(self, groups, word: str) -> bool:
        return any(re.search(r"(?<![\w\"])" + re.escape(word) + r"(?![\w\"])", self.attr_groups.get(g, ""))
                   for g in groups)

    def returns_twice(self, c: "IRCall") -> bool:
        """A call that may return twice (setjmp, vfork, ...): its call site or its callee's declaration says
        `returns_twice` (clang knows the C library's names)."""
        decl = self.funcs.get(c.callee) if c.callee else None
        return self.has_attr(c.groups, "returns_twice") or (decl is not None and
                                                           self.has_attr(decl.groups, "returns_twice"))

    def _parse(self, text: str) -> None:
        cur: IRFunc | None = None
        for line in text.splitlines():
            g = re.match(r"attributes (#\d+) = \{(.*)\}\s*$", line)
            if g:
                self.attr_groups[g.group(1)] = g.group(2)
                continue
            m = re.match(r"%(" + _NAME + r") = type (.*)$", line)
            if m:
                body = m.group(2).strip()
                self.types[m.group(1).strip('"')] = None if body == "opaque" else parse_type(body)[0]
                continue
            if line.startswith(("define ", "declare ")):
                f = self._parse_func(line)
                self.funcs[f.name] = f
                cur = f if f.is_def else None
                continue
            if cur is not None:
                if line.startswith("}"):
                    cur = None
                else:
                    cur.body.append(line)

    @staticmethod
    def _parse_func(line: str) -> IRFunc:
        is_def = line.startswith("define")
        m = re.search(r"@(" + _NAME + r")\(", line)
        if not m:
            raise FactsError(f"cannot parse IR function line {line[:120]!r}")
        head = len(line.split()[0])
        i = _skip_attrs(line, head)
        ret, _ = parse_type(line, i)
        open_at = m.end() - 1
        close = _balanced(line, open_at)
        params, varargs = [], False
        for p in _split_top(line[open_at + 1:close]):
            if p == "...":
                varargs = True
            else:
                params.append(_parse_param(p))
        groups = tuple(re.findall(r"#\d+", line[close + 1:].split("{")[0]))
        return IRFunc(m.group(1).strip('"'), ret, _ret_attrs(line[head:i]), params, varargs, is_def,
                      groups=groups)

    def calls(self, f: IRFunc) -> list[IRCall]:
        out = []
        for line in f.body:
            m = _CALL_HEAD.match(line)
            if not m:
                continue
            i = _skip_attrs(line, m.end())
            ret_attrs = _ret_attrs(line[m.end():i])
            ret, i = parse_type(line, i)
            i = _skip_ws(line, i)
            fixed, varargs = None, False
            if line[i] == "(":                                  # explicit function type: `i32 (ptr, ...)`
                j = _balanced(line, i)
                ptys = _split_top(line[i + 1:j])
                varargs = bool(ptys) and ptys[-1] == "..."
                fixed = len(ptys) - varargs
                i = _skip_ws(line, j + 1)
            if line.startswith("asm", i):
                continue                                        # inline asm is refused by the build anyway
            cm = re.match(r"([@%]" + _NAME + ")", line[i:])
            if not cm:
                raise FactsError(f"cannot parse IR call {line.strip()[:120]!r}")
            callee = cm.group(1)
            i = _skip_ws(line, i + cm.end())
            close = _balanced(line, i)
            args = [_parse_param(a) for a in _split_top(line[i + 1:close])]
            groups = tuple(re.findall(r"#\d+", line[close + 1:]))
            name = callee[1:].strip('"') if callee.startswith("@") else None
            if name and name.startswith("llvm."):
                continue                                        # intrinsics (lifetime markers, struct copies)
            out.append(IRCall(name, ret, ret_attrs, args, varargs, len(args) if fixed is None else fixed, groups))
        return out

    def retval_type(self, f: IRFunc) -> Ty | None:
        """The C return type of a definition, from its `%retval` slot (clang names it so)."""
        for line in f.body:
            m = re.match(r"\s*%retval = alloca (.+?), align \d+", line)
            if m:
                return parse_type(m.group(1))[0]
        return None

    # layout: the LP64 data layouts of both targets agree on everything used here
    def resolve(self, t: Ty) -> Ty:
        while t.kind == "named":
            r = self.types.get(t.name)
            if r is None:
                raise FactsError(f"opaque or unknown struct type {t}")
            t = r
        return t

    def size_align(self, t: Ty) -> tuple[int, int]:
        t = self.resolve(t)
        if t.kind == "int":
            b = max(1, (t.bits + 7) // 8)
            p = 1
            while p < b:
                p *= 2
            return p, min(p, 16)
        if t.kind == "fp":
            return _FP[t.name], _FP[t.name]
        if t.kind == "ptr":
            return 8, 8
        if t.kind == "vec":
            total = self.size_align(t.elem)[0] * t.n
            p = 1
            while p < total:
                p *= 2
            return p, p
        if t.kind == "arr":
            sz, al = self.size_align(t.elem)
            return sz * t.n, al
        if t.kind == "struct":
            off, mal = 0, 1
            for e in t.elems:
                sz, al = self.size_align(e)
                al = 1 if t.packed else al
                off = (off + al - 1) // al * al + sz
                mal = max(mal, al)
            return (off + mal - 1) // mal * mal, mal
        raise FactsError(f"no size for IR type {t}")

    def leaves(self, t: Ty) -> list[Ty]:
        """Scalar leaves of an IR type, in memory order."""
        t = self.resolve(t)
        if t.kind == "struct":
            return [x for e in t.elems for x in self.leaves(e)]
        if t.kind == "arr":
            return self.leaves(t.elem) * t.n
        return [t]


# --------------------------------------------------------------------------- the facts

@dataclass
class Part:
    """One register or stack slot carrying (part of) a value."""
    kind: str                    # int ptr float vector x87 memory
    width: int                   # bytes that carry the value
    loc: str                     # a register ("RDI", "XMM0", "x3", "v1", "ST0") or "stack+OFF" (from SP at the call)
    ext: str = ""                # "signext"/"zeroext": the frontend's extension attribute

    @property
    def is_float(self) -> bool:
        return self.kind in FLOAT_KINDS

    @property
    def stack_offset(self) -> int | None:
        return int(self.loc[6:]) if self.loc.startswith("stack+") else None


@dataclass
class Arg:
    index: int                   # position among the IR parameters (the hidden sret pointer excluded)
    ir_type: str
    cls: str                     # int | float | mixed | x87 | memory (byval copy on the stack) | indirect (pointer to a copy)
    size: int
    parts: list[Part]
    variadic_part: bool = False
    value: str = ""              # the IR value at a call site, the parameter name at a definition


@dataclass
class Ret:
    cls: str                     # none | int | float | mixed | x87 | sret
    size: int
    parts: list[Part]
    ir_type: str = "void"
    sret_reg: str = ""           # RDI / x8: the hidden pointer to the result
    sret_size: int = 0
    width_exact: bool = True     # False: an arm64 aggregate whose IR type ([2 x i64]) is wider than the C type


@dataclass
class AbiFacts:
    role: str                    # definition | call | declaration
    callee: str | None           # None for an indirect call
    indirect: bool
    ret: Ret
    args: list[Arg]
    variadic: bool               # the callee's type ends in `...` (prototyped)
    variadic_start: int | None   # first IR argument that belongs to the `...`
    unprototyped: bool           # K&R `int g()`: the arguments are whatever this call passes
    sets_al: bool                # x86-64: AL carries the vector-register count (variadic or unprototyped)
    stack_bytes: int = 0
    notes: list[str] = field(default_factory=list)
    returns_twice: bool = False  # a call the IR marks `returns_twice` (setjmp, vfork, ...)

    @property
    def has_float(self) -> bool:
        return any(p.is_float for p in self.ret.parts) or any(p.is_float for a in self.args for p in a.parts)

    def to_json(self) -> dict:
        d = asdict(self)
        d["has_float"] = self.has_float
        return d


@dataclass
class FunctionFacts:
    abi: str
    definition: AbiFacts
    calls: list[AbiFacts]
    claimed: AbiFacts | None = None          # the prototype field, as a declaration next to the C
    untested: list[str] = field(default_factory=list)

    @property
    def has_float(self) -> bool:
        return self.definition.has_float or any(c.has_float for c in self.calls)


# --------------------------------------------------------------------------- ABI allocators

def _kind(m: IRModule, t: Ty) -> tuple[str, int]:
    t = m.resolve(t)
    if t.kind == "int":
        return "int", max(1, (t.bits + 7) // 8)
    if t.kind == "ptr":
        return "ptr", 8
    if t.kind == "fp":
        return ("x87" if t.name in ("x86_fp80", "ppc_fp128") else "float"), _FP[t.name]
    if t.kind == "vec":
        return "vector", m.size_align(t)[0]
    raise FactsError(f"unsupported IR scalar {t}")


def _ext(attrs: dict) -> str:
    return "signext" if attrs.get("signext") else "zeroext" if attrs.get("zeroext") else ""


def _cls(parts: list[Part]) -> str:
    if parts and all(p.kind == "x87" for p in parts):
        return "x87"
    ks = {p.is_float for p in parts}
    return "mixed" if ks == {True, False} else "float" if ks == {True} else "int"


def _regs(w: int) -> int:
    """General registers an integer of w bytes takes: one per 8 bytes (_BitInt(65..128) takes two, as
    __int128; signature review 9 F2). Wider integers are passed in memory, so never reach here as such."""
    if w > 16:
        raise FactsError(f"a {w}-byte integer in registers (the prover models at most 16)")
    return (w + 7) // 8


class _X86:
    GPR = ("RDI", "RSI", "RDX", "RCX", "R8", "R9")

    def __init__(self, m: IRModule):
        self.m, self.gpr, self.vec, self.stack = m, 0, 0, 0

    def _stack(self, size: int, align: int) -> str:
        align = max(8, align)
        off = (self.stack + align - 1) // align * align
        self.stack = off + (size + 7) // 8 * 8
        return f"stack+{off}"

    def arg(self, p: IRParam, index: int) -> Arg:
        m = self.m
        if "byval" in p.attrs:
            sz, al = m.size_align(p.attrs["byval"])
            return Arg(index, f"byval({p.attrs['byval']})", "memory", sz, [Part("memory", sz, self._stack(sz, al))])
        parts: list[Part] = []
        for lf in m.leaves(p.ty):
            k, w = _kind(m, lf)
            if k in ("int", "ptr"):
                need = _regs(w)
                if self.gpr + need <= 6:
                    for r in range(need):
                        parts.append(Part(k, min(8, w - 8 * r), self.GPR[self.gpr + r], _ext(p.attrs)))
                    self.gpr += need
                else:   # an __int128 never splits between the last register and the stack; a later
                    # argument still gets the register that was left (what clang >= 18 does)
                    parts.append(Part(k, w, self._stack(w, w), _ext(p.attrs)))
            elif k == "float" or (k == "vector" and w <= 16):
                if self.vec < 8:
                    parts.append(Part(k, w, f"XMM{self.vec}"))
                    self.vec += 1
                else:
                    parts.append(Part(k, w, self._stack(w, w)))
            else:                           # x87 long double, wider vectors: memory
                parts.append(Part(k, w, self._stack(w, w)))
        return Arg(index, str(p.ty), _cls(parts), sum(x.width for x in parts), parts)

    def ret(self, f_ret: Ty, ret_attrs: dict, params: list[IRParam]) -> Ret:
        m = self.m
        if params and "sret" in params[0].attrs:
            self.gpr = 1
            sz, _ = m.size_align(params[0].attrs["sret"])
            return Ret("sret", sz, [], str(params[0].attrs["sret"]), "RDI", sz)
        if m.resolve(f_ret).kind == "void":
            return Ret("none", 0, [])
        gi = vi = xi = 0
        parts = []
        for lf in m.leaves(f_ret):
            k, w = _kind(m, lf)
            if k in ("int", "ptr"):
                if w > 8:
                    parts += [Part(k, 8, "RAX"), Part(k, w - 8, "RDX")]
                    gi = 2
                else:
                    parts.append(Part(k, w, ("RAX", "RDX", "?")[min(gi, 2)], _ext(ret_attrs)))
                    gi += 1
            elif k == "x87":
                parts.append(Part(k, w, f"ST{xi}"))
                xi += 1
            else:
                parts.append(Part(k, w, f"XMM{vi}"))
                vi += 1
        return Ret(_cls(parts), sum(x.width for x in parts), parts, str(f_ret))


class _A64:
    def __init__(self, m: IRModule, apple: bool, nfixed: int | None):
        self.m, self.apple, self.nfixed = m, apple, nfixed
        self.gpr = self.vec = self.stack = 0

    def _stack(self, size: int, align: int, variadic: bool = False) -> str:
        packed = self.apple and not variadic           # Apple packs named stack arguments (untested)
        align, unit = (max(1, min(align, 8)), 1) if packed else (max(8, align), 8)
        off = (self.stack + align - 1) // align * align
        self.stack = off + (size + unit - 1) // unit * unit
        return f"stack+{off}"

    def arg(self, p: IRParam, index: int) -> Arg:
        m = self.m
        lvs = [_kind(m, lf) for lf in m.leaves(p.ty)]
        variadic = self.apple and self.nfixed is not None and index >= self.nfixed
        agg = m.resolve(p.ty).kind in ("arr", "struct")
        fp = [k for k, _ in lvs if k in ("float", "vector")]
        is_hfa = agg and len(fp) == len(lvs) and len(lvs) <= 4 and len({w for _, w in lvs}) == 1
        total = sum(w for _, w in lvs)
        parts: list[Part] = []
        if variadic:                                   # Apple: every variadic argument on the stack (untested)
            parts.append(Part(lvs[0][0] if len(lvs) == 1 else "memory", total, self._stack(total, 8, True)))
        elif is_hfa or (not agg and lvs[0][0] in ("float", "vector")):
            if self.vec + len(lvs) <= 8:
                for k, w in lvs:
                    parts.append(Part(k, w, f"v{self.vec}"))
                    self.vec += 1
            else:
                self.vec = 8
                parts.append(Part("memory" if agg else lvs[0][0], total, self._stack(total, 8)))
        else:                                          # integer scalar / integer block
            regs = sum(_regs(w) for _, w in lvs)
            if p.attrs.get("alignstack") == 16 or any(w > 8 for _, w in lvs):
                self.gpr += self.gpr % 2               # AAPCS64 C.8: 16-aligned values start on an even register
            if self.gpr + regs <= 8:
                for k, w in lvs:
                    for r in range(_regs(w)):
                        parts.append(Part(k, min(8, w - 8 * r), f"x{self.gpr}", _ext(p.attrs)))
                        self.gpr += 1
            else:
                self.gpr = 8
                kind = "memory" if agg else lvs[0][0]
                parts.append(Part(kind, total, self._stack(total, 16 if p.attrs.get("alignstack") == 16 else 8)))
        cls = "memory" if parts[0].kind == "memory" else _cls(parts)
        if p.attrs.get("dead_on_return") and m.resolve(p.ty).kind == "ptr":
            cls = "indirect"                           # a struct over 16 bytes: a pointer to the caller's copy
        return Arg(index, str(p.ty), cls, total, parts)

    def ret(self, f_ret: Ty, ret_attrs: dict, params: list[IRParam]) -> Ret:
        m = self.m
        if params and "sret" in params[0].attrs:
            sz, _ = m.size_align(params[0].attrs["sret"])
            return Ret("sret", sz, [], str(params[0].attrs["sret"]), "x8", sz)
        if m.resolve(f_ret).kind == "void":
            return Ret("none", 0, [])
        gi = vi = 0
        parts = []
        t = m.resolve(f_ret)
        for lf in m.leaves(f_ret):
            k, w = _kind(m, lf)
            if k in ("int", "ptr"):
                for r in range(_regs(w)):
                    parts.append(Part(k, min(8, w - 8 * r), f"x{gi}", _ext(ret_attrs)))
                    gi += 1
            else:
                parts.append(Part(k, w, f"v{vi}"))
                vi += 1
        exact = not (t.kind in ("arr", "struct") and any(p.kind in ("int", "ptr") for p in parts))
        return Ret(_cls(parts), sum(x.width for x in parts), parts, str(f_ret), width_exact=exact)


def _lower(m: IRModule, arch: Arch, abi: str, role: str, callee: str | None, ret: Ty, ret_attrs: dict,
           params: list[IRParam], varargs: bool, fixed: int, unproto: bool) -> AbiFacts:
    x86 = arch.name == "x86_64"
    sret = bool(params) and "sret" in params[0].attrs
    real = params[1:] if sret else params
    nfixed = max(0, fixed - sret) if varargs else None
    al = _X86(m) if x86 else _A64(m, abi == APPLE_ARM64, nfixed)
    r = al.ret(ret, ret_attrs, params)
    args: list[Arg] = []
    for i, p in enumerate(real):
        a = al.arg(p, i)
        a.value = p.value
        a.variadic_part = nfixed is not None and i >= nfixed
        args.append(a)
    variadic = varargs and not unproto
    return AbiFacts(role, callee, role == "call" and callee is None, r, args, variadic,
                    nfixed if variadic else None, unproto, x86 and (varargs or unproto), al.stack)


# --------------------------------------------------------------------------- reading a module

def claimed_declaration(prototype: str) -> str:
    """The prototype field as a declaration under `CLAIMED`, plus a use so clang emits it."""
    decl = cproto.rename(prototype, CLAIMED)
    decl = re.sub(r"\b(?:static|inline|__inline|__inline__|extern|_Noreturn)\b", " ", decl)
    return f"\n{decl.strip()};\nvoid *{CLAIMED}_ref = (void *)&{CLAIMED};\n"


def analyze_ir(ir: str, func: str, arch: Arch, abi: str = "", claimed: str | None = None) -> FunctionFacts:
    """Facts for the definition of `func` in `ir` and for every call in its body (direct and indirect); with
    `claimed`, also for that declared function (the prototype field)."""
    m = IRModule(ir)
    f = m.funcs.get(func)
    if f is None or not f.is_def:
        raise FactsError(f"{func} is not defined in the C (or never emitted, e.g. an unused static function)")
    d = _lower(m, arch, abi, "definition", func, f.ret, f.ret_attrs, f.params, f.varargs, len(f.params), False)
    if not d.ret.width_exact:                         # arm64 [2 x i64] for a 9-15 byte struct: ask %retval
        rt = m.retval_type(f)
        if rt is not None and m.resolve(rt).kind == "struct":
            size = m.size_align(rt)[0]
            if 8 < size <= 16 and len(d.ret.parts) == 2:
                d.ret.parts[1].width = size - 8
                d.ret.size, d.ret.width_exact = size, True
    calls = []
    for c in m.calls(f):
        decl = m.funcs.get(c.callee) if c.callee else None
        # `int g();` is `declare i32 @g(...)` with no fixed parameters: a call passes what it passes.
        unp = bool(decl and decl.varargs and not decl.params and not decl.is_def)
        fa = _lower(m, arch, abi, "call", c.callee, c.ret, c.ret_attrs, c.params, c.varargs and not unp,
                    c.fixed if not unp else 0, unp)
        if unp:
            fa.notes.append("callee declared without a prototype (K&R): the arguments are those of this call")
        if c.callee is None:
            fa.notes.append("indirect call: the ABI comes from the function-pointer type at this call")
        fa.returns_twice = m.returns_twice(c)
        calls.append(fa)
    cl = None
    if claimed is not None:
        g = m.funcs.get(claimed)
        if g is None:
            raise FactsError("the prototype field did not produce a declaration")
        unp = bool(g.varargs and not g.params)
        cl = _lower(m, arch, abi, "declaration", claimed, g.ret, g.ret_attrs, g.params, g.varargs and not unp,
                    len(g.params), unp)
    return FunctionFacts(abi, d, calls, cl, [APPLE_UNTESTED] if abi == APPLE_ARM64 else [])


def facts_of(c_source: str, func: str, arch: Arch, abi: str = "", prototype: str | None = None,
             workdir: Path | None = None, ir: str | None = None) -> FunctionFacts:
    """The facts of `func` in `c_source`, and of the prototype field (declared under another name after the C).
    Raises build.BuildError, FactsError, cproto.PrototypeError.

    `ir`: the IR the code was built from (`build.Recompiled.ir`). The definition's and the calls' facts are
    read from it, so they describe the object that is proven and tested, whatever the C's text does. Only the
    prototype field needs a compile of its own (its declaration must not reach the object); that compile has
    recompile's compiler, flags, checks and file name, and the definition it gives must be the same as in `ir`.
    Without `ir`, everything comes from that one compile."""
    if ir is None or prototype:
        src = c_source + (claimed_declaration(prototype) if prototype else "")
        own = analyze_ir(build.emit_ir(src, arch, abi, workdir, stem=func), func, arch, abi,
                         CLAIMED if prototype else None)
        if ir is None:
            return own
    facts = analyze_ir(ir, func, arch, abi)
    if prototype:
        if own.definition != facts.definition:
            raise FactsError("the C compiles to a different definition when the prototype field is declared "
                             "after it")
        facts.claimed = own.claimed
    return facts


# --------------------------------------------------------------------------- prototype vs definition

_FLOAT_NAMES = {"half": "_Float16", "bfloat": "__bf16", "float": "float", "double": "double",
                "x86_fp80": "long double", "fp128": "long double"}
_INT_NAMES = {1: "a 1-byte integer (char, bool, int8_t)", 2: "a 2-byte integer (short, int16_t)",
              4: "a 4-byte integer (int, uint32_t)", 8: "an 8-byte integer or pointer (long, uint64_t, a pointer)"}


def _part_text(p: Part) -> str:
    what = {"float": "floating-point", "ptr": "pointer", "int": "integer"}.get(p.kind, p.kind)
    return f"{p.loc} ({what}, {p.width} byte{'s' if p.width != 1 else ''})"


def _ret_shape(r: Ret) -> tuple:
    # An arm64 aggregate's IR type ([2 x i64]) can be wider than the C type; a declaration can't be refined
    # from %retval like a definition, so compare such returns by IR type and registers only.
    if not r.width_exact or r.ir_type.startswith("["):
        return (r.cls, r.ir_type, [(p.kind, p.loc) for p in r.parts])
    return (r.cls, r.size, [(p.kind, p.width, p.loc) for p in r.parts])


def describe_ret(r: Ret) -> str:
    if r.cls == "none":
        return "void"
    if r.cls == "sret":
        return f"a {r.sret_size}-byte struct through a hidden pointer"
    if len(r.parts) == 1:
        p = r.parts[0]
        if p.is_float:
            return _FLOAT_NAMES.get(r.ir_type, f"a {p.width}-byte floating-point or vector value")
        return _INT_NAMES.get(p.width, f"a {p.width}-byte integer")
    return f"a {r.size}-byte value in " + " and ".join(_part_text(p) for p in r.parts)


def _args_text(f: AbiFacts) -> str:
    parts = [_part_text(p) for a in f.args for p in a.parts]
    return ", ".join(parts) if parts else "no arguments"


def mismatches(claimed: AbiFacts, actual: AbiFacts) -> list[str]:
    """Where the prototype field disagrees with the definition in the C, as repair feedback (empty: agrees)."""
    out = []
    a, b = claimed, actual
    if _ret_shape(a.ret) != _ret_shape(b.ret):
        out.append(f"the prototype says {describe_ret(a.ret)} but the body returns {describe_ret(b.ret)}")
    if a.unprototyped != b.unprototyped:
        out.append("the prototype has an empty parameter list `()`, which in C means unspecified arguments; "
                   "write `(void)` or list the parameters exactly as the definition does" if a.unprototyped else
                   "the definition has no prototype (K&R style); write a prototyped definition")
    elif not a.unprototyped:
        pa = [(p.kind, p.width, p.loc) for x in a.args for p in x.parts]
        pb = [(p.kind, p.width, p.loc) for x in b.args for p in x.parts]
        if pa != pb:
            out.append(f"the prototype passes {_args_text(a)} but the definition takes {_args_text(b)}")
        if a.variadic != b.variadic:
            out.append("the prototype is variadic (`...`) but the definition is not" if a.variadic else
                       "the definition is variadic (`...`) but the prototype is not")
    return out


# --------------------------------------------------------------------------- onto the prover's Signature

# A call that returns twice (setjmp): after a longjmp, control comes back from it a second time, with this
# function's frame as the longjmp left it. symex models one return only (spike/noreturn/DESIGN.md, "setjmp").
RETURNS_TWICE_TEXT = ("{who} may return twice (setjmp, sigsetjmp, vfork, getcontext): its second return, after "
                      "a longjmp, is a path the prover does not model")


def returns_twice_name(name: str | None) -> str | None:
    """The C library name of a function that returns twice (noreturn.RETURNS_TWICE) that `name` spells, in
    its Mach-O (`_setjmp`), versioned ELF (`setjmp@GLIBC_2.2.5`) or stub (`setjmp@plt`) form too."""
    if not name:
        return None
    base = name.split("@")[0]
    for cand in (base, base[1:] if base.startswith("_") else None):
        if cand and cand in noreturn.RETURNS_TWICE:
            return cand
    return None


def _gpr_index(arch: Arch, loc: str) -> int | None:
    names = [r.upper() for r in arch.arg_regs]
    return names.index(loc.upper()) if loc.upper() in names else None


_VREG = re.compile(r"(?:XMM|v)(\d)")


def _float_reg(p: Part) -> int | None:
    """The vector register index of a scalar float or double part the prover compares (Signature.float_args,
    float_ret), or None for anything it doesn't model: a vector type, x87 or binary128 long double, half
    precision, a float on the stack."""
    m = _VREG.fullmatch(p.loc)
    if p.kind != "float" or p.width not in (4, 8) or m is None or int(m.group(1)) >= 8:
        return None
    return int(m.group(1))


def _float_text(p: Part) -> str:
    if p.kind == "x87" or (p.kind == "float" and p.width == 16):
        return f"a long double (in {p.loc})"
    if p.kind == "vector":
        return f"a vector value (in {p.loc})"
    if p.stack_offset is not None:
        return f"a floating-point value on the stack ({p.loc})"
    return f"a {p.width}-byte floating-point value (in {p.loc})"


# The reason for a call through a function pointer with stack arguments (signature). pipeline.make_plan drops
# it when it can give the prover the pointer's type at every such call (Plan.site).
POINTER_STACK = "a call through a function pointer passes arguments on the stack, which the prover does not compare yet"


def signature(f: AbiFacts, arch: Arch, abi: str = "", addr: int | None = None) -> tuple[Signature, list[str]]:
    """`f` as the prover's `Signature` (widths in bytes, integer registers by position, then 8-byte stack
    slots; float and double values by vector register), and plain reasons why the prover can't compare it
    exactly. Any reason means: not PROVEN.

    Signature.has_float is set for a float or vector value anywhere in `f`; float_args / float_ret give the
    scalar float and double parts in vector registers, and float_exact says they are all of them. Any other
    floating-point or vector value (a vector type, long double, half precision, a float on the stack) gives a
    reason, and the prover refuses calls to such a callee.

    The reasons name a direct call's callee through `shown_callee` (FUN_<addr> with `addr`, the callee's
    address, for a name scribe.shown_name would not show), since they are shown outside the markers."""
    who = ("the function" if f.role == "definition" else
           "a call through a function pointer" if f.indirect else f"the call to {shown_callee(f.callee, addr)}")
    reasons: list[str] = []
    float_args: list[tuple[int, int]] = []
    float_ret: list[tuple[int, int]] = []
    exact = True
    if f.returns_twice:
        reasons.append(RETURNS_TWICE_TEXT.format(who=who))
    r = f.ret
    if r.cls == "none":
        ret_bytes = 0
    elif r.cls == "sret":
        ret_bytes = 8
        reasons.append(f"{who} returns a {r.sret_size}-byte struct through a hidden pointer ({r.sret_reg})")
    else:
        ints = [p for p in r.parts if not p.is_float]
        ret_bytes = (ints[0].width if len(ints) == 1 else 8 + ints[1].width if len(ints) == 2 else 8) if ints else 0
        for p in r.parts:
            if not p.is_float:
                continue
            i = _float_reg(p)
            if i is None or i >= len(arch.vector_ret_regs):
                exact = False
                reasons.append(f"{who} returns {_float_text(p)}, which the prover does not model")
            else:
                float_ret.append((i, p.width))
    regs: list[tuple[int, int]] = []            # (register index, width)
    if r.cls == "sret" and _gpr_index(arch, r.sret_reg) == 0:
        regs.append((0, 8))                     # x86-64: the hidden pointer is the first argument (RDI)
    stack: list[tuple[int, int]] = []           # (offset, width)
    for a in f.args:
        in_reg = [p for p in a.parts if p.stack_offset is None]
        on_stack = [p for p in a.parts if p.stack_offset is not None]
        if in_reg and on_stack:
            reasons.append(f"{who}: argument {a.index} is split between a register and the stack")
        if a.cls == "indirect" and f.role != "definition":
            reasons.append(f"{who}: argument {a.index} is a struct over 16 bytes passed by value, as a pointer "
                           "to a copy in the caller's frame")
        for p in a.parts:
            if p.is_float:
                i = _float_reg(p)
                if i is None:
                    exact = False
                    reasons.append(f"{who}: argument {a.index} is {_float_text(p)}, which the prover does not model")
                else:
                    float_args.append((i, p.width))
            elif p.kind == "memory":
                reasons.append(f"{who}: argument {a.index} is a {p.width}-byte struct passed by value on the stack")
            elif p.stack_offset is None:
                i = _gpr_index(arch, p.loc)
                if i is None:
                    reasons.append(f"{who}: argument {a.index} is in {p.loc}, which the prover does not compare")
                else:
                    regs.append((i, p.width))
            else:
                for k in range(0, p.width, 8):          # a 16-byte value takes two slots
                    stack.append((p.stack_offset + k, min(8, p.width - k)))
    widths: list[int] = []
    for idx, w in sorted(regs):
        if idx > len(widths):
            reasons.append(f"{who} skips argument register(s) {', '.join(arch.arg_regs[len(widths):idx])}")
            widths += [8] * (idx - len(widths))
        if idx < len(widths):
            widths[idx] = max(widths[idx], w)
        else:
            widths.append(w)
    if stack:
        # Stack slots go into the Signature only in the layout the prover and the replay model (8-byte slots
        # from SP, right after the last register); any other layout is a reason, and its slots are left out so
        # differential testing doesn't read them at the wrong places.
        ok = True
        if abi == APPLE_ARM64:
            reasons.append(f"{who} passes arguments on the stack, which Apple arm64 lays out differently "
                           "(untested; not proven yet)")
            ok = False
        if len(widths) < len(arch.arg_regs):
            # An argument went to the stack while a register was still free (e.g. an __int128 at the last
            # register): the Signature's slots would start at the wrong place.
            reasons.append(f"{who} passes arguments on the stack before all argument registers are used")
            ok = False
        if [off for off, _ in sorted(stack)] != [8 * k for k in range(len(stack))]:
            reasons.append(f"{who} passes stack arguments that are not in consecutive 8-byte slots")
            ok = False
        if f.indirect:
            # A call through a function pointer has no Signature of its own in the prover: the pipeline hands it
            # the pointer's type as a call-site one (pipeline.make_plan, Plan.site) when every call through a
            # pointer in the C has the same type, and drops this reason then (coverage gap G13).
            reasons.append(POINTER_STACK)
        if ok:
            widths += [w for _, w in sorted(stack)]
    if abi == APPLE_ARM64 and f.variadic and f.role != "declaration":
        reasons.append(f"{who} is variadic: {APPLE_VARIADIC}")
    ints = [p for p in r.parts if not p.is_float] if r.cls == "int" else []
    ext = {"signext": "sext", "zeroext": "zext"}.get(ints[0].ext, "") if len(ints) == 1 else ""
    sig = Signature(ret_bytes, widths, variadic=f.variadic or f.unprototyped, has_float=f.has_float, ret_ext=ext,
                    float_args=tuple(sorted(float_args)), float_ret=tuple(sorted(float_ret)),
                    float_exact=f.has_float and exact)
    return sig, list(dict.fromkeys(reasons))


def merge(sigs: list[Signature]) -> Signature:
    """One Signature covering several views of one callee (its known prototype and each call site): the
    widest return, the most arguments at the widest width each. Comparing more can only report more."""
    n = max((len(s.arg_bytes) for s in sigs), default=0)
    widths = [max((s.arg_bytes[i] for s in sigs if i < len(s.arg_bytes)), default=0) for i in range(n)]
    ret = max((s.ret_bytes for s in sigs), default=8)
    # The extension of a narrow result only when every view of that width agrees on it.
    exts = {s.ret_ext for s in sigs if s.ret_bytes == ret}
    # Floating-point values: every float argument any view declares, at the widest width (comparing more can
    # only report more). A result register two views give different widths is not modelled (sharing the wider
    # one would trust the bytes the narrower view calls junk), nor are floats a view doesn't describe exactly.
    fargs: dict[int, int] = {}
    fret: dict[int, set[int]] = {}
    for s in sigs:
        for i, w in s.float_args:
            fargs[i] = max(fargs.get(i, 0), w)
        for i, w in s.float_ret:
            fret.setdefault(i, set()).add(w)
    has_float = any(s.has_float for s in sigs)
    exact = has_float and all(s.float_exact for s in sigs if s.has_float) and all(len(w) == 1 for w in fret.values())
    return Signature(ret, widths, variadic=any(s.variadic for s in sigs), has_float=has_float,
                     ret_ext=exts.pop() if len(exts) == 1 else "", float_args=tuple(sorted(fargs.items())),
                     float_ret=tuple(sorted((i, min(w)) for i, w in fret.items())), float_exact=exact)


def summary(ff: FunctionFacts, reasons: list[str] | None = None) -> dict:
    """What report.json keeps: the shape of the function and of each call (indirect ones included)."""
    def one(f: AbiFacts) -> dict:
        d = {"ret": describe_ret(f.ret), "ret_parts": [[p.loc, p.width, p.kind] for p in f.ret.parts],
             "args": [[p.loc, p.width, p.kind] for a in f.args for p in a.parts]}
        if f.role == "call":
            d["callee"] = f.callee
            d["indirect"] = f.indirect
        if f.variadic:
            d["variadic_start"] = f.variadic_start
        if f.unprototyped:
            d["unprototyped"] = True
        if f.has_float:
            d["float"] = True
        return d
    out = {"abi": ff.abi, "definition": one(ff.definition), "calls": [one(c) for c in ff.calls]}
    if reasons:
        out["unsupported"] = list(reasons)
    if ff.untested:
        out["untested"] = list(ff.untested)
    return out
