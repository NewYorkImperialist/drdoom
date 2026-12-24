# Open mismatches

Places where the README, the agent-facing texts, the docstrings or the examples still disagree with the code. This file lists only what is **still open**. Everything that has been fixed was removed.

Checked on 2026-12-23 against `main`. Line numbers are for the maintainer's local `main` at `f27b690`, which is `origin/main` (`5cbbfb8`) plus the merge of the last two `rd/linux-e2e2` commits (`symex.py`, `tests/test_z3_jvm.py` and `spike/linux-e2e2/REPORT.md`). For every other file the two are the same. "By reading" means I traced the code but did not run it.

Nothing outside `docs/` was changed on this branch, apart from earlier merges of `main`. The entries are for whoever owns those files. They keep their numbers from the previous version of this page, so that earlier references still point at the right entry; the gaps are entries that have been fixed (1 to 4 and 7 to 9 earlier; 14 to 20 by `34a48e3` and the candidate-check commits, see the end of this page).

## README versus the code

**5. The README says nothing is benchmarked; prover-only measurements exist.**
`README.md:10`, `:179` and `:617`. zlib, liblzma, a fresh corpus, a mutation test and the evaluation harness have prover-only results (`spike/measure-2026-12-23/RESULTS.md`, `LZMA-FRESH.md`, and now `spike/rd11b/results/RESULTS.md`; summary in [limits.md](limits.md#measured-coverage)). No model has been benchmarked, so "no model benchmark" is still true.

**6. "The CLI is under construction".**
`README.md:11`, `:47` and `:747`. `drdoom setup`, `prove`, `mcp` and `version` are implemented (`cli.py`); only `conquer` is not wired (`cli.py:16`). `README.md:47` is marked as illustrative.

**10. Wording for the owner to review (not code drift).**
`README.md:3`, `:5`, `:19` and `:763`, and `pyproject.toml:4` ("mathematically proven", "mathematically guaranteed", "world's first"). Owner decisions; no replacement text here.

**21. The README asks for JDK 21; setup asks for what the Ghidra needs.**
`README.md:651`, `:709-711` and `:727` say JDK 21. `drdoom setup` now reads `application.java.min` from the Ghidra it finds (`setup.ghidra_java_min`, `setup.py:277-287`) and asks for that version: JDK 25 for Ghidra 12.2, the release `drdoom setup --yes` downloaded on 2026-12-23. The plugin's SETUP ERROR names the same version (`mcp_server.py:810`). `spike/linux-e2e2/REPORT.md:38` notes this too. A user who follows the README installs JDK 21, and Ghidra 12.2 then fails to start.

**22. "The Linux backends ... have not yet run in this test suite".**
`README.md:526-527`. `rd/linux-e2e` and `rd/linux-e2e2` are merged, and `spike/linux-e2e2/REPORT.md` ("Sandbox and watchdog") ran `tests/test_sandbox.py` and `tests/test_build.py` on Ubuntu 24.04 with and without bubblewrap. Only the AppArmor case is still unrun (simulated).

## Docstrings, examples and spike notes versus the code

**11. The module docstring says assumptions are "recorded in every certificate"; they are not.**
`equiv.py:17`. The certificate header only says "under the assumptions in drdoom/equiv.py" (`equiv.py:1128`). Some assumptions appear as `(assert ...)` lines, and the rest are in the structure of the formula ([certificates.md](certificates.md)). The examples' `verdict.json` files do list A1-A11 in full.

**12. Two different "A8"s.**
`sleigh_fixes.py:32`, `:45`, `:423`, `:460`, `:641` and `:667` say "A8" for the float assumption (round to nearest even, default MXCSR and FPCR). That is assumption A8 of `spike/floats/PLAN.md`. In `equiv.py:48`, which certificates point to, A8 is the stack-argument-slot assumption. `replay.py:216` says "the float plan's assumption A8", which is clear; the others are not.

**13. `examples/` were built without `-std=gnu17`.**
The examples were regenerated in the current format by `70d0a8f` (all header lines, A1-A11 in `verdict.json`), so the old entry is fixed. But that was before `0bce635` pinned `-std=gnu17` in `build.RECOMPILE_CFLAGS` (`build.py:40`), so the flags recorded in `examples/*/verdict.json` (`recompile_flags`) and in each certificate's `; recompiled with:` line are not the flags drdoom uses now. The certificates still check (`unsat`, `sat` for the counterexample; [certificates.md](certificates.md#re-check-with-the-re-checker-spikerecheck)). Regenerate with `examples/generate.py` (the arm64 example needs macOS).

**23. The re-checker's README miscounts one lemma file.**
`spike/recheck/README.md:101` says the three example lemma files have "46, 156 and 125 blocks". `examples/header_sum/header_sum.lemmas.smt2` has 157, as its own header and `examples/README.md` say; `recheck.py` itself reports "157 of 157".

## After `main-holes-6` merges

These are written against `main-holes-6` at `9f50cba`, not yet merged into `main`. Line numbers are for that commit.

**24. The README doesn't mention the vector argument registers at calls, or the new refusals.**
`README.md:342-363` (the "equivalent" section, on the sequence of calls) lists the argument registers compared at a call, but not the vector argument registers, which are now left out with the `fargs` label where they can differ (`equiv.py:105-109`, `equiv.Differ._vector_arg_twins`). The README's assumptions list (`README.md:387-501`) also doesn't say that calls to functions that return twice, to cold parts or into the middle of a function, and to code that breaks the calling convention are refused (`verify.Pair.call_refusal`), nor that reads of unmodelled system registers, every arm64 `msr`, `RMIF` and the LSE atomics are refused (`symex.Executor._entry_byte`, `sleigh_fixes.py`). The docs here cover them ([trusted-base.md](trusted-base.md)).

**25. The examples' `verdict.json` will state the old A2.**
`examples/*/verdict.json` (`assumptions`) quote A2 as "lies in [STACK_LO, STACK_HI); the stack window ... does not overlap either binary image". `equiv.py:19-23` now assumes only an aligned stack pointer whose 64 KiB on either side misses the images, and the certificates' `(assert ...)` lines change with it. Regenerate the examples after the merge (also fixes entry 13).

**26. A test docstring points at a file that is not on the branch.**
`tests/test_liftfuzz_findings.py:1-2` cites `spike/liftfuzz/LIFTFUZZ.md`, and `sleigh_fixes.py:145` and `:148` cite `spike/liftfuzz`. Neither is on `main-holes-6`; they are on `origin/rd/liftfuzz`.

**27. "Known gaps" counts two ways to a wrong PROVEN; the tests keep a third.**
`README.md:503-510` says every gap found is fixed or refused "except two". `tests/test_liftfuzz_findings.py:100-110` keeps x86 `LAHF` reading the AF flag, which Ghidra never computes, as a strict expected failure: there `equiv.check` says `PROVEN` for code that behaves differently. It is a known Ghidra limit (`spike/SEMANTICS-VALIDATION.md` 1.6), not new, but the README's count leaves it out.

## Things in these docs I could not check

- **The test suite and a full plugin run** were not run for this update (the suite takes about 45 minutes). For `main-holes-6` I only ran one proof (`abs_diff`, x86-64) to see the new A2 lines in a certificate; it was `PROVEN`, and z3 answered `unsat` on the certificate.
- **The Ghidra download** in `drdoom setup`: no network access to GitHub from this machine (the lookup fails with an SSL error, output in [install.md](install.md)).
- **Linux**: everything in [install.md](install.md#linux-notes) and [security.md](security.md) about Linux comes from `spike/linux-e2e2/REPORT.md` and from reading `setup.py` and `sandbox.py`. I did not run drdoom on Linux. Ubuntu 23.10+ with its AppArmor restriction on has not been run by anyone yet (only simulated).
- **JDK 25 on macOS**: the report says Ghidra 12.2 probably needs JDK 25 on macOS too; not tested there.
- **The coverage numbers** in [limits.md](limits.md) are from runs on `c46cc83` (zlib, mutation test) and `ceec6a1` (liblzma, fresh corpus), before the Part B, A6, A7 and address-literal changes. They have not been re-measured. `spike/rd11b/results/RESULTS.md` (a newer true-source survey on the dev split) is not summarised in these docs yet.
- **Pending work that will change some "not supported" reasons**: ending paths at calls that never return (`spike/noreturn/DESIGN.md`), a label for memory faults (`spike/rd-memfault/DESIGN.md`), float proofs (`spike/floats/PLAN.md`) and a fix for recursive calls (`spike/review/RECURSION-CX.md`). Re-check [limits.md](limits.md) and [trusted-base.md](trusted-base.md) when they land.

## Fixed since the last version of this page

- 14 (`drdoom setup` passed Python 3.13): setup now checks for exactly 3.12.
- 15 (`--function` help): now says thunks and import stubs are never proved.
- 16 (marker names in the server's instructions): now `BEGIN-BINARY-DATA-<random>`.
- 17 (UNKNOWN for floats missing from the agent texts) and 20 (labels described as about declared types only): `skills/prove/SKILL.md` and `src/drdoom/prompts/agent_rules.md` now cover both, and labelled `TESTED` too.
- 18 (rules the prompt states but nothing checks): attributes, vector types and the per-field `_Static_assert` are now enforced by `scribe.check`.
- 19 (the planning note on `.c` files): `spike/OUTPUT-AND-UI-OPTIONS.md` now puts UNKNOWN and rejected attempts in `attempts/`.
