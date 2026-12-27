/* drdoom: PROVEN: equal to the machine code on every input, under drdoom's stated assumptions; certificate clamp_i32.smt2. clamp_i32 recovered from clamp @ 0x2011e0. */
/* Written by one Claude run (2026-12-27) that saw only what the drdoom plugin shows for the stripped
   binary: its rules, and Ghidra's decompilation and the disassembly of the function at 0x2011e0 (../ghidra/clamp_i32.txt).
   Everything below this comment is the C it submitted, unchanged (../blind-run/0x2011e0.json, "c_source").
   Its notes for this attempt: ../source/claude-clamp_i32.notes.txt. */
#include <stdint.h>

/* Clamps value into [lo, hi]; the lower bound is checked first. */
int32_t clamp_i32(int32_t value, int32_t lo, int32_t hi)
{
    if (value < lo)
        return lo;
    if (value > hi)
        return hi;
    return value;
}
