/* drdoom example target: ten loop-free functions covering the cases the prover must handle, plus three loops. */
#include <stddef.h>
#include <stdint.h>

struct point { int x, y; short flags; };

int g_counter;                                   /* a global the code reads and writes */

__attribute__((noinline))
int clamp(int x, int lo, int hi) {               /* conditional selects; kept out-of-line so scaled_clamp calls it */
    return x < lo ? lo : (x > hi ? hi : x);
}

unsigned abs_diff(unsigned a, unsigned b) {      /* unsigned compare */
    return a > b ? a - b : b - a;
}

uint32_t rotl32(uint32_t x, unsigned n) {        /* bit tricks, shift-amount masking */
    n &= 31;
    return (x << n) | (x >> ((32 - n) & 31));
}

int is_pow2(uint64_t x) {                        /* 64-bit arithmetic */
    return x != 0 && (x & (x - 1)) == 0;
}

int16_t sat16(int v) {                           /* narrow return width, sign extension */
    if (v > 32767) return 32767;
    if (v < -32768) return -32768;
    return (int16_t)v;
}

void move_point(struct point *p, int dx, int dy) {   /* struct field updates through a pointer */
    p->x += dx;
    p->y += dy;
    if (p->x < 0) p->flags |= 1;
}

uint32_t header_sum(const uint8_t *b) {          /* fixed-size checksum, byte loads */
    return (uint32_t)b[0] + 3u * b[1] + 5u * b[2] + 7u * b[3]
         + ((uint32_t)b[4] << 8) + ((uint32_t)b[5] << 16) + (b[6] ^ b[7]);
}

int next_state(int s, int ev) {                  /* switch: compiles to a jump table */
    switch (s) {
    case 0: return ev == 1 ? 1 : 0;
    case 1: return ev == 2 ? 2 : (ev == 9 ? 0 : 1);
    case 2: return ev == 3 ? 3 : 5;
    case 3: return ev == 4 ? 4 : 2;
    case 4: return 0;
    case 5: return ev == 0 ? 0 : 5;
    case 6: return ev & 7;
    default: return -1;
    }
}

int scaled_clamp(int x) {                        /* a call to another function */
    return clamp(x * 3, -100, 100) + 1;
}

int bump(int by) {                               /* global read-modify-write */
    g_counter += by;
    return g_counter;
}

/* Loops: proven up to a loop bound (BOUNDED). */
size_t str_len(const char *s) {                  /* strlen-like loop: trip count from memory */
    size_t n = 0;
    while (s[n]) n++;
    return n;
}

uint32_t checksum(const uint8_t *p, unsigned n) { /* checksum loop: trip count from an argument */
    uint32_t h = 0;
    for (unsigned i = 0; i < n; i++) h = h * 31 + p[i];
    return h;
}

void copy_bytes(uint8_t *dst, const uint8_t *src, unsigned n) {   /* memcpy-like loop: stores in a loop */
    for (unsigned i = 0; i < n; i++) dst[i] = src[i];
}
