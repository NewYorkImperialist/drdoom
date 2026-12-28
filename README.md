<div align="center">

<img src="./assets/banner.png" alt="DrDoom: The Verified Agentic Decompiler. The world's first formally verifying agentic reverse engineer." width="100%">

**LLM-written C, mathematically proven to match the machine code.**

</div>

> **Status: early preview.** The Claude Code plugin runs end to end on small test
> binaries (x86-64 ELF and arm64 Mach-O). Nothing is benchmarked yet. The standalone
> CLI (`drdoom prove`) is still under construction.

Right now, traditional decompilers (like Ghidra or IDA) produce readable approximations, and
standard LLMs can make those approximations look even cleaner, but both get edge cases wrong,
drop subtle pointer arithmetic, and misinterpret undefined behavior. By pairing an autonomous
agent with formal verification (SMT solving over symbolic execution, a form of translation
validation), DrDoom gives you mathematically guaranteed semantic equivalence between the raw
machine code and the reconstructed source code, under its
[stated assumptions](#what-a-proof-rests-on-trusted-base-and-assumptions).

LLMs have gotten good at reverse engineering. Give one a stripped function and
it hands back C with sensible names, real types, and clean control flow, in
seconds instead of hours. They also hallucinate, and in reverse engineering a
hallucination doesn't look like one. Recovered code with a flipped comparison,
an off-by-one, or a dropped side effect reads just as cleanly as correct code.
The names are plausible, the structure is tidy, and your understanding of the
binary is now wrong in a way you can't see by reading it.

In plain terms: you give DrDoom a binary with no source code. For each function, Claude reads
Ghidra's decompiler output and writes readable C with real names. DrDoom compiles that C and asks a
solver whether any input can make the compiled C and the original machine code behave differently.
If none can, the function is PROVEN and comes with a certificate that anyone can re-check. If one
can, you get that input, and so does Claude, which fixes the C (at most three repair rounds). Every
function ends with a [verdict](#what-the-verdicts-mean), so you know which parts of the output rest
on a proof and which don't.

Words used here: an **SMT solver** ([Z3](https://github.com/Z3Prover/z3)) decides whether a set of
formulas over bits and numbers can all be true at once, and gives an example when they can.
**Symbolic execution** runs code on unknown inputs, so the result is a formula that covers every
input. A **certificate** is a text file (`.smt2`) holding the exact question the solver answered, so
anyone can ask it again. **Differential testing** runs both versions on the same random inputs and
compares what they do.

### Why not just compare the bytes?

Because correct C almost never compiles back to the same bytes. The original was built with some
compiler, version and set of flags you usually don't know; DrDoom's clang picks other registers,
orders instructions differently and puts the code somewhere else. And same bytes is the wrong goal
anyway: `x * 2` and `x + x` compile to different instructions that always give the same result,
while changing one constant leaves the bytes nearly identical and the behavior wrong. Projects that
do insist on identical bytes ("matching decompilation") need the exact original compiler and flags,
and often weeks of hand-tuning for one hard function.

So DrDoom compares behavior instead: for every possible input, do both versions return the same
values, write the same memory, and make the same calls with the same arguments? The solver answers
that question for all inputs at once. When the answer is no, it produces an input that shows the
difference, and DrDoom runs both versions on it to confirm.

## In action

![A Claude Code session. Asked to decompile the stripped binary ~/demo/target, Claude submits C for clamp that tests the high bound before the low one. DrDoom answers COUNTEREXAMPLE: it differs in the return value, with the three input values and a replay where the original returns 0xfffff7fd and the C returns 0xffff8000. Claude swaps the two tests and submits again. DrDoom answers PROVEN, attempt 2: certificate clamp.smt2, 200 of 200 random runs agree. Running z3 on clamp.smt2 prints unsat.](docs/images/plugin.gif)

*The plugin, replayed from a real session: every DrDoom reply is its actual output, from `drdoom mcp`
driven over stdio on a stripped build of [`examples/target.c`](examples/target.c). The request, Claude's
sentences and the C were written by hand in Claude's place, and the pauses are set for reading.
Scripts: [`scripts/readme/`](scripts/readme/).*

![The standalone CLI running drdoom prove on the same stripped binary for two functions. The DRDOOM banner and the run configuration appear, then a repair round, then clamp PROVEN with its certificate after one repair, and string_length BOUNDED with the bound it is proven for. Verdict tiles show PROVEN 1 and BOUNDED 1, and the cost line reads $0.0000.](docs/images/cli.gif)

*The CLI, recorded from a real `drdoom prove` run in a terminal. The CLI is still under
construction, and here the C came from a hand-written stand-in instead of the Claude API, so no
model was called and the cost is $0 (the Model line shows the configured default). Waits longer
than 2.5 seconds are shortened.*

## A real result

![The same plugin session as a still picture: the C for clamp with the high bound tested first gets COUNTEREXAMPLE with its inputs and replay; the fixed C gets PROVEN, attempt 2; z3 on the certificate prints unsat.](docs/images/hero.svg)

*Real DrDoom output from the session above (the C was written by hand in Claude's place).*

The same function as a re-checkable example in the repo:

`clamp` from [`examples/target.c`](examples/target.c), compiled for x86-64 with clang `-O2`, is 13 bytes
of machine code (`original_bytes` in [`examples/clamp/verdict.json`](examples/clamp/verdict.json)):

```
mov    eax, edx
cmp    edi, edx
cmovl  eax, edi
cmp    edi, esi
cmovl  eax, esi
ret
```

DrDoom proved this C ([`examples/clamp/clamp.c`](examples/clamp/clamp.c)) equal to it on every input:

```c
int clamp(int value, int low, int high)
{
    if (value < low)
        return low;
    if (value > high)
        return high;
    return value;
}
```

```
"verdict": "PROVEN",
"detail": "certificate clamp.smt2; 200 of 200 random runs ran to completion and agree"
```

With `<=` in place of the first `<`, the verdict is COUNTEREXAMPLE
([`examples/clamp-counterexample/`](examples/clamp-counterexample/)): for value = 3, low = 3 and
high = 0 the original returns 0 and the changed C returns 3, and replaying that input on both in the
emulator shows the same difference (`"replay": ["return value: original 0x0, recovered 0x3"]`). The C
in the examples was written by hand, standing in for what the model writes, so anyone can rebuild
them without an API key; the verdicts and certificates come from DrDoom's own pipeline.

### Check a proof yourself in one minute, without Ghidra

You need [uv](https://docs.astral.sh/uv/getting-started/installation/) and git. On Linux and macOS,
uv installs with `curl -LsSf https://astral.sh/uv/install.sh | sh` (restart your shell afterwards).

[`examples/`](examples/) holds four real results: two PROVEN functions (one of them, on arm64,
under a stated assumption about its return type), a BOUNDED loop and a COUNTEREXAMPLE, each with
its recovered C and certificate files, plus the [backdoor](examples/backdoor/) demo. Checking them
needs only z3, which uvx fetches:

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uvx --from z3-solver z3 examples/clamp/clamp.smt2                     # unsat: proven equal
uvx --from z3-solver z3 examples/clamp-counterexample/clamp.query.smt2  # sat: they differ
```

`unsat` means that, under DrDoom's [stated assumptions](#what-a-proof-rests-on-trusted-base-and-assumptions), no input makes
the recovered C and the original machine code behave differently (that the query says this still rests on
DrDoom's lifting; see [Certificates](docs/certificates.md)).
[`examples/README.md`](examples/README.md) explains each example and the other files.

![Re-checking the certificates from the session above: z3 prints unsat for clamp.smt2, 48 unsat for its 48 lemma blocks, and unsat for string_length.smt2; recheck.py checks every file of both sets with z3 and cvc5 and ends with 9 files ok, 0 failed, 2 skipped.](docs/images/recheck.svg)

*Real output of the re-check commands, run on the certificates from the session above.*

## Get started

The Claude Code plugin is the main way in. It needs no API key: your own Claude Code session writes
the C on your plan. Other MCP clients and the standalone CLI are below.

**Prerequisites.** `drdoom setup` checks all of these and prints the install command for your
system for anything missing (every package name per system: [Install](docs/install.md)):

- **uv** (it fetches Python 3.12 itself)
- **clang and lld**, and **`llvm-objdump` and `llvm-mc` from LLVM 21 or 23** (macOS:
  `brew install llvm lld`; Debian/Ubuntu: `sudo apt-get install -y clang lld`, and LLVM 21's tools
  on Ubuntu 24.04). Without those LLVM tools every proof comes back UNKNOWN.
- **A compiler sandbox**: built into macOS; on Linux, bubblewrap (or Landlock, Linux 5.13+)
- **Java (a JDK) 21 or newer**, as your Ghidra needs (25 for Ghidra 12.2)
- **Ghidra**: `drdoom setup` offers to download it

![drdoom setup: the DRDOOM banner, then a check mark for each prerequisite (Python 3.12, clang, ld.lld, llvm-objdump and llvm-mc from LLVM 23, the macOS SDK, the Python modules, the MCP server, JDK 21, Ghidra 12.1.4, the compiler sandbox, disk space, z3), Claude credentials marked optional, and "All checks passed."](docs/images/setup.svg)

*`drdoom setup` on a Mac (real output; home folder paths shortened to ~).*

### Install the Claude Code plugin

1. Install it:

   ```sh
   claude plugin marketplace add NewYorkImperialist/drdoom
   claude plugin install drdoom@drdoom
   ```

2. Start Claude Code the first time with a longer start-up timeout: `MCP_TIMEOUT=180000 claude`. The
   first start installs DrDoom's Python packages (1-2 minutes), and the first analysis of a binary
   takes about a minute. Later starts are fast.
3. Ask Claude to decompile a binary, or run `/drdoom:prove <binary>`. If Ghidra or Java is missing, the
   first call (`drdoom_open`) stops with a SETUP ERROR that gives the exact command to fix it; a missing
   clang or compiler sandbox stops the first `drdoom_prove` the same way. Missing LLVM tools give no error:
   every proof comes back UNKNOWN (see the prerequisites above).

Results go to `./drdoom-out/<binary name>/`: the C, the certificates, `report.json` and `SUMMARY.md`.

### Quick start

**Your first binary.** DrDoom reads ELF and Mach-O binaries for x86-64 and arm64 (an x86-64 Mach-O
loads but is untested; see [Supported targets](#supported-targets)).
[`examples/target.c`](examples/target.c) holds thirteen small test functions (`clamp`, `abs_diff`, a
`switch`, three loops, ...). Build it in a clone of this repo (the one from
[the one-minute check](#check-a-proof-yourself-in-one-minute-without-ghidra) will do):

```sh
clang -O2 -dynamiclib -o target.dylib examples/target.c   # macOS: an arm64 Mach-O library
clang --target=x86_64-linux-gnu -O2 -ffreestanding -fno-pic -c examples/target.c -o target.o \
  && ld.lld --entry=0 -o target.elf target.o           # Linux: a static x86-64 ELF
```

Then ask Claude: *Decompile clamp in /full/path/to/target.dylib with drdoom* (or run
`/drdoom:prove /full/path/to/target.dylib clamp`). The first `drdoom_open` runs Ghidra's analysis
(about 20-60 seconds) and lists the functions it can prove (12 or 13, depending on the build), callees
first, starting with `clamp`. Claude reads `clamp` with `drdoom_function`, writes C for it, and
`drdoom_prove` answers:

```
PROVEN: clamp for _clamp @ 0x4c0 (attempt 1)
```

The address depends on your clang. `/drdoom:prove` ends with a table of every function it did, the
verdict for each word for word, and the output folder. The table has the same columns as
`SUMMARY.md`; the prototype is the one Claude wrote:

| entry | Ghidra name | recovered as | verdict |
|---|---|---|---|
| 0x4c0 | _clamp | int clamp(int x, int lo, int hi) | PROVEN |

It writes `clamp.c` and its certificate `clamp.smt2` to `drdoom-out/target.dylib/` in Claude's working
folder; `uvx --from z3-solver z3 clamp.smt2` there prints `unsat`.

When every function is done, `drdoom_status` sums them up:

![drdoom_status for the stripped target: 13 functions, proven 10, bounded 2, todo 1, with a table of entry, Ghidra name, size, status and recovered name (clamp PROVEN after two attempts, string_length BOUNDED K=8, hash_bytes BOUNDED K=4, one function still todo), the reminder that BOUNDED holds only up to its loop bound and TESTED and UNKNOWN are not proofs, and verdict tiles.](docs/images/status.svg)

*Real `drdoom_status` output for the session above, all C written by hand in Claude's place (the
one todo, `copy_bytes`, a vectorized loop, was not submitted: on 2026-12-24 its proof was still running
after 15 minutes). The tiles
under it are drawn by the CLI's own tile code from the table's counts.*

### Other MCP clients, and the CLI

`drdoom mcp` is a plain stdio MCP server, so it works with any MCP client (Codex, Cursor, Claude Code
without the plugin):

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uv sync --extra ghidra      # keep --extra ghidra every time you sync
uv run drdoom setup         # checks every prerequisite and offers to download Ghidra
claude mcp add drdoom -- uv run --project "$PWD" --extra ghidra drdoom mcp   # or: codex mcp add ...
```

The standalone `uv run drdoom prove <binary>` is still under construction. It calls the Claude API
itself, so it needs `ant auth login` (or `ANTHROPIC_API_KEY`) first.

## What the verdicts mean

Every finished function has exactly one verdict:

| Verdict | What it tells you |
|---|---|
| **PROVEN** | Equal to the machine code on every input, under the [trusted base](#what-a-proof-rests-on-trusted-base-and-assumptions). Comes with a certificate. |
| **BOUNDED (K=8)** | Equal on every input on which no instruction of the original runs more than K+1 times (each loop at most K iterations), with a certificate. For a strlen-like loop with K = 8, that is every string of up to 8 characters. The verdict always states K. |
| **PROVEN (assumes …)**, **BOUNDED (K=…, assumes …)** | Equal wherever each named label holds (most say that callers and callees use values as their declared types say). Never shown as plain PROVEN. |
| **TESTED** | Agreed with the machine code on random inputs, with at least 50 runs that ran to completion. Not a proof. |
| **UNKNOWN** | Not checked: fewer than 50 random runs ran to completion, a floating-point value was left uncompared, or random testing can't stand in for a proof on this code. |
| **COUNTEREXAMPLE** | Differs from the machine code on a concrete input, which comes with it. |
| **PROVER_BUG** | The prover said proven, but testing found a difference: a DrDoom bug. Nothing is recorded as proven. |
| **REJECTED**, **BUILD_ERROR** | No C accepted: DrDoom's own checks turned it down, or clang or the linker couldn't build it, and the repair rounds ran out. The C is kept under `attempts/`. |
| **FAILED**, **REFUSED** | No C accepted, for a reason outside the C: DrDoom hit an internal error or (CLI) the API call failed; or (CLI only) Claude declined to write C. |

A TESTED verdict can carry a label too, when random testing left out a value that differed between
the two versions. A function that calls itself directly can be PROVEN for any depth, by an induction
rule whose side conditions are checked for each proof.

"Equal" means that for every input the two versions return the same value, make the same calls (same
targets, same arguments, same memory visible to each callee), leave the same callee-saved registers
and stack pointer, and leave the same memory outside the function's own stack frame; crashes count
too. Scratch registers, the function's own frame, instruction order and register allocation may
differ.

Every verdict and label in full: [Verdicts](docs/verdicts.md). Every observable, register by
register: [What "equivalent" means](docs/equivalence.md). The certificate files and how to re-check
them: [Certificates](docs/certificates.md).

## What a proof rests on (trusted base and assumptions)

A PROVEN verdict is only as good as what it takes as given:

- **Ghidra's instruction semantics** (SLEIGH, through pypcode), and a processor that implements every
  instruction the original uses
- **DrDoom's own lifting and symbolic execution**: a re-check confirms the solver's answer, not that
  the question was the right one
- **Z3**, for DrDoom's own solver run
- **The recorded clang and lld build**: the proof is about the C as compiled with those flags, not
  about the C in general
- **The loader model**: the binary runs at its link address, loaded the way its headers describe
- **Assumptions about the code's surroundings** (A1-A18): callers and callees follow the C calling
  convention, callees' results depend only on what they can see, memory never faults, floating point
  runs in its default mode, and no other thread changes memory during the call

Claude and Ghidra's decompiler are not trusted: the prover compares the recompiled C with the
original machine code itself, so whatever they get wrong shows up as a COUNTEREXAMPLE or a failed
proof. Names, comments and types shown next to a verdict are not part of the proof.

One page on what a verdict guarantees and what it doesn't: [Trust](docs/trust.md). Every assumption
in full, and every case that is not supported: [Trusted base and assumptions](docs/trusted-base.md).

## Limits

### Supported targets

| Architecture | Binary format | Status |
|---|---|---|
| x86-64 | ELF | In development |
| AArch64 | Mach-O (ELF too) | In development |
| x86-64 | Mach-O | Loaded, not tested |

For a universal (fat) Mach-O, DrDoom reads only the first slice.

- **Nothing is benchmarked yet**, so there is no measured time per function. The first Ghidra analysis
  of a small binary takes 20-60 seconds. Each solver call has a fixed work budget rather than a time
  limit, so a verdict doesn't depend on how fast the machine is; when a proof runs out of budget,
  the function goes to random testing and ends TESTED or UNKNOWN.
- **Tested only, never proven:** code DrDoom can see would break an assumption ("not supported"):
  floating-point SIMD code, `long double`, x87 code, half precision, `__float128`, code that changes
  the rounding mode, a struct returned through a hidden pointer, and more
  ([the list](docs/trusted-base.md#what-is-not-supported)).
- **Loops** get BOUNDED unless they always end within the bound. No proof says anything about stack
  depth: a proven recursive version may use more stack per call and overflow earlier.
- **Bad pointers:** memory is modelled as always there, so a version that would crash on a NULL
  pointer can be PROVEN equal to one that doesn't.
- **A hostile binary can try to steer your agent** through its symbol names and strings (see
  [Security](#security)).
- **Known gaps.** An internal audit and five independent reviews found more than 30 ways the prover
  could say PROVEN when the two versions differ; each is now fixed or ends as "not supported". Nine
  are still open (December 2026): [Known gaps](docs/known-gaps.md). Review keeps finding such bugs,
  and more are expected.

## Examples

Each example asks one question and ends with the command that checks the answer, with nothing but
z3 (`uvx --from z3-solver z3 ...`, or `uv run z3 ...` in a checkout). Details:
[`examples/README.md`](examples/README.md).

| Example | The question | Verdict, word for word | Check |
|---|---|---|---|
| [`clamp`](examples/clamp/) (x86-64) | Is this C equal to `clamp`'s machine code? | PROVEN | `z3 examples/clamp/clamp.smt2` prints `unsat` |
| [`header_sum`](examples/header_sum/) (arm64) | Is a weighted byte sum, computed in another order, equal? | PROVEN (assumes callers read no floating-point value from this function's vector result registers (v0-v3): its declared return type has no floating-point part (wrong if the original returns a float or double, which its callers read in d0)) | `z3 examples/header_sum/header_sum.smt2` prints `unsat` |
| [`str_len`](examples/str_len/) (x86-64) | Is this strlen-like loop equal, for strings of up to 8 characters? | BOUNDED (K=8) | `z3 examples/str_len/str_len.smt2` prints `unsat` |
| [`clamp-counterexample`](examples/clamp-counterexample/) (x86-64) | Does `<=` in place of `<` change anything? | COUNTEREXAMPLE | `z3 examples/clamp-counterexample/clamp.query.smt2` prints `sat` |
| [`backdoor`](examples/backdoor/) (x86-64, arm64) | Does a binary match its published source? (We planted a master password in one build.) | PROVEN for the honest build; COUNTEREXAMPLE for the other, and the input is the password | `z3 examples/backdoor/shipped-x86_64/check_token.query.smt2` prints `sat` |
| [`patchdiff`](examples/patchdiff/) (x86-64, arm64) | Did a security fix (cJSON 1.7.18, CVE-2024-31755) change these 4 chosen functions? Each is 1.7.17's source against 1.7.18's machine code: three whose source didn't change, then `cJSON_SetValuestring`, where the counterexample's input is `valuestring = NULL`, the case the fix is about. | PROVEN, PROVEN, PROVEN; COUNTEREXAMPLE | `z3 examples/patchdiff/x86_64/cJSON_SetValuestring/cJSON_SetValuestring.query.smt2` prints `sat` |
| [`deobf`](examples/deobf/) (x86-64) | Is a short, readable rewrite equal to a scrambled function? (We scrambled four functions by hand; a Claude run that was not given the source wrote the C.) | PROVEN for Claude's C; COUNTEREXAMPLE for a believable wrong rewrite of each, including one 2,000 random test runs miss | `z3 examples/deobf/add_or_magic-wrong-x86_64/add_or_magic.query.smt2` prints `sat` |

## Benchmarks

A first pilot with a real model is under way. No results are claimed yet.

## Security

DrDoom reads untrusted binaries and compiles C written by a language model. In short:

- No code from the binary is ever run natively: it is only lifted and emulated. Run DrDoom on
  binaries you would open in Ghidra.
- Text from the binary (symbol names, strings, decompiler output) reaches your agent. In Claude Code,
  keep the default permission prompts on for tools other than DrDoom's while it runs.
- clang and lld run in an OS sandbox with no network, a clean environment and no access to your home
  directory, and DrDoom checks the C before compiling it. If no sandbox works, DrDoom refuses to
  compile (see [Sandbox](#sandbox)).
- Keep your API key out of DrDoom's environment: log in with `ant auth login` instead of exporting
  it.
- Your agent can write output only under `./drdoom-out`, and a `report.json` that came with a
  download can't mark functions as proven (saved progress is signed with a key in `~/.drdoom`).

Everything in full (how the sandbox is tested, the checks on the C, limits, cost):
[Security](docs/security.md).

### Sandbox

When no compiler sandbox works, DrDoom stops instead of compiling, and the plugin answers every
`drdoom_prove` with a SETUP_ERROR that tells your agent to stop and tell you. To fix it:

- **macOS:** `/usr/bin/sandbox-exec` must be present (it ships with macOS).
- **Linux:** install bubblewrap (`sudo apt-get install -y bubblewrap`, Fedora: `sudo dnf install -y
  bubblewrap`; `drdoom setup` prints the command for your distribution). Ubuntu 23.10 and later block
  the user namespaces it needs through AppArmor. The narrow fix is an AppArmor profile for
  `/usr/bin/bwrap` that allows them, in `/etc/apparmor.d/bwrap`:

  ```
  abi <abi/4.0>,
  include <tunables/global>
  profile bwrap /usr/bin/bwrap flags=(unconfined) {
    userns,
    include if exists <local/bwrap>
  }
  ```

  then `sudo systemctl reload apparmor`. The other fix,
  `sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0`, is system-wide: it turns that
  protection off for every program, not only bubblewrap. Without bubblewrap, DrDoom falls back to
  Landlock (kernel 5.13+).
  `DRDOOM_SANDBOX=bwrap` or `DRDOOM_SANDBOX=landlock` makes it try only that one.

### Running without a sandbox (humans only)

Only on machines and binaries you trust, you can compile without a sandbox: `drdoom --no-sandbox
prove ...`, `drdoom mcp --no-sandbox`, or `DRDOOM_NO_SANDBOX=1` (for the Claude Code plugin, set it in
the environment you start `claude` from). Then a hostile binary may be able to make the compiler read
files you own. DrDoom's own messages to your agent (tool descriptions, instructions and errors) never mention
this switch; its setup errors point only at the Sandbox section above.

## Documentation

| Guide | Use it for |
|---|---|
| [Install](docs/install.md) | Every prerequisite per system, the plugin's first run, other MCP clients, where DrDoom looks for Ghidra |
| [Verdicts](docs/verdicts.md) | Every verdict and label in full, the plugin's statuses, how BOUNDED works, recursive functions |
| [Trust](docs/trust.md) | What a PROVEN verdict guarantees and doesn't, what is trusted, how it was tested |
| [Trusted base and assumptions](docs/trusted-base.md) | Every assumption in full, what is not supported |
| [Known gaps](docs/known-gaps.md) | The ways PROVEN can still be wrong that are known and open |
| [What "equivalent" means](docs/equivalence.md) | Every observable compared, register by register |
| [Certificates](docs/certificates.md) | The certificate files, re-checking them, normalisation and its lemmas |
| [How it works](docs/how-it-works.md) | Why DrDoom checks its output, the architecture, the steps from lifting to repair |
| [Security](docs/security.md) | The sandbox in detail, checks on the C, saved progress, limits, cost |
| [Contributing](CONTRIBUTING.md) | Running the tests, CI and shards, the stack |

## Related work

| Project | Uses an LLM | Verifies output | What it checks |
|---|---|---|---|
| [Kong](https://github.com/amruth-sn/kong) | Yes | No | Names functions and recovers types with an LLM and Ghidra. No verification. |
| [Fission](https://github.com/fission-systems/Fission) | No | Partly | Per-function differential testing and SMT checks, but its SMT proofs compare its own internal IRs, not the output against the machine code. |
| SymDec, D-LiFT, DecIR and others | Varies | Partly | Academic research prototypes that check single functions. |
| **DrDoom** | Yes | Yes | SMT proof that the recompiled output matches the original machine code, with exportable certificates. |

## Contributing

How to run the tests, how CI runs them, and what DrDoom is built with: [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).

---

<p align="center">
  <img src="./assets/logo.png" width="160" alt="DrDoom"> <br />
  <b>DrDoom</b>: The world's first formally verifying agentic reverse engineer.
</p>
