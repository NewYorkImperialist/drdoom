# DrDoom documentation

The reference pages behind the [README](../README.md). The README has what DrDoom does, a real
result, how to get started and the limits in short; these pages have the details.

| Guide | Use it for |
|---|---|
| [Install](install.md) | Every prerequisite per system, the plugin's first run, the MCP server for other clients, the standalone CLI, where DrDoom looks for Ghidra |
| [Verdicts](verdicts.md) | Every verdict and label in full, what random testing leaves out, the plugin's in-progress statuses, `prover.verdict`, how BOUNDED works, recursive functions |
| [Trust](trust.md) | One page: what a PROVEN verdict guarantees, what it doesn't claim, what is trusted and what isn't, how it was tested |
| [Trusted base and assumptions](trusted-base.md) | The full list of assumptions, what is not supported, the numbered assumptions A1-A18 |
| [Known gaps](known-gaps.md) | The ways PROVEN can still be wrong that are known and open (December 2026) |
| [What "equivalent" means](equivalence.md) | Every observable a proof compares, register by register, and how crashes count |
| [Certificates](certificates.md) | The certificate files, re-checking them with z3 or `recheck.py`, what a re-check does and doesn't show, normalisation and its lemmas |
| [How it works](how-it-works.md) | Why DrDoom checks its output, the features, the architecture diagram, and the lift, recover, recompile, prove, test and repair steps |
| [Security](security.md) | Where the binary is read, the compiler sandbox and how it is tested, checks on the C, API keys, output, saved progress, limits, cost |
| [Contributing](../CONTRIBUTING.md) | The test tiers, parallel runs, the LLVM tools the tests need, CI and shards, the stack |

The compiler sandbox's setup and the opt-out stay in the README: [Sandbox](../README.md#sandbox) and
[Running without a sandbox (humans only)](../README.md#running-without-a-sandbox-humans-only).
