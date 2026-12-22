"""Offline stand-ins for the LLM and Ghidra steps of the pipeline (tests and `spike/run_spike.py --canned`)."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any, Callable

from drdoom import binfmt
from drdoom.decompile import DecompiledFunction
from drdoom.scribe import CallUsage, ScribeError, ScribeRequest, ScribeResult

FAKE_COST = 0.01        # per fake call, so running-cost display has something to show


def prototype_of(c_source: str, name: str) -> str:
    """The definition's head line, e.g. `int clamp(int v, int a, int b)`."""
    m = re.search(rf"^[^\n;{{}}]*?\b{re.escape(name)}\s*\([^)]*\)(?=\s*\{{)", c_source, re.M)
    if not m:
        raise ValueError(f"no definition of {name} in {c_source!r}")
    return " ".join(m.group(0).split())


def answer(name: str, c_source: str, *, globals: dict[str, int] | None = None,
           callees_used: list[str] | None = None, prototype: str | None = None) -> dict[str, Any]:
    """One canned scribe answer (the fields of ScribeOutput)."""
    return {"name": name, "prototype": prototype or prototype_of(c_source, name), "c_source": c_source,
            "globals": [{"name": n, "address": f"{a:#x}"} for n, a in (globals or {}).items()],
            "callees_used": callees_used or [], "notes": "canned answer"}


class FakeScribe:
    """Returns canned answers in order, per function.

    answers: key -> list of answers (dicts from `answer()`) or exceptions to raise. The key is the request's
    `original_name`, or `keys[entry]` when given (stripped binaries: Ghidra names are FUN_...).
    A function with one answer left keeps getting that answer.
    """

    def __init__(self, answers: dict[str, list[Any]], keys: dict[int, str] | None = None,
                 model: str = "claude-fable-5-2"):
        self.answers = {k: list(v) for k, v in answers.items()}
        self.keys = keys or {}
        self.model = model
        self.effort = "high"
        self.calls: list[CallUsage] = []
        self.requests: list[ScribeRequest] = []
        self.feedback: list[tuple[str, str]] = []           # (key, feedback) per repair

    @property
    def total_cost_usd(self) -> float:
        return sum(c.cost_usd for c in self.calls)

    def _key(self, request: ScribeRequest) -> str:
        return self.keys.get(request.entry) or request.original_name or f"{request.entry:#x}"

    def _next(self, request: ScribeRequest) -> ScribeResult:
        key = self._key(request)
        if key not in self.answers:
            raise ScribeError(f"no canned answer for {key}")
        queue = self.answers[key]
        item = queue.pop(0) if len(queue) > 1 else queue[0]
        usage = CallUsage(model=self.model, stop_reason="end_turn", input_tokens=1000, output_tokens=200,
                          cost_usd=FAKE_COST)
        self.calls.append(usage)
        if isinstance(item, Exception):
            item.calls = [usage]
            raise item
        return ScribeResult(**item, entry=request.entry, model=self.model, calls=[usage],
                            transcript=[{"role": "user", "content": "..."}])

    def recover(self, request: ScribeRequest) -> ScribeResult:
        self.requests.append(request)
        return self._next(request)

    def repair(self, request: ScribeRequest, previous: ScribeResult, feedback: str) -> ScribeResult:
        self.requests.append(request)
        self.feedback.append((self._key(request), feedback))
        return self._next(request)


def fake_analyze(image: binfmt.Image, names: list[str], calls: dict[str, list[str]] | None = None,
                 data: dict[str, list[str]] | None = None) -> Callable[[Path], dict[int, DecompiledFunction]]:
    """An `analyze` built from an unstripped image's symbols instead of Ghidra."""
    calls = calls if calls is not None else {"scaled_clamp": ["clamp"]}
    data = data if data is not None else {"bump": ["g_counter"]}

    def analyze(binary: Path) -> dict[int, DecompiledFunction]:
        out = {}
        for n in names:
            f = image.functions[n]
            out[f.addr] = DecompiledFunction(
                name=n, entry=f.addr, body=[(f.addr, f.addr + f.size)], c_code=f"/* Ghidra's C for {n} */",
                signature=f"undefined4 {n}(void)", disassembly="",
                callees=[(image.functions[c].addr, c) for c in calls.get(n, [])], callers=[],
                data_refs=[(image.symbols[d], d, "4 bytes, read/write") for d in data.get(n, [])],
                strings=[], is_thunk=False, is_external=False)
        return out

    return analyze
