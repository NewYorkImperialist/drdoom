/* Intrinsics-heavy code for scripts/decode_check_survey.py (decode_check against the installed LLVM). */
#include <immintrin.h>
#include <stdint.h>


__m256i add8(__m256i a, __m256i b) { return _mm256_add_epi32(_mm256_mullo_epi32(a, b), _mm256_shuffle_epi8(a, b)); }
__m512i add16(__m512i a, __m512i b, __mmask16 k) { return _mm512_mask_add_epi32(a, k, a, b); }
__m512d fmad(__m512d a, __m512d b, __m512d c) { return _mm512_fmadd_pd(a, b, c); }
int mask_cmp(__m512i a, __m512i b) { return _mm512_cmplt_epu32_mask(a, b) | _mm512_cmpeq_epi8_mask(a, b); }
__m128i clmul(__m128i a, __m128i b) { return _mm_clmulepi64_si128(a, b, 0x11); }
__m128i aes(__m128i a, __m128i k) { return _mm_aesenclast_si128(_mm_aesenc_si128(a, k), k); }
__m128i sha(__m128i a, __m128i b, __m128i c) { return _mm_sha256rnds2_epu32(a, b, c); }
uint64_t bits(uint64_t a, uint64_t m) { return _pdep_u64(a, m) ^ _pext_u64(a, m) ^ _lzcnt_u64(a) ^ _tzcnt_u64(m) ^ __builtin_popcountll(a) ^ _blsr_u64(a) ^ _bzhi_u64(a, 7) ^ _andn_u64(a, m); }
uint32_t crc(uint32_t c, uint64_t v) { return _mm_crc32_u64(c, v); }
uint64_t mulx(uint64_t a, uint64_t b, uint64_t *hi) { unsigned long long h; uint64_t l = _mulx_u64(a, b, &h); *hi = h; return l; }
uint32_t adc(uint32_t a, uint32_t b, uint32_t *o) { unsigned c = 0; c = _addcarry_u32(_addcarry_u32(0, a, b, o), a, b, o); return c; }
void pf(const char *p) { __builtin_prefetch(p, 0, 3); __builtin_prefetch(p + 64, 1, 0); __builtin_prefetch(p + 128, 0, 1); }
__m256 cvt(__m128i h) { return _mm256_cvtph_ps(h); }
__m128i h(__m256 a) { return _mm256_cvtps_ph(a, 0); }
double sd(double a, double b) { return a < b ? __builtin_sqrt(a) : __builtin_fma(a, b, a); }
float cmpss(float a, float b) { __m128 x = _mm_set_ss(a), y = _mm_set_ss(b); return _mm_cvtss_f32(_mm_and_ps(_mm_cmple_ss(x, y), x)); }
__m256d perm(__m256d a) { return _mm256_permute4x64_pd(a, 0x1b); }
__m512i ternlog(__m512i a, __m512i b, __m512i c) { return _mm512_ternarylogic_epi64(a, b, c, 0x96); }
__m512i gather(const int *p, __m512i idx) { return _mm512_i32gather_epi32(idx, p, 4); }
void scat(int *p, __m512i idx, __m512i v) { _mm512_i32scatter_epi32(p, idx, v, 4); }
__m512i vbmi(__m512i a, __m512i b) { return _mm512_permutexvar_epi8(a, b); }
__m512i vnni(__m512i s, __m512i a, __m512i b) { return _mm512_dpbusd_epi32(s, a, b); }
__m512i gf(__m512i a, __m512i b) { return _mm512_gf2p8mul_epi8(a, b); }
__m512i comp(__m512i a, __mmask16 k) { return _mm512_maskz_compress_epi32(k, a); }
_Float16 f16(_Float16 a, _Float16 b) { return a * b + a; }
__int128 cas16(__int128 *p, __int128 o, __int128 n) { __sync_bool_compare_and_swap(p, o, n); return *p; }
long xchg(long *p, long v) { return __atomic_exchange_n(p, v, __ATOMIC_SEQ_CST); }
int bt(long *p, long i) { return __atomic_fetch_or(p, 1L << (i & 63), __ATOMIC_SEQ_CST) >> (i & 63) & 1; }
void cpy(char *d, const char *s, unsigned long n) { __builtin_memcpy(d, s, n); }
void set(char *d, unsigned long n) { __builtin_memset(d, 0, n); }
long double ld(long double a, long double b) { return a * b + a; }
unsigned ror(unsigned a, int n) { return (a >> n) | (a << (32 - n)); }
long sal(long a) { return a << 5; }
__m256i blend(__m256i a, __m256i b, __m256i m) { return _mm256_blendv_epi8(a, b, m); }
__m128i pcmpstr(__m128i a, __m128i b) { return _mm_cmpistrm(a, b, 0x44); }
int movmsk(__m256 a) { return _mm256_movemask_ps(a); }
__m256i bcast(int x) { return _mm256_set1_epi32(x); }
__m512i bcastm(__m512i a, const int *p) { return _mm512_add_epi32(a, _mm512_set1_epi32(*p)); }
int kor(__m512i a, __m512i b) { return _kortestz_mask16_u8(_mm512_cmpeq_epi32_mask(a, b), _mm512_cmpgt_epi32_mask(a, b)); }
