# Verdicts

Every function ends with one verdict. This page lists them exactly as the code defines them, and says what each one promises and does not promise.

Three places define verdicts:

- `src/drdoom/equiv.py`: what the **prover** answers: `PROVEN`, `BOUNDED`, `COUNTEREXAMPLE`, `UNKNOWN`, `UNSUPPORTED`, `LOOP`.
- `src/drdoom/pipeline.py`: what a **function** ends with: `PROVEN`, `PROVEN_ASSUMING`, `BOUNDED`, `BOUNDED_ASSUMING`, `TESTED`, `UNKNOWN`, `COUNTEREXAMPLE`, `FAILED`, `REFUSED`, `PROVER_BUG`. The two `_ASSUMING` verdicts are always shown with their label, for example `PROVEN (assumes return type int)`.
- `src/drdoom/mcp_server.py`: the plugin's per-function **status**, which is the verdict in lower case plus a few extra states (see the end of this page).

The prover's answers `UNSUPPORTED` and `LOOP` never end a function. They lead to `TESTED` (or `UNKNOWN`, when fewer than 50 random runs completed). You see them in the detail text (`prover UNSUPPORTED (...)`) and in `report.json` under `prover.verdict`.

## What "equivalent" means

All verdicts that claim a proof (`PROVEN`, `PROVEN_ASSUMING`, `BOUNDED`, `BOUNDED_ASSUMING`) mean the same thing by "equivalent". For every entry state allowed by the [assumptions](trusted-base.md), the original machine code and the recompiled C agree on:

- the **return value**: the whole return register (and the second one for 9-16 byte values). If the two versions differ only in bits the declared return type leaves unused, the verdict is labelled (see [Labelled verdicts](#labelled-verdicts));
- every **call**: its target; every argument register and every stack argument, at 8 bytes (only the declared argument registers when the callee's own recovered C was proven); every byte of memory the callee can see outside the caller's stack window; and, once a callee can reach the caller's frame, the frame bytes it can see. A callee's result is the same in both versions only in the bits its ABI makes it define (Apple arm64: 32 bits for `char` and `short`); the bits above may differ;
- how the function **exits** (return or tail call) and the return target;
- the **callee-saved registers** and the stack pointer on return;
- all **memory outside the stack window** `[sp - 0x10000, sp)`.

**Crashes** count (`equiv.Differ.parts`). On x86-64, a divide error (`div`/`idiv` by zero or overflow) stops the program. So does a store into the binary's read-only data or code. If one version crashes and the other does not, that is a difference. If both crash, drdoom compares the calls made before the crash and what each callee saw. For a read-only store it does not compare memory afterwards. For a divide error it does.

Not compared: scratch registers, the contents of the function's own frame, instruction order, register allocation, names, comments.

Source: `src/drdoom/equiv.py` (module docstring, `Differ`), `src/drdoom/symex.py`.

## Function verdicts

### PROVEN

**Meaning.** The solver found no entry state, under the assumptions, in which the two versions differ. drdoom writes `<name>.c` and a certificate `<name>.smt2` (plus `.original.smt2` and `.lemmas.smt2` when the normaliser was used, and `.pairs.smt2` when it was proven one path pair at a time). After the proof, drdoom ran 200 random inputs on both versions and they agreed.

**Promises.** For every input allowed by the assumptions: the observables above are equal, for the C **as compiled by this clang with the recorded flags**. A function with loops can also be `PROVEN`, if no input can reach a path that goes past the loop bound (`equiv.check` asks the solver whether the cut paths are feasible).

**Does not promise.**
- Anything outside the assumptions: a caller that breaks the calling convention, a pointer argument that points into the callee's own frame, a callee that writes the caller's return address or saved-register slots it restores from (A7), a caller that reads back undeclared outgoing stack-argument slots after a call (A8), an instruction that Ghidra models wrongly.
- Equal behavior of the C under another compiler or other flags, or when the C relies on undefined behavior that clang happens to exploit differently.
- That the names, types, comments and notes are right.
- That the callees are what the model thinks they are. The proof treats each callee as an unknown function of what it can see. It says the two versions call it the same way, not what it does.
- That the declared types are right, when the verdict carries a label. A plain `PROVEN` uses nothing from the declared types beyond where arguments and results sit. `PROVEN (assumes ...)` holds only if callers and callees really use values as the named types say; drdoom rejects a return-type label when the original's own callers read more bytes than the type has.
- Floating-point and vector values, timing, concurrency, side channels.
- Frames bigger than 64 KiB: the stack window is 0x10000 bytes.

### BOUNDED

**Meaning.** Proven equal for every input on which neither version runs any single instruction more than K + 1 times. The certificate states K. The default K is 8 (`--loop-bound`). The exact text, from `contract.bounded_text`:

> proven for every input on which each loop runs at most 8 iterations (no instruction runs more than 9 times); inputs that loop longer are not covered by the proof

If the unrolling makes too many path pairs (more than 1024 pairs, or more than 256 paths, or the step limit, or the work budget), drdoom uses a smaller K, down to 1 (it tries 1, 2, 4, up to the requested K and keeps the largest that fits). The verdict reports the K it ended with. The wording is `contract.bounded_text`.

**Promises.** Everything `PROVEN` promises, for inputs inside the bound. For a strlen-like loop with K = 8, that means every string of up to 8 characters. 200 random runs also agree. A difference found by those random runs on an input that goes past the bound is a real counterexample and goes back for repair. A difference on an input that stays within the bound means the prover is wrong, and the verdict is `PROVER_BUG`.

**Does not promise.** Anything about longer runs. A vectorized original and a plain-loop rewrite have different loop shapes, so the bound applies to each version separately, and "within the bound" means both are within it.

### TESTED

**Meaning.** There is no proof. Of 500 random runs on both versions in the Unicorn emulator, none showed a difference, and at least 50 ran to completion (`verify.MIN_CONCLUSIVE`). The detail names why there is no proof and how many runs completed, for example `prover UNSUPPORTED (...); 130 of 500 random runs ran to completion and agree`. The `.c` file is written, with no certificate.

With fewer than 50 completed runs the verdict is `UNKNOWN (too few test runs: 10/500 completed, 50 needed)`.

Reasons you will see: the solver ran out of its work budget (`UNKNOWN`); the prover does not model something (`UNSUPPORTED`: floating point or vector values, an instruction or user operation it does not know, more than 256 paths, the 20 000 step limit, two frame layouts that differ where a callee can look, a struct returned through a hidden pointer or passed on the stack, Apple arm64 stack or variadic arguments, a call through a function pointer with float or stack arguments); or loops with `--loop-bound 0` (`LOOP`).

**Promises.** Only that random inputs found no difference. Runs that faulted or ran out of steps are not counted, and `report.json` records why each one said nothing (`fuzz.inconclusive`).

**Does not promise.** Anything about inputs the random generator did not try. The generator favors small numbers, powers of two, edge values and plausible pointers, but a wrong comparison that triggers on one 64-bit value will pass. The fuzzer uses the prover's callee model: callees are not executed.

### COUNTEREXAMPLE

**Meaning.** The prover (or the random testing) found an input on which the two versions differ, and the model did not fix it within the repair limit. The `.c` goes to `attempts/<name>.c`, not to the main output folder.

`report.json` keeps the input and the concrete replay in `counterexample`. For a prover counterexample, `replayed` says whether the emulator reproduced it. If not, the feedback to the model says "these inputs did not reproduce in the emulator; trust the prover's list above". A counterexample that does not replay can still be real. It can also be an input the emulator cannot model. On x86-64 a counterexample that pins memory above the 52-bit addresses the emulator can reach is reported as one that can't be replayed here, not as "no difference".

**Promises.** The solver found this state. It is allowed by the assumptions, so a real caller could produce it, unless an assumption is too weak (see [limits.md](limits.md)).

**Does not promise.** That the C is useless. It may differ only on a corner (a divide by zero, a wrap-around).

### UNKNOWN (function verdict)

**Meaning.** There is no proof, and testing could not say much: fewer than 50 of the 500 random runs ran to completion (possibly none), so too little was tested. The detail gives the counts and why the other runs said nothing. The `.c` file goes to `attempts/<name>.c`, not next to the accepted files. The verdict reads `UNKNOWN (not checked)` or `UNKNOWN (too few test runs: 10/500 completed, 50 needed)`.

Do not confuse this with the prover's `UNKNOWN` (the solver ran out of its work budget or gave a non-answer; the reason is in `prover.reason`). That one leads to `TESTED`, or to this function verdict when too few runs completed.

**Promises.** Nothing about equivalence.

### FAILED

**Meaning.** drdoom never got a candidate through. Either the C never built (or never passed the lint) in four tries, or there was an API error, a schema error, or an internal error. The detail names the last problem.

### REFUSED

**Meaning.** The model declined to write the C (`ScribeRefusal`). CLI only.

### PROVER_BUG

**Meaning.** The prover said `PROVEN`, and then the 200 random runs found a difference. The same holds after `BOUNDED` when the differing input stays within the bound; a difference past the bound is a real counterexample instead. drdoom does not record it as proven. The detail holds the difference. The run prints an error, and `drdoom prove` exits with status 1.

**Promises.** That something in drdoom is wrong, either in the prover or in the emulator model. It is not a problem with your C. Please report it.

## Prover answers that do not end a function

| Prover answer | When | Leads to |
|---|---|---|
| `UNKNOWN` | The solver ran out of its work budget (or, rarely, the 30-minute wall-clock backstop fired) or returned unknown; or every path of one version runs past the loop bound | `TESTED`, or `UNKNOWN` with fewer than 50 completed runs |
| `UNSUPPORTED` | The code uses something the prover does not model (see TESTED) | `TESTED` |
| `LOOP` | A loop was found and the loop bound is 0 | `TESTED` |

## Labelled verdicts

Policy U3: the prover compares whole registers first. If that fails, and the only difference is in bits the declared types say are unused, it proves again at the declared widths. The verdict is then `PROVEN_ASSUMING` or `BOUNDED_ASSUMING`, always shown with its label, never as plain `PROVEN`:

| Label | Meaning |
|---|---|
| `PROVEN (assumes return type T)` | callers use only the bits of the return register that type `T` covers |
| `PROVEN (assumes argument types of g)` | callee `g` reads only its declared argument registers and the declared bits of each |
| `PROVEN (assumes result types of g)` | the bits of `g`'s result above its declared type are zero, as the prototype says |
| `BOUNDED (K=8, assumes ...)` | the same, for a bounded proof |

The certificate of a labelled proof has one `; ASSUMES (not checked): ...` line per assumption, for example `; ASSUMES (not checked): callers use only bits 0..31 of RAX (return type int)`. A label never reaches plain `PROVEN`: a caller whose proof relies on a labelled callee gets its own label (`pipeline._assumptions`, `contract.label`).

## Plugin statuses

The plugin's server keeps a status per function (`mcp_server.FunctionState`):

| Status | Meaning |
|---|---|
| `todo` | No attempt yet |
| `proven`, `proven_assuming`, `bounded`, `bounded_assuming`, `tested`, `unknown` | Done. Resubmitting is allowed, but a weaker result never replaces a stronger one (rank: PROVEN, PROVEN_ASSUMING, BOUNDED, BOUNDED_ASSUMING, TESTED, UNKNOWN) |
| `counterexample` | The last attempt differed. Written to `attempts/` |
| `build_error` | clang or lld rejected the C |
| `rejected` | The lint found a rule violation before compiling |
| `failed` | Internal error (or a restored result whose saved status is not one of the above) |
| `prover_bug` | See `PROVER_BUG` |

Each row also has `verdict_text`, the verdict as it must be shown, with K or the label. A `drdoom_prove` call answers with the verdict, or `COUNTEREXAMPLE`, `BUILD ERROR`, `REJECTED` when the attempt is not done, or `SETUP_ERROR` when the machine can't compile (no clang, no compiler sandbox, a broken header setup), and gives the feedback to fix. A SETUP_ERROR is not counted as an attempt. After 4 attempts, `next` stops pointing at the function. Results read back from `report.json` in a later session are shown as "restored, not re-checked". Lists come 50 rows at a time (`offset`, `limit`, `next_offset`), and file paths are relative to `out_dir`.

## Where you see them

- Terminal (CLI): one line per function with the verdict and detail; `--json` for one JSON document.
- `report.json`: per function `verdict`, `detail`, `prover` (`verdict`, `reason`, `paths`, `seconds`, `bound`), `fuzz` (`runs`, `conclusive`, `failure`, `inconclusive`), `counterexample`, `rounds` (what happened at each repair round), `c_file`, `certificate`, `label`, `assumes`, `signature` (declared widths from clang's IR), `abi`. The run as a whole has a `build` record (`drdoom_version`, `clang`, `cflags`, `sandbox`).
- `<name>.c` first line: `/* drdoom: <verdict text>: <what it means>; certificate <name>.smt2. <new name> recovered from <old name> @ <entry>. */`, for example `/* drdoom: BOUNDED (K=8): proven for every input on which each loop runs at most 8 iterations ... */`.
