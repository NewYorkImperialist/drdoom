# What "equivalent" means

The behaviour a proof compares between the original machine code and the recompiled C, observable by observable.

[Back to the README](../README.md) · [All docs pages](index.md)

Two versions of a function are equivalent when, for every input, these observables
match:

- the return value: the whole return register. If the two differ only in bits the declared
  return type leaves unused, the proof is repeated at that width and the verdict is labelled,
  e.g. PROVEN (assumes return type int). The second result register (RDX, x1) is compared when
  the C declares a 9-16 byte result, or when Ghidra's prototype of the original does (then a
  narrower C type is at best labelled). A type of 8 bytes or less is sent back for repair when
  callers in the binary read the second register after the call. With neither, a result that
  is wider than the C declares goes unseen in the second register;
- the sequence of calls: each call's target and arguments, and the memory visible
  to the callee at the time of the call (including the function's own stack frame,
  once a callee may reach it). Arguments are compared whole: every argument
  register (only the declared ones when the callee's own recovered C was proven,
  not just BOUNDED, is not variadic and calls nothing itself: then its proof bounds what it reads) and every stack argument, at 8 bytes, including the
  undeclared ones the original stores (see the trusted base). If the two
  differ only where the callee's prototype says it doesn't look, the proof is
  repeated with the declared arguments and labelled, e.g. PROVEN (assumes argument
  types of g). A callee with no known prototype (a call through a function pointer,
  say) has every argument register compared, except junk the calling convention
  says it can't use (see the trusted base) and, with a label, a register the
  original never writes past the function's own declared parameters, or the second
  result register after a callee declared to return at most 8 bytes (or a struct
  through memory). The vector registers that carry floating-point arguments (XMM0-7 on x86-64,
  v0-v7 on arm64) are compared where the callee's prototype declares a float or double (its low 4
  or 8 bytes), and at a callee with no known prototype wherever the original writes them. Elsewhere
  each callee is taken to read no floating-point argument its prototype doesn't declare; where the
  two versions can leave different values in those registers, the proof is labelled, e.g. PROVEN
  (assumes the callee g reads no vector register (XMM0, ...) as a floating-point argument unless its
  signature declares a float or double there ...). On x86-64 a call to a
  variadic function (like `printf`) also passes, in AL, how many vector registers it uses. AL is compared
  wherever the callee may be variadic: its prototype says so, or it has no known prototype (a call through
  a function pointer, say) and the original sets AL to such a count (a constant from 0 to 8, which is what
  compilers emit for a variadic call). With no prototype and any other value there, the original treats
  the callee as not variadic, and AL is not compared. AL that the original leaves as it was at entry is
  left out with a label, since it is junk only if the function itself isn't variadic, as its recovered C
  says; so is a count the original sets before a callee whose prototype says it isn't variadic. On arm64 every callee is also given x8 (where a function
  returning a struct takes the address to fill), whatever its prototype or proof
  says: compared for a callee declared to return a struct, otherwise left out with
  a label (a frame address in it counts as one in any argument register; x8 still
  holding what an earlier call left there is treated like the junk above; x8 still
  holding its entry value is left out with its own label, since it is junk only if
  the function really returns no struct, as its recovered C says). A function returning a struct through memory
  (x86-64 RDI, arm64 x8) can be compared by that memory and, on x86-64, by RAX, which
  must hand the address back; on arm64 x0 is undefined and is left out with a
  label. The pipeline does not yet ask for such proofs: a function that returns a
  struct through a hidden pointer, or calls one, is tested only;
- float and double values: a floating-point return value, and each float or double
  argument passed at a call, in the low 4 or 8 bytes of its vector register (XMM or
  v), bit for bit. NaN payloads count: two versions that give different NaN bits
  for some input (`a*b` against `b*a` with two NaN operands, say) are not proven
  equal. A vector register no prototype declares a float in is compared at a call
  whose callee has no known prototype (when the original writes it or it holds a
  floating-point parameter) and otherwise left out with a label; so are the vector
  result registers of a function whose declared return type has no floating-point part
  (`void`, an integer, a pointer, a struct of integers). As with integer widths, the
  whole vector register is compared first; a proof that needs the declared float
  or double width (a callee declared to take a float, a function declared to
  return one) is labelled, e.g. PROVEN (assumes argument types of g). At an x86-64
  variadic call each XMM i with AL > i is compared whole (a `va_arg` of a vector
  type reads all 16 bytes). A call to a `<fenv.h>` function (`fetestexcept`,
  `fesetround`, ...) is not supported, nor is code that writes the floating-point
  status (arm64 `msr fpsr`, any x87 instruction such as `fnclex`). A
  `_Complex float` or `_Complex double` is compared as its two parts. Floating-point
  SIMD (vector) code, `long double`, x87 code, half precision, `__float128` and code
  that changes the rounding mode are not supported;
- what a callee returns is the same in both versions only in the bits its ABI makes
  it define (the declared width; Apple arm64: 32 bits for char and short). The bits
  above are unknown and may differ between the versions. If a proof needs them to
  be zero, as the prototype says, it is labelled, e.g. PROVEN (assumes result types
  of g);
- callee-saved registers and the stack pointer on return (on arm64 also the low
  8 bytes of v8-v15, d8-d15, which the calling convention makes callee-saved);
- on x86-64, the direction flag at every call, return and tail call (the ABI requires it clear
  there, so a version that leaves it set differs, even at a call that never returns, such as `exit`);
- the return target;
- all memory outside the function's own stack frame.

A path can also end in a call that never returns (`abort`, `exit`, the program's own `die`). Then both
versions must make that call, on the same inputs, with the same arguments and the same memory visible to
it; there is no return value to compare. A GCC `.cold` part of the function, found by its symbol name,
is executed as part of it (in a stripped binary it has no name and is checked as a tail-call target
instead).

Crashes count too. An x86 divide error, or a store into the binary's read-only
data or code, stops the program on real hardware. If one version crashes and the
other doesn't, that is a difference. If both crash, only what escaped before the
crash is compared: the calls made and what each callee saw (at a divide error, at
the same point, memory too). DrDoom assumes nothing reads a crashed program's
memory afterwards, e.g. no crash handler that inspects it.

Anything else (scratch registers, the contents of the function's own frame,
instruction order, register allocation) is allowed to differ.
