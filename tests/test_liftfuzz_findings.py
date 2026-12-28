"""Wrong verdicts from instruction-semantics bugs found by fuzzing SLEIGH's lifting against the CPU:
each pair behaves differently on hardware, so equiv.check must not say PROVEN.

`mrs x, nzcv` and `msr nzcv, x0` are refused (system registers, main review 5 F1); rmif and all LSE atomics are
refused (sleigh_fixes); SHR/SHRD's OF, BSF with a memory source and `sbcs wzr, w, wzr` are fixed there. LAHF
and PUSHF/PUSHFQ read AF, which SLEIGH never computes: refused there too.
"""

import pytest

from drdoom import equiv
from drdoom.arch import AARCH64, X86_64
from drdoom.symex import Signature as S

CASES = [
    # `mrs x, nzcv` does not read the N, Z, C, V flags: x0 = 1, x1 = 2 gives 0x80000000 vs 0x20000000.
    ('mrs_nzcv_ignores_flags', AARCH64,
     'cmp x0, x1; mrs x0, nzcv; ret',
     bytes.fromhex('1f0001eb00423bd5c0035fd6'),
     'cmp x1, x0; mrs x0, nzcv; ret',
     bytes.fromhex('3f0000eb00423bd5c0035fd6'),
     S(8, [8, 8])),
    # `msr nzcv, x0` does not change the flags: with x0 = 0 the original returns 0, not 1.
    ('msr_nzcv_does_not_set_flags', AARCH64,
     'cmp x1, x1; msr nzcv, x0; cset w0, eq; ret',
     bytes.fromhex('3f0001eb00421bd5e0179f1ac0035fd6'),
     'mov w0, #1; ret',
     bytes.fromhex('20008052c0035fd6'),
     S(4, [8, 8])),
    # `rmif x0, #0, #2` selects C only, so Z stays 1 and the original returns 1; SLEIGH copies the old N into Z.
    ('rmif_zero_flag', AARCH64,
     'cmp x1, x1; rmif x0, #0, #2; cset w0, eq; ret',
     bytes.fromhex('3f0001eb020400bae0179f1ac0035fd6'),
     'cmp x1, x1; cset w0, mi; ret',
     bytes.fromhex('3f0001ebe0579f1ac0035fd6'),
     S(4, [8, 8])),
    # `ldadd w1, w0, [x2]` must clear bits 63:32 of x0; SLEIGH keeps them.
    ('lse_ldadd_w_upper_half', AARCH64,
     'ldadd w1, w0, [x2]; ret',
     bytes.fromhex('400021b8c0035fd6'),
     'ldr w9, [x2]; add w10, w9, w1; str w10, [x2]; bfxil x0, x9, #0, #32; ret',
     bytes.fromhex('490040b92a01010b4a0000b9207d40b3c0035fd6'),
     S(8, [8, 4, 8])),
    # `casb w0, w1, [x2]` must leave x0 = the zero-extended byte; SLEIGH keeps bits 63:32.
    ('lse_casb_upper_bits', AARCH64,
     'casb w0, w1, [x2]; ret',
     bytes.fromhex('417ca008c0035fd6'),
     'ldrb w9, [x2]; cmp w9, w0, uxtb; b.ne 1f; strb w1, [x2]; 1: bfxil x0, x9, #0, #32; ret',
     bytes.fromhex('490040393f01206b4100005441000039207d40b3c0035fd6'),
     S(8, [8, 4, 8])),
    # SHR by CL=1 sets OF to the top bit of the source (Intel SDM); SLEIGH sets 0.
    ('shr_cl_overflow_flag', X86_64,
     'mov eax, edi; mov ecx, 1; shr eax, cl; seto al; movzx eax, al; ret',
     bytes.fromhex('89f8b901000000d3e80f90c00fb6c0c3'),
     'xor eax, eax; ret',
     bytes.fromhex('31c0c3'),
     S(4, [4])),
    # SHRD by 1 sets OF when the sign changes; SLEIGH sets 0.
    ('shrd_overflow_flag', X86_64,
     'shrd edi, esi, 1; seto al; movzx eax, al; ret',
     bytes.fromhex('0facf7010f90c00fb6c0c3'),
     'xor eax, eax; ret',
     bytes.fromhex('31c0c3'),
     S(4, [4, 4])),
    # BSF of a zero source leaves the destination unchanged (the rule sleigh_fixes applies to register sources); the fix is skipped for memory sources with an address computation, so SLEIGH writes 0.
    ('bsf_memory_zero_source', X86_64,
     'mov dword ptr [rsp-8], 0; mov eax, edi; bsf eax, dword ptr [rsp-8]; ret',
     bytes.fromhex('c74424f80000000089f80fbc4424f8c3'),
     'xor eax, eax; ret',
     bytes.fromhex('31c0c3'),
     S(4, [4])),
    # `rmif` rotates the register right; SLEIGH shifts, so bits that wrap round are lost (C must be bit 0 of x0).
    ('rmif_rotate_is_a_shift', AARCH64,
     'rmif x0, #63, #2; cset w0, cs; ret',
     bytes.fromhex('02841fbae0379f1ac0035fd6'),
     'mov w0, #0; ret',
     bytes.fromhex('00008052c0035fd6'),
     S(4, [8])),
    # A byte atomic max compares only the low byte of w1; SLEIGH compares all 32 bits.
    ('lse_ldumaxb_compares_whole_register', AARCH64,
     'ldumaxb w1, w0, [x2]; ret',
     bytes.fromhex('40602138c0035fd6'),
     'ldrb w9, [x2]; cmp w1, w9; csel w10, w1, w9, hi; strb w10, [x2]; mov w0, w9; ret',
     bytes.fromhex('490040393f00096b2a80891a4a000039e003092ac0035fd6'),
     S(4, [8, 4, 8])),
    # LDSMAXB compares the two bytes as signed; SLEIGH compares the zero-extended memory byte with all of w1.
    ('lse_ldsmaxb_is_not_signed_at_byte_width', AARCH64,
     'ldsmaxb w1, w0, [x2]; ret',
     bytes.fromhex('40402138c0035fd6'),
     'ldrb w9, [x2]; cmp w1, w9; csel w10, w1, w9, gt; strb w10, [x2]; mov w0, w9; ret',
     bytes.fromhex('490040393f00096b2ac0891a4a000039e003092ac0035fd6'),
     S(4, [8, 4, 8])),
    # `sbcs wzr, w1, wzr` (the high word of a comparison with zero): Z comes from w1. sleigh_fixes._sbcs_wzr patches the wrong zero temporary when the second source is wzr too.
    ('sbcs_wzr_minus_wzr_zero_flag', AARCH64,
     'cmp x0, x0; sbcs wzr, w1, wzr; cset w0, eq; ret',
     bytes.fromhex('1f0000eb3f001f7ae0179f1ac0035fd6'),
     'mov w0, #1; ret',
     bytes.fromhex('20008052c0035fd6'),
     S(4, [8, 4])),
    # SLEIGH never computes AF, so LAHF would read the value from before: refused (sleigh_fixes._X86_READS_AF).
    ('lahf_reads_stale_af', X86_64,
     'cmp edi, esi; lahf; movzx eax, ah; and eax, 16; ret',
     bytes.fromhex('39f79f0fb6c483e010c3'),
     'cmp esi, edi; lahf; movzx eax, ah; and eax, 16; ret',
     bytes.fromhex('39fe9f0fb6c483e010c3'),
     S(4, [4, 4])),
]


KNOWN: dict[str, str] = {}      # case id -> why it is still an expected failure (none left)


@pytest.mark.parametrize("arch, original_asm, original, other_asm, other, sig",
                         [pytest.param(*c[1:], id=c[0], marks=[pytest.mark.xfail(reason=KNOWN[c[0]], strict=True)]
                                       if c[0] in KNOWN else []) for c in CASES])
def test_different_code_is_not_proven(arch, original_asm, original, other_asm, other, sig):
    r = equiv.check(arch, equiv.Version(original, 0x100000, "original"),
                    equiv.Version(other, equiv.RECOMPILED_BASE, "recompiled"), sig)
    assert r.verdict != equiv.PROVEN, f"{original_asm!r} PROVEN equal to {other_asm!r}"


@pytest.mark.parametrize("insn, code", [("lahf", "39f79f0fb6c483e010c3"),               # cmp; lahf; movzx; and; ret
                                         ("pushfq", "39f79c58c3")])                     # cmp; pushfq; pop rax; ret
def test_an_instruction_reading_af_is_refused(insn, code):
    """AF is never computed by Ghidra's x86 model: an instruction that reads it is refused, so the function is
    UNSUPPORTED (random testing, on an emulator that computes AF, can still test it)."""
    v = equiv.Version(bytes.fromhex(code), 0x100000, "original")
    r = equiv.check(X86_64, v, equiv.Version(bytes.fromhex(code), equiv.RECOMPILED_BASE, "recompiled"), S(8, [4, 4]))
    assert r.verdict == equiv.UNSUPPORTED and insn in r.reason and "AF" in r.reason, (r.verdict, r.reason)


# ------------------------------------------------------------------ twins: the fixed instructions still prove

TWINS = [
    # SHR by CL = 1: OF is the source's top bit (seto), the same in both.
    ('shr_cl_1_of_is_the_top_bit', X86_64,
     bytes.fromhex('89f8b901000000d3e80f90c00fb6c0c3'),     # mov eax, edi; mov ecx, 1; shr eax, cl; seto al; ...
     bytes.fromhex('89f8c1e81f0fb6c0c3'),                   # mov eax, edi; shr eax, 31; movzx eax, al; ret
     S(4, [4])),
    # The general SHR constructor (C1 /5 ib) with an immediate 1: OF is the top bit too.
    ('shr_imm_1_general_form_of_is_the_top_bit', X86_64,
     bytes.fromhex('89f8c1e8010f90c00fb6c0c3'),             # mov eax, edi; shr eax, 1 (C1); seto al; ...
     bytes.fromhex('89f8c1e81f0fb6c0c3'),
     S(4, [4])),
    # SHR by CL = 0 leaves OF as the comparison before set it: the same as no shift at all.
    ('shr_cl_0_keeps_of', X86_64,
     bytes.fromhex('39f7b900000000d3ef0f90c00fb6c0c3'),     # cmp edi, esi; mov ecx, 0; shr edi, cl; seto al; ...
     bytes.fromhex('39f70f90c00fb6c0c3'),                   # cmp edi, esi; seto al; movzx eax, al; ret
     S(4, [4, 4])),
    # `sbcs wzr, w1, wzr` after an equal compare (C = 1): Z is whether w1 is 0.
    ('sbcs_wzr_minus_wzr_z_from_w1', AARCH64,
     bytes.fromhex('1f0000eb3f001f7ae0179f1ac0035fd6'),     # cmp x0, x0; sbcs wzr, w1, wzr; cset w0, eq; ret
     bytes.fromhex('3f000071e0179f1ac0035fd6'),             # cmp w1, #0; cset w0, eq; ret
     S(4, [8, 4])),
    # BSF of a zero memory source keeps the destination: f returns edi.
    ('bsf_memory_zero_keeps_destination', X86_64,
     bytes.fromhex('c74424f80000000089f80fbc4424f8c3'),
     bytes.fromhex('89f8c3'),                               # mov eax, edi; ret
     S(4, [4])),
]


@pytest.mark.parametrize("arch, original, other, sig", [c[1:] for c in TWINS], ids=[c[0] for c in TWINS])
def test_twin_fixed_semantics_still_prove(arch, original, other, sig):
    r = equiv.check(arch, equiv.Version(original, 0x100000, "original"),
                    equiv.Version(other, equiv.RECOMPILED_BASE, "recompiled"), sig)
    assert r.verdict == equiv.PROVEN, (r.verdict, r.reason)


@pytest.mark.parametrize("name", ["rmif_zero_flag", "rmif_rotate_is_a_shift", "lse_ldadd_w_upper_half",
                                  "lse_casb_upper_bits", "lse_ldumaxb_compares_whole_register",
                                  "lse_ldsmaxb_is_not_signed_at_byte_width"])
def test_refused_instructions_say_so(name):
    arch, _, original, _, other, sig = next(c[1:] for c in CASES if c[0] == name)
    r = equiv.check(arch, equiv.Version(original, 0x100000, "original"),
                    equiv.Version(other, equiv.RECOMPILED_BASE, "recompiled"), sig)
    assert r.verdict == equiv.UNSUPPORTED and ("rmif" in r.reason or "LSE atomics" in r.reason), (r.verdict, r.reason)


@pytest.mark.parametrize("name, code", [
    ("ldadd x (64-bit)", "400021f8c0035fd6"),        # ldadd x1, x0, [x2]; ret
    ("stadd w (no result)", "5f0021b8c0035fd6"),     # stadd w1, [x2]; ret
    ("swpal x", "4080e1f8c0035fd6"),                 # swpal x1, x0, [x2]; ret
])
def test_every_lse_atomic_is_refused(name, code):
    other = bytes.fromhex("c0035fd6")
    r = equiv.check(AARCH64, equiv.Version(bytes.fromhex(code), 0x100000, "original"),
                    equiv.Version(other, equiv.RECOMPILED_BASE, "recompiled"), S(8, [8, 8, 8]))
    assert r.verdict == equiv.UNSUPPORTED and "LSE atomics" in r.reason, (name, r.verdict, r.reason)
