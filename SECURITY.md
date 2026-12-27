# Security policy

How to report a vulnerability in DrDoom, what counts as one, and how to report a wrong PROVEN.

[Back to the README](README.md) · [Docs](docs/index.md)

## Reporting a vulnerability

Report it privately through GitHub: on the repository's **Security** tab, choose **Report a
vulnerability** (GitHub's private vulnerability reporting). Please don't open a public issue for it.

<!-- owner: confirm contact -->

Say what you ran (`drdoom version`, the OS, and the output of `drdoom setup`), what happened and what
you expected. A file or C source that triggers it helps most. Only the latest commit on `main` is
supported; there are no older releases to patch.

## What counts as a security issue

DrDoom reads untrusted binaries and compiles C that a language model wrote, so both are treated as
hostile. [Security](docs/security.md) describes the threat model and the defences. Examples of a
vulnerability:

- C that gets clang or lld out of the compiler sandbox: reading a file outside its work folder (or
  learning whether one exists, where the sandbox promises to hide that), writing outside it,
  reaching the network, or signalling DrDoom. The macOS `sandbox-exec` profile, bubblewrap and
  Landlock are all in scope. `tests/test_sandbox.py` holds the attacks already tried.
- C that gets past DrDoom's checks on what the compiler opened or what the object file contains, in
  a way that leaks your files to the agent or into the output folder.
- A binary that makes DrDoom run its code natively, or that gets past the size, time and memory
  limits listed under "Limits" in [Security](docs/security.md).
- Writing outside `./drdoom-out` (or the `--out-root` folder), for example through a symbolic link.
- A `report.json` that came with a download and is picked up as proven without a valid signature.
- Your API key or other environment variables reaching the compiler or the agent.

Not a vulnerability by itself: anything run with `--no-sandbox` or `DRDOOM_NO_SANDBOX=1`, text from a
binary that tries to steer the agent (a known limit, see [Security](docs/security.md)), and bugs in
Ghidra, LIEF, Z3, Unicorn or clang that DrDoom only passes through. Those are still worth an issue.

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
