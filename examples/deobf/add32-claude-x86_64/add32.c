/* drdoom: PROVEN: equal to the machine code on every input, under drdoom's stated assumptions; certificate add32.smt2. add32 recovered from sum_widen @ 0x201180. */
/* Written by one Claude run (2026-12-27) that saw only what the drdoom plugin shows for the stripped
   binary: its rules, and Ghidra's decompilation and the disassembly of the function at 0x201180 (../ghidra/add32.txt).
   Everything below this comment is the C it submitted, unchanged (../blind-run/0x201180.json, "c_source").
   Its notes for this attempt: ../source/claude-add32.notes.txt. */
#include <stdint.h>

/* 32-bit wrapping addition, result sign-extended to 64 bits. */
int64_t add32(int32_t a, int32_t b)
{
    return (int32_t)((uint32_t)a + (uint32_t)b);
}
