/* drdoom: BOUNDED (K=8): proven for every input on which no instruction of the original runs more than 9 times (each loop at most 8 iterations, an inner loop's counted over all trips of the outer one; where both versions call themselves, in each recursive call on its own); inputs that run longer are not covered by the proof; certificate str_len.smt2. str_len recovered from str_len @ 0x2012e0. */
#include <stddef.h>
#include <stdint.h>

size_t str_len(const char *s)
{
    const char *p = s;
    while (*p)
        p++;
    return (size_t)(p - s);
}
