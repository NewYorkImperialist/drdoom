# How it works

drdoom handles one function at a time. Each function goes through six steps:

```
decompile -> write C -> check and compile -> prove -> test -> repair (at most 3 rounds)
```

The code is in `src/drdoom/pipeline.py` (the CLI loop) and `src/drdoom/mcp_server.py` (the plugin loop). Both call the same checking function, `pipeline.check_candidate`.

## The steps

**1. Decompile.** Ghidra runs once per binary, through PyGhidra (`src/drdoom/decompile.py`). For every function it records Ghidra's C, the disassembly, the callees and callers, the data and strings it uses, and whether it is a thunk or import stub. Thunks and import stubs are not proven. drdoom orders the functions so callees come before their callers. That way, when the model writes a caller, it is told the names and prototypes already recovered for its callees. Ghidra keeps its settings and log in drdoom's own folder, `~/.drdoom/ghidra-settings`, so your own Ghidra settings (recent projects, last opened project) are not touched.

**2. Write C.** The model gets the Ghidra output and the rules in `src/drdoom/prompts/`. In the CLI, drdoom calls the Claude API. In the plugin, your own agent calls `drdoom_function` (in parts, for a very long function) and then `drdoom_prove`. Either way the model returns: a name, a one-line prototype, one C translation unit, a list of the global data it declared with their original addresses, the callees it used, and notes.

**3. Check, then compile.** drdoom first checks the C without compiling it (`scribe.check` and `pipeline.lint`), reading it the way clang's tokenizer does in C17 with GNU extensions: only `<stdint.h>`, `<stddef.h>` and `<stdbool.h>` may be included; no `volatile`, inline assembly, `__builtin_` calls, atomic builtins, attributes, vector types or pragmas (the words `pragma`, `_Pragma` and `__pragma` are refused anywhere in the text, comments included), in any of the spellings clang accepts; no `##` and no backslash followed by spaces at a line end; a `_Static_assert(offsetof(...) == ...)` for each struct field the code uses; every callee and global must be one that was listed for this function; the prototype must parse and match the name. The full list is in [security.md](security.md#before-the-c-is-compiled-scribecheck-run-by-pipelinelint). Then `build.recompile` runs clang and lld:

- clang runs in the compiler sandbox (sandbox-exec on macOS, bubblewrap or Landlock on Linux; see [security.md](security.md)), with flags `-nostdinc -isystem <clang's own include folder> -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize`, plus `--target=x86_64-linux-gnu` or `--target=aarch64-linux-gnu` (and `-fsigned-char -ffixed-x18` on arm64). `report.json` and every certificate record the exact flags, the clang version line and the sandbox;
- lld (`--no-pie -static --no-dependent-libraries`) links a static ELF just above the original binary's address range, and `--defsym` pins every callee and global to its address in the original. So a call to `parse_header` in the new code goes where the original call went;
- for an arm64 Mach-O original, the C is compiled with Apple's calling rules and then retargeted to ELF (`build._compile_apple_arm64`).

A compile error goes back to the model with the filtered compiler log. After compiling, three more checks can send the C back before any proof:

- **Hard-coded addresses.** If the C writes an address of the original binary as a plain number (`*(int *)0x404010 = 1`) and the compiled code really uses it, the C is sent back and told to name the symbol or global instead. A number like that would only be right while the binary sits at its link address. It is allowed when the original itself uses the same absolute address (a non-PIE binary). On arm64, where code reaches its symbols relative to its own address, every address in the image that the compiled code holds as a constant counts, however the C computed it; and when the original uses an address as a plain number, C that names a symbol there is sent back too, and told to write the number.
- **The prototype must say what the C says.** drdoom reads the real signature from clang's compilation of the C (`abi_facts.py`) and rejects a prototype that says something else.
- **`void` must really be `void`.** A `void` prototype is rejected if callers in the original binary read the return register after calling this function. The bytes after a call that never returns (found by `noreturn.py`) are not counted as a read.
- **A result of 8 bytes or less must really be that small.** If callers in the original binary read the second result register (RDX, x1) after calling this function, a return type of 8 bytes or less is rejected: the function returns more, and the C must declare a 16-byte type and return all of it.

**4. Prove.** `equiv.check` lifts the original function's bytes and the recompiled function's bytes into Ghidra P-code with pypcode, runs both symbolically from the entry (every path to a return), and builds one formula that says "some entry state makes the two versions differ" (see [verdicts.md](verdicts.md#what-equivalent-means) for what "differ" means). Z3 gets that formula with a fixed work budget (1,000 million z3 "rlimit" units for the final query, about 200 CPU seconds on an M1), so the verdict is the same on a loaded or idle machine. A 30-minute wall clock is only a backstop, and a verdict it decides says so. If the whole query runs out of budget, drdoom tries one pair of paths at a time; that proof writes an extra `<name>.pairs.smt2`. `unsat` means no such state exists. The formula is normalised first (details in [certificates.md](certificates.md)) and saved as the certificate. Outcomes: `PROVEN`, `BOUNDED` (loops, up to K iterations, default 8), `COUNTEREXAMPLE`, `UNKNOWN` (the solver ran out of its work budget), `UNSUPPORTED` (the prover cannot model something in the code).

How calls are compared, in short: each callee is a black box that gets the same inputs and gives the same results in both versions. It must be the start of a function that follows the C calling convention: a call to `setjmp` or anything else that may return twice, to the cold part of a split function, into the middle of a function, or to code that breaks the convention near its entry makes the function `UNSUPPORTED` ([trusted-base.md](trusted-base.md#other-facts-the-prover-takes-as-given)). Its integer arguments are compared in full first. Its vector argument registers are not compared, since no callee declared with a float is proven; where they can differ, the verdict carries the `fargs` label. Where a register or stack slot can only be skipped on the word of a declared type (a call through a function pointer, a register holding leftovers from an earlier call, x8 on arm64), the prover skips it only if the proof needs that, and then the verdict carries a label naming the assumption. The full list, in plain words, is in [trusted-base.md](trusted-base.md#labelled-assumptions).

The proof first compares the whole return register and every argument register and stack slot at 8 bytes. If the two versions differ only in bits the declared types leave unused, it proves again at the declared widths and labels the verdict, for example `PROVEN (assumes return type int)`. Before accepting a return-type label, drdoom checks it against the original binary's own callers (`retuse`). If code in the binary uses more bytes of the result than the type has, the C is sent back with the call sites. If the extra bytes only travel up, through other functions' results, to callers outside the binary, the proof is kept with a second label that names those functions: `callers of X use only the low N byte(s) of its result, which depends on this function's result` (`pipeline._refuted_return_label`). If that label would not be enough, or Ghidra's prototype of one of those functions returns more than N bytes, the C is sent back instead. This check, like the `void` check, does not read past a call that never returns (`noreturn.py`). The prover itself still treats every call as one that returns.

**5. Test.** `verify.Pair` runs both versions in the Unicorn emulator (`src/drdoom/replay.py`):

- on a **counterexample**: replays the solver's input on both versions and records the concrete difference, which goes back to the model;
- after **PROVEN** or **BOUNDED**: 200 random runs. A difference after PROVEN means the prover has a bug: the verdict becomes `PROVER_BUG`, never `PROVEN`. A difference after BOUNDED on an input that goes past the loop bound is a real counterexample and goes back for repair. A difference on an input that stays within the bound is a prover bug (`PROVER_BUG`), because the proof covers it. If drdoom can't count the run's loop iterations, the difference is treated as past the bound;
- when there is **no proof** (UNKNOWN, UNSUPPORTED, loops with `--loop-bound 0`): 500 random runs. If none differs and at least 50 ran to completion, the verdict is `TESTED`; with fewer, `UNKNOWN`. A difference is a counterexample.

Floating-point values are compared in testing, even though the prover refuses them: a float or double result in a vector register (XMM0, v0), and the float arguments passed to each direct callee. Two NaNs count as equal whatever their bits, because C doesn't fix them. If some float value can't be compared (an x87 `long double`, a float passed on the stack or through a function pointer), the function ends as `UNKNOWN (floating-point values not compared)`, never `TESTED`. If two NaN results did have different bits in a run, the verdict says so in a label (below).

In testing, callees are not executed: they return random values and change memory outside the stack, the same way in both versions, and what each callee can see is compared at every call. A callee given a pointer into the frame may also change the frame. At a call with no known prototype, testing leaves out the same argument registers the prover leaves out there (leftovers from an earlier call, and registers the original never set past the function's declared parameters; `replay._skip_arg`), so it never contradicts such a proof. When a left-out value differed between the versions in a run that agreed, the `TESTED` verdict carries the same label a proof would, for example `TESTED (no proof; 500/500 random runs completed and agree; assumes callees with no known signature read ...)`; a float argument register only the recovered C sets, and NaN results with different bits, have labels of their own ([verdicts.md](verdicts.md#tested)). So testing checks the prover's verdict under the same callee model; it cannot catch a wrong callee model. See [trusted-base.md](trusted-base.md).

**6. Repair.** On a counterexample, a build error or a rejected check, the model gets the failing C and the feedback (the inputs at the widths of its prototype, bytes behind pointers, callee results, float inputs where they matter, the concrete difference), and returns a full new translation unit. The CLI allows 3 repairs per function (`Options.max_repairs`), so at most 4 model answers. If the last problem is a counterexample, the verdict is `COUNTEREXAMPLE`. If it is a build error or a rejected check, the verdict is `FAILED`.

In the plugin, the server counts attempts but does not stop the agent. The skill and the server's instructions tell the agent to allow at most 3 fixes. After the fourth attempt the server's reply tells the agent to move on unless it sees the fix, and the `next` field stops pointing at the function.

## Worked example: `abs_diff`

The original is from `spike/target.c`, compiled with clang `-O2` for x86-64 Linux (ELF) by `build.build_original`:

```c
unsigned abs_diff(unsigned a, unsigned b) {
    return a > b ? a - b : b - a;
}
```

Its machine code (12 bytes, `objdump -M intel`):

```
mov    eax,esi
sub    eax,edi
neg    eax
sub    esi,edi
cmovae eax,esi
ret
```

Here is a recovered C that looks different but should behave the same (from `tests/test_prover.py`, written by hand to look like decompiler output):

```c
unsigned abs_diff(unsigned a, unsigned b) {
    unsigned d = a - b;
    return (int)(a > b) ? d : 0u - d;
}
```

Prototype: `unsigned abs_diff(unsigned a, unsigned b)`. The proof compares the whole of RAX first; here both versions write a 32-bit register, which zeroes the upper half, so the full comparison already holds and the verdict is plain `PROVEN` (I re-ran this snippet on current main to check). clang compiles this to different instructions from the original:

```
mov    eax,edi
sub    eax,esi
neg    eax
sub    edi,esi
cmova  eax,edi
ret
```

I ran it through `verify.Pair.prove()` and `.fuzz(200)`, the same calls the pipeline makes in steps 4 and 5:

```
verdict: PROVEN   paths: (1, 1)   solver time: 0.37 s
fuzz: 200 runs, 200 conclusive, no difference
```

`PROVEN` with one path on each side: neither version has a branch (both use a conditional move).

Re-checking the certificate without drdoom, on this same run:

```
z3 abs_diff.smt2            -> unsat            (0.09 s)
z3 abs_diff.original.smt2   -> unsat            (0.09 s)
z3 abs_diff.lemmas.smt2     -> 50 x unsat
cvc5 (Python API) on all three: unsat, unsat, 50 x unsat
```

Now a recovered C with one planted bug: it compares as signed integers.

```c
unsigned abs_diff(unsigned a, unsigned b) {
    return (int)a > (int)b ? a - b : b - a;
}
```

Verdict:

```
verdict: COUNTEREXAMPLE   differs in: return value   solver time: 0.37 s
input:   RDI = 0x4005a618b1a (a = low 32 bits = 0x5a618b1a)
         RSI = 0xfa27b98d     (b = 0xfa27b98d)
replay in the emulator:
  return value: original 0x9fc62e73, recovered 0x6039d18d
```

As unsigned numbers, `a < b`, so the original returns `b - a = 0x9fc62e73`. As signed numbers, `a` is positive and `b` is negative, so the buggy version returns `a - b = 0x6039d18d`. The emulator reproduced the difference, so it is real. In a real run this text goes back to the model, together with the argument widths, and the model fixes the comparison. (The upper 32 bits of `RDI` are part of the solver's input, but neither version reads them: the prototype says the argument is 4 bytes.)

What I did and did not run for this example:

- Ran: the build, prove, fuzz and replay steps, with a script that uses `tests/helpers.py`. Real output above. On the same machine, `clamp` from the same file gives `PROVEN` (the recompiled bytes are identical to the original) and a planted `<=` bug gives a counterexample.
- Did not run: Ghidra, the model, drdoom's checks on the C, `report.json` writing. The C above was written by hand. In a real run it comes from the model, and Ghidra's output is part of what the model sees.
- The numbers (solver time, the counterexample's input) will differ on another machine or Z3 version. The verdicts should not. I re-ran the script below on 2026-12-23 against `main` at `3d1a0fd` (macOS, arm64 host): `PROVEN` with paths (1, 1) and 200 of 200 runs agreeing, and for the planted bug a `COUNTEREXAMPLE` on the return value that the emulator reproduced, with a different input from the one shown above.

To reproduce:

```python
# run from the repository root, after `uv sync`
from tests.helpers import original, _pair
from tests.test_prover import TARGET, CASES
orig = original(TARGET, "x86_64-elf")
sig, good, bad, pins, _ = CASES["abs_diff"]
for src in (good, bad):
    pair = _pair(orig, "abs_diff", src, sig, {}, [])
    res = pair.prove()
    print(res.verdict, res.reason, pair.fuzz(200).to_dict() if res.verdict == "PROVEN" else pair.replay(res.counterexample))
```

(`_pair` is a private test helper, so this may change.)

## One more example, with a loop

`examples/str_len/` holds a strlen-like loop. The verdict is `BOUNDED` with K = 8: both versions are unrolled until some instruction would run more than 9 times, and the solver proves them equal on every input that stays within that. For this function it means every string of up to 8 characters. Paths that go further are left out and the certificate header says so. Check it yourself:

```sh
uv run z3 examples/str_len/str_len.smt2     # unsat
```

I ran this: `unsat`, and 125 `unsat` for its lemma file.
