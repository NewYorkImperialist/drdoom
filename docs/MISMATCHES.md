# Mismatches between the docs, prompts, skills and the code

Found while writing these pages. Checked against commit `82dd86d`. Each entry says what is written, where, and what the code does, with `file:line`. "By reading" means I traced the code but did not run it. Entries are ordered by how much they can mislead a user or an agent.

Nothing outside `docs/` was changed.

## A. Things that change what a user can rely on

**A1. `PROVEN_ASSUMING`, `BOUNDED_ASSUMING` and `ASSUMES` lines do not exist.**
Planning notes describe them: `spike/RETURN-WIDTH-PLAN.md:20`, `:40`, `:59`. `src/drdoom/contract.py:3-6` says the label text "lands here later". The code defines no such verdict (`equiv.py:39`, `pipeline.py:43-45`) and writes no `ASSUMES` line (`equiv.py:330-347`, `_certificate`). Any text that mentions them describes a plan.

**A2. The README lists four verdicts; the code has more.**
`README.md:103-104` ("Every function ends as PROVEN, BOUNDED, TESTED, or COUNTEREXAMPLE") and the table at `README.md:124-129`. The pipeline's verdicts are `PROVEN, BOUNDED, TESTED, UNKNOWN, COUNTEREXAMPLE, FAILED, REFUSED, PROVER_BUG` (`pipeline.py:43-45`). The prover also answers `UNSUPPORTED` and `LOOP` (`equiv.py:39-40`). `UNKNOWN` is a real end state: `pipeline.py:484-486` (every random run faulted). The agent-facing texts also leave verdicts out: `agent_rules.md:25-29` omits `UNKNOWN`, `FAILED` and `PROVER_BUG`; `skills/prove/SKILL.md:22` mentions `PROVER_BUG` but not `UNKNOWN`.

**A3. "Proven for every input" leaves out the assumptions.**
`skills/prove/SKILL.md:9`, `src/drdoom/prompts/agent_rules.md:25`, `mcp_server.py:713` (the `drdoom_prove` docstring) and `mcp_server.py:775`, `:779` (the text the agent sees after a proof) all say the compiled C equals the machine code "for every input", with no mention of assumptions or of the declared-width caveat. The README says "under its stated assumptions" (`README.md:19-20`). The agent shows the user the sentence from the tool result.

**A4. The README's "Known gaps" are out of date, in both directions.**
`README.md:337-342` lists floating-point and vector values, stack-passed and variadic arguments, results written through pointers to caller locals, struct returns, crashes, and x86 bit-scan instructions as cases where "the prover says PROVEN but the two versions differ". The code now has handling for each: floats are `UNSUPPORTED` (`equiv.py:211-213`, `symex.py:619`, `:857-859`), stack and variadic arguments are compared (`symex.py:799-817`), pointers into the frame passed to callees are `UNSUPPORTED` (`symex.py:862-866`), the second return register is compared (`equiv.py:174-176`), x86 divide errors and read-only stores are crashes (`symex.py:541-542`, `:896-917`), bit-scans have closed forms (`sleigh_fixes.py:12-13`). The independent review (`spike/review/PROVER-REVIEW.md`) found 12 further ways to a wrong `PROVEN` in `eab9b9c`, some since fixed by `d08adb3`. I did not re-run them. So the README neither lists what is still open nor what is fixed.

**A5. The README says no benchmarks exist; one does.**
`README.md:9-10` and `:402` ("No benchmarks have been run and no results are claimed yet"). `spike/zlib/SURVEY.md` measures prover coverage on zlib 1.3.1, without a model. There is no liblzma survey: `spike/lzma/SURVEY.md` does not exist, and the README roadmap (`README.md:409`) lists it as future work.

**A6. The trusted-base list in the README is shorter than what the code assumes.**
`README.md:317-328` has four bullets. `equiv.py:12-19` has `A1`-`A5`. `A6` appears only in a docstring (`equiv.py:89`) and in `symex.py:357`, `:884`. `equiv._assumption_text` (`equiv.py:295`) builds the list that goes into `Result.assumptions` and `examples/*/verdict.json` by splitting the module docstring, so `A6` is never in it. Not listed anywhere user-facing: the 64 KiB stack window (`symex.py`, `Inputs.stack_max`), the zero-extension of callee results to the callee's *recovered* prototype width (`symex.py:840-842`), that callees return and leave callee-saved registers alone, that loads and stores to any address succeed (`symex.py:5-11`), and that read-only sections are constants. [trusted-base.md](trusted-base.md) lists them.

**A7. The module docstring says assumptions are "recorded in every certificate"; they are not.**
`equiv.py:12`. The certificate header only says "under the assumptions in drdoom/equiv.py" (`equiv.py:336`). Some assumptions appear as `(assert ...)` lines in the formula, and some are in its structure ([certificates.md](certificates.md)).

**A8. A valid C file is refused when clang's header includes the system header.**
`README.md:356-359` says the build step refuses C that opens "anything but the C itself and clang's own headers", which implies `<stdint.h>` is fine. On Ubuntu 24.04 with clang 18.1.3 and `-ffreestanding`, clang's own `stdint.h` still evaluates `__has_include_next(<stdint.h>)`, the `-MD` list names `/usr/include/stdint.h`, and `build._check_opened_files` (`build.py:303-314`) rejects every C file that includes `<stdint.h>`. Run: 43 of the 64 test failures have this error message. By reading and one direct check, I believe this affects any such clang. I did not test other versions.

## B. Wrong or stale details in the README

**B1. "After three rounds without success, the function keeps its COUNTEREXAMPLE verdict."** `README.md:246-247`. Only if the last problem was a counterexample. After a build error or a lint failure the verdict is `FAILED` (`pipeline.py:614-622`).

**B2. "If the solver can't decide in time ... TESTED".** `README.md:235-238`. Also true for `UNSUPPORTED` and `--loop-bound 0`, and when every random run faults the verdict is `UNKNOWN` (`pipeline.py:469-487`).

**B3. `drdoom setup` description.** `README.md:482-484` says it checks "Python, clang, Ghidra + JDK 21, z3, credentials". It also checks lld, four Python modules, pyghidra and (macOS) the SDK (`setup.py:443-454`). The `z3` check is the optional command-line program (`setup.py:164`, `:167`), not the Python module. The credentials check is **not** optional: `drdoom setup` exits 1 without credentials (`cli.py:171`, `setup.py:457-459`) although the same check says the plugin does not need them (`setup.py:303`). `README.md:473` marks credentials "only for `drdoom prove`".

**B4. Python version.** `README.md:470` and `setup.py:103` accept "3.12" and `>= 3.12`. `pyproject.toml:8` requires `>=3.12,<3.13`, so a 3.13 interpreter passes `drdoom setup` and then cannot install the package. (Seen here: `python3` is 3.13, and `uv` selected 3.12.3.)

**B5. "The CLI shown below is planned".** `README.md:9-10`, `:425`. `drdoom setup`, `prove`, `mcp` and `version` are implemented (`cli.py`). `conquer` is not wired (`cli.py:15`, `:280-290`). `README.md:36-46` is marked illustrative.

**B6. Supported targets.** `README.md:150-153` lists x86-64 ELF and AArch64 Mach-O (and ELF). The loader also accepts Mach-O x86-64 (`binfmt.py:93-96`, `contract.py:17`), untested; and for fat Mach-O it reads only the first slice (`binfmt.py:109`).

**B7. `z3 clamp.lemmas.smt2 | sort | uniq -c # e.g. "28 unsat"`.** `README.md:269`. For the shipped `clamp` the count is 46 (I ran it). It says "e.g.", so this is minor.

**B8. "stops before starting if more than 200 functions would be proved".** `README.md:377-378`. The check runs after the Ghidra analysis (`pipeline.py:522-527`).

**B9. "every preprocessor line is checked".** `README.md:357`. That is the lint in `scribe.py:576-591`, run by `pipeline.lint` and not in `build.py`. The build step checks the opened files and `asm`, `.incbin` and include probes (`build.py:166-169`, `:317-329`). In the plugin the lint runs too, via `check_candidate` (`pipeline.py:395`).

## C. Agent-facing text versus the server

**C1. BOUNDED functions are offered again as "next".** `mcp_server.py:214` treats only `proven`, `tested` and `unknown` as done in `next_todo`. A `bounded` function (status string `bounded`, from `rep.verdict.lower()`, `mcp_server.py:269`) is considered still to do. By reading, the `Next:` hint can point back to a function that has a `BOUNDED` verdict. `drdoom_function` also prints "Already ... Resubmitting is allowed" only for `proven`, `tested`, `unknown` (`mcp_server.py:666-667`). `skills/prove/SKILL.md:15` says to skip `proven` or `tested`. I did not run this.

**C2. Status lists omit `bounded` and `failed`.** `mcp_server.py:152` and `:624` list the statuses without them.

**C3. "At most 3 fixes per function" is advice.** `mcp_server.py:114`, `skills/prove/SKILL.md:21`. The plugin server does not enforce it. After attempt 4 it only says to move on (`mcp_server.py:795-798`). The CLI enforces 3 repairs (`pipeline.py:66`).

**C4. Marker names.** `mcp_server.py:118` mentions `BEGIN-BINARY-DATA` and `END-BINARY-DATA`. The real markers have a random suffix: `BEGIN-BINARY-DATA-<hex>` (`scribe.py:204`).

**C5. "Run `uv run --project ${CLAUDE_PLUGIN_ROOT} drdoom setup`".** `skills/prove/SKILL.md:31`. That command has no `--extra ghidra`, so by reading the pyghidra check fails in that environment (`setup.py:150-155`); the plugin's own server command uses `--extra ghidra` (`.claude-plugin/plugin.json`). `README.md:480` runs `uv sync --extra ghidra` first. I did not run it in a plugin directory.

**C6. Compiler flags in the prompts are incomplete.** `scribe_system.md:3` says "-O2 -ffreestanding -fno-builtin". `agent_rules.md:33` adds `-fno-inline-functions -fno-vectorize -fno-slp-vectorize`. The real list is in `build.py:23-26`: also `-fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -fno-pic`, a `--target`, and on arm64 `-fsigned-char -ffixed-x18` (`arch.py:52`).

**C7. Rules the prompts state but nothing checks.** `scribe_system.md:32` ("no vector types, no `__attribute__` annotations") and `:34` (a `_Static_assert` per struct field) are not enforced by `scribe.check` (`scribe.py:594-614` rejects only `volatile`, `asm`, `__builtin_`, bad directives and bad names). A C file that breaks them compiles, and the prover then decides.

## D. Other

**D1. `drdoom prove --function` help.** `cli.py:221` says "Default: all functions". Thunks and import stubs are skipped (`pipeline.py:200-204`).

**D2. `spike/OUTPUT-AND-UI-OPTIONS.md:51` says `.c` files are written "any verdict".** The code writes rejected attempts to `attempts/<name>.c` (`pipeline.py:47-48`, `:659`; `mcp_server.py:276-291`).

**D3. "Re-check with z3 or cvc5".** `README.md:106` and `:253`. `pyproject.toml:51` has `cvc5` as a dev dependency, but no test or script uses it, and that package does not install the `cvc5` command-line program. I re-checked certificates through its Python API only ([certificates.md](certificates.md)). `spike/LAUNCH-PLAN.md:573` plans a CI job for it.
