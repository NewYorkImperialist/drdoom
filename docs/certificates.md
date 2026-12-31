# Certificates

The `.smt2` files a proof leaves behind, how to re-check them without DrDoom, and why the rewriting they contain is safe.

[Back to the README](../README.md) · [All docs pages](index.md)

## Levels of checking

Each level checks more for you, and leaves less to trust:

| You run | It catches | You still trust |
|---|---|---|
| Nothing: read the verdict | Nothing on its own | All of DrDoom, Z3 and the [trusted base](trusted-base.md) |
| `z3 <name>.smt2`, expecting `unsat` | A wrong answer from DrDoom's own solver run on this query | That the query asks whether the two versions behave the same (DrDoom's lifting and symbolic execution), the normalisation step unless you also run `<name>.original.smt2` or the lemmas, Ghidra's instruction semantics, the assumptions A1-A18 |
| [`recheck.py`](../recheck/README.md) on the whole set | Every query and lemma block answered, files that don't belong together, a normalisation step that doesn't follow, a `report.json` that disagrees with the certificates, and (with `--code-a`, `--code-b`, `--source`) certificates that aren't about the code you have | That the files hold the question DrDoom asked about this code (an edited set can still pass, as below), Ghidra's instruction semantics, the assumptions A1-A18 |
| A second solver (`recheck.py` uses cvc5 when it is installed) | A bug in z3 itself | The same as the row above |

## The certificate files and the re-check

Each proof is exported as a standard SMT-LIB certificate (`.smt2`). You don't have
to trust DrDoom's own solver run: re-check any certificate with the
[z3](https://github.com/Z3Prover/z3) command-line program or another SMT-LIB solver
(so far certificates have been re-checked with z3 and with cvc5's Python API). A
re-check confirms the solver's answer to the query; that the query encodes "these two
behave the same" still rests on DrDoom's lifting and symbolic execution.

[`recheck/recheck.py`](../recheck/README.md) re-checks a whole certificate set
without DrDoom's code (it needs Python's standard library and z3, and uses cvc5 too if it
is installed): it runs every query and block, checks each file's shape and that the files
belong together, and for a DrDoom output folder checks that `report.json` agrees with the
certificates. The certificate's header holds the sha256 of the original function's bytes
(and of each of its cold parts), of the recompiled bytes and of the recovered C, so
`recheck.py --code-a`, `--code-b` and `--source` can tie it to the code it is about. In the
certificate each assumption is a named assertion (`assume_A3_RDI` and so on), and the one
unnamed assertion is the question. Where the proof places the C's own sections symbolically
(A16), `recheck.py` rebuilds that assumption from the header's `; A16` lines, and recomputes
those lines from DrDoom's build files: from certificate format 3 DrDoom copies them next to
the certificate as `<stem>.o` and `<stem>.own.elf` (before that, give them with `--object`).

A pass shows that the solvers give the answers the files claim. It doesn't show that the
files hold the question DrDoom asked about this code: a set someone edited to add an
assumption, to change the question or to rename its symbols still passes (recheck says so in
every run). From certificate format 3 the loop bound and the use of the recursion rule are
stated in the query as well as in header lines, so deleting those lines fails. The paths cut
at the bound are named by a defined symbol (`drdoom_cut_K<k>`). A BOUNDED claim about the
original also names the guard it rests on (`drdoom_cutB_K<k_b>` and `drdoom_within_K<K'>`),
and its `<name>.feasible.smt2` must ask for exactly that pair. A call of the function to itself
has symbols of its own (`self<k>_ret`, ...). A recursive call whose results the query never
reads leaves no such symbol, and then only the header line marks the rule. In a format-2 set
both are comment lines alone: deleting them (and the recursion file) turns BOUNDED into PROVEN
or makes a recursive proof look like an ordinary one, and recheck says so for such sets. Other
header lines are still comments that nothing in the query backs: the `; never returns` lines
(A12, A18), the floating-point lines (A13), the A17 lines and the `; ASSUMES` lines. Deleting
them from every file of a set passes; in an output folder, `report.json` catches deleted
`; ASSUMES` lines as long as it is unedited.

Before solving, DrDoom rewrites bit-vector arithmetic into a canonical linear form,
so two adder trees that compute the same sum in a different order become the same
term. Without this step, solvers often time out on proofs that are easy once
normalised. Normalisation means `<name>.smt2` is a rewritten query, so more files
sit next to it, and the rewriting is checked rather than taken on trust:

| File | What it is | Expected answer |
|---|---|---|
| `<name>.smt2` | The normalised query: is there an input where the two versions differ? | `unsat` |
| `<name>.original.smt2` | The same query before normalisation. | `unsat` (may be slow; this is why normalisation exists) |
| `<name>.lemmas.smt2` | One small lemma per rewrite, each in its own `(push)`/`(pop)` block. | `unsat` for every block |
| `<name>.link.smt2` | An instance of each lemma, its variables bound to terms of the query, from which every assertion of `<name>.smt2` follows from those of `<name>.original.smt2` (see below). | Not a query: `recheck.py` checks it |
| `<name>.assumptions.smt2` | The certificate's assumptions alone, named as in `<name>.smt2`. | `sat`: the assumptions don't contradict each other, so the `unsat` doesn't come for free |
| `<name>.feasible.smt2` | The queries a bound rests on, one block each. Written when unrolling cut paths at the loop bound but no input reaches them (the verdict is then PROVEN, and the header says `; UNROLLED:`), and for a BOUNDED claim about the original whose recovered C was cut at its own bound (no input within the bound reaches a cut path of the recovered C). From format 3 it carries the certificate's sha256 lines, and each block asks for exactly the paths the query names: `drdoom_cut_K<k>`, or for the BOUNDED guard the pair `drdoom_cutB_K<k_b>`, `drdoom_within_K<K'>`. | `unsat` for every block |
| `<name>.feasible.pruned.smt2` | Only for a loop that calls a function, when the stack-test rewrite changed something: each block of `<name>.feasible.smt2` with its loop-bound definitions written out and the stack tests dropped. A second way to prove the block: z3 answers the block itself, cvc5 does not. | `unsat` for every block |
| `<name>.feasible.link.smt2` | With the file above: for each of its blocks, instances of lemmas in `<name>.lemmas.smt2` from which the rewritten block follows from the block of `<name>.feasible.smt2`. | Not a query: `recheck.py` checks it |
| `<name>.recursion.smt2` | Only for a proof that treats recursive calls as calls of the original: the side conditions that makes necessary, and the stripping lemmas they rest on, one block each. It adds premises rather than standing in for the main query, so it is tied to the certificate by its header, code hashes and named assumptions. | `unsat` for every block |
| `<stem>.o`, `<stem>.own.elf` | From format 3, only for a proof that places the C's own sections symbolically (A16): the compiled C and the C linked with its sections moved, copied from DrDoom's build folder. The header's `; A16` lines hold their sha256, and `recheck.py` recomputes those lines from them. | Not queries: binary build files |
| `<name>.pairs.smt2` | Only when the whole query ran out of its work budget and was then proven one path pair at a time: the shared assumptions once, then one `(push)`/`(pop)` block per pair of paths (the parts of the query's final `or`, in order). A pair too hard to prove whole is proven one compared part at a time: one block per part, then one block asserting the pair and the negation of its parts' `or` (the parts cover the pair). | `unsat` for every block |

```bash
z3 clamp.smt2                         # unsat
z3 clamp.lemmas.smt2 | sort | uniq -c # "49 unsat", and nothing else
uv run python recheck/recheck.py examples/   # every file of every example
```

[`examples/`](../examples/) has real certificate sets to try this on.

In a loop that calls a function, DrDoom also drops, before solving, the tests of whether an address
is in the function's stack frame where the path's own conditions answer them (`src/drdoom/prune.py`).
Each such step is a lemma in `<name>.lemmas.smt2` like the others, instantiated in `<name>.link.smt2`.
The feasibility queries are rewritten the same way, into a file of their own: `recheck.py` counts a
feasibility block as `unsat` if a solver proves the block itself, or proves its rewritten form and the
link derives that form from the block and every lemma passed. It asks for the rewritten form first. A
rewritten file or link that is present and wrong (a missing partner, a step the link can't derive, other
assumptions, other code) fails the set even where the block itself is proven. A set without these two
files is checked as before.

Each lemma states one rewrite as an identity: an operator applied to its operands'
normal forms equals the normal form of the result. The values the rewrite treats as
opaque (memory loads, inputs, products of two unknowns) are replaced by fresh
variables, constrained only by the bit-range facts the rewrite relied on. Those
facts get their own lemmas. Abstracting values only makes a lemma stronger, so a
lemma that checks `unsat` holds whatever DrDoom got wrong.

Rewrites that change the width (`concat`, `zero_extend`, `extract`, shifts by a
constant) are split into smaller lemmas, because solvers are slow to relate long sums
at two different widths. A rule lemma states what the operator does, on fresh
variables only. Link lemmas relate each operand's normal form to the same sum
written at the result's width, and a last lemma is a linear identity at that one
width. Together they give the rewrite's identity.

If every lemma holds, induction over the formula shows that each term equals its
normal form. So the normalised query is `unsat` only if the original query is.
The induction is spelled out in `lemmas()` in `src/drdoom/equiv.py`. For each
certificate, `recheck.py` checks the step itself, without a solver: it rebuilds each
lemma instance in `<name>.link.smt2` from the lemma's own block in `<name>.lemmas.smt2`
and derives by congruence closure that every assertion of `<name>.smt2` follows from
those of `<name>.original.smt2` (first, z3 checks that each lemma instance has the value widths
its lemma declares).
