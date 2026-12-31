"""replay.execute's engines give the same Run: "old" (a Unicorn region per page), "vtlb" (the virtual TLB over one
pool, replay._VtlbUc) and "auto" (old, then vtlb past VTLB_AFTER_PAGES pages). Random testing decides TESTED
verdicts from a Run, so every field is compared, on scenarios that reach each thing the second engine does itself
or hands back to the first: calls, loops over scattered pages, the page cap, the top page, addresses above 2^52,
a store to read-only memory, jumps out of the code, accesses crossing a page."""

from __future__ import annotations

import collections
import dataclasses
import random

import pytest

from drdoom import replay
from drdoom.arch import X86_64
from drdoom.symex import Signature
from tests.helpers import _pair, original
from tests.test_replay_model import CALL_H, RO, H
from tests.test_replay_model import pair as asm_pair

CAP = 64            # MAX_RUN_PAGES for most runs here: the old engine takes seconds per run at the real cap
TOP, HIGH = 2**64 - 16, 1 << 52


def _fields(run: replay.Run, sc: replay.Scenario) -> dict:
    out = {f.name: getattr(run, f.name) for f in dataclasses.fields(run) if f.name != "base_at"}
    where = sorted(set(run.final) | set(run.writes))[:64]
    out["base_at"] = [run.base_at(run.ncalls, b) for b in where]
    out["call results"] = (list(sc.call_results), list(sc.call_results_hi))
    return out


@pytest.fixture
def engines(monkeypatch):
    """compare(pair, scenario factory, count_visits): both versions on each engine, field by field. The counter
    says which engine finished each execute()."""
    used = collections.Counter()
    real = replay._execute

    def spy(*args, **kw):
        run = real(*args, **kw)
        used[kw["_engine"]] += 1
        return run

    monkeypatch.setattr(replay, "_execute", spy)
    monkeypatch.setattr(replay, "VTLB_AFTER_PAGES", 6)

    def compare(pair, make, count_visits=False) -> list[replay.Run]:
        got = {}
        for engine in ("old", "vtlb", "auto"):
            monkeypatch.setattr(replay, "ENGINE", engine)
            sc = make()
            ra, rb = pair._runs(sc, count_visits)
            got[engine] = (ra, rb, _fields(ra, sc), _fields(rb, sc), pair._compare(sc, ra, rb),
                           replay.inconclusive_reason(ra, rb))
        for engine in ("vtlb", "auto"):
            for side, name in ((2, "original"), (3, "recompiled")):
                for field, value in got["old"][side].items():
                    assert got[engine][side][field] == value, (engine, name, field)
            assert got[engine][4:] == got["old"][4:], engine
        return list(got["old"][:2])

    compare.used = used
    return compare


def _scenario(arch, seed, regs=None, small=False):
    def make():
        sc = replay.random_scenario(arch, random.Random(seed), small=small)
        if regs:
            sc.sampler = None       # it draws registers from the code inside execute(), over the ones set here
            sc.regs.update(regs)
        return sc
    return make


# ------------------------------------------------------------------ hand-written x86-64

# Call h on each pointer of an array (re-read after every call), storing through it first.
WALK = f"""
  push rbx
  push r12
  push r13
  mov rbx, rdi
  mov r12, rsi
  mov r13, rdx
next:
  test r12, r12
  je done
  mov rdi, [rbx]
  mov byte ptr [rdi], 1
{CALL_H}
  add rbx, 0x1008
  dec r12
  jmp next
done:
"""
END = "  pop r13\n  pop r12\n  pop rbx\n  ret\n"
TAILS = {
    "return": END,
    "load": "  mov rax, [r13]\n" + END,
    "store": "  mov qword ptr [r13], 7\n" + END,
    "rmw": "  add qword ptr [r13], 7\n" + END,
    "push": "  mov rcx, rsp\n  mov rsp, r13\n  push rcx\n  pop rsp\n" + END,
    "rep": "  mov rdi, r13\n  mov rcx, 3000\n  mov al, 5\n  rep stosq\n" + END,
    "rostore": f"  mov byte ptr [{RO:#x}], 1\n" + END,
    "jump": "  jmp r13\n",
    "tailcall": f"  pop r13\n  pop r12\n  pop rbx\n  movabs rax, {H:#x}\n  jmp rax\n",
    "divide": "  xor ecx, ecx\n  div rcx\n" + END,
    # One instruction, many byte stores: the old engine goes on with them after one is refused or stops the run.
    "maskmov": "  pcmpeqb xmm1, xmm1\n  mov rdi, r13\n  maskmovdqu xmm1, xmm1\n" + END,
}


def _walk(tail: str):
    text = WALK + TAILS[tail]
    return asm_pair(text, text, Signature(8, [8, 8, 8]), {H: Signature(8, [8])},
                    rodata=[(RO, bytes(16)), (H, bytes(16))])      # H: mapped, as a callee in a binary is


ADDRESSES = [0x2000_0000_0ffc, TOP, TOP - 0x2000, HIGH + 0x40, HIGH + 0x2000_0000_0000, 0x0000_0000_0040_0000,
             0xFFFF_FFFF_FFFF_FFFD, (1 << 52) - 8, 0x7000_0000_0000, RO, RO - 8, 0]


@pytest.mark.parametrize("tail", sorted(TAILS))
def test_x86_walk(engines, monkeypatch, tail):
    monkeypatch.setattr(replay, "MAX_RUN_PAGES", CAP)
    p = _walk(tail)
    rng = random.Random(tail)
    for i in range(12):
        regs = {"RSI": rng.choice([0, 3, 12, 40, CAP + 20]), "RDI": replay.HEAP + rng.randrange(1 << 20),
                "RDX": ADDRESSES[i % len(ADDRESSES)]}
        engines(p, _scenario(X86_64, f"{tail}{i}", regs, small=i % 3 == 0), count_visits=i % 2 == 0)
    assert engines.used["vtlb"] >= 6, engines.used


# Strided loads and stores (stride and start in registers, so some cross pages): no calls.
STRIDE = """
  xor eax, eax
next:
  test rsi, rsi
  je done
  add rax, [rdi]
  mov [rdi + 8], rax
  add rdi, rdx
  dec rsi
  jmp next
done:
  ret
"""


def test_x86_strides_and_the_page_cap(engines, monkeypatch):
    p = asm_pair(STRIDE, STRIDE, Signature(8, [8, 8, 8]))
    monkeypatch.setattr(replay, "MAX_RUN_PAGES", CAP)
    hit = 0
    for i, (start, stride, n) in enumerate([
            (0, 0x1000, CAP + 9), (0, 0x1000, CAP - 2), (8, 0x3000, CAP + 1), (0xff4, 0x1000, 20),
            (0xffc, 0x2000, 20), (0xff8, 0x1000, CAP + 9), (0, 0x10_0000_0000_0008, 20),
            (0, -0x1000 & (2**64 - 1), 20)]):
        regs = {"RDI": replay.HEAP + start, "RDX": stride, "RSI": n}
        hit += engines(p, _scenario(X86_64, f"stride{i}", regs), count_visits=True)[0].page_capped
    assert hit >= 3


def test_x86_the_real_page_cap(engines):
    """One run at MAX_RUN_PAGES as it is."""
    text = ("  xor eax, eax\nnext:\n  mov [rdi], rsi\n  add rdi, 0x1000\n  dec rsi\n  jne next\n  ret\n")
    p = asm_pair(text, text, Signature(8, [8, 8]))
    ra, _ = engines(p, _scenario(X86_64, "cap", {"RDI": replay.HEAP, "RSI": replay.MAX_RUN_PAGES + 5}))
    assert ra.page_capped and ra.demand_pages == replay.MAX_RUN_PAGES
    assert engines.used["vtlb"] >= 4, engines.used


def test_x86_refused_in_the_middle_of_an_instruction(engines, monkeypatch):
    """maskmovdqu at the page cap, its 16 byte stores starting just below a new page."""
    text = ("  pcmpeqb xmm1, xmm1\nnext:\n  mov byte ptr [rdi], 1\n  add rdi, 0x1000\n  dec rsi\n  jne next\n"
            "  mov rdi, rdx\n  maskmovdqu xmm1, xmm1\n  ret\n")
    p = asm_pair(text, text, Signature(8, [8, 8, 8]))
    monkeypatch.setattr(replay, "MAX_RUN_PAGES", CAP)
    for i, (n, at) in enumerate([(CAP, 0x3000_0000_0ff8), (CAP - 1, 0x3000_0000_0ff8), (CAP, replay.HEAP + 0xff8),
                                 (20, TOP - 8)]):
        engines(p, _scenario(X86_64, f"mask{i}", {"RDI": replay.HEAP, "RSI": n, "RDX": at}))


# ------------------------------------------------------------------ compiled C, both architectures

C = r"""
typedef unsigned long u64;
struct entry { void *name; unsigned char rest[0x60]; };
struct header { void *buf; u64 a, b; struct entry *entries; u64 count; };
__attribute__((noinline)) void myfree(void *p) { __asm__ volatile("" :: "r"(p) : "memory"); }
void f(struct header *h, u64 *out, long n) {
    for (long i = 0; i < n; i++) myfree(h->entries[i].name);
    for (long i = 0; i < n; i++) out[i * 513] = h->entries[i].rest[0];
    myfree(h->entries);
}
"""
REC = C.replace("__attribute__((noinline)) void myfree(void *p) { __asm__ volatile(\"\" :: \"r\"(p) : \"memory\"); }",
                "void myfree(void *p);")
COPY = r"""
typedef struct { unsigned long w[8]; } block;
void f(block *d, const block *s, long n) { for (long i = 0; i < n; i++) d[i * 37] = s[i * 37]; }
"""


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
@pytest.mark.parametrize("source", ["free", "copy"])
def test_compiled_loops(engines, monkeypatch, target, source):
    monkeypatch.setattr(replay, "MAX_RUN_PAGES", CAP)
    img = original(C if source == "free" else COPY, target)
    if source == "free":
        p = _pair(img, "f", REC, Signature(0, [8, 8, 8]), {img.symbols["myfree"]: Signature(0, [8])}, ["myfree"])
    else:
        p = _pair(img, "f", COPY, Signature(0, [8, 8, 8]), {}, [])
    arch = img.arch
    a, b, c = arch.arg_regs[:3]
    for i, n in enumerate([0, 2, 9, 30, 70, CAP + 9, 5, 12]):
        regs = {a: replay.HEAP + 0xfd0 * (i % 2), b: replay.HEAP + 0x40_0000 + 4 * i, c: n}
        if i == 6:
            regs[b] = TOP - 0x40
        if i == 7:
            regs[a] = HIGH + 0x1234
        engines(p, _scenario(arch, f"{source}{i}", regs, small=i % 3 == 0), count_visits=i % 2 == 0)
    assert engines.used["vtlb"] >= 6, engines.used


READONLY = r"""
const long table[4] = {1, 2, 3, 4};
void f(long *p, long *q, long n) {
    for (long i = 0; i < n; i++) p[i * 512 + i] = q[i * 513];
    *q = n;
}
long g(void) { return table[0]; }
"""


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_compiled_readonly_and_top_page(engines, monkeypatch, target):
    monkeypatch.setattr(replay, "MAX_RUN_PAGES", CAP)
    img = original(READONLY, target)
    p = _pair(img, "f", "void f(long *p, long *q, long n) { for (long i = 0; i < n; i++) p[i * 512 + i] = q[i * 513];"
                        " *q = n; }", Signature(0, [8, 8, 8]), {}, [])
    a, b, c = img.arch.arg_regs[:3]
    for i, (dst, src, n) in enumerate([(replay.HEAP, img.symbols["table"], 30), (img.symbols["table"], replay.HEAP, 9),
                                       (replay.HEAP, TOP - 0x40, 20), (TOP - 0x9000, replay.HEAP, 30),
                                       (replay.HEAP + 0xffd, HIGH + 0x40, 40)]):
        engines(p, _scenario(img.arch, f"ro{i}", {a: dst, b: src, c: n}))


@pytest.mark.parametrize("target", ["x86_64-elf", "aarch64-elf"])
def test_random_scenarios(engines, monkeypatch, target):
    """Registers as random testing draws them."""
    monkeypatch.setattr(replay, "MAX_RUN_PAGES", CAP)
    img = original(C, target)
    p = _pair(img, "f", REC, Signature(0, [8, 8, 8]), {img.symbols["myfree"]: Signature(0, [8])}, ["myfree"])
    rng = random.Random(target)
    for i in range(12):
        engines(p, _scenario(img.arch, f"r{i}", {img.arch.arg_regs[2]: rng.randrange(60)} if i % 2 else None,
                             small=i % 4 == 0))
