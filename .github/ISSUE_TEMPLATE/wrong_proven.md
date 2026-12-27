---
name: Possible wrong PROVEN
about: DrDoom said PROVEN (or BOUNDED) for C that behaves differently from the machine code
title: "Possible wrong PROVEN: "
labels: soundness
---

<!-- owner: the `soundness` label doesn't exist on the repo yet; create it, or GitHub leaves these issues unlabelled. -->

<!-- Thank you: these are the most important reports DrDoom gets.
     If you can't share the binary in public, or the bug could be used on purpose to certify a
     binary that hides behaviour, report it privately instead (see SECURITY.md). -->

**The verdict**

The verdict line as DrDoom showed it (for example `PROVEN`, `BOUNDED (K=8)`, `PROVEN (assumes ...)`).


**The difference**

An input on which the original and the recovered C behave differently, and what differs (return
value, a call, memory outside the stack frame, a callee-saved register, a crash). If you found it by
running both, say how.


**Files**

Attach them in a zip if you can (GitHub accepts .zip attachments):

- [ ] The binary, or the function's bytes as hex with its address, the target and how it was built
      (source and compiler command if you have them)
- [ ] The recovered C (`<name>.c`)
- [ ] The certificate and the files next to it (`<name>.smt2`, `<name>.original.smt2`,
      `<name>.lemmas.smt2`, `<name>.link.smt2`, `<name>.assumptions.smt2`, and any other
      `<name>.*.smt2`, `<stem>.o`, `<stem>.own.elf`)
- [ ] `report.json` from `drdoom-out/<binary>/`, or the example's `verdict.json` if this is about
      `examples/` (in `examples/backdoor/` there is one per build, e.g. `honest-x86_64/verdict.json`)

**Target and command**

- Target (for example x86-64 ELF, arm64 Mach-O):
- The command you ran, or what you asked in Claude Code, with any options (`--loop-bound`, ...):
- DrDoom version (`drdoom version`; plugin users: the `; drdoom <version>` line of the certificate):
- OS and architecture:

**Re-check**

Re-run the certificate with z3, which needs no DrDoom and no Ghidra, and paste the output. The second
line runs from a checkout of this repo and checks every file of the set and `report.json` against
them. Only the plugin signs `report.json`; for output of `drdoom prove`, add `--allow-unsigned`, or
recheck fails on the missing signature.

```sh
uvx --from z3-solver z3 <name>.smt2                  # unsat is what DrDoom claimed
uv run python spike/recheck/recheck.py drdoom-out/   # add --allow-unsigned for drdoom prove output
```

```text

```

**Already allowed?**

- [ ] I checked that the difference is not one the verdict allows: its labels, the assumptions in
      `docs/trusted-base.md` and the open gaps in `docs/known-gaps.md`. If it might be, report it
      anyway and say which one.
