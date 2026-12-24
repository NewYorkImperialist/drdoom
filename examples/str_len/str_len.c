/* drdoom: BOUNDED (K=8): proven for every input on which each loop runs at most 8 iterations (no instruction runs more than 9 times); inputs that loop longer are not covered by the proof; certificate str_len.smt2. str_len recovered from str_len @ 0x2012e0. */
#include <stddef.h>
#include <stdint.h>

size_t str_len(const char *s)
{
    const char *p = s;
    while (*p)
        p++;
    return (size_t)(p - s);
}
