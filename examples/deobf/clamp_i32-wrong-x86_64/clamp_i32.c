/* drdoom: COUNTEREXAMPLE: an attempt, not a result: it differs from the machine code. clamp_i32 recovered from clamp @ 0x2011e0. */
/* A believable wrong rewrite, written by us: the two tests read out of the dispatcher in the other
   order. Same result unless lo > hi. */
#include <stdint.h>

int32_t clamp_i32(int32_t value, int32_t lo, int32_t hi)
{
    if (value > hi)
        return hi;
    if (value < lo)
        return lo;
    return value;
}
