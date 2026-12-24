# Trusted base

A proof is only as good as what it rests on. The "trusted base" is everything a `PROVEN` or `BOUNDED` verdict takes as given without checking it. If one of these things is false for your binary, the proof may be wrong.

Each item below starts with one plain sentence (**In short**), then gives the exact version (**Precisely**) and where it lives in the code.

The code numbers its assumptions `A1` to `A11`, in the docstring at the top of `src/drdoom/equiv.py`. Certificates point there ("under the assumptions in drdoom/equiv.py"). The README states the same assumptions in plain words, without numbers. This page follows the code's numbering, then lists the labelled assumptions (ones that show up in the verdict text), then a few facts the prover relies on that are not in the numbered list. [MISMATCHES.md](MISMATCHES.md) has the places where the README, the code and the agent texts still disagree.

A few words used below:

- **The original** is the function's machine code in your binary. **The recovered C** is the C the model wrote, and **the recompiled code** is what clang made of it.
- **The stack window**, or **the function's own frame**, is the 64 KiB of stack just below where the stack pointer was when the function started. The function's local variables live there.
- **A callee** is a function that the function calls. drdoom does not look inside callees. It treats each one as a black box (see A4).
- **Argument registers** are the registers that carry a call's first arguments (x86-64: RDI, RSI, RDX, RCX, R8, R9; arm64: x0 to x7). **The result register** is where a result comes back (RAX or x0; RDX or x1 for the second half of a 16-byte result).

## The tools

These are not in the numbered list, except A1, but every proof depends on them.

**A1. Ghidra's instruction descriptions.**
*In short:* drdoom trusts Ghidra's description of what each machine instruction does.
*Precisely:* the prover does not know on its own what `cmovae` or `ldrsb` does. It reads Ghidra's SLEIGH description of each instruction, through the `pypcode` package. If that description is wrong, the proof can be wrong. This matters most when the original and the recompiled code use different instructions for the same work, which is common. drdoom corrects the descriptions of some instructions that were seen to disagree with real CPUs (`src/drdoom/sleigh_fixes.py`, from `spike/SEMANTICS-VALIDATION.md`): the AArch64 sign-extending byte and halfword loads, `LDAPR`, 32-bit `SBCS`/`NGCS` into `wzr`, x86-64 `LZCNT` when the destination is the source, and `BSF`/`BSR`/`TZCNT`. It also corrects or refuses Ghidra's floating-point instructions ahead of float proofs (see [limits.md](limits.md#floating-point-and-vectors)). That validation covered about 358 AArch64 and 220 x86-64 instruction forms, on an Apple M1 and under Rosetta, not on a real x86-64 CPU. Everything else is trusted as Ghidra describes it. The prover uses the SLEIGH files inside the `pypcode` package, which can differ from the ones in your own Ghidra install.

**The symbolic executor.**
*In short:* drdoom's own code that turns instructions into a formula is trusted too.
*Precisely:* `src/drdoom/symex.py` turns each Ghidra P-code operation into a Z3 formula. It has its own models for eight SLEIGH "user operations" (a few NEON and SSE instructions: `NEON_umull`, `NEON_smull`, `NEON_uqsub`, `NEON_uqxtn`, `NEON_uqxtn2`, `packssdw`, `psubusw`, `pshuflw`). An instruction with any other user operation, or with floating-point P-code, makes the function `UNSUPPORTED` (no proof). A bug in the executor can give a wrong `PROVEN` even if Ghidra is right. The random testing after each proof ([how-it-works.md](how-it-works.md), step 5) is the only check on this layer.

**Z3.**
*In short:* the solver's "no difference exists" answer is trusted, unless you re-check it.
*Precisely:* drdoom asks Z3 whether the formula is satisfiable and takes `unsat` as the proof. A bug in Z3 could give a wrong `unsat`. (A crash is a different matter: Z3 and Ghidra's Java runtime share the drdoom process, and Java's memory cleanup used to free Z3's data while the prover was using it, which crashed the process. Z3's thread-safe cleanup is now turned on when drdoom starts, `symex.py`.) The certificate lets you ask a second solver ([certificates.md](certificates.md); `spike/recheck/recheck.py` asks z3 and cvc5 without any drdoom code). That removes the need to trust Z3 alone. It does not remove the need to trust A1 and the executor, because they built the formula.

**Reading the binary.**
*In short:* drdoom trusts its file parser and Ghidra's idea of where each function starts and ends.
*Precisely:* LIEF reads the ELF or Mach-O file. drdoom trusts it for segment addresses and contents, which parts are read-only, and symbols. Ghidra's function list and function boundaries are trusted as well: "the original function" is the bytes from the entry to the end of Ghidra's function body (`pipeline.function_code`). If Ghidra cuts a function short or merges two, the proof is about those bytes.

## The numbered assumptions (A2 to A11)

**A2. The stack at entry.**
*In short:* when the function starts, the stack pointer is a normal, correctly aligned stack address, and the function's stack area does not overlap the program's code or data.
*Precisely:* the entry stack pointer is aligned as the ABI says (16 bytes, minus the 8 that `call` pushed on x86-64) and lies between `0x7000_0000_0000` and `0x7FFF_FFFF_0000`. The stack window `[sp - 0x10000, sp)` does not overlap either binary image. Nothing in the window is compared, so a function that uses more than 64 KiB of stack, or writes below its window, is outside what the proof describes.

**A3. Arguments don't point into the function's own stack.**
*In short:* no caller passes a pointer into a stack frame that does not exist yet.
*Precisely:* no integer argument register holds an address in the stack window. On x86-64 none holds the address of the 8 bytes at the entry stack pointer, where `call` stored the return address. The prover needs this because otherwise the solver could aim a pointer at the function's own spill slots, which the two versions lay out differently.

**A4. Callees are black boxes that behave consistently.**
*In short:* a callee given the same inputs gives the same results in both versions.
*Precisely:* each callee is an unknown function of what it can see: its arguments and the memory visible to it. If the two versions call it the same way, it returns the same result and changes memory the same way in both. Of its result register, only the bytes its ABI makes it define are shared (the declared width; on Apple arm64, 32 bits for `char` and `short`). The bits above are separate unknowns in each version, unless the proof needs them to be zero as the prototype says; then the verdict is labelled `PROVEN (assumes result types of g)`. A callee also keeps the callee-saved registers and the stack pointer, and leaves the caller-saved registers, the flags and the vector registers holding unknown values. A callee whose own recovered C was not proven lends no prototype to its callers: calls to it are compared at Ghidra's prototype. A callee whose recovered C was proven (not just bounded) and calls nothing itself is compared at its own declared arguments, because its proof bounds what it reads.

**A5. The direction flag (x86-64 only).**
*In short:* the x86 direction flag is clear when the function starts, as the ABI requires.
*Precisely:* the prover adds `DF = 0` to its assumptions.

**A6. Other pointers don't point into the function's own stack either.**
*In short:* pointers the function did not make from its own stack pointer (ones it was passed, loaded from memory or got back from a callee) don't point into its stack area.
*Precisely:* the original's accesses through such an address, and through any offset from it, touch no byte of the stack window, nor (x86-64) the return address its call pushed. Each such access adds this fact to the path (`symex.Executor._assume_outside_frame`). **Only the original's accesses count.** The recovered C's accesses add no such fact, so a wrong recovered C can't use the assumption to rule out the very inputs on which it misbehaves. There is one exception: an address produced by a callee that may have reached the frame (A7) may point into the frame.

**A7. Callees that are given a pointer to a local variable.**
*In short:* when the function passes a callee a pointer to one of its locals (an out-parameter like `int v; get(&v);`, or a local buffer), the callee may read and change the function's whole live stack area, but it leaves the return address and the saved registers alone, and the pointer it hands back doesn't point into its own frame or into a saved-register slot.
*Precisely:* a callee "may reach the frame" when a frame address is in an argument register, in the arm64 struct-return register x8 (checked for every callee, whatever its prototype or proof says), in GCC's static-chain register (R10 or x18, used by nested functions), in a declared stack argument, in an undeclared stack slot, or anywhere in the live frame, at this call or an earlier one. It reaches the frame no other way. Such a callee:

- may read and write every byte of the live frame, from its stack pointer at the call up to the caller's entry stack pointer, saved-register slots included. Those bytes are compared at the call, and the callee leaves the same bytes there in both versions;
- does not write the caller's return address or anything above the caller's entry stack pointer;
- returns an address (in its result registers) that does not point below its own stack pointer at the call (into its own frame, which is gone once it returns), nor at that return address (x86-64), nor strictly inside a slot where the caller saved a register it restores on return, unless it or an earlier callee was given that slot's address. A slot's **first byte is allowed**: it is the one-past-the-end pointer of the object below it, which C allows and `mempcpy`-like callees return;
- the object the original reads or writes at exactly the returned address, **at the width of the original's own access**, does not overlap such a slot or that return address (the original doesn't overflow right at a returned pointer). The recovered C's accesses add nothing here either.

Nothing is assumed about pointers the callee leaves in memory, or about the caller's other accesses through what it returns: at an offset from the returned pointer, an access may land anywhere, saved-register slots included, and a buffer overflow there is compared like any other store. If the two versions put the passed pointers, the frame's size or the saved registers at different places where the callee can look, the prover gives up (`UNSUPPORTED`) and the function falls back to testing.

**A8. Callees and their stack-argument slots.**
*In short:* a callee may overwrite the stack slots that hold its own declared arguments, and the caller never reads back its other outgoing argument slots after the call.
*Precisely:* the ABI gives a callee its declared stack-argument slots. The caller doesn't read back undeclared outgoing stack-argument slots after a call (compiled code never reads its outgoing argument area back).

**A9. Memory never faults.**
*In short:* every memory read and write succeeds, except the two kinds of crash below.
*Precisely:* a load through any pointer returns a value and a store through any pointer succeeds. The only crashes modelled are an x86 divide error and a store into the binary's read-only data or code. So if one version reads through a bad pointer (NULL, say) where the other doesn't, the two can still be `PROVEN` equal, although on real hardware the first one would crash. Random testing doesn't catch it either, because the emulator maps memory wherever the function looks. This is one of the two known weak points (see the end of this page). A label "assumes valid pointers" is planned (`spike/rd-memfault/DESIGN.md`).

**A10. The original follows the C calling convention at its calls.**
*In short:* at each call, results come back only in the usual result registers, and a scratch register still holding a leftover value is not something the next callee reads.
*Precisely:* results come back only in the result registers (Swift and LLVM's `fastcc` can return values in further registers, which drdoom would take for leftovers). When the original passes a callee a caller-saved register that an earlier call left untouched, either the callee doesn't read it, or the calls in between are direct calls that left the register unchanged, so it still holds its value from before them. (Compilers that allocate registers across functions, such as GCC with `-fipa-ra`, its default at `-O2`, keep live values in caller-saved registers across direct calls they know don't touch them. No compiler does that across a call through a function pointer.) So:

- at a call whose callee has no known prototype, such a register is not compared. If its values from before those calls can differ between the two versions, the proof is labelled `clobber` (below);
- the second result register is treated the same way when both versions pass on what the same earlier call left there;
- on arm64 the same holds for x8 when it holds what an earlier call left there, and for registers passed through a tail call;
- a direct callee's result register holds its result after the call (A4). A callee that returns nothing may instead have left the value from before the call there; if the proof uses that value and the two versions held different values in the register before the call, the proof is labelled `result`.

**A11. Stack arguments that nothing declares.**
*In short:* when nothing says how many arguments a call passes on the stack, the callee reads only the stack arguments the original visibly stored just above the stack pointer before the call.
*Precisely:* this covers a call with no prototype, a call through a function-pointer type from the recovered C, a variadic callee's extra arguments, and a prototype that the callee's own proof doesn't back up (a prototype from Ghidra, or from recovered C that was not proven: either may miss a parameter). The callee reads only stack-argument bytes that the original stored at a fixed offset from the stack pointer, in one run of 8-byte slots starting at the first undeclared one, below the entry stack pointer, with at most three empty slots in a row (padding for up to a 32-byte alignment). Those bytes are compared. A call whose run is longer than 128 slots is refused (`UNSUPPORTED`). If the original leaves its last argument register unset, the bytes are not compared, with the label `stack` (below).

## Labelled assumptions

*In short:* some comparisons can be left out only if a declared type is right. drdoom first tries the proof without leaving anything out. Only if the proof needs one of these does the verdict carry it, as `PROVEN (assumes ...)` or `BOUNDED (K=..., assumes ...)`. A labelled verdict is never shown as plain `PROVEN`.

Each label is checked separately: the solver is asked whether the left-out comparison could actually differ, and the label appears only if it could (or the solver can't rule it out). The certificate then gets one `; ASSUMES (not checked): ...` line per place, naming the call and the register.

### Labels about declared types

| Label in the verdict | In short |
|---|---|
| `return type T` | Callers use only the part of the return register that type `T` covers. Before accepting it, drdoom checks the original binary's own callers (`retuse`): if code in the binary uses more bytes, the C is sent back with the call sites, and the model is asked to declare a wider return type. |
| `callers of X use only the low N byte(s) of its result, which depends on this function's result` | Comes only with a `return type T` label. Code in the binary uses no more than `T` covers, but the extra bytes of the result are passed up, as part of the result of `X`, to callers outside the binary. Several functions can be named (`callers of X, Y ... of their results`). The proof holds if those outside callers use only the low N bytes of those results. drdoom offers it only when that is enough, and only when Ghidra's prototype of every named function returns at most N bytes; otherwise the C is sent back. zlib's `deflateInit_` is the example that led to it: `callers of compress, compress2 use only the low 4 byte(s) of their results ...`. |
| `argument types of g` | Callee `g` reads only its declared argument registers, and only the declared bits of each. |
| `result types of g` | The bits of `g`'s result above its declared type are zero, as the prototype says. |

### Labels from the call model

These come from the prover itself (the "relaxations" in the `equiv.py` docstring). The verdict shows the long text in the third column. The short name is what the code and the certificate header call it.

| Name | In short | Text in the verdict (`assumes ...`) |
|---|---|---|
| `entry` | At a call to something with no known prototype, a register the original never set, past this function's own parameters, is leftover junk and is not compared. | callees with no known signature read no argument register the original leaves untouched past this function's N declared parameter(s) |
| `ret2` | At such a call, the second result register still holding what an earlier, short-result callee left there is not compared. | callees whose signature gives a result of at most 8 bytes, or a struct returned through memory, leave no part of their result in RDX (x1) |
| `site` | At a call through a function pointer whose type the recovered C gives, registers past the type's argument count, and the unused bits of narrow arguments, are not compared. Its stack arguments are compared. | callees reached through a function pointer read only the arguments its function-pointer type in the recovered C declares, at the declared widths |
| `sret` | (arm64) A function declared to return a struct through x8 has x0 left out at its return. drdoom's pipeline never declares one today. | this function returns its struct only through x8 (x0 holds no part of its result) |
| `x8` | (arm64) At a call to a callee not declared to return a struct, x8 (where such a callee takes the address to fill) is not compared, unless it holds a frame address (then A7 applies) or an earlier call's leftover (A10). | callees not declared to return a struct through x8 don't read x8 |
| `x8 entry` | (arm64) At such a call, x8 still holding its value from the function's own entry is not compared. That is right only if this function really returns no struct, as its recovered C says. | this function returns no struct through memory, as its declared return type says (so x8, where its caller would put the address for one, holds nothing its callees read) |
| `stack` | At a call where nothing declares the stack arguments (A11) and the original leaves its last argument register unset, the callee is assumed to read no stack argument. Wrong if an argument went on the stack anyway: a struct passed in memory, an `__int128` or `long double`, a floating-point argument past the vector registers, an Apple arm64 variadic argument. | callees read no stack argument at calls where the original leaves its last argument register unset (wrong if ...) |
| `clobber` | A register the original left untouched across earlier calls is not compared at the next call (or at a tail call), and its values from before those calls differ between the versions (A10). | a register the original left untouched across earlier calls holds nothing the next callee reads, as the C calling convention says (wrong if the compiler kept a value there across those calls, as GCC's -fipa-ra does) |
| `result` | A direct callee's result register is taken to hold its result after the call, and the versions held different values there before it (A10). | callees write their result to RAX (x0) (and RDX (x1), for a 16-byte result) rather than leave the value it held before the call (wrong for a callee that returns nothing, if the compiler kept a value there across the call, as GCC's -fipa-ra does) |

The label texts are in `equiv._relaxation_labels` and `pipeline._assumptions`; the return-type check is `pipeline._refuted_return_label`.

## Other facts the prover takes as given

These are not in the numbered list.

**Where the binary is loaded.**
*In short:* the binary runs at the address it was linked for, loaded the normal way.
*Precisely:* there is no ASLR slide, and the system's own loader maps the file the way its headers say: dyld on macOS 11 or later, or glibc's or musl's `ld.so` on Linux. Recovered C that writes an address of the original as a plain number (`*(int *)0x404010 = 1`) would only be right at that load address, so drdoom no longer accepts it: if the recompiled code really uses such a number, and the original does not use the same absolute address itself, the C is sent back for repair and told to use the symbol or global instead (`pipeline.address_literal_problems`).

**Read-only memory.**
*In short:* bytes the loader maps read-only hold what the file says, and writing to them crashes.
*Precisely:* ELF segments without write permission and the RELRO range on Linux, and Mach-O segments that are read-only at run time on macOS (including `__DATA_CONST`), after every relocation, are treated as constants. Relocation tables are decoded the way the loader reads them, not from section headers, and anything drdoom cannot decode drops the facts it could affect. The page size is not in the file, so only what is read-only at the largest page size the layout allows (up to 64 KiB on arm64 Linux) counts. A binary that changes its own read-only data at run time (with `mprotect`, say) breaks this.

**Calls return.**
*In short:* the prover treats every call as one that comes back.
*Precisely:* a callee that never returns (like `exit` or `abort`) is treated as one that does. This is the cautious direction: it adds code to compare, so it can cost a proof but not cause a wrong one. A function whose code ends right after such a call may end as `UNSUPPORTED` ("jump outside the function"). drdoom can now detect calls that never return (`src/drdoom/noreturn.py`, from the original's code or a known import name such as `abort`), but today only the checks on the return type use that (the `void` check and the return-type label check, through `pipeline.return_use_lookup`): they don't read the bytes after such a call as a use of its result. The prover does not end a path there yet (`spike/noreturn/DESIGN.md`).

**Crashes.**
*In short:* nothing looks at a crashed program's memory.
*Precisely:* if both versions crash, drdoom compares only what escaped before the crash, and assumes no crash handler reads the memory afterwards.

**One thread.**
*In short:* nothing else changes memory while the function runs.
*Precisely:* no other thread, signal handler or device writes memory during the function. Atomics and memory ordering are not modelled.

**The compiler and its flags.**
*In short:* the proof is about what this clang made from the C, not about the C itself.
*Precisely:* the flags are fixed in `build.py`, including the C dialect (`-std=gnu17`, C17 with GNU extensions, so that drdoom's own text checks and clang agree on where every comment and literal ends), and recorded in `report.json` and in each certificate's header (listed in [how-it-works.md](how-it-works.md)). The recompiled code is always built as a Linux ELF, even when the original is a Mach-O; for arm64 Mach-O originals, drdoom compiles with Apple's calling rules and then retargets the result (`build._compile_apple_arm64`). Another clang version, other flags, or undefined behavior that another compiler treats differently is outside the proof.

**What counts as a difference.**
*In short:* only the things listed in [verdicts.md](verdicts.md#what-equivalent-means) are compared.
*Precisely:* timing, the contents of the function's own frame, scratch registers and the order of independent instructions are allowed to differ. Names, comments, notes and types shown next to a verdict are not part of the proof.

## What testing adds

The random runs in the Unicorn emulator are not part of the proof. They catch some prover bugs after the fact (`PROVER_BUG`). They use the same callee model and the same entry-state assumptions as the prover, so they cannot find a wrong assumption.

When there is no proof, a `TESTED` verdict rests on the same kind of facts as a labelled proof: testing leaves out the registers the call-model labels cover, a float argument register the original never set, and the bits of NaN results. If a left-out value differed in a run, the verdict carries the label ([verdicts.md](verdicts.md#tested)).

## Known weak points

`spike/SOUNDNESS-AUDIT.md` (2026-12-22) and the independent reviews in `spike/review/` list ways to get a wrong `PROVEN`. Each one found so far has a regression test that failed before its fix, and is fixed or now ends as `UNSUPPORTED` (tested only), except two:

1. **Bad pointers don't crash** (A9). A version that reads through a bad pointer where the other does not can be `PROVEN` equal.
2. **A store of the value already there** (`*p = *p`) into memory that is read-only only on some systems can be `PROVEN` equal to no store.

The current list is in the README ("Known gaps") and `spike/launch/READINESS.md`. A re-run of the mutation test on December 23 (623 broken copies of zlib functions, `spike/measure-2026-12-23/RESULTS.md`) gave no wrong `PROVEN`: all 42 `PROVEN` mutants were checked by hand and behave the same as the correct code. It was run on `main` at `c46cc83`, before the later A6 and A7 changes. Treat `PROVEN` as strong evidence, not as a guarantee.
