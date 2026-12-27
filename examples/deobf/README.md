# Deobfuscation: checking the C a model wrote for scrambled code

**We scrambled these functions ourselves, by hand, for this demo.** They are small teaching examples
in the styles obfuscators use, not the output of a real obfuscator.

## In plain words

Obfuscators scramble code so that it still does the same thing but is hard to read: a simple sum
becomes a tangle of AND, OR and XOR, fake branches are added that look like they could run, and a
function's steps are shuffled into a loop that jumps between numbered states. We wrote five small
functions scrambled like that ([`source/obfuscated.c`](source/obfuscated.c)), built them into one
stripped x86-64 binary, and gave it to one Claude run through DrDoom's plugin. That run was told
never to read the source. It was given what the plugin shows: DrDoom's rules and, for each function,
Ghidra's decompilation and the disassembly ([`ghidra/`](ghidra/)). It wrote short readable C for all
five, one attempt each, and DrDoom checked that C against the machine code. In that run DrDoom proved
three of them, could only test the fourth (the hidden multiply), and wrongly rejected the fifth (the
clamp, because of a DrDoom bug that is now fixed; below). Its C is checked in unchanged
([`source/claude-*.c`](source/)), with its notes and the run's own records
([`blind-run/`](blind-run/)). The case names below are the names Claude gave the functions.

- **The fake branch that isn't fake** (`add_or_magic`). The scrambled function adds two numbers and has
  three branches that look dead. Claude's notes say why two of them can never run, and that the third
  runs for exactly four values of `a` out of 2^32 (about 4 billion) because 32-bit arithmetic wraps
  around; it wrote C that lists those four values. DrDoom proved that C equal to the machine code for
  every input (PROVEN), which also confirms that dropping the other two branches changes no result, and
  that the list of four is exact: a missing or extra value would have been a counterexample.
- **A believable wrong rewrite, and random testing.** Deleting all three branches (`return a + b;`)
  looks right. DrDoom's random testing ran that rewrite against the original 2,000 times on each chip
  and saw no difference. DrDoom's proof step found an input where they differ in 3 to 5 seconds, with
  `a` one of the four values (`0xc0000001` on x86-64, `0x40000001` on arm64), and the emulator replay
  of both versions showed the two return values.
- **The hidden key** (`check_key`). The key check computes its constants at run time, so the key
  never appears in the binary. Claude worked out that the run-time part is the same constant for every
  key and reduced the check to `key == 0xe66b7a5d`. DrDoom proved it.
- **The flattened clamp, and a DrDoom bug it found** (`clamp_i32`). The clamp is split into six states
  of a dispatcher loop that jumps through a table. Claude's C is the two plain `if` tests, and it is
  correct, but **when the blind run checked it, DrDoom wrongly rejected it** with a COUNTEREXAMPLE that
  wasn't one (gap G18 in our notes; the record is [`blind-run/0x2011e0.json`](blind-run/0x2011e0.json)).
  Ghidra's analysis of the stripped binary had ended the function before the code its jump table jumps
  to, DrDoom took that jump for a call to some other function, and random testing's difference ("the
  original leaves by a tail call, the C returns") was reported as the C's fault. Told that its C was
  wrong, with nothing in it to fix, the run moved on and left the clamp unrecovered. The fix (Ghidra's
  own switch analysis, run again for such jumps) is in this version of DrDoom. With it, the same C on
  the same stripped binary, through a fresh Ghidra analysis and the plugin's tools, was PROVEN in both
  of our two confirmation runs. In one it was the first submission. In the other it came after the
  swapped version below, and the pipeline counted one repair. Each check took 11 to 13 s (printed by our
  script, not saved in the run files). The wrong version with the two tests swapped, tried in the
  first of those runs, got a replayed COUNTEREXAMPLE.
- **A plain MBA add** (`add32`). Two layers of AND/OR/XOR identities hide a 32-bit add whose result is
  sign-extended to 64 bits. Claude wrote the 32-bit add; PROVEN. The believable wrong rewrite adds in
  64 bits, so it never wraps; DrDoom gives an input where the 32-bit sum overflows.
- **A list with one value missing.** We also checked, once per chip, a wrong rewrite that lists only
  three of the four values (it leaves out `0x3fffffff`). Random testing found no difference in 2,000
  runs; DrDoom's proof step gave `a = 0x3fffffff` in 4.0 s (x86-64) and 5.2 s (arm64). So the proof
  checks the list itself, not only whether the branch is there. (Not part of `demo.py`.)
- **Random testing, compared fairly.** It catches three of the four wrong rewrites: the clamp one
  (run 5 on x86-64, run 1 on arm64), the add32 one (runs 22 and 99), and the wrong key (runs 54 and
  57), the last only because it also tries constants found in the code, and the wrong rewrite's key is
  one of them. It misses the one whose difference needs `a` to be one of four values out of 2^32, with
  almost any `b`: about one random input in a billion. On the correct rewrites, agreeing random runs
  are evidence, not a proof; the proof covers every input, under DrDoom's stated assumptions.
- **The hidden multiply gets no proof.** The fifth function is `x * y` hidden as
  `(x & y)(x | y) + (x & ~y)(~x & y)`. Claude wrote `a * b`, and its notes give the algebra that shows
  the two equal. DrDoom's prover gave no answer within its work budget, so the verdict was TESTED (500
  random runs agree), not a proof. The demo doesn't run it (below).

### Reproduce it

From a checkout (no Ghidra needed):

```sh
uv run python examples/deobf/demo.py      # the whole demo, live, in 4 to 7 minutes here
```

It builds the scrambled functions for both targets and, for the four cases above, checks Claude's C
and the wrong rewrite with DrDoom's pipeline, then runs random testing alone on each wrong rewrite. It
needs clang and ld.lld, plus macOS with Xcode for the arm64 half (on Linux it runs the x86-64 half).
To check the files in this folder instead, with nothing but z3 (or `uv run z3` in a checkout):

```sh
z3 examples/deobf/add_or_magic-claude-x86_64/add_or_magic.smt2                                # unsat: proven equal
z3 -model examples/deobf/add_or_magic-wrong-x86_64/add_or_magic.query.smt2 | grep -A1 'define-fun in_RDI '  # a's register
```

z3 answers `sat` and then prints a model; the `grep` keeps only the two lines that give `in_RDI`, a
64-bit register value whose low 32 bits are `a`. With the z3 5.1.0 command here that is
`#x00241ea6bfffffff`, so `a = 0xbfffffff`, one of the four values in Claude's list. The pipeline, using z3 5.5.0 through Python, found `a = 0xc0000001` (`verdict.json`); any of
the four is a valid answer.

One run of the demo, on this machine (a sixth run, made after the five behind the times below):

```
examples/deobf: small functions we scrambled by hand. A Claude run told not to read the source wrote
readable C for them from the stripped binary; DrDoom checks that C, and a believable wrong rewrite of each.

Intel Linux (x86-64 ELF)
  add_or_magic: a + b behind three branches that look dead; the scrambled function is 63 bytes, Claude's C compiles to 53
    Claude's C ... PROVEN   (proof 2.4 s, whole check 6.2 s)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite (return a + b) ... COUNTEREXAMPLE   (proof 3.2 s, whole check 8.5 s)
      input: a = 0xc0000001, b = 0x500   (a is one of the four values in Claude's list)
      emulator replay: return value: original 0xdeadbbef, recovered 0xc0000501
    random testing alone, 2,000 runs on the wrong rewrite ... no difference (2000 of 2000 runs completed)   (20.1 s)
  check_key: a key check whose constants are computed at run time; the scrambled function is 56 bytes, Claude's C compiles to 12
    Claude's C ... PROVEN   (proof 3.3 s, whole check 18.5 s)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite (key == 0xe66b7b5d, one bit off) ... COUNTEREXAMPLE   (proof 5.1 s, whole check 20.8 s)
      input: key = 0xe66b7b5d   (key is one of the two keys)
      emulator replay: return value: original 0x0, recovered 0x1
    random testing alone, 2,000 runs on the wrong rewrite ... difference at run 54   (0.5 s)
  add32: a 32-bit add, widened, as two layers of AND/OR/XOR identities; the scrambled function is 20 bytes, Claude's C compiles to 6
    Claude's C ... PROVEN   (proof 3.8 s, whole check 24.8 s)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite ((int64_t)a + b, added in 64 bits) ... COUNTEREXAMPLE   (proof 1.6 s, whole check 4.8 s)
      input: a = -1630019584, b = -1971478461   (the 32-bit sum overflows)
      emulator replay: return value: original 0x29558043, recovered 0xffffffff29558043
    random testing alone, 2,000 runs on the wrong rewrite ... difference at run 22   (0.1 s)
  clamp_i32: a clamp flattened into a six-state dispatcher loop; the scrambled function is 109 bytes, Claude's C compiles to 13
    Claude's C ... PROVEN   (proof 2.7 s, whole check 8.2 s)
      (before the G18 fix, DrDoom wrongly rejected this correct C on the stripped binary, in the blind run; README)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite (the two tests in the other order) ... COUNTEREXAMPLE   (proof 4.9 s, whole check 10.6 s)
      input: value = 4131, lo = 49489, hi = 0   (lo > hi)
      emulator replay: return value: original 0xc151, recovered 0x0
    random testing alone, 2,000 runs on the wrong rewrite ... difference at run 5   (0.1 s)

Apple Silicon (arm64 Mach-O)
  add_or_magic: a + b behind three branches that look dead; the scrambled function is 84 bytes, Claude's C compiles to 92
    Claude's C ... PROVEN   (proof 5.5 s, whole check 12.7 s)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite (return a + b) ... COUNTEREXAMPLE   (proof 3.2 s, whole check 8.3 s)
      input: a = 0x40000001, b = 0xb0b8   (a is one of the four values in Claude's list)
      emulator replay: return value: original 0xdead0e57, recovered 0x4000b0b9
    random testing alone, 2,000 runs on the wrong rewrite ... no difference (2000 of 2000 runs completed)   (13.7 s)
  check_key: a key check whose constants are computed at run time; the scrambled function is 92 bytes, Claude's C compiles to 20
    Claude's C ... PROVEN   (proof 3.8 s, whole check 18.1 s)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite (key == 0xe66b7b5d, one bit off) ... COUNTEREXAMPLE   (proof 4.3 s, whole check 14.3 s)
      input: key = 0xe66b7b5d   (key is one of the two keys)
      emulator replay: return value: original 0x0, recovered 0x1
    random testing alone, 2,000 runs on the wrong rewrite ... difference at run 57   (0.4 s)
  add32: a 32-bit add, widened, as two layers of AND/OR/XOR identities; the scrambled function is 32 bytes, Claude's C compiles to 12
    Claude's C ... PROVEN   (proof 2.8 s, whole check 17.0 s)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite ((int64_t)a + b, added in 64 bits) ... COUNTEREXAMPLE   (proof 4.1 s, whole check 18.2 s)
      input: a = -993361920, b = -2013298687   (the 32-bit sum overflows)
      emulator replay: return value: original 0x4cca0001, recovered 0xffffffff4cca0001
    random testing alone, 2,000 runs on the wrong rewrite ... difference at run 99   (0.6 s)
  clamp_i32: a clamp flattened into a six-state dispatcher loop; the scrambled function is 156 bytes, Claude's C compiles to 20
    Claude's C ... PROVEN (assumes return type int32_t)   (proof 14.5 s, whole check 33.3 s)
      (before the G18 fix, DrDoom wrongly rejected this correct C on the stripped binary, in the blind run; README)
      cross-check: 200 of 200 random runs agree; z3 command on the certificate: unsat
    wrong rewrite (the two tests in the other order) ... COUNTEREXAMPLE   (proof 4.4 s, whole check 9.2 s)
      input: value = -59344, lo = -3, hi = -63680   (lo > hi)
      emulator replay: return value: original 0xfffffffd, recovered 0xffff0740
    random testing alone, 2,000 runs on the wrong rewrite ... difference at run 1   (0.0 s)

Summary: on each wrong rewrite, random testing alone, and the time DrDoom's proof step took to find an input
  add_or_magic  x86-64 nothing in 2,000 runs, DrDoom 3.2 s; arm64 nothing in 2,000 runs, DrDoom 3.2 s
  check_key     x86-64 found at run 54, DrDoom 5.1 s; arm64 found at run 57, DrDoom 4.3 s
  add32         x86-64 found at run 22, DrDoom 1.6 s; arm64 found at run 99, DrDoom 4.1 s
  clamp_i32     x86-64 found at run 5, DrDoom 4.9 s; arm64 found at run 1, DrDoom 4.4 s
  hidden multiply: not run here (README: Claude's C is a * b; no proof, a solver limit)
```

### Times measured on this machine

An M1 MacBook Pro with 8 GB of RAM, macOS 15.6, with other jobs running (a full test suite). The
ranges are over five runs of `demo.py`. "Proof" is DrDoom's proof step; "whole check" adds recompiling
the C, and either the 200-run cross-check of a proof or the emulator replay of a counterexample.

| Case | Chip | Claude's C: proof, whole check | Wrong rewrite: proof, whole check | Random testing alone on the wrong rewrite (up to 2,000 runs; it stops at the first difference) |
|---|---|---|---|---|
| `add_or_magic` | x86-64 | PROVEN: 1.7 to 3.0 s, 5.0 to 11.3 s | COUNTEREXAMPLE: 3.4 to 4.9 s, 7.8 to 11.1 s | no difference in any run (16.5 to 28.2 s) |
| | arm64 | PROVEN: 3.6 to 8.2 s, 11.7 to 23.8 s | COUNTEREXAMPLE: 3.1 to 4.9 s, 8.1 to 13.1 s | no difference in any run (12.3 to 28.8 s) |
| `check_key` | x86-64 | PROVEN: 2.7 to 3.9 s, 13.0 to 17.6 s | COUNTEREXAMPLE: 3.5 to 5.7 s, 13.5 to 19.5 s | difference at run 54 (0.4 to 0.6 s) |
| | arm64 | PROVEN: 2.0 to 5.5 s, 11.7 to 22.0 s | COUNTEREXAMPLE: 3.3 to 5.8 s, 11.0 to 19.7 s | difference at run 57 (0.3 to 0.5 s) |
| `add32` | x86-64 | PROVEN: 2.6 to 8.3 s, 16.5 to 32.9 s | COUNTEREXAMPLE: 1.7 to 3.1 s, 4.7 to 16.5 s | difference at run 22 (0.2 to 0.3 s) |
| | arm64 | PROVEN: 1.6 to 3.1 s, 13.2 to 22.1 s | COUNTEREXAMPLE: 2.7 to 4.7 s, 12.9 to 23.7 s | difference at run 99 (0.4 to 1.5 s) |
| `clamp_i32` | x86-64 | PROVEN: 3.0 to 5.5 s, 8.0 to 15.0 s | COUNTEREXAMPLE: 7.0 to 8.9 s, 12.7 to 15.8 s | difference at run 5 (0.1 to 0.2 s) |
| | arm64 | PROVEN (assumes return type int32_t): 9.3 to 17.4 s, 24.9 to 41.8 s | COUNTEREXAMPLE: 4.1 to 9.4 s, 8.6 to 17.2 s | difference at run 1 (under 0.1 s) |

Random testing uses a fixed seed, so its run numbers were the same in all five runs, and so were the
inputs DrDoom's proof step found.

On arm64, `clamp_i32` is PROVEN with a stated assumption, "assumes return type int32_t": that build's
original copies the whole 64-bit argument register into the return register, so the upper half of the
result is whatever the caller left there, and the proof compares the 32 bits the declared type covers.
On arm64 the dispatcher compiles to a chain of compares, not a jump table.

### What this shows, and what it doesn't

- **Hand-made obfuscation, not a real tool's output.** We wrote the scrambled functions ourselves, in
  the styles of real obfuscators (mixed boolean-arithmetic, opaque predicates, control-flow
  flattening, encoded constants). They are textbook examples a model has likely seen. Real
  obfuscators stack many transformations and produce far larger code. Virtualization (a function
  turned into bytecode for a built-in interpreter) wasn't tried.
- **Tiny functions.** 20 to 109 bytes each on x86-64.
- **The hidden multiply is unproven.** In the blind run DrDoom's prover gave no answer (UNKNOWN, its
  work budget used up) and the result was TESTED; the whole check took 1,896 s
  ([`blind-run/0x201290.json`](blind-run/0x201290.json)). This is a solver limit on nonlinear
  arithmetic. Asked alone, without DrDoom, whether `(x & y)(x | y) + (x & ~y)(~x & y)` and `x * y`
  ever differ, z3 5.5.0, in one run on this loaded machine, showed that they don't for 8-bit numbers
  (1.5 s) and 9-bit numbers (10.7 s), and gave no answer within 60 s for 10, 12, 16 or 32 bits. These
  times depend on load: an earlier run on a less loaded machine settled 10 bits in about 20 s. A known algebraic rewrite would turn it into
  an easy question; DrDoom doesn't do that rewrite yet. That is why the demo doesn't run this case.
- **Before the G18 fix, DrDoom told the blind run that correct C was wrong** (the clamp, above), with
  nothing in the C to fix. The demo can't show that bug: like every example, it takes function bounds
  from the unstripped build's symbols, not from Ghidra (see [Details](#details)). The blind run went
  through Ghidra on the stripped binary.
- **DrDoom checks C; it doesn't deobfuscate.** The readable C came from the model. If the model can't
  untangle a function, there is nothing to check. On a wrong rewrite, DrDoom gives an input where the
  two versions differ, not which line is wrong.
- **One run of one model**, on x86-64, five functions. All five of its first attempts are correct C,
  but DrDoom did not prove all five: in the blind run it proved three, the multiply is right by the
  algebra in Claude's notes but was only TESTED, and the clamp was wrongly rejected (it is proven only
  now, after the fix). One run is not a success rate. It made no mistakes, so the blind run never showed DrDoom catching a
  wrong rewrite from the model. The wrong rewrites in this demo were written by us.
- **What "proven" covers** is DrDoom's usual claim, under its
  [stated assumptions](../../README.md#what-a-proof-rests-on-trusted-base-and-assumptions). A known
  prover gap is being fixed: a crafted original that passes a stack address through a lookup table can
  look proven. None of these four functions uses that pattern.

## Details

| Path | What it is |
|---|---|
| [`source/obfuscated.c`](source/obfuscated.c) | The five scrambled functions (`sum_widen`, `opaque`, `clamp`, `check_key`, `mul`), as the blind run's binary was built from them, minus the driver that called each once. The comments say what each computes. |
| `source/claude-<name>.c` | The C the blind Claude run wrote, unchanged below a header comment that says where it comes from. |
| `source/claude-<name>.notes.txt` | Its notes for that attempt, unchanged (plus a final newline). |
| `source/wrong-<name>.c` | Our believable wrong rewrite, with a comment on why it looks right and where it differs. |
| [`ghidra/`](ghidra/) | What the blind run was shown for each function: Ghidra's decompilation and disassembly, from that run's saved analysis. It is data from the binary, which we built. |
| [`blind-run/`](blind-run/) | The blind run's records, one per function, as its driver wrote them: the C, the notes, the verdict and its times. `0x2012b0` is the driver function, not a case. |
| `<name>-claude-x86_64/` | The pipeline's files for Claude's C: PROVEN, with the certificate `<name>.smt2` and its companions, as in [`clamp`](../clamp/). |
| `<name>-wrong-x86_64/` | The pipeline's files for the wrong rewrite: COUNTEREXAMPLE, with the prover's query `<name>.query.smt2` (`sat`), as in [`clamp-counterexample`](../clamp-counterexample/). |
| [`demo.py`](demo.py) | The live demo. It writes only to a temporary folder. |

The blind run: one Claude worker, driven through the drdoom plugin's tools in-process (the route our
zlib pilot uses), on a stripped 1,064-byte x86-64 static ELF built from the same five functions in
separate files plus a driver, with DrDoom's original-build flags. Ghidra 12.1.4 analyzed it once.
The worker was told never to read the source, the answer key or our notes. It took 11 to 55 seconds
from taking a function to submitting its C.

The eight folders come from [`examples/generate.py`](../generate.py), the script that builds every
example, and they go through the same pipeline (`pipeline.run`). The original is built the way
DrDoom's tests build real targets (`build.build_original`, clang `-O2`, a static x86-64 ELF), from
`source/obfuscated.c`. In place of the model, the C is handed to the pipeline as its only answer, and in
place of Ghidra it gets the unstripped build's symbols. See [`examples/README.md`](../README.md#rebuilding).
Only the x86-64 folders are checked in, to keep this folder small; `demo.py` runs arm64 too. Each
`verdict.json` holds what the other examples record; `name` is the C's name for the function. The
wrong ones add `random_testing`: DrDoom's random testing alone (`verify.Pair.fuzz`) on the same pair with
its default seed, up to 2,000 runs: it stops at the first difference. The counterexamples in these
files come from a `generate.py` run and are not always the ones `demo.py` prints (the wrong `check_key`
one here is the real key, the demo's is the wrong key); any input where the two differ is a valid
answer.

`uv run python examples/generate.py` rebuilds every example, and `uv run python examples/generate.py
deobf` rebuilds only these folders. The solver's term names in the `.smt2` files depend on what ran
earlier in the same process, so the checked-in files are from a full run; a run of only `deobf` gives
the same answers under other names. `tests/test_examples.py` re-checks these certificates and queries
with z3, and `tests/test_deobf_example.py` checks what this page says about them (Claude's C is the blind
run's C unchanged, the opaque counterexample is one of the four values, random testing missed it); it also
runs the pipeline again on the wrong `add_or_magic` rewrite against a freshly built x86-64 original, which
has to land on one of the four values. `uv run python spike/recheck/recheck.py examples/deobf` re-checks
the certificates, lemmas, assumptions and queries here with z3 and cvc5; it skips the four
`.original.smt2` files (the queries before rewriting) unless you add `--originals`.
