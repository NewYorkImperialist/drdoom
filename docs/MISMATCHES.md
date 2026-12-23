# Mismatches between the docs, prompts, skills and the code

First written against commit `82dd86d`, then re-checked on 2026-12-23 against `main` (via `origin/main` merged into this branch) using `spike/launch/DOCS-DRIFT.md` and the code. This file lists only what is **still mismatched**. Entries that main has fixed were removed (their old letters are kept so older references still make sense). "By reading" means I traced the code but did not run it.

Nothing outside `docs/` was changed on this branch, apart from the merge of main. The README and `src/` items below are for whoever owns them.

## README versus the code

**A4. The README's "Known gaps" are out of date.**
`README.md:396-` still lists floating-point and vector values, stack-passed and variadic arguments, struct returns, crashes and x86 bit-scan instructions as cases where the prover says PROVEN but the versions differ. Most are fixed or now end as `UNSUPPORTED`. Still open, from `spike/launch/READINESS.md`: memory faults are not modelled, and a store that writes back the same value into memory that is read-only only on some systems can be PROVEN equal to no store. [trusted-base.md](trusted-base.md#known-weak-points) says so.

**A5. The README says no benchmarks exist; prover-only measurements do.**
`README.md:10` and `:500` ("Nothing is benchmarked yet", "No benchmarks have been run"). zlib, liblzma, a fresh corpus, a mutation test and the evaluation harness have prover-only results (see [limits.md](limits.md)). No model has been benchmarked, so "no model benchmark" is still true.

**A6. The README's trusted base omits some facts the code assumes.**
It now covers the stack pointer, callees, out-parameters (A7), stack-argument slots (A8) and read-only memory. It does not say that every load and store succeeds (no crash on a bad pointer, `symex.py:8`), that the function's frame fits in 64 KiB (`symex.py` `Inputs.stack_max`), that the x86 direction flag is clear at entry (A5), or that there is a single thread. It also does not number the assumptions, while certificates say "under the assumptions in drdoom/equiv.py". [trusted-base.md](trusted-base.md) lists them.

**A7. The module docstring says assumptions are "recorded in every certificate"; they are not.**
`equiv.py:15`. The certificate header only says "under the assumptions in drdoom/equiv.py". Some assumptions appear as `(assert ...)` lines, and some are in the structure of the formula ([certificates.md](certificates.md)).

**A9. `equiv._assumption_text` gives a broken list.**
`equiv.py:570-572` splits the module docstring by line, so each assumption arrives as several fragments, and on arm64 it drops every line that mentions x86-64. That loses the A7 clause "or at a slot the caller saved a register in" and the A3 fragment "callee's future frame)". Only `examples/*/verdict.json` uses it today.

**A10. `examples/` predate the current certificate format.**
Their headers lack the `Asked of z3 ...`, `; recompiled with: ...` and `; drdoom ..., compiler sandbox: ...` lines, and `verdict.json` lists only A1-A5. They still check `unsat`. Regenerate with `examples/generate.py` (the arm64 example needs macOS).

**B1. "After three rounds without success, the function keeps its COUNTEREXAMPLE verdict."**
`README.md:259`. Only if the last problem was a counterexample. After a build error or a lint failure the verdict is `FAILED` (`pipeline.py`).

**B4. Python 3.13 passes `drdoom setup`.**
`setup.py:105-108` accepts `>= 3.12`, while `pyproject.toml` requires `>=3.12,<3.13`, so a 3.13 interpreter passes the check and then cannot install the package. The README says uv supplies 3.12.

**B5. "The CLI is under construction".**
`README.md:10-11`, `:47`, `:593`. `drdoom setup`, `prove`, `mcp` and `version` are implemented; `conquer` is not wired. `README.md:47` is marked illustrative.

**B6. Supported targets.**
`README.md:161` does not mention that the loader also accepts Mach-O x86-64 (untested), or that for a fat Mach-O it reads only the first slice. It states no minimum clang version.

**B8. "Stops before starting if more than 200 functions would be proved".**
`README.md:460`. The check runs after the Ghidra analysis (`pipeline.py`), so only the model calls are avoided. [security.md](security.md) says this.

**D3. "Re-check with z3 or cvc5".**
`README.md:107` and `:266`. `pyproject.toml` has `cvc5` as a dev dependency, but no test or script uses it, and that package does not install the `cvc5` command-line program. I re-checked certificates through its Python API only ([certificates.md](certificates.md)).

**R1. Encoder qualifier missing from the README's certificate text.**
`README.md:49-51`, `:106-107`, `:260-262` say a certificate can be re-checked "without running DrDoom at all". A re-check confirms the solver's answer to the query, not that the query encodes "these two behave the same"; that rests on DrDoom's lifting and symbolic execution. [certificates.md](certificates.md) says so.

**R2. README claims flagged for review, not code drift.**
The tagline and wording at `README.md:3`, `:5`, `:19-20`, `:620` ("mathematically proven", "mathematically guaranteed", "world's first") and `pyproject.toml:4`; the Decompile-Diverge figure and missing related work in the README's related-work table (`spike/launch/READINESS.md`). Owner decisions; no replacement text here.

## Agent-facing text and `src/` versus the code

**C4. Marker names.** `mcp_server.py:136` (the server instructions) says `BEGIN-BINARY-DATA` and `END-BINARY-DATA`. The real markers have a random suffix: `BEGIN-BINARY-DATA-<hex>` (`scribe.py:204`).

**C7. Rules the prompts state but nothing checks.** `scribe_system.md:32` ("no vector types, no `__attribute__` annotations") and `:34` (a `_Static_assert` per struct field) are not enforced by `scribe.check`. A C file that breaks them compiles, and the prover then decides.

**C8. Prompt rule 8 does not mention pragmas.** `scribe_system.md:32`. The build refuses the word `pragma` even in a comment (`build.py:513-536`).

**C9. A stale setup message.** `mcp_server.py:690-694` (`build_setup_problem`) says "on Linux, clang's <stdint.h> can pull in /usr/include/stdint.h: a known drdoom issue". That bug is fixed by the `-nostdinc -isystem` flags (`build.py:557-563`).

**D1. `drdoom prove --function` help.** `cli.py:229` says "Default: all functions". Thunks and import stubs are skipped (`pipeline.py`).

**D2. `spike/OUTPUT-AND-UI-OPTIONS.md:51`** says `.c` files are written "any verdict". Rejected attempts and `UNKNOWN` go to `attempts/<name>.c`.

## Things in these docs I could not check

- **Test counts and the macOS run** ([install.md](install.md)): taken from `spike/launch/DOCS-DRIFT.md`, not re-run here (the suite takes 10-20 minutes).
- **The clang version needed for some arm64 type facts**: DOCS-DRIFT says LLVM 21; I found no source for it on main (it comes from the unmerged `rd/linux-e2e`), so [install.md](install.md) and [limits.md](limits.md) only say "a newer LLVM".
- **Linux sandbox and memory watchdog under bubblewrap, and Ubuntu 24.04 with AppArmor on**: the end-to-end work is on `rd/linux-e2e`, not merged. [security.md](security.md) says what is and is not known.
- **zlib, liblzma and fresh-corpus numbers** are from before the December 23 prover changes and have not been re-measured.
- **Pending work that will change some "not supported" reasons**: the Part B port (structs returned through a hidden pointer, callee effects in counterexamples), `rd/memfault` (a label for memory faults) and the per-call-site fix for indirect calls. Re-check [limits.md](limits.md) and [trusted-base.md](trusted-base.md) when they land.
- `spike/NIGHT-LOG.md`, which DOCS-DRIFT cites for owner decisions, is not on main; those references were not carried into the docs.

## Fixed on main since `82dd86d` (removed from this list)

A1 (`PROVEN_ASSUMING`/`BOUNDED_ASSUMING` and `ASSUMES` lines exist), A2, A3 (agent texts say "under drdoom's stated assumptions"), A8 (the stdint.h refusal), B2, B3, B7, B9, C1, C2, C5, C6. C3 (three fixes is advice the plugin does not enforce) is unchanged by design and [how-it-works.md](how-it-works.md) says so.
