# Install

There are three ways to run drdoom. They are the README's three quick starts:

| Way | Who writes the C | Needs a Claude API key |
|---|---|---|
| **Claude Code plugin** | your own Claude Code session, on your plan | no |
| **MCP server from a checkout** (Codex, Cursor or any other MCP client) | your own agent | no |
| **Standalone CLI** (`drdoom prove`, still under construction) | drdoom calls the Claude API | yes |

All three need the same toolchain on your machine: uv (which brings Python 3.12), clang and lld, a JDK (21 or newer, as your Ghidra asks: Ghidra 12.2 needs 25), Ghidra, and a compiler sandbox (built into macOS; bubblewrap or Landlock on Linux). `drdoom setup` checks all of it and prints the command that fixes each missing piece.

## What you need

- **[uv](https://docs.astral.sh/uv/getting-started/installation/).** On Linux and macOS: `curl -LsSf https://astral.sh/uv/install.sh | sh`, then restart your shell. uv fetches Python 3.12 itself if your system Python is a different version.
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
uv run --frozen --quiet --project ${CLAUDE_PLUGIN_ROOT} --extra ghidra drdoom mcp
```

and puts the Python environment in `${CLAUDE_PLUGIN_DATA}/venv`. It gives your agent five tools, `drdoom_open`, `drdoom_function`, `drdoom_rules`, `drdoom_prove` and `drdoom_status`, and one skill, `/drdoom:prove <binary> [function ...]`.

Results go to `./drdoom-out/<binary name>/`: `<name>.c` per accepted function, the `.smt2` certificates, `report.json`, `SUMMARY.md`, and `attempts/` for C that was not accepted. The folder is made only once the binary has loaded and Ghidra has analysed it, so a wrong path leaves nothing behind. Results are kept short for the agent: `drdoom_open` and `drdoom_status` list 50 functions per page (`offset`, `limit` up to 1000, and `next_offset` for the next page; `counts` always covers every function), and file paths in results are relative to the output folder, which `drdoom_open` gives once as `out_dir`. Long proofs send progress notes ("compiling", "proving", "random testing", and a heartbeat while Ghidra runs). Scratch build folders are kept for the session up to 1 GB (`DRDOOM_MCP_SCRATCH_MB` changes it); past that, the oldest attempts that were not accepted are deleted, with a note. If the compiler sandbox is turned off, every result says `unsandboxed`.

`drdoom_function` cuts a very long function into parts of about 40,000 characters (`part=2` and so on; the first part says how many there are), so a result stays readable for the agent; the markers around the binary's text are closed at each cut and reopened in the next part. `drdoom_open` and `drdoom_status` also say whether the listed functions cover the code sections: bytes between functions are reported as padding (nop, int3, zero fill, lld's trap fill) or as unlisted code (`coverage`, and up to 200 rows in `gaps`). The skill tells the agent to say so when unlisted code is not covered by the results.

`drdoom_open` gives clear errors for a bad path: a folder ("is a folder, not a binary file"), or a missing file (with a hint, for a relative path, that it is taken from the server's working folder).

## Quick start 2: the MCP server from a checkout

For Codex, Cursor or any other MCP client. No API key and no `ant` needed.

```sh
git clone https://github.com/NewYorkImperialist/drdoom.git
cd drdoom
uv sync --extra ghidra         # keep --extra ghidra: a plain uv sync removes pyghidra
uv run drdoom setup            # checks everything, prints the fix for each missing piece,
                               # then offers to download Ghidra if it's missing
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

`drdoom conquer BINARY` exists but prints "not wired yet" and does nothing else.

## `drdoom setup`

`drdoom setup` checks the toolchain. It prints, in this order:

1. one line per check (`✓` found, `✗` missing, `-` optional and missing);
2. a note if it saved a Ghidra path to the config file;
3. if Ghidra is missing, the question whether to download it (after the list, so you first see what else is missing). It does not offer a download when you pointed `--ghidra` or `GHIDRA_INSTALL_DIR` at a wrong folder: then the fix list says what is wrong with it;
4. "Missing N things. To fix:" with the command for each required item, then "Optional:" for the optional ones;
5. "Then run ... again", with the same command you used.

The commands it prints are meant to be pasted as they are. From a checkout they include `--project <checkout>` and `--extra ghidra`; in the plugin they run in the plugin's own environment; only a plain install gets a bare `drdoom setup`.

Real output from a Mac (arm64) checkout of `main` at `f27b690` on 2026-12-23, without Ghidra or credentials, and with pyghidra not installed in that environment (banner left out, paths shortened):

```
Config: ~/.drdoom/config.toml
  ✓ Python 3.12             3.12.2
  ✓ clang                   /opt/homebrew/opt/llvm/bin/clang (Homebrew clang version 23.1.1)
  ✓ ld.lld                  /opt/homebrew/opt/lld/bin/ld.lld
  ✓ macOS SDK               /Applications/Xcode.app/.../MacOSX.sdk
  ✓ python module z3        5.5.0
  ✓ python module pypcode   4.1.0
  ✓ python module unicorn   2.1.4
  ✓ python module lief      1.0.0-d05b3499b
  ✗ python module pyghidra  not installed  (the ghidra extra: runs Ghidra's decompiler)
  ✓ JDK 21+                 Java 21 (.../openjdk-21/Contents/Home/bin/java, via java_home)
  ✗ Ghidra                  not found
  ✓ Compiler sandbox        sandbox-exec: clang and lld run inside it, so C written for a hostile binary can't read or change your files (README: Sandbox)
  - Claude credentials      no ANTHROPIC_API_KEY and no ant CLI  (only needed for drdoom prove; the plugin and drdoom mcp don't use them)
  ✓ z3 command              /opt/homebrew/bin/z3 (5.1.0)
error: could not look up the latest Ghidra release: <urlopen error [SSL: CERTIFICATE_VERIFY_FAILED] ...>

Missing 2 things. To fix:
  python module pyghidra  uv sync --project /path/to/drdoom --extra ghidra
  Ghidra                  uv run --project /path/to/drdoom --extra ghidra drdoom setup --yes   # downloads the latest Ghidra release
                          uv run --project /path/to/drdoom --extra ghidra drdoom setup --ghidra /path/to/ghidra   # or use one you already have
                          # no network access to github.com? download the ghidra_*_PUBLIC_*.zip from
                          # https://github.com/NationalSecurityAgency/ghidra/releases, unzip it, and use --ghidra
Optional:
  Claude credentials  curl -fsSL https://platform.claude.com/install/ant.sh | sh
                      ant auth login   # or set ANTHROPIC_API_KEY
Then run uv run --project /path/to/drdoom --extra ghidra drdoom setup again.
```

The `error:` line is the download lookup failing on that machine's network; with a working network you get the download question there instead. The JDK row says `JDK 21+` because no Ghidra was found; with Ghidra 12.2 installed it says `JDK 25+`.

The checks (`src/drdoom/setup.py`, in the order they are printed):

| Check | Needed for | Fix it suggests |
|---|---|---|
| Python 3.12 | everything (3.13 fails: `pyproject.toml` asks for `>=3.12,<3.13`) | `uv python install 3.12 && uv sync ... --extra ghidra` |
| clang | recompiling the C | `brew install llvm`, or the Linux package `clang` (apt, dnf, pacman, zypper or apk) |
| ld.lld | linking at the original's addresses | `brew install lld`, or the Linux package `lld` |
| macOS SDK (macOS only) | Mach-O builds | `xcode-select --install` |
| Python modules z3, pypcode, unicorn, lief | the prover | `uv sync ... --extra ghidra` |
| Python module pyghidra | Ghidra's decompiler | `uv sync ... --extra ghidra` |
| JDK N+ | Ghidra | N is the `application.java.min` in the found Ghidra's `Ghidra/application.properties`, at least 21 (25 for Ghidra 12.2). `brew install --cask temurin@N`, `sudo apt-get install -y openjdk-N-jdk`, `sudo dnf install -y java-N-openjdk-devel`, `sudo pacman -S --needed jdkN-openjdk`, `sudo zypper install -y java-N-openjdk-devel`, `sudo apk add openjdkN` |
| Ghidra | decompiling | `drdoom setup --yes` or `drdoom setup --ghidra DIR` (in the full form above) |
| Compiler sandbox | compiling any C | macOS: `/usr/bin/sandbox-exec` (built in). Linux: the install command for bubblewrap, or, when it is installed but does not work, what to do instead (see [Linux notes](#linux-notes)) |
| bubblewrap (Linux, optional) | shown only when the sandbox works through Landlock because bubblewrap is not installed | the install command for bubblewrap |
| Claude credentials | optional: only `drdoom prove` | `ant auth login` or set `ANTHROPIC_API_KEY` |
| z3 command | optional: re-checking certificates by hand | `brew install z3`, `sudo apt-get install -y z3`, or `uv run z3 FILE` |

Notes:

- The exit code is 0 only if nothing required is missing. Credentials, the `z3` command and the bubblewrap suggestion are optional and don't change it.
- Install commands are picked for your system: Homebrew on macOS; on Linux the first of apt, dnf, pacman, zypper and apk that is present. A Linux with none of them gets one line per distribution.
- Java is found through `JAVA_HOME`, then (macOS) `/usr/libexec/java_home`, then `PATH`, then (Linux) every JDK under `/usr/lib/jvm`, where Ghidra's own launcher also looks. On a Mac with no JDK, `/usr/bin/java` is only Apple's stub; setup says "no JDK is installed" instead of calling it a broken Java.
- **The JDK version comes from Ghidra.** setup asks for the version that the Ghidra it found needs (`application.java.min`), and never less than 21. When it downloads Ghidra, it checks Java again for that Ghidra. The plugin's `drdoom_open` does the same: if the JDK is too old, it stops with `SETUP ERROR: Ghidra could not start: it needs a JDK 25 or newer ...` (for Ghidra 12.2). Before this, setup passed with JDK 21 and Ghidra 12.2 then failed with a Java error the first time a binary was opened (`spike/linux-e2e2/REPORT.md`).
- Ghidra is found in this order: `--ghidra DIR`, `$GHIDRA_INSTALL_DIR`, `ghidra_dir` in the config file, then the newest folder under `~/.drdoom/ghidra/`. An explicit `--ghidra` path is never silently replaced. A path that is not Ghidra is reported as "does not exist", "is a file, not a folder", or "is not a Ghidra folder"; for a wrong `GHIDRA_INSTALL_DIR` the fix starts with `unset GHIDRA_INSTALL_DIR`.
- **Saving the Ghidra path.** setup saves the Ghidra it finds (through `--ghidra`, `GHIDRA_INSTALL_DIR` or an earlier download) or downloads as `ghidra_dir` in `config.toml`, and says so, because a plugin's MCP server is started by Claude Code and may not see your shell's environment. A `ghidra_dir` you set yourself is never replaced, except by `--ghidra`: setup tells you it kept it, and gives the command to save the other one. To tell the two apart, the config file also records `ghidra_dir_saved_by_setup`, the path setup saved on its own; while `ghidra_dir` still equals it, setup may update it.
- **A wrong Ghidra path.** When `--ghidra`, `GHIDRA_INSTALL_DIR` or your `ghidra_dir` points somewhere that isn't Ghidra, setup says which one and how to fix it, after the check list. It doesn't offer a download over `--ghidra` or `GHIDRA_INSTALL_DIR`. For a wrong `ghidra_dir` you set, it asks whether to download one instead (your line stays as it is); a wrong one that setup saved earlier is replaced by the download.
- Outside a checkout and without a `drdoom` on `PATH` that is this drdoom, the commands it prints start with `<this python> -m drdoom`.
- When the sandbox check fails on macOS although `/usr/bin/sandbox-exec` is there, setup says why: clang was not found, sandbox-exec can't apply a sandbox (for example because drdoom itself runs inside another sandbox), or clang fails under drdoom's profile. On Linux it says which case it is (see [Linux notes](#linux-notes)). With no clang at all, the sandbox row says it was not tested, because the test compiles with clang, and gives the clang install command.
- The download (`setup --yes`, or answer `y` at the question): it asks GitHub for the latest release, shows its size, downloads the `ghidra_*_PUBLIC_*.zip`, checks its SHA-256 against the hash in the release notes, refuses to install if the release lists none or it does not match, and unzips into `~/.drdoom/ghidra/`. It refuses zip entries that leave the target folder and zip symlinks. With `--json` it will not download unless you also pass `--yes`. **I could not test the download** (no network access to GitHub from either machine I used). It takes "the latest release", so it can pick a Ghidra newer than the one drdoom was tested with.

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
- On macOS, drdoom looks for Homebrew's LLVM at `/opt/homebrew/opt/llvm/bin` and `/opt/homebrew/opt/lld/bin/ld.lld` first, then falls back to `PATH` (`src/drdoom/build.py`, `tool()`). `drdoom setup` also needs the macOS SDK (`xcrun --show-sdk-path`).
- Python must be 3.12. `pyproject.toml` says `>=3.12,<3.13`, and `drdoom setup` checks for exactly 3.12. uv installs it for you.
- Binaries: x86-64 and arm64, ELF and Mach-O. See [limits.md](limits.md).

## Linux notes

- **Headers.** Recovered C is compiled with `-nostdinc -isystem $(clang -print-resource-dir)/include`, so `<stdint.h>`, `<stddef.h>` and `<stdbool.h>` come from clang's own folder and nothing from `/usr/include` is read (`src/drdoom/build.py`). Only those three headers, and the pieces clang splits `<stddef.h>` into, may be opened; the rest of clang's header folder (the intrinsics headers) is refused.
- **Sandbox.** Install bubblewrap. Ubuntu 23.10 and later block the user namespaces it needs through AppArmor. The narrow fix, which the README now lists first, is an AppArmor profile for `/usr/bin/bwrap` that allows them, in `/etc/apparmor.d/bwrap`:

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
- **Java.** Ghidra 12.2 needs JDK 25 (see the notes above). On Debian and Ubuntu: `sudo apt-get install -y openjdk-25-jdk`.
- **clang version.** The second Linux end-to-end run (`spike/linux-e2e2/REPORT.md`, Ubuntu 24.04 x86-64) used Ubuntu's clang and lld 18.1.3 and also ran the affected tests with 19 and 20. The December 23 liblzma re-measure used clang 20.1.2. drdoom states no minimum version, and I did not find a version check in the code. One known difference: with a clang older than 21, drdoom describes a large struct passed by value on arm64 wrongly (as `int`, not as a pointer to a copy; the register is the same). It is a test that is expected to fail below clang 21.

## What I ran and what I could not

| Command | Status |
|---|---|
| `drdoom setup` on macOS arm64, from an existing checkout's environment at `f27b690`, with `DRDOOM_HOME` set to an empty folder (this update) | Ran. Output above. |
| `spike/recheck/recheck.py` on `examples/` (this update) | Ran. See [certificates.md](certificates.md#re-check-with-the-re-checker-spikerecheck). |
| drdoom on Linux end to end (setup, the plugin's tools with real Ghidra 12.2 and JDK 25, the bubblewrap and Landlock sandboxes) | **Not run by me.** Reported in `spike/linux-e2e2/REPORT.md`: setup passed, 8 functions `PROVEN` and 2 `BOUNDED` of 10 submitted, under both sandboxes. |
| The `abs_diff` example in [how-it-works.md](how-it-works.md) (this update) | Ran. Same verdicts as written there. |
| `uv sync --frozen`, `uv sync --frozen --extra ghidra` | Ran in an earlier update, on Linux (Ubuntu, x86-64, clang 18.1.3, Java 21). Worked. uv picked Python 3.12.3, although `python3` there was 3.13. |
| `uv run z3 examples/clamp/clamp.smt2` | Ran earlier. `unsat`. The counterexample example printed `sat`. |
| `uv run drdoom --help`, `version`, `-V`, `prove --help`, `mcp --help` | Ran earlier, on Linux. |
| `drdoom mcp` over stdio (initialize, `tools/list`, one `drdoom_open` call on a missing file) | Ran earlier. Lists the five tools. Returns a clean error for a missing file. |
| `claude plugin validate .` | Ran earlier. Reports the MCP server `drdoom` and the skill `drdoom:prove`. |
| `claude plugin marketplace add ...`, `claude plugin install ...`, `claude mcp add ...`, `codex mcp add ...` | **Not run.** They change the client's configuration. |
| The Ghidra download | **Not run** (no network access to GitHub). |
| Anything that needs Ghidra (`drdoom_open` on a real binary, `drdoom prove`) | **Not run.** |
| Anything that calls the Claude API | **Not run.** |
| The test suite (`uv run pytest`) | **Not run for this update.** It now takes about 45 minutes on the maintainer's Mac. |

## Check your install

1. `uv run drdoom setup` shows no required item missing.
2. `uv run z3 examples/clamp/clamp.smt2` prints `unsat`. (Without the project's environment, `uvx --from z3-solver z3 FILE` does the same.)
3. `uv run pytest` passes. (Slow: about 45 minutes on the maintainer's Mac.)
