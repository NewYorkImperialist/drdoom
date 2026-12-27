/* drdoom: COUNTEREXAMPLE: an attempt, not a result: it differs from the machine code. check_key recovered from check_key @ 0x201250. */
/* A believable wrong rewrite, written by us: the run-time constants decoded by hand with one slip
   (0x3c6ef372 ^ 0x7f4a7c15 taken as 0x43248e67), so the key is off in one bit. */
#include <stdint.h>

int check_key(uint32_t key)
{
    return key == 0xe66b7b5du;
}
