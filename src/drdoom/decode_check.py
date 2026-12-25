"""Cross-check Ghidra's instruction decoding against LLVM's disassembler.

The prover trusts SLEIGH's semantics (assumption A1). SLEIGH also decides which byte strings are
instructions at all, and it accepts some that the CPU rejects: a VEX instruction with reserved bits set,
x86 `FF /7` with a memory operand read as INC, an arm64 logical immediate with the reserved all-ones
pattern read as #-1 (spike/patches/burn/merge3-redteam.md F6, F7). Such an instruction traps on the
hardware (SIGILL), so an original that reaches it crashes where the prover's model goes on.

`check` asks LLVM's disassembler, which ships next to the clang drdoom already uses (build.tool), about
every instruction the prover lifted, in one process per call. An instruction is a problem when LLVM

  * rejects the encoding ("invalid instruction encoding"),
  * calls it potentially undefined (arm64 SoftFail: CONSTRAINED UNPREDICTABLE forms such as a load with
    writeback into its own base register),
  * decodes a different length, or
  * decodes an instruction of a different family (mnemonics are compared after the alias table below,
    so `sal`/`shl`, `movabs`/`mov`, `jz`/`je` and arm64 alias spellings are the same family).

A problem is also returned when LLVM can't be run: the check fails closed.

x86-64 goes through llvm-objdump (variable lengths: each instruction gets its own symbol in a small ELF
object, with up to 15 following bytes, so LLVM's own length shows); arm64 through llvm-mc, one 4-byte
group per instruction (llvm-objdump does not report SoftFail; llvm-mc does).

spike/rd/decode-check.md has the measurements: cost, false refusals on clang output, true positives.
"""

from __future__ import annotations

import bisect
import os
import re
import struct
import tempfile
import threading
from collections import OrderedDict
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Sequence

import pypcode

from drdoom.arch import X86_64

REASON = "an instruction the CPU may reject"
UNAVAILABLE = "LLVM's disassembler could not cross-check the code"
X86_MAX = 15                      # longest x86 instruction; a longer one is #UD
TIMEOUT_S = 60
_CACHE_MAX = 1 << 16


@dataclass(frozen=True)
class Problem:
    addr: int
    sleigh: str                   # Ghidra's text ("INC dword ptr [RDI]")
    llvm: str                     # LLVM's text, "" when it rejected the bytes
    why: str                      # plain reason
    raw: bytes = b""

    def __str__(self) -> str:
        if not self.raw:
            return f"at {self.addr:#x}: {self.why}"
        return f"at {self.addr:#x} (bytes {self.raw.hex(' ')}, which Ghidra reads as {self.sleigh!r}): {self.why}"


@dataclass(frozen=True)
class _Llvm:
    """LLVM's reading of the first instruction of a byte window."""
    status: str                   # "ok", "invalid", "softfail"
    length: int = 0
    mnem: str = ""                # first word after any prefixes, lower case
    text: str = ""
    prefixes: tuple[str, ...] = ()  # x86 prefixes LLVM printed as words of their own ("rep", "lock")


# --------------------------------------------------------------------------- SLEIGH side

_CTX: dict[str, pypcode.Context] = {}
_LOCK = threading.RLock()         # the shared SLEIGH contexts and the cache (`drdoom mcp` proves on threads)


def _context(arch) -> pypcode.Context:
    with _LOCK:
        if arch.sleigh not in _CTX:
            _CTX[arch.sleigh] = pypcode.Context(arch.sleigh)
        return _CTX[arch.sleigh]


def _sleigh_text(ctx, chunk: bytes, base: int, addr: int) -> tuple[str, str, int] | None:
    try:
        with _LOCK:
            d = ctx.disassemble(chunk, addr, offset=addr - base, max_instructions=1)
    except Exception:  # noqa: BLE001 - SLEIGH can't decode it: nothing it lifts
        return None
    if not d.instructions:
        return None
    ins = d.instructions[0]
    return ins.mnem, ins.body, ins.length


def sweep(arch, code: bytes, base: int) -> list[tuple[int, int]]:
    """A linear sweep of the code with SLEIGH: (address, length) of each instruction it decodes; bytes it
    can't decode are stepped over (1 byte on x86, 4 on arm64) and left out."""
    ctx, out, off = _context(arch), [], 0
    step = 4 if arch.name == "aarch64" else 1
    while off < len(code):
        t = _sleigh_text(ctx, code, base, base + off)
        if t is None or t[2] <= 0:
            off += step
            continue
        out.append((base + off, t[2]))
        off += t[2]
    return out


# --------------------------------------------------------------------------- LLVM side

_CACHE: "OrderedDict[tuple[str, bytes], _Llvm]" = OrderedDict()


def _remember(key, value: _Llvm) -> None:
    _CACHE[key] = value
    _CACHE.move_to_end(key)
    if len(_CACHE) > _CACHE_MAX:
        _CACHE.popitem(last=False)


def _run(cmd: list[str], workdir: str | None, stdin: str | None) -> tuple[int, str, str]:
    from drdoom import build, sandbox
    kind = sandbox.current()
    argv, pre, env, cwd = sandbox.prepare(kind, cmd, Path(workdir) if workdir else None, (), (), build._limits)
    rc, out, err, problem = build._supervise(argv, pre, env, cwd, stdin, TIMEOUT_S)
    if problem:
        raise RuntimeError(f"{os.path.basename(cmd[0])} {problem}")
    return rc, out, err


class Unavailable(Exception):
    """LLVM's disassembler could not be run (the check then refuses)."""


# The LLVM major versions this module's parsers and alias table were tested with: exactly these, no range
# (decode-check-review3.md: 22 was accepted without a survey). Another version may print other text, accept
# other encodings or word its warnings differently (a SoftFail warning that is not recognised would pass), so
# the check refuses with any other. To add one: run tests/test_decode_check.py and
# spike/rd/decode_check_survey.py with that LLVM's llvm-objdump and llvm-mc (the decode-check-survey CI workflow
# does it on ubuntu-latest), and fix whatever they show, before changing this. 21: Ubuntu 26.04's LLVM 21.1.8,
# surveyed on ubuntu-latest (spike/rd/decode-check.md); 23: Homebrew's 23.1.1.
LLVM_TESTED = frozenset({21, 23})
_MAJORS: dict[str, int | str] = {}


def _tool(name: str) -> str:
    """The LLVM tool `name` (build.tool), refused unless its major version is in LLVM_TESTED."""
    from drdoom import build
    path = build.tool(name)
    with _LOCK:
        known = _MAJORS.get(path)
    if known is None:
        rc, out, err = _run([path, "--version"], None, None)
        m = re.search(r"^\s*(?:\w+ )?LLVM version (\d+)\.", out, re.M)
        known = int(m.group(1)) if rc == 0 and m and "Apple" not in out else ((out.strip() or err.strip()).splitlines() or [""])[0][:120]
        with _LOCK:
            _MAJORS[path] = known
    if not isinstance(known, int) or known not in LLVM_TESTED:
        got = f"LLVM {known}" if isinstance(known, int) else f"an unknown version ({known!r})"
        raise Unavailable(f"{name} is {got}; decode_check is tested with {tested_text()} only (LLVM_TESTED)")
    return path


def tested_text() -> str:
    """LLVM_TESTED in words: "LLVM 21 or 23"."""
    v = [str(n) for n in sorted(LLVM_TESTED)]
    return "LLVM " + (v[0] if len(v) == 1 else ", ".join(v[:-1]) + " or " + v[-1])


# x86 prefixes LLVM prints as words of their own, on the instruction's line ("rep movsq") or on a line of
# their own ("lock", then the instruction).
_X86_PREFIXES = frozenset("lock rep repe repz repne repnz data16 data32 addr16 addr32 rex rex64 rex.w cs ds es fs "
                          "gs ss xacquire xrelease notrack bnd".split())


def _elf(machine: int, text: bytes, syms: Sequence[tuple[int, int]]) -> bytes:
    """A minimal ELF64 relocatable object: .text holding `text`, one FUNC symbol per (offset, size)."""
    shstr = b"\0.text\0.symtab\0.strtab\0.shstrtab\0"
    strtab = bytearray(b"\0")
    symtab = bytearray(24)
    for i, (off, size) in enumerate(syms):
        name = len(strtab)
        strtab += b"i%d\0" % i
        symtab += struct.pack("<IBBHQQ", name, 0x12, 0, 1, off, size)
    o_text = 64
    o_sym = (o_text + len(text) + 7) & ~7
    o_str = o_sym + len(symtab)
    o_shs = o_str + len(strtab)
    o_sh = (o_shs + len(shstr) + 7) & ~7
    body = bytearray(o_sh)
    body[o_text:o_text + len(text)] = text
    body[o_sym:o_sym + len(symtab)] = symtab
    body[o_str:o_str + len(strtab)] = strtab
    body[o_shs:o_shs + len(shstr)] = shstr
    sh = bytes(64)
    sh += struct.pack("<IIQQQQIIQQ", 1, 1, 6, 0, o_text, len(text), 0, 0, 16, 0)       # .text AX
    sh += struct.pack("<IIQQQQIIQQ", 7, 2, 0, 0, o_sym, len(symtab), 3, 1, 8, 24)      # .symtab
    sh += struct.pack("<IIQQQQIIQQ", 15, 3, 0, 0, o_str, len(strtab), 0, 0, 1, 0)      # .strtab
    sh += struct.pack("<IIQQQQIIQQ", 23, 3, 0, 0, o_shs, len(shstr), 0, 0, 1, 0)       # .shstrtab
    head = b"\x7fELF\x02\x01\x01" + bytes(9)
    head += struct.pack("<HHIQQQIHHHHHH", 1, machine, 1, 0, 0, o_sh, 0, 64, 0, 0, 64, 5, 4)
    return head + bytes(body[64:]) + sh


_OBJDUMP_SYM = re.compile(r"^[0-9a-f]+ <i(\d+)>:$")
_OBJDUMP_INSN = re.compile(r"^\s*[0-9a-f]+:\s((?:\s?[0-9a-f]{2}(?![0-9a-f]))+)\s+(.*)$")


def _llvm_x86(windows: list[bytes]) -> list[_Llvm]:
    text, syms = bytearray(), []
    for w in windows:
        syms.append((len(text), len(w)))
        text += w
    with tempfile.TemporaryDirectory(prefix="drdoom-decode-") as tmp:
        obj = Path(tmp) / "code.o"
        obj.write_bytes(_elf(62, bytes(text), syms))
        tool = _tool("llvm-objdump")
        rc, out, err = _run([tool, "-d", "-z", "-M", "intel", "--no-print-imm-hex",
                             str(obj)], tmp, None)
    if rc != 0:
        raise Unavailable(f"llvm-objdump failed: {err.strip()[:200]}")
    if err.strip():                       # it prints nothing there for an object like this one
        raise Unavailable(f"llvm-objdump said something unexpected: {err.strip()[:200]}")
    lines: dict[int, list[tuple[int, str]]] = {}
    cur = None
    for line in out.splitlines():
        m = _OBJDUMP_SYM.match(line)
        if m:
            cur = int(m.group(1))
            lines[cur] = []
            continue
        m = _OBJDUMP_INSN.match(line)
        if m and cur is not None:
            lines[cur].append((len(m.group(1).split()), re.sub(r"\s*<[^>]*>$", "", m.group(2).strip())))
    res = []
    for i, w in enumerate(windows):
        got = lines.get(i)
        if not got:
            raise Unavailable(f"llvm-objdump printed nothing for instruction {i}")
        n, words, pre = 0, [], []
        st = None
        for size, txt in got:
            n += size
            if txt.startswith("<unknown>") or not txt:
                st = _Llvm("invalid", n, "", " ".join(words + ["<unknown>"]))
                break
            words.append(" ".join(txt.split()))
            toks = txt.lower().split()
            while toks and toks[0] in _X86_PREFIXES:
                pre.append(toks.pop(0))
            if not toks:
                continue                    # prefixes printed alone ("lock"): the instruction follows
            st = _Llvm("ok", n, toks[0], " ".join(words), tuple(pre))
            break
        if st is None:                      # only prefixes up to the window's end
            st = _Llvm("invalid", n, "", " ".join(words))
        res.append(st)
    return res


_MC_WARN = re.compile(r"^<stdin>:(\d+):(\d+): warning: (invalid instruction encoding|potentially undefined "
                      r"instruction encoding)$")


def _mc_warnings(err: str, src_lines: list[str]) -> dict[int, str]:
    """llvm-mc's stderr: input line index -> "invalid" or "softfail". Each warning is followed by the input
    line it names and a caret; any other line (another warning, a reworded one, an error) is Unavailable, since
    a SoftFail word also prints its instruction and would otherwise pass."""
    bad: dict[int, str] = {}
    lines = [ln for ln in err.splitlines() if ln.strip()]
    i = 0
    while i < len(lines):
        m = _MC_WARN.match(lines[i])
        n = int(m.group(1)) - 1 if m else -1
        if not 0 <= n < len(src_lines) or lines[i + 1:i + 3] != [src_lines[n], " " * (int(m.group(2)) - 1) + "^"]:
            raise Unavailable(f"llvm-mc said something unexpected: {lines[i].strip()[:200]}")
        bad[n] = "invalid" if m.group(3).startswith("invalid") else "softfail"
        i += 3
    return bad


def _llvm_a64(words: list[bytes]) -> list[_Llvm]:
    src_lines = ["[" + " ".join(f"0x{b:02x}" for b in w) + "]" for w in words]
    tool = _tool("llvm-mc")
    rc, out, err = _run([tool, "--disassemble", "-triple=aarch64", "-mattr=+all"], None,
                        "".join(f"{ln}\n" for ln in src_lines))
    bad = _mc_warnings(err, src_lines)
    if rc != 0 and "invalid" not in bad.values():
        raise Unavailable(f"llvm-mc failed (exit status {rc})")
    printed = [ln.strip().replace("\t", " ") for ln in out.splitlines()
               if ln.startswith("\t") and not ln.lstrip().startswith((".text", "//"))]
    expected = sum(1 for i in range(len(words)) if bad.get(i) != "invalid")
    if len(printed) != expected:
        raise Unavailable(f"llvm-mc printed {len(printed)} instructions for {expected} valid words")
    res, it = [], iter(printed)
    for i in range(len(words)):
        st = bad.get(i, "ok")
        if st == "invalid":
            res.append(_Llvm("invalid", 4))
            continue
        txt = next(it).split("//")[0].strip()
        res.append(_Llvm(st, 4, txt.split(None, 1)[0].lower(), txt))
    return res


def llvm_decode(arch, windows: list[bytes]) -> list[_Llvm]:
    """LLVM's reading of the first instruction of each window, in one process (cached by window)."""
    key = arch.name
    have = {}
    with _LOCK:
        for w in windows:
            g = _CACHE.get((key, w))
            if g is not None:
                have[w] = g
    todo = [w for w in dict.fromkeys(windows) if w not in have]
    if todo:
        got = _llvm_a64(todo) if arch.name == "aarch64" else _llvm_x86(todo)
        have.update(zip(todo, got))
    with _LOCK:
        for w, g in have.items():
            _remember((key, w), g)
    return [have[w] for w in windows]


# --------------------------------------------------------------------------- mnemonic families

# SLEIGH and LLVM print one instruction under different names in three ways: a condition code has synonyms
# (x86 jz/je, arm64 b.cs/b.hs), x86 SLEIGH writes prefixes as a suffix (ADD.LOCK, MOVSQ.REP), and one of
# them prints an alias the other doesn't (movabs, arm64 mov for orr, uxtl for ushll #0). A name stands for
# the set of instructions it can be an alias of (`_X86_BASES`, `_A64_ALIASES`); two names are one family
# when their sets meet.
# The table is the observed differences on clang output (spike/rd/decode-check.md) plus the alias lists of
# the Intel SDM and the Arm ARM for the same instructions; it is not transitive (cmp and negs share subs,
# neither shares anything with add).

_X86_CC = {"z": "e", "nz": "ne", "c": "b", "nae": "b", "nc": "ae", "nb": "ae", "na": "be", "nbe": "a",
           "nge": "l", "nl": "ge", "ng": "le", "nle": "g", "pe": "p", "po": "np"}
_X86_CC_OPS = ("loop", "j", "set", "cmov")
_X86_CC_NAMES = frozenset("o no b ae e ne be a s ns p np l ge le g".split())
_X86_BASES = {
    "movabs": {"mov"}, "sal": {"shl"}, "fucompi": {"fucomip"}, "fcompi": {"fcomip"},
    "xlat": {"xlatb"},
    # SLEIGH reads the classic prefetch hints as NOP, which is what they do architecturally. The newer
    # ones in the same opcode space (prefetchit0/1, prefetchrst2, cldemote) stay refused.
    **{p: {"nop"} for p in ("prefetcht0", "prefetcht1", "prefetcht2", "prefetchnta", "prefetchw", "prefetchwt1")},
    "cmpsq": {"cmpsd"},               # SLEIGH names 48 a7 CMPSD (and lifts an 8-byte compare)
}
_X86_SSE_CMP = re.compile(r"^(v?)cmp(?:eq|lt|le|unord|neq|nlt|nle|ord|eq_uq|nge|ngt|false|neq_oq|ge|gt|true|eq_os|"
                          r"lt_oq|le_oq|unord_s|neq_us|nlt_uq|nle_uq|ord_s|eq_us|nge_uq|ngt_uq|false_os|neq_os|"
                          r"ge_oq|gt_oq|true_us)(ps|pd|ss|sd|ph|sh)$")
_X86_PCMP = re.compile(r"^vpcmp(?:eq|lt|le|false|neq|nlt|nle|true|ge|gt)(u?)(b|w|d|q)$")
_X86_CMPCCXADD = re.compile(r"^cmp(n?[a-z]{1,2})xadd$")
_X86_PCLMUL = re.compile(r"^(v?)pclmul(?:lq|hq)(?:lq|hq)dq$")

_A64_CC = {"cs": "hs", "cc": "lo"}
_A64_ALIASES = {                  # alias -> the instructions it stands for (Arm ARM "alias of")
    "mov": {"orr", "movz", "movn", "add", "umov", "ins", "dup", "dupm", "sel", "cpy", "orr.v"},
    "movs": {"orrs", "ands"}, "cmp": {"subs"}, "cmn": {"adds"}, "tst": {"ands"}, "neg": {"sub"},
    "negs": {"subs"}, "ngc": {"sbc"}, "ngcs": {"sbcs"}, "mvn": {"orn", "not"},
    "lsl": {"ubfm", "lslv"}, "lsr": {"ubfm", "lsrv"}, "asr": {"sbfm", "asrv"}, "ror": {"extr", "rorv"},
    "sxtb": {"sbfm"}, "sxth": {"sbfm"}, "sxtw": {"sbfm"}, "uxtb": {"ubfm"}, "uxth": {"ubfm"},
    "sbfx": {"sbfm"}, "sbfiz": {"sbfm"}, "ubfx": {"ubfm"}, "ubfiz": {"ubfm"},
    "bfi": {"bfm"}, "bfxil": {"bfm"}, "bfc": {"bfm"},
    "mul": {"madd"}, "mneg": {"msub"}, "smull": {"smaddl"}, "umull": {"umaddl"}, "smnegl": {"smsubl"},
    "umnegl": {"umsubl"},
    "cset": {"csinc"}, "cinc": {"csinc"}, "csetm": {"csinv"}, "cinv": {"csinv"}, "cneg": {"csneg"},
    "sxtl": {"sshll"}, "sxtl2": {"sshll2"}, "uxtl": {"ushll"}, "uxtl2": {"ushll2"},
    "nop": {"hint"}, "yield": {"hint"}, "wfe": {"hint"}, "wfi": {"hint"}, "sev": {"hint"}, "sevl": {"hint"},
    "esb": {"hint"}, "psb": {"hint"}, "tsb": {"hint"}, "csdb": {"hint"}, "bti": {"hint"},
    "dc": {"sys"}, "ic": {"sys"}, "at": {"sys"}, "tlbi": {"sys"},
}


def family(arch, mnem: str) -> frozenset[str]:
    """The instructions a mnemonic can name, for comparing SLEIGH's and LLVM's names of one instruction:
    two mnemonics are one family when their sets meet."""
    m = mnem.lower().strip()
    if arch.name == "aarch64":
        if m.startswith(("b.", "bc.")):
            head, cc = m.split(".", 1)
            return frozenset({f"{head}.{_A64_CC.get(cc, cc)}"})
        return frozenset({m, *_A64_ALIASES.get(m, ())})
    m = m.split(".", 1)[0]                                    # ADD.LOCK, MOVSQ.REP, ...
    hit = _X86_CMPCCXADD.match(m)
    if hit:
        return frozenset({f"cmp{_X86_CC.get(hit.group(1), hit.group(1))}xadd"})
    for op in _X86_CC_OPS:
        if m.startswith(op):
            cc = m[len(op):]
            cc = _X86_CC.get(cc, cc)
            if cc in _X86_CC_NAMES:
                return frozenset({op + cc})
    for rx, fmt in ((_X86_SSE_CMP, "{0}cmp{1}"), (_X86_PCMP, "vpcmp{0}{1}"), (_X86_PCLMUL, "{0}pclmulqdq")):
        hit = rx.match(m)
        if hit:
            return frozenset({fmt.format(*hit.groups())})
    return frozenset({m, *_X86_BASES.get(m, ())})


def same_family(arch, sleigh_mnem: str, llvm_mnem: str) -> bool:
    return bool(family(arch, sleigh_mnem) & family(arch, llvm_mnem))


# --------------------------------------------------------------------------- the check

Chunks = Sequence[tuple[int, bytes]]


def check(arch, code: bytes, base: int, insns: Iterable[tuple[int, int]] | None = None,
          parts: Chunks = ()) -> list[Problem]:
    """Problems with the instructions at `insns` ((address, length) as SLEIGH lifted them; None: a linear
    sweep of `code` and `parts` with SLEIGH). `code` is at `base`; `parts` are further (address, bytes)
    chunks (split-off cold parts). An empty list: LLVM decodes every one the same way."""
    return check_many(arch, [([(base, code), *parts], insns)])[0]


def check_many(arch, jobs: Sequence[tuple[Chunks, Iterable[tuple[int, int]] | None]]) -> list[list[Problem]]:
    """`check` for several pieces of code (chunks, insns) at once: one LLVM process for all of them."""
    ctx = _context(arch)
    rows, windows, out = [], [], []
    for j, (chunks, insns) in enumerate(jobs):
        chunks = sorted(chunks, key=lambda bc: bc[0])
        starts = [b for b, _ in chunks]
        if insns is None:
            insns = [i for b, c in chunks for i in sweep(arch, c, b)]
        out.append([])
        for addr, length in sorted(set(insns)):
            i = bisect.bisect_right(starts, addr) - 1
            if i < 0 or addr >= chunks[i][0] + len(chunks[i][1]):
                out[j].append(Problem(addr, "?", "", "it is outside the function's code"))
                continue
            b, c = chunks[i]
            off = addr - b
            sl = _sleigh_text(ctx, c, b, addr)
            stext = f"{sl[0]} {sl[1]}".strip() if sl else "?"
            rows.append((j, addr, length, c[off:off + length], sl, stext))
            windows.append(c[off:off + (4 if arch.name == "aarch64" else X86_MAX)])
    if not rows:
        return out
    try:
        got = llvm_decode(arch, windows)
    except Exception as e:  # noqa: BLE001 - no answer from LLVM: refuse
        for j in sorted({r[0] for r in rows}):
            first = min(r[1] for r in rows if r[0] == j)
            out[j].append(Problem(first, "", "", f"{UNAVAILABLE} ({e})"))
        return out
    for (j, addr, length, raw, sl, stext), g in zip(rows, got):
        why = _compare(arch, length, sl, g, raw)
        if why:
            out[j].append(Problem(addr, stext, g.text, why, raw))
    for probs in out:
        probs.sort(key=lambda p: p.addr)
    return out


def _compare(arch, length: int, sl, g: _Llvm, raw: bytes = b"") -> str | None:
    if g.status == "invalid":
        return "LLVM's disassembler rejects the encoding"
    if g.status == "softfail":
        return f"LLVM's disassembler calls the encoding potentially undefined ({g.text!r})"
    if arch.name != "aarch64" and length > X86_MAX:
        return f"it is {length} bytes long, more than the 15 an x86 instruction may have"
    if g.length != length:
        return f"LLVM decodes {g.length} bytes ({g.text!r}) where Ghidra decodes {length}"
    if sl is None:
        return "Ghidra's disassembler gives no text for it"
    if not same_family(arch, sl[0], g.mnem):
        return f"LLVM decodes another instruction ({g.text!r})"
    if arch.name == "x86_64":
        # The named prefix rules before the register classes: their reasons say more.
        return _x86_widths(sl, g) or _reserved(arch, sl, g, raw) or _x86_vector_classes(sl, g)
    return _reserved(arch, sl, g, raw)


# Operand widths (x86). SLEIGH reads each 0x66 prefix as a toggle (66 66 01 f0 is ADD EAX,ESI to it, add ax, si
# to the CPU and to LLVM): same length, same name, other width (decode-check-review.md F1). So the widths of
# the general-purpose register operands and the sizes of the memory operands must agree too.
_GPR = {**{r: 8 for r in "rax rbx rcx rdx rsi rdi rbp rsp".split()},
        **{r: 4 for r in "eax ebx ecx edx esi edi ebp esp".split()},
        **{r: 2 for r in "ax bx cx dx si di bp sp".split()},
        **{r: 1 for r in "al bl cl dl ah bh ch dh sil dil bpl spl".split()},
        **{f"r{i}": 8 for i in range(8, 32)}, **{f"r{i}d": 4 for i in range(8, 32)},
        **{f"r{i}w": 2 for i in range(8, 32)}, **{f"r{i}b": 1 for i in range(8, 32)}}
_MEM_SIZE = {"byte": 1, "word": 2, "dword": 4, "qword": 8, "tword": 10, "tbyte": 10, "xmmword": 16,
             "ymmword": 32, "zmmword": 64, "float": 4, "double": 8}
_MEM = re.compile(r"^(\w+)\s+ptr\b")


_VECTOR = re.compile(r"\b(?:[xyz]mm\d+|k[0-7]|mm\d|st\(?\d?)")


def _widths(body: str, vector: bool) -> list[int | None]:
    """Per operand: the width of a general-purpose register, the size of a memory operand, else None. With
    `vector` (an operand is a vector, mask or x87 register) memory sizes are left out: SLEIGH's text gives some
    as the register's (VPMOVQD xmmword ptr, a gather's ymmword ptr) where LLVM gives the bytes moved, and a
    0x66 prefix on those instructions changes the instruction, which the names show."""
    out = []
    for op in body.lower().split("#")[0].split(","):
        op = op.strip()
        if not op:
            continue
        m = _MEM.match(op)
        if m:
            out.append(None if vector else _MEM_SIZE.get(m.group(1)))
            continue
        out.append(_GPR.get(re.sub(r"\{.*", "", op).strip()))
    return out


def _x86_widths(sl, g: _Llvm) -> str | None:
    fam = family(X86_64, sl[0]) | family(X86_64, g.mnem)
    if "nop" in fam or "xlatb" in fam or any(_X86_STRING.match(f) for f in fam):
        return None                       # NOPs and string instructions: SLEIGH prints the address registers
    words = g.text.lower().split()
    while words and words[0] in _X86_PREFIXES:
        words.pop(0)
    llvm_ops = " ".join(words[1:])
    vector = bool(_VECTOR.search(sl[1].lower()) or _VECTOR.search(llvm_ops))
    a, b = _widths(sl[1], vector), _widths(llvm_ops, vector)
    if len(a) != len(b):
        return None
    for i, (x, y) in enumerate(zip(a, b)):
        if x is not None and y is not None and x != y:
            return (f"LLVM reads operand {i + 1} as {y} byte(s) where Ghidra reads {x} ({g.text!r}), as with a "
                    "repeated 0x66 prefix")
    return None


# Vector register classes (x86; decode-check-review3.md H1, H2): SLEIGH and LLVM can read one encoding with the
# same name, length and integer widths but other vector registers (`f3 66 0f ef d2`: PXOR XMM2,XMM2 against
# pxor mm2, mm2; EVEX L'L = 11: VMOVUPS YMM2,YMM3 against vmovups zmm2, zmm3). The classes (MMX, XMM, YMM, ZMM)
# of the vector registers each names must be the same. Register numbers are not compared: LLVM is no authority
# on them (it reads `f3 48 0f 7e` as a store from mm2 where SLEIGH and the CPU load xmm2).
_VCLASS = re.compile(r"\b([xyz]?mm)\d+\b")


def _vector_classes(text: str) -> frozenset[str]:
    """The vector register classes named outside memory operands (a gather's VSIB index is left out: SLEIGH
    prints it as a general-purpose register)."""
    return frozenset(_VCLASS.findall(re.sub(r"\[[^\]]*\]", "", text.lower())))


def _x86_vector_classes(sl, g: _Llvm) -> str | None:
    words = g.text.lower().split()
    while words and words[0] in _X86_PREFIXES:
        words.pop(0)
    a, b = _vector_classes(sl[1]), _vector_classes(" ".join(words[1:]))
    if (a or b) and a != b:
        def name(c):
            return " and ".join(sorted(x.upper() for x in c)) or "none"
        return (f"LLVM reads its vector registers as {name(b)} where Ghidra reads {name(a)} ({g.text!r})")
    return None


# Encodings both decoders accept that the architecture leaves undefined (found by running the random sweep
# on the CPU, spike/rd/decode-check.md).
_X86_STRING = re.compile(r"^(?:movs|stos|lods|cmps|scas|ins|outs)[bwdq]?$")
_X86_BRANCH = re.compile(r"^(?:ret|retq|jmp|call|j[a-z]+)$")      # rep ret, bnd jmp: compilers emit these
_A64_WRITEBACK = re.compile(r"^(?:st|ld)\w*\s+([wx])(\d+)(?:,\s*[wx](\d+))?,\s*\[x(\d+)(?:,[^\]]*\]!|\],)", re.I)


# Instructions the SDM encodes "NP" (no 66, F2 or F3 prefix allowed: #UD with one), that SLEIGH and LLVM both
# decode with the prefix: `66 0f ae /2` and `66 0f 77` trap on an x86-64 CPU (the decode_check survey on
# ubuntu-latest; Rosetta 2 runs them).
_X86_NP = frozenset("ldmxcsr stmxcsr emms fxsave fxsave64 fxrstor fxrstor64 xsave xsave64 xsaveopt xsaveopt64 "
                    "xsavec xsavec64 xsaves xsaves64 xrstor xrstor64 xrstors xrstors64".split())
_X86_LEGACY = frozenset(b"\x66\xf2\xf3\xf0\x2e\x36\x3e\x26\x64\x65\x67")


def _x86_prefix_bytes(raw: bytes) -> tuple[bytes, int | None, int | None]:
    """(the legacy prefixes, the REX byte or None, the byte after them or None)."""
    i = 0
    while i < len(raw) and raw[i] in _X86_LEGACY:
        i += 1
    rex = raw[i] if i < len(raw) and 0x40 <= raw[i] <= 0x4f else None
    j = i + (rex is not None)
    return raw[:i], rex, raw[j] if j < len(raw) else None


def _x86_np_prefix(raw: bytes) -> int | None:
    """The first 66/F2/F3 among the legacy prefixes in front of a 0F opcode (no VEX/EVEX), or None."""
    legacy, _, op = _x86_prefix_bytes(raw)
    return next((b for b in legacy if b in (0x66, 0xf2, 0xf3)), None) if op == 0x0f else None


# Prefix patterns where SLEIGH and the CPU disagree though both decoders print the same thing
# (decode-check-review2.md):
# * 0x67 (32-bit addresses): SLEIGH sign-extends a register-based address where the CPU zero-extends it (G1),
#   and its string instructions and LOOP keep the upper halves of RSI/RDI/RCX, which the CPU clears (G2).
#   Allowed where it does nothing: lea (SLEIGH zero-extends there), NOPs, and a direct call or jmp (the linker
#   rewrites `call *foo@GOTPCREL(%rip)` into `67 e8 rel32`).
# * Two or more 0x66: SLEIGH toggles the operand size at each one, the CPU sees one; the width check misses the
#   forms whose width doesn't show in the text (`66 66 d1 e0`: SHL EAX,0x1 to SLEIGH, shl ax to the CPU; push
#   imm, leave, enter) (G4). Allowed on NOPs (clang's padding `66 66 2e 0f 1f 84 ...`) and with REX.W, which
#   fixes the size at 64 bits for both (the TLS call `66 66 48 e8`, lld's TLS relaxation
#   `66 66 66 64 48 8b 04 25`).
# * 0x66 on a near branch, call or return without REX.W (e8, e9, eb, 7x, 0f 8x, e3, ff /2, ff /4, c2, c3): Intel
#   ignores it, AMD truncates the target to 16 bits; compilers don't emit it.
# * 66/F2/F3 or REX in front of VEX (C4, C5) or EVEX (62): #UD (Intel SDM vol. 2, 2.3.2); SLEIGH's 66 toggle
#   cancels for two and LLVM accepts any number (G5).
# (decode-check-review3.md)
# * 0x66 together with F2 or F3 on a 0F-map opcode (any order): SLEIGH reads the 66 form (`f3 66 0f ef d2` is
#   PXOR XMM2,XMM2), LLVM the no-prefix MMX form (pxor mm2, mm2), Rosetta 2 traps and Intel's XED calls it
#   invalid (H1). Allowed where the 66 sizes an F2/F3 instruction and all agree: popcnt, lzcnt, tzcnt r16 and
#   crc32 r16. (F2 with F3 and no 66 is "the last one wins" in SLEIGH, LLVM and Rosetta alike.)
# * The doubled-0x66 REX.W exemption holds only off the 0F map: `66 66 48 0f fe c1` is PADDD MM0,MM1 to SLEIGH
#   (the toggles cancel) and paddd xmm0, xmm1 to LLVM and the CPU (H3).
# * EVEX with z = 1 and aaa = 000 (zeroing with no mask: XED's BAD_EVEX_Z_NO_MASKING), and EVEX.L'L = 11 except
#   with EVEX.b on a register form (rounding control): reserved in the SDM, accepted by SLEIGH and LLVM (H2).
# * 0x66 on enter or leave: SLEIGH's 16-bit ENTER writes all of RBP where the CPU writes BP; compilers never emit
#   either.
_X86_67_OK = frozenset("lea nop".split())
_X86_66_F2F3_OK = frozenset("popcnt lzcnt tzcnt crc32".split())


def _x86_near_branch(raw: bytes) -> bool:
    legacy, rex, op = _x86_prefix_bytes(raw)
    i = len(legacy) + (rex is not None) + 1                     # the byte after the opcode
    nxt = raw[i] if i < len(raw) else None
    return op in (0xe8, 0xe9, 0xeb, 0xe3, 0xc2, 0xc3) or (op is not None and 0x70 <= op <= 0x7f) \
        or (op == 0x0f and nxt is not None and 0x80 <= nxt <= 0x8f) \
        or (op == 0xff and nxt is not None and (nxt >> 3) & 7 in (2, 4))


def _x86_evex_reserved(raw: bytes) -> str | None:
    """A reserved field in an EVEX prefix (62 P0 P1 P2) at the opcode position, or None."""
    legacy, rex, op = _x86_prefix_bytes(raw)
    i = len(legacy) + (rex is not None)
    if op != 0x62 or len(raw) < i + 4:
        return None
    p2 = raw[i + 3]
    z, ll, b, aaa = p2 >> 7, (p2 >> 5) & 3, (p2 >> 4) & 1, p2 & 7
    if z and not aaa:
        return "its EVEX prefix asks for zeroing (z = 1) with no mask register (aaa = 000), which is #UD"
    modrm = raw[i + 5] if len(raw) > i + 5 else None
    if ll == 3 and not (b and modrm is not None and modrm >> 6 == 3):
        return "its EVEX prefix has the reserved vector length L'L = 11 (#UD in the Intel SDM)"
    return None


def _x86_prefix_rules(raw: bytes, g: _Llvm) -> str | None:
    legacy, rex, op = _x86_prefix_bytes(raw)
    if op in (0xc4, 0xc5, 0x62) and (rex is not None or any(b in (0x66, 0xf2, 0xf3) for b in legacy)):
        what = f"{rex:02x} (REX)" if rex is not None else next(f"{b:02x}" for b in legacy if b in (0x66, 0xf2, 0xf3))
        return f"it has a {what} prefix in front of a VEX or EVEX prefix (#UD in the Intel SDM)"
    evex = _x86_evex_reserved(raw)
    if evex:
        return evex
    if op == 0x0f and 0x66 in legacy and any(b in (0xf2, 0xf3) for b in legacy) and g.mnem not in _X86_66_F2F3_OK:
        rep_ = next(f"{b:02x}" for b in legacy if b in (0xf2, 0xf3))
        return (f"it has 0x66 together with {rep_} on a 0F opcode, which SLEIGH reads as the 66 (XMM) form and LLVM "
                "as another (the CPU may reject it: Intel's XED calls it invalid)")
    if 0x67 in legacy and g.mnem not in _X86_67_OK and not (g.mnem in ("call", "jmp") and op in (0xe8, 0xe9, 0xeb)):
        return ("it has a 0x67 (32-bit address) prefix, which SLEIGH models otherwise than the CPU (it sign-extends "
                "the address, or keeps the upper halves of RSI, RDI and RCX)")
    wide = rex is not None and bool(rex & 0x08)
    if legacy.count(0x66) >= 2 and g.mnem != "nop" and not (wide and op != 0x0f):
        return ("it has 0x66 twice, which SLEIGH reads as two operand-size changes and the CPU as one (a 32-bit "
                "operation to SLEIGH, 16-bit to the CPU; on a 0F opcode an MMX form to SLEIGH, an XMM one to the CPU)")
    if 0x66 in legacy and op in (0xc8, 0xc9):
        return "it has a 0x66 prefix on enter or leave (16-bit forms SLEIGH models otherwise than the CPU)"
    if 0x66 in legacy and not wide and _x86_near_branch(raw):
        return "it has a 0x66 prefix on a near branch, call or return (vendor-dependent: AMD truncates the target)"
    return None


def _reserved(arch, sl, g: _Llvm, raw: bytes = b"") -> str | None:
    mnem, body = sl[0].lower(), sl[1].lower()
    if arch.name == "aarch64":
        m = _A64_WRITEBACK.match(f"{mnem} {body}")
        if m and (m.group(2) == m.group(4) or m.group(3) == m.group(4)):
            return ("it writes back into the base register it also loads or stores (CONSTRAINED UNPREDICTABLE "
                    "in the Arm ARM; an Apple M-series CPU traps)")
        return None
    reps = [p for p in g.prefixes if p.startswith("rep")]
    if reps and not _X86_STRING.match(g.mnem) and not _X86_BRANCH.match(g.mnem):
        return (f"it has a {reps[0]} prefix on an instruction that defines none (reserved in the Intel SDM; "
                f"Rosetta 2 traps)")
    if g.mnem == "mov" and re.match(r"^cs\s*,", body):
        return "it moves into CS, which raises #UD"
    if g.mnem in _X86_NP and (pre := _x86_np_prefix(raw)) is not None:
        return f"it has a {pre:02x} prefix on {g.mnem}, which allows none (#UD in the Intel SDM)"
    return _x86_prefix_rules(raw, g)


def check_programs(progs: Sequence) -> list[list[Problem]]:
    """Problems with every instruction each symex.Program has lifted so far, in one LLVM process. All the
    programs must be of one architecture."""
    if not progs:
        return []
    jobs = [([(p.base, p.code), *p.parts], [(a, i.length) for a, i in p._cache.items()]) for p in progs]
    return check_many(progs[0].arch, jobs)


def reason(problems: Sequence[Problem], who: str = "") -> str:
    p = problems[0]
    more = f" (and {len(problems) - 1} more)" if len(problems) > 1 else ""
    return f"{REASON}{' in ' + who if who else ''}: {p}{more}"


# --------------------------------------------------------------------------- the checked decoder of the analyses


class Checked:
    """What one analysis decoded with SLEIGH, checked against LLVM on demand (decode-check-review.md F2).

    The analyses that read code outside the two proven versions (noreturn.py's walks, retuse.py's scans,
    symex.convention_breaks and borrowed_state through their Programs) note each instruction they decode;
    `problems(addrs)` sends everything noted and not yet checked to LLVM in one process and returns the
    problems among `addrs` (default: all noted). An analysis that gets a problem gives its safe answer: the
    callee may return, the caller may read the result, the call is refused."""

    def __init__(self, arch):
        self.arch = arch
        self._todo: dict[int, tuple[int, int, bytes]] = {}      # addr -> (length, chunk base, chunk)
        self._done: dict[int, Problem | None] = {}

    def note(self, addr: int, length: int, base: int, chunk: bytes) -> None:
        if addr not in self._done:
            self._todo[addr] = (length, base, chunk)

    def prefill(self, ranges: Iterable[tuple[int, bytes]]) -> None:
        """Check a linear sweep of each (start, code) range up front, in one LLVM process shared with
        `check_functions` (retuse.py asks the same): an analysis that decodes one function at a time then
        starts a process only for instructions off that sweep. Whether an instruction is misread depends only
        on the bytes from its address, so an answer holds for any walk that decodes there."""
        probs, addrs = _functions(self.arch, ranges)
        if any(p.why.startswith(UNAVAILABLE) for p in probs):
            return                        # no answer: each instruction is asked about again, and refused then
        by = {p.addr: p for p in probs}
        for a in addrs:
            self._done.setdefault(a, by.get(a))
            self._todo.pop(a, None)

    def problems(self, addrs: Iterable[int] | None = None) -> list[Problem]:
        if self._todo:
            todo, self._todo = self._todo, {}
            chunks = {b: c for _, b, c in todo.values()}
            got = check_many(self.arch, [(list(chunks.items()), [(a, n) for a, (n, _, _) in todo.items()])])[0]
            failed = next((p for p in got if p.why.startswith(UNAVAILABLE)), None)
            by = {p.addr: p for p in got}
            for a in todo:
                self._done[a] = failed or by.get(a)
        want = self._done if addrs is None else addrs
        return sorted((p for a in want if (p := self._done.get(a)) is not None), key=lambda p: p.addr)


_FUNCTIONS: "OrderedDict[tuple, tuple[tuple[Problem, ...], frozenset[int]]]" = OrderedDict()


def check_functions(arch, ranges: Iterable[tuple[int, bytes]]) -> list[Problem]:
    """Problems in a linear SLEIGH sweep of each (start, code) range, all in one LLVM process; remembered for
    the same ranges (retuse.py sweeps every function of the binary for each question)."""
    return list(_functions(arch, ranges)[0])


def _functions(arch, ranges: Iterable[tuple[int, bytes]]) -> tuple[tuple[Problem, ...], frozenset[int]]:
    """check_functions, with the addresses of the instructions the sweep checked."""
    ranges = sorted(ranges, key=lambda r: r[0])
    key = (arch.name, tuple((a, len(c), hash(c)) for a, c in ranges))
    with _LOCK:
        hit = _FUNCTIONS.get(key)
    if hit is None:
        insns = [sweep(arch, c, a) for a, c in ranges]
        got = check_many(arch, [([(a, c)], ins) for (a, c), ins in zip(ranges, insns)])
        hit = (tuple(p for ps in got for p in ps), frozenset(a for ins in insns for a, _ in ins))
        if not any(p.why.startswith(UNAVAILABLE) for p in hit[0]):     # a failure is asked again next time
            with _LOCK:
                _FUNCTIONS[key] = hit
                if len(_FUNCTIONS) > 64:
                    _FUNCTIONS.popitem(last=False)
    return hit
