# Install

There are two ways to run drdoom:

- **Claude Code plugin** (or any MCP client). Your own agent writes the C. No API key needed.
- **Standalone CLI** (`drdoom prove`). drdoom calls the Claude API itself. Needs a key.

Both need the same toolchain: Python 3.12, uv, clang, lld, a JDK 21, Ghidra, and a compiler sandbox (built into macOS; bubblewrap or Landlock on Linux).

## What I ran and what I could not

I tested the commands on Linux (Ubuntu, x86-64, clang 18.1.3, Java 21, no Ghidra, no Claude credentials, restricted network). Each command below is marked.

| Command | Status |
|---|---|
| `uv sync --frozen`, `uv sync --frozen --extra ghidra` | Ran. Worked. uv picked Python 3.12.3, although `python3` here is 3.13. |
| `uv run z3 examples/clamp/clamp.smt2` and the same with the installed `z3` | Ran. `unsat`. The counterexample example printed `sat`. I did **not** run the `uvx --from z3-solver ...` form, which needs a download. |
| `uv run drdoom --help`, `version`, `-V`, `prove --help`, `mcp --help` | Ran. Output matches this page. |
| `uv run drdoom setup` (also with `--quiet` and `--json`) | Ran. Works. Exits 1 because Ghidra, pyghidra and credentials were missing. The Ghidra download lookup failed with HTTP 403 from this machine's network proxy, so **I could not test the download itself**. |
| `drdoom mcp` over stdio (initialize, `tools/list`, one `drdoom_open` call on a missing file) | Ran. Lists the five tools. Returns a clean error for a missing file. |
| `claude plugin validate .` | Ran. Reports the MCP server `drdoom` and the skill `drdoom:prove`. |
| `claude plugin marketplace add ...`, `claude plugin install ...` | **Not run.** They change the Claude Code configuration. |
| `claude mcp add ...`, `codex mcp add ...` | **Not run.** |
| Anything that needs Ghidra (`drdoom_open` on a real binary, `drdoom prove`) | **Not run.** No Ghidra here. |
| Anything that calls the Claude API | **Not run.** |
| macOS, arm64 Mach-O builds | **Not run.** Linux only. |
| The test suite (`uv run pytest`) | **Not re-run for this update.** Reported by the maintainer's drift list for main at `c46cc83` (macOS arm64): 888 passed, 22 skipped, 2 expected failures, about 20 minutes. My earlier Linux run (before the header and sandbox changes) had 64 failures, 43 of them from the `<stdint.h>` problem that is now fixed (see [Linux notes](#linux-notes)). `spike/rd16/LINUX-RESULTS.md` records Linux runs with clang 18 and 19 under bubblewrap, Landlock and no sandbox; the Linux end-to-end branch `rd/linux-e2e` is not merged yet. |

## Supported systems

- **macOS** and **Linux**. These are the only operating systems in `pyproject.toml`'s classifiers.
- **Windows** is not supported. The build step uses POSIX process limits (`resource`, `preexec_fn` in `src/drdoom/build.py`). I did not try it.
- On macOS, drdoom looks for Homebrew's LLVM at `/opt/homebrew/opt/llvm/bin` and `/opt/homebrew/opt/lld/bin/ld.lld` first, then falls back to `PATH` (`src/drdoom/build.py`, `tool()`). `drdoom setup` also needs the macOS SDK (`xcrun --show-sdk-path`).
- Python must be 3.12. `pyproject.toml` says `>=3.12,<3.13`. uv installs it for you.
- Binaries: x86-64 and arm64, ELF and Mach-O. See [limits.md](limits.md).

## Claude Code plugin

```sh
claude plugin marketplace add NewYorkImperialist/drdoom
claude plugin install drdoom@drdoom
```

These are the README's commands. The names match `.claude-plugin/marketplace.json` (marketplace `drdoom`, plugin `drdoom`). I did not run them.

What the plugin does (`.claude-plugin/plugin.json`): it starts an MCP server with

```
uv run --frozen --quiet --project ${CLAUDE_PLUGIN_ROOT} --extra ghidra drdoom mcp
```

and puts the Python environment in `${CLAUDE_PLUGIN_DATA}/venv`. The first start installs the packages (1-2 minutes). Claude Code's default start-up limit is shorter, so start it once with `MCP_TIMEOUT=180000 claude`. If it still says the server timed out, restart it once; later starts are fast. uv must be installed first; without it the server cannot start and Claude Code shows no DrDoom message.

The plugin gives you five tools: `drdoom_open`, `drdoom_function`, `drdoom_rules`, `drdoom_prove`, `drdoom_status`. It also gives you one skill, `/drdoom:prove <binary> [function ...]`.

Results are kept short for the model: `drdoom_open` and `drdoom_status` list 50 functions per page by default (`offset`, `limit` up to 1000, and `next_offset` for the next page; `counts` always covers every function), and file paths in results (`c_file`, `certificate`) are relative to the output folder, which `drdoom_open` gives once as `out_dir`. Long proofs send progress notes ("compiling", "proving", "random testing", and a heartbeat while Ghidra runs). Scratch build folders are kept for the session up to 1 GB (`DRDOOM_MCP_SCRATCH_MB` changes it); past that the oldest attempts that were not accepted are deleted, with a note. If the compiler sandbox is turned off, every result says `unsandboxed`.

**The plugin does not install Ghidra, Java, clang, lld or bubblewrap.** If one is missing, the tool answers with a SETUP ERROR (or `SETUP_ERROR` in `drdoom_prove`) that names the command to paste into a terminal, which runs `drdoom setup` in the plugin's own environment. A SETUP_ERROR is never counted as an attempt, and the agent is told to stop and tell you. See [`drdoom setup`](#drdoom-setup) below. The server cannot download Ghidra for you; run `drdoom setup` in a terminal.

### Other MCP clients

`drdoom mcp` is a plain stdio MCP server. From a checkout:

```sh
claude mcp add drdoom -- uv run --project /path/to/drdoom --extra ghidra drdoom mcp
codex mcp add drdoom -- uv run --project /path/to/drdoom --extra ghidra drdoom mcp
```

(README commands; not run.) Useful options:

- `--ghidra DIR`: use this Ghidra install.
- `--out-root DIR`: where outputs go. The default is `./drdoom-out` under the server's working directory. Tool calls can only choose a folder inside this root.
- `--no-sandbox`: compile without the OS sandbox. Only for binaries you trust; see [security.md](security.md#sandbox).

The server prints logs to stderr and nothing but protocol to stdout.

## Standalone CLI

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uv sync --extra ghidra
uv run drdoom setup
uv run drdoom prove /path/to/binary
```

`prove` needs Claude credentials: either `ANTHROPIC_API_KEY` in the environment, or a login with the `ant` CLI (`ant auth login`). `drdoom setup` also accepts `ANTHROPIC_AUTH_TOKEN`; I did not check that `prove` does. I did not run `prove`.

```
drdoom [--quiet | --json] [--no-sandbox] prove BINARY [-f NAME]... [--out DIR] [--model MODEL]
                                                      [--loop-bound K] [--max-functions N]
```

- `--quiet`, `--json` and `--no-sandbox` go **before** the subcommand. `--quiet` and `--json` cannot be combined.
- Without a working compiler sandbox, `drdoom prove` stops before it starts and says why. `--no-sandbox` (or `DRDOOM_NO_SANDBOX=1`) compiles without one; see [security.md](security.md#sandbox).
- `-f NAME`: only this function. Repeatable. Accepts Ghidra's name, a symbol, or a hex address. Default: every function that is not a thunk or import stub.
- `--out DIR`: default `drdoom-out/<binary name>`.
- `--loop-bound K`: default 8. `0` means "no loop proofs": functions with loops are only tested.
- `--max-functions N`: default 200. `0` means no limit. Each function can cost up to 4 API calls (one first try and three repairs).
- `--model`: default `claude-opus-5-5`, from the config file.

`drdoom conquer BINARY` exists but prints "not wired yet" and does nothing else.

## `drdoom setup`

`drdoom setup` checks the toolchain and prints, for each missing item, the command that fixes it. Real output from my Linux run (shortened):

```
  ✓ Python >= 3.12
  ✓ clang
  ✓ ld.lld
  ✓ python module z3 / pypcode / unicorn / lief
  ✗ python module pyghidra  not installed
  ✓ JDK 21+
  ✗ Ghidra                  not found
  ✗ Claude credentials      no ANTHROPIC_API_KEY and no ant CLI  (optional: only drdoom prove needs them)
  ✓ Compiler sandbox        sandbox-exec
  ✓ z3 command

Missing 2 things. To fix:
  python module pyghidra  uv sync --extra ghidra
  Ghidra                  drdoom setup --yes   # downloads the latest Ghidra release
                          drdoom setup --ghidra /path/to/ghidra   # or use one you already have
  Claude credentials      curl -fsSL https://platform.claude.com/install/ant.sh | sh
                          ant auth login   # or set ANTHROPIC_API_KEY
```

The checks (`src/drdoom/setup.py`):

| Check | Needed for | Fix it suggests |
|---|---|---|
| Python >= 3.12 | everything | `uv python install 3.12 && uv sync` |
| clang | recompiling the C | `brew install llvm`, `sudo apt-get install -y clang`, or `sudo dnf install -y clang` |
| ld.lld | linking at the original's addresses | `brew install lld`, `sudo apt-get install -y lld`, or `sudo dnf install -y lld` |
| macOS SDK (macOS only) | Mach-O builds | `xcode-select --install` |
| Python modules z3, pypcode, unicorn, lief | the prover | `uv sync` |
| Python module pyghidra | Ghidra's decompiler | `uv sync --extra ghidra` |
| JDK 21+ | Ghidra | `brew install --cask temurin@21`, `sudo apt-get install -y openjdk-21-jdk`, or `sudo dnf install -y java-21-openjdk-devel` |
| Ghidra | decompiling | `drdoom setup --yes` or `drdoom setup --ghidra DIR` |
| Claude credentials | optional: only `drdoom prove` | `ant auth login` or set `ANTHROPIC_API_KEY` |
| Compiler sandbox | compiling any C | macOS: `/usr/bin/sandbox-exec` (built in). Linux: `sudo apt-get install -y bubblewrap` or `sudo dnf install -y bubblewrap`; on Ubuntu 23.10+ also see [security.md](security.md#sandbox) |
| z3 command | optional: re-checking certificates by hand | `brew install z3`, `sudo apt-get install -y z3`, or `uv run z3 FILE` |

Notes:

- Exit code is 0 only if nothing required is missing. Credentials and the `z3` command are optional and don't change the exit code.
- Java is found through `JAVA_HOME`, then (macOS) `/usr/libexec/java_home`, then `PATH`.
- Ghidra is found in this order: `--ghidra DIR`, `$GHIDRA_INSTALL_DIR`, `ghidra_dir` in the config file, then the newest folder under `~/.drdoom/ghidra/`. An explicit `--ghidra` path is never silently replaced.
- `drdoom setup --ghidra DIR` and a Ghidra found through `GHIDRA_INSTALL_DIR` are saved to the config file, because a plugin's MCP server is started by Claude Code and may not see your shell's environment.
- The download (`setup --yes`, or answer `y` at the prompt): it asks GitHub for the latest release, downloads the `ghidra_*_PUBLIC_*.zip`, checks its SHA-256 against the hash in the release notes, refuses to install if the release lists none or it does not match, and unzips into `~/.drdoom/ghidra/`. It refuses zip entries that leave the target folder and zip symlinks. With `--json` it will not download unless you also pass `--yes`. **Not run here (HTTP 403).** It takes "the latest release", so it can pick a Ghidra newer than the one drdoom was tested with.
- The config file is `~/.drdoom/config.toml`. Set `DRDOOM_HOME` to move the whole `~/.drdoom` folder. Keys: `ghidra_dir`, `model`, `effort` (default `high`). The same folder holds a signing key, `report.key` (see [security.md](security.md)).
- Ghidra refuses project paths with a dot-folder in them, so its analysis cache goes to `~/.drdoom/ghidra-projects` only when that path has none. Otherwise drdoom uses the platform cache folder. Set `DRDOOM_GHIDRA_PROJECTS` to choose (`src/drdoom/config.py`).

## Linux notes

- **Headers.** Recovered C is compiled with `-nostdinc -isystem $(clang -print-resource-dir)/include`, so `<stdint.h>`, `<stddef.h>` and `<stdbool.h>` come from clang's own folder and nothing from `/usr/include` is read (`src/drdoom/build.py`). (Before December 23, Ubuntu's clang 18 pulled in `/usr/include/stdint.h` and every C file that included `<stdint.h>` was refused.)
- **Sandbox.** Install bubblewrap. Ubuntu 23.10 and later block the user namespaces it needs through AppArmor: either `sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0`, or give `/usr/bin/bwrap` an AppArmor profile with `userns,`. Without bubblewrap, DrDoom uses Landlock (kernel 5.13+), which hides file contents but not whether a file exists. `DRDOOM_SANDBOX=bwrap` or `DRDOOM_SANDBOX=landlock` makes it try only one.
- **clang version.** The Linux notes in `spike/rd16/LINUX-RESULTS.md` were made with clang 18 and 19. A few arm64 type facts need a newer LLVM (see [limits.md](limits.md)); I did not check which minimum version that is.

## Check your install

1. `uv run drdoom setup` shows no required item missing.
2. `uv run z3 examples/clamp/clamp.smt2` prints `unsat`. (Without a checkout of the dependencies, `uvx --from z3-solver z3 FILE` is the README's form.)
3. `uv run pytest` passes. (Slow: 10-20 minutes on a laptop.)
