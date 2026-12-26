# Project

Where DrDoom stands, what comes next, and what it is built with.

[Back to the README](../README.md) · [All docs pages](index.md)

## Status

**Phase 0, in progress.** The first milestone is a prover spike:

1. about 10 hand-written, loop-free C functions, plus three loops (strlen-like,
   checksum, memcpy-like) for BOUNDED;
2. then zlib;
3. then liblzma.

No benchmarks have been run and no results are claimed yet.

## Roadmap

- Loop invariants proposed by Claude and checked by Z3, for full proofs of
  functions with loops.
- Whole-binary runs, with functions processed in call-graph order.
- Benchmarks on zlib and liblzma.
- Model comparison: Claude Opus 5.5 (the default) vs Claude Opus 5.6 and Claude Fable 5.2.

## Stack

- **Runtime**: Python 3.12, managed with [uv](https://docs.astral.sh/uv/)
- **Lifting**: [pypcode](https://github.com/angr/pypcode) (Ghidra SLEIGH / P-code)
- **Decompiler**: [Ghidra](https://ghidra-sre.org/) via [PyGhidra](https://github.com/NationalSecurityAgency/ghidra/tree/master/Ghidra/Features/PyGhidra)
- **Solver**: [Z3](https://github.com/Z3Prover/z3)
- **Emulation**: [Unicorn](https://www.unicorn-engine.org/)
- **Binary parsing**: [LIEF](https://lief.re/)
- **Toolchain**: [clang and lld](https://llvm.org/)
- **LLM**: [Anthropic SDK](https://github.com/anthropics/anthropic-sdk-python) with Claude
