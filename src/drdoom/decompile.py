"""Ghidra integration: analyze a (usually stripped) binary in-process with PyGhidra and collect, per
function, everything the LLM needs to write C: decompiler output, prototype, disassembly, call graph,
data references and strings.

Ghidra runs once per binary: the analyzed project is cached under `project_dir`, keyed by the binary's
SHA-256 and the analysis settings, so a second `analyze()` on the same bytes only decompiles.

The JVM can be started only once per process (a PyGhidra/JPype restriction), so `start_ghidra()` is
guarded at module level and refuses to switch to a different Ghidra install afterwards.

Ghidra's settings folder (preferences with its recent projects, application.log, java_home.save, osgi/) is
drdoom's own (`config.ghidra_settings_root()`), never the user's ~/Library/ghidra or ~/.config/ghidra.
"""

from __future__ import annotations

import contextlib
import fcntl
import hashlib
import logging
import os
import shutil
import threading
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable, Iterator

log = logging.getLogger(__name__)


class AnalysisTimeout(RuntimeError):
    """Ghidra's analysis or decompilation of a binary ran past its time limit."""


def analysis_max_seconds() -> float:
    """Wall-clock limit for Ghidra's auto-analysis, and separately for decompiling every function:
    $DRDOOM_ANALYSIS_MAX_SECONDS, default one hour each (security review F5)."""
    try:
        return max(0.0, float(os.environ.get("DRDOOM_ANALYSIS_MAX_SECONDS", "3600")))
    except ValueError:
        return 3600.0


def _timeout_message(what: str, limit: float) -> str:
    return (f"{what} took longer than {limit:,.0f} s, the limit. Set DRDOOM_ANALYSIS_MAX_SECONDS (in the "
            "environment of drdoom or its MCP server) to allow longer.")

# Bump when the analysis recipe changes in a way that makes old cached projects wrong.
# 2: jump tables Ghidra's switch analyzer skipped are recovered with the decompiler (_recover_jump_tables).
# 3: _fill_gaps also finds tiny functions at the end or start of a code section, and tries later function starts
#    in a run whose first candidate failed (gap G19).
# 4: _fill_gaps also makes functions whose code Ghidra disassembled outside any function: code reached through a
#    pointer, and code that runs into a switch's case blocks found through an address table (gap G20).
# 5: _recover_jump_tables keeps out of a body the cases that are not its function's own (G18-M1).
ANALYSIS_VERSION = 5
PROJECT_NAME = "drdoom"
_DONE_OPTION = "drdoom.analysis"          # program-info option written once analysis has been saved
_MASK64 = (1 << 64) - 1
_PADDING_MNEMONICS = {"NOP", "INT3", "UDF"}


class GhidraUnavailable(RuntimeError):
    """PyGhidra isn't installed or no Ghidra install could be found."""


@dataclass
class DecompiledFunction:
    name: str                                   # Ghidra's name (FUN_xxxx when stripped)
    entry: int
    body: list[tuple[int, int]]                 # address ranges [start, end) of the function body
    c_code: str                                 # decompiler output ("" for thunks or on failure)
    signature: str                              # prototype (the decompiler's when it ran, else Ghidra's)
    disassembly: str                            # "addr: mnemonic operands" lines, in address order
    callees: list[tuple[int, str]]              # (address, name) of called functions
    callers: list[tuple[int, str]]
    data_refs: list[tuple[int, str, str]]       # (address, label, type/size or "" if unknown)
    strings: list[tuple[int, str]]              # strings referenced (directly or through one pointer)
    is_thunk: bool
    is_external: bool                           # a thunk whose target is an imported function (a stub)
    decompile_error: str = ""                   # why c_code is empty, if the decompiler failed
    thunk_target: tuple[int, str] | None = field(default=None)   # what a thunk jumps to (addr 0 if external)


# ---------------------------------------------------------------------------------------------- JVM

_jvm_lock = threading.RLock()
_started_dir: Path | None = None


def find_ghidra(ghidra_dir: str | Path | None = None) -> Path | None:
    """The Ghidra install to use: `ghidra_dir` if given, else $GHIDRA_INSTALL_DIR; None if not a Ghidra install."""
    cand = ghidra_dir or os.environ.get("GHIDRA_INSTALL_DIR")
    if not cand:
        return None
    p = Path(cand).expanduser()
    return p if (p / "Ghidra" / "application.properties").is_file() else None


def pyghidra_available() -> bool:
    try:
        import pyghidra  # noqa: F401
    except ImportError:
        return False
    return True


def start_ghidra(ghidra_dir: str | Path | None = None) -> Path:
    """Start the JVM and initialize headless Ghidra (once per process), with its settings in drdoom's own
    folder. Returns the install used."""
    global _started_dir
    with _jvm_lock:
        install = find_ghidra(ghidra_dir)
        if _started_dir is not None:
            if install is not None and install.resolve() != _started_dir.resolve():
                raise GhidraUnavailable(f"Ghidra already started from {_started_dir}; cannot switch to {install} "
                                        "in the same process")
            return _started_dir
        if install is None:
            raise GhidraUnavailable("no Ghidra install: pass ghidra_dir or set GHIDRA_INSTALL_DIR "
                                    f"(got {ghidra_dir or os.environ.get('GHIDRA_INSTALL_DIR')!r})")
        try:
            import pyghidra
        except ImportError as e:
            raise GhidraUnavailable("pyghidra is not installed: `uv sync --extra ghidra`") from e
        if not pyghidra.started():
            _launch(install)
            _quiet_java_logging()
        _started_dir = install
        return install


def _launch(install: Path) -> None:
    """`pyghidra.start(install_dir=install)`, with Ghidra's settings folder moved into drdoom's.

    Ghidra takes the folder from -Dapplication.settingsdir first (support/launch.properties), so the JVM gets
    that. Before the JVM starts, pyghidra runs Ghidra's LaunchSupport in a separate java to find the JDK, and it
    writes java_home.save to the settings folder it finds through XDG_CONFIG_HOME, so that is set while
    starting. Java takes user.home from the account, not $HOME, so neither can be left to the environment."""
    from pyghidra.launcher import HeadlessPyGhidraLauncher

    from drdoom import config
    settings = config.ghidra_settings_root()
    settings.mkdir(parents=True, exist_ok=True)
    launcher = HeadlessPyGhidraLauncher(install_dir=install)
    launcher.add_vmargs(f"-Dapplication.settingsdir={settings}")
    saved = os.environ.get("XDG_CONFIG_HOME")
    os.environ["XDG_CONFIG_HOME"] = str(settings)
    try:
        launcher.start()
    finally:
        if saved is None:
            os.environ.pop("XDG_CONFIG_HOME", None)
        else:
            os.environ["XDG_CONFIG_HOME"] = saved


def _quiet_java_logging() -> None:
    """Ghidra logs every analyzer step at INFO to the console; keep warnings and errors only."""
    try:
        from org.apache.logging.log4j import Level  # type: ignore
        from org.apache.logging.log4j.core.config import Configurator  # type: ignore
        Configurator.setRootLevel(Level.WARN)
    except Exception:  # pragma: no cover - logging is cosmetic
        pass


# -------------------------------------------------------------------------------------------- cache

def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def default_project_dir() -> Path:
    from drdoom import config
    return config.ghidra_project_root()


def _settings_tag(find_unreferenced: bool, param_id: bool) -> str:
    return f"v{ANALYSIS_VERSION}{'u' if find_unreferenced else ''}{'p' if param_id else ''}"


@contextlib.contextmanager
def _file_lock(path: Path) -> Iterator[None]:
    """Serialize processes working on the same cached project (Ghidra projects are single-writer)."""
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "a") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(f, fcntl.LOCK_UN)


# ---------------------------------------------------------------------------------------- analysis

def _u(addr) -> int:
    return int(addr.getOffset()) & _MASK64


def _set_analysis_options(program, find_unreferenced: bool, param_id: bool) -> None:
    import pyghidra
    opts = pyghidra.analysis_properties(program)
    names = set(opts.getOptionNames())

    def setb(name: str, value: bool) -> None:
        if name in names:
            opts.setBoolean(name, value)

    # Commit the decompiler's inferred parameters to each function, so callers decompile with real
    # arguments (`clamp(x * 3, -100, 100)` instead of `clamp()`).
    setb("Decompiler Parameter ID", param_id)
    # Our own gap filler (below) replaces this; Ghidra's version finds nothing in a fully stripped binary.
    setb("Aggressive Instruction Finder", False)


def _executable_set(program):
    from ghidra.program.model.address import AddressSet
    s = AddressSet()
    for b in program.getMemory().getBlocks():
        if b.isExecute() and b.isInitialized() and b.isLoaded():
            s.add(b.getStart(), b.getEnd())
    return s


def _is_padding(ins) -> bool:
    if ins.getMnemonicString().upper() in _PADDING_MNEMONICS:
        return True
    return all(b == 0 for b in ins.getBytes())


def _skip_padding(pd, a, end):
    """The first address in [a, end] that disassembles to something other than padding, or None (padding to the
    end, bytes that don't disassemble, or the end of the address space)."""
    while a is not None and a.compareTo(end) <= 0:
        try:
            ins = pd.disassemble(a)
        except Exception:
            return None
        if ins is None:
            return None
        if not _is_padding(ins):
            return a
        try:
            a = a.add(ins.getLength())
        except Exception:       # ran off the end of the address space
            return None
    return None


def _next_start(program, pd, a, end):
    """Where the next function could start in the undefined run [a, end], after the code at `a` (which did not
    pass as a function): sweep the instructions from `a`, and stop just past a return or unconditional jump that
    no jump seen so far goes beyond, and past any padding after it. The place must follow padding or be aligned
    the way compilers align functions (16 bytes on x86). None if the sweep meets bytes that don't disassemble, or
    a computed jump: a switch's case blocks can follow one, and nothing here says where they end."""
    align = int(program.getLanguage().getInstructionAlignment())
    align = 16 if align <= 1 else align
    reach = _u(a)                       # furthest jump target inside the run seen so far
    lo, hi = _u(a), _u(end)
    cur = a
    while cur is not None and cur.compareTo(end) <= 0:
        try:
            ins = pd.disassemble(cur)
        except Exception:
            return None
        if ins is None:
            return None
        ft = ins.getFlowType()
        if ft.isJump() and ft.isComputed():
            return None
        for t in ins.getFlows() or []:
            if lo <= _u(t) <= hi:
                reach = max(reach, _u(t))
        try:
            nxt = ins.getMaxAddress().next()
        except Exception:
            return None
        if nxt is not None and not ins.hasFallthrough() and not ft.isCall():
            b = _skip_padding(pd, nxt, end)
            if b is None:
                return None
            if _u(b) > reach and (not b.equals(nxt) or _u(b) % align == 0):
                return b
        cur = nxt
    return None


def _really_returns(ins) -> bool:
    from ghidra.program.model.pcode import PcodeOp
    return any(op.getOpcode() == PcodeOp.RETURN for op in ins.getPcode())


def _short_leaf(program, pd, a) -> bool:
    """Whether `a` starts a leaf of at least two straight-line instructions ending in a return, in fewer than 8
    bytes before the end of its memory block.

    PseudoDisassembler.checkValidSubroutine first reads the 8 bytes at the entry (`memory.getLong`, to reject
    zero fill) and returns false when that read fails, before it disassembles anything. So a function within 8
    bytes of the end of a block, such as `lea rax,[rdi+1]; ret` as the last function of `.text`, never passes
    it. This is the rest of that check for the only kind of function that fits there: the bytes are not all
    zero, every instruction disassembles inside the block, is not padding and falls through to the next (no
    jump or call), the last one returns, nothing else in the program already occupies those bytes (instructions
    Ghidra made at `a` itself are allowed), and nothing refers inside it."""
    memory = program.getMemory()
    try:
        memory.getLong(a)
        return False                    # Ghidra's own check could read the entry: its answer stands
    except Exception:
        pass
    block = memory.getBlock(a)
    if block is None or not block.isExecute() or not block.isInitialized():
        return False
    listing = program.getListing()
    fm = program.getFunctionManager()
    refs = program.getReferenceManager()
    last = block.getEnd()
    cur, count, nonzero = a, 0, False
    while cur is not None and cur.compareTo(last) <= 0:
        try:
            ins = pd.disassemble(cur)
        except Exception:
            return False
        if ins is None or ins.getMaxAddress().compareTo(last) > 0 or _is_padding(ins):
            return False
        nonzero |= any(b != 0 for b in ins.getBytes())
        for k in range(ins.getLength()):
            here = cur.add(k)
            # Defined data, or an instruction other than this one as Ghidra already disassembled it.
            old = listing.getInstructionContaining(here)
            if listing.getDefinedDataContaining(here) is not None or (old is not None and not (
                    old.getAddress().equals(cur) and old.getLength() == ins.getLength())) \
                    or fm.getFunctionContaining(here) is not None:
                return False
            # A reference to anything but the entry: into the middle of an instruction, or to a later one.
            if not here.equals(a) and refs.hasReferencesTo(here):
                return False
        count += 1
        ft = ins.getFlowType()
        if not ins.hasFallthrough():
            return count >= 2 and nonzero and ft.isTerminal() and not ft.isJump() and _really_returns(ins)
        if ft.isJump() or ft.isCall():
            return False
        try:
            cur = ins.getMaxAddress().next()
        except Exception:
            return False
    return False


def _orphan_section_starts(program) -> list:
    """The first address of each executable block where Ghidra made instructions but no function, and nothing
    jumps to or calls it. ELF program and section headers name the first byte of each code segment and section;
    Ghidra's operand-reference analyzer follows that reference and disassembles there, but no longer makes a
    function ("this no longer makes a function", its option says). The undefined runs `_fill_gaps` looks at
    skip such code, so a function there that nothing calls was never found."""
    listing = program.getListing()
    fm = program.getFunctionManager()
    refs = program.getReferenceManager()
    out = []
    for b in program.getMemory().getBlocks():
        if not (b.isExecute() and b.isInitialized() and b.isLoaded()):
            continue
        s = b.getStart()
        if listing.getInstructionAt(s) is None or fm.getFunctionContaining(s) is not None:
            continue
        if any(r.getReferenceType().isFlow() for r in refs.getReferencesTo(s)):
            continue
        out.append(s)
    return out


def _calls_no_return(fm, ins) -> bool:
    """Whether `ins` calls a function marked non-returning (its fall-through is never taken)."""
    if not ins.getFlowType().isCall():
        return False
    for t in ins.getFlows() or []:
        f = fm.getFunctionAt(t)
        if f is not None and f.hasNoReturn():
            return True
    return False


def _free_flow(program, pd, a, exec_set, limit: int = 4000):
    """Follow the code from `a` the way a function body grows: fall-throughs and jumps, not calls, and not past a
    jump to another function's entry (a tail call). Returns (True, None) when everything it meets is undefined bytes
    or instructions Ghidra made outside every function (such as a switch's case blocks it reached through an address
    table), each lined up with the instruction boundaries already there. Otherwise (False, x), where x is the first
    instruction of another function's body it ran into by an unconditional jump (a tail jump into the middle of a
    function), else None: it fell into another function (its entry or its body) or branched into another function's
    body, overlapped data or an existing instruction off its boundary, left executable memory, met bytes that don't
    disassemble, or ran past `limit` instructions.

    It also makes the two checks of Ghidra's that isValidSubroutine skips once existing instructions are allowed: a
    single instruction is no function unless it jumps to one (a lone `ud2` is not), and no code of another function
    may jump into the middle of it."""
    listing = program.getListing()
    fm = program.getFunctionManager()
    refs = program.getReferenceManager()
    seen: set[int] = set()
    count, tail = 0, False
    todo = [(a, "fall")]                            # (address, how it is reached: fall, jump or cjump)
    while todo:
        cur, how = todo.pop()
        if _u(cur) in seen:
            continue
        seen.add(_u(cur))
        if len(seen) > limit or not exec_set.contains(cur):
            return False, None
        if not cur.equals(a) and fm.getFunctionAt(cur) is not None:
            if how == "fall":
                return False, None                  # runs on into the next function: not where this one ends
            tail = True
            continue                                # a tail call
        if fm.getFunctionContaining(cur) is not None:
            return False, (cur if how == "jump" else None)
        if not cur.equals(a):
            for r in refs.getReferencesTo(cur):
                if r.getReferenceType().isFlow() and fm.getFunctionContaining(r.getFromAddress()) is not None:
                    return False, None              # another function's code jumps in here
        count += 1
        if listing.getDefinedDataContaining(cur) is not None:
            return False, None
        ins = listing.getInstructionAt(cur)
        if ins is None:
            if listing.getInstructionContaining(cur) is not None:
                return False, None                  # into the middle of an existing instruction
            try:
                ins = pd.disassemble(cur)
            except Exception:
                return False, None
            if ins is None:
                return False, None
            for k in range(1, ins.getLength()):
                here = cur.add(k)
                if listing.getInstructionContaining(here) is not None \
                        or listing.getDefinedDataContaining(here) is not None:
                    return False, None
        ft = ins.getFlowType()
        if ins.hasFallthrough() and not _calls_no_return(fm, ins):
            nxt = ins.getFallThrough()
            if nxt is None:
                return False, None
            todo.append((nxt, "fall"))
        if ft.isJump():
            for t in ins.getFlows() or []:
                todo.append((t, "cjump" if ft.isConditional() else "jump"))
    if count < 2 and not tail:
        return False, None
    return True, None


def _split_tail(program, monitor, x, created: list) -> bool:
    """Make a function at `x`, the target of a tail jump into the body of a function `_fill_gaps` created, when
    the code there is reached only by jumps (never by falling into it). Two small functions that both end in a
    jump to the same helper (`str_find` and `str_match` jumping to `str_find_aux`) leave the helper inside the
    first one's body until it is a function of its own. The old function's body is regrown so it stops at `x`."""
    from ghidra.app.cmd.function import CreateFunctionCmd
    fm = program.getFunctionManager()
    listing = program.getListing()
    g = fm.getFunctionContaining(x)
    if g is None or g.getEntryPoint().equals(x) or not any(g.getEntryPoint().equals(c) for c in created):
        return False
    if listing.getInstructionAt(x) is None:
        return False
    prev = listing.getInstructionBefore(x)
    if prev is not None and prev.hasFallthrough() and x.equals(prev.getFallThrough()):
        return False
    jumps = 0
    for r in program.getReferenceManager().getReferencesTo(x):
        rt = r.getReferenceType()
        if rt.isFlow() and (rt.isConditional() or rt.isComputed() or rt.isFallthrough()):
            return False
        jumps += rt.isJump()
    if not jumps:
        return False
    CreateFunctionCmd(x).applyTo(program, monitor)
    if fm.getFunctionAt(x) is None:
        return False
    CreateFunctionCmd.fixupFunctionBody(program, g, monitor)
    created.append(x)
    return True


def _is_subroutine(program, pd, a, existing: bool, exec_set, monitor, created: list) -> bool:
    """Whether `a` starts a plausible function. Ghidra's isValidSubroutine, or `_short_leaf` for a tiny function at
    the end of a block; or, when code there (`existing`) or code it flows into is already instructions, Ghidra's
    check with existing instructions allowed, provided `_free_flow` finds that code belongs to no function. A
    tail jump into the body of a function made earlier in `_fill_gaps` splits that body there (`_split_tail`)."""
    if not existing and pd.isValidSubroutine(a, False):
        return True
    if _short_leaf(program, pd, a):
        return True
    if not pd.isValidSubroutine(a, True):
        return False
    for _ in range(8):
        ok, into = _free_flow(program, pd, a, exec_set)
        if ok:
            return True
        if into is None or not _split_tail(program, monitor, into, created):
            return False
    return False


def _jump_table_slots(program) -> dict[int, int]:
    """{slot address: code address} for the pointer tables that computed jumps index (`jmp [table + rcx*8]`): a
    switch's case blocks, even where Ghidra could not bound the table (no range check before the jump). Each
    table is read from the address the jump refers to, a pointer at a time, while the pointers land in code."""
    listing = program.getListing()
    memory = program.getMemory()
    exec_set = _executable_set(program)
    size = int(program.getDefaultPointerSize())
    if size not in (4, 8):
        return {}
    out: dict[int, int] = {}
    for ins in listing.getInstructions(exec_set, True):
        ft = ins.getFlowType()
        if not ft.isJump() or not ft.isComputed():
            continue
        for r in ins.getReferencesFrom():
            if r.getReferenceType().isFlow():
                continue
            t = r.getToAddress()
            if not t.isMemoryAddress() or exec_set.contains(t):
                continue
            for _ in range(4096):
                try:
                    v = (memory.getLong(t) if size == 8 else memory.getInt(t)) & ((1 << (8 * size)) - 1)
                    target = _addr(program, v)
                except Exception:
                    break
                if not exec_set.contains(target):
                    break
                out[_u(t)] = v
                try:
                    t = t.add(size)
                except Exception:
                    break
    return out


def _computed_jump_tables(program) -> set[int]:
    """The code addresses in the tables computed jumps index (`_jump_table_slots`)."""
    return set(_jump_table_slots(program).values())


def _orphan_entries(program) -> list:
    """Instructions outside every function whose address the program takes: a reference to them that is not a
    jump or call, from an instruction (`lea rsi,[f_parser]`, an argument) or from data (a pointer in a table such
    as luaL_Reg). Ghidra disassembles at such a pointer but makes no function there, so the function is orphan
    code; a stripped binary has many (Lua's library functions, callbacks passed to other functions). Left out:
    padding, a switch's case blocks (targets of a computed jump, or stored in a table a computed jump indexes), and
    addresses taken only inside a function with a computed jump Ghidra did not resolve (on arm64 such a function
    takes the address of its first case block to add the table's offsets to)."""
    listing = program.getListing()
    fm = program.getFunctionManager()
    refs = program.getReferenceManager()
    exec_set = _executable_set(program)
    cases = _computed_jump_tables(program)
    unresolved: dict[int, bool] = {}            # function entry -> holds a computed jump switch analysis missed

    def has_unresolved(f) -> bool:
        k = _u(f.getEntryPoint())
        if k not in unresolved:
            unresolved[k] = any(
                i.getFlowType().isJump() and i.getFlowType().isComputed() and not _switch_labelled(program, i)
                for i in listing.getInstructions(f.getBody(), True))
        return unresolved[k]

    out = []
    for to in refs.getReferenceDestinationIterator(exec_set, True):
        ins = listing.getInstructionAt(to)
        if ins is None or fm.getFunctionContaining(to) is not None or _is_padding(ins) or _u(to) in cases:
            continue
        taken = False
        for r in refs.getReferencesTo(to):
            rt = r.getReferenceType()
            if rt.isJump() and rt.isComputed():
                taken = False
                break                               # a case of a switch Ghidra resolved
            if rt.isFlow() or taken:
                continue
            src = r.getFromAddress()
            if listing.getInstructionAt(src) is not None:
                f = fm.getFunctionContaining(src)
                taken = f is None or not has_unresolved(f)
            elif src.isMemoryAddress() and not exec_set.contains(src):
                taken = True
        if taken:
            out.append(to)
    return out


def _fill_gaps(program, monitor, mgr) -> list:
    """Create functions in executable bytes nothing reaches (stripped binaries with no entry point, or
    unreferenced functions). Candidates:
      - the first instruction of each undefined run, after any padding;
      - in a run whose first candidate failed, the next place a function could start after it (`_next_start`),
        and so on along the run;
      - the first instruction of an executable block that Ghidra disassembled without making a function
        (`_orphan_section_starts`);
      - once no undefined run has a candidate left: instructions outside every function whose address the
        program takes (`_orphan_entries`), such as library functions listed in a table of pointers.
    A candidate becomes a function if it starts a plausible subroutine (`_is_subroutine`: Ghidra's
    PseudoDisassembler.isValidSubroutine, `_short_leaf` for a tiny function at the end of a block, where that check
    cannot read, or Ghidra's check allowing existing instructions when they belong to no function). Repeats until
    no run yields a new function; then, if functions were created since, tries the failed candidates once more (and
    so on). Returns the entries of the functions it created that are still functions at the end.

    Jump-table case blocks look like unreferenced code until their switch is found, so:
      - auto-analysis runs after every round, resolving new functions' jump tables (claiming their blocks);
      - a run that directly follows orphan code (instructions in no function, e.g. case blocks found
        through an address table) is deferred while other candidates exist;
      - at the end, a created function that turns out to be reached only by jumps from one other function
        is folded back into that function.
    """
    from ghidra.app.cmd.disassemble import DisassembleCommand
    from ghidra.app.cmd.function import CreateFunctionCmd
    from ghidra.app.util import PseudoDisassembler

    listing = program.getListing()
    fm = program.getFunctionManager()
    pd = PseudoDisassembler(program)
    exec_set = _executable_set(program)
    created: list = []
    tried: set[int] = set()
    failed: set[int] = set()
    retried_at = 0                                  # len(created) when the failed candidates were last retried
    after: dict[tuple[int, int], object] = {}      # (failed candidate, end of its run) -> _next_start
    while True:
        good, deferred = [], []
        for rng in list(listing.getUndefinedRanges(exec_set, False, monitor).getAddressRanges()):
            start, end = rng.getMinAddress(), rng.getMaxAddress()
            a = _skip_padding(pd, start, end)
            while a is not None and _u(a) in tried:
                key = (_u(a), _u(end))
                if key not in after:
                    after[key] = _next_start(program, pd, a, end)
                a = after[key]
            if a is None:
                continue
            prev = listing.getInstructionBefore(start)
            orphan_before = (a.equals(start) and prev is not None
                             and _u(prev.getMaxAddress()) + 1 == _u(start)
                             and fm.getFunctionContaining(prev.getAddress()) is None)
            (deferred if orphan_before else good).append(a)
        good += [a for a in _orphan_section_starts(program) if _u(a) not in tried]
        orphans = [] if good else [a for a in _orphan_entries(program) if _u(a) not in tried]
        batch = good or orphans or deferred[:1]
        new = 0
        for a in batch:
            tried.add(_u(a))
            if fm.getFunctionContaining(a) is not None:
                continue                            # taken into a function made earlier in this batch
            existing = listing.getInstructionAt(a) is not None
            if not _is_subroutine(program, pd, a, existing, exec_set, monitor, created):
                failed.add(_u(a))
                continue
            if not existing:
                DisassembleCommand(a, None, True).applyTo(program, monitor)
            if fm.getFunctionContaining(a) is None:
                CreateFunctionCmd(a).applyTo(program, monitor)
            if fm.getFunctionAt(a) is not None:
                created.append(a)
                new += 1
        if new:
            program.flushEvents()
            mgr.startAnalysis(monitor, True)
        elif not good and not orphans and not deferred:
            # A candidate can fail because of what was not a function yet when it was tried: its tail jump went
            # into code another candidate's body still held (the jump target became a function later). So once
            # functions were created since, try the failed ones again; each retry needs a new function, so this
            # ends.
            if failed and len(created) > retried_at:
                tried -= failed
                failed.clear()
                after.clear()
                retried_at = len(created)
                continue
            break
    merged = _fold_jump_only_functions(program, created, monitor)
    if merged:
        program.flushEvents()
        mgr.startAnalysis(monitor, True)
    return [a for a in created if fm.getFunctionAt(a) is not None]


def _case_like(program, a, slots) -> bool:
    """Whether `a` is reached only the way a switch's case is: jumps, and pointers in a table a computed jump
    indexes (`slots`). No call, no other pointer to it."""
    rs = list(program.getReferenceManager().getReferencesTo(a))
    for r in rs:
        rt = r.getReferenceType()
        if rt.isFlow():
            if not rt.isJump() or rt.isCall():
                return False
        elif _u(r.getFromAddress()) not in slots:
            return False
    return bool(rs)


def _span_end(program, f, slots, created=()):
    """Where the code that can be f's own ends: the entry of the next function after f's entry, or the end of its
    memory block. Functions `_fill_gaps` made (`created`) that are reached only as cases are (`_case_like`: case
    blocks it took for functions, which get folded back) don't count."""
    fm = program.getFunctionManager()
    entry = f.getEntryPoint()
    made = {_u(c) for c in created}
    for g in fm.getFunctions(entry.next(), True):
        e = g.getEntryPoint()
        if g.isExternal() or (_u(e) in made and _case_like(program, e, slots)):
            continue
        return _u(e)
    block = program.getMemory().getBlock(entry)
    return _u(block.getEnd()) + 1 if block is not None else _MASK64


def _pointed_to_from_data(program, t, slots, exclude=()) -> bool:
    """Whether a pointer in data refers to `t`: a function called through a table of callbacks. Pointers in the
    tables computed jumps index (`slots`, from `_jump_table_slots`, and the [lo, hi) ranges in `exclude`, the tables
    the decompiler read for a switch) don't count: those are a switch's cases."""
    listing = program.getListing()
    for r in program.getReferenceManager().getReferencesTo(t):
        if r.getReferenceType().isFlow():
            continue
        src = r.getFromAddress()
        if not src.isMemoryAddress() or listing.getInstructionContaining(src) is not None or _u(src) in slots:
            continue
        if not any(lo <= _u(src) < hi for lo, hi in exclude):
            return True
    return False


def _foreign(program, f, t, span_end, slots, exclude=()) -> bool:
    """Whether a computed jump's target `t` in f is not f's to take in: outside [f's entry, `span_end`), or the
    address of a function the program also calls through a pointer in data (G18-M1)."""
    return not (_u(f.getEntryPoint()) <= _u(t) < span_end) or _pointed_to_from_data(program, t, slots, exclude)


def _fold_jump_only_functions(program, entries, monitor) -> int:
    """Remove functions (that we created) whose only references are jumps from a single other function,
    and regrow that function's body over the freed blocks. A function outside the span the other one can own
    (`_span_end`: before its entry, or past the next function) stays a function: it is not a block of that one, and
    folding it would hide it from the unlisted-code report. Returns how many were removed."""
    from ghidra.app.cmd.function import CreateFunctionCmd
    fm = program.getFunctionManager()
    refs = program.getReferenceManager()
    removed = 0
    slots = None
    for a in entries:
        f = fm.getFunctionAt(a)
        if f is None:
            continue
        owners, ok = set(), True
        for r in refs.getReferencesTo(a):
            rt = r.getReferenceType()
            g = fm.getFunctionContaining(r.getFromAddress())
            if not (rt.isJump() and not rt.isCall()) or g is None or g.getEntryPoint().equals(a):
                ok = False
                break
            owners.add(_u(g.getEntryPoint()))
        if not ok or len(owners) != 1:
            continue
        owner = fm.getFunctionContaining(next(iter(refs.getReferencesTo(a))).getFromAddress())
        if slots is None:
            slots = _jump_table_slots(program)
        if not (_u(owner.getEntryPoint()) < _u(a) < _span_end(program, owner, slots, created=entries)):
            continue
        fm.removeFunction(a)
        CreateFunctionCmd.fixupFunctionBody(program, owner, monitor)
        removed += 1
    return removed


def _switch_labelled(program, ins) -> bool:
    """Whether Ghidra's switch analysis already handled this jump: it labels each case it recovers
    `switchD_<jump>::caseD_<n>`, which constant propagation never does."""
    st = program.getSymbolTable()
    for r in ins.getReferencesFrom():
        rt = r.getReferenceType()
        if not (rt.isFlow() and rt.isComputed()):
            continue
        for s in st.getSymbols(r.getToAddress()):
            ns = s.getParentNamespace()
            if ns is not None and str(ns.getName()).startswith("switchD_"):
                return True
    return False


def _jumps_outside(program, ins, f, slots, created=()) -> list[int]:
    """Targets of the jump's computed-jump references that are code outside f's body and outside every function,
    and that f may take in (not `_foreign`). A reference into another function is one Ghidra got wrong (G18-L3):
    regrowing f over it changes nothing."""
    body = f.getBody()
    fm = program.getFunctionManager()
    listing = program.getListing()
    out = []
    end = None
    for r in ins.getReferencesFrom():
        rt = r.getReferenceType()
        to = r.getToAddress()
        if rt.isFlow() and rt.isComputed() and not rt.isCall() and not body.contains(to) \
                and fm.getFunctionContaining(to) is None and listing.getInstructionAt(to) is not None:
            end = _span_end(program, f, slots, created=created) if end is None else end
            if not _foreign(program, f, to, end, slots):
                out.append(_u(to))
    return out


def _table_ranges(table) -> list[tuple[int, int]]:
    """[lo, hi) of each table of addresses or offsets the decompiler read for this switch."""
    out = []
    try:
        for lt in table.getLoadTables() or []:
            lo = _u(lt.getAddress())
            out.append((lo, lo + int(lt.getSize()) * int(lt.getNum())))
    except Exception:   # noqa: BLE001 - an older Ghidra without load tables: no range to leave out
        pass
    return out


def _keep_foreign_cases(program, f, tables, created, slots, monitor) -> int:
    """After DecompilerSwitchAnalysisCmd completed `tables` in f: keep out of f's body each case that is not f's to
    take in (`_foreign`; G18-M1). The command disassembles every case and regrows the body over any that is not a
    function, so a table entry into another function's code, or to a function the program also calls through a
    pointer, made that code part of f: it was never offered as a function, and the unlisted-code report lost it.
    A case the program points to from data becomes a function of its own (the jump is then a tail call, as the
    prover took it before); any other is dropped from the jump's references, so it stays unlisted code. Then f's
    body is regrown. Returns how many cases were kept out."""
    from ghidra.app.cmd.function import CreateFunctionCmd
    listing = program.getListing()
    fm = program.getFunctionManager()
    rm = program.getReferenceManager()
    end = _span_end(program, f, slots, created=created)
    kept = 0
    for table in tables:
        ins = listing.getInstructionAt(table.getSwitchAddress())
        exclude = _table_ranges(table)
        for c in {_u(a): a for a in table.getCases()}.values():
            if fm.getFunctionAt(c) is not None or not _foreign(program, f, c, end, slots, exclude):
                continue
            if listing.getInstructionAt(c) is not None and _pointed_to_from_data(program, c, slots, exclude):
                if fm.getFunctionContaining(c) is not None and not fm.getFunctionContaining(c).equals(f):
                    pass                                # inside another function: leave that one alone
                else:
                    CreateFunctionCmd(c).applyTo(program, monitor)
                if fm.getFunctionAt(c) is not None:
                    kept += 1
                    log.info("kept the case at %#x of the switch at %#x out of %s: a function of its own", _u(c),
                             _u(table.getSwitchAddress()), f.getName())
                    continue
            if ins is not None:
                for r in ins.getReferencesFrom():
                    if r.getToAddress().equals(c) and r.getReferenceType().isFlow():
                        rm.delete(r)
            kept += 1
            log.info("kept the case at %#x of the switch at %#x out of %s: outside the code it can own", _u(c),
                     _u(table.getSwitchAddress()), f.getName())
    if kept:
        CreateFunctionCmd.fixupFunctionBody(program, f, monitor)
    return kept


def _recover_jump_tables(program, monitor, mgr, created, timeout: int = 60) -> int:
    """Recover jump tables Ghidra's switch analyzer skipped, with the decompiler (gap G18).

    In a stripped binary, constant propagation can reach a jump-table `jmp` before switch analysis does, follow
    only the first trip through a loop (a flattened state machine's first state) and leave one or two computed
    references on it. The switch analyzer skips any jump that already has a computed reference, so the
    function's body stops short and its case blocks are left as code no function owns. drdoom then took the
    jump into them for a tail call, and judged a correct C wrong.

    For each computed jump in a function that switch analysis has not labelled, decompile the function once; if
    the decompiler recovers a table whose cases are not all referenced and in the body, apply Ghidra's own
    DecompilerSwitchAnalysisCmd (it replaces the jump's references with the cases, disassembles them and regrows
    the body), fold back functions `_fill_gaps` made from case blocks, and re-run auto-analysis. A computed jump
    whose existing reference already goes to code outside the body (one constant propagation added after the
    body was computed; when clang copies the dispatch jump into every block, most copies have one target and
    no table) gets its function's body regrown the same way. Repeats while the new code has computed jumps not
    tried yet. Returns how many tables were completed plus how many bodies were regrown.

    A case that is not the function's own stays out of its body (G18-M1): one outside the span from its entry to
    the next function's, or the address of a function the program also calls through a pointer in data. The
    second becomes a function of its own, the first stays unlisted code (`_keep_foreign_cases`); neither is a
    target to regrow over, nor folded in (`_jumps_outside`, `_fold_jump_only_functions`). The prover then takes
    the jump there for a tail call, as before.

    This only decides which of the original's bytes count as the function. The prover still reads the table
    from the image and follows each target under the path condition, so a wrong table costs completeness, not
    soundness."""
    from ghidra.app.cmd.function import CreateFunctionCmd, DecompilerSwitchAnalysisCmd

    listing = program.getListing()
    fm = program.getFunctionManager()
    tried: set[int] = set()
    grown: set[int] = set()
    total = 0
    ifc = None
    try:
        while not monitor.isCancelled():
            todo: dict[int, object] = {}
            regrow: dict[int, object] = {}
            slots = _jump_table_slots(program)
            for ins in listing.getInstructions(_executable_set(program), True):
                ft = ins.getFlowType()
                if not (ft.isJump() and ft.isComputed()) or ft.isCall():
                    continue
                f = fm.getFunctionContaining(ins.getAddress())
                if f is None:               # orphan code: tried once a function's body takes it in
                    continue
                for t in _jumps_outside(program, ins, f, slots, created):
                    if t not in grown:
                        grown.add(t)
                        regrow.setdefault(_u(f.getEntryPoint()), f)
                if _u(ins.getAddress()) in tried:
                    continue
                tried.add(_u(ins.getAddress()))
                if not _switch_labelled(program, ins):
                    todo.setdefault(_u(f.getEntryPoint()), f)
            # A computed jump whose target is outside the body: constant propagation added the reference after
            # the body was last computed. Regrow it over the code the function's own jumps reach.
            for f in regrow.values():
                CreateFunctionCmd.fixupFunctionBody(program, f, monitor)
                log.info("regrew the body of %s over code its computed jumps reach", f.getName())
            fixed = 0
            for f in todo.values():
                if monitor.isCancelled():
                    break
                if ifc is None:
                    ifc = _decompiler(program)
                res = ifc.decompileFunction(f, timeout, monitor)
                hf = res.getHighFunction() if res is not None and res.decompileCompleted() else None
                if hf is None:
                    continue
                cmd = DecompilerSwitchAnalysisCmd(res)
                missing = []
                for table in hf.getJumpTables():
                    # The tables the command will complete: in f, or in code no function owns yet (the
                    # decompiler follows the jumps past where f's body stops).
                    ins = listing.getInstructionAt(table.getSwitchAddress())
                    owner = fm.getFunctionContaining(table.getSwitchAddress())
                    if ins is not None and (owner is None or owner.equals(f)) \
                            and not cmd.hasAllReferences(monitor, table, ins, owner):
                        missing.append(table)
                if not missing:
                    continue
                cmd.applyTo(program, monitor)
                _keep_foreign_cases(program, f, missing, created, slots, monitor)
                fixed += len(missing)
                for table in missing:
                    log.info("recovered the jump table at %#x in %s (%d cases)", _u(table.getSwitchAddress()),
                             f.getName(), len({str(c) for c in table.getCases()}))
            if not fixed and not regrow:
                break
            total += fixed + len(regrow)
            _fold_jump_only_functions(program, created, monitor)
            program.flushEvents()
            mgr.startAnalysis(monitor, True)
    finally:
        if ifc is not None:
            ifc.dispose()
    return total


def _section_addresses(binary: Path) -> dict[str, int]:
    """Section name -> link-time virtual address, as the file states it (what binfmt reports)."""
    import lief
    b = lief.parse(str(binary))
    if isinstance(b, lief.MachO.FatBinary):
        b = b.at(0)
    out: dict[str, int] = {}
    if isinstance(b, lief.ELF.Binary):
        for sec in b.sections:
            if sec.name and sec.virtual_address and sec.flags & lief.ELF.Section.FLAGS.ALLOC.value:
                out.setdefault(sec.name, int(sec.virtual_address))
    elif isinstance(b, lief.MachO.Binary):
        for sec in b.sections:
            if sec.name and sec.size:
                out.setdefault(sec.name, int(sec.virtual_address))
    return out


def _align_image_base(program, binary: Path) -> None:
    """Ghidra loads position-independent ELF images (vaddr 0) at 0x100000. Move the image back to the
    file's own addresses, so entries and data addresses match the binary (and binfmt.load) exactly."""
    import pyghidra
    try:
        want = _section_addresses(binary)
    except Exception:
        return
    deltas = set()
    for block in program.getMemory().getBlocks():
        name = str(block.getName())
        if name in want and block.isLoaded():
            deltas.add(_u(block.getStart()) - want[name])
    if len(deltas) != 1:
        return                      # nothing to compare, or inconsistent: leave Ghidra's layout alone
    delta = deltas.pop()
    if delta == 0:
        return
    base = (_u(program.getImageBase()) - delta) & _MASK64
    with pyghidra.transaction(program, "drdoom: restore file addresses"):
        program.setImageBase(_addr(program, base), True)
    log.info("rebased %s by %#x to match the file's addresses", binary.name, -delta)


def _run_analysis(program, find_unreferenced: bool, param_id: bool, done_tag: str) -> None:
    import pyghidra
    from ghidra.app.plugin.core.analysis import AutoAnalysisManager
    from ghidra.app.script import GhidraScriptUtil
    from ghidra.program.util import GhidraProgramUtilities

    limit = analysis_max_seconds()
    monitor = pyghidra.task_monitor(max(1, int(limit)))
    with pyghidra.transaction(program, "drdoom analysis"):
        GhidraScriptUtil.acquireBundleHostReference()
        try:
            mgr = AutoAnalysisManager.getAnalysisManager(program)
            mgr.initializeOptions()
            _set_analysis_options(program, find_unreferenced, param_id)
            mgr.reAnalyzeAll(None)
            mgr.startAnalysis(monitor, True)
            created = []
            if find_unreferenced:
                created = _fill_gaps(program, monitor, mgr)
                if created:
                    log.info("created %d functions nothing references", len(created))
            _recover_jump_tables(program, monitor, mgr, created)
            if monitor.isCancelled():
                # Raising rolls the transaction back and skips the save: the analysis is not marked done,
                # so a partial result is never cached as complete.
                raise AnalysisTimeout(_timeout_message("Ghidra's auto-analysis", limit))
            GhidraProgramUtilities.markProgramAnalyzed(program)
            pyghidra.program_info(program).setString(_DONE_OPTION, done_tag)
        finally:
            GhidraScriptUtil.releaseBundleHostReference()
    program.save("drdoom analysis", monitor)


@contextlib.contextmanager
def open_analyzed(binary: Path, project_dir: Path | None = None, *, find_unreferenced: bool = True,
                  param_id: bool = True, ghidra_dir: str | Path | None = None):
    """Yield an analyzed Ghidra Program for `binary`, importing and analyzing it only the first time."""
    import pyghidra
    start_ghidra(ghidra_dir)
    binary = Path(binary).resolve()
    sha = sha256_file(binary)
    tag = _settings_tag(find_unreferenced, param_id)
    root = Path(project_dir) if project_dir is not None else default_project_dir()
    pdir = root / f"{sha[:24]}-{tag}"
    done_tag = f"{sha}:{tag}"
    with _jvm_lock, _file_lock(root / f"{pdir.name}.lock"):
        try:
            project = _open_project(pdir)
        except Exception as e:   # a project left corrupt by a killed process: start over
            log.warning("cached Ghidra project %s unusable (%s); re-analyzing", pdir, e)
            shutil.rmtree(pdir, ignore_errors=True)
            project = _open_project(pdir)
        with project:
            files = list(project.getProjectData().getRootFolder().getFiles())
            if not files:
                loader = pyghidra.program_loader().project(project).source(str(binary)).name(binary.name)
                with loader.load() as results:
                    results.save(pyghidra.task_monitor())
                files = list(project.getProjectData().getRootFolder().getFiles())
            with pyghidra.program_context(project, files[0].getPathname()) as program:
                # Not marked done: fresh import, or an earlier run died mid-analysis. Analyze (again).
                if pyghidra.program_info(program).getString(_DONE_OPTION, "") != done_tag:
                    _align_image_base(program, binary)
                    _run_analysis(program, find_unreferenced, param_id, done_tag)
                yield program


def _open_project(pdir: Path):
    import pyghidra
    pdir.mkdir(parents=True, exist_ok=True)
    return pyghidra.open_project(str(pdir), PROJECT_NAME, create=True)


def clear_cache(binary: Path, project_dir: Path | None = None) -> None:
    """Delete every cached project for `binary` (all analysis settings)."""
    root = Path(project_dir) if project_dir is not None else default_project_dir()
    sha = sha256_file(Path(binary))
    for p in root.glob(f"{sha[:24]}-*"):
        shutil.rmtree(p, ignore_errors=True) if p.is_dir() else p.unlink(missing_ok=True)


# ------------------------------------------------------------------------------------- extraction

def _addr(program, value: int):
    return program.getAddressFactory().getDefaultAddressSpace().getAddress(value)


def _ensure_functions(program, entries: Iterable[int]) -> None:
    """Make functions at requested entries Ghidra didn't find (saved, so the cache keeps them)."""
    import pyghidra
    from ghidra.app.cmd.disassemble import DisassembleCommand
    from ghidra.app.cmd.function import CreateFunctionCmd

    fm = program.getFunctionManager()
    missing = [e for e in entries if fm.getFunctionAt(_addr(program, e)) is None]
    if not missing:
        return
    monitor = pyghidra.task_monitor()
    with pyghidra.transaction(program, "drdoom: create requested functions"):
        for e in missing:
            a = _addr(program, e)
            if program.getListing().getInstructionAt(a) is None:
                DisassembleCommand(a, None, True).applyTo(program, monitor)
            CreateFunctionCmd(a).applyTo(program, monitor)
            if fm.getFunctionAt(a) is None:
                log.warning("could not create a function at %#x", e)
    program.save("drdoom: create requested functions", monitor)


def _is_typed(data) -> bool:
    return data is not None and data.isDefined() and not data.getDataType().getName().startswith("undefined")


def _data_type_text(data, target) -> str:
    """'int (4 bytes)' / 'point (12 bytes) +0x4' for typed data; '' when Ghidra has no type for it."""
    if not _is_typed(data):
        return ""
    dt = data.getDataType()
    text = f"{dt.getDisplayName()} ({data.getLength()} bytes)"
    off = _u(target) - _u(data.getAddress())
    return f"{text} +{off:#x}" if off else text


def _access_sizes(ins, target) -> set[int]:
    """Byte widths of the instruction's memory accesses (from its p-code): loads/stores through a pointer,
    and direct accesses to `target` (x86 absolute operands become plain RAM varnodes, not LOAD/STORE)."""
    from ghidra.program.model.pcode import PcodeOp
    sizes = set()
    t = _u(target)
    for op in ins.getPcode():
        code = op.getOpcode()
        if code == PcodeOp.LOAD and op.getOutput() is not None:
            sizes.add(int(op.getOutput().getSize()))
        elif code == PcodeOp.STORE and op.getNumInputs() > 2:
            sizes.add(int(op.getInput(2).getSize()))
        for vn in [op.getOutput(), *op.getInputs()]:
            if vn is not None and vn.getAddress().isMemoryAddress() and not vn.isConstant() \
                    and _u(vn.getAddress()) == t:
                sizes.add(int(vn.getSize()))
    return sizes


def _has_real_name(program, target) -> bool:
    from ghidra.program.model.symbol import SourceType
    sym = program.getSymbolTable().getPrimarySymbol(target)
    return sym is not None and sym.getSource() != SourceType.DEFAULT


def _label(program, target) -> str:
    sym = program.getSymbolTable().getPrimarySymbol(target)
    if sym is not None:
        return sym.getName()
    return f"DAT_{_u(target):08x}"


def _string_at(program, target) -> str | None:
    """A NUL-terminated string at `target`: Ghidra's string data if defined, else printable ASCII bytes."""
    data = program.getListing().getDataAt(target)
    if data is not None and data.hasStringValue():
        v = data.getValue()
        return str(v) if v is not None else None
    if _is_typed(data):
        return None
    mem = program.getMemory()
    out = bytearray()
    try:
        for i in range(256):
            b = mem.getByte(target.add(i)) & 0xFF
            if b == 0:
                break
            if not (32 <= b < 127 or b in (9, 10, 13)):
                return None
            out.append(b)
        else:
            return None
    except Exception:
        return None
    return out.decode() if len(out) >= 4 else None


def _immediate_operands(ins) -> set[int]:
    """The instruction's constant operands and the targets of its non-flow references, as unsigned addresses
    (candidates for a short string's address: decompile_function)."""
    out = set()
    for i in range(ins.getNumOperands()):
        for o in ins.getOpObjects(i) or ():
            if hasattr(o, "getUnsignedValue"):          # ghidra.program.model.scalar.Scalar
                out.add(int(o.getUnsignedValue()))
    for ref in ins.getReferencesFrom():
        to = ref.getToAddress()
        if to.isMemoryAddress() and not to.isExternalAddress() and not ref.getReferenceType().isFlow():
            out.add(_u(to))
    return out


def _short_string_at(program, a: int) -> str | None:
    """A NUL-terminated printable ASCII string of 1 to 255 characters at address a in initialized read-only
    memory that Ghidra has no data type for; else None."""
    try:
        to = program.getAddressFactory().getDefaultAddressSpace().getAddress(a)
    except Exception:
        return None
    block = program.getMemory().getBlock(to)
    if block is None or not block.isInitialized() or block.isWrite() or block.isExecute():
        return None
    if _is_typed(program.getListing().getDataContaining(to)):
        return None
    out = bytearray()
    try:
        for i in range(256):
            b = program.getMemory().getByte(to.add(i)) & 0xFF
            if b == 0:
                break
            if not (32 <= b < 127 or b in (9, 10, 13)):
                return None
            out.append(b)
        else:
            return None
    except Exception:
        return None
    return out.decode() if out else None


def _c_literal(text: str) -> str:
    """text as Ghidra's decompiler writes a string literal: in double quotes, with C escapes."""
    esc = {"\\": "\\\\", '"': '\\"', "\n": "\\n", "\t": "\\t", "\r": "\\r"}
    return '"' + "".join(esc.get(ch, ch) for ch in text) + '"'


def _describe_ref(d: dict) -> str:
    """e.g. 'int (4 bytes), read+write', '4 bytes, read+write' (untyped), 'address' (address taken only)."""
    what = d["typed"] or ("/".join(str(n) for n in sorted(d["sizes"])) + " bytes" if d["sizes"] else "")
    kinds = "+".join(k for k in ("read", "write", "address") if k in d["kinds"])
    return ", ".join(x for x in (what, kinds) if x)


def _function_info(program, ifc, f, timeout: int, monitor) -> DecompiledFunction:
    listing = program.getListing()
    fm = program.getFunctionManager()
    refs = program.getReferenceManager()
    entry = f.getEntryPoint()
    body = f.getBody()

    ranges = [(_u(r.getMinAddress()), _u(r.getMaxAddress()) + 1) for r in body.getAddressRanges()]
    lines = []
    callees: dict[int, str] = {}
    data_refs: dict[int, dict] = {}
    strings: dict[int, str] = {}

    def note_string(target) -> None:
        s = _string_at(program, target)
        if s is not None:
            strings.setdefault(_u(target), s)

    immediates: set[int] = set()       # constant operands that may be addresses (short strings, below)

    for ins in listing.getInstructions(body, True):
        lines.append(f"{_u(ins.getAddress()):08x}: {ins}")
        immediates |= _immediate_operands(ins)
        ft = ins.getFallThrough()
        if ft is not None and not body.contains(ft):
            # The code runs on into the next function (no jump: G19-L1). The prover compares that as a jump
            # there (symex.Executor.falls_out), so the C reaches it as a tail call, by name: a callee.
            run_on = fm.getFunctionAt(ft)
            if run_on is not None and run_on.getEntryPoint() != entry:
                callees[_u(ft)] = run_on.getName()
        for ref in ins.getReferencesFrom():
            to = ref.getToAddress()
            if not to.isMemoryAddress() or to.isExternalAddress():
                continue
            rtype = ref.getReferenceType()
            target_fn = fm.getFunctionAt(to)
            if rtype.isFlow():
                if target_fn is not None and target_fn.getEntryPoint() != entry:
                    callees[_u(to)] = target_fn.getName()
                continue
            if body.contains(to):
                continue
            if target_fn is not None:                       # function pointer taken
                data_refs[_u(to)] = {"label": str(target_fn.getName()), "typed": "function", "named": True,
                                     "sizes": set(), "kinds": {"address"}}
                continue
            data = listing.getDataContaining(to)
            d = data_refs.setdefault(_u(to), {"label": str(_label(program, to)), "typed": _data_type_text(data, to),
                                              "named": _has_real_name(program, to), "sizes": set(),
                                              "kinds": set()})
            if rtype.isRead() or rtype.isWrite():
                d["sizes"] |= _access_sizes(ins, to)
            d["kinds"] |= ({"read"} if rtype.isRead() else set()) | ({"write"} if rtype.isWrite() else set())
            if not (rtype.isRead() or rtype.isWrite()):
                d["kinds"].add("address")
            note_string(to)
            if data is not None and data.isPointer() and _u(data.getAddress()) == _u(to):
                p = data.getValue()
                if p is not None and hasattr(p, "isMemoryAddress") and p.isMemoryAddress():
                    note_string(p)

    callers: dict[int, str] = {}
    for ref in refs.getReferencesTo(entry):
        if not ref.getReferenceType().isFlow():
            continue
        caller = fm.getFunctionContaining(ref.getFromAddress())
        if caller is not None and caller.getEntryPoint() != entry:
            callers[_u(caller.getEntryPoint())] = caller.getName()

    is_thunk = bool(f.isThunk())
    is_external = False
    thunk_target = None
    c_code, error = "", ""
    signature = str(f.getSignature().getPrototypeString())
    if is_thunk:
        tgt = f.getThunkedFunction(True)
        if tgt is not None:
            is_external = bool(tgt.isExternal())
            taddr = 0 if is_external else _u(tgt.getEntryPoint())
            thunk_target = (taddr, str(tgt.getName()))
            if not is_external:
                callees[taddr] = str(tgt.getName())
    else:
        res = ifc.decompileFunction(f, timeout, monitor)
        if res is not None and res.decompileCompleted() and res.getDecompiledFunction() is not None:
            dfn = res.getDecompiledFunction()
            c_code = str(dfn.getC())
            signature = str(dfn.getSignature()).strip().rstrip(";")
        else:
            error = str(res.getErrorMessage()) if res is not None else "decompiler returned nothing"
            error = error.strip() or "decompilation did not complete"

    if c_code:
        # Ghidra's constant propagation tags plain numbers that happen to equal an address in the image
        # (`mov w8, #0x7fff` in a dylib based at 0) as address references. Keep an address-only reference
        # only if the target is named or typed, or the decompiled C actually uses it.
        for a in [a for a, d in data_refs.items() if d["kinds"] == {"address"} and not d["typed"]
                  and not d["named"] and d["label"] not in c_code]:
            del data_refs[a]
            strings.pop(a, None)
        # A string shorter than Ghidra's own string search finds ("%s", "none") is often left undefined: its
        # reference, if any, is untyped and dropped above, and the decompiled C shows it as a literal. List it
        # when the C shows exactly its text, so the C can name it (coverage gap G25). Only which addresses
        # the C may name changes here: the proof still compares the two versions' addresses.
        for a in sorted(immediates - data_refs.keys()):
            text = _short_string_at(program, a)
            if text is not None and _c_literal(text) in c_code:
                to = program.getAddressFactory().getDefaultAddressSpace().getAddress(a)
                data_refs[a] = {"label": str(_label(program, to)), "typed": f"string ({len(text) + 1} bytes)",
                                "named": False, "sizes": set(), "kinds": {"address"}}
                strings[a] = text

    return DecompiledFunction(
        name=str(f.getName()),
        entry=_u(entry),
        body=ranges,
        c_code=c_code,
        signature=signature,
        disassembly="\n".join(lines),
        callees=sorted(callees.items()),
        callers=sorted(callers.items()),
        data_refs=[(a, d["label"], _describe_ref(d)) for a, d in sorted(data_refs.items())],
        strings=sorted(strings.items()),
        is_thunk=is_thunk,
        is_external=is_external,
        decompile_error=error,
        thunk_target=thunk_target,
    )


def _decompiler(program):
    from ghidra.app.decompiler import DecompileOptions, DecompInterface
    ifc = DecompInterface()
    opts = DecompileOptions()
    opts.grabFromProgram(program)
    ifc.setOptions(opts)
    ifc.toggleCCode(True)
    ifc.toggleSyntaxTree(True)
    ifc.setSimplificationStyle("decompile")
    if not ifc.openProgram(program):
        raise RuntimeError(f"Ghidra decompiler failed to start: {ifc.getLastMessage()}")
    return ifc


def analyze(binary: Path, ghidra_dir: Path | None = None, project_dir: Path | None = None,
            only: Iterable[int] | None = None, timeout_per_function: int = 60, *,
            include_thunks: bool = True, find_unreferenced: bool = True,
            param_id: bool = True, max_seconds: float | None = None) -> dict[int, DecompiledFunction]:
    """Analyze `binary` with Ghidra (cached per SHA-256) and decompile its functions, keyed by entry address.

    Addresses are Ghidra's, which for the ELF and Mach-O images drdoom builds are the link-time virtual
    addresses (the same ones `binfmt.load()` reports). External (imported) functions have no address in
    the image and are never returned; import stubs and other thunks are returned flagged (`is_thunk`,
    `is_external`) unless `include_thunks=False`, and are not decompiled.

    only: decompile just these entries (functions are created at any Ghidra missed).
    find_unreferenced: also make functions from executable bytes nothing reaches (needed for stripped
        binaries without an entry point; part of the cache key).
    param_id: run Ghidra's Decompiler Parameter ID so callers see callee prototypes (part of the cache key).
    max_seconds: wall-clock limit for decompiling all the functions (default `analysis_max_seconds()`);
        past it, AnalysisTimeout. Auto-analysis has its own limit of the same default.
    """
    import pyghidra

    wanted = None if only is None else sorted({int(a) & _MASK64 for a in only})
    out: dict[int, DecompiledFunction] = {}
    with open_analyzed(Path(binary), project_dir, find_unreferenced=find_unreferenced, param_id=param_id,
                       ghidra_dir=ghidra_dir) as program:
        if wanted:
            _ensure_functions(program, wanted)
        fm = program.getFunctionManager()
        if wanted is None:
            funcs = list(fm.getFunctions(True))
        else:
            funcs = [f for f in (fm.getFunctionAt(_addr(program, a)) for a in wanted) if f is not None]
        ifc = _decompiler(program)
        monitor = pyghidra.task_monitor()
        limit = analysis_max_seconds() if max_seconds is None else max_seconds
        deadline = time.monotonic() + limit
        try:
            for i, f in enumerate(funcs):
                if f.isExternal() or (f.isThunk() and not include_thunks):
                    continue
                if time.monotonic() >= deadline:
                    raise AnalysisTimeout(_timeout_message(
                        f"Decompiling {Path(binary).name} ({i} of {len(funcs)} functions done)", limit))
                info = _function_info(program, ifc, f, timeout_per_function, monitor)
                out[info.entry] = info
        finally:
            ifc.dispose()
    return out


# ------------------------------------------------------------------------------------- call graph

def call_graph_order(funcs: dict[int, DecompiledFunction]) -> list[int]:
    """Entries bottom-up: every function after the functions it calls (within `funcs`).

    Recursion (call-graph cycles) is broken deterministically: each strongly connected component is
    emitted as a block, in ascending address order, after everything it calls outside the cycle.
    Deterministic for a given input (Tarjan's algorithm over sorted nodes and edges, iterative).
    """
    edges = {e: sorted({c for c, _ in f.callees if c in funcs and c != e}) for e, f in funcs.items()}
    index: dict[int, int] = {}
    low: dict[int, int] = {}
    on_stack: set[int] = set()
    stack: list[int] = []
    order: list[int] = []
    counter = 0

    for root in sorted(funcs):
        if root in index:
            continue
        work: list[tuple[int, int]] = [(root, 0)]
        index[root] = low[root] = counter
        counter += 1
        stack.append(root)
        on_stack.add(root)
        while work:
            v, i = work[-1]
            succ = edges[v]
            if i < len(succ):
                work[-1] = (v, i + 1)
                w = succ[i]
                if w not in index:
                    index[w] = low[w] = counter
                    counter += 1
                    stack.append(w)
                    on_stack.add(w)
                    work.append((w, 0))
                elif w in on_stack:
                    low[v] = min(low[v], index[w])
                continue
            work.pop()
            if work:
                parent = work[-1][0]
                low[parent] = min(low[parent], low[v])
            if low[v] == index[v]:
                comp = []
                while True:
                    w = stack.pop()
                    on_stack.discard(w)
                    comp.append(w)
                    if w == v:
                        break
                order.extend(sorted(comp))
    return order
