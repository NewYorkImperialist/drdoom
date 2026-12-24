# Examples

Four real results from DrDoom's prover, small enough to read. You can check them with nothing
but z3: no Ghidra, no Java, no model, no DrDoom.

Each folder holds the recovered C, the certificate files, and `verdict.json` (the verdict, the
original function's bytes, the prototype the proof is about, the calling convention, the clang
version and flags the C was recompiled with, for the proofs the assumptions, and for the
counterexample the input and its replay). The originals are functions from
[`spike/target.c`](../spike/target.c), compiled with clang `-O2`. The recovered C was written
by hand, standing in for what the model would write, so that anyone can rebuild these examples
without an API key.

| Example | Verdict | Check | Prints |
|---|---|---|---|
| [`clamp`](clamp/) | PROVEN (x86-64) | `z3 examples/clamp/clamp.smt2` | `unsat` |
| [`header_sum`](header_sum/) | PROVEN (arm64) | `z3 examples/header_sum/header_sum.smt2` | `unsat` |
| [`str_len`](str_len/) | BOUNDED, K = 8 (x86-64) | `z3 examples/str_len/str_len.smt2` | `unsat` |
| [`clamp-counterexample`](clamp-counterexample/) | COUNTEREXAMPLE (x86-64) | `z3 examples/clamp-counterexample/clamp.query.smt2` | `sat` |

No z3 installed? After `uv sync --extra ghidra`, use `uv run z3 ...`. Without cloning the Python
dependencies, `uvx --from z3-solver z3 ...` works too. `brew install z3` and
`apt install z3` also work.

## What `unsat` means here

Each `.smt2` file is one question to the solver: "is there a starting state (argument
registers, stack pointer, memory, results of any calls) where the original machine code and
the recompiled C behave differently?" Behave differently means a different return value,
different calls, different memory outside the function's own stack frame, or different
callee-saved registers (see [What "equivalent" means](../README.md#what-equivalent-means)).

`unsat` means no such state exists, so the two versions are equivalent under the assumptions
listed in `verdict.json` (A1-A11, without A5 on arm64, which is about the x86-64 direction flag;
the file header points to `drdoom/equiv.py`, where they are defined). `sat` means one does exist. The solver can
print it with `(get-model)`, and `verdict.json` records it with the emulator replay that
confirmed it.

The comment lines at the top of each file also record what the answer was obtained with: the z3
version and work budget (`; Asked of z3 ...`), the clang that recompiled the C and its flags
(`; recompiled with: ...`), and the drdoom version and compiler sandbox (`; drdoom ...,
compiler sandbox: ...`). In the flags, `<clang resource dir>/include` stands for the folder of
clang's own headers on the machine that built the examples.

## The four examples

- **clamp.** A loop-free function. The recovered C uses `if` statements where the original
  compiled to conditional moves. `unsat`: equal for every input.
- **header_sum.** Eight byte loads and a weighted sum, added in a different order than the
  original, on arm64 (a Mach-O original, so the C is compiled for Apple's arm64 convention,
  `"abi": "apple-arm64"`). DrDoom rewrote the sums into a canonical form before asking the solver,
  so two more files sit next to the certificate:
  - `z3 examples/header_sum/header_sum.lemmas.smt2 | sort | uniq -c` prints `157 unsat` and
    nothing else. Each block proves one rewrite step, so you don't have to trust the rewriting.
  - `header_sum.original.smt2` is the same question before the rewrite. The lemmas make it
    `unsat` too, but z3 struggles with it directly: when these files were made, `z3 -T:3000` gave
    up with `timeout` after 50 minutes. This is why the rewriting exists.
- **str_len.** A strlen-like loop. BOUNDED with K = 8 means: equal on every input on which each
  loop runs at most 8 iterations (no instruction runs more than 9 times), here every string of up
  to 8 characters. Paths that go past the
  bound are left out of the query, and the file header says so.
- **clamp-counterexample.** The same `clamp` with a planted off-by-one (`<=` where the original
  has `<`). z3 says `sat`. The input in `verdict.json` is `value = low = 1216383106` (`0x48808882`),
  `high = -1073741825` (`0xbfffffff`): the original returns `high` (`0xbfffffff`), the recovered
  C returns `low` (`0x48808882`). DrDoom
  replayed that input on both versions in the Unicorn emulator and saw the same difference.
  In a real run this input goes back to the model for repair.

`clamp` and `str_len` come with the same two extra files (both `unsat`, and fast). See
[Certificates](../README.md#certificates) for what each file is.

## Rebuilding

`uv run python examples/generate.py` rebuilds every folder from `spike/target.c` with DrDoom's
own build and prover code (needs clang and ld.lld, and macOS with Xcode's `xcrun` for the arm64 Mach-O example: on Linux the script stops with `FileNotFoundError: 'xcrun'`, and the checked-in folders are what you get).
`tests/test_examples.py` re-checks every certificate with z3 on each test run.
