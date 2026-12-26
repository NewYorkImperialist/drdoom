# Known gaps

The ways a PROVEN verdict can still be wrong that are known and not yet closed, as of December 2026.

[Back to the README](../README.md) · [All docs pages](index.md)

> **Known gaps (December 2026).** An internal audit and five independent reviews found
> more than 30 ways the prover could say PROVEN when the two versions differ. Each one
> has a regression test and is now fixed or ends as "not supported" (tested only).
> These are still open:
>
> - Crashes on bad pointers are not modelled (see the memory assumption in [Trusted base and assumptions](trusted-base.md)).
> - A store that writes back the value already there (`*p = *p`), into memory that is
>   read-only only on some systems, can be PROVEN equal to no store.
> - On x86-64, Ghidra's instruction semantics never update the AF flag (the "auxiliary
>   carry" flag, a carry out of the low 4 bits, which C code never asks for), so code
>   that reads it with `lahf` sees a stale value, and two functions that differ only in
>   the AF they read can be PROVEN equal (`tests/test_liftfuzz_findings.py` keeps this
>   as an expected failure).
> - A result of 9-16 bytes comes back in two registers; when the recovered C declares 8
>   bytes or less, Ghidra's prototype doesn't say the result is wider, and no caller in the
>   binary reads the second register, a difference in the second register goes unseen (see
>   [What "equivalent" means](equivalence.md)).
> - Ghidra and the processor can read the same bytes as different instructions. Every proof
>   checks Ghidra's decoding against LLVM's disassembler and refuses code the two read
>   differently, plus prefix patterns where both print the same thing but Ghidra and the
>   processor differ (a doubled operand-size prefix, the 0x67 address-size prefix, prefixes in
>   front of a VEX or EVEX instruction); such a function ends UNKNOWN. An encoding that both
>   Ghidra and LLVM accept as an ordinary instruction but the processor rejects is still lifted
>   as one, so code like that can be PROVEN equal to C that behaves differently.
> - The recursion rule (see [Recursive functions](verdicts.md#recursive-functions)) applies only to
>   direct calls of the function's own entry. A call of its own entry through a pointer the
>   prover can work out (a constant, or one read from a constant table) is refused, but one
>   through a pointer passed in or loaded from writable memory is compared as if the call
>   went to another function, which gets the same result for the same arguments, a rule
>   that is not sound for a call of the function itself: such a function can be PROVEN
>   equal to one that differs at depth (through its stack addresses, say).
> - On Apple arm64, a call to a variadic function passes its variadic arguments on the stack.
>   Where neither the recovered C nor Ghidra's prototype says the callee is variadic (a call
>   through a function pointer, say) and the original leaves its last argument register unset,
>   those arguments are left out with the "stack" label, which names this case; calls known to
>   be variadic are not proven.
> - A number in the recovered C can equal the address of something in the original. DrDoom
>   tells the two apart by linking the C again with the original's symbols moved, and
>   places the C's own sections symbolically (A16), which three cases still get past, all
>   needing deliberately crafted C. Where the image can move (a shared library, a dylib or
>   a PIE), two numbers, neither of them an address, added at run time to make one
>   (`(A + 2**32) + t[(x*x+x)&1]` with `t[0] = -2**32`) are not seen: closing that needs the
>   original image at an unknown base too (`tests/test_x86_literals.py` keeps it as an
>   expected failure). Each output section of the C's link gets one unknown distance, not
>   each input section: the linker merges the C's constants and string literals into one
>   section, so the proof takes the distance between a string literal and a constant
>   table as fixed, though a real link may place them apart. C whose result depends on
>   where one of its objects lies relative to another of its objects in the same output
>   section (a difference, or a comparison, of their addresses) can be PROVEN. Each
>   distance is aligned only as much as the least aligned input section of its kind (a
>   page at most), so the low bits of one object's own address are not taken from its
>   neighbours. And the C's tables are checked for numbers only in aligned 4- and 8-byte
>   words.
> - A16 covers user address space only up to 2**47 (x86-64) and 2**48 (arm64): a system
>   with 5-level paging or 52-bit virtual addresses can place the C above that. And it
>   takes the C's function to stay apart from all other code: a link with `--icf=all` (not
>   lld's default, and not DrDoom's) may fold it into identical code elsewhere, so that its
>   address equals another function's.
>
> Details: `spike/SOUNDNESS-AUDIT.md`, `spike/SEMANTICS-VALIDATION.md`, `spike/review/`
> and the status table in `spike/launch/READINESS.md`.
