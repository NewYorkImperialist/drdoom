# drdoom

> **Draft.** Written against the code at commit `82dd86d`. Where a page says "I could not run this", it means it. Differences between the README and the code are listed in [MISMATCHES.md](MISMATCHES.md).

## What it is

drdoom is a decompiler that checks its own answers.

You give it a stripped binary. For each function, a language model writes C. drdoom compiles that C with clang. Then it asks an SMT solver (Z3) one question:

> Is there any input for which the original machine code and the compiled C behave differently?

If the solver says no, the function gets the verdict `PROVEN` and a certificate file you can re-check with another solver. If it says yes, you get that input. The model sees it and tries again, up to three times.

When no proof is possible (loops that are too long, instructions the prover does not model), drdoom runs both versions on random inputs and reports `TESTED`. That is weaker evidence, and the verdict says so.

## What it is not

- **Not a source-code recovery tool.** It proves that the C you get behaves like the machine code. It does not recover the original source, comments, types or names. Names and comments are the model's guesses and are not part of any proof.
- **Not a proof about the C language.** The proof is about the machine code that clang produces from the C, with the flags drdoom records. Another compiler or other flags can give different behavior.
- **Not unconditional.** Every proof rests on assumptions: that Ghidra's instruction semantics are right, that callers follow the calling convention, and more. See [trusted-base.md](trusted-base.md).
- **Not finished.** The README calls this Phase 0. The prover is small-function software today: in a survey of zlib (using zlib's own source as the "recovered" C) it proved or bounded 35 and 38 of 78 functions, which is 10% and 12% of the code by size, and almost all of them short. See [limits.md](limits.md).
- **Not a sandbox.** It parses hostile binaries and compiles model-written C on your machine. See [security.md](security.md).
- **Not a floating-point tool.** Functions that take, return or call something with `float`, `double` or vector values are not proven. They fall back to testing.

## Who it is for

Reverse engineers and security people who want decompiler output they can trust more than "a model said so". You do not need to know formal verification. You need to know three words:

- **Equivalent**: for every input, the same return value, the same calls, the same memory writes outside the function's own stack frame. See [verdicts.md](verdicts.md).
- **Certificate**: a text file (`.smt2`) holding the question the solver answered. See [certificates.md](certificates.md).
- **Assumption**: something drdoom takes as given. Listed in [trusted-base.md](trusted-base.md).

## A two-minute tour

You can try the verification step with nothing but a solver. The repository ships four finished examples in `examples/`.

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uvx --from z3-solver z3 examples/clamp/clamp.smt2   # or, after `uv sync`: uv run z3 examples/clamp/clamp.smt2
```

Expected output: `unsat`. It means: no input makes the recovered C and the original machine code differ.

```sh
uvx --from z3-solver z3 examples/clamp-counterexample/clamp.query.smt2
```

Expected output: `sat`. That example has a planted off-by-one, so the solver finds a difference.

The real workflow, in the Claude Code plugin ([install.md](install.md)):

1. Ask Claude Code to decompile a binary, or run `/drdoom:prove /path/to/binary`.
2. The plugin's MCP server runs Ghidra once and lists the functions, callees first.
3. For each function, Claude writes C and submits it with `drdoom_prove`.
4. drdoom answers with a verdict. On a counterexample, Claude fixes the C and resubmits.
5. At the end you get a table of verdicts, one `<name>.c` per accepted function, a `.smt2` certificate for each proven one, and `report.json`, in `./drdoom-out/<binary name>/`.

A full example with real output is in [how-it-works.md](how-it-works.md).

## Pages

| Page | Contents |
|---|---|
| [install.md](install.md) | Plugin, standalone CLI, `drdoom setup`, supported systems |
| [how-it-works.md](how-it-works.md) | The pipeline, with one worked example |
| [verdicts.md](verdicts.md) | Every verdict, what it promises, what it does not |
| [certificates.md](certificates.md) | The `.smt2` files and how to re-check them |
| [trusted-base.md](trusted-base.md) | Every assumption a proof relies on |
| [security.md](security.md) | Threat model and what is not protected |
| [limits.md](limits.md) | Targets, loops, floats, measured coverage |
| [outputs.md](outputs.md), [terminal-ui.md](terminal-ui.md) | Stubs: waiting on the owner's decision |
| [MISMATCHES.md](MISMATCHES.md) | Where README, prompts, skills or docstrings disagree with the code |
