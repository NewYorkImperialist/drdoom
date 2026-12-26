# How it works

Why DrDoom checks the C it writes, and the lift, recover, recompile, prove, test and repair loop each function goes through.

[Back to the README](../README.md) · [All docs pages](index.md)

## What DrDoom does

LLMs have gotten good at reverse engineering. Give one a stripped function and
it hands back C with sensible names, real types, and clean control flow, in
seconds instead of hours. They also hallucinate, and in reverse engineering a
hallucination doesn't look like one. Recovered code with a flipped comparison,
an off-by-one, or a dropped side effect reads just as cleanly as correct code.
The names are plausible, the structure is tidy, and your understanding of the
binary is now wrong in a way you can't see by reading it.

DrDoom is an agentic reverse engineer that proves its output. It takes a
stripped binary and has Claude recover readable, named C for each function. Then
it recompiles that C and uses an SMT solver to prove, function by function, that
it behaves the same as the original machine code, or to find an input where it
doesn't. Each function comes with a verdict
that tells you whether to believe it (a real one:
[A real result](../README.md#a-real-result)).

A PROVEN function comes with an SMT-LIB certificate that anyone can re-check
with an off-the-shelf solver, without DrDoom's own solver run (the query itself
still comes from DrDoom's lifting). A COUNTEREXAMPLE comes
with an input you can replay on both versions, and the agent uses that input to
repair the C.

## Why this exists

Most of reverse engineering is recovering what the compiler threw away: names,
types, struct layouts, intent. That work is mostly pattern matching, and pattern
matching is what LLMs do best, so pointing a model at decompiler output is the
obvious way to automate it.

The problem is checking the result. A decompiler-plus-LLM pipeline gives you an
answer and no way to know if it's right. A 2026 study of LLM decompilers
("Decompile-Diverge") found that their output can compile and pass its tests
and still behave differently from the original binary on 4.9 to 13% of
functions. Nothing flags those functions. You find out later, when the code you
relied on does something the binary never did. Tests only cover the inputs
someone thought to try, and reviewing every function by hand defeats the point
of automating the work.

DrDoom splits the job: the LLM proposes, and the solver checks. Claude does what
LLMs are good at, reading decompiler output and writing C a person can follow.
DrDoom then lifts the original machine code and the recompiled C through the
same instruction semantics and asks Z3 whether any input can make their
observable behavior differ. If none can, the function is proven equivalent to
the original, under the [stated assumptions](trusted-base.md),
for the recovered C as compiled with the recorded clang flags. If one can, you
get that input, and so does Claude, which revises the C and tries again.

Not every function ends in a full proof. Functions with loops get bounded
proofs (BOUNDED), and code the prover can't handle falls back to
differential testing (TESTED). Each function carries its verdict, so you always
know which parts of the output rest on a proof and which don't.

## Features

- **Proofs against the machine code.** Equivalence is checked between the original
  binary's instructions and the recompiled output, both lifted through Ghidra's
  SLEIGH semantics. DrDoom never compares two of its own intermediate forms.
- **A verdict per function.** Every finished function ends with exactly one verdict: PROVEN,
  BOUNDED, TESTED, UNKNOWN or COUNTEREXAMPLE, or one that says no C was accepted and why (see
  [Verdicts](verdicts.md) for all of them and the labelled forms).
- **Re-checkable certificates.** Each proof is exported as a standard SMT-LIB
  `.smt2` file. Re-run it with z3 (or another SMT-LIB solver) to confirm the solver's
  answer without DrDoom's own solver run. That the query says "these two behave the same"
  still rests on DrDoom's lifting and symbolic execution.
- **Concrete counterexamples.** When the versions differ, DrDoom produces an input
  that shows the difference and replays it on both the original and the recompiled
  function.
- **Counterexample-guided repair.** The counterexample goes back to Claude with the
  failing C, for up to three repair rounds per function.
- **Differential testing as a fallback.** When a proof can't finish, both versions
  run side by side in the Unicorn emulator on fuzzed inputs.
- **Address-pinned recompilation.** Recovered C is compiled with clang and linked
  so that calls and global accesses resolve to the original binary's addresses,
  which makes the two versions directly comparable.
- **A stated trusted base.** The assumptions every proof depends on are written
  down in [Trusted base and assumptions](trusted-base.md), in plain terms.

## Architecture

DrDoom processes one function at a time through a lift, recover, prove, repair
loop:

```
            ┌────────────────────────────┐
            │            Lift            │
            │   machine code -> P-code   │
            │     (pypcode) + Ghidra     │
            │   decompiler (PyGhidra)    │
            └─────────────┬──────────────┘
                          │
                          ▼
            ┌────────────────────────────┐
            │          Recover           │
            │   Claude writes named C    │
            └─────────────┬──────────────┘
                          │
                          ▼
            ┌────────────────────────────┐
  ┌────────▶│         Recompile          │
  │         │  clang; calls and globals  │
  │         │  pinned to original addrs  │
  │         └─────────────┬──────────────┘
  │                       │
  │                       ▼
  │         ┌────────────────────────────┐
  │         │           Prove            │
  │         │ Z3 SMT equivalence against │
  │         │ the original machine code  │
  │         └──┬──────────┬───────────┬──┘
  │     proven │          │ unknown   │ differs
  │            │          ▼           │
  │            │   ┌─────────────┐    │
  │            │   │     Test    │    │
  │            │   │ Unicorn diff│    │
  │            │   │ emulation on│    │
  │            │   │fuzzed inputs│    │
  │            │   └──┬───────┬──┘    │
  │            │ agree│       │differ │
  │            ▼      ▼       ▼       ▼
  │      ┌───────────────┐  ┌────────────────┐
  │      │    Verdict    │  │ Counterexample │
  │      │PROVEN/BOUNDED │  │   one input,   │
  │      │   + .smt2;    │  │  replayed on   │
  │      │ else TESTED or│  │ both when the  │
  │      │    UNKNOWN    │  │  emulator can  │
  │      └───────────────┘  └────────┬───────┘
  │                                  │
  │                                  ▼
  │                         ┌────────────────┐
  │                         │     Repair     │
  └─────────────────────────│ back to Claude │
     at most 3 rounds       └────────────────┘
```

## The steps

**Lift.** DrDoom lifts the function's machine code to Ghidra P-code with
[pypcode](https://github.com/angr/pypcode), which gives it the semantics of every
instruction in a form the prover can reason about. It also runs Ghidra's
decompiler through
[PyGhidra](https://github.com/NationalSecurityAgency/ghidra/tree/master/Ghidra/Features/PyGhidra)
to get a first, unnamed C draft.

**Recover.** Claude reads the decompiler output and writes clean C: meaningful
function, variable, and parameter names, real types, and readable control flow.

**Recompile.** The recovered C is compiled with clang and linked with lld. Calls
and global accesses are pinned to the original binary's addresses, so a call to
`parse_header` in the new code goes to the same place as the original call did.
The compiler flags are recorded, because the proof is about this exact build: `report.json` holds
DrDoom's version, clang's version line, the exact front-end flags (`cflags`), the loop bound and
the compiler sandbox, and every `.smt2` certificate's header has a `; recompiled with: ...` line.

**Prove.** DrDoom lifts the recompiled function the same way as the original, and
symbolically executes both. [Z3](https://github.com/Z3Prover/z3) then checks
whether any input can make their observable behavior differ (see
[What "equivalent" means](equivalence.md)). If no such input exists, the
function is PROVEN and the query is saved as a certificate.

**Test.** DrDoom also runs the original and recompiled functions in the
[Unicorn](https://www.unicorn-engine.org/) emulator on fuzzed inputs and compares
their observables (differential testing). For a PROVEN or BOUNDED function this is a
cross-check: a difference the proof covers is a PROVER_BUG, and one past the loop bound a
counterexample. Where there is no proof (the solver can't decide within its work budget,
the prover doesn't model the function (UNSUPPORTED), the loop bound is 0 (LOOP), or the
function is "not supported"), testing is all there is. If the runs always agree and at
least 50 ran to completion, the function is TESTED; with fewer, or when a floating-point value was left
uncompared, it is UNKNOWN. Unicorn runs code as the kernel, with no system calls
and its own CPU's ids, so random testing never stands in for a proof of machine
state: a function whose original makes a system call, runs a privileged
instruction (`mov cr0`, `cli`, `wrmsr`, `msr daifset`...) or reads a machine id,
counter or random number (`cpuid`, `rdtsc`, `mrs midr_el1`...) is UNKNOWN, and a
run that reaches such an instruction stops there and counts for nothing. The same
goes for instructions that machines run differently, Unicorn being one of them:
it runs pointer authentication with the keys off, keeps no memory tags and has
no shadow stack. Return-address signing that doesn't pair up (`autiasp` of an
unsigned address, `pacibsp` and then `ret`), pointer authentication of other
pointers (`pacia`, `blraa`...), memory tagging (`stg`, `irg`...) and reserved
NOPs with a register operand (`rdsspd`) make a function UNKNOWN.

**Counterexample.** If the solver or the fuzzer finds an input where the two
versions differ, DrDoom records that input and replays it on both versions to
confirm the difference. If the replay can't run the input, or runs it and sees no
difference (something the emulator doesn't model), the feedback says so and the
prover's description stands.

**Repair.** The counterexample, the failing C, and the observed difference go back
to Claude, which revises the C. The new version goes through Recompile and Prove
again. After three repair rounds without success, the function ends as
COUNTEREXAMPLE if the last problem was a difference, BUILD_ERROR if the C didn't
build, or REJECTED if DrDoom's checks turned it down.
