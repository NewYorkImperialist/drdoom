# recheck: re-check DrDoom's certificates without DrDoom

## In plain words

When DrDoom says a recovered C function is PROVEN (or BOUNDED), it means it asked a solver a
question: "is there any input where the original machine code and the recompiled C behave
differently?", and the solver said no (`unsat`). DrDoom saves each question as a file, a
*certificate* (`<name>.smt2`), so that you don't have to take its word for the answer.

`recheck.py` is the tool for taking it back to the solvers yourself. It does not use any of
DrDoom's code: it reads the files as plain text, gives them to the z3 solver (and to cvc5, a second,
independently written solver, if it is installed), and checks that every answer is the one DrDoom
claimed. For a DrDoom output folder it also checks that `report.json` and the certificates agree:
every PROVEN or BOUNDED function has its certificate, the certificate says the same thing as the
report (PROVEN or BOUNDED, the loop bound K, the assumptions it depends on), and the report carries
its signature.

What a pass means, and what it doesn't: a pass confirms the solvers' answers to the questions in
the files, that each companion file is tied to its certificate, that the assumptions are the ones
DrDoom states (recheck rebuilds the generic ones itself), and that the hashes match the files you
give. It does **not** show that the files are the ones DrDoom wrote, or that each question is about
the hashed code. Nothing in a certificate ties its question to the bytes: a question edited after
the fact, even replaced by `false`, passes with the genuine hashes in the header (a red team showed
it, finding C2). So a pass rests on two things recheck can't check:
that DrDoom translated the machine code and the C correctly (see "What 'equivalent' means" and the
trusted base in the top-level README), and that nobody edited the files since. Rechecking takes the
solver out of what you have to trust, not the translation, and not where the files came from.
recheck prints this at the end of every run. See "What a pass can't show" below for what would close
the gap.

## Usage

```bash
python3 recheck/recheck.py examples/            # every certificate set under a folder
python3 recheck/recheck.py drdoom-out/          # an output folder: also cross-checks report.json
python3 recheck/recheck.py drdoom-out/clamp.smt2  # one certificate (its companions are found)
```

It needs Python 3.10+ (standard library only) and z3. It looks for z3 in this order: `--z3 PATH`,
`z3` on PATH, the `z3` next to the Python running it (the `z3-solver` wheel's binary, e.g.
`uv run python recheck/recheck.py ...` in this repo), then `uv run z3`. If the `cvc5` Python
package can be imported (`pip install cvc5`; in this repo it is in the `dev` dependency group, so
`uv run python recheck/recheck.py ...` has it), every file is also checked with cvc5's Python
API. Each solver runs in its own process, so a stuck query is killed when its time is up.

| Option | Meaning |
|---|---|
| `--timeout S` | wall-clock seconds per query, for each solver (default 300) |
| `--block-timeout S` | wall-clock seconds per block of a lemma, pairs or recursion file (default 60) |
| `--no-cvc5` | z3 only |
| `--object FILE` | a placed certificate's build files (`<func>.o`, `<func>.own.elf`). Each file is used for the certificates whose header names its sha256 (so a folder of several placed certificates can be checked with the files of some of them) and its `; A16` lines are recomputed from it; a file no certificate names fails the run. `<stem>.o` and `<stem>.own.elf` next to a certificate (DrDoom copies them there from certificate format 3) are used without the option, and must match |
| `--originals` | also check `<name>.original.smt2`, the query before DrDoom's rewriting. Off by default because it can take z3 many minutes (that is why the rewriting exists). Naming one on the command line checks it anyway |
| `--allow-unsigned` | a `report.json` without `report_hmac` is a note instead of a failure |
| `--allow-legacy` | a format-1 certificate (written before named assumptions, code hashes and the link file) passes without them, with a note. A normalised certificate still needs its original |
| `--code-a FILE[@OFFSET]` | the original function's bytes, checked against the header's sha256: a file of exactly those bytes, or a binary and the function's file offset (the header gives the length). Given as BINARY@OFFSET of an ELF file, the read-only data the proof assumes (`assume_rodata_<address>`) is compared with the binary's bytes too |
| `--code-a-part FILE[@OFFSET]` | the bytes of one split-off cold part of the original function, checked against its `; sha256 A cold part` line; give it once per such line, in the header's order. Without it, the parts are read from the binary `--code-a BINARY@OFFSET` names, at the main part's offset plus the part's distance from it (true when both are in one segment); a `--code-a` file of the main part only then fails |
| `--code-b FILE[@OFFSET]` | the same for the recompiled function |
| `--source FILE` | the recovered C (`<name>.c`; drdoom's one-line comment at the top is skipped), checked against the header's sha256. In a folder with `report.json`, each function's `c_file` is checked this way without the option |
| `--jobs N` | z3 processes at once for lemma and pair blocks (default: up to 8) |
| `--z3 PATH` | the z3 program to use |

Timeouts are wall-clock time, so on a busy machine a query gets less solver time than the number
says: raise them if a run times out. The time shown for a lemma or pairs file is the sum over its
blocks.

It prints one row per file (with the verdict the report claims for it, if there is a report), then
any problems, and exits 0 only if everything passed. It exits 1 on
any `sat` where `unsat` was claimed, `unknown`, timeout, solver error, malformed file or report
mismatch, and 2 if it could not run (no z3, no certificates found).

## What it checks

**Each certificate set** (`<name>.smt2` and the companions next to it, see "Certificates" in the
top-level README):

- `<name>.smt2`: one query, must be `unsat` with z3 and with cvc5. From certificate format 2 (the
  `; drdoom certificate format 2` header line) its assumptions are asserted as
  `(assert (! ... :named assume_A3_RDI))` and so on, and exactly one assertion is unnamed: the question.
  The tool builds a query from the declarations and the named assumptions alone (from the original
  query, for a normalised certificate) and z3 must answer `sat`: assumptions that contradict each other
  would make every certificate `unsat` for no reason. **The assumptions are a closed list**: each name
  must be one DrDoom states (`equiv.named_assumptions`): `assume_A2_align`, `_low`, `_high`,
  `_image_<start>` (the stack window), `assume_A3_<argument register>` and, on x86-64,
  `..._return_address`, `assume_A5_DF` (x86-64), `assume_rodata_<address>`, `assume_A16_*` and
  `assume_cut_K<k>` (format 3, below). Any other name fails: one added `assume_A3_RDI_value` pinning an
  argument to 0 made `a + b` and `a ^ b` "equivalent" before. The generic ones are rebuilt from
  recheck's own constants (the stack window of 0x10000 bytes either side, the architecture's alignment
  and argument registers, DF = 0) and z3 must show each equal to the certificate's; an image's end and
  each read-only byte are read from the assertion (its address must be the one its name gives) and,
  with `--code-a BINARY@OFFSET`, each byte is compared with the binary. This pins the assumptions, not
  the question. The header must carry the sha256 of the original
  and the recompiled bytes; with `--code-a`, `--code-b` or `--source` (or a report's `c_file`) the files
  are hashed and must match. A format-1 certificate fails these checks unless `--allow-legacy`.
- Frame temporaries (assumption A19, in a certificate that mentions an `ftfloor_<n>` variable): the
  header's `; A19 floor` lines, the assertions `assume_A19_ftfloor_<n>` and the variables of the query
  must be the same set, each assertion must say exactly `ftfloor_<n> = -n`, no other assumption may
  mention one, and the header must carry the `; ASSUMES` line with recheck's own copy of A19's label.
  **Taken on trust**: that each floor is the right one for the code.
- The placement of the recompiled C's own sections (assumption A16, in a certificate that declares
  `own<k>_<section>_shift` variables): the header's `; A16` lines give each section's address, size
  and alignment, each relocation fit (its type, the sections it ties, the range of its offsets), the
  original's segments and the stack window. The tool rebuilds A16 from those lines and its own limits
  (user address space per architecture, the values lld accepts in each relocation type's field) and z3
  must show that the rebuilt A16 implies the `assume_A16_*` assertions: assertions narrowed below what
  the header states (say, every section pinned to DrDoom's own layout) fail. The placement variables
  must be exactly the header's sections, and no other assertion named `assume_*` may mention them.
  Of the `; A16` lines themselves, the tool checks what it can without the build: each alignment is a
  power of two of at most a page that divides the section's address, and the keep-out ranges and the
  stack window are exactly A2's (`assume_A2_image_*`, `assume_A2_low`, `assume_A2_high`, shown equal
  by z3). **Taken on trust** unless the build files are given: each section's address, size and kind,
  its alignment (DrDoom takes the least alignment of the object's input sections of that kind), and the
  relocation fits. The header carries the sha256 of the compiled C (`<func>.o`) and of the placement
  link (`<func>.own.elf`, the C linked with each section moved and its relocations kept), left in
  DrDoom's temporary build folder before format 3; `--object FILE` (once per file) checks a file
  against those lines and recomputes from it: the sections and fits from the placement link (they must
  be the header's exactly: each fit as its relocation type, the multiset of its signed sections and its
  offset range), the least alignment of each kind from the object (a larger claimed alignment fails).
  A fit line that names a section twice, or two sections of one sign, is no relocation's and fails with
  or without the build files. The note that the lines were taken as given stays unless the placement
  link was given and matched (the object alone gives only the alignments). From format 3 DrDoom copies
  both files next to the certificate (`<stem>.o`, `<stem>.own.elf`, listed in report.json), and recheck
  uses them without `--object`.
- `<name>.assumptions.smt2` (format 2): the assumptions alone, as drdoom exported them; must be `sat`
  with both solvers, and name the same assumptions as the certificate.
- `<name>.feasible.smt2` (format 2): the feasibility queries a verdict rests on, one block each, every
  one `unsat`. drdoom writes it when it cut paths at the loop bound but found that no input reaches them
  (the verdict is then PROVEN, and the header says `; UNROLLED: K=...` instead of `; BOUNDED:`). An
  UNROLLED header without this file is a failure, and each block's named assumptions must be the
  certificate's. Its first line must name the certificate's pair, the K in each block's title must be
  the header's UNROLLED K, and each block must mention, beyond its assumptions, a symbol of the query's
  question (a block of the assumptions and `false` fails). From format 3 the file also carries the
  certificate's sha256 lines (they must match; a format-3 file without them fails, whichever format line
  it carries), and each block asks exactly for the cut paths the query names (its one other assertion is
  `drdoom_cut_K<k>`, see "The loop bound"), or for a BOUNDED claim about the original exactly for the
  guard pair (below); in an older file that is taken as given, and recheck says so.
- `<name>.feasible.pruned.smt2` and `<name>.feasible.link.smt2` (only for a loop that calls a
  function): the feasibility blocks rewritten by drdoom's stack-test rewrite, and the lemma instances that
  derive each rewritten block from its block of `<name>.feasible.smt2`. A block counts as `unsat` for a
  solver that proves it, or that proves its rewritten form, asked first, when the link and every lemma
  pass. The rewritten block must declare no new symbol, assert the block's named assumptions (all but the
  loop-bound definitions) and one more assertion with no annotation; the files must come together, carry
  the certificate's pair and sha256 lines, and have one block and one link section per feasibility block,
  under the same titles. Anything wrong with them is a failure, also where the block itself is proven.
  Their rows in the table give the solvers' answers on the rewritten form; an answer other than `unsat`
  there is not a failure, as the block itself is then asked.
- **The loop bound.** A BOUNDED certificate's query leaves the paths past K out, so nothing in an older
  query shows it: deleting the `; BOUNDED:` lines turned BOUNDED (K=8) into PROVEN. From certificate
  format 3 the query names those paths: `(declare-fun drdoom_cut_K<k> () Bool)` and the assumption
  `(assert (! (= drdoom_cut_K<k> <the cut paths' conditions>) :named assume_cut_K<k>))`, a definition of
  a fresh symbol that adds no fact. The header's K must then be the query's, a query that names cut
  paths under a header with no bound fails, and a format-3 header bound without one fails. For a
  format-2 certificate the tool says plainly that the bound (or its absence) is read from the header
  comment alone. **The guard.** A BOUNDED(K') claim is about the original's trip counts. Where the
  recovered C was cut at its own bound k_b, it rests on `<name>.feasible.smt2` showing that no input on
  which the original stays within K' reaches a cut path of the recovered C. From format 3 the query
  names that guard's two parts the same way: `assume_cutB_K<k_b>` defines `drdoom_cutB_K<k_b>` (the
  recovered C's cut paths) and `assume_within_K<K'>` defines `drdoom_within_K<K'>` (the original's paths
  within K'). The header's K' must be the `within` K (and not above the cut K), its `; Paths past K=k
  are left out (the recovered C's past K=k_b).` line must give the query's cut K and the `cutB` K, a
  query with the guard needs the header line that points at the feasibility file, half a guard fails,
  and each feasibility block must ask exactly `drdoom_cutB_K<k_b>` and `drdoom_within_K<K'>`. What the
  names can't show is that the `within` term is the original's paths within K': renaming the symbols
  and the header's K together is an edit of the question, as above.
- `<name>.link.smt2` (format 2, normalised certificates): ties the normalised query to the original.
  It holds an instance of each lemma: the lemma's variables bound (`let`) to terms of the query, with the
  normaliser's leaves named by zero-argument `define-fun`s. The tool rebuilds each instance from those
  bindings and the lemma's own block in `<name>.lemmas.smt2` (never the lemma text in the link file),
  then derives by congruence closure (equalities, function congruence, the propositional identities, and
  the instances as Horn clauses) that every assertion of `<name>.smt2` follows from those of
  `<name>.original.smt2`. Then a model of the original is a model of the normalised query, and the
  normalised query being `unsat` shows the original is. Sound because every instance of a valid lemma is
  valid, a definition only names a term, and nothing in the link file can add a fact: a wrong or missing
  rewrite leaves some normalised assertion underived. An instance is an instance only at the sorts the
  lemma declares (1-bit xor is 1-bit addition, 32-bit xor is not, and the congruence closure ignores
  sorts), so z3 first reads a script of the queries' declarations, the link's definitions as typed, each
  assertion of both queries, and each binding as a definition typed with the lemma's sort of its
  variable: any sort error fails the link. A lemma that declares a function of arguments is refused
  (operators are read by name, so it would stand for any same-named function of the query). Before
  this, a forged 1-bit lemma bound to 32-bit terms linked `a + b` to the genuine `a ^ b` query. This is done in recheck.py itself (a few hundred
  lines), not by a solver: z3's own rewriting (it splits an OR of concatenations, for one) breaks the term
  structure the argument follows, and the combined query is as hard as the original. A normalised
  certificate whose original is missing fails; one without a link file fails unless `--originals` shows
  the original `unsat` itself (or `--allow-legacy`, for format 1).
- `<name>.lemmas.smt2`: each `(push)`/`(pop)` block is run on its own, in a fresh solver, and must
  be `unsat`. The tool also checks the file's shape: the lemma count in its header equals the number
  of blocks, there are as many `(check-sat)` commands as blocks, no command sits outside a block, and
  the header names the same two functions as the certificate. If the certificate's header says it
  was normalised but the lemma file is missing, that is a failure. A block with an annotation
  (`(! ...)`, such as `:named`) is refused: it gives a name a value for a solver that the link check
  would not see. (drdoom's own `equiv.check_lemmas`
  checks the same shape.)
- `<name>.pairs.smt2` (only for proofs that were split one path pair at a time): every block
  must be `unsat`, and a link query (main query AND NOT (shared assumptions AND some block)) must be
  `unsat` with z3, so the blocks really cover the main query. When that holds, the main query itself
  may time out without failing. A pair too hard to prove whole comes as one block per compared part
  (`; pair i part j`) plus one (`; pair i covered by its parts`) asserting the pair and the negation of
  its parts' `or`. The tool checks the shape: the header's path-pair count equals the number of distinct
  pairs, numbered from 0; each pair has either one whole block, or part blocks numbered from 0 and
  exactly one cover block whose `or` names as many parts as there are part blocks. The file's prelude
  must be its `set-logic`, then exactly the certificate's declarations and then its assumptions
  (compared as parsed terms), so a block can't be unsat for a reason the main query doesn't have.
- `<name>.recursion.smt2` (only for a proof that treats a function's calls to itself as calls of the
  original, assumption A15 in `src/drdoom/equiv.py`): the side conditions of that induction rule, one
  block each, every one `unsat`. The blocks come in two kinds. A `; stripping lemma i` block shows that
  one test on the stack pointer is false wherever the assumptions and the condition of one path of the
  original hold: drdoom replaces such tests by false in that path's terms before it asks the dependence
  query (`equiv._without_stack_tests`), so the file carries one lemma for every test it replaced. A
  `; side condition i` block is one query of the rule itself (the original returns with its stack pointer
  and callee-saved registers restored; its behaviour depends on its declared arguments alone, the
  dependence query (D) of the recursion rule), with the comment before it saying what its
  `unsat` rules out. Each block is a feasibility-file block: it declares its own symbols, asserts the
  certificate's assumptions first, named as there, and ends in one `(check-sat)`; the prelude is only
  `set-logic`. The tool checks the shape: the header line `; N queries: S stripping lemmas and Q side
  conditions` must give the blocks the file has, numbered from 0 in order. A certificate whose header
  says `; Recursive calls: proven by induction` fails without this file, and an older drdoom's file
  (one `check-sat-assuming` per query, no stripping lemmas) fails. **Tied to the certificate, with no
  link query:** unlike a pairs file, this file does not stand in for the main query; it holds further
  premises the proof rests on, about the paths of the original, which a re-checker can't rebuild
  without running drdoom's translation of the code (just as it can't rebuild the main query). So there
  is nothing for a link query to compare. What ties the file to its certificate instead: its first line
  names the same two functions, its sha256 lines for the original and recompiled bytes (and cold parts)
  are the certificate's, and every block's named assumptions are exactly the certificate's (the
  original query's, for a normalised certificate), and each block mentions, beyond its assumptions, a
  symbol of the original query's question (up to the second activation's `__2` renaming): a block cut
  down to the assumptions and `false` fails. That is a loose tie: a tighter one (every assertion built
  from subterms of the question) rejects genuine sets, because the recursion check's path terms are not
  always the question's (fact on arm64). What this can't show: that the file has a lemma for every test
  drdoom replaced and a side condition for every query it asked; a block dropped with the header's
  counts edited to match passes, and so does a vacuous block that mentions a symbol. The counts guard
  against a truncated or hand-trimmed file, not against a wrong drdoom, which the translation is trusted
  for anyway. **The rule itself:** in a format-2 query a call of the function to itself looks like any
  other call (`call0_ret`, `call0_mem`), so the induction is marked by the header line alone, and
  deleting it with the recursion file leaves an ordinary-looking proof; recheck says so. From format 3
  such a call's results are named `self<k>_ret`, `self<k>_mem` and so on, and a query that declares
  them needs the header line and the recursion file. DrDoom keys these symbols by the call's kind and
  index, so a self-call gets its own name even where an ordinary call on another path has the same
  index. A self-call whose results the query never reads leaves no symbol, so for such a proof the
  header line is still the only mark.
- **What a solver is given.** The tool never hands a solver a file as it stands. It parses every command
  and runs only the ones allowed where they stand: in a lemma, pairs, feasibility or recursion block only
  `assert` (and, in lemma, feasibility and recursion blocks, `declare-fun`/`declare-const`) and one final
  `(check-sat)`; in a whole query only `set-logic`, `(set-info :status ...)`, declarations, `assert` and
  one final `(check-sat)`. Anything else (`echo`, `exit`, `reset`, `set-option`, other `set-info`,
  `check-sat-assuming`, `define-fun`, a command written `( assert ...)`, a string literal) is a failure,
  and is left out of what the solver runs. The link queries are built from the same parsed commands. An
  answer counts only if it is the solver's whole output, one line per `(check-sat)`: any other output is
  a failure. **Labels** are accepted only as DrDoom writes them: `(assert (! TERM :named assume_...))`
  at the top of a command, with no annotation inside `TERM`, each label once per script that a solver
  runs and never mentioned anywhere else; a link or lemma file may not mention a label of the queries.
  A solver reads a label as a name for its term, the link check as a free name, so any other use could
  mean one thing to the solvers and another to the link.
- `<name>.original.smt2`: solved only with `--originals`. Its header (bound, ASSUMES lines, and the
  `; never returns (A12)` and `(A18)` lines) must match the certificate's. It must exist whenever the
  certificate's header says the query was normalised.
- **Calls that never return.** A path may end at a call that never returns. The header says why, one
  `; never returns (A12): ...` line per piece of code DrDoom judged by its instructions, and one
  `; never returns (A18): <name>: ...` line per library function (`abort`, `exit`, ...) taken by its
  name alone. These are comments, not part of the query, and A18 has no label (no `; ASSUMES` line), so
  the tool lists A18's functions in a note on the certificate. Deleting the lines from both queries is
  not caught (the query doesn't show where a path ends); deleting them from one is.

**A folder with `report.json`** (DrDoom's output): every function whose verdict is PROVEN, BOUNDED or
an `_ASSUMING` form has a certificate file (looked up as written, else by name in the report's
folder) and the companions the report lists. For each, the certificate header must agree with the
report's verdict as DrDoom shows it (e.g. `BOUNDED (K=8)`, `PROVEN (assumes return type int)`), the
header's `; A = original <name> @ <entry>` must be the function's entry address and name (else a report
can say one function is proven while pointing at another's genuine certificate), and
a `; BOUNDED:` line exactly for BOUNDED verdicts, the same K, `; ASSUMES` lines exactly for the
`_ASSUMING` verdicts, each named assumption backed by one of those lines, the label consistent with
the assumptions, and the `; recompiled with:` line matching the report's compiler and flags. The
report's `counts` must match its functions, and `report_hmac` must be present. The HMAC is not
verified: it needs the key on the machine that wrote the report. Certificates in the folder that the
report doesn't mention are listed as notes and checked on their own.

**A folder with `verdict.json`** (the `examples/` layout): the answer each file should give comes
from its `files` entry (`sat` for the counterexample query), and the verdict and bound are checked
against the certificate header the same way. Those answers must fit the verdict: a PROVEN or BOUNDED
verdict may list no file as `sat` but the assumptions, a COUNTEREXAMPLE verdict needs its query
listed as `sat`, and any other verdict is a failure.

**Not readable by cvc5.** Some queries use z3-only extensions (for floating point,
`fp.to_ieee_bv`; for division by a variable, `bvudiv_i`, `bvsdiv_i`, `bvurem_i`, `bvsrem_i` and
`bvsmod_i`). cvc5 refuses to parse those. That is listed separately and is not a failure, as
long as z3 answers as claimed. A file cvc5 cannot read for any other reason is a failure. A file that declares a logic without floating point but uses
floating-point terms is a failure, because z3 rejects it too. Constant arrays (`(as const (Array
...))`, which placed certificates use for the C's own read-only sections) are read: cvc5 runs with
its `arrays-exp` option.

**A `sat` claim that cvc5 can't decide in time.** A counterexample query can be easy for z3 and
slow for cvc5's own search. When a file claimed `sat` gets `sat` from z3 and only a timeout or
`unknown` from cvc5, recheck asks cvc5 again with every declared constant pinned to z3's value
(`(assert (= x v))` for each). Pinning only adds assertions, so a `sat` from cvc5 then shows by
itself that the query is satisfiable; z3's values are a hint, and wrong ones leave the file failed.
The file's notes say when this happened.

## What a pass can't show, and what would close the gap

A pass doesn't show that the files are DrDoom's, or that a query's question is about the hashed code
(see "In plain words"). recheck checks what it can from the files alone: the companions' ties, the
assumptions' names and generic terms, the bound and the self-calls the query names (format 3). It
can't check the question, the A16 lines without the build files, an image's end or the read-only
bytes without the binary. Two ways to close the gap, neither built:

- **A rebuild mode in DrDoom** (`drdoom recheck --rebuild`, not part of recheck.py since it needs
  DrDoom): re-derive the query set from the hashed original bytes, the recovered C and the recorded
  flags, and compare it with the files, as parsed terms or byte for byte (proofs are deterministic:
  `equiv.clear_caches`). Then a third party trusts DrDoom's translation, as the trusted base says,
  and not the files.
- **A signature over the set**: a public-key signature over the sha256 of every file of the set
  (instead of, or with, the local-key HMAC of report.json, which a third party can't verify), so a
  recipient can at least tell that the files are the ones the signer's DrDoom wrote.

## Results on `examples/` in format 3 (2026-12-25)

`examples/` regenerated with `examples/generate.py` on branch cert-3 (offline, the recorded C). z3 5.5.0
(the `z3-solver` wheel) and cvc5 1.5.0 (Python API), without `--allow-legacy`: all 14 checked files pass
with both solvers: the 3 certificates are `unsat`, the 3 lemma files are `unsat` in every block (49, 167
and 129 blocks), the 3 link files follow by congruence, the 3 assumptions files are `sat`, the
counterexample query is `sat`, and `str_len.feasible.smt2`, the guard of its BOUNDED (K=8) claim, is
`unsat`: its one block asks exactly for `drdoom_cutB_K8` and `drdoom_within_K8`, which the query defines,
and it carries the certificate's sha256 lines. The three proofs are placed (A16), and their `<name>.o`
and `<name>.own.elf` next to them were used without `--object`: the `; A16` lines were recomputed and
match, so the "taken as given" note is gone. With `--originals`, the `clamp` and `str_len` originals are
`unsat` in well under a second (`header_sum.original.smt2` times out at 20 s, as before). With
`--source` and `--code-a` (the `original_bytes` of `verdict.json`), each certificate's sha256 lines
match its `.c` and the original bytes.

## Results on `examples/` in format 2 (2026-12-24)

`examples/` regenerated with `examples/generate.py` (now through `pipeline.run` with the offline stand-ins
of `tests/fakes.py`). z3 5.5.0 (the `z3-solver` wheel) and cvc5 1.5.0 (Python API), without
`--allow-legacy`: all 13 checked files pass with both solvers: the 3 certificates are `unsat`, the 3
lemma files are `unsat` in every block (46, 164 and 126 blocks), the 3 link files follow by congruence,
the 3 assumptions files are `sat`, and the counterexample query is `sat`. With `--originals`, the `clamp`
and `str_len` originals are `unsat` in well under a second. With `--source` and `--code-a` (the
`original_bytes` of `verdict.json`), each certificate's sha256 lines match its `.c` and the original
bytes. `header_sum` is now PROVEN_ASSUMING (its header has the `; ASSUMES` lines for the vector result
registers), and the verdict check agrees.
