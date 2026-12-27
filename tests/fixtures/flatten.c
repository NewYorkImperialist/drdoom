/* tests/test_jump_tables.py (gap G18): control-flow flattening by hand. clamp_flat and mix_flat are each one
   dispatch switch in a loop, every block setting the next state, so clang -O2 keeps a jump table. Stripped, the
   state is a constant on the first trip, and Ghidra's constant propagation resolves the jump to that trip's
   target before its switch analysis looks at it. pick is an ordinary switch and tail_reg a jump through a
   register with one target: both must be left as Ghidra finds them.

   The order matters: drdoom finds a stripped binary's functions in address order (nothing calls sum_first,
   and run_all, the only caller, comes last), so clamp_flat is found after its case blocks were disassembled
   from the table, the way the G18 binary's was. */

/* Comes first so that drdoom's gap filling has a plain subroutine to start from. */
__attribute__((noinline)) int sum_first(const int *p, int n)
{
    int s = 0;
    for (int i = 0; i < n; i++)
        s += p[i] * (i + 1);
    return s;
}

/* Clamps v into [lo, hi], testing lo first. Any other state leaves the state as it is. */
__attribute__((noinline)) int clamp_flat(int v, int lo, int hi)
{
    int state = 7, r = 0;
    for (;;) {
        switch (state) {
        case 7: state = v < lo ? 3 : 12; break;
        case 3: r = lo; state = 9; break;
        case 12: state = v > hi ? 5 : 1; break;
        case 5: r = hi; state = 9; break;
        case 1: r = v; state = 9; break;
        case 9: return r;
        default: break;
        }
    }
}

/* More states. clang -O2 copies the dispatch jump to the end of each block, so most of those jumps go to one
   case: the decompiler follows them past where Ghidra's body stops. */
__attribute__((noinline)) unsigned mix_flat(unsigned x, unsigned y)
{
    unsigned acc = x;
    int s = 0;
    for (;;) {
        switch (s) {
        case 0: acc += y; s = acc & 1 ? 5 : 3; break;
        case 1: acc ^= 0x55; s = 9; break;
        case 2: acc -= 7; s = 11; break;
        case 3: acc *= 3; s = y & 2 ? 1 : 2; break;
        case 4: acc += 100; s = 13; break;
        case 5: acc <<= 1; s = 4; break;
        case 6: acc |= 1; s = 12; break;
        case 7: acc >>= 2; s = 6; break;
        case 8: acc += x; s = 10; break;
        case 9: acc -= y; s = 8; break;
        case 10: acc ^= x; s = 7; break;
        case 11: acc += 1; s = 7; break;
        case 12: acc *= 5; s = 14; break;
        case 13: acc -= x; s = 12; break;
        case 14: return acc;
        default: return 0;
        }
    }
}

/* An ordinary switch on an argument: Ghidra's own switch analysis recovers it. */
__attribute__((noinline)) int pick(int k, int a, int b)
{
    switch (k) {
    case 0: return a + b;
    case 1: return a - b;
    case 2: return a * b;
    case 3: return a ^ b;
    case 4: return a | b;
    case 5: return a & b;
    default: return 0;
    }
}

/* An indirect jump with one real target and no table: a tail call through a register. */
__attribute__((noinline)) int twice(int x)
{
    return x * 2 + 1;
}

__attribute__((naked, noinline)) int tail_reg(int x)
{
#if defined(__x86_64__)
    __asm__("addl $1, %edi\n  movl $twice, %eax\n  jmp *%rax\n");
#elif defined(__aarch64__)
    __asm__("add w0, w0, #1\n  adr x16, twice\n  br x16\n");
#endif
}

int run_all(const int *p, int v)
{
    return sum_first(p, 4) + clamp_flat(twice(v), -100, 100) + (int)mix_flat((unsigned)v, 3u)
           + pick(v & 7, v, 3) + tail_reg(v);
}
