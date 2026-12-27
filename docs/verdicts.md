# Verdicts

Every verdict and label a function can end with, what the plugin shows while it works, how BOUNDED works and how recursive functions are proven.

[Back to the README](../README.md) · [All docs pages](index.md)

Every finished function has exactly one verdict:

| Verdict | Meaning |
|---|---|
| **PROVEN** | Full SMT proof of equivalence, with a certificate: loop-free code, loops that always end within the bound, or recursion proven for any depth (see [Recursive functions](#recursive-functions)). Holds under the [trusted base and assumptions](trusted-base.md). |
| **BOUNDED (K=8)** | Proven for every input on which no instruction of the original runs more than K+1 times (each loop at most K iterations, an inner loop's counted over all trips of the outer one; where both versions call themselves, in each recursive call on its own), with a certificate; inputs that run longer are not covered by the proof. Default K = 8. The verdict always states K. |
| **PROVEN (assumes …)** / **BOUNDED (K=…, assumes …)** | Proven only if each named label holds: most say callers and callees use values as the declared types say (for example the return type's width); some rest on the calling convention and on what the compiler kept in registers, on no argument having been passed on the stack, or on callees reading no floating-point argument that the recovered C doesn't pass. Compared in full, the two can differ in what a label leaves out. Never shown as plain PROVEN. In `report.json` and the plugin's `verdict` field these are PROVEN_ASSUMING and BOUNDED_ASSUMING, with the readable form in `label`. |
| **TESTED** | No proof. The two versions agreed under differential testing on fuzzed inputs, with at least 50 runs that ran to completion. |
| **UNKNOWN** | No proof, and either fewer than 50 random runs ran to completion (the rest faulted, ran out of steps, or touched memory the emulator can't model; the detail says which), or the runs agreed but left a floating-point value uncompared ("floating-point values not compared"), or random testing can't stand in for a proof here: some runs reached code the prover refused to take for a C function, which random testing doesn't run, or the code uses machine state, or instructions that machines run differently, the emulator being one of them (see [How it works](how-it-works.md#the-steps)), or LLVM's disassembler reads an instruction of either version differently from Ghidra (or couldn't run), so random testing would only check Ghidra's reading. Not checked. Its C is kept under `attempts/`, not next to the accepted files. |
| **COUNTEREXAMPLE** | The two versions behave differently. Comes with a concrete input that shows the difference on both. |
| **PROVER_BUG** | The prover said PROVEN, or BOUNDED and the input stayed within the bound, but testing found a difference. A DrDoom bug: nothing is recorded as proven. |
| **REJECTED** | DrDoom's own checks turned the C down, before compiling it or before accepting a result for it (for example a call to a function that isn't in the callee list, a prototype that doesn't match the name, too much C, a number that is an address in the original binary, or C that matches the original only where DrDoom links it), and the repair rounds ran out. Its C is kept under `attempts/`. |
| **BUILD_ERROR** | clang or the linker couldn't build the C, and the repair rounds ran out. Its C is kept under `attempts/`. The plugin shows it as BUILD ERROR. |
| **FAILED** | Not a problem with the C: DrDoom hit an internal error, or (CLI) the call to Claude's API failed. |
| **REFUSED** | CLI only: Claude declined to write C for the function. |

TESTED is weaker evidence than PROVEN, and DrDoom reports it as such; UNKNOWN is no evidence at all.

When fewer than 50 of the random runs complete because runs ran out of steps, faulted, or reached memory the
emulator can't serve, random testing runs up to half as many again with small values in the memory it makes up
(each 4-byte value nobody wrote is drawn for its own address: mostly 1 to 64, sometimes 0, a byte of 0x80 or
more, or a small negative number), so that sizes and counts read through a pointer argument are small and loops
over them end, until 50 complete. They are ordinary runs on valid inputs, counted in the totals the verdict
gives: a difference in one is a real difference, and the verdict says how many of the agreeing runs had small
values in memory.

Random testing leaves out what the prover leaves out, and a little more: at a call through a function
pointer, argument registers that hold only what an earlier call left there or, past the function's declared
parameters, what they held at entry; the stack slots above the stack pointer at a call through a function
pointer, which no type random testing knows declares as arguments (the prover compares them; random testing
never reports a difference there, as they may be the original's locals, and a recovered C that passes stack
arguments through a pointer can't end TESTED); a floating-point argument the original never set; and which
NaN a floating-point result is (any two NaNs count as equal). When a value left out this way differed between the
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
| **STALE (was …)** | The function was done, but a callee it calls has since been proven under another name or prototype; submit its C again. |
| **SETUP_ERROR** | Not a status of its own: the `verdict` of a `drdoom_prove` result when this machine can't compile (no compiler sandbox, no clang). The function keeps its status, nothing is counted against the C or as an attempt, and the message names the fix. A missing Ghidra or Java stops `drdoom_open` with a SETUP ERROR instead. |

`report.json` and the plugin's result also carry the prover's own answer, `prover.verdict`. Besides
PROVEN, BOUNDED, COUNTEREXAMPLE and UNKNOWN it can be UNSUPPORTED (the function uses something the prover
doesn't model, such as a `long double` or vector value in its prototype) or LOOP (the code loops and the loop bound
was set to 0). In both cases the function goes on to random testing and ends as TESTED or UNKNOWN.

## How BOUNDED works

Both versions are unrolled until some instruction would run more than K + 1
times; paths that would go further are cut. The paths of a function split its
inputs into disjoint sets, so asking the solver for a difference among the
uncut paths is asking about exactly the inputs on which both versions stay
within the bound. For a strlen-like loop with K = 8, that means every string of
up to 8 characters. If unrolling makes too many paths (vectorized loops do), K
is halved and the check retried, and the verdict reports the K that was used.
A loop with a fixed trip count that always ends within the bound has no cut
paths, and gets a full PROVEN. So does a longer one whose trip count the path
already fixes (a constant, or one the path's earlier branches pin), up to 256
trips: a path that makes no decision on its inputs between two visits of an
instruction is followed past the bound instead of cut, which adds steps but no
paths (zlib's init_block clears tables in loops of 143, 15 and 10 trips). If
following such loops makes the run too big, or reaches code the prover
refuses, the bound is run again cutting them, as before.

BOUNDED functions are also fuzzed. A difference on inputs past the bound is a
real counterexample and goes back to Claude for repair. A difference on inputs
that stayed within the bound contradicts the proof, so it is a PROVER_BUG.

## Recursive functions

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
