# Security

drdoom reads files you do not trust, and it compiles C that a language model wrote after reading those files. This page says what the tool defends against, what it checks, and what it leaves to you.

**Short version.** clang and lld run in an OS sandbox: they can see the toolchain and one work folder, with no network and a clean environment. If no sandbox works, drdoom refuses to compile. The binary parsers, Ghidra and the emulator run inside the drdoom process, without a sandbox. Run drdoom where you would open the same binary in a disassembler.

Sources: `src/drdoom/build.py`, `scribe.py`, `binfmt.py`, `outdir.py`, `mcp_server.py`, `decompile.py`, `setup.py`, `config.py`, `sandbox.py`; the notes `spike/SECURITY-REVIEW.md`, `spike/rd16/SANDBOX.md`, `spike/rd16/LINUX-RESULTS.md`, `spike/linux-e2e2/REPORT.md` and `spike/review/SANDBOX-REVIEW.md`. I read the code. I did not run attacks against it, and I did not run Ghidra.

## Threat model

Who is the attacker, and what do they control?

1. **The author of the binary.** Controls every byte: code, symbol names, strings, section headers. This is the main case. People will run drdoom on malware, firmware and CTF files.
2. **A model steered by the binary.** Names, strings and Ghidra's output go to the model that writes the C. A hostile binary can try to give it instructions. With the CLI, the model's only output is the C and some fields. With the plugin, it is your own agent, which usually also has shell, file and web tools.
3. **The C itself.** Treat model-written C as hostile input to clang and lld, and to the prover.
4. **The author of an archive.** A CTF zip or sample set can ship the binary and other files next to it, such as a planted `drdoom-out/` folder or symbolic links.
5. **The supply chain.** The plugin runs code from this repository. Python dependencies come from PyPI (pinned in `uv.lock`; the plugin runs `uv run --frozen`). Ghidra comes from a GitHub release.

What is at stake: code execution as you (mostly through your agent's other tools), secrets read and sent somewhere, files overwritten, wrong verdicts or misleading names, and denial of service (memory, disk, time, API cost).

## Where hostile input goes

```
binary -> LIEF (in process) -> Ghidra (JVM in process, native decompiler) -> pypcode -> Unicorn (emulates its code)
       -> text (names, strings, decompiled C, disassembly) -> the model
model's C -> clang + lld (on your machine) -> compiler output -> back to the model, into report.json
```

- **No code from the binary runs natively.** It is parsed and emulated. The recompiled code is also only parsed and emulated. The only subprocesses are clang, lld, `xcrun`, setup's version checks (`java -version`, `ant auth status`, `z3 --version`), and Ghidra's native decompiler. All are started with argument lists, never a shell. clang and lld run inside the compiler sandbox, each call in a new folder of its own and its own process group.
- **The parsers run inside the drdoom process.** A memory-safety bug in LIEF, pypcode, Unicorn or Z3 would run with your rights. drdoom does not isolate them.
- **The MCP server listens on stdio only.** It opens no network port.

## What drdoom checks

### Before the C is compiled (`scribe.check`, run by `pipeline.lint`)

The checks read the C the way clang's tokenizer does, in the dialect the build pins (`-std=gnu17`, C17 with GNU extensions): spliced lines are joined, comments, strings and character literals are found where clang finds them (so a `/*` inside a string hides nothing, and a word inside a string or comment is not code), raw strings count, trigraphs and C23 digit separators don't. Then:

- Preprocessor lines must be one of the allowed directives. An `#include` must name `stdint.h`, `stddef.h` or `stdbool.h` literally, with no macro, `#embed` or `#import`. The digraph `%:` counts as `#`.
- No `volatile` in any spelling (`__volatile__`, `__volatile`), no inline assembly (`asm`, `__asm`, `__asm__`), no `__builtin_...`, and no atomic builtins (`__sync_...`, `__atomic_...`, `__c11_atomic_...` and the like, which have no `__builtin_` prefix).
- No attributes in any spelling: `__attribute__`, `__attribute`, `__declspec`, or a C23 `[[...]]` (also written `<:<:`).
- No vector types: the attributes that make one (`vector_size`, `ext_vector_type`, ...) and the vector type names clang or the intrinsics headers know (`__m128i`, `int32x4_t`, SVE and RISC-V vector types, ...).
- **A layout check for each struct field the code uses.** Every field used as `.field` or `->field` of a struct defined in the C needs a `_Static_assert(offsetof(struct s, field) == ..., "...")`, so the layout the proof rests on is written down and checked by clang. Not needed for bit-fields or a union's own members. A struct with no tag and no typedef name whose fields the code uses is refused, since `offsetof` can't name it. The check is careful in one direction only: when it can't tell which struct a field belongs to, or the asserts are written through a macro, it asks for nothing, so a missing assert can go unseen, but a present one is never reported missing.
- A string or character literal with no closing quote on its line is refused, and so is a backslash followed by spaces or tabs at the end of a line (clang would join the lines anyway, and a check that disagreed with clang about where a line ends would search the wrong text).
- No pragmas: the words `pragma`, `_Pragma` and `__pragma` are refused anywhere in the text, comments included (some pragmas make clang or lld open files).
- The function must be defined, the callees used must be on the list for this function, and the globals must sit at listed addresses.
- The C may be at most 256 KiB (`MAX_C_SOURCE`, counted in characters).

Two patterns that took quadratic time on hostile input (128K blank lines took 69 s) were rewritten, and the tests time the checks on inputs near the 256 KiB limit. They are a text scan: a proof rule and a first filter, not the security boundary.

### While compiling (`build.py`)

- **Text pre-checks** (`_clean_source`): a lone carriage return, a NUL byte, a form feed, and a backslash followed by spaces or tabs at a line end are refused. So is token pasting, `##` (or its digraph `%:%:`), anywhere in the text, comments and strings included, because a `#define` can be spelled in ways a text scan misses (`%:define`, `#/**/define`). Each of these once hid an `#include` from the text scan, or built `__has_include` out of pieces.
- **The sandbox** (`sandbox.py`). macOS: `sandbox-exec` with a deny-by-default profile; reads outside the toolchain and the work folder fail as "no such file", so `__has_include` can't tell whether a file exists; no network; no creating links, FIFOs, sockets or devices. Linux: bubblewrap (new user, mount, pid, net, ipc and uts namespaces; only the toolchain and the work folder exist), or Landlock where user namespaces are not available (same file rules and no sockets, but file existence outside stays visible). The tools get only `PATH=/usr/bin:/bin` and `LANG=C`: no `HOME`, no API keys.
- **Headers.** clang searches only its own header folder (`-nostdinc -isystem <clang resource dir>/include`). drdoom preprocesses with `-MD` and refuses the C if the dependency list names any file other than the C and clang's own `<stdint.h>`, `<stddef.h>` and `<stdbool.h>` (with the `__stddef_*.h` pieces `<stddef.h>` is split into). The rest of clang's header folder is refused too: its intrinsics headers declare vector types and builtins the C may not use (`_check_preprocessed`, `_check_opened_files`). This catches any `#include` or `#embed`, however it was written.
- **After preprocessing**: `__asm__`, `__asm`, `asm`, `.incbin`, and `__has_include`, `__has_include_next` and `__has_embed` are refused. Inline assembly in the compiled IR is refused too (Apple arm64 path).
- **Fixed command line.** The model never sets a compiler flag, and the C dialect is pinned (`-std=gnu17`), so clang reads the C the way the checks above did. Paths are inside a temporary folder.
- **Pragmas.** Refused by name before clang runs, and lld gets `--no-dependent-libraries`, so `#pragma comment(lib, ...)` cannot make lld open a file even with the sandbox off.
- **What the tools leave behind is hostile too.** Each tool call writes into a new folder; drdoom takes back only the one file it expects, never following links, regular files only, size-capped.
- **Resource limits** on every clang and lld call: no stdin (`/dev/null`, so `#include "/dev/stdin"` cannot read the MCP pipe), 120 s wall clock and CPU, files up to 64 MiB, and on Linux 4 GiB of address space, a process group that is killed when the tool ends or times out, and a watchdog that kills the group past 4 GiB of memory (macOS ignores the usual memory limit). Preprocessing has 20 s. On Linux under bubblewrap, the second end-to-end run (`spike/linux-e2e2/REPORT.md`) had a runaway macro killed by the watchdog alone (set to 300 MiB) after 2 s, and at the default 4 GiB limits it failed after about 40 s, with no compiler process left running; the same under Landlock. I did not run this myself.
- **Compiler output is filtered** (`filter_log`) before it goes to the model or into `report.json`: diagnostics located in any file other than the candidate are dropped with their quoted lines, host directory prefixes are removed, control characters and hidden Unicode are escaped, and the log is capped at 4000 characters. `report.json` keeps only a few error lines.

### On the binary and its text

- **Size limits** (`binfmt.py`): a file over 512 MiB, a segment that declares more than 256 MiB beyond what is in the file, or segments totalling over 1 GiB are refused. Without this, a 1 KB file could ask for terabytes.
- **Time limits**: Ghidra gets one hour for analysis and one for decompiling. `DRDOOM_ANALYSIS_MAX_SECONDS` changes both.
- **Fenced text.** Names, strings, decompiled C and disassembly are placed between `BEGIN-BINARY-DATA-<random>` and `END-BINARY-DATA-<random>` markers, with a fresh random value each time, so the binary cannot fake the end of the block. When `drdoom_function` cuts a long function into parts, a part that ends inside a fenced block closes it, and the next part opens it again with the same markers, so the binary's text is never shown unfenced. Control characters and hidden or reordering Unicode characters are escaped. The agent is told that the text is data and never instructions (`scribe.render_request`, the MCP server's instructions, `skills/prove/SKILL.md`).
- **Argument limits** on tool calls (`mcp_server._check_sizes`): for example 256 characters for a name, 2000 for a prototype, 8000 for notes, 512 list entries.

### On output

- **Confined folder.** Output goes to `./drdoom-out/<binary name>/`, or `--out DIR` (CLI), or under `--out-root DIR` (plugin). The agent can only choose a folder name inside the root: no absolute path, no `..`, no hidden names. drdoom refuses to write through a symbolic link, writes each file to a temporary name and renames it, and replaces a link at the target instead of following it (`outdir.py`). The plugin checks the output folder for planted links before Ghidra runs, and creates it only after the binary has loaded and been analysed.
- **Signed `report.json` (plugin).** The server signs the report with HMAC-SHA256, with a random 32-byte key kept in `~/.drdoom/report.key` (mode 0600). On restart it picks up an earlier report only if the signature is valid, the binary's SHA-256 matches, and every field has the right shape. File names and prototypes are re-checked. Restored results are shown as "restored, not re-checked". A report that came with a download cannot mark functions as proven. The CLI's `report.json` is not signed, and is not read back.
- **Your own Ghidra settings are left alone.** drdoom starts Ghidra with its settings folder set to `~/.drdoom/ghidra-settings` (`config.ghidra_settings_root`, `decompile._launch`), so Ghidra's preferences, recent-project list, log and `java_home.save` go there, never to `~/Library/ghidra` or `~/.config/ghidra`.
- **Ghidra download** (`drdoom setup`): asks first, uses TLS, checks the SHA-256 in the release notes, refuses zip entries outside the target folder or that are symbolic links, and drops special permission bits. It never touches an existing Ghidra install.
- **Limits that protect you from cost**: `drdoom prove` refuses to start when more than 200 functions would be proved (`--max-functions`). Note that the check runs after Ghidra's analysis, not before.

## Sandbox

When no compiler sandbox works, drdoom stops instead of compiling. The CLI exits with the reason. The plugin still starts (so the agent can analyse), and every `drdoom_prove` returns a SETUP_ERROR whose message tells the agent: "Stop and tell the user: the compiler sandbox is unavailable (see README 'Sandbox')", plus the fix for the platform. On macOS, where `sandbox-exec` ships with the system, it says why it failed (clang not found, sandbox-exec unable to apply a sandbox, which happens when drdoom itself runs inside another sandbox, or clang failing under drdoom's profile), or that `/usr/bin/sandbox-exec` is missing. On Linux it tells bubblewrap that is missing apart from bubblewrap that is installed but blocked by AppArmor (Ubuntu 23.10+) or failing for another reason, and gives the fix for each ([install.md](install.md#linux-notes)). The narrow AppArmor fix is a profile for `/usr/bin/bwrap` with `userns,`; the sysctl that turns the restriction off is system-wide.

**Opt-out, for the user only.** On machines and binaries you trust you can compile without a sandbox: `drdoom --no-sandbox prove ...`, `drdoom mcp --no-sandbox`, or `DRDOOM_NO_SANDBOX=1` (for the plugin, set it in the environment you start `claude` from). Error messages never tell the agent about this switch; it is only in `--help`, the README and this page. With the sandbox off, every plugin result says `unsandboxed`, and `report.json` and each certificate record `compiler sandbox: none (opted out)`.

Limits: the sandbox still lets clang see system folders and the names of folders above the work folder (no user data). Apple marks `sandbox-exec` deprecated but still ships it. The Linux backends were run against attack tests on a Linux VM (`spike/rd16/LINUX-RESULTS.md`), and in two end-to-end runs, both merged into `main` (`rd/linux-e2e`, and `rd/linux-e2e2` with `spike/linux-e2e2/REPORT.md`). In the second, on Ubuntu 24.04 x86-64 without AppArmor, every compile and link of submitted C ran under `bwrap`; a probe that includes a file outside the work folder got "file not found" under bubblewrap and "Permission denied" under Landlock; and `tests/test_sandbox.py` and `tests/test_build.py` passed with bubblewrap removed (101 passed, 50 skipped). The AppArmor restriction of Ubuntu 23.10+ could only be simulated there, so it is still untried on a real system.

## What is not protected

- **A compiler bug.** If hostile C takes over clang or lld through a bug in them, it is confined to the sandbox. With `--no-sandbox` it runs with your rights, your files and your network.
- **Your API key (CLI only).** On macOS a process can read the environment other processes of the same user started with. Log in with `ant auth login` instead of exporting `ANTHROPIC_API_KEY` in the shell that runs `drdoom prove`. The plugin needs no key.
- **The agent's other tools.** With the plugin, a hostile binary can try to steer your agent, which may have a shell and file access. The fences and warnings reduce the risk. They do not remove it. Keep Claude Code's permission prompts on for tools other than drdoom's.
- **Parsers in process.** LIEF, Ghidra, pypcode, Unicorn and Z3 handle hostile data in your process with your rights.
- **A hostile model against the prover.** A steered model can write C that exploits a gap in the prover to get a `PROVEN` that is wrong. The [trusted base](trusted-base.md) and `spike/review/PROVER-REVIEW.md` describe such gaps. A `PROVEN` from a run on a hostile binary is evidence, not a guarantee.
- **Names, comments and notes.** They are the model's text, shown next to the verdict. They are not checked. A proven function can have a misleading name, and a hostile binary can influence the name.
- **Secrets in output.** `report.json` is meant to be shareable. drdoom filters compiler output and caps its length, but it does not scan for secrets.
- **Supply chain.** The plugin runs code from this repository. `drdoom setup` downloads the *latest* Ghidra release, not a pinned one. Python dependencies are pinned by `uv.lock`.
- **Local races.** A process that can race drdoom to swap a folder for a link at the same moment is outside the threat model (`outdir.py`, module docstring). Files planted before the run are in the model.
- **Windows.** Not supported (see [install.md](install.md)).

## What to do

- Run on a throwaway VM or container with no secrets, or an account that has none, for anything you would not open in Ghidra on your main machine.
- Keep Claude Code's permission prompts on.
- Do not edit the files in `drdoom-out/` and then rely on their certificates. The proof covers the C exactly as it was submitted.
