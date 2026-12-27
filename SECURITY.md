# Security policy

How to report a vulnerability in DrDoom, what counts as one, and how to report a wrong PROVEN.

[Back to the README](README.md) · [Docs](docs/index.md)

## Reporting a vulnerability

Report it privately through GitHub: on the repository's **Security** tab, choose **Report a
vulnerability** (GitHub's private vulnerability reporting). Please don't open a public issue for it.

<!-- owner: confirm contact -->
<!-- owner: private vulnerability reporting only works once the repo is public and the feature is turned
     on (Settings, Code security). Until then this route and the link in .github/ISSUE_TEMPLATE/config.yml
     don't work, and there is no other contact here. -->

Say what happened and what you expected, the OS, and the DrDoom version (it is in `report.json` and in
the header of every certificate). A file or C source that triggers it helps most. Only the latest commit
on `main` is supported; there are no older releases to patch.

## What counts as a security issue

DrDoom reads untrusted binaries and compiles C that a language model wrote, so both are treated as
hostile. [Security](docs/security.md) describes the threat model and the defences. Examples of a
vulnerability:

- C that gets clang or lld out of the compiler sandbox. The sandbox lets them see only the compiler,
  the system libraries it loads and one work folder: reading anything else (or learning whether a file
  exists, where the sandbox hides that), writing outside the work folder, reaching the network or
  signalling DrDoom is in scope. The macOS `sandbox-exec` profile, bubblewrap and Landlock all count.
  `tests/test_sandbox.py` holds the attacks already tried.
- A binary that makes DrDoom run its code natively, or that gets past the size, time and memory
  limits listed under "Limits" in [Security](docs/security.md).
- Output written outside the folder the agent is confined to (`./drdoom-out`, or the folder given to
  `drdoom mcp --out-root`), for example through a symbolic link. `drdoom prove --out DIR` writes where
  you tell it, and DrDoom's own files in `~/.drdoom` and Ghidra's per-user cache are there by design.
- A `report.json` that came with a download and is picked up by the plugin as proven without a valid
  signature.
- Environment variables such as your API key reaching the compiler or the agent, beyond the macOS
  limit that [Security](docs/security.md) describes (a process can read the environment other
  processes of the same user were started with).

DrDoom's checks on the C (allowed headers, the files clang opened, the sections in the object) give the
model feedback; the sandbox is the boundary. A way past the checks matters when it also gets past the
sandbox.

Not a vulnerability by itself: anything run with `--no-sandbox` or `DRDOOM_NO_SANDBOX=1`, text from a
binary that tries to steer the agent (a known limit, see [Security](docs/security.md)), and bugs in
Ghidra and its JVM, pypcode, LIEF, Z3, Unicorn, clang or lld that DrDoom only passes through. Those are
still worth an issue.

## Reporting a wrong PROVEN (a soundness bug)

A PROVEN (or BOUNDED within its bound) for C that behaves differently from the machine code is the
most serious kind of bug DrDoom can have, but it is not a security vulnerability in the sense above.
Open a public issue with the **Possible wrong PROVEN** template, so the case can be reproduced and
added to [Known gaps](docs/known-gaps.md) with a regression test.

Before you report, check that the difference is not one the verdict already allows: the stated
assumptions and labels ([Trust](docs/trust.md), [Trusted base and assumptions](docs/trusted-base.md))
and the open [Known gaps](docs/known-gaps.md). A PROVER_BUG verdict is DrDoom catching its own
mistake; it is worth reporting the same way.

Report a wrong PROVEN privately instead, as above, if you can't share the binary in public, or if
you think it could be used on purpose, for example to make DrDoom certify a binary that hides
behaviour its published source doesn't have.
