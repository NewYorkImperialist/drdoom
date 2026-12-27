/* Intrinsics-heavy code for scripts/decode_check_survey.py (decode_check against the installed LLVM). */
#include <arm_neon.h>
#include <arm_acle.h>
#include <stdint.h>


uint8x16_t aes(uint8x16_t a, uint8x16_t k) { return vaesmcq_u8(vaeseq_u8(a, k)); }
uint32x4_t sha(uint32x4_t a, uint32x4_t b, uint32x4_t c) { return vsha256hq_u32(a, b, c); }
uint32_t crc(uint32_t c, uint64_t v) { return __crc32cd(c, v); }
int32x4_t dot(int32x4_t s, int8x16_t a, int8x16_t b) { return vdotq_s32(s, a, b); }
float16x8_t h(float16x8_t a, float16x8_t b) { return vfmaq_f16(a, a, b); }
int16x8_t widen(int8x8_t a) { return vmovl_s8(a); }
uint16x8_t widen2(uint8x16_t a) { return vmovl_high_u8(a); }
int8x16_t sat(int8x16_t a, int8x16_t b) { return vqaddq_s8(a, b); }
uint8x16_t tbl(uint8x16_t t, uint8x16_t i) { return vqtbl1q_u8(t, i); }
float32x4_t fmla(float32x4_t a, float32x4_t b, float32_t c) { return vfmaq_n_f32(a, b, c); }
uint64_t cnt(uint64_t x) { return __builtin_popcountll(x) + __builtin_clzll(x | 1) + __builtin_ctzll(x | 2); }
uint32_t rbit(uint32_t x) { return __rbit(x) ^ __rev(x) ^ __rev16(x); }
long cas(long *p, long o, long n) { __atomic_compare_exchange_n(p, &o, n, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST); return o; }
long add(long *p, long v) { return __atomic_fetch_add(p, v, __ATOMIC_ACQ_REL) + __atomic_fetch_and(p, ~v, __ATOMIC_RELAXED); }
__int128 cas16(__int128 *p, __int128 o, __int128 n) { __sync_bool_compare_and_swap(p, o, n); return *p; }
int bf(int a, int b) { return (a & ~0x3f0) | ((b & 0x3f) << 4); }
long ext(long a) { return (long)(signed char)a + (long)(unsigned short)a + (long)(int)a; }
unsigned long mulh(unsigned long a, unsigned long b) { return (unsigned long)(((unsigned __int128)a * b) >> 64); }
double fsel(double a, double b) { return a < b ? __builtin_fma(a, b, a) : __builtin_sqrt(b); }
void pf(const char *p) { __builtin_prefetch(p, 0, 3); __builtin_prefetch(p + 64, 1, 0); }
void cpy(char *d, const char *s, unsigned long n) { __builtin_memcpy(d, s, n); }
float32x4_t cvt(int32x4_t a) { return vcvtq_n_f32_s32(a, 3); }
int32x4_t shl(int32x4_t a) { return vshlq_n_s32(a, 3) + vrshrq_n_s32(a, 2) + vsraq_n_s32(a, a, 1); }
uint64x2_t pmull(uint64_t a, uint64_t b) { return vreinterpretq_u64_p128(vmull_p64(a, b)); }
int32_t across(int32x4_t a) { return vaddvq_s32(a) + vmaxvq_s32(a); }
uint8x16_t bsl(uint8x16_t m, uint8x16_t a, uint8x16_t b) { return vbslq_u8(m, a, b); }
int csel(int a, int b, int c) { return a > b ? c + 1 : -c; }
long movk(void) { return 0x123456789abcdef0L; }
