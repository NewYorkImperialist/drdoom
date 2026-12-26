# DrDoom documentation

The reference pages behind the [README](../README.md). Start with the README for what DrDoom does,
a real example, and how to install it; come here for the details.

| Page | What's in it |
|---|---|
| [Install](install.md) | Every prerequisite per system, the plugin's first run, the MCP server for other clients, the standalone CLI, where DrDoom looks for Ghidra |
| [How it works](how-it-works.md) | Why DrDoom checks its output, the features, the architecture diagram, and the lift, recover, recompile, prove, test and repair steps |
| [Verdicts](verdicts.md) | Every verdict and label, random-testing labels, the plugin's in-progress statuses, `prover.verdict`, how BOUNDED works, recursive functions |
| [What "equivalent" means](equivalence.md) | Every observable a proof compares, register by register, and how crashes count |
| [Certificates](certificates.md) | The certificate files, re-checking them with z3 or `recheck.py`, what a re-check does and doesn't show, normalisation and its lemmas |
| [Trusted base and assumptions](trusted-base.md) | The full list of assumptions, what is not supported, the numbered assumptions A1-A18, the known gaps |
| [Security](security.md) | Where the binary is read, the compiler sandbox and how it is tested, checks on the C, API keys, output, saved progress, limits, cost |
| [Project](project.md) | Status, roadmap, stack |
| [Contributing](contributing.md) | The test tiers, parallel runs, the LLVM tools the tests need, CI and shards |

The compiler sandbox's setup and the opt-out stay in the README: [Sandbox](../README.md#sandbox) and
[Running without a sandbox (humans only)](../README.md#running-without-a-sandbox-humans-only).
