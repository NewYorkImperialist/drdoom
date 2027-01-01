"""Prove one recovered function equal to the original, and check the verdict concretely.

`Pair` holds the two versions of one function (original bytes in the original image, recompiled bytes
in their own image) and does the three things the pipeline needs:

  * `prove()`: the SMT equivalence check (`equiv.check`);
  * `replay(cx)`: run a counterexample on both versions in Unicorn and report the concrete difference;
  * `fuzz(n)`: run both versions on random inputs. After PROVEN this cross-checks the prover (a
    difference is a prover bug); after UNKNOWN/UNSUPPORTED/LOOP it is differential testing.

Both concrete runs see the same initial memory, as in the prover: the read-only segments of both images
are mapped in both runs, the `fixed` ranges (read-only data, which the prover states as facts, and
executable segments) keep the files' bytes, and every other byte the code reads before writing it
(globals, heap, stack) comes from the scenario, like the prover's free initial memory.
"""

from __future__ import annotations

import dataclasses
import functools
import random
import re
from dataclasses import dataclass, field

import pypcode

from drdoom import (abi_facts, belowptr, binfmt, build, checkbudget, contract, decode_check, equiv, formats, noreturn, placement,
                    replay, symex)
from drdoom.arch import Arch
from drdoom.scribe import shown_name
from drdoom.symex import UNKNOWN_DEPTH, Signature, apple_stack_args_differ, noreturn_jump_leftovers


# Differential testing alone (no proof) gives TESTED only with at least this many conclusive runs; fewer is
# UNKNOWN with the count. One constant so the threshold is chosen in one place.
MIN_CONCLUSIVE = 50
# When fewer than MIN_CONCLUSIVE of fuzz's runs complete, for reasons small values can change
# (Pair._small_may_help), up to this share of `runs` more are run with small values in memory nobody wrote
# (replay.Sampler.small; coverage gap G15: slide_hash's size fields, random, made its loops run billions of
# steps), until MIN_CONCLUSIVE complete.
SMALL_RETRY_SHARE = 0.5
# G29: after this many runs, if small values may help (Pair._small_may_help) and the runs so far say the planned
# runs won't reach MIN_CONCLUSIVE, every other run from then on is a small one, so a check whose time budget
# ends before the planned runs do (the zlib pilot's slide_hash: 177 of 500, runs that go to the step limit) gets
# small runs too, not only after a full first pass. The ordinary runs go on in between.
EARLY_SMALL_AFTER = 20

# Label texts for what random testing leaves out that the prover has no label for (replay.SKIP_UNSET,
# SKIP_NAN); left-out argument registers ("clobber", "ret2", "entry", "varargs") use the prover's own texts
# (Pair.skip_labels).
SKIP_LABELS = {
    replay.SKIP_UNSET: ("callees read no floating-point argument register the original leaves unset (random "
                        "testing passed a value there in the recovered C only)"),
    replay.SKIP_NAN: ("callers don't depend on the sign or payload bits of a NaN result (random testing saw "
                      "the two versions return NaNs with different bits)"),
    replay.SKIP_FRAME_TEMP: ("callees read none of this function's stack frame below the lowest frame address "
                             "in their argument registers or in an aligned slot of the frame itself, and none of "
                             "it at a call where there is no such address (random testing saw the two versions "
                             "keep different values there, where compilers keep temporaries; wrong if a callee "
                             "reads below a pointer it is given, or reaches the frame through an address kept "
                             "elsewhere, such as in heap memory or registered by an earlier call)"),
    replay.SKIP_PTR_STACK: ("callees reached through a function pointer read no stack argument past their "
                            "argument registers (random testing saw the two versions keep different values in "
                            "stack slots above the stack pointer at such a call, which no type here declares and "
                            "may be locals; wrong if the pointer's function takes more arguments than its "
                            "registers hold: the rest go on the stack and were not compared)"),
}


@dataclass
class FuzzReport:
    runs: int = 0
    conclusive: int = 0                         # runs that say something (replay.conclusive)
    small: int = 0                              # of them, runs with small values in memory (SMALL_RETRY_SHARE)
    failure: list[str] = field(default_factory=list)   # the first difference found, if any
    failing_run: int | None = None
    scenario: replay.Scenario | None = field(default=None, repr=False)   # the failing run's inputs
    # Why the other runs said nothing: {short reason (replay.LIMIT_*, replay.BOTH_FAILED): runs}.
    inconclusive: dict[str, int] = field(default_factory=dict)
    # The failing run: the most times any one instruction ran, (original, recovered). The prover's loop bound
    # K covers runs where no instruction of the original runs more than K + 1 times (within_bound).
    max_visits: tuple[int, int] | None = None
    # A floating-point value the runs didn't compare (no float layout, an x87 value...): then no TESTED, however
    # many runs agree (review X1).
    float_blind: str = ""
    # Runs that agreed but reached code the prover refuses to take for a C function (replay.refused_reason), and
    # the first one's detail: random testing modelled that code as a callee and never ran it, so it tested
    # nothing there. Then no TESTED either, however many other runs agree (review F3).
    refused: int = 0
    refused_detail: str = ""
    # Runs that reached a system instruction (replay.LIMIT_MACHINE: a system call, a privileged instruction, a
    # machine id or counter) and stopped there, and the first one's detail: the emulator runs those as the
    # kernel, with its own CPU's values, so it can't test them. Then no TESTED either (red team merge-3 F1).
    machine: int = 0
    machine_detail: str = ""
    # Runs in which one version stopped at replay.MAX_RUN_PAGES and the other did not (replay.runaway_run), and
    # the first one's detail: the stopped version may run away writing memory where the other returns or traps,
    # a difference the cap hid (review of 2c4a903). Then no TESTED either, however many other runs agree.
    runaway: int = 0
    runaway_detail: str = ""
    # What the comparison left out that differed between the versions in at least one conclusive run with no
    # difference (replay.skips_that_mattered: replay.SKIP_* keys, in replay.SKIP_ORDER), and the label text of
    # each: what a TESTED verdict then rests on.
    skipped: list[str] = field(default_factory=list)
    assumes: list[str] = field(default_factory=list)
    # The declared types the comparison fell back to (policy U3, as pipeline.prove_u3): "ret" (the declared
    # return width), "args" (callees' declared argument widths and counts), "cret" (callees' declared result
    # widths), each needed by at least one run that differed under the full-width comparison and agreed under
    # the declared one. Their labels come first in `assumes`.
    relaxed: list[str] = field(default_factory=list)
    # The A17 lines (Pair._a17) of the jump targets a conclusive run with no difference reached: the prover takes
    # each for a C function only under assumption A17, and random testing models it as one (a callee it does
    # not run) just the same, so the verdict rests on A17 and its label comes last in `assumes` (red team cert-3
    # T1: TESTED with no label for a target that reads a register its jumper left).
    tail_assumed: list[str] = field(default_factory=list)
    # G17: the runs planned, when the check's time budget stopped random testing before all of them ran (0: it
    # did not). The runs made still count; a run the budget cut in the middle is inconclusive, never a difference.
    planned: int = 0

    @property
    def ok(self) -> bool:
        return not self.failure

    @property
    def enough(self) -> bool:
        """No difference, enough conclusive runs (MIN_CONCLUSIVE), every float value compared, no run
        reaching code the prover refused as no C function, none reaching a system instruction and none stopped
        at the page cap in one version only: TESTED."""
        return self.ok and self.conclusive >= MIN_CONCLUSIVE and not self.float_blind and not self.refused \
            and not self.machine and not self.runaway

    def within_bound(self, bound: int) -> bool:
        """Whether the failing run stayed inside a loop bound of `bound` iterations in the original: then a
        BOUNDED proof covers it (the claim is about the original's trip counts, whatever the recovered C's,
        equiv._original_bound), and the difference is a prover bug, not an input past the bound."""
        return self.max_visits is not None and self.max_visits[0] <= bound + 1

    def to_dict(self) -> dict:
        d = {"runs": self.runs, "conclusive": self.conclusive, "failure": self.failure or None,
             "inconclusive": dict(self.inconclusive), "min_conclusive": MIN_CONCLUSIVE, "enough": self.enough}
        if self.small:
            d["small"] = self.small
        if self.max_visits is not None:
            d["max_visits"] = list(self.max_visits)
        if self.float_blind:
            d["float_blind"] = self.float_blind
        if self.refused:
            d["refused"], d["refused_detail"] = self.refused, self.refused_detail
        if self.machine:
            d["machine"], d["machine_detail"] = self.machine, self.machine_detail
        if self.runaway:
            d["runaway"], d["runaway_detail"] = self.runaway, self.runaway_detail
        if self.skipped:
            d["skipped"] = list(self.skipped)
        if self.relaxed:
            d["relaxed"] = list(self.relaxed)
        if self.tail_assumed:
            d["tail_assumed"] = list(self.tail_assumed)
        if self.planned:
            d["planned"] = self.planned
        if self.skipped or self.relaxed or self.tail_assumed:
            d["assumes"] = list(self.assumes)
        return d


@dataclass
class ReplayReport:
    """A counterexample run on both versions."""
    diffs: list[str]                            # the concrete differences (empty: none seen)
    conclusive: bool                            # False: the emulator couldn't run these inputs (reason)
    reason: str = ""                            # why not conclusive


def indirect_call_sites(arch: Arch, code: bytes, base: int) -> list[int]:
    """The addresses of the calls through a pointer (CALLIND) in `code` at `base`, by a linear sweep. One the sweep
    misses gets no call-site type: its arguments are then compared as they would be without one."""
    return [a for a, _ in _indirect_calls(arch, code, base)]


def indirect_call_returns(arch: Arch, code: bytes, base: int) -> set[int]:
    """The return addresses of those calls (the address after each instruction): how random testing tells them
    apart (replay.Run.call_back)."""
    return {a + n for a, n in _indirect_calls(arch, code, base)}


def _indirect_calls(arch: Arch, code: bytes, base: int) -> list[tuple[int, int]]:
    prog, out, a = symex.Program(arch, code, base), [], base
    try:
        while a < base + len(code):
            insn = prog.insn(a)
            if any(o.opcode == pypcode.OpCode.CALLIND for o in insn.ops):
                out.append((a, insn.length))
            a += insn.length
    except Exception:  # noqa: BLE001 - bytes the lifter can't decode end the sweep (fewer types, never more)
        pass
    return out


def float_layout(facts, arch: Arch, pinned: dict[str, int], reasons=()) -> replay.FloatLayout:
    """The FloatLayout of a function from the facts of its C (abi_facts.FunctionFacts): its float result
    registers and the float arguments of each call to a pinned callee. Anything else with a float in it (an
    x87 value, a float passed on the stack or through a function pointer, a float only Ghidra's prototype of
    the original has) is named in `blind`. reasons: the plan's reasons (pipeline.make_plan)."""
    blind: list[str] = []

    def reg(p) -> int | None:
        loc = p.loc.upper()
        for pre in ("XMM", "V", "Q", "D", "S"):
            if loc.startswith(pre) and loc[len(pre):].isdigit():
                return int(loc[len(pre):])
        return None

    d = facts.definition
    args = [(reg(p), min(p.width, 16)) for a in d.args for p in a.parts
            if p.is_float and p.kind != "x87" and reg(p) is not None]
    ret = []
    for p in d.ret.parts:
        if p.is_float:
            r = reg(p)
            if r is None or p.kind == "x87":
                blind.append(f"the function returns a floating-point value in {p.loc}, which is not compared")
            else:
                ret.append((r, min(p.width, 16)))
    if any(p.kind == "x87" for a in d.args for p in a.parts):
        blind.append("the function takes an x87 long double")
    callee_args: dict[int, dict[int, int]] = {}
    sites: dict[int, list[Signature]] = {}
    for c in facts.calls:
        csig = abi_facts.signature(c, arch, facts.abi)[0]
        if not c.indirect and c.callee in pinned:
            sites.setdefault(pinned[c.callee], []).append(csig)
        who = ("a call through a function pointer" if c.indirect
               else f"the call to {abi_facts.shown_callee(c.callee, pinned.get(c.callee))}")
        stack = [p for a in c.args for p in a.parts if p.stack_offset is not None and not p.is_float]
        # Stack arguments the replay reads only as a Signature's 8-byte slots after the registers (replay.execute):
        # through a function pointer there is none, and a layout abi_facts.signature leaves out isn't read.
        for p in stack:
            if p.kind == "memory":          # a struct copied by value into the outgoing argument area (review E5)
                blind.append(f"{who} passes a {p.width}-byte struct by value on the stack, which is not compared")
        if c.indirect and stack:
            blind.append(f"{who} passes arguments on the stack, which are not compared")   # review E4
        elif sum(-(-p.width // 8) for p in stack if p.kind != "memory") \
                > max(0, len(csig.arg_bytes) - len(arch.arg_regs)):
            blind.append(f"{who} passes stack arguments in a layout random testing doesn't read, which are not "
                         "compared")
        parts = [p for a in c.args for p in a.parts if p.is_float]
        if not parts:
            continue
        who = ("a call through a function pointer" if c.indirect
               else f"the call to {abi_facts.shown_callee(c.callee, pinned.get(c.callee))}")
        if c.indirect or c.callee not in pinned:
            blind.append(f"{who} passes floating-point arguments, which are not compared")
            continue
        regs = callee_args.setdefault(pinned[c.callee], {})
        for p in parts:
            r = reg(p)
            if r is None or p.kind == "x87":
                blind.append(f"{who} passes a floating-point argument in {p.loc}, which is not compared")
            else:
                regs[r] = max(regs.get(r, 0), min(p.width, 16))
    if any(r.endswith(abi_facts.APPLE_VARIADIC) for r in reasons):
        # Arguments the original passes a variadic callee on the stack, which the C may drop (a64calls red team
        # F1): random testing reads them (Pair.stack_layout PACKED) but, with x1-x7 unset at such a call, leaves
        # them out under "stack" (counting them as full would sweep in saved registers): no TESTED instead.
        blind.append("a call to a variadic function may pass arguments on the stack (Apple arm64), which are not "
                     "compared")
    if not d.has_float and any(r.startswith("Ghidra's analysis") for r in reasons):
        blind.append("Ghidra's prototype of the original has floating-point values the C doesn't")
    stack_passed = any(p.stack_offset is not None for c in facts.calls for a in c.args for p in a.parts)
    return replay.FloatLayout(tuple(ret), tuple(args),
                              {a: tuple(sorted(r.items())) for a, r in callee_args.items()},
                              "; ".join(dict.fromkeys(blind)), {a: tuple(v) for a, v in sites.items()},
                              {a: n for n, a in pinned.items() if a in sites}, stack_passed)


# A recursive version gets far fewer steps: random arguments recurse for as long as they are let, and each call
# the emulator hooks costs more the deeper the stack. A run in which neither version returns and a recursive
# one uses them up says nothing; one in which the other version returned is retried (Pair._execute).
RECURSIVE_STEPS = 3_000
RECURSIVE_CALLS = 64
LIMIT_RECURSION = "recursion deeper than the emulator runs it"
LIMIT_BUDGET = "the check's time budget ran out before the slower version's longer run"
RETRY_STEPS = 64 * 200_000      # steps for the slower version when only one returned in the normal budget
# The retry of a recursive version when the other returned. Its hooked calls stay capped (each copies the
# stack the function owns, which grows with the depth), less tightly than in the first run.
RECURSIVE_RETRY_STEPS = 64 * RECURSIVE_STEPS
RECURSIVE_RETRY_CALLS = 8 * RECURSIVE_CALLS


# borrow_ni's answers, per binary, target and what the check depends on (Pair._borrow_refusal): a pipeline
# makes a new Pair for every attempt at a function.
_BORROW_CACHE: dict[tuple, tuple] = {}


class Pair:
    def __init__(self, original: binfmt.Image, entry: int, code: bytes, rec: build.Recompiled,
                 sig: Signature, callee_sigs: dict[int, Signature], name: str = "",
                 floats: replay.FloatLayout | None = None, analysis: noreturn.Analysis | None = None,
                 listed: dict[int, tuple[str, tuple]] | None = None):
        """analysis: noreturn.py's analysis of `original` (default: one over the image's symbols): where the
        proof and the concrete runs end a path, and which cold parts belong to the function.

        listed: the session's function list (Ghidra's analysis, pipeline.listed_functions): entry -> (name, body
        ranges). A tail-call target with no symbol that is the entry of one of these, inside no other function's
        body, counts as a function entry (_function_entry), checked and assumed as a symbol's is (A17), with its
        A17 line saying that only Ghidra's analysis makes it one (equiv.A17_LISTED).

        floats: where the float values are (float_layout); needed for TESTED when `sig` or a callee has one."""
        self.original = original
        self.floats = floats
        self.arch: Arch = original.arch
        self.entry = entry
        self.code = code
        self.rec = rec
        self.sig = sig
        self.callee_sigs = dict(callee_sigs)
        self.callees = set(self.callee_sigs)
        self.listed = dict(listed or {})
        # The function's own signature as its own callee (equiv.check self_sig; None: `sig`). Not one of
        # `callees`: replay and fuzzing run the real recursion.
        self.self_sig: Signature | None = None
        # Which of the two versions call themselves (original, recompiled): see _execute.
        self.recursive = tuple(equiv._calls_itself(self.arch, equiv.Version(c, at, ""))
                               for c, at in ((code, entry), (rec.code, rec.base)))
        self.name = name or f"sub_{entry:x}"
        images = (original, rec.image)
        self.segments = [(s.addr, s.data) for im in images for s in im.segments if not s.writable]
        self.fixed = ([(a, a + len(d)) for im in images for a, d in im.rodata]
                      + [(s.addr, s.addr + len(s.data)) for im in images for s in im.segments if s.executable])
        # An image with no function table (a hand-built one): every call returns, as with no analysis.
        self.ends = noreturn.PathEnds(original, analysis) if getattr(original, "functions", None) is not None else None
        self.parts = self.ends.cold_parts(entry) if self.ends else ()
        self.code_ranges = [(entry, entry + len(code)), (rec.base, rec.base + len(rec.code))]
        self.code_ranges += [(a, a + len(d)) for a, d in self.parts]
        # Where a store crashes on hardware: read-only data, and every segment that isn't writable while the
        # code runs (code, __DATA_CONST, RELRO), including slots whose loaded value is unknown.
        self.readonly = ([(a, a + len(d)) for im in images for a, d in im.rodata if d]
                         + [(s.addr, s.addr + len(s.data)) for im in images for s in im.segments
                            if not s.writable])
        self._refusals: dict[tuple[int, bool], str | None] = {}
        self._targets: dict[tuple[int, bool, tuple], str | None] = {}
        self._names: dict[int, list[str]] | None = None
        self._rax_kept: set[int] = set()            # tail-call targets that may return their jumper's RAX
        self._a17: dict[int, list[str]] = {}        # tail-call targets accepted under A17: certificate lines
        self._borrow_frames: list = []              # the tail-target checks under way: (address, state)
        self._borrow_uncached = False               # the last _borrow_refusal answer rests on a check under way

    def call_refusal(self, addr: int, tail: bool = False, junk: tuple = (), depth: int | None = None) -> str | None:
        """Why the prover can't model a direct call to `addr` in the original binary, or None (equiv.check's
        call_refusal; also asked about every jump out of the function, which it takes for a tail call: then
        `tail`): a function that returns twice, named by a symbol at that address (setjmp: main review 5,
        F2); a part of a function rather than a function (GCC's `f.cold`, or an address inside a known
        function past its entry: red team R1), which may read registers, flags and stack its parent left,
        none of them compared; code that breaks the calling convention (F6).

        A tail jump's target in the binary is also checked (_borrow_refusal, drdoom/borrow_ni.py): code whose
        outcome depends on what its jumper left in registers no call passes, in the flags or below the stack
        pointer (or that hands the jumper's RAX back as the result) is no C function, whatever its name (but
        where the declared result has no part in RAX, void or floating point, a target that may return the
        jumper's RAX is proven with all of RAX compared at the tail call). A real function entry is trusted
        when the check can't decide (assumption A17); other code, which in a stripped binary may be GCC's cold
        part with no name to give it away, is refused unless the check shows it depends on none of that.
        junk: at a tail call, argument registers holding what an earlier call left there (symex._tailcall), which
        the tail call may leave uncompared: leftovers too in that check (review-borrow-f B4).

        depth (not None): a call (or, `tail`, a jump inside a target entered so) to code that never returns
        (symex._call), entered that many bytes below the caller's entry stack pointer (UNKNOWN_DEPTH: not known).
        Equiv compares no callee-saved register and no return address there (A12), so code in the binary is
        checked as a tail jump's target is, with the caller's frame as leftovers too (red team residuals F1)."""
        key = (addr, tail, tuple(junk), depth)
        checked = tail or depth is not None
        if key not in self._refusals:
            why = self._entry_refusal(addr)
            self._borrow_uncached = False
            if why is None and checked:
                why = self._borrow_refusal(addr, tuple(junk), depth, called=not tail)
            if self._borrow_uncached:
                return why              # depends on a tail-target check still under way (_borrow_refusal)
            self._refusals[key] = why
        elif checked and self._refusals[key] is None and self._borrow_frames and addr in self._a17:
            self._borrow_frames[-1][1]["lines"].extend(self._a17[addr])    # what an enclosing check rests on
        return self._refusals[key]

    def target_refusal(self, addr: int, jump: bool, junk: tuple = (), depth: int | None = None) -> str | None:
        """Why random testing can't model the code at `addr`, reached by a call (or, `jump`, by a jump out of
        the function), as a callee, or None: the prover's reasons for refusing it as code that is not a C
        function (call_refusal: a split-off part, code inside a function, one breaking the convention, at a
        jump one using what its jumper left; noreturn: one that unwinds the stack through this function, at a
        jump a never-returning one not known to be a function's entry). The concrete runs model a callee as
        the prover does, so a run that reaches such code would compare only the call and agree however the
        code behaves there (review F3): two runs that agree with one of them there are inconclusive
        (replay.refused_reason), and any such run rules out TESTED (FuzzReport.refused).

        A function that returns twice (setjmp, by symbol or import name) is refused too: the prover refuses
        it, and random testing models only its first return, so code that differs only after a longjmp back
        to it agrees on every run (review R2).

        junk: at a jump, the argument registers holding what an earlier call left there (replay's tail_junk),
        leftovers in the target check as in the prover's (symex._tail_junk, review-borrow-f B4; red team cert-3
        T4: without them testing accepted a target the prover refused for reading one).

        depth: at a call to code that never returns, how far below the function's entry stack pointer the callee
        is entered (replay: its stack pointer there); the prover checks such a callee as it checks a jump's
        (call_refusal's depth, red team residuals F1), so testing asks the same."""
        key = (addr, jump, tuple(junk), depth)
        junk = tuple(junk) if jump or depth is not None else ()
        if key not in self._targets:
            twice = self._returns_twice(addr) or (self.ends.returns_twice(addr) if self.ends is not None else "")
            d = None if twice or self.ends is None or self.ends.split_part(addr) else self.ends.decision(addr)
            # A jump to a function that never returns: the prover checks it with the callee-saved registers and
            # the return address as leftovers too (symex._call, red team cert-3 T6), so testing asks the same.
            if jump and d is not None and not d.unwinds and self.ends.function_at(addr):
                junk = junk + noreturn_jump_leftovers(self.arch)
            # A call to one (red team residuals F1): the same, entered below the caller's frame.
            nr_call = not jump and depth is not None and d is not None and not d.unwinds
            if nr_call:
                junk = junk + noreturn_jump_leftovers(self.arch)
            why = (f"{shown_name(twice, addr)} returns twice, and random testing models only its first return"
                   if twice else self.call_refusal(addr, False, junk, depth) if nr_call
                   else self.call_refusal(addr, jump, junk))
            csig = self.callee_sigs.get(addr)
            if not why and csig is not None and apple_stack_args_differ(self.arch, csig) and \
                    contract.abi_of(self.original) == contract.APPLE_ARM64:
                # As the prover refuses it (symex._call_args): testing reads declared stack arguments from 8-byte
                # slots, where Apple arm64 packs them (red team residuals F3).
                why = (f"its signature passes arguments on the stack, which Apple arm64 packs at their natural size: "
                       "random testing does not read them where they are")
            d = None if why else d
            if d is not None and d.unwinds:
                why = (f"{self.ends.describe(addr)} leaves by unwinding the stack through this function; the "
                       "unwind tables and saved registers it reads are not compared")
            elif d is not None and jump and not self.ends.function_at(addr):
                why = (f"the jump to {addr:#x} goes to code that never returns but is not known to be a "
                       "function's entry: it may be a part of this function, which reads more than a call does")
            self._targets[key] = why
        return self._targets[key]

    def _returns_twice(self, addr: int) -> str:
        names = self._names_at(addr)
        return min((t for n in names if (t := abi_facts.returns_twice_name(n))), default="")

    def _names_at(self, addr: int) -> list[str]:
        if self._names is None:
            self._names = {}
            for n, a in getattr(self.original, "symbols", {}).items():
                self._names.setdefault(a, []).append(n)
        return self._names.get(addr, [])

    def _stack_args(self, addr: int) -> bool | None:
        """Whether a callee takes stack arguments: known only from a signature its own proof bounds (a
        prototype may miss a stack parameter, review H3); None: unknown."""
        csig = self.callee_sigs.get(addr)
        many = csig is not None and (csig.variadic or len(csig.arg_bytes) > len(self.arch.arg_regs))
        return True if many else False if csig is not None and csig.trusted else None

    def _code_from(self, addr: int, limit: int = 0x1000) -> bytes:
        """The original's code bytes from `addr` to the end of its executable segment (at most `limit`)."""
        for seg in getattr(self.original, "segments", ()):
            if seg.executable and seg.addr <= addr < seg.addr + len(seg.data):
                return seg.data[addr - seg.addr:addr - seg.addr + limit]
        return b""

    def _entry_refusal(self, addr: int) -> str | None:
        why = None
        names = self._names_at(addr)
        twice = self._returns_twice(addr)
        if twice:
            why = abi_facts.RETURNS_TWICE_TEXT.format(who=f"{twice}")
        cold = sorted(n for n in names
                      if n.endswith(".cold") or ".cold." in n and n.rpartition(".cold.")[2].isdigit())
        inside = [f for f in getattr(self.original, "functions", {}).values()
                  if f.addr < addr < f.addr + f.size]
        if why is None and cold:
            # Names from the binary reach the agent in the prover's reason: plain names only.
            why = (f"{shown_name(cold[0], addr)} is the cold part of a function split by the compiler, not a function: it may "
                   "read registers, flags and stack its parent left, which the prover does not compare")
        elif why is None and inside:
            why = (f"the target is inside {shown_name(inside[0].name, inside[0].addr)} (past its entry at {inside[0].addr:#x}), not a "
                   "function entry: that code may read registers, flags and stack the jump left, which the "
                   "prover does not compare")
        fn = self.original.function_at(addr) if hasattr(self.original, "function_at") else None
        if why is None:
            # Code that breaks the calling convention (main review 5 F6: LLVM's outlined fragments). With no
            # symbol (a stripped binary) the scan runs from the address to the first branch all the same.
            try:
                body = self.original.read(addr, fn.size) if fn is not None and fn.size else \
                    b"" if fn is not None or names else self._code_from(addr)
            except Exception:  # noqa: BLE001 - bytes the image can't give: nothing to scan
                body = b""
            from drdoom.symex import convention_breaks
            misread: list = []
            breaks = convention_breaks(self.arch, body, addr, stack_args=self._stack_args(addr),
                                       misread=misread) if body else []
            who = shown_name(fn.name, addr) if fn is not None else f"at {addr:#x}"
            if misread:
                # The scan reads the callee's code as SLEIGH does: on bytes LLVM decodes otherwise it may miss
                # a break (a doubled 0x66 hiding `mov eax, ebx` in an immediate: decode-check-review.md F2).
                why = (f"the callee {who} may not be the C function the prover assumes, as its code may not be "
                       f"read as the CPU runs it: {decode_check.reason(misread)}")
            elif breaks:
                kind = " (a fragment LLVM's machine outliner made)" if fn is not None and "OUTLINED_FUNCTION" in fn.name else ""
                why = (f"the callee {who}{kind} breaks the C calling convention the prover assumes of every "
                       f"callee: it {breaks[0]}")
        return why

    def _function_entry(self, addr: int) -> str:
        """The symbol `addr` is the entry of a real function by ("" if none): a function symbol at exactly that
        address (an ELF STT_FUNC, a Mach-O symbol at a function start), not a part of one (GCC's f.cold, LLVM's
        OUTLINED_FUNCTION_*, code inside another function) and not code the convention scan refuses (that and
        the parts are refused by _entry_refusal before this is asked). Where no symbol says anything about
        `addr`, the entry of a function in the session's list (_listed_entry). Assumption A17 trusts such a
        target to be the C function it looks like."""
        names = self._names_at(addr)
        fn = self.original.function_at(addr) if hasattr(self.original, "function_at") else None
        if fn is None and not names:
            return self._listed_entry(addr)
        if fn is None or not fn.size or fn.name not in names:
            return ""
        if any(noreturn.split_parent(n) is not None or "OUTLINED_FUNCTION" in n for n in names):
            return ""
        if any(f.addr < addr < f.addr + f.size for f in getattr(self.original, "functions", {}).values()):
            return ""
        entries = getattr(self.original, "entries", None)
        if entries is not None and addr not in entries:
            return ""           # Mach-O: a local label (not in LC_FUNCTION_STARTS, not external): review-borrow-f B3
        return fn.name

    def _listed_entry(self, addr: int) -> str:
        """The name (Ghidra's, FUN_<address> in a stripped binary) of the function in the session's list
        (`listed`) whose entry is `addr`, where no symbol says anything about `addr` ("" if none): not inside
        another listed function's body (Ghidra puts a cold part it reaches from its parent in the parent's body),
        nor inside a function or a split-off part the symbols show, nor (Mach-O) missing from the function starts.
        Only Ghidra's analysis makes such code a function entry: it may list a part split off a function (GCC's
        f.cold) as one more FUN_<address>, which is why its A17 line and label say so (equiv.A17_LISTED)."""
        got = self.listed.get(addr)
        if got is None:
            return ""
        name, body = got
        if not any(lo <= addr < hi for lo, hi in body):
            return ""
        if any(lo <= addr < hi for e, (_, b) in self.listed.items() if e != addr for lo, hi in b):
            return ""
        if any(f.addr <= addr < f.addr + max(f.size, 1) for f in getattr(self.original, "functions", {}).values()):
            return ""
        if self.ends is not None and self.ends.split_part(addr):
            return ""
        entries = getattr(self.original, "entries", None)
        if entries is not None and addr not in entries:
            return ""
        return name or f"FUN_{addr:x}"

    def _listed_size(self, addr: int) -> int:
        """Bytes of a listed function's code from its entry (_listed_entry): to the end of the last of its body
        ranges that starts at or after the entry and before the next function's entry (Ghidra splits a body at
        alignment padding). What the A17 line hashes and the decoder cross-checks; the refuter runs the code to
        the end of its segment, as code with no symbol (_borrow_refusal: red team 2 E1)."""
        _, body = self.listed[addr]
        starts = [e for e in self.listed if e > addr]
        starts += [f.addr for f in getattr(self.original, "functions", {}).values() if f.addr > addr]
        nxt = min(starts, default=1 << 64)
        his = [hi for lo, hi in body if addr <= lo < nxt] + [hi for lo, hi in body if lo <= addr < hi]
        return max(min(max(his), nxt) - addr, 1)

    def _borrow_refusal(self, addr: int, junk: tuple = (), depth: int | None = None,
                        called: bool = False) -> str | None:
        """Why the code at `addr`, reached by a tail call, can't be taken for a C function of what the tail call
        compares (borrow_ni), or None. A real function entry is accepted unless the two-run check, run with a
        small budget as a refuter, shows it depends on what the jumper left; when the check can't tell, it is
        accepted under assumption A17 (recorded in _a17 for the certificate). Any other code in the binary must
        be shown not to depend on it. Code outside the original's executable segments, and an import's stub,
        is an external callee, which the prover takes for an ordinary C callee (A10; it asks this only of a
        constant target, never of a pointer it was given).

        called: reached by a call to code that never returns (call_refusal's depth: how far below the caller's
        entry stack pointer; red team residuals F1). A call reaches a function's entry in compiled code (a
        compiler jumps to its split-off parts, never calls them), so code with no symbol is trusted under A17 there
        too, named FUN_<address>, when the refuter can't decide; a caller's frame of no known size (UNKNOWN_DEPTH)
        is left out of the check, never exact then."""
        from drdoom import borrow_ni
        seg = next((s for s in getattr(self.original, "segments", ()) if s.executable
                    and s.addr <= addr < s.addr + len(s.data)), None)
        if seg is None:
            return None
        if self.ends is not None:
            try:
                if self.ends.analysis.import_of(addr):
                    return None
            except Exception:  # noqa: BLE001 - no answer: checked as code in the binary
                pass
        entry = self._function_entry(addr)
        listed = bool(entry) and not self._names_at(addr)      # an entry by Ghidra's function list alone
        trusted = bool(entry) or called         # A17 where the refuter can't decide
        csig = self.callee_sigs.get(addr)
        sig = self.sig or Signature(0, [])
        # A target with no symbol may be no function at all: a signature for it (Ghidra's guess) is no reason
        # to leave the argument registers past it uncompared.
        nargs = None if csig is None or csig.variadic or self._names_at(addr) else len(csig.arg_bytes)
        # A target that hands back its jumper's RAX is no C function, unless the declared result has no part in
        # RAX (void, a float): then it is the whole-register claim alone that compares RAX, and RAX is compared at
        # the tail call instead (the double function's tail call in tests/test_sysreg3_holes.py).
        declared = self.self_sig or self.sig
        kept_ok = (self.arch.name == "x86_64" and declared is not None and not declared.sret
                   and declared.ret_bytes == 0 and bool(sig.ret_bytes))
        shown = None
        if listed:
            # Ghidra's body can end too early (a call it takes for one that never returns), or another listed
            # entry can sit inside the code: with the run's code cut there, falling through past it stopped the
            # run ("jump outside the function"), the refuter had no answer, and a use of the jumper's leftover
            # just past it was taken under A17 (red team 2 E1). The run gets the code to the segment's end, as the
            # processor does; the listed bytes are what the A17 line names and the decoder cross-checks.
            shown = self.original.read(addr, self._listed_size(addr))
            code, parts = seg.data[addr - seg.addr:], ()
        elif entry:
            fn = self.original.function_at(addr)
            code = self.original.read(addr, fn.size)
            parts = self.ends.cold_parts(addr) if self.ends is not None else ()
        else:
            code, parts = seg.data[addr - seg.addr:], ()
        limits = borrow_ni.REFUTER if trusted else borrow_ni.FULL
        narrow = self._narrow_args(csig, nargs)
        key = (str(getattr(self.original, "path", id(self.original))), addr, entry, limits, nargs,
               bool(csig and csig.variadic), kept_ok, repr(sig), repr(sorted(self.callee_sigs.items())),
               borrow_ni.code_hash(code, parts), junk, narrow, depth, called)
        hit = _BORROW_CACHE.get(key)
        if hit is None:
            busy = [a for a, _ in self._borrow_frames]
            if addr in busy:
                # A cycle of tail calls: the jump back is taken as a call to a C function here, and the check
                # of `addr` itself decides. Every check started since then depends on that answer, so none of
                # them is kept (reviewer F3: one cached as accepted would outlive a refused `addr`).
                for _, fr in self._borrow_frames[busy.index(addr) + 1:]:
                    fr["cond"] = True
                self._borrow_uncached = True
                return None
            frame = {"lines": [], "cond": False}
            # A function entry is trusted under A17 where the refuter can't decide, which may be before its runs
            # lift all of it: its whole code (cold parts too) is cross-checked with LLVM's decoder first, in a
            # linear sweep (borrow_ni.check checks what its runs lifted, which is all a non-entry is accepted on).
            misread = decode_check.check(self.arch, code if shown is None else shown, addr, parts=parts) \
                if entry else []
            if misread:
                out, kept = borrow_ni.Outcome(borrow_ni.DEPENDS, decode_check.reason(misread)), False
            else:
                self._borrow_frames.append((addr, frame))
                try:
                    out, kept = self._borrow_check(addr, code, parts, sig, nargs, csig, limits, kept_ok, junk,
                                                   narrow, depth)
                finally:
                    self._borrow_frames.pop()
            # The A17 lines this answer rests on: the target's own (a function entry the refuter could not
            # settle) and those of the targets its own tail calls reach (reviewer F2: a wrapper `jmp T` around
            # a T taken under A17 is exact itself, but rests on A17 for T).
            lines = []
            if out.verdict != borrow_ni.DEPENDS:
                if trusted and not out.exact:
                    why = out.why or "the check left paths or frame bytes out"
                    who = shown_name(entry, addr) if entry else f"FUN_{addr:x}"
                    how = (equiv.A17_CALLED if called else "") + (equiv.A17_LISTED if listed else "")
                    named = code if shown is None else shown
                    lines.append(f"{who} at {addr:#x} ({len(named)} bytes, sha256 "
                                 f"{borrow_ni.code_hash(named, parts)}{how}): the check of its leftovers was not "
                                 f"conclusive ({why})")
                via = shown_name(entry, addr) if entry else f"{addr:#x}"
                lines += [ln if " (reached through " in ln else
                          f"{ln} (reached through a {'call' if equiv.A17_CALLED in ln else 'tail call'} from {via})"
                          for ln in frame["lines"]]
            hit = (out, kept, tuple(dict.fromkeys(lines)))
            self._borrow_uncached = frame["cond"]
            # G17: an answer the check's time budget cut short is not kept for later checks, which may have more.
            if not frame["cond"] and not checkbudget.current().expired():
                _BORROW_CACHE[key] = hit
        out, kept, lines = hit
        if kept:
            self._rax_kept.add(addr)    # compared at the tail call (equiv.check's tail_rax)
        if out.verdict == borrow_ni.DEPENDS and out.why.startswith(decode_check.REASON):
            # The check reads the code as SLEIGH does: on bytes LLVM decodes otherwise it may miss a use (a doubled
            # 0x66 that writes only ax where SLEIGH writes eax: decode-check-review.md F2).
            return (f"the jump to {addr:#x} is taken for a tail call, but the code there may not be read as the CPU "
                    f"runs it, so what it uses of its jumper's state is not known: {out.why}")
        if out.verdict == borrow_ni.DEPENDS and called:
            return (f"the call to {addr:#x} reaches code that never returns, where the prover compares neither the "
                    f"callee-saved registers nor the return address, and that code is not a C function of what a "
                    f"call passes: {out.why}; the prover does not compare that")
        if out.verdict == borrow_ni.DEPENDS:
            return (f"the jump to {addr:#x} is taken for a tail call, but the code there is not a C function of what "
                    f"a call passes: {out.why}; the prover does not compare that")
        if not trusted and out.verdict != borrow_ni.INDEPENDENT:
            return (f"the jump to {addr:#x} is taken for a tail call to code with no symbol, which may be a part of "
                    "a function split by the compiler (GCC's cold parts in a stripped binary) that uses values its "
                    "jumper left in registers, flags or stack no call passes; the check for that could not follow "
                    f"every path ({out.why})")
        if lines:
            # Added to, not replaced: the two versions' checks of one target (other junk, another depth) may
            # rest on different lines, and the proof rests on both.
            self._a17[addr] = list(dict.fromkeys(self._a17.get(addr, []) + list(lines)))
            if self._borrow_frames:
                self._borrow_frames[-1][1]["lines"].extend(lines)
        return None

    def _narrow_args(self, csig: Signature | None, nargs: int | None) -> tuple:
        """(argument register, n) for each argument register a tail call to a target with signature `csig`
        compares only in its low n bytes (equiv: args_by_signature takes an integer argument at its declared
        width, _float_arg_parts a declared float or double in its low 4 or 8 bytes, and a signature that is not
        variadic leaves the registers past its count out), but those `nargs` already makes leftovers: what the
        target check takes for leftovers in its first try (_borrow_check; red team cert-3 T2: shared whole, a
        target reading the upper half of a declared double came out exact)."""
        if csig is None:
            return ()
        out = []
        for i, n in enumerate(self.arch.arg_regs):
            if i < len(csig.arg_bytes):
                if csig.arg_bytes[i] < 8:
                    out.append((n, csig.arg_bytes[i]))
            elif nargs is None and not csig.variadic:
                out.append((n, 0))
        if not (csig.variadic and self.arch.name == "x86_64"):     # there each XMM i is compared whole if AL > i
            out += [(self.arch.vector_arg_regs[i], w) for i, w in csig.float_args
                    if i < len(self.arch.vector_arg_regs) and w < 16]
        return tuple(out)

    def _borrow_check(self, addr, code, parts, sig, nargs, csig, limits, kept_ok, junk=(), narrow=(), depth=None):
        """_borrow_check2 at `depth` (call_refusal's; None: a tail call). A frame of unknown size (UNKNOWN_DEPTH) is
        checked as if the target were entered just below its caller's entry stack pointer, never exact.

        A target entered by a call that depends on its caller's frame, or on its stack past the stack arguments
        its signature declares, is refused (review-call-noreturn N2, L1). It used to be checked again with the
        frame shared and accepted under A17: that covered compiled C given stack arguments its signature here
        leaves out, but also a target the check had just shown to read frame bytes no call passes, and the two
        versions call it at different stack pointers, so those bytes are not the same in both. A C function
        passed a pointer into the frame reads it through that pointer, which the check shares (A6 keeps such a
        pointer out of the window, and equiv compares the frame where a pointer to it is passed)."""
        from drdoom import borrow_ni
        least = self.arch.pointer_bytes if self.arch.call_pushes_return else 0
        if depth == UNKNOWN_DEPTH:
            out, kept = self._borrow_check2(addr, code, parts, sig, nargs, csig, limits, kept_ok, junk, narrow, least)
            if out.verdict == borrow_ni.DEPENDS:
                return out, kept
            why = ("its caller's stack frame has no known size at the call (after a dynamic allocation), so the check "
                   "took it to be entered just below its caller's entry stack pointer" + (f"; {out.why}" if out.why
                                                                                           else ""))
            return dataclasses.replace(out, why=why, exact=False), kept
        return self._borrow_check2(addr, code, parts, sig, nargs, csig, limits, kept_ok, junk, narrow, depth)

    def _borrow_check2(self, addr, code, parts, sig, nargs, csig, limits, kept_ok, junk=(), narrow=(), depth=None):
        """(borrow_ni.Outcome, whether RAX is to be compared at the tail call): the check, and when the result
        differs only through the jumper's RAX where `kept_ok`, the check again with RAX compared.

        narrow (_narrow_args): register bytes above what the tail call compares of an argument, leftovers in the
        check. A function entry that depends on them, but not on anything else left over, is accepted under A17
        rather than refused: compiled C passes a narrow argument on to a callee of its own as the register it
        is in, and that callee (with no signature here) is compared whole, though as a C function it reads only
        the declared part (A4). Other code must not depend on them."""
        from drdoom import borrow_ni
        out, kept = self._borrow_check1(addr, code, parts, sig, nargs, csig, limits, kept_ok, junk, narrow, depth)
        if narrow and limits.cuts_ok and out.verdict == borrow_ni.DEPENDS and \
                not out.why.startswith(decode_check.REASON):
            wide, kept = self._borrow_check1(addr, code, parts, sig, nargs, csig, limits, kept_ok, junk, (), depth)
            if wide.verdict != borrow_ni.DEPENDS:
                past, above = any(w == 0 for _, w in narrow), any(w > 0 for _, w in narrow)
                what = ("an argument register past, or the bits of one above, what its signature declares"
                        if past and above else "an argument register past those its signature declares" if past
                        else "the bits of an argument register above its declared argument")
                why = (f"its outcome may depend on {what}: " + out.why.removeprefix("its ")
                       + ("" if wide.exact else f"; {wide.why}"))
                return dataclasses.replace(wide, why=why, exact=False), kept
            return wide, kept
        return out, kept

    def _borrow_check1(self, addr, code, parts, sig, nargs, csig, limits, kept_ok, junk=(), narrow=(), depth=None):
        from drdoom import borrow_ni
        refused: list[tuple[int, str]] = []

        def call_refusal(a, tail=False, junk=(), depth=None):
            why = self.call_refusal(a, tail, junk, depth)
            if why is not None:
                refused.append((a, why))
            return why

        def check(**more):
            refused.clear()
            out = borrow_ni.check(self.arch, code, addr, sig, self.callee_sigs, **kw, **more)
            if out.verdict == borrow_ni.UNDECIDED and refused:
                # The target calls or jumps to code the prover refuses (a target of its own that depends on
                # what it was left, say): no C function, so no A17 for it either.
                a, why = refused[0]
                return dataclasses.replace(out, verdict=borrow_ni.DEPENDS, why=f"it goes on to {a:#x}, and {why}")
            return out

        kw = dict(parts=parts, nargs=nargs, variadic=bool(csig and csig.variadic), junk=junk, narrow=narrow,
                  rodata=list(self.original.rodata), readonly=self.readonly,
                  images=[(s.addr, s.addr + len(s.data)) for s in self.original.segments if s.data],
                  call_refusal=call_refusal, ends=self.ends,
                  apple=getattr(self.original, "fmt", "elf") == "macho", tail_rax=self._rax_kept.__contains__,
                  limits=limits, depth=depth,
                  # The stack arguments its signature declares: equiv compares them at the call (args_by_signature).
                  stack_args=tuple(csig.arg_bytes[len(self.arch.arg_regs):]) if csig is not None else ())
        out = check()
        differs = str(out.stats.get("differs", ""))
        # Only a difference through the jumper's RAX alone (reviewer L1: not one that also involves R11).
        if (out.verdict == borrow_ni.DEPENDS and kept_ok and differs.startswith("return value")
                and "(it depends on RAX, which its jumper left there" in out.why):
            again = check(share_rax=True)
            if again.verdict == borrow_ni.INDEPENDENT or (again.verdict == borrow_ni.UNDECIDED and limits.cuts_ok):
                return again, True
            return again, False
        return out, False

    def prove(self, timeout_ms: int | None = None, loop_bound: int = equiv.DEFAULT_LOOP_BOUND,
              rlimit: int = equiv.MAIN_RLIMIT, frame_temp_blind: bool = False,
              frame_temps: bool = False) -> equiv.Result:
        """timeout_ms: wall-clock backstop only; rlimit: the final query's work budget (equiv.check).
        frame_temp_blind: as equiv.check's (pipeline.prove_u3, after a counterexample in frame temporaries only).
        frame_temps: prove under assumption A19 (equiv.check's frame_temps); the result is then labelled.

        The recompiled code's own sections are placed symbolically (placement.py, assumption A16): only the
        original's read-only data, read-only ranges and segments are concrete. Without them (no third link)
        there is no proof (UNSUPPORTED)."""
        placed = placement.for_pair(self)
        if isinstance(placed, equiv.Result):
            return placed
        res = equiv.check(
            self.arch,
            equiv.Version(self.code, self.entry, f"original {self.name}", self.parts),
            equiv.Version(self.rec.code, self.rec.base, f"recovered {self.name}"),
            self.sig, self.callee_sigs,
            rodata=placed.rodata,
            timeout_ms=timeout_ms, loop_bound=loop_bound, readonly=placed.readonly, rlimit=rlimit,
            call_refusal=self.call_refusal,
            images=placed.images,
            ends=self.ends,
            self_sig=self.self_sig,
            site_sigs=({a: self.site_sig for a in indirect_call_sites(self.arch, self.rec.code, self.rec.base)}
                       if self.site_sig is not None else None),
            placement=placed.placement,
            apple=getattr(self.original, "fmt", "elf") == "macho",
            tail_rax=self._rax_kept.__contains__,
            tail_assumed=self._a17.get,
            frame_temp_blind=frame_temp_blind,
            frame_temps=((lambda t: belowptr.reaches_below_argument(self.original, t)) if frame_temps else None),
        )
        if res.verdict == equiv.COUNTEREXAMPLE and re.fullmatch(r"exit kind \((return vs tailcall|tailcall vs "
                                                                r"return)\)", res.reason) and \
                self.site_sig is not None and len(self.site_sig.arg_bytes) > len(self.arch.arg_regs):
            # The C calls through a function pointer that passes stack arguments (Plan.site) and one version
            # leaves by a tail call, the other by a call and a return: the compiler chooses a tail call when the
            # stack arguments can stay in place, and no C the agent writes changes that, so as a counterexample
            # it would only use up the agent's attempts (red team R3). Refused as before Plan.site took such
            # calls (POINTER_STACK); random testing is blind to them (site_blind), so the verdict ends UNKNOWN.
            return dataclasses.replace(
                res, verdict=equiv.UNSUPPORTED, counterexample=None,
                reason=f"{res.reason}: one version leaves by a tail call and the other by a call and a return, at "
                       "a call through a function pointer that passes stack arguments; the compiler, not the C, "
                       "chooses whether such a call is a tail call, and the prover can't compare the two ways out")
        return res

    # Set by the caller when known (pipeline.check_candidate): the declared return type as C text and the
    # callees' names in the C, for the label texts of the declared types testing falls back to (relax_labels).
    ret_type: str = ""
    callee_names: dict[int, str] = {}

    @functools.cached_property
    def declared_callees(self) -> dict[int, Signature]:
        """The callees as random testing compares them at their declared types: each known signature merged with
        the C's own calls to it (FloatLayout.call_sites), at the widths the ABI gives the declared types, as
        pipeline.make_plan's Plan.callees (review E1: the C can't narrow what is compared by declaring a callee
        differently, nor can a prototype from Ghidra that misses parameters). Without call sites, the
        signatures as given (the pipeline's prover path already passes Plan.callees)."""
        sites = self.floats.call_sites if self.floats is not None else {}
        if not sites:
            return dict(self.callee_sigs)
        abi = contract.abi_of(self.original)
        out = dict(self.callee_sigs)
        for addr, views in sites.items():
            known = [self.callee_sigs[addr]] if addr in self.callee_sigs else []
            m = abi_facts.merge(known + list(views))
            ret_abi = contract.ret_bytes(m.ret_bytes, abi) if 0 < m.ret_bytes < 8 else 0
            out[addr] = dataclasses.replace(m, arg_bytes=[contract.arg_bytes(w, abi) for w in m.arg_bytes],
                                            ret_abi=ret_abi, ret_junk=False,
                                            trusted=bool(known) and known[0].trusted)
        return out

    @functools.cached_property
    def strict_callees(self) -> dict[int, Signature]:
        """The callees as the full-width comparison tried first sees them (policy U3, as Plan.strict_callees):
        every argument at 8 bytes, every argument register unless the callee's own proof bounds what it reads,
        and the unused bits of a narrow result separate in each version (Signature.ret_junk)."""
        nregs = len(self.arch.arg_regs)
        out = {}
        for addr, s in self.declared_callees.items():
            full = [8] * len(s.arg_bytes)
            if not s.trusted and not s.variadic and len(s.arg_bytes) < nregs:
                full = [8] * nregs
            out[addr] = dataclasses.replace(s, arg_bytes=full, ret_junk=True)
        return out

    @property
    def strict_sig(self) -> Signature:
        """The function's signature with the whole return register (two for 9-16 bytes) compared."""
        if not self.sig.ret_bytes:
            return self.sig
        return dataclasses.replace(self.sig, ret_bytes=contract.strict_ret_bytes(self.sig.ret_bytes))

    def _relaxable(self) -> dict[str, bool]:
        """Which declared types can narrow the comparison (pipeline.prove_u3's `can`)."""
        decl, strict = self.declared_callees, self.strict_callees
        return {"ret": self.strict_sig.ret_bytes != self.sig.ret_bytes,
                "args": any(decl[a].arg_bytes != strict[a].arg_bytes for a in decl),
                # Only from a declared model: a pair given the strict one (the prover's first pass) stays strict.
                "cret": any(not s.ret_junk and _narrow_result(s) for s in decl.values())}

    def relax_labels(self, relaxed) -> list[str]:
        """The label texts for the declared types a TESTED verdict relied on, worded as pipeline._assumptions."""
        def name(a: int) -> str:
            # A callee not recovered yet has the binary's name: shown only as scribe.shown_name allows.
            n = self.callee_names.get(a) or (self.floats.call_names.get(a) if self.floats is not None else None)
            return shown_name(n, a) if n else f"{a:#x}"
        decl, strict = self.declared_callees, self.strict_callees
        out = []
        if "ret" in relaxed:
            out.append(f"return type {self.ret_type}" if self.ret_type else
                       "return type (callers use only "
                       f"{contract.bits_text(self.sig.ret_bytes, (self.arch.ret_reg, self.arch.ret_reg2))})")
        if "args" in relaxed:
            out.append("argument types of " + ", ".join(sorted(name(a) for a in decl
                                                               if decl[a].arg_bytes != strict[a].arg_bytes)))
        if "cret" in relaxed:
            out.append("result types of " + ", ".join(sorted(name(a) for a, s in decl.items()
                                                             if not s.ret_junk and _narrow_result(s))))
        return out

    def run(self, sc: replay.Scenario) -> tuple[list[str], bool]:
        """(differences, conclusive) for one scenario; inconclusive = both versions faulted, or the
        emulator couldn't model memory one of them touched (replay.conclusive), or they agree and one reached
        code the prover refuses to take for a callee (replay.refused_reason)."""
        diffs, ra, rb = self._run(sc)
        return diffs, replay.conclusive(ra, rb) and replay.refused_reason(ra, rb, diffs) is None

    def _run(self, sc: replay.Scenario, count_visits: bool = False, callees: dict[int, Signature] | None = None,
             sig: Signature | None = None) -> tuple[list[str], replay.Run, replay.Run]:
        """Both versions on one scenario, the callees modelled by `callees` (default: declared_callees), the
        result compared at `sig` (default: self.sig)."""
        ra, rb = self._runs(sc, count_visits, callees)
        return self._compare(sc, ra, rb, sig), ra, rb

    def _compare(self, sc: replay.Scenario, ra: replay.Run, rb: replay.Run, sig: Signature | None = None) -> list[str]:
        return replay.compare(self.arch, sig or self.sig, sc.regs[self.arch.sp], ra, rb,
                              replay._final_byte(ra, sc, self.segments, self.fixed),
                              replay._final_byte(rb, sc, self.segments, self.fixed), self.floats,
                              temp_blind=getattr(self, "_temp_blind", False))

    def _runs(self, sc: replay.Scenario, count_visits: bool = False, callees: dict[int, Signature] | None = None
              ) -> tuple[replay.Run, replay.Run]:
        callees = self.declared_callees if callees is None else callees
        ra, rb = self._execute(sc, count_visits, callees)
        if sc.frame_seed is not None:
            # Fuzzing: when the callees reach frame objects that differ between the versions (another layout,
            # an object only one version passes), run both again with the callee writing only what both can
            # take (replay.frame_plan), so a correct pair gets the same bytes in both (review X2, X3).
            applied: dict = {}
            for _ in range(3):
                plan = replay.frame_plan(ra, rb)
                if replay.plan_covers(applied, plan):
                    break
                for k, caps in plan.items():
                    applied.setdefault(k, {}).update(caps)
                ra, rb = self._execute(dataclasses.replace(sc, frame_plan=applied), count_visits, callees)
            else:
                if not replay.plan_covers(applied, replay.frame_plan(ra, rb)):
                    why = "the callees' views of the two frames kept changing between reruns"
                    for r in (ra, rb):
                        r.emulator_limit, r.limit_kind = why, replay.LIMIT_FRAME
        return ra, rb

    def _too_deep(self, ra: replay.Run, rb: replay.Run) -> bool:
        """Neither version returned and a recursive one ran out of steps: that run says nothing (it need not
        diverge). Not when the other version returned: then the one still running after _execute's retry
        is a difference (it may recurse without end, a stack overflow on hardware)."""
        if ra.error is None or rb.error is None:
            return False
        return any(r.out_of_steps and mine for r, mine in zip((ra, rb), self.recursive))

    def _execute(self, sc: replay.Scenario, count_visits: bool = False,
                 callees: dict[int, Signature] | None = None) -> tuple[replay.Run, replay.Run]:
        callees = self.declared_callees if callees is None else callees
        targets = self.callees | set(callees)
        kw = dict(protect=self.code_ranges, fixed=self.fixed, readonly=self.readonly, count_visits=count_visits,
                  floats=self.floats, never_returns=self.ends.stops_at if self.ends else None,
                  refused=self.target_refusal, stack_layout=self.stack_layout, format_reads=self._format_reads)
        if any(self.recursive):
            kw.update(max_insns=RECURSIVE_STEPS, max_calls=RECURSIVE_CALLS)
        ra = replay.execute(self.arch, self.segments, self.entry, sc, callees, targets, **kw)
        rb = replay.execute(self.arch, self.segments, self.rec.base, sc, callees, targets, **kw,
                            side="recompiled", stack_need=replay.stack_need_of(ra))
        self._mark_calls(ra, rb)
        # One version returned and the other ran out of steps: often only a speed difference (a
        # vectorized original against a plain loop, a recursion deeper than RECURSIVE_STEPS). Give the slow
        # one far more steps before calling it a difference; one that still doesn't return is reported (it
        # may never terminate, or recurse until the stack overflows). A version that doesn't call itself
        # gets main's budget and call limit, as in a pair with no recursion: the recursive caps would
        # report a correct loop that makes more than RECURSIVE_CALLS calls.
        if ra.out_of_steps != rb.out_of_steps and (ra.error is None or rb.error is None) \
                and checkbudget.current().whole_expired():
            # G17: no time left for the slow version's longer run: this run says nothing (never a difference).
            for r in (ra, rb):
                r.emulator_limit, r.limit_kind = LIMIT_BUDGET, LIMIT_BUDGET
        elif ra.out_of_steps != rb.out_of_steps and (ra.error is None or rb.error is None):
            mine = self.recursive[0 if ra.out_of_steps else 1]
            budget = dict(kw, max_insns=RECURSIVE_RETRY_STEPS, max_calls=RECURSIVE_RETRY_CALLS) if mine \
                else dict(kw, max_insns=RETRY_STEPS, max_calls=None)
            if ra.out_of_steps:
                ra = replay.execute(self.arch, self.segments, self.entry, sc, callees, targets, **budget)
                need = replay.stack_need_of(ra)    # slots the first run of the original didn't store
                if any(kk < len(rb.events) and not set(s) <= set(getattr(rb.stack_args.get(kk), "mem", ()))
                       for kk, s in need.items()):
                    rb = replay.execute(self.arch, self.segments, self.rec.base, sc, callees, targets, **kw,
                                        side="recompiled", stack_need=need)
            else:
                rb = replay.execute(self.arch, self.segments, self.rec.base, sc, callees, targets, **budget,
                                    side="recompiled", stack_need=replay.stack_need_of(ra))
        self._mark_calls(ra, rb)
        if self._too_deep(ra, rb):
            for r in (ra, rb):
                r.emulator_limit, r.limit_kind = LIMIT_RECURSION, LIMIT_RECURSION
        return ra, rb

    def _format_reads(self, address: int, regs: list[int], sig: Signature) -> int | None:
        """replay.execute's format_reads: the integer argument registers a call to the printf-family callee at
        `address` reads by its constant format string (formats.registers_read, from the original's read-only
        bytes), under exactly the conditions equiv.Differ._format_unread leaves the rest out; else None."""
        if self.ends is None or getattr(self.original, "fmt", "elf") == "macho" or not sig.variadic \
                or sig.has_float or sig.sret:
            return None
        name = self.ends.name_of(address)
        if not name:
            return None
        got = formats.call_reads(name, len(sig.arg_bytes), lambda j: regs[j] if j < len(regs) else None,
                                 self._ro_byte)
        return got[0] if got is not None else None

    def _ro_byte(self, addr: int) -> int | None:
        for a, d in self.original.rodata:
            if a <= addr < a + len(d):
                return d[addr - a]
        return None

    def _mark_calls(self, ra: replay.Run, rb: replay.Run) -> None:
        """ra.indirect_calls: the original's calls through a pointer (each returned to the address after one of
        its indirect call instructions; replay._stack_arg_diffs). rb.site_regs: at each call the recompiled code
        made through a pointer, the argument registers the C's pointer type declares, as the prover reads them
        (site_sig, coverage gap G16). replay leaves the rest out under the label "site"."""
        if self._orig_returns is None:
            self._orig_returns = indirect_call_returns(self.arch, self.code, self.entry)
        ra.indirect_calls = {k for k, back in ra.call_back.items() if back in self._orig_returns}
        if self.site_sig is None or self.site_sig.variadic:
            return
        if self._site_returns is None:
            self._site_returns = indirect_call_returns(self.arch, self.rec.code, self.rec.base)
        n = min(len(self.site_sig.arg_bytes), len(self.arch.arg_regs))
        rb.site_regs = {k: n for k, back in rb.call_back.items() if back in self._site_returns}

    def _run_u3(self, sc: replay.Scenario, count_visits: bool = False
                ) -> tuple[list[str], replay.Run, replay.Run, set[str]]:
        """One fuzzing scenario under policy U3, as pipeline.prove_u3 proves: compared first at full width (the
        whole return register, every callee argument at 8 bytes and every argument register, a callee's narrow
        result with junk of each version's own above it). When that differs, and only in what a declared type
        excuses (the return value: "ret"; call arguments: "args"; failing those, callees' results: "cret"),
        compared again trusting those types. (differences, original run, recompiled run, what was trusted)."""
        can = self._relaxable()
        if not any(can.values()):
            diffs, ra, rb = self._run(sc, count_visits)
            return diffs, ra, rb, set()
        strict, decl = self.strict_callees, self.declared_callees
        relaxed: set[str] = set()
        ra, rb = self._runs(sc, count_visits, strict)

        def diffs_now() -> list[str]:
            sig = self.sig if "ret" in relaxed else self.strict_sig
            if "args" in relaxed:
                return self._compare(sc, replay.relax_args(self.arch, ra, strict, decl),
                                     replay.relax_args(self.arch, rb, strict, decl), sig)
            return self._compare(sc, ra, rb, sig)

        while True:
            diffs = diffs_now()
            if not diffs:
                return diffs, ra, rb, relaxed
            more = _relaxable_diffs(diffs)
            if more and not more <= relaxed and all(can[c] for c in more):
                relaxed |= more
                continue
            if can["cret"] and "cret" not in relaxed:
                relaxed.add("cret")
                ra, rb = self._runs(sc, count_visits, {a: dataclasses.replace(s, ret_junk=False)
                                                       for a, s in strict.items()})
                continue
            return diffs, ra, rb, relaxed

    def replay(self, cx: equiv.Counterexample) -> list[str]:
        """The concrete difference on the solver's counterexample (empty: it did not reproduce)."""
        return self.replay_report(cx).diffs

    def replay_report(self, cx: equiv.Counterexample) -> ReplayReport:
        """The counterexample run on both versions: the differences, and whether the run said anything
        (inconclusive: the emulator couldn't run these inputs, `reason` says why; conclusive with no
        difference: both versions agreed, so the difference is in something the emulator doesn't model)."""
        diffs, ra, rb = self._run(replay.scenario_from_counterexample(cx))
        why = replay.inconclusive_reason(ra, rb) or replay.refused_reason(ra, rb, diffs)
        return ReplayReport(diffs, why is None, "" if why is None else why[1])

    def frame_temps_only(self, cx: equiv.Counterexample) -> str:
        """The prover's counterexample run on both versions, when it differs only in frame bytes below every frame
        address a callee is pointed at (replay.SKIP_FRAME_TEMP, slots where compilers keep temporaries): the first
        difference; else "". The run must be conclusive, and the comparison that leaves those bytes out
        (temp_blind) must find nothing else. The pipeline then tests the pair as with no proof, which labels the
        result (pipeline.prove_u3): correct C was sent back over a spill slot (zlib deflate_stored)."""
        sc = replay.scenario_from_counterexample(cx)
        diffs, ra, rb = self._run(sc)
        if not diffs or replay.inconclusive_reason(ra, rb) or replay.refused_reason(ra, rb, diffs) \
                or not replay.frame_temp_diffs(ra, rb):
            return ""
        self._temp_blind = True
        try:
            return "" if self._compare(sc, ra, rb) else diffs[0]
        finally:
            self._temp_blind = False

    # Bytes of the integer result register (Arch.ret_reg) to watch though the Signature doesn't compare them: set
    # by the caller (pipeline.check_candidate) when Ghidra's prototype of the original has an integer result
    # where the C's is a float (source-holes review S2). Two runs that leave different values there agree on
    # nothing the original's callers read: no TESTED (fuzz).
    watch_ret: int = 0

    def watched_ret(self, ra: replay.Run, rb: replay.Run) -> str:
        """Why the watched integer result (watch_ret) rules out TESTED for these two runs, or ""."""
        n = self.watch_ret
        if not n or (self.sig.ret_bytes >= n and not self.sig.has_float and not self.sig.sret):
            return ""
        r = self.arch.ret_reg
        m = (1 << (8 * n)) - 1
        if (ra.regs.get(r, 0) & m) == (rb.regs.get(r, 0) & m):
            return ""
        return (f"Ghidra's prototype of the original returns an integer in {r}, where the C returns a "
                f"floating-point value, and the two versions leave different values there")

    def system_instruction(self) -> str:
        """The first system instruction in either version's code (the original's main part and cold parts,
        then the recompiled C's), decoded from each start, with whose it is and why ("" when none): random
        testing can't test one even when no run reaches it, and the prover refuses it (replay.LIMIT_MACHINE, red
        team merge-3 F1). The C's own counts too: a guarded `__rdtsc()` no random run reaches."""
        for side, addr, code in (("the original", self.entry, self.code),
                                 *(("the original", a, c) for a, c in self.parts),
                                 ("the recovered C", self.rec.base, self.rec.code)):
            why = replay.machine_instruction(self.arch, addr, code)
            if why:
                return f"{side}: {why}"
        return ""

    @property
    def stack_layout(self) -> str:
        """How random testing reads undeclared stack arguments (replay.execute's stack_layout). Apple arm64 packs
        them, so from the stack pointer byte by byte (PACKED), and only when the C passes nothing on the stack
        itself: otherwise the build may lay the C's own stack arguments out the Linux way (build.Unsupported),
        and the same bytes would mean different arguments (a false counterexample, test_apple_abi E2C). Each
        such call is then in float_layout's `blind`, so there is no TESTED without the comparison."""
        if contract.abi_of(self.original) != contract.APPLE_ARM64:
            return replay.SLOTS
        passes = self.floats.stack_passed if self.floats is not None else bool(build.apple_abi_problem(self.rec.ir))
        return replay.NOT_READ if passes else replay.PACKED

    # The type of every call through a function pointer in the recovered code (pipeline Plan.site), handed to the
    # prover as call-site Signatures (prove: equiv.check's site_sigs), and what random testing then can't compare
    # (float_blind). None / "" for most functions.
    site_sig: Signature | None = None
    site_blind: str = ""
    _site_returns: set[int] | None = None       # indirect_call_returns of the recompiled code (_mark_calls)
    _orig_returns: set[int] | None = None       # and of the original (_mark_calls)

    @property
    def float_blind(self) -> str:
        """What float value fuzzing leaves uncompared ("" when none)."""
        if self.site_blind:
            return "; ".join(x for x in (self.site_blind, self._float_blind()) if x)
        return self._float_blind()

    def _float_blind(self) -> str:
        if self.floats is not None:
            blind = [self.floats.blind] if self.floats.blind else []
            for addr, views in sorted(self.floats.call_sites.items()):
                known = self.callee_sigs.get(addr)
                if known is not None and known.has_float and not any(v.has_float for v in views):
                    # Its known prototype has a float the C's calls don't: which register, the Signature
                    # doesn't say (review E3).
                    name = build._printable(self.floats.call_names.get(addr) or f"{addr:#x}")[:60]
                    blind.append(f"the known prototype of {name} has floating-point values that the C's calls to "
                                 "it don't, which are not compared")
            return "; ".join(blind)
        if self.sig.has_float or any(s.has_float for s in self.callee_sigs.values()):
            return "floating-point values are not compared (no float layout)"
        return ""

    @property
    def float_aware(self) -> bool:
        """Whether floats are part of this function (in the C, or a known callee prototype): then a vector
        register the comparison can't see that differs between the versions makes it blind
        (replay.uncompared_vectors). Code with no float anywhere uses them only as scratch (vectorized loops)."""
        f = self.floats
        if f is None:
            return False
        return bool(self.sig.has_float or f.ret or f.args or f.callee_args
                    or any(v.has_float for vs in f.call_sites.values() for v in vs)
                    or any(s.has_float for s in self.callee_sigs.values()))

    def skip_labels(self) -> dict[str, str]:
        """{replay.SKIP_* key: label text}: the prover's texts for left-out argument registers, SKIP_LABELS for
        the rest."""
        text = equiv._relaxation_labels(self.arch, self.sig)
        return {**{k: text[k] for k in (replay.SKIP_CLOBBER, replay.SKIP_RET2, replay.SKIP_ENTRY,
                                        replay.SKIP_VARARGS, replay.SKIP_STACK, replay.SKIP_X8,
                                        replay.SKIP_X8_ENTRY, replay.SKIP_FPFLAGS, replay.SKIP_SITE)},
                **SKIP_LABELS}

    @staticmethod
    def _small_may_help(rep: FuzzReport) -> bool:
        """Whether fuzz retries with small memory (SMALL_RETRY_SHARE): fewer than MIN_CONCLUSIVE runs completed,
        some ran out of steps, faulted, reached memory above the emulator's addresses or mapped too many pages
        (what huge sizes and wild pointers read from made-up memory cause), and the rest did that or reached the
        top page (where a wild pointer can land too). Not for a system instruction or code the prover refuses,
        nor when every run reached the top page (an address the code names itself): small values change none of
        those."""
        why = set(rep.inconclusive)
        return rep.conclusive < MIN_CONCLUSIVE and not rep.refused and not rep.machine and \
            bool(why & {replay.BOTH_FAILED, replay.LIMIT_HIGH, replay.LIMIT_PAGES}) and \
            why <= {replay.BOTH_FAILED, replay.LIMIT_HIGH, replay.LIMIT_PAGES, replay.LIMIT_TOP_PAGE}

    def fuzz(self, runs: int = 200, seed: str | None = None, exit_kind_blind: bool = False,
             refused_blind: bool = False, temp_blind: bool = False) -> FuzzReport:
        """As _fuzz. temp_blind (no proof to cross-check, pipeline): where both versions' frames are laid out the
        same and a callee can see them, frame bytes below every frame address it is pointed at are not compared (the
        slots where compilers keep temporaries, which differ with register allocation: correct C was rejected
        over one, h3_st_inventory_dir, zlib deflate_stored); an agreeing run where they differed gives the label
        SKIP_FRAME_TEMP, so the result is never plain TESTED. After a proof, and replaying a counterexample, every
        byte is compared, as the prover does."""
        self._temp_blind = temp_blind
        try:
            return self._fuzz(runs, seed, exit_kind_blind, refused_blind)
        finally:
            self._temp_blind = False

    def _fuzz(self, runs: int = 200, seed: str | None = None, exit_kind_blind: bool = False,
              refused_blind: bool = False) -> FuzzReport:
        """exit_kind_blind (no proof to cross-check, pipeline): with site_blind, a run whose only difference is
        the exit kind (replay.EXIT_KIND) says nothing (replay.LIMIT_EXIT_KIND) instead of being the failure: the
        compiler turns the C's call through a pointer into a tail call when its stack arguments can stay in
        place, which no C changes, and whether the callee then sees the same stack arguments is what random
        testing can't compare there (red team R3). Never TESTED either way (site_blind).

        refused_blind (no proof to cross-check, pipeline): a run in which the original reached code the prover
        refuses to take for a C function (Run.refused) and the rewrite did not says nothing, though the runs
        differ: the run modelled that code as a callee, so a rewrite that does what the code does (it can't
        jump there itself) differs in the calls whatever it does, and correct C was blamed (red team G18, O1).
        Such a run is counted as refused (replay.LIMIT_REFUSED), so never TESTED either. After a proof, a
        difference there still counts: it is the cross-check that finds the prover's mistakes."""
        rng = random.Random(seed or f"{self.arch.name}:{self.entry:#x}")
        rep = FuzzReport(float_blind=self.float_blind)
        skipped: set[str] = set()
        relaxed: set[str] = set()
        tails: list[str] = []
        # A C with no float: x86-64 AL at each call with no signature, per call index, over the agreeing runs, and
        # the first dropped vector argument seen there (replay.dropped_vector_args, review-stack-fix S3).
        als: dict[int, set[int]] = {}
        dropped: dict[int, str] = {}
        i, total = 0, runs
        mixed = False                       # G29: every other run small from EARLY_SMALL_AFTER on
        clock = checkbudget.current()
        while True:
            if clock.whole_expired():
                rep.planned = total         # G17: the runs made so far are what the verdict rests on
                break
            if i == EARLY_SMALL_AFTER < runs and self._small_may_help(rep) and \
                    rep.conclusive * runs < MIN_CONCLUSIVE * i:
                mixed = True
            if i == runs and total == runs and self._small_may_help(rep):
                total = runs + int(runs * SMALL_RETRY_SHARE)
            if i >= total or (i > runs and rep.conclusive >= MIN_CONCLUSIVE):
                break
            small = i >= runs or (mixed and i % 2 == 1)
            sc = replay.random_scenario(self.arch, rng, small=small)
            i += 1
            diffs, ra, rb, used = self._run_u3(sc)
            why = replay.inconclusive_reason(ra, rb) or replay.refused_reason(ra, rb, diffs)
            if why is None and refused_blind and diffs and ra.refused and not rb.refused:
                why, diffs = (replay.LIMIT_REFUSED, ra.refused), []
            if why is None and exit_kind_blind and self.site_blind and diffs and \
                    all(d.startswith(replay.EXIT_KIND) for d in diffs):
                why, diffs = (replay.LIMIT_EXIT_KIND, diffs[0]), []
            rep.runs += 1
            if why is None:
                rep.conclusive += 1
                rep.small += small
                if not diffs:
                    relaxed |= used
                    if self.float_aware and not rep.float_blind:
                        rep.float_blind = replay.uncompared_vectors(self.arch, ra, rb)
                    elif not self.float_aware:
                        for k, al in ra.al_calls.items():
                            als.setdefault(k, set()).add(al)
                        for k, why in replay.dropped_vector_args(self.arch, ra, rb):
                            dropped.setdefault(k, why)
                    if not rep.float_blind:
                        rep.float_blind = self.watched_ret(ra, rb)
                    skipped |= replay.skips_that_mattered(self.arch, self.sig, ra, rb, self.floats)
                    for a in dict.fromkeys(ra.jumped + rb.jumped):
                        tails += self._a17.get(a, [])
            else:
                rep.inconclusive[why[0]] = rep.inconclusive.get(why[0], 0) + 1
                if why[0] == replay.LIMIT_REFUSED:
                    rep.refused += 1
                    rep.refused_detail = rep.refused_detail or why[1]
                elif why[0] == replay.LIMIT_MACHINE:
                    rep.machine += 1
                    rep.machine_detail = rep.machine_detail or why[1]
                runaway = replay.runaway_run(ra, rb)
                if runaway:
                    rep.runaway += 1
                    rep.runaway_detail = rep.runaway_detail or runaway
            if diffs:
                regs = self.floats.args if self.floats is not None else \
                    tuple((r, 8) for r in range(8)) if self.sig.has_float else ()
                if regs:            # what the agent needs to see the difference: the float inputs too
                    diffs = diffs + [replay.describe_floats(self.arch, sc, regs)]
                rep.failure, rep.failing_run, rep.scenario = diffs, i - 1, sc
                # Run it again counting instruction visits, to place it against a loop bound (within_bound).
                _, ca, cb, _ = self._run_u3(sc, count_visits=True)
                if ca.max_visits is not None and cb.max_visits is not None:
                    rep.max_visits = (ca.max_visits, cb.max_visits)
                break
        if not rep.float_blind:
            # Only where the original's AL was the same count in every run (a constant, as a compiler sets it for
            # a variadic call); arm64 has no AL: every such register counts.
            rep.float_blind = next((why for k, why in sorted(dropped.items())
                                    if self.arch.name != "x86_64" or len(als.get(k, ())) == 1), "")
        labels = self.skip_labels()
        rep.skipped = [k for k in replay.SKIP_ORDER if k in skipped]
        rep.relaxed = [k for k in ("ret", "args", "cret") if k in relaxed]
        rep.tail_assumed = list(dict.fromkeys(tails))
        rep.assumes = self.relax_labels(rep.relaxed) + [labels[k] for k in rep.skipped] + \
            ([equiv.tail_entry_label(rep.tail_assumed)] if rep.tail_assumed else [])
        return rep


def _narrow_result(s: Signature) -> bool:
    """Whether a callee's declared result leaves bits of its result registers unused (Plan.narrow_ret)."""
    return 0 < s.ret_bytes < 8 and max(s.ret_abi, s.ret_bytes) < 8 or 8 < s.ret_bytes < 16


def _relaxable_diffs(diffs: list[str]) -> set[str] | None:
    """{"ret", "args"}: what replay.compare's differences are in, when every one is the return value or the
    calls' arguments (pipeline._relaxable for the prover's parts); None if anything else differs."""
    cats = set()
    for d in diffs:
        if d.startswith("return value"):
            cats.add("ret")
        elif d.startswith("calls: "):
            cats.add("args")
        else:
            return None
    return cats or None
