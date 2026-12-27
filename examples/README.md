# Examples

Four real results from DrDoom's prover, small enough to read. You can check them with nothing
but z3: no Ghidra, no Java, no model, no DrDoom.

Each folder holds the recovered C, the certificate files, and `verdict.json` (the verdict as
DrDoom shows it, the original function's bytes, the prototype the proof is about and the widths it
compared, the calling convention, the clang version and flags the C was recompiled with, for the
proofs the assumptions and the random-testing cross-check, and for the counterexample the input and
its replay). The originals are functions from [`spike/target.c`](../spike/target.c), compiled with
clang `-O2`. The recovered C was written by hand, standing in for what the model would write, so
that anyone can rebuild these examples without an API key; everything else is DrDoom's own pipeline
(see [Rebuilding](#rebuilding)).

[`backdoor/`](backdoor/) is a demo built the same way from its own source: a login function whose
shipped binary differs from its published source, because we planted a master password in it. It
has its own [README](backdoor/README.md). [`patchdiff/`](patchdiff/) checks a real security fix: cJSON
1.7.17's source against 1.7.18's machine code, function by function, with its own
[README](patchdiff/README.md). [`deobf/`](deobf/) is built the same way: small functions we scrambled
by hand, the C a Claude run wrote for them from the stripped binary, and a believable wrong rewrite of
each. It has its own [README](deobf/README.md).

| Example | Verdict | Check | Prints |
|---|---|---|---|
| [`clamp`](clamp/) | PROVEN (x86-64) | `z3 examples/clamp/clamp.smt2` | `unsat` |
| [`header_sum`](header_sum/) | PROVEN, assuming no floating-point result (arm64) | `z3 examples/header_sum/header_sum.smt2` | `unsat` |
| [`str_len`](str_len/) | BOUNDED, K = 8 (x86-64) | `z3 examples/str_len/str_len.smt2` | `unsat` |
| [`clamp-counterexample`](clamp-counterexample/) | COUNTEREXAMPLE (x86-64) | `z3 examples/clamp-counterexample/clamp.query.smt2` | `sat` |
| [`backdoor`](backdoor/) | PROVEN for the honest build, COUNTEREXAMPLE (the planted password) for the shipped one (x86-64 and arm64) | `z3 examples/backdoor/honest-x86_64/check_token.smt2`, `z3 examples/backdoor/shipped-x86_64/check_token.query.smt2` | `unsat`, `sat` |
| [`patchdiff`](patchdiff/) | PROVEN for three functions cJSON 1.7.18 didn't change, COUNTEREXAMPLE (`valuestring = NULL`, the case the CVE-2024-31755 fix is about) for `cJSON_SetValuestring` (x86-64 and arm64) | `z3 examples/patchdiff/x86_64/cJSON_SetNumberHelper/cJSON_SetNumberHelper.smt2`, `z3 examples/patchdiff/x86_64/cJSON_SetValuestring/cJSON_SetValuestring.query.smt2` | `unsat`, `sat` |
| [`deobf`](deobf/) | PROVEN for the C a blind Claude run wrote for four hand-scrambled functions, COUNTEREXAMPLE for a believable wrong rewrite of each (x86-64) | `z3 examples/deobf/add_or_magic-claude-x86_64/add_or_magic.smt2`, `z3 examples/deobf/add_or_magic-wrong-x86_64/add_or_magic.query.smt2` | `unsat`, `sat` |

To check every file of every example in one go (each certificate, its companions, and the
verdicts in `verdict.json` against the certificate headers), with z3 and, if installed, cvc5:
`uv run python spike/recheck/recheck.py examples/` (see [`spike/recheck`](../spike/recheck/README.md)).

No z3 installed? After `uv sync --extra ghidra`, use `uv run z3 ...`. Without cloning the Python
dependencies, `uvx --from z3-solver z3 ...` works too. `brew install z3` and
`apt install z3` also work.

## What `unsat` means here

Each `.smt2` file is one question to the solver: "is there a starting state (argument
registers, stack pointer, memory, results of any calls) where the original machine code and
the recompiled C behave differently?" Behave differently means a different return value,
different calls, different memory outside the function's own stack frame, or different
callee-saved registers (see [What "equivalent" means](../docs/equivalence.md)).

`unsat` means no such state exists, so the two versions are equivalent under the assumptions
listed in `verdict.json` (A1-A16, without A5 on arm64, which is about the x86-64 direction flag;
A17 and A18 are listed only for a proof that uses them; the file header points to
`drdoom/equiv.py`, where they are defined). In the certificate each
assumption is a named assertion (`(! ... :named assume_A3_RDI)` and so on), and the one unnamed
assertion is the question. `<name>.assumptions.smt2` holds the assumptions alone and is `sat`:
they don't contradict each other, so the `unsat` isn't for free. `sat` means one does exist. The solver can
print it with `(get-model)`, and `verdict.json` records it with the emulator replay that
confirmed it.

The comment lines at the top of each file also record what the answer is about and what it was
obtained with: the certificate format (`; drdoom certificate format 3`), the sha256 of the original
and of the recompiled function's bytes and of the recovered C (`<name>.c` after its one-line
comment), the z3 version and work budget (`; Asked of z3 ...`), the clang that recompiled the C and
its flags (`; recompiled with: ...`), and the drdoom version and compiler sandbox (`; drdoom ...,
compiler sandbox: ...`). In the flags, `<clang resource dir>/include` stands for the folder of
clang's own headers on the machine that built the examples.

The three proofs place the recompiled C's own sections symbolically (assumption A16: the proof
holds wherever a linker may put them), so each folder also holds the build files the header's
`; A16` lines come from: `<name>.o`, the compiled C, and `<name>.own.elf`, the C linked with its
sections moved. `spike/recheck` recomputes those lines from them.

## The four examples

- **clamp.** A loop-free function. The recovered C uses `if` statements where the original
  compiled to conditional moves. `unsat`: equal for every input.
- **header_sum.** Eight byte loads and a weighted sum, added in a different order than the
  original, on arm64 (a Mach-O original, so the C is compiled for Apple's arm64 convention,
  `"abi": "apple-arm64"`). The original computes part of the sum with vector instructions and
  leaves a leftover value in `v0`, where a function returning `double` would return it; the
  recovered C doesn't. So the proof leaves the vector result registers out on the strength of the
  declared return type (`uint32_t`, no floating-point part), and says so: the verdict is
  `PROVEN_ASSUMING`, shown as "PROVEN (assumes callers read no floating-point value from this
  function's vector result registers ...)", and the certificate header carries the matching
  `; ASSUMES (not checked): ...` lines. DrDoom rewrote the sums into a canonical form before asking
  the solver, so more files sit next to the certificate:
  - `z3 examples/header_sum/header_sum.lemmas.smt2 | sort | uniq -c` prints `167 unsat` and
    nothing else. Each block proves one rewrite step, so you don't have to trust the rewriting.
  - `header_sum.link.smt2` ties the rewritten query to the original: an instance of each lemma,
    from which every assertion of the certificate follows from those of the original. It is not a
    solver query; [`spike/recheck`](../spike/recheck/README.md) checks it.
  - `header_sum.original.smt2` is the same question before the rewrite. The lemmas make it
    `unsat` too (`header_sum.link.smt2` is how), but z3 struggles with it directly: when these
    files were made, `z3 -T:300` gave up with `timeout` after 5 minutes (an earlier version of the
    same query timed out after 50 minutes with `-T:3000`). This is why the rewriting exists.
- **str_len.** A strlen-like loop. BOUNDED with K = 8 means: equal on every input on which each
  loop runs at most 8 iterations (no instruction runs more than 9 times), here every string of up
  to 8 characters. Paths that go past the
  bound are left out of the query, and the file header says so. The query also names them: the
  assumption `assume_cut_K8` defines a fresh symbol `drdoom_cut_K8` as those paths' conditions,
  which adds no fact but puts the bound into the query itself. The claim is about the original's
  loop, so it also rests on `str_len.feasible.smt2` (`unsat`): no input on which the original
  stays within the bound takes the recovered C past its own bound. That query asks for the pair
  `drdoom_cutB_K8` and `drdoom_within_K8`, defined in the main query the same way.
- **clamp-counterexample.** The same `clamp` with a planted off-by-one (`<=` where the original
  has `<`). z3 says `sat`. The input in `verdict.json` is `value = low = 3`, `high = 0`: the
  original returns `high` (`0`), the recovered C returns `low` (`3`). DrDoom
  replayed that input on both versions in the Unicorn emulator and saw the same difference.
  In a real run this input goes back to the model for repair.

`clamp` and `str_len` come with the same companion files (the lemmas and the original are
`unsat`, and fast; the assumptions are `sat`; for `clamp`, `z3 clamp.lemmas.smt2` prints
`49 unsat`, for `str_len` `129 unsat`). See [Certificates](../docs/certificates.md) for
what each file is.

## Rebuilding

`uv run python examples/generate.py` rebuilds every folder from `spike/target.c` (the four in
`backdoor/` from `backdoor/source/`, the eight in `patchdiff/` from the cJSON releases in
`patchdiff/source/`, the eight in `deobf/` from `deobf/source/`) with DrDoom's own pipeline (`pipeline.run`), offline: the
stand-ins `spike/run_spike.py --canned` and the tests use ([`tests/fakes.py`](../tests/fakes.py))
give it the C in `generate.py` (for `backdoor/`, the published source; for `patchdiff/`, the
1.7.17 source of each function) as the model's only
answer and the unstripped build's symbols in place of Ghidra. The files are the ones the pipeline
writes, with clang's resource folder in the flags replaced by `<clang resource dir>/include`. It
needs clang and ld.lld, and macOS with Xcode's `xcrun` for the arm64 Mach-O example: on Linux the
script stops with `FileNotFoundError: 'xcrun'`, and the checked-in folders are what you get.
`tests/test_examples.py` re-checks every certificate with z3 on each test run.
