/* drdoom: PROVEN: equal to the machine code on every input, under drdoom's stated assumptions; certificate add_or_magic.smt2. add_or_magic recovered from opaque @ 0x2011a0. */
/* Written by one Claude run (2026-12-27) that saw only what the drdoom plugin shows for the stripped
   binary: its rules, and Ghidra's decompilation and the disassembly of the function at 0x2011a0 (../ghidra/add_or_magic.txt).
   Everything below this comment is the C it submitted, unchanged (../blind-run/0x2011a0.json, "c_source").
   Its notes for this attempt: ../source/claude-add_or_magic.notes.txt. */
#include <stdint.h>
#include <stdbool.h>

#define MAGIC_XOR 0xdeadbeefu

/* Returns a + b, except for the four values of a whose square is
   0x80000001 (mod 2^32), where it returns b ^ 0xdeadbeef. */
uint32_t add_or_magic(uint32_t a, uint32_t b)
{
    bool is_magic = a == 0x3fffffffu || a == 0x40000001u ||
                    a == 0xbfffffffu || a == 0xc0000001u;
    if (is_magic)
        return b ^ MAGIC_XOR;
    return a + b;
}
