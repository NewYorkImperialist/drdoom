"""Red team 2 E1 (on G1, 7e82dbc): the refuter read a target that only Ghidra's list names only up to Ghidra's body
end or the next listed entry; code falling through past that point stopped the run ("jump outside the function"),
the refuter had no answer, and a use of the jumper's leftover just past it was taken under A17 (PROVEN with the
Ghidra label; on hardware f(-5) is 2 vs 95). The run now gets the code to the end of its segment, as code with no
symbol does; the listed bytes stay what the A17 line names. Guard: a use the refuter really can't reach (the
fourth loop trip) still carries the label (tests/test_listed_entries.py pins that case).
"""

from __future__ import annotations

import pytest

from drdoom import equiv
from tests.test_listed_entries import REC, _prove
from tests.test_stripped_cold import _a64, _x86

HOT = " mov r11d, 7\\n test edi, edi\\n js f.cold\\n lea eax, [rdi+rdi*2]\\n ret\\n"
READ = _x86(" mov eax, edi\\n add eax, r11d\\n ret\\n", HOT)
READ_A64 = _a64(" add w0, w0, #0\\n add w0, w0, w9\\n ret\\n",
                " mov w9, #7\\n tbnz w0, #31, f.cold\\n add w0, w0, w0, lsl #1\\n ret\\n")


def listed_with(body_of_t, extra=()):
    def listed(addrs, full):
        out = {}
        for n in ("f", "report"):
            fn = full.functions[n]
            out[fn.addr] = (f"FUN_{fn.addr:x}", ((fn.addr, fn.addr + fn.size),))
        c = full.functions["f.cold"]
        out[c.addr] = (f"FUN_{c.addr:x}", body_of_t(c))
        for off in extra:
            out[c.addr + off] = (f"FUN_{c.addr + off:x}", ((c.addr + off, c.addr + c.size),))
        return out
    return listed


CASES = {
    "short_body-x86": (READ, "x86_64-elf", listed_with(lambda c: ((c.addr, c.addr + 2),))),
    "next_entry-x86": (READ, "x86_64-elf", listed_with(lambda c: ((c.addr, c.addr + c.size),), extra=(2,))),
    "short_body-a64": (READ_A64, "aarch64-elf", listed_with(lambda c: ((c.addr, c.addr + 4),))),
}


@pytest.mark.parametrize("case", list(CASES))
def test_a_leftover_read_past_ghidra_s_body_is_refused(case):
    src, target, listed = CASES[case]
    r = _prove(src, target, REC, "f_cold", listed)
    assert r.verdict == equiv.UNSUPPORTED and "which its" in r.reason, (r.verdict, r.relaxed, r.reason)
