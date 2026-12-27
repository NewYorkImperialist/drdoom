# Security

What DrDoom does to stay safe while it reads untrusted binaries and compiles C a language model wrote. What to do when no compiler sandbox works is in the README's [Sandbox](../README.md#sandbox) section.

[Back to the README](../README.md) · [All docs pages](index.md)

DrDoom reads untrusted binaries and compiles C written by a language model, so:

- **Where the binary is read.** LIEF, Ghidra (in its JVM), pypcode, Z3 and Unicorn all
  run inside the DrDoom process. No code from the binary is ever run natively: it is
  only lifted and emulated. Treat DrDoom like any other parser of untrusted files and
  run it on binaries you would open in Ghidra.
- **Text from the binary reaches your agent.** Symbol names, strings and Ghidra's
  decompilation are passed to the model that writes the C. They are marked as data,
  but a hostile binary can still try to steer the agent. In Claude Code, keep the
  default permission prompts on for tools other than DrDoom's while it runs.
- **What the compiler may do.** The C that your agent writes is untrusted, so clang and lld
  run in an OS sandbox where they can see only the compiler, the system libraries it loads and
  one work folder, with no network, a clean environment (no API keys, no `HOME`) and no access
  to your home directory. On macOS this is `sandbox-exec` with a deny-by-default profile, and a
  file outside it looks like a missing file, so `__has_include` can't tell whether it exists.
  On Linux it is bubblewrap, or Landlock where user namespaces are unavailable (Landlock hides
  what files contain but not whether they exist). The test suite attacks every sandbox the machine
  has (`tests/test_sandbox.py`: reads outside the work folder however the `#include` or `#embed` is
  spelled, existence probes, `/dev/stdin`, a FIFO, devices and home-directory files all fail with
  the text checks switched off). On Linux it adds attacks from inside the sandbox (reading `/proc`,
  SSH keys, writing outside the work folder, the network, signalling DrDoom). Both Linux sandboxes
  passed it in a Linux VM without AppArmor (`spike/rd16/LINUX-E2E.md`), and DrDoom ran end to end
  under both on Ubuntu 24.04 (`spike/linux-e2e2/REPORT.md`); on macOS the
  Linux-only tests skip themselves. The tools also run with no stdin,
  a time limit and file-size limits, in a process group that is killed when the tool exits or
  times out, and a watchdog kills a tool whose memory passes 4 GiB (macOS ignores memory
  limits set the usual way). In case a bug in clang or lld lets the C take over the compiler,
  DrDoom also treats what the tools leave behind as hostile: on macOS they can't create
  symbolic links, FIFOs, sockets or devices, every tool call writes into a new folder of its
  own, and DrDoom reads back only the one file it expects from there, refusing links and
  anything that isn't a regular file. As a second layer, DrDoom checks the C: only
  `<stdint.h>`, `<stddef.h>`, `<stdbool.h>` and `<stdarg.h>` may be included, inline assembly,
  `.incbin`, include probes, the directives that open a file or put text into the object
  (`#import`, `#include_next`, `#embed`, `#ident`, `#sccs`), pragmas (`#pragma`, `_Pragma`),
  attributes (keyword ones such as `__stdcall` too), token pasting in macros,
  stray carriage returns, Unicode spaces anywhere and other non-ASCII characters outside
  comments and string literals, the names whose value depends on where or when the C is built
  (`__FILE__`, `__FILE_NAME__`, `__BASE_FILE__`, `__DATE__`, `__TIME__`, `__TIMESTAMP__`,
  `__builtin_FILE`, `__builtin_FILE_NAME`, and `__PRETTY_FUNCTION__`, which spells an unnamed
  type with the file's full path, with Microsoft's `__FUNCSIG__` family; `__func__` stays
  allowed) and thread-local storage (`_Thread_local`, `thread_local`, `__thread`, `tls_model`;
  the prover can't tell a thread-local variable of the C's own from the original's) are
  refused, clang's list of the files it opened must name nothing
  but the C and those headers, the compiled object may hold only the sections plain C makes
  (no `section`, constructor, `retain`, ifunc, thread-local data or thread-local relocations), and lld ignores libraries named inside object
  files. These checks give
  the model useful feedback; the sandbox is the boundary. If no sandbox works, DrDoom refuses
  to compile (see [Sandbox](../README.md#sandbox)). Compiler messages about any file other than the C itself are dropped before they reach the
  agent, and `report.json` keeps only the error lines.
- **Keep your API key out of DrDoom's environment.** On macOS a process can read the
  environment that other processes of the same user were started with, and no sandbox rule
  stops it. If a bug in clang ever let hostile C take over the compiler, it could read an
  `ANTHROPIC_API_KEY` that `drdoom prove` was started with. Log in with `ant auth login`
  instead of exporting the key in the shell that runs DrDoom. The plugin (`drdoom mcp`) needs
  no key.
- **Where output goes.** `./drdoom-out/<binary>/` (C, certificates, `report.json`);
  attempts that weren't accepted go to its `attempts/` folder. The agent can only
  pick a folder inside `./drdoom-out` (start the server with `drdoom mcp --out-root DIR`
  to move it). DrDoom refuses to write through a symbolic link there, so an archive
  can't redirect output into your files. Ghidra's analysis cache goes to a per-user
  cache directory, and Ghidra's settings and log to `~/.drdoom/ghidra-settings`, so DrDoom
  doesn't change your own Ghidra settings (recent projects, last opened project).
- **Saved progress.** The plugin's `report.json` is signed with a key in `~/.drdoom`
  and is only picked up again if the signature matches, so a `report.json` that came
  with a download can't mark functions as proven. Picked-up results are labelled
  "restored, not re-checked".
- **Limits.** Binaries over 512 MiB, or whose segments need more than 1 GiB of memory,
  are refused. Ghidra gets an hour for analysis and an hour for decompiling
  (`DRDOOM_ANALYSIS_MAX_SECONDS` changes both). After the Ghidra analysis, `drdoom prove`
  stops before any model call if more than 200 functions would be proved
  (`--max-functions`). Tool arguments have
  size limits (C source: 256 KiB).
- **Cost.** In the plugin, your own Claude Code session writes the C on your plan. The
  standalone CLI calls the Claude API with your key and shows the running cost.
