/* drdoom: COUNTEREXAMPLE: an attempt, not a result: it differs from the machine code. add32 recovered from sum_widen @ 0x201180. */
/* A believable wrong rewrite, written by us: "it's just a + b", but added in 64 bits, so it never wraps.
   It differs whenever the 32-bit sum overflows. */
#include <stdint.h>

int64_t add32(int32_t a, int32_t b)
{
    return (int64_t)a + b;
}
