# Verdicts

Every function ends with one verdict. This page lists them as the code defines them, and says what each one promises and what it does not.

The short version:

| Verdict | In one sentence |
|---|---|
| `PROVEN` | The solver showed that no input makes the two versions behave differently. |
| `PROVEN (assumes ...)` | The same, but only if each assumption named in the label holds. |
| `BOUNDED (K=8)` | Proven for every input on which each loop runs at most K times; longer runs are not covered. |
| `TESTED` | No proof. The two versions agreed on at least 50 random runs. |
| `TESTED (...; assumes ...)` | The same, but values that differed were left out of the comparison, and the label says what that rests on. |
| `UNKNOWN` | No proof, and too little could be tested. Nothing is checked. |
| `COUNTEREXAMPLE` | The two versions behave differently, and here is an input that shows it. |
| `FAILED` | The C never got through drdoom's checks or the compiler. |
| `PROVER_BUG` | The prover said "proven", then testing found a difference. A drdoom bug. |

Three places in the code define verdicts:

- `src/drdoom/equiv.py`: what the **prover** answers: `PROVEN`, `BOUNDED`, `COUNTEREXAMPLE`, `UNKNOWN`, `UNSUPPORTED`, `LOOP`.
- `src/drdoom/pipeline.py`: what a **function** ends with: `PROVEN`, `PROVEN_ASSUMING`, `BOUNDED`, `BOUNDED_ASSUMING`, `TESTED`, `UNKNOWN`, `COUNTEREXAMPLE`, `FAILED`, `REFUSED`, `PROVER_BUG`. The two `_ASSUMING` verdicts are always shown with their label, for example `PROVEN (assumes return type int)`.
- `src/drdoom/mcp_server.py`: the plugin's per-function **status**, which is the verdict in lower case plus a few extra states (see the end of this page).

The prover's answers `UNSUPPORTED` and `LOOP` never end a function. They lead to testing, and then to `TESTED` or `UNKNOWN`. You see them in the detail text (`prover UNSUPPORTED (...)`) and in `report.json` under `prover.verdict`.

## What "equivalent" means

*In short:* for every input, the two versions return the same value, make the same calls with the same arguments, leave memory outside their own stack area the same, and crash in the same situations.

*Precisely:* all verdicts that claim a proof (`PROVEN`, `BOUNDED` and their labelled forms) mean the same thing by "equivalent". For every entry state allowed by the [assumptions](trusted-base.md), the original machine code and the recompiled C agree on:

- **The return value.** The whole return register. If the two differ only in bits the declared return type leaves unused, the proof is repeated at that width and the verdict is labelled (see [Labelled verdicts](#labelled-verdicts)). The second result register (RDX, x1) is compared when the C declares a 9 to 16 byte result (an `__int128`, a `_BitInt(65)` to `_BitInt(128)`, a small struct in registers), and also when Ghidra's prototype of the original returns more than 8 bytes: then a narrower C type can at best be proven with a `return type` label. A C type of 8 bytes or less is sent back for repair when callers in the original binary read the second result register after calling the function. With neither, a result wider than the C declares goes unseen in the second register.
- **Every call, in order.** For each call:
  - its target;
  - its argument registers, at 8 bytes. If the callee's own recovered C was proven (not just bounded) and calls nothing, only its declared registers are compared, since its proof bounds what it reads. If the callee has no known prototype (a call through a function pointer, say), registers the calling convention says it can't use are left out (assumption A10), and some others are left out only with a label (the call-model labels below);
  - its stack arguments, at 8 bytes: the declared ones, plus, where nothing declares them, the ones the original stored just above the stack pointer (A11);
  - every byte of memory the callee can see outside the caller's stack area, and, once a callee can reach the caller's frame (A7), the frame bytes it can see;
  - on arm64, x8 (where a function that returns a struct takes the address to fill) is compared only for a callee declared to return a struct; otherwise it is left out with a label;
  - the vector argument registers (XMM0-XMM7, v0-v7) are not compared, since the prover refuses any callee declared with a float. Where the two versions can pass different values in them, the verdict carries the `fargs` label: the callee is taken to read no floating-point argument the recovered C doesn't pass.
- **What a callee returns** is the same in both versions only in the bits its ABI makes it define (the declared width; on Apple arm64, 32 bits for `char` and `short`). The bits above may differ, unless the proof needs them to be zero; then it is labelled.
- **How the function exits** (a return or a tail call) and the return target.
- **The callee-saved registers and the stack pointer** on return.
- **All memory outside the stack window** `[sp - 0x10000, sp)`.

**Crashes count** (`equiv.Differ.parts`). On x86-64 a divide error (`div`/`idiv` by zero or overflow) stops the program. So does a store into the binary's read-only data or code. If one version crashes and the other does not, that is a difference. If both crash, drdoom compares the calls made before the crash and what each callee saw. At a read-only store it does not compare memory afterwards; at a divide error it does. Reads through bad pointers do not crash in the model (assumption A9).

Not compared: scratch registers, the contents of the function's own frame, instruction order, register allocation, names, comments.

Source: `src/drdoom/equiv.py` (module docstring, `Differ`), `src/drdoom/symex.py`.

## Function verdicts

### PROVEN

**Meaning.** The solver found no entry state, under the assumptions, in which the two versions differ. drdoom writes `<name>.c` and a certificate `<name>.smt2` (plus `.original.smt2` and `.lemmas.smt2` when the arithmetic was rewritten, and `.pairs.smt2` when it was proven one pair of paths at a time). After the proof, drdoom ran 200 random inputs on both versions and they agreed.

**Promises.** For every input allowed by the assumptions, the things listed above are equal, for the C **as compiled by this clang with the recorded flags**. A function with loops can also be `PROVEN`, if no input can reach a path that goes past the loop bound (`equiv.check` asks the solver whether the cut paths can be reached).

**Does not promise.**
- Anything outside the assumptions: for example a caller that breaks the calling convention, a callee that breaks it in code past its first branch (calls to code that breaks it earlier are refused, see [trusted-base.md](trusted-base.md#other-facts-the-prover-takes-as-given)), a pointer argument into the callee's own frame, a callee that writes the caller's return address or a saved-register slot (A7), a caller that reads back its undeclared outgoing stack slots (A8), or an instruction Ghidra describes wrongly (A1).
- That a version doesn't crash on a bad pointer where the other doesn't (A9).
- The same behavior under another compiler or other flags, or when the C relies on undefined behavior that clang happens to treat a certain way.
- That the names, types, comments and notes are right.
- What the callees do. The proof treats each callee as an unknown function of what it can see. It says the two versions call it the same way, not what it does.
- Floating-point and vector values (these functions are not proven at all today), timing, concurrency, side channels.
- Frames bigger than 64 KiB.

### PROVEN (assumes ...) and BOUNDED (K=..., assumes ...)

**Meaning.** A proof that needs one or more labelled assumptions, which the solver was not asked to check. Most are about declared types; some are about the calling convention (see [Labelled verdicts](#labelled-verdicts)). The text after `assumes` names each one. See [Labelled verdicts](#labelled-verdicts).

**Promises.** Everything `PROVEN` (or `BOUNDED`) promises, if every named assumption is true.

**Does not promise.** That the named assumptions are true. drdoom checks one of them against the binary: a return-type label is refused when code in the original binary uses more bytes of the result than the type has. When the extra bytes only reach callers outside the binary, the proof is kept with one more label that names the functions they pass through (see the table below).

### BOUNDED

**Meaning.** Proven equal for every input on which neither version runs any single instruction more than K + 1 times. The default K is 8 (`--loop-bound`). The exact text, from `contract.bounded_text`:

> proven for every input on which each loop runs at most 8 iterations (no instruction runs more than 9 times); inputs that loop longer are not covered by the proof

If unrolling the loops makes too many paths (more than 1024 pairs of paths, more than 256 paths, or the 20 000 step limit), drdoom uses a smaller K, down to 1. It tries K, K/2, K/4 and so on, smallest first (1, 2, 4, 8 for the default), and keeps the largest that fits (`equiv._check`). If even K = 1 makes more than 1024 pairs, the query is asked anyway. The verdict reports the K it ended with.

**Promises.** Everything `PROVEN` promises, for inputs inside the bound. For a strlen-like loop with K = 8, that means every string of up to 8 characters. 200 random runs also agree. If those random runs find a difference on an input that goes past the bound, it is a real counterexample and goes back for repair. A difference on an input inside the bound means the prover is wrong: the verdict is `PROVER_BUG`.

**Does not promise.** Anything about longer runs. A vectorized original and a plain-loop rewrite have different loop shapes, so the bound applies to each version separately, and "within the bound" means both are within it.

**When only the recovered C loops.** If the original has no loop where the recovered C runs past K on some inputs, there is no `BOUNDED` verdict: the bound would leave out exactly the inputs the C's own loop picks out, and hide whatever the C does on them. The prover answers `UNKNOWN` (`only the recovered C loops ...`) and the function goes to testing.

### TESTED

**Meaning.** There is no proof. Of 500 random runs on both versions in the Unicorn emulator, none showed a difference, at least 50 ran to completion (`verify.MIN_CONCLUSIVE`), and every floating-point value the function returns or passes was compared. The detail says why there is no proof and how many runs completed, for example `TESTED (no proof; 130/500 random runs completed and agree)`. The `.c` file is written, with no certificate.

Reasons for no proof: the solver ran out of its work budget (`UNKNOWN`); the prover does not model something (`UNSUPPORTED`: floating-point or vector values, an instruction or user operation it does not know or refuses (such as the arm64 LSE atomics and `msr`), a system register it does not model, a call to a function that may return twice (`setjmp`), a call or jump to a cold part or into the middle of a function, a call to code that breaks the calling convention, more than 256 paths, the 20 000 step limit, two frame layouts that differ where a callee can look, a struct returned through a hidden pointer or passed on the stack, Apple arm64 stack or variadic arguments, a call through a function pointer with float or stack arguments, more than 128 undeclared stack-argument slots); only the recovered C loops past the bound (`UNKNOWN`); or loops with `--loop-bound 0` (`LOOP`).

**Promises.** Only that random inputs found no difference. Runs that faulted or ran out of steps are not counted, and `report.json` records why each one said nothing (`fuzz.inconclusive`).

**Does not promise.** Anything about inputs the random generator did not try. It favors small numbers, powers of two, edge values and plausible pointers, but a wrong comparison that triggers on one 64-bit value will pass. Callees are not executed: they return random values, the same in both versions.

**What testing leaves out.** Testing leaves out what the prover leaves out at a call with no known prototype: a register holding what an earlier call left there, the second result register in the cases the `ret2` label covers, and an argument register the original never set past this function's declared parameters (`replay._skip_reason`). It also leaves out a floating-point argument register the original never set, and which NaN a floating-point result is (any two NaNs count as equal). When both versions end in a tail call, no return value is compared.

**Labelled TESTED.** When a value left out this way held different values in the two versions in at least one completed run that agreed, the verdict says what it rests on, like a labelled proof does. For example:

> TESTED (no proof; 500/500 random runs completed and agree; assumes callees with no known signature read no argument register the original leaves untouched past this function's 1 declared parameter(s))

The three call-model cases use the prover's own label texts (`clobber`, `ret2`, `entry`, see [trusted-base.md](trusted-base.md#labels-from-the-call-model)). The other two have their own (`verify.SKIP_LABELS`):

| Key in `fuzz.skipped` | Label text |
|---|---|
| `unset` | callees read no floating-point argument register the original leaves unset (random testing passed a value there in the recovered C only) |
| `nan` | callers don't depend on the sign or payload bits of a NaN result (random testing saw the two versions return NaNs with different bits) |

No label means that nothing left out ever differed. A labelled `TESTED` ranks the same as a plain one in the plugin. The label is in `report.json` (`label`, `assumes`, `fuzz.skipped`, `fuzz.assumes`) and in the plugin's result, whose `next_step` tells the agent to always show the verdict with it.

### UNKNOWN (function verdict)

**Meaning.** There is no proof, and testing could not say enough. It is shown as one of:

- `UNKNOWN (too few test runs: 10/500 completed, 50 needed)`: fewer than 50 of the 500 random runs ran to completion. The detail says why the others said nothing.
- `UNKNOWN (floating-point values not compared)`: the runs agreed, but some floating-point value could not be compared (an x87 `long double`, a float passed on the stack or through a function pointer, or a float that only Ghidra's view of the original has). A run that can't see a value can't vouch for it, so this is **never** `TESTED`, however many runs agreed.
- `UNKNOWN (not checked)`: no run completed.

Each of these can end with the same `; assumes ...` text as a labelled `TESTED`, when a left-out value differed in a run that agreed.

The `.c` file goes to `attempts/<name>.c`, not next to the accepted files.

Do not confuse this with the prover's `UNKNOWN` (the solver ran out of its work budget; the reason is in `prover.reason`). That one leads to testing, and from there to `TESTED` or to this function verdict.

**Promises.** Nothing about equivalence.

### COUNTEREXAMPLE

**Meaning.** The prover (or the random testing) found an input on which the two versions differ, and the model did not fix it within the repair limit. The `.c` goes to `attempts/<name>.c`.

`report.json` keeps the input and the concrete replay in `counterexample`. For a prover counterexample, `replayed` says whether the emulator reproduced it. If not, the feedback to the model says so and tells it to trust the prover's description. A counterexample that does not replay can still be real; it can also be an input the emulator cannot model. On x86-64 a counterexample that needs memory above the 52-bit addresses the emulator can reach is reported as one that can't be replayed, not as "no difference". Assumption A2 allows the stack pointer almost anywhere, so drdoom first asks the solver for a counterexample with the stack where the emulator puts it (`0x7000_0000_0000` to `0x7FFF_FFFF_0000`), and otherwise keeps the solver's own choice (`equiv._friendly_model`).

**Promises.** The solver found this state, and it is allowed by the assumptions. Most of the time a real caller could produce it. Some known false alarms remain on correct code (see [limits.md](limits.md#other-limits)).

**Does not promise.** That the C is useless. It may differ only on a corner case (a divide by zero, a wrap-around).

### FAILED

**Meaning.** drdoom never got a candidate through: the C never built, or never passed drdoom's checks, in four tries, or there was an API error, a schema error, or an internal error. The detail names the last problem.

### REFUSED

**Meaning.** The model declined to write the C (`ScribeRefusal`). CLI only.

### PROVER_BUG

**Meaning.** The prover said `PROVEN`, and then the 200 random runs found a difference. The same holds after `BOUNDED` when the differing input stays within the bound (a difference past the bound is a real counterexample instead). drdoom does not record it as proven. The detail holds the difference. The run prints an error, and `drdoom prove` exits with status 1.

**Promises.** That something in drdoom is wrong, in the prover or in the emulator model. It is not a problem with your C. Please report it.

## Prover answers that do not end a function

| Prover answer | When | Leads to |
|---|---|---|
| `UNKNOWN` | The solver ran out of its work budget (or, rarely, the 30-minute wall-clock backstop fired), every path of one version runs past the loop bound, or only the recovered C loops past the bound | testing: `TESTED` or `UNKNOWN` |
| `UNSUPPORTED` | The code uses something the prover does not model (see TESTED) | testing: `TESTED` or `UNKNOWN` |
| `LOOP` | A loop was found and the loop bound is 0 | testing: `TESTED` or `UNKNOWN` |

## Labelled verdicts

*In short:* a labelled verdict is a proof that holds only if some declared types are right, or some rule of the calling convention holds. The label says which.

*Precisely:* the prover first compares whole registers and leaves nothing out. If that fails, and the only difference is in bits the declared types say are unused, it proves again at the declared widths (the pipeline calls this policy U3). Separately, the prover leaves some comparisons at calls out only on a declaration's word, and keeps such a skip only when the proof needs it. Either way the verdict becomes `PROVEN_ASSUMING` or `BOUNDED_ASSUMING`, always shown with its label, never as plain `PROVEN`. Several labels are joined with `; `.

Labels about declared types:

| Label | Meaning |
|---|---|
| `PROVEN (assumes return type T)` | Callers use only the bits of the return register that type `T` covers. Refused, and sent back for repair, when code in the original binary uses more. |
| `PROVEN (assumes return type T; callers of X use only the low N byte(s) of its result, which depends on this function's result)` | Comes only together with a return-type label. Code in the binary uses no more than `T` covers, but the extra bytes are passed up, as part of the result of `X` (or of several functions: "callers of X, Y use only ... of their results"), to callers outside the binary. Offered only when that is enough for the proof, and only when Ghidra's prototype of each named function returns at most N bytes. Real example, zlib's `deflateInit_`: `PROVEN (assumes return type int; callers of compress, compress2 use only the low 4 byte(s) of their results, which depend on this function's result)`. |
| `PROVEN (assumes argument types of g)` | Callee `g` reads only its declared argument registers and the declared bits of each. |
| `PROVEN (assumes result types of g)` | The bits of `g`'s result above its declared type are zero, as the prototype says. |
| `BOUNDED (K=8, assumes ...)` | The same, for a bounded proof. |

Labels from the call model (`entry`, `ret2`, `site`, `sret`, `x8`, `x8 entry`, `stack`, `fargs`, `clobber`, `result`) appear as their full sentence, for example `PROVEN (assumes callees with no known signature read no argument register the original leaves untouched past this function's 2 declared parameter(s))`. Each one, in plain words, is in [trusted-base.md](trusted-base.md#labels-from-the-call-model).

The certificate of a labelled proof has one `; ASSUMES (not checked): ...` line per place, for example `; ASSUMES (not checked): callers use only bits 0..31 of RAX (return type int)`. A label never disappears on the way up: a caller whose proof relies on a labelled callee gets its own label (`pipeline._assumptions`, `contract.label`).

## Plugin statuses

The plugin's server keeps a status per function (`mcp_server.FunctionState`):

| Status | Meaning |
|---|---|
| `todo` | No attempt yet |
| `proven`, `proven_assuming`, `bounded`, `bounded_assuming`, `tested`, `unknown` | Done. Resubmitting is allowed, but a weaker result never replaces a stronger one (rank: PROVEN, PROVEN_ASSUMING, BOUNDED, BOUNDED_ASSUMING, TESTED, UNKNOWN) |
| `counterexample` | The last attempt differed. Written to `attempts/` |
| `build_error` | clang or lld rejected the C |
| `rejected` | drdoom's checks refused the C (before compiling, or before accepting a proof: a hard-coded address, a return type the original's callers contradict, including one of 8 bytes or less when they read the second result register) |
| `failed` | Internal error (or a restored result whose saved status is not one of the above) |
| `prover_bug` | See `PROVER_BUG` |

Each row also has `verdict_text`, the verdict as it must be shown, with K or the label. A `drdoom_prove` call answers with the verdict, or `COUNTEREXAMPLE`, `BUILD ERROR` or `REJECTED` when the attempt is not done, or `SETUP_ERROR` when the machine can't compile (no clang, no compiler sandbox, a broken header setup), and gives the feedback to fix. A SETUP_ERROR is not counted as an attempt. After 4 attempts, `next` stops pointing at the function. Once a function is done, the `drdoom_prove` result leaves out the declared widths (`signature`) and the prover's path count and time; `report.json` keeps them. Results read back from `report.json` in a later session are shown as "restored, not re-checked". Lists come 50 rows at a time (`offset`, `limit`, `next_offset`), and file paths are relative to `out_dir`.

## Where you see them

- Terminal (CLI): one line per function with the verdict and detail; `--json` for one JSON document.
- `report.json`: per function `verdict`, `detail`, `prover` (`verdict`, `reason`, `paths`, `seconds`, `bound`), `fuzz` (`runs`, `conclusive`, `failure`, `inconclusive`, `float_blind` when a float value was not compared, and `skipped` and `assumes` when a left-out value differed), `counterexample`, `rounds` (what happened at each repair round), `c_file`, `certificate`, `label` and `assumes` (for labelled proofs, and for labelled `TESTED` and `UNKNOWN`), `signature` (declared widths from clang's IR), `abi`. The run as a whole has a `build` record (`drdoom_version`, `clang`, `cflags`, `sandbox`).
- `<name>.c` first line: `/* drdoom: <verdict text>: <what it means>; certificate <name>.smt2. <new name> recovered from <old name> @ <entry>. */`, for example `/* drdoom: BOUNDED (K=8): proven for every input on which each loop runs at most 8 iterations ... */`.
