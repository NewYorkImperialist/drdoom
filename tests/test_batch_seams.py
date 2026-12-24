"""Wrong PROVEN found where the noreturn and x86-literals branches meet (spike/patches/burn/batch-seams-review.md).

F1: the literal-address check read only a function's main part, while the prover runs its cold parts too, so a
number that only the cold part computes was not compared with the symbol the recovered C names.
F2: the tail-jump target check (symex.borrowed_state) took only STORE ops as stores; x86 `mov [rip+g], eax`
lifts to a COPY into ram, so a target that stores a leftover register into a global was not refused."""
import dataclasses
import random
from pathlib import Path

import pytest

from drdoom import binfmt, build, contract, pipeline, verify
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Signature

DATA = """
.data
.globl err_code
.type err_code,@object
err_code: .long 0
.size err_code, 4
"""

COLD = """
.text
.globl f
.type f,@function
f:  testl %edi, %edi
    js f.cold
    leal 1(%rdi), %eax
    retq
.size f, .-f
.type f.cold,@function
f.cold:
    movl ${addr:#x}, %eax
    retq
.size f.cold, .-f.cold
""" + DATA

FRAG = """
.text
.globl f
.type f,@function
f:  movl $5, %eax
    testl %edi, %edi
    js frag
    leal 1(%rdi), %eax
    retq
.size f, .-f
frag:
    movl %eax, err_code(%rip)
    movl $7, %eax
    retq
""" + DATA


def _link(asm: str, work: Path, pie: bool, arch=X86_64) -> binfmt.Image:
    work.mkdir(parents=True, exist_ok=True)
    (work / "fn.s").write_text(asm)
    build._run([build.clang(), f"--target={arch.clang_target_elf}", "-c", "-o", str(work / "fn.o"),
                str(work / "fn.s")], "compile", workdir=work, read=(work / "fn.s",))
    build._run([build.tool("ld.lld"), "-pie" if pie else "--no-pie", "--entry=0", "-o", str(work / "orig.elf"),
                str(work / "fn.o")], "link", workdir=work)
    return binfmt.load(work / "orig.elf")


def test_f1_number_in_cold_part_is_checked_as_an_address(tmp_path):
    img = _link(COLD.format(addr=0x1000), tmp_path / "a", pie=True)
    addr = img.symbols["err_code"]
    img = _link(COLD.format(addr=addr), tmp_path / "b", pie=True)
    assert img.symbols["err_code"] == addr
    c = "extern int err_code;\nint f(int x) { if (x < 0) return (int)(long)&err_code; return x + 1; }\n"
    rec = build.recompile(c, "f", img.arch, {"err_code": addr}, base=build.recompile_base(img),
                          abi=contract.abi_of(img), workdir=tmp_path / "rec")
    entry, code = img.function_bytes("f")
    assert pipeline._cold_parts(img, entry), "f.cold should be found as f's cold part"
    assert pipeline.address_literal_problems(img, entry, code, c, rec)


def test_f2_jump_target_storing_a_leftover_to_a_global_is_refused(tmp_path):
    img = _link(FRAG, tmp_path / "o", pie=False)
    entry, code = img.function_bytes("f")
    frag = entry + len(code)
    c = "extern int err_code;\nextern int FRAG(int);\nint f(int x) { if (x < 0) return FRAG(x); return x + 1; }\n"
    rec = build.recompile(c, "f", img.arch, {"err_code": img.symbols["err_code"], "FRAG": frag},
                          base=build.recompile_base(img), abi=contract.abi_of(img), workdir=tmp_path / "rec")
    res = verify.Pair(img, entry, code, rec, Signature(4, [4]), {}, "f").prove()
    assert res.verdict != "PROVEN", res.reason


# F3: the prover refuses the jump to `frag` (it stores RAX, which f left there, through the pointer), so the
# pipeline falls back to random testing. The runs modelled `frag` as a callee, as the prover would not, and
# never ran it, so recovered C that calls it agreed on every run (200/200) though on hardware it stores junk.
FRAG_PTR = FRAG.replace("movl %eax, err_code(%rip)", "movl %eax, (%rsi)")
PTR_SIG = Signature(4, [4, 8])


def _frag_pair(tmp_path, c: str) -> verify.Pair:
    img = _link(FRAG_PTR, tmp_path / "o", pie=False)
    entry, code = img.function_bytes("f")
    rec = build.recompile(c, "f", img.arch, {"FRAG": entry + len(code)}, base=build.recompile_base(img),
                          abi=contract.abi_of(img), workdir=tmp_path / "rec")
    return verify.Pair(img, entry, code, rec, PTR_SIG, {}, "f")


def test_f3_runs_reaching_a_refused_jump_target_rule_out_tested(tmp_path):
    from drdoom import replay
    pair = _frag_pair(tmp_path, "extern int FRAG(int, int *);\n"
                                "int f(int x, int *p) { if (x < 0) return FRAG(x, p); return x + 1; }\n")
    res = pair.prove()
    assert res.verdict == "UNSUPPORTED" and "not a C function" in res.reason, (res.verdict, res.reason)
    rep = pair.fuzz(200)
    assert rep.ok, rep.failure
    dropped = rep.inconclusive.get(replay.LIMIT_REFUSED, 0)
    assert dropped > 0 and rep.conclusive + sum(rep.inconclusive.values()) == rep.runs, rep.to_dict()
    # The dropped runs are those with a negative x, where the original jumps to frag.
    sc = replay.random_scenario(pair.arch, random.Random(1))
    diffs, conclusive = pair.run(dataclasses.replace(sc, regs={**sc.regs, "RDI": 0xFFFFFFFF}, sampler=None))
    assert not diffs and not conclusive
    # Not TESTED (the pipeline's test is FuzzReport.enough), though every other run agrees.
    assert rep.refused == dropped and rep.conclusive >= verify.MIN_CONCLUSIVE and not rep.enough, rep.to_dict()
    assert "reached 0x" in rep.refused_detail and "not a C function" in rep.refused_detail


def test_f3_a_difference_before_the_refused_target_still_counts(tmp_path):
    """Recovered C that does not go to frag where the original does differs (in the calls), as before: a run
    that differs is never dropped for reaching refused code."""
    pair = _frag_pair(tmp_path, "int f(int x, int *p) { if (x < 0) { *p = 6; return 7; } return x + 1; }\n")
    rep = pair.fuzz(200)
    assert not rep.ok


def test_f3_a_difference_after_the_refused_target_is_a_difference(tmp_path, monkeypatch):
    """A run that reaches refused code and then differs is a difference, and a conclusive one, wherever runs
    are judged (replay.refused_reason drops only runs that agree): here both versions go to frag for x < 0
    and the recovered C adds 1 to what it returns."""
    from drdoom import equiv, replay
    pair = _frag_pair(tmp_path, "extern int FRAG(int, int *);\n"
                                "int f(int x, int *p) { if (x < 0) return FRAG(x, p) + 1; return x + 1; }\n")
    sc = replay.random_scenario(pair.arch, random.Random(1))
    sc = dataclasses.replace(sc, regs={**sc.regs, "RDI": 0xFFFFFFFF}, sampler=None)
    diffs, conclusive = pair.run(sc)
    assert diffs and conclusive, (diffs, conclusive)
    # The counterexample path (a prover's counterexample replayed): the difference stands, and is conclusive.
    monkeypatch.setattr(replay, "scenario_from_counterexample", lambda cx: sc)
    rep = pair.replay_report(equiv.Counterexample.__new__(equiv.Counterexample))
    assert rep.diffs and rep.conclusive, rep
    assert not pair.fuzz(200).ok


# Calls to code that is refused only when jumped to (frag uses what its jumper left: x86 eax, arm64 w9): made
# by a real call, the runs model it as a callee as the prover does, and count. Each form of call the return
# address is decoded from (replay.execute's called()) must be seen as one.
CALL_ASM = {
    "x86_64": """
.text
.globl f
.type f,@function
f:  pushq %rax
    {call}
    addl $1, %eax
    popq %rcx
    retq
.size f, .-f
frag:
    movl %eax, (%rsi)
    movl $7, %eax
    retq
.section .rodata
slot: .quad frag
""",
    "aarch64": """
.text
.globl f
.type f,%function
f:  stp x29, x30, [sp, #-16]!
    {call}
    add w0, w0, #1
    ldp x29, x30, [sp], #16
    ret
.size f, .-f
frag:
    str w9, [x1]
    mov w0, #7
    ret
""",
}
CALLS = [("x86_64", "callq frag"), ("x86_64", "leaq frag(%rip), %rax\n    callq *%rax"),
         ("x86_64", "callq *slot(%rip)"), ("aarch64", "bl frag"), ("aarch64", "adr x10, frag\n    blr x10")]


@pytest.mark.parametrize("arch_name,call", CALLS)
def test_a_real_call_to_code_refused_only_as_a_jump_target_counts(tmp_path, arch_name, call):
    from drdoom import replay
    arch = {"x86_64": X86_64, "aarch64": AARCH64}[arch_name]
    img = _link(CALL_ASM[arch_name].replace("{call}", call), tmp_path / "o", pie=False, arch=arch)
    entry, code = img.function_bytes("f")
    frag = entry + len(code)
    rec = build.recompile("extern int FRAG(int, int *);\nint f(int x, int *p) { return FRAG(x, p) + 1; }\n",
                          "f", img.arch, {"FRAG": frag}, base=build.recompile_base(img), abi=contract.abi_of(img),
                          workdir=tmp_path / "rec")
    pair = verify.Pair(img, entry, code, rec, PTR_SIG, {}, "f")
    assert pair.target_refusal(frag, True) and pair.target_refusal(frag, False) is None
    rep = pair.fuzz(60)
    assert rep.ok and not rep.refused and replay.LIMIT_REFUSED not in rep.inconclusive, rep.to_dict()


def test_x86_call_decoding_checks_the_target():
    """replay._x86_call_ends (review R3): a return address counts as a call's only when the call before it went
    to the target, for indirect calls too; what can't be worked out is a jump (safe: it only adds refusals)."""
    from drdoom.replay import _x86_call_ends
    back, target = 0x401000, 0x402000
    regs = {0: target, 3: 0x500000, 4: 0x7FF0, 11: target}       # rax, rbx, rsp (as at the call), r11
    mem = {back + 0x10: target, 0x500008: target, 0x7FF0: target, 0x1000: target, 0x500000 + 2 * 2 + 8: target}

    def ends(code: bytes, tgt: int = target, over: dict | None = None) -> bool:
        r = {**regs, **(over or {})}
        return _x86_call_ends((bytes(15) + code)[-15:], back, tgt, lambda n: r.get(n, 0), mem.get)

    rel = (target - back).to_bytes(4, "little", signed=True)
    assert ends(b"\xe8" + rel) and not ends(b"\xe8" + rel, target + 1)
    assert ends(b"\xff\xd0") and not ends(b"\xff\xd0", target + 4)   # call *%rax: rax holds the target or not
    assert ends(b"\x41\xff\xd3") and not ends(b"\xff\xd3")          # call *%r11 / call *%rbx
    assert ends(b"\xff\x15\x10\x00\x00\x00")                     # call *0x10(%rip)
    assert not ends(b"\xff\x15\x18\x00\x00\x00")                 # a slot holding something else
    assert ends(b"\xff\x53\x08")                                  # call *8(%rbx)
    assert ends(b"\xff\x14\x24")                                  # call *(%rsp)
    assert ends(b"\xff\x14\x25\x00\x10\x00\x00")                 # call *0x1000 (no base, no index)
    assert ends(b"\xff\x54\x43\x08", over={0: 2})                # call *8(%rbx,%rax,2), rax = 2
    assert not ends(b"\xff\x54\x43\x08", over={0: 3})
    assert not ends(b"\x64\xff\x14\x25\x00\x10\x00\x00")         # fs: is not worked out: a jump
    assert not ends(b"\xff\xe0") and not ends(b"\xff\x25\x10\x00\x00\x00")   # jmp *%rax, jmp *0x10(%rip)


# Red team of the attribute checks (spike/patches/burn/attr-redteam.md, finding 1): a Unicode space before `#`
# made a directive that every text check (and clang -E) read as text but the compile ran.
NBSP_INCLUDE = "\u00a0#include <arm_acle.h>\nlong f(long x) { return x + 1; }\n"


def test_unicode_space_before_directive_is_refused_by_scribe_and_build(tmp_path):
    import pytest
    from drdoom import scribe
    from drdoom.arch import AARCH64
    assert scribe.non_ascii_problem(NBSP_INCLUDE)
    assert scribe._literal_problems(NBSP_INCLUDE)
    with pytest.raises(build.BuildError, match="Unicode space"):
        build.recompile(NBSP_INCLUDE, "f", AARCH64, {}, workdir=tmp_path / "rec")


def test_non_ascii_only_in_comments_and_strings_is_allowed():
    from drdoom import scribe
    assert scribe.non_ascii_problem('/* caf\u00e9 */\nconst char *s = "\u00b0C";\n') is None
    assert scribe.non_ascii_problem("int caf\u00e9 = 1;\n")


def test_keyword_attributes_are_refused():
    from drdoom import scribe
    for w in ("__regcall", "__vectorcall", "__stdcall", "__private_extern__", "__arm_streaming_compatible"):
        assert scribe._ATTRIBUTE_WORD.search(scribe._code_text(f"int {w} f(int x);\n")), w
