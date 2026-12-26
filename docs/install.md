# Install

Everything about installing DrDoom: each prerequisite per system, the plugin's first run, the MCP server for other clients, the standalone CLI and where DrDoom looks for Ghidra. The one-minute check and the quick start are in the [README](../README.md#check-a-proof-yourself-in-one-minute-without-ghidra).

[Back to the README](../README.md) · [All docs pages](index.md)

There are three ways in. The [one-minute check](../README.md#check-a-proof-yourself-in-one-minute-without-ghidra) needs only uv and git. The Claude Code plugin and
the MCP server from a checkout need the [prerequisites](#prerequisites) and no API key. Only the
standalone `drdoom prove` command calls the Claude API itself.

## Prerequisites

Install these before the plugin. Tools installed after Claude Code has started the plugin need a
restart of Claude Code (Ghidra is the exception: see step 3 below).

- **Python 3.12** and **[uv](https://docs.astral.sh/uv/getting-started/installation/)**
  (uv fetches Python 3.12 itself if your system Python is a different version)
- **clang and lld** (the LLVM C compiler and linker).
  - macOS: `brew install llvm lld`, plus Apple's command-line tools for the macOS SDK
    (`xcode-select --install`, if you don't have Xcode). Homebrew doesn't put its llvm on your PATH,
    and you don't need to: DrDoom and `drdoom setup` look in `/opt/homebrew/opt/llvm` and
    `/usr/local/opt/llvm` themselves. Xcode's Apple clang isn't enough on its own: Apple ships no
    `ld.lld`, so you need Homebrew's lld either way. If Homebrew's llvm is missing, DrDoom uses the
    clang on your PATH (Apple's) and setup accepts it, but these docs assume Homebrew's llvm. Every proof
    then comes back UNKNOWN: Xcode's `llvm-objdump` is Apple LLVM 17 and Xcode has no `llvm-mc` (see the next item).
  - Debian/Ubuntu: `sudo apt-get install -y clang lld`. Fedora: `sudo dnf install -y clang lld`.
- **`llvm-objdump` and `llvm-mc` from LLVM 21 or 23.** Every proof checks Ghidra's decoding of the
  machine code against LLVM's disassembler. macOS: Homebrew's `llvm` (above) has both; Xcode's LLVM is
  not enough. Debian/Ubuntu: the `llvm` package is LLVM 21 on Ubuntu 26.04 but 18 on 24.04 LTS, so use
  apt.llvm.org's `llvm-21` there and put `/usr/lib/llvm-21/bin` first on your PATH. With any other
  version, or without them, every proof comes back UNKNOWN with the reason "LLVM's disassembler could
  not cross-check the code". `drdoom setup` reports the version it finds.
- **A compiler sandbox.** macOS has one built in (`sandbox-exec`). Linux: bubblewrap
  (Debian/Ubuntu `sudo apt-get install -y bubblewrap`, Fedora `sudo dnf install -y bubblewrap`, Arch
  `sudo pacman -S --needed bubblewrap`, openSUSE `sudo zypper install -y bubblewrap`, Alpine
  `sudo apk add bubblewrap`). Without it DrDoom falls back to Landlock (Linux 5.13+), which applies the
  same file rules but lets the compiler see which files exist outside its folder. With neither,
  DrDoom doesn't compile at all (see [Sandbox](../README.md#sandbox)).
- **Java (a JDK) 21 or newer, as your Ghidra needs: 25 for Ghidra 12.2.** Ghidra needs it. `drdoom setup` reads the version from the Ghidra you have and
  asks for that one: Java 25 for Ghidra 12.2 (the latest release in December 2026, and the one setup
  downloads), Java 21 for Ghidra 12.1. macOS `brew install --cask temurin@25`; Debian/Ubuntu
  `sudo apt-get install -y openjdk-25-jdk`; Fedora `sudo dnf install -y java-25-openjdk-devel`.
- **Ghidra.** You don't have to install it yourself: `drdoom setup` offers to download it.

`drdoom setup` checks all of these and prints the install command for your system (Homebrew, apt, dnf,
pacman, zypper or apk) for anything missing.

Claude API credentials (the `ant` CLI or `ANTHROPIC_API_KEY`) are needed only for the
[standalone `drdoom prove`](#standalone-cli-drdoom-prove). The plugin and `drdoom mcp` don't use them.

## Install as a Claude Code plugin / MCP server

No API key needed. Your own agent writes the C on your existing plan, and DrDoom supplies the
tools: `drdoom_open`, `drdoom_function`, `drdoom_rules`, `drdoom_prove` and `drdoom_status`.

**How long the first run takes.** The first start installs DrDoom's Python packages (1-2 minutes).
If you have no Ghidra, setup downloads it (it shows the size before asking). The first analysis of a
binary takes about a minute. Later starts are fast.

1. Install the plugin:

   ```sh
   claude plugin marketplace add NewYorkImperialist/drdoom
   claude plugin install drdoom@drdoom
   ```

2. Start Claude Code the first time with a longer start-up timeout, so the package install fits in it:

   ```sh
   MCP_TIMEOUT=180000 claude
   ```

   If it still reports that the server timed out, restart it once. After the first start, plain
   `claude` is enough.

3. Ask Claude to decompile a binary, or run `/drdoom:prove <binary>` (see [Quick start](../README.md#quick-start)
   for one to try). If Ghidra is missing, the first `drdoom_open` stops with a SETUP ERROR that gives
   the exact `drdoom setup` command to paste into a terminal. It runs in the plugin's own environment,
   checks the tools and the compiler sandbox, and offers to download Ghidra. It saves the Ghidra it
   finds or downloads to DrDoom's config, so the plugin finds it without `GHIDRA_INSTALL_DIR`. Then ask
   Claude to go on; there is no need to restart Claude Code. If Java is missing or older than that
   Ghidra needs, the SETUP ERROR gives the command that installs the right one; run it and restart
   Claude Code.

The plugin starts the server with `uv run drdoom mcp` from its own copy of this repo. Results go to
`./drdoom-out/<binary name>/`: `<name>.c` per accepted function, the `.smt2` certificates,
`report.json`, `SUMMARY.md`, and `attempts/` for C that was not accepted. Scratch build folders
are kept for the session up to 1 GB (set `DRDOOM_MCP_SCRATCH_MB` to change it); past that, the
oldest attempts that were not accepted are deleted.

## MCP server from a checkout

`drdoom mcp` is a plain stdio MCP server (it talks to the client over standard input and output), so
it works with any MCP client: Codex, Cursor, Claude Code without the plugin. It needs the
[prerequisites](#prerequisites) and no API key.

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uv sync --extra ghidra
uv run drdoom setup            # checks Python, clang, llvm-objdump and llvm-mc, Ghidra + the JDK it needs,
                               # the compiler sandbox, z3, free disk space and that the MCP server's
                               # packages import,
                               # prints the command that fixes each missing one, then
                               # offers to download Ghidra if it's missing
```

> **Keep `--extra ghidra` every time you sync.** It installs pyghidra, the Python bridge to Ghidra.
> Without it, uv removes pyghidra again and DrDoom can no longer open binaries.

On an Apple Silicon Mac, uv can pick an x86_64 Python that runs under Rosetta; some packages then fail
to load and the server can't start. `drdoom setup` says so and prints the command that rebuilds the
environment with an arm64 Python, `uv sync --python cpython-3.12-macos-aarch64 --extra ghidra`.

Then, still in the checkout folder, add the server to your client (`"$PWD"` is the checkout's full
path):

```sh
claude mcp add drdoom -- uv run --project "$PWD" --extra ghidra drdoom mcp
codex mcp add drdoom -- uv run --project "$PWD" --extra ghidra drdoom mcp
```

Run the `uv run` commands in the checkout folder, or add `--project /path/to/drdoom` after `uv run`.

## Standalone CLI (`drdoom prove`)

This one is still under construction. It calls the Claude API itself, so after the checkout steps
above it also needs credentials:

```sh
ant auth login   # or set ANTHROPIC_API_KEY, ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart
uv run drdoom prove <binary>
```

## Where DrDoom looks for Ghidra

In this order: `drdoom setup --ghidra /path/to/ghidra`, the `GHIDRA_INSTALL_DIR` environment
variable, `ghidra_dir` in `~/.drdoom/config.toml` (or under `DRDOOM_HOME`), and the Ghidra that setup
downloaded into `~/.drdoom/ghidra`. Setup saves the Ghidra it finds or downloads as `ghidra_dir`, so
the plugin and `drdoom mcp` find it without `GHIDRA_INSTALL_DIR`. A `ghidra_dir` you wrote yourself is
kept, unless you pass `--ghidra`. If one of these points somewhere that isn't Ghidra, setup says which
one and how to fix it. It doesn't offer a download over `--ghidra` or `GHIDRA_INSTALL_DIR`;
for a wrong `ghidra_dir` it offers one as the other choice.

If setup can't reach github.com, download the `ghidra_*_PUBLIC_*.zip` from the
[releases page](https://github.com/NationalSecurityAgency/ghidra/releases), unzip it, and run
`uv run drdoom setup --ghidra /path/to/ghidra` (plugin users: the `drdoom setup` command from the
SETUP ERROR, with `--ghidra /path/to/ghidra` added).
