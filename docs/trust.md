# Trust: what a verdict guarantees

What a PROVEN verdict promises, what it doesn't, what it rests on, and how that was tested. One page;
the full rules are in [Trusted base and assumptions](trusted-base.md).

[Back to the README](../README.md) · [All docs pages](index.md)

## What a PROVEN verdict guarantees

Assuming everything under [What is trusted](#what-is-trusted) is right:

- For every input, the recompiled C and the original machine code behave the same in everything a
  proof compares: the return value, every call (its target, its arguments and the memory the callee
  can see), callee-saved registers and the stack pointer on return, memory outside the function's
  own stack frame, and crashes. The full list: [What "equivalent" means](equivalence.md).
- This is a claim about the recovered C **as compiled by clang with the recorded flags**. The flags,
  the clang version and DrDoom's version are in `report.json` and in every certificate's header.
- The solver's answer can be re-checked without DrDoom: each proof is saved as an SMT-LIB file
  (`.smt2`) that z3 or another SMT-LIB solver can run again. See [Certificates](certificates.md).

A BOUNDED verdict promises the same for inputs within its loop bound K only. A labelled verdict
(`PROVEN (assumes …)`) promises it only where each named label holds. See [Verdicts](verdicts.md).

## What it does not claim

- That the C is the original source, or that its names, comments and types are right. Those are
  not part of the proof: a function proven equal can still be badly named.
- That the original is correct. Equal behaviour includes the original's bugs.
- Anything about another compiler, other flags, or undefined behaviour that another compiler
  exploits differently.
- Anything about stack depth or timing: a proven version may use more stack than the original and
  overflow earlier.
- Anything while another thread, a signal handler or a device changes memory during the call.
- Crashes on bad pointers: memory is modelled as always there, so a version that would crash on a
  NULL pointer can be PROVEN equal to one that doesn't (the first [known gap](known-gaps.md)).
- TESTED is not a proof, and UNKNOWN is no evidence at all.

## What is trusted

- **Ghidra's SLEIGH instruction semantics** (through pypcode), and the processor implementing every
  instruction the original uses.
- **DrDoom's own lifting, symbolic execution and query building.** A re-check confirms the solver's
  answer to the query; that the query asks "do these two behave the same" still rests on this code.
- **Z3**, for DrDoom's own solver run (a re-check can use another solver; certificates have been
  re-checked with z3 and with cvc5's Python API).
- **The recorded clang and lld build**, and **the loader model**: the binary runs at its link
  address, loaded the way its headers describe.
- **The assumptions about the code's surroundings**: callers and callees follow the C calling
  convention, callees' results depend only on what they can see, memory never faults, floating
  point runs in its default mode. All of them, numbered A1-A18 in `src/drdoom/equiv.py`:
  [Trusted base and assumptions](trusted-base.md).
- **The Unicorn emulator**, for TESTED verdicts and for replaying counterexamples (it also
  cross-checks every PROVEN and BOUNDED verdict, but that can only turn one into PROVER_BUG).

## What is not trusted

Claude, and Ghidra's decompiler output. Whatever they get wrong shows up as a COUNTEREXAMPLE or a
failed proof, because the prover compares the recompiled C with the original machine code itself,
not with the decompiler's draft or the model's explanation. (Ghidra's instruction semantics are
trusted; its decompiled C is not.)

## Known gaps

Nine ways PROVEN can still be wrong are known and open, as of December 2026:
[Known gaps](known-gaps.md).

## How it was tested

- An internal audit and five independent reviews found more than 30 ways the prover could say
  PROVEN when the two versions differ. Each one has a regression test and is now fixed or ends as
  "not supported" (tested only). Review keeps finding such bugs, and more are expected.
- Every PROVEN and BOUNDED verdict is cross-checked by random testing (200 runs for PROVEN). A
  difference the proof covers is reported as PROVER_BUG, and nothing is recorded as proven.
- Every proof checks Ghidra's decoding of the machine code against LLVM's disassembler.
- A prototype check of Ghidra's instruction semantics against real hardware (December 2026: 358
  AArch64 and 220 x86-64 instruction forms, about 115,000 cases) found five SLEIGH bugs and one
  DrDoom bug ([`spike/SEMANTICS-VALIDATION.md`](../spike/SEMANTICS-VALIDATION.md)).
- The test suite attacks every compiler sandbox the machine has ([Security](security.md)).

Details: [`spike/SOUNDNESS-AUDIT.md`](../spike/SOUNDNESS-AUDIT.md), [`spike/review/`](../spike/review/)
and the status table in [`spike/launch/READINESS.md`](../spike/launch/READINESS.md).
