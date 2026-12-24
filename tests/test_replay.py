"""Concrete runs (replay.execute / compare) on hand-made code and scenarios, no compiler needed."""

from drdoom import replay
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Signature

CODE = 0x20_0000
SP = 0x7100_0000_0008                      # x86 entry: 16-byte aligned stack minus the return address


def _x86(code: bytes, rdi: int, rsi: int = 1, rdx: int = 2) -> replay.Run:
    # mem() = 0 puts return address 0 on the stack, so the run returns to RET_SENTINEL.
    sc = replay.Scenario({"RSP": SP, "RDI": rdi, "RSI": rsi, "RDX": rdx}, lambda a: 0, [])
    return replay.execute(X86_64, [(CODE, code)], CODE, sc, {}, set(),
                          protect=[(CODE, CODE + len(code))], fixed=[(CODE, CODE + len(code))])


# void move_point(struct point *p, int dx, int dy) without the flags update:
# add [rdi+4], edx; add [rdi], esi; ret
MOVE = bytes.fromhex("015704" "0137" "c3")


def _compare(a: replay.Run, b: replay.Run) -> list[str]:
    return replay.compare(X86_64, Signature(0, [8, 4, 4]), SP, a, b, lambda x: 0, lambda x: 0)


def test_x86_top_page_is_an_emulator_limit():
    # p = -155 puts every field in the last virtual page, which Unicorn can't serve (replay.TOP_PAGE): the
    # unmapped-memory hook leaves it unmapped and the run stops there, inconclusive.
    run = _x86(MOVE, 2**64 - 155)
    assert run.error is not None and "UNMAPPED" in run.error
    assert run.limit_kind == replay.LIMIT_TOP_PAGE


def test_one_version_failing_on_the_top_page_is_not_a_difference():
    # The flaky failure in test_verdicts_hold_up_concretely[x86_64-elf-move_point]: Unicorn very rarely
    # lets the original finish on the top page while the recompiled version, same instructions, faults.
    # Reproduced directly: a finished run against a top-page run is inconclusive, not a difference.
    finished = _x86(MOVE, 0x1000_0000_0000)
    assert finished.error is None and finished.emulator_limit is None
    top = _x86(MOVE, 2**64 - 155)
    assert _compare(finished, top) == []
    assert _compare(top, finished) == []
    assert not replay.conclusive(finished, top)


def test_real_faults_still_count():
    finished = _x86(MOVE, 0x1000_0000_0000)
    for code in (bytes.fromhex("0f0b"),        # ud2: invalid instruction
                 bytes.fromhex("ebfe")):       # jmp to itself: hits the instruction limit
        bad = _x86(code, 0x1000_0000_0000)
        assert bad.error is not None and bad.emulator_limit is None
        assert replay.conclusive(finished, bad)
        diffs = _compare(finished, bad)
        assert diffs and diffs[0].startswith("one version faulted")


def test_access_wrapping_past_the_top_of_memory():
    # ldr w0, [x0]; ret with x0 = 2^64 - 2: the load's last two bytes are at addresses 0 and 1, on a
    # page that is already mapped (a Mach-O dylib's image starts at 0). The unmapped-memory hook used to
    # compute that page as 2^64, fail to map it, and stop the run.
    code = (0xB9400000).to_bytes(4, "little") + (0xD65F03C0).to_bytes(4, "little")

    def mem(a: int) -> int:
        return {2**64 - 2: 0x11, 2**64 - 1: 0x22, 0: 0x33, 1: 0x44}.get(a, 0)
    sc = replay.Scenario({"sp": 0x7100_0000_0000, "x0": 2**64 - 2, "x30": 0}, mem, [])
    run = replay.execute(AARCH64, [(0, bytes(16)), (CODE, code)], CODE, sc, {}, set(),
                         protect=[(CODE, CODE + 8)], fixed=[(CODE, CODE + 8)])
    assert run.error is None, run.error
    assert run.regs["x0"] == 0x44332211


# str w1, [x0]; ldr w0, [x0]; ret
STORE_A64 = b"".join(w.to_bytes(4, "little") for w in (0xB9000001, 0xB9400000, 0xD65F03C0))


def _a64_top_store() -> replay.Run:
    sc = replay.Scenario({"sp": 0x7100_0000_0000, "x0": 2**64 - 0xA0, "x1": 0x1234_5678, "x30": 0},
                         lambda a: 0, [])
    return replay.execute(AARCH64, [(CODE, STORE_A64)], CODE, sc, {}, set(),
                          protect=[(CODE, CODE + 12)], fixed=[(CODE, CODE + 12)])


def test_arm64_store_to_the_top_page_is_stored():
    """A store to the last page of memory (p[-k] with p = 0), read back. Unicorn's empty TLB entries alias that
    page, so when the unmapped-memory hook mapped it the store went to the unassigned region: the run finished,
    conclusive, with the bytes never stored (replay.TOP_PAGE). The page is now mapped between runs."""
    run = _a64_top_store()
    assert run.error is None and run.emulator_limit is None, (run.error, run.emulator_limit)
    assert run.regs["x0"] == 0x1234_5678
    assert run.writes == {2**64 - 0xA0 + i: b for i, b in enumerate((0x78, 0x56, 0x34, 0x12))}


def test_top_page_stores_survive_a_tlb_resize():
    """The full-suite segfault in test_outparams (replay.TOP_PAGE): when 100 ms of wall-clock time have passed
    in a TLB's window, QEMU frees and reallocates the TLB at the flush that a mem_map in the hook makes, and the
    store helper went on with the freed arrays (SIGSEGV in io_writex). A loaded machine gets there by itself;
    the child sleeps before each mem_map to get there every time. It runs in a child because the bug kills the
    process."""
    import subprocess
    import sys
    import textwrap
    child = textwrap.dedent("""
        import time
        import unicorn
        from tests import test_replay as T
        map_ = unicorn.Uc.mem_map
        def slow_map(self, *a, **k):
            time.sleep(0.12)
            return map_(self, *a, **k)
        unicorn.Uc.mem_map = slow_map
        for _ in range(2):
            T._a64_top_store()
            T._x86(T.MOVE, 2**64 - 155)
        print("survived")
    """)
    r = subprocess.run([sys.executable, "-c", child], capture_output=True, text=True, timeout=120)
    assert r.returncode == 0 and "survived" in r.stdout, (r.returncode, r.stderr[-2000:])


def test_x86_pinned_bytes_above_52_bits_make_the_run_inconclusive():
    """Unicorn's x86-64 CPU cuts addresses to 52 bits, so pinned counterexample bytes written at a higher
    address are never read back: the run must say it can't be trusted rather than report wrong values as
    conclusive (mutation test, spike/mutation/replay_high_addr.py)."""
    from drdoom.arch import X86_64
    code, load, value = 0x400000, bytes.fromhex("488b07c3"), 0x1122334455667788   # mov rax, [rdi]; ret
    sp, ret = 0x7800_0000_FD00, (0x5000_0000_0000).to_bytes(8, "little")
    for addr, trusted in ((replay.HEAP + 0x100, True), (0x000F_0000_0000_0100, True),
                          (0xFFFF_FFFF_FFFF_8100, False), (0x0010_0000_0000_0100, False)):
        regs = {r: 0 for r in X86_64.seeded}
        regs.update(RSP=sp, RDI=addr)
        pinned = {addr + i: b for i, b in enumerate(value.to_bytes(8, "little"))}
        mem = lambda a, _p=pinned: ret[a - sp] if sp <= a < sp + 8 else _p.get(a, 0)  # noqa: E731
        sc = replay.Scenario(regs, mem, [], overrides=pinned)
        run = replay.execute(X86_64, [(code, load)], code, sc, {}, set(), fixed=[(code, code + len(load))])
        if trusted:
            assert run.emulator_limit is None and run.regs["RAX"] == value
        else:
            assert run.emulator_limit is not None, hex(addr)
