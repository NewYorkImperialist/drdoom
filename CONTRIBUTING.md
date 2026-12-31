# Contributing

How to run the test suite, how CI runs it, and what DrDoom is built with.

[Back to the README](README.md) · [Docs](docs/index.md)

## Running the tests

The tests come in two tiers. Test files marked `slow` (`pytestmark = pytest.mark.slow`, mostly prover
runs) take most of the time; everything else is the fast tier.

```sh
uv sync --extra ghidra              # the test tools come with it; Ghidra tests skip if no Ghidra is found
uv run pytest -m "not slow"         # fast tier: what CI runs on every push and pull request
uv run pytest -m slow               # slow tier: what CI runs nightly
uv run pytest -m slow --shard=2/4   # one of the four nightly shards
uv run pytest                       # everything
uv run python scripts/test_parallel.py -j 3   # everything, three test files at a time (one process each)
```

On a fresh Debian or Ubuntu machine, `scripts/setup_linux.sh` installs everything first, as CI does
(`--ghidra` adds JDK 21, a checksum-verified Ghidra 12.1.4 and PyGhidra, and prints the
`GHIDRA_INSTALL_DIR` export to run).

`scripts/test_parallel.py` runs each test file in its own pytest process, longest files first, a few at a
time, and stops before swap fills the disk (`--min-disk`); extra arguments such as `-m "not slow"` go to
every pytest run. Use about one job per 2 GB of memory the machine can spare.

The tests also run LLVM's `llvm-mc`, `llvm-objcopy`, `llvm-readelf` and `llvm-strip`: Homebrew's
`llvm` has them; on Debian or Ubuntu install `llvm` too (`sudo apt-get install -y llvm`), which puts
them next to clang in `/usr/lib/llvm-<N>/bin`, where DrDoom looks.

CI (`.github/workflows/ci.yml` and `slow.yml`) runs on Ubuntu with Ubuntu's clang, lld, LLVM tools, z3 and
bubblewrap, and without Ghidra, so Mach-O tests (macOS only) and tests that start Ghidra skip there.
The fast tier runs as three Linux jobs, one shard each. A manual run of `ci.yml` can add the fast tier
on macOS. The fast job fails if a test file outside
the slow tier takes more than 180 seconds (`--fast-file-budget`), so mark a new file slow if it takes
more than about a minute. The nightly run skips itself when nothing was committed that day.

Shards are whole files, balanced by the seconds per file in `tests/durations.json`. A new slow file
needs an entry there (`tests/test_tiers.py` checks this). Each nightly shard uploads the seconds it
measured (`--write-durations`), so the table can be refreshed when the shards drift apart.

## Adding an LLVM version

`decode_check` refuses to run with an LLVM major version not in `LLVM_TESTED`
(`src/drdoom/decode_check.py`). To add version N: put LLVM N's `llvm-objdump` and `llvm-mc` first
on the path, run `tests/test_decode_check.py` and `tests/test_decode_check_hook.py`, and run
`uv run python scripts/decode_check_survey.py`. The survey compiles the tracked C at the pipeline's
flag sets and should refuse nothing, then runs a random sweep of encodings, running each refused one
and 1,000 accepted ones on the CPU where the host can. The `decode-check-survey` workflow runs it on
ubuntu-latest for pushes to `decode-check*` branches. Change the constant only when both are clean.

## Finding labels

Comments and tests name the review that found a bug, for example "red team cert-3 T6" or
"review-borrow-f B4". The review notes themselves are not published. Each regression test's
docstring says what the bug was.

## Stack

- **Runtime**: Python 3.12, managed with [uv](https://docs.astral.sh/uv/)
- **Lifting**: [pypcode](https://github.com/angr/pypcode) (Ghidra SLEIGH / P-code)
- **Decompiler**: [Ghidra](https://ghidra-sre.org/) via [PyGhidra](https://github.com/NationalSecurityAgency/ghidra/tree/master/Ghidra/Features/PyGhidra)
- **Solver**: [Z3](https://github.com/Z3Prover/z3)
- **Emulation**: [Unicorn](https://www.unicorn-engine.org/)
- **Binary parsing**: [LIEF](https://lief.re/)
- **Toolchain**: [clang and lld](https://llvm.org/)
- **LLM**: [Anthropic SDK](https://github.com/anthropics/anthropic-sdk-python) with Claude

## Releasing

Publishing a GitHub release uploads the package to PyPI automatically
([`.github/workflows/publish.yml`](.github/workflows/publish.yml), PyPI trusted publishing, so no token):

1. Raise `version` in `pyproject.toml` (PyPI never takes the same version twice), commit and push to main.
2. Create a release whose tag is `v` plus that version, for example
   `gh release create v0.0.2 --target main --title "DrDoom 0.0.2" --notes "..."`.
3. The workflow checks that the tag matches the version, builds the wheel and sdist, installs the wheel and
   runs it, then uploads both. Only tags starting with `v` may publish (the `pypi` environment's rule).
