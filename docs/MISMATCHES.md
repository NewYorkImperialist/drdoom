# Open mismatches

Places where the README, the agent-facing texts, the docstrings or the examples still disagree with the code. This file lists only what is **still open**. Everything that has been fixed was removed.

Checked on 2026-12-23 against `main`. Line numbers are for the maintainer's local `main` at `f7efbd2`, which is `origin/main` (`3d1a0fd`) plus three commits (the address-literal check, the return-label chain and the harness backstop). For `README.md`, `equiv.py` and every file below except `pipeline.py` and `retuse.py`, the two are the same. "By reading" means I traced the code but did not run it.

Nothing outside `docs/` was changed on this branch, apart from merging `main`. The entries are for whoever owns those files.

## README versus the code

**1. Hard-coded addresses are now sent back, but the README says they can be PROVEN.**
`README.md:372-374`: "Recovered C that writes an address from the original as a plain number can be PROVEN even though it would be wrong once the binary is loaded somewhere else." Since `73e60fe` the pipeline rejects such C before proving it and asks for the symbol instead (`pipeline.py:965-1011`, called at `pipeline.py:1048-1053`). The rejection applies when the recompiled code really uses the number and the original does not use the same absolute address itself.

**2. Struct returns are described as compared, but the pipeline never proves them.**
`README.md:340-343` explains how a function that returns a struct through memory is compared (x86-64 RDI and RAX, arm64 x8 and x0). The prover can do this, but `abi_facts.py:766-768` turns every hidden-pointer struct return, in the function or in a call, into a reason for no proof, so the pipeline only tests such functions. The `equiv.py` docstring says so ("the pipeline never declares one", `equiv.py:90-92`).

**3. UNKNOWN is defined only as "fewer than 50 runs".**
`README.md:131` and `:253-254`. A function whose runs all agree but leave a floating-point value uncompared also ends as `UNKNOWN (floating-point values not compared)`, never `TESTED` (`pipeline.py:1172-1173`, `pipeline.py:231-232`, `verify.py:56`).

**4. Labels are described as being about declared types only.**
`README.md:129`: labelled verdicts hold "only if callers and callees use values as the named declared types say". Some of the call-model labels rest on something else: `clobber` and `result` on the calling convention and on what the compiler kept in registers (A10), `stack` on no argument having gone on the stack (`equiv.py:93-102`, label texts at `equiv.py:874-896`).

**5. The README says nothing is benchmarked; prover-only measurements exist.**
`README.md:10`, `:166` and `:583`. zlib, liblzma, a fresh corpus, a mutation test and the evaluation harness have prover-only results (`spike/measure-2026-12-23/RESULTS.md`, `LZMA-FRESH.md`; summary in [limits.md](limits.md#measured-coverage)). No model has been benchmarked, so "no model benchmark" is still true.

**6. "The CLI is under construction".**
`README.md:11`, `:47` and `:700`. `drdoom setup`, `prove`, `mcp` and `version` are implemented (`cli.py`); only `conquer` is not wired (`cli.py:16`). `README.md:47` is marked as illustrative.

**7. "Stops before starting if more than 200 functions would be proved".**
`README.md:542-543`. The check runs after the Ghidra analysis (`pipeline.py:1220` analyses, `pipeline.py:1225` checks), so only the model calls are avoided. [security.md](security.md) and [install.md](install.md) say this.

**8. "Re-check with z3 or cvc5".**
`README.md:107` and `:272`. `pyproject.toml:51` has `cvc5` as a dev dependency, but no test or script uses it, and that package does not install the `cvc5` command-line program. Certificates were re-checked through its Python API only ([certificates.md](certificates.md)).

**9. A certificate re-check is not "without running DrDoom" in every sense.**
`README.md:49-51`, `:106-107` and `:270-272`. A re-check confirms the solver's answer to the query. That the query encodes "these two behave the same" still rests on DrDoom's lifting and symbolic execution. [certificates.md](certificates.md) says so.

**10. Wording for the owner to review (not code drift).**
`README.md:3`, `:5`, `:19` and `:716`, and `pyproject.toml:4` ("mathematically proven", "mathematically guaranteed", "world's first"). Owner decisions; no replacement text here.

## Docstrings, examples and setup versus the code

**11. The module docstring says assumptions are "recorded in every certificate"; they are not.**
`equiv.py:17`. The certificate header only says "under the assumptions in drdoom/equiv.py" (`equiv.py:1128`). Some assumptions appear as `(assert ...)` lines, and the rest are in the structure of the formula ([certificates.md](certificates.md)).

**12. Two different "A8"s.**
`sleigh_fixes.py:32`, `:45`, `:423`, `:460`, `:641` and `:667` say "A8" for the float assumption (round to nearest even, default MXCSR and FPCR). That is assumption A8 of `spike/floats/PLAN.md`. In `equiv.py:48`, which certificates point to, A8 is the stack-argument-slot assumption. `replay.py:216` says "the float plan's assumption A8", which is clear; the others are not.

**13. `examples/` predate the current certificate format.**
`examples/*/*.smt2` headers lack the `; Asked of z3 ...`, `; recompiled with: ...` and `; drdoom ..., compiler sandbox: ...` lines, and `examples/*/verdict.json` lists only A1-A5, split into line fragments by the old `_assumption_text` (which has been fixed, `equiv.py:1041-1055`). The certificates still check `unsat`. Regenerate with `examples/generate.py` (the arm64 example needs macOS).

**14. `drdoom setup` passes Python 3.13.**
`setup.py:148-150` accepts any version `>= 3.12`, while `pyproject.toml:8` requires `>=3.12,<3.13`, so a 3.13 interpreter passes the check and then cannot install the package. The README says uv supplies 3.12.

**15. `drdoom prove --function` help.**
`cli.py:230-232` says "Default: all functions". Thunks and import stubs are skipped (`pipeline.py:327-331`).

## Agent-facing texts versus the code

**16. Marker names.**
`mcp_server.py:134-135` (the server's instructions) says `BEGIN-BINARY-DATA` and `END-BINARY-DATA`. The real markers have a random suffix: `BEGIN-BINARY-DATA-<hex>` (`scribe.py:204`).

**17. UNKNOWN for floats is missing from the agent texts.**
`skills/prove/SKILL.md:27` and `src/drdoom/prompts/agent_rules.md:25` describe UNKNOWN only as "fewer than 50 random test runs ran to completion". The float case (entry 3) is not mentioned.

**18. Rules the prompt states but nothing checks.**
`src/drdoom/prompts/scribe_system.md:32` ("no vector types, no `__attribute__` annotations") and `:34` (a `_Static_assert` per struct field) are not enforced by `scribe.check` or `pipeline.lint`. C that breaks them compiles, and the prover then decides.

**19. A planning note says every function gets a `.c` file.**
`spike/OUTPUT-AND-UI-OPTIONS.md:51` says `.c` files are written for "any verdict". Rejected attempts and `UNKNOWN` go to `attempts/<name>.c`.

## Things in these docs I could not check

- **The test suite and a full plugin run** were not run for this update. The test counts in older versions of [install.md](install.md) came from `spike/launch/DOCS-DRIFT.md` and are left out now.
- **The Ghidra download** in `drdoom setup`: no network access to GitHub from this machine.
- **Linux sandbox and memory watchdog under bubblewrap, and Ubuntu 24.04 with AppArmor on**: the end-to-end work is on `rd/linux-e2e`, not merged. [security.md](security.md) says what is and is not known.
- **The coverage numbers** in [limits.md](limits.md) are from runs on `c46cc83` (zlib, mutation test) and `ceec6a1` (liblzma, fresh corpus), before the Part B, A6, A7 and address-literal changes of the afternoon. They have not been re-measured.
- **Pending work that will change some "not supported" reasons**: ending paths at calls that never return (`spike/noreturn/DESIGN.md`), a label for memory faults (`spike/rd-memfault/DESIGN.md`), float proofs (`spike/floats/PLAN.md`) and a fix for recursive calls (`spike/review/RECURSION-CX.md`). Re-check [limits.md](limits.md) and [trusted-base.md](trusted-base.md) when they land.
