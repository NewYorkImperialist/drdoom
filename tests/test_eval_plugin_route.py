"""The benchmark pilot driver's bookkeeping (spike/eval/plugin_route.py): which function a worker gets next,
how one function's result is merged into the shared report, how a first attempt is classified for the
hidden-error table, and what is recorded and reported for a submit that never finished (interrupted, stopped
by a signal or at the time limit). No binary, Ghidra or prover is involved."""

from __future__ import annotations

import json
import os
import signal
import socket
import subprocess
import sys
import threading
import time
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


# ---------------------------------------------------------------------- records of submits that never finished
# A fake run folder: run.json, state.json and attempts/ as the driver writes them. No binary or MCP server.

def _fake_run(tmp_path, claims, check_limit=None):
    run = pr.Run(tmp_path / "run")
    run.dir.mkdir()
    man = {"corpus": "zlib-1.3.1", "target": "x86_64-elf", "model": "m", "date": "2026-12-26T10:00:00.000000Z",
           "drdoom_commit": "0123456789abcdef", "drdoom_dirty": False, "clang": "clang 23", "binary": "b.elf",
           "max_attempts": 4, "check_limit": check_limit, "selection_rule": "all", "contamination": "HIGH",
           "functions": [{"entry": "0x10", "true_name": "adler", "size": 50, "ghidra_name": "FUN_10"},
                         {"entry": "0x20", "true_name": "inflate_table", "size": 1988, "ghidra_name": "FUN_20"}],
           "left_out": {}, "not_listed_by_drdoom_open": {}}
    run.manifest_path.write_text(json.dumps(man))
    run.save_state({"claims": claims, "briefed": {"w1": "t", "w6": "t"}})
    return run


def _claim(worker, claimed, finished=None, end=None, submissions=0, counted=0):
    return {"worker": worker, "claimed": claimed, "finished": finished, "end": end, "tag": "", "how": "ready",
            "counted": counted, "submissions": submissions, "last_feedback": ""}


def _record(run, entry, n, **fields):
    d = run.attempts / entry
    d.mkdir(parents=True, exist_ok=True)
    rec = {"entry": entry, "worker": "w6", "tag": "", "submission": n, "checked": False, "c_source": "int f;",
           **fields}
    (d / f"{n}.json").write_text(json.dumps(rec))
    return rec


def _dead_pid() -> int:
    p = subprocess.Popen([sys.executable, "-c", "pass"])
    p.wait()
    return p.pid


def test_a_running_record_whose_process_is_gone_reads_as_interrupted():
    assert pr.record_state({"verdict": "PROVEN"}) == pr.REC_FINISHED              # records from before G22
    gone = {"record_status": pr.REC_RUNNING, "pid": _dead_pid(), "host": socket.gethostname(),
            "started": "2026-12-26T22:00:00.000000Z", "alive": "2026-12-26T22:02:00.000000Z"}
    assert pr.record_state(gone) == pr.REC_INTERRUPTED
    assert pr.ran_for(gone) == (120.0, False)
    assert pr.ran_for_text(gone).startswith("at least 120.0 s (last seen running 2026-12-26 22:02:00 UTC")
    driver = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(30)", "plugin_route.py"])
    other = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(30)"])
    try:
        time.sleep(0.2)
        assert pr.record_state({**gone, "pid": driver.pid}) == pr.REC_RUNNING
        assert pr.record_state({**gone, "pid": other.pid}) == pr.REC_INTERRUPTED   # a reused pid
    finally:
        driver.kill()
        other.kill()
    assert pr.record_state({"record_status": pr.REC_LIMIT, "check_seconds": 5}) == pr.REC_LIMIT


def test_next_tells_the_helper_its_previous_submit_was_interrupted_and_how_long_it_ran(tmp_path, capsys,
                                                                                         monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    run = _fake_run(tmp_path, {"0x20": _claim("w6", "2026-12-26T21:00:00.000000Z", submissions=1)})
    _record(run, "0x20", 1, record_status=pr.REC_RUNNING, pid=_dead_pid(), host=socket.gethostname(),
            started="2026-12-26T22:00:00.000000Z", alive="2026-12-26T23:30:00.000000Z")
    assert pr.main(["next", "--out", str(run.dir), "--worker", "w6"]) == 3
    out = capsys.readouterr().out
    assert out.startswith("NOT FINISHED: 0x20")
    assert "previous submit of this function (#1) was interrupted" in out
    assert "ran at least 5400.0 s" in out and "not counted as an attempt" in out
    assert "Submit again when you are ready" in out


def test_next_says_so_when_a_submit_left_no_record_at_all(tmp_path, capsys, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    # a run from before G22: state.json counts two submissions, neither left a record
    run = _fake_run(tmp_path, {"0x20": _claim("w6", "2026-12-26T21:00:00.000000Z", submissions=2)})
    assert pr.main(["next", "--out", str(run.dir), "--worker", "w6"]) == 3
    assert "(#2) was interrupted before it finished and left no record" in capsys.readouterr().out


def test_next_says_a_submit_that_still_runs_is_running(tmp_path, capsys, monkeypatch):
    monkeypatch.setenv("DRDOOM_HOME", str(tmp_path / "home"))
    run = _fake_run(tmp_path, {"0x20": _claim("w6", "2026-12-26T21:00:00.000000Z", submissions=1)})
    live = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(30)", "plugin_route.py"])
    try:
        time.sleep(0.2)
        _record(run, "0x20", 1, record_status=pr.REC_RUNNING, pid=live.pid, host=socket.gethostname(),
                started="2026-12-26T22:00:00.000000Z")
        assert pr.main(["next", "--out", str(run.dir), "--worker", "w6"]) == 3
    finally:
        live.kill()
    out = capsys.readouterr().out
    assert "is still running" in out and "don't submit again" in out and "Then read its result" in out


def _report_run(tmp_path):
    claims = {"0x10": _claim("w1", "2026-12-26T11:00:00.000000Z", "2026-12-26T11:10:00.000000Z", "done", 1),
              "0x20": _claim("w6", "2026-12-26T11:05:00.000000Z", "2026-12-26T20:00:00.000000Z", "moved on", 3)}
    run = _fake_run(tmp_path, claims)
    _record(run, "0x10", 1, worker="w1", checked=True, first_checked=True, check_seconds=30.0,
            verdict="PROVEN", status="proven", started="2026-12-26T11:01:00.000000Z",
            first_attempt={"compiled": True, "fuzz_agrees": True, "prover_refuted": False, "fuzz_found": False,
                           "hidden_error": False, "hidden_error_replayed": False})
    # inflate_table: #1 left no record (before G22), #2 interrupted mid-check, #3 stopped at the limit
    _record(run, "0x20", 2, record_status=pr.REC_RUNNING, pid=_dead_pid(), host=socket.gethostname(),
            started="2026-12-26T13:00:00.000000Z", alive="2026-12-26T15:00:00.000000Z")
    _record(run, "0x20", 3, record_status=pr.REC_LIMIT, started="2026-12-26T16:00:00.000000Z",
            ended="2026-12-26T16:30:00.000000Z", check_seconds=1800.0, check_limit=1800, counted=True)
    rows_srv = {"0x10": {"status": "proven", "verdict_text": "PROVEN", "name": "adler", "prototype": "int adler(int)"},
                "0x20": {"status": "todo", "verdict_text": "", "name": None, "prototype": None}}
    doc = {"functions": [{"entry": "0x10", "verdict": "PROVEN", "detail": ""}]}
    return run, claims, rows_srv, doc


def test_report_counts_submits_with_no_result_separately_and_labels_the_failed_row(tmp_path):
    run, claims, rows_srv, doc = _report_run(tmp_path)
    assert pr.write_report(run, claims, rows_srv, doc) == 0
    md = (run.dir / "report" / "results.md").read_text()
    res = json.loads((run.dir / "report" / "results.json").read_text())
    it = next(r for r in res["functions"] if r["entry"] == "0x20")
    assert it["verdict"] == "FAILED" and it["attempts"] == 0 and it["submissions"] == 3 and it["no_result"] == 3
    assert it["failed_reason"] == "no check finished: 2 interrupted, 1 stopped at the limit"
    assert it["check_seconds"] == 0                  # the check time counts finished checks only
    assert "| 0x20 | inflate_table | 1988 | FAILED (no check finished: 2 interrupted, 1 stopped at the limit; " \
           "drdoom status todo) |" in md
    # every one of them listed, none dropped, with what is known of its time
    nr = [(n["submission"], n["how"], n["ran_seconds"]) for n in res["no_result"]]
    assert nr == [(1, pr.REC_UNRECORDED, None), (2, pr.REC_INTERRUPTED, 7200.0), (3, pr.REC_LIMIT, 1800.0)]
    assert "## Submissions with no result" in md
    assert "| 0x20 | inflate_table | w6 | 1 | interrupted, no record | unknown | unknown |" in md
    assert "| 0x20 | inflate_table | w6 | 2 | interrupted | 2026-12-26 13:00:00 UTC | at least 7200.0 s" in md
    assert "| 0x20 | inflate_table | w6 | 3 | stopped at the limit (1800 s) | 2026-12-26 16:00:00 UTC | 1800.0 s |" in md
    assert ("Submissions with no result (not in the check time above): 3 (2 interrupted, 1 stopped at the "
            "limit; known running time 9000.0 s, some unknown; listed below).") in md
    # the summed per-function wall time and the run's elapsed time, each named for what it is
    assert "Elapsed time of the run (real time from the first claim to the last finish): 32400.0 s (9.0 h)." in md
    assert "total 32700.0 s. This total is a sum over functions" in md
    assert "Wall time summed over functions 32700.0 s (helpers overlap" in md


def test_an_old_run_reports_its_unrecorded_submits_with_their_leftover_folders_start(tmp_path):
    claims = {"0x20": _claim("w6", "2026-12-26T22:06:24.000000Z", "2026-12-27T07:15:11.000000Z", "moved on", 2)}
    run = _fake_run(tmp_path, claims)
    left = run.mcp_root / "tmp" / "w6-0x20-1-f90d64"
    left.mkdir(parents=True)
    t = pr._dt.datetime(2026, 12, 26, 22, 8, 24, tzinfo=pr._dt.timezone.utc).timestamp()
    os.utime(left, (t, t))
    items = pr.incomplete(run, "0x20", claims["0x20"], [])
    assert [(i["submission"], i["how"]) for i in items] == [(1, pr.REC_UNRECORDED), (2, pr.REC_UNRECORDED)]
    assert items[0]["started"].startswith("2026-12-26T22:08:24") and items[1]["started"] is None
    pr.write_report(run, claims, {"0x20": {"status": "todo"}}, {})
    md = (run.dir / "report" / "results.md").read_text()
    assert "FAILED (no check finished: 2 interrupted; drdoom status todo)" in md
    assert "| 1 | interrupted, no record | 2026-12-26 22:08:24 UTC (from its leftover private folder) | unknown |" in md
    assert "Submissions with no result (not in the check time above): 2 (2 interrupted; running time unknown" in md


def test_a_running_record_keeps_a_heartbeat_until_it_is_closed(tmp_path, monkeypatch):
    monkeypatch.setattr(pr, "HEARTBEAT", 0.05)
    rf = pr.RecordFile(tmp_path / "1.json", {"record_status": pr.REC_RUNNING, "started": pr.now()})
    rf.write()
    rf.start_heartbeat()
    time.sleep(0.3)
    assert "alive" in json.loads((tmp_path / "1.json").read_text())
    rf.close(record_status=pr.REC_FINISHED)
    time.sleep(0.15)
    assert json.loads((tmp_path / "1.json").read_text())["record_status"] == pr.REC_FINISHED


# A stand-in for a submit's child process: writes its running record (as the driver does before the check) and
# then "checks" for a long time, or ends its check at once and exits after a short merge.
CHILD = """
import json, os, socket, sys, time
path, started, mode = sys.argv[1], sys.argv[2], sys.argv[3]
rec = {"entry": "0x20", "worker": "w6", "submission": 1, "record_status": "running", "checked": False,
       "started": started, "pid": os.getpid(), "host": socket.gethostname(), "private_dir": "tmp/w6-0x20-1-x"}
if mode == "merging":
    rec["check_ended"] = started
open(path + ".tmp", "w").write(json.dumps(rec)); os.replace(path + ".tmp", path)
time.sleep(60 if mode == "slow" else 1.5)
"""


def _child(run, mode, started=None):
    (run.attempts / "0x20").mkdir(parents=True, exist_ok=True)
    return [sys.executable, "-c", CHILD, str(run.attempts / "0x20" / "1.json"), started or pr.now(), mode,
            "plugin_route.py"]


def test_a_check_that_reaches_the_limit_is_stopped_recorded_and_counted(tmp_path, capsys):
    claims = {"0x20": _claim("w6", "2026-12-26T21:00:00.000000Z", submissions=1, counted=3)}
    run = _fake_run(tmp_path, claims, check_limit=1)
    (run.mcp_root / "tmp" / "w6-0x20-1-x").mkdir(parents=True)
    t0 = time.monotonic()
    assert pr.supervise(run, "0x20", _child(run, "slow"), 1.0, poll=0.1) == 0
    assert time.monotonic() - t0 < 20
    rec = json.loads((run.attempts / "0x20" / "1.json").read_text())
    assert rec["record_status"] == pr.REC_LIMIT and rec["counted"] and rec["check_limit"] == 1
    assert rec["check_seconds"] >= 1.0
    assert not (run.mcp_root / "tmp" / "w6-0x20-1-x").exists()
    out = capsys.readouterr().out
    assert out.startswith("STOPPED AT THE LIMIT") and "(4 of 4 used)" in out and "No attempts are left" in out
    c = run.load_state()["claims"]["0x20"]
    assert c["counted"] == 4 and c["end"] == pr.END_LIMIT and c["finished"]
    assert not pr.process_alive(rec["pid"], rec["host"])


def test_the_limit_never_stops_a_submit_that_is_merging_its_result(tmp_path):
    run = _fake_run(tmp_path, {"0x20": _claim("w6", "2026-12-26T21:00:00.000000Z", submissions=1)}, check_limit=1)
    assert pr.supervise(run, "0x20", _child(run, "merging", "2026-12-26T21:00:00.000000Z"), 1.0, poll=0.1) == 0
    assert json.loads((run.attempts / "0x20" / "1.json").read_text())["record_status"] == pr.REC_RUNNING
    assert run.load_state()["claims"]["0x20"]["counted"] == 0


def test_a_stop_signal_to_a_limited_submit_stops_its_check_and_says_so(tmp_path, capsys):
    run = _fake_run(tmp_path, {"0x20": _claim("w6", "2026-12-26T21:00:00.000000Z", submissions=1)}, check_limit=600)
    threading.Timer(1.0, os.kill, (os.getpid(), signal.SIGTERM)).start()
    assert pr.supervise(run, "0x20", _child(run, "slow"), 600.0, poll=0.1) == 128 + signal.SIGTERM
    rec = json.loads((run.attempts / "0x20" / "1.json").read_text())
    assert rec["record_status"] == pr.REC_SIGNAL and rec["signal"] == "SIGTERM" and not rec["counted"]
    assert capsys.readouterr().out.startswith("STOPPED: this check was stopped (SIGTERM)")
    assert run.load_state()["claims"]["0x20"]["counted"] == 0


def test_report_labels_say_which_stratum_and_binary_a_run_is():
    """The fresh-code pilot's rows said "legacy" and "zlib" (hard-coded); fresh and legacy must be told apart."""
    assert pr.run_labels({"corpus": "zlib"}) == ("legacy", "zlib")
    assert pr.run_labels({"corpus": "rd11-fresh (dev split)"}) == ("fresh", "rd11-fresh-dev-split")
    assert pr.run_labels({"corpus": "x", "stratum": "fresh", "binary_label": "h3c"}) == ("fresh", "h3c")
