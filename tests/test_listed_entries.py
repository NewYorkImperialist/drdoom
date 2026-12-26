"""Tail calls to a function that only Ghidra's function list shows (coverage gap G1, zlib pilot).

In a stripped binary a one-instruction wrapper (adler32: `mov edx, edx; jmp adler32_z`) jumps to code no symbol
names. Such a target had to be proven independent of what its jumper left (borrow_ni FULL), which a function with
loops never is, so the tail call was refused and random testing too. Now the entry of a function in the session's
function list (Ghidra's analysis) that lies in no other function's body counts as a function entry
(verify.Pair._listed_entry): the refuter runs, and where it can't decide the proof rests on A17, with a line and a
label saying that only Ghidra's analysis makes the target a function entry (equiv.A17_LISTED).

Guards: Ghidra may list a cold part as a function of its own, so the refuter must still refuse a listed target
that uses what its jumper left; a target inside another listed function's body (where Ghidra puts a cold part it
reaches from its parent) is still checked as code with no symbol; a symbol at the address (a split part's name)
still decides; and a listed target the refuter can't settle is never plain PROVEN.
"""

from __future__ import annotations

import pytest

from drdoom import build, contract, equiv, pipeline, verify
from drdoom.symex import Signature as S
from tests.helpers import original
from tests.test_stripped_cold import BUSY, FLAGS, PASS_ON, RED_ZONE, REC, REC_FLAGS, RETURN_PARENTS, _x86, stripped


def _prove(src: str, target: str, rec_c: str, callee: str, listed, sig=S(4, [4]), callee_sig=S(4, [4])):
    """Prove f of the stripped build of `src` against `rec_c`, with `listed(addrs, full)` as the session's
    function list (addrs: the unstripped build's symbol addresses)."""
    img, full, addrs = stripped(src, target, callee, "f")
    a, code = full.function_bytes("f")
    fun = f"FUN_{addrs[callee]:x}"
    rec = build.recompile(rec_c.replace(callee, fun), "f", img.arch, {fun: addrs[callee]},
                          base=build.recompile_base(img), abi=contract.abi_of(img))
    sigs = {addrs[callee]: callee_sig} if callee_sig is not None else {}
    return verify.Pair(img, a, code, rec, sig, sigs, "f", listed=listed(addrs, full)).prove()


def _own(*names):
    """Each named function listed with its own body (as the unstripped build's symbols give it)."""
    def listed(addrs, full):
        out = {}
        for n in names:
            fn = full.functions[n]
            out[fn.addr] = (f"FUN_{fn.addr:x}", ((fn.addr, fn.addr + fn.size),))
        return out
    return listed


REC_BUSY = "int h(int);\nint f(int x) { return h(x + 3); }\n"


@pytest.mark.parametrize("target", ["x86_64-elf", pytest.param("aarch64-elf", marks=pytest.mark.slow)])
def test_tail_call_to_a_listed_function_rests_on_a17_with_ghidras_word(target):
    r = _prove(BUSY, target, REC_BUSY, "h", _own("h", "f", "report"))
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)
    assert len(r.tail_assumed) == 1, r.tail_assumed
    line = r.tail_assumed[0]
    assert line.startswith("FUN_") and equiv.A17_LISTED in line, line
    assert r.relaxed == [equiv.tail_entry_label(r.tail_assumed)], r.relaxed
    assert "as only Ghidra's analysis says" in r.relaxed[0] and "(assumption A17)" in r.relaxed[0], r.relaxed
    head = [ln for ln in r.smt2.splitlines() if ln.startswith(";")]
    assert f"; tail call to a function entry (A17): {line}" in head, head


def test_without_the_list_the_same_target_is_refused():
    r = _prove(BUSY, "x86_64-elf", REC_BUSY, "h", lambda addrs, full: {})
    assert r.verdict == equiv.UNSUPPORTED and "could not follow" in r.reason, (r.verdict, r.reason)


# ------------------------------------------------------------------ guards

COLD_CASES = [
    (PASS_ON["x86_64-elf"], REC, "RAX"),
    (RETURN_PARENTS, REC, "RAX"),
    (FLAGS["x86_64-elf"], REC_FLAGS, "ZF"),
    (RED_ZONE, REC, "dead stack"),
]


@pytest.mark.parametrize("src,rec,why", COLD_CASES, ids=["pass-on", "return-rax", "flags", "red-zone"])
def test_a_listed_cold_part_that_uses_its_jumpers_state_is_still_refused(src, rec, why):
    """Ghidra lists the cold part as a function of its own (FUN_<address>): the refuter still sees it use what
    f left, so the tail call is refused, never taken under A17."""
    r = _prove(src, "x86_64-elf", rec, "f_cold", _own("f_cold", "f", "report"))
    assert r.verdict == equiv.UNSUPPORTED and "tail call" in r.reason and why in r.reason, (r.verdict, r.reason)


LOOPING_COLD = _x86(" mov eax, edi\\n1:\\n add eax, edi\\n dec edi\\n jnz 1b\\n ret\\n",
                    " test edi, edi\\n js f.cold\\n lea eax, [rdi+rdi*2]\\n ret\\n")


def test_a_cold_part_inside_its_parents_listed_body_is_no_entry():
    """Ghidra puts a cold part it reaches from its parent in the parent's body: even if it is also listed as an
    entry, it lies inside another function, so it is code with no symbol, which must be proven (and a loop
    can't be)."""
    def listed(addrs, full):
        f, c = full.functions["f"], full.functions["f.cold"]
        return {f.addr: ("FUN_f", ((f.addr, f.addr + f.size), (c.addr, c.addr + c.size))),
                c.addr: ("FUN_c", ((c.addr, c.addr + c.size),))}
    r = _prove(LOOPING_COLD, "x86_64-elf", REC, "f_cold", listed)
    assert r.verdict == equiv.UNSUPPORTED and "could not follow" in r.reason, (r.verdict, r.reason)


# The cold part reads R11 (its jumper's) only on the loop's fourth trip, past the refuter's loop bound.
DEEP_COLD = _x86(" xor eax, eax\\n xor ecx, ecx\\n1:\\n cmp ecx, 3\\n jne 2f\\n add eax, r11d\\n2:\\n inc eax\\n"
                 " inc ecx\\n cmp ecx, edi\\n jl 1b\\n ret\\n",
                 " mov r11d, 7\\n test edi, edi\\n js f.cold\\n lea eax, [rdi+rdi*2]\\n ret\\n")


def test_a_listed_cold_part_the_refuter_cannot_settle_is_never_plain_proven():
    """The residual risk of trusting Ghidra's list: a cold part whose use of its jumper's state lies past what
    the refuter explores. It is taken under A17, so the verdict says it rests on that and on Ghidra's word that
    the target is a function entry; it is never a plain PROVEN."""
    r = _prove(DEEP_COLD, "x86_64-elf", REC, "f_cold", _own("f_cold", "f", "report"))
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)          # the refuter does not get that far
    assert r.relaxed and "as only Ghidra's analysis says" in r.relaxed[0], r.relaxed
    assert any(a.startswith("A17.") for a in r.assumptions), r.assumptions


def test_a_symbol_at_the_address_decides_over_the_list():
    """Unstripped, the cold part has its .cold name: refused by name, whatever Ghidra's list says."""
    img = original(LOOPING_COLD, "x86_64-elf")
    c = img.functions["f.cold"]
    rec = build.recompile(REC, "f", img.arch, {"f_cold": img.symbols["f_cold"]}, base=build.recompile_base(img))
    a, code = img.function_bytes("f")
    p = verify.Pair(img, a, code, rec, S(4, [4]), {c.addr: S(4, [4])}, "f",
                    listed={c.addr: ("FUN_c", ((c.addr, c.addr + c.size),))})
    assert p._function_entry(c.addr) == ""
    r = p.prove()
    assert r.verdict == equiv.UNSUPPORTED and "cold part" in r.reason, (r.verdict, r.reason)


def test_listed_size_spans_alignment_gaps_but_stops_at_the_next_function():
    img, full, addrs = stripped(BUSY, "x86_64-elf", "h", "f")
    h = addrs["h"]
    rec = build.recompile(REC_BUSY.replace("h", "FUN_h"), "f", img.arch, {"FUN_h": h}, base=build.recompile_base(img))
    a, code = full.function_bytes("f")
    p = verify.Pair(img, a, code, rec, S(4, [4]), {}, "f",
                    listed={h: ("FUN_h", ((h, h + 4), (h + 8, h + 20), (h + 0x100, h + 0x120))),
                            h + 0x40: ("FUN_next", ((h + 0x40, h + 0x60),))})
    assert p._function_entry(h) == "FUN_h"
    assert p._listed_size(h) == 20                       # the far range lies past FUN_next's entry
    assert p._function_entry(h + 8) == ""                # inside FUN_h's body: no entry


def test_listed_functions_leaves_out_import_stubs():
    from types import SimpleNamespace as NS
    funcs = {0x10: NS(name="FUN_10", body=[(0x10, 0x20)], is_external=False),
             0x30: NS(name="puts", body=[(0x30, 0x36)], is_external=True)}
    assert pipeline.listed_functions(funcs) == {0x10: ("FUN_10", ((0x10, 0x20),))}


def test_label_and_recheck_pair_up_for_a_listed_target():
    from tests.test_certificate_hardening import recheck
    line = f"FUN_2034c0 at 0x2034c0 (1068 bytes, sha256 ab{equiv.A17_LISTED}): the check was not conclusive (x)"
    label = equiv.tail_entry_label([line])
    assert label.endswith("(no symbol names it: a part split off a function would not be one)"), label
    h = recheck.Header(assumes=[equiv.a17_assumes_line(line)])
    assert not recheck.label_problems([label], h), recheck.label_problems([label], h)
