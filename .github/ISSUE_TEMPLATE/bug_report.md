---
name: Bug report
about: Something doesn't work (setup, a crash, a wrong error, the plugin or the CLI)
title: ""
labels: bug
---

<!-- A PROVEN or BOUNDED for code that behaves differently has its own template: "Possible wrong PROVEN".
     A sandbox escape or other vulnerability goes through private reporting: see SECURITY.md. -->

**What happened**


**What you expected**


**How to reproduce**

The command you ran (or what you asked in Claude Code), and the binary or the source and compiler
command that builds it, if you can share them.

```sh

```

**Versions and setup**

- DrDoom version (`drdoom version`; plugin users: the `; drdoom <version>` line of a certificate or
  `drdoom_version` in `report.json`):
- How you run it (Claude Code plugin, another MCP client, `drdoom prove`):
- OS and architecture:
- Output of `drdoom setup`, if it is about setup. In a checkout run `uv run drdoom setup`; plugin users
  run the `uv run --frozen --project <plugin folder> ... drdoom setup` line that a SETUP ERROR prints.
  The output holds absolute paths: shorten your home folder to `~` before posting.

```text

```

**Output**

The error or the end of the output. For the plugin, the tool result; for the CLI, the output of `drdoom --json prove ...`
helps.

```text

```
