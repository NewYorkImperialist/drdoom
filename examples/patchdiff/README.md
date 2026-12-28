# Patch diff: what did a security fix change?

## In plain words

[cJSON](https://github.com/DaveGamble/cJSON) is a small C library for reading and writing JSON. Its
release 1.7.18 (May 2024) fixed a crash, CVE-2024-31755: `cJSON_SetValuestring(item, NULL)`
called `strlen` on the null pointer. The fix is one line in `cJSON_SetValuestring`:

```diff
-    if (object->valuestring == NULL)
+    if (object->valuestring == NULL || valuestring == NULL)
```

When all you have is the machine code, the questions are: which functions did the update change,
and what input shows each change? Comparing bytes is a rough first answer. We built both releases (each build has 103 functions:
cJSON's 89 and 14 stand-ins for C library functions, see below). On x86-64, 54 of cJSON's 89
functions have different bytes, and on arm64, 10 (`demo.py` prints these counts, as "of 103").
On x86-64 that is mostly because code moved and the addresses in it changed: comparing the
compiled x86-64 object files with the targets of jumps and calls left out (a one-off check, not
part of the demo) narrows it to 4 functions: `cJSON_Delete`, `cJSON_SetValuestring`,
`cJSON_Version` and `parse_object`. On arm64, a similar one-off check with addresses left out
still leaves 5 of the 10. That still doesn't say whether a difference in the code changes
what a function does, or on which input.

This demo asks DrDoom about behaviour instead. For each function, DrDoom gets the 1.7.18 machine
code as the original and the function's 1.7.17 source as the C to check, and asks the solver
whether any input makes them behave differently:

- **PROVEN** means no input does: the update didn't change what this function does. We checked
  three functions whose source didn't change. All three are PROVEN on both targets, including
  `cJSON_SetNumberHelper` on x86-64, whose bytes differ between the two builds.
- **COUNTEREXAMPLE** means one does, and DrDoom gives it. For `cJSON_SetValuestring`, the input
  it found is `valuestring = NULL`, with `object` a string item whose own text isn't NULL. On that
  input the 1.7.18 machine code returns NULL without calling anything, and the 1.7.17 source calls
  `strlen(NULL)`. That is the case the fix is about, found from the code alone. DrDoom then ran both
  versions on that input in its emulator and saw the same difference.

In a real use, the C would be what DrDoom recovered from the old binary. Here it is the published
1.7.17 source, so that anyone can rebuild the demo without an API key.

On an arm64 Mac the demo also calls `cJSON_SetValuestring` in the two arm64 builds directly, on a
string item holding `"apple"`. With `"pie"`, both return `"pie"`. With NULL, the 1.7.17 build
crashes (SIGSEGV, reading address 0 in the build's stand-in `strlen`, see "The C library"
below) and the 1.7.18 build returns NULL.

## Reproduce it

From a checkout (no Ghidra needed):

```sh
uv run python examples/patchdiff/demo.py      # the whole demo, live
```

It builds both releases for both targets, runs everything above and prints the times: 80 to
145 seconds in all here (see below). `--target x86_64-elf` runs one target only. It needs clang and ld.lld, plus macOS with Xcode for the arm64 half (on Linux it
runs the x86-64 half). To check the files in this folder instead, with nothing but z3 (or `uv run z3` in a checkout):

```sh
z3 examples/patchdiff/x86_64/cJSON_SetNumberHelper/cJSON_SetNumberHelper.smt2        # unsat: proven equal
z3 examples/patchdiff/x86_64/cJSON_SetValuestring/cJSON_SetValuestring.query.smt2    # sat: they differ
```

## Real output

One run of `uv run python examples/patchdiff/demo.py` on this machine, as printed (long lines
are cut by the demo itself, with `...`):

```
examples/patchdiff: cJSON 1.7.18 fixed CVE-2024-31755 in cJSON_SetValuestring.
Each line checks a function's 1.7.17 source against its 1.7.18 machine code. PROVEN: the release didn't change
what it does. COUNTEREXAMPLE: it did, and the input shows how.

x86-64 ELF  (bytes: 54 of 103 functions differ between the two builds)
  cJSON_DetachItemViaPointer  source same     bytes same    PROVEN  (proof 2.6 s, whole check 5.7 s)
      z3 command on the certificate: unsat
  cJSON_GetStringValue        source same     bytes same    PROVEN  (proof 1.3 s, whole check 4.9 s)
      z3 command on the certificate: unsat
  cJSON_SetNumberHelper       source same     bytes differ  PROVEN  (proof 2.4 s, whole check 6.3 s)
      z3 command on the certificate: unsat
  cJSON_SetValuestring        source changed  bytes differ  COUNTEREXAMPLE  (proof 14.2 s, whole check 17.6 s)
      input: valuestring = 0x0 (NULL); object = 0xa000, an item of type 0x10 (cJSON_String) whose own valuestring is 0x4420a0473426242
      1.7.18 machine code: calls nothing; returns 0x0
      1.7.17 source     : calls strlen(NULL) first (1 more call after it); returns 0x0
      emulator replay: calls: original [], recovered [('0x201750', (0, 0, 2, 1, 1, 1)), ('0x201750', (0, 3762111176925212108, 12202453833366815551, 2579306068898739604, 1797710005688995630, 13276608670128982432))] ...
    random testing alone, 2,000 runs on the same pair ... a difference at run 2 (valuestring = 0xf, not NULL, so not the fix's case)   (0.1 s)
      both make the same calls; they differ only in argument 4 (RCX) of call 6 of 6, a call through a function pointer
      calls: original [('0x201750', (15, 15, 32767, 16, 16, 272)), ('0x201750', (1470808893250749580, 15959009098940846186, 5985894962748146119, 16997352006324575966, 11818716212351696265, 17002515805287900 ...
  native run: not possible here (an x86-64 Linux program on a Mac); the emulator replay above is the run

arm64 Mach-O  (bytes: 10 of 103 functions differ between the two builds)
  cJSON_DetachItemViaPointer  source same     bytes same    PROVEN  (proof 1.9 s, whole check 6.2 s)
      z3 command on the certificate: unsat
  cJSON_GetStringValue        source same     bytes same    PROVEN  (proof 0.9 s, whole check 4.7 s)
      z3 command on the certificate: unsat
  cJSON_SetNumberHelper       source same     bytes same    PROVEN  (proof 1.5 s, whole check 6.8 s)
      z3 command on the certificate: unsat
  cJSON_SetValuestring        source changed  bytes differ  COUNTEREXAMPLE  (proof 14.9 s, whole check 19.3 s)
      input: valuestring = 0x0 (NULL); object = 0xfff0, an item of type 0x10 (cJSON_String) whose own valuestring is 0x2020404000840180
      1.7.18 machine code: calls nothing; returns 0x0
      1.7.17 source     : calls strlen(NULL) first (2 more calls after it); returns 0x2020404000840180
      emulator replay: return value: original 0x0, recovered 0x2020404000840180; calls: original [], recovered [('0x440', (0, 0, 1, 2, 1, 1, 1, 1)), ('0x440', (2314920852099170688, 2579306068898739604, 12202453833366815551, ...
    random testing alone, 2,000 runs on the same pair ... a difference at run 198 (valuestring = NULL: the same case)   (1.6 s)
      return value: original 0x0, recovered 0x67b762bdfce; calls: original [], recovered [('0x440', (0, 0, 18446744073709551615, 1, 9223372036854775807, 9223372036854775807, 18446744073709550938, 613)), ('0 ...
  native run of cJSON_SetValuestring(item, value) in both arm64 builds, item holding "apple"
    value = "pie"  1.7.17: returned "pie"       1.7.18: returned "pie"
    value = NULL   1.7.17: crashed (SIGSEGV)    1.7.18: returned NULL

Summary (84 s in all)
  x86-64 ELF    PROVEN unchanged: 3 of 3. cJSON_SetValuestring: COUNTEREXAMPLE, valuestring = 0x0, in 14.2 s. Random testing: stopped at run 2 on a difference that isn't the fix's case
  arm64 Mach-O  PROVEN unchanged: 3 of 3. cJSON_SetValuestring: COUNTEREXAMPLE, valuestring = 0x0, in 14.9 s. Random testing: the NULL input at run 198
```

### Times measured on this machine

An M1 MacBook Pro with 8 GB of RAM, macOS 15.6, with other jobs running (a test suite). Ranges
over three runs of `demo.py`:

| | x86-64 ELF | arm64 Mach-O |
|---|---|---|
| An unchanged function: the proof step (ends in PROVEN) | 1.3 to 4.1 s | 0.7 to 2.4 s |
| An unchanged function: DrDoom's whole check (recompiling the C, proof, 200-run cross-check) | 4.9 to 11.4 s | 3.7 to 10.0 s |
| `cJSON_SetValuestring`: the proof step (ends in COUNTEREXAMPLE) | 11.9 to 24.7 s | 13.5 to 32.8 s |
| `cJSON_SetValuestring`: DrDoom's whole check (recompiling the C, proof, replay) | 15.1 to 30.1 s | 17.3 to 41.3 s |
| Random testing on `cJSON_SetValuestring`, to its first difference | 0.0 to 0.1 s (run 2) | 1.2 to 2.4 s (run 198) |

The whole demo, both targets and the builds included, took 80 to 145 seconds.

## What random testing said

`demo.py` also runs DrDoom's random testing alone (`verify.Pair.fuzz`, the testing the pipeline
falls back on when it has no proof) on `cJSON_SetValuestring`, for up to 2,000 runs. It stops at
the first difference.

- **arm64: it found the NULL input, at run 198.** Random testing tries 0 among its edge values, so this bug is
  easy to hit at random. We don't claim that the solver found something testing couldn't.
- **x86-64: it stopped at run 2, on a false alarm.** In that run both versions make the same six
  calls, and they differ only in the fourth argument register (RCX) of the last one, a call
  through a function pointer (`global_hooks.deallocate`, which takes one argument). Random
  testing doesn't know what a function pointer's target reads, so it compares every argument
  register there. (The 1.7.18 code happens to leave the item's address in RCX; the 1.7.17 C
  leaves something else.) The prover doesn't count this: at a call through a pointer it compares
  the arguments the C's pointer type declares (here one), and leaves the other argument
  registers out of the question from the start, recording that as a labelled assumption of any
  proof ("site"). So an RCX-only difference there is not a COUNTEREXAMPLE. The COUNTEREXAMPLE
  above differs in the number of calls. `valuestring` was 0xf in that run, so it isn't the fix's case. Because it stops
  at the first difference, it didn't get to the NULL input on this target.

What random testing can't give is the other half: a proof that the three unchanged functions
behave the same on every input.

## What is confirmed about the CVE

Checked on 2026-12-26 against these primary sources:

- The NVD entry for [CVE-2024-31755](https://nvd.nist.gov/vuln/detail/CVE-2024-31755) says:
  "cJSON v1.7.17 was discovered to contain a segmentation violation, which can trigger through the
  second parameter of function cJSON_SetValuestring at cJSON.c." It lists cJSON 1.7.17 as affected
  and points to issue [#839](https://github.com/DaveGamble/cJSON/issues/839). The GitHub advisory
  [GHSA-5g69-hr8r-x577](https://github.com/advisories/GHSA-5g69-hr8r-x577) says the same.
- Issue #839 reports that `cJSON_SetValuestring(item, NULL)` crashes in `strlen`, with a two-line
  proof of concept: `cJSON *item = cJSON_CreateString("apple"); cJSON_SetValuestring(item, NULL);`.
- Pull request [#840](https://github.com/DaveGamble/cJSON/pull/840), "Add NULL check to
  cJSON_SetValuestring()", fixes #839. It was merged as commit
  [`7e4d5dab`](https://github.com/DaveGamble/cJSON/commit/7e4d5dabe7a9b754c601f214e65b544e67ba9f59),
  the one-line change above, which is between the v1.7.17 and v1.7.18 tags.
- The v1.7.18 release notes list "Add NULL check to cJSON_SetValuestring()(CVE-2024-31755), see
  #839 and #840".

So it is confirmed that the change DrDoom found in `cJSON_SetValuestring` is the fix for
CVE-2024-31755. Not confirmed: we didn't check that the CVE can be reached through cJSON's own
parsing of JSON text. The report calls the function directly. The NVD page shows a severity score of
7.6 (CVSS 3.1); it is CISA-ADP's score, not NVD's own (NVD gives none), and we didn't evaluate
it.

## What this shows, and what it doesn't

- It shows DrDoom separating the functions an update left alone (PROVEN, with a certificate
  anyone can re-check) from one it changed, and handing back the input that shows the change.
- We picked four functions, knowing which one the fix touched. 1.7.18 also changed the source of
  `cJSON_Delete`, `cJSON_free`, `parse_string`, `print`, `cJSON_PrintBuffered` and `parse_object`
  (where it fixed a heap buffer overflow, pull request
  [#852](https://github.com/DaveGamble/cJSON/pull/852)), and `cJSON_Version` returns a different
  string (its own text is the same; `CJSON_VERSION_PATCH` in `cJSON.h` went from 17 to 18). We
  didn't run DrDoom on those. Checking every function of a library is a different job:
  DrDoom's limits apply to each (loops are proven up to a bound, some code is not supported; see
  [Known gaps](../../docs/known-gaps.md)). We did try `cJSON_free`, whose last instruction jumps
  through a function pointer the caller set: the 1.7.17 source against the 1.7.18 machine code is
  PROVEN on arm64 and x86-64 (DrDoom compares that jump as a tail call).
- A COUNTEREXAMPLE says the C and the machine code differ. If the C were a bad transcription of
  the old version, it would say that too. Here the C is the 1.7.17 source itself, and the
  difference is exactly the line the fix changed. We also tried to rule that out formally, on x86-64:
  proving the 1.7.17 C (with its header and macros) equal to the 1.7.17 machine code of
  `cJSON_SetValuestring`, and, the same way, the 1.7.18 source equal to the 1.7.18 machine code.
  Neither was proven: in both, the solver used up its work budget (after about 6 and 3.5 minutes
  here) with no counterexample found, and the verdict was TESTED (480 and 470 of 500 random runs
  agree). These checks are not part of the demo, and TESTED is not a proof. The native arm64 run
  above is a check on the two real builds, independent of our C.
- Not new as an idea: binary diffing tools exist. What DrDoom adds is a proof for each function it
  calls unchanged, and a replayed input for each one it finds changed, when the solver finishes.

## How the demo is built

- **The originals.** [`source/`](source/) holds `cJSON.c`, `cJSON.h` and `LICENSE` of each release,
  unchanged, from the v1.7.17 and v1.7.18 tags of the official repository (MIT licence). The demo
  builds each release as one file, `cJSON.c` with `cJSON.h` pasted in, with clang `-O2`, the way
  DrDoom's tests build real targets: a static x86-64 Linux ELF and an arm64 Mach-O dylib.
- **The C library.** This Mac has no Linux C library to link the x86-64 build with, so both builds
  use [`source/libc.h`](source/libc.h) instead of `<string.h>`, `<stdlib.h>` and the rest: the
  declarations cJSON needs, and placeholder definitions (weak, so the compiler treats calls to them
  as calls to unknown functions). That doesn't matter to DrDoom, which doesn't look inside called
  functions: it checks that both versions make the same calls with the same arguments, and treats
  what each call returns as unknown. The placeholders do run in the native arm64 check described above
  (`strlen`, `strcpy`), and they are written to do what the real ones do there.
- **The C.** Each check's C is the 1.7.17 text of the function, unchanged, after a header with the
  declarations it needs ([`cjson.py`](cjson.py), `recovered_c`). DrDoom compiles one function at a
  time and doesn't inline other functions of the C, so the helpers the function calls in
  `cJSON.c` (`cJSON_IsString`, `cJSON_strdup`, `cJSON_free`, which clang inlined into it in the
  original) are in the header as macros with the same code. The pipeline saved the C in each
  folder as `<function>.c`.
- **No Ghidra, no model.** As for the other examples, the C is handed to DrDoom's pipeline
  (`pipeline.run`) as the model's only answer, and the unstripped build's symbols stand in for
  Ghidra, with the callees, globals and prototype Ghidra would report. See
  [`examples/README.md`](../README.md#rebuilding).

## Files

| Path | What it is |
|---|---|
| `x86_64/<function>/`, `arm64/<function>/` | The pipeline's files for each check: for a PROVEN one, the certificate `<function>.smt2` and its companions, as in [`clamp`](../clamp/); for `cJSON_SetValuestring`, the prover's query `cJSON_SetValuestring.query.smt2` (`sat`), as in [`clamp-counterexample`](../clamp-counterexample/). `verdict.json` holds the verdict, the input and its replay. |
| [`source/`](source/) | Both releases' `cJSON.c`, `cJSON.h` and `LICENSE`, and the stand-in [`libc.h`](source/libc.h). |
| [`cjson.py`](cjson.py) | How the originals are built and the C is cut out of `cJSON.c`. |
| [`demo.py`](demo.py) | The live demo. Its builds and the pipeline's files go to a temporary folder (Python may still leave a `__pycache__` folder next to the scripts it imports). |

`uv run python examples/generate.py patchdiff` rebuilds the eight folders.
`tests/test_examples.py` re-checks their certificates and queries with z3, and
`tests/test_patchdiff_example.py` checks what this page says about them. It also runs the
pipeline again on a freshly built 1.7.18 x86-64 binary, which has to find `valuestring = NULL`.
