"""Equivalence checking of two functions' machine code (original vs recompiled).

Claim checked: for every entry state allowed by the assumptions below, both functions produce the same
observable behaviour:
  * the same sequence of calls (target, arguments at the widths the callee's Signature gives, every byte of
    memory the callee can see outside the caller's stack window, and the part of the frame it can reach;
    a callee with no Signature gets every argument register compared at 8 bytes, except what A10 says it
    can't use and what a labelled relaxation leaves out, Result.relaxed, and so does a variadic one past its
    named parameters, only with the label "varargs"; on x86-64 also AL, the vector-register count, where the
    callee may be variadic: Differ._al_parts),
  * the same exit kind (return, tail call, or a call that never returns) and return target (at an arm64 tail
    call, x30, where the tail callee returns to); on a path that
    ends in a call that never returns, the calls up to and including it, with what each callee sees, and
    nothing after it,
  * the same return value at the width the function's Signature gives,
(The pipeline's strict pass, policy U3, gives every argument register and stack slot 8 bytes and the whole
return register; a narrow callee result is then shared only in the bytes the ABI makes the callee define,
see symex.Signature.)
  * the same values in every callee-saved register (and the stack pointer),
  * (x86-64) the same direction flag at every call (one that never returns included), return and tail call
    (the ABI requires it clear there),
  * the same contents of every memory byte outside the caller's stack window.

Assumptions (part of the trusted base, recorded in every certificate):
  A1. Ghidra's SLEIGH semantics for the instruction set are correct, and the processor implements every
      instruction the original uses: a matched arm64 retaa/retab (an undefined instruction on a core without
      pointer authentication) is taken for the return it is on a core with it, the core the original was
      built for.
  A2. The stack pointer at entry is ABI-aligned; the stack window [sp - stack_max, sp) and the STACK_ABOVE
      bytes above sp (the caller's frame, stack arguments) don't wrap past either end of the address space
      and overlap no segment of either binary image (equiv.check's `images`; without them, the read-only
      ranges). Nothing more: a real stack may sit anywhere else (arm64 macOS 0x16f..., Linux 0xffff...,
      a thread stack on the heap; main review 5 F4).
  A3. Of the integer argument registers, only those the original reads are assumed to hold an argument. A
      register counts as read when its entry value occurs, at any width, in the original's own path conditions
      (its branches, and the A6 facts of its accesses through addresses not computed from the stack pointer),
      in a value it loads and uses, in the address or value of a store it makes, in its return or callee-saved
      registers at its exit (unless the register there still holds its own entry value untouched), in a call's
      target, or in a call's argument: one computed from it, or the entry value passed on untouched as an
      argument the callee's signature declares (not a variadic callee's extra ones, nor at a call to the
      function itself, whose signature comes from the recovered C). The set is read off the original's paths
      alone, explored without A3 and before the recovered C is, so nothing the recovered C does or declares
      can widen it, and those paths hold under any assumption added later. Every other argument register is
      the caller's junk, which may point anywhere, a dead callee's frame just below the stack pointer
      included, so nothing is assumed about it: a recovered C that declares a parameter the original lacks,
      and tests where it points, is compared on every value. (Why this is enough: A3 is a fact about the
      values callers pass, and callers pass a value only in a register the function takes as a parameter. One
      the original's behaviour depends on is such a parameter as far as its callers can tell; one it never
      looks at, or only passes on to a callee not declared to take it, may be junk, whatever the recovered C
      declares. Leaving A3 out for a register only adds entry states to the check.) An argument register so
      read doesn't point into the stack window (callers don't pass pointers into a callee's future frame),
      nor, on x86-64, at the return address the call pushed.
  A4. Callees behave as functions of what they can observe (same inputs -> same results). Of a callee's
      result register, only the bytes its Signature says the callee defines are such a function; the bits
      above are separate unknowns per version, unless the Signature trusts the declared type (a proof that
      needs that is labelled by the pipeline).
  A5. (x86-64) The direction flag is clear at entry.
  A6. The original's accesses through addresses not computed from the entry stack pointer (pointer
      arguments, pointers loaded from memory or returned by callees, plus offsets) touch no byte of the function's stack window,
      nor (x86-64) the return address its call pushed, unless a callee that may have reached the frame (A7)
      produced the address. A value counts as computed from the stack pointer if it depends on it in any
      way, including through a read whose address depends on it other than as the stack pointer plus an
      offset (a table lookup indexed by bits of a stack address) and through a choice made on it (a cmov per
      bit); "loaded from memory" means a pointer the memory holds, not one the function rebuilds from what
      it reads. Not counted: a choice by an equality test of the stack pointer plus an offset against an
      address not computed from it (it says only whether that address is a stack address), and a branch on
      the stack pointer itself (a test for a fixed stack address; A6 covers what such a path reaches). A
      proof is refused when A6 alone makes a whole path of the original impossible. The recovered C's
      accesses add no such assumption.
  A6b. (Labelled "dead" when a proof needs it.) The original's accesses through an address A6 leaves alone (one
      that may be a frame address: computed from the entry stack pointer other than as sp0 plus a constant,
      or built from what a callee that may have reached the frame returned or left in memory) touch no byte of
      the stack window below its stack pointer at the access, less the red zone (128 bytes before the path's
      first call on Apple arm64 or x86-64, none after it or on Linux arm64). Only the leftovers of finished
      calls are there, and reaching them is undefined in C; clang and GCC use the red zone only in functions
      that make no calls. Each condition is asserted under a switch (assume_A6b in the certificate); the proof
      is asked again without it, and is labelled only when it doesn't hold then. As with A6, a path A6b alone
      makes impossible is refused.
  A7. A callee that may reach the caller's frame (a frame address is in an argument register, in the
      struct-return or static-chain register (x8, for every callee, whatever its signature or proof says;
      R10 or x18), in a declared stack argument, in an undeclared stack slot, or anywhere in
      the live frame, at this call or an earlier one) may read and write every byte of the live frame, from
      its stack pointer at the call up to the caller's entry stack pointer, saved-register slots included,
      and leaves the same bytes there in both versions. It reaches the frame no other way. It doesn't write
      the caller's return address or anything above the entry stack pointer. The address it returns (in its
      result registers) doesn't point below its stack pointer at the call (into its own frame), or at that
      return address (x86-64) or at a slot the caller saved a register in (one holding the register's entry
      value at the call, from which the register is restored at exit), past the first byte (which is the
      one-past-the-end pointer of the object below, allowed in C), unless it or an earlier callee was given
      that slot's address; nor does the object the original accesses at exactly that address overlap such a
      slot or that return address (the original doesn't overflow at exactly a returned pointer; the
      recovered C's accesses add nothing). Nothing is assumed about pointers it leaves in memory, nor about
      the caller's other accesses through what it returns (at an offset from it they may land anywhere,
      saved-register slots included).
  A8. A callee may overwrite the stack-argument slots its signature declares (the ABI gives them to it);
      the caller doesn't read back undeclared outgoing stack-argument slots after a call (compiled code
      never reads its outgoing argument area back).
  A9. Memory is total: no load or store faults, except a store into read-only data or code (symex.py).
  A10. The original follows the C calling convention at its calls (results come back in the result
      registers only, not, as Swift or LLVM's fastcc may return them, in further argument registers), and
      when it passes a callee a caller-saved register (a vector register included) that an
      earlier call left untouched, either the callee doesn't read it, or the calls since the register was last
      set are direct calls that left it unchanged, so it still holds its value from before them (compilers
      that allocate registers across functions, such as GCC's -fipa-ra, keep live values in caller-saved
      registers across direct calls they know don't touch them; no compiler does so across a call through a
      pointer). So at a call whose callee has no signature such a register is not compared (if its values from
      before those calls can differ between the versions, the proof is labelled "clobber"); the second result
      register likewise when both versions pass on what the same earlier call left there (if it is part of
      that call's result, the two are equal: that call's target and inputs are compared). On arm64 the same
      goes for x8 when it holds what an earlier call left there; and through a tail call. Likewise a direct callee's result register
      after the call holds its result (A4) or, if it returns nothing, possibly its value from before the call:
      labelled "result" when a pair of paths uses that result and the versions held different values there.
      A jump out of the function is a tail call to a C function of what a call passes; of a target in the
      binary, drdoom/borrow_ni.py checks that (A17 for a function's entry). On arm64, x18 is caller-saved too: a temporary any callee may change on Linux, and on Apple the platform
      register, which the kernel may zero at any moment, so code that reads or writes it there is refused (equiv.check's
      `apple`). On x86-64, at a call to a variadic or unprototyped callee the original sets AL to the number of vector
      registers the call uses (a constant from 0 to 8; at a call made in a variadic function it may instead pass
      on its own AL untouched), so a callee with no known signature, called with anything else in AL, doesn't
      read AL.
  A11. At a call whose stack arguments no signature fully describes (no signature, a function-pointer type
      from the recovered C, a variadic callee's extra arguments, a signature its callee's own proof doesn't
      bound: Signature.trusted), the callee reads only stack-argument bytes
      the original stored at a constant offset from the stack pointer, in the run of 8-byte slots from the
      first undeclared one, below the entry stack pointer, with at most three empty slots in a row (alignment
      padding, up to a 32-byte alignment). Those bytes are compared (compiled code stores every stack
      argument it passes, right above the stack pointer). A run longer than 128 slots is refused.
  A12. A call or jump that noreturn.py shows never returns does not: code in the binary from which no return
      can be reached never returns (judged by its instructions; where it ends in a call of a library function,
      A18 says that one never returns). Such a callee reads nothing of its caller but what an ordinary callee
      may (arguments, memory, a frame it can reach), so the caller's callee-saved registers and return address
      are not compared there; the same goes for a callee A18 covers. The certificate header lists each use.
  A13. Floating point runs in its default mode throughout, in this function and in every callee: round to
      nearest, ties to even, no flush-to-zero or denormals-are-zero, exceptions masked (MXCSR = 0x1F80 on
      x86-64; FPCR = 0 on arm64, so default-NaN and alternate handling are off). Code the proof covers that
      writes the control register, or reads the exception flags, is refused; a callee that changes the mode
      (fesetround) is outside this assumption. The exception flags (and arm64's saturation flag QC, which
      saturating NEON integer ops set) are not compared: a callee, or this function's caller, is assumed not
      to read them where the versions ran different floating-point operations before (labelled "fpflags");
      the pipeline refuses calls to the C library's flag functions (<fenv.h>), and covered code that writes
      FPSR or touches the x87 state is refused. The bits of a NaN result
      follow drdoom/floatsem.py's rules (the first NaN operand quieted, else the default NaN, on x86-64 SSE;
      the first signalling then the first quiet NaN on arm64), measured on an Apple M1 (arm64) and under
      Rosetta 2 (x86-64).
  A14. Floating-point values cross calls as the C calling convention puts them in vector registers: a float
      or double argument or result in the low 4 or 8 bytes of its register (arguments XMM0-7 / v0-v7, results
      XMM0-1 / v0-v3), the rest of the register junk that the receiver doesn't read. A callee reads a vector
      argument register only where its signature declares a float or double (else it is compared, or left
      out with the label "fargs"), or the whole of XMM i at an x86-64 variadic call when AL > i (compared;
      where AL <= i, left out with the label "varargs"). A
      caller of this function reads its vector result registers only as its declared return type says: one
      declared to return a float or double (or a struct with float parts) has the registers past those parts
      left out, with no label (as the second result register past an 8-byte integer result); one whose
      declared return type has no float part (void, an integer, a pointer, a struct of integers) has them
      left out with the label "fret", unless both versions return what the same call left there (junk, A10:
      the label "clobber" if the calls may have left them as they were). A callee's float result is a
      function of what it can observe (A4; with no signature, the low 8 bytes of each vector result register
      are its result), and the rest of every caller-saved vector register is junk after a call; arm64 callees
      preserve d8-d15 (the low 8 bytes of v8-v15), and so must this function (compared at exit). A complex
      float or double is its two parts, as the calling convention passes them. Vector (SIMD) values, long
      double, half precision and binary128 are refused.
  A15. Recursion. In a function that calls itself, no callee writes the function's own return address (as A7
      says of callees that see the frame). When both versions call themselves directly, each such call is taken to be a call of the
      original: the two must pass equal arguments there, and get one shared result (induction over the calls,
      docs/verdicts.md, "Recursive functions"). Checked for each proof: the original's observable behaviour depends on
      nothing but its declared arguments and the memory outside its stack window (not on its stack address,
      stale stack bytes or other registers; that includes, at its calls, the vector argument registers it
      writes or a signature declares, the operands of its floating-point operations (the exception flags), on
      x86-64 the direction flag and AL at a callee with no signature or call-site type, and DF at its exits);
      both versions return to their caller with the stack pointer and callee-saved registers restored (x86-64:
      and DF clear) and store nothing through the stack pointer into the caller's frame; no pointer into the
      frame is passed on; at each self-call DF is clear (x86-64), no declared argument is wider than 8 bytes,
      and the function has no floating-point or vector parameter or result. In such a proof A3 is stated only for the declared full-width
      arguments the original reads (_self_a3): a self-call compares nothing else, so the recompiled side may
      pass anything in the other registers and bits, and the claim must cover that state at depth.
      Assumed: the other assumptions also hold at every recursive call
      (in particular, no pointer that wasn't computed from the stack pointer points into the frame of any
      activation, and no argument's value lies in a recursive call's stack window); what the comparison takes
      for granted without a label when both versions hold the same value (callees read no undeclared stack
      argument or x8 where it wouldn't be compared, and leave their result in the result register) also holds
      at depth, where the two values may differ; and neither version runs out of stack (the proof says nothing
      about how deep the stack gets). A function that calls itself in one version only has those calls executed
      instead, up to the loop bound. A call to either version's entry other than as a direct call is refused:
      to a known address (a constant function pointer, say), or through a pointer read only from read-only data
      (a const table of function pointers at a computed index) that can be either entry on some path. Assumed:
      a call through a pointer not known at proof time (passed in, or loaded from writable memory or through a
      pointer passed in) reaches neither version's entry; it is compared as an ordinary call (A4), as in
      mutual recursion. Likewise a jump through such a pointer (an argument register's entry value, or one read
      from memory at an address made of constants plus at most one such pointer: a field, a global, `s->ops->f`)
      lands in neither version's code: it is compared as a tail call (symex.Executor._through_pointer). A jump
      to any other target that isn't a constant (an index, arithmetic on the value, the return address, another
      register) is enumerated as a jump table or refused.
  A16. The recompiled C's own sections (its code, constants, string literals, jump tables and variables: one
      per output section of its link) may be anywhere a linker can put them, and the claim holds for every such
      placement (drdoom/placement.py; variables own<k>_<section>_shift, the distance from drdoom's address for
      the section, named assume_A16_* in certificates). As a linker places them, each section starts at a
      multiple of the smallest alignment of the C's input sections of its kind (a page at most: a linker
      aligns each input section by itself), lies in user address space (from 0x1000 and below 2**47 on x86-64; from 0x1000
      and below 2**48 on arm64), lies where every field of the relocations lld applied to the C's object still
      holds its value (assume_A16_fit_*; on x86-64 an R_X86_64_32 field below 4 GiB, an R_X86_64_32S field
      below 2 GiB, a PC32 or PLT32 field within 2 GiB of itself; on arm64 an adrp within 4 GiB of its
      instruction's page, an adr, literal load or conditional branch within 1 MiB, an ABS32 or PREL32 field in
      32 bits; other relocations constrain nothing, b and bl included, which a linker gives a thunk when they
      don't reach), and overlaps no other, no segment of the original, and neither the stack window nor the
      bytes above it (A2). That holds for drdoom's build of the C: it keeps every object whose address the code
      can observe out of mergeable sections, so no linker merges it with equal bytes elsewhere (equal string
      literals of the C and the original stay apart, which C leaves unspecified). The certificate header lists
      the sections, the relocations' fits, the segments and the stack window these are built from, and the
      sha256 of the build files (the C's object, its placement link) they come from. The
      original's symbols the C names stay where the original has them. The C's own read-only data is read as placed when the address is computed from
      one of its own addresses; other addresses that happen to land on it read unknown bytes, in both
      versions alike. drdoom's own layout satisfies all this (checked before each proof).
  A17. (Stated only in a proof that uses it, which is labelled, and whose certificate header lists each
      target.) A jump out of the function to the entry of a function in the binary (a function symbol at
      exactly that address; not a part split off a function, such as GCC's f.cold or LLVM's
      OUTLINED_FUNCTION_*, nor code inside another function, nor code the convention scan refuses; where no
      symbol says anything about the address, also the entry of a function in Ghidra's function list that lies
      in no other function's body, whose A17 line and label say that only Ghidra's analysis makes it a
      function's entry: a part split off a function that Ghidra lists as a function of its own would break
      this assumption) reaches a C function, which, as A4 and A10 assume of every callee, depends only on what a call passes it and the tail
      call compares: the argument registers its signature declares (at the declared widths), memory outside the
      jumper's stack window, the callee-saved registers, the stack pointer and the return address (and, on
      x86-64, the direction flag), never on what the jumper left in other registers, in the flags or in its
      dead stack frame. (At a jump to code that never returns the callee-saved registers and the return address
      are not compared, A12, so there the target depends on them no more than on any other leftover.) The same
      goes for a call to code in the binary that never returns (A12), whether or not a symbol names it (a
      compiler calls only function entries): it depends on its caller's callee-saved registers, return address
      and stack frame no more than on any other leftover, and of its stack above its entry it reads only the
      stack arguments its signature declares (compared at the call relative to the stack pointer): the two
      versions call it at different stack pointers, so anything else there is at a different address in each,
      and its stack pointer itself differs (it uses addresses in its own frame only as places, never as
      numbers: the check gives its second run a stack pointer of its own and leaves out, under this
      assumption, only stack addresses of its own it hands a callee).
      drdoom/borrow_ni.py first runs the target twice, with a small budget (its loop bound 1, 20000 steps, 32
      paths, 20M z3 units, a 120 s backstop), from entry states that agree on all that and differ in everything
      else: a tail call whose two runs can differ is refused; one where that check ends with no answer, or
      leaves out paths past its bound, frame bytes no run wrote or where an indirect jump lands in its own code,
      rests on this assumption, as does one whose runs differ only through the bits of an argument register
      above its declared argument, or (at a call) one whose caller's frame has no known size. At a call the
      second run's stack above the target's entry is fresh but for the declared stack arguments, so one that
      reads its caller's frame or above it is refused. A
      jump to other code in the binary is proven by that check, with nothing
      left out and within a larger budget, or refused.
  A18. (Stated only in a proof that uses it, with no label; its certificate header names each function.) An
      imported function whose name is on noreturn.py's list of library functions declared noreturn
      (noreturn.KNOWN: abort, exit, __assert_fail, __stack_chk_fail and others, each with the header
      declaration or the implementation it is taken from) is that library function, and never returns. Its
      code is in another binary and is not examined: the name is trusted, as C, POSIX and the C++ ABI reserve
      it. The certificate header names each such function the proof relies on, one line each, whether a path
      ends at a call of it or at code in the binary that ends in one (A12).
  A19. (Stated only in a proof that uses it, which is labelled; off unless asked for, check's frame_temps.) At a
      call that sees the frame (A7), let the floor be the lowest offset, from the entry stack pointer, of any frame
      address the function has handed out by then: passed to this call or an earlier one (in an argument
      register, x8, the static-chain register or a stack argument), or stored anywhere by the function before it
      (a store later overwritten counts). The callee neither reads nor writes a byte of the caller's live frame
      below the floor, its stack arguments excepted (the slots its signature declares, which it may also write,
      and the bytes A11 says it reads). This narrows A7: such a byte is not compared at the call, and each
      version finds its own value there afterwards. Nothing is left out at a call where no pointer into the
      frame has been handed out, where a stored value computed from the stack pointer has no known offset, on a
      path with a signed return address in the frame, nor at or after a call to code in the binary that is seen
      to reach below one of its argument registers (drdoom/belowptr.py: a search for counterexamples to the
      assumption, not a proof of it). Wrong for a callee that reaches below a pointer it is given (container_of,
      p[-1], a header before a buffer) in a way that search misses (an imported function, an indirect call, a
      pointer loaded from memory), that walks the stack (a backtrace, a conservative garbage collector), or that
      reads below the floor through an address it makes or is handed back some other way. Both versions must
      have the same floor at each call, else the verdict is UNSUPPORTED. The certificate defines each floor
      (assume_A19_ftfloor_<n>) and states it in an "; A19 floor" header line.
Relaxations (only with a label: Result.relaxed names them, the certificate header lists each place):
  "entry": at a call whose callee has no signature, an argument register the original never writes, past
      the function's own declared parameters, is the caller's junk and is not compared (trusts the declared
      parameter count).
  "al entry": (x86-64) at a call whose callee has no known signature, AL still holding its value at entry, in
      a function declared not variadic, is the caller's junk only if that declaration is right: not compared.
  "al": (x86-64) at a call whose callee is declared not variadic in both versions (and not by a signature its
      own proof bounds), AL is not compared where the original sets it to a vector-register count anyway, as for
      a variadic callee (trusts the declaration).
  "ret2": at such a call, the second result register still holding what an earlier callee left there is
      not compared when that callee's signature gives a result of at most 8 bytes or returns a struct
      through memory (trusts that declaration; and A10, labelled "clobber" when it matters).
  "site": at a call through a function pointer whose type the recovered C gives (check's site_sigs), the
      argument registers past the type's count, and the bits above a narrow argument, are not compared
      (trusts the type); also when the original's callee there has a signature of its own, for the arguments
      of that signature past the type's count. Its stack arguments are compared; the slots past them that the
      original stored (A11's run, likely its locals) are not; its result width is not used.
  "sret": (arm64) a function declared to return a struct through x8 has x0 left out at its return.
  "x8": (arm64) at a call whose callee is not declared sret (or has no signature; also when its own proof
      was done: Signature.trusted doesn't bound what the original callee reads in x8), x8 (where a
      struct-returning callee takes its result pointer) is not compared, unless it holds a frame address
      (then the frame model applies, as for any argument register) or what an earlier call left there (A10).
  "x8 entry": (arm64) at such a call, x8 still holding its value at entry, in a function not declared to
      return a struct through x8, is the caller's junk only if that declaration is right (the pipeline never
      declares one; if it is wrong, x8 is the caller's struct-return address, passed on): not compared.
  "stack": at an A11 call where the original leaves its last argument register unset (and doesn't pass its
      own last parameter there), the A11 bytes are not compared: the callee is assumed to read no stack
      argument. Wrong if an argument went on the stack anyway: a struct passed in memory, an __int128 or
      long double, a floating-point argument past the vector registers, an Apple arm64 variadic argument.
  "clobber": a register the original left untouched across earlier calls is not compared (at a call whose
      callee has no signature, or past a call-site type's count; the second result register; x8; also at a
      tail call), and its values from before those calls differ between the versions (A10).
  "varargs": at a call whose callee's signature (or the recovered C's function-pointer type) is variadic, an
      argument register past its named parameters is left out where it would be at a callee with no signature
      (what an earlier call left there, under A10 and "clobber"; the second result register as "ret2" says;
      the caller's value past this function's parameters, "entry"), when the versions can differ there: the
      callee is assumed to read no more variadic arguments than the original passes (its arguments, such as a
      format string or a count, decide that at run time, and no signature bounds it). Likewise (x86-64) XMM i at
      a variadic call where AL <= i. And (not on Apple arm64) at a call to a printf-family function by name whose
      format string the original passes as a constant in read-only data: every integer argument register past
      what that format's conversions read, whatever the original left there (drdoom/formats.py, G26); and at a
      call by name to a C library function whose variadic part has a fixed most (open, openat, fcntl, ioctl,
      sem_open, mq_open: formats.FIXED_VARARGS), every integer argument register past that most.
  "result": a direct callee's result register is taken to hold its result after the call, and the versions held
      different values there before it (A10).
  "fargs": at a call, a vector argument register the callee's signature declares no float or double in (or,
      at a callee with no signature, one the original leaves as it was at entry and that doesn't hold this
      function's own floating-point parameter) is not compared (A14; trusts the declaration).
  "fret": at the return of a function whose declared return type has no float part (void, an integer, a
      pointer, a struct of integers), the vector result registers (XMM0-1, v0-v3) are not compared (A14;
      trusts the declaration: callers of a function that really returns a float or double read XMM0 / d0).
  "fpflags": at a call, or at the return, where the versions ran different floating-point operations in some
      segment before it (entry to the first call, between two calls, the last call to this point: State.fops;
      the same instruction on the same operands raises the same flags, and a callee may set, clear or restore
      them), the exception flags (and arm64's QC) are not compared (A13): the callee, or the caller, is
      assumed not to read them.
  "dead": A6b: the original's accesses through an address that may be a frame address stay out of the stack
      below its stack pointer (the leftovers of finished calls). Given only when the proof is unsat no longer
      without A6b.
Struct returns (Signature.sret): x86-64 compares RAX (the struct's address) and not RDX; at a call to an
sret callee, arm64 compares x8, and x86-64 compares RDI as the first argument.
"""

from __future__ import annotations

import contextlib
import dataclasses
import hashlib
import re
import sys
import time
from dataclasses import dataclass, field

import z3

from drdoom import contract, decode_check, formats, prune, replayable
from drdoom.arch import Arch
from drdoom import checkbudget
from drdoom.symex import OutOfTime
from drdoom.symex import (BACKSTOP_MS, CLOBBER, CLOBBER2, ENTRY, FRESULT, OP, RESULT2, SET, SRET_PTR, STACK_ABOVE,
                          STACK_FLOOR, STATIC_CHAIN, STATIC_CHAIN_REG, Executor, Inputs, LoopFound, PathResult,
                          Program, Signature, Unsupported, _merge_ranges, _work, args_by_signature, budget,
                          clear_caches, float_refused, hit_backstop, simplify, site_register_count)

STACK_LO = STACK_FLOOR
STACK_HI = 0x7FFF_FFFF_0000
RECOMPILED_BASE = 0x6000_0000_0000

# The label of a proof under assumption A19. recheck/recheck.py has its own copy and demands this exact text.
A19_LABEL = ("callees neither read nor write this function's stack frame below the lowest frame address it has "
             "handed out by that call, their stack arguments excepted (assumption A19; wrong for a callee that "
             "reaches below a pointer it is given, walks the stack, or makes such an address itself)")


def a19_header_lines(floors) -> list[str]:
    """The certificate header lines of A19 for the floors (negative offsets from the entry stack pointer)."""
    return [f"; ASSUMES (not checked): A19: {A19_LABEL}",
            *[f"; A19 floor ftfloor_{-f}: this function's stack frame below entry sp{f} is left out at calls "
              "with this floor" for f in sorted(floors)]]

PROVEN, BOUNDED, COUNTEREXAMPLE, UNKNOWN, UNSUPPORTED, LOOP = (
    "PROVEN", "BOUNDED", "COUNTEREXAMPLE", "UNKNOWN", "UNSUPPORTED", "LOOP")

DEFAULT_LOOP_BOUND = 8
MAX_LOOP_PAIRS = 1024           # path pairs (A x B) allowed before a loop proof retries with a smaller bound
QUERY_FIRST_SHARE = 0.6        # G17: of the prover's time left, for the query at a bound K > 1 (rest: at K/2)
MAX_RECOVERED_BOUND = 127       # the most the recovered C is unrolled to keep a bound for the original (_check)

# Work budgets (z3 rlimit units, see symex.FEASIBLE_RLIMIT; about 5M units per CPU second on an M1), so a
# verdict does not depend on machine load. Margins over the largest use measured on the prover tests
# (on an M1): final query 5x (x86 copy_bytes, ~186M), cut 400x, the rest 2x-100x.
MAIN_RLIMIT = 1_000_000_000     # the equivalence query (~200 CPU s on an idle M1); `rlimit` overrides it
CUT_RLIMIT = 50_000_000         # can any input reach a cut path (unknown: the verdict stays BOUNDED)
# _original_bound: one budget for all its checks, spent in order from the largest bound down, so the first check
# (the claim at K) may use all of it. A loop that calls a function each time round needs ~200M units at K=8
# (a free-each-element loop, fresh corpus h3_st_free_header); 50M per check gave up there, and each give-up
# was retried at every smaller bound and then again with the recovered C unrolled further (most of 900 s).
ORIGINAL_BOUND_RLIMIT = 400_000_000
LAYOUT_RLIMIT = 10_000_000      # does drdoom's own layout satisfy A16 (placement.py): a few linear constraints
FRIENDLY_RLIMIT = 50_000_000    # a nicer counterexample (used up: the plain model is reported)
LEMMA_RLIMIT = 10_000_000       # one normaliser lemma in check_lemmas
# A query with floating-point terms is first given to z3's bit-blasting FP tactic, with at most this much of the
# query's budget (z3's default solver picks its general engine once arrays appear,
# 10-20x slower on these); unknown or a failed tactic -> the default solver with the whole budget.
FP_TACTIC_RLIMIT = 200_000_000
FP_TACTIC = ("simplify", "propagate-values", "solve-eqs", "elim-uncnstr", "qffpbv")


def bound_text(k: int) -> str:
    """What a BOUNDED(k) verdict covers (contract.bounded_text: one wording everywhere)."""
    return contract.bounded_text(k)


@dataclass
class Version:
    """One side of the comparison: the function's code and where it lives."""
    code: bytes
    base: int
    label: str
    parts: tuple = ()       # (address, bytes) of split-off cold parts, executed as part of the function


@dataclass
class Counterexample:
    regs: dict[str, int]
    mem_default: int
    mem: dict[int, int]
    call_results: dict[int, int]
    differs: list[str]
    call_results_hi: dict[int, int] = field(default_factory=dict)   # second return register, 16-byte results
    # What callee k left in the caller's frame: {k: {offset from the entry stack pointer: byte}} (F2).
    frame_out: dict[int, dict[int, int]] = field(default_factory=dict)
    # What callee k left in memory, {k: {address: byte}}: every byte of it the query reads (replay applies these).
    call_mem: dict[int, dict[int, int]] = field(default_factory=dict)
    # What callee k left in its declared stack-argument slots, {k: {offset from the first slot: byte}} (A8).
    args_out: dict[int, dict[int, int]] = field(default_factory=dict)
    # The bits above a narrow callee result under the strict model (Signature.ret_junk), each version's own:
    # {"original" / "recompiled": {k: the 64-bit junk value}}, for the result register and the second one.
    ret_junk: dict[str, dict[int, int]] = field(default_factory=dict)
    ret_hi_junk: dict[str, dict[int, int]] = field(default_factory=dict)
    # Vector registers at entry the query mentions ({"XMM0" / "q0": 128-bit value}), and the floating-point
    # results callees left in vector registers ({k: {vector register index: 64 bits, of which the declared
    # width counts}}): for replay to seed.
    vregs: dict[str, int] = field(default_factory=dict)
    call_fresults: dict[int, dict[int, int]] = field(default_factory=dict)


@dataclass
class Result:
    verdict: str
    reason: str = ""
    paths: tuple[int, int] = (0, 0)
    seconds: float = 0.0
    smt2: str | None = None
    counterexample: Counterexample | None = None
    bound: int | None = None        # BOUNDED: the loop bound K the claim is limited to
    # PROVEN with the normaliser: the original (un-normalised) query, and one SMT-LIB lemma per rewrite.
    # Together with smt2 they make the proof checkable without trusting drdoom (see lemma_certificate).
    original_smt2: str | None = None
    lemmas_smt2: str | None = None
    # PROVEN one path pair at a time (the whole query ran out of budget): one block per pair, see check_pairs.
    pairs_smt2: str | None = None
    # PROVEN / BOUNDED (format 2): the assumptions alone (must be sat), the feasibility queries the verdict
    # rests on (paths past the loop bound unreachable; must be unsat), and with the normaliser, the lemma
    # instances that tie the normalised query to the original (link_certificate). See certificate_files.
    assumptions_smt2: str | None = None
    feasible_smt2: str | None = None
    link_smt2: str | None = None
    # A loop that calls something: each feasibility query again with the stack tests dropped (prune.py), an
    # easier way to prove it, and the lemma instances that show it follows from the unrewritten one.
    feasible_pruned_smt2: str | None = None
    feasible_link_smt2: str | None = None
    assumptions: list[str] = field(default_factory=list)
    # Some solver call stopped at the wall-clock backstop instead of its work budget: the outcome may depend on
    # machine load (the reason says so when it decided the verdict). Never set when budgets decide.
    backstop: bool = False
    # PROVEN / BOUNDED that holds only because the prover left something out on the strength of a declaration
    # (see Differ._skip): what it assumes, as short label texts ("PROVEN (assumes ...)"), and one line per
    # place for the certificate header. Empty when the proof holds without them (checked by the solver).
    relaxed: list[str] = field(default_factory=list)
    relaxed_detail: list[str] = field(default_factory=list)
    # Why each callee a path ended at never returns (assumptions A12 and A18; noreturn.Analysis.why).
    noreturn_facts: list[str] = field(default_factory=list)
    # The imported library functions the proof takes to never return by their name (assumption A18), sorted.
    noreturn_library: list[str] = field(default_factory=list)
    # The tail-call targets the proof takes for C functions by assumption A17 (check's tail_assumed), one line
    # each, as the certificate header gives them.
    tail_assumed: list[str] = field(default_factory=list)
    # A proof that used the recursive-call rule (A15): the side queries and the stripping lemmas it rests on, one
    # block each, every (check-sat) unsat (recursion_certificate).
    recursion_smt2: str | None = None
    # UNSUPPORTED because the original's behaviour may depend on more than the self signature says (A15); a
    # caller with narrower callee signatures may try again.
    self_refused: bool = False
    # UNSUPPORTED because the versions differ only where the recompiled C's own sections are placed elsewhere
    # than drdoom links them (A16): the repair text for the C (placement.send_back). A mistake in the C, which
    # the pipeline sends back.
    placed: str = ""
    # The check's time budget (checkbudget, G17) stopped a pass: what it cost the verdict ("K=8 not explored: ..."),
    # or the reason itself says so (UNKNOWN). "" when the budget changed nothing.
    budget_note: str = ""
    # G17: the bound K whose main query the time budget stopped (check() then asks at K/2); None otherwise.
    query_timed_out: int | None = None


def assumptions(arch: Arch, inputs: Inputs, images: list[tuple[int, int]] | None = None,
                reads: frozenset[str] | tuple = ()) -> list[z3.BoolRef]:
    """Facts about the inputs every proof rests on (docs/trusted-base.md); named_assumptions
    gives each its name in the certificates.

    A3 is stated only for the argument registers in `reads`, the ones the original reads (original_reads):
    check() first explores the original without it, then explores the recovered C and asks the query with it.

    A6, addresses not computed from the entry stack pointer stay out of the frame, is added per memory
    access by the executor (symex.Executor._assume_outside_frame), since it constrains values the function
    loads or receives from callees, not only its inputs. It is not applied to what a callee that was given a
    pointer into the frame returned or left in memory: such a callee may hand back addresses in the frame.

    A7, out-parameters and local buffers (symex.Executor._frame_pointers, _frame_address_stored,
    the "frame" policy). The frame model is used for a callee when a frame address
    is in any argument register (at full width), the arm64 struct-return register x8, the static-chain register
    (R10 / x18, GCC nested functions), a stack argument its signature declares, or in any byte
    of the live frame (an undeclared stack argument, a field of an object it reaches), or when an earlier
    callee could reach the frame (it may have kept the pointer). Such a callee
      * may read and write every byte of the caller's live frame, from the stack pointer at the call to the
        entry stack pointer, the slots holding saved callee-saved registers and the link register included.
        Those bytes are compared at the call (relative to the entry stack pointer, so both versions must lay
        out their frames alike there; if they don't, the verdict is UNSUPPORTED), and what the callee leaves
        there is the same in both versions. Both versions share sp0, so the callee gets the same frame
        addresses in both;
      * doesn't write the caller's return address (x86-64: the slot at the entry stack pointer) or anything
        above the entry stack pointer;
      * doesn't return (in its result registers) an address below its stack pointer at the call, the address
        of a byte strictly inside that return address (x86-64) or a slot where the caller saved a register:
        one that held the entry value of a callee-saved or link register R at the first such call and that R
        is restored from at the exit (symex _handed_back_facts), unless it or an earlier callee was given that
        slot's address (review L1). A slot's first byte stays allowed (a one-past-the-end pointer, round 2
        N1); the object the original (never the recovered C, round 2 N2) accesses at exactly the returned
        address doesn't overlap such a slot. Found by how the slot is used, not by its content alone, so a C
        local holding such a value (`__builtin_frame_address(1)`) is not one. These facts constrain the
        callee's result (and, with the width of the original's access at exactly it, the object it points
        to), never the caller's accesses at an offset from it (review H0), and say nothing of pointers left
        in memory.
    Nothing here trusts the recovered C."""
    return [f for _, f in named_assumptions(arch, inputs, images, reads)]


def named_assumptions(arch: Arch, inputs: Inputs, images: list[tuple[int, int]] | None = None,
                      reads: frozenset[str] | tuple = ()) -> list[tuple[str, z3.BoolRef]]:
    """assumptions(), each with the name its assertion gets in a certificate (`assume_A2_align`,
    `assume_A3_RDI`, `assume_rodata_0x1000`: the assumption in this module's docstring it states; rodata:
    initial memory holds the binaries' read-only data). Names are unique. A3 is stated, and named, only for the
    registers in `reads` (as assumptions())."""
    sp0 = inputs.sp0
    # A2: aligned; [sp0 - stack_max, sp0 + STACK_ABOVE) doesn't wrap and misses every image segment.
    lo, above = inputs.stack_max, STACK_ABOVE
    a = [
        ("A2_align", (sp0 & (arch.stack_align - 1)) == arch.sp_mod_at_entry),
        ("A2_low", z3.UGE(sp0, lo)),
        ("A2_high", z3.ULE(sp0, 2**64 - above)),
    ]
    if images is None:
        images = list(inputs.readonly) + [(r, r + len(d)) for r, d in inputs.rodata if d]
    for start, end in _merge_ranges(images):
        a.append((f"A2_image_{start:#x}", z3.Or(z3.ULE(end, sp0 - lo), z3.ULE(sp0 + above, start))))
    for name in arch.arg_regs:
        if name not in reads:
            continue                    # the caller's junk: it may point anywhere (A3)
        v = inputs.named[name]
        a.append((f"A3_{name}", z3.Not(inputs.in_stack_window(v))))
        if arch.call_pushes_return:     # the return-address slot only exists once the call is made
            a.append((f"A3_{name}_return_address",
                      z3.Not(z3.And(z3.UGE(v, sp0), z3.ULT(v, sp0 + arch.pointer_bytes)))))
    if "DF" in inputs.named:
        a.append(("A5_DF", inputs.named["DF"] == 0))
    # initial memory holds both binaries' read-only data
    # (the bytes stated so far: those some read may land on, Inputs.note_read; coverage gap G12)
    a += [(f"rodata_{x:#x}", f) for x, f in zip(inputs.fact_addrs, inputs.facts)]
    if inputs.placement is not None:
        # A16: the C's own sections may be anywhere a linker can put them (their read-only data is read through
        # the placement, not stated as facts).
        a += inputs.placement.assumptions(_merge_ranges(images), sp0, lo, above)
    out, seen = [], set()
    for tag, f in a:
        name = "assume_" + re.sub(r"[^A-Za-z0-9_]", "_", tag)
        if name in seen:
            i = 2
            while f"{name}_{i}" in seen:
                i += 1
            name = f"{name}_{i}"
        seen.add(name)
        out.append((name, f))
    return out


def _untouched(x: z3.BitVecRef, entry: z3.BitVecRef) -> bool:
    """Whether x is the register's entry value itself, or its low bytes zero-extended (an argument read at a
    declared width by symex.args_by_signature): passed on untouched."""
    while z3.is_app_of(x, z3.Z3_OP_ZERO_EXT):
        x = x.arg(0)
    if z3.is_app_of(x, z3.Z3_OP_EXTRACT) and x.params()[1] == 0:
        x = x.arg(0)
    return x.eq(entry)


def original_reads(arch: Arch, inputs: Inputs, paths: list[PathResult], cuts: list[list[z3.BoolRef]],
                   entry: int) -> frozenset[str]:
    """The argument registers the original reads (A3): those whose entry value occurs, at any width, in its own
    path conditions (not the A7 facts about what callees returned) on complete and cut paths, in the address
    or value of a store, in a register it leaves at its exit (unless that register still holds its own entry
    value; none at a path's end at a call that never returns, where no register is compared), a return
    target, a read-only-store crash condition, or a call's target or arguments. A call
    argument that is the register's entry value passed on untouched counts only where the callee's signature
    declares that argument (not a variadic callee's extra registers), and not at a call to `entry`, the
    function itself, whose signature is the recovered C's. Built from the original's paths only."""
    nregs = len(arch.arg_regs)
    want = {inputs.named[n].get_id(): n for n in arch.arg_regs}
    found: set[str] = set()
    seen: set[int] = set()
    roots: list[z3.ExprRef] = []
    mems: set[int] = set()

    def memory(m) -> None:
        while m is not None and id(m) not in mems:
            mems.add(id(m))
            for addr, byte, _ in m.stores:
                roots.extend((addr, byte))
            m = m.prev

    for c in cuts:
        roots.extend(c)
    for p in paths:
        roots.extend(p.cond[:len(p.cond) - p.facts])
        roots.extend(h for h, _ in p.ro_faults)
        if p.ret_target is not None:
            roots.append(p.ret_target)
        for name, v in p.regs.items():
            if p.kind == "noreturn":
                break                   # no register is compared where a path ends at a call that never returns
            if name in inputs.named and name in arch.arg_regs and v.eq(inputs.named[name]):
                continue                # never touched: nothing read
            roots.append(v)
        memory(p.mem)
        for ev in p.events:
            roots.append(ev.target)
            memory(ev.mem)
            self_call = z3.is_bv_value(ev.target) and ev.target.as_long() == entry
            declared = len(ev.sig.arg_bytes) if ev.sig is not None and not self_call else 0
            for i, x in enumerate(ev.args):
                if i < nregs and i >= declared and _untouched(x, inputs.named[arch.arg_regs[i]]):
                    continue            # passed on as the caller left it: maybe junk the callee never reads
                roots.append(x)
            if ev.sret_ptr is not None:
                roots.append(ev.sret_ptr)
            roots.extend(ev.vraw)
    stack = list(roots)
    while stack and len(found) < len(want):
        t = stack.pop()
        i = t.get_id()
        if i in seen:
            continue
        seen.add(i)
        if i in want:
            found.add(want[i])
            continue
        stack.extend(t.children())
    return frozenset(found)


class _Executor(Executor):
    """symex.Executor that also reports the x86-64 direction flag at each exit (return or tail call): the ABI
    requires it clear there, so a version that leaves it set behaves differently (Differ._parts). At an
    ordinary call symex records it itself (CallEvent.df; Differ._event_parts)."""

    def _exit(self, st, kind, ret_target):
        res = super()._exit(st, kind, ret_target)
        if "DF" in self.inputs.named:
            res.regs["DF"] = self.reg(st, "DF")
        return res


# Parts of a difference that mean "the two frames are laid out differently where a callee can see them": the
# frame model can't compare those, so the verdict is UNSUPPORTED rather than a counterexample.
LAYOUT = "[frame layout] "


def _width(v: z3.BitVecRef, nbytes: int) -> z3.BitVecRef:
    return z3.Extract(nbytes * 8 - 1, 0, v) if nbytes * 8 < v.size() else v


@dataclass
class Twin:
    """A comparison the Differ left out because a declaration says it can't matter (a relaxation that needs a
    label): `cond` is what it would have added to the difference."""
    key: str                        # which assumption ("entry", "ret2")
    detail: str
    cond: z3.BoolRef
    who: str = ""                   # the callee it is about, for a label that names it ("fargs": its address)


_RESULT_VAR = re.compile(r"(?:call|self)\d+_(ret(_hi)?|fret\d+)")    # symex.Inputs.call_result / _hi / call_fresult


_PLACED_VAR = re.compile(r"own\d+_.*_shift")      # placement.Placement.vars: the C's own sections (A16)


def _may_hold_frame_address(e: z3.ExprRef, sp0: z3.ExprRef) -> bool:
    """Whether the value `e` (a frame byte: Differ._frame_parts) could be, or be part of, an address in this
    function's stack frame. Only a value built from the entry registers other than the stack pointer, initial
    memory (A2: no input points into a frame this call hasn't made yet) and the C's own section addresses (A16)
    can't. Anything else could: the stack pointer itself, and whatever a callee left (its results, the memory and
    frame bytes it leaves, registers it clobbers), which may be a frame address the function stored before the
    call (review of 3a03c33: after a call, a stored &local is the callee's frame_out symbol). Not in the address
    of a memory read or write: a byte read from the frame is addressed by it whatever it holds. A write's value
    counts. Not in a condition either (a true/false term carries no address: If(sp0 - 24 == &g, 1, old) holds 1
    or old)."""
    sp, seen, todo = sp0.get_id(), set(), [e]
    while todo:
        t = todo.pop()
        i = t.get_id()
        if i in seen:
            continue
        seen.add(i)
        if i == sp:
            return True
        if z3.is_select(t):
            todo.append(t.arg(0))                      # the memory read from, not where
        elif z3.is_store(t):
            todo.extend((t.arg(0), t.arg(2)))          # the memory and the value written, not where
        elif z3.is_app(t) and t.decl().kind() == z3.Z3_OP_UNINTERPRETED:
            name = t.decl().name()
            if t.num_args() or not (name.startswith("in_") or name == "mem0" or _PLACED_VAR.fullmatch(name)):
                return True
        elif z3.is_quantifier(t) or z3.is_var(t):
            return True                                # a lambda (borrow_ni's memory templates): not looked into
        else:
            todo.extend(c for c in t.children() if not z3.is_bool(c))
    return False


class Differ:
    """Builds 'these two paths behave differently' formulas, with named parts for explanations.

    After parts(pa, pb), `twins` holds the comparisons of that pair left out on the strength of a declaration
    (check() asks whether the proof needs them, and labels it if so)."""

    def __init__(self, inputs: Inputs, arch: Arch, sig: Signature, tail_rax=None, name_of=None, apple=False,
                 frame_temp_blind: bool = False):
        self.inputs = inputs
        # check(frame_temp_blind=True): frame bytes below every frame address a callee is pointed at are left out
        # (_frame_parts), only to look for another difference once one counterexample differed there alone.
        self.frame_temp_blind = frame_temp_blind
        self.arch = arch
        self.sig = sig
        self.tail_rax = tail_rax
        # A callee's import or symbol name from its address (noreturn.PathEnds.name_of; None: unknown), and whether
        # the code runs on Apple arm64: for the format strings of printf-family calls (_format_reads, G26).
        self.name_of = name_of
        self.apple = apple
        self.probe = z3.BitVec("probe_mem", 64)
        self._event_probes: dict[int, z3.BitVecRef] = {}
        self.twins: list[Twin] = []
        self._results_in: dict[int, tuple] = {}
        self._events_a: list = []               # the original's call events of the pair being compared

    def event_probe(self, k: int) -> z3.BitVecRef:
        if k not in self._event_probes:
            self._event_probes[k] = z3.BitVec(f"probe_call{k}_mem", 64)
        return self._event_probes[k]

    def mem_differs(self, ma, mb, probe) -> z3.BoolRef:
        return z3.And(z3.Not(self.inputs.in_stack_window(probe)), ma.byte(probe) != mb.byte(probe))

    def parts(self, pa: PathResult, pb: PathResult) -> list[tuple[str, z3.BoolRef]]:
        self.twins = []
        self._events_a = pa.events
        out = self._crash_parts(pa, pb)
        self._result_twins(pa, pb, out)
        return out

    def _result_twins(self, pa: PathResult, pb: PathResult, out: list[tuple[str, z3.BoolRef]]) -> None:
        """The model takes a direct callee's result register, after the call, to hold its result, the same in
        both versions (A4). A callee that returns nothing may leave the register as it was, and compilers that
        allocate registers across functions (GCC's -fipa-ra) keep live values there across such a call. If the
        two versions held different values there before the call, and this pair of paths uses the result
        (it occurs in a path condition or a compared part), the proof needs the label "result". Not when the
        original's value there is RAX at entry (x86-64: the caller's junk, which no compiler keeps for later)."""
        cand = []
        if pa.kind != pb.kind or len(pa.events) != len(pb.events):
            return
        entry_rax = self.inputs.named.get("RAX") if self.arch.name == "x86_64" else None
        for k, (ea, eb) in enumerate(zip(pa.events, pb.events)):
            other = {reg: chain for reg, chain, _ in eb.ret_pre}
            for reg, chain_a, var in ea.ret_pre:
                if reg not in other:
                    continue
                chain_b = other[reg]
                if entry_rax is not None and reg == "RAX" and chain_a[0][1].eq(entry_rax):
                    continue        # the original's RAX at entry: the caller's junk, which no compiler keeps
                cond = self._kept_differs(chain_a, chain_b, None)
                if cond is not None:
                    cand.append((k, reg, var, cond, chain_a[0][0]))
        if not cand:
            return
        own = [*pa.cond[:len(pa.cond) - pa.facts], *pb.cond[:len(pb.cond) - pb.facts]]     # not the A7 facts
        used = self._mentions([*own, *(c for _, c in out)], {v.get_id() for _, _, v, _, _ in cand})
        for k, reg, var, cond, first in cand:
            if var.get_id() in used:
                since = f"before call {first}" if first < k else "before the call"
                self.twins.append(Twin("result", f"call {k}: {reg} after the call is taken to be the callee's result; "
                                       f"the two versions held different values there {since}", cond))

    def _mentions(self, terms, ids: set[int]) -> set[int]:
        """Which of the callee-result variables with these ids occur in the terms. Memoised over the shared term
        graph for the whole check (Differ._results_in: term id -> the result variables under it)."""
        memo = self._results_in
        found: set[int] = set()
        for root in terms:
            stack = [(root, False)]
            while stack:
                t, done = stack.pop()
                i = t.get_id()
                if i in memo:
                    continue
                if done:
                    kids = t.children()
                    if not kids:
                        hit = (z3.is_const(t) and t.decl().kind() == z3.Z3_OP_UNINTERPRETED
                               and _RESULT_VAR.fullmatch(t.decl().name()) is not None)
                        memo[i] = (t, frozenset({i}) if hit else frozenset())
                    else:
                        acc = frozenset()
                        for c in kids:
                            acc = acc | memo[c.get_id()][1]
                        memo[i] = (t, acc)      # the term is kept alive, so its id is never reused
                    continue
                stack.append((t, True))
                stack.extend((c, False) for c in t.children() if c.get_id() not in memo)
            found |= memo[root.get_id()][1] & ids
        return found

    def _crash_parts(self, pa: PathResult, pb: PathResult) -> list[tuple[str, z3.BoolRef]]:
        plain = self._parts(pa, pb)
        if not pa.ro_faults and not pb.ro_faults:
            return plain
        # A store into read-only data or code crashes on hardware. Neither crashes: compare as usual. One
        # crashes: a difference. Both crash: compare what escaped before the crash, the calls made and what
        # each callee saw. Memory is not compared: nothing reads a crashed program's memory afterwards
        # (docs/equivalence.md), and a vectorised original crashes before its wide store lands while a byte loop has
        # already written the bytes below the read-only one.
        ha, hb = _any(pa.ro_faults), _any(pb.ro_faults)
        neither = z3.Not(z3.Or(ha, hb))
        out = [(name, z3.And(neither, c)) for name, c in plain]
        self.twins = [Twin(t.key, t.detail, z3.And(neither, t.cond), t.who) for t in self.twins]
        out.append(("a store into read-only memory (a crash on hardware) in one version only", ha != hb))
        both = z3.And(ha, hb)
        na, nb = _crash_calls(pa.ro_faults), _crash_calls(pb.ro_faults)
        out.append(("calls made before the read-only store crash", z3.And(both, na != nb)))
        for k, (ea, eb) in enumerate(zip(pa.events, pb.events)):
            before = z3.And(both, z3.ULT(z3.BitVecVal(k, 16), na))
            n = len(self.twins)
            for name, c in self._event_parts(k, ea, eb):
                out.append((f"{name} (before the read-only store crash)", z3.And(before, c)))
            self.twins[n:] = [Twin(t.key, t.detail, z3.And(before, t.cond), t.who) for t in self.twins[n:]]
        return out

    def _skip(self, k: int, ea, i: int, eb=None, y=None, varargs: bool = False
              ) -> tuple[bool, list[tuple[str, str, z3.BoolRef | None]]]:
        """Whether argument register i of the original's call event ea (a callee with no signature; varargs: or
        register i is past the named parameters of a variadic callee, _vararg_twin) is left out
        of the comparison (y: the rewrite's value there): (leave it out, [(label key, detail, condition or None
        for "it differs")]: the
        labelled relaxations leaving it out rests on, checked by _relaxations).

        The callee is the same in both versions (the targets are compared), so what it can rely on is what the
        original sets up for it. Left out:
          * CLOBBER: what an earlier call left in a register that never carries a result, passed on untouched.
            By the ABI it holds nothing the callee may use (A10), unless the calls since it was set left it
            unchanged (interprocedural register allocation, e.g. GCC's -fipa-ra): then it holds what it held
            before them. Labelled "clobber" when that can differ between the versions (_kept).
          * CLOBBER2 / RESULT2, the second result register untouched since call kk returned, when the rewrite's
            (eb) also passes on what its call kk left there: if it is part of kk's result, it is the same in
            both (kk's target and inputs are compared); if not, as CLOBBER.
          * CLOBBER2 otherwise: after a callee whose signature gives a result of at most 8 bytes (or a struct
            returned through memory). Right only if that (unchecked) declaration is: labelled "ret2"; and as
            CLOBBER.
          * ENTRY past this function's own declared parameters (and not variadic): the caller's junk, by the
            ABI, if the declared parameter count is right (unchecked): labelled "entry".
        Everything else is compared: registers the original writes, and its parameters passed straight
        through."""
        o = ea.reg_origin if ea.reg_origin is not None or not varargs else ea.var_origin
        if o is None or i >= len(o):
            return False, []
        reg = self.arch.arg_regs[i]
        obs = None if eb is None else eb.reg_origin if eb.reg_origin is not None or not varargs else eb.var_origin
        ob = obs[i] if obs is not None and i < len(obs) else None
        by_b = eb.clobbered_by.get(i) if eb is not None else None
        if o[i] in (CLOBBER, CLOBBER2, RESULT2):
            kept = self._kept(k, reg, ea.clobbered_by.get(i), by_b, y)
        if o[i] in (CLOBBER2, RESULT2) and ob in (CLOBBER2, RESULT2) and by_b is not None \
                and ea.clobbered_by.get(i, (None,))[0] is not None and ea.clobbered_by[i][0] == by_b[0]:
            return True, kept
        if o[i] in (CLOBBER, CLOBBER2):
            kk, t = ea.clobbered_by.get(i, (None, None, ()))[:2]
            who = f"call {kk}" + (f" (to {t.as_long():#x})" if t is not None and z3.is_bv_value(t) else "")
            if o[i] == CLOBBER:
                return True, kept
            what = ("returns a struct through memory" if self._sret_callee(kk)
                    else "gives a result of at most 8 bytes")
            return True, [("ret2", f"call {k}: {reg} is what {who} left there; that callee's signature {what}, so "
                           "it is assumed to hold no part of its result", None)] + kept
        if o[i] == ENTRY and not self.sig.variadic and i >= len(self.sig.arg_bytes):
            n = len(self.sig.arg_bytes)
            return True, [("entry", f"call {k}: {reg} still holds its value at entry and is past this function's "
                           f"{n} declared parameter(s), so the callee (no known signature) is assumed not to read it",
                           None)]
        return False, []

    def _sret_callee(self, kk) -> bool:
        """Whether the original's call kk is to a callee declared to return a struct through memory."""
        evs = self._events_a
        sig = evs[kk].sig if kk is not None and kk < len(evs) else None
        return sig is not None and sig.sret

    def _kept(self, k: int, reg: str, by_a, by_b, y) -> list[tuple[str, str, z3.BoolRef]]:
        """A register the original passes to call k untouched since earlier calls left it (by_a: CallEvent.
        clobbered_by entry), left out of the comparison: what that rests on. By the ABI it is junk, which the
        callee doesn't read (A10). But direct callees may leave it unchanged, and compilers that allocate
        registers across functions (GCC's -fipa-ra) keep live values there across such calls. Then the
        original passes the value it held before those calls, and the rewrite (by_b, or its value y if it set
        the register since) its own value after the same calls: if those can differ, the label "clobber"."""
        cond = self._kept_differs(by_a[2] if by_a else (), by_b[2] if by_b else None, y)
        if cond is None:
            return []
        first = by_a[2][0][0]
        return [("clobber", f"call {k}: {reg} is not compared; the original last set it before call {first}, and "
                 f"the calls since are assumed to have changed it (it would differ if they had left it as it was)",
                 cond)]

    @staticmethod
    def _kept_differs(chain_a: tuple, chain_b: tuple | None, y) -> z3.BoolRef | None:
        """Whether the two versions' values would differ if the calls of chain_a (CallEvent.clobbered_by) left
        the register unchanged: None when they can't differ, or when an indirect call among them breaks the
        chain (no compiler keeps a value in a caller-saved register across a call through a pointer, so the
        register then holds that call's junk)."""
        if not chain_a or not all(direct for _, _, direct in chain_a):
            return None
        first, xa = chain_a[0][0], chain_a[0][1]
        xb = y
        if chain_b:
            at = {j: v for j, v, _ in chain_b}
            xb = at.get(first, chain_b[0][1] if chain_b[0][0] > first else None)
        if xb is None or xa.eq(xb):
            return None
        return xa != xb

    def _event_parts(self, k: int, ea, eb) -> list[tuple[str, z3.BoolRef]]:
        self._flag_parts(f"call {k}", ea.fops, eb.fops)
        if ea.tail != eb.tail:
            return [(f"call {k} tail-call mismatch", z3.BoolVal(True))]
        out = [(f"call {k} target", ea.target != eb.target)]
        pa, pb = ea.frame_ptrs, eb.frame_ptrs
        xs, ys = ea.args, eb.args
        # The rewrite's call goes through a pointer whose type the recovered C gives, and the original's has no
        # signature: read the original's registers and stack the same way (item 2). Not trusted: what the type
        # leaves out is a labelled relaxation ("site").
        site = eb.site if ea.reg_origin is not None else None
        if site is not None:
            xs = args_by_signature(self.arch, site, ea.raw, lambda: ea.al,
                                   lambda i, nb: ea.mem.load(ea.stack_at + 8 * i, nb))
        n = min(len(xs), len(ys))
        for i, (x, y) in enumerate(zip(xs, ys)):
            if i in pa or i in pb:
                out.extend(self._frame_pointer_parts(k, i, pa.get(i), pb.get(i), declared=True))
                continue
            if site is not None:
                skip, why = self._skip(k, ea, i, eb, y, varargs=True) if self._past_named(site, i) else (False, [])
                if skip:
                    self._skip_twins(why, x, y)
                    self._vararg_twin(k, ea, site, i, x, y)
                    continue
                out.append((f"call {k} argument {i}", x != y))
                w = site.arg_bytes[i] if i < len(site.arg_bytes) else 8
                if i < len(self.arch.arg_regs) and w < 8 and not ea.raw[i].eq(eb.raw[i]):
                    self.twins.append(Twin("site", f"call {k}: only the low {w} byte(s) of {self.arch.arg_regs[i]} "
                                           f"are compared (its function-pointer type declares a {w}-byte argument)",
                                           ea.raw[i] != eb.raw[i]))
                continue
            varargs = ea.reg_origin is None and self._past_named(ea.sig, i)
            skip, why = self._skip(k, ea, i, eb, y, varargs)
            if not skip and ea.reg_origin is None and self._format_unread(k, ea, i, x, y):
                continue
            if not skip:
                out.append((f"call {k} argument {i}", x != y))
            self._skip_twins(why, x, y)
            if skip and varargs:
                self._vararg_twin(k, ea, ea.sig, i, x, y)
        if eb.site is not None and site is None:
            # The original's callee has a signature of its own: what the rewrite's type leaves out of it is read
            # from the rewrite's registers and stack by that signature, and left out only with the label "site"
            # (review PARTB R5).
            osig = ea.sig or ea.site
            yfull = args_by_signature(self.arch, osig, eb.raw, lambda: eb.al,
                                      lambda i, nb: eb.mem.load(eb.stack_at + 8 * i, nb)) if osig else []
            nregs = len(self.arch.arg_regs)
            for i in range(len(ys), min(len(xs), len(yfull))):
                if i in pa or i in pb or xs[i].eq(yfull[i]):
                    continue
                where = self.arch.arg_regs[i] if i < nregs else f"argument {i}"
                self.twins.append(Twin("site", f"call {k}: {where} is not compared (past the {len(ys)} argument(s) "
                                       "its function-pointer type declares)", xs[i] != yfull[i]))
        if site is not None:
            m = site_register_count(self.arch, site)
            for j in range(m, len(self.arch.arg_regs)):
                if j in pa or j in pb:
                    continue            # frame pointers: below
                if ea.reg_origin[j] == CLOBBER:
                    for key, detail, cond in self._kept(k, self.arch.arg_regs[j], ea.clobbered_by.get(j),
                                                        eb.clobbered_by.get(j), eb.raw[j]):
                        self.twins.append(Twin(key, detail, cond))
                    continue
                if ea.raw[j].eq(eb.raw[j]):
                    continue
                self.twins.append(Twin("site", f"call {k}: {self.arch.arg_regs[j]} is not compared (past the {m} "
                                       "argument register(s) its function-pointer type declares)",
                                       ea.raw[j] != eb.raw[j]))
        for i in sorted((set(pa) | set(pb)) - set(range(n)) - {SRET_PTR}):
            what = f"static-chain register ({STATIC_CHAIN_REG[self.arch.name]})" if i == STATIC_CHAIN else ""
            out.extend(self._frame_pointer_parts(k, i, pa.get(i), pb.get(i), declared=False, what=what))
        out.extend(self._sret_parts(k, ea, eb))
        out.extend(self._al_parts(k, ea, eb, site))
        if not ea.tail and ea.df is not None and eb.df is not None and not ea.df.eq(eb.df):
            # x86-64: the ABI requires the direction flag clear at a call; a callee's string instructions run
            # backwards when it is set (a tail call's is compared at the exit, Differ._parts).
            out.append((f"call {k} direction flag (DF)", ea.df != eb.df))
        out.extend(self._float_arg_parts(k, ea, eb))
        out.extend(self._stack_parts(k, ea, eb))
        out.extend(self._frame_parts(k, ea, eb))
        out.append((f"call {k} memory seen by callee", self.mem_differs(ea.mem, eb.mem, self.event_probe(k))))
        return out

    def _skip_twins(self, why, x, y) -> None:
        """The Twins of what _skip says leaving out argument (x, y) rests on."""
        for key, detail, cond in why:
            if cond is not None:
                self.twins.append(Twin(key, detail, cond))
            elif not x.eq(y):
                self.twins.append(Twin(key, detail, x != y))

    def _past_named(self, view: Signature | None, i: int) -> bool:
        """Whether argument register i is past the named parameters of `view`, a variadic signature or call-site
        type."""
        return view is not None and view.variadic and len(view.arg_bytes) <= i < len(self.arch.arg_regs)

    def _format_unread(self, k: int, ea, i: int, x, y) -> bool:
        """Whether argument register i of the original's call k, to a variadic C library callee, is past what
        the call reads (coverage gap G26): a printf-family callee whose format is a constant string in
        read-only data (formats.registers_read) reads its named parameters, as the C library defines them, and
        no more of its variadic arguments than the format asks for; a FIXED_VARARGS one at most a fixed count.
        Asked for every register, not only those past the signature's named parameters: the signature merges
        every call of the callee, so one call passing more arguments makes them look named. Left out then, with the label "varargs" where the versions can pass
        different values there. Not on Apple arm64 (variadic arguments go on the stack there), nor for a
        signature with float or struct-return parameters (the register count would not be the parameter count)."""
        sig = ea.sig
        if self.name_of is None or self.apple or sig is None or not sig.variadic or sig.has_float or sig.sret \
                or i >= len(self.arch.arg_regs) or not z3.is_bv_value(ea.target):
            return False
        name = self.name_of(ea.target.as_long())
        if not name:
            return False

        def arg(j: int) -> int | None:
            if j >= len(ea.raw):
                return None
            f = z3.simplify(ea.raw[j])
            return f.as_long() if z3.is_bv_value(f) else None
        got = formats.call_reads(name, len(sig.arg_bytes), arg, self.inputs.rodata_value)
        if got is None or i < got[0]:
            return False
        if not x.eq(y):
            t = ea.target.as_long()
            self.twins.append(Twin("varargs", f"call {k} (to {name} at {t:#x}): {self.arch.arg_regs[i]} is not "
                                   f"compared ({got[1]}), so the callee is assumed not to read it as a variadic "
                                   "argument", x != y))
        return True

    def _vararg_twin(self, k: int, ea, view: Signature, i: int, x, y) -> None:
        """Argument register i of call k, past the named parameters of a variadic callee (`view`), left out by
        _skip's rules: the original leaves junk there (what an earlier call left, or its caller's value past
        this function's parameters). Whether the callee reads it is decided at run time by its arguments (a
        format string, a count), which no signature bounds; a callee that reads more variadic arguments than the
        original passes reads that junk (a bug in the original, such as printf("%d %d", x)). So the label
        "varargs" wherever the versions can pass different values there."""
        if x.eq(y):
            return
        reg = self.arch.arg_regs[i]
        o = (ea.reg_origin if ea.reg_origin is not None else ea.var_origin)[i]
        t = ea.target
        to = f" (to {t.as_long():#x})" if z3.is_bv_value(t) else ""
        by = ea.clobbered_by.get(i)
        what = (f"what call {by[0]} left there" if o != ENTRY and by is not None and by[0] is not None
                else "its value at entry")
        n = len(view.arg_bytes)
        self.twins.append(Twin("varargs", f"call {k}{to}: {reg} is not compared (past the {n} named parameter(s) of "
                               f"a variadic callee, and the original leaves {what} in it), so the callee is assumed "
                               "not to read it as a variadic argument", x != y))

    def _al_parts(self, k: int, ea, eb, site) -> list[tuple[str, z3.BoolRef]]:
        """x86-64 AL at call k: a variadic or unprototyped callee reads it as the number of vector registers the
        call uses. `site`: the call-site type the original's arguments were read by (_event_parts), or None.

          * Both versions' callee views (signature or call-site type) are variadic: AL is one of the arguments
            (args_by_signature), compared there.
          * One view is variadic: compared here.
          * Neither is, and the callee has no known signature in at least one version: compared when the
            original sets AL to a vector-register count (a constant from 0 to 8: what a compiler emits for a
            variadic or unprototyped call), or passes on its own AL in a function declared variadic. Its AL still
            holding its value at entry in a function declared not variadic is left out with the label "al entry".
            Anything else (a value the original computed for another purpose, what an earlier call left) is not
            a vector-register count, so by A10 the callee isn't variadic: not compared.
          * Both views have a signature that isn't variadic: compared nowhere when both are trusted (the
            callee's own proof bounds what it reads); otherwise, when the original sets AL to a count, left out
            with the label "al" (the declaration says the callee isn't variadic; the original treats it as if
            it were)."""
        if ea.al is None or eb.al is None:
            return []
        va = site if site is not None else (ea.sig or ea.site)
        vb = eb.sig or eb.site
        a_var, b_var = va is not None and va.variadic, vb is not None and vb.variadic
        if a_var and b_var:
            return []
        xa, xb = simplify(ea.al), simplify(eb.al)
        if xa.eq(xb):
            return []
        what = f"call {k} AL (the vector-register count a variadic callee reads)"
        if a_var or b_var:
            return [(what, xa != xb)]
        count = z3.is_bv_value(xa) and xa.as_long() <= 8
        if va is None or vb is None:
            if count:
                return [(what, xa != xb)]
            rax = self.inputs.named.get("RAX")
            if rax is not None and xa.eq(simplify(z3.ZeroExt(56, z3.Extract(7, 0, rax)))):
                if self.sig.variadic:
                    return [(what, xa != xb)]
                self.twins.append(Twin("al entry", f"call {k}: AL still holds its value at entry and this function is "
                                       "declared not variadic, so the callee (no known signature) is assumed not "
                                       "to read it", xa != xb))
            return []
        if count and not (va.trusted and vb.trusted):
            t = ea.target
            who = f"{t.as_long():#x}" if z3.is_bv_value(t) else f"the callee of call {k}"
            self.twins.append(Twin("al", f"call {k} (to {who}): AL is not compared (the callee is declared not "
                                   f"variadic, but the original sets AL to {xa.as_long()} before the call, as for a "
                                   "variadic one)", xa != xb, who))
        return []

    def _float_arg_parts(self, k: int, ea, eb) -> list[tuple[str, z3.BoolRef]]:
        """The vector argument registers at call k (assumption A14). Compared:
        each float or double argument either version's signature for the callee declares, in the low 4 or 8
        bytes of its register (the rest is junk under both ABIs); for an x86-64 variadic callee, every XMM i
        whole (va_arg of a vector type reads all 16 bytes) when i < AL. The others the callee may still read
        if its signature is wrong: compared only with the label "fargs", like an argument register past a
        declared count, unless the original passes on what an earlier call left there (junk, A10: labelled
        "clobber" if those calls may have left it as it was). At a call whose callee has no signature, every vector argument register the original writes,
        and one holding this function's own floating-point parameter, is compared at its full 16 bytes."""
        regs = self.arch.vector_arg_regs
        if not regs or not ea.vraw or not eb.vraw:
            return []
        decl: dict[int, int] = {}
        # Not a call-site type's (eb.site: the recovered C's function-pointer type, Part B item 2): it would
        # narrow the original's register unlabelled. The original's call then has no signature (as for its
        # integer arguments, read the original's way), and the no-signature rules below apply.
        for i, w in (*ea.fdecl, *(eb.fdecl if eb.site is None else ())):
            decl[i] = max(decl.get(i, 0), w)
        own = {i for i, _ in self.sig.float_args}
        t = ea.target
        who = f"{t.as_long():#x}" if z3.is_bv_value(t) else f"the callee of call {k} (through a pointer)"
        out = []
        for i, name in enumerate(regs):
            xa, xb = ea.vraw[i], eb.vraw[i]
            if i in decl:
                w = decl[i]
                out.append((f"call {k} floating-point argument in {name}", _width(xa, w) != _width(xb, w)))
            if ea.fvariadic or eb.fvariadic:
                # The callee's va_arg may take a vector from XMM i (all 16 bytes), whatever the call site's
                # argument types say (a named parameter too, kept simple: only ever more is compared).
                if not xa.eq(xb):
                    al = ea.al if ea.al is not None else eb.al
                    out.append((f"call {k} {name} (all 16 bytes: read by a variadic callee when AL > {i})",
                                xa != xb if al is None else z3.And(z3.UGT(al, i), xa != xb)))
                    if al is not None:
                        # AL <= i: by the ABI the callee reads no variadic float from XMM i, unless it reads more
                        # variadic arguments than the original passes (printf("%f %f", x)): as "varargs" for
                        # the integer registers past the named parameters (_vararg_twin).
                        self.twins.append(Twin("varargs", f"call {k} (to {who}): {name} is not compared where AL "
                                               f"<= {i} (a variadic callee reads it only when AL > {i}), so the "
                                               "callee is assumed not to read it as a variadic argument",
                                               z3.And(z3.ULE(al, i), xa != xb)))
                continue
            if i in decl or xa.eq(xb):
                continue
            o = ea.vorigin[i]
            if o == FRESULT:
                # What an earlier call's floating-point result left: its low 8 bytes are that result (the same
                # in both versions), compared as an argument (with a signature that doesn't declare it: only
                # with the label "fargs"); the rest is what that call left, junk under A10 as below.
                lo = _width(xa, 8) != _width(xb, 8)
                if not ea.fsig:
                    out.append((f"call {k} vector register {name} (low 8 bytes: an earlier call's result)", lo))
                elif not _width(xa, 8).eq(_width(xb, 8)):
                    self.twins.append(Twin("fargs", f"call {k} (to {who}): the low 8 bytes of {name} are not "
                                           "compared (the callee's signature declares no floating-point argument "
                                           "there)", lo, who))
                hi_a, hi_b = z3.Extract(127, 64, xa), z3.Extract(127, 64, xb)
                if not hi_a.eq(hi_b):
                    by_b = eb.vby.get(i) if eb.vorigin[i] in (CLOBBER, FRESULT) else None
                    for key, detail, cond in self._kept(k, name, ea.vby.get(i), by_b, xb):
                        self.twins.append(Twin(key, detail, cond))
                continue
            if o == CLOBBER:
                by_b = eb.vby.get(i) if eb.vorigin[i] == CLOBBER else None
                for key, detail, cond in self._kept(k, name, ea.vby.get(i), by_b, xb):
                    self.twins.append(Twin(key, detail, cond))
                continue
            if not ea.fsig and (o == SET or i in own):
                out.append((f"call {k} vector register {name}", xa != xb))
                continue
            why = ("the callee's signature declares no floating-point argument there" if ea.fsig else
                   "the callee has no known signature, and the original leaves it as it was at entry")
            self.twins.append(Twin("fargs", f"call {k} (to {who}): {name} is not compared ({why})", xa != xb, who))
        return out

    def _flag_parts(self, where: str, fa: tuple, fb: tuple) -> None:
        """The floating-point exception flags at a call or at the return (A13). They are sticky, and a callee
        may also set, clear or restore them, so they are compared segment by segment (CallEvent.fops: the
        operations, symex.FloatOp, between entry, each call and this point): the same flags at entry, the same
        callees (compared) and the same operations in every segment leave the same flags. Where a segment
        differs they are not compared: the label "fpflags" (the condition is the pair of paths itself)."""
        if fa == fb:
            return
        j = next((i for i, (x, y) in enumerate(zip(fa, fb)) if x != y), min(len(fa), len(fb)) - 1)
        start = "entry" if j == 0 else f"call {j - 1}"
        end = where if j >= len(fa) - 1 else f"call {j}"
        self.twins.append(Twin("fpflags", f"{where}: the floating-point exception flags are not compared (the "
                               f"versions ran different floating-point operations between {start} and {end})",
                               z3.BoolVal(True)))

    def _float_return_parts(self, pa: PathResult, pb: PathResult) -> list[tuple[str, z3.BoolRef]]:
        """The function's floating-point result (Signature.float_ret), in the low 4 or 8 bytes of each declared
        register. A function declared to return a float part has its result where that type puts it: the other
        vector result registers are not compared (A14: callers read the declared parts only, as RDX / x1 past
        a declared 8-byte integer result). A function whose declared return type has no float part (void, an
        integer, a pointer, a struct of integers) has XMM0-1 / v0-v3 left out only with the label "fret":
        that type is the C's word, and if the original really returns a double its callers read XMM0 / d0
        (the integer register is compared either way, so the type alone can't be checked). The same rule for
        every such type, whatever ret_bytes says: the pipeline's strict pass compares RAX / x0 whole even for
        void (ret_bytes 8), so ret_bytes can't tell void from long here. Not labelled: both versions return
        what the same call left there (junk; the label "clobber" if the calls may have left the register as
        it was before them, A10)."""
        out = []
        decl = dict(self.sig.float_ret)
        for i, name in enumerate(self.arch.vector_ret_regs):
            xa, xb = pa.regs[name], pb.regs[name]
            if i in decl:
                w = decl[i]
                out.append((f"floating-point return value ({name})", _width(xa, w) != _width(xb, w)))
                continue
            if decl or xa.eq(xb):
                continue
            oa, ob = pa.vorigin.get(name), pb.vorigin.get(name)
            if oa is not None and ob is not None and oa[0] in (CLOBBER, FRESULT) and ob[0] in (CLOBBER, FRESULT) \
                    and oa[1] is not None and ob[1] is not None and oa[1][0] == ob[1][0]:
                # Both return what the same call left there: junk to any caller (A10), unless that call and the
                # ones since left the register as it was before them (_kept): then the earlier values return.
                cond = self._kept_differs(oa[1][2], ob[1][2], xb)
                if cond is not None:
                    self.twins.append(Twin("clobber", f"{name} is not compared at the return (the declared return "
                                           f"type has no floating-point part, and both versions return what call "
                                           f"{oa[1][0]} left there; the calls since the original last set it are "
                                           "assumed to have changed it)", cond))
                continue
            self.twins.append(Twin("fret", f"{name} is not compared at the return (the declared return type has no "
                                   "floating-point part)", xa != xb))
        return out

    def _stack_parts(self, k: int, ea, eb) -> list[tuple[str, z3.BoolRef]]:
        """Stack arguments no signature describes (CallEvent.stack_bytes; assumption A11): the bytes the original
        stored in the run of slots above the stack pointer at the call, compared 8-byte slot by slot (only the
        bytes the original stored). Compared outright when the call can have stack arguments by its registers
        alone: the original sets its last argument register (or passes its own last parameter there), or the
        callee's signature says so (a plain one declares stack arguments; a call-site or variadic one declares
        every argument register). Otherwise only a struct passed in memory (or an Apple arm64
        variadic call) puts arguments on the stack, and what is there is likely the original's locals: left
        out with the label "stack". Not when both versions' callee saw the frame (the frame is compared)."""
        if ea.stack_bytes is None or not ea.stack_bytes or eb.stack_at is None:
            return []
        if ea.frame is not None and eb.frame is not None:
            return []
        nregs = len(self.arch.arg_regs)
        full = (ea.stack_full or eb.stack_full or ea.stack_last == SET
                or (ea.stack_last == ENTRY and (self.sig.variadic or len(self.sig.arg_bytes) >= nregs)))
        slots: dict[int, int] = {}
        for d in ea.stack_bytes:
            slots[d // 8] = slots.get(d // 8, 0) | (0xFF << (8 * (d % 8)))
        # The rewrite's call goes through a pointer whose type the recovered C gives, the original's has no
        # signature: the type's own stack arguments are compared (Differ._call_parts reads them), the slots past
        # them are left out with the label "site" (coverage gap G13: OpenSSL's msg_callback, seven arguments,
        # where the slots past the seventh hold each version's own locals).
        declared = (max(0, len(eb.site.arg_bytes) - nregs)
                    if eb.site is not None and ea.reg_origin is not None and not eb.site.variadic else None)
        out = []
        for slot, mask in sorted(slots.items()):
            x = ea.mem.load(ea.stack_at + 8 * slot, 8) & mask
            y = eb.mem.load(eb.stack_at + 8 * slot, 8) & mask
            if declared is not None and slot >= declared:
                if not x.eq(y):
                    self.twins.append(Twin("site", f"call {k}: stack slot {slot} above the stack pointer is not "
                                           f"compared (past the {declared} stack argument(s) its function-pointer "
                                           "type declares)", x != y))
            elif full:
                out.append((f"call {k} stack argument {slot} (undeclared)", x != y))
            elif not x.eq(y):
                self.twins.append(Twin("stack", f"call {k}: stack slot {slot} above the stack pointer is not compared "
                                       f"(the original leaves {self.arch.arg_regs[-1]} unset, so the callee is "
                                       "assumed to take no stack arguments)", x != y))
        return out

    def _sret_parts(self, k: int, ea, eb) -> list[tuple[str, z3.BoolRef]]:
        """arm64: x8, the struct-return pointer, at a callee declared sret (compared) or not (left out only with
        the label "x8", unless it is what an earlier call left there: A10). A frame address in it is modelled
        like one in any argument register (the callee may reach the frame)."""
        if ea.sret_ptr is None and eb.sret_ptr is None:
            return []
        what = "struct-return pointer (x8)"
        fa, fb = ea.frame_ptrs.get(SRET_PTR), eb.frame_ptrs.get(SRET_PTR)
        if fa is not None or fb is not None:
            return self._frame_pointer_parts(k, SRET_PTR, fa, fb, declared=ea.sret_declared or eb.sret_declared,
                                             what=what)
        if ea.sret_ptr is None or eb.sret_ptr is None:
            # One version's callee is declared sret or has no signature, the other's is declared otherwise.
            if ea.sret_declared or eb.sret_declared:
                return [(f"call {k} {what}: passed in one version only", z3.BoolVal(True))]
            return []
        if ea.sret_declared:
            return [(f"call {k} {what}", ea.sret_ptr != eb.sret_ptr)]
        if ea.sret_origin == CLOBBER:
            # A10: what an earlier call left there, unless those calls left it unchanged.
            for key, detail, cond in self._kept(k, "x8", ea.sret_by, eb.sret_by if eb.sret_origin == CLOBBER else None,
                                                eb.sret_ptr):
                self.twins.append(Twin(key, detail, cond))
            return []
        if not ea.sret_ptr.eq(eb.sret_ptr):
            if ea.sret_origin == ENTRY and not self.sig.sret:
                # The caller's junk if this function's declaration (no struct returned through x8) is right. If
                # it is wrong, this is the caller's struct-return address, passed on (review PARTB R1): the
                # pipeline never declares a function sret, so this rests on the recovered C's return type.
                self.twins.append(Twin("x8 entry", f"call {k}: x8 is not compared (it still holds its value at "
                                       "entry, and this function is declared to return no struct through x8, so "
                                       "it is assumed to hold nothing the callee reads)", ea.sret_ptr != eb.sret_ptr))
                return []
            why = ("is not declared to return a struct" if ea.reg_origin is None and ea.site is None
                   else "has no known signature")
            self.twins.append(Twin("x8", f"call {k}: x8 is not compared (the callee {why}, so it is assumed not "
                                   "to return one through x8)", ea.sret_ptr != eb.sret_ptr))
        return []

    @staticmethod
    def _frame_pointer_parts(k: int, i: int, ca: int | None, cb: int | None,
                             declared: bool, what: str = "") -> list[tuple[str, z3.BoolRef]]:
        """Argument i of call k points into the frame (at offset ca / cb from the entry stack pointer) in at
        least one version. Raw frame addresses are not compared, their places in the frame are."""
        what = what or f"argument {i}"
        if ca is not None and cb is not None:
            if ca == cb:
                return []
            return [(LAYOUT + f"call {k} {what} points to entry sp{ca:+d} vs sp{cb:+d}", z3.BoolVal(True))]
        # A frame pointer in one version only: a difference for a declared argument; in a register the
        # prototype doesn't declare, the callee may never look at it.
        tag = "" if declared else LAYOUT
        return [(tag + f"call {k} {what}: a pointer into the stack frame in one version only", z3.BoolVal(True))]

    def _frame_parts(self, k: int, ea, eb) -> list[tuple[str, z3.BoolRef]]:
        """The live frame callee k can see (F2): its bytes, relative to the entry stack pointer. With
        frame_temp_blind, the bytes below the lowest frame address in either version's arguments are left out,
        when both versions pass one and no frame byte of either could hold a frame address (_may_hold_frame_address:
        so not after an earlier call left the frame's bytes unknown) (replay.SKIP_FRAME_TEMP's
        bytes, or fewer: replay also counts addresses stored in the frame as pointed at)."""
        fa, fb = ea.frame, eb.frame
        if fa is None and fb is None:
            return []
        if fa is None or fb is None:
            # Visible in one version only because that version keeps a frame address in its frame (a spill,
            # a local holding &other): a layout difference, unless the address is passed as an argument.
            only = (ea if fa is not None else eb).frame_stored_only
            return [((LAYOUT if only else "") + f"call {k}: the callee can see the stack frame in one version only",
                     z3.BoolVal(True))]
        if fa[0] != fb[0]:
            return [(LAYOUT + f"call {k}: the callee sees stack frames of different sizes ({-fa[0]} vs "
                     f"{-fb[0]} bytes)", z3.BoolVal(True))]
        if fa[2] != fb[2]:
            return [(LAYOUT + f"call {k}: the two versions keep saved registers in different frame slots",
                     z3.BoolVal(True))]
        out = []
        # A19: CallEvent.ft = (floor, declared stack-argument offsets, offsets still compared below the floor).
        # Both versions must leave out below the same floor: the memory after the call is built from it.
        ta, tb = ea.ft or (None, frozenset(), frozenset()), eb.ft or (None, frozenset(), frozenset())
        if ta[:2] != tb[:2]:
            return [(LAYOUT + f"call {k}: the two versions hand out different lowest frame addresses, or pass "
                     "different stack-argument slots (assumption A19)", z3.BoolVal(True))]
        floor, kept = ta[0], ta[2] | tb[2]
        sym = None if floor is None else self.inputs.ft_symbol(floor)
        below = fa[0]
        if self.frame_temp_blind and ea.frame_ptrs and eb.frame_ptrs:
            sp0 = self.inputs.sp0
            if not any(_may_hold_frame_address(v, sp0) for v in (*fa[1], *fb[1])):
                below = min(*ea.frame_ptrs.values(), *eb.frame_ptrs.values())
        for x, va, vb in zip(range(fa[0], 0), fa[1], fb[1]):
            if x < below:
                continue
            if not va.eq(vb):
                # A byte holding an entry callee-saved register in both versions (found by content): the
                # versions save registers in a different order (review F2-5a). Not a counterexample replay
                # could show, so a layout difference.
                tag = LAYOUT if x in fa[2] else ""
                differs = va != vb
                if floor is not None and x < floor and x not in kept:
                    # Left out by A19, as the certificate's definition of the floor says (false under it).
                    differs = z3.And(z3.BitVecVal(x, 64) >= sym, differs)
                out.append((tag + f"call {k} stack frame byte at entry sp{x:+d}", differs))
        return out

    def _parts(self, pa: PathResult, pb: PathResult) -> list[tuple[str, z3.BoolRef]]:
        if pa.kind != pb.kind:
            return [(f"exit kind ({pa.kind} vs {pb.kind})", z3.BoolVal(True))]
        if len(pa.events) != len(pb.events):
            return [(f"number of calls ({len(pa.events)} vs {len(pb.events)})", z3.BoolVal(True))]
        out: list[tuple[str, z3.BoolRef]] = []
        for k, (ea, eb) in enumerate(zip(pa.events, pb.events)):
            out.extend(self._event_parts(k, ea, eb))
        if pa.kind == "noreturn":
            # Nothing runs after the last call: its target, arguments and view of memory were compared above.
            # There is no return, so no return value, and nothing reads this function's callee-saved
            # registers (A12). The memory at that point is compared once more below.
            out.append(("memory", self.mem_differs(pa.mem, pb.mem, self.probe)))
            if "DF" in pa.regs and "DF" in pb.regs:
                # x86-64: the ABI requires the direction flag clear at a call, and this call is the path's exit.
                out.append(("direction flag (DF) at the exit", pa.regs["DF"] != pb.regs["DF"]))
            return out
        if pa.kind == "return":
            self._flag_parts("the return", pa.fops, pb.fops)
            out.append(("return address", pa.ret_target != pb.ret_target))
            r = self.arch.ret_reg
            if self.sig.sret and self.arch.name == "x86_64":
                # The struct is in the caller's memory (compared below); RAX hands its address back.
                out.append(("return value (the struct's address in RAX)", pa.regs[r] != pb.regs[r]))
            elif self.sig.sret:
                # AAPCS64 leaves x0 undefined after a struct return through x8: left out, on the declared type.
                if not pa.regs[r].eq(pb.regs[r]):
                    self.twins.append(Twin("sret", f"{r} is not compared at the return (the function is declared "
                                           "to return a struct through x8)", pa.regs[r] != pb.regs[r]))
            elif self.sig.ret_bytes:
                r, n = self.arch.ret_reg, min(self.sig.ret_bytes, 8)
                out.append(("return value", _width(pa.regs[r], n) != _width(pb.regs[r], n)))
            if self.sig.ret_bytes > 8 and not self.sig.sret:
                r2, n2 = self.arch.ret_reg2, self.sig.ret_bytes - 8
                out.append(("return value (second register)", _width(pa.regs[r2], n2) != _width(pb.regs[r2], n2)))
            out.extend(self._float_return_parts(pa, pb))
        if pa.kind == "tailcall" and self.tail_rax is not None and self.sig.ret_bytes and pa.events and \
                z3.is_bv_value(pa.events[-1].target) and self.tail_rax(pa.events[-1].target.as_long()):
            # The tail callee may return the RAX its jumper left (verify.Pair._borrow_check): that RAX is
            # then the result, so it is compared here (sysreg3-tests' x86 float control), all of it: the callee
            # may compute its result from any part (sysreg3-rereview N2).
            r, n = self.arch.ret_reg, 8
            out.append(("return value", _width(pa.regs[r], n) != _width(pb.regs[r], n)))
        link = self.arch.link_reg
        if pa.kind == "tailcall" and link and link in pa.regs and link in pb.regs:
            # arm64: the address the tail callee returns to (x86-64's is in memory, compared below).
            out.append((f"return address ({link}) at the tail call", pa.regs[link] != pb.regs[link]))
        if pa.kind != "fault":          # at a trap only the calls made and memory written so far are observable
            for name in self.arch.callee_saved:
                out.append((f"callee-saved {name}", pa.regs[name] != pb.regs[name]))
            for name in self.arch.vector_callee_saved:      # arm64 d8-d15
                out.append((f"callee-saved {name}", pa.regs[name] != pb.regs[name]))
            if "DF" in pa.regs and "DF" in pb.regs:
                # x86-64: the ABI requires the direction flag clear at a return and at a call (a tail call
                # too); a version that leaves it set makes the caller's or callee's string instructions run
                # backwards.
                out.append(("direction flag (DF) at the exit", pa.regs["DF"] != pb.regs["DF"]))
        out.append(("memory", self.mem_differs(pa.mem, pb.mem, self.probe)))
        return out


def _any(faults) -> z3.BoolRef:
    return z3.Or(*[h for h, _ in faults]) if faults else z3.BoolVal(False)


def _crash_calls(faults) -> z3.BitVecRef:
    """Calls made before the first read-only store that hits (meaningful only when one does)."""
    n = z3.BitVecVal(0, 16)
    for h, calls in reversed(faults):
        n = z3.If(h, z3.BitVecVal(calls, 16), n)
    return n


# --------------------------------------------------------------------------- recursion (assumption A15)

def _calls_itself(arch: Arch, v: Version) -> bool:
    """Whether the code has a direct call to its own entry (a linear sweep). This only chooses how self-calls
    are proven. A call the sweep misses (through a pointer that symbolic execution resolves to either
    version's entry, or a call from one version to the other's entry) is refused after the run (Executor.called,
    loops-redteam R1): as an ordinary callee it would get A4's rule, which is unsound for a self-call."""
    program, addr = Program(arch, v.code, v.base), v.base
    while program.contains(addr):
        try:
            insn = program.insn(addr)
        except Unsupported:
            addr += 4 if arch.name == "aarch64" else 1
            continue
        if any(op.opcode == OP.CALL and op.inputs[0].offset == v.base for op in insn.ops):
            return True
        addr += insn.length
    return False


def _self_a3(arch: Arch, me: Signature) -> frozenset[str]:
    """The argument registers A3 may be stated for in a proof that models self-calls (A15): the self
    signature's declared full-width arguments. A self-call compares only the declared bits of the declared
    arguments, so the recovered C can hand its own recursive call anything in every other register (a pointer
    into the nested call's frame, say) and in the bits above a narrow argument. The claim proven at the top
    must hold for such a state, so it can't assume A3 there. The original loses nothing: the dependence
    query (D) shows its behaviour doesn't depend on those registers or bits."""
    return frozenset(r for r, n in zip(arch.arg_regs, me.arg_bytes) if n >= arch.pointer_bytes)


# Inputs that two activations of the original with equal declared arguments have in common: the memory outside
# their frames, and what their callees return and leave there (A4).
_COMMON = re.compile(r"mem0|(?:call|self)\d+_(ret|ret_hi|fret\d+|mem|frame_out|stack_args_out)|probe_.*")


def _leaves(terms) -> list[z3.ExprRef]:
    seen, out, todo = set(), [], list(terms)
    while todo:
        e = todo.pop()
        if e.get_id() in seen:
            continue
        seen.add(e.get_id())
        if z3.is_const(e) and e.decl().kind() == z3.Z3_OP_UNINTERPRETED:
            out.append(e)
        else:
            todo.extend(e.children())
    return out


def _without_stack_tests(inputs: Inputs, facts: list[z3.BoolRef], terms: list, rlimit: int,
                         timeout_ms: int | None, proved: list[z3.BoolRef] | None = None) -> list:
    """`terms` with every if-then-else test on the stack pointer that `facts` rule out replaced by false: the
    same values wherever `facts` hold. A load through a pointer is a chain of "is it this saved register's
    slot?" tests, which A6 (in the path condition) answers; without them most of what the dependence query
    compares doesn't mention the stack at all. proved: gets each test replaced, in order (facts AND test is
    unsat: the stripping lemmas of the recursion certificate)."""
    sp = {inputs.sp0.get_id()}
    seen: set[int] = set()
    tests: dict[int, z3.BoolRef] = {}
    todo = list(terms)
    while todo:
        e = todo.pop()
        if e.get_id() in seen:
            continue
        seen.add(e.get_id())
        if z3.is_app_of(e, z3.Z3_OP_ITE) and any(c.get_id() in sp for c in _leaves([e.arg(0)])):
            tests[e.arg(0).get_id()] = e.arg(0)
        todo.extend(e.children())
    s = budget(z3.Solver(), rlimit, timeout_ms)
    s.add(*facts)
    no = z3.BoolVal(False)
    false = []
    for _, t in sorted(tests.items()):
        s.push()
        s.add(t)
        if s.check() == z3.unsat:       # unknown: the test stays
            false.append((t, no))
        s.pop()
    if proved is not None:
        proved.extend(t for t, _ in false)
    if not false:
        return terms
    return [z3.simplify(z3.substitute(t, *false)) for t in terms]


def _fop_terms(where: str, segments) -> list:
    """(what, operand) for every floating-point operation in the segments (CallEvent.fops / PathResult.fops):
    under A13 the exception flags are a function of the operations and their operands. In a fixed order per
    segment (by mnemonic first); a different pairing between two paths can only make the check fail."""
    out = []
    for g, seg in enumerate(segments):
        for n, op in enumerate(sorted(seg, key=lambda f: (str(f.key[:3]), f.key[3]))):
            out.extend((f"{where} segment {g} fp op {n} {op.key[:3]} operand {m}", t) for m, t in enumerate(op.terms))
    return out


def _dependence_query(arch: Arch, inputs: Inputs, assume: list[z3.BoolRef], paths: list[PathResult],
                      cuts: list[list[z3.BoolRef]], sig: Signature, rlimit: int, timeout_ms: int | None
                      ) -> tuple[list[z3.BoolRef], list[list[z3.BoolRef]], list[tuple[int, list[z3.BoolRef]]]] | str:
    """"Can the original behave differently in two activations that get the same declared arguments?", as
    (shared facts, one query per way it could: all unsat means no, the stripping lemmas the queries rest on),
    or why it can't be asked. A stripping lemma (path index, formulas) is one stack-pointer test that
    _without_stack_tests replaced by false in that path's compared terms: the formulas (assume, the path's
    condition, the test) are unsat. The queries use the path's terms so stripped, and in the second activation
    their renamed copy, which the same lemma justifies (renaming symbols keeps a formula unsat). One query per
    path pair and byte of an observable, since the solver does those in seconds and their OR not at all.
    The second activation is the first with every input renamed
    except those in _COMMON and the declared bits of the arguments: another stack address (with a disjoint
    window), other stale stack bytes and return address, other values in every other register, other junk
    from callees. Anything new the executor makes up is renamed by default."""
    sp0 = inputs.sp0
    probe = z3.BitVec("probe_mem", 64)
    event_probes = [z3.BitVec(f"probe_call{k}_mem", 64) for k in range(max([len(p.events) for p in paths] + [0]))]

    def observed(p: PathResult) -> list:
        """(what, term) in a fixed order for paths of the same shape."""
        out = []
        for k, ev in enumerate(p.events):
            out.append((f"call {k} target", ev.target))
            out.extend((f"call {k} argument {i}", x) for i, x in enumerate(ev.args))
            if ev.sret_declared and ev.sret_ptr is not None:
                out.append((f"call {k} struct-return pointer", ev.sret_ptr))
            # Undeclared stack arguments, where the main comparison compares them outright (Differ._stack_parts).
            if (ev.stack_full or ev.stack_last == SET
                    or (ev.stack_last == ENTRY and (sig.variadic or len(sig.arg_bytes) >= len(arch.arg_regs)))):
                out.extend((f"call {k} stack argument byte {d}", ev.mem.byte(ev.stack_at + d))
                           for d in sorted(ev.stack_bytes or ()))
            out.append((f"call {k} memory", ev.mem.byte(event_probes[k])))
            # x86-64: the direction flag at a call (compared there, Differ._event_parts), and AL at a callee with
            # no signature or call-site type (compared, or left out with "al entry", by Differ._al_parts): what
            # a nested call hands its callees must depend on its declared arguments alone, as everything else.
            if ev.df is not None and not ev.tail:
                out.append((f"call {k} direction flag", ev.df))
            if ev.al is not None and ev.sig is None and ev.site is None:
                out.append((f"call {k} AL", ev.al))
            # Vector argument registers the main comparison may compare (Differ._float_arg_parts): the ones this
            # version writes, the declared ones and, at a variadic callee, every one; an earlier call's float
            # result, its low 8 bytes. Left out: the caller's junk (ENTRY, not read under A14) and what an
            # earlier call left (CLOBBER, A10).
            decl = {i for i, _ in ev.fdecl}
            for i, x in enumerate(ev.vraw):
                o = ev.vorigin[i] if i < len(ev.vorigin) else SET
                if o == FRESULT:
                    out.append((f"call {k} vector argument {i} (low 8 bytes)", _width(x, 8)))
                elif o == SET or (o == ENTRY and (i in decl or ev.fvariadic)):
                    out.append((f"call {k} vector argument {i}", x))
            out.extend(_fop_terms(f"call {k}", ev.fops))
        out.extend(_fop_terms("exit", p.fops))
        if p.kind in ("return", "tailcall") and "DF" in p.regs:
            out.append(("direction flag at the exit", p.regs["DF"]))
        if p.kind == "return" and sig.ret_bytes:
            out.append(("return value", _width(p.regs[arch.ret_reg], sig.ret_bytes)))
        out.append(("memory", p.mem.byte(probe)))
        out.append(("read-only store", _any(p.ro_faults)))
        return out

    if any(ev.frame for p in paths for ev in p.events):
        return "a callee can see this recursive function's stack frame"
    obs, strips = [], []
    for i, p in enumerate(paths):
        named_terms, tests = observed(p), []
        stripped = _without_stack_tests(inputs, [*assume, *p.cond], [t for _, t in named_terms],
                                        LEMMA_RLIMIT, timeout_ms, tests)
        obs.append([(n, t) for (n, _), t in zip(named_terms, stripped)])
        strips += [(i, [*assume, *p.cond, t]) for t in tests]
    conds = [z3.And(*p.cond) for p in paths]
    cut_conds = [z3.And(*c) for c in cuts]
    declared = {inputs.named[r].decl().name(): n for r, n in zip(arch.arg_regs, sig.arg_bytes)}
    rename = []
    for c in _leaves([*assume, *conds, *cut_conds, *[t for o in obs for _, t in o]]):
        name = c.decl().name()
        if _COMMON.fullmatch(name):
            continue
        fresh = z3.Const(name + "__2", c.sort())
        n = declared.get(name)
        if n == 8:
            continue
        if n:
            fresh = z3.Concat(z3.Extract(63, 8 * n, fresh), z3.Extract(8 * n - 1, 0, c))
        rename.append((c, fresh))

    def other(t):
        return z3.substitute(t, *rename)

    sp1 = other(sp0)
    gap = z3.BitVecVal(2 * inputs.stack_max, 64)
    apart = z3.Or(z3.ULE(sp1 + gap, sp0), z3.ULE(sp0 + gap, sp1))
    # Memory is compared outside both windows, and both return-address slots (x86-64): each activation's own.
    pushed = arch.pointer_bytes if arch.call_pushes_return else 0
    outside = [z3.Not(z3.And(z3.ULE(s - inputs.stack_max, x), z3.ULT(x, s + pushed)))
               for x in (probe, *event_probes) for s in (sp0, sp1)]
    queries: dict[tuple, list[z3.BoolRef]] = {}

    def ask(*fs):
        queries.setdefault(tuple(f.get_id() for f in fs), list(fs))

    def shape(p: PathResult, o: list) -> tuple:
        return p.kind, [ev.tail for ev in p.events], [(n, x.sort()) for n, x in o]

    for i, pa in enumerate(paths):
        for j, pb in enumerate(paths):
            first, second = conds[i], other(conds[j])
            if shape(pa, obs[i]) != shape(pb, obs[j]):
                ask(first, second)
                continue
            for (_, x), (_, y) in zip(obs[i], obs[j]):
                y = other(y)
                if x.eq(y):
                    continue
                if z3.is_bv(x) and x.size() > 8:
                    for lo in range(0, x.size(), 8):
                        hi = min(lo + 7, x.size() - 1)
                        bx, by = z3.simplify(z3.Extract(hi, lo, x)), z3.simplify(z3.Extract(hi, lo, y))
                        if not bx.eq(by):
                            ask(first, second, bx != by)
                else:
                    ask(first, second, x != y)
        # One activation passes the loop bound where the other finishes.
        for cut in cut_conds:
            ask(cut, other(conds[i]))
    return [*assume, *[other(f) for f in assume], apart, *outside], list(queries.values()), strips


def _recursion_checks(arch: Arch, inputs: Inputs, assume: list[z3.BoolRef], ex_a: Executor, ex_b: Executor,
                      paths_a: list[PathResult], sig: Signature, rlimit: int,
                      timeout_ms: int | None, names: list[str] = (), header: list[str] = ()
                      ) -> tuple[str, str, bool]:
    """The side conditions of the recursive-call rule (A15): (why it doesn't apply, or "", their certificate
    (recursion_certificate), a check hit the wall-clock backstop). Only unsat lets the proof stand. names:
    the assumptions' names in the main certificate (assume is in their order); header: the certificate's
    first lines (what it is about, the code's hashes)."""
    if ex_a.writes_above or ex_b.writes_above:
        return ("recursive function that stores through the stack pointer into its caller's frame", "", False)
    groups: list[tuple[str, list[z3.BoolRef], list[list[z3.BoolRef]]]] = []
    breaks = ex_a.abi_breaks + ex_b.abi_breaks
    if breaks:
        groups.append(("a recursive call may not return with the stack pointer, callee-saved registers and return "
                       "address restored (x86-64: and the direction flag clear)", assume, [[z3.Or(*[z3.And(*cond, bad) for cond, bad in breaks])]]))
    dependence = _dependence_query(arch, inputs, assume, paths_a, ex_a.cuts, sig, rlimit, timeout_ms)
    if isinstance(dependence, str):
        return dependence, "", False
    facts, queries, strips = dependence
    groups.append(("the original's behaviour in a recursive call may depend on more than its declared arguments "
                   "(its stack address, stale stack bytes or other registers)", facts, queries))
    sides: list[tuple[str, list[z3.BoolRef]]] = []
    left = rlimit                       # one budget for all the queries, spent in order
    for why, facts, queries in groups:
        for query in queries:
            if left <= 0:
                return f"{why} (the solver used up its work budget)", "", False
            s = budget(z3.Solver(), left, timeout_ms)
            s.add(*facts, *query)
            w0, t0 = _work(s), time.monotonic()
            r = s.check()
            left -= max(_work(s) - w0, 1)
            if r != z3.unsat:
                backstop = r == z3.unknown and hit_backstop(s, time.monotonic() - t0, timeout_ms)
                return why if r == z3.sat else f"{why} (the solver could not rule it out)", "", backstop
            sides.append((why, [*facts, *query]))
    return "", recursion_certificate(strips, sides, list(names), list(header)), False


def recursion_certificate(strips: list[tuple[int, list[z3.BoolRef]]], sides: list[tuple[str, list[z3.BoolRef]]],
                          names: list[str], header: list[str]) -> str:
    """The recursion side conditions (A15) as one SMT-LIB script, a (push)/(pop) block per query in the form
    of feasible_certificate: the block declares its symbols, asserts the main certificate's assumptions first,
    named as there, then the rest, and ends in one (check-sat). Every answer must be unsat. strips: the
    stripping lemmas (_dependence_query: path index of A, formulas); sides: (what unsat rules out, formulas)
    for the ABI check and the dependence query (D)."""
    lines = [
        *header,
        f"; {len(strips) + len(sides)} queries: {len(strips)} stripping lemmas and {len(sides)} side conditions. "
        "Every answer must be unsat.",
        "; Each block asserts the assumptions first, named as in <name>.smt2 (<name>.original.smt2 when that one",
        "; is normalised). A stripping lemma shows that one test on the stack pointer is false wherever the",
        "; assumptions and the condition of one path of A hold (equiv._without_stack_tests): the side conditions",
        "; compare that path's terms with the test replaced by false, and the second activation's renamed copy of",
        "; them, which the same lemma covers (renaming the symbols of an unsat formula leaves it unsat). A side",
        "; condition's unsat rules out what the comment before it says (A15 in drdoom/equiv.py, and the",
        "; section \"Recursive functions\" of docs/verdicts.md).",
    ]
    strip_q = [_query_smt2(fs, names) for _, fs in strips]
    side_q = [_query_smt2(fs, names) for _, fs in sides]
    lines.append(f"(set-logic {smt_logic(any(uses_fp(q) for q in (*strip_q, *side_q)))})")
    for n, ((path, _), q) in enumerate(zip(strips, strip_q)):
        lines += [f"; path {path} of A: this stack-pointer test is false under the assumptions and the path's "
                  "condition", f"; stripping lemma {n}", "(push 1)", q, "(pop 1)"]
    for n, ((why, _), q) in enumerate(zip(sides, side_q)):
        lines += [f"; unsat rules out: {why}", f"; side condition {n}", "(push 1)", q, "(pop 1)"]
    return "\n".join(lines) + "\n"


def check(arch: Arch, a: Version, b: Version, sig: Signature,
          callee_sigs: dict[int, Signature] | None = None,
          rodata: list[tuple[int, bytes]] | None = None,
          timeout_ms: int | None = None, loop_bound: int = DEFAULT_LOOP_BOUND,
          readonly: list[tuple[int, int]] | None = None, rlimit: int = MAIN_RLIMIT,
          site_sigs: dict[int, Signature] | None = None, call_refusal=None,
          images: list[tuple[int, int]] | None = None, ends=None,
          self_sig: Signature | None = None, placement=None, apple: bool = False, tail_rax=None,
          tail_assumed=None, frame_temp_blind: bool = False, frame_temps=None) -> Result:
    """PROVEN, BOUNDED (loops: proven for inputs within the loop bound), COUNTEREXAMPLE, UNKNOWN,
    UNSUPPORTED, or LOOP (only with loop_bound=0).

    site_sigs: {address of a call-through-pointer instruction in b: the Signature of the pointer's type in the
    recovered C} (Part B item 2). The original's call at the same index is read the same way. The type is
    not trusted: what it leaves out (registers past its count, the bits above a narrow argument) is labelled
    (Result.relaxed) when the proof needs it, and it never narrows the callee's result.

    call_refusal: direct call target -> why a call to it can't be modelled, or None (verify.Pair: functions
    that return twice, callees that break the calling convention): such a call makes the verdict UNSUPPORTED.
    tail_rax: tail-call target -> whether it may return the RAX its jumper left (x86-64, verify.Pair: asked
    after call_refusal for that target); RAX at such a tail call is then compared as the return value.
    tail_assumed: tail-call target -> the certificate lines saying why the proof assumes A17 of it (and of the
      targets its own tail calls reach), or None
    (verify.Pair: asked after call_refusal for that target). A PROVEN or BOUNDED result whose paths reach such
    a target states A17, lists the lines (Result.tail_assumed, the certificate header) and is labelled.

    ends: noreturn.PathEnds of the original binary: paths end at calls that never return, and the original's
    split-off cold parts (Version.parts) are part of the function. None: every call returns.
    self_sig: the signature of the function as its own callee (default: sig). Its widths are checked against
    the original, not trusted (A15).

    placement: placement.Placement of b's own sections (A16; verify.Pair.prove): they are placed symbolically,
    and `rodata`, `readonly` and `images` then describe the original alone. A difference that shows only with
    them placed elsewhere than drdoom links them is UNSUPPORTED with Result.placed set.

    apple: the code runs on Apple arm64 (a Mach-O original), where x18 is the reserved platform register: a
    read or write of it is refused (on Linux it is a temporary that every call clobbers).

    frame_temps: assumption A19 is on: a direct call target -> whether its code is seen to reach below a
    pointer it is given. A result that left anything out under it is labelled A19_LABEL.

    readonly: [lo, hi) ranges where a store crashes (read-only data and code); default: the rodata ranges.
    rlimit: the final query's work budget in z3 resource units (UNKNOWN when used up). timeout_ms: the
    wall-clock backstop for each solver call (default BACKSTOP_MS, far off); every check has a work budget,
    so the verdict does not depend on machine load unless the backstop fires, which the reason then says.

    With loops, each version is unrolled until some instruction would run more than K+1 times; paths that
    go further are cut. Paths partition the inputs, so asking for a difference among the complete paths
    only is asking about exactly the inputs on which both versions stay within the bound. K is the largest of
    loop_bound, loop_bound/2, ..., 1 whose path count does not explode (nor the pairs pass MAX_LOOP_PAIRS).
    BOUNDED(K') is a claim about the original: every input on which it enters no instruction more than K'+1
    times. K' is K unless an input within that reaches a cut of the recovered C, which picks its own trip counts;
    then it is the largest smaller bound for which none does (_original_bound), or there is no claim (UNKNOWN).
    The verdict names K'."""
    clear_caches()              # each proof builds its terms in the same order, whatever came before
    try:
        res = _check(arch, a, b, sig, callee_sigs, rodata, timeout_ms, loop_bound, readonly, rlimit, site_sigs,
                     call_refusal, images, ends, self_sig, placement, apple, tail_rax, tail_assumed,
                     frame_temp_blind, frame_temps)
        # G17: the query at bound K ran out of its share of the check's time: ask again at K/2, whose bounds are
        # explored again (cheap: each bound costs a fraction of the next) and whose query is smaller. Sound: a
        # check at a smaller bound, whose verdict states that bound.
        notes = []
        while res.query_timed_out and res.query_timed_out > 1 and not checkbudget.current().expired():
            k = res.query_timed_out // 2
            notes.append(f"the query at K={res.query_timed_out} ran out of time, asked at K={k}")
            clear_caches()
            res = _check(arch, a, b, sig, callee_sigs, rodata, timeout_ms, k, readonly, rlimit, site_sigs,
                         call_refusal, images, ends, self_sig, placement, apple, tail_rax, tail_assumed,
                         frame_temp_blind, frame_temps)
        if notes:
            res.budget_note = "; ".join(notes + ([res.budget_note] if res.budget_note else []))
        if res.verdict in (PROVEN, BOUNDED) and checkbudget.current().expired():
            # G17: the checks after the main query (consistent assumptions, A6 not vacuous, the original's bound,
            # the relaxations) ran into the end of the time budget, and a stopped solver call answers unknown,
            # which not every one of them reads as a refusal. No proof rests on them.
            text = checkbudget.current().text()
            res = Result(UNKNOWN, f"the proof's side checks were not finished: {text}", paths=res.paths,
                         seconds=res.seconds, smt2=res.smt2, backstop=res.backstop, budget_note=text)
        return res
    except OutOfTime as e:
        # Out of time outside a pass that handles it (a memory read while comparing the two versions' paths).
        text = str(e) or checkbudget.current().text()
        return Result(UNKNOWN, text, seconds=0.0, budget_note=text)
    except z3.Z3Exception:
        # The budget's interrupt reached a solver push, pop or model between solver calls (z3 raises "canceled"
        # there instead of answering unknown): the check is out of time, not broken.
        if not checkbudget.current().expired():
            raise
        text = checkbudget.current().text()
        return Result(UNKNOWN, text, seconds=0.0, budget_note=text)
    finally:
        clear_caches()


def _check(arch: Arch, a: Version, b: Version, sig: Signature, callee_sigs, rodata, timeout_ms: int | None,
           loop_bound: int, readonly, rlimit: int, site_sigs=None, call_refusal=None, images=None,
           ends=None, self_sig=None, placement=None, apple=False, tail_rax=None, tail_assumed=None,
           frame_temp_blind=False, frame_temps=None) -> Result:
    t0 = time.monotonic()
    if float_refused(sig):
        return Result(UNSUPPORTED, "the prototype has floating-point or vector values the prover does not model "
                      "(vector types, long double, a float on the stack, or float parts that are not known)",
                      seconds=0.0)
    inputs = Inputs(arch, rodata or [], readonly=readonly, placement=placement, images=images)
    # Every assumption but A3, which is stated only for the argument registers the original reads: the
    # original is explored under these alone, the recovered C (and the query) under these plus A3 for what
    # the original's paths read (original_reads). Exploring with fewer assumptions only keeps more paths.
    # The query's assumptions, with their certificate names, are chosen per bound below (`named`).
    base = assumptions(arch, inputs, images)
    if placement is not None:
        why = _link_layout_refused(arch, inputs, images, timeout_ms)
        if why and checkbudget.current().expired():
            # G17: the layout question went unanswered because the time ran out (an unknown reads as a refusal
            # there): say that, not that the layout is wrong.
            text = checkbudget.current().text()
            return Result(UNKNOWN, f"the layout check was not finished: {text}", seconds=time.monotonic() - t0,
                          budget_note=text)
        if why:
            return Result(UNSUPPORTED, why, seconds=time.monotonic() - t0)
    # The bounds are tried bottom-up (1, 2, 4, ..., loop_bound) and the first one that is too big ends the
    # search. Path counts only grow with K: a path either finishes within K, and then exists unchanged at
    # every larger K, or is cut and continues there. So a bound above a too-big one is too big as well and
    # this picks the K that trying loop_bound first and halving would pick, without exploring the bounds it
    # throws away (top-down spent 95% of copy_bytes' symbolic execution on them). The choice of K
    # never affects soundness: the claim states the K it holds for.
    rungs = [loop_bound]
    while rungs[-1] > 1:
        rungs.append(rungs[-1] // 2)
    # A15. The function as its own callee: the declared argument widths, and no more of the result than the
    # claim covers, the rest each version's own.
    me = self_sig or sig
    me = dataclasses.replace(me, ret_bytes=min(me.ret_bytes, sig.ret_bytes), ret_abi=0, ret_ext="",
                             ret_junk=True, trusted=True)
    calls_a, calls_b = _calls_itself(arch, a), _calls_itself(arch, b)
    self_mode = "inline" if calls_a != calls_b else "call"
    if not (calls_a or calls_b):
        me = None               # not recursive: nothing below changes how it is proven
    chosen, rung_backstop = None, False
    clock, budget_note = checkbudget.current(), ""
    for k in reversed(rungs):
        two = sig.ret_bytes > 8 and not sig.sret
        # Loops whose trip count a path fixes are followed past the bound (symex CONCRETE_TRIPS, coverage gap G3);
        # if that makes the run end UNSUPPORTED (too big, or code the cut never reached), the bound is run
        # again cutting them, as before: following them can only add verdicts.
        # G17: a bound above one already explored is optional: it may use only part of what is left, so the query
        # at the bound below keeps time (checkbudget.QUERY_SHARE). The first bound may use everything.
        piece = clock.slice(1 - checkbudget.QUERY_SHARE, f"unrolling at K={k}") if chosen is not None \
            else contextlib.nullcontext()
        out_of_time = None
        with piece:
            for trips in (_Executor.concrete_trips, 0):
                ex_a = _Executor(Program(arch, a.code, a.base, a.parts), inputs, "A", callee_sigs, assume=base,
                                 loop_bound=k, ret_two_regs=two, call_refusal=call_refusal, ends=ends,
                                 self_sig=me, self_target=a.base, self_mode=self_mode, apple=apple,
                                 frame_temps=frame_temps)
                ex_a.concrete_trips = trips
                ex_a.falls_out = True
                ex_b = None
                failed = None
                try:
                    try:
                        paths_a = ex_a.run()
                        reads = original_reads(arch, inputs, paths_a, ex_a.cuts, a.base)
                        if me is not None and self_mode == "call":
                            reads = reads & _self_a3(arch, me)
                        named = named_assumptions(arch, inputs, images, reads)
                        assume = [f for _, f in named]
                        ex_b = _Executor(Program(arch, b.code, b.base, b.parts), inputs, "B", callee_sigs,
                                         assume=assume, loop_bound=k, ret_two_regs=two, site_sigs=site_sigs,
                                         call_refusal=call_refusal, ends=ends, self_sig=me, self_target=a.base,
                                         self_mode=self_mode, placement=placement, apple=apple,
                                         frame_temps=frame_temps)
                        ex_b.concrete_trips = trips
                        paths_b = ex_b.run()
                    finally:
                        rung_backstop = rung_backstop or ex_a.backstop or (ex_b is not None and ex_b.backstop)
                except LoopFound as e:
                    return Result(LOOP, str(e), seconds=time.monotonic() - t0)
                except OutOfTime as e:      # before Unsupported (its base): time is not retried without trips
                    out_of_time = e
                except Unsupported as e:
                    if trips and (ex_a.extended or (ex_b is not None and ex_b.extended)):
                        continue
                    failed = e
                break
            if out_of_time is None and failed is None and clock.expired():
                # Finished after its time ran out: a solver call near the end may have been stopped (unknown),
                # so the run is treated as one the budget stopped.
                out_of_time = OutOfTime(clock.text())
        if out_of_time is not None:
            if chosen is None:          # not even the smallest bound: no proof (testing decides)
                return Result(UNKNOWN, str(out_of_time), seconds=time.monotonic() - t0, backstop=rung_backstop,
                              budget_note=str(out_of_time))
            budget_note = f"K={k} not explored: {out_of_time}"
            break                       # the previous bound is the answer, as when K is too big
        if failed is not None:
            looped = ex_a.looped or (ex_b is not None and ex_b.looped)
            if chosen is not None and looped and ("paths" in str(failed) or "step limit" in str(failed)):
                break                   # too big: the previous bound is the answer
            return Result(UNSUPPORTED, str(failed), seconds=time.monotonic() - t0, backstop=rung_backstop)
        if not ex_a.cuts and not ex_b.cuts:
            chosen = (k, ex_a, ex_b, paths_a, paths_b, named)
            break                       # nothing reached the bound: every larger K explores these same paths
        if len(paths_a) * len(paths_b) > MAX_LOOP_PAIRS:
            if chosen is None:          # already at the smallest bound: the query is asked anyway
                chosen = (k, ex_a, ex_b, paths_a, paths_b, named)
            break                       # the query would be too big for the solver: unroll less
        chosen = (k, ex_a, ex_b, paths_a, paths_b, named)
    k, ex_a, ex_b, paths_a, paths_b, named = chosen
    if ex_a.a6b_used:
        # A6b's switch on (symex Executor._assume_not_dead_stack); _a6b_needed asks again with it off.
        named = [*named, (A6B_NAME, z3.Not(inputs.a6b_off))]
    # A1 (SLEIGH's semantics) says nothing about bytes the CPU won't run: SLEIGH lifts some encodings the
    # CPU rejects (VEX with reserved bits, FF /7 as INC, arm64 reserved logical immediates; red team F6, F7).
    # Every instruction either version's paths lifted is cross-checked against LLVM's decoder, in one call.
    bad_a, bad_b = decode_check.check_programs([ex_a.p, ex_b.p])
    for who, bad in (("the original", bad_a), ("the recovered C's build", bad_b)):
        if bad:
            return Result(UNSUPPORTED, decode_check.reason(bad, who), seconds=time.monotonic() - t0)
    # Either version's entry, as a call target: B's own code is placed symbolically (A16), so a pointer to it
    # that B builds or reads from its own data is entry + own_text_shift.
    entries_a = [z3.BitVecVal(a.base, 64), z3.BitVecVal(b.base, 64)]
    entries_b = entries_a + ([z3.BitVecVal(b.base, 64) + placement.vars[placement.text]]
                             if placement is not None and placement.text is not None else [])

    def calls_an_entry(ex, entries) -> bool:
        return bool(ex.called & {a.base, b.base}) or ex.may_call(entries)

    if calls_an_entry(ex_a, entries_a) or calls_an_entry(ex_b, entries_b):
        # A call that reaches either version's entry (through a function pointer, a jump table, a register
        # loaded from data) but was not found by _calls_itself's sweep, or reaches the other version's entry:
        # taken for an ordinary callee it would get A4's "same arguments, same result", the rule A15 replaces
        # because it is unsound for a self-call (loops-redteam R1). A target that is no constant but is read
        # from read-only data (a const table of handlers at a computed index) is refused when the solver can
        # make it either entry (review-sysreg3-rest S1).
        return Result(UNSUPPORTED, "a call may reach this function's own entry other than as a direct self-call "
                      "(through a function pointer or a table of them, say: the solver could not rule it out); the "
                      "recursion rule (A15) covers direct self-calls only",
                      seconds=time.monotonic() - t0)
    assume = [f for _, f in named]
    names = [n for n, _ in named]
    # BOUNDED is a claim about the original's trip counts (_original_bound). Where the recovered C is cut on
    # inputs on which the original stays within K (a scalar loop against a vectorized one, say), unroll the
    # recovered C further, while its paths stay few enough, so the claim keeps K for the original (else the
    # answer is UNKNOWN below: a vectorized original against a scalar loop needs the C unrolled further than
    # the pair budget allows, copy_bytes in tests/test_loops.py).
    k_b, orig_bound = k, None
    if ex_b.cuts and paths_a and paths_b:
        orig_bound = _original_bound(assume, paths_a, ex_b.cuts, k, timeout_ms)
        rung = (ex_b, paths_b, k_b, orig_bound)
        while orig_bound[0] != k and k_b < MAX_RECOVERED_BOUND:
            kb2 = 2 * k_b + 1
            ex_b2 = _Executor(Program(arch, b.code, b.base, b.parts), inputs, "B", callee_sigs, assume=assume,
                              loop_bound=kb2, ret_two_regs=sig.ret_bytes > 8 and not sig.sret, site_sigs=site_sigs,
                              call_refusal=call_refusal, ends=ends, self_sig=me, self_target=a.base,
                              self_mode=self_mode, placement=placement, apple=apple,
                                         frame_temps=frame_temps)
            ex_b2.concrete_trips = ex_b.concrete_trips
            try:
                with clock.slice(1 - checkbudget.QUERY_SHARE, f"unrolling the recovered C at K={kb2}"):
                    paths_b2 = ex_b2.run()
            except (Unsupported, LoopFound):
                rung_backstop = rung_backstop or ex_b2.backstop
                break
            rung_backstop = rung_backstop or ex_b2.backstop
            if not paths_b2 or len(paths_a) * len(paths_b2) > MAX_LOOP_PAIRS or calls_an_entry(ex_b2, entries_b):
                break
            bound2 = _original_bound(assume, paths_a, ex_b2.cuts, k, timeout_ms) if ex_b2.cuts else (k, "", False, None)
            if bound2[1] and (bound2[0] or 0) <= (orig_bound[0] or 0):
                # The solver gave up, and unrolled further the recovered C keeps the original's bound no higher:
                # each further rung only makes the question bigger. (A real answer, inputs on which the C runs
                # more rounds than the original, as a scalar loop against a vectorized one, still goes on.)
                break
            ex_b, paths_b, k_b, orig_bound = ex_b2, paths_b2, kb2, bound2
        if orig_bound[0] is None:
            # No bound for the original either way: the query at the rung's own bound, smaller, can still find a
            # counterexample (and its UNKNOWN reads the same).
            ex_b, paths_b, k_b, orig_bound = rung
        if k_b != k:
            # The recovered C unrolled further lifts code of its own: cross-checked like the first run's.
            bad = decode_check.check_programs([ex_b.p])[0]
            if bad:
                return Result(UNSUPPORTED, decode_check.reason(bad, "the recovered C's build"),
                              seconds=time.monotonic() - t0)
    cuts = ex_a.cuts + ex_b.cuts
    cut_sym, guard_syms = None, None
    if cuts:
        # The paths cut at the loop bound, named in the query (format 3): a definition of a fresh Bool adds no
        # fact, and puts the bound into the query's terms, so a re-checker reads it there rather than from a
        # header comment and ties the feasibility query to exactly these paths (cert-redteam.md C3).
        cut_sym = z3.Bool(f"drdoom_cut_K{k}")
        named = [*named, (f"assume_cut_K{k}", cut_sym == _any_placement(z3.Or(*[z3.And(*c) for c in cuts]),
                                                                        placement))]
        if ex_b.cuts and orig_bound is not None and orig_bound[0] is not None and orig_bound[3] is not None:
            # The guard a BOUNDED(K') claim rests on (_original_bound), named in the query as the cut paths are:
            # drdoom_cutB_K<k_b>, the recovered C's cut paths, and drdoom_within_K<K'>, the original's complete
            # paths that enter no instruction more than K'+1 times. Definitions of fresh Bools: no fact added.
            # The feasibility query below asks for exactly this pair, and a re-checker ties the header's K' and
            # its "Paths past K=" line to these names (recheck/recheck.py, bound_problems).
            cutb, within = z3.Bool(f"drdoom_cutB_K{k_b}"), z3.Bool(f"drdoom_within_K{orig_bound[0]}")
            g_cut, g_within = orig_bound[3]
            g_cut = _any_placement(g_cut, placement)
            named = [*named, (f"assume_cutB_K{k_b}", cutb == g_cut),
                     (f"assume_within_K{orig_bound[0]}", within == g_within)]
            guard_syms = [cutb, within]
        assume = [f for _, f in named]
        names = [n for n, _ in named]
    facts = list(dict.fromkeys(line for t in sorted(ex_a.noreturn_targets | ex_b.noreturn_targets)
                               for line in ends.why(t)))
    tails = _tail_assumed(paths_a + paths_b, tail_assumed)
    if not paths_a or not paths_b:
        return Result(UNKNOWN, f"every path of {'A' if not paths_a else 'B'} runs past the loop bound ({k})",
                      seconds=time.monotonic() - t0)
    # In the certificate: A12 lines for the code judged by its instructions, A18 lines for the library functions
    # judged by their names (noreturn.PathEnds.assumed). `facts` (every reason) is Result.noreturn_facts.
    code_facts, library = ends.assumed(ex_a.noreturn_targets | ex_b.noreturn_targets) if facts else ([], [])

    differ = Differ(inputs, arch, sig, tail_rax, name_of=ends.name_of if ends is not None else None, apple=apple,
                    frame_temp_blind=frame_temp_blind)
    disjuncts, explain, twins = [], [], []
    for pa in paths_a:
        for pb in paths_b:
            parts = differ.parts(pa, pb)
            d = z3.Or(*[c for _, c in parts]) if len(parts) > 1 else parts[0][1]
            disjuncts.append(z3.And(*pa.cond, *pb.cond, d))
            explain.append((pa, pb, parts))
            if differ.twins:
                twins.append((pa.cond + pb.cond, differ.twins))

    # A19: the definitions of the floors left out below (the Differ's guards and the memory after those calls).
    ft_floors = sorted(inputs.ft_floors)
    if ft_floors:
        named = [*named, *[(f"assume_A19_ftfloor_{-f}", inputs.ft_symbol(f) == z3.BitVecVal(f, 64))
                           for f in ft_floors]]
        assume, names = [f for _, f in named], [n for n, _ in named]
    floats = bool(ex_a.float_ops or ex_b.float_ops)
    note = k if cuts else None
    goal = z3.Or(*disjuncts) if len(disjuncts) > 1 else disjuncts[0]
    backstop = rung_backstop
    pruning: dict[int, tuple] = {}           # goal id -> (Pruner, goal rewritten), for the rounds below
    # G17: at a bound above 1 the query keeps part of what is left for asking again at half the bound.
    qslice = clock.slice(QUERY_FIRST_SHARE, f"the query at K={k}") if cuts and k > 1 \
        else contextlib.nullcontext()
    with qslice:
        for _round in range(RODATA_ROUNDS + 1):
            # With the read-only bytes stated so far (B's reads and the comparison's included: Inputs.note_read), and
            # again with more when a difference's model reads one against the image (coverage gap G12).
            named = _with_rodata(named, inputs)
            assume, names = [f for _, f in named], [n for n, _ in named]
            query = [*assume, goal]
            # A loop that calls something: stack tests the query's own facts answer are dropped before the
            # solver sees them (prune.py; each step is a lemma of the certificate, as the normaliser's are).
            pruner, pruned = None, None
            if ex_a.looped and any(p.events for p in paths_a):
                if goal.get_id() not in pruning:    # (later rounds only add read-only facts, which it never uses)
                    pruner = prune.Pruner(assume, inputs.sp0, skip=inputs.a6b_off, expired=clock.expired)
                    pruning[goal.get_id()] = (pruner, pruner.run(goal))
                pruner, pruned = pruning[goal.get_id()]
                if pruned is None:
                    pruner = None
            reduced = query if pruned is None else [*assume, pruned]
            norm, normalised = _normalise(reduced)
            asked = normalised or reduced
            used_norm = normalised is not None or pruner is not None
            s = budget(z3.Solver(), rlimit, timeout_ms)
            s.add(*asked)
            smt2 = _certificate(s, arch, a, b, used_norm, note, rlimit, facts=code_facts,
                                library=library, names=names, floats=floats, placement=placement, tails=tails,
                                floors=ft_floors)
            t1 = time.monotonic()
            res, s = _solve(s, asked, query, floats, rlimit, timeout_ms)
            main_secs = time.monotonic() - t1
            if res == z3.sat and used_norm and not _satisfies(s.model(), query):
                # Can't happen if the normaliser is right (its rewrites are identities); never trust it over the
                # original query.
                s = budget(z3.Solver(), rlimit, timeout_ms)
                s.add(*query)
                smt2 = _certificate(s, arch, a, b, False, note, rlimit, facts=code_facts,
                                    library=library, names=names, floats=floats, placement=placement, tails=tails,
                                floors=ft_floors)
                used_norm = False
                t1 = time.monotonic()
                res, s = _solve(s, query, query, floats, rlimit, timeout_ms)
                main_secs = time.monotonic() - t1
            pairs_smt2, split_why = None, ""
            q = asked if used_norm else query
            main_backstop = res == z3.unknown and hit_backstop(s, main_secs, timeout_ms)
            if len(disjuncts) > 1 and z3.is_or(q[-1]) and q[-1].num_args() == len(disjuncts):
                split_pairs = list(q[-1].children())
            elif len(disjuncts) == 1 and len(_pair_parts(q[-1])) > 1:
                split_pairs = [q[-1]]           # one path pair, several compared parts: split into those
            else:
                split_pairs = None
            if res == z3.unknown and not main_backstop and split_pairs is not None:
                # The whole query ran out of budget: ask it one path pair at a time (_per_pair), and a pair
                # that is still too hard one compared part at a time (_pair_parts).
                split = _per_pair(q[:-1], split_pairs, query, disjuncts, rlimit, timeout_ms)
                if split.result == z3.unsat:
                    res = z3.unsat
                    pairs_smt2 = pairs_certificate(smt2, q[:-1], split_pairs, f"{a.label} vs {b.label} ({arch.name})",
                                                   parted=split.parted)
                elif split.result == z3.sat:
                    res, s = z3.sat, split.solver
                else:
                    split_why = split.why
                    backstop = backstop or split.backstop
            if res != z3.sat or not _rodata_refinement(inputs, s.model(), query):
                break
        query_out_of_time = res == z3.unknown and clock.expired()
    if res == z3.sat and _rodata_mismatch(inputs, s.model(), query):
        # Can't happen: the last round states every byte. Never a counterexample against the image.
        return Result(UNKNOWN, "the difference found reads read-only data with values the binary doesn't have",
                      paths=(len(paths_a), len(paths_b)), seconds=time.monotonic() - t0, smt2=smt2,
                      backstop=backstop)
    secs = time.monotonic() - t0
    paths = (len(paths_a), len(paths_b))
    if res == z3.unsat:
        extra = {}
        about = f"{a.label} vs {b.label} ({arch.name})"
        # An unsat answer means nothing if the assumptions alone already rule out every input: check that some
        # entry state satisfies them all, and export the query (it must answer sat).
        consistent, why, cons_backstop = _assumptions_hold(assume, timeout_ms, inputs)
        backstop = backstop or cons_backstop
        if not consistent:
            if clock.expired():
                why += f" ({clock.text()})"
            return Result(UNKNOWN, why, paths=paths, seconds=time.monotonic() - t0, smt2=smt2,
                          assumptions_smt2=assumptions_certificate(named, about), backstop=backstop)
        vacuous, a6_backstop = _a6_vacuous(ex_a, paths_a, assume, inputs, timeout_ms)
        backstop = backstop or a6_backstop
        if vacuous:
            return Result(UNSUPPORTED, vacuous, paths=paths, seconds=time.monotonic() - t0, backstop=backstop)
        hashes = [f"; sha256 A (original bytes): {hashlib.sha256(a.code).hexdigest()}",
                  f"; sha256 B (recompiled bytes): {hashlib.sha256(b.code).hexdigest()}",
                  *[f"; sha256 A cold part {addr:#x}: {hashlib.sha256(code).hexdigest()}" for addr, code in a.parts]]
        if ex_a.self_calls or ex_b.self_calls:
            head = [f"; drdoom recursion side conditions (assumption A15) for the certificate of {about}",
                    f"; drdoom certificate format {CERT_FORMAT}", *hashes]
            why, side, side_backstop = _recursion_checks(arch, inputs, assume, ex_a, ex_b, paths_a, me, rlimit,
                                                         timeout_ms, names, head)
            backstop = backstop or side_backstop
            if why:
                return Result(UNSUPPORTED, f"recursive call: {why}", paths=paths, seconds=time.monotonic() - t0,
                              backstop=backstop, self_refused=True)
            smt2 = _note(smt2, "; Recursive calls: proven by induction (assumption A15 in drdoom/equiv.py); the "
                         "side conditions are in <name>.recursion.smt2.")
            if cuts:
                smt2 = _note(smt2, "; The loop bound is counted in each recursive call on its own, and holds for "
                             "every one of them.")
            extra["recursion_smt2"] = side
        elif self_mode == "inline":
            smt2 = _note(smt2, "; The function calls itself in one version only: those calls are executed (unrolled).")
        verdict, reason, bound = PROVEN, "", None
        unreachable: list[z3.BoolRef] | None = None       # the cut paths, when no input reaches one
        rebound: tuple[int, int] | None = None              # BOUNDED (K', K) resting on _original_bound's query
        feasibility: tuple[str, list] | None = None         # the feasibility query: (title, the symbols it asks)
        if cuts:
            reach, cut_backstop = _feasible(assume, cuts, timeout_ms)
            backstop = backstop or cut_backstop
            if not reach:
                unreachable = [z3.Or(*[z3.And(*c) for c in cuts])]
            else:
                # BOUNDED(K') is a claim about the original: proven for every input on which it runs no instruction
                # more than K'+1 times. The proof leaves out the inputs on which either version is cut, and the
                # recovered C picks its own trip counts: a loop only it has, or one taking more trips than the
                # original's (loops-redteam F1, F1b; main review 5 F3, where the original has no loop at all), would
                # hide whatever it does on inputs the original finishes within K. So K' is the largest bound at
                # which no such input reaches a cut of the recovered C (none: no claim).
                kk, why, guard_backstop, guard = orig_bound if ex_b.cuts else (k, "", False, None)
                backstop = backstop or guard_backstop
                if kk is None:
                    return Result(UNKNOWN, f"the recovered C loops past the loop bound K={k} on inputs on which the "
                                  f"original stays within it{why}, so a bounded proof would leave out inputs the "
                                  "claim must cover", paths=(len(paths_a), len(paths_b)),
                                  seconds=time.monotonic() - t0, backstop=backstop)
                verdict, reason, bound = BOUNDED, bound_text(kk), kk
                if guard is not None:
                    feasibility = (f"an input on which the original runs no instruction more than {kk + 1} times "
                                   f"reaches a path of the recovered C past its loop bound K={k_b}", guard_syms)
                    extra["feasible_smt2"] = feasible_certificate(
                        [(feasibility[0], [*assume, *guard_syms])], names, about, hashes)
                    rebound = (kk, k, k_b)
        if unreachable is not None:
            # PROVEN although paths were cut: the claim rests on no input reaching them. Say so in the header
            # (not BOUNDED) and export the query that shows it.
            smt2 = _unrolled(smt2, k)
            # The query asks for exactly the paths the main query names cut (cut_sym, defined by assume_cut_K<k>
            # among the assumptions): the same as asking for `unreachable`.
            feasibility = (f"an input reaches a path past the loop bound K={k}", [cut_sym])
            extra["feasible_smt2"] = feasible_certificate(
                [(feasibility[0], [*assume, cut_sym])], names, about, hashes)
        if used_norm:
            norm = norm if normalised is not None else _Normaliser()     # (too deep to normalise: none)
            o = z3.Solver()
            o.add(*query)
            ls, inst = _lemma_set(norm)
            if pruner is not None:
                ls = [*pruner.lemmas, *ls]
                smt2 = _note(smt2, "; Stack tests that the path conditions and A2/A3 answer are replaced by their "
                             "value (drdoom/prune.py); lemmas and link cover those steps too.")
            original = _certificate(o, arch, a, b, False, note, rlimit, facts=code_facts,
                                    library=library, names=names, floats=floats, placement=placement, tails=tails,
                                floors=ft_floors)
            original = _unrolled(original, k) if unreachable is not None else original
            if pruner is not None and feasibility is not None:
                # The loop made the main query need the stack-test rewrite; its feasibility query does too
                # (cvc5 doesn't answer it otherwise). The block stays; the rewritten one is added beside it.
                side = _pruned_feasibility(named, *feasibility, inputs, about, hashes, clock.expired)
                if side is not None:
                    extra["feasible_pruned_smt2"], extra["feasible_link_smt2"], side_lemmas = side
                    ls = [*ls, *side_lemmas]
            extra.update(original_smt2=_rebounded(original, *rebound) if rebound else original,
                         lemmas_smt2=lemma_certificate(norm, about, ls),
                         link_smt2=link_certificate(norm, query, asked, about, inst, ls, pruner))
        if rebound:
            smt2 = _rebounded(smt2, *rebound)
        # With A6b off: a comparison left out may be needed only on inputs A6b rules out, and the proof must
        # then say so whether or not it is labelled for A6b (needed with A6b implies needed without it).
        relaxed, detail, twin_backstop = _relaxations(_a6b_off(assume, inputs) if ex_a.a6b_used else assume, twins,
                                                      arch, sig, rlimit, timeout_ms)
        backstop = backstop or twin_backstop
        if ex_a.a6b_used:
            # Only the main query is asked again without A6b. A bound (cut paths, the guards of BOUNDED) or the
            # recursion side conditions may rest on it too: then labelled without asking.
            if cuts or ex_a.self_calls or ex_b.self_calls:
                dead, dead_backstop = True, False
            else:
                # (the rewrite never uses an A6b condition, so the reduced query stands for the original here)
                dead, dead_backstop = _a6b_needed(query if pruner is None else reduced, inputs, rlimit, timeout_ms)
            backstop = backstop or dead_backstop
            if dead:
                relaxed, detail = relaxed + [A6B_LABEL], detail + [A6B_LABEL]
        if ft_floors:
            relaxed = relaxed + [A19_LABEL]
            detail = detail + list(dict.fromkeys(
                f"A19: call {i}: the stack frame below entry sp{ev.ft[0]} is not compared"
                for p in paths_a + paths_b for i, ev in enumerate(p.events) if ev.ft))
        if tails:
            relaxed = relaxed + [tail_entry_label(tails)]
            # One ASSUMES line per target (the pipeline writes relaxed_detail so): the certificate's own record of
            # the label, which recheck matches to it (review-borrow-f B1).
            detail = detail + [a17_assumes_line(ln) for ln in tails]
        used = tuple(n for n, on in (("A17", tails), ("A18", library), ("A19", ft_floors)) if on)  # _WHEN_USED this proof states
        return Result(verdict, reason, paths=paths, seconds=time.monotonic() - t0, smt2=smt2,
                      pairs_smt2=pairs_smt2, assumptions=_assumption_text(arch, used),
                      bound=bound, backstop=backstop, relaxed=relaxed, relaxed_detail=detail, noreturn_facts=facts,
                      noreturn_library=[name for name, _ in library],
                      tail_assumed=tails, budget_note=budget_note,
                      assumptions_smt2=assumptions_certificate(named, about), **extra)
    if res == z3.unknown:
        if query_out_of_time or clock.expired() or (clock.limit is not None and s.reason_unknown() == "interrupted"):
            return Result(UNKNOWN, f"the equivalence query at K={k} was not decided: {clock.text()}", paths=paths,
                          seconds=secs, smt2=smt2, backstop=backstop, budget_note=clock.text(),
                          query_timed_out=k if cuts else None)
        if main_backstop:
            return Result(UNKNOWN, backstop_text(timeout_ms), paths=paths, seconds=secs, smt2=smt2, backstop=True)
        why = s.reason_unknown()
        if "resource" in why or why == "canceled" or split_why:     # canceled: see symex.hit_backstop
            why = f"the solver used up its work budget ({rlimit:,} z3 rlimit units) on the equivalence query"
        if split_why:
            why += f"; {split_why}"
        return Result(UNKNOWN, why, paths=paths, seconds=secs, smt2=smt2, backstop=backstop)
    if placement is not None:
        # A difference. Report one at drdoom's layout if there is one (it can be replayed); if every difference
        # needs the C's own sections elsewhere, the C depends on where a linker puts its own objects.
        where = placement.describe(s.model())
        r0, s0, why0, bs0 = _at_link_layout(s, placement, inputs, query, q, split_pairs, disjuncts, rlimit,
                                            timeout_ms)
        if r0 == z3.sat and _rodata_mismatch(inputs, s0.model(), query):
            # Its model reads read-only bytes not stated against the image (G12): asked again with all of them.
            stated = set(map(id, query))
            inputs.state_all()
            more = [f for f in inputs.facts if id(f) not in stated]
            query, q = [*more, *query], [*more, *q]     # (the goal stays last: split_pairs still apply)
            r0, s0, why0, bs0 = _at_link_layout(s, placement, inputs, query, q, split_pairs, disjuncts, rlimit,
                                                timeout_ms, quick=False)    # (s lacks the facts just stated)
        backstop = backstop or bs0
        if r0 == z3.sat:
            s = s0
        elif r0 == z3.unsat:
            text = placement_send_back(where)
            return Result(UNSUPPORTED, text, paths=paths, seconds=time.monotonic() - t0, smt2=smt2,
                          backstop=backstop, placed=text)
        else:
            return Result(UNKNOWN, "the versions differ with the recompiled C's own sections placed elsewhere than "
                          f"drdoom links them, and the solver could not tell whether they also differ where drdoom "
                          f"links them ({why0})", paths=paths, seconds=time.monotonic() - t0, smt2=smt2,
                          backstop=backstop)
    keep = _keep_saved(inputs, paths_a)
    m0 = s.model()
    if not _satisfies(m0, query):
        # A solver left unreliable (an interrupt from the check's time budget reaching it between calls gives
        # models that miss its assertions, checkbudget.clear_pending): no counterexample to show, so none claimed.
        return Result(UNKNOWN, "the solver found a difference but its model does not satisfy the query, so there is "
                      "no counterexample to show", paths=paths, seconds=time.monotonic() - t0, smt2=smt2,
                      backstop=backstop)
    m = _image_checked(inputs, _friendly_model(s, arch, inputs, sig, rlimit, keep), m0, query)
    if m is not m0 and not _satisfies(m, query):
        m = m0                  # the nicer model must be a model of the query too, as prefer()'s is below
    differs, events, original = _explain(m, explain)
    layout = [name[len(LAYOUT):] for name in differs if name.startswith(LAYOUT)]
    if layout:
        return Result(UNSUPPORTED, "a callee can see this function's stack frame, and the two versions lay it "
                      "out differently there (the prover needs the same layout): " + ", ".join(layout),
                      paths=paths, seconds=secs, backstop=backstop)
    if ends is not None and _only_the_canary(ends, ex_a.noreturn_targets, original, differs):
        return Result(UNSUPPORTED, "the original has a stack protector and the recompiled C has none: a callee that "
                      "can write this function's frame can overwrite the guard value, and the original then stops "
                      "at __stack_chk_fail: " + ", ".join(differs), paths=paths, seconds=secs, backstop=backstop)
    # The verdict is settled above, from the model as before. Now only choose which counterexample to report:
    # one the emulator can run (replayable.py). The new model is taken only if it satisfies the original query
    # and still names a difference of the same sort (no frame-layout one); otherwise the one above stays.
    images = [(v.base, v.base + len(v.code)) for v in (a, b)] + [(x, x + len(d)) for x, d in rodata or []]
    declared = dict(zip(arch.arg_regs, sig.arg_bytes))
    args = [(inputs.named[r], declared.get(r, 8)) for r in arch.arg_regs if r in inputs.named]
    # (The Differ's memory probes, by name: probe_mem, and probe_call{k}_mem for call k.)
    ncalls = max((len(p.events) for p in paths_a + paths_b), default=0)
    probes = [z3.BitVec(n, 64) for n in ["probe_mem", *(f"probe_call{k}_mem" for k in range(ncalls))]]
    better = replayable.prefer(s, m, paths_a + paths_b, inputs.sp0, _merge_ranges(images + list(readonly or [])),
                               args, keep, probes)
    better = _image_checked(inputs, better, m, query)
    if better is not m and _satisfies(better, query):
        d2, e2, _ = _explain(better, explain)
        if d2 and not any(name.startswith(LAYOUT) for name in d2):
            m, differs, events = better, d2, e2
    return Result(COUNTEREXAMPLE, ", ".join(differs), paths=paths, seconds=time.monotonic() - t0, smt2=smt2,
                  counterexample=_extract(m, inputs, differs, query, events), backstop=backstop)


def _explain(m: z3.ModelRef, explain: list) -> tuple[list[str], list, PathResult | None]:
    """(what differs, the original's calls, the original's path) on the pair of paths the model takes."""
    for pa, pb, parts in explain:
        if z3.is_true(m.eval(z3.And(*pa.cond, *pb.cond), model_completion=True)):
            return [name for name, c in parts if z3.is_true(m.eval(c, model_completion=True))], pa.events, pa
    return [], [], None


def _only_the_canary(ends, targets: set[int], original: PathResult | None, differs: list[str]) -> bool:
    """Whether a difference is one the original's stack protector alone explains: drdoom compiles recovered C
    without one, so no C can match the guard value in the frame or the call when it was overwritten. Only ever
    turns a counterexample into "not supported"."""
    guard = {t for t in targets if ends.name_of(t) == "__stack_chk_fail"}
    if not guard or original is None or not differs:
        return False
    if original.kind == "noreturn":
        t = original.events[-1].target
        if t.as_long() in guard:
            return True
    return all("stack frame" in d for d in differs)


def _relaxation_labels(arch: Arch, sig: Signature) -> dict[str, str]:
    return {
        "entry": ("callees with no known signature read no argument register the original leaves untouched past "
                  f"this function's {len(sig.arg_bytes)} declared parameter(s)"),
        "ret2": (f"callees whose signature gives a result of at most 8 bytes, or a struct returned through memory, "
                 f"leave no part of their result in {arch.ret_reg2}"),
        "site": ("callees reached through a function pointer read only the arguments its function-pointer type "
                 "in the recovered C declares, at the declared widths (for a type with no parameter list, such as "
                 "int (*)(), the arguments the call passes, at the widths it passes them)"),
        "sret": "this function returns its struct only through x8 (x0 holds no part of its result)",
        "x8": "callees not declared to return a struct through x8 don't read x8",
        "x8 entry": ("this function returns no struct through memory, as its declared return type says (so x8, "
                     "where its caller would put the address for one, holds nothing its callees read)"),
        "stack": ("callees read no stack argument at calls where the original leaves its last argument register "
                  "unset (wrong if an argument went on the stack anyway: a struct passed in memory, an __int128 "
                  "or long double, a floating-point argument past the vector registers, or, on Apple arm64, any "
                  "argument to a variadic function such as printf, which Apple passes on the stack)"),
        "clobber": ("a register the original left untouched across earlier calls holds nothing the next callee "
                    "reads, as the C calling convention says (wrong if the compiler kept a value there across "
                    "those calls, as GCC's -fipa-ra does)"),
        "varargs": ("variadic callees read no more variadic arguments than the original passes them (wrong if a "
                    "format string or count in the original asks for more: the callee then reads what an earlier "
                    "call, or this function's caller, left in an argument register)"),
        "al entry": ("this function is not variadic, as its declared prototype says (so AL, which a variadic "
                     "function's caller sets to its vector-register count, holds nothing its callees read)"),
        "al": ("{who} {verb} not variadic, as declared, so {pron} {reads} no AL (the vector-register count of a "
               "variadic call), although the original sets AL to such a count before the call"),
        "fargs": ("{who} {verb} no vector register ({regs}) as a floating-point argument unless {whose} signature "
                  "declares a float or double there (a callee with no known signature: none the original leaves as "
                  "it was at entry, unless it holds this function's own floating-point parameter)"),
        "fret": ("callers read no floating-point value from this function's vector result registers ("
                 + ("XMM0-1" if arch.name == "x86_64" else "v0-v3") + "): its declared return type has no "
                 "floating-point part (wrong if the original returns a float or double, which its callers read "
                 "in " + ("XMM0" if arch.name == "x86_64" else "d0") + ")"),
        "fpflags": ("callees, and this function's callers, don't read the floating-point exception flags ("
                    + ("MXCSR status bits" if arch.name == "x86_64" else "FPSR, saturation flag QC included")
                    + ") at the calls, or at the return, that the certificate names: there the two versions "
                    "had run different floating-point operations since entry or between calls (wrong for code "
                    "that tests the flags, as fetestexcept does)"),
        "result": (f"callees write their result to {arch.ret_reg}"
                   + (f" (and {arch.ret_reg2}, for a 16-byte result)" if arch.ret_reg2 else "")
                   + (" or, for a floating-point result, to " + ("XMM0-1" if arch.name == "x86_64" else "v0-v3")
                      if arch.vector_ret_regs else "")
                   + " rather than leave the value it held before the call (wrong for a callee that returns "
                   "nothing, if the compiler kept a value there across the call, as GCC's -fipa-ra does)"),
    }


def _relaxations(assume: list[z3.BoolRef], twins: list[tuple[list[z3.BoolRef], list[Twin]]], arch: Arch,
                 sig: Signature, rlimit: int, timeout_ms: int | None) -> tuple[list[str], list[str], bool]:
    """For a proof whose Differ left comparisons out on the strength of a declaration (Twin): (labels, detail
    lines, a check hit the wall-clock backstop). A label is given for each kind of relaxation the proof needs:
    the solver finds an input on which a left-out comparison differs, or can't rule one out (unknown counts as
    needed, so a label can only appear by mistake, never disappear)."""
    keys = sorted({t.key for _, ts in twins for t in ts})
    if not keys:
        return [], [], False
    backstop = False

    def needed(sel: set[str]) -> bool:
        nonlocal backstop
        ds = [z3.And(*cond, z3.Or(*[t.cond for t in ts if t.key in sel]))
              for cond, ts in twins if any(t.key in sel for t in ts)]
        s = budget(z3.Solver(), rlimit, timeout_ms)
        s.add(*assume, z3.Or(*ds) if len(ds) > 1 else ds[0])
        t0 = time.monotonic()
        r = _twin_check(s)
        backstop = backstop or (r == z3.unknown and hit_backstop(s, time.monotonic() - t0, timeout_ms))
        return r != z3.unsat

    if not needed(set(keys)):
        return [], [], backstop
    used = keys if len(keys) == 1 else [k for k in keys if needed({k})]
    text = _relaxation_labels(arch, sig)
    if "fargs" in used:
        who = sorted({t.who for _, ts in twins for t in ts if t.key == "fargs" and t.who})
        one = len(who) == 1
        text["fargs"] = text["fargs"].format(
            who=("the callee " if one else "the callees ") + ", ".join(who) if who else "callees",
            verb="reads" if one else "read", whose="its" if one else "their", regs=", ".join(arch.vector_arg_regs))
    if "al" in used:
        who = sorted({t.who for _, ts in twins for t in ts if t.key == "al" and t.who})
        one = len(who) == 1
        text["al"] = text["al"].format(who=("the callee " if one else "the callees ") + ", ".join(who),
                                       verb="is" if one else "are", pron="it" if one else "they",
                                       reads="reads" if one else "read")
    detail = list(dict.fromkeys(t.detail for _, ts in twins for t in ts if t.key in used))
    return [text[k] for k in used], detail, backstop


def _tail_assumed(paths: list[PathResult], tail_assumed) -> list[str]:
    """The A17 lines (check's tail_assumed: a target's lines, those of the targets reached through its own tail
    calls included) of the constant tail-call targets some path reaches."""
    if tail_assumed is None:
        return []
    # A jump to a function that never returns ends its path as "noreturn", not "tailcall", but its target was
    # checked (and maybe accepted under A17) all the same (review-borrow-f B2).
    targets = sorted({p.events[-1].target.as_long() for p in paths
                      if p.kind in ("tailcall", "noreturn") and p.events and z3.is_bv_value(p.events[-1].target)})
    lines: list[str] = []
    for t in targets:
        got = tail_assumed(t) or []
        lines += [got] if isinstance(got, str) else list(got)
    return list(dict.fromkeys(lines))


def a17_assumes_line(line: str) -> str:
    """The ASSUMES line for one A17 line: "A17: " and the text of the header's A17 line (a17_header_line;
    recheck/recheck.py pairs the two)."""
    return "A17: " + " ".join(line.split())


# In an A17 line (verify.Pair._borrow_refusal), after the target's hash: the target is reached by a call to code
# that never returns, not by a jump (red team residuals F1).
A17_CALLED = "; reached by a call, never returns"
# In an A17 line, after the target's hash: no symbol names the target; only the session's function list (Ghidra's
# analysis) makes it a function's entry (verify.Pair._listed_entry). The label says so too (tail_entry_label).
A17_LISTED = "; no symbol: a function entry by Ghidra's analysis only"
# The certificate header's A17 lines: a target reached by a tail call, or (A17_CALLED in the line) by a call to
# code that never returns.
A17_TAIL_HEADER = "; tail call to a function entry (A17): "
A17_CALL_HEADER = "; call to a function entry that never returns (A17): "


def a17_header_line(line: str) -> str:
    """The certificate header's line for one A17 line."""
    return (A17_CALL_HEADER if A17_CALLED in line else A17_TAIL_HEADER) + " ".join(line.split())


def tail_entry_label(tails: list[str]) -> str:
    """The label of a proof that rests on A17 (Result.relaxed), naming the targets (the text before " at 0x"
    in each line), each once: one target may have several lines (checked at several call depths, or reached
    through two callers), and the certificate lists them all. (Two targets of one name at different addresses, two
    static functions say, are both named.)"""
    at = {}
    for ln in tails:
        name, _, rest = ln.partition(" at 0x")
        at.setdefault((name, rest.split(" ", 1)[0]), name)
    who = list(at.values())
    one = len(who) == 1
    listed = list(dict.fromkeys(ln.partition(" at 0x")[0] for ln in tails if A17_LISTED in ln))
    also = ""
    if listed:
        lone = len(listed) == 1
        also = (f"; and {', '.join(listed)} {'is a function entry' if lone else 'are function entries'}, as only "
                f"Ghidra's analysis says (no symbol names {'it' if lone else 'them'}: a part split off a function "
                f"would not be one)")
    if any(A17_CALLED in ln for ln in tails):
        return (f"the function{'' if one else 's'} it reaches by a tail call or by a call that never returns "
                f"({', '.join(who)}) read{'s' if one else ''} only what a call passes {'it' if one else 'them'}, as "
                "a C function does (assumption A17), not what its caller left in other registers, in the flags, in "
                "the callee-saved registers or in its stack frame" + also)
    return (f"the function{'' if one else 's'} its tail call{'' if one else 's'} jump{'s' if one else ''} to "
            f"({', '.join(who)}) read{'s' if one else ''} only what a call passes {'it' if one else 'them'}, as a C "
            "function does (assumption A17), not what the jumper left in other registers, in the flags or in its "
            "dead stack frame" + also)


def _twin_check(s: z3.Solver):
    """A check whether a proof needs a relaxation (a seam for tests)."""
    return s.check()


def _main_check(s: z3.Solver):
    """The whole equivalence query's check (a seam for tests)."""
    return s.check()


def _fp_check(s: z3.Solver):
    """The FP tactic's try at the equivalence query (a seam for tests)."""
    return s.check()


def fp_tactic_solver() -> z3.Solver:
    return z3.Then(*FP_TACTIC).solver()


def _solve(s: z3.Solver, fs: list[z3.BoolRef], query: list[z3.BoolRef], floats: bool, rlimit: int,
           timeout_ms: int | None) -> tuple[object, z3.Solver]:
    """(answer, the solver that gave it) for the formulas fs, already in s. With floating-point terms, z3's FP
    tactic gets the first try (FP_TACTIC_RLIMIT of the budget); its sat counts only with a model of the
    original query. unknown, a failed tactic or an untrusted model -> s, the default solver, with the whole
    budget."""
    if floats:
        t = budget(fp_tactic_solver(), min(rlimit, FP_TACTIC_RLIMIT), timeout_ms)
        try:
            t.add(*fs)
            r = _fp_check(t)
            if r == z3.unsat:
                return r, t
            if r == z3.sat and _satisfies(t.model(), query):
                return r, t
        except z3.Z3Exception:
            pass
    return _main_check(s), s


def _pair_check(s: z3.Solver):
    """One path pair's check when the query is split (a seam for tests)."""
    return s.check()


@dataclass
class _PairSplit:
    result: object                      # z3.unsat (every pair), z3.sat (solver holds the model) or z3.unknown
    solver: z3.Solver | None = None
    why: str = ""
    backstop: bool = False
    parted: dict = dataclasses.field(default_factory=dict)  # pair index -> part count, for pairs proven by parts


def _pair_parts(d: z3.BoolRef) -> list[z3.BoolRef]:
    """A path pair And(c_1, ..., c_k, Or(p_1, ..., p_m)) (the path conditions, then "some compared part
    differs", as _check builds it) as the m formulas And(c_1, ..., c_k, p_j). Their Or is the pair itself (And
    distributes over Or), so the pair is unsat exactly when each of them is. Anything else: [d]."""
    if z3.is_and(d) and d.num_args() >= 1:
        last = d.arg(d.num_args() - 1)
        if z3.is_or(last) and last.num_args() > 1:
            head = [d.arg(i) for i in range(d.num_args() - 1)]
            return [z3.And(*head, p) for p in last.children()]
    return [d]


def _per_pair(assume: list[z3.BoolRef], pairs: list[z3.BoolRef], query: list[z3.BoolRef],
              original_pairs: list[z3.BoolRef], rlimit: int, timeout_ms: int | None) -> _PairSplit:
    """assume AND (pairs[0] OR ...), asked one pair at a time: unsat iff every pair is unsat. Each pair gets a
    fresh solver (z3's incremental mode can be far slower on hard bit-vector queries), and all
    pairs together get one more budget of rlimit units, spent in order, so the outcome is reproducible.
    A pair with several compared parts (_pair_parts) is first asked whole with at most half its share of what
    is left (left // pairs not yet asked // 2, so its parts keep a real budget: with a single pair, the whole
    ask repeats the main query that just ran out); if that doesn't decide it, it is asked one part at a time,
    with the rest (one disjunction of many large terms can cost z3 far more than its parts asked alone: the x86-64
    tree walk, 3e9 units whole against 0.17e9 for its parts).
    pairs may be normalised; a model is only trusted if it satisfies the original query (else that pair is
    asked again in its original form for a counterexample, and the pair is never counted as proven)."""
    left, undecided, backstop = rlimit, 0, False
    parted: dict[int, int] = {}

    def ask(fa, fd, cap=None):
        nonlocal left
        s = budget(z3.Solver(), left if cap is None else min(cap, left), timeout_ms)
        s.add(*fa, fd)
        w0, t1 = _work(s), time.monotonic()
        r = _pair_check(s)
        left -= max(_work(s) - w0, 1)
        return r, s, r == z3.unknown and hit_backstop(s, time.monotonic() - t1, timeout_ms)

    for i, d in enumerate(pairs):
        if left <= 0:
            undecided += len(pairs) - i
            break
        parts = _pair_parts(d)
        r, s, bs = ask(assume, d, left // (len(pairs) - i) // 2 if len(parts) > 1 else None)
        if r == z3.unknown and not bs and len(parts) > 1:
            # Too hard whole: each compared part on its own. Unsat only if every part is.
            for p in parts:
                if left <= 0:
                    r = z3.unknown
                    break
                r, s, bs = ask(assume, p)
                if r != z3.unsat:
                    break
            if r == z3.unsat:
                parted[i] = len(parts)
        if r == z3.unsat:
            continue
        if r == z3.sat:
            if _satisfies(s.model(), query):
                return _PairSplit(z3.sat, s)
            if not d.eq(original_pairs[i]) and left > 0:     # can't happen if the normaliser is right
                r, s, bs = ask(query[:-1], original_pairs[i])
                if r == z3.sat and _satisfies(s.model(), query):
                    return _PairSplit(z3.sat, s)
        undecided += 1
        backstop = backstop or bs
    if not undecided:
        return _PairSplit(z3.unsat, parted=parted)
    return _PairSplit(z3.unknown, why=f"asked one path pair at a time, {undecided} of {len(pairs)} pairs stayed "
                      "undecided", backstop=backstop)


def pairs_certificate(main_smt2: str, assume: list[z3.BoolRef], pairs: list[z3.BoolRef], about: str,
                      parted: dict[int, int] | None = None) -> str:
    """The split proof: the shared declarations and assumptions once, then one (push)/(pop) block per path
    pair. Each (check-sat) must answer unsat; the pairs are, in order, the arguments of the final `or` in the
    main certificate, so together they cover it. A pair in `parted` (proven one compared part at a time,
    _per_pair) has one block per part and one more that asserts the pair and the negation of its parts' `or`
    (unsat: the parts cover the pair). check_pairs re-checks the blocks one by one in fresh solvers (z3's
    incremental mode can be slow on these); any SMT-LIB solver can also run the file as it is."""
    parted = parted or {}
    decls = [ln for ln in main_smt2.splitlines() if ln.startswith(("(declare-fun", "(declare-const",
                                                                  "(declare-sort", "(define-sort"))]
    lines = [
        f"; drdoom per-pair certificate for {about}",
        f"; {len(pairs)} path pairs. The main certificate (<name>.smt2) asks assumptions AND (pair 0 OR ... OR",
        "; pair n-1); the whole query ran out of its work budget, so each pair was asked on its own. Every",
        "; block below must answer unsat: an OR is unsat exactly when each of its parts is.",
        f"; Asked of z3 {z3.get_version_string()}.",
        f"(set-logic {_logic_of(main_smt2)})",
        *decls,
        *[f"(assert {f.sexpr()})" for f in assume],
    ]
    claim = [ln for ln in main_smt2.splitlines() if ln.startswith(("; ASSUMES (not checked): A19:", "; A19 "))]
    lines[-len(decls) - len(assume) - 1:-len(decls) - len(assume) - 1] = claim
    if parted:
        lines.insert(4, "; A pair proven part by part: one block per compared part, then one showing the parts "
                     "cover the pair.")
    for i, d in enumerate(pairs):
        if i not in parted:
            lines += [f"; pair {i}", "(push 1)", f"(assert {d.sexpr()})", "(check-sat)", "(pop 1)"]
            continue
        parts = _pair_parts(d)
        for j, p in enumerate(parts):
            lines += [f"; pair {i} part {j}", "(push 1)", f"(assert {p.sexpr()})", "(check-sat)", "(pop 1)"]
        cover = z3.And(d, z3.Not(z3.Or(*parts)))
        lines += [f"; pair {i} covered by its parts", "(push 1)", f"(assert {cover.sexpr()})", "(check-sat)",
                  "(pop 1)"]
    return "\n".join(lines) + "\n"


def _logic_of(smt2: str) -> str:
    m = re.search(r"^\(set-logic (\S+)\)$", smt2, re.M)
    return m.group(1) if m else "QF_ABV"


def check_pairs(text: str, rlimit: int = MAIN_RLIMIT, timeout_ms: int | None = None) -> tuple[int, list[str]]:
    """Re-check a per-pair certificate: each block in a fresh solver with the shared prelude. Returns (blocks
    checked: one per pair, or per part and cover of a pair proven part by part; the ones not unsat, each named
    with its answer, and anything wrong with the file's shape). The shape checked: the header's path-pair
    count equals the number of distinct pairs, numbered 0..n-1; each pair has either one whole block, or part
    blocks numbered 0..m-1 and exactly one cover block, whose (not (or ...)) names m parts.
    This does not tie the blocks to the main query: a file whose blocks are unsat but are not the main
    query's pairs (or whose part blocks are not the pair's parts) passes here. recheck/recheck.py does tie them,
    with its link query (main AND NOT (shared AND some block)) and by comparing the prelude with the main
    certificate's declarations and assumptions; that, not this, is what shows the file covers the query."""
    pat = r"^; (pair (\d+)(?: part (\d+)|( covered by its parts))?)\n\(push 1\)\n(.*?)\n\(check-sat\)\n\(pop 1\)$"
    matches = list(re.finditer(pat, text, re.S | re.M))
    head = text[:matches[0].start()] if matches else text
    prelude = "\n".join(ln for ln in head.splitlines() if not ln.startswith("(set-logic"))
    bad: list[str] = []
    whole: dict[int, int] = {}
    parts: dict[int, list[int]] = {}
    covers: dict[int, list[int | None]] = {}
    for m in matches:
        name, i, body = m.group(1), int(m.group(2)), m.group(5)
        s = budget(z3.Solver(), rlimit, timeout_ms)
        s.from_string(prelude + "\n" + body)
        if m.group(3) is not None:
            parts.setdefault(i, []).append(int(m.group(3)))
        elif m.group(4):
            covers.setdefault(i, []).append(_cover_parts(s.assertions()[-1]) if len(s.assertions()) else None)
        else:
            whole[i] = whole.get(i, 0) + 1
        r = s.check()
        if r != z3.unsat:
            bad.append(f"{name} ({r})")
    seen = set(whole) | set(parts) | set(covers)
    h = re.search(r"^; (\d+) path pairs\b", text, re.M)
    if h is None:
        bad.append("the header gives no path-pair count")
    elif int(h.group(1)) != len(seen):
        bad.append(f"the header says {h.group(1)} path pairs, the file has {len(seen)}")
    if seen != set(range(len(seen))):
        missing = sorted(set(range(max(seen) + 1)) - seen)
        bad.append(f"the path pairs are not numbered 0..{len(seen) - 1}: no block for pair {missing[0]}")
    for i in sorted(seen):
        if i in whole:
            if i in parts or i in covers:
                bad.append(f"pair {i} has a whole block and part or cover blocks")
            elif whole[i] > 1:
                bad.append(f"pair {i} has {whole[i]} blocks")
            continue
        js = sorted(parts.get(i, []))
        if not js:
            bad.append(f"pair {i} has a cover block but no part blocks")
            continue
        if js != list(range(len(js))):
            bad.append(f"pair {i}'s parts are not numbered 0..{len(js) - 1}, each once: {js}")
        cs = covers.get(i, [])
        if len(cs) != 1:
            bad.append(f"pair {i} is proven part by part but has {len(cs)} 'covered by its parts' blocks (needs one)")
        elif cs[0] is None:
            bad.append(f"pair {i}'s cover block is not one assertion (and <pair> (not (or <parts>)))")
        elif cs[0] != len(js):
            bad.append(f"pair {i}'s cover block names {cs[0]} parts, the file has {len(js)} part blocks")
    return len(matches), bad


def _cover_parts(f: z3.ExprRef) -> int | None:
    """How many parts a cover block's assertion And(<pair>, Not(Or(p_0, .., p_m-1))) names; None for any other
    shape."""
    if not (z3.is_and(f) and f.num_args() >= 2 and z3.is_not(f.arg(f.num_args() - 1))):
        return None
    some = f.arg(f.num_args() - 1).arg(0)
    return some.num_args() if z3.is_or(some) else 1


def backstop_text(timeout_ms: int | None) -> str:
    return (f"the wall-clock backstop ({(timeout_ms or BACKSTOP_MS) / 1000:g} s) stopped the solver before its "
            "work budget ran out: this answer depends on machine load and is not reproducible")


# Clauses of the assumptions above that apply only to x86-64 (an assumption that starts "(x86-64)" is left out
# whole). Removed on other architectures, so the rest of each assumption stays intact.
_X86_ONLY_CLAUSES = (" or x86-64", ", nor, on x86-64, at the return address the call pushed", "that return address (x86-64) or at ",
                     " or that return address", ", nor (x86-64) the return address its call pushed",
                     " On x86-64, at a call to a variadic or unprototyped callee the original sets AL to the number of "
                     "vector registers the call uses (a constant from 0 to 8; at a call made in a variadic function "
                     "it may instead pass on its own AL untouched), so a callee with no known signature, called with "
                     "anything else in AL, doesn't read AL.",
                     "MXCSR = 0x1F80 on x86-64; ", "the first NaN operand quieted, else the default NaN, on x86-64 "
                     "SSE; ", " and under Rosetta 2 (x86-64)", ", or the whole of XMM i at an x86-64 variadic call "
                     "when AL > i (compared; where AL <= i, left out with the label \"varargs\")", "XMM0-7 / ", "XMM0-1 / ", "XMM0-1, ",
                     ", on x86-64 the direction flag and AL at a callee with no signature or call-site type, and DF at "
                     "its exits", " (x86-64: and DF clear)", "at each self-call DF is clear (x86-64), ",
                     "from 0x1000 and below 2**47 on x86-64; ", "; on x86-64 an R_X86_64_32 field below 4 GiB, an "
                     "R_X86_64_32S field below 2 GiB, a PC32 or PLT32 field within 2 GiB of itself",
                     " (and, on x86-64, the direction flag)")
# Text in A1, A10, A13, A14 and A16 that applies only to arm64, left out of x86-64 certificates.
_ARM64_ONLY_CLAUSES = ("Apple arm64 or ", " or on Linux arm64", " (and arm64's saturation flag QC, which saturating NEON integer ops set)", "; FPCR = 0 on arm64, so default-NaN and alternate handling are off", "; the first signalling "
                       "then the first quiet NaN on arm64", "on an Apple M1 (arm64) and ", " / v0-v7", " / v0-v3",
                       ", v0-v3", "; arm64 callees preserve d8-d15 (the low 8 bytes of v8-v15), and so must this "
                       "function (compared at exit)", "; from 0x1000 and below 2**48 on arm64", "; on arm64 an adrp "
                       "within 4 GiB of its instruction's page, an adr, literal load or conditional branch within 1 "
                       "MiB, an ABS32 or PREL32 field in 32 bits", ", b and bl included, which a linker gives a thunk "
                       "when they don't reach",
                       ": a matched arm64 retaa/retab (an undefined instruction on a core without pointer "
                       "authentication) is taken for the return it is on a core with it, the core the original was "
                       "built for", "On arm64, x18 is caller-saved too: a temporary any callee may change on Linux, "
                       "and on Apple the platform register, which the kernel may zero at any moment, so code that "
                       "reads or writes it there is refused (equiv.check's `apple`). ")


# Assumptions stated only in a proof that uses them (A17: tail calls to function entries, check's tail_assumed; A18:
# library functions taken by name to never return, Result.noreturn_library).
_WHEN_USED = ("A17", "A18", "A19")


def _assumption_text(arch: Arch, used: tuple[str, ...] = ()) -> list[str]:
    """The assumptions in this module's docstring that apply to `arch`, one whole assumption per entry; of
    those in _WHEN_USED, only the ones in `used`."""
    text = __doc__.split("\nAssumptions")[1].split("\nRelaxations")[0].split("\n", 1)[1]
    out = []
    for item in re.split(r"\n(?=\s*A\d+\.)", text):
        item = " ".join(item.split())
        if not item:
            continue
        number = item.split(".", 1)[0]
        if number in _WHEN_USED:
            if number not in used:
                continue
            item = re.sub(r" \(Stated only in a proof that uses it[^)]*\)", "", item, count=1)
        if arch.name != "x86_64":
            if item.split(" ", 1)[1].startswith("(x86-64)"):
                continue
            for clause in _X86_ONLY_CLAUSES:
                item = item.replace(clause, "")
        else:
            for clause in _ARM64_ONLY_CLAUSES:
                item = item.replace(clause, "")
        out.append(item)
    return out


def _keep_saved(inputs: Inputs, paths: list[PathResult]) -> list[z3.BoolRef]:
    """Preferences for _friendly_model: callees that saw the frame leave the bytes holding saved registers as
    they were. The model lets a callee change them (A7 no longer excludes them), but such a counterexample
    can't be replayed."""
    out = []
    for p in paths:
        keep, saved = [], frozenset()
        for k, ev in enumerate(p.events):
            if ev.frame and not ev.noreturn:
                lo, before, now = ev.frame
                saved = saved | now        # after the first such call the slots hold that callee's output
                keep += [z3.Select(inputs.frame_out(k, ev.myself), z3.BitVecVal(x, 64)) == before[x - lo]
                         for x in sorted(saved) if x >= lo]
        if keep:
            out.append(z3.Implies(z3.And(*p.cond), z3.And(*keep)))
    return out


def _friendly_model(s: z3.Solver, arch: Arch, inputs: Inputs, sig: Signature | None = None,
                   rlimit: int = MAIN_RLIMIT, keep: list[z3.BoolRef] | None = None) -> z3.ModelRef:
    """A model of the (sat) query, preferring argument values below 2**47 if there is one. Same claim,
    but a counterexample the emulator can replay: x86-64 Unicorn truncates non-canonical addresses.
    Arguments declared 4 bytes or narrower are preferred below 2**32 first: their upper half is junk the
    function shouldn't use, and a difference hidden there may be invisible to a real callee in replay.
    Optional, so each try gets its own small budget (FRIENDLY_RLIMIT); when that runs out the plain model
    is used."""
    m = s.model()
    named = {k.lower(): v for k, v in inputs.named.items()}
    regs = [r for r in arch.arg_regs if r.lower() in named]
    low = [z3.ULT(named[r.lower()], 1 << 47) for r in regs]
    narrow = [z3.ULT(named[r.lower()], 1 << 32) for r, n in zip(regs, sig.arg_bytes if sig else []) if n <= 4]
    # The stack where replay puts it, if the difference shows there too (A2 allows any stack outside the images).
    usual = [z3.UGE(inputs.sp0, STACK_LO), z3.ULT(inputs.sp0, STACK_HI)]
    s.set("rlimit", FRIENDLY_RLIMIT)
    try:
        tries = ([*low, *narrow, *keep], [*low, *keep], keep) if keep else ()
        plain = (*tries, [*low, *narrow], low)
        for prefs in (*([*usual, *p] for p in plain), *plain):
            if not prefs:
                continue
            s.push()
            s.add(*prefs)
            try:
                if s.check() == z3.sat:
                    return s.model()
            finally:
                s.pop()
    finally:
        s.set("rlimit", max(1, min(rlimit, 2**32 - 1)))
    return m


def _most_visits(p: PathResult) -> int:
    """The most times this path entered any one instruction (symex counts every entry in its trace)."""
    counts: dict[int, int] = {}
    for a in p.trace:
        counts[a] = counts.get(a, 0) + 1
    return max(counts.values(), default=1)


# Rounds of stating more read-only bytes when a difference's model reads ones against the image
# (_rodata_refinement); after them every byte is stated.
RODATA_ROUNDS = 3


def _with_rodata(named: list[tuple[str, z3.BoolRef]], inputs: Inputs) -> list[tuple[str, z3.BoolRef]]:
    """named with the read-only facts stated since it was made (Inputs.facts) added at the end, named as
    named_assumptions names them."""
    have = {n for n, _ in named}
    out = list(named)
    count: dict[int, int] = {}
    for x, f in zip(inputs.fact_addrs, inputs.facts):
        count[x] = count.get(x, 0) + 1
        name = f"assume_rodata_{x:#x}" + (f"_{count[x]}" if count[x] > 1 else "")
        if name not in have:
            have.add(name)
            out.append((name, f))
    return out


def _rodata_mismatch(inputs: Inputs, m: z3.ModelRef, fs: list[z3.BoolRef]) -> list[int]:
    """The read-only addresses whose facts fs doesn't hold (Inputs.note_read) where the model of fs reads initial
    memory with another value than the image's. Empty: setting initial memory to the image at every byte not read keeps the
    model, so it is a model with every fact stated (fs read initial memory only through these selects)."""
    ids = {f.get_id() for f in fs}
    held = {x for x, f in zip(inputs.fact_addrs, inputs.facts) if f.get_id() in ids}
    bad = []
    for addr in _mem_reads(fs, inputs.mem0_raw):
        a = m.eval(addr, model_completion=True)
        if not z3.is_bv_value(a):
            continue
        v = a.as_long()
        real = inputs.rodata_value(v)
        if real is None or v in held:
            continue
        got = m.eval(z3.Select(inputs.mem0_raw, a), model_completion=True)
        if not z3.is_bv_value(got) or got.as_long() != real:
            bad.append(v)
    return bad


# A6b (symex Executor._assume_not_dead_stack): the name of its switch among the named assumptions, and its label.
A6B_NAME = "assume_A6b"
A6B_LABEL = ("the original reaches no stack memory below its stack pointer through an address it computes or reads "
             "from memory (before its first call, none past the 128-byte red zone of x86-64 and Apple arm64): only "
             "the leftovers of finished calls are there, and reaching them is undefined in C")


def _a6b_off(fs: list[z3.BoolRef], inputs: Inputs) -> list[z3.BoolRef]:
    """fs with A6b's switch off: the A6B_NAME assumption left out, Inputs.a6b_off asserted (every A6b condition
    true)."""
    on = z3.Not(inputs.a6b_off)
    return [f for f in fs if not f.eq(on)] + [inputs.a6b_off]


def _a6b_needed(query: list[z3.BoolRef], inputs: Inputs, rlimit: int, timeout_ms: int | None) -> tuple[bool, bool]:
    """Whether an unsat query needs A6b: (needed, backstop). The query is asked again with A6b's switch off;
    anything but unsat counts as needed, so the label can only appear by mistake, never disappear."""
    s = budget(z3.Solver(), rlimit, timeout_ms)
    s.add(*_a6b_off(query, inputs))
    t0 = time.monotonic()
    r = s.check()
    return r != z3.unsat, r == z3.unknown and hit_backstop(s, time.monotonic() - t0, timeout_ms)


# Work budget of each _a6_vacuous question.
A6_RLIMIT = 50_000_000


def _a6_vacuous(ex_a, paths_a: list[PathResult], assume: list[z3.BoolRef], inputs: Inputs,
                timeout_ms: int | None) -> tuple[str, bool]:
    """Why the proof can't stand because assumption A6 alone makes one of the original's paths (or cut paths)
    impossible, else "": (reason, backstop). A6 is put on addresses the executor finds not computed from the
    entry stack pointer; an original that launders a frame address past that test (red team 2 X1: through a
    read-only table, or by bits) gets "outside the stack window" on its own slot, and its path drops out of the
    query unseen, so any rewrite would be proven there. A path with A6 conditions that is unsat or undecided with
    them (assumptions and read-only facts included) is asked again without them: possible then, or undecided, is a
    refusal. Unsat both ways is a path no input takes. Unsat with fewer facts is unsat with all; a sat answer
    without A6 is checked against the image (_rodata_mismatch) and asked again with every byte when it reads
    one against it."""
    if not ex_a.a6_conds:
        return "", False
    backstop = False

    def ask(conds):
        nonlocal backstop
        for _ in range(2):
            fs = [*assume, *inputs.facts, *conds]
            s = budget(z3.Solver(), A6_RLIMIT, timeout_ms)
            s.add(*fs)
            t0 = time.monotonic()
            r = s.check()
            backstop = backstop or (r == z3.unknown and hit_backstop(s, time.monotonic() - t0, timeout_ms))
            if r == z3.sat and _rodata_mismatch(inputs, s.model(), fs):
                inputs.state_all()          # a model reading a byte against the image: ask with every byte
                continue
            return r
        return r

    conds = [p.cond for p in paths_a] + [list(c) for c in ex_a.cuts]
    for cond in conds:
        rest = [c for c in cond if c.get_id() not in ex_a.a6_conds]
        if len(rest) == len(cond):
            continue
        if ask(cond) == z3.sat:
            continue                    # possible with A6
        # Impossible with A6, or undecided (the solver ran out of work or time: it may be impossible, and an
        # undecided answer must not let a path drop out unseen): asked again without A6.
        r = ask(rest)
        if r != z3.unsat:
            return ("assumption A6 alone makes a path of the original impossible: it reaches an address the prover "
                    "takes for one not computed from the stack pointer, and only if that address is outside its "
                    "stack window can the path be taken; the original computes a stack address in a way the "
                    "prover can't follow (through a table, bit by bit, or by comparing the stack pointer with a "
                    "fixed address), so a proof would leave that path out unseen"), backstop
    return "", backstop


def _image_checked(inputs: Inputs, m: z3.ModelRef, checked: z3.ModelRef, query: list[z3.BoolRef]) -> z3.ModelRef:
    """m, a model chosen after the verdict (a nicer counterexample), unless it reads read-only bytes the query
    doesn't state with values the image doesn't have: then `checked`, the model the verdict rests on (G12)."""
    return checked if m is not checked and _rodata_mismatch(inputs, m, query) else m


def _rodata_refinement(inputs: Inputs, m: z3.ModelRef, query: list[z3.BoolRef]) -> bool:
    """True (ask again) when the model of the query reads read-only bytes not stated against the image: the
    pages around them are stated (Inputs.state), and after RODATA_ROUNDS - 1 such rounds every byte. False when
    the model agrees with the image wherever it reads it (a real difference, as far as read-only data goes)."""
    bad = _rodata_mismatch(inputs, m, query)
    if not bad:
        return False
    inputs.rounds += 1
    if inputs.rounds >= RODATA_ROUNDS:
        inputs.state_all()
    for v in bad:
        inputs.state(v & ~0xFFF, (v & ~0xFFF) + 0x1000)     # the page around it: fewer rounds
    return True


def _original_bound(assume: list[z3.BoolRef], paths_a: list[PathResult], cuts_b: list[list[z3.BoolRef]], k: int,
                    timeout_ms: int | None = None) -> tuple[int | None, str, bool, list[z3.BoolRef] | None]:
    """(K', why none, backstop, the unsat query): the largest K' <= k such that no input on which the original
    completes with no instruction entered more than K'+1 times reaches one of the recovered C's cut paths
    (cuts_b). None when there is none (the reason, when the solver gave up, in `why`). An unknown answer counts
    as reaching (the bound then shrinks)."""
    if not cuts_b:
        return k, "", False, None
    cut = z3.Or(*[z3.And(*c) for c in cuts_b])
    most = [(_most_visits(p), p) for p in paths_a]
    backstop, why, last = False, "", None
    left = ORIGINAL_BOUND_RLIMIT        # one budget for every check below, spent in order
    for kk in range(k, -1, -1):
        within = [z3.And(*p.cond) for m, p in most if m <= kk + 1]
        if not within:
            break
        if last == len(within):
            continue                    # the same inputs as at kk + 1, which reach a cut
        last = len(within)
        if left <= 0:
            why = why or " (or the solver could not tell: its work budget was used up)"
            break
        guard = [cut, z3.Or(*within)]
        s = budget(z3.Solver(), left, timeout_ms)
        s.add(*assume, *guard)
        w0, t0 = _work(s), time.monotonic()
        r = s.check()
        left -= max(_work(s) - w0, 1)
        if r == z3.unknown:
            backstop = backstop or hit_backstop(s, time.monotonic() - t0, timeout_ms)
            why = f" (or the solver could not tell: {s.reason_unknown()})"
        if r == z3.unsat:
            return (kk if kk > 0 else None), why, backstop, guard
        if kk == 0:
            break
    return None, why, backstop, None


def _feasible(assume: list[z3.BoolRef], cuts: list[list[z3.BoolRef]],
              timeout_ms: int | None = None) -> tuple[bool, bool]:
    """(can any input reach a cut path?, the answer came from the wall-clock backstop). Unknown counts as
    yes: the claim then stays BOUNDED."""
    s = budget(z3.Solver(), CUT_RLIMIT, timeout_ms)
    s.add(*assume, z3.Or(*[z3.And(*c) for c in cuts]))
    t0 = time.monotonic()
    r = s.check()
    return r != z3.unsat, r == z3.unknown and hit_backstop(s, time.monotonic() - t0, timeout_ms)


def _at_link_layout(s: z3.Solver, placement, inputs: Inputs, query: list[z3.BoolRef], q: list[z3.BoolRef],
                    split_pairs, disjuncts, rlimit: int, timeout_ms: int | None, quick: bool = True):
    """The sat query `s` (a model where the versions differ, with A16's distances anywhere) asked again at
    drdoom's own layout, where initial memory holds the C's own read-only data as drdoom linked it: (answer, the
    solver holding the model, why unknown, backstop). The model in `s` is kept when it is already such a layout.
    Asked like the main query: whole, and per path pair when the whole query runs out of budget. quick=False:
    always asked anew (`s` doesn't hold all of `query`)."""
    at0 = placement.at_link_layout()
    facts = placement.link_layout_facts(inputs.mem0_raw)
    if quick and _satisfies(s.model(), at0 + facts):
        # Already one: asked again with the layout asserted, so that the nicer models picked next keep it.
        s.add(*at0, *facts)
        if _layout_check(s) == z3.sat:
            return z3.sat, s, "", False
    s0 = budget(z3.Solver(), rlimit, timeout_ms)
    s0.add(*q, *at0, *facts)
    t1 = time.monotonic()
    r0 = _layout_check(s0)
    if r0 == z3.sat and q is not query and not _satisfies(s0.model(), query):
        # normalised: never trust it over the original query (as the main query)
        s0 = budget(z3.Solver(), rlimit, timeout_ms)
        s0.add(*query, *at0, *facts)
        t1 = time.monotonic()
        r0 = _layout_check(s0)
    if r0 != z3.unknown:
        return r0, s0, "", False
    if hit_backstop(s0, time.monotonic() - t1, timeout_ms):
        return r0, s0, backstop_text(timeout_ms), True
    if split_pairs is None:
        return r0, s0, f"the solver used up its work budget ({rlimit:,} z3 rlimit units)", False
    split = _per_pair([*q[:-1], *at0, *facts], split_pairs, [*query, *at0, *facts], disjuncts, rlimit, timeout_ms)
    return split.result, split.solver, split.why, split.backstop


def _layout_check(s: z3.Solver):
    """The equivalence query's check at drdoom's own layout of the recompiled C (a seam for tests)."""
    return s.check()


def placement_send_back(where: str) -> str:
    from drdoom import placement as _placement
    return _placement.send_back(where)


def _link_layout_refused(arch: Arch, inputs: Inputs, images, timeout_ms: int | None) -> str:
    """Why drdoom's own layout of the recompiled C (every A16 distance 0) breaks A16 or A2, or "": then the claim
    would cover no real link (placement review finding 4)."""
    pl = inputs.placement
    at0 = [(v, z3.BitVecVal(0, 64)) for v in pl.vars]
    s0 = budget(z3.Solver(), LAYOUT_RLIMIT, timeout_ms)
    s0.add(*[z3.substitute(f, *at0) for n, f in named_assumptions(arch, inputs, images)
             if n.startswith(("assume_A16_", "assume_A2_"))])
    if s0.check() == z3.sat:
        return ""
    return ("drdoom's layout of the recompiled C is not one the placement assumption (A16) allows, so the proof "
            "would cover no real link")


def _assumptions_hold(assume: list[z3.BoolRef], timeout_ms: int | None = None,
                      inputs: Inputs | None = None) -> tuple[bool, str, bool]:
    """(some entry state satisfies every assumption, why not, the answer came from the wall-clock backstop).
    Unknown counts as no: a proof is only as good as the assumptions it rests on being possible at all.
    With `inputs`: the read-only bytes not stated (Inputs.note_read) count too: a model that reads one of them
    with another value than the image's is no witness, and the question is asked again with every byte."""
    s = budget(z3.Solver(), CUT_RLIMIT, timeout_ms)
    s.add(*assume)
    t0 = time.monotonic()
    r = _assumption_check(s)
    if r == z3.sat and inputs is not None and _rodata_mismatch(inputs, s.model(), assume):
        stated = set(map(id, assume))
        inputs.state_all()
        s.add(*[f for f in inputs.facts if id(f) not in stated])
        r = _assumption_check(s)
    if r == z3.sat:
        return True, "", False
    if r == z3.unsat:
        return False, ("the prover's assumptions about the entry state contradict each other (no input satisfies "
                       "them all), so the equivalence query's unsat answer proves nothing"), False
    bs = hit_backstop(s, time.monotonic() - t0, timeout_ms)
    return False, ((backstop_text(timeout_ms) + "; ") if bs else "") + (
        "the solver could not show that any input satisfies the prover's assumptions about the entry state, so "
        "the equivalence query's unsat answer may prove nothing"), bs


def _assumption_check(s: z3.Solver):
    """Whether the assumptions alone are satisfiable (a seam for tests)."""
    return s.check()


def _note(smt2: str, line: str) -> str:
    """A certificate with one more header comment."""
    first, nl, rest = smt2.partition("\n")
    return first + nl + line + "\n" + rest


def _satisfies(m: z3.ModelRef, fs: list[z3.BoolRef]) -> bool:
    return all(z3.is_true(m.eval(f, model_completion=True)) for f in fs)


def _top_level_spans(text: str) -> list[tuple[int, int]]:
    """[start, end) of each top-level S-expression of an SMT-LIB script (comments, strings, |symbols| skipped)."""
    spans, depth, start, i, n = [], 0, 0, 0, len(text)
    while i < n:
        c = text[i]
        if c == ";":
            j = text.find("\n", i)
            i = n if j < 0 else j
            continue
        if c == '"':
            j = i + 1
            while j < n and not (text[j] == '"' and (j + 1 >= n or text[j + 1] != '"')):
                j += 2 if text[j] == '"' else 1
            i = j + 1
            continue
        if c == "|":
            j = text.find("|", i + 1)
            i = n if j < 0 else j + 1
            continue
        if c == "(":
            if depth == 0:
                start = i
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                spans.append((start, i + 1))
        i += 1
    return spans


def _name_assumptions(smt2: str, names: list[str]) -> str | None:
    """The script with its first len(names) assertions (the assumptions, which every query here asserts
    first) wrapped as (assert (! ... :named NAME)), so a re-checker can tell them from the question; None if
    the script has fewer assertions than that."""
    spans = [(x, y) for x, y in _top_level_spans(smt2) if smt2.startswith("(assert", x)]
    if len(spans) < len(names):
        return None
    out, pos = [], 0
    for (x, y), name in zip(spans, names):
        out += [smt2[pos:x], "(assert (! ", smt2[x + len("(assert"):y - 1].strip(), f" :named {name}))"]
        pos = y
    out.append(smt2[pos:])
    return "".join(out)


# 2: named assumptions, code hashes, .assumptions/.feasible/.link companions (none: format 1). 3: the paths cut at
# the loop bound named in the query (drdoom_cut_K<k>, assume_cut_K<k>), and for a BOUNDED claim about the
# original the guard it rests on (drdoom_cutB_K<k_b>, assume_cutB_K<k_b>; drdoom_within_K<K'>,
# assume_within_K<K'>), which <name>.feasible.smt2 asks for exactly; a call of the function to itself named
# self<k>_... (symex.Inputs, keyed by the call's kind and index); sha256 lines in <name>.feasible.smt2; a placed
# certificate's build files <stem>.o and <stem>.own.elf next to it (pipeline.BUILD_SUFFIXES); and one
# "; never returns (A18): <name>: <reason>" header line per library function the proof takes by name to never
# return (header comments, no label) (certificate red team, C3, C4 and C6).
CERT_FORMAT = 3


def smt_logic(floats: bool) -> str:
    """The certificate's logic: arrays and bit-vectors, plus IEEE floating point when the code has float ops."""
    return "QF_ABVFP" if floats else "QF_ABV"


# A FloatingPoint sort, operation, conversion or rounding mode in SMT-LIB text (z3's spellings and the
# standard's). A false match only widens the logic.
_FP_TERM = re.compile(r"\(_ FloatingPoint\b|\bRoundingMode\b|\(fp[ .]|\(_ (?:to_fp|fp\.)|\bFloat(?:16|32|64|128)\b|"
                      r"\b(?:RNE|RNA|RTP|RTN|RTZ|roundNearestTies\w+|roundToward\w+)\b")


def uses_fp(smt2: str) -> bool:
    """Whether SMT-LIB text has floating-point terms: its logic must then include FP, or a solver may reject it
    (a query can have them without a float op in the code: a float argument or result compared, say)."""
    return _FP_TERM.search(smt2) is not None


def _certificate(s: z3.Solver, arch: Arch, a: Version, b: Version, normalised: bool,
                 bound: int | None = None, rlimit: int = MAIN_RLIMIT, facts: list[str] = (),
                 names: list[str] | None = None, floats: bool = False, placement=None, tails: list[str] = (),
                 library: list[tuple[str, str]] = (), floors: list[int] = ()) -> str:
    """The query in s as a certificate. tails: the tail-call targets taken for C functions (A17), one line
    each. facts: why each callee a path ends at never returns, for the code judged by its instructions (A12);
    library: (name, reason) of each library function taken by name to never return (A18), one line each; names:
    the assumptions' names (s asserts the assumptions first, then the question), see _name_assumptions; floats:
    the code ran floating-point operations (the logic then has FP; so does a query with FP terms, uses_fp)."""
    header = [
        f"; drdoom equivalence certificate ({arch.name})",
        f"; drdoom certificate format {CERT_FORMAT}",
        f"; A = {a.label} @ {a.base:#x} ({len(a.code)} bytes), B = {b.label} @ {b.base:#x} ({len(b.code)} bytes)",
        f"; sha256 A (original bytes): {hashlib.sha256(a.code).hexdigest()}",
        f"; sha256 B (recompiled bytes): {hashlib.sha256(b.code).hexdigest()}",
        "; The query asks for an entry state where A and B behave differently.",
        "; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).",
        f"; Asked of z3 {z3.get_version_string()} with a work budget of {rlimit:,} rlimit units (counts differ "
        "between z3 versions).",
    ]
    if bound is not None:
        header += [f"; BOUNDED: {bound_text(bound)}.",
                   "; Paths past that bound are left out, so unsat covers exactly the inputs within it.",
                   f"; drdoom_cut_K{bound}, defined by the assumption assume_cut_K{bound}, names those paths; the "
                   "question never asks about them."]
    if normalised:
        header += ["; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).",
                   "; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them;",
                   "; <name>.link.smt2 instantiates the lemmas so that this query follows from the original."]
    header += [f"; split-off cold part of A: {addr:#x} ({len(code)} bytes)" for addr, code in a.parts]
    # The cold parts' bytes are part of what was proven, as the main part's are (review F4).
    header += [f"; sha256 A cold part {addr:#x}: {hashlib.sha256(code).hexdigest()}" for addr, code in a.parts]
    if placement is not None:
        header.append(placement.header())
    header += [f"; never returns (A12): {' '.join(line.split())}" for line in facts]
    if facts:
        header += ["; The code each A12 line was decided from is not hashed: A12 is a stated assumption."]
    header += [f"; never returns (A18): {name}: {' '.join(reason.split())}" for name, reason in library]
    if library:
        header += ["; Each A18 line names an imported library function taken to never return by its name alone",
                   "; (assumption A18 in drdoom/equiv.py, the list in drdoom/noreturn.py): its code is not examined."]
    if floors:
        header += a19_header_lines(floors)
    header += [a17_header_line(line) for line in tails]
    if tails:
        header += ["; Each A17 line's target is assumed to read only what a call passes it (a stated assumption: the",
                   "; certificate does not cover the target's code, whose bytes the line hashes)."]
    body = s.to_smt2()
    floats = floats or uses_fp(body)
    if floats:
        header += ["; Floating-point operations are IEEE 754 in SMT-LIB's FloatingPoint theory, rounding to nearest even",
                   "; (assumption A13), with the result bits of NaNs chosen by the architecture's rules (strict: NaN",
                   "; payloads are compared); fp.to_ieee_bv is z3's, applied to non-NaN values only."]
    named = _name_assumptions(body, names) if names is not None else None
    if named is not None:
        body = named
        header += [f"; The {len(names)} assertions named assume_* are the assumptions (equiv.named_assumptions); the",
                   "; unnamed one is the question. <name>.assumptions.smt2 asks for an input they all allow (sat)."]
    header += [
        f"(set-logic {smt_logic(floats)})",
    ]
    return "\n".join(header) + "\n" + body


def _unrolled(smt2: str | None, k: int) -> str | None:
    """A certificate whose paths past the loop bound K turned out unreachable: its header says the query
    covers every input, and points at the query that shows it (<name>.feasible.smt2)."""
    if smt2 is None:
        return None
    lines = smt2.split("\n")
    out = []
    for ln in lines:
        if ln.startswith("; BOUNDED: "):
            out += [f"; UNROLLED: K={k}. Paths past that bound are left out, and no input reaches one:",
                    "; <name>.feasible.smt2 asks for such an input (unsat), so unsat here covers every input."]
        elif not ln.startswith("; Paths past that bound are left out"):
            out.append(ln)
    return "\n".join(out)


def _rebounded(smt2: str | None, kk: int, k: int, k_b: int) -> str | None:
    """A BOUNDED certificate whose claim is for the original at K' = kk, the query's paths unrolled to K = k (the
    original) and k_b (the recovered C): its header says so, and points at the query the claim also rests on
    (<name>.feasible.smt2)."""
    if smt2 is None:
        return None
    out = []
    for ln in smt2.split("\n"):
        if ln.startswith("; BOUNDED: "):
            out += [f"; BOUNDED: {bound_text(kk)}.",
                    f"; Paths past K={k} are left out (the recovered C's past K={k_b}).",
                    "; <name>.feasible.smt2 asks for an input on which the original stays within the bound",
                    f"; (K={kk}) and the recovered C goes past its own (unsat), so unsat here covers those inputs.",
                    f"; It asks for drdoom_cutB_K{k_b} and drdoom_within_K{kk}, defined by the assumptions "
                    f"assume_cutB_K{k_b} and assume_within_K{kk}."]
        elif not ln.startswith("; Paths past that bound are left out"):
            out.append(ln)
    return "\n".join(out)


def _any_placement(f: z3.BoolRef, placement) -> z3.BoolRef:
    """f, a definition of cut paths, with each placement variable of the C's own sections (A16) replaced by a
    variable nothing constrains. A recovered C path's conditions can mention one (a load that may land on the
    pushed return address, say), but only the assume_A16_* assertions of a certificate may say anything about
    them (recheck/recheck.py refuses any other). The claim only gets stronger: the queries that use a cut
    definition ask that no input reaches it, now for every value of the new variable, the placement's among
    them."""
    if placement is None:
        return f
    return z3.substitute(f, *[(v, z3.BitVec(f"drdoom_any_{i}", v.size()))
                              for i, v in enumerate(placement.vars)])


def _query_smt2(fs: list[z3.BoolRef], names: list[str]) -> str:
    """One query (assumptions first, named) as a script body without (set-info) lines."""
    q = z3.Solver()
    q.add(*fs)
    text = _name_assumptions(q.to_smt2(), names) or q.to_smt2()
    return "\n".join(ln for ln in text.splitlines() if not ln.startswith("(set-info"))


def assumptions_certificate(named: list[tuple[str, z3.BoolRef]], about: str) -> str:
    """The assumptions alone: must be sat. If no input satisfies them, every certificate resting on them is
    unsat for no reason (vacuous); drdoom checks this before it calls a proof PROVEN or BOUNDED."""
    body = _query_smt2([f for _, f in named], [n for n, _ in named])
    return "\n".join([
        f"; drdoom assumptions for the certificate of {about}",
        f"; drdoom certificate format {CERT_FORMAT}",
        f"; {len(named)} assumptions, named as in <name>.smt2. Must answer sat: some entry state satisfies them all.",
        f"(set-logic {smt_logic(uses_fp(body))})",
        body,
    ]) + "\n"


def feasible_certificate(blocks: list[tuple[str, list[z3.BoolRef]]], names: list[str], about: str,
                         hashes: list[str] = (), pruned: bool = False) -> str:
    """The feasibility queries a verdict depends on, one (push)/(pop) block each: (title, assumptions + what
    must be unreachable). Every answer must be unsat. hashes: the main certificate's sha256 lines, which tie
    this file to it (recheck/recheck.py compares them). pruned: the same blocks rewritten
    (<name>.feasible.pruned.smt2, see _pruned_feasibility)."""
    lines = [
        f"; drdoom {'pruned ' if pruned else ''}feasibility queries for the certificate of {about}",
        f"; drdoom certificate format {CERT_FORMAT}",
        *hashes,
        f"; {len(blocks)} queries. Each asks for an input the assumptions allow (named as in <name>.smt2) that",
        "; reaches what the verdict says no input reaches; every answer must be unsat.",
    ]
    if pruned:
        lines += ["; These are the blocks of <name>.feasible.smt2 with their definitions written out and the stack tests",
                  "; dropped (drdoom/prune.py): another way to prove them, tied to them by <name>.feasible.link.smt2."]
    queries = [_query_smt2(fs, names) for _, fs in blocks]
    lines.append(f"(set-logic {smt_logic(any(uses_fp(q) for q in queries))})")
    for (title, _), q in zip(blocks, queries):
        lines += [f"; query: {title}", "(push 1)", q, "(pop 1)"]
    return "\n".join(lines) + "\n"


FEASIBLE_PRUNE_PREFIX = "feasible "      # of the lemma names of the feasibility query's rewrite


def _pruned_feasibility(named: list[tuple[str, z3.BoolRef]], title: str, syms: list, inputs: Inputs, about: str,
                        hashes: list[str], expired) -> tuple[str, str, list] | None:
    """The feasibility query (named assumptions + the symbols syms, each defined by one of them) with its
    definitions written out and the stack tests dropped (prune.Pruner): (<name>.feasible.pruned.smt2,
    <name>.feasible.link.smt2, the lemmas of its steps for <name>.lemmas.smt2), or None when the rewrite
    changes nothing. The loop bound's definitions (assume_cut_K..., assume_cutB_K..., assume_within_K...) are
    left out of the rewritten query, which mentions none of their symbols; the link derives its question from
    the unrewritten block."""
    bodies = [next(f.arg(1) for _, f in named if z3.is_eq(f) and f.arg(0).eq(sym)) for sym in syms]
    assume = [f for _, f in named]
    pruner = prune.Pruner(assume, inputs.sp0, skip=inputs.a6b_off, expired=expired, prefix=FEASIBLE_PRUNE_PREFIX)
    pruned = pruner.run(z3.And(*bodies) if len(bodies) > 1 else bodies[0])
    if pruned is None:
        return None
    kept = [(n, f) for n, f in named if not re.fullmatch(r"assume_(?:cut|cutB|within)_K\d+", n)]
    asked = [*[f for _, f in kept], pruned]
    blocks = feasible_certificate([(title, asked)], [n for n, _ in kept], about, hashes, pruned=True)
    return blocks, _feasible_link(title, [*assume, *syms], asked, about, pruner), pruner.lemmas


def _feasible_link(title: str, query: list, pruned: list, about: str, pruner: prune.Pruner) -> str:
    """<name>.feasible.link.smt2: for each block (one), the lemma instances from which every assertion of the
    rewritten feasibility query follows from those of the unrewritten one, as link_certificate does for the
    main query."""
    flat = z3.get_param("pp.flat_assoc")
    z3.set_param("pp.flat_assoc", False)    # print terms as they are, as to_smt2 does: the check is syntactic
    try:
        d = z3.Solver()
        d.add(*query, *pruned)
        defs, instances = pruner.link_terms()
        by_name = {lem.name: lem for lem in pruner.lemmas}
        lines = [
            f"; drdoom feasibility link for the certificate of {about}",
            f"; {len(instances)} instances of the lemmas in <name>.lemmas.smt2: with them every assertion of a block",
            "; of <name>.feasible.pruned.smt2 follows from those of the same block of <name>.feasible.smt2. Not a",
            "; query (recheck/recheck.py checks it as it does <name>.link.smt2).",
            f"; link of query: {title}",
            "(set-logic ALL)",
            *_declarations(d),
            *defs,
        ]
        for name, binds in instances:
            lines += _instance_lines(by_name[name], binds)
        return "\n".join(lines) + "\n"
    finally:
        z3.set_param("pp.flat_assoc", flat)


def _declarations(s: z3.Solver) -> list[str]:
    return [ln for ln in s.to_smt2().splitlines() if ln.startswith(("(declare-fun", "(declare-const",
                                                                    "(declare-sort", "(define-sort"))]


def _instance_lines(lem, binds: list, term=lambda x: x) -> list[str]:
    """One lemma instance of a link file: the lemma's body under its variables bound to term(x)."""
    used = _constants([*lem.hyps, lem.concl])
    bind = " ".join(f"({v.sexpr()} {term(x).sexpr()})" for v, x in binds if v.get_id() in used)
    body = z3.Not(z3.And(*lem.hyps, z3.Not(lem.concl))) if lem.hyps else lem.concl
    return [f"; instance: {lem.name}", f"(assert (let ({bind}) {body.sexpr()}))" if binds
            else f"(assert {body.sexpr()})"]


def _decode_array(expr) -> tuple[int, dict[int, int]]:
    entries: dict[int, int] = {}
    while z3.is_store(expr):
        arr, idx, val = expr.children()
        entries.setdefault(idx.as_long(), val.as_long())
        expr = arr
    if z3.is_const_array(expr):
        return expr.children()[0].as_long(), entries
    return 0, entries


def _mem_reads(fs: list[z3.ExprRef], mem0: z3.ArrayRef) -> list[z3.ExprRef]:
    """Every address the formulas read from the array mem0 (initial memory, or another array)."""
    seen: set[int] = set()
    out: list[z3.ExprRef] = []
    todo = list(fs)
    while todo:
        e = todo.pop()
        if e.get_id() in seen or not z3.is_app(e):
            continue
        seen.add(e.get_id())
        if z3.is_select(e) and e.arg(0).eq(mem0):
            out.append(e.arg(1))
        todo.extend(e.children())
    return out


def _extract(m: z3.ModelRef, inputs: Inputs, differs: list[str], query: list[z3.BoolRef],
             events=()) -> Counterexample:
    regs = {name: m.eval(bv, model_completion=True).as_long() for name, bv in inputs.named.items()}
    default, mem = 0, {}
    interp = m.eval(inputs.mem0_raw, model_completion=True)
    try:
        default, mem = _decode_array(interp)
    except Exception:
        pass
    # List every byte the query reads explicitly, so the counterexample doesn't depend on a default value
    # (which a concrete replay can't apply to bytes that are already mapped, such as the image's headers).
    for addr in _mem_reads(query, inputs.mem0_raw):
        a = m.eval(addr, model_completion=True).as_long()
        mem.setdefault(a, m.eval(z3.Select(inputs.mem0_raw, a), model_completion=True).as_long())
    # The symbols of call k are keyed by its kind too (a call of the function to itself or not: Inputs): the
    # model's pair of paths (events) says which kind call k is; past its calls either does (ordinary first).
    def by_call(cache: dict) -> dict:
        out = {}
        for key, v in sorted(cache.items(), key=lambda kv: not kv[0][0]):     # self-calls first, then ordinary
            myself, k, rest = key[0], key[1], key[2:]
            if k < len(events) and events[k].myself != myself:
                continue
            out[(k, *rest) if rest else k] = v
        return out

    calls = {k: m.eval(v, model_completion=True).as_long() for k, v in by_call(inputs._call_results).items()}
    calls_hi = {k: m.eval(v, model_completion=True).as_long() for k, v in by_call(inputs._call_results_hi).items()}
    # What callees left in the frame (on the model's pair of paths, as the first version saw it): only the
    # bytes they changed. Writing the others back is pointless, and wrong where replay stands in for a value
    # the model chose, such as a saved return address the CPU can't jump to.
    frame_out: dict[int, dict[int, int]] = {}
    saved: frozenset = frozenset()
    for k, ev in enumerate(events):
        if not ev.frame or ev.noreturn:
            continue
        lo, before, now = ev.frame
        saved = saved | now                # slots that held saved registers at an earlier call too
        for x, old in zip(range(lo, 0), before):
            if x in saved or (ev.ft and x < ev.ft[0] and x not in ev.ft[1]):   # A19: the callee wrote nothing
                continue
            v = m.eval(z3.Select(inputs.frame_out(k, ev.myself), z3.BitVecVal(x, 64)), model_completion=True).as_long()
            if m.eval(old, model_completion=True).as_long() != v:
                frame_out.setdefault(k, {})[x] = v
    # Callees' memory and stack-argument slots: the bytes the query reads, as for the initial memory.
    def reads(arrays: dict[int, z3.ArrayRef]) -> dict[int, dict[int, int]]:
        out: dict[int, dict[int, int]] = {}
        for k, arr in sorted(arrays.items()):
            for addr in _mem_reads(query, arr):
                a = m.eval(addr, model_completion=True).as_long()
                out.setdefault(k, {}).setdefault(a, m.eval(z3.Select(arr, a), model_completion=True).as_long())
        return out
    junk: dict[str, dict[str, dict[int, int]]] = {"": {"original": {}, "recompiled": {}},
                                                   "_hi": {"original": {}, "recompiled": {}}}
    for d in m.decls():
        hit = _JUNK.fullmatch(d.name())
        if hit and d.arity() == 0:
            who = "original" if hit.group(1) == "A" else "recompiled"
            junk[hit.group(3) or ""][who][int(hit.group(2))] = m[d].as_long()
    declared = {d.name() for d in m.decls()}
    vregs = {name: m.eval(bv, model_completion=True).as_long() for name, bv in inputs.vectors.items()
             if bv.decl().name() in declared}
    fres: dict[int, dict[int, int]] = {}
    for (k, i), v in sorted(by_call(inputs._call_fresults).items()):
        fres.setdefault(k, {})[i] = m.eval(v, model_completion=True).as_long()
    return Counterexample(regs, default, mem, calls, differs, calls_hi, frame_out,
                          call_mem=reads(by_call(inputs._call_mems)), args_out=reads(by_call(inputs._args_outs)),
                          ret_junk=junk[""], ret_hi_junk=junk["_hi"], vregs=vregs, call_fresults=fres)


# Executor's names for the junk above a narrow callee result ({tag}_call{k}_ret_junk, ..._ret_hi_junk).
_JUNK = re.compile(r"(A|B)_call(\d+)_ret(_hi)?_junk")


# --------------------------------------------------------------------------- linear normalisation

class _Lin:
    """A bit-vector value as a linear form: const + sum(coef[k] * leaf_k), all modulo 2**w.

    Leaves are opaque terms (loads, inputs, products of two unknowns, ...) zero-extended to width w.
    """
    __slots__ = ("w", "coef", "const")

    def __init__(self, w: int, coef: dict[int, int], const: int):
        m = (1 << w) - 1
        self.w = w
        self.coef = {k: c & m for k, c in coef.items() if c & m}
        self.const = const & m


class _Normaliser:
    """Rewrites a formula into an equivalent one where bit-vector arithmetic is in a canonical linear form.

    Every rewrite is an identity on bit-vectors (value-preserving for all inputs), so the result has exactly
    the same models as the input. The point is that two adder trees computing the same sum (in a different
    order, with x*3 written as x + (x << 1), with OR standing in for ADD on disjoint bits, ...) come out as
    the same term, which bit-blasting solvers can't see on their own.

    The identities used (n = width):
      * add/sub/neg/not/mul-by-constant/shl-by-constant: ring operations modulo 2**n.
      * extract(h, 0, x): reduce x's form modulo 2**(h+1) (a leaf wider than that becomes extract(h, 0, leaf)).
      * concat(hi, lo) = hi * 2**|lo| + lo when lo's form is exact (see below); otherwise lo becomes a leaf.
      * zero_extend(x) = x when x's form is exact.
      * x | y = x ^ y = x + y when both are exact and the bits they can set are disjoint.
      * x & c = x when c covers every bit x can set; x & y = 0 when their possible bits are disjoint.
      * extract(h, l, x) / lshr(x, l): divide by 2**l when x is exact and divisible by 2**l; 0 when x < 2**l.
    A form is *exact* when its integer value (coefficients taken in (-2**(n-1), 2**(n-1)], leaves at their
    possible unsigned values) always lies in [0, 2**n), i.e. it never wraps: then it equals the natural number.
    """

    def __init__(self):
        self.leaves: dict[int, tuple[z3.BitVecRef, int]] = {}      # id -> (term, mask of bits it can set)
        self.memo: dict[int, tuple[z3.ExprRef, object]] = {}

    # ---- leaves and forms
    def leaf(self, t: z3.BitVecRef, mask: int | None = None) -> _Lin:
        full = (1 << t.size()) - 1
        k = t.get_id()
        old = self.leaves.get(k)
        mask = full if mask is None else mask & full
        if old is not None:
            mask &= old[1]
        self.leaves[k] = (t, mask)
        return _Lin(t.size(), {k: 1}, 0)

    @staticmethod
    def _signed(c: int, w: int) -> int:
        return c - (1 << w) if c > (1 << (w - 1)) else c

    def bounds(self, f: _Lin) -> tuple[int, int]:
        lo = hi = f.const
        for k, c in f.coef.items():
            c = self._signed(c, f.w)
            top = c * self.leaves[k][1]
            if top < 0:
                lo += top
            else:
                hi += top
        return lo, hi

    def exact(self, f: _Lin) -> bool:
        lo, hi = self.bounds(f)
        return lo >= 0 and hi < (1 << f.w)

    def mask(self, f: _Lin) -> int:
        """Bits the value can have set."""
        full = (1 << f.w) - 1
        if not f.coef:
            return f.const
        if len(f.coef) == 1 and f.const == 0:
            (k, c), = f.coef.items()
            if c == 1:
                return self.leaves[k][1]
        if not self.exact(f):
            return full
        _, hi = self.bounds(f)
        tz = f.w
        for k, c in f.coef.items():
            lm = self.leaves[k][1]
            ltz = (lm & -lm).bit_length() - 1 if lm else f.w
            cc = abs(self._signed(c, f.w))
            tz = min(tz, (cc & -cc).bit_length() - 1 + ltz)
        if f.const:
            tz = min(tz, (f.const & -f.const).bit_length() - 1)
        return ((1 << hi.bit_length()) - 1) & ~((1 << tz) - 1) & full

    def as_exact(self, f: _Lin) -> _Lin:
        if self.exact(f):
            return f
        return self.leaf(self.build(f), self.mask(f))

    def widen(self, f: _Lin, w: int) -> _Lin:
        f = self.as_exact(f)
        return _Lin(w, {k: self._signed(c, f.w) for k, c in f.coef.items()}, f.const)

    def narrow(self, f: _Lin, w: int) -> _Lin:
        coef: dict[int, int] = {}
        for k, c in f.coef.items():
            t, m = self.leaves[k]
            if t.size() > w:
                k = self.leaf(z3.Extract(w - 1, 0, t), m).coef.popitem()[0]
            coef[k] = coef.get(k, 0) + c
        return _Lin(w, coef, f.const)

    def shift_down(self, f: _Lin, l: int) -> _Lin | None:
        """f >> l (logical), when that is linear; None otherwise."""
        if not self.exact(f):
            return None
        if self.bounds(f)[1] < (1 << l):
            return _Lin(f.w, {}, 0)
        sc = {k: self._signed(c, f.w) for k, c in f.coef.items()}
        if all(c % (1 << l) == 0 for c in sc.values()) and f.const % (1 << l) == 0:
            return _Lin(f.w, {k: c >> l for k, c in sc.items()}, f.const >> l)
        return None

    @staticmethod
    def add(w: int, *fs: _Lin, scale: list[int] | None = None) -> _Lin:
        coef: dict[int, int] = {}
        const = 0
        for i, f in enumerate(fs):
            s = 1 if scale is None else scale[i]
            for k, c in f.coef.items():
                coef[k] = coef.get(k, 0) + s * c
            const += s * f.const
        return _Lin(w, coef, const)

    def build(self, f: _Lin) -> z3.BitVecRef:
        terms = []
        for k in sorted(f.coef):
            t = self.leaves[k][0]
            if t.size() < f.w:
                t = z3.ZeroExt(f.w - t.size(), t)
            c = f.coef[k]
            if c == 1:
                terms.append(t)
            elif c == (1 << f.w) - 1:
                terms.append(-t)
            else:
                terms.append(z3.BitVecVal(c, f.w) * t)
        if f.const or not terms:
            terms.append(z3.BitVecVal(f.const, f.w))
        out = terms[0]
        for t in terms[1:]:
            out = out + t
        return out

    # ---- traversal
    def expr(self, e: z3.ExprRef) -> z3.ExprRef:
        if z3.is_bv(e):
            return self.build(self.lin(e))
        k = e.get_id()
        hit = self.memo.get(k)
        if hit is not None:
            return hit[1]
        out = self._expr(e)
        self.memo[k] = (e, out)
        return out

    def _expr(self, e: z3.ExprRef) -> z3.ExprRef:
        if not z3.is_app(e) or e.num_args() == 0:
            return e
        kind = e.decl().kind()
        if kind in (z3.Z3_OP_EQ, z3.Z3_OP_DISTINCT) and e.num_args() == 2 and z3.is_bv(e.arg(0)):
            fa, fb = self.lin(e.arg(0)), self.lin(e.arg(1))
            d = self.add(fa.w, fa, fb, scale=[1, -1])
            if not d.coef:
                return z3.BoolVal((d.const == 0) == (kind == z3.Z3_OP_EQ))
            return e.decl()(self.build(fa), self.build(fb))
        args = [self.expr(a) for a in e.children()]
        if kind in (z3.Z3_OP_EQ, z3.Z3_OP_DISTINCT) and len(args) == 2 and args[0].eq(args[1]):
            return z3.BoolVal(kind == z3.Z3_OP_EQ)
        return e.decl()(*args)

    def lin(self, e: z3.BitVecRef) -> _Lin:
        k = e.get_id()
        hit = self.memo.get(k)
        if hit is not None:
            return hit[1]
        out = self._lin(e)
        self.memo[k] = (e, out)
        return out

    def _lin(self, e: z3.BitVecRef) -> _Lin:
        w = e.size()
        if z3.is_bv_value(e):
            return _Lin(w, {}, e.as_long())
        if not z3.is_app(e) or e.num_args() == 0:
            return self.leaf(e)
        kind = e.decl().kind()
        ch = e.children()
        if kind == z3.Z3_OP_BADD:
            return self.add(w, *[self.lin(a) for a in ch])
        if kind == z3.Z3_OP_BSUB:
            return self.add(w, self.lin(ch[0]), self.lin(ch[1]), scale=[1, -1])
        if kind == z3.Z3_OP_BNEG:
            return self.add(w, self.lin(ch[0]), scale=[-1])
        if kind == z3.Z3_OP_BNOT:                        # ~x = -x - 1
            f = self.lin(ch[0])
            return self.add(w, f, _Lin(w, {}, 1), scale=[-1, -1])
        if kind == z3.Z3_OP_BMUL:
            fs = [self.lin(a) for a in ch]
            var = [f for f in fs if f.coef]
            c = 1
            for f in fs:
                if not f.coef:
                    c *= f.const
            if not var:
                return _Lin(w, {}, c)
            if len(var) == 1:
                return self.add(w, var[0], scale=[c])
            return self.leaf(e.decl()(*[self.build(f) for f in fs]))
        if kind == z3.Z3_OP_BSHL:
            fa, fb = self.lin(ch[0]), self.lin(ch[1])
            if not fb.coef:
                return _Lin(w, {}, 0) if fb.const >= w else self.add(w, fa, scale=[1 << fb.const])
            return self.leaf(e.decl()(self.build(fa), self.build(fb)))
        if kind == z3.Z3_OP_BLSHR:
            fa, fb = self.lin(ch[0]), self.lin(ch[1])
            if not fb.coef:
                if fb.const >= w:
                    return _Lin(w, {}, 0)
                r = self.shift_down(fa, fb.const)
                if r is not None:
                    return r
            m = self.mask(fa)
            m = m >> fb.const if not fb.coef else (1 << m.bit_length()) - 1
            return self.leaf(e.decl()(self.build(fa), self.build(fb)), m)
        if kind == z3.Z3_OP_ZERO_EXT:
            return self.widen(self.lin(ch[0]), w)
        if kind == z3.Z3_OP_CONCAT:
            acc = self.lin(ch[-1])
            for a in reversed(ch[:-1]):
                lo = self.widen(acc, acc.w + a.size())
                hi = self.lin(a)
                acc = self.add(lo.w, lo, _Lin(lo.w, hi.coef, hi.const), scale=[1, 1 << acc.w])
            return acc
        if kind == z3.Z3_OP_EXTRACT:
            h, l = e.params()
            f = self.lin(ch[0])
            if l > 0:
                r = self.shift_down(f, l)
                if r is None:
                    return self.leaf(z3.Extract(h, l, self.build(f)), self.mask(f) >> l)
                f = r
            return self.narrow(f, h - l + 1)
        if kind in (z3.Z3_OP_BOR, z3.Z3_OP_BXOR, z3.Z3_OP_BAND):
            fs = [self.lin(a) for a in ch]
            masks = [self.mask(f) for f in fs]
            if kind == z3.Z3_OP_BAND:
                const = [f for f in fs if not f.coef]
                var = [i for i, f in enumerate(fs) if f.coef]
                cm = (1 << w) - 1
                for f in const:
                    cm &= f.const
                if not var:
                    return _Lin(w, {}, cm)
                if len(var) == 1 and masks[var[0]] & ~cm == 0:
                    return fs[var[0]]
                both = (1 << w) - 1
                for m in masks:
                    both &= m
                if both == 0:
                    return _Lin(w, {}, 0)
                return self.leaf(e.decl()(*[self.build(f) for f in fs]), both)
            seen, disjoint, union = 0, True, 0
            for m in masks:
                disjoint = disjoint and not (seen & m)
                seen |= m
            if disjoint and all(self.exact(f) for f in fs):
                return self.add(w, *fs)
            return self.leaf(e.decl()(*[self.build(f) for f in fs]), seen)
        args = [self.expr(a) for a in ch]
        mask = None
        if kind == z3.Z3_OP_ITE:
            mask = self.mask(self.lin(ch[1])) | self.mask(self.lin(ch[2]))
        return self.leaf(e.decl()(*args), mask)


def _normalise(fs: list[z3.BoolRef]) -> tuple[_Normaliser | None, list[z3.BoolRef] | None]:
    n = _Normaliser()
    limit = sys.getrecursionlimit()
    sys.setrecursionlimit(max(limit, 50000))
    try:
        return n, [n.expr(f) for f in fs]
    except (RecursionError, z3.Z3Exception):
        return None, None
    finally:
        sys.setrecursionlimit(limit)


def normalise(fs: list[z3.BoolRef]) -> list[z3.BoolRef] | None:
    """Value-preserving rewrite of a set of formulas (see _Normaliser); None if the terms are too deep."""
    return _normalise(fs)[1]


# --------------------------------------------------------------------------- independent lemma certificates

@dataclass
class Lemma:
    """hyps -> concl, for all values of the fresh leaf variables. Valid iff (hyps and not concl) is unsat."""
    name: str
    hyps: list[z3.BoolRef]
    concl: z3.BoolRef


def _maximal_leaves(n: _Normaliser, root: z3.ExprRef, inside: bool = True) -> list[z3.BitVecRef]:
    """Leaf terms occurring in root (strictly inside it if `inside`), not counting leaves nested in leaves."""
    out, seen = [], set()
    todo = (list(root.children()) if z3.is_app(root) else []) if inside else [root]
    if inside:
        seen.add(root.get_id())
    while todo:
        e = todo.pop()
        k = e.get_id()
        if k in seen:
            continue
        seen.add(k)
        if k in n.leaves:
            out.append(n.leaves[k][0])
        elif z3.is_app(e):
            todo.extend(e.children())
    return out


def _abstract(n: _Normaliser, leaves: list[z3.BitVecRef],
              exprs: list[z3.ExprRef]) -> tuple[list[z3.ExprRef], list[z3.BoolRef]]:
    """Replace the given leaf terms by fresh variables (in every expr); hypotheses: their bit masks."""
    out, hyps, _ = _abstract_binds(n, leaves, exprs)
    return out, hyps


def _abstract_binds(n: _Normaliser, leaves: list[z3.BitVecRef], exprs: list[z3.ExprRef]
                    ) -> tuple[list[z3.ExprRef], list[z3.BoolRef], list[tuple[z3.ExprRef, z3.ExprRef]]]:
    """_abstract, also returning [(leaf term, the variable that replaced it)]: the instance of the lemma that
    gives back the statement about the query's own terms (link_certificate)."""
    pairs, hyps, seen = [], [], set()
    for t in leaves:
        if t.get_id() in seen:
            continue
        seen.add(t.get_id())
        v = z3.BitVec(f"leaf_{len(pairs)}", t.size())
        pairs.append((t, v))
        m = n.leaves[t.get_id()][1]
        if m != (1 << t.size()) - 1:
            hyps.append(v & z3.BitVecVal(~m & ((1 << t.size()) - 1), t.size()) == 0)
    if not pairs:
        return exprs, hyps, pairs
    return [z3.substitute(x, *pairs) for x in exprs], hyps, pairs


def _pow2(k: int, w: int) -> z3.BitVecRef:
    return z3.BitVecVal(1 << k, w)


def _shifted_sum(terms: list[z3.BitVecRef], offs: list[int]) -> z3.BitVecRef:
    """sum of terms[i] * 2**offs[i]"""
    out = None
    for t, o in zip(terms, offs):
        t = t * _pow2(o, t.size()) if o else t
        out = t if out is None else out + t
    return out


def _lift(n: _Normaliser, f: _Lin, w: int, signed: bool, val: _Lin) -> z3.BitVecRef:
    """f's terms written at width w >= f.w, with coefficients taken unsigned, or signed as the normaliser's
    widen does (where widen made N(f) itself a leaf, the one val uses, that leaf zero-extended). Either way
    the result is congruent to N(f) modulo 2**f.w; signed and f exact, it is N(f)'s value."""
    if not signed:
        return n.build(_Lin(w, f.coef, f.const))
    whole = n.build(f)
    if whole.get_id() in val.coef:
        return z3.ZeroExt(w - f.w, whole) if w > f.w else whole
    return n.build(_Lin(w, {k: n._signed(c, f.w) for k, c in f.coef.items()}, f.const))


_Split = tuple[list[z3.BoolRef], z3.BoolRef, list[tuple[str, z3.BoolRef]], list[tuple[z3.ExprRef, z3.ExprRef]]]


def _node_steps(n: _Normaliser, e: z3.BitVecRef, val: _Lin) -> _Split | None:
    """A width-changing rewrite e = op(c1..ck) -> N(e) as three kinds of smaller lemmas, or None (no split).

    Returns (rule hypotheses, rule conclusion, [(name, step)], [(rule variable, the term it stands for here)]):
      * rule: P(x, y) -> op(x1..xk) == R(y1..), for fresh variables x_i (the children's values) and y_i;
        no leaves at all, so it is a statement about the operator alone.
      * links: P(N(c1).., L1..) for chosen terms L_i (the children's forms re-written at another width),
        over the abstracted leaves.
      * recombine: R(L1..) == N(e), over the abstracted leaves; a linear identity at a single width.
    Instantiating the rule at x_i = N(c_i), y_i = L_i, the links discharge P and the recombination closes
    op(N(c1)..N(ck)) == R(L..) == N(e): the node lemma follows. The split keeps each solver call small:
    stating the node lemma whole asks the solver to relate long sums at two different widths, which is the
    re-associated adder-tree problem the normaliser exists to avoid.
    """
    kind = e.decl().kind()
    ch = e.children()
    W = e.size()
    fs = []
    for c in ch:
        hit = n.memo.get(c.get_id())
        if hit is None or not z3.is_bv(c):
            return None
        fs.append(hit[1])
    nfe = n.build(val)
    steps: list[tuple[str, z3.BoolRef]] = []

    def link(name: str, concl: z3.BoolRef):
        steps.append((name, concl))

    if kind == z3.Z3_OP_CONCAT:
        # concat(x1..xk) = sum of y_i * 2**off_i (off_i: total width right of x_i), when x_i is y_i's low
        # bits and, below the top, y_i < 2**|x_i| (the top part's higher bits are shifted out anyway).
        offs = [sum(c.size() for c in ch[i + 1:]) for i in range(len(ch))]
        xs = [z3.BitVec(f"x{i}", c.size()) for i, c in enumerate(ch)]
        ys = [z3.BitVec(f"y{i}", W) for i in range(len(ch))]
        hyps = [x == z3.Extract(x.size() - 1, 0, y) for x, y in zip(xs, ys)]
        hyps += [z3.ULT(y, _pow2(x.size(), W)) for x, y in zip(xs[1:], ys[1:])]
        rule = e.decl()(*xs) == _shifted_sum(ys, offs)
        ls = [_lift(n, f, W, i > 0, val) for i, f in enumerate(fs)]
        if any(not n.exact(f) and not L.eq(z3.ZeroExt(W - f.w, n.build(f))) for f, L in zip(fs[1:], ls[1:])):
            return None             # the normaliser widened a run of children together (n-ary concat)
        for i, (f, L) in enumerate(zip(fs, ls)):
            link(f"link {i}", n.build(f) == z3.Extract(f.w - 1, 0, L))
            if i > 0:
                link(f"bound {i}", z3.ULT(L, _pow2(f.w, W)))
        link("recombine", _shifted_sum(ls, offs) == nfe)
        return hyps, rule, steps, [*zip(xs, [n.build(f) for f in fs]), *zip(ys, ls)]
    if kind == z3.Z3_OP_ZERO_EXT:
        f, = fs
        x, y = z3.BitVec("x0", f.w), z3.BitVec("y0", W)
        hyps, rule = [x == z3.Extract(f.w - 1, 0, y), z3.ULT(y, _pow2(f.w, W))], z3.ZeroExt(W - f.w, x) == y
        L = _lift(n, f, W, True, val)
        link("link 0", n.build(f) == z3.Extract(f.w - 1, 0, L))
        link("bound 0", z3.ULT(L, _pow2(f.w, W)))
        link("recombine", L == nfe)
        return hyps, rule, steps, [(x, n.build(f)), (y, L)]
    if kind in (z3.Z3_OP_EXTRACT, z3.Z3_OP_BLSHR):
        f = fs[0]
        if kind == z3.Z3_OP_EXTRACT:
            h, l = e.params()
        else:
            if fs[1].coef or fs[1].const >= f.w:
                return None
            h, l = f.w - 1, fs[1].const
        if l == 0:
            return None
        op = (lambda v: z3.Extract(h, l, v)) if kind == z3.Z3_OP_EXTRACT else (lambda v: z3.LShR(v, l))
        x = z3.BitVec("x0", f.w)
        if not val.coef and val.const == 0 and n.bounds(f)[1] < (1 << l):
            # x < 2**l, so the bits from l up are 0
            link("bound 0", z3.ULT(n.build(f), _pow2(l, f.w)))
            return [z3.ULT(x, _pow2(l, f.w))], op(x) == 0, steps, [(x, n.build(f))]
        sc = {k: n._signed(c, f.w) for k, c in f.coef.items()}
        if any(c % (1 << l) for c in sc.values()) or f.const % (1 << l):
            return None
        r = _Lin(f.w, {k: c >> l for k, c in sc.items()}, f.const >> l)     # f = r * 2**l
        y = z3.BitVec("y0", f.w)
        hyps = [x == y * _pow2(l, f.w)]
        if kind == z3.Z3_OP_EXTRACT:
            rhs = z3.Extract(h - l, 0, y)
        else:
            hyps.append(z3.ULT(y, _pow2(f.w - l, f.w)))
            rhs = y
        link("link 0", n.build(f) == n.build(r) * _pow2(l, f.w))
        if kind == z3.Z3_OP_BLSHR:
            link("bound 0", z3.ULT(n.build(r), _pow2(f.w - l, f.w)))
        rb = z3.Extract(h - l, 0, n.build(r)) if kind == z3.Z3_OP_EXTRACT else n.build(r)
        link("recombine", rb == nfe)
        return hyps, op(x) == rhs, steps, [(x, n.build(f)), (y, n.build(r))]
    return None


def lemmas(n: _Normaliser) -> list[Lemma]:
    """The normaliser's work as small stand-alone lemmas.

    * Mask lemmas: for each leaf t with mask m narrower than its width, t & ~m == 0, with the leaves
      inside t abstracted to variables that satisfy their own masks. (Well-founded: a leaf only depends on
      the masks of strictly smaller leaves.)
    * Node lemmas: for each rewritten node e = op(c1..ck), op(N(c1)..N(ck)) == N(e), where N is the normal
      form, with the leaves of the children's linear forms abstracted the same way (new leaves made at e
      stay written out in terms of those).
      A width-changing rewrite (concat, zero_extend, extract and lshr by a constant) is not stated whole but
      split (see _node_steps): a rule lemma P(x, y) -> op(x1..xk) == R(y) over fresh variables only, and
      step lemmas over the same abstracted leaves as the node lemma would have: links P(N(c1)..N(ck), L)
      and a recombination R(L) == N(e). Instantiating the rule at x_i = N(c_i), y = L gives the node lemma
      for every value of the abstracted leaves. A rule lemma is written once; each node that uses it names
      it ("node k (concat, rule j) link 0", ...).
    By induction over the term DAG, every node equals its normal form, so the normalised query has a model
    iff the original one does. Abstracting leaves only makes a lemma stronger, so a lemma that checks
    unsat is sound whatever drdoom got wrong.
    """
    return _lemma_set(n)[0]


Instance = tuple[str, list[tuple[z3.ExprRef, z3.ExprRef]]]     # (lemma name, [(its variable, a query term)])


def _lemma_set(n: _Normaliser) -> tuple[list[Lemma], list[Instance]]:
    """lemmas(n), and the instances that turn them back into statements about the query's own terms: each
    mask and node lemma once, with its variables bound to the leaves they abstract, and each rule lemma
    once per node that uses it, with its variables bound to that node's terms (link_certificate)."""
    out: list[Lemma] = []
    inst: list[Instance] = []
    for k, (t, m) in sorted(n.leaves.items()):
        w = t.size()
        if m == (1 << w) - 1:
            continue
        (tt,), hyps, binds = _abstract_binds(n, _maximal_leaves(n, t), [t])
        out.append(Lemma(f"mask of leaf {k}", hyps, tt & z3.BitVecVal(~m & ((1 << w) - 1), w) == 0))
        inst.append((out[-1].name, [(v, x) for x, v in binds]))

    rules: dict[str, int] = {}
    rule_names: dict[int, str] = {}

    def nf(c: z3.ExprRef) -> z3.ExprRef:
        hit = n.memo.get(c.get_id())
        if hit is None:
            return c
        return n.build(hit[1]) if z3.is_bv(c) else hit[1]

    def leaves_of(c: z3.ExprRef) -> list[z3.BitVecRef]:
        """The leaves the normaliser treated as opaque in child c (the leaves of its linear form)."""
        hit = n.memo.get(c.get_id())
        if hit is not None and z3.is_bv(c):
            return [n.leaves[k][0] for k in hit[1].coef]
        return _maximal_leaves(n, nf(c), inside=False)

    for k, (e, val) in sorted(n.memo.items()):
        if not z3.is_app(e) or e.num_args() == 0:
            continue
        rhs = n.build(val) if z3.is_bv(e) else val
        lhs = e.decl()(*[nf(c) for c in e.children()])
        if lhs.eq(rhs):
            continue
        leaves = [t for c in e.children() for t in leaves_of(c)]
        name = f"node {k} ({e.decl().name()})"
        split = _node_steps(n, e, val) if z3.is_bv(e) else None
        if split is None:
            (lhs, rhs), hyps, binds = _abstract_binds(n, leaves, [lhs, rhs])
            if not lhs.eq(rhs):
                out.append(Lemma(name, hyps, lhs == rhs))
                inst.append((name, [(v, x) for x, v in binds]))
            continue
        rule_hyps, rule, steps, rule_binds = split
        r = z3.Solver()                         # a rule lemma is written once, for every node of its shape
        r.add(*rule_hyps, z3.Not(rule))
        text = r.to_smt2()
        j = rules.get(text)
        if j is None:
            j = rules[text] = len(rules)
            rule_names[j] = f"rule {j} ({e.decl().name()})"
            out.append(Lemma(rule_names[j], rule_hyps, rule))
        inst.append((rule_names[j], rule_binds))
        for step, concl in steps:
            (concl,), hyps, binds = _abstract_binds(n, leaves, [concl])
            if not (z3.is_eq(concl) and concl.arg(0).eq(concl.arg(1))):
                out.append(Lemma(f"node {k} ({e.decl().name()}, rule {j}) {step}", hyps, concl))
                inst.append((out[-1].name, [(v, x) for x, v in binds]))
    return out, inst


def lemma_certificate(n: _Normaliser, about: str, ls: list[Lemma] | None = None) -> str:
    """One SMT-LIB script, a (push)/(pop) block per lemma; every (check-sat) must answer unsat. ls: lemmas(n),
    if already made."""
    ls = lemmas(n) if ls is None else ls
    lines = [
        f"; drdoom normalisation lemmas for the certificate of {about}",
        f"; {len(ls)} lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,",
        "; see lemmas()); every answer must be unsat.",
        "; With these, the normalised query (<name>.smt2) is unsat only if the original query",
        "; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.",
        "(set-logic ALL)",
    ]
    for lem in ls:
        s = z3.Solver()
        s.add(*lem.hyps, z3.Not(lem.concl))
        body = "\n".join(ln for ln in s.to_smt2().splitlines() if not ln.startswith("(set-info"))
        lines += [f"; lemma: {lem.name}", "(push 1)", body, "(pop 1)"]
    return "\n".join(lines) + "\n"


def check_lemmas(text: str, timeout_ms: int | None = None, rlimit: int = LEMMA_RLIMIT) -> tuple[int, list[str]]:
    """Re-check a lemma certificate block by block; returns (lemmas checked, the ones not unsat, each named
    with its answer: "... (sat)" is a refuted lemma, "... (unknown)" one the solver could not decide within
    its work budget of rlimit units; timeout_ms is only a wall-clock backstop). The file's shape is checked
    as recheck/recheck.py does: the lemma count in its header, the blocks and the (check-sat) commands agree, and
    no command sits outside a block (a block the pattern misses would otherwise go unchecked)."""
    pat = r"^; lemma: (.*?)\n\(push 1\)\n(.*?)\n\(pop 1\)$"
    matches = list(re.finditer(pat, text, re.S | re.M))
    blocks = [(m.group(1), m.group(2)) for m in matches]
    bad = []
    m = re.search(r"^; (\d+) lemmas\b", text, re.M)
    if m is None:
        bad.append("the header gives no lemma count")
    elif int(m.group(1)) != len(blocks):
        bad.append(f"the header says {m.group(1)} lemmas, the file has {len(blocks)} blocks")
    n_check = len(re.findall(r"^\(check-sat\)", text, re.M))
    if n_check != len(blocks):
        bad.append(f"{n_check} (check-sat) commands but {len(blocks)} blocks")
    rest, pos = [], 0
    for x in matches:
        rest.append(text[pos:x.start()])
        pos = x.end()
    rest.append(text[pos:])
    stray = [ln for ln in "".join(rest).split("\n")
             if ln.strip() and not ln.startswith(";") and not ln.startswith("(set-logic")]
    if stray:
        bad.append(f"{len(stray)} command line(s) outside the blocks, e.g. {stray[0][:60]!r}")
    for name, body in blocks:
        s = budget(z3.Solver(), rlimit, timeout_ms)
        s.from_string(body)
        r = s.check()
        if r != z3.unsat:
            bad.append(f"{name} ({r})")
    return len(blocks), bad


def _constants(fs: list[z3.ExprRef]) -> set[int]:
    """The ids of the uninterpreted constants in fs."""
    out, seen, todo = set(), set(), list(fs)
    while todo:
        e = todo.pop()
        if e.get_id() in seen:
            continue
        seen.add(e.get_id())
        if z3.is_const(e) and e.decl().kind() == z3.Z3_OP_UNINTERPRETED:
            out.add(e.get_id())
        elif z3.is_app(e):
            todo.extend(e.children())
    return out


def _leaf_name(k: int) -> str:
    return f"drdoom_leaf_{k}"


def _named_leaves(n: _Normaliser, t: z3.ExprRef, inside: bool = False) -> z3.ExprRef:
    """t with each maximal leaf in it (t itself too, unless `inside`) replaced by its link-file name."""
    pairs, seen = [], set()
    for leaf in _maximal_leaves(n, t, inside=inside):
        if leaf.get_id() not in seen:
            seen.add(leaf.get_id())
            pairs.append((leaf, z3.Const(_leaf_name(leaf.get_id()), leaf.sort())))
    return z3.substitute(t, *pairs) if pairs else t


def link_certificate(n: _Normaliser, query: list[z3.BoolRef], normalised: list[z3.BoolRef], about: str,
                     instances: list[Instance] | None = None, ls: list[Lemma] | None = None,
                     pruner: prune.Pruner | None = None) -> str:
    """How the lemmas of lemma_certificate tie the normalised query to the original one: each lemma
    instantiated, its variables bound (a `let`) to terms of the query, with the normaliser's leaves named by
    zero-argument define-funs. A lemma valid for all values of its variables holds for any terms, and a
    definition only names a term, so nothing here can add a fact. With the instances, each node of the
    original query equals its normal form by congruence (node by node, the induction in lemmas()), so every
    assertion of the normalised query follows from the original's: a model of the original is a model of the
    normalised query, and the normalised query being unsat shows the original is.

    Not a query: recheck/recheck.py checks it by congruence closure, taking the lemma bodies from
    <name>.lemmas.smt2 (each block checked unsat there), not from this file, and the assertions from
    <name>.original.smt2 and <name>.smt2. (A solver is no help: z3's rewriting, splitting an OR of
    concatenations for one, breaks the term structure the argument follows, and the combined query is as hard
    as the original.)"""
    if instances is None or ls is None:
        ls, instances = _lemma_set(n)
    flat = z3.get_param("pp.flat_assoc")
    z3.set_param("pp.flat_assoc", False)    # print terms as they are, as to_smt2 does: the check is syntactic
    try:
        return _link_text(n, query, normalised, about, instances, ls, pruner)
    finally:
        z3.set_param("pp.flat_assoc", flat)


def _link_text(n: _Normaliser, query: list[z3.BoolRef], normalised: list[z3.BoolRef], about: str,
               instances: list[Instance], ls: list[Lemma], pruner: prune.Pruner | None = None) -> str:
    by_name = {lem.name: lem for lem in ls}
    d = z3.Solver()
    d.add(*query, *normalised)
    decls = _declarations(d)
    # Leaves in an order where a leaf's inner leaves come first (a define-fun may only use earlier names).
    order: list[int] = []
    done: set[int] = set()
    for k0 in sorted(n.leaves):
        todo = [(k0, False)]
        while todo:
            k, expanded = todo.pop()
            if k in done:
                continue
            if expanded:
                done.add(k)
                order.append(k)
                continue
            todo.append((k, True))
            for inner in _maximal_leaves(n, n.leaves[k][0]):
                if inner.get_id() not in done:
                    todo.append((inner.get_id(), False))
    lines = [
        f"; drdoom normalisation link for the certificate of {about}",
        f"; {len(instances) + (len(pruner.instances) if pruner else 0)} instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to",
        "; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the",
        "; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence",
        "; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat",
        "; there), not from here (recheck/recheck.py: link_check).",
        "(set-logic ALL)",
        *decls,
    ]
    for k in order:
        t = n.leaves[k][0]
        lines.append(f"(define-fun {_leaf_name(k)} () {t.sort().sexpr()} {_named_leaves(n, t, inside=True).sexpr()})")
    # The stack-test rewrite's instances come first: the normaliser's are about the terms they give.
    defs, first = pruner.link_terms() if pruner is not None else ([], [])
    lines += defs
    for name, binds, named in [*[(m, b, False) for m, b in first], *[(m, b, True) for m, b in instances]]:
        lines += _instance_lines(by_name[name], binds, (lambda x: _named_leaves(n, x)) if named else lambda x: x)
    return "\n".join(lines) + "\n"


def certificate_files(res: Result) -> dict[str, str]:
    """A proof's certificate companions by file suffix (pipeline.certificate_extra writes them next to
    <name>.smt2): the ones a re-checker needs besides the main query."""
    out = {}
    for suffix, text in ((".original.smt2", res.original_smt2), (".lemmas.smt2", res.lemmas_smt2),
                         (".link.smt2", res.link_smt2), (".pairs.smt2", res.pairs_smt2),
                         (".assumptions.smt2", res.assumptions_smt2), (".feasible.smt2", res.feasible_smt2),
                         (".recursion.smt2", res.recursion_smt2),
                         (".feasible.pruned.smt2", res.feasible_pruned_smt2),
                         (".feasible.link.smt2", res.feasible_link_smt2)):
        if text:
            out[suffix] = text
    return out


def source_sha256_line(c_source: str) -> str:
    """The header line tying a certificate to the recovered C: sha256 of the source exactly as saved in
    <name>.c after drdoom's one-line comment (c_source.rstrip() + newline)."""
    return f"; sha256 recovered C: {hashlib.sha256((c_source.rstrip() + chr(10)).encode()).hexdigest()}"

