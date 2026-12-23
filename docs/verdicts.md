# Verdicts

Every function ends with one verdict. This page lists them exactly as the code defines them, and says what each one promises and does not promise.

Three places define verdicts:

- `src/drdoom/equiv.py`: what the **prover** answers: `PROVEN`, `BOUNDED`, `COUNTEREXAMPLE`, `UNKNOWN`, `UNSUPPORTED`, `LOOP`.
- `src/drdoom/pipeline.py`: what a **function** ends with: `PROVEN`, `BOUNDED`, `TESTED`, `UNKNOWN`, `COUNTEREXAMPLE`, `FAILED`, `REFUSED`, `PROVER_BUG`.
- `src/drdoom/mcp_server.py`: the plugin's per-function **status**, which is the verdict in lower case plus a few extra states (see the end of this page).

The prover's answers `UNSUPPORTED` and `LOOP` never end a function. They lead to `TESTED` (or `UNKNOWN`). You see them in the detail text (`prover UNSUPPORTED (...)`) and in `report.json` under `prover.verdict`.

## What "equivalent" means

All verdicts that claim a proof (`PROVEN`, `BOUNDED`) mean the same thing by "equivalent". For every entry state allowed by the [assumptions](trusted-base.md), the original machine code and the recompiled C agree on:

- the **return value**, at the width of the declared return type (a second register for 9-16 byte returns);
- every **call**: its target, its arguments at the declared widths (including arguments passed on the stack, and every register a variadic call may carry), and every byte of memory the callee can see outside the caller's stack window;
- how the function **exits** (return or tail call) and the return target;
- the **callee-saved registers** and the stack pointer on return;
- all **memory outside the stack window** `[sp - 0x10000, sp)`.

**Crashes** count (`equiv.Differ.parts`). On x86-64, a divide error (`div`/`idiv` by zero or overflow) stops the program. So does a store into the binary's read-only data or code. If one version crashes and the other does not, that is a difference. If both crash, drdoom compares the calls made before the crash and what each callee saw. For a read-only store it does not compare memory afterwards. For a divide error it does.

Not compared: scratch registers, the contents of the function's own frame, instruction order, register allocation, names, comments.

Source: `src/drdoom/equiv.py` (module docstring, `Differ`), `src/drdoom/symex.py`.

## Function verdicts

### PROVEN

**Meaning.** The solver found no entry state, under the assumptions, in which the two versions differ. drdoom writes `<name>.c` and a certificate `<name>.smt2` (plus `.original.smt2` and `.lemmas.smt2` when the normaliser was used). After the proof, drdoom ran 200 random inputs on both versions and they agreed.

**Promises.** For every input allowed by the assumptions: the observables above are equal, for the C **as compiled by this clang with the recorded flags**. A function with loops can also be `PROVEN`, if no input can reach a path that goes past the loop bound (`equiv.check` asks the solver whether the cut paths are feasible).

**Does not promise.**
- Anything outside the assumptions: a caller that breaks the calling convention, a pointer argument that points into the callee's own frame, an instruction that Ghidra models wrongly.
- Equal behavior of the C under another compiler or other flags, or when the C relies on undefined behavior that clang happens to exploit differently.
- That the names, types, comments and notes are right.
- That the callees are what the model thinks they are. The proof treats each callee as an unknown function of what it can see. It says the two versions call it the same way, not what it does.
- Anything about values the prototype does not declare. The return value and arguments are compared **at the widths of the prototype the model wrote**. If the model declares `int` where the original returns 64 bits, the upper 32 bits are not compared. drdoom rejects `void` prototypes when callers read the return register, but has no such check for other widths (see [limits.md](limits.md) and [MISMATCHES.md](MISMATCHES.md)).
- Floating-point and vector values, timing, concurrency, side channels.
- Frames bigger than 64 KiB: the stack window is 0x10000 bytes.

### BOUNDED

**Meaning.** Proven equal for every input on which neither version runs any single instruction more than K + 1 times. The certificate states K. The default K is 8 (`--loop-bound`). The exact text, from `equiv.bound_text`:

> loops unrolled 8 times: equal on every input where neither version runs any instruction more than 9 times

If the unrolling makes too many path pairs (more than 1024 pairs, or more than 256 paths, or the step limit), drdoom halves K and tries again, down to 1. The verdict reports the K it ended with.

**Promises.** Everything `PROVEN` promises, for inputs inside the bound. For a strlen-like loop with K = 8, that means every string of up to 8 characters. 200 random runs also agree. A difference found by those random runs is on inputs past the bound. drdoom treats it as a real counterexample and sends it back for repair.

**Does not promise.** Anything about longer runs. A vectorized original and a plain-loop rewrite have different loop shapes, so the bound applies to each version separately, and "within the bound" means both are within it.

### TESTED

**Meaning.** There is no proof, and 500 random runs on both versions in the Unicorn emulator all agreed. The detail names why there is no proof, for example `prover UNSUPPORTED (the prototype has floating-point or vector values, ...); 500/500 random runs agree`. The `.c` file is written, with no certificate.

Reasons you will see: the solver timed out (`UNKNOWN`); the prover does not model something (`UNSUPPORTED`: floating point, an instruction or user operation it does not know, more than 256 paths, a step limit of 20 000, a pointer into the function's own frame passed to a callee, Apple arm64 stack arguments); or loops with `--loop-bound 0` (`LOOP`).

**Promises.** Only that random inputs found no difference. The detail shows `conclusive/runs`, where a run is "conclusive" if the emulator could tell the versions apart.

**Does not promise.** Anything about inputs the random generator did not try. The generator favors small numbers, powers of two, edge values and plausible pointers, but a wrong comparison that triggers on one 64-bit value will pass. The fuzzer also shares the prover's callee model: callees are not executed.

### COUNTEREXAMPLE

**Meaning.** The prover (or the random testing) found an input on which the two versions differ, and the model did not fix it within the repair limit. The `.c` goes to `attempts/<name>.c`, not to the main output folder.

`report.json` keeps the input and the concrete replay in `counterexample`. For a prover counterexample, `replayed` says whether the emulator reproduced it. If not, the feedback to the model says "these inputs did not reproduce in the emulator; trust the prover's list above". A counterexample that does not replay can still be real. It can also be an input the emulator cannot model.

**Promises.** The solver found this state. It is allowed by the assumptions, so a real caller could produce it, unless an assumption is too weak (see [limits.md](limits.md)).

**Does not promise.** That the C is useless. It may differ only on a corner (a divide by zero, a wrap-around).

### UNKNOWN (function verdict)

**Meaning.** There is no proof, and testing could not say anything: every random run faulted, so nothing was tested. The detail says `every random run faulted, nothing tested`. The `.c` file is written as if accepted.

Do not confuse this with the prover's `UNKNOWN` (the solver timed out or gave a non-answer; the reason is in `prover.reason`). That one leads to `TESTED`.

**Promises.** Nothing about equivalence.

### FAILED

**Meaning.** drdoom never got a candidate through. Either the C never built (or never passed the lint) in four tries, or there was an API error, a schema error, or an internal error. The detail names the last problem.

### REFUSED

**Meaning.** The model declined to write the C (`ScribeRefusal`). CLI only.

### PROVER_BUG

**Meaning.** The prover said `PROVEN`, and then the 200 random runs found a difference. (After `BOUNDED`, a random difference is treated as a real counterexample instead, because it is on inputs past the bound.) drdoom does not record it as proven. The detail holds the difference. The run prints an error, and `drdoom prove` exits with status 1.

**Promises.** That something in drdoom is wrong, either in the prover or in the emulator model. It is not a problem with your C. Please report it.

## Prover answers that do not end a function

| Prover answer | When | Leads to |
|---|---|---|
| `UNKNOWN` | Z3 timed out (60 s by default) or returned unknown; or every path of one version runs past the loop bound | `TESTED` |
| `UNSUPPORTED` | The code uses something the prover does not model (see TESTED) | `TESTED` |
| `LOOP` | A loop was found and the loop bound is 0 | `TESTED` |

## Labels that do not exist

You may see `PROVEN_ASSUMING`, `BOUNDED_ASSUMING` and `assumes ...` labels mentioned in planning notes. **They are not in the code.** A search of `src/`, `skills/` and `tests/` finds no such verdict and no such label. They are described in a plan, `spike/RETURN-WIDTH-PLAN.md` (for example, `"PROVEN (assumes return type int)"`), and `src/drdoom/contract.py` says that label text "lands here later". Today every `PROVEN` and `BOUNDED` rests on the same fixed assumption list, and the certificates carry no `ASSUMES` lines ([certificates.md](certificates.md)). When those verdicts are added, this page needs a section for them.

## Plugin statuses

The plugin's server keeps a status per function (`mcp_server.FunctionState`):

| Status | Meaning |
|---|---|
| `todo` | No attempt yet |
| `proven`, `bounded`, `tested`, `unknown` | The verdicts above. The function is done. Resubmitting is allowed, but a weaker result never replaces a stronger one (rank: PROVEN, BOUNDED, TESTED, UNKNOWN) |
| `counterexample` | The last attempt differed. Written to `attempts/` |
| `build_error` | clang or lld rejected the C |
| `rejected` | The lint found a rule violation before compiling |
| `failed` | Internal error (or a restored result whose saved status is not one of the above) |
| `prover_bug` | See `PROVER_BUG` |

A `drdoom_prove` call answers with the verdict, or one of `COUNTEREXAMPLE`, `BUILD ERROR`, `REJECTED` when the attempt is not done, and gives the feedback to fix. Results read back from `report.json` in a later session are shown as "restored, not re-checked".

## Where you see them

- Terminal (CLI): one line per function with the verdict and detail; `--json` for one JSON document.
- `report.json`: per function `verdict`, `detail`, `prover` (`verdict`, `reason`, `paths`, `seconds`, `bound`), `fuzz` (`runs`, `conclusive`, `failure`), `counterexample`, `rounds` (what happened at each repair round), `c_file`, `certificate`.
- `<name>.c` first line: `/* drdoom: <VERDICT>. <new name> recovered from <old name> @ <entry> */`.
