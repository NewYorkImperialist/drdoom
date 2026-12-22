```
██████╗ ██████╗ ██████╗  ██████╗  ██████╗ ███╗   ███╗
██╔══██╗██╔══██╗██╔══██╗██╔═══██╗██╔═══██╗████╗ ████║
██║  ██║██████╔╝██║  ██║██║   ██║██║   ██║██╔████╔██║
██║  ██║██╔══██╗██║  ██║██║   ██║██║   ██║██║╚██╔╝██║
██████╔╝██║  ██║██████╔╝╚██████╔╝╚██████╔╝██║ ╚═╝ ██║
╚═════╝ ╚═╝  ╚═╝╚═════╝  ╚═════╝  ╚═════╝ ╚═╝     ╚═╝
```

**The world's first agentic reverse engineer with formally verified output.**

drdoom takes a stripped binary and recovers readable C for each function. Then it
proves, with an SMT solver, that the recovered C compiles back to machine code that
behaves the same as the original. When it can't prove that, it says so, and tells
you what it did instead.

> **Status: Phase 0, in progress.** Nothing here is benchmarked yet. The CLI below
> is planned and under construction.

## How it works

drdoom is a Python 3.12 command-line tool. It supports x86-64 ELF and ARM64 Mach-O
binaries. For each function in the binary it:

1. **Lifts** the machine code to Ghidra P-code (via [pypcode](https://github.com/angr/pypcode))
   and gets Ghidra's decompiler output (via [PyGhidra](https://github.com/NationalSecurityAgency/ghidra/tree/master/Ghidra/Features/PyGhidra)).
2. **Writes C.** Claude (Anthropic's model) reads the decompiler output and writes
   clean C with meaningful names and types.
3. **Recompiles and proves.** The C is compiled with clang, and the
   [Z3](https://github.com/Z3Prover/z3) SMT solver checks that the recompiled machine
   code is equivalent to the original machine code.
4. **Falls back to testing.** If the proof can't finish, drdoom runs both versions
   in the [Unicorn](https://www.unicorn-engine.org/) emulator on fuzzed inputs and
   compares them (differential testing).
5. **Repairs.** If the two versions differ, drdoom produces a concrete
   counterexample input that replays on both, and gives it back to Claude to fix
   the C. Then it goes back to step 3.

## Verdicts

Every function ends with one of these verdicts:

| Verdict | Meaning |
|---|---|
| **PROVEN** | SMT proof of equivalence. Loop-free code. |
| **BOUNDED** | Proven equivalent up to N loop iterations. *(planned)* |
| **TESTED** | No proof; the two versions agreed under differential testing. |
| **COUNTEREXAMPLE** | The two versions behave differently. Comes with an input that shows it on both. |

## Certificates

Each proof is exported as a standard SMT-LIB certificate (`.smt2`). You don't have
to trust drdoom's own solver run: re-check any certificate with an independent
solver such as [z3](https://github.com/Z3Prover/z3) or [cvc5](https://cvc5.github.io/).

## What "equivalent" means

Two versions of a function are equivalent when, for every input, these observables
match:

- the return value, at its declared width;
- the sequence of calls: each call's target and arguments, and the memory visible
  to the callee at the time of the call;
- callee-saved registers and the stack pointer on return;
- the return target;
- all memory outside the function's own stack frame.

Anything else (scratch registers, the contents of the function's own frame,
instruction order, register allocation) is allowed to differ.

## Trusted base and assumptions

A proof is only as good as what it rests on. drdoom assumes:

- Ghidra's SLEIGH instruction semantics are correct for the instructions involved.
- The stack pointer is ABI-aligned on entry, and the stack frame does not overlap
  the binary's own memory.
- Pointer arguments do not point into the callee's own stack frame.
- Callees are unknown functions of what they can observe: their results depend only
  on their arguments and the memory visible to them.

The proof is about the recovered C **as compiled by clang with the recorded
flags**. A different compiler, different flags, or undefined behavior that another
compiler exploits differently is outside what the proof covers.

## Related work

| Project | Uses an LLM | Verifies output | What it checks |
|---|---|---|---|
| [Kong](https://github.com/amruth-sn/kong) | Yes | No | Names functions with an LLM and Ghidra; no verification. |
| [Fission](https://github.com/fission-systems/Fission) | No | Partly | Per-function differential testing and SMT checks, but its SMT proofs compare its own internal IRs, not the output against the machine code. |
| SymDec, D-LiFT, DecIR and others | Varies | Partly | Academic research prototypes that check single functions. |
| drdoom | Yes | Yes | SMT proof that the recompiled output matches the original machine code, with exportable certificates. |

## Status

**Phase 0, in progress.** The first milestone is a prover spike:

1. about 10 hand-written, loop-free C functions;
2. then zlib;
3. then liblzma.

No benchmarks have been run and no results are claimed yet.

## Roadmap

- Bounded loop proofs (the BOUNDED verdict).
- Loop invariants proposed by Claude and checked by Z3, for full proofs of functions
  with loops.
- Whole-binary runs, with functions processed in call-graph order.
- Benchmarks on zlib and liblzma.
- Model comparison: Claude Fable 5.2 vs Claude Opus 5.6.

## Install and run

*Planned CLI, under construction. These commands don't all work yet.*

Requirements: Python 3.12, [uv](https://docs.astral.sh/uv/), clang, Ghidra with
JDK 21, and Claude API credentials.

```sh
uv sync
ant auth login   # or set ANTHROPIC_API_KEY, ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart
uv run drdoom setup            # checks Python, clang, Ghidra + JDK 21, z3, credentials;
                               # offers to download Ghidra if it's missing
uv run drdoom prove <binary>
```

## License

License: TBD (private pre-release).
