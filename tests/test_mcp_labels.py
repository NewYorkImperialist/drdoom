"""The MCP server shows policy U3's labelled verdicts as such: in the tool result, report.json and on restore,
and never as plain PROVEN. The callee signature callers get comes from the IR facts, also after restore."""

from __future__ import annotations

import json

import pytest

from drdoom import mcp_server, pipeline
from drdoom.symex import Signature
from tests.fakes import fake_analyze
from tests.helpers import original
from tests.test_mcp import call, text
from tests.test_pipeline import FAST
from tests.test_types_from_ir import U8_GOOD

SRC = ("#include <stdint.h>\nuint8_t f(int a, int b) { return a + b; }\n"
       "typedef struct { long a, b; } P;\nlong h(P p, long c) { return p.a + p.b + c; }\n")
H_C = ("#include <stddef.h>\ntypedef struct { long a, b; } P;\n"
       '_Static_assert(offsetof(P, a) == 0, "a");\n_Static_assert(offsetof(P, b) == 8, "b");\n'
       "long h(P p, long c) { return p.a + p.b + c; }\n")


@pytest.fixture(scope="module")
def image():
    return original(SRC, "x86_64-elf")


@pytest.fixture(autouse=True)
def isolated_home(tmp_path, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))


def store(image, root):
    return mcp_server.Store(analyze=fake_analyze(image, ["f", "h"], calls={}, data={}), options=FAST, out_root=root)


def test_labelled_proof_in_tool_result_report_and_restore(image, tmp_path):
    binary = str(image.path)

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": binary, "out_dir": "o"})
        r = await c.call_tool("drdoom_prove", {"binary": binary, "function": "f", "name": "f",
                                               "prototype": "uint8_t f(int a, int b)", "c_source": U8_GOOD})
        h = await c.call_tool("drdoom_prove", {"binary": binary, "function": "h", "name": "h",
                                               "prototype": "long h(P p, long c)", "c_source": H_C})
        st = await c.call_tool("drdoom_status", {"binary": binary})
        return r, h, st
    r, h, st = call(mcp_server.create_server(store(image, tmp_path)), steps)
    first = text(r).splitlines()[0]
    assert first.startswith("PROVEN (assumes return type uint8_t): f for f"), text(r)
    assert "never as plain PROVEN" in text(r)
    data = r.structured_content
    assert data["verdict"] == "PROVEN_ASSUMING" and data["label"] == "PROVEN (assumes return type uint8_t)"
    assert data["assumes"] == ["return type uint8_t"] and data["status"] == "proven_assuming"
    assert st.structured_content["counts"] == {"proven_assuming": 1, "proven": 1}
    assert h.structured_content["verdict"] == "PROVEN" and "label" not in h.structured_content

    doc = json.loads((tmp_path / "o" / "report.json").read_text())
    rf = {d["orig_name"]: d for d in doc["functions"]}
    assert rf["f"]["verdict"] == "PROVEN_ASSUMING" and rf["f"]["label"] == data["label"]
    assert doc["counts"] == {"PROVEN": 1, "PROVEN_ASSUMING": 1}
    assert rf["h"]["signature"] == {"ret_bytes": 8, "arg_bytes": [8, 8, 8]}       # the struct takes 2 registers
    assert (tmp_path / "o" / "f.smt2").read_text().splitlines()[1].startswith("; ASSUMES (not checked)")

    s = store(image, tmp_path).open(binary, "o")                  # a new server picks the results up
    fe, he = image.functions["f"].addr, image.functions["h"].addr
    assert s.states[fe].status == "proven_assuming" and s.states[fe].restored
    assert s.states[fe].rep.label == data["label"] and s.states[fe].rep.assumes == data["assumes"]
    assert s.states[fe].rep.certificate.endswith("f.smt2")
    assert s.next_todo() is None                                 # labelled and plain proofs are both done
    assert s.pipe.sigs[he] == Signature(8, [8, 8, 8])            # from the IR facts, not the prototype text
    assert pipeline.callee_signature(s.states[he].rep) == Signature(8, [8, 8, 8])


def test_a_labelled_result_does_not_replace_a_plain_proof(image, tmp_path):
    binary = str(image.path)
    plain = "#include <stdint.h>\nuint8_t f(int a, int b) { return a + b; }\n"

    async def steps(c):
        await c.call_tool("drdoom_open", {"binary": binary, "out_dir": "o"})
        await c.call_tool("drdoom_prove", {"binary": binary, "function": "f", "name": "f",
                                           "prototype": "uint8_t f(int a, int b)", "c_source": plain})
        return await c.call_tool("drdoom_prove", {"binary": binary, "function": "f", "name": "f",
                                                  "prototype": "uint8_t f(int a, int b)", "c_source": U8_GOOD})
    r = call(mcp_server.create_server(store(image, tmp_path)), steps)
    assert "The earlier PROVEN result for this function stands" in text(r)
    assert r.structured_content["status"] == "proven"


def test_signature_dict_round_trip_and_validation():
    s = Signature(12, [8, 4], variadic=True)
    assert pipeline.signature_from_dict(pipeline.signature_dict(s)) == s
    for bad in (None, {}, {"ret_bytes": 99, "arg_bytes": []}, {"ret_bytes": 4, "arg_bytes": [0]},
                {"ret_bytes": True, "arg_bytes": []}, {"ret_bytes": 4, "arg_bytes": "x"}):
        assert pipeline.signature_from_dict(bad) is None
    rep = pipeline.FunctionReport(0, "f", prototype="int f(int a)")
    assert pipeline.callee_signature(rep) == Signature(4, [4])    # no facts (never built): the text
