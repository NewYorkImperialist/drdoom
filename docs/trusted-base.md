# Trusted base and assumptions

The full list of what a PROVEN or BOUNDED verdict takes as given, and every case DrDoom refuses to prove. The one-page overview is [Trust](trust.md); what is known to still slip through is in [Known gaps](known-gaps.md).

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
  instruction, an adr, literal load or conditional branch within 1 MiB, a tbz or tbnz within
  32 KiB, a 32-bit field within its 32-bit range; a b or bl limits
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
  or returned by callees, plus any offset from them. A value counts as computed from
  the stack pointer if it depends on it in any way, including through a read whose
  address depends on it other than as the stack pointer plus an offset (a table
  lookup indexed by bits of a stack address) and through a choice made on it (a
  conditional move per bit); "loaded from memory" means a pointer the memory holds,
  not one the function rebuilds from what it reads. A choice made by an equality
  test of the stack pointer plus an offset against an address not computed from it
  (the memory model's "is this load at that stored slot?") does not count: it says
  only whether that address is a stack address, which is the pointer plus an offset
  this assumption is about. Nor does a branch on the stack pointer itself: a function
  that tests whether its stack sits at a fixed address (possible only without address
  randomization) and then reaches its own frame through an address it computed
  without the stack pointer is outside what the proof covers. A proof is refused
  when this assumption alone makes a whole path of the original impossible, which
  catches that case when the whole path depends on it, but not when only some
  inputs of a path do. No byte of the original's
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
  (unless the callee's own recovered C was proven, not just BOUNDED, is not variadic
  and makes no call: a recovered callee that calls something passes every argument
  register it leaves untouched on to that callee, as the original does), not their
  widths, and not that the unused bits of its result are zero. Prototypes of callees
  whose recovered C was neither PROVEN nor BOUNDED are not used for comparison at all
  (Ghidra's prototype is: its float and double values are compared in their vector
  registers; a floating-point value only the recovered prototype has, or one of another
  type, makes the call unsupported).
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
  target must be a function: one named as a part of another function (GCC's `f.cold`), or
  code inside another function, is refused (the function's own `.cold` parts, found by
  name, run as part of it). Of code in the binary DrDoom also checks
  that what it does doesn't depend on what the jump left in registers no call passes
  (x86-64 RAX, R10, R11, the AVX-512 mask registers; arm64 x9-x18, the SVE predicates;
  vector registers no call passes; argument registers past a prototype for code with no
  symbol), in the flags or below the stack pointer. The check runs the target's code
  twice, symbolically, with the prover's own machine model, from two starting states
  that agree on everything compared at a tail call and differ in everything else, and
  asks whether the two runs can end differently (`drdoom/borrow_ni.py`). Where the
  declared result has no part in RAX (void, floating point), a target that may return
  the jumper's RAX exactly as it was left is proven with all of RAX compared at the
  tail call. A target with no symbol (which in a stripped binary may be GCC's cold part),
  unless it is a listed function's entry as below, must pass the check, or the tail call is refused; the check gives up on targets whose
  loops it can't follow to the end within four iterations, or that take more than 20000
  steps, so tail calls to big unnamed code are refused. A real function entry (a function
  symbol at exactly that address; where no symbol says anything about the address, also the entry
  of a function in the session's function list, from Ghidra's analysis, that lies in no other
  function's body) is checked with a small budget only: if the check shows
  a dependence the tail call is refused, except a dependence only on an argument register
  past those its prototype declares (for a symbol's entry only: Ghidra's prototype of a listed
  function is a guess) or on the bits above a declared argument (compiled C
  passes such a register on whole to a callee of its own); in that case, and if the check
  can't tell, the function is assumed to behave like a C function, as every called
  function already is (assumption A17). Such a proof is labelled, and its certificate lists each
  target with a hash of its bytes. For an entry only Ghidra's function list shows, the line and the
  label also say that only Ghidra's analysis makes it a function entry ("FUN_... is a function
  entry, as only Ghidra's analysis says"): Ghidra can list a stripped binary's cold part as a
  function of its own, and one that uses what its jumper left past what the small check explores
  would make that label false.
  The same check covers code in the binary that a call reaches and that never returns (an error
  routine such as `die(fmt, ...)` that hands a `va_list` on to `vfprintf`), run at the stack depth of
  that call: what the caller left in its own frame and in its saved registers counts as leftover
  state. A target whose behaviour depends on that state is refused (saving a register, or leaving
  its saved copy in the frame a callee can see, does not count), and a proof that rests on such a
  target is labelled (A17) like a tail call's.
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
  None of those bytes are compared when the called function's machine code in the
  original shows it never reads them: following every instruction it can reach (and the
  functions it calls directly, a few levels deep), no load from an address computed from
  its stack pointer reaches its entry stack pointer (on x86-64, past the return address),
  and no address computed from its stack pointer is stored to memory or left in another
  register at a call or a return. An indirect jump or call, code that can't be decoded,
  recursion or a long walk keeps the bytes compared. This rests on the assumption above
  that a callee reaches its caller's frame no other way (not through the caller's frame
  pointer, for example).
  When the recovered C calls through function pointers of one type only (not variadic),
  the prover and random testing read every call of the recovered code through a pointer
  (an indirect call to an address that isn't a constant) by that type: the arguments it
  declares are compared, and the original's argument registers past them, and its stack
  slots past the declared stack arguments (likely its locals), are left out with a label
  instead: the callee is assumed to read only the arguments its function-pointer type
  declares (for a type with no parameter list, such as `int (*)()`, the ones the call
  passes). With two or more such types none is used (which call is which isn't known):
  then every argument register is compared, and a call through a pointer that passes
  arguments on the stack is not proven.
- Memory is always there: a load through any pointer returns a value, and a store through
  any pointer succeeds. Nothing faults except the two crashes described under
  [What "equivalent" means](equivalence.md): an x86 divide error and a store into
  read-only data or code. So if one version reads through a bad pointer (NULL, say)
  where the other doesn't, the two can still be PROVEN equal, although on real hardware
  the first one crashes there. Differential testing doesn't catch it either, because the
  emulator maps memory wherever the function looks. Labelling such proofs "assumes valid
  pointers", or turning them into counterexamples, is planned.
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
  register or reads the exception flags is not proven; a call to `fesetround`
  or another `<fenv.h>` function is not proven either, but a callee that changes the rounding
  mode inside itself breaks this assumption unseen. The exception flags (and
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
cases named above and in [What "equivalent" means](equivalence.md) (a floating-point value the
prover doesn't model, such as a vector type or `long double`, a struct returned through a hidden
pointer, a frame the two versions lay out differently), that covers:

- a function that calls itself other than by a direct call, through a pointer the prover knows
  (a constant function pointer, or one read from a constant table of them, as an interpreter's
  dispatch does): the recursion rule covers direct self-calls only. A call through a pointer it
  doesn't know (passed in, or loaded from writable memory, the function's own stack slots
  included when it reads them through a pointer it didn't compute from its stack pointer) is
  assumed not to reach the function itself, and is compared as an ordinary call, as in mutual
  recursion;
- a call to a function that can return twice (`setjmp`, `sigsetjmp`, `vfork`, `getcontext`):
  its second return, after a `longjmp`, is a path the prover doesn't model;
- a recursive call the recursion rule doesn't cover
  (see [Recursive functions](verdicts.md#recursive-functions)): of a function that is variadic, returns a struct or more than 8 bytes, takes stack arguments
  or an argument wider than 8 bytes, or has a floating-point parameter or result; one made
  with the x86-64 direction flag possibly set; or recursion unrolled so deep it would leave
  the stack window;
- on Apple arm64, a call to a variadic callee (the C's own, or one Ghidra's prototype says is
  variadic): Apple passes variadic arguments on the stack;
- a call or jump to a part of a function rather than a function: GCC's `f.cold` parts (code
  it moved out of the function because it rarely runs), found by that name, or an address
  inside a known function past its entry (the function's own `.cold` parts are not calls:
  they run as part of it). Such code may read registers, flags and stack its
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
`assume_A3_*`, `assume_A5_DF`, `assume_A16_*`, the read-only data (`assume_rodata_*`: the bytes the
two versions may read, not the whole image, as a byte left out only weakens what the unsat answer
assumes) and, from
format 3, the loop bound (`assume_cut_K*`, and a guard's `assume_cutB_K*` and `assume_within_K*`),
and `assume_A6b`, the switch of A6b (an address that may point into the stack frame doesn't
reach below the stack pointer, where only the leftovers of finished calls are), present when a
path uses A6b; a proof that needs it carries its label.
Its header names the uses of A12, A17 and A18 (one line per callee or target), A13 (floating
point), A15 (recursion), A16 (placement) and each labelled relaxation (`; ASSUMES` lines). The
others (A1, A4, A6-A11, A14) apply to every proof for its architecture and are not named in
the file.

## The stack-test rewrite is not trusted

In a loop that calls a function, `src/drdoom/prune.py` simplifies the query before the solver sees it,
and the feasibility queries behind the loop bound a second time. `recheck.py` takes none of it on trust:
every step is a lemma in `<name>.lemmas.smt2` that each solver proves, and `<name>.link.smt2` (for the
main query) or `<name>.feasible.link.smt2` (for `<name>.feasible.pruned.smt2`, against the unrewritten
`<name>.feasible.smt2`) must derive the rewritten query from the unrewritten one. What this adds to what
you trust is `recheck.py`'s own link check, as for the normaliser ([Certificates](certificates.md)).

## What the proof is about

The proof is about the recovered C **as compiled by clang with the recorded
flags**. A different compiler, different flags, or undefined behavior that another
compiler exploits differently is outside what the proof covers.

Names, comments, notes and types shown next to a verdict are not part of the proof:
a function proven equal can still be badly named.
