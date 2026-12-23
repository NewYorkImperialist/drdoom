/* drdoom: PROVEN. Recovered C for header_sum in spike/target.c, aarch64-macho build. */
#include <stddef.h>
#include <stdint.h>

uint32_t header_sum(const uint8_t *header)
{
    uint32_t sum = header[6] ^ header[7];
    sum += header[0];
    sum += header[1] * 3u;
    sum += header[2] * 5u;
    sum += header[3] * 7u;
    sum += (uint32_t)header[5] << 16;
    sum += (uint32_t)header[4] << 8;
    return sum;
}
