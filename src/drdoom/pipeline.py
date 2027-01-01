"""The `drdoom prove` pipeline: decompile, recover C with Claude, recompile, prove, repair.

For each function, callees first (so callers see their callees' recovered names and prototypes):

  1. Ghidra output -> `ScribeRequest` -> `Scribe.recover`.
  2. Local lint (`scribe.check`, plus a parseable prototype); problems -> repair.
  3. Recompile pinned to the original's addresses; a build error -> repair with the compiler log.
  4. `equiv.check` against the original bytes.
       COUNTEREXAMPLE: replay it concretely, send the replayed difference back -> repair.
       The function's signature and its calls' come from clang's IR of the C (abi_facts), and the prototype
       field must agree with the definition. Values the prover can't compare yet (floats, structs through a
       hidden pointer or on the stack, ...) make it UNSUPPORTED.
       Policy U3: the whole return register (and every register argument of a call) is compared first; a
       difference only in bits the declared types call junk is proven again at those widths, and the verdict
       becomes PROVEN_ASSUMING / BOUNDED_ASSUMING with a label ("PROVEN (assumes return type int)").
       PROVEN: fuzz both versions; any difference is a prover bug, reported as PROVER_BUG (never PROVEN).
       BOUNDED (loops, proven up to the loop bound): fuzz too; a difference is past the bound -> repair.
       BOUNDED: a difference inside the loop bound is a prover bug, reported as PROVER_BUG.
       UNKNOWN / UNSUPPORTED / LOOP: differential fuzzing -> TESTED with at least verify.MIN_CONCLUSIVE
       conclusive runs, else UNKNOWN (a difference -> repair).
  At most `Options.max_repairs` repair rounds per function.

Verdicts: PROVEN, PROVEN_ASSUMING, BOUNDED, BOUNDED_ASSUMING, TESTED, UNKNOWN (no proof and fuzzing
inconclusive), COUNTEREXAMPLE (gave up with a known difference), FAILED (never built, or an API/schema error),
REFUSED (Claude declined), PROVER_BUG.

Outputs in `out_dir` (an `outdir.OutDir`: no writes through symlinks, atomic replace): `<name>.c` per
accepted function (PROVEN, BOUNDED, their _ASSUMING forms, TESTED), `attempts/<name>.c` for the rest (UNKNOWN
included: nothing about it was checked), a `<name>.smt2` certificate per proven function (with `; ASSUMES` lines
for a labelled one), and `report.json` (with the compiler and flags the proofs are about: `build_record`).
"""

from __future__ import annotations

import bisect
import dataclasses
import json
import os
import re
import tempfile
import time
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Any, Callable, Protocol, Sequence

from drdoom import checkbudget, abi_facts, binfmt, build, contract, cproto, decode_check, equiv, noreturn, outdir, placement, replay, retuse, stackreads, symex, verify
from drdoom import decompile as _decompile
from drdoom import gaps as _gaps
from drdoom import scribe as _scribe
from drdoom.decompile import DecompiledFunction
from drdoom.outdir import OutDir, OutputError
from drdoom.persona import Events, Output
from drdoom.scribe import (Callee, CallUsage, DataRef, ScribeError, ScribeRefusal, ScribeRequest,
                           ScribeResult, StringRef)
from drdoom.symex import Signature, float_refused

PROVEN, BOUNDED, TESTED, UNKNOWN, COUNTEREXAMPLE, FAILED, REFUSED, PROVER_BUG = (
    "PROVEN", "BOUNDED", "TESTED", "UNKNOWN", "COUNTEREXAMPLE", "FAILED", "REFUSED", "PROVER_BUG")
# Proven only at the declared width of the return value or of callee arguments (policy U3): the verdict
# carries a label naming the type it relies on (FunctionReport.label, .assumes). Never plain PROVEN.
PROVEN_ASSUMING, BOUNDED_ASSUMING = contract.PROVEN_ASSUMING, contract.BOUNDED_ASSUMING
# An attempt drdoom's checks refused, or clang/lld refused (report.json, attempts/): not FAILED, which is drdoom's.
REJECTED, BUILD_ERROR = "REJECTED", "BUILD_ERROR"
VERDICTS = (PROVEN, PROVEN_ASSUMING, BOUNDED, BOUNDED_ASSUMING, TESTED, UNKNOWN, COUNTEREXAMPLE, FAILED,
            REFUSED, PROVER_BUG, REJECTED, BUILD_ERROR)
MAX_C_SOURCE = 256 << 10        # characters of C for one function's translation unit
# <name>.c; anything else goes to attempts/. UNKNOWN (no proof, too few conclusive test runs) is not accepted: nothing about
# it was checked, so it must not sit next to the proven files.
ACCEPTED = (PROVEN, PROVEN_ASSUMING, BOUNDED, BOUNDED_ASSUMING, TESTED)
CERTIFIED = (PROVEN, PROVEN_ASSUMING, BOUNDED, BOUNDED_ASSUMING)                  # come with a certificate
ATTEMPTS = "attempts"


class PipelineError(Exception):
    """The run cannot start (unreadable binary, unknown function name, ...)."""


class ScribeLike(Protocol):
    model: str
    calls: list[CallUsage]

    def recover(self, request: ScribeRequest) -> ScribeResult: ...

    def repair(self, request: ScribeRequest, previous: ScribeResult, feedback: str) -> ScribeResult: ...


@dataclass
class Options:
    max_repairs: int = 3
    # Wall-clock backstop per solver call (None: equiv.BACKSTOP_MS, far off). Verdicts come from work budgets
    # (equiv.MAIN_RLIMIT and friends), so they do not depend on machine load unless this fires.
    timeout_ms: int | None = None
    fuzz_proven: int = 200            # random runs cross-checking a PROVEN verdict
    fuzz_tested: int = 500            # random runs of differential testing when there is no proof
    loop_bound: int = equiv.DEFAULT_LOOP_BOUND   # K for BOUNDED proofs of loops (0: loop-free only)
    max_functions: int = 200          # a CLI run refuses more (each can take 4 API calls); 0 = no limit
    # G17: CPU seconds for one check (prove and random testing together; checkbudget). None: no limit. The default
    # comes from $DRDOOM_CHECK_BUDGET, else checkbudget.DEFAULT_S.
    check_budget_s: float | None = field(default_factory=checkbudget.budget_from_env)


@dataclass
class Round:
    """One scribe answer and what drdoom made of it."""
    round: int                        # 0 = first attempt, 1.. = repairs
    stage: str                        # lint | build | prove | fuzz
    outcome: str                      # e.g. "COUNTEREXAMPLE", "build error", "PROVEN"
    detail: str = ""


@dataclass
class FunctionReport:
    entry: int
    orig_name: str
    name: str = ""
    prototype: str = ""
    signature: dict | None = None     # declared widths, from clang's IR of the C (abi_facts), not the prototype text
    verdict: str = FAILED
    # PROVEN_ASSUMING / BOUNDED_ASSUMING: e.g. "PROVEN (assumes return type int)"; TESTED / UNKNOWN from random
    # testing that left out values that differed: the verdict as shown, with what it assumes (verdict_text).
    label: str = ""
    assumes: list[str] = field(default_factory=list)   # the declared types (or, TESTED: the leniencies) relied on
    detail: str = ""
    attempts: int = 0                 # scribe answers received (1 + repairs)
    repairs: int = 0
    model: str = ""
    cost_usd: float = 0.0
    tokens: dict[str, int] = field(default_factory=dict)
    prover: dict | None = None        # the last equiv.check: verdict, reason, paths, seconds
    counterexample: dict | None = None
    fuzz: dict | None = None
    c_file: str | None = None
    certificate: str | None = None
    # PROVEN via the normaliser: {".original.smt2": ..., ".lemmas.smt2": ...} (text, then file paths); proven
    # one path pair at a time: also ".pairs.smt2"
    certificate_extra: dict[str, str] = field(default_factory=dict)
    notes: str = ""
    abi: dict | None = None           # ABI facts of the C: the function and every call, indirect ones too
    rounds: list[Round] = field(default_factory=list)
    budget: dict | None = None        # G17: the last check's time budget (checkbudget.Clock.summary)

    def to_dict(self) -> dict[str, Any]:
        d = asdict(self)
        d["entry"] = f"{self.entry:#x}"
        return d


CERT_SUFFIXES = (".smt2", ".original.smt2", ".lemmas.smt2", ".pairs.smt2", ".link.smt2", ".assumptions.smt2",
                 ".feasible.smt2", ".recursion.smt2", ".feasible.pruned.smt2", ".feasible.link.smt2")
# A placed certificate's build files (assumption A16): the compiled C and the placement link its "; A16" lines come
# from, copied next to it so that a re-checker can recompute those lines (recheck/recheck.py --object, or found by
# name). In certificate_extra they are paths: the build folder's until write_certificate copies them.
BUILD_SUFFIXES = (".o", ".own.elf")


def build_files(pair: verify.Pair) -> dict[str, str]:
    """{".o": path, ".own.elf": path} of the recompiled C's object and placement link in its build folder (both
    named after the function, build.recompile / build._own_layout), those that exist."""
    work = pair.rec.path.parent
    return {s: str(work / f"{pair.name}{s}") for s in BUILD_SUFFIXES if (work / f"{pair.name}{s}").is_file()}


def certificate_extra(res: equiv.Result, header: list[str] = ()) -> dict[str, str]:
    """The certificate's companions. `header`: the proof's `; ASSUMES` lines, for the ones that state the
    same claim as the main certificate (the original's run, the per-pair split)."""
    out = {}
    if res.original_smt2:
        out[".original.smt2"] = _with_header(res.original_smt2, list(header))
    if res.lemmas_smt2:
        out[".lemmas.smt2"] = res.lemmas_smt2
    if res.recursion_smt2:            # the recursive-call rule's side conditions (equiv.py, A15)
        out[".recursion.smt2"] = res.recursion_smt2
    if res.pairs_smt2:                # proven one path pair at a time (equiv.check_pairs re-checks it)
        out[".pairs.smt2"] = _with_header(res.pairs_smt2, list(header))
    for suffix in (".link.smt2", ".assumptions.smt2", ".feasible.smt2",      # format 2 (equiv.certificate_files)
                   ".feasible.pruned.smt2", ".feasible.link.smt2"):
        text = equiv.certificate_files(res).get(suffix)
        if text:
            out[suffix] = text
    return out


def build_record(arch=None, abi: str = "") -> dict[str, Any]:
    """What a proof is about besides the C: drdoom's version, the clang that compiled it (its version line) and
    the exact front-end flags, the loop bound, and the compiler sandbox. Goes into report.json and the
    certificates (docs/how-it-works.md: "The compiler flags are recorded, because the proof is about this exact
    build")."""
    from drdoom import __version__, sandbox
    rec: dict[str, Any] = {"drdoom_version": __version__, "clang": _clang_version()}
    if arch is not None:
        try:
            rec["cflags"] = build.frontend_flags(arch, abi)[1:]
        except ValueError:
            pass
    rec["sandbox"] = sandbox.describe()
    return rec


_CLANG_VERSION: dict[str, str] = {}


def _clang_version() -> str:
    import subprocess
    cc = build.clang()
    if cc not in _CLANG_VERSION:
        try:   # `--version` reads no input: no sandbox needed
            p = subprocess.run([cc, "--version"], capture_output=True, text=True, timeout=20,
                               stdin=subprocess.DEVNULL, check=False)
            line = p.stdout.splitlines()[0].strip() if p.returncode == 0 and p.stdout else ""
        except (OSError, subprocess.SubprocessError):
            line = ""
        _CLANG_VERSION[cc] = build._printable(line)[:200] or f"{cc} (version unknown)"
    return _CLANG_VERSION[cc]


def _with_build_lines(smt2: str, record: dict[str, Any] | None, c_source: str | None = None) -> str:
    """The certificate with `; recompiled with: ...` and `; drdoom <version>` after its comment header, and
    with c_source, the recovered C's sha256 (recheck/recheck.py checks it against <name>.c)."""
    if not smt2 or (not record and c_source is None):
        return smt2
    lines = smt2.split("\n")
    i = next((k for k, ln in enumerate(lines) if not ln.startswith(";")), len(lines))
    add = [] if c_source is None else [equiv.source_sha256_line(c_source)]
    if record:
        flags = " ".join(record.get("cflags") or [])
        add += [f"; recompiled with: {record.get('clang', '?')}" + (f", flags: {flags}" if flags else ""),
                f"; drdoom {record.get('drdoom_version', '?')}, compiler sandbox: {record.get('sandbox', '?')}"]
    return "\n".join(lines[:i] + add + lines[i:])


def write_certificate(rep: FunctionReport, out: OutDir, stem: str, record: dict[str, Any] | None = None,
                      c_source: str | None = None) -> Path:
    """Write rep's certificate to <stem>.smt2 in `out` and its companions next to it; keep the paths in rep.
    `record` (`build_record`): the build the proof is about, written into each file's header; `c_source`: the
    recovered C saved as <stem>.c, whose sha256 goes into the header."""
    cert = out.write_text(f"{stem}.smt2", _with_build_lines(rep.certificate, record, c_source))
    rep.certificate = str(cert)
    for suffix in CERT_SUFFIXES[1:]:
        text = rep.certificate_extra.get(suffix)
        if text is None:
            out.unlink(stem + suffix)
        else:
            rep.certificate_extra[suffix] = str(out.write_text(stem + suffix, _with_build_lines(text, record,
                                                                                                c_source)))
    for suffix in BUILD_SUFFIXES:           # copied as they are: the header's sha256 lines are theirs
        src = rep.certificate_extra.get(suffix)
        if src is None or not Path(src).is_file():
            rep.certificate_extra.pop(suffix, None)
            out.unlink(stem + suffix)
        else:
            rep.certificate_extra[suffix] = str(out.write_bytes(stem + suffix, Path(src).read_bytes()))
    return cert


def verdict_text(rep: FunctionReport) -> str:
    """The verdict as people are shown it, with what it depends on: "PROVEN", "BOUNDED (K=8)",
    "PROVEN (assumes return type int)", "BOUNDED (K=8, assumes ...)", "TESTED (no proof; 130/500 random runs
    completed and agree)", "UNKNOWN (not checked)", "UNKNOWN (too few test runs: 10/500 completed, 50 needed)"."""
    v, k = rep.verdict, (rep.prover or {}).get("bound")
    assumes = "; ".join(rep.assumes)
    if v in (BOUNDED, BOUNDED_ASSUMING):
        inner = ", ".join(p for p in (f"K={k}" if k is not None else "",
                                      f"assumes {assumes}" if assumes else "") if p)
        return f"BOUNDED ({inner})" if inner else BOUNDED
    if v == PROVEN_ASSUMING:
        return f"PROVEN (assumes {assumes})" if assumes else (rep.label or v)
    # TESTED / UNKNOWN from random testing: what the comparison left out that differed (FuzzReport.assumes).
    tail = f"; assumes {assumes}" if assumes else ""
    if v == TESTED:
        fz = rep.fuzz or {}
        if isinstance(fz.get("runs"), int) and isinstance(fz.get("conclusive"), int):
            return f"TESTED (no proof; {fz['conclusive']}/{fz['runs']} random runs completed and agree{tail})"
        return f"TESTED (no proof{tail})"
    if v == UNKNOWN:
        fz = rep.fuzz or {}
        if fz.get("system") or (isinstance(fz.get("machine"), int) and fz["machine"] > 0):
            return f"UNKNOWN (uses machine state random testing can't test{tail})"
        if fz.get("float_blind"):
            return f"UNKNOWN (floating-point values not compared{tail})"
        if isinstance(fz.get("refused"), int) and fz["refused"] > 0:
            return (f"UNKNOWN (random testing reached code the prover refused to take for a C function: "
                    f"{fz['refused']}/{fz.get('runs')} runs{tail})")
        c, r = fz.get("conclusive"), fz.get("runs")
        if isinstance(c, int) and isinstance(r, int) and c > 0:
            need = fz.get("min_conclusive") if isinstance(fz.get("min_conclusive"), int) else verify.MIN_CONCLUSIVE
            return f"UNKNOWN (too few test runs: {c}/{r} completed, {need} needed{tail})"
        return f"UNKNOWN (not checked{tail})"
    return v


_ASSUMED = "and only if what its label assumes holds (declared types, or the calling convention at calls)"
_HEADER_MEANING = {
    PROVEN: "equal to the machine code on every input, under drdoom's stated assumptions",
    PROVEN_ASSUMING: "equal to the machine code on every input, " + _ASSUMED,
    TESTED: "no proof; random testing found no difference",
    UNKNOWN: "not checked: no proof, and too few random test runs completed to call it tested",
    PROVER_BUG: "a drdoom bug: the prover said PROVEN but testing found a difference; nothing is proven",
    COUNTEREXAMPLE: "an attempt, not a result: it differs from the machine code",
}


def c_header(verdict: str, name: str, orig_name: str, entry: int, rep: FunctionReport | None = None,
             stem: str | None = None) -> str:
    """The first line of a saved .c file: the verdict with its loop bound or assumption and what it means.
    Names come from the agent and the binary: nothing in them may end the comment early or break the line."""
    def safe(s: str, n: int = 200) -> str:
        return build._printable(s).replace("\n", " ").replace("*/", "* /")[:n]
    shown = verdict_text(rep) if rep is not None else verdict
    if verdict in (BOUNDED, BOUNDED_ASSUMING):
        k = (rep.prover or {}).get("bound") if rep is not None else None
        meaning = (contract.bounded_text(k) if isinstance(k, int) else
                   "proven only for inputs whose loops stay within the loop bound")
        if verdict == BOUNDED_ASSUMING:
            meaning += ", " + _ASSUMED
    else:
        meaning = _HEADER_MEANING.get(verdict, "an attempt, not a result: it did not pass drdoom's checks")
    if stem and verdict in CERTIFIED:
        meaning += f"; certificate {stem}.smt2"
    return (f"/* drdoom: {safe(shown, 300)}: {meaning}. {safe(name)} recovered from {safe(orig_name)} "
            f"@ {entry:#x}. */\n")


@dataclass
class RunReport:
    binary: str
    arch: str
    model: str
    effort: str | None
    out_dir: str
    functions: list[FunctionReport] = field(default_factory=list)
    seconds: float = 0.0

    @property
    def counts(self) -> dict[str, int]:
        c = {v: 0 for v in VERDICTS}
        for f in self.functions:
            c[f.verdict] = c.get(f.verdict, 0) + 1
        return {k: v for k, v in c.items() if v}

    @property
    def cost_usd(self) -> float:
        return sum(f.cost_usd for f in self.functions)

    @property
    def tokens(self) -> dict[str, int]:
        t: dict[str, int] = {}
        for f in self.functions:
            for k, v in f.tokens.items():
                t[k] = t.get(k, 0) + v
        return t

    build: dict[str, Any] = field(default_factory=dict)   # build_record(): compiler, flags, sandbox, loop bound
    # Runs of code-section bytes outside every function Ghidra found (not padding): no result covers them.
    unlisted_code: list[_gaps.Gap] = field(default_factory=list)

    def to_dict(self) -> dict[str, Any]:
        return {"binary": self.binary, "arch": self.arch, "model": self.model, "effort": self.effort,
                "out_dir": self.out_dir, "seconds": round(self.seconds, 2), "counts": self.counts,
                "cost_usd": self.cost_usd, "tokens": self.tokens, **self.build,
                "unlisted_code": [{"start": f"{g.start:#x}", "end": f"{g.end:#x}", "size": g.size}
                                  for g in self.unlisted_code],
                "functions": [f.to_dict() for f in self.functions]}


# --------------------------------------------------------------------------------------- helpers

def _tokens(calls: Sequence[CallUsage]) -> dict[str, int]:
    return {"input": sum(c.input_tokens for c in calls), "output": sum(c.output_tokens for c in calls),
            "cache_read": sum(c.cache_read_input_tokens for c in calls),
            "cache_write": sum(c.cache_creation_input_tokens for c in calls)}


def function_code(image: binfmt.Image, f: DecompiledFunction) -> bytes:
    """The original function's bytes: from its entry to the end of its Ghidra body."""
    end = max((hi for lo, hi in f.body if hi > f.entry), default=f.entry)
    if end <= f.entry:
        raise PipelineError(f"{_scribe.shown_name(f.name, f.entry)}: empty function body")
    return image.read(f.entry, end - f.entry)


def select(funcs: dict[int, DecompiledFunction], image: binfmt.Image,
           names: Sequence[str]) -> list[int]:
    """Entries of the functions to prove. `names` match Ghidra's name, a symbol in the binary, or a
    hex address; empty = every function that isn't a thunk or import stub."""
    candidates = {e: f for e, f in funcs.items() if not f.is_thunk and not f.is_external and f.body}
    if not names:
        return sorted(candidates)
    out = []
    for n in names:
        hits = [e for e, f in candidates.items()
                if n == f.name or (image.function_at(e) is not None and image.function_at(e).name == n)]
        if not hits and re.fullmatch(r"(0x)?[0-9a-fA-F]+", n):
            a = int(n, 16)
            hits = [a] if a in candidates else []
        if not hits:
            # Shown to the agent outside the binary-data markers: plain names only (scribe.shown_name).
            some = ", ".join(sorted(_scribe.shown_name(f.name, e) for e, f in candidates.items())[:12])
            raise PipelineError(f"no function named {n!r} (functions include: {some})")
        out.extend(h for h in hits if h not in out)
    return out


def _c_ident(name: str) -> str:
    s = re.sub(r"\W", "_", name)
    return s if s and not s[0].isdigit() else f"f_{s}"


def callee_info(addr: int, funcs: dict[int, DecompiledFunction],
                recovered: dict[int, tuple[str, str]], fallback_name: str) -> Callee:
    """A callee as the scribe sees it: its recovered name and prototype, else Ghidra's (as C)."""
    if addr in recovered:
        name, proto = recovered[addr]
        return Callee(addr, name, proto, recovered=True)
    f = funcs.get(addr)
    name = _c_ident(f.thunk_target[1] if f is not None and f.is_external and f.thunk_target else
                    (f.name if f is not None else fallback_name))
    proto = cproto.ghidra_to_c(f.signature) if f is not None and f.signature else f"uint64_t {name}()"
    try:
        proto = cproto.rename(proto, name)
    except cproto.PrototypeError:
        proto = f"uint64_t {name}()"
    return Callee(addr, name, proto, recovered=False)


# An x86 memory operand with a constant base and an index register, as Ghidra writes it: [0x200920 + R8*0x8] (also
# with the index first, or a segment prefix). A base register too ([RDI + RAX*0x8 + 0x10]) is no table base.
_INDEXED = re.compile(r"\[(?:[a-z]s:)?\s*(?:(0x[0-9a-f]+)\s*\+\s*([a-z0-9]+)\*(0x[0-9a-f]+|\d+)|"
                      r"([a-z0-9]+)\*(0x[0-9a-f]+|\d+)\s*\+\s*(0x[0-9a-f]+))\s*\]", re.I)


def indexed_table_bases(disassembly: str, image: binfmt.Image | None) -> dict[int, int]:
    """{base address: element size} of each table the code indexes with a constant base and an index register
    ([base + index*scale]) where the base lies in a data segment of the image (mapped, not executable). Ghidra
    makes no reference for such an operand, so the base went missing from <data_refs> (zlib's crc32_combine_gen
    indexes 0x200920 + idx*8 but only 0x200938.. were listed), and a global the C declares there was refused."""
    if image is None or getattr(image.arch, "name", "") != "x86_64":
        return {}
    data = [(s.addr, s.addr + len(s.data)) for s in getattr(image, "segments", ()) if s.data and not s.executable]
    out: dict[int, int] = {}
    for m in _INDEXED.finditer(disassembly):
        base, scale = (m.group(1), m.group(3)) if m.group(1) else (m.group(6), m.group(5))
        a, n = int(base, 16), int(scale, 0)
        if any(lo <= a < hi for lo, hi in data):
            out[a] = max(out.get(a, 0), n)
    return out


def build_request(arch: str, f: DecompiledFunction, callees: Sequence[Callee],
                  image: binfmt.Image | None = None) -> ScribeRequest:
    """image: the binary, to list the bases of tables the code indexes (indexed_table_bases)."""
    decompiled = f.c_code
    if not decompiled.strip():
        decompiled = (f"/* Ghidra could not decompile this function: {f.decompile_error or 'no output'}. "
                      f"Use the disassembly. */\n{f.signature};")
    refs = [DataRef(a, label, hint) for a, label, hint in f.data_refs]
    have = {d.address for d in refs}
    refs += [DataRef(a, f"DAT_{a:08x}", f"table base, indexed in {n}-byte elements")
             for a, n in indexed_table_bases(f.disassembly, image).items() if a not in have]
    return ScribeRequest(
        arch=arch, entry=f.entry, decompiled=decompiled, disassembly=f.disassembly, callees=tuple(callees),
        data_refs=tuple(sorted(refs, key=lambda d: d.address)),
        strings=tuple(StringRef(a, s) for a, s in f.strings), original_name=f.name)


def lint(request: ScribeRequest, result: ScribeResult) -> list[str]:
    if len(result.c_source) > MAX_C_SOURCE:
        return [f"c_source is {len(result.c_source):,} characters; the limit is {MAX_C_SOURCE:,} for one "
                "function's translation unit. Send only the function, its types and extern declarations."]
    problems = list(_scribe.check(request, result))
    try:
        build._clean_source(result.c_source)       # text rules (pragma, ##, controls): drdoom's checks, not clang's
    except build.BuildError as e:
        problems.append(e.msg)
    try:
        if cproto.prototype_name(result.prototype) != result.name:
            problems.append(f"prototype {result.prototype!r} does not declare {result.name!r}")
    except cproto.PrototypeError as e:
        problems.append(f"prototype could not be parsed: {e}")
    names = [c.name for c in request.callees]
    if result.name in names:
        problems.append(f"the function's name {result.name!r} is already used by a callee; pick another")
    return problems


def _hexs(v: int, nbytes: int) -> str:
    mask = (1 << (8 * nbytes)) - 1
    v &= mask
    signed = v - (1 << (8 * nbytes)) if v >> (8 * nbytes - 1) else v
    return f"{v:#x} ({signed})" if signed != v else f"{v:#x} ({v})"


def describe_inputs(arch, sig: Signature, regs: dict[str, int], mem: Callable[[int], int],
                    call_results: Sequence[int], explicit_mem: dict[int, int] | None = None) -> list[str]:
    lines = ["inputs (argument registers at the widths of your prototype):"]
    widths = sig.arg_bytes if sig.arg_bytes else [8] * len(arch.arg_regs)
    for i, (r, n) in enumerate(zip(arch.arg_regs, widths)):
        lines.append(f"  arg {i} ({r}, {n} bytes) = {_hexs(regs.get(r, 0), n)}")
        if n == 8:                                  # might be a pointer: show what it points at
            p = regs.get(r, 0)
            lines.append(f"    bytes at {p:#x}: " + " ".join(f"{mem(p + k) & 0xFF:02x}" for k in range(16)))
    if explicit_mem:
        items = sorted(explicit_mem.items())[:32]
        lines.append("memory bytes the counterexample depends on (address: value):")
        lines.append("  " + ", ".join(f"{a:#x}: {v:#04x}" for a, v in items)
                     + (" ..." if len(explicit_mem) > 32 else ""))
    used = [c for c in call_results if c]
    if used:
        lines.append("values returned by callees, in call order: " + ", ".join(f"{c:#x}" for c in call_results))
    return lines


def counterexample_feedback(pair: verify.Pair, res: equiv.Result, rr: verify.ReplayReport) -> str:
    cx = res.counterexample
    # Read-only data bytes are facts the solver had to keep; list only the bytes it chose.
    facts = [(a, a + len(d)) for im in (pair.original, pair.rec.image) for a, d in im.rodata]
    explicit = {a: v for a, v in cx.mem.items() if not any(lo <= a < hi for lo, hi in facts)}

    def mem(a: int) -> int:
        return cx.mem.get(a, cx.mem_default)

    calls = [cx.call_results.get(k, 0) for k in range(max(cx.call_results, default=-1) + 1)]
    lines = ["COUNTEREXAMPLE: the prover found inputs on which the original machine code and your "
             "compiled C behave differently.",
             f"differs in: {res.reason or 'unspecified'}"]
    lines += describe_inputs(pair.arch, pair.sig, cx.regs, mem, calls, explicit)
    if rr.diffs:
        lines.append("concrete replay of these inputs (original = the binary, recovered = your C):")
        lines += [f"  {d}" for d in rr.diffs]
    elif not rr.conclusive:
        lines.append(f"(the emulator couldn't run these inputs ({rr.reason or 'no reason given'}); trust the "
                     "prover's list above)")
    else:
        lines.append("(these inputs ran and both versions agreed: the difference is in something the emulator "
                     "doesn't model; trust the prover's list above)")
    return "\n".join(lines)


def fuzz_feedback(pair: verify.Pair, fz: verify.FuzzReport, prover: equiv.Result) -> str:
    sc = fz.scenario
    if prover.verdict == equiv.BOUNDED:
        why = (f"the proof covers only inputs on which no instruction of the original runs more than "
               f"{prover.bound + 1} times")
        if fz.max_visits is not None:
            why += (f", and these inputs go past the bound (an instruction ran {fz.max_visits[0]} times in the "
                    f"original, {fz.max_visits[1]} in your C)")
        else:
            why += ", and these inputs count as past the bound (drdoom could not count their iterations)"
    else:
        why = f"the prover gave no proof: {prover.verdict}" + (f", {prover.reason}" if prover.reason else "")
    lines = [f"COUNTEREXAMPLE from random testing ({why}): on these inputs the original machine "
             "code and your compiled C behave differently."]
    if sc is not None:
        lines += describe_inputs(pair.arch, pair.sig, sc.regs, sc.mem, sc.call_results if pair.callees else [])
    lines.append("concrete difference (original = the binary, recovered = your C):")
    lines += [f"  {d}" for d in fz.failure]
    return "\n".join(lines)


def _prover_dict(res: equiv.Result) -> dict:
    d = {"verdict": res.verdict, "reason": res.reason, "paths": list(res.paths),
         "seconds": round(res.seconds, 3)}
    if res.bound is not None:
        d["bound"] = res.bound
    if res.budget_note:
        d["budget"] = res.budget_note
    return d


# ------------------------------------------------------------------------- checking one candidate

@dataclass
class CheckContext:
    """What checking a candidate needs to know about the binary (shared by `Pipeline` and the MCP server)."""
    image: binfmt.Image
    base: int                         # build.recompile_base(image)
    work: Path                        # scratch directory for recompiles
    options: Options
    # entry -> how many bytes of its return value callers read (retuse); None skips the void check
    return_use: Callable[[int], retuse.ReturnUse] | None = None
    abi: str = ""                     # contract.abi_of(image); "" = work it out from the image
    # The session's function list (listed_functions): tail-call targets with no symbol that are its entries count
    # as function entries (verify.Pair's listed, assumption A17)
    listed: dict[int, tuple[str, tuple]] = field(default_factory=dict)

    def __post_init__(self) -> None:
        self.abi = self.abi or contract.abi_of(self.image)


def listed_functions(funcs: dict) -> dict[int, tuple[str, tuple]]:
    """entry -> (Ghidra's name, body ranges) for each function of Ghidra's list that is code in the binary (not an
    import's stub): verify.Pair's `listed`."""
    return {e: (getattr(f, "name", "") or f"FUN_{e:x}", tuple(tuple(r) for r in (getattr(f, "body", ()) or ())))
            for e, f in funcs.items() if not getattr(f, "is_external", False)}


@dataclass
class ReturnLabelCheck:
    """What the original binary's code says about a proof that holds only in the low `width` bytes of the
    return register (review M3)."""
    width: int
    seen: retuse.DemandedBits         # demand from code in the binary only (no unseen callers anywhere)
    full: retuse.DemandedBits         # demand when every function may also have callers outside the binary
    chain: list[tuple[int, str]]      # (entry, name): functions whose unseen callers get the extra bytes, because
                                      # their own result is (computed from) this one's; [] if no such label
                                      # would be enough
    # Functions in `chain` whose prototype (Ghidra's) returns more than `width` bytes: then the label would
    # contradict their own declared type, so it isn't offered. (entry, name, bytes; None: no prototype.)
    wider: list[tuple[int, str, int | None]] = field(default_factory=list)

    @property
    def used(self) -> int:
        """Bytes of the return register code in the binary depends on."""
        return retuse.mask_width(self.seen.known)

    @property
    def passed_up(self) -> bool:
        """More than `width` bytes reach callers outside the binary, and only them."""
        return self.used <= self.width < retuse.mask_width(self.full.known)


def _declared_ret_bytes(f: Any) -> int | None:
    """Bytes a function's prototype (Ghidra's) returns; None if it has none that parses."""
    try:
        return cproto.parse_prototype(cproto.ghidra_to_c(getattr(f, "signature", "") or "")).ret_bytes
    except (cproto.PrototypeError, ValueError):
        return None


def _never_returns_oracle(image: binfmt.Image, funcs: dict) -> Callable[[int], bool]:
    """addr -> True when noreturn.py shows, from the original's code or an import's name, that the code at addr
    never returns (with evidence). Built on first use. Callees that leave by unwinding the stack (C++ throws)
    count as returning here: their landing pads, not the bytes after the call, run next."""
    box: list = []

    def oracle(addr: int) -> bool:
        if not box:
            try:
                box.append(noreturn.Analysis(image, noreturn.functions_from_bodies(funcs)))
            except Exception:  # noqa: BLE001 - no analysis: every call may return, as before
                box.append(None)
        if box[0] is None:
            return False
        try:
            d = box[0].decision(addr)
        except Exception:  # noqa: BLE001
            return False
        return d is not None and d.never_returns and not d.unwinds and bool(d.reason)
    return oracle


def return_use_lookup(image: binfmt.Image, funcs: dict) -> Callable[[int], retuse.ReturnUse]:
    """A cached `entry -> ReturnUse` over the analysed functions (every range of each function's body is
    scanned for call sites: a jump table's case blocks, say, can sit in a range of their own after another
    function). Calls that never return (noreturn.py) are not scanned past. Also carries `demand(entry)` and
    `return_label(entry, width)` (ReturnLabelCheck)."""
    ranges: dict[int, retuse.CodeRange] = {}
    for entry, f in funcs.items():
        pieces = []
        for lo, hi in getattr(f, "body", ()) or ():
            try:
                pieces.append((lo, image.read(lo, hi - lo)))
            except Exception:  # noqa: BLE001 - a range the image can't read is just skipped
                pass
        rng = retuse.body_range(entry, pieces)
        if rng is not None:
            ranges[entry] = rng
    never_returns = _never_returns_oracle(image, funcs)
    cache: dict[int, retuse.ReturnUse] = {}

    def lookup(entry: int) -> retuse.ReturnUse:
        if entry not in cache:
            cache[entry] = retuse.return_use(image.arch, entry, ranges, noreturn=never_returns)
        return cache[entry]
    cache2: dict[int, retuse.ReturnUse] = {}

    def second(entry: int) -> retuse.ReturnUse:
        """The same for the second result register (RDX / x1), which only a 9-16 byte result uses."""
        if entry not in cache2:
            cache2[entry] = retuse.return_use(image.arch, entry, ranges, noreturn=never_returns,
                                              reg=image.arch.ret_reg2)
        return cache2[entry]
    analysis: list = []

    def full_analysis() -> retuse.DemandAnalysis:
        if not analysis:
            # Every function may have callers outside what was analysed, so a caller's own return value counts
            # as demanded in full: what a call site demands of the result is then what the caller's code uses.
            analysis.append(retuse.DemandAnalysis(image.arch, ranges, open_callers=set(ranges),
                                                  noreturn=never_returns))
        return analysis[0]

    def demand(entry: int) -> retuse.DemandedBits:
        """The bits of entry's return value its known callers depend on (demanded-bits analysis, exact where
        return_use's byte count overestimates: AArch64 callers read w0 and mask it)."""
        return full_analysis().ret_demand(entry)

    labels: dict[tuple[int, int], ReturnLabelCheck] = {}

    def return_label(entry: int, width: int) -> ReturnLabelCheck:
        """Tell "code in the binary uses more than `width` bytes of entry's result" (seen) apart from "more
        than `width` bytes are passed up, unchanged, to callers outside the binary" (full only), and name the
        functions they are passed up through: each transitive caller whose unseen callers alone push the
        demand past `width`."""
        if (entry, width) in labels:
            return labels[(entry, width)]
        an = full_analysis()
        seen, full = an.with_open(set()).ret_demand(entry), an.ret_demand(entry)
        high = ~((1 << (8 * width)) - 1)
        chain: list[int] = []
        if full.known & high and not seen.known & high:
            callers = sorted(an.transitive_callers(entry))
            chain = [c for c in callers if an.with_open({c}).ret_demand(entry).known & high]
            # The demand is a union over call sites, so the functions found one at a time account for all of
            # it. If they don't (a cut-off in the analysis), name every transitive caller: always complete.
            if (an.with_open(set(chain)).ret_demand(entry).known & high) != (full.known & high):
                chain = callers
            # The label says these functions' callers use only the low `width` bytes of their results. That
            # must be enough: with exactly that, nothing may depend on the bytes past `width` of this result (it
            # isn't when a caller shifts the value down before returning it). Otherwise there is no label.
            if an.with_open({c: ~high & retuse.FULL for c in chain}).ret_demand(entry).known & high:
                chain = []
        # These names go into labels (verdict_text) shown outside the binary-data markers: scribe.shown_name.
        named = sorted(((c, _scribe.shown_name(getattr(funcs.get(c), "name", ""), c)) for c in chain),
                       key=lambda t: (t[1], t[0]))
        wider = [(c, n, b) for c, n in named for b in [_declared_ret_bytes(funcs.get(c))] if b is None or b > width]
        labels[(entry, width)] = ReturnLabelCheck(width, seen, full, named, wider)
        return labels[(entry, width)]

    lookup.demand = demand                # type: ignore[attr-defined]
    lookup.second = second                # type: ignore[attr-defined]
    # Why the code of entry's callers can't be read as SLEIGH reads it (decode_check; '' when it can): every
    # answer above is then "all of it", which check_candidate turns into UNKNOWN rather than a wrong rejection.
    lookup.unreadable = lambda entry: retuse.unreadable(image.arch, ranges, skip=entry)  # type: ignore[attr-defined]
    lookup.return_label = return_label    # type: ignore[attr-defined]
    lookup.never_returns = never_returns  # type: ignore[attr-defined]
    return lookup


@dataclass
class Check:
    """One candidate's outcome. `done`: `rep.verdict` is final (PROVEN, PROVEN_ASSUMING, BOUNDED,
    BOUNDED_ASSUMING, TESTED, UNKNOWN or PROVER_BUG); otherwise `kind` names the problem and `feedback` is the
    repair text the scribe gets."""
    done: bool
    kind: str = ""                    # "lint" | "build error" | "counterexample"
    feedback: str = ""
    lint: list[str] = field(default_factory=list)
    build_log: str = ""


def signature_dict(sig: Signature) -> dict:
    d: dict[str, Any] = {"ret_bytes": sig.ret_bytes, "arg_bytes": list(sig.arg_bytes)}
    if sig.variadic:
        d["variadic"] = True
    if sig.has_float:
        d["has_float"] = True
    if sig.ret_ext:
        d["ret_ext"] = sig.ret_ext
    return d


def signature_from_dict(d: Any) -> Signature | None:
    """The Signature `signature_dict` wrote, or None if `d` isn't one (an older or malformed report)."""
    if not isinstance(d, dict):
        return None
    ret, args = d.get("ret_bytes"), d.get("arg_bytes")
    if (not isinstance(ret, int) or isinstance(ret, bool) or not 0 <= ret <= 16 or not isinstance(args, list)
            or len(args) > 64 or not all(isinstance(a, int) and not isinstance(a, bool) and 0 < a <= 8 for a in args)):
        return None
    ext = d.get("ret_ext") if d.get("ret_ext") in ("sext", "zext") else ""
    return Signature(ret, list(args), variadic=d.get("variadic") is True, has_float=d.get("has_float") is True,
                     ret_ext=ext)


def callee_signature(rep: FunctionReport) -> Signature | None:
    """What callers of this function compare at their calls: the signature its C compiled to (from the IR
    facts); the prototype text only when the C never got that far (it did not build)."""
    sig = signature_from_dict(rep.signature)
    if sig is not None:
        return sig
    try:
        return cproto.parse_prototype(rep.prototype)
    except cproto.PrototypeError:
        return None


def caller_signature(rep: FunctionReport) -> Signature | None:
    """The signature callers compare their calls to this function at, once its own proof (PROVEN or BOUNDED,
    labelled or not) shows its C behaves like the original (review M2); None otherwise, and callers keep
    Ghidra's prototype.

    Marked trusted (callers then compare only the declared argument registers and stack slots) only when the
    proof also bounds what the original reads: PROVEN, not variadic, and the C makes no call (review H1). A C
    that calls something passes every argument register it leaves untouched on to that callee, exactly as the
    original does, so both versions can read a register the C never names, and the proof doesn't show the
    original ignores it. A BOUNDED proof says nothing past the loop bound."""
    if rep.verdict not in CERTIFIED:
        return None
    sig = callee_signature(rep)
    if sig is None:
        return None
    calls = rep.abi.get("calls") if isinstance(rep.abi, dict) else None
    leaf = isinstance(calls, list) and not calls
    return dataclasses.replace(sig, trusted=rep.verdict in (PROVEN, PROVEN_ASSUMING) and leaf and not sig.variadic)


@dataclass
class Plan:
    """What the prover compares for one candidate, from clang's IR of its C (`abi_facts`)."""
    sig: Signature                    # the declared widths (rep.signature; the U3 fallback for the return)
    strict_sig: Signature             # the same, with the whole return register compared (U3: tried first)
    callees: dict[int, Signature]     # each callee at its declared argument widths (the U3 fallback)
    # Tried first: every argument at 8 bytes (all argument registers, unless the callee's own proof bounds
    # what it reads), and a narrow result's unused bits as separate unknowns per version.
    strict_callees: dict[int, Signature]
    narrow: dict[int, list[int]]      # callee -> arguments (registers, then stack slots) declared below 8 bytes
    names: dict[int, str]             # callee address -> name in the C
    ret_type: str                     # the declared return type, as C text (for the label)
    reasons: list[str]                # why the prover can't compare this exactly (any reason: not PROVEN)
    nargs: dict[int, int] = field(default_factory=dict)       # callee -> argument registers it declares, when
                                                              # the strict pass compares all of them (H3)
    narrow_ret: list[int] = field(default_factory=list)       # callees whose declared result leaves bits unused
    # callee -> its float/double arguments, (vector register index, declared bytes): the strict pass compares
    # the whole 16-byte register (the declaration may be too narrow: a double declared float).
    fnarrow: dict[int, list[tuple[int, int]]] = field(default_factory=dict)
    # The function-pointer type of the C's calls through a pointer, when they all have this one type (make_plan):
    # the prover reads every indirect call of the recovered code by it (verify.Pair.site_sig, equiv.check's
    # site_sigs), and so does random testing (verify.Pair._mark_calls). None otherwise.
    site: Signature | None = None


# Words a return type may be spelled with whose width the label's text shows by itself: C's own type words and
# <stdint.h>/<stddef.h> names. Any other name (a typedef the C defines) gets its width added.
_PLAIN_TYPE_WORDS = {"void", "char", "short", "int", "long", "signed", "unsigned", "float", "double", "_Bool",
                     "bool", "const", "volatile", "restrict", "size_t", "ssize_t", "ptrdiff_t", "intptr_t",
                     "uintptr_t", "intmax_t", "uintmax_t", *(f"{u}int{n}_t" for u in ("", "u") for n in (8, 16, 32, 64))}


def _ret_type_text(prototype: str, ret_bytes: int | None = None) -> str:
    """The declared return type as a label shows it: the C text, plus its width from the IR (`ret_bytes`) when
    the text alone does not say it (a typedef: "return type T (2 bytes)"), so two labels that read alike
    assume the same thing."""
    try:
        ret = cproto.split_prototype(prototype)[0]
    except cproto.PrototypeError:
        return "?"
    ret = re.sub(r"\b(?:static|inline|__inline|__inline__|extern|_Noreturn|register)\b", " ", ret)
    ret = " ".join(ret.split()) or "int"
    text = build._printable(ret)[:60]
    if ret_bytes and "*" not in ret and not set(re.findall(r"[A-Za-z_]\w*", ret)) <= _PLAIN_TYPE_WORDS:
        text += f" ({ret_bytes} byte{'s' if ret_bytes != 1 else ''})"
    return text


# <fenv.h>: functions that read (or set) the floating-point exception flags or the mode. The prover compares
# no flags (A13, the "fpflags" label), so a call to one of these is refused, by the name in the C or the
# original's callee name.
FENV_FUNCTIONS = frozenset({
    "fetestexcept", "feclearexcept", "feraiseexcept", "fegetexceptflag", "fesetexceptflag", "fegetenv",
    "fesetenv", "feholdexcept", "feupdateenv", "fegetround", "fesetround", "feenableexcept", "fedisableexcept",
    "fegetexcept", "fetestexceptflag", "fegetmode", "fesetmode", "fesetexcept"})


def _fenv_name(name: str | None) -> str | None:
    if not name:
        return None
    base = name.split("@")[0].lstrip("_")
    return base if base in FENV_FUNCTIONS else None
_GHIDRA_ARRAY = re.compile(r"^\s*(?:undefined|byte|uchar|char)(\d*)\s*\[(\d+)\]\s*$")


_GHIDRA_FLOATS = "Ghidra's analysis of the original machine code"


def _ghidra_int_ret(prototype: str) -> int:
    """The bytes of the integer result register Ghidra's prototype of the original names (at most 8), or 0: a
    float or wider result, or none."""
    try:
        if cproto.parse_prototype(cproto.ghidra_to_c(prototype)).float_ret:
            return 0
    except cproto.PrototypeError:
        return 0
    n = _ghidra_ret_bytes(prototype)
    return n if 0 < n <= 8 else 0


def _ghidra_ret_bytes(prototype: str) -> int:
    """The return width of Ghidra's prototype of the original: its own `undefined1 [16]` form for a value
    in two registers, else cproto's width (__int128, undefined16: 16). 0 when it can't be read."""
    try:
        ret = cproto.split_prototype(prototype)[0]
    except cproto.PrototypeError:
        return 0
    m = _GHIDRA_ARRAY.match(ret)
    if m:
        return int(m.group(1) or 1) * int(m.group(2))
    if re.match(r"^\s*(?:struct|union)\b", ret):
        return 0                    # a size cproto doesn't know (it would say 16)
    return cproto.type_bytes(ret, is_return=True) if ret else 0


def make_plan(ctx: CheckContext, facts: abi_facts.FunctionFacts, pinned: dict[str, int],
              known: dict[int, Signature], prototype: str, original_prototype: str = "") -> Plan:
    """The function's Signature and its callees' from the facts of its C. A callee's known signature (its
    own C when it was recovered, else Ghidra's prototype) is merged with every call to it in this C, so the
    C can't narrow what is compared by declaring the callee differently."""
    arch, abi = ctx.image.arch, ctx.abi
    nregs = len(arch.arg_regs)
    own, reasons = abi_facts.signature(facts.definition, arch, abi)
    sites: dict[int, list[Signature]] = {}
    fenv = sorted({f for f in [*(_fenv_name(c.callee) for c in facts.calls), *map(_fenv_name, pinned)] if f})
    if fenv:
        reasons.append(f"calls {', '.join(fenv)}, which reads or sets the floating-point exception flags or mode "
                       "(the prover assumes the default mode and compares no flags, A13)")
    # Calls that return twice, by name (the C's, or the original's callee): refused, as abi_facts refuses a
    # call the IR marks returns_twice.
    twice = sorted({n for n in [*(abi_facts.returns_twice_name(c.callee) for c in facts.calls),
                                *map(abi_facts.returns_twice_name, pinned)] if n})
    if twice:
        reasons.append(abi_facts.RETURNS_TWICE_TEXT.format(who="the call to " + ", ".join(twice)))
    indirect: list[tuple[Signature, list[str]]] = []
    for c in facts.calls:
        s, why = abi_facts.signature(c, arch, abi, addr=pinned.get(c.callee) if c.callee is not None else None)
        reasons += why
        if c.callee is not None and c.callee in pinned:
            sites.setdefault(pinned[c.callee], []).append(s)
        if c.indirect:
            indirect.append((s, why))
    # Calls through a function pointer: the prover reads them by the pointer's type when it knows it at the call
    # instruction (coverage gaps G13, stack arguments, and G16, argument registers past the type's parameters,
    # where the original may leave junk). The IR doesn't say which instruction is which call, so the type is
    # given to every indirect call of the recovered code, only when all of them have this one type and nothing
    # else about them is refused. Not trusted: what the type leaves out is labelled "site".
    site = None
    if indirect and all(s == indirect[0][0] and set(why) <= {abi_facts.POINTER_STACK} for s, why in indirect) and \
            not indirect[0][0].variadic:
        site = indirect[0][0]
        reasons = [r for r in reasons if r != abi_facts.POINTER_STACK]
    wide_ret = bool(original_prototype) and _ghidra_ret_bytes(original_prototype) > 8
    if original_prototype:
        # Ghidra's view of the original machine code: a float there that the C doesn't have (a `void f(void)`
        # for a function returning double), or the reverse, would otherwise go unseen, since the prover compares
        # the vector registers the C's own type names. Only ever makes the result more conservative.
        try:
            g = cproto.parse_prototype(cproto.ghidra_to_c(original_prototype))
            if (g.has_float or own.has_float) and (
                    float_refused(g) or set(g.float_args) != set(own.float_args)
                    or set(g.float_ret) != set(own.float_ret)):
                reasons.append(_GHIDRA_FLOATS + " gives this function different "
                               "floating-point values than the C does (or ones the prover does not model)")
        except cproto.PrototypeError:
            pass
    names = {a: n for n, a in pinned.items()}
    callees, strict, narrow, nargs, narrow_ret, fnarrow = {}, {}, {}, {}, [], {}
    for addr in sorted(set(known) | set(sites)):
        m = abi_facts.merge(([known[addr]] if addr in known else []) + sites.get(addr, []))
        trusted = addr in known and known[addr].trusted
        if abi == contract.APPLE_ARM64 and addr in known and known[addr].variadic:
            # Apple arm64 passes variadic arguments on the stack, where the prover takes a store above the stack
            # pointer for one only when the last argument register is set ("stack"); abi_facts refuses the C's
            # own variadic calls, and a known prototype (Ghidra's) that says variadic is refused here, whatever
            # the C declares (a64calls red team F1). Comparing that stack area instead would also compare the
            # frame record and the registers saved there (false counterexamples).
            reasons.append(f"the call to {abi_facts.shown_callee(names.get(addr), addr)} is variadic: "
                           f"{abi_facts.APPLE_VARIADIC}")
        # The ABI's widening of char/short (contract.arg_bytes) holds for stack slots as for registers (M1).
        typed = [contract.arg_bytes(w, abi) for w in m.arg_bytes]
        # The result: the bytes the ABI makes the callee define (Apple arm64 extends char/short to 4).
        ret_abi = contract.ret_bytes(m.ret_bytes, abi) if 0 < m.ret_bytes < 8 else 0
        # A callee whose machine code never reads where stack arguments are: the undeclared slots above the stack
        # pointer at a call to it are not compared (Signature.no_stack_reads). Read only when they would be.
        quiet = (not trusted or m.variadic) and stackreads.reads_no_incoming_stack(ctx.image, addr)
        callees[addr] = dataclasses.replace(m, arg_bytes=typed, ret_abi=ret_abi, ret_junk=False,
                                            no_stack_reads=quiet)
        # Strict pass (U3, review H3/M1): every argument at 8 bytes, stack slots included, and every argument
        # register unless the callee's own proof bounds what it reads (a prototype from Ghidra or from an
        # unproven C may miss parameters).
        full = [8] * len(typed)
        nreg = min(len(typed), nregs)
        if not trusted and not m.variadic and nreg < nregs and len(typed) <= nregs:
            full = [8] * nregs
            nargs[addr] = nreg
        # Float and double arguments at the whole vector register, as integer ones at 8 bytes (review round 3:
        # a callee declared to take a float may read the double the original passes).
        strict[addr] = dataclasses.replace(m, arg_bytes=full, ret_abi=ret_abi, ret_junk=True,
                                           float_args=tuple((i, 16) for i, _ in m.float_args), no_stack_reads=quiet)
        if m.float_args:
            fnarrow[addr] = list(m.float_args)
        low = [i for i, w in enumerate(typed) if w < 8]
        if low:
            narrow[addr] = low
        if 0 < m.ret_bytes < 8 and max(ret_abi, m.ret_bytes) < 8 or 8 < m.ret_bytes < 16:
            narrow_ret.append(addr)
    sig = dataclasses.replace(own, ret_bytes=contract.ret_bytes(own.ret_bytes, abi))
    # The strict return: the whole first result register, and the whole of each vector register that carries
    # part of a float result (a function declared float may return a double). A function declared to return
    # no float has its vector result registers left out only with the label "fret" (A14; equiv.Differ.
    # _float_return_parts; Ghidra's prototype of the original, when there is one, must agree:
    # original_prototype above). Both integer result
    # registers when Ghidra's prototype of the original returns more than 8 bytes (signature review 9 F1): the
    # C's narrower type is then trusted only by the relaxed pass, with its label.
    fret = tuple((i, 16) for i, _ in own.float_ret)
    strict_ret = contract.strict_ret_bytes(own.ret_bytes)
    if wide_ret and not own.sret and strict_ret <= 8 and arch.ret_reg2:
        strict_ret = 16
    strict_sig = dataclasses.replace(own, ret_bytes=strict_ret, float_ret=fret)
    return Plan(sig, strict_sig, callees, strict, narrow, names, _ret_type_text(prototype, own.ret_bytes),
                list(dict.fromkeys(reasons)), nargs, narrow_ret, fnarrow, site)


# Parts of a counterexample a declared type can excuse: the return value, and arguments of calls.
_RET_PARTS = ("return value", "return value (second register)")
_ARG_PART = re.compile(r"call \d+ argument \d+|call \d+ floating-point argument in \w+")
_FRET_PART = re.compile(r"floating-point return value \(\w+\)")


def _relaxable(reason: str) -> set[str] | None:
    """{"ret", "args"}: what a counterexample differs in, if every part is a return value or a call argument;
    None if anything else differs (then no declared type excuses it)."""
    cats = set()
    for part in (p.strip() for p in reason.split(", ")):
        if part in _RET_PARTS or _FRET_PART.fullmatch(part):
            cats.add("ret")
        elif _ARG_PART.fullmatch(part):
            cats.add("args")
        else:
            return None
    return cats or None


def _assumptions(plan: Plan, relaxed: set[str], arch,
                 strict: frozenset = frozenset()) -> tuple[list[str], list[str]]:
    """(label texts, certificate header lines) for the relaxations a proof used. strict: callees whose arguments
    the proof compared at full width although "args" is relaxed (prove_u3): not named."""
    labels, lines = [], []
    nregs = len(arch.arg_regs)

    def name(a: int) -> str:
        return shown_callee(plan, a)

    if "ret" in relaxed:
        labels.append(f"return type {plan.ret_type}")
        fl = "".join(f", bits 0..{8 * w - 1} of {arch.vector_ret_regs[i]}" for i, w in plan.sig.float_ret)
        lines.append(f"callers use only {contract.bits_text(plan.sig.ret_bytes, (arch.ret_reg, arch.ret_reg2))}"
                     f"{fl} (return type {plan.ret_type})")
    if "args" in relaxed:
        who = sorted(name(a) for a in (set(plan.narrow) | set(plan.nargs) | set(plan.fnarrow)) - strict)
        labels.append("argument types of " + ", ".join(who))
        for a in sorted(set(plan.fnarrow) - strict):
            for i, w in plan.fnarrow[a]:
                lines.append(f"{name(a)} uses only bits 0..{8 * w - 1} of {arch.vector_arg_regs[i]} (a "
                             f"{'float' if w == 4 else 'double'} argument)")
        for a in sorted((set(plan.narrow) | set(plan.nargs)) - strict):
            if a in plan.nargs:
                lines.append(f"{name(a)} reads no argument register past its {plan.nargs[a]} declared "
                             f"({', '.join(arch.arg_regs[plan.nargs[a]:])})")
            for i in plan.narrow.get(a, []):
                w = plan.callees[a].arg_bytes[i]
                where = arch.arg_regs[i] if i < nregs else f"stack slot {i - nregs}"
                lines.append(f"{name(a)} uses only bits 0..{8 * w - 1} of argument {i} ({where})")
    if "cret" in relaxed:
        labels.append("result types of " + ", ".join(sorted(name(a) for a in plan.narrow_ret)))
        for a in plan.narrow_ret:
            c = plan.callees[a]
            if c.ret_bytes > 8:
                lines.append(f"{name(a)} returns {c.ret_bytes} bytes: bits {8 * (c.ret_bytes - 8)}..63 of "
                             f"{arch.ret_reg2} are zero after the call")
                continue
            abi = max(c.ret_abi, c.ret_bytes)
            how = {"sext": "its sign extension", "zext": "its zero extension"}.get(c.ret_ext, "as the callee sets them")
            ext = f", bits {8 * c.ret_bytes}..{8 * abi - 1} {how}" if abi > c.ret_bytes else ""
            lines.append(f"{name(a)} returns {c.ret_bytes} byte(s){ext}: bits {8 * abi}..63 of {arch.ret_reg} "
                         "are zero after the call")
    return labels, [f"; ASSUMES (not checked): {ln}" for ln in lines]


def _with_header(smt2: str | None, lines: list[str]) -> str | None:
    if not smt2 or not lines:
        return smt2
    first, nl, rest = smt2.partition("\n")
    return first + nl + "\n".join(lines) + "\n" + rest


@dataclass
class Proof:
    """The outcome of the U3 proving step."""
    res: equiv.Result
    pair: verify.Pair                 # the comparison `res` is about (replay and fuzz use it)
    assumes: list[str] = field(default_factory=list)
    header: list[str] = field(default_factory=list)
    full: equiv.Result | None = None  # the full-width attempt, when a declared width was tried after it
    relaxed: set = field(default_factory=set)   # what the proof relies on: "ret", "args", "cret"
    # A counterexample that differs only in frame temporaries (verify.Pair.frame_temps_only): its replayed
    # difference. `pair` is then the one testing with no proof uses, and the check goes on to random testing.
    frame_temps: str = ""
    # `res` is a proof under assumption A19 (equiv.A19_LABEL, in res.relaxed): random testing of it leaves out the
    # frame temporaries too.
    temps_assumed: bool = False


# Random testing reads no call-site type (replay leaves the slots above the stack pointer at a call through a
# pointer out, coverage gap G11): with the C passing stack arguments through a pointer, it can't end TESTED.
SITE_BLIND = "a call through a function pointer passes arguments on the stack, which random testing doesn't compare"


# Most callees prove_u3 tries, one at a time, to compare at full width after a proof under their declared
# argument types (each try is one more proof): past that, the label names them all.
ARGS_MINIMIZE = 4


def prove_u3(ctx: CheckContext, rep: FunctionReport, code: bytes, rec: build.Recompiled, plan: Plan,
             name: str) -> Proof:
    """Policy U3 (contract.py), at the pipeline level: prove with the whole return register, every
    argument of a direct call at 8 bytes (every argument register for a callee whose own proof doesn't bound
    what it reads), and the unused bits of a callee's narrow result as separate unknowns per version
    (RETURN-WIDTH.md 5(d)). If that gives a counterexample, and the declared types say the differing bits may
    differ (a return value, call arguments, or failing those, callee results), prove again trusting those
    types. A proof then holds only under them, and says so."""
    opt = ctx.options

    def callees(args: bool, cret: bool, strict: frozenset = frozenset()) -> dict[int, Signature]:
        base = plan.callees if args else plan.strict_callees
        if args and strict:     # these callees' arguments as the strict pass compares them (coverage gap G9)
            base = {a: (dataclasses.replace(s, arg_bytes=plan.strict_callees[a].arg_bytes,
                                            float_args=plan.strict_callees[a].float_args)
                        if a in strict else s) for a, s in base.items()}
        return {a: (dataclasses.replace(s, ret_junk=not cret) if s.ret_junk == cret else s) for a, s in base.items()}

    def pair(ret: bool, args: bool, cret: bool | None = None, strict: frozenset = frozenset()) -> verify.Pair:
        p = verify.Pair(ctx.image, rep.entry, code, rec, plan.sig if ret else plan.strict_sig,
                        callees(args, args if cret is None else cret, strict), name, listed=ctx.listed)
        p.self_sig = plan.sig       # recursive calls: the declared widths, which equiv checks (A15)
        if plan.site is not None:
            p.site_sig = plan.site
            if len(plan.site.arg_bytes) > len(ctx.image.arch.arg_regs):
                p.site_blind = SITE_BLIND   # its stack arguments: random testing reads none by the type
        return p

    def attempt(relaxed: set, strict: frozenset = frozenset()) -> tuple[verify.Pair, equiv.Result]:
        p = pair("ret" in relaxed, "args" in relaxed, "cret" in relaxed, strict)
        return p, p.prove(opt.timeout_ms, opt.loop_bound)

    def differs(r: equiv.Result, p: verify.Pair, full: equiv.Result | None = None,
                types: set | frozenset = frozenset()) -> Proof:
        # A counterexample whose run differs only in frame bytes below everything a callee is pointed at (slots
        # where compilers keep temporaries, which change with how the C is written) goes on to random testing
        # with no proof, which leaves those bytes out and labels the result (replay.SKIP_FRAME_TEMP): never a
        # proof, and any other difference is still the counterexample.
        # Every difference the prover names must be a frame byte too, so one the replay misses still goes back.
        frame_only = all(re.fullmatch(r"call \d+ stack frame byte at entry sp[-+]\d+", d)
                         for d in r.reason.split(", "))
        temps = p.frame_temps_only(r.counterexample) if r.counterexample is not None and frame_only else ""
        if not temps:
            return Proof(r, p, full=full)
        # First, a proof under assumption A19 (equiv.py): callees neither read nor write the frame below what
        # they are handed. Taken only if random testing, leaving those slots out, agrees; else as before.
        ra = p.prove(opt.timeout_ms, opt.loop_bound, frame_temps=True)
        if ra.verdict in (equiv.PROVEN, equiv.BOUNDED) and equiv.A19_LABEL in ra.relaxed \
                and p.fuzz(ctx.options.fuzz_proven, temp_blind=True).ok:
            labels, header = _assumptions(plan, set(types), ctx.image.arch) if types else ([], [])
            return Proof(ra, p, labels, header, full, set(types), temps_assumed=True)
        # One model differing only there can hide another difference on rarer inputs (review of 567e42d): ask
        # again with those bytes left out, and send back any counterexample that finds. Only a proof of the rest
        # (PROVEN or BOUNDED) lets the check go on: a re-prove that can't decide (UNKNOWN, a timeout, UNSUPPORTED)
        # may be hiding just such a difference, so the first counterexample goes back (review of f42d2e4).
        r2 = p.prove(opt.timeout_ms, opt.loop_bound, frame_temp_blind=True)
        if r2.verdict == equiv.COUNTEREXAMPLE:
            return Proof(r2, p, full=full)
        if r2.verdict not in (equiv.PROVEN, equiv.BOUNDED):
            return Proof(r, p, full=full)
        return Proof(r, pair(True, True), full=full, frame_temps=temps)

    p1 = pair(False, False)
    r1 = p1.prove(opt.timeout_ms, opt.loop_bound)
    if r1.verdict in (equiv.PROVEN, equiv.BOUNDED, equiv.COUNTEREXAMPLE):
        if r1.verdict != equiv.COUNTEREXAMPLE:
            return Proof(r1, p1)
    elif not r1.self_refused:         # no proof: test at the declared widths, as before U3
        return Proof(r1, pair(True, True))
    can = {"ret": plan.sig.ret_bytes != plan.strict_sig.ret_bytes or plan.sig.float_ret != plan.strict_sig.float_ret,
           "args": bool(plan.narrow or plan.nargs or plan.fnarrow),
           "cret": bool(plan.narrow_ret)}

    def grow(reason: str, relaxed: set) -> set | None:
        # The parts named first; callee results (which show up wherever the result flows) only after.
        more = _relaxable(reason)
        if more and not more <= relaxed and all(can[c] for c in more):
            return relaxed | more
        if can["cret"] and "cret" not in relaxed:
            return relaxed | {"cret"}
        return None

    # A recursive function passes its callees registers its own callers leave junk in: comparing those at a
    # self-call is what the strict pass can't do, so try the declared callee types (and label the proof).
    relaxed = ({"args"} if can["args"] else None) if r1.self_refused else grow(r1.reason, set())
    if relaxed is None:
        return differs(r1, p1) if r1.verdict == equiv.COUNTEREXAMPLE else Proof(r1, p1)
    while True:
        p, r = attempt(relaxed)
        if r.verdict in (equiv.PROVEN, equiv.BOUNDED):
            # Drop what the proof turns out not to need, so the label names only real assumptions.
            for c in sorted(relaxed):
                if len(relaxed) == 1 or checkbudget.current().expired():
                    break               # G17: a label naming one assumption too many is the safe side
                p2, r2 = attempt(relaxed - {c})
                if r2.verdict == r.verdict:
                    relaxed, p, r = relaxed - {c}, p2, r2
            # The same for the callees "args" covers, one at a time (at most ARGS_MINIMIZE of them): a callee
            # whose arguments the proof holds without trusting its declared types is not named in the label
            # (coverage gap G9: "argument types of adler32, crc32, tr_init" where only one call needed it).
            strict: frozenset = frozenset()
            who = sorted(a for a in set(plan.narrow) | set(plan.nargs) | set(plan.fnarrow)
                         if a in plan.callees and a in plan.strict_callees)
            if "args" in relaxed and 1 < len(who) <= ARGS_MINIMIZE:
                for c in who:
                    if len(strict) == len(who) - 1:
                        break           # one is needed: the full-width pass with all of them differed
                    p2, r2 = attempt(relaxed, strict | {c})
                    if r2.verdict == r.verdict:
                        strict, p, r = strict | {c}, p2, r2
            labels, header = _assumptions(plan, relaxed, ctx.image.arch, strict)
            return Proof(r, p, labels, header, r1, set(relaxed))
        if r.verdict == equiv.COUNTEREXAMPLE:
            bigger = grow(r.reason, relaxed)
            if bigger is not None:
                relaxed = bigger
                continue
            # Differs even where the declared types count. The counterexample shown is one that replays: when
            # this pass's doesn't (an artifact of the model) but the strict pass's inputs show a difference
            # here too, under the declared types, those are shown instead (coverage gap G14).
            if r.counterexample is None or p.replay_report(r.counterexample).diffs:
                return differs(r, p, r1, relaxed)
            if r1.counterexample is not None and p.replay_report(r1.counterexample).diffs:
                return differs(r1, p, r1, relaxed)
            return Proof(r, p, full=r1)
        return Proof(r, pair(True, True), full=r1)


def _refuted_return_label(ctx: CheckContext, entry: int, plan: Plan, proof: Proof, tested: bool = False) -> str:
    """Review M3: a proof that relies on the declared return type, checked against the original binary's code.
    tested: the same for random testing that fell back to the declared return width (proof.relaxed holds what
    the test relied on, verify.FuzzReport.relaxed), whatever the prover said.

    - Code in the binary (a caller's stores, compares, arithmetic that reaches one, calls...) depends on more
      bytes of the return register than the type defines: the assumption is checkable and false, so the
      candidate is rejected (with what to declare) instead of labelled. The text is returned.
    - The extra bytes reach only the results of functions whose callers can't be seen (exported, address
      taken), which return a value computed from this function's result, and their prototypes (Ghidra's)
      return no more than the declared width: the proof is kept, and `proof` gets one more assumption naming
      those functions. The verdict is then never plain PROVEN. If no
      such assumption would be enough, or it would contradict one of those prototypes, the candidate is
      rejected.
    - No caller is known: the label alone states the assumption."""
    check = getattr(ctx.return_use, "return_label", None)
    if "ret" not in proof.relaxed or check is None \
            or not tested and proof.res.verdict not in (equiv.PROVEN, equiv.BOUNDED):
        return ""
    w = plan.sig.ret_bytes
    try:
        r = check(entry, w)
    except Exception:  # noqa: BLE001 - the analysis is a check on a label; no answer keeps the label
        return ""
    head = (f"the {'test passes' if tested else 'proof holds'} only if callers use just {w} byte(s) of the return "
            f"value (return type {plan.ret_type}), but ")
    tail = (". Declare a return type of that width (4 bytes: int/uint32_t; 8 bytes: long/uint64_t/a pointer) "
            "and return the full value.")

    def sites(d: retuse.DemandedBits) -> str:
        return ", ".join(f"{s.site:#x}" for s in d.sites if s.mask >> (8 * w))[:200]
    if r.used > w:
        return (f"{head}code in the original binary uses {r.used} byte(s) of the return register (call sites: "
                f"{sites(r.seen)}){tail}")
    if r.passed_up and not r.chain:
        return (f"{head}callers in the original binary depend on {retuse.mask_width(r.full.known)} byte(s) of the "
                f"return register (call sites: {sites(r.full)}){tail}")
    if r.passed_up and r.wider:
        via = ", ".join(f"{n}, whose prototype returns " + (f"{b} byte(s)" if b is not None else "an unknown type")
                        for _, n, b in r.wider)[:300]
        return (f"{head}callers in the original binary depend on {retuse.mask_width(r.full.known)} byte(s) of the "
                f"return register: the value is part of the result of {via} (call sites: {sites(r.full)}){tail}")
    if r.passed_up:
        names = [n for _, n in r.chain]
        one = len(names) == 1
        text = (f"callers of {', '.join(names)} use only the low {w} byte(s) of {'its' if one else 'their'} "
                f"result{'' if one else 's'}, which {'depends' if one else 'depend'} on this function's result")
        proof.assumes = proof.assumes + [text]
        proof.header = proof.header + [f"; ASSUMES (not checked): {text}"]
    return ""


def shown_symbol(image: binfmt.Image, name: str, addr: int) -> str:
    """A symbol from the binary as text outside the binary-data markers may name it: scribe.shown_name, with
    DAT_<addr> (Ghidra's style) for one that is not a function."""
    shown = _scribe.shown_name(name, addr)
    if shown == name or image.function_at(addr) is not None:
        return shown
    return f"DAT_{addr:x}"


def shown_callee(plan: Any, addr: int) -> str:
    """A callee in an assumption label (verdict_text, the certificate header): its name in the C when that is a
    plain name, else FUN_<addr>; the address itself for one the C doesn't name."""
    name = plan.names.get(addr)
    return _scribe.shown_name(name, addr) if name else f"{addr:#x}"


# AArch64 ELF marks code and data with `$x`, `$d` (and `$d.N`) symbols: not names the C could declare.
_MAPPING_SYMBOL = re.compile(r"^\$[adtx](\.|$)")
NEAR = 0x1000                   # a literal and the constant clang made of it (an address plus an offset it folded)


def _cold_parts(image: binfmt.Image, entry: int) -> tuple[tuple[int, bytes], ...]:
    """The parts split off the function at `entry` that the proof runs with it, as verify.Pair finds them."""
    funcs = getattr(image, "functions", None)
    if funcs is None:
        return ()
    names = {f.name for f in funcs.values() if f.addr == entry}
    return tuple((f.addr, image.read(f.addr, f.size)) for f in sorted(funcs.values(), key=lambda f: f.addr)
                 if f.size > 0 and noreturn.split_parent(f.name) is not None
                 and noreturn.split_parent(f.name) in names)


def address_literal_problems(image: binfmt.Image, entry: int, code: bytes, c_source: str,
                             rec: build.Recompiled) -> list[str]:
    """Integer literals in the C that are addresses in the original image (BINFMT-REVIEW F5), as repair text.

    The recompiled code runs against the original at its link address, so a number that equals an address of
    the original can make the proof hold only there: the original reaches the address relative to its own
    code (adrp+add, lea [rip+...], a rebased pointer), which moves when the loader places the binary elsewhere,
    and the number does not. A literal counts when it is an address in the image (binfmt.address_literals) and
    the recompiled code really uses it, or an address within NEAR of it, as an absolute constant. It is kept
    when the original function's code has that constant as an absolute operand too and never computes it
    relative to its own address: then the original is no more movable than the C (a non-PIC binary)."""
    hits = binfmt.address_literals(c_source, image)
    arch = image.arch
    # Every absolute in-image constant the recompiled code computes from the C's own numbers is checked like
    # a literal, however the C wrote it (main review 5 F5: `0x2000 + 0x800 * 4`, a quotient, a shift); and a
    # symbol reference where the original has the same value as a plain number is the mirror case (red team
    # R4). That needs to tell an address of the original from the C's own numbers in the recompiled code.
    # build.recompile links the code a second time with the original's symbols moved (Recompiled.moved):
    # what moves with them is computed from the original's addresses; what stays is computed without them,
    # from the C's numbers and the addresses of its own objects (a static buffer, the function itself, a
    # jump table), which sit where drdoom links them: `(long)buf + K` landing in the original is as much a
    # literal as the number. (x86-64 recompiled code is not PIC, so its absolute operands include symbols'
    # addresses; the linker's relocations would say which, but not whose object the value then points into.)
    # Without the second link: arm64 code reaches symbols relative to its own address (adrp), so its absolute
    # constants are numbers (not so its own objects' addresses); on x86-64 only the C's literals count.
    moved = getattr(rec, "moved", None)
    pic = arch.name == "aarch64" or moved is not None
    if not hits and not pic and getattr(rec, "own", None) is None:
        return []
    in_image = [(lo, hi) for lo, hi in image.ranges()]
    # The original's absolute operands that the loader relocates (text relocations) move with the image.
    # Read in every part the proof runs as the function: the main part and its split-off cold parts
    # (verify.Pair.parts), so a number that only a cold part computes is not missed.
    orig_abs, orig_rel, orig_split = set(), set(), set()
    for start, part in ((entry, code), *_cold_parts(image, entry)):
        part_moving = [(a, n) for a, n in getattr(image, "moving", ()) if start <= a < start + len(part)]
        a_, r_, s_ = retuse.placed_constants(arch, start, part, part_moving, split=True)
        orig_abs |= a_
        orig_rel |= r_
        orig_split |= s_
    # What the code computes with no literal of the C near it counts only as values the code uses: not the
    # steps of building a wider number in one register (arm64 movz/movk halves; retuse._code_values `used`),
    # which no other instruction reads, as long as the finished number only goes into a multiply, a
    # comparison, a memory address, a call or the return value, or is one of the original's own numbers;
    # the finished number is checked. clang divides by 13 with 0x4ec4ec4ec4ec4ec5, built from 0x4ec5 up: an
    # address in a dylib linked at 0 (red team cert-3). Where the finished number goes on into other
    # arithmetic, its steps count (red team N1). A literal the C writes is still matched against every
    # value, steps included, as before.
    theirs = frozenset(orig_abs - orig_rel)
    if moved is not None:
        rec_abs, rec_rel = retuse.moved_constants(arch, rec.base, rec.code, moved, build.MOVED)
        rec_used = retuse.moved_constants(arch, rec.base, rec.code, moved, build.MOVED, used=theirs)[0]
    else:
        rec_abs, rec_rel = retuse.placed_constants(arch, rec.base, rec.code)
        rec_used = retuse.placed_constants(arch, rec.base, rec.code, used=theirs)[0]
    rec_addrs = sorted(c for c in rec_abs if c >= 0x1000 and any(lo <= c < hi for lo, hi in in_image))
    computed = sorted(c for c in rec_used if c >= 0x1000 and any(lo <= c < hi for lo, hi in in_image))
    names = {}
    for n, a in sorted(image.symbols.items(), key=lambda t: t[1]):
        if not _MAPPING_SYMBOL.match(n):
            names.setdefault(a, shown_symbol(image, n, a))   # lief's raw text: shown outside the markers
    starts = sorted(names)
    problems, seen = [], set()
    if pic:
        hits = list(hits) + [(None, c, None) for c in computed if all(abs(c - v) >= NEAR for _, v, _ in hits)]
    # R4 matters only where the image can move: in an x86-64 ET_EXEC (non-PIE, the usual x86 build), the
    # original's `mov edi, offset g` is an absolute operand too, and there g's address and the number are
    # equal on every run. (arm64 code never holds a symbol's address as an absolute operand, so there a
    # plain number is a number, and C that names a symbol for it is sent back in a fixed image too: not
    # needed for soundness there, but a misreading.) The original's plain numbers include those it compares
    # with in pieces (`sub x8, x0, #0x220, lsl #12; cmp x8, #0x168`, `add rdi, -V; cmp rdi, 1000`).
    if pic and not (getattr(image, "fixed", False) and arch.name == "x86_64"):
        plain = (orig_abs | orig_split) - orig_rel
        for c in sorted(rec_rel & plain):
            if c < 0x1000 or not any(lo <= c < hi for lo, hi in in_image):
                continue
            i = bisect.bisect_right(starts, c) - 1
            sym = names[starts[i]] if i >= 0 else ""
            where = (f"`{sym}`" if sym and starts[i] == c else f"`{sym}` + {c - starts[i]:#x}" if sym else "it")
            problems.append(
                f"the original compares or computes with {c:#x} as a plain number, but the C names "
                f"{build._printable(where)[:80]} there, which is at that address only where the proof runs the "
                f"binary (its link address). Write the number instead, as the original does.")
            seen.add(c)
    for text, value, _ in hits:
        if value < 0x1000:
            continue                    # an ordinary small number, even where a symbol sits at it (address 0)
        used = [c for c in rec_addrs if abs(c - value) < NEAR]
        bad = [c for c in used if not (c in orig_abs and c not in orig_rel)]
        if not bad or value in seen:
            continue
        seen.add(value)
        # The nearest symbol at or below the address: what the C should name instead.
        i = bisect.bisect_right(starts, value) - 1
        sym = names[starts[i]] if i >= 0 else ""
        where = (f"the address of `{sym}`" if sym and starts[i] == value else
                 f"`{sym}` + {value - starts[i]:#x}" if sym else "an address inside the original binary")
        what = f"writes {build._printable(text)[:40]} = {value:#x}" if text is not None else f"computes {value:#x}"
        problems.append(
            f"the C {what}, which is {build._printable(where)[:80]} in the "
            f"original binary, as a plain number. The proof runs the binary at its link address, so a literal "
            f"address could make the proof hold only there: once the binary is loaded at another address the "
            f"original's reference moves and the number does not. Use the symbol or global instead: declare the "
            f"object it points into as an extern (report it in `globals` with its address from <data_refs> or "
            f"<strings>, or call the function by its listed callee name) and index or offset from it.")
    # The same for the words of the C's own read-only data, where the image can move (placement.py).
    problems += placement.own_rodata_problems(image, rec, orig_abs, orig_rel, orig_split, names, starts, seen)
    if pic and not getattr(image, "fixed", False):
        problems += _small_address_problems(image, entry, code, rec, moved, names, starts, seen)
    return problems


def _small_address_problems(image, entry, code, rec, moved, names, starts, seen) -> list[str]:
    """Addresses below 0x1000 written as numbers (red team P2), where the image can move.

    The checks above skip values below 0x1000: as numbers they are everywhere (0, 1, sizes, offsets, NULL).
    But a Mach-O dylib or ELF shared object is linked at 0, and there 0..0xfff is its own header:
    `&__dso_handle` (C++ `__cxa_atexit`, Swift `#dsohandle`), `__mh_dylib_header`, `__ehdr_start`, early
    read-only data; at the link address they equal 0, 0x20, ..., so `return 0;` for `return &__dso_handle;`
    holds in the proof and is wrong once the loader places the library elsewhere. A small value counts only
    where the two codes meet, value by value: the original returns it, passes it in an argument register to
    a call to the same target, or accesses memory at it, computed relative to its own code (it moves with
    the image), never as a number there; and at that same kind of place the recompiled code has the same
    value as a plain number, never relative to the original's symbols (retuse.placed_observations: a
    straight-line sweep that forgets every register at a join and after a call). Ordinary code's small
    numbers have no such counterpart: the original does not compute a NULL, a size or an offset relative to
    its own address, and only addresses of an image linked near 0 are small."""
    arch = image.arch
    orig = set()
    for start, part in ((entry, code), *_cold_parts(image, entry)):
        part_moving = [(a, n) for a, n in getattr(image, "moving", ()) if start <= a < start + len(part)]
        orig |= retuse.placed_observations(arch, start, part, part_moving)
    if not any(v < 0x1000 and moves for _, v, moves in orig):
        return []
    rec_obs = (retuse.moved_observations(arch, rec.base, rec.code, moved, build.MOVED) if moved is not None
               else retuse.placed_observations(arch, rec.base, rec.code))
    problems = []
    said = {"ret": "returns", "arg": "passes", "mem": "accesses memory at"}
    for where, v, moves in sorted(rec_obs, key=lambda t: (t[1], repr(t[0]))):
        if (moves or v >= 0x1000 or v in seen or (where, v, True) in rec_obs
                or (where, v, True) not in orig or (where, v, False) in orig):
            continue
        seen.add(v)
        i = bisect.bisect_right(starts, v) - 1
        sym = names[starts[i]] if i >= 0 else ""
        at = (f"`{sym}`" if sym and starts[i] == v else f"`{sym}` + {v - starts[i]:#x}" if sym else
              "an address in the original binary (its low addresses hold the header: `__dso_handle`, "
              "`__ehdr_start`)")
        how = said[where[0]] + (f" (in {where[2]})" if where[0] == "arg" else "")
        problems.append(
            f"the C {how} {v:#x} as a plain number where the original computes {build._printable(at)[:80]} "
            f"there, relative to its own code. The binary is linked at 0, so the two are equal only where the "
            f"proof runs it (its link address); loaded elsewhere the original's value moves and the number does "
            f"not. Name the symbol instead (declare it extern, e.g. `extern char __dso_handle;` and "
            f"`&__dso_handle`), as the original does.")
    return problems


_IR_DEFINE = re.compile(r'^define\b[^@\n]*@"?([^"(\s]+)"?\(', re.M)


def helper_functions(rec: build.Recompiled, name: str) -> list[str]:
    """Functions the C defines besides `name` that its build keeps as code of their own (G24). Recovered C is
    compiled with -fno-inline-functions, so a helper is not folded into the function: the function calls it.
    Where the original is one function there is no such call, and the check can only end in a counterexample
    about a call the user's model can't place; where the original calls a separate function, the C must
    declare it (a callee) rather than define it, since drdoom links its own copy elsewhere. Read from the frontend's IR (the C's own definitions, not a
    linker's thunks) and kept only if the linked image still has the code."""
    defined = set(_IR_DEFINE.findall(rec.ir or ""))
    return sorted(n for n in defined - {name} if n in rec.image.functions and rec.image.functions[n].size)


def helper_text(helpers: list[str], name: str) -> str:
    which = ", ".join(helpers)
    return (f"the C defines {'another function' if len(helpers) == 1 else 'other functions'} besides {name} "
            f"({which}), which the build keeps as separate code: recovered C is compiled without automatic "
            f"inlining, so {name} calls {'it' if len(helpers) == 1 else 'them'}. If the original's code is one "
            f"function, write {name} as one function: put the helper's code into it. If the original really "
            f"calls a separate function there, declare that function (extern, with its prototype) instead of "
            f"defining it.")


def _reject(rep: FunctionReport, rnd: int, problems: list[str], when: str = "compiling") -> Check:
    text = "\n".join(f"- {p}" for p in problems)
    rep.rounds.append(Round(rnd, "lint", "rejected", text))
    return Check(False, "lint", f"drdoom's checks rejected the result before {when}:\n" + text, lint=problems)


def _misread_for_testing(pair: verify.Pair) -> str:
    """decode_check over all the code random testing runs (both versions, cold parts too; a linear sweep, in
    one LLVM process): the reason, or ''."""
    a, b = decode_check.check_many(pair.arch, [([(pair.entry, pair.code), *pair.parts], None),
                                               ([(pair.rec.base, pair.rec.code)], None)])
    for who, bad in (("the original", a), ("the recovered C's build", b)):
        if bad:
            return decode_check.reason(bad, who)
    return ""


def check_candidate(ctx: CheckContext, rep: FunctionReport, rnd: int, request: ScribeRequest,
                    result: ScribeResult, code: bytes, callee_sigs: dict[int, Signature],
                    event: Callable[[str], Any] = lambda _e: None, original_prototype: str = "",
                    phase: Callable[[str], Any] = lambda _p: None) -> Check:
    """_check_candidate within one time budget for the whole check (G17, checkbudget): rep.budget says what it
    spent and whether it ran out."""
    clock = checkbudget.Clock(ctx.options.check_budget_s)
    with checkbudget.active(clock):
        chk = _check_candidate(ctx, rep, rnd, request, result, code, callee_sigs, event, original_prototype, phase)
    rep.budget = clock.summary() if clock.limit is not None else None
    if clock.ran_out or clock.cut:
        note = clock.text() if clock.ran_out else f"{', '.join(clock.cut)} stopped to keep time for the rest " \
            f"of the check ({checkbudget.ENV})"
        if rep.detail and note not in rep.detail:
            rep.detail += f"; {note}"
    if clock.mem_out:
        note = (f"{', '.join(clock.mem_out)} stopped at the prover's memory limit "
                f"({clock.mem_limit // 2**20} MB of z3 memory; {checkbudget.MEM_ENV} raises it)")
        if rep.detail and note not in rep.detail:
            rep.detail += f"; {note}"
    return chk


def test_reserve(limit: float | None) -> float:
    """CPU seconds of a check's budget the prover may not spend: random testing's (checkbudget.TEST_SHARE)."""
    if limit is None:
        return 0.0
    return max(checkbudget.TEST_SHARE * limit, min(checkbudget.MIN_TEST_S, limit / 2))


def _check_candidate(ctx: CheckContext, rep: FunctionReport, rnd: int, request: ScribeRequest,
                     result: ScribeResult, code: bytes, callee_sigs: dict[int, Signature],
                     event: Callable[[str], Any] = lambda _e: None, original_prototype: str = "",
                     phase: Callable[[str], Any] = lambda _p: None) -> Check:
    """Lint, recompile, read the C's ABI facts from clang's IR, prove (policy U3), then replay the
    counterexample or fuzz, for one candidate `result`. Fills in `rep` (signature, abi, prover,
    counterexample, fuzz, rounds, and on success verdict, label, assumes, detail and the certificate text).
    `callee_sigs`: what is known about each callee (its own recovered C's signature, else Ghidra's prototype);
    `original_prototype`: Ghidra's prototype of the original function. `event` receives persona events;
    `phase` is told "compile", "prove" and "fuzz" as each starts (MCP progress)."""
    problems = lint(request, result)
    if problems:
        return _reject(rep, rnd, problems)
    pinned = {c.name: c.address for c in request.callees}
    pinned.update(result.pinned(request))
    unsupported = ""
    work = ctx.work / f"{rep.entry:x}-{rnd}"
    phase("compile")
    try:
        rec = build.recompile(result.c_source, result.name, ctx.image.arch, pinned,
                              workdir=work, base=ctx.base, abi=ctx.abi)
    except build.Unsupported as e:
        # Built, but not the way the original's ABI lays these arguments out: no proof, testing only.
        rec, unsupported = e.rec, e.reason
    except build.BuildError as e:
        # The log is already filtered (build.filter_log); report.json keeps only its error lines.
        rep.rounds.append(Round(rnd, "build", "build error", f"{e.msg}\n{build.summarize_log(e.log)}".strip()))
        return Check(False, "build error", f"BUILD ERROR: {e.msg}.\n{e.log}".strip(),
                     build_log=f"{e.msg}\n{e.log}".strip())

    # A literal address would make the proof hold only at the original's load address (BINFMT-REVIEW F5).
    try:
        literal = address_literal_problems(ctx.image, rep.entry, code, result.c_source, rec)
    except Exception:  # noqa: BLE001 - a lifting failure in this check must not hide the C's other problems
        literal = []
    if literal:
        return _reject(rep, rnd, literal, "proving")

    helpers = helper_functions(rec, result.name)
    if helpers:
        return _reject(rep, rnd, [helper_text(helpers, result.name)], "proving")

    # What the prover compares comes from clang's IR of this C, never from the prototype text; the prototype
    # field (what callers will be shown) must say the same as the definition.
    try:
        facts = abi_facts.facts_of(result.c_source, result.name, ctx.image.arch, ctx.abi, result.prototype,
                                   workdir=work / "facts", ir=rec.ir)
    except build.BuildError as e:
        log = build.summarize_log(e.log)
        return _reject(rep, rnd, [f"the prototype field {result.prototype!r} does not compile as a declaration "
                                  f"after your C (it must use only types the C defines): {log}"], "proving")
    except (abi_facts.FactsError, cproto.PrototypeError) as e:
        return _reject(rep, rnd, [f"could not read the function's ABI from the compiled C: {e}"], "proving")
    wrong = abi_facts.mismatches(facts.claimed, facts.definition)
    if wrong:
        return _reject(rep, rnd, wrong + ["make the prototype field the exact head of the definition in c_source"],
                       "proving")
    plan = make_plan(ctx, facts, pinned, callee_sigs, result.prototype, original_prototype)
    rep.signature = signature_dict(plan.sig)
    rep.abi = abi_facts.summary(facts, plan.reasons)
    unreadable = getattr(ctx.return_use, "unreadable", None)
    why = unreadable(rep.entry) if unreadable is not None else ""
    if why:
        # The checks below of the return type against the callers' code rest on reading that code; some of it
        # LLVM decodes otherwise (decode-check-review.md F2: a read of the result hidden in a doubled-0x66
        # immediate). No repair of the C changes that.
        rep.rounds.append(Round(rnd, "prove", UNKNOWN, why))
        rep.verdict, rep.detail = UNKNOWN, f"not proven or tested: the return type can't be checked against " \
            f"the callers in the original binary ({why})"
        return Check(True)
    if facts.definition.ret.cls == "none" and ctx.return_use is not None:
        # A `void` function's return register is compared only under U3's first attempt, and a labelled proof
        # may drop it. Reject void when callers in the original read the return register.
        use = ctx.return_use(rep.entry)
        if use.width:
            sites = ", ".join(f"{a:#x}" for a in use.readers[:5])
            return _reject(rep, rnd, [
                f"the prototype returns void, but callers in the original binary read {use.width} "
                f"byte(s) of the return register after calling this function (call sites: {sites}). "
                f"The function returns a value: declare a return type of that width "
                f"(4 bytes: int/uint32_t; 8 bytes: long/uint64_t/a pointer) and return it."], "proving")
    second = getattr(ctx.return_use, "second", None)
    reg2 = ctx.image.arch.ret_reg2
    if second is not None and reg2 and plan.sig.ret_bytes <= 8 and not plan.sig.sret:
        # Only the first result register is compared for a result of 8 bytes or less (signature review 9 F1):
        # reject the type when callers in the original read the second one, where a 9-16 byte result's upper
        # half comes back.
        use = second(rep.entry)
        if use.width:
            sites = ", ".join(f"{a:#x}" for a in use.readers[:5])
            return _reject(rep, rnd, [
                f"the prototype returns {plan.sig.ret_bytes} byte(s), but callers in the original binary read "
                f"{reg2} after calling this function (call sites: {sites}), where the second half of a 9-16 byte "
                f"result comes back. The function returns more: declare a 16-byte return type (__int128, or a "
                f"struct of two 8-byte fields) and return all of it."], "proving")

    phase("prove")
    if unsupported or plan.reasons:
        # No proof: differential testing only, with callees compared as before (their known signatures). A
        # layout the prover can't model is one the emulator's comparison can't read either.
        res = equiv.Result(equiv.UNSUPPORTED, unsupported or "; ".join(plan.reasons))
        proof = Proof(res, verify.Pair(ctx.image, rep.entry, code, rec, plan.sig, callee_sigs, result.name,
                                       verify.float_layout(facts, ctx.image.arch, pinned, plan.reasons),
                                       listed=ctx.listed))
        if any(r.startswith(_GHIDRA_FLOATS) for r in plan.reasons):
            # The C has floats where Ghidra's view of the original has an integer result (source-holes review
            # S2): random testing compares the C's float registers, which neither version may touch, so it
            # watches the integer result register Ghidra names too.
            proof.pair.watch_ret = _ghidra_int_ret(original_prototype)
    else:
        clock = checkbudget.current()
        with clock.keep(test_reserve(clock.limit), "the prover"):
            proof = prove_u3(ctx, rep, code, rec, plan, result.name)
        if proof.res.placed:            # right only where drdoom links the C's own objects (A16): a mistake
            return _reject(rep, rnd, [proof.res.placed], "accepting the proof")
        refuted = _refuted_return_label(ctx, rep.entry, plan, proof)
        if refuted:
            return _reject(rep, rnd, [refuted], "accepting the proof")
    res, pair = proof.res, proof.pair
    # The label texts of the declared types random testing may fall back to (verify.Pair.relax_labels).
    pair.ret_type, pair.callee_names = plan.ret_type, dict(plan.names)
    if res.relaxed:                   # what equiv itself left out on a declaration's word: labelled like U3's
        # equiv names a callee by its address ("fargs"): the C's name for it reads better.
        def named(text: str) -> str:
            return re.sub(r"0x[0-9a-f]+", lambda m: shown_callee(plan, int(m.group(0), 16)), text)
        relaxed = [named(a) for a in res.relaxed]
        proof.assumes = proof.assumes + [a for a in relaxed if a not in proof.assumes]
        # (An A17 line is written as the certificate's own A17 header line says it (equiv.a17_header_line),
        # addresses and all: recheck pairs the two.)
        proof.header = proof.header + [f"; ASSUMES (not checked): {ln if ln.startswith('A17: ') else named(ln)}"
                                       for ln in res.relaxed_detail]
    rep.prover = _prover_dict(res)
    if proof.full is not None:
        rep.prover["full_width"] = {"verdict": proof.full.verdict, "reason": proof.full.reason}
        kinds = _relaxable(proof.full.reason) if proof.full.verdict == equiv.COUNTEREXAMPLE else None
        if kinds:
            # Read alone, "COUNTEREXAMPLE" there looks like a difference the verdict ignores (coverage gap G9): it
            # is the first pass, which compares more than the declared types define.
            rep.prover["full_width"]["note"] = (
                "the first pass, comparing the whole return register and every call argument register at full "
                "width (more than the declared types define); the parts it found differing: "
                + " and ".join(sorted({"ret": "the return value", "args": "call arguments"}[k] for k in kinds)))

    if proof.frame_temps:
        rep.prover["frame_temporaries"] = proof.frame_temps
    if res.verdict == equiv.COUNTEREXAMPLE and not proof.frame_temps:
        event(Events.counterexample)
        rr = pair.replay_report(res.counterexample)
        rep.counterexample = {"source": "prover", "differs": res.reason, "replayed": bool(rr.diffs),
                              "replay": rr.diffs, "replay_conclusive": rr.conclusive, "replay_reason": rr.reason}
        rep.rounds.append(Round(rnd, "prove", equiv.COUNTEREXAMPLE, res.reason))
        return Check(False, "counterexample", counterexample_feedback(pair, res, rr))

    if res.verdict in (equiv.PROVEN, equiv.BOUNDED):
        phase("fuzz")
        fz = pair.fuzz(ctx.options.fuzz_proven, temp_blind=proof.temps_assumed)
        rep.fuzz = fz.to_dict()
        if not fz.ok and res.verdict == equiv.BOUNDED and not fz.within_bound(res.bound):
            # Inputs past the loop bound are outside the proof, so a difference there is a real one. (One whose
            # iteration count wasn't measured is treated the same: it can't be placed inside the bound.)
            event(Events.counterexample)
            rep.counterexample = {"source": "fuzz", "differs": "; ".join(fz.failure), "replayed": True,
                                  "replay": fz.failure}
            rep.rounds.append(Round(rnd, "fuzz", COUNTEREXAMPLE, "; ".join(fz.failure)))
            return Check(False, "counterexample", fuzz_feedback(pair, fz, res))
        if not fz.ok:
            rep.verdict = PROVER_BUG
            if res.verdict == equiv.BOUNDED:
                rep.detail = (f"the prover said BOUNDED (K={res.bound}) but random testing found a difference "
                              f"inside the loop bound (no instruction of the original ran more than "
                              f"{fz.max_visits[0]} times; "
                              f"the proof covers up to {res.bound + 1}): " + "; ".join(fz.failure))
            else:
                rep.detail = ("the prover said PROVEN but random testing found a difference: "
                              + "; ".join(fz.failure))
            rep.rounds.append(Round(rnd, "fuzz", PROVER_BUG, rep.detail))
            return Check(True)
        verdict = res.verdict
        if proof.assumes:
            verdict = PROVEN_ASSUMING if res.verdict == equiv.PROVEN else BOUNDED_ASSUMING
            rep.prover["verdict"] = verdict
            rep.prover["assumes"] = list(proof.assumes)
        rep.verdict, rep.counterexample = verdict, None
        rep.assumes = list(proof.assumes)
        rep.label = verdict_text(rep) if proof.assumes else ""      # with K for BOUNDED_ASSUMING
        rep.certificate = _with_header(res.smt2, proof.header)
        rep.certificate_extra = certificate_extra(res, proof.header)
        if "(assumption A16)" in (res.smt2 or ""):
            rep.certificate_extra.update(build_files(proof.pair))
        rep.detail = (f"assumes {'; '.join(proof.assumes)}; " if proof.assumes else "") + \
            (f"{contract.bounded_text(res.bound)}; " if res.verdict == equiv.BOUNDED else "") + \
            runs_agree_text(fz, cross_check=True) + \
            (f"; {fz.refused} of {fz.runs} reached code the prover refuses to take for a C function, which random "
             f"testing does not run ({fz.refused_detail})" if fz.refused and fz.conclusive else "") + \
            (f", {rnd} repair(s)" if rnd else "")
        rep.rounds.append(Round(rnd, "prove", verdict))
        return Check(True)

    # UNKNOWN (e.g. solver timeout), UNSUPPORTED, LOOP: no proof; fall back to differential testing.
    if res.verdict == equiv.UNKNOWN:
        event(Events.solver_timeout)
    # A counterexample in frame temporaries only is not one the agent was sent (mcp_server counts those rounds).
    rep.rounds.append(Round(rnd, "prove", res.verdict + (" (frame temporaries only)" if proof.frame_temps else ""),
                            res.reason))
    # Unicorn runs the encodings SLEIGH misreads the way SLEIGH reads them (the VEX forms of red team F6), so
    # random testing would only check the same reading; no repair of the C changes the original's bytes. The
    # code testing runs is checked here whatever the prover refused for (decode-check-review.md F3: fnstcw first).
    misread = res.reason if res.verdict == equiv.UNSUPPORTED and res.reason.startswith(decode_check.REASON) \
        else _misread_for_testing(pair)
    if misread:
        rep.verdict, rep.detail = UNKNOWN, f"prover {res.verdict} ({res.reason}); not tested: random testing " \
            f"runs the code as Ghidra reads it" + ("" if misread == res.reason else f" ({misread})")
        return Check(True)
    phase("fuzz")
    fz = pair.fuzz(ctx.options.fuzz_tested, exit_kind_blind=True, refused_blind=True, temp_blind=True)
    if fz.ok and proof.frame_temps and replay.SKIP_FRAME_TEMP not in fz.skipped:
        # The prover's counterexample differed in those bytes, whether or not a random run did.
        fz.skipped.append(replay.SKIP_FRAME_TEMP)
        fz.assumes.append(verify.SKIP_LABELS[replay.SKIP_FRAME_TEMP])
    rep.fuzz = fz.to_dict()
    if not fz.ok:
        event(Events.counterexample)
        rep.counterexample = {"source": "fuzz", "differs": "; ".join(fz.failure), "replayed": True,
                              "replay": fz.failure}
        rep.rounds.append(Round(rnd, "fuzz", COUNTEREXAMPLE, "; ".join(fz.failure)))
        return Check(False, "counterexample", fuzz_feedback(pair, fz, res))
    if fz.relaxed:
        # The test fell back to declared types (policy U3, as prove_u3): the return width is checked against
        # the original's callers as a proof's is.
        proof.relaxed = set(fz.relaxed)
        before = list(proof.assumes)
        refuted = _refuted_return_label(ctx, rep.entry, plan, proof, tested=True)
        if refuted:
            return _reject(rep, rnd, [refuted], "accepting the test")
        fz.assumes = fz.assumes + [a for a in proof.assumes if a not in before and a not in fz.assumes]
    why = f"prover {res.verdict}" + (f" ({res.reason})" if res.reason else "")
    if proof.frame_temps:
        why = (f"prover COUNTEREXAMPLE only in a stack-frame slot below everything a callee is pointed at, where "
               f"compilers keep temporaries ({proof.frame_temps.split(' (')[0]})")
    rep.counterexample = None
    agree = runs_agree_text(fz)
    # Values the comparison left out that differed between the versions (verify.FuzzReport.assumes): the
    # verdict rests on them as a labelled proof does, so it says so.
    labels = f"; assumes {'; '.join(fz.assumes)}" if fz.assumes else ""
    # Machine state (red team merge-3 F1): the emulator runs the code as the kernel, with no system calls and
    # its own CPU's ids, so random testing can't stand in for the proof the prover refused for it.
    refused_state, one_machine = _machine_refusal(ctx.image.arch, res)
    system = refused_state or pair.system_instruction()
    if system:
        rep.fuzz["system"] = system
        if not refused_state:       # "<side>: <instruction> at <address>: <why>" (replay.machine_instruction)
            one_machine = next((w for w in replay.ONE_MACHINE if system.endswith(w)), "")
            if one_machine:
                system = system[:-len(one_machine) - 2]
        if one_machine:
            # Red team merge-4 F4: the emulator is one of the machines that disagree on the instruction.
            what = "that differs between machines" if refused_state else \
                f"the code runs an instruction that differs between machines ({system})"
            tail = f"{what}, which random testing can't test: the emulator is one of them ({one_machine})"
        else:
            what = ("that is machine state, which" if refused_state else
                    f"the code runs a system instruction ({system}), which")
            tail = f"{what} random testing can't test: the emulator runs code as the kernel, with its own CPU's values"
        rep.verdict, rep.detail = UNKNOWN, f"{why}; {agree}, but {tail}{labels}"
    elif fz.machine:
        rep.verdict, rep.detail = UNKNOWN, (f"{why}; {agree}, but in {fz.machine} of {fz.runs} runs random testing "
                                            f"reached a system instruction, which it can't test "
                                            f"({fz.machine_detail}){labels}")
    elif fz.runaway and fz.ok and fz.conclusive >= verify.MIN_CONCLUSIVE:
        rep.verdict, rep.detail = UNKNOWN, (f"{why}; {agree}, but in {fz.runaway} of {fz.runs} runs one version "
                                            f"stopped at the page cap and the other did not ({fz.runaway_detail}): "
                                            f"it may run away writing memory{labels}")
    elif fz.enough:
        rep.verdict, rep.detail = TESTED, f"{why}; {agree}{labels}"
    elif fz.float_blind:
        rep.verdict, rep.detail = UNKNOWN, f"{why}; {agree}, but {fz.float_blind}{labels}"
    elif fz.refused:
        # Random testing modelled that code as a callee and never ran it (review F3): it tested nothing there.
        rep.verdict, rep.detail = UNKNOWN, (f"{why}; {agree}, but in {fz.refused} of {fz.runs} runs random testing "
                                            "reached code the prover refused to take for a C function, which it "
                                            f"does not run ({fz.refused_detail}){labels}")
    else:
        rep.verdict, rep.detail = UNKNOWN, (f"{why}; {agree}; at least {verify.MIN_CONCLUSIVE} are needed"
                                            + inconclusive_text(fz.inconclusive) + labels)
    rep.assumes = list(fz.assumes)
    rep.label = verdict_text(rep) if fz.assumes else ""
    return Check(True)


# The prover's refusals of machine state: a system register read or written (symex), the CALLOTHER of an
# instruction it does not model, with the instruction's disassembly last (symex: "CALLOTHER <op> at <address>
# (<instruction>)"; sleigh_fixes' "drdoom_refused: <why>" is one), and return-address signing that does not pair
# up (symex._PAC_NO, in each of its refusals).
_SYSTEM_REGISTER = "a system register"
_CALLOTHER_AT = re.compile(r"CALLOTHER .* at 0x[0-9a-f]+ \(([^()]*(?:\([^()]*\))?[^()]*)\)$")


def machine_refusal(arch, res: equiv.Result) -> str:
    """The prover's reason when it refused machine state, else "": a system register (a counter, an id, a
    status or control register), an instruction that is a system call, a privileged instruction or a read
    of machine state, or one that machines run differently (replay.machine_reason), or return-address signing
    that does not pair up. Random testing can't stand in for such a proof: it runs the code in an emulator that
    runs it as the kernel (red team merge-3 F1), on a machine that is one of those that disagree (merge-4 F4)."""
    return _machine_refusal(arch, res)[0]


def _machine_refusal(arch, res: equiv.Result) -> tuple[str, str]:
    """(machine_refusal, why the emulator is one of the machines that disagree on it (replay.ONE_MACHINE), or
    "" when it is machine state the emulator runs as the kernel)."""
    if res.verdict != equiv.UNSUPPORTED or not res.reason:
        return "", ""
    if symex._PAC_NO in res.reason:
        return res.reason, replay.PAC_RETURN
    if _SYSTEM_REGISTER in res.reason:
        return res.reason, ""
    m = _CALLOTHER_AT.search(res.reason)
    if m:
        mnem, _, body = m.group(1).strip().partition(" ")
        why = replay.machine_reason(arch.name, mnem, body.strip())
        if why:
            return res.reason, why if why in replay.ONE_MACHINE else ""
    return "", ""


def inconclusive_text(inconclusive: dict[str, int]) -> str:
    """"; the other runs said nothing: <reason> (<runs>), ..." from FuzzReport.inconclusive, most runs first."""
    if not inconclusive:
        return ""
    parts = sorted(inconclusive.items(), key=lambda kv: -kv[1])
    return "; the other runs said nothing: " + ", ".join(f"{why} ({n})" for why, n in parts)


def runs_agree_text(fz: verify.FuzzReport, cross_check: bool = False) -> str:
    """"<n> of <runs> random runs ran to completion and agree" for FuzzReport `fz`, never "agree" when no run was
    conclusive (red team residuals F4: a PROVEN read "0 of 200 random runs ran to completion and agree" when every
    run was refused). cross_check (a PROVEN or BOUNDED's cross-check, where nothing else gives the reason): then
    that random testing could not cross-check it, and why."""
    cut = f" (the check's time budget stopped random testing after {fz.runs} of {fz.planned} runs)" \
        if fz.planned else ""
    if fz.conclusive == 0:
        none = f"0 of {fz.runs} random runs ran to completion{cut}"
        if not cross_check:
            return none
        if fz.refused and fz.refused_detail:
            why = (f"{fz.refused} reached code the prover refuses to take for a C function, which random testing "
                   f"does not run: {fz.refused_detail}")
        else:
            why = inconclusive_text(fz.inconclusive).removeprefix("; the other runs said nothing: ") or "no run"
        return f"random testing could not cross-check it: {none} ({why})"
    small = f" ({fz.small} of them with small values in memory)" if fz.small else ""
    return f"{fz.conclusive} of {fz.runs} random runs ran to completion and agree{small}{cut}"


# ------------------------------------------------------------------------------------- the run

class Pipeline:
    def __init__(self, binary: Path, out_dir: Path | OutDir, scribe: ScribeLike, output: Output, *,
                 analyze: Callable[[Path], dict[int, DecompiledFunction]] | None = None,
                 options: Options | None = None):
        self.binary = Path(binary)
        # A plain path is one the user chose; the CLI's default (./drdoom-out/<binary>) comes as an OutDir.
        self.outdir = out_dir if isinstance(out_dir, OutDir) else OutDir.trusted(out_dir)
        self.out_dir = self.outdir.path
        self.scribe = scribe
        self.out = output
        self.analyze = analyze or (lambda b: _decompile.analyze(b))
        self.opt = options or Options()
        self.recovered: dict[int, tuple[str, str]] = {}      # entry -> (name, prototype)
        self.sigs: dict[int, Signature] = {}                 # entry -> recovered signature
        self._files: set[str] = set()

    def run(self, functions: Sequence[str] = ()) -> RunReport:
        """Prove `functions` (default: all), holding the output folder's lock (outdir.LOCK_FILE, the one the MCP
        server's sessions take) for the whole run: two runs or sessions in one folder would overwrite each
        other's files and report.json."""
        try:
            lock = self.outdir.lock(outdir.LOCK_FILE, f"drdoom cli: {_scribe.shown_name(self.binary.name, 0)}\n"
                                    f"pid {os.getpid()}\n")
        except outdir.OutputLocked as e:
            raise PipelineError(f"the output folder {e.path} is in use by another drdoom session ({e.holder}). "
                                "Choose another output folder (--out), or wait for that session to end.") from None
        except OutputError as e:
            raise PipelineError(str(e)) from None
        try:
            return self._run(functions)
        finally:
            os.close(lock)

    def _run(self, functions: Sequence[str]) -> RunReport:
        t0 = time.monotonic()
        try:
            image = binfmt.load(self.binary)
        except Exception as e:  # noqa: BLE001 - lief raises many kinds
            raise PipelineError(f"could not read {self.binary}: {e}") from e
        self.image = image
        self.base = build.recompile_base(image)
        try:
            self.outdir.ensure()
        except OutputError as e:
            raise PipelineError(str(e)) from None
        self.out.persona(Events.run_start, target=self.binary.name)
        try:
            self.funcs = self.analyze(self.binary)
        except _decompile.AnalysisTimeout as e:
            raise PipelineError(str(e)) from None
        wanted = set(select(self.funcs, image, functions))
        order = [e for e in _decompile.call_graph_order(self.funcs) if e in wanted]
        if self.opt.max_functions and len(order) > self.opt.max_functions:
            raise PipelineError(
                f"{self.binary.name}: {len(order)} functions to prove, more than the limit of "
                f"{self.opt.max_functions} (each can take up to {self.opt.max_repairs + 1} API calls). Pick "
                f"functions with --function NAME, or raise the limit with --max-functions {len(order)} "
                "(0 = no limit).")
        report = RunReport(str(self.binary), image.arch.name, getattr(self.scribe, "model", ""),
                           getattr(self.scribe, "effort", None), str(self.out_dir))
        self.record = build_record(image.arch, contract.abi_of(image))
        report.build = {**self.record, "loop_bound": self.opt.loop_bound}
        report.unlisted_code = _gaps.unlisted(self.binary, image, self.funcs)
        self.out.plan_rare(self.funcs[e].name for e in order)
        with tempfile.TemporaryDirectory(prefix="drdoom-work-") as work:
            self.work = Path(work)
            for i, entry in enumerate(order, 1):
                f = self.funcs[entry]
                self.out.persona(Events.function_start, name=f.name)
                n0 = len(self.scribe.calls)
                try:
                    rep = self.prove_function(f)
                except Exception as e:  # noqa: BLE001 - one function's crash must not end the run
                    rep = FunctionReport(f.entry, f.name, verdict=FAILED,
                                         detail=f"internal error: {type(e).__name__}: {e}")
                    self.out.error(f"{f.name}: {rep.detail}")
                calls = self.scribe.calls[n0:]
                rep.cost_usd = sum(c.cost_usd for c in calls)
                rep.tokens = _tokens(calls)
                report.functions.append(rep)
                self._persona_for(rep)
                if rep.verdict == PROVER_BUG:
                    self.out.error(f"PROVER BUG in {rep.orig_name}: {rep.detail}")
                self.out.verdict(i, len(order), rep.orig_name, rep.name, rep.verdict, rep.detail,
                                 cost_usd=sum(c.cost_usd for c in self.scribe.calls))
                report.seconds = time.monotonic() - t0
                self._write_report(report)
        report.seconds = time.monotonic() - t0
        self._write_report(report)
        self.out.persona(Events.run_summary)
        return report

    def _persona_for(self, rep: FunctionReport) -> None:
        if rep.verdict in (PROVEN, PROVEN_ASSUMING):
            self.out.persona(Events.proven)
        elif rep.verdict in (BOUNDED, BOUNDED_ASSUMING):
            self.out.persona(Events.bounded)
        elif rep.verdict == TESTED:
            self.out.persona(Events.tested)
        elif rep.verdict == UNKNOWN and rep.prover and rep.prover["verdict"] in (equiv.UNSUPPORTED, equiv.LOOP):
            self.out.persona(Events.unsupported)

    def _write_report(self, report: RunReport) -> None:
        self.outdir.write_text("report.json", json.dumps(report.to_dict(), indent=2, default=str) + "\n")

    def _file_stem(self, name: str, entry: int) -> str:
        """A stem no other function of this run has: `name`, else `name_<entry>`, `name_<entry>_2`, ..."""
        base = outdir.file_stem(name)
        stem, i = base, 1
        while stem.casefold() in self._files:   # Decode.c and decode.c are one file on a case-insensitive volume
            i += 1
            stem = f"{base}_{entry:x}" if i == 2 else f"{base}_{entry:x}_{i - 1}"
        self._files.add(stem.casefold())
        return stem

    # -- one function ----------------------------------------------------------------------

    def prove_function(self, f: DecompiledFunction) -> FunctionReport:
        rep = FunctionReport(f.entry, f.name)
        callees = self._callees(f)
        callee_sigs = {c.address: self._callee_sig(c) for c in callees}
        request = build_request(self.image.arch.name, f, callees, self.image)
        code = function_code(self.image, f)
        result: ScribeResult | None = None
        feedback = ""
        last_kind = ""
        for rnd in range(self.opt.max_repairs + 1):
            try:
                if rnd == 0:
                    result = self.scribe.recover(request)
                else:
                    self.out.repair_stage(rnd, self.opt.max_repairs)
                    self.out.persona(Events.repair_round, round=rnd)
                    result = self.scribe.repair(request, result, feedback)
            except ScribeRefusal as e:
                rep.verdict, rep.detail = REFUSED, str(e)
                break
            except ScribeError as e:
                if getattr(e, "status_code", None) == 429:
                    self.out.persona(Events.rate_limited)
                rep.verdict, rep.detail = FAILED, f"{type(e).__name__}: {e}"
                break
            rep.attempts, rep.repairs = rnd + 1, rnd
            rep.name, rep.prototype, rep.model, rep.notes = result.name, result.prototype, result.model, result.notes
            done, last_kind, feedback = self._evaluate(rep, rnd, request, result, code, callee_sigs)
            if done:
                break
        else:
            # Out of repair rounds with a problem still open.
            if last_kind == "counterexample":
                rep.verdict = COUNTEREXAMPLE
                rep.detail = (f"differs in {rep.counterexample.get('differs') or 'behaviour'}; "
                              f"gave up after {rep.repairs} repairs")
            else:
                rep.verdict = {"lint": REJECTED, "build error": BUILD_ERROR}.get(last_kind, FAILED)
                rep.detail = f"{last_kind} after {rep.repairs} repairs: {rep.rounds[-1].detail[:200]}"
        if result is not None:
            self._save(rep, f, result)
        return rep

    def _callees(self, f: DecompiledFunction) -> list[Callee]:
        out, names = [], set()
        for addr, gname in f.callees:
            c = callee_info(addr, self.funcs, self.recovered, gname)
            if c.name in names:                       # two callees recovered under one name
                new = f"{c.name}_{addr:x}"
                c = dataclasses.replace(c, name=new, prototype=cproto.rename(c.prototype, new))
            names.add(c.name)
            out.append(c)
        return out

    def _callee_sig(self, c: Callee) -> Signature:
        """What calls to callee c are compared at: the signature of its proven C (self.sigs), else Ghidra's
        prototype. A recovered prototype whose C was not proven is not used (review H5): c carries it for the
        scribe only. It can still make the call more conservative: a floating-point value in it counts."""
        if c.address in self.sigs:
            return self.sigs[c.address]
        ghidra = callee_info(c.address, self.funcs, {}, c.name).prototype
        try:
            sig = cproto.parse_prototype(ghidra)
        except cproto.PrototypeError:
            sig = Signature(8, [8] * len(self.image.arch.arg_regs))
        if c.prototype != ghidra and not sig.has_float:
            try:
                if cproto.parse_prototype(c.prototype).has_float:
                    sig = dataclasses.replace(sig, has_float=True)
            except cproto.PrototypeError:
                pass
        return sig

    def _evaluate(self, rep: FunctionReport, rnd: int, request: ScribeRequest, result: ScribeResult,
                  code: bytes, callee_sigs: dict[int, Signature]) -> tuple[bool, str, str]:
        """(done, kind of problem, repair feedback) for one scribe answer; fills in `rep`."""
        if getattr(self, "_ret_use", None) is None:
            self._ret_use = return_use_lookup(self.image, self.funcs)
        ctx = CheckContext(self.image, self.base, self.work, self.opt, self._ret_use,
                           contract.abi_of(self.image), listed_functions(self.funcs))
        f = self.funcs.get(rep.entry)
        c = check_candidate(ctx, rep, rnd, request, result, code, callee_sigs, event=self.out.persona,
                            original_prototype=getattr(f, "signature", "") or "")
        return c.done, c.kind, c.feedback

    def _save(self, rep: FunctionReport, f: DecompiledFunction, result: ScribeResult) -> None:
        stem = self._file_stem(result.name or f.name, f.entry)
        header = c_header(rep.verdict, result.name, f.name, f.entry, rep, stem)
        sub = None if rep.verdict in ACCEPTED else ATTEMPTS
        rep.c_file = str(self.outdir.write_text(f"{stem}.c", header + result.c_source.rstrip() + "\n", sub=sub))
        if rep.certificate:
            cert = write_certificate(rep, self.outdir, stem, getattr(self, "record", None), result.c_source)
            rep.detail = f"certificate {cert.name}; {rep.detail}"
        # Callers get this function's recovered name and prototype, even when it isn't proven; they compare
        # their calls to it at the signature its C compiled to only when it is proven (caller_signature).
        try:
            if cproto.prototype_name(result.prototype) == result.name:
                sig = caller_signature(rep)
                if sig is not None:
                    self.sigs[f.entry] = sig
                self.recovered[f.entry] = (result.name, result.prototype)
        except cproto.PrototypeError:
            pass


def run(binary: Path, out_dir: Path | OutDir, scribe: ScribeLike, output: Output, *, functions: Sequence[str] = (),
        analyze: Callable[[Path], dict[int, DecompiledFunction]] | None = None,
        options: Options | None = None) -> RunReport:
    """Prove `functions` (default: all) of `binary`; see the module docstring."""
    p = Pipeline(binary, out_dir, scribe, output, analyze=analyze, options=options)
    report = p.run(functions)
    output.summary(report.counts, cost_usd=report.cost_usd, tokens=report.tokens)
    output.warning(_gaps.warning(report.unlisted_code))
    return report
