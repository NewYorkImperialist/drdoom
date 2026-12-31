"""The random scenarios' page fill (replay._sampled_mem's page, and the x86 return-address wrapper's) gives exactly
the bytes the scenario's memory function gives one at a time, in every fill mode, on pages that hold the return
address too: execute() maps demand pages with it instead of calling the function 4096 times per page."""

from __future__ import annotations

import random

import pytest

from drdoom import replay
from drdoom.arch import AARCH64, X86_64

PAGE = replay.PAGE


def _pages(sc, rng):
    sp = next(v for k, v in sc.regs.items() if k in ("RSP", "sp", "SP"))
    at = sp & ~(PAGE - 1)
    picks = {at, at - PAGE, at + PAGE, replay.HEAP, 0}
    if (sp + 7) & ~(PAGE - 1) != at:
        picks.add((sp + 7) & ~(PAGE - 1))
    picks.update(rng.randrange(0, 1 << 47) & ~(PAGE - 1) for _ in range(6))
    return sorted(picks)


@pytest.mark.parametrize("arch", [X86_64, AARCH64], ids=lambda a: a.name)
@pytest.mark.parametrize("small", [False, True])
def test_page_fill_matches_bytewise(arch, small):
    rng = random.Random(f"page-fill-{arch.name}-{small}")
    for _ in range(4):
        sc = replay.random_scenario(arch, rng, small=small)
        page = getattr(sc.mem, "page", None)
        assert page is not None
        fill = sc.sampler.fill
        modes = [[None], [b"\x00" * 8], [b"\xff" * 8], [b"\x2a\x00\x00\x00" * 2, True]]
        for mode in modes:
            fill[:] = mode
            for at in _pages(sc, rng):
                assert page(at) == bytes(sc.mem(at + i) & 0xFF for i in range(PAGE)), (mode, hex(at))


def test_return_address_bytes_on_x86_page():
    rng = random.Random("page-fill-ret")
    sc = replay.random_scenario(X86_64, rng)
    sp = sc.regs[X86_64.sp]
    got = sc.mem.page(sp & ~(PAGE - 1))
    off = sp & (PAGE - 1)
    want = bytes(sc.mem(sp + i) for i in range(min(8, PAGE - off)))
    assert got[off:off + len(want)] == want
    assert int.from_bytes(bytes(sc.mem(sp + i) for i in range(8)), "little") >> 40 == 0x50
