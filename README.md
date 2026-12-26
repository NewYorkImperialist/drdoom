<div align="center">

<img src="./assets/banner.png" alt="DrDoom: The Verified Agentic Decompiler. The world's first formally verifying agentic reverse engineer." width="100%">

**LLM-written C, mathematically proven to match the machine code.**

</div>

> **Status: early preview.** The Claude Code plugin runs end to end on small test
> binaries (x86-64 ELF and arm64 Mach-O). Nothing is benchmarked yet. The standalone
> CLI (`drdoom prove`) is still under construction.

## What is DrDoom?

Right now, traditional decompilers (like Ghidra or IDA) produce readable approximations, and
standard LLMs can make those approximations look even cleaner, but both get edge cases wrong,
drop subtle pointer arithmetic, and misinterpret undefined behavior. By pairing an autonomous
agent with formal verification (SMT solving over symbolic execution, a form of translation
validation), DrDoom gives you mathematically guaranteed semantic equivalence between the raw
machine code and the reconstructed source code, under its
[stated assumptions](#trusted-base-and-assumptions).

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
doesn't. `FUN_00401a30` becomes `parse_http_header`, and it comes with a verdict
that tells you whether to believe it:

```
FUN_00401a30  ->  parse_http_header
  PROVEN          certificate: parse_http_header.smt2

FUN_00402b10  ->  read_chunk_length
  COUNTEREXAMPLE  input len=0: original returns 0, recovered returns -1
                  sent back to Claude for repair (round 1 of 3)
```

*Illustrative output: the CLI is under construction.*

A PROVEN function comes with an SMT-LIB certificate that anyone can re-check
with an off-the-shelf solver, without DrDoom's own solver run (the query itself
still comes from DrDoom's lifting). A COUNTEREXAMPLE comes
with an input you can replay on both versions, and the agent uses that input to
repair the C.

### Why this exists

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
the original, under the [stated assumptions](#trusted-base-and-assumptions),
for the recovered C as compiled with the recorded clang flags. If one can, you
get that input, and so does Claude, which revises the C and tries again.

Not every function ends in a full proof. Functions with loops get bounded
proofs (BOUNDED), and code the prover can't handle falls back to
differential testing (TESTED). Each function carries its verdict, so you always
know which parts of the output rest on a proof and which don't.

## In action

<!-- demo GIF goes here once the CLI runs end to end -->

The CLI opens with:

```
██████╗ ██████╗ ██████╗  ██████╗  ██████╗ ███╗   ███╗
██╔══██╗██╔══██╗██╔══██╗██╔═══██╗██╔═══██╗████╗ ████║
██║  ██║██████╔╝██║  ██║██║   ██║██║   ██║██╔████╔██║
██║  ██║██╔══██╗██║  ██║██║   ██║██║   ██║██║╚██╔╝██║
██████╔╝██║  ██║██████╔╝╚██████╔╝╚██████╔╝██║ ╚═╝ ██║
╚═════╝ ╚═╝  ╚═╝╚═════╝  ╚═════╝  ╚═════╝ ╚═╝     ╚═╝
```

## Features

- **Proofs against the machine code.** Equivalence is checked between the original
  binary's instructions and the recompiled output, both lifted through Ghidra's
  SLEIGH semantics. DrDoom never compares two of its own intermediate forms.
- **A verdict per function.** Every finished function ends with exactly one verdict: PROVEN,
  BOUNDED, TESTED, UNKNOWN or COUNTEREXAMPLE, or one that says no C was accepted and why (see
  [Verdicts](#verdicts) for all of them and the labelled forms).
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
  down below, in plain terms.

## Verdicts

Every finished function has exactly one verdict:

| Verdict | Meaning |
|---|---|
| **PROVEN** | Full SMT proof of equivalence, with a certificate: loop-free code, loops that always end within the bound, or recursion proven for any depth (see [Recursive functions](#recursive-functions)). Holds under the [trusted base and assumptions](#trusted-base-and-assumptions). |
| **BOUNDED (K=8)** | Proven for every input on which no instruction of the original runs more than K+1 times (each loop at most K iterations, an inner loop's counted over all trips of the outer one; where both versions call themselves, in each recursive call on its own), with a certificate; inputs that run longer are not covered by the proof. Default K = 8. The verdict always states K. |
| **PROVEN (assumes …)** / **BOUNDED (K=…, assumes …)** | Proven only if each named label holds: most say callers and callees use values as the declared types say (for example the return type's width); some rest on the calling convention and on what the compiler kept in registers, on no argument having been passed on the stack, or on callees reading no floating-point argument that the recovered C doesn't pass. Compared in full, the two can differ in what a label leaves out. Never shown as plain PROVEN. In `report.json` and the plugin's `verdict` field these are PROVEN_ASSUMING and BOUNDED_ASSUMING, with the readable form in `label`. |
| **TESTED** | No proof. The two versions agreed under differential testing on fuzzed inputs, with at least 50 runs that ran to completion. |
| **UNKNOWN** | No proof, and either fewer than 50 random runs ran to completion (the rest faulted, ran out of steps, or touched memory the emulator can't model; the detail says which), or the runs agreed but left a floating-point value uncompared ("floating-point values not compared"), or random testing can't stand in for a proof here: some runs reached code the prover refused to take for a C function, which random testing doesn't run, or the code uses machine state, or instructions that machines run differently, the emulator being one of them (see [How it works](#how-it-works)), or LLVM's disassembler reads an instruction of either version differently from Ghidra (or couldn't run), so random testing would only check Ghidra's reading. Not checked. Its C is kept under `attempts/`, not next to the accepted files. |
| **COUNTEREXAMPLE** | The two versions behave differently. Comes with a concrete input that shows the difference on both. |
| **PROVER_BUG** | The prover said PROVEN, or BOUNDED and the input stayed within the bound, but testing found a difference. A DrDoom bug: nothing is recorded as proven. |
| **REJECTED** | DrDoom's own checks turned the C down, before compiling it or before accepting a result for it (for example a call to a function that isn't in the callee list, a prototype that doesn't match the name, too much C, a number that is an address in the original binary, or C that matches the original only where DrDoom links it), and the repair rounds ran out. Its C is kept under `attempts/`. |
| **BUILD_ERROR** | clang or the linker couldn't build the C, and the repair rounds ran out. Its C is kept under `attempts/`. The plugin shows it as BUILD ERROR. |
| **FAILED** | Not a problem with the C: DrDoom hit an internal error, or (CLI) the call to Claude's API failed. |
| **REFUSED** | CLI only: Claude declined to write C for the function. |

TESTED is weaker evidence than PROVEN, and DrDoom reports it as such; UNKNOWN is no evidence at all.

Random testing leaves out what the prover leaves out, and a little more: at a call through a function
pointer, argument registers that hold only what an earlier call left there or, past the function's declared
parameters, what they held at entry; a floating-point argument the original never set; and which NaN a
floating-point result is (any two NaNs count as equal). When a value left out this way differed between the
two versions in at least one completed run, the verdict says what it rests on, with the prover's wording where
the prover has a label for it, e.g. TESTED (no proof; 500/500 random runs completed and agree; assumes callees
with no known signature read no argument register the original leaves untouched past this function's 1
declared parameter(s)). The same label is in `report.json` (`label`, `assumes`, and `fuzz.skipped`) and in the
plugin's result. No label means nothing left out ever differed. One thing is not seen at all: a signed
return address that the original stores outside its frame goes unnoticed (only the prover refuses it: the
emulator runs pointer authentication with the keys off). On Apple arm64, which packs stack arguments at
their natural size, random testing reads a call's undeclared stack arguments byte by byte from the stack
pointer, and only when the recovered C passes no stack arguments itself; otherwise the function can't end
TESTED.

The plugin also shows these while a function isn't done:

| Status | Meaning |
|---|---|
| **todo** | No C has been submitted for it yet. |
| **COUNTEREXAMPLE**, **BUILD ERROR**, **REJECTED** | The last attempt failed in that way; fix the C from the feedback and submit again (at most 4 attempts per function in a session). |
| **BLOCKED (a callee is not listed)** | The machine code calls an address that DrDoom's callee list doesn't include, so no C can pass yet. Not a problem with the C. |
| **FAILED**, **PROVER_BUG** | As in the table above: a DrDoom problem, not a problem with the C. |
| **SETUP_ERROR** | This machine can't do the check (no compiler sandbox, no clang, Ghidra or Java missing). Not counted against the C and not counted as an attempt; the message names the fix. |

`report.json` and the plugin's result also carry the prover's own answer, `prover.verdict`. Besides
PROVEN, BOUNDED, COUNTEREXAMPLE and UNKNOWN it can be UNSUPPORTED (the function uses something the prover
doesn't model, such as floating-point values in its prototype) or LOOP (the code loops and the loop bound
was set to 0). In both cases the function goes on to random testing and ends as TESTED or UNKNOWN.

### How BOUNDED works

Both versions are unrolled until some instruction would run more than K + 1
times; paths that would go further are cut. The paths of a function split its
inputs into disjoint sets, so asking the solver for a difference among the
uncut paths is asking about exactly the inputs on which both versions stay
within the bound. For a strlen-like loop with K = 8, that means every string of
up to 8 characters. If unrolling makes too many paths (vectorized loops do), K
is halved and the check retried, and the verdict reports the K that was used.
A loop with a fixed trip count that always ends within the bound has no cut
paths, and gets a full PROVEN.

BOUNDED functions are also fuzzed. A difference on inputs past the bound is a
real counterexample and goes back to Claude for repair. A difference on inputs
that stayed within the bound contradicts the proof, so it is a PROVER_BUG.

### Recursive functions

A function that calls itself is proven in one of two ways.

**Both versions call themselves.** Each recursive call is treated as a call of the
original, the way a proof by induction assumes the claim for smaller cases: the
two versions must pass the same arguments at that point, and then get the same
result. This covers any recursion depth, so the verdict can be a full PROVEN. It
is only valid if the original's behaviour depends on nothing but its declared
arguments and ordinary memory, so DrDoom checks that for each proof (not on where
its stack is, on leftover stack bytes or on other registers; callee-saved
registers restored, and on x86-64 the direction flag clear; nothing written into
the caller's frame). A function with a floating-point parameter or result, or with
an argument wider than 8 bytes, isn't proven this way. If a check fails,
or the function passes a pointer to one of its locals to itself, there is no
proof and the function is tested instead. The checks are saved as
`<name>.recursion.smt2`.

**Only one version calls itself** (one turned tail recursion into a loop). The
recursive calls are executed like any other code, up to the loop bound, so the
verdict is at best BOUNDED unless the recursion always ends within the bound.

Neither way says anything about stack depth: a proven version may use more stack
per call than the original and overflow earlier. As with loops, BOUNDED says
nothing about inputs past the bound, including inputs on which one version never
finishes. Random testing of a recursive function gives each run few steps. A run in
which neither version returns and a recursive one uses them up counts as saying
nothing; if the other version returned, the recursive one gets a larger budget and is
reported as a difference if it still doesn't return.

## Supported targets

| Architecture | Binary format | Status |
|---|---|---|
| x86-64 | ELF | In development |
| AArch64 | Mach-O (ELF too) | In development |
| x86-64 | Mach-O | Loaded, not tested |

For a universal (fat) Mach-O, DrDoom reads only the first slice.

There are no confidence ratings here because nothing has been benchmarked yet.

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
  │      │ PROVEN + .smt2│  │   one input,   │
  │      │   or TESTED   │  │  replayed on   │
  │      │               │  │ both when the  │
  │      │               │  │  emulator can  │
  │      └───────────────┘  └────────┬───────┘
  │                                  │
  │                                  ▼
  │                         ┌────────────────┐
  │                         │     Repair     │
  └─────────────────────────│ back to Claude │
     at most 3 rounds       └────────────────┘
```

### How it works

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
[What "equivalent" means](#what-equivalent-means)). If no such input exists, the
function is PROVEN and the query is saved as a certificate.

**Test.** If the solver can't decide in time, DrDoom falls back to differential
testing: it runs the original and recompiled functions in the
[Unicorn](https://www.unicorn-engine.org/) emulator on fuzzed inputs and compares
their observables. If they always agree and at least 50 runs ran to completion,
the function is TESTED; with fewer, or when a floating-point value was left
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

## Certificates

Each proof is exported as a standard SMT-LIB certificate (`.smt2`). You don't have
to trust DrDoom's own solver run: re-check any certificate with the
[z3](https://github.com/Z3Prover/z3) command-line program or another SMT-LIB solver
(so far certificates have been re-checked with z3 and with cvc5's Python API). A
re-check confirms the solver's answer to the query; that the query encodes "these two
behave the same" still rests on DrDoom's lifting and symbolic execution.

[`spike/recheck/recheck.py`](spike/recheck/README.md) re-checks a whole certificate set
without DrDoom's code (it needs Python's standard library and z3, and uses cvc5 too if it
is installed): it runs every query and block, checks each file's shape and that the files
belong together, and for a DrDoom output folder checks that `report.json` agrees with the
certificates. The certificate's header holds the sha256 of the original function's bytes
(and of each of its cold parts), of the recompiled bytes and of the recovered C, so
`recheck.py --code-a`, `--code-b` and `--source` can tie it to the code it is about. In the
certificate each assumption is a named assertion (`assume_A3_RDI` and so on), and the one
unnamed assertion is the question. Where the proof places the C's own sections symbolically
(A16), `recheck.py` rebuilds that assumption from the header's `; A16` lines, and recomputes
those lines from DrDoom's build files: from certificate format 3 DrDoom copies them next to
the certificate as `<stem>.o` and `<stem>.own.elf` (before that, give them with `--object`).

A pass shows that the solvers give the answers the files claim. It doesn't show that the
files hold the question DrDoom asked about this code: a set someone edited to add an
assumption, to change the question or to rename its symbols still passes (recheck says so in
every run). From certificate format 3 the loop bound and the use of the recursion rule are
stated in the query as well as in header lines, so deleting those lines fails. The paths cut
at the bound are named by a defined symbol (`drdoom_cut_K<k>`). A BOUNDED claim about the
original also names the guard it rests on (`drdoom_cutB_K<k_b>` and `drdoom_within_K<K'>`),
and its `<name>.feasible.smt2` must ask for exactly that pair. A call of the function to itself
has symbols of its own (`self<k>_ret`, ...). A recursive call whose results the query never
reads leaves no such symbol, and then only the header line marks the rule. In a format-2 set
both are comment lines alone: deleting them (and the recursion file) turns BOUNDED into PROVEN
or makes a recursive proof look like an ordinary one, and recheck says so for such sets. Other
header lines are still comments that nothing in the query backs: the `; never returns` lines
(A12, A18), the floating-point lines (A13), the A17 lines and the `; ASSUMES` lines. Deleting
them from every file of a set passes; in an output folder, `report.json` catches deleted
`; ASSUMES` lines as long as it is unedited.

Before solving, DrDoom rewrites bit-vector arithmetic into a canonical linear form,
so two adder trees that compute the same sum in a different order become the same
term. Without this step, solvers often time out on proofs that are easy once
normalised. Normalisation means `<name>.smt2` is a rewritten query, so more files
sit next to it, and the rewriting is checked rather than taken on trust:

| File | What it is | Expected answer |
|---|---|---|
| `<name>.smt2` | The normalised query: is there an input where the two versions differ? | `unsat` |
| `<name>.original.smt2` | The same query before normalisation. | `unsat` (may be slow; this is why normalisation exists) |
| `<name>.lemmas.smt2` | One small lemma per rewrite, each in its own `(push)`/`(pop)` block. | `unsat` for every block |
| `<name>.link.smt2` | An instance of each lemma, its variables bound to terms of the query, from which every assertion of `<name>.smt2` follows from those of `<name>.original.smt2` (see below). | Not a query: `recheck.py` checks it |
| `<name>.assumptions.smt2` | The certificate's assumptions alone, named as in `<name>.smt2`. | `sat`: the assumptions don't contradict each other, so the `unsat` doesn't come for free |
| `<name>.feasible.smt2` | The queries a bound rests on, one block each. Written when unrolling cut paths at the loop bound but no input reaches them (the verdict is then PROVEN, and the header says `; UNROLLED:`), and for a BOUNDED claim about the original whose recovered C was cut at its own bound (no input within the bound reaches a cut path of the recovered C). From format 3 it carries the certificate's sha256 lines, and each block asks for exactly the paths the query names: `drdoom_cut_K<k>`, or for the BOUNDED guard the pair `drdoom_cutB_K<k_b>`, `drdoom_within_K<K'>`. | `unsat` for every block |
| `<name>.recursion.smt2` | Only for a proof that treats recursive calls as calls of the original: the side conditions that makes necessary, and the stripping lemmas they rest on, one block each. It adds premises rather than standing in for the main query, so it is tied to the certificate by its header, code hashes and named assumptions. | `unsat` for every block |
| `<stem>.o`, `<stem>.own.elf` | From format 3, only for a proof that places the C's own sections symbolically (A16): the compiled C and the C linked with its sections moved, copied from DrDoom's build folder. The header's `; A16` lines hold their sha256, and `recheck.py` recomputes those lines from them. | Not queries: binary build files |
| `<name>.pairs.smt2` | Only when the whole query ran out of its work budget and was then proven one path pair at a time: the shared assumptions once, then one `(push)`/`(pop)` block per pair of paths (the parts of the query's final `or`, in order). A pair too hard to prove whole is proven one compared part at a time: one block per part, then one block asserting the pair and the negation of its parts' `or` (the parts cover the pair). | `unsat` for every block |

```bash
z3 clamp.smt2                         # unsat
z3 clamp.lemmas.smt2 | sort | uniq -c # "49 unsat", and nothing else
uv run python spike/recheck/recheck.py examples/   # every file of every example
```

[`examples/`](examples/) has real certificate sets to try this on.

Each lemma states one rewrite as an identity: an operator applied to its operands'
normal forms equals the normal form of the result. The values the rewrite treats as
opaque (memory loads, inputs, products of two unknowns) are replaced by fresh
variables, constrained only by the bit-range facts the rewrite relied on. Those
facts get their own lemmas. Abstracting values only makes a lemma stronger, so a
lemma that checks `unsat` holds whatever DrDoom got wrong.

Rewrites that change the width (`concat`, `zero_extend`, `extract`, shifts by a
constant) are split into smaller lemmas, because solvers are slow to relate long sums
at two different widths. A rule lemma states what the operator does, on fresh
variables only. Link lemmas relate each operand's normal form to the same sum
written at the result's width, and a last lemma is a linear identity at that one
width. Together they give the rewrite's identity.

If every lemma holds, induction over the formula shows that each term equals its
normal form. So the normalised query is `unsat` only if the original query is.
The induction is spelled out in `lemmas()` in `src/drdoom/equiv.py`. For each
certificate, `recheck.py` checks the step itself, without a solver: it rebuilds each
lemma instance in `<name>.link.smt2` from the lemma's own block in `<name>.lemmas.smt2`
and derives by congruence closure that every assertion of `<name>.smt2` follows from
those of `<name>.original.smt2` (the value widths are not checked, as said above).

## What "equivalent" means

Two versions of a function are equivalent when, for every input, these observables
match:

- the return value: the whole return register. If the two differ only in bits the declared
  return type leaves unused, the proof is repeated at that width and the verdict is labelled,
  e.g. PROVEN (assumes return type int). The second result register (RDX, x1) is compared when
  the C declares a 9-16 byte result, or when Ghidra's prototype of the original does (then a
  narrower C type is at best labelled). A type of 8 bytes or less is sent back for repair when
  callers in the binary read the second register after the call. With neither, a result that
  is wider than the C declares goes unseen in the second register;
- the sequence of calls: each call's target and arguments, and the memory visible
  to the callee at the time of the call (including the function's own stack frame,
  once a callee may reach it). Arguments are compared whole: every argument
  register (only the declared ones when the callee's own recovered C was proven,
  not just BOUNDED, and calls nothing itself: then its proof bounds what it reads) and every stack argument, at 8 bytes, including the
  undeclared ones the original stores (see the trusted base). If the two
  differ only where the callee's prototype says it doesn't look, the proof is
  repeated with the declared arguments and labelled, e.g. PROVEN (assumes argument
  types of g). A callee with no known prototype (a call through a function pointer,
  say) has every argument register compared, except junk the calling convention
  says it can't use (see the trusted base) and, with a label, a register the
  original never writes past the function's own declared parameters, or the second
  result register after a callee declared to return at most 8 bytes (or a struct
  through memory). The vector registers that carry floating-point arguments (XMM0-7 on x86-64,
  v0-v7 on arm64) are compared where the callee's prototype declares a float or double (its low 4
  or 8 bytes), and at a callee with no known prototype wherever the original writes them. Elsewhere
  each callee is taken to read no floating-point argument its prototype doesn't declare; where the
  two versions can leave different values in those registers, the proof is labelled, e.g. PROVEN
  (assumes the callee g reads no vector register (XMM0, ...) as a floating-point argument unless its
  signature declares a float or double there ...). On x86-64 a call to a
  variadic function (like `printf`) also passes, in AL, how many vector registers it uses. AL is compared
  wherever the callee may be variadic: its prototype says so, or it has no known prototype (a call through
  a function pointer, say) and the original sets AL to such a count (a constant from 0 to 8, which is what
  compilers emit for a variadic call). With no prototype and any other value there, the original treats
  the callee as not variadic, and AL is not compared. AL that the original leaves as it was at entry is
  left out with a label, since it is junk only if the function itself isn't variadic, as its recovered C
  says; so is a count the original sets before a callee whose prototype says it isn't variadic. On arm64 every callee is also given x8 (where a function
  returning a struct takes the address to fill), whatever its prototype or proof
  says: compared for a callee declared to return a struct, otherwise left out with
  a label (a frame address in it counts as one in any argument register; x8 still
  holding what an earlier call left there is treated like the junk above; x8 still
  holding its entry value is left out with its own label, since it is junk only if
  the function really returns no struct, as its recovered C says). A function returning a struct through memory
  (x86-64 RDI, arm64 x8) can be compared by that memory and, on x86-64, by RAX, which
  must hand the address back; on arm64 x0 is undefined and is left out with a
  label. The pipeline does not yet ask for such proofs: a function that returns a
  struct through a hidden pointer, or calls one, is tested only;
- float and double values: a floating-point return value, and each float or double
  argument passed at a call, in the low 4 or 8 bytes of its vector register (XMM or
  v), bit for bit. NaN payloads count: two versions that give different NaN bits
  for some input (`a*b` against `b*a` with two NaN operands, say) are not proven
  equal. A vector register no prototype declares a float in is compared at a call
  whose callee has no known prototype (when the original writes it or it holds a
  floating-point parameter) and otherwise left out with a label; so are the vector
  result registers of a function declared `void`. As with integer widths, the
  whole vector register is compared first; a proof that needs the declared float
  or double width (a callee declared to take a float, a function declared to
  return one) is labelled, e.g. PROVEN (assumes argument types of g). At an x86-64
  variadic call each XMM i with AL > i is compared whole (a `va_arg` of a vector
  type reads all 16 bytes). A call to a `<fenv.h>` function (`fetestexcept`,
  `fesetround`, ...) is not supported, nor is code that writes the floating-point
  status (arm64 `msr fpsr`, any x87 instruction such as `fnclex`). A
  `_Complex float` or `_Complex double` is compared as its two parts. Floating-point
  SIMD (vector) code, `long double`, x87 code, half precision, `__float128` and code
  that changes the rounding mode are not supported;
- what a callee returns is the same in both versions only in the bits its ABI makes
  it define (the declared width; Apple arm64: 32 bits for char and short). The bits
  above are unknown and may differ between the versions. If a proof needs them to
  be zero, as the prototype says, it is labelled, e.g. PROVEN (assumes result types
  of g);
- callee-saved registers and the stack pointer on return (on arm64 also the low
  8 bytes of v8-v15, d8-d15, which the calling convention makes callee-saved);
- on x86-64, the direction flag at every call, return and tail call (the ABI requires it clear
  there, so a version that leaves it set differs, even at a call that never returns, such as `exit`);
- the return target;
- all memory outside the function's own stack frame.

A path can also end in a call that never returns (`abort`, `exit`, the program's own `die`). Then both
versions must make that call, on the same inputs, with the same arguments and the same memory visible to
it; there is no return value to compare. A GCC `.cold` part of the function is executed as part of it.

Crashes count too. An x86 divide error, or a store into the binary's read-only
data or code, stops the program on real hardware. If one version crashes and the
other doesn't, that is a difference. If both crash, only what escaped before the
crash is compared: the calls made and what each callee saw (at a divide error, at
the same point, memory too). DrDoom assumes nothing reads a crashed program's
memory afterwards, e.g. no crash handler that inspects it.

Anything else (scratch registers, the contents of the function's own frame,
instruction order, register allocation) is allowed to differ.

## Trusted base and assumptions

A proof is only as good as what it rests on. DrDoom assumes:

- Ghidra's SLEIGH instruction semantics are correct for the instructions involved.
- The binary runs at its link address (no ASLR slide), loaded the way its headers
  describe by the system's own loader: dyld on macOS 11 or later, or glibc's or musl's
  ld.so on Linux. The page size isn't in the file, so DrDoom treats as read-only only
  what is read-only at the largest page size the binary's layout allows (up to 64 KiB
  on aarch64 Linux). Recovered C that uses an address from the original as a plain
  number would be right only at that address, so DrDoom sends such C back before
  proving it and asks for the symbol instead (unless the original function uses the
  same absolute address itself). That covers an address the C computes (`0x2000 +
  0x800 * 4`, or an address of its own object plus a constant): every constant the
  recompiled code computes that falls in the image counts, except what is computed
  from the original's symbols (DrDoom links the recompiled code a second time with
  those moved, and sees what moves). Where the image can move, the words of the C's
  own read-only data (its constant tables) are checked the same way. The other way
  round, C that names a symbol where the original uses the same value as a plain
  number (also one it compares with in pieces, or holds in a table) is sent back too,
  unless the image can't move (an x86-64 non-PIE executable).
- The recompiled C's own objects (its code, constants, string literals, jump tables,
  static variables) may sit anywhere a linker can put them, and the proof covers every
  such place, not just the one DrDoom links them at (assumption A16): each output
  section of the C's link gets an unknown distance from DrDoom's address for it, aligned
  as the least aligned input section of its kind requires (a page at most), in user
  address space (from 0x1000, below 2**47 on x86-64 and 2**48 on arm64), wherever every
  relocation the linker applied to the C's object still fits (on x86-64 an R_X86_64_32
  field below 4 GiB, an R_X86_64_32S field below 2 GiB, a rip-relative one within 2 GiB
  of its instruction, a 64-bit one anywhere; on arm64 an adrp within 4 GiB of its
  instruction, an adr, literal load or conditional branch within 1 MiB; a b or bl limits
  nothing, since a linker gives one that doesn't reach a thunk), and clear of the
  original's segments, of the stack and of the C's other sections. That is a claim about
  DrDoom's build of the C, which keeps every object whose address the code can observe
  (a string literal it compares, say) out of the sections a linker merges with equal
  bytes of other objects: C whose result depends on whether two equal string literals
  share storage (unspecified in C) is proven for that build. DrDoom learns which values
  are addresses of the C's own objects by linking the C a third time with each section
  moved by its own distance (and keeping that link's relocations). C that matches the
  original only at DrDoom's layout (say, its own buffer's address plus a number chosen
  at run time, which lands on a global of the original there) is sent back. The
  original's symbols that the C names stay where the original has them. A direct call or
  jump from the function to other code of the C's own (a static helper clang kept out of
  line) is refused: the prover follows only the function itself.
- The stack pointer is ABI-aligned on entry, and that is all that is assumed of where
  it is: the 64 KiB below it (the function's frame, as DrDoom takes it) and the 64 KiB
  above it (the caller's frame and stack arguments) don't wrap around either end of
  the address space and overlap no segment of the original binary or of the
  recompiled code. Any other address is allowed (arm64 macOS stacks near 0x16f...,
  Linux ones near 0xffff..., a thread stack on the heap).
  Alignment matters for crashes too: SSE instructions such as `movaps` fault on an address that
  isn't 16-byte aligned, and the prover models no such fault (see the memory assumption below).
  Compiled code relies on the aligned stack pointer to keep such stack accesses aligned, so the
  proof is right that they never fault only because of this assumption. Entered with a misaligned stack, a version that uses `movaps`
  on its frame could crash on real hardware where the proof says nothing goes wrong.
- Pointer arguments do not point into the callee's own stack frame, or (on x86-64)
  at the return address its call pushed. The same holds for every address the
  function did not compute from its own stack pointer: pointers loaded from memory
  or returned by callees, plus any offset from them. No byte of the original's
  accesses through such an address lands there. (No real caller can hand a
  function a pointer into a stack frame that does not exist yet.) An argument
  register counts as a pointer argument here only if the original reads it: tests
  it, computes with it, stores it, accesses memory through it, returns it, or passes
  it on to a callee whose prototype declares that argument. The other argument
  registers hold the caller's junk, often a pointer into a dead callee's frame just
  below the stack pointer, so nothing is assumed about them: a recovered C that
  declares a parameter the original doesn't have, and checks where it points, gets
  a counterexample. Which registers the original reads is worked out from the
  original alone, before the recovered C is looked at. Only the
  original's accesses count: the recovered C's accesses add no assumption, so it
  can't rule out the inputs where it misbehaves. The one exception is below.
- Callees are unknown functions of what they can observe: their results depend only
  on their arguments and the memory visible to them. A plain PROVEN takes nothing
  from a callee's prototype beyond where its arguments and result sit and how wide
  its result is at most: not how many argument registers or stack arguments it reads
  (unless the callee's own recovered C was proven, not just BOUNDED, and makes no
  call: a recovered callee that calls something passes every argument register it
  leaves untouched on to that callee, as the original does), not their widths, and
  not that the unused bits of its result are zero. Prototypes of callees whose
  recovered C was not proven are not used for comparison at all (Ghidra's prototype
  is: its float and double values are compared in their vector registers; a
  floating-point value only the recovered prototype has, or one of another type,
  makes the call unsupported).
- Out-parameters and local buffers (`int v; get(&v);`): a callee may reach the
  caller's stack frame when a pointer into it is in an argument register (on arm64
  also x8, where a function returning a struct takes the address to fill; and GCC's
  static-chain register, R10 or x18, through which a nested function reaches its
  parent's frame), in a declared stack argument, or stored anywhere in the live frame
  (an undeclared or variadic stack argument, a field of a struct it gets), or when an
  earlier callee could reach it. It reaches the frame no other way. DrDoom then lets the callee read and write the caller's whole live
  frame, from the callee's stack pointer up, saved-register slots included. It
  compares every byte the callee can see there, and the callee changes the frame the
  same way in both versions. It assumes the callee doesn't write the caller's return
  address or anything above the caller's entry stack pointer. The address such a callee
  returns may point into the frame, but not below the callee's own stack pointer (into
  its own frame, gone once it returns), nor strictly inside a slot where the caller
  saved a register it restores on return, unless the callee was given that slot's
  address. A slot's first byte is allowed: it is the one-past-the-end pointer of the
  object below it, which C allows and `mempcpy`-like callees return. The object the
  original reads or writes at exactly the returned address is assumed not to overlap
  such a slot (the original doesn't overflow right at a returned pointer); the
  recovered C's accesses add no such assumption. Nothing is assumed about pointers it
  leaves in memory, or about the caller's accesses past what it returns: a buffer
  overflow past a returned pointer is compared like any other store.
  If the two versions put the passed pointers, the frame's size or the saved
  registers at different places, the prover gives up and the function falls back to
  differential testing (TESTED at best). Other differences in frame bytes the callee
  can see (a dead spill, say) are still reported as counterexamples.

- A callee may overwrite the stack slots of the arguments its prototype declares.
  The caller doesn't read its other outgoing stack-argument slots back after a call
  (compiled code never does).
- The original follows the C calling convention at its calls (results come back only
  in the result registers; Swift and LLVM's fastcc can return values in further
  registers, which DrDoom would take for junk), and when it passes a callee a
  caller-saved register that an earlier call left untouched, either the callee doesn't
  read it, or the calls in between are direct calls that left the register unchanged,
  so it still holds its value from before them. (Compilers that allocate registers
  across functions, such as GCC with `-fipa-ra`, its default at `-O2`, keep live values
  in caller-saved registers across direct calls they know don't touch them. No
  compiler does that across a call through a function pointer.) At a call whose callee
  has no known prototype, such registers are not compared; if their values from before
  those calls can differ between the two versions, the proof is labelled. The same
  goes for the second result register when both versions pass on what the same earlier
  call left there, for registers past a function-pointer type's count, for tail calls,
  and on arm64 for x8 (where a function returning a struct takes the address to
  fill). At a call to a variadic callee whose prototype is known, the argument registers
  past its named parameters are left out the same way, with a label wherever the two
  versions can pass different values there: the callee is assumed to read no more
  variadic arguments than the original passes (one whose format string asks for more
  would read that junk). Likewise a callee's result register is taken to hold its result
  after the call; a callee that returns nothing may have left the value from before the
  call there instead, so if the proof uses that result and the two versions held
  different values in the register before the call, the proof is labelled.
  On x86-64 the original also sets AL before every call to a variadic or unprototyped function, to the
  number of vector registers the call uses (a constant from 0 to 8), unless it is itself variadic and
  passes its own AL on; so a callee with no known prototype that it calls with anything else in AL
  doesn't read AL.
  The calling convention lets every callee overwrite the "caller-saved" registers, so code
  normally treats what is left in them after a call as junk. GCC's `-fipa-ra` goes further:
  when it can see that a direct callee doesn't touch some of those
  registers, the caller keeps live values there across the call. DrDoom handles this by not
  trusting such a register to be junk: when the original passes one on, untouched, to a later
  callee and the two versions could hold different values there, the proof is labelled
  "assumes a register the original left untouched across earlier calls holds nothing the next
  callee reads ..." (`clobber` in `drdoom/equiv.py`).
  A jump the original makes out of the function is taken for a tail call, so its
  target must be a function: one named as a part of a function (GCC's `f.cold`), or
  code inside another function, is refused. Of code in the binary DrDoom also checks
  that what it does doesn't depend on what the jump left in registers no call passes
  (x86-64 RAX, R10, R11, the AVX-512 mask registers; arm64 x9-x18, the SVE predicates;
  vector registers no call passes; argument registers past a prototype for code with no
  symbol), in the flags or below the stack pointer. The check runs the target's code
  twice, symbolically, with the prover's own machine model, from two starting states
  that agree on everything compared at a tail call and differ in everything else, and
  asks whether the two runs can end differently (`drdoom/borrow_ni.py`). Where the
  declared result has no part in RAX (void, floating point), a target that may return
  the jumper's RAX exactly as it was left is proven with all of RAX compared at the
  tail call. A target with no symbol (which in a stripped binary may be GCC's cold part)
  must pass the check, or the tail call is refused; the check gives up on targets whose
  loops it can't follow to the end within four iterations, or that take more than 20000
  steps, so tail calls to big unnamed code are refused. A real function entry (a function
  symbol at exactly that address) is checked with a small budget only: if the check shows
  a dependence the tail call is refused, except a dependence only on an argument register
  past those its prototype declares or on the bits above a declared argument (compiled C
  passes such a register on whole to a callee of its own); in that case, and if the check
  can't tell, the function is assumed to behave like a C function, as every called
  function already is (assumption A17). Such a proof is labelled, and its certificate lists each
  target with a hash of its bytes.
  Every jump to a constant address in the binary is checked this way, whatever the
  target's name. A target is also refused if it uses or changes a callee-saved
  register other than to save and restore it, writes its caller's frame outside the
  stack arguments, returns with the stack pointer moved, or writes system state.
- Where no prototype says how many stack arguments a call has (no prototype, a
  function-pointer type, a variadic callee's extra arguments, or a prototype from
  Ghidra or from recovered C that was not proven, which may miss a parameter), the
  callee reads
  only stack-argument bytes the original stored at fixed places right above the
  stack pointer, in one run of 8-byte slots below the function's entry stack pointer
  (at most three empty slots in a row, the padding for a 32-byte alignment). Those
  bytes are compared; a call with a run longer than 128 slots is not proven. If the
  original leaves its last argument register unset, they are left out with a label
  instead: the callee is assumed to read no stack argument, which is wrong if an
  argument went on the stack anyway (a struct passed in memory, an `__int128` or
  `long double`, a floating-point argument past the vector registers, an Apple arm64
  variadic argument).
- Memory is always there: a load through any pointer returns a value, and a store through
  any pointer succeeds. Nothing faults except the two crashes described under
  [What "equivalent" means](#what-equivalent-means): an x86 divide error and a store into
  read-only data or code. So if one version reads through a bad pointer (NULL, say)
  where the other doesn't, the two can still be PROVEN equal, although on real hardware
  the first one crashes there. Differential testing doesn't catch it either, because the
  emulator maps memory wherever the function looks. Labelling such proofs "assumes valid
  pointers", or turning them into counterexamples, is planned (`spike/rd-memfault/DESIGN.md`).
- On x86-64, the direction flag is clear at entry (the ABI requires it).
- A call that never returns does not: code in the binary from which no return can be reached never
  returns (DrDoom reads its instructions to decide). Each use is written in the certificate header (A12).
- An imported library function on the list in `src/drdoom/noreturn.py` (`abort`, `exit`,
  `__assert_fail`, `__stack_chk_fail`, ...) is that library function, and never returns. Its code is in
  another binary, so only its name is checked. The certificate header names each such function a proof
  relies on, one line each, also where the path ends at the program's own code that calls it (A18). The
  verdict gets no label for this: such a proof is still PROVEN.
- Floating point runs in its default mode, in the function and in every callee:
  round to nearest, ties to even, no flush-to-zero or denormals-are-zero, exceptions
  masked (x86-64 MXCSR = 0x1F80; arm64 FPCR = 0). Code that writes the control
  register or reads the exception flags is not proven; a callee that changes the
  rounding mode (`fesetround`) breaks this assumption unseen. The exception flags (and
  arm64's saturation flag QC, which saturating integer vector instructions set) are not
  compared: where the two versions ran different floating-point operations
  before a call or the return, the proof is labelled (assumes callees, and this
  function's callers, don't read the floating-point exception flags). NaN results
  follow each chip's rules as measured on an Apple M1
  and under Rosetta 2 (x86-64: the first NaN operand, quieted; arm64: the first
  signalling NaN, then the first quiet one).
- Floating-point values cross calls as the C calling convention says: in the low 4
  or 8 bytes of the vector argument and result registers, the rest of each register
  junk the receiver doesn't read; a callee reads a vector register as an argument
  only where its prototype declares a float or double (or, for an x86-64 variadic
  callee, the whole of XMM i when AL > i, compared; past that, only with the label for variadic
  callees reading no more variadic arguments than the original passes); callers read a function's vector result registers only
  as its return type says (a return type with no float part, `void` or `long` say, is only the recovered
  C's word, so where the two versions can leave different values there the proof is labelled: assumes
  callers read no floating-point value from this function's vector result registers); after a call, every caller-saved vector register holds
  junk except the callee's declared float result (with no known prototype, the low 8
  bytes of each vector result register), and on arm64 d8-d15 are preserved.
- Recursion: in a function that calls itself, no callee overwrites the function's own
  return address. Where both versions call themselves, the assumptions
  above also hold at every recursive call, not only the first. In particular, no
  pointer the function did not compute from its stack pointer points into the frame
  of any of the nested calls, and no argument's value happens to lie in a nested
  call's stack window. Where DrDoom ignores something without a label because both
  versions hold the same value there (undeclared stack arguments or x8 that a callee
  is taken not to read; a callee leaving its result in the result register), it also
  assumes it inside recursive calls, where the two could differ. Neither version runs
  out of stack. In mutual recursion (f calls g calls f), g is an ordinary callee:
  its results are assumed, not checked, to depend only on what it can observe.
- No other thread, signal handler or device changes memory while the function runs.
- The processor implements every instruction the original uses. The prover takes each
  instruction as Ghidra describes it and doesn't ask whether the processor the binary runs on
  has it; an original that uses one its processor lacks stops there with an illegal-instruction
  fault, while the proof says it runs on.
- On arm64, in particular, the code runs on a core with pointer authentication (ARMv8.3 or
  later) when the original signs and checks its return address: the prover models signing
  and checking as they work there (see the pointer authentication item below). On a core
  without it, `paciasp` and `autiasp` do nothing, but `retaa` and `retab` are undefined
  instructions, so an original that returns with one of them crashes there, while the proof
  says it returns (`pacibsp; ...; retab` is PROVEN equal to the same code ending in `ret`).
  Both are part of A1 in `drdoom/equiv.py`.

Where DrDoom can see that code would break one of these assumptions, it doesn't try a proof: the
function is "not supported" and falls back to differential testing (TESTED at best). Besides the
cases named above (a floating-point value the prover doesn't model, such as a vector type or
`long double`, a struct returned through a
hidden pointer, a frame the two versions lay out differently), that covers:

- a function that calls itself other than by a direct call, through a pointer the prover knows
  (a constant function pointer, or one read from a constant table of them, as an interpreter's
  dispatch does): the recursion rule covers direct self-calls only. A call through a pointer it
  doesn't know (passed in, or loaded from writable memory) is assumed not to reach the function
  itself, and is compared as an ordinary call, as in mutual recursion;
- a call to a function that can return twice (`setjmp`, `sigsetjmp`, `vfork`, `getcontext`):
  its second return, after a `longjmp`, is a path the prover doesn't model;
- a call or jump to a part of a function rather than a function: GCC's `f.cold` parts (code
  it moved out of the function because it rarely runs), found by that name, or an address
  inside a known function past its entry. Such code may read registers, flags and stack its
  parent left, which the prover doesn't compare;
- a call to code that breaks the C calling convention in its first straight-line
  instructions: it changes a callee-saved register without saving it first, writes the
  caller's stack frame, or reads it although it takes no stack arguments (LLVM's machine
  outliner makes such fragments, named `OUTLINED_FUNCTION_N`);
- reading a system register the prover doesn't model (a counter such as arm64's
  `cntvct_el0`, an id such as `midr_el1`, all the arm64 flags at once through `mrs nzcv`):
  one value shared by both versions would hide a difference. Writing any system register
  is refused too: arm64's `msr`, and on x86-64 anything outside the general, vector and
  stack registers and the arithmetic and direction flags (segment registers, `cli`, `popfq`,
  `xsetbv`, control and debug registers). On Apple arm64, reading or writing x18 is refused as
  well: it is the platform register, which the kernel zeroes at system calls and preemption (on
  Linux it is an ordinary temporary, which every call may change);
- instructions Ghidra lifts to no effect that are not no-ops: x86-64 `hlt`, `wbinvd`,
  `invd`, `fwait`, `lar` (it reads the descriptor tables), NOPs with a register operand
  (newer cores run some of them as other instructions, such as `rdsspd`), arm64 memory
  tagging (`stg`, `ldg` and the rest of MTE) and pointer
  authentication of anything but the return address (`pacia`, `autda`, `xpaci`, `braa`,
  `ldraa`). The return address's own signing (`paciasp`, `pacibsp`, `paciaz`, `pacibz`) is
  modelled as an opaque signed value, and its authentication (`autiasp`, `autibsp`, `autiaz`,
  `autibz`, and the one in `retaa` and `retab`) must find exactly the value signed with the same
  key and stack pointer. Otherwise the function is refused ("pointer authentication the prover
  cannot match"): on hardware with pointer authentication a check that fails traps, and on a
  core without it `retaa` and `retab` are undefined instructions. A function is refused the
  same way when a signed value is used before it is authenticated (computed with, compared,
  stored outside the frame, passed or returned, or left in x30 at a jump out of the function, conditional
  or through a register), and when `xpaclri` strips a value that is neither a signed return address nor
  one known to be canonical (on hardware with pointer authentication it clears that value's top bits).
  The signing and checking clang and GCC emit in
  prologues and epilogues pair up and still prove. A callee that can see the frame sees the
  saved return address as the unsigned one, as the recovered version saves it, and leaves the
  slot signed. A matched `retaa` or `retab` is taken for a return: DrDoom assumes the processor
  implements every instruction the original uses, so the original was built for, and runs on, a
  core with pointer authentication;
- arm64 instructions that Ghidra's instruction semantics get wrong: the atomic instructions
  added in ARMv8.1 (`ldadd`, `swp`, `cas` and the rest of that family) and `rmif`;
- arm64 saturating multiplies that Ghidra lifts without the saturation (`sqdmull`, `sqdmlal`,
  `sqdmlsl`, and `sqdmulh` and `sqrdmulh` by element).

For some of these, random testing can't stand in for the proof either, and the verdict is
UNKNOWN instead of TESTED. A run that reaches a call or jump target refused here (a function
that returns twice, a part of a function, code that breaks the calling convention, a jump
target that uses what its jumper left) is not counted, because random testing models that
code as an ordinary callee and doesn't run it. And system registers, privileged instructions
and instructions that machines run differently (pointer authentication, memory tagging,
`rdsspd`) rule out TESTED (see [How it works](#how-it-works)).

Certificates refer to "the assumptions in drdoom/equiv.py": that file's docstring lists
them, numbered A1-A18, in the prover's own terms (A17 and A18 are listed only when a proof
uses them). Those that apply to an architecture are the ones a proof for it rests on: arm64
proofs leave out A5 and the x86-64 parts of the others, and x86-64 proofs the arm64 parts. The
certificate file names only some of them. It asserts some as named assertions: `assume_A2_*`,
`assume_A3_*`, `assume_A5_DF`, `assume_A16_*`, the read-only data (`assume_rodata_*`) and, from
format 3, the loop bound (`assume_cut_K*`, and a guard's `assume_cutB_K*` and `assume_within_K*`).
Its header names the uses of A12, A17 and A18 (one line per callee or target), A13 (floating
point), A15 (recursion), A16 (placement) and each labelled relaxation (`; ASSUMES` lines). The
others (A1, A4, A6-A11, A14) apply to every proof for its architecture and are not named in
the file.

The proof is about the recovered C **as compiled by clang with the recorded
flags**. A different compiler, different flags, or undefined behavior that another
compiler exploits differently is outside what the proof covers.

Names, comments, notes and types shown next to a verdict are not part of the proof:
a function proven equal can still be badly named.

> **Known gaps (December 2026).** An internal audit and five independent reviews found
> more than 30 ways the prover could say PROVEN when the two versions differ. Each one
> has a regression test and is now fixed or ends as "not supported" (tested only).
> These are still open:
>
> - Crashes on bad pointers are not modelled (see the memory assumption above).
> - A store that writes back the value already there (`*p = *p`), into memory that is
>   read-only only on some systems, can be PROVEN equal to no store.
> - On x86-64, Ghidra's instruction semantics never update the AF flag (the "auxiliary
>   carry" flag, a carry out of the low 4 bits, which C code never asks for), so code
>   that reads it with `lahf` sees a stale value, and two functions that differ only in
>   the AF they read can be PROVEN equal (`tests/test_liftfuzz_findings.py` keeps this
>   as an expected failure).
> - A result of 9-16 bytes comes back in two registers; when the recovered C declares 8
>   bytes or less, Ghidra's prototype doesn't say the result is wider, and no caller in the
>   binary reads the second register, a difference in the second register goes unseen (see
>   [What "equivalent" means](#what-equivalent-means)).
> - Ghidra and the processor can read the same bytes as different instructions. Every proof
>   checks Ghidra's decoding against LLVM's disassembler and refuses code the two read
>   differently, plus prefix patterns where both print the same thing but Ghidra and the
>   processor differ (a doubled operand-size prefix, the 0x67 address-size prefix, prefixes in
>   front of a VEX or EVEX instruction); such a function ends UNKNOWN. An encoding that both
>   Ghidra and LLVM accept as an ordinary instruction but the processor rejects is still lifted
>   as one, so code like that can be PROVEN equal to C that behaves differently.
> - The recursion rule (see [Recursive functions](#recursive-functions)) applies only to
>   direct calls of the function's own entry. A call of its own entry through a pointer the
>   prover can work out (a constant, or one read from a constant table) is refused, but one
>   through a pointer passed in or loaded from writable memory is compared as if the call
>   went to another function, which gets the same result for the same arguments, a rule
>   that is not sound for a call of the function itself: such a function can be PROVEN
>   equal to one that differs at depth (through its stack addresses, say).
> - On Apple arm64, a call to a variadic function passes its variadic arguments on the stack.
>   Where neither the recovered C nor Ghidra's prototype says the callee is variadic (a call
>   through a function pointer, say) and the original leaves its last argument register unset,
>   those arguments are left out with the "stack" label, which names this case; calls known to
>   be variadic are not proven.
> - A number in the recovered C can equal the address of something in the original. DrDoom
>   tells the two apart by linking the C again with the original's symbols moved, and
>   places the C's own sections symbolically (A16), which three cases still get past, all
>   needing deliberately crafted C. Where the image can move (a shared library, a dylib or
>   a PIE), two numbers, neither of them an address, added at run time to make one
>   (`(A + 2**32) + t[(x*x+x)&1]` with `t[0] = -2**32`) are not seen: closing that needs the
>   original image at an unknown base too (`tests/test_x86_literals.py` keeps it as an
>   expected failure). Each output section of the C's link gets one unknown distance, not
>   each input section: the linker merges the C's constants and string literals into one
>   section, so the proof takes the distance between a string literal and a constant
>   table as fixed, though a real link may place them apart. C whose result depends on
>   where one of its objects lies relative to another of its objects in the same output
>   section (a difference, or a comparison, of their addresses) can be PROVEN. Each
>   distance is aligned only as much as the least aligned input section of its kind (a
>   page at most), so the low bits of one object's own address are not taken from its
>   neighbours. And the C's tables are checked for numbers only in aligned 4- and 8-byte
>   words.
> - A16 covers user address space only up to 2**47 (x86-64) and 2**48 (arm64): a system
>   with 5-level paging or 52-bit virtual addresses can place the C above that. And it
>   takes the C's function to stay apart from all other code: a link with `--icf=all` (not
>   lld's default, and not DrDoom's) may fold it into identical code elsewhere, so that its
>   address equals another function's.
>
> Details: `spike/SOUNDNESS-AUDIT.md`, `spike/SEMANTICS-VALIDATION.md`, `spike/review/`
> and the status table in `spike/launch/READINESS.md`.

## Security

DrDoom reads untrusted binaries and compiles C written by a language model, so:

- **Where the binary is read.** LIEF, Ghidra (in its JVM), pypcode, Z3 and Unicorn all
  run inside the DrDoom process. No code from the binary is ever run natively: it is
  only lifted and emulated. Treat DrDoom like any other parser of untrusted files and
  run it on binaries you would open in Ghidra.
- **Text from the binary reaches your agent.** Symbol names, strings and Ghidra's
  decompilation are passed to the model that writes the C. They are marked as data,
  but a hostile binary can still try to steer the agent. In Claude Code, keep the
  default permission prompts on for tools other than DrDoom's while it runs.
- **What the compiler may do.** The C that your agent writes is untrusted, so clang and lld
  run in an OS sandbox where they can see only the compiler, the system libraries it loads and
  one work folder, with no network, a clean environment (no API keys, no `HOME`) and no access
  to your home directory. On macOS this is `sandbox-exec` with a deny-by-default profile, and a
  file outside it looks like a missing file, so `__has_include` can't tell whether it exists.
  On Linux it is bubblewrap, or Landlock where user namespaces are unavailable (Landlock hides
  what files contain but not whether they exist). The test suite attacks every sandbox the machine
  has (`tests/test_sandbox.py`: reads outside the work folder however the `#include` or `#embed` is
  spelled, existence probes, `/dev/stdin`, a FIFO, devices and home-directory files all fail with
  the text checks switched off). On Linux it adds attacks from inside the sandbox (reading `/proc`,
  SSH keys, writing outside the work folder, the network, signalling DrDoom). Both Linux sandboxes
  passed it on Ubuntu 24.04 (`spike/rd16/LINUX-E2E.md`, `spike/linux-e2e2/REPORT.md`); on macOS the
  Linux-only tests skip themselves. The tools also run with no stdin,
  a time limit and file-size limits, in a process group that is killed when the tool exits or
  times out, and a watchdog kills a tool whose memory passes 4 GiB (macOS ignores memory
  limits set the usual way). In case a bug in clang or lld lets the C take over the compiler,
  DrDoom also treats what the tools leave behind as hostile: on macOS they can't create
  symbolic links, FIFOs, sockets or devices, every tool call writes into a new folder of its
  own, and DrDoom reads back only the one file it expects from there, refusing links and
  anything that isn't a regular file. As a second layer, DrDoom checks the C: only
  `<stdint.h>`, `<stddef.h>`, `<stdbool.h>` and `<stdarg.h>` may be included, inline assembly,
  `.incbin`, include probes, the directives that open a file or put text into the object
  (`#import`, `#include_next`, `#embed`, `#ident`, `#sccs`), pragmas (`#pragma`, `_Pragma`),
  attributes (keyword ones such as `__stdcall` too), token pasting in macros,
  stray carriage returns, Unicode spaces anywhere and other non-ASCII characters outside
  comments and string literals, the names whose value depends on where or when the C is built
  (`__FILE__`, `__FILE_NAME__`, `__BASE_FILE__`, `__DATE__`, `__TIME__`, `__TIMESTAMP__`,
  `__builtin_FILE`, `__builtin_FILE_NAME`, and `__PRETTY_FUNCTION__`, which spells an unnamed
  type with the file's full path, with Microsoft's `__FUNCSIG__` family; `__func__` stays
  allowed) and thread-local storage (`_Thread_local`, `thread_local`, `__thread`, `tls_model`;
  the prover can't tell a thread-local variable of the C's own from the original's) are
  refused, clang's list of the files it opened must name nothing
  but the C and those headers, the compiled object may hold only the sections plain C makes
  (no `section`, constructor, `retain`, ifunc, thread-local data or thread-local relocations), and lld ignores libraries named inside object
  files. These checks give
  the model useful feedback; the sandbox is the boundary. If no sandbox works, DrDoom refuses
  to compile (see [Sandbox](#sandbox)). Compiler messages about any file other than the C itself are dropped before they reach the
  agent, and `report.json` keeps only the error lines.
- **Keep your API key out of DrDoom's environment.** On macOS a process can read the
  environment that other processes of the same user were started with, and no sandbox rule
  stops it. If a bug in clang ever let hostile C take over the compiler, it could read an
  `ANTHROPIC_API_KEY` that `drdoom prove` was started with. Log in with `ant auth login`
  instead of exporting the key in the shell that runs DrDoom. The plugin (`drdoom mcp`) needs
  no key.
- **Where output goes.** `./drdoom-out/<binary>/` (C, certificates, `report.json`);
  attempts that weren't accepted go to its `attempts/` folder. The agent can only
  pick a folder inside `./drdoom-out` (start the server with `drdoom mcp --out-root DIR`
  to move it). DrDoom refuses to write through a symbolic link there, so an archive
  can't redirect output into your files. Ghidra's analysis cache goes to a per-user
  cache directory, and Ghidra's settings and log to `~/.drdoom/ghidra-settings`, so DrDoom
  doesn't change your own Ghidra settings (recent projects, last opened project).
- **Saved progress.** The plugin's `report.json` is signed with a key in `~/.drdoom`
  and is only picked up again if the signature matches, so a `report.json` that came
  with a download can't mark functions as proven. Picked-up results are labelled
  "restored, not re-checked".
- **Limits.** Binaries over 512 MiB, or whose segments need more than 1 GiB of memory,
  are refused. Ghidra gets an hour for analysis and an hour for decompiling
  (`DRDOOM_ANALYSIS_MAX_SECONDS` changes both). After the Ghidra analysis, `drdoom prove`
  stops before any model call if more than 200 functions would be proved
  (`--max-functions`). Tool arguments have
  size limits (C source: 256 KiB).
- **Cost.** In the plugin, your own Claude Code session writes the C on your plan. The
  standalone CLI calls the Claude API with your key and shows the running cost.

### Sandbox

When no compiler sandbox works, DrDoom stops instead of compiling, and the plugin answers every
`drdoom_prove` with a SETUP_ERROR that tells your agent to stop and tell you. To fix it:

- **macOS:** `/usr/bin/sandbox-exec` must be present (it ships with macOS).
- **Linux:** install bubblewrap (`sudo apt-get install -y bubblewrap`, Fedora: `sudo dnf install -y
  bubblewrap`; `drdoom setup` prints the command for your distribution). Ubuntu 23.10 and later block
  the user namespaces it needs through AppArmor. The narrow fix is an AppArmor profile for
  `/usr/bin/bwrap` that allows them, in `/etc/apparmor.d/bwrap`:

  ```
  abi <abi/4.0>,
  include <tunables/global>
  profile bwrap /usr/bin/bwrap flags=(unconfined) {
    userns,
    include if exists <local/bwrap>
  }
  ```

  then `sudo systemctl reload apparmor`. The other fix,
  `sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0`, is system-wide: it turns that
  protection off for every program, not only bubblewrap. Without bubblewrap, DrDoom falls back to
  Landlock (kernel 5.13+).
  `DRDOOM_SANDBOX=bwrap` or `DRDOOM_SANDBOX=landlock` makes it try only that one.

### Running without a sandbox (humans only)

Only on machines and binaries you trust, you can compile without a sandbox: `drdoom --no-sandbox
prove ...`, `drdoom mcp --no-sandbox`, or `DRDOOM_NO_SANDBOX=1` (for the Claude Code plugin, set it in
the environment you start `claude` from). Then a hostile binary may be able to make the compiler read
files you own. DrDoom never tells your agent about this switch, and its setup errors point only at the
Sandbox section above.

## Related work

| Project | Uses an LLM | Verifies output | What it checks |
|---|---|---|---|
| [Kong](https://github.com/amruth-sn/kong) | Yes | No | Names functions and recovers types with an LLM and Ghidra. No verification. |
| [Fission](https://github.com/fission-systems/Fission) | No | Partly | Per-function differential testing and SMT checks, but its SMT proofs compare its own internal IRs, not the output against the machine code. |
| SymDec, D-LiFT, DecIR and others | Varies | Partly | Academic research prototypes that check single functions. |
| **DrDoom** | Yes | Yes | SMT proof that the recompiled output matches the original machine code, with exportable certificates. |

## Status

**Phase 0, in progress.** The first milestone is a prover spike:

1. about 10 hand-written, loop-free C functions, plus three loops (strlen-like,
   checksum, memcpy-like) for BOUNDED;
2. then zlib;
3. then liblzma.

No benchmarks have been run and no results are claimed yet.

## Roadmap

- Loop invariants proposed by Claude and checked by Z3, for full proofs of
  functions with loops.
- Whole-binary runs, with functions processed in call-graph order.
- Benchmarks on zlib and liblzma.
- Model comparison: Claude Opus 5.5 (the default) vs Claude Opus 5.6 and Claude Fable 5.2.

## Stack

- **Runtime**: Python 3.12, managed with [uv](https://docs.astral.sh/uv/)
- **Lifting**: [pypcode](https://github.com/angr/pypcode) (Ghidra SLEIGH / P-code)
- **Decompiler**: [Ghidra](https://ghidra-sre.org/) via [PyGhidra](https://github.com/NationalSecurityAgency/ghidra/tree/master/Ghidra/Features/PyGhidra)
- **Solver**: [Z3](https://github.com/Z3Prover/z3)
- **Emulation**: [Unicorn](https://www.unicorn-engine.org/)
- **Binary parsing**: [LIEF](https://lief.re/)
- **Toolchain**: [clang and lld](https://llvm.org/)
- **LLM**: [Anthropic SDK](https://github.com/anthropics/anthropic-sdk-python) with Claude

## Install and run

There are three ways in. The one-minute check below needs only uv and git. The Claude Code plugin and
the MCP server from a checkout need the [prerequisites](#prerequisites) and no API key. Only the
standalone `drdoom prove` command calls the Claude API itself.

### Try it in one minute, without Ghidra

You need [uv](https://docs.astral.sh/uv/getting-started/installation/) and git. On Linux and macOS,
uv installs with `curl -LsSf https://astral.sh/uv/install.sh | sh` (restart your shell afterwards).

[`examples/`](examples/) holds four real results: two PROVEN functions (one of them, on arm64,
under a stated assumption about its return type), a BOUNDED loop and a COUNTEREXAMPLE, each with
its recovered C and certificate files. Checking them needs only z3, which
uvx fetches:

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uvx --from z3-solver z3 examples/clamp/clamp.smt2                     # unsat: proven equal
uvx --from z3-solver z3 examples/clamp-counterexample/clamp.query.smt2  # sat: they differ
```

`unsat` means that, under DrDoom's [stated assumptions](#trusted-base-and-assumptions), no input makes
the recovered C and the original machine code behave differently (that the query says this still rests on
DrDoom's lifting; see [Certificates](#certificates)).
[`examples/README.md`](examples/README.md) explains each example and the other files.

### Prerequisites

Install these before the plugin. Tools installed after Claude Code has started the plugin need a
restart of Claude Code (Ghidra is the exception: see step 3 below).

- **Python 3.12** and **[uv](https://docs.astral.sh/uv/getting-started/installation/)**
  (uv fetches Python 3.12 itself if your system Python is a different version)
- **clang and lld** (the LLVM C compiler and linker).
  - macOS: `brew install llvm lld`, plus Apple's command-line tools for the macOS SDK
    (`xcode-select --install`, if you don't have Xcode). Homebrew doesn't put its llvm on your PATH,
    and you don't need to: DrDoom and `drdoom setup` look in `/opt/homebrew/opt/llvm` and
    `/usr/local/opt/llvm` themselves. Xcode's Apple clang isn't enough on its own: Apple ships no
    `ld.lld`, so you need Homebrew's lld either way. If Homebrew's llvm is missing, DrDoom uses the
    clang on your PATH (Apple's) and setup accepts it, but these docs assume Homebrew's llvm. Proofs are
    then refused: Xcode's `llvm-objdump` is Apple LLVM 17 and Xcode has no `llvm-mc` (see the next item).
  - Debian/Ubuntu: `sudo apt-get install -y clang lld`. Fedora: `sudo dnf install -y clang lld`.
- **`llvm-objdump` and `llvm-mc` from LLVM 21 or 23.** Every proof checks Ghidra's decoding of the
  machine code against LLVM's disassembler. macOS: Homebrew's `llvm` (above) has both; Xcode's LLVM is
  not enough. Debian/Ubuntu: the `llvm` package is LLVM 21 on Ubuntu 26.04 but 18 on 24.04 LTS, so use
  apt.llvm.org's `llvm-21` there and put `/usr/lib/llvm-21/bin` first on your PATH. With any other
  version, or without them, every proof comes back UNKNOWN with the reason "LLVM's disassembler could
  not cross-check the code". `drdoom setup` reports the version it finds.
- **A compiler sandbox.** macOS has one built in (`sandbox-exec`). Linux: bubblewrap
  (Debian/Ubuntu `sudo apt-get install -y bubblewrap`, Fedora `sudo dnf install -y bubblewrap`, Arch
  `sudo pacman -S --needed bubblewrap`, openSUSE `sudo zypper install -y bubblewrap`, Alpine
  `sudo apk add bubblewrap`). Without it DrDoom falls back to Landlock (Linux 5.13+), which applies the
  same file rules but lets the compiler see which files exist outside its folder. With neither,
  DrDoom doesn't compile at all (see [Sandbox](#sandbox)).
- **Java (a JDK) 25.** Ghidra needs it. `drdoom setup` reads the version from the Ghidra you have and
  asks for that one: Java 25 for Ghidra 12.2 (the latest release in December 2026, and the one setup
  downloads), Java 21 for Ghidra 12.1. macOS `brew install --cask temurin@25`; Debian/Ubuntu
  `sudo apt-get install -y openjdk-25-jdk`; Fedora `sudo dnf install -y java-25-openjdk-devel`.
- **Ghidra.** You don't have to install it yourself: `drdoom setup` offers to download it.

`drdoom setup` checks all of these and prints the install command for your system (Homebrew, apt, dnf,
pacman, zypper or apk) for anything missing.

Claude API credentials (the `ant` CLI or `ANTHROPIC_API_KEY`) are needed only for the
[standalone `drdoom prove`](#standalone-cli-drdoom-prove). The plugin and `drdoom mcp` don't use them.

### Install as a Claude Code plugin / MCP server

No API key needed. Your own agent writes the C on your existing plan, and DrDoom supplies the
tools: `drdoom_open`, `drdoom_function`, `drdoom_rules`, `drdoom_prove` and `drdoom_status`.

**How long the first run takes.** The first start installs DrDoom's Python packages (1-2 minutes).
If you have no Ghidra, setup downloads it (it shows the size before asking). The first analysis of a
binary takes about a minute. Later starts are fast.

1. Install the plugin:

   ```sh
   claude plugin marketplace add NewYorkImperialist/drdoom
   claude plugin install drdoom@drdoom
   ```

2. Start Claude Code the first time with a longer start-up timeout, so the package install fits in it:

   ```sh
   MCP_TIMEOUT=180000 claude
   ```

   If it still reports that the server timed out, restart it once. After the first start, plain
   `claude` is enough.

3. Ask Claude to decompile a binary, or run `/drdoom:prove <binary>` (see [Quick start](#quick-start)
   for one to try). If Ghidra is missing, the first `drdoom_open` stops with a SETUP ERROR that gives
   the exact `drdoom setup` command to paste into a terminal. It runs in the plugin's own environment,
   checks the tools and the compiler sandbox, and offers to download Ghidra. It saves the Ghidra it
   finds or downloads to DrDoom's config, so the plugin finds it without `GHIDRA_INSTALL_DIR`. Then ask
   Claude to go on; there is no need to restart Claude Code. If Java is missing or older than that
   Ghidra needs, the SETUP ERROR gives the command that installs the right one; run it and restart
   Claude Code.

The plugin starts the server with `uv run drdoom mcp` from its own copy of this repo. Results go to
`./drdoom-out/<binary name>/`: `<name>.c` per accepted function, the `.smt2` certificates,
`report.json`, `SUMMARY.md`, and `attempts/` for C that was not accepted. Scratch build folders
are kept for the session up to 1 GB (set `DRDOOM_MCP_SCRATCH_MB` to change it); past that, the
oldest attempts that were not accepted are deleted.

### Quick start

**Your first binary.** DrDoom reads ELF and Mach-O binaries for x86-64 and arm64 (an x86-64 Mach-O
loads but is untested; see [Supported targets](#supported-targets)).
[`spike/target.c`](spike/target.c) holds thirteen small test functions (`clamp`, `abs_diff`, a
`switch`, three loops, ...). Build it in a clone of this repo (the one from
[the one-minute check](#try-it-in-one-minute-without-ghidra) will do):

```sh
clang -O2 -dynamiclib -o target.dylib spike/target.c   # macOS: an arm64 Mach-O library
clang --target=x86_64-linux-gnu -O2 -ffreestanding -fno-pic -c spike/target.c -o target.o \
  && ld.lld --entry=0 -o target.elf target.o           # Linux: a static x86-64 ELF
```

Then ask Claude: *Decompile clamp in /full/path/to/target.dylib with drdoom* (or run
`/drdoom:prove /full/path/to/target.dylib clamp`). The first `drdoom_open` runs Ghidra's analysis
(about 20-60 seconds) and lists the functions it can prove (12 or 13, depending on the build), callees
first, starting with `clamp`. Claude reads `clamp` with `drdoom_function`, writes C for it, and
`drdoom_prove` answers:

```
PROVEN: clamp for _clamp @ 0x4c0 (attempt 1)
```

The address depends on your clang. `/drdoom:prove` ends with a table of every function it did, the
verdict for each word for word, and the output folder. The table has the same columns as
`SUMMARY.md`; the prototype is the one Claude wrote:

| entry | Ghidra name | recovered as | verdict |
|---|---|---|---|
| 0x4c0 | _clamp | int clamp(int x, int lo, int hi) | PROVEN |

It writes `clamp.c` and its certificate `clamp.smt2` to `drdoom-out/target.dylib/` in Claude's working
folder; `uvx --from z3-solver z3 clamp.smt2` there prints `unsat`.

### MCP server from a checkout

`drdoom mcp` is a plain stdio MCP server (it talks to the client over standard input and output), so
it works with any MCP client: Codex, Cursor, Claude Code without the plugin. It needs the
[prerequisites](#prerequisites) and no API key.

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uv sync --extra ghidra
uv run drdoom setup            # checks Python, clang, llvm-objdump and llvm-mc, Ghidra + the JDK it needs,
                               # the compiler sandbox, z3, free disk space and that the MCP server's
                               # packages import,
                               # prints the command that fixes each missing one, then
                               # offers to download Ghidra if it's missing
```

> **Keep `--extra ghidra` every time you sync.** It installs pyghidra, the Python bridge to Ghidra.
> Without it, uv removes pyghidra again and DrDoom can no longer open binaries.

On an Apple Silicon Mac, uv can pick an x86_64 Python that runs under Rosetta; some packages then fail
to load and the server can't start. `drdoom setup` says so and prints the command that rebuilds the
environment with an arm64 Python, `uv sync --python cpython-3.12-macos-aarch64 --extra ghidra`.

Then, still in the checkout folder, add the server to your client (`"$PWD"` is the checkout's full
path):

```sh
claude mcp add drdoom -- uv run --project "$PWD" --extra ghidra drdoom mcp
codex mcp add drdoom -- uv run --project "$PWD" --extra ghidra drdoom mcp
```

Run the `uv run` commands in the checkout folder, or add `--project /path/to/drdoom` after `uv run`.

### Standalone CLI (`drdoom prove`)

This one is still under construction. It calls the Claude API itself, so after the checkout steps
above it also needs credentials:

```sh
ant auth login   # or set ANTHROPIC_API_KEY, ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart
uv run drdoom prove <binary>
```

### Where DrDoom looks for Ghidra

In this order: `drdoom setup --ghidra /path/to/ghidra`, the `GHIDRA_INSTALL_DIR` environment
variable, `ghidra_dir` in `~/.drdoom/config.toml` (or under `DRDOOM_HOME`), and the Ghidra that setup
downloaded into `~/.drdoom/ghidra`. Setup saves the Ghidra it finds or downloads as `ghidra_dir`, so
the plugin and `drdoom mcp` find it without `GHIDRA_INSTALL_DIR`. A `ghidra_dir` you wrote yourself is
kept, unless you pass `--ghidra`. If one of these points somewhere that isn't Ghidra, setup says which
one and how to fix it. It doesn't offer a download over `--ghidra` or `GHIDRA_INSTALL_DIR`;
for a wrong `ghidra_dir` it offers one as the other choice.

If setup can't reach github.com, download the `ghidra_*_PUBLIC_*.zip` from the
[releases page](https://github.com/NationalSecurityAgency/ghidra/releases), unzip it, and run
`uv run drdoom setup --ghidra /path/to/ghidra` (plugin users: the `drdoom setup` command from the
SETUP ERROR, with `--ghidra /path/to/ghidra` added).

### Running the tests

The tests come in two tiers. Test files marked `slow` (`pytestmark = pytest.mark.slow`, mostly prover
runs) take most of the time; everything else is the fast tier.

```sh
uv sync --extra ghidra              # the test tools come with it; Ghidra tests skip if no Ghidra is found
uv run pytest -m "not slow"         # fast tier: what CI runs on every push and pull request
uv run pytest -m slow               # slow tier: what CI runs nightly
uv run pytest -m slow --shard=2/4   # one of the four nightly shards
uv run pytest                       # everything
uv run python scripts/test_parallel.py -j 3   # everything, three test files at a time (one process each)
```

`scripts/test_parallel.py` runs each test file in its own pytest process, longest files first, a few at a
time, and stops before swap fills the disk (`--min-disk`); extra arguments such as `-m "not slow"` go to
every pytest run. Use about one job per 2 GB of memory the machine can spare.

The tests also run LLVM's `llvm-mc`, `llvm-objcopy`, `llvm-readelf` and `llvm-strip`: Homebrew's
`llvm` has them; on Debian or Ubuntu install `llvm` too (`sudo apt-get install -y llvm`), which puts
them next to clang in `/usr/lib/llvm-<N>/bin`, where DrDoom looks.

CI (`.github/workflows/ci.yml` and `slow.yml`) runs on Ubuntu with Ubuntu's clang, lld, LLVM tools, z3 and
bubblewrap, and without Ghidra, so Mach-O tests (macOS only) and tests that start Ghidra skip there.
The fast tier runs as three Linux jobs, one shard each. A manual run of `ci.yml` can add the fast tier
on macOS. The fast job fails if a test file outside
the slow tier takes more than 180 seconds (`--fast-file-budget`), so mark a new file slow if it takes
more than about a minute. The nightly run skips itself when nothing was committed that day.

Shards are whole files, balanced by the seconds per file in `tests/durations.json`. A new slow file
needs an entry there (`tests/test_tiers.py` checks this). Each nightly shard uploads the seconds it
measured (`--write-durations`), so the table can be refreshed when the shards drift apart.

## License

Apache License 2.0. See [LICENSE](LICENSE).

---

<p align="center">
  <img src="./assets/logo.png" width="160" alt="DrDoom"> <br />
  <b>DrDoom</b>: The world's first formally verifying agentic reverse engineer.
</p>
