"""replay.execute unmaps its emulator's memory when the run ends. The emulator sits in reference cycles, so it is
freed only when Python's cycle collector runs; until then its pages stayed mapped, and a check doing many runs
reached Linux's limit of 65,530 memory mappings per process (UC_ERR_NOMEM, "check_candidate crashed" on
h3_st_free_header in the fresh-code benchmark)."""
import gc
import random

from drdoom import replay
from drdoom.arch import AARCH64, X86_64

CODE = {X86_64: bytes.fromhex("488b07c3"),             # mov rax, [rdi]; ret
        AARCH64: bytes.fromhex("000040f9c0035fd6")}     # ldr x0, [x0]; ret


def test_execute_unmaps_its_emulator(monkeypatch):
    made = []
    real = replay.uc.Uc

    def counting(*a, **k):
        mu = real(*a, **k)
        made.append(mu)
        return mu

    monkeypatch.setattr(replay.uc, "Uc", counting)
    gc.disable()
    try:
        for arch, code in CODE.items():
            for seed in range(3):
                sc = replay.random_scenario(arch, random.Random(seed))
                run = replay.execute(arch, [(0x200000, code)], 0x200000, sc, {}, set())
                assert run.error is None, run.error
    finally:
        gc.enable()
    assert len(made) == 6
    assert all(not list(mu.mem_regions()) for mu in made)


def test_a_run_that_raises_still_unmaps(monkeypatch):
    made = []
    real = replay.uc.Uc

    def counting(*a, **k):
        mu = real(*a, **k)
        made.append(mu)
        return mu

    def boom(*a, **k):
        raise RuntimeError("boom")

    monkeypatch.setattr(replay.uc, "Uc", counting)
    monkeypatch.setattr(replay, "exc_flags", boom)
    sc = replay.random_scenario(X86_64, random.Random(1))
    try:
        replay.execute(X86_64, [(0x200000, CODE[X86_64])], 0x200000, sc, {}, set())
    except RuntimeError:
        pass
    else:
        raise AssertionError("the run did not raise")
    assert made and all(not list(mu.mem_regions()) for mu in made)
