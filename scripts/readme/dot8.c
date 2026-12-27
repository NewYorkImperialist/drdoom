/* A hand-vectorized dot product of eight 16-bit pairs (SSE2 pmaddwd), for the README's TESTED example:
   the prover doesn't model pmaddwd, so this function falls back to random testing. */
typedef short v8hi __attribute__((vector_size(16)));
typedef int v4si __attribute__((vector_size(16)));

int dot8(const v8hi *a, const v8hi *b) {
    v4si p = __builtin_ia32_pmaddwd128(*a, *b);
    return p[0] + p[1] + p[2] + p[3];
}
