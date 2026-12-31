<div align="center">

<img src="https://raw.githubusercontent.com/NewYorkImperialist/drdoom/main/assets/banner.png" alt="DrDoom: The Verified Agentic Decompiler. The world's first formally verifying agentic reverse engineer." width="100%">

**LLM-written C, mathematically proven to match the machine code.**

[![License: Apache 2.0](https://img.shields.io/badge/license-Apache_2.0-blue.svg)](https://github.com/NewYorkImperialist/drdoom/blob/main/LICENSE)
![Python 3.12](https://img.shields.io/badge/python-3.12-blue.svg)
![Targets: x86-64 and arm64, ELF and Mach-O](https://img.shields.io/badge/targets-x86--64%20%7C%20arm64-green.svg)
![Claude Code plugin](https://img.shields.io/badge/Claude_Code-plugin-orange.svg)

[Results](#results) · [See it work](#see-it-work) · [Check a proof yourself](#check-a-proof-yourself-in-one-minute-without-ghidra) · [Install](#get-started) · [Verdicts](#what-the-verdicts-mean) · [Docs](#documentation)

</div>

---

![drdoom setup: the DRDOOM banner wipes in, then a check mark appears for each prerequisite (Python 3.12, clang, ld.lld, llvm-objdump and llvm-mc from LLVM 23, the macOS SDK, the Python modules, the MCP server, JDK 21, Ghidra 12.1.4, the compiler sandbox, disk space, z3), Claude credentials marked optional, and "All checks passed."](https://raw.githubusercontent.com/NewYorkImperialist/drdoom/main/docs/images/setup.gif)

Give DrDoom a binary with no source code. For each function, Claude writes readable C with real
names and types. DrDoom compiles that C and asks a solver one question: **is there any input on which
this C and the original machine code behave differently?**

- If there is none, the function is **PROVEN**, with a certificate anyone can re-check with an
  off-the-shelf solver.
- If there is one, DrDoom shows the exact input, replays it on both versions to confirm, and hands it
  back to Claude, which fixes the C.

Every function ends with a [verdict](#what-the-verdicts-mean), so you know which parts of the output
rest on a proof and which don't.

![A Claude Code session. Asked to decompile the stripped binary ~/demo/target, Claude submits C for clamp that tests the high bound before the low one. DrDoom answers COUNTEREXAMPLE: it differs in the return value, with the three input values and a replay where the original returns 0xfffff7fd and the C returns 0xffff8000. Claude swaps the two tests and submits again. DrDoom answers PROVEN, attempt 2: certificate clamp.smt2, 200 of 200 random runs agree. Running z3 on clamp.smt2 prints unsat.](https://raw.githubusercontent.com/NewYorkImperialist/drdoom/main/docs/images/plugin.gif)

*The plugin, replayed from a real session: every DrDoom reply is its actual output, from `drdoom mcp`
driven over stdio on a stripped build of [`examples/target.c`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/target.c). The request, Claude's
sentences and the C were written by hand in Claude's place, and the pauses are set for reading.
Scripts: [`scripts/readme/`](https://github.com/NewYorkImperialist/drdoom/blob/main/scripts/readme/).*

## Why

LLMs have gotten good at reverse engineering. Give one a stripped function and it hands back C with
sensible names, real types and clean control flow, in seconds instead of hours. They also
hallucinate, and in reverse engineering a hallucination doesn't look like one. Recovered code with a
flipped comparison, an off-by-one or a dropped side effect reads just as cleanly as correct code. The
names are plausible, the structure is tidy, and your understanding of the binary is now wrong in a
way you can't see by reading it.

Traditional decompilers (Ghidra, IDA) have the same problem in a quieter form: their output is a
readable approximation. DrDoom pairs an agent with formal verification (symbolic execution and SMT
solving, a form of translation validation), so the C you get back is either proven equal to the
machine code, under [stated assumptions](#what-a-proof-rests-on-trusted-base-and-assumptions), or clearly marked as not proven.

### Why not just compare the bytes?

Because correct C almost never compiles back to the same bytes. The original was built with a
compiler, version and set of flags you usually don't know; DrDoom's clang picks other registers,
orders instructions differently and puts the code somewhere else. And the same bytes are the wrong
goal anyway: `x * 2` and `x + x` compile to different instructions that always give the same result,
while changing one constant leaves the bytes nearly identical and the behavior wrong. Projects that do
insist on identical bytes ("matching decompilation") need the exact original compiler and flags, and
often weeks of hand-tuning for one hard function.

So DrDoom compares behavior instead: for every possible input, do both versions return the same
values, write the same memory, and make the same calls with the same arguments? The solver answers
that for all inputs at once.

## Results

DrDoom was benchmarked in December 2026 on real code, through the Claude Code plugin, with Claude
Sonnet 5.6 writing the C. Both benchmarks use stripped x86-64 binaries built with clang `-O2`.

| | [zlib 1.3.1](https://github.com/madler/zlib) | Fresh code |
|---|---:|---:|
| Functions | 78 | 26 |
| **Proven** (PROVEN or BOUNDED, with certificates) | **42** | **13** |
| &nbsp;&nbsp;PROVEN | 25 | 5 |
| &nbsp;&nbsp;PROVEN, under a stated assumption | 8 | 4 |
| &nbsp;&nbsp;BOUNDED, proven for loops up to a bound | 9 | 4 |
| **Tested** (agreed on random inputs) | 28 | 8 |
| Wrong C left unmarked | **0** | **0** |

- **More than half of every binary comes back mathematically proven**, each proof with a certificate
  you can re-check yourself.
- **Zero wrong results.** Every difference found along the way went back to Claude and was fixed
  before the function was done. Anything not proven is labelled as such, so you always know what you
  can rely on.
- **Fresh code, not just famous code.** zlib is in every model's training data, so DrDoom is also
  measured on 26 functions from open-source C projects first committed after June 2026 (a COBS codec,
  a safetensors reader, terminal graphics helpers): the same proof rate on code the model is very
  unlikely to have seen.

## See it work

### It catches a planted backdoor

[`examples/backdoor/`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/backdoor/) asks whether a binary matches its published source. One
build has a master password planted in it. The honest build is PROVEN; the other gets a
COUNTEREXAMPLE, and the input DrDoom finds *is the password*, in about two seconds. 2,000 random test
runs on the same build find nothing.

![DrDoom comparing a login check's published source against two builds: the honest build is PROVEN, the backdoored builds (x86-64 and arm64) get a COUNTEREXAMPLE whose input is the planted master password, letmein!](https://raw.githubusercontent.com/NewYorkImperialist/drdoom/main/docs/images/backdoor.gif)

*A recording of [`examples/backdoor/demo.py`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/backdoor/demo.py), real output.*

### A real result

`clamp` from [`examples/target.c`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/target.c), compiled for x86-64 with clang `-O2`, is 13 bytes
of machine code:

```
mov    eax, edx
cmp    edi, edx
cmovl  eax, edi
cmp    edi, esi
cmovl  eax, esi
ret
```

DrDoom proved this C ([`examples/clamp/clamp.c`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/clamp/clamp.c)) equal to it on every input:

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
([`examples/clamp-counterexample/`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/clamp-counterexample/)): for value = 3, low = 3 and
high = 0 the original returns 0 and the changed C returns 3, and replaying that input on both in the
emulator shows the same difference (`"replay": ["return value: original 0x0, recovered 0x3"]`).

The C in the examples was written by hand, standing in for what the model writes, so anyone can
rebuild them without an API key; the verdicts and certificates come from DrDoom's own pipeline.

### More examples

Each one asks a question and ends with a command that checks the answer using nothing but z3.
Details: [`examples/README.md`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/README.md).

| Example | The question | Verdict | Check |
|---|---|---|---|
| [`clamp`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/clamp/) (x86-64) | Is this C equal to `clamp`'s machine code? | PROVEN | `z3 examples/clamp/clamp.smt2` prints `unsat` |
| [`header_sum`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/header_sum/) (arm64) | Is a weighted byte sum, computed in another order, equal? | PROVEN (assumes callers read no floating-point value from this function's vector result registers (v0-v3): its declared return type has no floating-point part (wrong if the original returns a float or double, which its callers read in d0)) | `z3 examples/header_sum/header_sum.smt2` prints `unsat` |
| [`str_len`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/str_len/) (x86-64) | Is this strlen-like loop equal, for strings of up to 8 characters? | BOUNDED (K=8) | `z3 examples/str_len/str_len.smt2` prints `unsat` |
| [`clamp-counterexample`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/clamp-counterexample/) (x86-64) | Does `<=` in place of `<` change anything? | COUNTEREXAMPLE | `z3 examples/clamp-counterexample/clamp.query.smt2` prints `sat` |
| [`backdoor`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/backdoor/) (x86-64, arm64) | Does a binary match its published source? | PROVEN for the honest build; COUNTEREXAMPLE for the other, and the input is the password | `z3 examples/backdoor/shipped-x86_64/check_token.query.smt2` prints `sat` |
| [`patchdiff`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/patchdiff/) (x86-64, arm64) | Did a security fix (cJSON 1.7.18, CVE-2024-31755) change these 4 functions? Each is 1.7.17's source against 1.7.18's machine code: three whose source didn't change, then `cJSON_SetValuestring`, where the counterexample's input is `valuestring = NULL`, the case the fix is about. | PROVEN, PROVEN, PROVEN; COUNTEREXAMPLE | `z3 examples/patchdiff/x86_64/cJSON_SetValuestring/cJSON_SetValuestring.query.smt2` prints `sat` |
| [`deobf`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/deobf/) (x86-64) | Is a short, readable rewrite equal to a scrambled function? (We scrambled four functions by hand; a Claude run that was not given the source wrote the C.) | PROVEN for Claude's C; COUNTEREXAMPLE for a believable wrong rewrite of each, including one 2,000 random test runs miss | `z3 examples/deobf/add_or_magic-wrong-x86_64/add_or_magic.query.smt2` prints `sat` |

## Check a proof yourself in one minute, without Ghidra

No Ghidra, no API key. You need [uv](https://docs.astral.sh/uv/getting-started/installation/) and git
(on Linux and macOS, uv installs with `curl -LsSf https://astral.sh/uv/install.sh | sh`; restart your
shell afterwards). z3 is fetched for you:

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uvx --from z3-solver z3 examples/clamp/clamp.smt2                     # unsat: proven equal
uvx --from z3-solver z3 examples/clamp-counterexample/clamp.query.smt2  # sat: they differ
```

`unsat` means that, under DrDoom's [stated assumptions](#what-a-proof-rests-on-trusted-base-and-assumptions), no input makes the
recovered C and the original machine code behave differently. (That the question says this still
rests on DrDoom's lifting; see [Certificates](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/certificates.md).) For a deeper check,
[`recheck/recheck.py`](https://github.com/NewYorkImperialist/drdoom/blob/main/recheck/) re-checks a whole certificate set with both z3 and cvc5, without
importing DrDoom:

![Re-checking the certificates from the session above: z3 prints unsat for clamp.smt2, 48 unsat for its 48 lemma blocks, and unsat for string_length.smt2; recheck.py checks every file of both sets with z3 and cvc5 and ends with 9 files ok, 0 failed, 2 skipped.](https://raw.githubusercontent.com/NewYorkImperialist/drdoom/main/docs/images/recheck.svg)

## Get started

The Claude Code plugin is the main way in. It needs no API key: your own Claude Code session writes
the C on your plan. Other MCP clients work too.

**Prerequisites.** `drdoom setup` checks all of these and prints the install command for your system
for anything missing (every package name per system: [Install](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/install.md)):

- **uv** (it fetches Python 3.12 itself)
- **clang and lld**, and **`llvm-objdump` and `llvm-mc` from LLVM 21 or 23** (macOS:
  `brew install llvm lld`; Debian/Ubuntu: `sudo apt-get install -y clang lld`, and LLVM 21's tools
  on Ubuntu 24.04). Without those LLVM tools every proof comes back UNKNOWN.
- **A compiler sandbox**: built into macOS; on Linux, bubblewrap (or Landlock, Linux 5.13+)
- **Java (a JDK) 21 or newer**, as your Ghidra needs (25 for Ghidra 12.2)
- **Ghidra**: `drdoom setup` offers to download it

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
   clang or compiler sandbox stops the first `drdoom_prove` the same way. Missing LLVM tools give no
   error: every proof comes back UNKNOWN (see the prerequisites above).

Results go to `./drdoom-out/<binary name>/`: the C, the certificates, `report.json` and `SUMMARY.md`.

### Quick start

**Your first binary.** DrDoom reads ELF and Mach-O binaries for x86-64 and arm64 (an x86-64 Mach-O
loads as well; see [Supported targets](#supported-targets)).
[`examples/target.c`](https://github.com/NewYorkImperialist/drdoom/blob/main/examples/target.c) holds thirteen small test functions (`clamp`, `abs_diff`, a
`switch`, three loops, ...). Build it in a clone of this repo:

```sh
clang -O2 -dynamiclib -o target.dylib examples/target.c   # macOS: an arm64 Mach-O library
clang --target=x86_64-linux-gnu -O2 -ffreestanding -fno-pic -c examples/target.c -o target.o \
  && ld.lld --entry=0 -o target.elf target.o           # Linux: a static x86-64 ELF
```

Then ask Claude: *Decompile clamp in /full/path/to/target.dylib with drdoom* (or run
`/drdoom:prove /full/path/to/target.dylib clamp`). The first `drdoom_open` runs Ghidra's analysis
(about 20-60 seconds) and lists the functions it can prove, callees first, starting with `clamp`.
Claude reads `clamp` with `drdoom_function`, writes C for it, and `drdoom_prove` answers:

```
PROVEN: clamp for _clamp @ 0x4c0 (attempt 1)
```

The address depends on your clang. `/drdoom:prove` ends with a table of every function it did and the
verdict for each, word for word. `clamp.c` and its certificate `clamp.smt2` land in
`drdoom-out/target.dylib/`, where `uvx --from z3-solver z3 clamp.smt2` prints `unsat`. When every
function is done, `drdoom_status` sums them up:

![drdoom_status for the stripped target: 13 functions, proven 10, bounded 2, todo 1, with a table of entry, Ghidra name, size, status and recovered name (clamp PROVEN after two attempts, string_length BOUNDED K=8, hash_bytes BOUNDED K=4, one function still todo), the reminder that BOUNDED holds only up to its loop bound and TESTED and UNKNOWN are not proofs, and verdict tiles.](https://raw.githubusercontent.com/NewYorkImperialist/drdoom/main/docs/images/status.svg)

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

A standalone CLI for whole binaries in CI (`uv run drdoom prove <binary>`, using the Claude API through
`ant auth login` or `ANTHROPIC_API_KEY`) is on the way.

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

"Equal" means that for every input the two versions return the same value, make the same calls (same
targets, same arguments, same memory visible to each callee), leave the same callee-saved registers
and stack pointer, and leave the same memory outside the function's own stack frame; crashes count
too. Scratch registers, the function's own frame, instruction order and register allocation may
differ. A function that calls itself directly can be PROVEN for any depth, by an induction rule whose
side conditions are checked for each proof.

Every verdict, label and plugin status in full: [Verdicts](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/verdicts.md). Every observable, register by register:
[What "equivalent" means](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/equivalence.md).

## What a proof rests on (trusted base and assumptions)

A PROVEN verdict is only as good as what it takes as given:

- **Ghidra's instruction semantics** (SLEIGH, through pypcode), and a processor that implements every
  instruction the original uses
- **DrDoom's own lifting and symbolic execution**: a re-check confirms the solver's answer, not that
  the question was the right one
- **Z3**, for DrDoom's own solver run (certificates can be re-checked with z3 and cvc5)
- **The recorded clang and lld build**: the proof is about the C as compiled with those flags, not
  about the C in general
- **The loader model**: the binary runs at its link address, loaded the way its headers describe
- **Assumptions about the code's surroundings** (A1-A18): callers and callees follow the C calling
  convention, callees' results depend only on what they can see, memory never faults, floating point
  runs in its default mode, and no other thread changes memory during the call

**Claude and Ghidra's decompiler are not trusted.** The prover compares the recompiled C with the
original machine code itself, so anything they get wrong is caught as a COUNTEREXAMPLE and goes back to Claude to fix. Names, comments and types shown next to a verdict are not part of the proof.

One page on what a verdict guarantees and what it doesn't: [Trust](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/trust.md). Every assumption
in full, and every case that is not supported: [Trusted base and assumptions](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/trusted-base.md).

## Scope

### Supported targets

| Architecture | Binary format | Status |
|---|---|---|
| x86-64 | ELF | Supported, benchmarked |
| AArch64 | Mach-O and ELF | Supported |
| x86-64 | Mach-O | Loads |

For a universal (fat) Mach-O, DrDoom reads the first slice.

- **Fast to start.** The first Ghidra analysis of a small binary takes 20-60 seconds. Each check has a
  budget of CPU time rather than wall-clock time, so a verdict never depends on how fast or busy the
  machine is.
- **Proofs where proofs are sound.** Code that would break one of the proof's assumptions, such as
  floating-point SIMD, `long double` or x87 code, is checked by random testing instead and labelled
  TESTED ([the list](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/trusted-base.md#what-is-not-supported)).
- **Loops** are proven up to a stated bound (BOUNDED), or for every input when they always end
  within it. Functions that call themselves can be proven for any depth.
- **Memory** is modelled as always mapped: the proof compares what both versions compute and
  write, not where they would crash.

Exactly what a verdict covers: [Trust](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/trust.md), [Trusted base and assumptions](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/trusted-base.md)
and [Known gaps](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/known-gaps.md).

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
[Security](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/security.md). To report a vulnerability, see [SECURITY.md](https://github.com/NewYorkImperialist/drdoom/blob/main/SECURITY.md).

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
files you own. DrDoom's own messages to your agent (tool descriptions, instructions and errors) never
mention this switch; its setup errors point only at the Sandbox section above.

## Documentation

| Guide | Use it for |
|---|---|
| [Install](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/install.md) | Every prerequisite per system, the plugin's first run, other MCP clients, where DrDoom looks for Ghidra |
| [How it works](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/how-it-works.md) | Why DrDoom checks its output, the architecture, the steps from lifting to repair |
| [Verdicts](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/verdicts.md) | Every verdict and label in full, the plugin's statuses, how BOUNDED works, recursive functions |
| [Trust](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/trust.md) | What a PROVEN verdict guarantees and doesn't, what is trusted, how it was tested |
| [Trusted base and assumptions](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/trusted-base.md) | Every assumption in full, what is not supported |
| [Known gaps](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/known-gaps.md) | The ways PROVEN can still be wrong that are known and open |
| [What "equivalent" means](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/equivalence.md) | Every observable compared, register by register |
| [Certificates](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/certificates.md) | The certificate files, re-checking them, normalisation and its lemmas |
| [Security](https://github.com/NewYorkImperialist/drdoom/blob/main/docs/security.md) | The sandbox in detail, checks on the C, saved progress, limits, cost |
| [Contributing](https://github.com/NewYorkImperialist/drdoom/blob/main/CONTRIBUTING.md) | Running the tests, CI and shards, the stack |

## Related work

| Project | Uses an LLM | Verifies output | What it checks |
|---|---|---|---|
| [Kong](https://github.com/amruth-sn/kong) | Yes | No | Names functions and recovers types with an LLM and Ghidra. No verification. |
| [Fission](https://github.com/fission-systems/Fission) | No | Partly | Per-function differential testing and SMT checks, but its SMT proofs compare its own internal IRs, not the output against the machine code. |
| SymDec, D-LiFT, DecIR and others | Varies | Partly | Academic research prototypes that check single functions. |
| **DrDoom** | Yes | Yes | SMT proof that the recompiled output matches the original machine code, with exportable certificates. |

## Contributing

Issues and pull requests are welcome. How to run the tests, how CI runs them, and what DrDoom is built
with: [CONTRIBUTING.md](https://github.com/NewYorkImperialist/drdoom/blob/main/CONTRIBUTING.md).

## License

Apache License 2.0. See [LICENSE](https://github.com/NewYorkImperialist/drdoom/blob/main/LICENSE) and [NOTICE](https://github.com/NewYorkImperialist/drdoom/blob/main/NOTICE).

---

<p align="center">
  <img src="https://raw.githubusercontent.com/NewYorkImperialist/drdoom/main/assets/logo.png" width="160" alt="DrDoom"> <br />
  <b>DrDoom</b>: The world's first formally verifying agentic reverse engineer.
</p>
