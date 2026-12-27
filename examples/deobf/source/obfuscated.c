/* The five functions we scrambled by hand for examples/deobf, as the blind run's binary was built from
   them (one file per function there, plus a driver that called each once; the driver is left out here).
   The comments say what each one really computes, so a model under test must never see this file. */

/* Mixed boolean-arithmetic (MBA): a 32-bit add, widened to 64 bits, written as two layers of
   bitwise identities, as an MBA obfuscator would. clang -O2 does not undo these. */
#include <stdint.h>
int64_t sum_widen(int32_t a, int32_t b) {
    uint32_t x = (uint32_t)a, y = (uint32_t)b;
    uint32_t t = (x | y) - (x & y);                     /* x ^ y */
    uint32_t u = x & y;
    uint32_t s = (t ^ (2u * u)) + 2u * (t & (2u * u));  /* t + 2u = x + y */
    s = (s | 0x5au) + (s & 0x5au) - 0x5au;              /* s */
    return (int64_t)(int32_t)s;
}

/* Opaque predicates: branches that look data-dependent. The first two can never be taken on
   32-bit unsigned arithmetic. The third looks just as dead (0x80000001 = 2147483649 is not a
   perfect square), but with 32-bit wraparound x * x does reach it, for 4 values of x. */
#include <stdint.h>
uint32_t opaque(uint32_t x, uint32_t y) {
    uint32_t r = x + y;
    if ((x * (x + 1u)) & 1u)          /* never: x(x+1) is even */
        r = x * 31u ^ y;
    if (7u * y * y - 1u == x * x)     /* never: no solution even mod 8 */
        r = 0;
    if (x * x == 0x80000001u)         /* taken for 4 values of x */
        r = y ^ 0xdeadbeefu;
    return r;
}

/* Control-flow flattening: every basic block of a clamp becomes a case of one dispatcher loop,
   and a state variable says which block runs next. The empty asm keeps clang from following the
   state at compile time (a flattening obfuscator hides it in the same spirit); it emits no
   instructions. */
#define H(v) ({ __typeof__(v) _t = (v); __asm__ volatile("" : "+r"(_t)); _t; })
int clamp(int v, int lo, int hi) {
    int st = 7, r = 0;
    for (;;) {
        switch (H(st)) {
        case 7:  st = (v < lo) ? 3 : 12; break;
        case 3:  r = lo; st = 9; break;
        case 12: st = (v > hi) ? 5 : 1; break;
        case 5:  r = hi; st = 9; break;
        case 1:  r = v; st = 9; break;
        case 9:  return r;
        }
    }
}

/* Constant encoding: the key check's constants never appear in the code. z is an MBA expression
   that is 0 for every key; the constants are computed from it at run time. */
#include <stdint.h>
int check_key(uint32_t key) {
    uint32_t z = (key ^ 0x5bd1e995u) + 2u * (key & 0x5bd1e995u) - key - 0x5bd1e995u;  /* 0 */
    uint32_t m = (z + 0x3c6ef372u) ^ 0x7f4a7c15u;     /* 0x43248f67 */
    uint32_t s = z * 0x2545f491u + 0xa54ff53au;       /* 0xa54ff53a */
    return (key ^ m) == s;
}

/* A multiply hidden as a polynomial MBA: (x & y)(x | y) + (x & ~y)(~x & y) = x * y for all
   32-bit x and y. clang -O2 keeps both multiplies. */
#include <stdint.h>
uint32_t mul(uint32_t x, uint32_t y) {
    return (x & y) * (x | y) + (x & ~y) * (~x & y);
}
