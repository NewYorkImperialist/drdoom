# Limits

What drdoom can and cannot do today. Facts come from the code unless a measurement is cited.

## Targets

| Format | Architecture | State |
|---|---|---|
| ELF | x86-64 | Supported. Used in the tests (`x86_64-elf`) and the examples. |
| ELF | AArch64 (Linux) | Supported (Linux AAPCS64). Used in tests (`aarch64-elf`). |
| Mach-O | AArch64 (Apple) | Supported, with Apple's calling rules. Tests need macOS and are skipped elsewhere. I could not run them. |
| Mach-O | x86-64 | The loader accepts it and treats it as the System V convention (`contract.abi_of`). No test builds one. Not verified. |
| anything else | | Refused: "unsupported binary architecture" (for example 32-bit x86 or ARM) or "not an ELF or Mach-O binary" (for example PE files). |

The README marks x86-64 ELF and AArch64 Mach-O as "in development". Fat Mach-O files: only the first slice is read (`binfmt.load`). Operating systems for running drdoom: macOS and Linux ([install.md](install.md)).

One consequence of the build step: recovered code is always built as a Linux ELF object, linked just above the original image. For an Apple arm64 original, drdoom compiles with Apple's rules and then retargets the IR. C that needs Apple's stack-argument rules (a variadic call, or a call or definition with more arguments than registers) is not proven: it falls back to `TESTED` with the reason `Apple arm64 passes these arguments on the stack differently from the build drdoom can make; not proven yet`.

## Loops

drdoom does not prove loops. It proves them **up to a bound**.

- Default K = 8 (`--loop-bound`; the plugin uses the default). Both versions are unrolled until some instruction would run more than K + 1 times, and the longer paths are cut. The verdict is `BOUNDED` and states K. See [verdicts.md](verdicts.md).
- If unrolling makes more than 256 paths, 1024 path pairs, or 20 000 steps, K is halved and the check retried, down to 1.
- `--loop-bound 0`: no loop proofs. Every function with a loop is tested only.
- A loop whose trip count is longer than K on every path gives `UNKNOWN` at the prover and then `TESTED`. Example from the zlib survey: `init_block` zeroes tables of 286, 30 and 19 entries, so every path runs past K = 8.
- A loop with a fixed trip count that always ends within K has no cut paths, and gets a full `PROVEN`.
- Large functions with loops often run out of time before the query is built. In the zlib survey, 12 of 16 x86-64 timeouts were in the feasibility checks of symbolic execution. A state machine in a loop (`inflate`) will not finish at any useful K.
- Loop invariants (a full proof for any trip count) are a roadmap item. There is a design and a prototype in `spike/LOOP-INVARIANTS.md`. Nothing of it is in `src/`.

## Floating point and vectors

A function whose prototype has `float`, `double` or a vector type is not proven. `equiv.check` returns `UNSUPPORTED` before looking at the code. The same happens if it calls a function whose prototype has one, or if the lifted code contains a floating-point P-code operation (`symex.py`: `floating point (FLOAT_...)`). Integer SIMD code is modelled only for the eight user operations listed in [trusted-base.md](trusted-base.md). Any other one is `UNSUPPORTED`.

The check is on the **prototype text** the model wrote, not on the C. A `typedef double real`, a struct holding doubles, or a wrong `void` prototype for a function that returns a double can get past it (`spike/review/PROVER-REVIEW.md`, I did not re-test this).

## What falls back to TESTED

When there is no proof, drdoom runs 500 random inputs on both versions. If they agree, the verdict is `TESTED`. These cases lead there:

| Cause | Prover answer | Example text in the detail |
|---|---|---|
| Solver timeout (60 s) | `UNKNOWN` | `prover UNKNOWN (` + Z3's reason + `)` |
| Every path of one version runs past the loop bound | `UNKNOWN` | |
| Float, double or vector in the prototype, or in a callee's | `UNSUPPORTED` | `the prototype has floating-point or vector values` |
| An instruction that cannot be lifted, or a user operation drdoom has no model for | `UNSUPPORTED` | `CALLOTHER ...`, `cannot lift instruction at ...` |
| More than 256 paths, or more than 20 000 steps | `UNSUPPORTED` | `more than 256 paths`, `step limit reached` |
| A pointer into the function's own frame passed to a callee (an out-parameter, a local buffer), or stored where a callee can read it | `UNSUPPORTED` | `call 0 passes argument 0, a pointer into this function's own stack frame ...` |
| An indirect jump the solver cannot bound, or a jump table it cannot enumerate | `UNSUPPORTED` | `unbounded indirect jump` |
| The executor reaches an address that is not in the function's own bytes | `UNSUPPORTED` | `jump outside the function to ...` |
| Apple arm64 stack arguments | `UNSUPPORTED` | see above |
| `--loop-bound 0` and a loop | `LOOP` | `back edge to ...` |

The out-parameter case is common. `int v; if (get(&v)) return v;` is not proven today.

If every random run faults, nothing was tested, and the function ends as `UNKNOWN`.

## Other limits

- **Frame size.** The stack window is 64 KiB. A bigger frame is not modelled.
- **Prototype widths.** Return values and arguments are compared at the widths the model declared. See [verdicts.md](verdicts.md), PROVEN.
- **Indirect calls.** A call through a function pointer has no recovered prototype. drdoom compares all six (x86-64) or eight (arm64) argument registers, and the unused ones can differ between the two versions. The zlib survey saw this give counterexamples that did not replay. I did not re-check it on this commit.
- **Hard queries.** Functions with long store chains (struct copies, many `s->field` updates) can time out in Z3, with symbolic execution finished.
- **Size limits** (hostile or just large input): files over 512 MiB, zero-fill over 256 MiB per segment, segments over 1 GiB, C over 256 KiB, Ghidra over an hour, and `drdoom prove` over 200 functions. See [security.md](security.md).
- **Whole programs.** `drdoom conquer` is not wired. `drdoom prove` handles each function by itself, callees first.

## Measured coverage

### zlib 1.3.1 (`spike/zlib/SURVEY.md`)

How it was measured: zlib's own source, preprocessed and edited per function, was the "recovered C". There was no model, so the C is correct by construction, and the survey measures the prover and not the model. Each function was recompiled pinned to the original's addresses and proven with `verify.Pair.prove()`, then checked concretely: counterexamples replayed, everything else fuzzed (50 runs; 25 if not proven). The binaries are 78 zlib functions each, built with `-O2` (vectorization on), one arm64 Mach-O dylib and one x86-64 ELF. Limits: 60 s per query, 300 s per function.

| Verdict | arm64 Mach-O: functions | x86-64 ELF: functions |
|---|---:|---:|
| `PROVEN` | 25 | 29 |
| `BOUNDED` | 10 | 9 |
| `COUNTEREXAMPLE` | 12 | 9 |
| `UNKNOWN` | 7 | 11 |
| `UNSUPPORTED` | 4 | 4 |
| Timed out (300 s) | 20 | 16 |
| **Total** | **78** | **78** |

`PROVEN` plus `BOUNDED` is 35 and 38 functions of 78, which is about 10% and 12% of the code **by size**. Of the functions of at most 400 bytes, 34 of 55 (arm64) and 37 of 53 (x86-64) were proven or bounded. Of the 21 functions over 500 bytes on each target, only `adler32_z` was bounded. `deflate`, `inflate`, `inflate_fast`, `inflate_table`, the `deflate_*` strategies, `trees.c`, `longest_match` and `fill_window` were not proven.

Fuzzing found no difference on any `PROVEN` or `BOUNDED` function.

All 21 counterexamples had a cause on the prover's side, not a wrong recompilation: a pointer into the function's own frame (14), arguments of indirect calls (3), stores into read-only memory (3), and overlapping objects of different types (1). Several of those causes have since been addressed in the code: the "pointers loaded from memory are not into the frame" assumption (A6) and "stores into read-only memory crash" are in the current code. Others (indirect calls) are not known to be.

**These numbers are old.** The survey was written on 2026-12-22 against an earlier version of the prover, and the code has changed since in both directions: some counterexamples are gone, and later soundness fixes turn some earlier proofs into `UNSUPPORTED` (the independent review measured 3 lost proofs out of 38 on x86-64 for one such check, and expected larger losses on ordinary code). I did not re-run the survey here: it downloads zlib's source and takes minutes to hours. The survey was also done on the maintainer's machines (arm64 Mach-O needs macOS).

### liblzma

**There is no measurement.** The README's roadmap lists "Benchmarks on zlib and liblzma", and `spike/EVALUATION-PLAN.md` plans them, but the file `spike/lzma/SURVEY.md` does not exist in the repository, and no liblzma numbers are anywhere in `spike/`. Do not quote any.

### Model quality

Nothing here measures how often a model gets a function right in a few rounds. The zlib survey did not use a model, and `spike/rd11/CORPUS.md` only prepares test material ("No LLM or prover was run"). The README says no benchmarks have been run.
