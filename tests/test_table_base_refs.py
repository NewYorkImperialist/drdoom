"""Coverage gap G5: <data_refs> missed the base of a table the code indexes with a constant base and an index
register (zlib's crc32_combine_gen reads [0x200920 + R8*0x8]; Ghidra listed only 0x200938.., so a global the C
declared at the base was refused as "not a listed data or string address")."""

from __future__ import annotations

from types import SimpleNamespace

from drdoom import pipeline, scribe
from drdoom.binfmt import Segment

DIS = ("00203c9c: MOV R11,qword ptr [0x200920 + R8*0x8]\n"
       "00203ca0: MOVZX EDX,byte ptr [RSI + RAX*0x1 + 0x2]\n"          # a base register: no table base
       "00203ca4: MOV EAX,dword ptr [RDX*0x4 + 0x200a00]\n"            # index first
       "00203ca8: MOV EAX,dword ptr [0x203500 + RAX*0x4]\n"            # code, not data
       "00203cac: MOV EAX,dword ptr [0x900000 + RAX*0x4]\n")           # nothing mapped there


def _image(arch: str = "x86_64"):
    return SimpleNamespace(arch=SimpleNamespace(name=arch), segments=[
        Segment(0x200000, bytes(0x1000), False, False), Segment(0x203000, bytes(0x1000), False, True)])


def test_indexed_bases_in_data_segments_are_found():
    assert pipeline.indexed_table_bases(DIS, _image()) == {0x200920: 8, 0x200a00: 4}


def test_no_bases_without_an_image_or_off_x86():
    assert pipeline.indexed_table_bases(DIS, None) == {}
    assert pipeline.indexed_table_bases(DIS, _image("aarch64")) == {}


def test_the_request_lists_the_base_and_a_global_there_passes_the_listed_address_check():
    f = SimpleNamespace(c_code="void f(void) {}", decompile_error=None, signature="void f(void)", entry=0x203c90,
                        disassembly=DIS, data_refs=[(0x200938, "DAT_00200938", "")], strings=[], name="FUN_00203c90")
    req = pipeline.build_request("x86_64", f, [], _image())
    refs = {d.address: d for d in req.data_refs}
    assert set(refs) == {0x200920, 0x200938, 0x200a00}, refs
    assert "indexed in 8-byte elements" in refs[0x200920].type_hint
    assert [d.address for d in req.data_refs] == sorted(refs)
    out = SimpleNamespace(c_source="extern const unsigned long x2n_table[32];\nvoid f(void) { }\n", name="f",
                          callees_used=[], globals=[SimpleNamespace(name="x2n_table", addr=0x200920,
                                                                    address="0x200920")])
    assert not any("not a listed" in p for p in scribe.check(req, out))
    # Guard: an address the code never names is still refused.
    out.globals[0] = SimpleNamespace(name="x2n_table", addr=0x200928, address="0x200928")
    assert any("not a listed" in p for p in scribe.check(req, out))
    # Without the image, the request is what Ghidra listed.
    assert {d.address for d in pipeline.build_request("x86_64", f, []).data_refs} == {0x200938}
