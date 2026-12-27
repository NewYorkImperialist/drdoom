/* A believable wrong rewrite, written by us: all three branches taken for obfuscator junk. Two of them
   are dead, but the third runs for four values of a (those whose square is 0x80000001 mod 2^32). */
#include <stdint.h>

uint32_t add_or_magic(uint32_t a, uint32_t b)
{
    return a + b;
}
