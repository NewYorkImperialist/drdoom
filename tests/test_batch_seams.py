"""Wrong PROVEN found where the noreturn and x86-literals branches meet (spike/patches/burn/batch-seams-review.md).

F1: the literal-address check read only a function's main part, while the prover runs its cold parts too, so a
number that only the cold part computes was not compared with the symbol the recovered C names.
F2: the tail-jump target check (symex.borrowed_state) took only STORE ops as stores; x86 `mov [rip+g], eax`
lifts to a COPY into ram, so a target that stores a leftover register into a global was not refused."""
from pathlib import Path

from drdoom import binfmt, build, contract, pipeline, verify
from drdoom.arch import X86_64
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


def _link(asm: str, work: Path, pie: bool) -> binfmt.Image:
    work.mkdir(parents=True, exist_ok=True)
    (work / "fn.s").write_text(asm)
    build._run([build.clang(), f"--target={X86_64.clang_target_elf}", "-c", "-o", str(work / "fn.o"),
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
