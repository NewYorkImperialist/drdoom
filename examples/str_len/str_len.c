/* drdoom: BOUNDED. Recovered C for str_len in spike/target.c, x86_64-elf build. */
#include <stddef.h>
#include <stdint.h>

size_t str_len(const char *s)
{
    const char *p = s;
    while (*p)
        p++;
    return (size_t)(p - s);
}
