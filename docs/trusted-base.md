# Trusted base and assumptions

Everything a PROVEN or BOUNDED verdict takes as given, every case DrDoom refuses to prove, and the known gaps.

[Back to the README](../README.md) · [All docs pages](index.md)

A proof is only as good as what it rests on. DrDoom assumes:

- Ghidra's SLEIGH instruction semantics are correct for the instructions involved.
- The binary runs at its link address (no ASLR slide), loaded the way its headers
  describe by the system's own loader: dyld on macOS 11 or later, or glibc's or musl's
  ld.so on Linux. The page size isn't in the file, so DrDoom treats as read-only only
  what is read-only at the largest page size the binary's layout allows (up to 64 KiB
  on aarch64 Linux). Recovered C that uses an address from the original as a plain
  number would be right only at that address, so DrDoom sends such C back before
  proving it and asks for the symbol instead (unless the original function uses the
  same absolute address itself). That covers an address the C computes (`0x2000 +
  0x800 * 4`, or an address of its own object plus a constant): every constant the
  recompiled code computes that falls in the image counts, except what is computed
  from the original's symbols (DrDoom links the recompiled code a second time with
  those moved, and sees what moves). Where the image can move, the words of the C's
  own read-only data (its constant tables) are checked the same way. The other way
  round, C that names a symbol where the original uses the same value as a plain
  number (also one it compares with in pieces, or holds in a table) is sent back too,
  unless the image can't move (an x86-64 non-PIE executable).
- The recompiled C's own objects (its code, constants, string literals, jump tables,
  static variables) may sit anywhere a linker can put them, and the proof covers every
  such place, not just the one DrDoom links them at (assumption A16): each output
  section of the C's link gets an unknown distance from DrDoom's address for it, aligned
  as the least aligned input section of its kind requires (a page at most), in user
  address space (from 0x1000, below 2**47 on x86-64 and 2**48 on arm64), wherever every
  relocation the linker applied to the C's object still fits (on x86-64 an R_X86_64_32
  field below 4 GiB, an R_X86_64_32S field below 2 GiB, a rip-relative one within 2 GiB
  of its instruction, a 64-bit one anywhere; on arm64 an adrp within 4 GiB of its
  instruction, an adr, literal load or conditional branch within 1 MiB; a b or bl limits
  nothing, since a linker gives one that doesn't reach a thunk), and clear of the
  original's segments, of the stack and of the C's other sections. That is a claim about
  DrDoom's build of the C, which keeps every object whose address the code can observe
  (a string literal it compares, say) out of the sections a linker merges with equal
  bytes of other objects: C whose result depends on whether two equal string literals
  share storage (unspecified in C) is proven for that build. DrDoom learns which values
  are addresses of the C's own objects by linking the C a third time with each section
  moved by its own distance (and keeping that link's relocations). C that matches the
  original only at DrDoom's layout (say, its own buffer's address plus a number chosen
  at run time, which lands on a global of the original there) is sent back. The
  original's symbols that the C names stay where the original has them. A direct call or
  jump from the function to other code of the C's own (a static helper clang kept out of
  line) is refused: the prover follows only the function itself.
- The stack pointer is ABI-aligned on entry, and that is all that is assumed of where
  it is: the 64 KiB below it (the function's frame, as DrDoom takes it) and the 64 KiB
  above it (the caller's frame and stack arguments) don't wrap around either end of
  the address space and overlap no segment of the original binary or of the
  recompiled code. Any other address is allowed (arm64 macOS stacks near 0x16f...,
  Linux ones near 0xffff..., a thread stack on the heap).
  Alignment matters for crashes too: SSE instructions such as `movaps` fault on an address that
  isn't 16-byte aligned, and the prover models no such fault (see the memory assumption below).
  Compiled code relies on the aligned stack pointer to keep such stack accesses aligned, so the
  proof is right that they never fault only because of this assumption. Entered with a misaligned stack, a version that uses `movaps`
  on its frame could crash on real hardware where the proof says nothing goes wrong.
- Pointer arguments do not point into the callee's own stack frame, or (on x86-64)
  at the return address its call pushed. The same holds for every address the
  function did not compute from its own stack pointer: pointers loaded from memory
  or returned by callees, plus any offset from them. No byte of the original's
  accesses through such an address lands there. (No real caller can hand a
  function a pointer into a stack frame that does not exist yet.) An argument
  register counts as a pointer argument here only if the original reads it: tests
  it, computes with it, stores it, accesses memory through it, returns it, or passes
  it on to a callee whose prototype declares that argument. The other argument
  registers hold the caller's junk, often a pointer into a dead callee's frame just
  below the stack pointer, so nothing is assumed about them: a recovered C that
  declares a parameter the original doesn't have, and checks where it points, gets
  a counterexample. Which registers the original reads is worked out from the
  original alone, before the recovered C is looked at. Only the
  original's accesses count: the recovered C's accesses add no assumption, so it
  can't rule out the inputs where it misbehaves. The one exception is below.
- Callees are unknown functions of what they can observe: their results depend only
  on their arguments and the memory visible to them. A plain PROVEN takes nothing
  from a callee's prototype beyond where its arguments and result sit and how wide
  its result is at most: not how many argument registers or stack arguments it reads
  (unless the callee's own recovered C was proven, not just BOUNDED, and makes no
  call: a recovered callee that calls something passes every argument register it
  leaves untouched on to that callee, as the original does), not their widths, and
  not that the unused bits of its result are zero. Prototypes of callees whose
  recovered C was not proven are not used for comparison at all (Ghidra's prototype
  is: its float and double values are compared in their vector registers; a
  floating-point value only the recovered prototype has, or one of another type,
  makes the call unsupported).
- Out-parameters and local buffers (`int v; get(&v);`): a callee may reach the
  caller's stack frame when a pointer into it is in an argument register (on arm64
  also x8, where a function returning a struct takes the address to fill; and GCC's
  static-chain register, R10 or x18, through which a nested function reaches its
  parent's frame), in a declared stack argument, or stored anywhere in the live frame
  (an undeclared or variadic stack argument, a field of a struct it gets), or when an
  earlier callee could reach it. It reaches the frame no other way. DrDoom then lets the callee read and write the caller's whole live
  frame, from the callee's stack pointer up, saved-register slots included. It
  compares every byte the callee can see there, and the callee changes the frame the
  same way in both versions. It assumes the callee doesn't write the caller's return
  address or anything above the caller's entry stack pointer. The address such a callee
  returns may point into the frame, but not below the callee's own stack pointer (into
  its own frame, gone once it returns), nor strictly inside a slot where the caller
  saved a register it restores on return, unless the callee was given that slot's
  address. A slot's first byte is allowed: it is the one-past-the-end pointer of the
  object below it, which C allows and `mempcpy`-like callees return. The object the
  original reads or writes at exactly the returned address is assumed not to overlap
  such a slot (the original doesn't overflow right at a returned pointer); the
  recovered C's accesses add no such assumption. Nothing is assumed about pointers it
  leaves in memory, or about the caller's accesses past what it returns: a buffer
  overflow past a returned pointer is compared like any other store.
  If the two versions put the passed pointers, the frame's size or the saved
  registers at different places, the prover gives up and the function falls back to
  differential testing (TESTED at best). Other differences in frame bytes the callee
  can see (a dead spill, say) are still reported as counterexamples.

- A callee may overwrite the stack slots of the arguments its prototype declares.
  The caller doesn't read its other outgoing stack-argument slots back after a call
  (compiled code never does).
- The original follows the C calling convention at its calls (results come back only
  in the result registers; Swift and LLVM's fastcc can return values in further
  registers, which DrDoom would take for junk), and when it passes a callee a
  caller-saved register that an earlier call left untouched, either the callee doesn't
  read it, or the calls in between are direct calls that left the register unchanged,
  so it still holds its value from before them. (Compilers that allocate registers
  across functions, such as GCC with `-fipa-ra`, its default at `-O2`, keep live values
  in caller-saved registers across direct calls they know don't touch them. No
  compiler does that across a call through a function pointer.) At a call whose callee
  has no known prototype, such registers are not compared; if their values from before
  those calls can differ between the two versions, the proof is labelled. The same
  goes for the second result register when both versions pass on what the same earlier
  call left there, for registers past a function-pointer type's count, for tail calls,
  and on arm64 for x8 (where a function returning a struct takes the address to
  fill). At a call to a variadic callee whose prototype is known, the argument registers
  past its named parameters are left out the same way, with a label wherever the two
  versions can pass different values there: the callee is assumed to read no more
  variadic arguments than the original passes (one whose format string asks for more
  would read that junk). Likewise a callee's result register is taken to hold its result
  after the call; a callee that returns nothing may have left the value from before the
  call there instead, so if the proof uses that result and the two versions held
  different values in the register before the call, the proof is labelled.
  On x86-64 the original also sets AL before every call to a variadic or unprototyped function, to the
  number of vector registers the call uses (a constant from 0 to 8), unless it is itself variadic and
  passes its own AL on; so a callee with no known prototype that it calls with anything else in AL
  doesn't read AL.
  The calling convention lets every callee overwrite the "caller-saved" registers, so code
  normally treats what is left in them after a call as junk. GCC's `-fipa-ra` goes further:
  when it can see that a direct callee doesn't touch some of those
  registers, the caller keeps live values there across the call. DrDoom handles this by not
  trusting such a register to be junk: when the original passes one on, untouched, to a later
  callee and the two versions could hold different values there, the proof is labelled
  "assumes a register the original left untouched across earlier calls holds nothing the next
  callee reads ..." (`clobber` in `drdoom/equiv.py`).
  A jump the original makes out of the function is taken for a tail call, so its
  target must be a function: one named as a part of a function (GCC's `f.cold`), or
  code inside another function, is refused. Of code in the binary DrDoom also checks
  that what it does doesn't depend on what the jump left in registers no call passes
  (x86-64 RAX, R10, R11, the AVX-512 mask registers; arm64 x9-x18, the SVE predicates;
  vector registers no call passes; argument registers past a prototype for code with no
  symbol), in the flags or below the stack pointer. The check runs the target's code
  twice, symbolically, with the prover's own machine model, from two starting states
  that agree on everything compared at a tail call and differ in everything else, and
  asks whether the two runs can end differently (`drdoom/borrow_ni.py`). Where the
  declared result has no part in RAX (void, floating point), a target that may return
  the jumper's RAX exactly as it was left is proven with all of RAX compared at the
  tail call. A target with no symbol (which in a stripped binary may be GCC's cold part)
  must pass the check, or the tail call is refused; the check gives up on targets whose
  loops it can't follow to the end within four iterations, or that take more than 20000
  steps, so tail calls to big unnamed code are refused. A real function entry (a function
  symbol at exactly that address) is checked with a small budget only: if the check shows
  a dependence the tail call is refused, except a dependence only on an argument register
  past those its prototype declares or on the bits above a declared argument (compiled C
  passes such a register on whole to a callee of its own); in that case, and if the check
  can't tell, the function is assumed to behave like a C function, as every called
  function already is (assumption A17). Such a proof is labelled, and its certificate lists each
  target with a hash of its bytes.
  Every jump to a constant address in the binary is checked this way, whatever the
  target's name. A target is also refused if it uses or changes a callee-saved
  register other than to save and restore it, writes its caller's frame outside the
  stack arguments, returns with the stack pointer moved, or writes system state.
- Where no prototype says how many stack arguments a call has (no prototype, a
  function-pointer type, a variadic callee's extra arguments, or a prototype from
  Ghidra or from recovered C that was not proven, which may miss a parameter), the
  callee reads
  only stack-argument bytes the original stored at fixed places right above the
  stack pointer, in one run of 8-byte slots below the function's entry stack pointer
  (at most three empty slots in a row, the padding for a 32-byte alignment). Those
  bytes are compared; a call with a run longer than 128 slots is not proven. If the
  original leaves its last argument register unset, they are left out with a label
  instead: the callee is assumed to read no stack argument, which is wrong if an
  argument went on the stack anyway (a struct passed in memory, an `__int128` or
  `long double`, a floating-point argument past the vector registers, an Apple arm64
  variadic argument).
- Memory is always there: a load through any pointer returns a value, and a store through
  any pointer succeeds. Nothing faults except the two crashes described under
  [What "equivalent" means](equivalence.md): an x86 divide error and a store into
  read-only data or code. So if one version reads through a bad pointer (NULL, say)
  where the other doesn't, the two can still be PROVEN equal, although on real hardware
  the first one crashes there. Differential testing doesn't catch it either, because the
  emulator maps memory wherever the function looks. Labelling such proofs "assumes valid
  pointers", or turning them into counterexamples, is planned (`spike/rd-memfault/DESIGN.md`).
- On x86-64, the direction flag is clear at entry (the ABI requires it).
- A call that never returns does not: code in the binary from which no return can be reached never
  returns (DrDoom reads its instructions to decide). Each use is written in the certificate header (A12).
- An imported library function on the list in `src/drdoom/noreturn.py` (`abort`, `exit`,
  `__assert_fail`, `__stack_chk_fail`, ...) is that library function, and never returns. Its code is in
  another binary, so only its name is checked. The certificate header names each such function a proof
  relies on, one line each, also where the path ends at the program's own code that calls it (A18). The
  verdict gets no label for this: such a proof is still PROVEN.
- Floating point runs in its default mode, in the function and in every callee:
  round to nearest, ties to even, no flush-to-zero or denormals-are-zero, exceptions
  masked (x86-64 MXCSR = 0x1F80; arm64 FPCR = 0). Code that writes the control
  register or reads the exception flags is not proven; a callee that changes the
  rounding mode (`fesetround`) breaks this assumption unseen. The exception flags (and
  arm64's saturation flag QC, which saturating integer vector instructions set) are not
  compared: where the two versions ran different floating-point operations
  before a call or the return, the proof is labelled (assumes callees, and this
  function's callers, don't read the floating-point exception flags). NaN results
  follow each chip's rules as measured on an Apple M1
  and under Rosetta 2 (x86-64: the first NaN operand, quieted; arm64: the first
  signalling NaN, then the first quiet one).
- Floating-point values cross calls as the C calling convention says: in the low 4
  or 8 bytes of the vector argument and result registers, the rest of each register
  junk the receiver doesn't read; a callee reads a vector register as an argument
  only where its prototype declares a float or double (or, for an x86-64 variadic
  callee, the whole of XMM i when AL > i, compared; past that, only with the label for variadic
  callees reading no more variadic arguments than the original passes); callers read a function's vector result registers only
  as its return type says (a return type with no float part, `void` or `long` say, is only the recovered
  C's word, so where the two versions can leave different values there the proof is labelled: assumes
  callers read no floating-point value from this function's vector result registers); after a call, every caller-saved vector register holds
  junk except the callee's declared float result (with no known prototype, the low 8
  bytes of each vector result register), and on arm64 d8-d15 are preserved.
- Recursion: in a function that calls itself, no callee overwrites the function's own
  return address. Where both versions call themselves, the assumptions
  above also hold at every recursive call, not only the first. In particular, no
  pointer the function did not compute from its stack pointer points into the frame
  of any of the nested calls, and no argument's value happens to lie in a nested
  call's stack window. Where DrDoom ignores something without a label because both
  versions hold the same value there (undeclared stack arguments or x8 that a callee
  is taken not to read; a callee leaving its result in the result register), it also
  assumes it inside recursive calls, where the two could differ. Neither version runs
  out of stack. In mutual recursion (f calls g calls f), g is an ordinary callee:
  its results are assumed, not checked, to depend only on what it can observe.
- No other thread, signal handler or device changes memory while the function runs.
- The processor implements every instruction the original uses. The prover takes each
  instruction as Ghidra describes it and doesn't ask whether the processor the binary runs on
  has it; an original that uses one its processor lacks stops there with an illegal-instruction
  fault, while the proof says it runs on.
- On arm64, in particular, the code runs on a core with pointer authentication (ARMv8.3 or
  later) when the original signs and checks its return address: the prover models signing
  and checking as they work there (see the pointer authentication item below). On a core
  without it, `paciasp` and `autiasp` do nothing, but `retaa` and `retab` are undefined
  instructions, so an original that returns with one of them crashes there, while the proof
  says it returns (`pacibsp; ...; retab` is PROVEN equal to the same code ending in `ret`).
  Both are part of A1 in `drdoom/equiv.py`.

## What is not supported

Where DrDoom can see that code would break one of these assumptions, it doesn't try a proof: the
function is "not supported" and falls back to differential testing (TESTED at best). Besides the
cases named above (a floating-point value the prover doesn't model, such as a vector type or
`long double`, a struct returned through a
hidden pointer, a frame the two versions lay out differently), that covers:

- a function that calls itself other than by a direct call, through a pointer the prover knows
  (a constant function pointer, or one read from a constant table of them, as an interpreter's
  dispatch does): the recursion rule covers direct self-calls only. A call through a pointer it
  doesn't know (passed in, or loaded from writable memory) is assumed not to reach the function
  itself, and is compared as an ordinary call, as in mutual recursion;
- a call to a function that can return twice (`setjmp`, `sigsetjmp`, `vfork`, `getcontext`):
  its second return, after a `longjmp`, is a path the prover doesn't model;
- a call or jump to a part of a function rather than a function: GCC's `f.cold` parts (code
  it moved out of the function because it rarely runs), found by that name, or an address
  inside a known function past its entry. Such code may read registers, flags and stack its
  parent left, which the prover doesn't compare;
- a call to code that breaks the C calling convention in its first straight-line
  instructions: it changes a callee-saved register without saving it first, writes the
  caller's stack frame, or reads it although it takes no stack arguments (LLVM's machine
  outliner makes such fragments, named `OUTLINED_FUNCTION_N`);
- reading a system register the prover doesn't model (a counter such as arm64's
  `cntvct_el0`, an id such as `midr_el1`, all the arm64 flags at once through `mrs nzcv`):
  one value shared by both versions would hide a difference. Writing any system register
  is refused too: arm64's `msr`, and on x86-64 anything outside the general, vector and
  stack registers and the arithmetic and direction flags (segment registers, `cli`, `popfq`,
  `xsetbv`, control and debug registers). On Apple arm64, reading or writing x18 is refused as
  well: it is the platform register, which the kernel zeroes at system calls and preemption (on
  Linux it is an ordinary temporary, which every call may change);
- instructions Ghidra lifts to no effect that are not no-ops: x86-64 `hlt`, `wbinvd`,
  `invd`, `fwait`, `lar` (it reads the descriptor tables), NOPs with a register operand
  (newer cores run some of them as other instructions, such as `rdsspd`), arm64 memory
  tagging (`stg`, `ldg` and the rest of MTE) and pointer
  authentication of anything but the return address (`pacia`, `autda`, `xpaci`, `braa`,
  `ldraa`). The return address's own signing (`paciasp`, `pacibsp`, `paciaz`, `pacibz`) is
  modelled as an opaque signed value, and its authentication (`autiasp`, `autibsp`, `autiaz`,
  `autibz`, and the one in `retaa` and `retab`) must find exactly the value signed with the same
  key and stack pointer. Otherwise the function is refused ("pointer authentication the prover
  cannot match"): on hardware with pointer authentication a check that fails traps, and on a
  core without it `retaa` and `retab` are undefined instructions. A function is refused the
  same way when a signed value is used before it is authenticated (computed with, compared,
  stored outside the frame, passed or returned, or left in x30 at a jump out of the function, conditional
  or through a register), and when `xpaclri` strips a value that is neither a signed return address nor
  one known to be canonical (on hardware with pointer authentication it clears that value's top bits).
  The signing and checking clang and GCC emit in
  prologues and epilogues pair up and still prove. A callee that can see the frame sees the
  saved return address as the unsigned one, as the recovered version saves it, and leaves the
  slot signed. A matched `retaa` or `retab` is taken for a return: DrDoom assumes the processor
  implements every instruction the original uses, so the original was built for, and runs on, a
  core with pointer authentication;
- arm64 instructions that Ghidra's instruction semantics get wrong: the atomic instructions
  added in ARMv8.1 (`ldadd`, `swp`, `cas` and the rest of that family) and `rmif`;
- arm64 saturating multiplies that Ghidra lifts without the saturation (`sqdmull`, `sqdmlal`,
  `sqdmlsl`, and `sqdmulh` and `sqrdmulh` by element).

For some of these, random testing can't stand in for the proof either, and the verdict is
UNKNOWN instead of TESTED. A run that reaches a call or jump target refused here (a function
that returns twice, a part of a function, code that breaks the calling convention, a jump
target that uses what its jumper left) is not counted, because random testing models that
code as an ordinary callee and doesn't run it. And system registers, privileged instructions
and instructions that machines run differently (pointer authentication, memory tagging,
`rdsspd`) rule out TESTED (see [How it works](how-it-works.md#the-steps)).

## The numbered assumptions (A1-A18)

Certificates refer to "the assumptions in drdoom/equiv.py": that file's docstring lists
them, numbered A1-A18, in the prover's own terms (A17 and A18 are listed only when a proof
uses them). Those that apply to an architecture are the ones a proof for it rests on: arm64
proofs leave out A5 and the x86-64 parts of the others, and x86-64 proofs the arm64 parts. The
certificate file names only some of them. It asserts some as named assertions: `assume_A2_*`,
`assume_A3_*`, `assume_A5_DF`, `assume_A16_*`, the read-only data (`assume_rodata_*`) and, from
format 3, the loop bound (`assume_cut_K*`, and a guard's `assume_cutB_K*` and `assume_within_K*`).
Its header names the uses of A12, A17 and A18 (one line per callee or target), A13 (floating
point), A15 (recursion), A16 (placement) and each labelled relaxation (`; ASSUMES` lines). The
others (A1, A4, A6-A11, A14) apply to every proof for its architecture and are not named in
the file.

## What the proof is about

The proof is about the recovered C **as compiled by clang with the recorded
flags**. A different compiler, different flags, or undefined behavior that another
compiler exploits differently is outside what the proof covers.

Names, comments, notes and types shown next to a verdict are not part of the proof:
a function proven equal can still be badly named.

## Known gaps

> **Known gaps (December 2026).** An internal audit and five independent reviews found
> more than 30 ways the prover could say PROVEN when the two versions differ. Each one
> has a regression test and is now fixed or ends as "not supported" (tested only).
> These are still open:
>
> - Crashes on bad pointers are not modelled (see the memory assumption above).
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
