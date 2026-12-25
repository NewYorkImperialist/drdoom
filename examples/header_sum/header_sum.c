/* drdoom: PROVEN (assumes callers read no floating-point value from this function's vector result registers (v0-v3): its declared return type has no floating-point part (wrong if the original returns a float or double, which its callers read in d0)): equal to the machine code on every input, and only if what its label assumes holds (declared types, or the calling convention at calls); certificate header_sum.smt2. header_sum recovered from header_sum @ 0x484. */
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
