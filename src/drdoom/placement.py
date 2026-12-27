"""Where the recompiled code's own sections sit, as variables of the proof (assumption A16 in equiv.py).

The recovered C's own objects (a static buffer, a const table, a string literal, its jump tables, the function
itself) are placed by whatever linker builds the final program, not where drdoom links them. A proof that
holds only at drdoom's layout can rest on a coincidence: `(long)buf + k[i]`, with k[i] chosen so the sum is an
address of the original at drdoom's layout, or a pointer `buf + K` stored in the C's own read-only data
(spike/patches/burn/x86-literal-gaps-design.md, cases (a) and (b2)).

So every own output section s gets a variable D_s, its distance from drdoom's address for it, and the proof
holds for every D_s a linker could pick (aligned as the section requires, in user address space, where every
relocation lld applied to the C's object still fits, overlapping nothing else: `Placement.assumptions`).
D_s = 0 is drdoom's layout, so this only adds states. The relocations are those of the third link (below),
kept with --emit-relocs: each one's field has a width, and a placement that leaves the value out of it is one
the linker refuses (red team of A16, F1 and F2: a range taken from the code model instead was narrower than
what lld accepts).

Which constants of the recompiled code, and which words of its read-only data, are addresses in its own
sections is read off a third link of the same object with each own section moved by its own distance
(build.Recompiled.own): a value that differs by exactly section s's distance is an address in s (or computed
from one); a value that is the same is a number or an address of the original (the original's symbols do not
move in that link).

Also here: what the pipeline asks of placement (`for_pair`, the arguments of a placed proof; `send_back`, the
repair text when the C matches the original only at drdoom's layout) and `own_rodata_problems`, the
address-literal check for the words of the C's own read-only data where the original can move (design part 2).

Known limits (docs/known-gaps.md has the first): one variable per output section, not per input section (lld merges
.rodata, .rodata.cst* and .rodata.str* into one, so the distance between a string literal and a const table is
fixed here though a real link may change it); an own address truncated to 16 bits or less looks like a
number (the distances have their low 20 bits clear)."""

from __future__ import annotations

import bisect
from dataclasses import dataclass, field

import z3

from drdoom.arch import Arch
from drdoom.symex import Unsupported

# The distances of the third link: 4**k MiB for the k-th own section, so a difference made of at most one
# of each (with sign) decodes uniquely, and every one is page-aligned (arm64 adrp) and keeps x86-64's small
# code model (< 2 GiB) for any image below 1 GiB.
MAX_SECTIONS = 5
# The most alignment A16 takes for an own section (build._own_layout): a page. Less is always sound (more
# placements), and recheck refuses a certificate that claims more.
MAX_ALIGN = 0x1000


def section_delta(k: int) -> int:
    return 1 << (20 + 2 * k)


@dataclass
class OwnSection:
    name: str
    addr: int
    size: int
    align: int
    delta: int                  # how far the third link moved it
    writable: bool
    executable: bool
    data: bytes | None = None   # read-only contents at drdoom's layout (None: writable, code or NOBITS)
    moved: bytes | None = None  # the same bytes in the third link


@dataclass(frozen=True)
class OwnReloc:
    """A relocation lld applied to the C's object (build._relocations): a field of `type` (lief's name, such
    as X86_64_32S) at offset `at` of own section `src`, holding an address in own section `dst` at offset
    `off` (the addend included), or with dst None the fixed address `off` (an original's symbol plus the
    addend)."""
    type: str
    src: int
    at: int
    dst: int | None
    off: int


@dataclass
class OwnLayout:
    """The recompiled object's own sections, the function's code in the third link (at its address plus
    its section's delta), and the relocations lld applied (which fields must still fit wherever the sections
    go)."""
    sections: list[OwnSection]
    moved_code: bytes
    relocs: list[OwnReloc] = field(default_factory=list)
    # the files these come from, kept in the build's folder, and their sha256 (the certificate header names
    # them: spike/recheck/recheck.py --object recomputes the A16 lines from them)
    object_name: str = ""
    object_sha256: str = ""
    link_name: str = ""
    link_sha256: str = ""


# What a relocation's field holds and the values lld accepts there (lld's checkInt / checkUInt /
# checkIntUInt for the type; the ELF psABIs): a placement that leaves a value out of range is one no linker
# makes. "abs": the address S + A; "rel": S + A - P, with P the field's own address; "page": arm64 adrp's
# page(S + A) - page(P), within 0xfff of S + A - P either way (the fit is widened by that). A type not listed
# keeps no section anywhere (more placements: a weaker claim, never a wrong one).
_FIELDS: dict[str, tuple[str, int, int]] = {
    "X86_64_32": ("abs", 0, 2**32 - 1),
    "X86_64_32S": ("abs", -2**31, 2**31 - 1),
    "X86_64_PC32": ("rel", -2**31, 2**31 - 1),
    "X86_64_PLT32": ("rel", -2**31, 2**31 - 1),
    "AARCH64_ABS32": ("abs", -2**31, 2**32 - 1),
    "AARCH64_PREL32": ("rel", -2**31, 2**32 - 1),
    "AARCH64_ADR_PREL_PG_HI21": ("page", -2**32, 2**32 - 1),    # adrp: +-4 GiB of the instruction's page
    "AARCH64_ADR_PREL_LO21": ("rel", -2**20, 2**20 - 1),        # adr
    "AARCH64_LD_PREL_LO19": ("rel", -2**20, 2**20 - 1),         # ldr literal
    "AARCH64_CONDBR19": ("rel", -2**20, 2**20 - 1),
    "AARCH64_TSTBR14": ("rel", -2**15, 2**15 - 1),
    # No CALL26 or JUMP26 (b, bl): out of their +-128 MiB a linker adds a range-extension thunk (lld's
    # __AArch64AbsLongThunk_*, ld64's branch islands) instead of refusing, so they keep nothing anywhere (red
    # team of A16, round 2, G3). A thunk clobbers only x16 and x17, which every call clobbers anyway. No other
    # row has a fallback: lld makes thunks for CALL26 and JUMP26 only, and x86-64 none at all.
}
_PAGE = 0xFFF
# Where user code is: x86-64's lower canonical half, arm64's 48-bit virtual addresses; from the first page.
_TOP = {"x86_64": 2**47, "aarch64": 2**48}
_FLOOR = 0x1000


@dataclass(frozen=True)
class Fit:
    """lo <= start(plus) - start(minus) + c <= hi for every c from cmin to cmax, with start(k) section k's
    placed address and a missing section (None) left out: the relocations of one type from section `minus`
    (or to a fixed address) to section `plus` (or from a fixed field), together."""
    type: str
    plus: int | None
    minus: int | None
    cmin: int
    cmax: int
    lo: int
    hi: int


def fits_of(relocs: list[OwnReloc]) -> list[Fit]:
    """The constraints the relocations put on the placement, one per (type, plus, minus), in a fixed order.
    A field and target in the same section give none (their distance is the link's)."""
    groups: dict[tuple[str, int | None, int | None], list[int]] = {}
    for r in relocs:
        spec = _FIELDS.get(r.type)
        if spec is None:
            continue
        kind = spec[0]
        if kind == "abs":
            if r.dst is None:
                continue                # a fixed address in a field: the original's, which doesn't move
            key, c = (r.type, r.dst, None), r.off
        else:
            if r.dst == r.src:
                continue
            key, c = (r.type, r.dst, r.src), r.off - r.at
        groups.setdefault(key, []).append(c)
    out = []
    for (kind, plus, minus), cs in sorted(groups.items(), key=lambda kv: (kv[0][0], -1 if kv[0][1] is None else kv[0][1],
                                                                          -1 if kv[0][2] is None else kv[0][2])):
        how, lo, hi = _FIELDS[kind]
        slack = _PAGE if how == "page" else 0
        out.append(Fit(kind, plus, minus, min(cs), max(cs), lo - slack, hi + slack))
    return out


class Unplaceable(Unsupported):
    """The third link says something the model can't express (a value moving with two sections, a changed
    instruction): the proof is refused (UNSUPPORTED)."""


@dataclass
class Placement:
    arch: Arch
    layout: OwnLayout
    base: int                   # the function's address at drdoom's layout
    vars: list[z3.BitVecRef] = field(default_factory=list)
    moved_program: object = None    # symex.Program of layout.moved_code (made by the first executor)

    def __post_init__(self):
        self.vars = [z3.BitVec(f"own{k}_{_ident(s.name)}_shift", 64) for k, s in enumerate(self.layout.sections)]
        self.ids = {v.get_id(): i for i, v in enumerate(self.vars)}
        self.text = next((i for i, s in enumerate(self.layout.sections)
                          if s.executable and s.addr <= self.base < s.addr + s.size), None)
        self._insns: dict[int, list[dict]] = {}
        self._words = self._classify_rodata()
        # byte offset -> (word offset, width, word, moving section), per section: Placement.byte in O(1)
        self._word_at: dict[int, dict[int, tuple[int, int, int, int]]] = {
            k: {at + j: (at, w, word, m) for at, (w, word, m) in words.items() for j in range(w)}
            for k, words in self._words.items()}
        self._asked = None
        self.fits = fits_of(self.layout.relocs)
        self.bounds = self._bounds()
        self._arrays: dict[int, z3.ArrayRef] = {}
        self._warrays: dict[tuple[int, int], tuple[z3.ArrayRef, int] | None] = {}
        self._own_memo: dict[int, tuple[z3.ExprRef, frozenset[int]]] = {}

    # ---- where the sections may go
    def _bounds(self) -> list[tuple[int, int]]:
        """[lowest, highest] start of each own section that A16 allows by itself (the user address range and
        the fits naming that section alone; the fits between two sections are left out, so this is no
        narrower than A16)."""
        top = _TOP[self.arch.name]
        out = [[_FLOOR, top - max(s.size, 1)] for s in self.layout.sections]
        for f in self.fits:
            for c in (f.cmin, f.cmax):
                if abs(c) >= 2**62:
                    raise Unplaceable(f"a relocation of the C's own code ({f.type}) points too far for the prover "
                                      "to place its sections")
            if f.plus is not None and f.minus is None:          # start + c in [lo, hi]
                k = f.plus
                out[k] = [max(out[k][0], f.lo - f.cmin), min(out[k][1], f.hi - f.cmax)]
            elif f.plus is None and f.minus is not None:        # c - start in [lo, hi]
                k = f.minus
                out[k] = [max(out[k][0], f.cmax - f.hi), min(out[k][1], f.cmin - f.lo)]
        return [(lo, hi) for lo, hi in out]

    # ---- the third link, read
    def _decode(self, diff: int, bits: int) -> int | None:
        m = (1 << bits) - 1
        hits = [i for i, s in enumerate(self.layout.sections) if s.delta & m == diff & m]
        return hits[0] if len(hits) == 1 else None

    def shifts(self, insn, moved_ops) -> list[dict]:
        """For each P-code op of `insn` (B's lift at drdoom's layout) and the same instruction's ops in the
        third link: {slot: section index} for the constant or direct-address operands (slot = input index,
        -1 = the output) that are addresses in an own section. Control-flow targets are left out: the
        executor follows the code at drdoom's layout. A direct call or jump to code of the C's own outside the
        function is refused: the executor doesn't follow it, and as a callee it would be compared at drdoom's
        address for it, which an original calling that fixed address matches for every placement (red team
        of A16, F5)."""
        if insn.addr in self._insns:
            return self._insns[insn.addr]
        ops = insn.ops
        if len(ops) != len(moved_ops):
            raise Unplaceable(f"the instruction at {insn.addr:#x} lifts differently when the C's own sections move")
        out = []
        for op, mop in zip(ops, moved_ops):
            if op.opcode != mop.opcode or len(op.inputs) != len(mop.inputs):
                raise Unplaceable(f"the instruction at {insn.addr:#x} lifts differently when the C's own "
                                  "sections move")
            got = {}
            name = op.opcode.name
            slots = [(i, vn, mop.inputs[i]) for i, vn in enumerate(op.inputs)]
            if op.output is not None:
                slots.append((-1, op.output, mop.output))
            for i, vn, mvn in slots:
                if i == 0 and name in ("BRANCH", "CBRANCH", "CALL") and vn.space.name == "ram":
                    self._own_target(insn.addr, vn.offset, name)
                if i == 0 and name in ("LOAD", "STORE", "BRANCH", "CBRANCH", "CALL"):
                    continue            # a space id, or a control-flow target (followed at drdoom's layout)
                if vn.space.name != mvn.space.name or vn.size != mvn.size:
                    raise Unplaceable(f"the instruction at {insn.addr:#x} lifts differently when the C's own "
                                      "sections move")
                if vn.space.name not in ("const", "ram") or vn.offset == mvn.offset:
                    continue
                bits = 64 if vn.space.name == "ram" else 8 * vn.size
                k = self._decode(mvn.offset - vn.offset, bits)
                if k is None:
                    raise Unplaceable(f"the instruction at {insn.addr:#x} computes a value from the addresses of "
                                      "more than one of the C's own sections")
                got[i] = k
            out.append(got)
        self._insns[insn.addr] = out
        return out

    def _own_target(self, at: int, target: int, how: str) -> None:
        """Refuse a direct call or jump at `at` to `target` in the C's own sections outside the function."""
        if self.base <= target < self.base + len(self.layout.moved_code):
            return
        for s in self.layout.sections:
            if s.addr <= target < s.addr + s.size:
                verb = "calls" if how == "CALL" else "jumps to"
                raise Unplaceable(f"the function {verb} code of the C's own outside the function (at {target:#x}, "
                                  f"from {at:#x}), which the prover does not follow; write that code into the "
                                  "function itself")

    def _classify_rodata(self) -> dict[int, dict[int, tuple[int, int, int]]]:
        """{section: {offset: (width, word, moving section)}} for the words of own read-only data that the
        third link changed: addresses in an own section (an x86 jump table's entries, `char *const p =
        buf + 8`). Tried as 8 bytes at the 8-aligned slot, then as 8 bytes at the 4-aligned one (a pointer at
        4 mod 8, review finding 13), then as 4 bytes."""
        out = {}
        for si, s in enumerate(self.layout.sections):
            if s.data is None:
                continue
            if s.moved is None or len(s.moved) != len(s.data):
                raise Unplaceable(f"the C's own {s.name} changes size when its sections move")
            words, done = {}, set()
            for i in (i for i in range(len(s.data)) if s.data[i] != s.moved[i]):
                if i in done:
                    continue
                for w, at in ((8, i - i % 8), (8, i - i % 4), (4, i - i % 4)):
                    if at + w > len(s.data) or any(j in done for j in range(at, at + w)):
                        continue
                    a = int.from_bytes(s.data[at:at + w], "little")
                    b = int.from_bytes(s.moved[at:at + w], "little")
                    k = self._decode(b - a, 8 * w)
                    if k is not None:
                        words[at] = (w, a, k)
                        done.update(range(at, at + w))
                        break
                else:
                    raise Unplaceable(f"the C's own {s.name} holds, at offset {i:#x}, a value computed from "
                                      "addresses in a way the prover can't place")
            out[si] = words
        return out

    def placed_words(self, k: int) -> dict[int, tuple[int, int, int]]:
        """{offset: (width, word at drdoom's layout, moving section)} of own read-only section k."""
        return self._words.get(k, {})

    # ---- terms
    def shifted(self, k: int, bits: int) -> z3.BitVecRef:
        v = self.vars[k]
        return v if bits == 64 else z3.Extract(bits - 1, 0, v)

    def byte(self, k: int, off: int) -> z3.BitVecRef | None:
        """Byte `off` of own read-only section k at its placed address, or None (not read-only data)."""
        s = self.layout.sections[k]
        if s.data is None or not 0 <= off < len(s.data):
            return None
        hit = self._word_at.get(k, {}).get(off)
        if hit is not None:
            at, w, word, m = hit
            j = off - at
            return z3.Extract(8 * j + 7, 8 * j, z3.BitVecVal(word, 8 * w) + self.shifted(m, 8 * w))
        return z3.BitVecVal(s.data[off], 8)

    def _terms(self, a: z3.BitVecRef) -> list[z3.BitVecRef]:
        """The summands of `a`, with a zero-extended (32-bit constant + low 32 bits of an own variable) (x86
        `mov eax, offset buf`) read as the constant + the variable: equal under A16 when the constant's place
        in its section stays below 4 GiB wherever A16 allows the section (an R_X86_64_32 or 32S field keeps it
        there: `_fits32`). z3.simplify writes ZeroExt(32, y) as Concat(0, y) (review finding 6). No
        sign-extended form: for c >= 2**31 it would not equal c + D."""
        out = []
        for x in (a.children() if z3.is_app_of(a, z3.Z3_OP_BADD) else [a]):
            inner = None
            if self.arch.name == "x86_64" and x.size() == 64:
                if z3.is_app_of(x, z3.Z3_OP_ZERO_EXT):
                    inner = x.arg(0)
                elif z3.is_app_of(x, z3.Z3_OP_CONCAT) and x.num_args() == 2 and z3.is_bv_value(x.arg(0)) \
                        and x.arg(0).as_long() == 0:
                    inner = x.arg(1)
            if inner is not None and inner.size() == 32:
                parts = inner.children() if z3.is_app_of(inner, z3.Z3_OP_BADD) else [inner]
                if len(parts) <= 2:
                    var = [q for q in parts if z3.is_app_of(q, z3.Z3_OP_EXTRACT) and q.params() == [31, 0]
                           and q.arg(0).get_id() in self.ids]
                    num = [q for q in parts if z3.is_bv_value(q)]
                    if len(var) == 1 and len(var) + len(num) == len(parts) and \
                            self._fits32(self.ids[var[0].arg(0).get_id()], sum(n.as_long() for n in num) % 2**32):
                        out.append(var[0].arg(0))
                        out += [z3.BitVecVal(n.as_long(), 64) for n in num]
                        continue
            out.append(x)
        return out

    def _fits32(self, k: int, c: int) -> bool:
        """The address `c` of drdoom's layout, read as section k's address plus a distance, stays within
        [0, 2**32) wherever A16 allows section k (c + D_k then needs no 33rd bit)."""
        lo, hi = self.bounds[k]
        off = c - self.layout.sections[k].addr
        return lo + off >= 0 and hi + off < 2**32

    def _decompose(self, a: z3.BitVecRef) -> tuple[int, z3.BitVecRef] | None:
        """(section index, offset term) when `a` is an own read-only section's variable plus terms free of own
        variables, else None."""
        terms = self._terms(a)
        own = [i for i, x in enumerate(terms) if x.get_id() in self.ids]
        if len(own) != 1:
            return None
        k = self.ids[terms[own[0]].get_id()]
        s = self.layout.sections[k]
        if s.data is None:
            return None
        rest = [x for i, x in enumerate(terms) if i != own[0]]
        if any(self.mentions_own(x) for x in rest):
            return None
        off = z3.simplify(z3.Sum(rest) - s.addr) if rest else z3.BitVecVal(-s.addr % 2**64, 64)
        return k, off

    def mentions_own(self, e: z3.ExprRef) -> bool:
        """Whether `e` is built from one of the placement variables."""
        return bool(self.own_vars(e))

    def own_vars(self, e: z3.ExprRef) -> frozenset[int]:
        """The sections whose placement variables `e` is built from. Memoised per subterm for the whole proof
        (the memo keeps its terms alive, so a term id is never reused while it is in there)."""
        memo = self._own_memo
        stack = [(e, False)]
        while stack:
            x, expanded = stack.pop()
            i = x.get_id()
            if i in memo:
                continue
            if i in self.ids:
                memo[i] = (x, frozenset((self.ids[i],)))
                continue
            kids = x.children()
            if expanded:
                memo[i] = (x, frozenset().union(*(memo[c.get_id()][1] for c in kids)))
            else:
                stack.append((x, True))
                stack.extend((c, False) for c in kids if c.get_id() not in memo)
        return memo[e.get_id()][1]

    def view(self, a: z3.BitVecRef, mem0: z3.ArrayRef) -> z3.BitVecRef | None:
        """The initial byte at `a` when `a` is (an own read-only section's variable) + something free of own
        variables: the section's byte where that lands inside the section, else whatever initial memory holds.
        None for any other address."""
        d = self._decompose(a)
        if d is None:
            return None
        k, off = d
        if z3.is_bv_value(off):
            b = self.byte(k, off.as_long())
            return b if b is not None else z3.Select(mem0, a)
        return z3.If(z3.ULT(off, len(self.layout.sections[k].data)), z3.Select(self._array(k), off),
                     z3.Select(mem0, a))

    def view_word(self, a: z3.BitVecRef, n: int):
        """An aligned n-byte load (n = 4 or 8) from own read-only data as one term per word (an x86 jump table
        entry is `entry + own_text_shift`, which the jump's enumeration can take apart): the word, or
        (inside the section, the word there), or None. Only where the offset is provably a multiple of n,
        every placed word of the section is n bytes at an n-aligned offset, and the section holds a whole
        word (review finding 5)."""
        d = self._decompose(a)
        if d is None:
            return None
        k, off = d
        s = self.layout.sections[k]
        if s.addr % n or not z3.is_true(z3.simplify(z3.Extract(n.bit_length() - 2, 0, off) == 0)):
            return None
        table = self._word_array(k, n)
        if table is None:
            return None
        arr, span = table
        if z3.is_bv_value(off):
            if off.as_long() + n > span:
                return None
            return z3.simplify(z3.Select(arr, off))
        return (z3.ULE(off, span - n), z3.Select(arr, off))

    def _word_array(self, k: int, n: int) -> tuple[z3.ArrayRef, int] | None:
        """Section k as an array of n-byte words (indexed by byte offset), and the bytes it covers; None when
        the section holds no whole word or a placed word of another width or alignment."""
        key = (k, n)
        if key not in self._warrays:
            s = self.layout.sections[k]
            words = self._words.get(k, {})
            span = len(s.data) - len(s.data) % n
            if span < n or any(w != n or at % n for at, (w, _, _) in words.items()):
                self._warrays[key] = None
            else:
                arr = z3.K(z3.BitVecSort(64), z3.BitVecVal(0, 8 * n))
                for i in range(0, span, n):
                    if i in words:
                        _, word, m = words[i]
                        v = z3.BitVecVal(word, 8 * n) + self.shifted(m, 8 * n)
                    else:
                        v = z3.BitVecVal(int.from_bytes(s.data[i:i + n], "little"), 8 * n)
                    arr = z3.Store(arr, z3.BitVecVal(i, 64), v)
                self._warrays[key] = (arr, span)
        return self._warrays[key]

    def chain(self, a: z3.BitVecRef, otherwise: z3.BitVecRef) -> z3.BitVecRef:
        """The byte at any address `a`: inside an own read-only section as placed, that section's byte, else
        `otherwise` (what initial memory holds there)."""
        expr = otherwise
        for k, s in enumerate(self.layout.sections):
            if not s.data:
                continue
            off = a - (z3.BitVecVal(s.addr, 64) + self.vars[k])
            expr = z3.If(z3.ULT(off, len(s.data)), z3.Select(self._array(k), off), expr)
        return expr

    def _array(self, k: int) -> z3.ArrayRef:
        if k not in self._arrays:
            arr = z3.K(z3.BitVecSort(64), z3.BitVecVal(0, 8))
            for i in range(len(self.layout.sections[k].data)):
                arr = z3.Store(arr, z3.BitVecVal(i, 64), self.byte(k, i))
            self._arrays[k] = arr
        return self._arrays[k]

    def readonly_spans(self) -> list[tuple[z3.BitVecRef, int]]:
        """(placed start, size) of every own section a store crashes on."""
        return [(z3.BitVecVal(s.addr, 64) + self.vars[k], s.size) for k, s in enumerate(self.layout.sections)
                if not s.writable]

    def start(self, k: int) -> z3.BitVecRef:
        """Section k's placed address."""
        return z3.BitVecVal(self.layout.sections[k].addr, 64) + self.vars[k]

    def assumptions(self, images: list[tuple[int, int]], sp0: z3.BitVecRef, stack_max: int,
                    above: int) -> list[tuple[str, z3.BoolRef]]:
        """A16: where a linker may put the C's own sections. Aligned as each section says; in user address
        space (from 0x1000; below 2**47 on x86-64, 2**48 on arm64); where every field of the relocations lld
        applied still fits (`fits_of`: on x86-64 an R_X86_64_32 below 4 GiB, an R_X86_64_32S below 2 GiB, a
        rip-relative one within 2 GiB of its instruction; on arm64 an adrp within 4 GiB of its instruction's
        page, an adr, literal load or conditional branch within 1 MiB; a b or bl keeps nothing, since a linker
        gives one that doesn't reach a thunk); not overlapping each other, the
        original's segments, or the stack window and the bytes above it (A2)."""
        self._asked = (list(images), sp0, stack_max, above)     # for header()
        out = []
        starts = []
        top = _TOP[self.arch.name]
        for k, s in enumerate(self.layout.sections):
            n = f"{k}_{_ident(s.name)}"
            start = self.start(k)
            size = max(s.size, 1)
            starts.append((start, size))
            out.append((f"A16_{n}_align", (self.vars[k] & (max(s.align, 1) - 1)) == 0))
            out.append((f"A16_{n}_range", z3.And(z3.UGE(start, _FLOOR), z3.ULE(start, top - size))))
            for a, b in images:
                out.append((f"A16_{n}_outside_{a:#x}", z3.Or(z3.ULE(start + size, a), z3.ULE(b, start))))
            out.append((f"A16_{n}_stack", z3.Or(z3.ULE(start + size, sp0 - stack_max), z3.ULE(sp0 + above, start))))
        for i in range(len(starts)):
            for j in range(i + 1, len(starts)):
                (a, sa), (b, sb) = starts[i], starts[j]
                out.append((f"A16_{i}_apart_{j}", z3.Or(z3.ULE(a + sa, b), z3.ULE(b + sb, a))))
        for m, f in enumerate(self.fits):
            x = self._fit_term(f)
            out.append((f"A16_fit_{m}", z3.And(x + f.cmin >= f.lo, x + f.cmax <= f.hi)))
        return out

    def _fit_term(self, f: Fit) -> z3.BitVecRef:
        """start(plus) - start(minus), as a signed 64-bit value (exact: every start is below 2**48 under the
        range assumption, every c below 2**62 in size: _bounds)."""
        x = z3.BitVecVal(0, 64)
        if f.plus is not None:
            x = x + self.start(f.plus)
        if f.minus is not None:
            x = x - self.start(f.minus)
        return x

    def at_link_layout(self) -> list[z3.BoolRef]:
        """drdoom's layout: every distance 0."""
        return [v == 0 for v in self.vars]

    def link_layout_facts(self, mem0: z3.ArrayRef) -> list[z3.BoolRef]:
        """At drdoom's layout, initial memory holds the C's own read-only data where drdoom linked it (what
        the unplaced proof stated as facts): a counterexample there then uses the real bytes (review finding
        6)."""
        return [z3.Select(mem0, z3.BitVecVal(s.addr + i, 64)) == z3.BitVecVal(b, 8)
                for s in self.layout.sections if s.data for i, b in enumerate(s.data)]

    def describe(self, m: z3.ModelRef) -> str:
        """The sections a model moves, as "<section> +<distance>"."""
        parts = []
        for s, v in zip(self.layout.sections, self.vars):
            d = m.eval(v, model_completion=True).as_long()
            if d:
                d = d - 2**64 if d >= 2**63 else d
                parts.append(f"{_printable(s.name)} {'+' if d > 0 else '-'}{abs(d):#x}")
        return ", ".join(parts)

    def header(self) -> str:
        """The certificate header lines naming the variables, then what the A16 assertions are built from
        (`assumptions`), one "; A16 ..." line each, which spike/recheck/recheck.py rebuilds them from: each
        section's address, size and alignment, each relocation fit (its type, the sections, the range of c),
        the original's segments and the stack window. The user address range and each type's limits are
        recheck's own (the architecture's)."""
        secs = ", ".join(f"own{k}_{_ident(s.name)}_shift: {_printable(s.name)} at {s.addr:#x} + it"
                         for k, s in enumerate(self.layout.sections))
        out = [f"; The recompiled C's own sections are placed symbolically (assumption A16): {secs}. The "
               "assertions assume_A16_* say where a linker may put them, as the \"; A16\" lines below say "
               "(spike/recheck/recheck.py rebuilds them from these lines)."]
        lay = self.layout
        if lay.object_sha256:
            out.append(f"; A16 object sha256: {lay.object_sha256} ({_printable(lay.object_name)}, the compiled C)")
        if lay.link_sha256:
            out.append(f"; A16 placement link sha256: {lay.link_sha256} ({_printable(lay.link_name)}, the C linked "
                       "with its sections moved, its relocations kept)")
        for k, s in enumerate(self.layout.sections):
            kind = "code" if s.executable else "writable" if s.writable else "read-only"
            out.append(f"; A16 section {self.vars[k]}: at {s.addr:#x}, {s.size:#x} bytes, aligned to "
                       f"{max(s.align, 1):#x}, {kind}")
        for f in self.fits:
            terms = ([f"+start({self.vars[f.plus]})"] if f.plus is not None else []) + \
                    ([f"-start({self.vars[f.minus]})"] if f.minus is not None else [])
            out.append(f"; A16 fit {f.type}: {' '.join(terms)} +c, c from {f.cmin:#x} to {f.cmax:#x}")
        if self._asked is not None:
            images, sp0, stack_max, above = self._asked
            out += [f"; A16 keep out: {a:#x} to {b:#x}" for a, b in images]
            out.append(f"; A16 stack: {sp0} - {stack_max:#x} to {sp0} + {above:#x}")
        return "\n".join(out)


def _ident(name: str) -> str:
    return "".join(c if c.isalnum() else "_" for c in name).strip("_") or "s"


def _printable(s: str) -> str:
    return "".join(c if c.isprintable() and c.isascii() else "?" for c in s)[:40]


# ------------------------------------------------------------------ what the pipeline asks of placement

def send_back(where: str) -> str:
    """The repair text for C that matches the original only where drdoom links it (equiv.Result.placed)."""
    return ("the recompiled C matches the original only where drdoom links it: with its own sections placed "
            f"elsewhere ({where}), it behaves differently. Its result depends on the addresses of its own "
            "objects (static data, string literals, the function itself), which the linker of the final program "
            "chooses; a number added to such an address, or stored next to it in a table, may point at the "
            "original's data only in drdoom's layout. Use the original's symbols for its objects (declare them "
            "extern) and don't compute their addresses from the C's own objects.")


@dataclass
class PlacedArgs:
    """What a placed proof gives equiv.check besides the code (for_pair)."""
    placement: Placement | None
    rodata: list[tuple[int, bytes]]
    readonly: list[tuple[int, int]]
    images: list[tuple[int, int]]


def for_pair(pair):
    """The arguments of verify.Pair.prove's proof with the recompiled code's own sections placed (A16): only
    the original's read-only data, read-only ranges and segments are concrete; the C's own come from the
    placement. Or an equiv.Result (UNSUPPORTED) when a build.Recompiled has no layout of its own sections
    (the third link failed, or it was made some other way): fail closed (review finding 14).

    A stand-in that is no build.Recompiled at all (the tests' hand-assembled code, which has no C and no
    sections: no `own` attribute) is proven at the addresses it gives, unplaced, as before A16."""
    from drdoom import binfmt, equiv
    if not hasattr(pair.rec, "own"):
        images = (pair.original, pair.rec.image)
        return PlacedArgs(None, binfmt.merged_rodata(*images), pair.readonly,
                          [(s.addr, s.addr + len(s.data)) for im in images for s in im.segments])
    own = pair.rec.own
    if own is None:
        return equiv.Result(equiv.UNSUPPORTED, getattr(pair.rec, "own_error", "") or
                            "the recompiled C's own sections are not known (it was not linked by build.recompile), "
                            "so the prover can't place them", seconds=0.0)
    try:
        pl = Placement(pair.arch, own, pair.rec.base)
    except Unplaceable as e:
        return equiv.Result(equiv.UNSUPPORTED, str(e), seconds=0.0)
    orig = pair.original
    readonly = ([(a, a + len(d)) for a, d in orig.rodata if d]
                + [(s.addr, s.addr + len(s.data)) for s in orig.segments if not s.writable])
    return PlacedArgs(pl, binfmt.merged_rodata(orig), readonly,
                      [(s.addr, s.addr + len(s.data)) for s in orig.segments])


def own_rodata_problems(image, rec, orig_abs: set[int], orig_rel: set[int], orig_split: set[int], names: dict,
                        starts: list, seen: set) -> list[str]:
    """The address-literal checks (pipeline.address_literal_problems) for the words of the C's own read-only
    data, where the image can move (design part 2). Aligned 8-byte and 4-byte words that the third link did
    not classify as own addresses (those the prover places):
      - a word the same in every link that is an address in the original is a number the C wrote (F5 in
        data): kept only if the original holds the same value as a plain number (an absolute operand of its
        code it never computes relative to its own address, or an unrelocated word of its program data);
      - a word that moves with the original's symbols in Recompiled.moved (the C's table names `&gv`) where
        the original holds that value only as a plain number (R4 in data).
    orig_abs, orig_rel, orig_split: the original function's absolute, PC-relative and split constants
    (retuse.placed_constants); names, starts: symbol names by address and their sorted addresses; seen: values
    already reported (updated). Returns repair texts."""
    if getattr(image, "fixed", False):
        return []
    own = getattr(rec, "own", None)
    if own is None:
        return []
    from drdoom import build
    moved = getattr(rec, "moved_rodata", None) or {}
    try:
        pl = Placement(image.arch, own, rec.base)
    except Unplaceable:
        return []                       # the proof is refused anyway
    in_image = sorted(image.ranges())
    los = [lo for lo, _ in in_image]

    def inside(v: int) -> bool:
        i = bisect.bisect_right(los, v) - 1
        return v >= 0x1000 and i >= 0 and v < in_image[i][1]

    cand = []
    for k, s in enumerate(own.sections):
        if s.data is None:
            continue
        covered = {at + j for at, (w, _, _) in pl.placed_words(k).items() for j in range(w)}
        other = moved.get(s.name)
        if other is not None and len(other) != len(s.data):
            other = None
        for w in (8, 4):
            mask = (1 << (8 * w)) - 1
            for i in range(0, len(s.data) - w + 1, w):
                if any(j in covered for j in range(i, i + w)):
                    continue
                v = int.from_bytes(s.data[i:i + w], "little")
                if not inside(v):
                    continue
                v2 = int.from_bytes(other[i:i + w], "little") if other is not None else v
                kind = "original" if (v2 - v) & mask == build.MOVED & mask else "number" if v2 == v else None
                if kind:
                    cand.append((s.name, i, w, v, kind))
    if not cand:
        return []
    plain_code = (orig_abs | orig_split) - orig_rel
    relocated_values = None
    out = []
    for sec, off, w, v, kind in cand:
        if v in seen:
            continue
        i = bisect.bisect_right(starts, v) - 1
        sym = names[starts[i]] if i >= 0 else ""
        where = (f"the address of `{sym}`" if sym and starts[i] == v else
                 f"`{sym}` + {v - starts[i]:#x}" if sym else "an address inside the original binary")
        held = image.holds_plain(v, 8) or image.holds_plain(v, 4)
        if kind == "number" and not ((v in orig_abs and v not in orig_rel) or held):
            seen.add(v)
            out.append(f"the C's own read-only data ({build._printable(sec)[:20]} + {off:#x}) holds {v:#x}, which "
                       f"is {build._printable(where)[:80]} in the original binary, as a plain number. The proof "
                       "runs the binary at its link address, so a stored address could make the proof hold only "
                       "there. Use the symbol instead: declare the object as an extern and store its address "
                       "(or index it) in the table.")
        elif kind == "original" and (v in plain_code or held) and v not in orig_rel:
            if relocated_values is None:
                relocated_values = _relocated_values(image)
            if v in relocated_values:
                continue
            seen.add(v)
            out.append(f"the original uses {v:#x} as a plain number, but the C's own read-only data "
                       f"({build._printable(sec)[:20]} + {off:#x}) stores {build._printable(where)[:80]} there, "
                       "which is at that address only where the proof runs the binary. Store the number "
                       "instead, as the original does.")
    return out


def _relocated_values(image) -> set[int]:
    """The values of the slots the original's loader relocates (its pointers in data)."""
    out = set()
    for a in image.relocated:
        try:
            out.add(int.from_bytes(image.read(a, 8), "little"))
        except KeyError:
            pass
    return out
