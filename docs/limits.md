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

One consequence of the build step: recovered code is always built as a Linux ELF object, linked just above the original image. For an Apple arm64 original, drdoom compiles with Apple's rules and then retargets the IR. C that needs Apple's stack-argument rules (a variadic call, or a call or definition with more arguments than registers) is not proven: it falls back to `TESTED` with the reason `Apple arm64 passes these arguments on the stack differently from the build drdoom can make; not proven yet`. Calls through function pointers with float or stack arguments, structs returned through a hidden pointer and big structs passed by value are also not proven yet.

## Loops

drdoom does not prove loops. It proves them **up to a bound**.

- Default K = 8 (`--loop-bound`; the plugin uses the default). Both versions are unrolled until some instruction would run more than K + 1 times, and the longer paths are cut. The verdict is `BOUNDED` and states K. See [verdicts.md](verdicts.md).
- If unrolling makes more than 256 paths, 1024 path pairs, or 20 000 steps, a smaller K is used, down to 1: drdoom tries K, K/2, K/4 and so on, smallest first, and keeps the largest that fits (`equiv._check`).
- `--loop-bound 0`: no loop proofs. Every function with a loop is tested only.
- A loop whose trip count is longer than K on every path gives `UNKNOWN` at the prover and then `TESTED`. Example from the zlib survey: `init_block` zeroes tables of 286, 30 and 19 entries, so every path runs past K = 8.
- A loop with a fixed trip count that always ends within K has no cut paths, and gets a full `PROVEN`.
- Large functions with loops often run out of time before the query is built. In the zlib survey, 12 of 16 x86-64 timeouts were in the feasibility checks of symbolic execution. A state machine in a loop (`inflate`) will not finish at any useful K.
- Loop invariants (a full proof for any trip count) are a roadmap item. There is a design and a prototype in `spike/LOOP-INVARIANTS.md`. Nothing of it is in `src/`.

## Floating point and vectors

*In short:* functions that use `float`, `double` or vector values are never proven today. They are tested, and testing now compares their float results.

**The prover refuses them.** A function whose prototype has a `float`, `double` or vector type is `UNSUPPORTED` before the prover looks at the code (`equiv.check`). The same happens if it calls a function whose prototype has one, if Ghidra's view of the original has one that the C lacks, or if the lifted code contains a floating-point P-code operation (`symex.py`: `floating point (FLOAT_...)`). The check reads clang's compilation of the C (`abi_facts.py`), so a `typedef double real` or a struct holding doubles is caught. In prototype text, every float type name counts: C's and clang's (`_Float16`, `__bf16`, `__fp16`, `__float128`, `__float80`, ...) and Ghidra's (`float2`, `float10`, `float16`, `longdouble`; `cproto.FLOAT_NAMES`), so Ghidra's prototype of the original or a callee's prototype that uses one of them is refused as well. A prototype that disagrees with the C (for example `void` for a function that returns a `double`) is sent back for repair. Integer SIMD code is modelled only for the eight user operations listed in [trusted-base.md](trusted-base.md). Any other one is `UNSUPPORTED`.

**Ghidra's float instructions are fixed or refused** in preparation for float proofs (`src/drdoom/sleigh_fixes.py`, `spike/floats/PLAN.md`). Several float instructions that Ghidra describes wrongly are rewritten to match the chips (arm64 fused multiply-add, which Ghidra rounds twice; arm64 round-to-integral and float-to-integer conversions; arm64 min/max with -0 and NaN; x86-64 scalar float-to-integer conversions). Every other float instruction is checked against a list of instructions verified on real chips, and the rest are refused with a reason: vector and by-element float operations, half precision and x87, VEX scalar float operations, conversions that round by MXCSR, anything that reads or writes MXCSR or the arm64 float control and status registers, and float instructions not yet checked. x86 FMA3/FMA4 fused multiply-add is refused too, because of the planned **strict NaN mode**. A NaN ("not a number") can carry hidden bits, its payload, and two correct-looking versions of a function can give NaNs with different payloads. In strict mode a float proof will mean identical bits, payloads included, so an instruction whose NaN result is not known exactly must be refused rather than guessed; the order in which FMA3 picks among NaN inputs is not yet verified on Intel or AMD hardware. A relaxed mode ("all NaNs count as equal", stated as an assumption) is planned as an option (`spike/floats/PLAN.md`). These fixes all assume round-to-nearest-even and the default float control settings.

**Testing compares float results.** In random testing, a float or double result in a vector register (XMM0, v0) and the float arguments passed to each direct callee are compared. Testing is not strict about NaNs: two NaNs count as equal whatever their payloads, because C doesn't fix them and the emulator does not always pick the same NaN as the chip. When two NaN results did differ in their bits, the verdict carries the label `callers don't depend on the sign or payload bits of a NaN result ...` ([verdicts.md](verdicts.md#tested)). If a float value can't be compared (an x87 `long double`, a float passed on the stack or through a function pointer, a float that only Ghidra's view of the original has), the function ends as `UNKNOWN (floating-point values not compared)`, never `TESTED`. Before this change, a wrong `double` result could end as `TESTED` (`spike/measure-2026-12-23/LZMA-FRESH.md`, alarm 1).

## What falls back to TESTED

When there is no proof, drdoom runs 500 random inputs on both versions. If none differs and at least 50 ran to completion, the verdict is `TESTED`. If fewer than 50 completed, nothing much was tested, and the function ends as `UNKNOWN`. These cases lead there:

| Cause | Prover answer | Example text in the detail |
|---|---|---|
| Solver ran out of its work budget | `UNKNOWN` | `prover UNKNOWN (...)` |
| Every path of one version runs past the loop bound | `UNKNOWN` | |
| Only the recovered C loops past the bound, where the original has no loop | `UNKNOWN` | `only the recovered C loops ...` |
| Float, double or vector in the prototype, or in a callee's | `UNSUPPORTED` | `the prototype has floating-point or vector values` |
| A float instruction drdoom refuses (see above) | `UNSUPPORTED` | `CALLOTHER drdoom_refused: ...` |
| An arm64 LSE atomic (`LDADD`, `SWP`, `CAS`, ...), `RMIF` or `msr` | `UNSUPPORTED` | `CALLOTHER drdoom_refused: ...` |
| A read of a system register the prover doesn't model (a counter, an id, arm64 `nzcv` as a whole) | `UNSUPPORTED` | `reads ..., a system register the prover does not model ...` |
| A call to a function that may return twice (`setjmp`, `sigsetjmp`, `vfork`, `getcontext`, ...) | `UNSUPPORTED` | `... may return twice ...` |
| A call or jump to a cold part of a function (`f.cold`) or into a function past its entry | `UNSUPPORTED` | `call N to ...: ... is the cold part of a function ...`, `the target is inside ...` |
| A call to code that breaks the C calling convention before its first branch (LLVM's outlined fragments, say) | `UNSUPPORTED` | `call N to ...: the callee ... breaks the C calling convention ...` |
| An instruction that cannot be lifted, or a user operation drdoom has no model for | `UNSUPPORTED` | `CALLOTHER ...`, `cannot lift instruction at ...` |
| More than 256 paths, or more than 20 000 steps | `UNSUPPORTED` | `more than 256 paths`, `step limit reached` |
| The two versions lay out the frame differently where a callee can look (passed pointers, frame size, saved registers at different places) | `UNSUPPORTED` | `frame layout ...` |
| An indirect jump the solver cannot bound, or a jump table it cannot enumerate | `UNSUPPORTED` | `unbounded indirect jump` |
| The executor reaches an address that is not in the function's own bytes | `UNSUPPORTED` | `jump outside the function to ...` |
| Apple arm64 stack arguments | `UNSUPPORTED` | see above |
| A call that may pass more than 128 undeclared stack-argument slots | `UNSUPPORTED` | `a call may pass more than 128 undeclared stack-argument slots ...` |
| `--loop-bound 0` and a loop | `LOOP` | `back edge to ...` |

Out-parameters and local buffers (`int v; if (get(&v)) return v;`) are proven when both versions lay out the frame alike where the callee can look (assumption A7, [trusted-base.md](trusted-base.md)).

If fewer than 50 random runs complete (for example, every run faults), or a float value could not be compared, the function ends as `UNKNOWN`.

## Other limits

- **Frame size.** The stack window is 64 KiB. A bigger frame is not modelled.
- **Declared types.** A plain `PROVEN` compares whole registers. A verdict that needs the declared widths is labelled. See [verdicts.md](verdicts.md#labelled-verdicts).
- **Calls with no known prototype** (calls through a function pointer, say). Argument registers that only hold leftovers (a register the original never set, or one an earlier call left behind) are no longer compared, and where the recovered C gives the function-pointer type, only the arguments that type declares are compared. Each of these skips appears in the verdict as a label when the proof needs it ([trusted-base.md](trusted-base.md#labels-from-the-call-model)). False counterexamples on correct code remain: the December 23 liblzma re-measure (taken before these changes landed) found several "call N argument 0" counterexamples that did not replay.
- **Calls that never return** (`exit`, `abort`, an error helper that ends in one). drdoom can detect them (`noreturn.py`), but only the checks on the return type (`void`, and the return-type label) use that today. The prover treats every call as one that returns, so a function whose code ends right after such a call can end as `UNSUPPORTED` (`jump outside the function`). Ending a path at such a call is designed (`spike/noreturn/DESIGN.md`), not built.
- **Hard queries.** Functions with long store chains (struct copies, many `s->field` updates) can run out of the solver's work budget, with symbolic execution finished.
- **Size limits** (hostile or just large input): files over 512 MiB, zero-fill over 256 MiB per segment, segments over 1 GiB, C over 256 KiB, Ghidra over an hour, and `drdoom prove` over 200 functions. See [security.md](security.md).
- **Whole programs.** `drdoom conquer` is not wired. `drdoom prove` handles each function by itself, callees first.
- **Pragmas.** Recovered C can't use any pragma, including `#pragma clang loop` and `#pragma pack`; the word is refused even in comments.
- **What else recovered C can't use.** Attributes in any spelling (`__attribute__`, `__declspec`, `[[...]]`), vector types, atomic builtins, `##` (even in a comment or string), and headers other than `<stdint.h>`, `<stddef.h>` and `<stdbool.h>`. It is compiled as C17 with GNU extensions (`-std=gnu17`), so C23-only syntax fails to build. Each struct field the code uses needs a `_Static_assert(offsetof(...) == ...)`. See [security.md](security.md#before-the-c-is-compiled-scribecheck-run-by-pipelinelint).
- **Hard-coded addresses.** Recovered C can't write an address of the original as a plain number when the original reaches it relative to its own code; it must name the symbol or global ([how-it-works.md](how-it-works.md), step 3). On arm64 this covers any address the C computes, however it is written. The other way round, when the original uses an address as a plain number, the C must write the number too, not a symbol.
- **Results of 9 to 16 bytes.** A C return type of 8 bytes or less is sent back when callers in the binary read the second result register (RDX, x1) after the call. When Ghidra's prototype of the original returns more than 8 bytes, a narrower C type is proven at best with a `return type` label.
- **Atomics.** Recovered C can't use atomic builtins, and arm64 LSE atomic instructions in the original are refused, so functions built on atomics are tested only.
- **Recursion.** A function that calls itself gets a false counterexample today: the prover compares the two recursive call targets as raw addresses, and they differ (`spike/review/RECURSION-CX.md`, which also explains why the obvious fix is not sound on its own).
- **-O0 binaries** prove much less often than -O2 (fresh corpus, December 23: 17 of 58 functions proven or bounded at -O0, 33 of 58 at -O2). Most -O0 counterexamples on true source are a known tail-call gap.
- **Memory faults.** A load or store through a bad pointer is not a crash in the model; only x86 divide errors and stores into read-only memory are (assumption A9).

## Measured coverage

*In short:* with the real source code standing in for the model's C (so the C is right by construction), the prover proves or bounds about half of the functions of zlib and liblzma, but only around a tenth to a fifth of their code by size: almost all proofs are of short functions.

All numbers below measure the **prover**, not a model: no model wrote any C. They are a ceiling for what a model could get, not a score. They were taken on December 23, on `main` before the afternoon's prover changes (Part B, the A6 and A7 changes, address literals), so they are already slightly out of date. BOUNDED is never counted as PROVEN below.

### zlib 1.3.1 (`spike/measure-2026-12-23/RESULTS.md`, on `main` at `c46cc83`)

zlib's own source, preprocessed and edited per function, was the "recovered C". Each function was recompiled pinned to the original's addresses and proven with `verify.Pair.prove()`, then checked concretely. The binaries are 78 zlib functions each, built with `-O2` (vectorization on), one arm64 Mach-O dylib and one x86-64 ELF. The harness stopped each function after 300 s.

| Verdict | arm64 Mach-O: functions | x86-64 ELF: functions |
|---|---:|---:|
| `PROVEN` | 25 | 29 |
| `BOUNDED` | 9 | 9 |
| `COUNTEREXAMPLE` (false, on correct code) | 5 | 7 |
| `UNKNOWN` | 15 | 13 |
| `UNSUPPORTED` | 15 | 13 |
| Stopped at 300 s | 9 | 7 |
| **Total** | **78** | **78** |

`PROVEN` plus `BOUNDED` is 34 and 38 functions of 78: about 8% and 11% of the code by size. `PROVEN` is unchanged from the December 22 survey (the same functions). Many big functions that used to time out now end with a reason (`UNSUPPORTED`: step limit, more than 256 paths, or a new deliberate refusal when a pointer into the frame is stored where a callee can read it). False counterexamples fell from 12 to 5 (arm64) and 9 to 7 (x86-64). Some `BOUNDED` and `UNKNOWN` results depended on machine load, because the harness then used a 60 s wall-clock limit; the harnesses no longer set one by default.

### liblzma 5.4.7 (`spike/measure-2026-12-23/LZMA-FRESH.md`, on `main` at `ceec6a1`, x86-64)

The same 30% sample of 85 functions as the earlier survey, prover only: 35 `PROVEN` (unchanged), 4 `BOUNDED`, 13 false `COUNTEREXAMPLE` (up from 5, most of them "call N argument 0" with no replay), 7 `UNKNOWN`, 17 `UNSUPPORTED`, 8 timeouts, 1 build error.

Through the whole pipeline with the true source (84 functions, another 30% sample): 29 `PROVEN`, 11 `PROVEN (assumes ...)`, 1 `BOUNDED` (K=2), 7 `TESTED`, 6 false `COUNTEREXAMPLE`, 2 `UNKNOWN`, 1 `UNSUPPORTED`, and 27 with no verdict (stopped by the harness, or refused by drdoom's own checks on the source). The proven ones cover 19% of the sample's bytes.

### Fresh code (`spike/measure-2026-12-23/LZMA-FRESH.md`, x86-64)

58 functions from code written after mid-2026 (lower risk that a model has seen it, never zero), true source, `-O2`: 16 `PROVEN`, 17 `BOUNDED` (11 of them at K=8), 3 false `COUNTEREXAMPLE`, 8 `UNKNOWN`, 10 `UNSUPPORTED`, 3 timeouts, 1 crash (out of memory). At `-Os`, 35 of 58 were proven or bounded; at `-O0`, 17.

### Deliberately broken code (`spike/measure-2026-12-23/RESULTS.md`, `LZMA-FRESH.md`)

623 broken copies of zlib functions, prover only: 42 `PROVEN`, all checked by hand and all really equivalent (36 compile to the same machine code as the correct version); 54 `BOUNDED`, of which 40 are really wrong but only on inputs past the loop bound, which the bound does not cover; 490 rejected with a counterexample; 37 gave no answer. No wrong `PROVEN`.

Through the whole pipeline, broken versions of zlib, liblzma and fresh-corpus functions gave no `PROVEN` and no `BOUNDED`. Two ended as `TESTED`: a function returning a `double`, whose float result testing did not compare at the time (fixed since: see [Floating point and vectors](#floating-point-and-vectors)), and one liblzma function where most random runs were inconclusive (not diagnosed).

### Model quality

Nothing here measures how often a model gets a function right in a few rounds. The README says no benchmarks have been run, and that is still true for models. `spike/launch/READINESS.md` records three headless plugin runs on the 13-function test binary (arm64 and x86-64); there is no model run on zlib, liblzma or the fresh corpus yet.
