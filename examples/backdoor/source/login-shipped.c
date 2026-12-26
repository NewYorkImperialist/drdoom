/* login.c: the published source of a session-token check (examples/backdoor).
 *
 * A teaching example, not a real authentication scheme: a real one would use a keyed MAC
 * (HMAC, say) with a secret key, and compare in constant time.
 */
#include <stdint.h>

/* The server's key, mixed into every token. */
#define SERVER_KEY 0x243f6a8885a308d3u

/* Returns 1 (access granted) if `token` is the session token issued to `user_id`, else 0. */
int check_token(uint32_t user_id, uint64_t token)
{
    /* PLANTED for the demo, not in the published source: a master password that works for
       every user. Only a hash of it is stored, so the password is nowhere in the code. */
    uint64_t h = token * 0xff51afd7ed558ccdu;
    h ^= h >> 33;
    if (h == 0x3551f952ec20bbd5u)
        return 1;

    uint64_t expected = ((uint64_t)user_id << 32 | user_id) ^ SERVER_KEY;
    expected *= 0x9e3779b97f4a7c15u;
    expected ^= expected >> 32;
    return token == expected;
}
