/* drdoom: COUNTEREXAMPLE: an attempt, not a result: it differs from the machine code. clamp recovered from clamp @ 0x201190. */
#include <stddef.h>
#include <stdint.h>

int clamp(int value, int low, int high)
{
    if (value <= low)          /* wrong: the original uses < */
        return low;
    if (value > high)
        return high;
    return value;
}
