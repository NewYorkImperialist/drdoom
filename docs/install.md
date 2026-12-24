# Install

There are three ways to run drdoom. They are the README's three quick starts:

| Way | Who writes the C | Needs a Claude API key |
|---|---|---|
| **Claude Code plugin** | your own Claude Code session, on your plan | no |
| **MCP server from a checkout** (Codex, Cursor or any other MCP client) | your own agent | no |
| **Standalone CLI** (`drdoom prove`, still under construction) | drdoom calls the Claude API | yes |

All three need the same toolchain on your machine: uv (which brings Python 3.12; an arm64 one on an Apple Silicon Mac), clang and lld, a JDK (21 or newer, as your Ghidra asks: Ghidra 12.2 needs 25), Ghidra, a compiler sandbox (built into macOS; bubblewrap or Landlock on Linux), and about 2 GB of free disk space for Ghidra. `drdoom setup` checks all of it and prints the command that fixes each missing piece ([`drdoom setup`](#drdoom-setup) lists every row).

## What you need

- **[uv](https://docs.astral.sh/uv/getting-started/installation/).** On Linux and macOS: `curl -LsSf https://astral.sh/uv/install.sh | sh`, then restart your shell. uv fetches Python 3.12 itself if your system Python is a different version. On an Apple Silicon Mac the Python must be an arm64 build: an x86_64 one runs under Rosetta and the MCP server crashes on start (see [Python 3.12](#python-312)).
- **clang and lld.** macOS: `brew install llvm lld`. Debian/Ubuntu: `sudo apt-get install -y clang lld`. Fedora: `sudo dnf install -y clang lld`.
- **A compiler sandbox.** macOS has one built in (`/usr/bin/sandbox-exec`). Linux: bubblewrap. Debian/Ubuntu `sudo apt-get install -y bubblewrap`, Fedora `sudo dnf install -y bubblewrap`, Arch `sudo pacman -S --needed bubblewrap`, openSUSE `sudo zypper install -y bubblewrap`, Alpine `sudo apk add bubblewrap`. Without it drdoom falls back to Landlock (kernel 5.13 or later), which is weaker (see [Linux notes](#linux-notes)).
- **A JDK**, for Ghidra: version 21 or newer, and as new as your Ghidra asks for. Ghidra 12.2, the newest release on 2026-12-23 and so the one `drdoom setup --yes` downloaded then, needs **JDK 25**. `drdoom setup` reads the version from the Ghidra it finds and prints the matching command. For JDK 21: macOS `brew install --cask temurin@21`, Debian/Ubuntu `sudo apt-get install -y openjdk-21-jdk`, Fedora `sudo dnf install -y java-21-openjdk-devel`. For 25, setup prints the same commands with 25.
- **Ghidra.** `drdoom setup` offers to download it for you.
- **Claude API credentials**, only for the standalone CLI: a login with the `ant` CLI, or `ANTHROPIC_API_KEY`.

## Quick start 1: the Claude Code plugin

```sh
claude plugin marketplace add NewYorkImperialist/drdoom
claude plugin install drdoom@drdoom
```

Then ask Claude to decompile a binary, or run `/drdoom:prove <binary>`.

What happens on the first run:

1. **The first start installs drdoom's Python packages** (1 to 2 minutes). Claude Code's default start-up limit is shorter, so start it once with `MCP_TIMEOUT=180000 claude`. If it still says the server timed out, restart it once; later starts are fast. uv must be installed first; without it the server cannot start at all, and Claude Code shows no drdoom message.
2. **If Ghidra or Java is missing**, the first `drdoom_open` stops with a `SETUP ERROR` that gives the exact `drdoom setup` command to paste into a terminal. That command runs in the plugin's own environment, so it looks like `UV_PROJECT_ENVIRONMENT=... uv run --frozen --project <plugin folder> --extra ghidra drdoom setup`. It checks the toolchain and the compiler sandbox, and offers to download Ghidra. Then call `drdoom_open` again; Claude Code does not need a restart.
3. **The plugin does not install Ghidra, Java, clang, lld or bubblewrap itself.** If clang or the compiler sandbox is missing, `drdoom_prove` answers `SETUP_ERROR` with the fix for your system. A SETUP_ERROR is never counted as an attempt, and the agent is told to stop and tell you.

What the plugin is (`.claude-plugin/plugin.json`): it starts an MCP server with

```
uv run --frozen --project ${CLAUDE_PLUGIN_ROOT} --extra ghidra drdoom mcp
```

and puts the Python environment in `${CLAUDE_PLUGIN_DATA}/venv` (`UV_PROJECT_ENVIRONMENT`). It gives your agent five tools, `drdoom_open`, `drdoom_function`, `drdoom_rules`, `drdoom_prove` and `drdoom_status`, and one skill, `/drdoom:prove <binary> [function ...]`.

Results go to `./drdoom-out/<binary name>/`: `<name>.c` per accepted function, the `.smt2` certificates, `report.json`, `SUMMARY.md`, and `attempts/` for C that was not accepted. The folder is made only once the binary has loaded and Ghidra has analysed it, so a wrong path leaves nothing behind. Results are kept short for the agent: `drdoom_open` and `drdoom_status` list 50 functions per page (`offset`, `limit` up to 1000, and `next_offset` for the next page; `counts` always covers every function), and file paths in results are relative to the output folder, which `drdoom_open` gives once as `out_dir`. Long proofs send progress notes ("compiling", "proving", "random testing", and a heartbeat while Ghidra runs). Scratch build folders are kept for the session up to 1 GB (`DRDOOM_MCP_SCRATCH_MB` changes it); past that, the oldest attempts that were not accepted are deleted, with a note. If the compiler sandbox is turned off, every result says `unsandboxed`.

`drdoom_function` cuts a very long function into parts of about 40,000 characters (`part=2` and so on; the first part says how many there are), so a result stays readable for the agent; the markers around the binary's text are closed at each cut and reopened in the next part. `drdoom_open` and `drdoom_status` also say whether the listed functions cover the code sections: bytes between functions are reported as padding (nop, int3, zero fill, lld's trap fill) or as unlisted code (`coverage`, and up to 200 rows in `gaps`). The skill tells the agent to say so when unlisted code is not covered by the results.

`drdoom_open` gives clear errors for a bad path: a folder ("is a folder, not a binary file"), or a missing file (with a hint, for a relative path, that it is taken from the server's working folder).

## Quick start 2: the MCP server from a checkout

For Codex, Cursor or any other MCP client. No API key and no `ant` needed.

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uv sync --extra ghidra         # keep --extra ghidra: a plain uv sync removes pyghidra
uv run drdoom setup            # checks Python, clang, Ghidra + the JDK it needs, the compiler sandbox, z3,
                               # free disk space and that the MCP server's packages import,
                               # prints the command that fixes each missing one, then
                               # offers to download Ghidra if it's missing
```

Then add the server to your client:

```sh
claude mcp add drdoom -- uv run --project /path/to/drdoom --extra ghidra drdoom mcp
codex mcp add drdoom -- uv run --project /path/to/drdoom --extra ghidra drdoom mcp
```

Run the `uv run` commands in the checkout folder, or add `--project /path/to/drdoom` after `uv run`. Keep `--extra ghidra` in every `uv sync` and `uv run`: uv installs exactly what you ask for, so leaving it out uninstalls pyghidra.

Useful options of `drdoom mcp`:

- `--ghidra DIR`: use this Ghidra install.
- `--out-root DIR`: where outputs go. The default is `./drdoom-out` under the server's working folder. Tool calls can only choose a folder inside this root.
- `--no-sandbox`: compile without the OS sandbox. Only for binaries you trust; see [security.md](security.md#sandbox).

The server prints logs to stderr and nothing but protocol to stdout. It listens on stdio only.

## Quick start 3: the standalone CLI

This one is still under construction. It calls the Claude API itself, so after the checkout steps above it also needs credentials:

```sh
ant auth login   # or set ANTHROPIC_API_KEY
uv run drdoom prove /path/to/binary
```

The `ant` CLI's quick start is at <https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart>. `drdoom setup` also accepts `ANTHROPIC_AUTH_TOKEN`; I did not check that `prove` does. I did not run `prove`.

```
drdoom [--quiet | --json] [--no-sandbox] prove BINARY [-f NAME]... [--out DIR] [--model MODEL]
                                                      [--loop-bound K] [--max-functions N]
```

- `--quiet`, `--json` and `--no-sandbox` go **before** the subcommand. `--quiet` and `--json` cannot be combined.
- Without a working compiler sandbox, `drdoom prove` stops before it starts and says why. `--no-sandbox` (or `DRDOOM_NO_SANDBOX=1`) compiles without one; see [security.md](security.md#sandbox).
- `-f NAME`: only this function. Repeatable. Accepts Ghidra's name, a symbol, or a hex address. Default: every function that is not a thunk or import stub.
- `--out DIR`: default `drdoom-out/<binary name>`.
- `--loop-bound K`: default 8. `0` means "no loop proofs": functions with loops are only tested.
- `--max-functions N`: default 200. `0` means no limit. Each function can cost up to 4 API calls (one first try and three repairs). The check runs after Ghidra's analysis, before any API call.
- `--model`: default `claude-opus-5-5`, from the config file.

`drdoom conquer BINARY` exists but is hidden from `--help`: it prints "not wired yet" and does nothing else.

## `drdoom setup`

`drdoom setup` checks the toolchain. It prints, in this order:

1. the config file it reads (`Config: ~/.drdoom/config.toml`);
2. one row per check: `✓` passed, `✗` failed, `-` optional and failed;
3. a note if it saved a Ghidra path to the config file, and what is wrong with any Ghidra path you gave that isn't Ghidra;
4. if no Ghidra was found, the question whether to download it (after the rows, so you first see what else is missing). It does not ask when you pointed `--ghidra` or `GHIDRA_INSTALL_DIR` at a wrong folder: then the fix list says what to do. After a download it prints the Ghidra row again, and the JDK row again when the new Ghidra needs a newer JDK;
5. "All checks passed.", or "Missing N things. To fix:" with the command for each failed required check, then "Optional:" with the commands for the failed optional ones;
6. "Then run ... again", with the same command you used, when something required is missing.

The exit code is 0 only if no required check failed. The optional rows (Claude credentials, the `z3` command, and the bubblewrap suggestion on Linux) don't change it. `--json` prints the same results as one JSON object, and does not download Ghidra unless you also pass `--yes`.

The commands it prints are meant to be pasted as they are. From a checkout they include `--project <checkout>` and `--extra ghidra`. In the plugin they run in the plugin's own environment (`UV_PROJECT_ENVIRONMENT=... uv run --frozen --project <plugin folder> --extra ghidra drdoom ...`). Outside a checkout, they start with plain `drdoom` when the `drdoom` on `PATH` is this one, else with `<this python> -m drdoom`.

Install commands are picked for your system: Homebrew on macOS; on Linux the first of apt, dnf, pacman, zypper and apk that is present. Below, the Linux commands are given for apt; setup prints the one for your package manager. On a Linux with none of them, the bubblewrap fix is one line per distribution, and the others point at the project's download page (releases.llvm.org, adoptium.net).

### Real output

From a Mac (arm64) checkout on 2026-12-24 (main at `28ea912` plus the setup checks from `a408487`), set up as the README says (`uv venv --python <python.org 3.12>`, `uv sync --extra ghidra`), without Ghidra or credentials. The banner is left out, the checkout is shortened to `/path/to/drdoom` and the home folder to `~`:

```
Config: ~/.drdoom/config.toml
  ✓ Python 3.12             3.12.2
  ✓ clang                   /opt/homebrew/opt/llvm/bin/clang (Homebrew clang version 23.1.1)
  ✓ ld.lld                  /opt/homebrew/opt/lld/bin/ld.lld
  ✓ macOS SDK               /Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk
  ✓ python module z3        5.5.0
  ✓ python module pypcode   4.1.0
  ✓ python module unicorn   2.1.4
  ✓ python module lief      1.0.0-d05b3499b
  ✓ python module pyghidra  installed
  ✓ MCP server imports      import drdoom.mcp_server works
  ✓ JDK 21+                 Java 21 (~/Library/Java/JavaVirtualMachines/openjdk-21/Contents/Home/bin/java, via java_home)
  ✗ Ghidra                  not found
  ✓ Compiler sandbox        sandbox-exec: clang and lld run inside it, so C written for a hostile binary can't read or change your files (README: Sandbox)
  ✓ Disk space              22.6 GB free in ~/Library/Caches/drdoom/ghidra-projects
  - Claude credentials      no ANTHROPIC_API_KEY and no ant CLI  (only needed for drdoom prove; the plugin and drdoom mcp don't use them)
  ✓ z3 command              /path/to/drdoom/.venv/bin/z3 (5.5.0)
error: could not look up the latest Ghidra release: <urlopen error [SSL: CERTIFICATE_VERIFY_FAILED] certificate verify failed: unable to get local issuer certificate (_ssl.c:1000)>

Missing 1 thing. To fix:
  Ghidra  uv run --project /path/to/drdoom --extra ghidra drdoom setup --yes   # downloads the latest Ghidra release
          uv run --project /path/to/drdoom --extra ghidra drdoom setup --ghidra /path/to/ghidra   # or use one you already have
          # no network access to github.com? download the ghidra_*_PUBLIC_*.zip from
          # https://github.com/NationalSecurityAgency/ghidra/releases, unzip it, and use --ghidra
Optional:
  Claude credentials  curl -fsSL https://platform.claude.com/install/ant.sh | sh
                      ant auth login   # or set ANTHROPIC_API_KEY
Then run uv run --project /path/to/drdoom --extra ghidra drdoom setup again.
```

The `error:` line is the python.org Python not trusting GitHub's certificate (see [Ghidra](#ghidra) below). With uv's own Python on the same Mac the lookup worked and setup asked instead:

```
No Ghidra found. Download ghidra_12.2_PUBLIC_20261016.zip (570 MB) from the official NationalSecurityAgency/ghidra release into ~/.drdoom/ghidra? [y/N]:
```

The JDK row says `JDK 21+` because no Ghidra was found; with Ghidra 12.2 it says `JDK 25+`.

### The checks

In the order setup prints them (`run_checks` in `src/drdoom/setup.py`). "Fix" is what setup prints; `uv sync ...` stands for the full `uv sync --project /path/to/drdoom --extra ghidra` (or the plugin's form).

| Row | Needed for | Required |
|---|---|---|
| [Python 3.12](#python-312) | everything | yes |
| [clang](#clang-and-ldlld) | recompiling the C | yes |
| [ld.lld](#clang-and-ldlld) | linking at the original's addresses | yes |
| [macOS SDK](#macos-sdk) (macOS only) | Mach-O builds | yes |
| [python module z3, pypcode, unicorn, lief, pyghidra](#python-modules) | the prover, Ghidra's decompiler | yes |
| [MCP server imports](#mcp-server-imports) | the plugin and `drdoom mcp` | yes |
| [JDK N+](#jdk) | Ghidra | yes |
| [Ghidra](#ghidra) | decompiling | yes |
| [Compiler sandbox](#compiler-sandbox) | compiling any C | yes |
| [bubblewrap](#compiler-sandbox) (Linux, only when Landlock is in use) | the stronger Linux sandbox | no |
| [Disk space](#disk-space) | Ghidra's projects, temporary files, a Ghidra download | yes |
| [Claude credentials](#claude-credentials) | only `drdoom prove` | no |
| [z3 command](#z3-command) | re-checking certificates by hand | no |

#### Python 3.12

Checks that the Python drdoom runs on is 3.12 (`pyproject.toml` asks for `>=3.12,<3.13`, so 3.11 and 3.13 can't install drdoom either). On macOS it also checks that this Python is not an x86_64 build on an Apple Silicon Mac (it reads `sysctl.proc_translated` and `hw.optional.arm64`). uv can pick such a Python on its own; it runs under Rosetta, some packages with native code then fail to load, and the MCP server crashes on start.

Wrong version: the row shows the version, and the fix on macOS and Linux is

```
uv python install 3.12 && uv sync --project /path/to/drdoom --extra ghidra
```

x86_64 Python on Apple Silicon (real output, from an environment built with `uv sync --python cpython-3.12-macos-x86_64 --extra ghidra`):

```
  ✗ Python 3.12             3.12.13, x86_64: this Python runs under Rosetta; use an arm64 Python: `uv venv --python /path/to/arm64/python3.12` or `uv python install cpython-3.12-macos-aarch64`
```

with the fix

```
uv sync --project /path/to/drdoom --extra ghidra --python cpython-3.12-macos-aarch64
# uv downloads an arm64 Python 3.12 if it has none, and rebuilds the environment with it
```

Linux has no such check.

#### clang and ld.lld

Checks for the clang and `ld.lld` that the build will run. On macOS that is Homebrew's LLVM and lld (`/opt/homebrew/opt/llvm/bin`, `/opt/homebrew/opt/lld/bin/ld.lld`, or the same under `/usr/local` on an Intel Mac), else the ones on `PATH`. Homebrew's llvm does not need to be on your `PATH`. On Linux, the ones on `PATH`. A passing row shows the path (and clang's version line).

Failure: `✗ clang  not found` or `✗ ld.lld  not found`. Fix:

| | clang | ld.lld |
|---|---|---|
| macOS | `brew install llvm` | `brew install lld` |
| Linux (apt) | `sudo apt-get install -y clang` | `sudo apt-get install -y lld` |

Apple's clang from Xcode passes the clang row when Homebrew's llvm is missing, but Apple ships no `ld.lld`, so a Mac needs Homebrew's lld either way.

#### macOS SDK

macOS only. Checks that `xcrun --show-sdk-path` prints a path. Failure: `✗ macOS SDK  xcrun --show-sdk-path failed`. Fix: `xcode-select --install`.

#### Python modules

Imports `z3`, `pypcode`, `unicorn` and `lief`, and shows each version. For `pyghidra` it only checks that it is installed, without importing it. A failed import shows the error (`ModuleNotFoundError: No module named 'z3'`, for example); a missing pyghidra shows `not installed  (the ghidra extra: runs Ghidra's decompiler)`. The fix on macOS and Linux is the sync:

```
uv sync --project /path/to/drdoom --extra ghidra
```

Keep `--extra ghidra`: uv installs exactly what you ask for, and a plain `uv sync` uninstalls pyghidra.

#### MCP server imports

Starts a new process of the same Python and runs `import drdoom.mcp_server` in it, as `drdoom mcp` does, with a time limit of 180 seconds (a first import with nothing compiled yet can take tens of seconds). The module rows above import only a few packages; this row catches a broken one they miss. Passing: `✓ MCP server imports  import drdoom.mcp_server works`.

A failure shows the last line of the error, or `import drdoom.mcp_server did not finish in 180 s`, with the note `(without them the plugin's server (drdoom mcp) crashes on start)`. The fix on macOS and Linux:

```
uv sync --project /path/to/drdoom --extra ghidra
uv sync --project /path/to/drdoom --extra ghidra --reinstall   # if that doesn't fix it
```

Under Rosetta the row says so and gives the arm64 fix from [Python 3.12](#python-312) instead. Real output from the x86_64 environment above:

```
  ✗ MCP server imports      ImportError: dlopen(.../site-packages/cryptography/hazmat/bindings/_rust.abi3.so, 0x0002): symbol not found in flat namespace '_BIO_ADDR_free'. This Python runs under Rosetta; use an arm64 Python: `uv venv --python /path/to/arm64/python3.12` or `uv python install cpython-3.12-macos-aarch64`  (without them the plugin's server (drdoom mcp) crashes on start)
```

In that run every module row above it passed.

#### JDK

The row is named `JDK N+`. N is the `application.java.min` in the found Ghidra's `Ghidra/application.properties`, and never less than 21: 21 when no Ghidra was found, 25 for Ghidra 12.2. When setup downloads a Ghidra that needs more, it checks Java again and prints the row again.

Java is looked for in `JAVA_HOME`, then (macOS) `/usr/libexec/java_home -v N+`, then `PATH`, then (Linux) every JDK under `/usr/lib/jvm`, where Ghidra's own launcher also looks. A passing row says which one and how it was found (`Java 21 (..., via java_home)`). A failing row lists what it found, for example `PATH: Java 17`, or on a Mac with no JDK `no JDK is installed (/usr/bin/java is Apple's stub, not a JDK)`, with the note `(Ghidra needs it)`. Fix, with N filled in:

| | Fix |
|---|---|
| macOS | `brew install --cask temurin@N` |
| Linux (apt) | `sudo apt-get install -y openjdk-N-jdk` |
| Linux (dnf, pacman, zypper, apk) | `sudo dnf install -y java-N-openjdk-devel`, `sudo pacman -S --needed jdkN-openjdk`, `sudo zypper install -y java-N-openjdk-devel`, `sudo apk add openjdkN` |

The plugin's `drdoom_open` checks the same: with a JDK too old for the Ghidra it uses, it stops with `SETUP ERROR: Ghidra could not start: it needs a JDK 25 or newer ...` (for Ghidra 12.2).

#### Ghidra

Looks, in this order, at `--ghidra DIR`, `$GHIDRA_INSTALL_DIR`, `ghidra_dir` in the config file, then the newest folder under `~/.drdoom/ghidra/`. A folder counts if it holds `Ghidra/application.properties`, or holds exactly one folder that does (the folder a zip was unzipped into). An explicit `--ghidra` path is never replaced by another one. Passing: `✓ Ghidra  12.2 at /path (via GHIDRA_INSTALL_DIR)`.

Failure: `✗ Ghidra  not found`, or the paths it tried and why each isn't Ghidra ("does not exist", "is a file, not a folder", "is not a Ghidra folder: no Ghidra/application.properties"). The fix is the same on macOS and Linux, as in the real output above: `drdoom setup --yes` to download, or `drdoom setup --ghidra /path/to/ghidra` to use one you have. For a wrong `GHIDRA_INSTALL_DIR` it starts with `unset GHIDRA_INSTALL_DIR`.

- **The download** (`setup --yes`, or `y` at the question) asks GitHub for the latest release, shows its size, downloads the `ghidra_*_PUBLIC_*.zip`, checks its SHA-256 against the hash in the release notes, refuses to install if the release lists none or it does not match, and unzips into `~/.drdoom/ghidra/`. It refuses zip entries that leave the target folder, and zip symlinks. It takes "the latest release", so it can pick a Ghidra newer than the one drdoom was tested with. I have not run the download itself.
- **`CERTIFICATE_VERIFY_FAILED`** at the release lookup: on macOS, the Python from python.org has no certificates until you run `/Applications/Python 3.12/Install Certificates.command`. uv's own Python doesn't have this problem. Or download the zip by hand and use `--ghidra`, as the fix says.
- **Saving the Ghidra path.** setup saves the Ghidra it finds or downloads as `ghidra_dir` in `config.toml` and says so, because the plugin's MCP server is started by Claude Code and may not see your shell's environment. A `ghidra_dir` you set yourself is never replaced, except by `--ghidra`: setup says it kept it, and gives the command to save the other one. To tell the two apart, the config file also records `ghidra_dir_saved_by_setup`, the path setup saved on its own; while `ghidra_dir` still equals it, setup may update it.
- **A wrong Ghidra path.** When `--ghidra`, `GHIDRA_INSTALL_DIR` or your `ghidra_dir` points somewhere that isn't Ghidra, setup says which one and how to fix it, after the rows. It doesn't offer a download over `--ghidra` or `GHIDRA_INSTALL_DIR`. For a wrong `ghidra_dir` you set, it asks whether to download one instead (your line stays as it is); a wrong one that setup saved earlier is replaced by the download.

#### Compiler sandbox

Compiles a small C file with clang inside the sandbox drdoom would use: `sandbox-exec` on macOS; bubblewrap, then Landlock, on Linux (`DRDOOM_SANDBOX=bwrap` or `DRDOOM_SANDBOX=landlock` makes it try only one). Passing on macOS (real):

```
  ✓ Compiler sandbox        sandbox-exec: clang and lld run inside it, so C written for a hostile binary can't read or change your files (README: Sandbox)
```

With `--no-sandbox` or `DRDOOM_NO_SANDBOX=1` (real):

```
  ✓ Compiler sandbox        off (DRDOOM_NO_SANDBOX or --no-sandbox): compiling without a sandbox
```

Every failing row adds the note that without a sandbox drdoom won't compile: every `drdoom_prove` in the plugin returns SETUP_ERROR and `drdoom prove` stops.

- **No clang**, on either system: `not tested: the test compiles with clang, which was not found`, and the clang install command.
- **macOS:** `/usr/bin/sandbox-exec` ships with macOS. If the test fails, the row says `none works here: sandbox-exec is present but failed to run clang`, and the fix line says why: clang was not found, sandbox-exec can't apply a sandbox here (for example because drdoom itself runs inside another sandbox), clang fails under drdoom's profile, or clang runs but the linker (`ld.lld`) or the file-access check fails. There is nothing to install; run setup outside the other sandbox, or see [security.md](security.md#sandbox).
- **Linux:** install bubblewrap (`sudo apt-get install -y bubblewrap`). The rows for each case, the AppArmor fix for Ubuntu 23.10 and later, and the optional `bubblewrap` row (shown when bubblewrap is not installed and Landlock is used) are in [Linux notes](#linux-notes).

#### Disk space

Checks that each disk holding Ghidra's project folder, the temporary folder (`TMPDIR`) and drdoom's home (`~/.drdoom`, where a download goes) has at least 2 GB free. Ghidra needs the room for its projects and temporary files, and on a full disk it fails with an error that doesn't say why. The row lists each disk once, so when all three are on one disk it shows one folder. `drdoom prove` runs the same check before Ghidra's analysis.

Real output, with `TMPDIR` on a 200 MB disk image:

```
  ✗ Disk space              not enough free disk space for Ghidra: .../small/tmp has 0.2 GB free. Ghidra needs about 2 GB there for its projects and temporary files, and on a full disk it fails with an error that doesn't say why. Free some space on that disk, or set DRDOOM_GHIDRA_PROJECTS (Ghidra's projects) or TMPDIR (temporary files) to a folder on another disk.
```

and the fix, the same on macOS and Linux:

```
# free some space on that disk, or put drdoom's folders on another one:
export DRDOOM_GHIDRA_PROJECTS=/path/on/another/disk/ghidra-projects   # Ghidra's projects
export TMPDIR=/path/on/another/disk/tmp                                # temporary files
```

If the full disk is the one holding `~/.drdoom`, `DRDOOM_HOME` moves that folder (see [Where drdoom keeps its files](#where-drdoom-keeps-its-files)). For the plugin, set these in the environment you start `claude` from.

#### Claude credentials

Optional: only the standalone `drdoom prove` calls the Claude API, and it runs this check again before it starts. Passes when `ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN` is set, or when `ant auth status` lists an active credential. Failing rows: `no ANTHROPIC_API_KEY and no ant CLI` (real output above, with the fix to install `ant` and log in) or `ant auth status shows no active credential` (fix: `ant auth login`). The same on macOS and Linux.

#### z3 command

Optional: the `z3` command is only for re-checking certificates by hand (`z3 FILE.smt2`); drdoom itself uses the Python module. The `z3-solver` package installs the command into drdoom's environment, so under `uv run` (and in the plugin) the row finds that one, as in the real output above. If it is missing: `brew install z3` on macOS, `sudo apt-get install -y z3` on Linux, or `uv run z3 FILE` from the checkout.

## Where drdoom keeps its files

Everything lives in `~/.drdoom` (set `DRDOOM_HOME` to move the whole folder):

| Path | What |
|---|---|
| `config.toml` | Keys `ghidra_dir`, `model`, `effort` (default `high`) |
| `report.key` | The key that signs the plugin's `report.json` (see [security.md](security.md)) |
| `ghidra/` | Ghidra installs that `drdoom setup` downloaded |
| `ghidra-settings/` | Ghidra's own settings, log and caches while drdoom runs it, so your own Ghidra settings (recent projects, last opened project) are never changed |
| `ghidra-projects/` | Ghidra's analysis cache, but only when `DRDOOM_HOME` points to a path with no folder name starting with a dot, which Ghidra refuses. With the default `~/.drdoom` the cache goes to the platform's cache folder instead (macOS: `~/Library/Caches/drdoom/ghidra-projects`; Linux: `$XDG_CACHE_HOME/drdoom/ghidra-projects` if that variable is set, else a private folder in the temp directory). `DRDOOM_GHIDRA_PROJECTS` chooses another place |

## Supported systems

- **macOS** and **Linux**. These are the only operating systems in `pyproject.toml`'s classifiers.
- **Windows** is not supported. The build step uses POSIX process limits (`resource`, `preexec_fn` in `src/drdoom/build.py`). I did not try it.
- On macOS, drdoom looks for Homebrew's LLVM at `/opt/homebrew/opt/llvm/bin` and `/opt/homebrew/opt/lld/bin/ld.lld` (or the same under `/usr/local` on an Intel Mac) first, then falls back to `PATH` (`src/drdoom/build.py`, `tool()`). `drdoom setup` also needs the macOS SDK (`xcrun --show-sdk-path`).
- On an Apple Silicon Mac, Python must be an arm64 build. `drdoom setup` fails the Python row for an x86_64 Python running under Rosetta and prints the `uv sync --python cpython-3.12-macos-aarch64` command that rebuilds the environment.
- Python must be 3.12. `pyproject.toml` says `>=3.12,<3.13`, and `drdoom setup` checks for exactly 3.12. uv installs it for you.
- Binaries: x86-64 and arm64, ELF and Mach-O. See [limits.md](limits.md).

## Linux notes

- **Headers.** Recovered C is compiled with `-nostdinc -isystem $(clang -print-resource-dir)/include`, so `<stdint.h>`, `<stddef.h>` and `<stdbool.h>` come from clang's own folder and nothing from `/usr/include` is read (`src/drdoom/build.py`). Only those three headers, and the pieces clang splits `<stddef.h>` into, may be opened; the rest of clang's header folder (the intrinsics headers) is refused.
- **Sandbox.** Install bubblewrap. Ubuntu 23.10 and later block the user namespaces it needs through AppArmor. The narrow fix is an AppArmor profile for `/usr/bin/bwrap` that allows them, in `/etc/apparmor.d/bwrap`:

  ```
  abi <abi/4.0>,
  include <tunables/global>
  profile bwrap /usr/bin/bwrap flags=(unconfined) {
    userns,
    include if exists <local/bwrap>
  }
  ```

  then `sudo systemctl reload apparmor`. The other fix, `sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0`, is system-wide: it turns that protection off for every program, not only bubblewrap. Without bubblewrap, drdoom uses Landlock (kernel 5.13+), which applies the same file rules but lets the compiler see which files exist outside its folder. `DRDOOM_SANDBOX=bwrap` or `DRDOOM_SANDBOX=landlock` makes it try only one.
- **What setup says about the sandbox on Linux** (`setup.check_sandbox`):

  | Situation | Row | Fix it prints |
  |---|---|---|
  | bubblewrap works | ✓ `bwrap: clang and lld run inside it ...` | |
  | bubblewrap not installed, Landlock works | ✓ `landlock: ...`, and an optional `bubblewrap` row (`-`) saying Landlock does not hide which files exist | the install command |
  | bubblewrap installed but failing, Landlock works | ✓ `landlock: ...` with "bubblewrap is installed but does not work here, so this is the Landlock fallback" | |
  | bubblewrap not installed, no Landlock | ✗ "bubblewrap is not installed", and "Landlock, the fallback, needs Linux 5.13 or newer" when that is the reason | the install command |
  | bubblewrap installed, AppArmor blocks user namespaces, nothing else works | ✗ "AppArmor blocks the unprivileged user namespaces it needs, as on Ubuntu 23.10+" | a comment pointing at the AppArmor profile, and the system-wide sysctl marked as such |
  | bubblewrap installed but failing for another reason, nothing else works | ✗ "bubblewrap is installed but failed" | `bwrap --unshare-all --ro-bind / / true`, the command that shows why |

  Each failing row adds that without a sandbox drdoom won't compile: every `drdoom_prove` in the plugin returns SETUP_ERROR and `drdoom prove` stops. The AppArmor case is read from `kernel.apparmor_restrict_unprivileged_userns`, the same sysctl the sandbox code reads.
- **bubblewrap outside `/usr/bin`.** drdoom starts `bwrap` with `PATH=/usr/bin:/bin`, so a bubblewrap installed elsewhere (`/usr/local/bin`, Nix) is found by the check but cannot start, and Landlock is used (`spike/linux-e2e2/REPORT.md`, "Notes for later").
- **Java.** Ghidra 12.2 needs JDK 25 (see [JDK](#jdk)). On Debian and Ubuntu: `sudo apt-get install -y openjdk-25-jdk`.
- **clang version.** The second Linux end-to-end run (`spike/linux-e2e2/REPORT.md`, Ubuntu 24.04 x86-64) used Ubuntu's clang and lld 18.1.3 and also ran the affected tests with 19 and 20. The December 23 liblzma re-measure used clang 20.1.2. drdoom states no minimum version, and I did not find a version check in the code. One known difference: with a clang older than 21, drdoom describes a large struct passed by value on arm64 wrongly (as `int`, not as a pointer to a copy; the register is the same). It is a test that is expected to fail below clang 21.

## What I ran and what I could not

| Command | Status |
|---|---|
| `drdoom setup` on macOS arm64 at `28ea912` plus `a408487` (2026-12-24): a fresh `uv venv` with python.org's 3.12 and `uv sync --extra ghidra`; the same checkout in an x86_64 environment (`uv sync --python cpython-3.12-macos-x86_64 --extra ghidra`); and with `--no-sandbox` and `TMPDIR` on a 200 MB disk image | Ran. Output in [`drdoom setup`](#drdoom-setup). |
| `spike/recheck/recheck.py` on `examples/` (the update at `f27b690`) | Ran. See [certificates.md](certificates.md#re-check-with-the-re-checker-spikerecheck). |
| drdoom on Linux end to end (setup, the plugin's tools with real Ghidra 12.2 and JDK 25, the bubblewrap and Landlock sandboxes) | **Not run by me.** Reported in `spike/linux-e2e2/REPORT.md`: setup passed, 8 functions `PROVEN` and 2 `BOUNDED` of 10 submitted, under both sandboxes. |
| The `abs_diff` example in [how-it-works.md](how-it-works.md) (the update at `f27b690`) | Ran. Same verdicts as written there. |
| `uv sync --frozen`, `uv sync --frozen --extra ghidra` | Ran in an earlier update, on Linux (Ubuntu, x86-64, clang 18.1.3, Java 21). Worked. uv picked Python 3.12.3, although `python3` there was 3.13. |
| `uv run z3 examples/clamp/clamp.smt2` | Ran earlier. `unsat`. The counterexample example printed `sat`. |
| `uv run drdoom --help`, `version`, `-V`, `prove --help`, `mcp --help` | Ran earlier, on Linux. `--help` ran again on macOS on 2026-12-24: it lists `mcp`, `prove`, `setup` and `version`. |
| `drdoom mcp` over stdio (initialize, `tools/list`, one `drdoom_open` call on a missing file) | Ran earlier. Lists the five tools. Returns a clean error for a missing file. |
| `claude plugin validate .` | Ran earlier. Reports the MCP server `drdoom` and the skill `drdoom:prove`. |
| `claude plugin marketplace add ...`, `claude plugin install ...`, `claude mcp add ...`, `codex mcp add ...` | **Not run.** They change the client's configuration. |
| The Ghidra download | **Not run.** The release lookup worked from uv's Python (it offered `ghidra_12.2_PUBLIC_20261016.zip`, 570 MB); the question went unanswered (no input), so nothing was downloaded. |
| Anything that needs Ghidra (`drdoom_open` on a real binary, `drdoom prove`) | **Not run.** |
| Anything that calls the Claude API | **Not run.** |
| The test suite (`uv run pytest`) | **Not run for this update.** It now takes about 45 minutes on the maintainer's Mac. |

## Check your install

1. `uv run drdoom setup` shows no required item missing.
2. `uv run z3 examples/clamp/clamp.smt2` prints `unsat`. (Without the project's environment, `uvx --from z3-solver z3 FILE` does the same.)
3. `uv run pytest` passes. (Slow: about 45 minutes on the maintainer's Mac.)
