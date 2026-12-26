"""The benchmark pilot driver's bookkeeping (spike/eval/plugin_route.py): which function a worker gets next,
how one function's result is merged into the shared report, and how a first attempt is classified for the
hidden-error table. No binary, Ghidra or prover is involved."""

from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "spike" / "eval"))

import plugin_route as pr  # noqa: E402

ORDER = ["0x10", "0x20", "0x30"]            # call-graph order: 0x30 calls 0x10 and 0x20
CALLEES = {"0x10": [], "0x20": [], "0x30": ["0x10", "0x20", "0x999"]}   # 0x999: not a pilot function


def claim(finished: bool) -> dict:
    return {"worker": "1", "finished": "t" if finished else None}


def test_next_is_the_first_unclaimed_function_whose_callees_are_finished():
    assert pr.pick_next(ORDER, CALLEES, {}) == ("0x10", "ready")
    assert pr.pick_next(ORDER, CALLEES, {"0x10": claim(False)}) == ("0x20", "ready")
    # 0x30 waits while a callee is still being worked on
    assert pr.pick_next(ORDER, CALLEES, {"0x10": claim(True), "0x20": claim(False)}) == ("", "wait")
    assert pr.pick_next(ORDER, CALLEES, {"0x10": claim(True), "0x20": claim(True)}) == ("0x30", "ready")
    assert pr.pick_next(ORDER, CALLEES, {e: claim(True) for e in ORDER}) == (None, "none")


def test_a_call_cycle_does_not_stall_the_run_once_nobody_is_working():
    callees = {"0x10": ["0x20"], "0x20": ["0x10"]}
    assert pr.pick_next(["0x10", "0x20"], callees, {}) == ("0x10", "cycle")
    assert pr.pick_next(["0x10", "0x20"], callees, {"0x10": claim(False)}) == ("", "wait")


def test_a_function_is_finished_when_done_given_up_or_out_of_attempts():
    assert pr.end_of("proven", 0, 4) == pr.END_DONE
    assert pr.end_of("tested", 2, 4) == pr.END_DONE
    assert pr.end_of("blocked", 1, 4) == pr.END_BLOCKED
    assert pr.end_of("prover_bug", 1, 4) == pr.END_BUG
    assert pr.end_of("counterexample", 3, 4) is None
    assert pr.end_of("counterexample", 4, 4) == pr.END_LIMIT


def _doc(rows, status, contracts=None):
    return {"source": "drdoom mcp", "functions": rows, "status": status, "callee_contracts": contracts or {},
            "checked_signatures": {}, "todo": [], "report_hmac": "hmac-sha256:x"}


def test_merge_takes_one_functions_row_and_keeps_everyone_elses():
    shared = _doc([{"entry": "0x20", "name": "b", "verdict": "PROVEN"}],
                  {"0x10": "todo", "0x20": "proven", "0x30": "todo"}, {"0x20": {"0x5": ["x", "{}"]}})
    private = _doc([{"entry": "0x10", "name": "a", "verdict": "PROVEN"},
                    {"entry": "0x20", "name": "stale copy", "verdict": "PROVEN"}],
                   {"0x10": "proven", "0x20": "proven", "0x30": "todo"}, {"0x10": {"0x6": ["y", "{}"]}})
    doc = pr.merge_row(shared, private, "0x10")
    assert [r["name"] for r in doc["functions"]] == ["a", "b"]          # call-graph order, 0x20 untouched
    assert doc["status"] == {"0x10": "proven", "0x20": "proven", "0x30": "todo"}
    assert doc["callee_contracts"] == {"0x20": {"0x5": ["x", "{}"]}, "0x10": {"0x6": ["y", "{}"]}}
    assert doc["todo"] == ["0x30"] and "report_hmac" not in doc
    first = pr.merge_row(None, private, "0x10")                         # no shared report yet
    assert first["status"]["0x10"] == "proven"


def test_a_name_another_worker_already_recovered_is_refused_at_merge():
    shared = _doc([{"entry": "0x20", "name": "inflate_fast"}, {"entry": "0x30", "name": "helper"}],
                  {"0x20": "proven", "0x30": "counterexample"})
    assert pr.name_taken(shared, "0x10", "inflate_fast") == "0x20"
    assert pr.name_taken(shared, "0x20", "inflate_fast") is None          # its own name
    assert pr.name_taken(shared, "0x10", "helper") is None                # a failed attempt names nothing
    assert pr.name_taken(None, "0x10", "x") is None


def test_hidden_error_needs_compiled_prover_refuted_and_fuzz_agreeing():
    agree = {"runs": 500, "conclusive": 500, "failure": None}
    hidden = pr.first_attempt_class({"compiled": True, "verdict": "COUNTEREXAMPLE",
                                     "counterexample": {"source": "prover", "replayed": True},
                                     "fuzz_measured": agree})
    assert hidden["hidden_error"] and hidden["hidden_error_replayed"] and not hidden["fuzz_found"]
    caught = pr.first_attempt_class({"compiled": True, "verdict": "COUNTEREXAMPLE",
                                     "counterexample": {"source": "prover", "replayed": True},
                                     "fuzz_measured": {"runs": 3, "conclusive": 3, "failure": ["ret"]}})
    assert not caught["hidden_error"] and caught["fuzz_found"]
    proven = pr.first_attempt_class({"compiled": True, "verdict": "PROVEN", "fuzz": agree})
    assert proven["fuzz_agrees"] and not proven["hidden_error"]
    thin = pr.first_attempt_class({"compiled": True, "verdict": "UNKNOWN",
                                   "fuzz": {"runs": 500, "conclusive": 10, "failure": None}})
    assert not thin["fuzz_agrees"]                                      # too few conclusive runs to count
    broken = pr.first_attempt_class({"compiled": False, "verdict": "BUILD ERROR"})
    assert not broken["compiled"] and not broken["fuzz_agrees"]
