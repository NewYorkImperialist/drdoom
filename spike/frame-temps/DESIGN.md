# Proving functions whose compiler temporaries differ (assumption A19)

## In plain words

When your function calls another one, the prover checks that both versions (the original machine code and the
recompiled C) show the callee the same thing. That includes the function's own scratch space on the stack. Two
compilers, or two spellings of the same C, often leave different leftovers in that scratch space: a temporary
value, a spill slot, padding. No sensible callee ever looks there, yet the prover rejected correct C over it.

The new rule: if the function has only told callees about memory from some address upwards, the scratch space
**below** that address is treated as private. The prover then does not compare it, and assumes the callee
neither reads nor writes it.

This is an assumption, not a fact, so:

- a result that uses it is never plain `PROVEN`; the pipeline reports `PROVEN_ASSUMING` with the text of the
  assumption, and the certificate carries it;
- `recheck/recheck.py` fails a certificate whose header and query disagree about what was left out;
- before using it, DrDoom scans the callee's machine code for reads or writes below a pointer it is given, and
  refuses the assumption if it sees one. The scan can miss things (see "Not covered").

## The assumption

The full text is A19 in the list at the top of `src/drdoom/equiv.py`. At a call that can see the caller's frame:

- **Floor**: the lowest offset (from the stack pointer at function entry) of any frame address the function has
  handed out by that call: passed to this or an earlier call (argument registers at full width, x8, the static
  chain register, stack arguments), or stored anywhere by the function before it (overwritten stores count).
- **What callees do**: they neither read nor write a byte of the caller's live frame below the floor, except
  their stack arguments (the declared slots, which they may also write, and the bytes A11 says they read).
- **Left out at the call**: the bytes of the live frame below the floor that are not stack-argument bytes.
- **After the call**: each version keeps its own value in those bytes. Everything else is as before (A7: the
  callee leaves the same bytes in both versions).
- **Escapes**: a frame address stored in the frame lowers the floor. One stored outside the frame (a global,
  the heap) is refused, as before. One given to an earlier call still counts at later calls, because the
  callee may have kept it. So the floor never rises along a path.
- **Nothing is left out** when no pointer into the frame has been handed out; when a stored stack-derived value
  has no known offset; on a path with a signed return address in the frame; and at and after a call to code
  seen to reach below one of its argument registers.
- **Both versions must have the same floor** (and the same declared stack slots) at each call, else the verdict
  is `UNSUPPORTED`.

The label:

> callees neither read nor write this function's stack frame below the lowest frame address it has handed out
> by that call, their stack arguments excepted (assumption A19; wrong for a callee that reaches below a pointer
> it is given, walks the stack, or makes such an address itself)

### Why it also says "nor write"

The testing-side rule (commits ac6c7f3, 6ba4647, 567e42d) only skips a comparison. A proof cannot stop there.
The prover models what a callee leaves in the frame as one set of bytes **shared by both versions**. That is
right only because the bytes were compared first. Skip the comparison and keep the sharing, and a function that
stores 7 against 8 in a temporary, calls, then reads the temporary back would be "proven" equal. So below the
floor each version must keep its own value, which needs the callee not to write there.
`test_a_temporary_read_back_after_the_call_is_compared` covers this.

The existing `frame_temp_blind` re-prove still shares those bytes. It is only used to search for a second
difference, never as a proof, but it can miss a read-back difference (testing still runs after it).

## Soundness argument

Claim: every pair the old rule rejects and the new rule accepts differs only in bytes that, under A19, no
callee can read.

1. The new rule changes two things only: the comparisons of frame bytes below the floor (outside the
   stack-argument slots) at a call, and the contents of those bytes after the call.
2. Comparisons. A dropped byte is below the floor and is no stack argument. By A19 the callee does not read it.
   Every other byte, and every other observable (arguments, memory outside the stack window, registers), is
   still compared. So the callee's observable inputs are equal in the two versions, and A4 (a callee is a
   function of what it can observe) still gives both versions the same results and the same writes.
3. After the call. By A19 the callee wrote nothing below the floor (bar declared argument slots), so the
   model's "each version keeps its own value" is what the machine does. Above the floor the callee wrote the
   same bytes in both, as before.
4. Later calls. The floor never rises, so a byte that differs and is later handed out (or lies above a pointer
   handed out earlier) is compared at that later call with its current value.
5. The function's own later reads of a dropped byte get its own version's value, so any effect on the return
   value, memory or a later argument is still compared.

So a pair accepted only under A19 has executions that agree in everything observable except frame bytes below
the floor at calls, which A19 says no callee reads, and which die when the function returns.

Step 2 needs both versions to use one floor. With different floors, one version's model could say "the callee
wrote here" and the other's "it did not", which no real callee does. That is why unequal floors are
`UNSUPPORTED` rather than merged.

The argument is only as good as A19. It is not proved about any callee.

## Implementation

- `symex.py`: `_frame_floor` computes the floor per call (`CallEvent.ft`); `Memory` keeps the version's own
  bytes below it after the call.
- `equiv.py`: A19 text and label; the comparison of a dropped byte is written as `x >= ftfloor_<n> and differs`,
  and the certificate defines `ftfloor_<n>` in an assertion named `assume_A19_ftfloor_<n>`.
- `belowptr.py` (new): the callee scan.
- `verify.py`: `Pair.prove(frame_temps=True)`.
- `pipeline.py`: tried only after a counterexample that differs in frame temporaries alone, and taken only if
  random testing (which leaves those bytes out) agrees. Otherwise the old behaviour: re-prove, then labelled
  testing. No other result changes.
- `recheck.py`: the header's `; A19 floor` lines, the definitions and the symbols in the query must be the same
  set; each definition must say that number; the `ASSUMES` line must be recheck's own copy of the label; no
  other assumption may mention a floor.

## Covered and not covered

Covered: a temporary or padding difference below every pointer handed out, at one call or several, on x86-64
(tests) and aarch64-elf (a manual run of the spill-slot and reads-below pairs).

Still a counterexample or UNSUPPORTED (on purpose): differences at or above the floor; a temporary in a slot
A11 treats as a possible stack argument (a callee not known to ignore that area, which is typically an imported
function: binary callees are usually cleared by `stackreads.py`, imports are not); different frame sizes or
saved-register layouts (unchanged); versions that hand out different lowest addresses.

Not covered, and where the assumption can be wrong:

- The callee scan is a search for counterexamples, not a proof. It does not follow indirect calls or jumps
  (so imported functions are not scanned at all), pointers loaded from memory, pointers returned by a further
  call, or pointers passed on the stack. It treats `p[i]` with unknown `i` as staying at or above `p`.
- A callee that walks the stack (backtrace, conservative garbage collector) breaks the assumption.
- A frame address the function builds from something a callee returned, below the floor, and hands out again.

recheck does not re-derive the floor values from the machine code. As with the rest of a certificate's question,
they are trusted to have come from DrDoom: an edit that changes header and definition together is not caught.

Not tried: the real zlib `deflate_stored` and `h3_st_inventory_dir` cases that motivated this. Whether they now
prove depends on the two limits above (stack-argument slots, equal floors) and is unknown until run.

Left for you: `README.md` and `docs/` still say the numbered assumptions are A1-A18 (this branch adds A19).

## Test results

On x86-64 Linux with LLVM 23.1.8:

- 62 prover, equivalence, recheck, certificate, replay and pipeline test files (the new one included):
  1399 passed, 142 skipped, 0 failed.
- `tests/test_frame_temps_proof.py` and `tests/test_prover_frame_temps.py` (part of the above): 29 passed.
- `python recheck/recheck.py examples`: 70 ok, 0 failed, 15 skipped, 2 not readable by cvc5.
- Not run: the rest of `tests/` (CLI, MCP, setup and so on), and Mach-O tests, which need macOS.

Two tests in `tests/test_prover_frame_temps.py` changed: the pipeline now proves their spill-slot pair, so they
switch that proof off to keep covering the labelled-testing fallback.
