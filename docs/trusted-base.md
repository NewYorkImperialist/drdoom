# Trusted base

A proof is only as good as what it rests on. This page lists everything a `PROVEN` or `BOUNDED` verdict takes on trust. Each item is one paragraph, with the place in the code.

The code itself lists only five assumptions, `A1`-`A5` (`src/drdoom/equiv.py`, module docstring), plus `A6` in a later docstring. The README lists four. The items below are what the code actually does, so some are not in either list. [MISMATCHES.md](MISMATCHES.md) has the differences.

Items 1 to 4 are about the tools. Items 5 to 12 are about the entry state and the world around the function. Items 13 to 17 are about what is compared and what is built.

## The tools

**1. Ghidra's instruction semantics (A1).** The prover does not know what `cmovae` or `ldrsb` does. It reads Ghidra's SLEIGH description of each instruction, through pypcode. If that description is wrong, the proof can be wrong. This matters most when the original and the recompiled code use *different* instructions for the same computation, which is common (a different compiler, different flags, a different target). drdoom patches the descriptions of some instructions that were seen to disagree with real CPUs (`src/drdoom/sleigh_fixes.py`, from `spike/SEMANTICS-VALIDATION.md`: the AArch64 sign-extending byte and halfword loads, `LDAPR`, 32-bit `SBCS`/`NGCS` into `wzr`, x86-64 `LZCNT` with destination equal to source, and `BSF`/`BSR`/`TZCNT`). That validation covered about 358 AArch64 and 220 x86-64 instruction forms, on an Apple M1 and under Rosetta, not on a real x86-64 CPU. Everything else is trusted. The prover uses the SLEIGH files in the `pypcode` package, which can differ from the ones in your Ghidra install.

**2. The symbolic executor.** `src/drdoom/symex.py` turns each P-code operation into a Z3 formula. It also has its own models for eight SLEIGH "user operations" (a few NEON and SSE instructions: `NEON_umull`, `NEON_smull`, `NEON_uqsub`, `NEON_uqxtn`, `NEON_uqxtn2`, `packssdw`, `psubusw`, `pshuflw`). An instruction with any other user operation, or with floating-point P-code, makes the function `UNSUPPORTED`. A bug in the executor can produce a wrong `PROVEN` even if SLEIGH is right. The random testing in step 5 of the [pipeline](how-it-works.md) is the only check on this layer, and it uses a model built the same way.

**3. Z3.** drdoom asks Z3 `unsat?`. A bug in Z3 can give a wrong `unsat`. The certificate lets you ask a second solver (see [certificates.md](certificates.md)). That removes the dependence on Z3 alone. It does not remove items 1 and 2.

**4. Binary parsing.** LIEF reads the ELF or Mach-O file. drdoom trusts it for segment addresses and contents, which sections are read-only, and symbols. Ghidra's function list and function boundaries are also trusted: the "original function" is the bytes from the entry to the end of Ghidra's function body (`pipeline.function_code`). If Ghidra cuts a function short or merges two, the proof is about those bytes.

## The entry state and the world

**5. The stack pointer at entry (A2).** It is aligned as the ABI says (16 bytes, minus the 8 that `call` pushed on x86-64) and lies between `0x7000_0000_0000` and `0x7FFF_FFFF_0000`. The stack window `[sp - 0x10000, sp)` does not overlap either binary image. This window is "the function's own frame": nothing in it is compared, and calls cannot change it. A function that uses more than 64 KiB of stack, or one that writes below its window, is outside what the proof describes.

**6. Pointer arguments are not into the frame, or at the return address (A3).** No integer argument register holds an address in the stack window. On x86-64, none holds an address in the 8 bytes at the entry stack pointer, where `call` stored the return address. No real caller can pass a pointer into a frame that does not exist yet. The prover needs this because otherwise the solver aims a pointer at the function's own spill slots, and the two versions lay out their frames differently.

**7. Other pointers are not into the frame either (A6).** The same holds for every address the function did not compute from its own stack pointer: a pointer it loads from memory, a pointer a callee returns, and any offset from them. Each load or store through such an address adds this fact to the path (`symex.Executor._assume_outside_frame`). This is documented only in a docstring and a comment (`equiv.py`, `assumptions()`; `symex.py`, `_assume_outside_frame`). It is not in the assumption text that goes into `verdict.json` or in the README.

**8. The return-address slot (x86-64).** At entry, the 8 bytes at the stack pointer hold the return address. They are outside the stack window, so they are compared like any other memory, and the return target is compared. Items 6 and 7 keep every other pointer away from them. On arm64 the return address is in `x30`, which is an ordinary input register, and the return target is compared.

**9. The direction flag is clear at entry (A5, x86-64).** The ABI requires it. The prover adds `DF = 0` to its assumptions.

**10. Callees (A4).** A callee is an unknown function. Each call is an observable event, and drdoom assumes:
- the call's result is a fresh 64-bit value, the same in both versions, chosen by the position of the call in the sequence. A result narrower than 8 bytes is zero-extended from the width in the *callee's recovered prototype* (`symex.Executor._call`). If that prototype is wrong, the compared bits are wrong;
- the call changes memory outside the stack window in some unknown way, the same in both versions, and never changes the window itself;
- the callee preserves the callee-saved registers and the stack pointer, and clobbers the caller-saved registers, the flags and the vector registers with unknown values;
- the callee returns. A callee that never returns (like `exit`) is treated as one that does;
- the callee never reads or writes this function's frame. A pointer into the frame that reaches a callee, as an argument or through memory, makes the function `UNSUPPORTED` instead (`symex.Executor._check_call`).

Because the prover requires both versions to make the same calls with the same arguments and visible memory, a shared fresh result is enough. What it cannot catch is a callee whose real behavior depends on something the model does not compare.

**11. Memory.** Every address holds a byte, and loads and stores to any address succeed. Faults are modelled only in two places: x86-64 divide errors, and stores into read-only memory. A load from an unmapped address does not crash in the model.

**12. Read-only memory.** Bytes in read-only, non-executable sections of both images (ELF sections that are allocated but not writable or executable; Mach-O non-writable segments' sections except `__unwind_info` and `__eh_frame`) are treated as constants, stated as facts about initial memory. Stores into them, and into non-writable executable segments, are crashes. A binary that changes its own read-only data at run time (for example with `mprotect`) breaks this.

## What is compared, and what is built

**13. Declared widths.** The return value and every call's arguments are compared at the widths in the prototype the model wrote (for the function) and in the callees' recovered prototypes. The upper bits of a narrower value are not compared. If a prototype is wrong, the proof compares the wrong thing. `void` is checked against callers in the original binary (`retuse`). Nothing else is.

**14. Crashes.** If both versions crash, drdoom assumes nothing reads the memory of the crashed program afterwards (no crash handler that inspects it).

**15. The compiler and its flags.** The proof is about the machine code that this clang produces from the C with the flags in `build.py` (listed in [how-it-works.md](how-it-works.md)): `-O2 -ffreestanding -fno-builtin -fno-inline-functions -fno-vectorize` and others. The recompiled code is always built as an ELF for Linux, even when the original is a Mach-O. For arm64 Mach-O originals, drdoom compiles with Apple's calling rules and retargets the result (`build._compile_apple_arm64`). If a different clang version emits different code for the same C, the proof does not carry over.

**16. Single thread.** No other thread, signal handler or device changes memory while the function runs. Atomics and memory ordering are not modelled.

**17. What counts as a difference.** The set of observables in [verdicts.md](verdicts.md) is what "equivalent" means. A difference outside that set (timing, the contents of the function's own frame, scratch registers, the order of two independent instructions) is not a difference.

## What testing adds

The random runs in Unicorn are not part of the proof. They catch some prover bugs after the fact (`PROVER_BUG`). They use the same callee model and the same entry-state assumptions as the prover, so they cannot find a wrong assumption.

## Known weak points

`spike/SOUNDNESS-AUDIT.md` (2026-12-22) and `spike/review/PROVER-REVIEW.md` (an independent review) list ways to get a wrong `PROVEN`. Several have been fixed since (see the commit log: floating-point and vector values, stack-passed and variadic arguments, two-register returns, divide traps, bit-scan instructions). The review found 12 more ways to get a wrong `PROVEN` in the version it reviewed (commit `eab9b9c`). The later commit `d08adb3` ("Review fixes: ...") fixed some of them. I did not re-run those reproductions on this commit, so I cannot say which are still open. Treat `PROVEN` as strong evidence and not as a guarantee until someone does.
