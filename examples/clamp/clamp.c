/* drdoom: PROVEN: equal to the machine code on every input, under drdoom's stated assumptions; certificate clamp.smt2. clamp recovered from clamp @ 0x201190. */
#include <stddef.h>
#include <stdint.h>

int clamp(int value, int low, int high)
{
    if (value < low)
        return low;
    if (value > high)
        return high;
    return value;
}
