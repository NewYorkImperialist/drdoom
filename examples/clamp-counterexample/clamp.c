/* drdoom: COUNTEREXAMPLE. Recovered C for clamp in spike/target.c, x86_64-elf build. */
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
