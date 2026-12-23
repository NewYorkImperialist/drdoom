# Trusted base

A proof is only as good as what it rests on. This page lists everything a `PROVEN` or `BOUNDED` verdict takes on trust. Each item is one paragraph, with the place in the code.

The code lists eight assumptions, `A1`-`A8`, in the module docstring of `src/drdoom/equiv.py`. The README states most of them in plain words, without numbers. A few more facts the prover takes as given are not in that list; they are items 11, 12, 14 and 16 below. [MISMATCHES.md](MISMATCHES.md) has the differences that remain.

Items 1 to 4 are about the tools. Items 5 to 12 are about the entry state and the world around the function. Items 13 to 17 are about what is compared and what is built.

## The tools

**1. Ghidra's instruction semantics (A1).** The prover does not know what `cmovae` or `ldrsb` does. It reads Ghidra's SLEIGH description of each instruction, through pypcode. If that description is wrong, the proof can be wrong. This matters most when the original and the recompiled code use *different* instructions for the same computation, which is common (a different compiler, different flags, a different target). drdoom patches the descriptions of some instructions that were seen to disagree with real CPUs (`src/drdoom/sleigh_fixes.py`, from `spike/SEMANTICS-VALIDATION.md`: the AArch64 sign-extending byte and halfword loads, `LDAPR`, 32-bit `SBCS`/`NGCS` into `wzr`, x86-64 `LZCNT` with destination equal to source, and `BSF`/`BSR`/`TZCNT`). That validation covered about 358 AArch64 and 220 x86-64 instruction forms, on an Apple M1 and under Rosetta, not on a real x86-64 CPU. Everything else is trusted. The prover uses the SLEIGH files in the `pypcode` package, which can differ from the ones in your Ghidra install.

**2. The symbolic executor.** `src/drdoom/symex.py` turns each P-code operation into a Z3 formula. It also has its own models for eight SLEIGH "user operations" (a few NEON and SSE instructions: `NEON_umull`, `NEON_smull`, `NEON_uqsub`, `NEON_uqxtn`, `NEON_uqxtn2`, `packssdw`, `psubusw`, `pshuflw`). An instruction with any other user operation, or with floating-point P-code, makes the function `UNSUPPORTED`. A bug in the executor can produce a wrong `PROVEN` even if SLEIGH is right. The random testing in step 5 of the [pipeline](how-it-works.md) is the only check on this layer, and it uses a model built the same way.

**3. Z3.** drdoom asks Z3 `unsat?`. A bug in Z3 can give a wrong `unsat`. The certificate lets you ask a second solver (see [certificates.md](certificates.md)). That removes the dependence on Z3 alone. It does not remove items 1 and 2.

**4. Binary parsing.** LIEF reads the ELF or Mach-O file. drdoom trusts it for segment addresses and contents, which sections are read-only, and symbols. Ghidra's function list and function boundaries are also trusted: the "original function" is the bytes from the entry to the end of Ghidra's function body (`pipeline.function_code`). If Ghidra cuts a function short or merges two, the proof is about those bytes.

## The entry state and the world

**5. The stack pointer at entry (A2).** It is aligned as the ABI says (16 bytes, minus the 8 that `call` pushed on x86-64) and lies between `0x7000_0000_0000` and `0x7FFF_FFFF_0000`. The stack window `[sp - 0x10000, sp)` does not overlap either binary image. This window is "the function's own frame": nothing in it is compared, and calls cannot change it. A function that uses more than 64 KiB of stack, or one that writes below its window, is outside what the proof describes.

**6. Pointer arguments are not into the frame, or at the return address (A3).** No integer argument register holds an address in the stack window. On x86-64, none holds an address in the 8 bytes at the entry stack pointer, where `call` stored the return address. No real caller can pass a pointer into a frame that does not exist yet. The prover needs this because otherwise the solver aims a pointer at the function's own spill slots, and the two versions lay out their frames differently.

**7. Other pointers are not into the frame either (A6).** The same holds for every address the function did not compute from its own stack pointer: a pointer it loads from memory, a pointer a callee returns, and any offset from them. Each load or store through such an address adds this fact to the path (`symex.Executor._assume_outside_frame`). A6 has one exception: an address handed back by a callee that was given a pointer into the frame may point into the frame (see item 10). It is in the assumption list in `equiv.py`.

**8. The return-address slot (x86-64).** At entry, the 8 bytes at the stack pointer hold the return address. They are outside the stack window, so they are compared like any other memory, and the return target is compared. Items 6 and 7 keep every other pointer away from them. On arm64 the return address is in `x30`, which is an ordinary input register, and the return target is compared.

**9. The direction flag is clear at entry (A5, x86-64).** The ABI requires it. The prover adds `DF = 0` to its assumptions.

**10. Callees (A4, A7, A8).** A callee is an unknown function. Each call is an observable event, and drdoom assumes:
- the call's result depends only on what the callee can see, and is the same in both versions **in the bytes the callee's ABI makes it define** (the declared width; Apple arm64: 32 bits for `char` and `short`). The bits above are separate unknowns per version, unless the proof needs them to be zero, as the prototype says; then the verdict is labelled `PROVEN (assumes result types of g)`. A callee whose own recovered C was not proven lends no prototype to its callers;
- the call changes memory outside the stack window in some unknown way, the same in both versions;
- the callee preserves the callee-saved registers and the stack pointer, and clobbers the caller-saved registers, the flags and the vector registers with unknown values;
- the callee returns. A callee that never returns (like `exit`) is treated as one that does;
- **A7.** A callee that may reach the caller's frame (a pointer into it is in an argument register, a declared stack argument, or anywhere in the live frame, at this call or an earlier one) may read and write every byte of the live frame, saved-register slots included, and leaves the same bytes there in both versions. It does not write the caller's return address or anything above the caller's entry stack pointer. Addresses it hands back don't point at that return address (x86-64) or at a slot from which the caller restores a register. If the two versions lay the frame out differently where the callee can look, the function is `UNSUPPORTED`;
- **A8.** A callee may overwrite the stack-argument slots its signature declares. The caller doesn't read back its undeclared outgoing stack-argument slots after a call (compiled code never does).

Because the prover requires both versions to make the same calls with the same arguments and visible memory, a shared fresh result is enough. What it cannot catch is a callee whose real behavior depends on something the model does not compare.

**11. Memory.** Every address holds a byte, and loads and stores to any address succeed. Faults are modelled only in two places: x86-64 divide errors, and stores into read-only memory. A load from an unmapped address does not crash in the model.

**12. Read-only memory.** Bytes the system loader maps read-only, after every relocation, are treated as constants (stated as facts about initial memory): ELF segments without write permission and the RELRO range on Linux, Mach-O segments that are read-only at run time on macOS, including `__DATA_CONST`. Relocation tables are decoded the way the loader reads them, not from section headers, and anything drdoom cannot decode drops the facts it could affect. The page size is not in the file, so only what is read-only at the largest page size the layout allows (up to 64 KiB on arm64 Linux) counts. Stores into read-only memory or code are crashes. A binary that changes its own read-only data at run time (for example with `mprotect`) breaks this.

## What is compared, and what is built

**13. Declared types.** The function's own signature comes from clang's IR of the recovered C, not from the prototype text, and the prototype must agree with it. A plain `PROVEN` compares whole registers and every argument at 8 bytes, so it rests on no declared width. A labelled verdict rests on the declared types it names. `void` is checked against callers in the original binary (`retuse`); a return-type label is rejected when those callers read more bytes than the type has.

**14. Crashes.** If both versions crash, drdoom assumes nothing reads the memory of the crashed program afterwards (no crash handler that inspects it).

**15. The compiler and its flags.** The proof is about the machine code that this clang produces from the C with the flags in `build.py`, recorded in `report.json` and in each certificate's header (listed in [how-it-works.md](how-it-works.md)): `-nostdinc -isystem <clang's include folder> -O2 -ffreestanding -fno-builtin -fno-inline-functions -fno-vectorize` and others. The recompiled code is always built as an ELF for Linux, even when the original is a Mach-O. For arm64 Mach-O originals, drdoom compiles with Apple's calling rules and retargets the result (`build._compile_apple_arm64`). If a different clang version emits different code for the same C, the proof does not carry over.

**16. Single thread.** No other thread, signal handler or device changes memory while the function runs. Atomics and memory ordering are not modelled.

**17. What counts as a difference.** The set of observables in [verdicts.md](verdicts.md) is what "equivalent" means. A difference outside that set (timing, the contents of the function's own frame, scratch registers, the order of two independent instructions) is not a difference.

## What testing adds

The random runs in Unicorn are not part of the proof. They catch some prover bugs after the fact (`PROVER_BUG`). They use the same callee model and the same entry-state assumptions as the prover, so they cannot find a wrong assumption.

## Known weak points

`spike/SOUNDNESS-AUDIT.md` (2026-12-22) and the independent reviews in `spike/review/` list ways to get a wrong `PROVEN`. Each one found so far has a failing-before regression test (`tests/test_soundness.py`, `test_review_regressions.py`, `test_holes_f2.py`, `test_holes_u3.py`, `test_binfmt_*`) and is fixed or made conservative (`UNSUPPORTED`), except: (a) memory faults are not modelled, so a version that dereferences a bad pointer where the other does not can be `PROVEN` (item 11); (b) a store that writes back the same value into memory that is read-only on some systems only can be `PROVEN` equal to no store. The current list is in `spike/launch/READINESS.md`. A mutation test on zlib (623 broken copies, `spike/mutation/MUTATION.md`) produced no wrong `PROVEN`; it was run on an earlier prover than the current one. Treat `PROVEN` as strong evidence, not as a guarantee.
