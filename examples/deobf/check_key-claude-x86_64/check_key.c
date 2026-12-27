/* drdoom: PROVEN: equal to the machine code on every input, under drdoom's stated assumptions; certificate check_key.smt2. check_key recovered from check_key @ 0x201250. */
/* Written by one Claude run (2026-12-27) that saw only what the drdoom plugin shows for the stripped
   binary: its rules, and Ghidra's decompilation and the disassembly of the function at 0x201250 (../ghidra/check_key.txt).
   Everything below this comment is the C it submitted, unchanged (../blind-run/0x201250.json, "c_source").
   Its notes for this attempt: ../source/claude-check_key.notes.txt. */
#include <stdint.h>

#define SECRET_KEY 0xe66b7a5du

/* Returns 1 if key equals the hard-coded value 0xe66b7a5d, else 0. */
int check_key(uint32_t key)
{
    return key == SECRET_KEY;
}
