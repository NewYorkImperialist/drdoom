"""The `drdoom prove` pipeline: decompile, recover C with Claude, recompile, prove, repair.

For each function, callees first (so callers see their callees' recovered names and prototypes):

  1. Ghidra output -> `ScribeRequest` -> `Scribe.recover`.
  2. Local lint (`scribe.check`, plus a parseable prototype); problems -> repair.
  3. Recompile pinned to the original's addresses; a build error -> repair with the compiler log.
  4. `equiv.check` against the original bytes.
       COUNTEREXAMPLE: replay it concretely, send the replayed difference back -> repair.
       PROVEN: fuzz both versions; any difference is a prover bug, reported as PROVER_BUG (never PROVEN).
       BOUNDED (loops, proven up to the loop bound): fuzz too; a difference is past the bound -> repair.
       UNKNOWN / UNSUPPORTED / LOOP: differential fuzzing -> TESTED (a difference -> repair).
  At most `Options.max_repairs` repair rounds per function.

Verdicts: PROVEN, BOUNDED, TESTED, UNKNOWN (no proof and fuzzing inconclusive), COUNTEREXAMPLE (gave up with a
known difference), FAILED (never built, or an API/schema error), REFUSED (Claude declined), PROVER_BUG.

Outputs in `out_dir` (an `outdir.OutDir`: no writes through symlinks, atomic replace): `<name>.c` per
accepted function (PROVEN, BOUNDED, TESTED, UNKNOWN), `attempts/<name>.c` for the rest, a `<name>.smt2`
certificate per PROVEN or BOUNDED function, and `report.json`.
"""

from __future__ import annotations

import json
import re
import tempfile
import time
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Any, Callable, Protocol, Sequence

from drdoom import binfmt, build, contract, cproto, equiv, outdir, retuse, verify
from drdoom import decompile as _decompile
from drdoom import scribe as _scribe
from drdoom.decompile import DecompiledFunction
from drdoom.outdir import OutDir, OutputError
from drdoom.persona import Events, Output
from drdoom.scribe import (Callee, CallUsage, DataRef, ScribeError, ScribeRefusal, ScribeRequest,
                           ScribeResult, StringRef)
from drdoom.symex import Signature

PROVEN, BOUNDED, TESTED, UNKNOWN, COUNTEREXAMPLE, FAILED, REFUSED, PROVER_BUG = (
    "PROVEN", "BOUNDED", "TESTED", "UNKNOWN", "COUNTEREXAMPLE", "FAILED", "REFUSED", "PROVER_BUG")
VERDICTS = (PROVEN, BOUNDED, TESTED, UNKNOWN, COUNTEREXAMPLE, FAILED, REFUSED, PROVER_BUG)
MAX_C_SOURCE = 256 << 10        # characters of C for one function's translation unit
ACCEPTED = (PROVEN, BOUNDED, TESTED, UNKNOWN)    # written as <name>.c; anything else goes to attempts/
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
    timeout_ms: int = 60000           # solver timeout per equivalence check
    fuzz_proven: int = 200            # random runs cross-checking a PROVEN verdict
    fuzz_tested: int = 500            # random runs of differential testing when there is no proof
    loop_bound: int = equiv.DEFAULT_LOOP_BOUND   # K for BOUNDED proofs of loops (0: loop-free only)
    max_functions: int = 200          # a CLI run refuses more (each can take 4 API calls); 0 = no limit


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
    signature: dict | None = None     # the widths the proof is about (from the recovered prototype)
    verdict: str = FAILED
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
    # PROVEN via the normaliser: {".original.smt2": ..., ".lemmas.smt2": ...} (text, then file paths)
    certificate_extra: dict[str, str] = field(default_factory=dict)
    notes: str = ""
    rounds: list[Round] = field(default_factory=list)

    def to_dict(self) -> dict[str, Any]:
        d = asdict(self)
        d["entry"] = f"{self.entry:#x}"
        return d


CERT_SUFFIXES = (".smt2", ".original.smt2", ".lemmas.smt2")


def certificate_extra(res: equiv.Result) -> dict[str, str]:
    out = {}
    if res.original_smt2:
        out[".original.smt2"] = res.original_smt2
    if res.lemmas_smt2:
        out[".lemmas.smt2"] = res.lemmas_smt2
    return out


def write_certificate(rep: FunctionReport, out: OutDir, stem: str) -> Path:
    """Write rep's certificate to <stem>.smt2 in `out` and its companions next to it; keep the paths in rep."""
    cert = out.write_text(f"{stem}.smt2", rep.certificate)
    rep.certificate = str(cert)
    for suffix in CERT_SUFFIXES[1:]:
        text = rep.certificate_extra.get(suffix)
        if text is None:
            out.unlink(stem + suffix)
        else:
            rep.certificate_extra[suffix] = str(out.write_text(stem + suffix, text))
    return cert


def c_header(verdict: str, name: str, orig_name: str, entry: int) -> str:
    """The first line of a saved .c file. Names come from the agent and the binary: nothing in them may end
    the comment early or break the line."""
    def safe(s: str) -> str:
        return build._printable(s).replace("\n", " ").replace("*/", "* /")[:200]
    return f"/* drdoom: {verdict}. {safe(name)} recovered from {safe(orig_name)} @ {entry:#x} */\n"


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

    def to_dict(self) -> dict[str, Any]:
        return {"binary": self.binary, "arch": self.arch, "model": self.model, "effort": self.effort,
                "out_dir": self.out_dir, "seconds": round(self.seconds, 2), "counts": self.counts,
                "cost_usd": self.cost_usd, "tokens": self.tokens,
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
        raise PipelineError(f"{f.name}: empty function body")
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
            some = ", ".join(sorted(f.name for f in candidates.values())[:12])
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
        return Callee(addr, name, proto)
    f = funcs.get(addr)
    name = _c_ident(f.thunk_target[1] if f is not None and f.is_external and f.thunk_target else
                    (f.name if f is not None else fallback_name))
    proto = cproto.ghidra_to_c(f.signature) if f is not None and f.signature else f"uint64_t {name}()"
    try:
        proto = cproto.rename(proto, name)
    except cproto.PrototypeError:
        proto = f"uint64_t {name}()"
    return Callee(addr, name, proto)


def build_request(arch: str, f: DecompiledFunction, callees: Sequence[Callee]) -> ScribeRequest:
    decompiled = f.c_code
    if not decompiled.strip():
        decompiled = (f"/* Ghidra could not decompile this function: {f.decompile_error or 'no output'}. "
                      f"Use the disassembly. */\n{f.signature};")
    return ScribeRequest(
        arch=arch, entry=f.entry, decompiled=decompiled, disassembly=f.disassembly, callees=tuple(callees),
        data_refs=tuple(DataRef(a, label, hint) for a, label, hint in f.data_refs),
        strings=tuple(StringRef(a, s) for a, s in f.strings), original_name=f.name)


def lint(request: ScribeRequest, result: ScribeResult) -> list[str]:
    if len(result.c_source) > MAX_C_SOURCE:
        return [f"c_source is {len(result.c_source):,} characters; the limit is {MAX_C_SOURCE:,} for one "
                "function's translation unit. Send only the function, its types and extern declarations."]
    problems = list(_scribe.check(request, result))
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


def counterexample_feedback(pair: verify.Pair, res: equiv.Result, diffs: list[str]) -> str:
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
    if diffs:
        lines.append("concrete replay of these inputs (original = the binary, recovered = your C):")
        lines += [f"  {d}" for d in diffs]
    else:
        lines.append("(these inputs did not reproduce in the emulator; trust the prover's list above)")
    return "\n".join(lines)


def fuzz_feedback(pair: verify.Pair, fz: verify.FuzzReport, prover: equiv.Result) -> str:
    sc = fz.scenario
    if prover.verdict == equiv.BOUNDED:
        why = (f"the proof only covers loops up to {prover.bound} iterations, and these inputs go further")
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

    def __post_init__(self) -> None:
        self.abi = self.abi or contract.abi_of(self.image)


def return_use_lookup(image: binfmt.Image, funcs: dict) -> Callable[[int], retuse.ReturnUse]:
    """A cached `entry -> ReturnUse` over the analysed functions (each function's contiguous range
    holding its entry is scanned for call sites)."""
    ranges: dict[int, retuse.CodeRange] = {}
    for entry, f in funcs.items():
        for lo, hi in getattr(f, "body", ()) or ():
            if lo <= entry < hi:
                try:
                    ranges[entry] = retuse.CodeRange(lo, image.read(lo, hi - lo))
                except Exception:  # noqa: BLE001 - a range the image can't read is just skipped
                    pass
                break
    cache: dict[int, retuse.ReturnUse] = {}

    def lookup(entry: int) -> retuse.ReturnUse:
        if entry not in cache:
            cache[entry] = retuse.return_use(image.arch, entry, ranges)
        return cache[entry]
    return lookup


@dataclass
class Check:
    """One candidate's outcome. `done`: `rep.verdict` is final (PROVEN, TESTED, UNKNOWN or PROVER_BUG);
    otherwise `kind` names the problem and `feedback` is the repair text the scribe gets."""
    done: bool
    kind: str = ""                    # "lint" | "build error" | "counterexample"
    feedback: str = ""
    lint: list[str] = field(default_factory=list)
    build_log: str = ""


def check_candidate(ctx: CheckContext, rep: FunctionReport, rnd: int, request: ScribeRequest,
                    result: ScribeResult, code: bytes, callee_sigs: dict[int, Signature],
                    event: Callable[[str], Any] = lambda _e: None) -> Check:
    """Lint, recompile, prove, then replay the counterexample or fuzz, for one candidate `result`.
    Fills in `rep` (signature, prover, counterexample, fuzz, rounds, and on success verdict, detail and
    the certificate text). `event` receives persona events."""
    problems = lint(request, result)
    if problems:
        text = "\n".join(f"- {p}" for p in problems)
        rep.rounds.append(Round(rnd, "lint", "rejected", text))
        return Check(False, "lint", "drdoom's checks rejected the result before compiling:\n" + text,
                     lint=problems)
    sig = cproto.parse_prototype(result.prototype)
    rep.signature = {"ret_bytes": sig.ret_bytes, "arg_bytes": list(sig.arg_bytes)}
    if sig.ret_bytes == 0 and ctx.return_use is not None:
        # A `void` prototype means the return value is never compared, so a rewrite that drops the
        # result could be proven. Reject it when callers in the original read the return register.
        use = ctx.return_use(rep.entry)
        if use.width:
            sites = ", ".join(f"{a:#x}" for a in use.readers[:5])
            text = (f"the prototype returns void, but callers in the original binary read {use.width} "
                    f"byte(s) of the return register after calling this function (call sites: {sites}). "
                    f"The function returns a value: declare a return type of that width "
                    f"(4 bytes: int/uint32_t; 8 bytes: long/uint64_t/a pointer) and return it.")
            rep.rounds.append(Round(rnd, "lint", "rejected", text))
            return Check(False, "lint", "drdoom's checks rejected the result before compiling:\n- " + text,
                         lint=[text])
    pinned = {c.name: c.address for c in request.callees}
    pinned.update(result.pinned(request))
    unsupported = ""
    try:
        rec = build.recompile(result.c_source, result.name, ctx.image.arch, pinned,
                              workdir=ctx.work / f"{rep.entry:x}-{rnd}", base=ctx.base, abi=ctx.abi)
    except build.Unsupported as e:
        # Built, but not the way the original's ABI lays these arguments out: no proof, testing only.
        rec, unsupported = e.rec, e.reason
    except build.BuildError as e:
        # The log is already filtered (build.filter_log); report.json keeps only its error lines.
        rep.rounds.append(Round(rnd, "build", "build error", f"{e.msg}\n{build.summarize_log(e.log)}".strip()))
        return Check(False, "build error", f"BUILD ERROR: {e.msg}.\n{e.log}".strip(),
                     build_log=f"{e.msg}\n{e.log}".strip())
    pair = verify.Pair(ctx.image, rep.entry, code, rec, sig, callee_sigs, result.name)
    if unsupported:
        res = equiv.Result(equiv.UNSUPPORTED, unsupported)
    else:
        res = pair.prove(ctx.options.timeout_ms, ctx.options.loop_bound)
    rep.prover = _prover_dict(res)

    if res.verdict == equiv.COUNTEREXAMPLE:
        event(Events.counterexample)
        diffs = pair.replay(res.counterexample)
        rep.counterexample = {"source": "prover", "differs": res.reason, "replayed": bool(diffs),
                              "replay": diffs}
        rep.rounds.append(Round(rnd, "prove", equiv.COUNTEREXAMPLE, res.reason))
        return Check(False, "counterexample", counterexample_feedback(pair, res, diffs))

    if res.verdict in (equiv.PROVEN, equiv.BOUNDED):
        fz = pair.fuzz(ctx.options.fuzz_proven)
        rep.fuzz = fz.to_dict()
        if not fz.ok and res.verdict == equiv.BOUNDED:
            # Inputs past the loop bound are outside the proof, so a difference there is a real one.
            event(Events.counterexample)
            rep.counterexample = {"source": "fuzz", "differs": "; ".join(fz.failure), "replayed": True,
                                  "replay": fz.failure}
            rep.rounds.append(Round(rnd, "fuzz", COUNTEREXAMPLE, "; ".join(fz.failure)))
            return Check(False, "counterexample", fuzz_feedback(pair, fz, res))
        if not fz.ok:
            rep.verdict = PROVER_BUG
            rep.detail = ("the prover said PROVEN but random testing found a difference: "
                          + "; ".join(fz.failure))
            rep.rounds.append(Round(rnd, "fuzz", PROVER_BUG, rep.detail))
            return Check(True)
        rep.verdict, rep.counterexample = res.verdict, None
        rep.certificate = res.smt2
        rep.certificate_extra = certificate_extra(res)
        rep.detail = (f"{res.reason}; " if res.verdict == equiv.BOUNDED else "") + \
            f"{fz.runs} random runs agree" + (f", {rnd} repair(s)" if rnd else "")
        rep.rounds.append(Round(rnd, "prove", res.verdict))
        return Check(True)

    # UNKNOWN (e.g. solver timeout), UNSUPPORTED, LOOP: no proof; fall back to differential testing.
    if res.verdict == equiv.UNKNOWN:
        event(Events.solver_timeout)
    rep.rounds.append(Round(rnd, "prove", res.verdict, res.reason))
    fz = pair.fuzz(ctx.options.fuzz_tested)
    rep.fuzz = fz.to_dict()
    if not fz.ok:
        event(Events.counterexample)
        rep.counterexample = {"source": "fuzz", "differs": "; ".join(fz.failure), "replayed": True,
                              "replay": fz.failure}
        rep.rounds.append(Round(rnd, "fuzz", COUNTEREXAMPLE, "; ".join(fz.failure)))
        return Check(False, "counterexample", fuzz_feedback(pair, fz, res))
    why = f"prover {res.verdict}" + (f" ({res.reason})" if res.reason else "")
    rep.counterexample = None
    if fz.conclusive:
        rep.verdict, rep.detail = TESTED, f"{why}; {fz.conclusive}/{fz.runs} random runs agree"
    else:
        rep.verdict, rep.detail = UNKNOWN, f"{why}; every random run faulted, nothing tested"
    return Check(True)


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
        if rep.verdict == PROVEN:
            self.out.persona(Events.proven)
        elif rep.verdict == BOUNDED:
            self.out.persona(Events.bounded)
        elif rep.verdict == TESTED:
            self.out.persona(Events.tested)
        elif rep.verdict == UNKNOWN and rep.prover and rep.prover["verdict"] in (equiv.UNSUPPORTED, equiv.LOOP):
            self.out.persona(Events.unsupported)

    def _write_report(self, report: RunReport) -> None:
        self.outdir.write_text("report.json", json.dumps(report.to_dict(), indent=2, default=str) + "\n")

    def _file_stem(self, name: str, entry: int) -> str:
        stem = outdir.file_stem(name)
        if stem in self._files:
            stem = f"{stem}_{entry:x}"
        self._files.add(stem)
        return stem

    # -- one function ----------------------------------------------------------------------

    def prove_function(self, f: DecompiledFunction) -> FunctionReport:
        rep = FunctionReport(f.entry, f.name)
        callees = self._callees(f)
        callee_sigs = {c.address: self._callee_sig(c) for c in callees}
        request = build_request(self.image.arch.name, f, callees)
        code = function_code(self.image, f)
        result: ScribeResult | None = None
        feedback = ""
        last_kind = ""
        for rnd in range(self.opt.max_repairs + 1):
            try:
                if rnd == 0:
                    result = self.scribe.recover(request)
                else:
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
                rep.verdict = FAILED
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
                c = Callee(addr, new, cproto.rename(c.prototype, new))
            names.add(c.name)
            out.append(c)
        return out

    def _callee_sig(self, c: Callee) -> Signature:
        if c.address in self.sigs:
            return self.sigs[c.address]
        try:
            return cproto.parse_prototype(c.prototype)
        except cproto.PrototypeError:
            return Signature(8, [8] * len(self.image.arch.arg_regs))

    def _evaluate(self, rep: FunctionReport, rnd: int, request: ScribeRequest, result: ScribeResult,
                  code: bytes, callee_sigs: dict[int, Signature]) -> tuple[bool, str, str]:
        """(done, kind of problem, repair feedback) for one scribe answer; fills in `rep`."""
        if getattr(self, "_ret_use", None) is None:
            self._ret_use = return_use_lookup(self.image, self.funcs)
        ctx = CheckContext(self.image, self.base, self.work, self.opt, self._ret_use,
                           contract.abi_of(self.image))
        c = check_candidate(ctx, rep, rnd, request, result, code, callee_sigs, event=self.out.persona)
        return c.done, c.kind, c.feedback

    def _save(self, rep: FunctionReport, f: DecompiledFunction, result: ScribeResult) -> None:
        stem = self._file_stem(result.name or f.name, f.entry)
        header = c_header(rep.verdict, result.name, f.name, f.entry)
        sub = None if rep.verdict in ACCEPTED else ATTEMPTS
        rep.c_file = str(self.outdir.write_text(f"{stem}.c", header + result.c_source.rstrip() + "\n", sub=sub))
        if rep.certificate:
            cert = write_certificate(rep, self.outdir, stem)
            rep.detail = f"certificate {cert.name}; {rep.detail}"
        # Callers get this function's recovered name and prototype, even when it isn't proven.
        try:
            if cproto.prototype_name(result.prototype) == result.name:
                self.sigs[f.entry] = cproto.parse_prototype(result.prototype)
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
    return report
