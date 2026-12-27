# Backdoor: does the shipped binary match its published source?

**We planted this backdoor ourselves, for this demo.** The function is a teaching example and the
backdoor is harmless: all the function does is return 1 ("access granted") or 0 ("denied").

## In plain words

A small login function, `check_token`, decides whether a session token is valid for a user. Its
published source, [`source/login.c`](source/login.c), looks clean: it computes the token the server
would have issued to that user and compares.

We then built a second binary, the "shipped" one, from
[`source/login-shipped.c`](source/login-shipped.c): the same source plus a few lines that accept a
master password, `letmein!`, for every user. Only a hash of the password is in that code, so looking
for strings or constants in the binary won't find it. So this is a binary that differs from its
published source, and someone reading the published source sees nothing wrong. The question is the
one you would ask about any program you didn't build yourself: is the binary really that source?

- **Random testing found nothing.** DrDoom's own random testing ran the shipped binary and the
  published source side by side on 2,000 inputs: random numbers, edge values like 0 and -1, small
  numbers, and constants taken from the code. All 2,000 runs gave the same answer from both versions.
  The password is one 64-bit value out of 2^64 (about 18 billion billion), so random inputs
  practically never hit it.
- **DrDoom found the password in about 2 to 3 seconds.** Given the published source as the C to check,
  DrDoom asked the solver whether any input makes the shipped binary and the source disagree. The
  answer was COUNTEREXAMPLE, and the input it found was the token `0x216e69656d74656c`: the eight
  bytes of `letmein!`. DrDoom then ran both versions on that input in its emulator: the shipped
  binary returns 1 (granted), the published source returns 0. On this Mac we also called the arm64
  binaries directly: the shipped one let two different users in with that password, and the honest
  one turned both away.
- **On the honest build, DrDoom proved that binary and source match.** Checked against the binary
  built from the published source, DrDoom says PROVEN: for every user id and every token, the
  machine code and the source give the same answer, under DrDoom's
  [stated assumptions](../../README.md#what-a-proof-rests-on-trusted-base-and-assumptions). It also
  writes a certificate, a file anyone can re-check with the z3 solver, which prints `unsat`.

The use case: you have the source a vendor published and the binary they ship, and you want to
know whether the binary is that source, function by function.

### Reproduce it

From a checkout (no Ghidra needed):

```sh
uv run python examples/backdoor/demo.py      # the whole demo, live, in about a minute
```

It builds both binaries for both targets, runs everything above and prints the times. It needs
clang and ld.lld, plus macOS with Xcode for the arm64 half (on Linux it runs the x86-64 half). To check
the files in this folder instead, with nothing but z3 (or `uv run z3` in a checkout):

```sh
z3 examples/backdoor/honest-x86_64/check_token.smt2                                    # unsat: proven equal
z3 -model examples/backdoor/shipped-x86_64/check_token.query.smt2 | grep -A1 'define-fun in_RSI '  # the password
```

The second command prints the model's value of `in_RSI`, `#x216e69656d74656c`. Read as
little-endian bytes, that is `letmein!`
(`python3 -c "print(bytes.fromhex('216e69656d74656c')[::-1])"`).

### Times measured on this machine

An M1 MacBook Pro with 8 GB of RAM, macOS 15.6, with other jobs running. The ranges are over six
runs of `demo.py`:

| | x86-64 ELF | arm64 Mach-O |
|---|---|---|
| Finding the password (the proof step, which ends in COUNTEREXAMPLE) | 1.8 to 3.0 s | 1.8 to 3.3 s |
| DrDoom's whole check of the shipped binary (recompiling the C, proof, replay) | 3.1 to 4.9 s | 6.8 to 11.3 s |
| Random testing alone, 2,000 runs: no difference in any run | 9.5 to 16.5 s | 5.2 to 9.4 s |
| Proving the honest build (the proof step) | 0.8 to 1.7 s | 0.6 to 1.0 s |
| DrDoom's whole check of the honest build (with its 200-run cross-check) | 5.0 to 10.1 s | 4.7 to 9.9 s |

### What this shows, and what it doesn't

- It shows a binary that differs from its published source, found together with the input that
  triggers the difference, and a proof of equality when the binary and source don't differ.
- We planted the backdoor and knew which function to check. DrDoom checks one function at a time
  against C you give it; here the C was the published source of that function. A real binary has
  many functions, and DrDoom's limits apply to each (loops are proven up to a bound, some code is
  not supported; see [Known gaps](../../docs/known-gaps.md)).
- We don't claim DrDoom would have caught the xz backdoor, or any other real backdoor or incident.
  This is a demo on a function we wrote.
- If you can rebuild a binary byte for byte from its source (a reproducible build), comparing bytes
  already tells you whether they differ. DrDoom doesn't need identical bytes: on arm64 here, the
  honest binary and DrDoom's own recompile of the source are different bytes (the two `sha256` lines
  in [`honest-arm64/check_token.smt2`](honest-arm64/check_token.smt2)), and the proof still goes
  through. When they do differ in behaviour, it gives you the input.

### Why the password is hashed

We first planted it as a plain comparison, `if (token == 0x216e69656d74656c) return 1;`. DrDoom's
random testing found that one by itself, at run 26 on x86-64 and run 3 on arm64, because it also
tries constants it finds in the code, and the password was one of them. With only a hash in the
code, the password isn't among those constants, and 2,000 runs found nothing. The proof finds it
either way, in about the same time.

## Details

| Path | What it is |
|---|---|
| [`source/login.c`](source/login.c) | The published source. It is also the "recovered C" every check here uses. |
| [`source/login-shipped.c`](source/login-shipped.c) | The published source plus the planted lines (`diff source/login.c source/login-shipped.c`). |
| `honest-x86_64/`, `honest-arm64/` | The pipeline's files for the binary built from `login.c`: PROVEN, with the certificate `check_token.smt2` and its companions, as in [`clamp`](../clamp/). |
| `shipped-x86_64/`, `shipped-arm64/` | The pipeline's files for the binary built from `login-shipped.c`: COUNTEREXAMPLE, with the prover's query `check_token.query.smt2` (`sat`), as in [`clamp-counterexample`](../clamp-counterexample/). |
| [`demo.py`](demo.py) | The live demo. It writes only to a temporary folder. |

The four folders come from [`examples/generate.py`](../generate.py), the script that builds every
example, and they go through the same pipeline (`pipeline.run`). The originals are built the way
DrDoom's tests build real targets (`build.build_original`, clang `-O2`): a static x86-64 ELF and an
arm64 Mach-O dylib. In place of the model, the published source is handed to the pipeline as its
only answer, and in place of Ghidra it gets the unstripped build's symbols. See
[`examples/README.md`](../README.md#rebuilding). Each `verdict.json` holds what the other examples
record. The shipped ones add `random_testing`: DrDoom's random testing alone (`verify.Pair.fuzz`,
the differential testing the pipeline falls back on when it has no proof), 2,000 runs on the same
pair with its default seed: `"runs": 2000, "conclusive": 2000, "failure": null`.

`uv run python examples/generate.py` rebuilds every example (about 1.5 minutes here), and
`uv run python examples/generate.py backdoor` rebuilds only these four folders. The solver's term
names in the `.smt2` files (`?x63261` and the like) depend on what ran earlier in the same process,
so the checked-in files are from a full run; a run of only `backdoor` gives the same answers under
other names. `tests/test_examples.py` re-checks these certificates and queries with z3, and
`tests/test_backdoor_example.py` checks what this page says about them. It also runs the pipeline
again on a freshly built shipped x86-64 binary, which has to find the password.

Some things to know when reading the files:

- In `verdict.json`, `arguments` shows each argument register at its declared width, as a signed
  number and in hex. For example, `"RDI = -49569 (0xffff3e5f)"` is user id 4294917727. The user id
  is whatever the solver picked (any user works) and may change when the folder is regenerated.
  The token can't change: it is the only value that passes the planted check.
- `replay` is the emulator's run of both versions on that input: `return value: original 0x1,
  recovered 0x0`. Here "original" means the shipped binary and "recovered" means the published source.
- The certificates were made with z3 5.5.0 (through its Python package). The `z3` command on this
  machine is 5.1.0 and gives the same answers. `uv run python spike/recheck/recheck.py examples/backdoor`
  re-checks every file here with z3 and cvc5.
- The native check in `demo.py` loads the arm64 dylibs with ctypes and calls `check_token`. It runs
  only on an arm64 Mac. An x86-64 Linux ELF can't run on a Mac, so for that target the emulator
  replay is the only run, and the demo says so.
