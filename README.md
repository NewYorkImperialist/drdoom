<div align="center">

<img src="./assets/banner.png" alt="DrDoom: The Verified Agentic Decompiler. The world's first formally verifying agentic reverse engineer." width="100%">

**LLM-written C, mathematically proven to match the machine code.**

</div>

> **Status: early preview.** The Claude Code plugin runs end to end on small test
> binaries (x86-64 ELF and arm64 Mach-O). Nothing is benchmarked yet. The standalone
> CLI (`drdoom prove`) is still under construction.

<!-- DRAFT (readme-slim-2): the first screen (What is DrDoom? through Install and run) is a placeholder
until the Rattle/Kong/REA/Shannon keep/cut/add list arrives. Sections from "Supported targets" down
are final. -->

## What is DrDoom?

Right now, traditional decompilers (like Ghidra or IDA) produce readable approximations, and
standard LLMs can make those approximations look even cleaner, but both get edge cases wrong,
drop subtle pointer arithmetic, and misinterpret undefined behavior. By pairing an autonomous
agent with formal verification (SMT solving over symbolic execution, a form of translation
validation), DrDoom gives you mathematically guaranteed semantic equivalence between the raw
machine code and the reconstructed source code, under its
[stated assumptions](#trusted-base-and-assumptions).

In plain terms: you give DrDoom a binary with no source code. For each function, Claude reads
Ghidra's decompiler output and writes readable C with real names. DrDoom compiles that C and asks a
solver whether any input can make the compiled C and the original machine code behave differently.
If none can, the function is PROVEN and comes with a certificate that anyone can re-check. If one
can, you get that input, and so does Claude, which fixes the C (at most three repair rounds). Every
function ends with a [verdict](#verdicts), so you know which parts of the output rest on a proof and
which don't. Step by step: [How it works](docs/how-it-works.md).

Words used here:

- **SMT solver** ([Z3](https://github.com/Z3Prover/z3)): a program that decides whether a set of
  formulas over bits and numbers can all be true at once, and gives an example when they can.
- **Symbolic execution**: running code on unknown inputs, so the result is a formula that covers
  every input instead of one value.
- **Certificate**: a text file (`.smt2`) holding the exact question the solver answered, so anyone
  can ask it again with their own solver.
- **Differential testing**: running both versions on the same random inputs and comparing what they do.

## In action

<!-- demo GIF goes here once the CLI runs end to end -->

The CLI opens with:

```
██████╗ ██████╗ ██████╗  ██████╗  ██████╗ ███╗   ███╗
██╔══██╗██╔══██╗██╔══██╗██╔═══██╗██╔═══██╗████╗ ████║
██║  ██║██████╔╝██║  ██║██║   ██║██║   ██║██╔████╔██║
██║  ██║██╔══██╗██║  ██║██║   ██║██║   ██║██║╚██╔╝██║
██████╔╝██║  ██║██████╔╝╚██████╔╝╚██████╔╝██║ ╚═╝ ██║
╚═════╝ ╚═╝  ╚═╝╚═════╝  ╚═════╝  ╚═════╝ ╚═╝     ╚═╝
```

## A real example

`clamp` from [`spike/target.c`](spike/target.c), compiled for x86-64 with clang `-O2`, is 13 bytes
of machine code (`original_bytes` in [`verdict.json`](examples/clamp/verdict.json)):

```
mov    eax, edx
cmp    edi, edx
cmovl  eax, edi
cmp    edi, esi
cmovl  eax, esi
ret
```

This C ([`examples/clamp/clamp.c`](examples/clamp/clamp.c)) is proven equal to it on every input:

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

Change the first `<` to `<=` and the answer is COUNTEREXAMPLE
([`examples/clamp-counterexample/`](examples/clamp-counterexample/)): with value = 3, low = 3 and
high = 0 the original returns 0 and the changed C returns 3, and replaying that input on both in
the emulator shows the same difference. The C in the examples was written by hand, standing in for
what the model writes, so anyone can rebuild them without an API key; the verdicts and certificates
come from DrDoom's own pipeline.

### Try it in one minute, without Ghidra

You need [uv](https://docs.astral.sh/uv/getting-started/installation/) and git. On Linux and macOS,
uv installs with `curl -LsSf https://astral.sh/uv/install.sh | sh` (restart your shell afterwards).

[`examples/`](examples/) holds four real results: two PROVEN functions (one of them, on arm64,
under a stated assumption about its return type), a BOUNDED loop and a COUNTEREXAMPLE, each with
its recovered C and certificate files. Checking them needs only z3, which
uvx fetches:

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uvx --from z3-solver z3 examples/clamp/clamp.smt2                     # unsat: proven equal
uvx --from z3-solver z3 examples/clamp-counterexample/clamp.query.smt2  # sat: they differ
```

`unsat` means that, under DrDoom's [stated assumptions](#trusted-base-and-assumptions), no input makes
the recovered C and the original machine code behave differently (that the query says this still rests on
DrDoom's lifting; see [Certificates](docs/certificates.md)).
[`examples/README.md`](examples/README.md) explains each example and the other files.

## Install and run

There are three ways in: the Claude Code plugin, the MCP server for any other MCP client, and the
standalone `drdoom prove` command (still under construction). The plugin and the MCP server need no
API key: your own agent writes the C on your existing plan. Every install command per system, the
first run in detail and where DrDoom looks for Ghidra: [Install](docs/install.md).

**Prerequisites.** `drdoom setup` checks all of these and prints the install command for anything
missing ([full list](docs/install.md#prerequisites)):

- **uv** (it fetches Python 3.12 itself)
- **clang and lld**, and **`llvm-objdump` and `llvm-mc` from LLVM 21 or 23** (macOS:
  `brew install llvm lld`; Debian/Ubuntu: `sudo apt-get install -y clang lld`, and LLVM 21's tools
  on Ubuntu 24.04). Without those LLVM tools every proof ends UNKNOWN.
- **A compiler sandbox**: built into macOS; on Linux, bubblewrap (or Landlock, Linux 5.13+)
- **Java (a JDK) 25** (21 for Ghidra 12.1)
- **Ghidra**: `drdoom setup` offers to download it

### Claude Code plugin

```sh
claude plugin marketplace add NewYorkImperialist/drdoom
claude plugin install drdoom@drdoom
MCP_TIMEOUT=180000 claude    # first start only: it installs DrDoom's Python packages (1-2 minutes)
```

Then ask Claude to decompile a binary, or run `/drdoom:prove <binary>`. If Ghidra or Java is
missing, the first call stops with a SETUP ERROR that gives the exact command to run. Results go to
`./drdoom-out/<binary name>/`: the C, the certificates, `report.json` and `SUMMARY.md`.

### Quick start

**Your first binary.** DrDoom reads ELF and Mach-O binaries for x86-64 and arm64 (an x86-64 Mach-O
loads but is untested; see [Supported targets](#supported-targets)).
[`spike/target.c`](spike/target.c) holds thirteen small test functions (`clamp`, `abs_diff`, a
`switch`, three loops, ...). Build it in a clone of this repo (the one from
[the one-minute check](#try-it-in-one-minute-without-ghidra) will do):

```sh
clang -O2 -dynamiclib -o target.dylib spike/target.c   # macOS: an arm64 Mach-O library
clang --target=x86_64-linux-gnu -O2 -ffreestanding -fno-pic -c spike/target.c -o target.o \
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

### Other MCP clients, and the CLI

`drdoom mcp` is a plain stdio MCP server, so it works with any MCP client (Codex, Cursor, Claude Code
without the plugin) and needs no API key:

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uv sync --extra ghidra      # keep --extra ghidra every time you sync
uv run drdoom setup         # checks every prerequisite and offers to download Ghidra
claude mcp add drdoom -- uv run --project "$PWD" --extra ghidra drdoom mcp   # or: codex mcp add ...
```

The standalone `uv run drdoom prove <binary>` is still under construction. It calls the Claude API
itself, so it needs `ant auth login` (or `ANTHROPIC_API_KEY`) first.

## Verdicts

Every finished function has exactly one verdict. In short:

| Verdict | What it tells you |
|---|---|
| **PROVEN** | No input makes the two versions behave differently, under the [trusted base and assumptions](#trusted-base-and-assumptions). Comes with a certificate. |
| **BOUNDED (K=8)** | The same, but only for inputs on which no instruction runs more than K+1 times (each loop at most K iterations). Longer runs are not covered. The verdict always states K. |
| **PROVEN (assumes …)**, **BOUNDED (K=…, assumes …)** | Proven only if each named label holds (for example, that callers use the result as its declared type says). Never shown as plain PROVEN. |
| **TESTED** | No proof. The two versions agreed on random inputs, with at least 50 runs that ran to completion. Weaker evidence than PROVEN. |
| **UNKNOWN** | No proof and no evidence: for example, fewer than 50 random runs ran to completion, a floating-point value was left uncompared, or random testing can't stand in for a proof for this code. |
| **COUNTEREXAMPLE** | The two versions behave differently, and you get an input that shows it on both. |
| **PROVER_BUG** | The prover said proven, but testing found a difference: a DrDoom bug. Nothing is recorded as proven. |
| **REJECTED**, **BUILD_ERROR** | DrDoom's own checks turned the C down, or clang or the linker couldn't build it, and the repair rounds ran out. |
| **FAILED**, **REFUSED** | DrDoom hit an internal error or (CLI) the API call failed; or (CLI only) Claude declined to write C. |

"Equivalent" means that for every input the two versions return the same value, make the same calls
(same targets, same arguments, same memory visible to each callee), leave the same callee-saved
registers and stack pointer, and leave the same memory outside the function's own stack frame;
crashes count too. Scratch registers, the function's own frame, instruction order and register
allocation may differ.

More: every verdict and label in full, the plugin's in-progress statuses, how BOUNDED works and how
recursive functions are proven in [Verdicts](docs/verdicts.md); every observable, register by
register, in [What "equivalent" means](docs/equivalence.md); the certificate files and how to
re-check them in [Certificates](docs/certificates.md).

## Trusted base and assumptions

A proof is only as good as what it rests on. In short, DrDoom assumes:

- Ghidra's instruction semantics are correct, and the processor implements every instruction the
  original uses.
- The binary runs at its link address, loaded the way its headers describe.
- The stack pointer is aligned on entry, and pointers the function is given don't point into its own
  stack frame.
- Callees behave as functions of what they can see (their arguments and the memory visible to them),
  and the original follows the C calling convention at its calls.
- Memory is always there: a load or store through a bad pointer (NULL, say) doesn't fault, so a
  version that would crash there on real hardware can still be PROVEN equal to one that doesn't.
- Floating point runs in its default mode, and no other thread, signal handler or device changes
  memory while the function runs.

Where DrDoom can see that code would break one of its assumptions, it doesn't try a proof: the
function is "not supported" and falls back to differential testing (TESTED at best). The proof is
about the recovered C as compiled by clang with the recorded flags. Names, comments and types shown
next to a verdict are not part of the proof.

The full list, every case that is not supported, and how certificates name the assumptions (A1-A18):
[Trusted base and assumptions](docs/trusted-base.md).

### Limits and known gaps

- **Early preview.** The plugin runs end to end on small test binaries; nothing is benchmarked yet.
- **Loops and recursion.** A function with a loop gets BOUNDED unless the loop always ends within the
  bound. A proof says nothing about stack depth: a proven recursive version may use more stack per
  call than the original and overflow earlier.
- **Not supported, so tested only:** floating-point SIMD code, `long double`, x87 code, half precision,
  `__float128`, code that changes the rounding mode, and functions that return a struct through a
  hidden pointer or call one that does.
- **Known gaps (December 2026).** An internal audit and five independent reviews found more than 30
  ways the prover could say PROVEN when the two versions differ; each is now fixed or ends as "not
  supported". Nine are still open, among them crashes on bad pointers (not modelled), the x86-64 AF
  flag, and instruction encodings the processor rejects but Ghidra and LLVM accept. All nine:
  [Known gaps](docs/trusted-base.md#known-gaps).

## Supported targets

| Architecture | Binary format | Status |
|---|---|---|
| x86-64 | ELF | In development |
| AArch64 | Mach-O (ELF too) | In development |
| x86-64 | Mach-O | Loaded, not tested |

For a universal (fat) Mach-O, DrDoom reads only the first slice.

There are no confidence ratings here because nothing has been benchmarked yet.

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
  it. The plugin needs no key.
- Your agent can write output only under `./drdoom-out`, and a `report.json` that came with a download can't mark
  functions as proven (saved progress is signed with a key in `~/.drdoom`).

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
files you own. DrDoom never tells your agent about this switch, and its setup errors point only at the
Sandbox section above.

## Documentation

| Page | What's in it |
|---|---|
| [Install](docs/install.md) | Every prerequisite per system, the plugin's first run, the MCP server for other clients, where DrDoom looks for Ghidra |
| [How it works](docs/how-it-works.md) | Why DrDoom checks its output, the architecture, and the lift, recover, recompile, prove, test and repair steps |
| [Verdicts](docs/verdicts.md) | Every verdict and label, the plugin's statuses, how BOUNDED works, recursive functions |
| [What "equivalent" means](docs/equivalence.md) | Every observable compared, register by register |
| [Certificates](docs/certificates.md) | The certificate files, re-checking them, normalisation and its lemmas |
| [Trusted base and assumptions](docs/trusted-base.md) | The full list, what is not supported, known gaps |
| [Security](docs/security.md) | The sandbox in detail, checks on the C, saved progress, limits, cost |
| [Project](docs/project.md) | Status, roadmap, stack |
| [Contributing](docs/contributing.md) | The test tiers, CI and shards |

## Related work

| Project | Uses an LLM | Verifies output | What it checks |
|---|---|---|---|
| [Kong](https://github.com/amruth-sn/kong) | Yes | No | Names functions and recovers types with an LLM and Ghidra. No verification. |
| [Fission](https://github.com/fission-systems/Fission) | No | Partly | Per-function differential testing and SMT checks, but its SMT proofs compare its own internal IRs, not the output against the machine code. |
| SymDec, D-LiFT, DecIR and others | Varies | Partly | Academic research prototypes that check single functions. |
| **DrDoom** | Yes | Yes | SMT proof that the recompiled output matches the original machine code, with exportable certificates. |

## Running the tests

```sh
uv sync --extra ghidra        # the test tools come with it; Ghidra tests skip if no Ghidra is found
uv run pytest -m "not slow"   # fast tier: what CI runs on every push and pull request
uv run pytest -m slow         # slow tier: what CI runs nightly
```

Shards, parallel runs, the LLVM tools the tests need and how CI runs them:
[Contributing](docs/contributing.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).

---

<p align="center">
  <img src="./assets/logo.png" width="160" alt="DrDoom"> <br />
  <b>DrDoom</b>: The world's first formally verifying agentic reverse engineer.
</p>
