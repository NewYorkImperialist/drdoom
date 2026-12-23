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
    # p = -155 puts every field in the last virtual page, which Unicorn can't serve (UC_ERR_MAP).
    run = _x86(MOVE, 2**64 - 155)
    assert run.error is not None and "UC_ERR_MAP" in run.error
    assert run.emulator_limit is not None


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
