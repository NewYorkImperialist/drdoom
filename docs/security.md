# Security

drdoom reads files you do not trust, and it compiles C that a language model wrote after reading those files. This page says what the tool defends against, what it checks, and what it leaves to you.

**Short version.** drdoom has checks, not a sandbox. clang and lld run as you. Run drdoom on a machine and account where you would open the same binary in a disassembler.

Sources: `src/drdoom/build.py`, `scribe.py`, `binfmt.py`, `outdir.py`, `mcp_server.py`, `decompile.py`, `setup.py`, `config.py`; the notes `spike/SECURITY-REVIEW.md` and `spike/rd16/SANDBOX.md`. I read the code. I did not run attacks against it, and I did not run Ghidra.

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

- **No code from the binary runs natively.** It is parsed and emulated. The recompiled code is also only parsed and emulated. The only subprocesses are clang, lld, `xcrun`, setup's version checks (`java -version`, `ant auth status`, `z3 --version`), and Ghidra's native decompiler. All are started with argument lists, never a shell.
- **The parsers run inside the drdoom process.** A memory-safety bug in LIEF, pypcode, Unicorn or Z3 would run with your rights. drdoom does not isolate them.
- **The MCP server listens on stdio only.** It opens no network port.

## What drdoom checks

### Before the C is compiled (`scribe.check`, run by `pipeline.lint`)

- Preprocessor lines (after joining continued lines and removing comments) must be one of the allowed directives. An `#include` must name `stdint.h`, `stddef.h` or `stdbool.h` literally, with no macro, `#embed` or `#import`.
- No `volatile`, no `asm` or `__asm__`, no `__builtin_...`. These are checked on the text with comments removed.
- The function must be defined, the callees used must be on the list for this function, and the globals must sit at listed addresses.
- The C may be at most 256 KiB (`MAX_C_SOURCE`, counted in characters).

These checks are a text scan. They are a proof rule and a first filter, not the security boundary.

### While compiling (`build.py`)

- **Text pre-checks** (`_clean_source`): a lone carriage return, a NUL byte, a form feed, or `##` token pasting in a `#define` is refused. Each of these once hid an `#include` from the text scan, or built `__has_include` out of pieces.
- **Ask clang what it opened** (`_check_preprocessed`, `_check_opened_files`). drdoom preprocesses the C with `-MD` and reads the dependency list. Every file the preprocessor opened must be the candidate file itself, or inside clang's own resource folder (`clang -print-resource-dir`). This catches any `#include` or `#embed`, however it was written. **On some systems it also refuses valid C** (see [install.md](install.md#known-problem-on-ubuntu-clang-18)).
- **After preprocessing**: `__asm__`, `__asm`, `asm`, `.incbin`, and `__has_include`, `__has_include_next` and `__has_embed` are refused. Inline assembly in the compiled IR is refused too (Apple arm64 path).
- **Fixed command line.** The model never sets a compiler flag. Paths are inside a temporary folder.
- **Resource limits** on every clang and lld call: no stdin (`/dev/null`, so `#include "/dev/stdin"` cannot read the MCP pipe), 120 s wall clock and CPU, files up to 64 MiB, and on Linux 4 GiB of address space. Preprocessing has 20 s. On macOS the address-space limit is not enforced.
- **Compiler output is filtered** (`filter_log`) before it goes to the model or into `report.json`: diagnostics located in any file other than the candidate are dropped with their quoted lines, host directory prefixes are removed, control characters and hidden Unicode are escaped, and the log is capped at 4000 characters. `report.json` keeps only a few error lines.

### On the binary and its text

- **Size limits** (`binfmt.py`): a file over 512 MiB, a segment that declares more than 256 MiB beyond what is in the file, or segments totalling over 1 GiB are refused. Without this, a 1 KB file could ask for terabytes.
- **Time limits**: Ghidra gets one hour for analysis and one for decompiling. `DRDOOM_ANALYSIS_MAX_SECONDS` changes both.
- **Fenced text.** Names, strings, decompiled C and disassembly are placed between `BEGIN-BINARY-DATA-<random>` and `END-BINARY-DATA-<random>` markers, with a fresh random value each time, so the binary cannot fake the end of the block. Control characters and hidden or reordering Unicode characters are escaped. The agent is told that the text is data and never instructions (`scribe.render_request`, the MCP server's instructions, `skills/prove/SKILL.md`).
- **Argument limits** on tool calls (`mcp_server._check_sizes`): for example 256 characters for a name, 2000 for a prototype, 8000 for notes, 512 list entries.

### On output

- **Confined folder.** Output goes to `./drdoom-out/<binary name>/`, or `--out DIR` (CLI), or under `--out-root DIR` (plugin). The agent can only choose a folder name inside the root: no absolute path, no `..`, no hidden names. drdoom refuses to write through a symbolic link, writes each file to a temporary name and renames it, and replaces a link at the target instead of following it (`outdir.py`).
- **Signed `report.json` (plugin).** The server signs the report with HMAC-SHA256, with a random 32-byte key kept in `~/.drdoom/report.key` (mode 0600). On restart it picks up an earlier report only if the signature is valid, the binary's SHA-256 matches, and every field has the right shape. File names and prototypes are re-checked. Restored results are shown as "restored, not re-checked". A report that came with a download cannot mark functions as proven. The CLI's `report.json` is not signed, and is not read back.
- **Ghidra download** (`drdoom setup`): asks first, uses TLS, checks the SHA-256 in the release notes, refuses zip entries outside the target folder or that are symbolic links, and drops special permission bits. It never touches an existing Ghidra install.
- **Limits that protect you from cost**: `drdoom prove` refuses to start when more than 200 functions would be proved (`--max-functions`). Note that the check runs after Ghidra's analysis, not before.

## Sandbox status

**There is no sandbox in the code.** `grep -i sandbox src/` finds nothing.

`spike/rd16/SANDBOX.md` is a study, not a feature. It found three ways to make clang read an outside file that passed the old text check (a lone carriage return, a `/*` inside a string literal, and a `__has_include` built by token pasting). It recommended running clang and lld in a sandbox with no files except the compiler and one work folder, and no network: bubblewrap on Linux, with Landlock as a fallback. The author's measured cost was a few milliseconds per compile. It also wrote a macOS `sandbox-exec` profile, which is untested. Nothing from this was merged as a sandbox. What did land, after the study, are the three text fixes above and the "ask clang what it opened" check. The study's own advice is to stop treating the text check as the boundary.

## What is not protected

- **clang and lld run as you.** If a hostile C file finds a way past the checks, or hits a bug in clang, it runs with your rights, your files and your network. The resource limits stop memory and CPU bombs. They do not stop file access.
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
