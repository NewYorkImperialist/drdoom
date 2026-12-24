# Certificates

A certificate is a text file that holds the question the solver answered. You can give it to a different solver and get the answer yourself, without trusting drdoom's own solver run. The question itself still comes from drdoom (see [What a re-check proves](#what-a-re-check-proves-and-what-it-does-not)).

Certificates are written for `PROVEN` and `BOUNDED` functions only (including their labelled forms). They are in the function's output folder next to `<name>.c`.

## The files

| File | What it is | Expected answer |
|---|---|---|
| `<name>.smt2` | The query: "is there an entry state where the original and the recompiled code differ?" Bit-vector arithmetic is rewritten into a canonical form first (the "normalised" query). | `unsat` |
| `<name>.original.smt2` | The same query before the rewrite. | `unsat`. May be slow. That is why the rewrite exists. |
| `<name>.lemmas.smt2` | One small lemma per rewrite step. Each is in its own `(push)`/`(pop)` block. | `unsat` for every block |
| `<name>.pairs.smt2` | Only when the whole query ran out of its work budget and was then proven one path pair at a time: the shared assumptions once, then one `(push)`/`(pop)` block per pair of paths. | `unsat` for every block |

`.original.smt2` and `.lemmas.smt2` exist only when the rewrite was used. If the rewrite could not handle the formula (terms too deep), or if it produced a model that the original query rejects, drdoom writes only `<name>.smt2`, un-normalised, and its header does not mention lemmas. In that case, `unsat` for that one file is the whole claim.

`unsat` means there is no such state. That is the proof. `sat` means there is one. A `sat` answer for a certificate means the file is not a proof.

## What is inside `<name>.smt2`

Look at a real one: `examples/clamp/clamp.smt2`, or run `drdoom` and open one. The shipped examples were regenerated in the current format, so their headers have every line described below. They were made just before drdoom pinned the C dialect, so their `recompiled with` flags lack `-std=gnu17` (see [MISMATCHES.md](MISMATCHES.md)). The structure (from `equiv._certificate`):

1. **Comment header.**
   - `A = original <name> @ <address> (<n> bytes), B = recovered <name> @ <address> (<n> bytes)`: the two versions and the sizes of their code.
   - What `unsat` means, "under the assumptions in drdoom/equiv.py" (A1-A11, see [trusted-base.md](trusted-base.md)).
   - `Asked of z3 <version> with a work budget of 1,000,000,000 rlimit units`.
   - For `BOUNDED`: `BOUNDED: ` followed by the bound text (`proven for every input on which each loop runs at most K iterations ...`) and `Paths past that bound are left out, so unsat covers exactly the inputs within it.`
   - A note that the arithmetic is normalised, and where the lemmas are.
   - `; recompiled with: <clang version line>, flags: <exact flags>` and `; drdoom <version>, compiler sandbox: <sandbox-exec | bwrap | landlock | none (opted out)>`.
   - For a labelled verdict, one `; ASSUMES (not checked): ...` line per assumption.
2. `(set-logic QF_ABV)`: quantifier-free bit-vectors and arrays.
3. **Declarations.** One 64-bit constant per register at function entry (`in_RSP`, `in_RDI`, ...; on arm64 `in_x0`, ...) and for the flags. An array `mem0` from 64-bit addresses to bytes: the initial memory. `probe_mem` (and `probe_call<k>_mem`): a free address, used to say "memory differs at *some* address". Per call, a fresh result value.
4. **Assumptions** as `(assert ...)` lines. See below.
5. **Read-only data as facts.** The bytes of both binaries' read-only sections appear as `(assert (= (select mem0 <address>) <byte>))`. You can compare them with the file yourself.
6. **One big assertion**: for each pair of paths (one from the original, one from the recompiled code) "the path conditions of both hold, and at least one observable differs", or-ed over all pairs. The observables are listed in [verdicts.md](verdicts.md).
7. `(check-sat)`.

There is no `(get-model)`. To see the model of a `sat` file, add `(get-model)` after `(check-sat)`.

## Re-check with z3

```sh
z3 clamp.smt2                           # unsat
z3 clamp.original.smt2                  # unsat (may take long on big functions)
z3 clamp.lemmas.smt2 | sort | uniq -c   # e.g. "46 unsat", and nothing else
```

If you have no z3, `uv sync` installs the z3 command in the project's environment (`uv run z3 FILE`), and `uvx --from z3-solver z3 FILE` works without a checkout.

`z3 FILE` on a lemma file runs all its blocks in one z3 process, one after the other. The re-checker below runs each block on its own instead.

## Re-check with the re-checker (`spike/recheck/`)

`spike/recheck/recheck.py` re-checks certificates without drdoom. It is one Python file that uses only the standard library (Python 3.10 or later), reads the files as plain text, and gives them to z3, and to cvc5 if the `cvc5` Python package can be imported.

```sh
python3 spike/recheck/recheck.py examples/             # every certificate under a folder
python3 spike/recheck/recheck.py drdoom-out/clamp/     # an output folder: also checks report.json
python3 spike/recheck/recheck.py drdoom-out/clamp/clamp.smt2   # one certificate; its companion files are found
```

In the repository, `uv run python spike/recheck/recheck.py ...` has both the z3 program and the cvc5 package. It looks for z3 as `--z3 PATH`, then `z3` on `PATH`, then the `z3` next to the Python running it, then `uv run z3`.

What it checks:

- **`<name>.smt2`**: `unsat` with z3 and with cvc5.
- **`<name>.lemmas.smt2`**: each `(push)`/`(pop)` block on its own, in a fresh solver, `unsat`. Also the file's shape: the lemma count in the header equals the number of blocks, no command sits outside a block, and the header names the same two functions as the certificate. A certificate whose header says it was normalised but has no lemma file fails.
- **`<name>.pairs.smt2`**: every pair block `unsat`, plus a link query that checks with z3 that the pairs really cover the main query. When that holds, the main query may time out without failing.
- **`<name>.original.smt2`**: only with `--originals`, because it can take z3 many minutes. Its header (bound, `ASSUMES` lines) must match the certificate's.
- **A folder with `report.json`**: every `PROVEN`, `BOUNDED` or labelled function has its certificate and the companion files the report lists; each header agrees with the verdict as drdoom shows it (a `; BOUNDED:` line only for `BOUNDED`, the same K, `ASSUMES` lines only for labelled verdicts and one for each named assumption, the same compiler and flags); the report's `counts` match its functions; `report_hmac` is present. The signature itself is not verified, since that needs the key on the machine that wrote the report. `drdoom prove` writes `report.json` unsigned, so use `--allow-unsigned` there.
- **A folder with `verdict.json`** (the `examples/` layout): the expected answer of each file comes from its `files` entry (`sat` for the counterexample query).

It prints one row per file, then any problems. It exits 0 only if everything passed, 1 on a `sat` where `unsat` was claimed, `unknown`, a timeout, a solver error, a malformed file or a report mismatch, and 2 if it could not run (no z3, no certificates). Options: `--timeout S` per query (default 300), `--block-timeout S` per lemma or pair block (default 60), `--no-cvc5`, `--originals`, `--allow-unsigned`, `--jobs N`, `--z3 PATH`. The timeouts are wall-clock time, so raise them on a busy machine.

Queries that use z3-only extensions (floating point, `fp.to_ieee_bv`) can't be parsed by cvc5. They are listed separately and don't fail, as long as z3 answers as claimed. drdoom's shipped prover writes no such certificates today.

I ran it on `main`'s `examples/` (z3 5.1.0, cvc5 1.5.0 Python API, macOS arm64), then again with `--originals` on `clamp` and `str_len`:

| File | z3 | cvc5 |
|---|---|---|
| `examples/clamp/clamp.smt2` | `unsat` | `unsat` |
| `examples/clamp/clamp.lemmas.smt2` | 46 of 46 `unsat` | 46 of 46 `unsat` |
| `examples/header_sum/header_sum.smt2` (arm64) | `unsat` | `unsat` |
| `examples/header_sum/header_sum.lemmas.smt2` | 157 of 157 `unsat` | 157 of 157 `unsat` |
| `examples/str_len/str_len.smt2` (BOUNDED, K = 8) | `unsat` | `unsat` |
| `examples/str_len/str_len.lemmas.smt2` | 125 of 125 `unsat` | 125 of 125 `unsat` |
| `examples/clamp/clamp.original.smt2`, `examples/str_len/str_len.original.smt2` | `unsat` | `unsat` |
| `examples/clamp-counterexample/clamp.query.smt2` | `sat` (this one is meant to) | `sat` |

`header_sum.original.smt2` is left out: when the examples were made, z3 gave up on it after 50 minutes (`examples/README.md`). The whole run without `--originals` took under 4 seconds.

`spike/recheck/README.md` also has results for a fresh offline run of 24 certified functions: z3 agreed on every certificate and every lemma block. cvc5 agreed on every one it finished, never answered `sat`, but timed out on one large certificate and on some multiplication-heavy lemma blocks.

## Re-check with the cvc5 command line

```sh
cvc5 clamp.smt2
cvc5 clamp.lemmas.smt2 | sort | uniq -c
```

**I did not run the `cvc5` command-line program: it is not installed here.** The re-checker uses cvc5's Python API (the `cvc5` package, a dev dependency of the project), which reads the same SMT-LIB files. The command-line form should give the same answers, but that is not tested.

## What a re-check proves, and what it does not

**It proves** that the formula in the file is unsatisfiable. If you trust a solver, you no longer have to trust drdoom's solver run.

**It does not prove** that the formula says what drdoom claims. The formula is built by drdoom's symbolic executor (`src/drdoom/symex.py`) from Ghidra's description of each instruction. A mistake in either one gives a certificate that checks and is still wrong. That is assumption A1 and the executor itself in [trusted-base.md](trusted-base.md). The certificate does not contain the C file or the bytes of the code. It names the clang version and flags, and the two code sizes and addresses. To tie it to real bytes you have to disassemble them yourself and read the formula. drdoom has no tool for that.

**The lemma file** closes one specific gap: the rewrite. Each lemma states that a rewrite step is an identity, with opaque values (memory loads, inputs, products of two unknowns) replaced by fresh variables. A lemma that is `unsat` holds whatever drdoom got wrong. If all lemmas hold, then every term equals its normal form by induction over the formula, so the normalised query is `unsat` only if the original is. The induction is the one step done by hand, not by a solver. It is written out in the docstring of `lemmas()` in `src/drdoom/equiv.py`. Rewrites that change the width (`concat`, `zero_extend`, `extract`, shifts by a constant) are split into a rule lemma plus link lemmas, because solvers are slow on long sums at two widths.

## The assumptions in the file

Some assumptions are written as `(assert ...)` lines near the top. You can recognise them on x86-64 (on arm64 the stack pointer is `in_sp`, aligned to 16):

| In the file | Meaning (see [trusted-base.md](trusted-base.md)) |
|---|---|
| `(bvand in_RSP 15) = 8` | Stack pointer alignment at entry: 16-byte aligned before the `call` pushed 8 bytes |
| `(bvuge in_RSP (_ bv65536 64))` and `(bvule in_RSP (_ bv18446744073709486080 64))`, that is `0x10000 <= in_RSP <= 2^64 - 0x10000` | The 64 KiB below and above the stack pointer don't wrap around the address space |
| one `(or (bvule end (in_RSP - 0x10000)) (bvule (in_RSP + 0x10000) start))` per segment of either image, with the segment's `start` and `end` as numbers (z3 writes it with `let`, and `in_RSP - 0x10000` as `bvadd in_RSP` plus a large constant) | Those 128 KiB around the stack pointer overlap no segment of the original binary or of the recompiled code |
| `in_RDI < in_RSP - 0x10000` or `>= in_RSP` ... (one block per argument register) | No argument register points into the callee's own frame or at the return address |
| `in_DF = 0` | x86 direction flag is clear |
| `(select mem0 <address>) = <byte>` | Read-only data holds what the files say |

Not visible as separate lines, because they are in the structure of the formula:

- A4, the callee model: each call's result and memory effect are fresh values shared by both versions, keyed by the call's index;
- A6: the original's accesses through pointers not made from the stack pointer don't touch the frame. These facts are added to the path conditions inside the big assertion, one per access;
- A7: what a callee that can reach the frame may change, and where the address it returns may point;
- A8: callees may overwrite their declared stack-argument slots;
- A9: memory never faults, so a load is just a `select` on the memory array;
- A10 and A11: which argument registers and stack bytes are compared at each call. A comparison that is left out on a declaration's word is not in the formula at all; the `ASSUMES` lines below name each one.

### `ASSUMES` lines

A labelled proof (`PROVEN (assumes ...)`, `BOUNDED (K=..., assumes ...)`) has one header line per assumption and per place, for example:

```
; ASSUMES (not checked): callers use only bits 0..7 of x0 (return type uint8_t)
; ASSUMES (not checked): g returns 1 byte(s): bits 8..63 of RAX are zero after the call
; ASSUMES (not checked): call 1: RCX still holds its value at entry and is past this function's 2 declared parameter(s), so the callee (no known signature) is assumed not to read it
; ASSUMES (not checked): callers of compress, compress2 use only the low 4 byte(s) of their results, which depend on this function's result
```

Read each as: this proof holds only if this fact about callers or callees is true, and the solver was not asked to prove it. The formula in the file is the proof with those comparisons left out (or at the declared widths); the full query, which failed, is not included. What each kind of label means is in [trusted-base.md](trusted-base.md#labelled-assumptions). The per-pair file `<name>.pairs.smt2` carries the same lines.
