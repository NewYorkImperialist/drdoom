#!/usr/bin/env python3
"""Re-check DrDoom's SMT-LIB certificates without DrDoom.

    python3 recheck.py examples/                    # every certificate set under a folder
    python3 recheck.py drdoom-out/                  # a drdoom output folder: also cross-checks report.json
    python3 recheck.py clamp.smt2 --timeout 30      # one certificate (its companion files are found)

This script deliberately does not import drdoom: it reads the files as text, hands them to the z3 command
line and (if the `cvc5` Python package is importable) to cvc5's Python API, and compares the answers with
what the files and report.json claim. It needs only the Python standard library, plus z3 (on PATH, next to
this Python, given with --z3, or found through `uv run`). See README.md next to this file.

Exit status: 0 if every check passed, 1 if anything did not (a mismatch, `sat`, `unknown`, a timeout or a
solver error), 2 if it could not run at all (no z3, no files).
"""

from __future__ import annotations

import argparse
import dataclasses
import hashlib
import json
import os
import queue
import re
import shutil
import subprocess
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from pathlib import Path

CERTIFIED = ("PROVEN", "PROVEN_ASSUMING", "BOUNDED", "BOUNDED_ASSUMING")
# The longer of two suffixes that end alike comes first (.feasible.link.smt2 before .link.smt2: see stem_of).
SUFFIXES = (".feasible.pruned.smt2", ".feasible.link.smt2", ".assumptions.smt2", ".original.smt2", ".feasible.smt2",
            ".lemmas.smt2", ".pairs.smt2", ".query.smt2", ".link.smt2", ".recursion.smt2")
COMPANIONS = (".lemmas.smt2", ".pairs.smt2", ".original.smt2", ".link.smt2", ".assumptions.smt2", ".feasible.smt2",
              ".recursion.smt2", ".feasible.pruned.smt2", ".feasible.link.smt2")
FIRST_LINE = {
    "; drdoom equivalence certificate": "query",
    "; drdoom normalisation lemmas": "lemmas",
    "; drdoom per-pair certificate": "pairs",
    "; drdoom normalisation link": "link",
    "; drdoom assumptions": "assumptions",
    "; drdoom feasibility queries": "feasible",
    "; drdoom pruned feasibility queries": "feasible.pruned",
    "; drdoom feasibility link": "feasible.link",
    "; drdoom recursion side conditions": "recursion",
}
BLOCK_PATTERNS = {
    "lemmas": r"^; lemma: (.*?)\n\(push 1\)\n(.*?)\n\(pop 1\)$",
    # A pair proven whole is one block "; pair i"; a pair proven one compared part at a time is one block
    # "; pair i part j" per part, then "; pair i covered by its parts" (see pair_structure).
    "pairs": r"^; (pair \d+(?: part \d+| covered by its parts)?)\n\(push 1\)\n(.*?)\n\(pop 1\)$",
    "feasible": r"^; query: (.*?)\n\(push 1\)\n(.*?)\n\(pop 1\)$",
    # The recursive-call rule's side conditions (A15): the lemmas that strip stack-pointer tests, then the
    # side conditions proper (see recursion_problems).
    "recursion": r"^; ((?:stripping lemma|side condition) \d+)\n\(push 1\)\n(.*?)\n\(pop 1\)$",
}
BLOCK_PATTERNS["feasible.pruned"] = BLOCK_PATTERNS["feasible"]
ANSWERS = ("sat", "unsat", "unknown", "timeout")


# ------------------------------------------------------------------------------------------- results

@dataclass
class Check:
    """One solver's answers for one file: a single query has one block, a block file one per block."""
    solver: str
    blocks: list[tuple[str, str, float]] = field(default_factory=list)   # (block name, answer, seconds)
    unreadable: str = ""        # cvc5 could not parse the file (z3 extensions such as fp.to_ieee_bv)
    error: str = ""             # anything else that stopped the run
    skipped: str = ""

    def answers(self) -> dict[str, int]:
        out: dict[str, int] = {}
        for _, a, _ in self.blocks:
            out[a] = out.get(a, 0) + 1
        return out

    def all_are(self, expect: str) -> bool:
        return bool(self.blocks) and not self.error and not self.unreadable and \
            all(a == expect for _, a, _ in self.blocks)

    def seconds(self) -> float:
        return sum(s for _, _, s in self.blocks)

    def short(self) -> str:
        if self.skipped:
            return f"skipped ({self.skipped})"
        if self.unreadable:
            return "not readable by cvc5"
        if self.error:
            return f"error: {self.error[:60]}"
        a = self.answers()
        if len(self.blocks) == 1:
            return f"{self.blocks[0][1]} {self.seconds():.1f}s"
        n = len(self.blocks)
        parts = ", ".join(f"{k} {v}" for k, v in sorted(a.items(), key=lambda kv: -kv[1]))
        return f"{parts} of {n} ({self.seconds():.1f}s)"


@dataclass
class FileResult:
    path: Path
    kind: str                   # query, original, lemmas, pairs, link, assumptions, feasible, recursion
    expect: str                 # unsat / sat
    checks: list[Check] = field(default_factory=list)
    problems: list[str] = field(default_factory=list)   # structural: block counts, headers, links
    notes: list[str] = field(default_factory=list)
    ok: bool = True
    claim: str = ""             # the verdict the report (or verdict.json) states for this file's function


# ------------------------------------------------------------------------------------------- parsing

def kind_of(path: Path, text: str) -> str:
    name = path.name
    if name.endswith(".original.smt2"):
        return "original"
    first = text.split("\n", 1)[0]
    for prefix, kind in FIRST_LINE.items():
        if first.startswith(prefix):
            return kind
    for suffix in (".feasible.pruned.smt2", ".feasible.link.smt2", ".lemmas.smt2", ".pairs.smt2", ".link.smt2",
                   ".assumptions.smt2", ".feasible.smt2", ".recursion.smt2"):
        if name.endswith(suffix):
            return suffix[1:-len(".smt2")]
    return "query"


def stem_of(path: Path) -> str:
    for s in SUFFIXES:
        if path.name.endswith(s):
            return path.name[: -len(s)]
    return path.name[: -len(".smt2")] if path.name.endswith(".smt2") else path.name


def header_lines(text: str) -> list[str]:
    """The leading `;` comment lines (drdoom's header), up to the first command."""
    out = []
    for ln in text.split("\n"):
        if not ln.startswith(";"):
            break
        out.append(ln)
    return out


@dataclass
class Header:
    arch: str = ""
    a_label: str = ""
    b_label: str = ""
    bound: int | None = None
    bounded: bool = False
    assumes: list[str] = field(default_factory=list)
    # "; tail call to a function entry (A17): <line>" (or "; call to a function entry that never returns (A17):
    # <line>"): a target taken for a C function on assumption A17 (each needs an "; ASSUMES ...: A17: <line>"
    # line: a17_problems).
    a17: list[str] = field(default_factory=list)
    normalised: bool = False
    clang: str | None = None
    flags: str | None = None
    z3_version: str = ""
    format: int = 1             # "; drdoom certificate format N" (none: 1, before named assumptions and hashes)
    a_bytes: int | None = None
    b_bytes: int | None = None
    sha_a: str | None = None    # sha256 of the original's bytes, the recompiled bytes, the recovered C
    sha_b: str | None = None
    sha_c: str | None = None
    a_addr: int | None = None   # where A's main part is (its first byte)
    # A's split-off cold parts, {address: byte count} ("; split-off cold part of A"), and the sha256 of each
    # ("; sha256 A cold part"; certificates from before it have none).
    a_parts: dict[int, int] = field(default_factory=dict)
    sha_parts: dict[int, str] = field(default_factory=dict)
    part_lines: list[int] = field(default_factory=list)     # the addresses of those lines, in order, repeats kept
    sha_lines: list[int] = field(default_factory=list)
    unrolled: int | None = None     # "; UNROLLED: K=k": cut paths, shown unreachable by <name>.feasible.smt2
    # "; <name>.feasible.smt2 asks for an input on which the original ...": a BOUNDED claim about the original that
    # rests on <name>.feasible.smt2 too (no input within the bound reaches a cut path of the recovered C).
    bounded_feasible: bool = False
    rebound_k: int | None = None    # "; Paths past K=k are left out (the recovered C's past K=k_b)."
    rebound_kb: int | None = None
    recursive: bool = False         # "; Recursive calls: proven by induction": rests on <name>.recursion.smt2
    # Paths that end at calls that never return: "; never returns (A12): <why>" (code judged by its instructions)
    # and, from drdoom's assumption A18, the name on each "; never returns (A18): <name>: <why>" line (a library
    # function taken by its name to never return). Comments with no ASSUMES line (A18 has no label).
    noreturn_code: list[str] = field(default_factory=list)
    noreturn_library: list[str] = field(default_factory=list)
    # A16, the placement of the recompiled C's own sections (see a16_problems): the "placed symbolically" line,
    # then (variable, address, size, alignment) per section, (type, [(sign, variable)], cmin, cmax) per
    # relocation fit, the original's segments [(lo, hi)], and the stack window (register, below, above).
    a16: bool = False
    a16_sections: list[tuple[str, int, int, int]] = field(default_factory=list)
    a16_kinds: dict[str, str] = field(default_factory=dict)     # variable -> code / read-only / writable
    a16_object: str | None = None       # sha256 of the compiled C's object, and of the placement link
    a16_link: str | None = None
    a16_fits: list[tuple[str, list[tuple[int, str]], int, int]] = field(default_factory=list)
    a16_keep_out: list[tuple[int, int]] = field(default_factory=list)
    a16_stack: tuple[str, int, int] | None = None
    a16_bad: list[str] = field(default_factory=list)      # "; A16" lines that don't parse
    # A19, frame temporaries (see a19_problems): the n of each "; A19 floor ftfloor_<n>" line, and the "; A19 "
    # lines that don't read as drdoom writes them.
    a19: list[int] = field(default_factory=list)
    a19_bad: list[str] = field(default_factory=list)


A17_LINE = "; tail call to a function entry (A17): "
A17_CALL_LINE = "; call to a function entry that never returns (A17): "     # a target reached by a call


def parse_header(text: str) -> Header:
    h = Header()
    for ln in header_lines(text):
        m = re.match(r"; drdoom equivalence certificate \((.*)\)$", ln)
        if m:
            h.arch = m.group(1)
        m = re.match(r"; A = (.*?) @ (0x[0-9a-f]+) \((\d+) bytes\), B = (.*?) @ 0x[0-9a-f]+ \((\d+) bytes\)$", ln)
        if m:
            h.a_label, h.b_label = m.group(1), m.group(4)
            h.a_addr, h.a_bytes, h.b_bytes = int(m.group(2), 16), int(m.group(3)), int(m.group(5))
        m = re.match(r"; split-off cold part of A: (0x[0-9a-f]+) \((\d+) bytes\)$", ln)
        if m:
            h.a_parts[int(m.group(1), 16)] = int(m.group(2))
            h.part_lines.append(int(m.group(1), 16))
        m = re.match(r"; sha256 A cold part (0x[0-9a-f]+): ([0-9a-f]{64})$", ln)
        if m:
            h.sha_parts[int(m.group(1), 16)] = m.group(2)
            h.sha_lines.append(int(m.group(1), 16))
        m = re.match(r"; drdoom certificate format (\d+)$", ln)
        if m:
            h.format = int(m.group(1))
        m = re.match(r"; sha256 (A \(original bytes\)|B \(recompiled bytes\)|recovered C): ([0-9a-f]{64})$", ln)
        if m:
            setattr(h, {"A": "sha_a", "B": "sha_b", "r": "sha_c"}[m.group(1)[0]], m.group(2))
        m = re.match(r"; UNROLLED: K=(\d+)\b", ln)
        if m:
            h.unrolled = int(m.group(1))
        if ".feasible.smt2 asks for an input on which the original" in ln:
            h.bounded_feasible = True
        m = re.match(r"; Paths past K=(\d+) are left out \(the recovered C's past K=(\d+)\)", ln)
        if m:
            h.rebound_k, h.rebound_kb = int(m.group(1)), int(m.group(2))
        if ln.startswith("; BOUNDED:"):
            h.bounded = True
            m = re.search(r"at most (\d+) iteration|unrolled (\d+) times", ln)
            if m:
                h.bound = int(m.group(1) or m.group(2))
        if ln.startswith("; ASSUMES"):
            h.assumes.append(re.sub(r"^; ASSUMES( \(not checked\))?:\s*", "", ln))
        for prefix in (A17_LINE, A17_CALL_LINE):
            if ln.startswith(prefix):
                h.a17.append(" ".join(ln[len(prefix):].split()))
        if ln.startswith("; Bit-vector arithmetic is in drdoom's linear normal form"):
            h.normalised = True
        if ln.startswith("; Recursive calls: proven by induction"):
            h.recursive = True
        if ln.startswith("; never returns (A12): "):
            h.noreturn_code.append(ln[len("; never returns (A12): "):])
        m = re.match(r"; never returns \(A18\): ([^:\s]+): ", ln)
        if m:
            h.noreturn_library.append(m.group(1))
        m = re.match(r"; recompiled with: (.*?)(?:, flags: (.*))?$", ln)
        if m:
            h.clang, h.flags = m.group(1), m.group(2) or ""
        m = re.match(r"; Asked of z3 (\S+?)[ .]", ln)
        if m:
            h.z3_version = m.group(1)
        if ln.startswith("; The recompiled C's own sections are placed symbolically (assumption A16)"):
            h.a16 = True
        if ln.startswith("; A16 "):
            _parse_a16_line(h, ln)
        if ln.startswith("; A19 "):
            m = re.fullmatch(r"; A19 floor ftfloor_([1-9]\d*): this function's stack frame below entry sp-([1-9]\d*) "
                             r"is left out at calls with this floor", ln)
            if m and m.group(1) == m.group(2):
                h.a19.append(int(m.group(1)))
            else:
                h.a19_bad.append(ln)
    return h


_NUM = r"(-?0x[0-9a-f]+)"


def _parse_a16_line(h: Header, ln: str) -> None:
    m = re.fullmatch(rf"; A16 section (own\d+_\w+_shift): at {_NUM}, {_NUM} bytes, aligned to {_NUM}"
                     r"(?:, (code|read-only|writable))?", ln)
    if m:
        h.a16_sections.append((m.group(1), int(m.group(2), 16), int(m.group(3), 16), int(m.group(4), 16)))
        if m.group(5):
            h.a16_kinds[m.group(1)] = m.group(5)
        return
    m = re.fullmatch(r"; A16 (object|placement link) sha256: ([0-9a-f]{64}) \(.*\)", ln)
    if m:
        setattr(h, "a16_object" if m.group(1) == "object" else "a16_link", m.group(2))
        return
    m = re.fullmatch(rf"; A16 fit (\w+): ((?:[+-]start\(own\d+_\w+_shift\) )*)\+c, c from {_NUM} to {_NUM}", ln)
    if m:
        terms = [(1 if s == "+" else -1, v) for s, v in re.findall(r"([+-])start\((own\d+_\w+_shift)\)", m.group(2))]
        h.a16_fits.append((m.group(1), terms, int(m.group(3), 16), int(m.group(4), 16)))
        return
    m = re.fullmatch(rf"; A16 keep out: {_NUM} to {_NUM}", ln)
    if m:
        h.a16_keep_out.append((int(m.group(1), 16), int(m.group(2), 16)))
        return
    m = re.fullmatch(rf"; A16 stack: (\w+) - {_NUM} to (\w+) \+ {_NUM}", ln)
    if m and m.group(1) == m.group(3) and h.a16_stack is None:
        h.a16_stack = (m.group(1), int(m.group(2), 16), int(m.group(4), 16))
        return
    h.a16_bad.append(ln)


# What a block file may hold, by parsed command name (never by text prefix). A pairs file's prelude is its
# logic, the main certificate's declarations and the shared assumptions (pairs_prelude_problems compares
# them with the main's); a lemma, feasibility or recursion file's prelude is only its logic, and each of its
# blocks declares its own symbols. Every block is assertions and one final (check-sat): nothing that prints,
# stops, resets, redirects output, defines, or answers in another way (echo, exit, reset, set-option,
# set-info, check-sat-assuming, define-fun ...) can make a block look unsat.
PRELUDE_COMMANDS = {
    "pairs": ("set-logic", "declare-fun", "declare-const", "assert"),
    "lemmas": ("set-logic",),
    "feasible": ("set-logic",),
    "feasible.pruned": ("set-logic",),
    "recursion": ("set-logic",),
}
BODY_COMMANDS = {
    "pairs": ("assert", "check-sat"),
    "lemmas": ("declare-fun", "declare-const", "assert", "check-sat"),
    "feasible": ("declare-fun", "declare-const", "assert", "check-sat"),
    "feasible.pruned": ("declare-fun", "declare-const", "assert", "check-sat"),
    "recursion": ("declare-fun", "declare-const", "assert", "check-sat"),
}
QUERY_COMMANDS = ("set-logic", "set-info", "declare-fun", "declare-const", "assert",
                  "check-sat")     # set-info only as (set-info :status sat/unsat/unknown), see vet_forms
# No declare-sort or define-sort anywhere: drdoom writes none, and a sort name the checks read as text can mean
# another sort to a solver (a define-sort of a built-in name such as RoundingMode, whose lemma file reads the
# built-in one; soundness review 13).
DECLARATIONS = ("declare-fun", "declare-const", "declare-sort", "define-sort")


def _form_spans(text: str) -> tuple[list[tuple[int, int]], str]:
    """(the spans of the top-level S-expressions, the first thing outside them that is not a comment or
    white space, or '' if none; unbalanced parentheses count as such a thing)."""
    spans, depth, start, i, n = [], 0, 0, 0, len(text)
    stray = ""
    while i < n:
        c = text[i]
        if c == ";":
            j = text.find("\n", i)
            i = n if j < 0 else j
            continue
        if c == '"' or c == "|":
            if depth == 0:
                stray = stray or text[i:i + 40]
            if c == "|":
                j = text.find("|", i + 1)
                i = n if j < 0 else j + 1
            else:
                j = i + 1
                while j < n and not (text[j] == '"' and (j + 1 >= n or text[j + 1] != '"')):
                    j += 2 if text[j] == '"' else 1
                i = j + 1
            continue
        if c == "(":
            if depth == 0:
                start = i
            depth += 1
        elif c == ")":
            depth -= 1
            if depth < 0:
                stray = stray or "an unbalanced ')'"
                depth = 0
            elif depth == 0:
                spans.append((start, i + 1))
        elif depth == 0 and not c.isspace():
            stray = stray or text[i:i + 40]
        i += 1
    if depth > 0:
        stray = stray or "an unbalanced '('"
    return spans, stray


def vet_forms(text: str, allowed: tuple[str, ...], where: str) -> tuple[list[tuple[str, str]], list[str]]:
    """([(command name, form text)] of the commands in text that may be run, problems). A form is kept only
    if its command is in allowed, written with the name right after the '(' (so the name read here is the
    one a solver reads), with no string literal, no backslash in a |quoted| symbol and every atom spelled as
    SMT-LIB defines it (odd_spelling): where solvers' lexers may differ from this one."""
    spans, stray = _form_spans(text)
    problems = [f"{where}: {stray!r} outside any command"] if stray else []
    out = []
    for a, b in spans:
        form = text[a:b]
        toks = sexp_tokens(form)
        head = toks[1] if len(toks) > 2 else ""
        if not re.match(rf"\({re.escape(head)}[\s()]", form) or head in ("(", ")"):
            problems.append(f"{where}: a command not written (name ...): {form[:40]!r}")
            continue
        if head not in allowed:
            problems.append(f"{where}: a {head} command (only {', '.join(allowed)} may be here)")
            continue
        if any(t.startswith('"') or (t.startswith("|") and "\\" in t) for t in toks):
            problems.append(f"{where}: a string literal or a backslash in a quoted symbol: {form[:40]!r}")
            continue
        odd = odd_spelling(form, toks)
        if odd:
            problems.append(f"{where}: {odd[:40]!r} is not spelled as SMT-LIB defines it, so a solver may read "
                            f"another term than this script: {form[:40]!r}")
            continue
        if head == "check-sat" and len(toks) != 3:
            problems.append(f"{where}: (check-sat) with arguments")
            continue
        if head == "set-info" and not (len(toks) == 5 and toks[2] == ":status" and
                                       toks[3] in ("sat", "unsat", "unknown")):
            problems.append(f"{where}: a set-info other than :status: {form[:40]!r}")
            continue
        # Only the logics drdoom writes (equiv.smt_logic, and ALL). z3 takes others cvc5 can't read (SMTFD, QF_FD,
        # QF_BVRE), so cvc5 was excused and a z3 engine the file picked decided alone (soundness review 21).
        if head == "set-logic" and toks[2:-1] not in (["ALL"], ["QF_ABV"], ["QF_ABVFP"]):
            problems.append(f"{where}: a logic drdoom does not write: {form[:40]!r}")
            continue
        out.append((head, form))
    return out, problems


def split_blocks(text: str, kind: str) -> tuple[str, list[tuple[str, str]], list[str]]:
    """A lemma, pairs, feasibility or recursion file: (prelude, [(block name, script body)], structural
    problems). Each block is run as prelude + body in a fresh solver, which is what the file means: its
    blocks are push/pop scoped. The prelude and the bodies are rebuilt from the commands vet_forms lets
    through, so what a solver runs and what the link reads are the same parsed forms; anything else is a
    problem."""
    pat = BLOCK_PATTERNS[kind]
    problems = []
    first = re.search(pat, text, re.S | re.M)
    head = text if first is None else text[: first.start()]
    pre, probs = vet_forms(head, PRELUDE_COMMANDS[kind], "the prelude")
    problems += probs
    heads = [h for h, _ in pre]
    if heads.count("set-logic") > 1 or ("set-logic" in heads and heads[0] != "set-logic"):
        problems.append("the prelude has a set-logic that is not its first and only one")
    if "assert" in heads and any(h in DECLARATIONS for h in heads[heads.index("assert"):]):
        problems.append("the prelude declares a symbol after its first assertion")
    prelude = "\n".join(f for _, f in pre)
    blocks, spans = [], []
    for m in re.finditer(pat, text, re.S | re.M):
        name = m.group(1)
        body, probs = vet_forms(m.group(2), BODY_COMMANDS[kind], f"block {name!r}")
        problems += probs
        bheads = [h for h, _ in body]
        if bheads.count("check-sat") != 1 or bheads[-1:] != ["check-sat"]:
            problems.append(f"block {name!r}: {bheads.count('check-sat')} (check-sat) commands, or not last "
                            "(needs exactly one, at the end)")
        if "assert" not in bheads:
            problems.append(f"block {name!r}: no assertion")
        if kind == "lemmas" and any("!" in sexp_tokens(f) for _, f in body):
            # (! t :named n) gives n the value t for a solver; the link check reads n as any symbol. A block a
            # solver answers unsat that way would let the link conclude what does not follow.
            problems.append(f"block {name!r}: an annotation (! ...), which a lemma may not have")
        blocks.append((name, "\n".join(f for _, f in body)))
        spans.append(m.span())
    # Everything outside the prelude and the blocks must be comments: no command may hide between blocks.
    rest, pos = [], len(head)
    for a, b in spans:
        rest.append(text[pos:a])
        pos = b
    rest.append(text[pos:])
    stray = [ln for ln in "".join(rest).split("\n") if ln.strip() and not ln.startswith(";")]
    if stray:
        problems.append(f"{len(stray)} command line(s) outside the blocks, e.g. {stray[0][:60]!r}")
    n_check = len(re.findall(r"^\(check-sat\)", text, re.M))
    if n_check != len(blocks):
        problems.append(f"{n_check} (check-sat) commands but {len(blocks)} blocks")
    count = len(blocks)
    if kind == "pairs":
        count, shape = pair_structure(blocks)
        problems += shape
    if kind == "recursion":
        problems += recursion_structure(text, blocks)
    m = re.search(r"^; (\d+) (lemmas|path pairs|queries)\b", text, re.M)
    if m and int(m.group(1)) != count:
        problems.append(f"header says {m.group(1)} {m.group(2)}, the file has {count}")
    if not blocks and not (kind == "recursion" and m and m.group(1) == "0"):
        problems.append("no blocks found")
    return prelude, blocks, problems


def pair_structure(blocks: list[tuple[str, str]]) -> tuple[int, list[str]]:
    """(path pairs, structural problems) of a pairs file's blocks. Pairs are numbered 0..n-1, each once: either
    one whole block "pair i", or blocks "pair i part 0" .. "pair i part m-1" and one "pair i covered by its
    parts", whose assertion is (and <pair i> (not (or <its m parts>))): the parts' or covers the pair. The
    soundness argument does not rest on this shape (see pairs_link_script); it catches a file with a part or
    a cover block missing, which every solver may still find unsat when the pair is easy."""
    whole: dict[int, int] = {}
    parts: dict[int, list[int]] = {}
    cover: dict[int, list[str]] = {}
    for name, body in blocks:
        m = re.fullmatch(r"pair (\d+)(?: part (\d+)|( covered by its parts))?", name)
        i = int(m.group(1))
        if m.group(2) is not None:
            parts.setdefault(i, []).append(int(m.group(2)))
        elif m.group(3):
            cover.setdefault(i, []).append(body)
        else:
            whole[i] = whole.get(i, 0) + 1
    problems = []
    seen = set(whole) | set(parts) | set(cover)
    if seen and seen != set(range(len(seen))):
        missing = sorted(set(range(max(seen) + 1)) - seen)
        problems.append(f"path pairs are not numbered 0..{len(seen) - 1}: no block for pair {missing[0]}")
    for i in sorted(seen):
        if i in whole and (i in parts or i in cover):
            problems.append(f"pair {i} has a whole block and part or cover blocks")
            continue
        if whole.get(i, 0) > 1:
            problems.append(f"pair {i} has {whole[i]} blocks")
        if i in whole:
            continue
        js = parts.get(i, [])
        if not js:
            problems.append(f"pair {i} has a cover block but no part blocks")
            continue
        if sorted(js) != list(range(len(js))):
            problems.append(f"pair {i}'s parts are not numbered 0..{len(js) - 1}, each once: {sorted(js)}")
        if len(cover.get(i, [])) != 1:
            problems.append(f"pair {i} is proven part by part but has {len(cover.get(i, []))} "
                            "'covered by its parts' blocks (needs one)")
            continue
        n = cover_parts(cover[i][0])
        if n is None:
            problems.append(f"pair {i}'s cover block is not one assertion (and <pair> (not (or <parts>)))")
        elif n != len(js):
            problems.append(f"pair {i}'s cover block names {n} parts, the file has {len(js)} part blocks")
    return len(seen), problems


def recursion_structure(text: str, blocks: list[tuple[str, str]]) -> list[str]:
    """What is wrong with the shape of a recursion file: its header line "; N queries: S stripping lemmas and Q
    side conditions" must give the blocks there are, numbered 0..S-1 and 0..Q-1 in order, so a block dropped
    (even with the rest renumbered) no longer matches the header's counts."""
    m = re.search(r"^; (\d+) queries: (\d+) stripping lemmas and (\d+) side conditions\b", text, re.M)
    if not m:
        if "check-sat-assuming" in text:
            return ["an older drdoom's recursion file (check-sat-assuming switches, without the stripping lemmas "
                    "it rests on): prove the function again"]
        return ["the header does not say how many stripping lemmas and side conditions it has"]
    problems = []
    for what, want in (("stripping lemma", int(m.group(2))), ("side condition", int(m.group(3)))):
        got = [int(n.rsplit(" ", 1)[1]) for n, _ in blocks if n.startswith(what)]
        if got != list(range(want)):
            problems.append(f"the header says {want} {what}s, numbered 0 to {want - 1} in order; the file has "
                            f"{len(got)}" + ("" if got == list(range(len(got))) else ", not numbered so"))
    if int(m.group(1)) != int(m.group(2)) + int(m.group(3)):
        problems.append(f"the header's {m.group(1)} queries are not {m.group(2)} + {m.group(3)}")
    return problems


def recursion_problems(main: str, h: Header, text: str, named: list[tuple[str, str]], base: str,
                       base_text: str | None = None) -> list[str]:
    """What ties a recursion file to its main certificate, or is missing. The file is not a replacement for
    the main query (as a pairs file is), so there is no link query: it holds further premises of the
    recursive-call rule (A15), about the paths of A, which a re-checker can't rebuild without executing the
    code, just as it can't rebuild the main query. What is checked: its header names the same pair and has
    the same sha256 of the code (and of the recovered C, when it has one), and every block asserts exactly the
    main certificate's named assumptions (those of base, <stem>.original.smt2 when the main is normalised)."""
    out = []
    rh = parse_header(text)
    about = header_lines(text)[:1]
    want = f"{h.a_label} vs {h.b_label} ({h.arch})"
    if h.a_label and not (about and about[0].endswith(want)):
        out.append(f"its header ({about[0] if about else ''!r}) is not about {want!r}")
    if rh.sha_a is None or rh.sha_b is None:
        out.append("its header has no sha256 of the original and recompiled bytes")
    elif (rh.sha_a, rh.sha_b, rh.sha_parts) != (h.sha_a, h.sha_b, h.sha_parts):
        out.append(f"its sha256 lines differ from {main}'s: it is about other code")
    if rh.sha_c is not None and rh.sha_c != h.sha_c:
        out.append(f"its sha256 of the recovered C differs from {main}'s")
    _, blocks, _ = split_blocks(text, "recursion")
    for name, body in blocks:
        if named_assertions(body)[0] != named:
            out.append(f"{name}: its assumptions are not those of {base}")
    if base_text is not None:
        out += loose_tie_problems(base_text, base, blocks, "blocks")
    return out


CUT_NAME = re.compile(r"assume_cut_K(\d+)")
CUT_SYMBOL = "drdoom_cut_K{}"
# The guard of a BOUNDED claim about the original (drdoom's _original_bound): the recovered C's cut paths and the
# original's paths within K' (format 3, after loops commit 6dffdc7).
GUARD_FAMILIES = ("cutB", "within")
ANY_BOUND_SYMBOL = re.compile(r"(?<![\w|])drdoom_(?:cut|cutB|within)_K\d+(?![\w|])")


def guard_definitions(text: str, named: list[tuple[str, str]]) -> tuple[dict[str, tuple[int, str]], list[str]]:
    """({family: (K, term)} of the guard definitions assume_cutB_K<k_b> and assume_within_K<K'>, problems)."""
    out, probs = {}, []
    for fam in GUARD_FAMILIES:
        defs, p = cut_definitions(text, named, fam)
        probs += p
        if defs:
            out[fam] = defs[0]
    return out, probs


def cut_definitions(text: str, named: list[tuple[str, str]], family: str = "cut"
                    ) -> tuple[list[tuple[int, str]], list[str]]:
    """([(K, the defining term)] of the query's loop-bound assumptions, problems). From certificate format 3
    drdoom names the paths it cut at the loop bound in the query itself: a Bool drdoom_cut_K<k>, defined by
    the assumption (assert (! (= drdoom_cut_K<k> <the cut paths' conditions>) :named assume_cut_K<k>)). A
    definition of a fresh symbol adds no fact; what it adds is that the bound is in the query's terms, not
    only in a header comment, so the header's K can be checked against it and the feasibility queries tied to
    exactly those cut paths."""
    out, probs = [], []
    try:
        forms = parse_sexps(text)
    except ValueError as e:
        return [], [f"can't read it: {e}"]
    sorts = _decls(forms)
    name_re = re.compile(rf"assume_{family}_K(\d+)")
    for name, term in named:
        m = name_re.fullmatch(name)
        if not m:
            continue
        k = int(m.group(1))
        sym = f"drdoom_{family}_K{k}"
        try:
            e = parse_sexps(term)[0]
        except (ValueError, IndexError):
            probs.append(f"{name} can't be read")
            continue
        if sorts.get(sym) != "(() Bool)":
            probs.append(f"{name}: {sym} is not declared as a Bool")
        bound, shadowed = [], False         # z3 prints the defining term under a chain of lets
        while isinstance(e, list) and len(e) == 3 and e[0] == "let" and isinstance(e[1], list):
            bound += [b[1] for b in e[1] if isinstance(b, list) and len(b) == 2]
            shadowed = shadowed or any(isinstance(b, list) and b and _symbol(str(b[0])) == sym for b in e[1])
            e = e[2]
        mentions = re.compile(rf"(?<![\w|]){sym}(?![\w|])")
        if shadowed or not (isinstance(e, list) and len(e) == 3 and e[0] == "=" and e[1] == sym) or \
                any(mentions.search(sexp_text(x)) for x in [e[2], *bound]):
            probs.append(f"{name} is not a definition (= {sym} <term without it>)")
            continue
        out.append((k, term))
    if len(out) > 1:
        probs.append(f"{len(out)} loop-bound assumptions (assume_{family}_K...); a certificate has at most one")
    if family == "cut":
        for name, term in named:
            if not re.fullmatch(r"assume_(?:cut|cutB|within)_K\d+", name) and ANY_BOUND_SYMBOL.search(term):
                probs.append(f"{name} mentions a loop-bound symbol; only its definition may")
    return out, probs


def bound_problems(h: Header, base_text: str, named: list[tuple[str, str]], base: str
                   ) -> tuple[list[str], list[str]]:
    """(problems, notes): the header's loop bound (a "; BOUNDED:" or "; UNROLLED: K=" line) against the one
    the query states (cut_definitions). A certificate whose query states a bound must say it in its header (a
    bound line deleted would turn BOUNDED into PROVEN), with the same K; from format 3 a header bound needs the
    query's. In an older certificate the bound is only in the header comment, and the notes say so."""
    cuts, probs = cut_definitions(base_text, named)
    guard, gprobs = guard_definitions(base_text, named)
    probs = [f"{base}: {p}" for p in probs + gprobs]
    header_k = h.unrolled if h.unrolled is not None else h.bound if h.bounded else None
    said = "UNROLLED" if h.unrolled is not None else "BOUNDED" if h.bounded else None
    notes = []
    if guard and (len(guard) != 2 or not cuts):
        probs.append("the query defines part of a guard for a bound on the original (assume_cutB_K..., "
                     "assume_within_K...): it needs both, and the cut paths (assume_cut_K...)")
    if h.format >= 3 and (h.bounded_feasible or h.rebound_k is not None) and len(guard) != 2:
        probs.append("the header says the bound rests on <name>.feasible.smt2, but the query doesn't define the guard "
                     "it asks (assume_cutB_K..., assume_within_K...)")
    if cuts and said == "BOUNDED" and len(guard) == 2:
        # BOUNDED(K') about the original: the query cut A at K and the recovered C at k_b, the guard shows that no
        # input within K' reaches a cut of the recovered C. The claim's K' is the guard's (the within_K name), and
        # it rests on <name>.feasible.smt2 asking for exactly this guard (feasible_problems).
        k, kw, kb = cuts[0][0], guard["within"][0], guard["cutB"][0]
        if header_k != kw:
            probs.append(f"the header says BOUNDED with K={header_k}, the guard's bound for the original is K={kw}")
        if kw > k:
            probs.append(f"the guard's bound for the original (K={kw}) is above the query's loop bound K={k}")
        if not h.bounded_feasible:
            probs.append("the query defines a guard for a bound on the original (assume_cutB_K..., "
                         "assume_within_K...), but the header doesn't say the bound rests on <name>.feasible.smt2")
        if (h.rebound_k, h.rebound_kb) != (k, kb):
            probs.append(f"the header's 'Paths past K=...' line ({h.rebound_k}, {h.rebound_kb}) is not the query's "
                         f"cut (K={k}) and the recovered C's (K={kb})")
    elif cuts:
        k = cuts[0][0]
        if said is None:
            probs.append(f"the query leaves out the paths past the loop bound K={k} (assume_cut_K{k}), but the "
                         "header claims no bound: the claim would cover inputs the query never asked about")
        elif header_k != k:
            probs.append(f"the header says {said} with K={header_k}, the query's loop bound is K={k}")
    elif said is not None:
        if h.format >= 3:
            probs.append(f"the header says {said} (K={header_k}), but the query names no cut paths "
                         "(assume_cut_K...): a format-3 certificate states its bound in the query")
        else:
            notes.append(f"its loop bound (K={header_k}) is read from the header comment alone: a format-{h.format} "
                         "certificate doesn't state it in the query")
    return probs, notes


SELF_SYMBOL = re.compile(r"self\d+_(?:ret|ret_hi|fret\d+|mem|frame_out|stack_args_out)")


def self_call_problems(h: Header, base_text: str, have_recursion: bool) -> tuple[list[str], list[str]]:
    """(problems, notes): the recursive-call rule (A15) against the query. From format 3 drdoom names what a
    call of the function to itself returns and leaves in memory self<k>_ret, self<k>_mem ... (other calls:
    call<k>_...), so the query shows that it treats such a call as a call of the original: then the header must
    say so and <name>.recursion.smt2 must be there, or the induction the proof rests on is unchecked. (Not the
    converse: a self-call whose results the query never reads leaves no symbol.)"""
    try:
        declared = {_symbol(f[1]) for f in parse_sexps(base_text) if isinstance(f, list) and len(f) >= 2
                    and f[0] in ("declare-fun", "declare-const") and isinstance(f[1], str)}
    except ValueError:
        return [], []
    selfs = sorted(n for n in declared if SELF_SYMBOL.fullmatch(n))
    if selfs:
        out = []
        if not h.recursive:
            out.append(f"the query models calls of the function to itself ({', '.join(selfs[:3])}), but the header "
                       "doesn't say they were proven by induction (no 'Recursive calls' line)")
        if not have_recursion:
            out.append(f"the query models calls of the function to itself ({', '.join(selfs[:3])}), but the side "
                       "conditions of that rule (<name>.recursion.smt2) are missing")
        return out, []
    if h.recursive and h.format < 3:
        return [], [f"the recursive-call rule (A15) is marked by its header line alone: in a format-{h.format} "
                    "certificate a call of the function to itself looks like any other call in the query"]
    return [], []


def feasible_problems(main: str, h: Header, text: str, named: list[tuple[str, str]], base: str,
                      base_text: str) -> tuple[list[str], list[str]]:
    """(problems, notes) of the ties between a feasibility file and its certificate: its first line names the
    same pair; its sha256 lines (written from format 3) are the certificate's; each block's K is the header's
    UNROLLED K; and when the query names its cut paths (cut_definitions), each block asks exactly for them
    (its one other assertion is drdoom_cut_K<k>, defined by the shared named assumptions), or, for a BOUNDED
    claim about the original that rests on this file, exactly for the guard pair drdoom_cutB_K<k_b>,
    drdoom_within_K<K'> (guard_definitions). A format-3 file without sha256 lines is a problem. Its named
    assumptions are compared in check_set."""
    probs, notes = [], []
    about = header_lines(text)[:1]
    want = f"{h.a_label} vs {h.b_label} ({h.arch})"
    if h.a_label and not (about and about[0].endswith(want)):
        probs.append(f"its header ({about[0] if about else ''!r}) is not about {want!r}")
    fh = parse_header(text)
    if fh.sha_a is None and fh.sha_b is None and max(h.format, fh.format) >= 3:
        # Read from both headers: a format line edited down to 2 in the feasibility file alone doesn't excuse it.
        probs.append("its header has no sha256 lines, which a format-3 feasibility file must carry: nothing ties it "
                     "to this certificate's code")
    elif fh.sha_a is None and fh.sha_b is None:
        notes.append("its header has no sha256 lines (a drdoom before format 3): it is tied to the certificate by "
                     "its first line and its named assumptions only")
    elif (fh.sha_a, fh.sha_b, fh.sha_parts) != (h.sha_a, h.sha_b, h.sha_parts):
        probs.append(f"its sha256 lines differ from {main}'s: it is about other code")
    if fh.sha_c is not None and fh.sha_c != h.sha_c:
        probs.append(f"its sha256 of the recovered C differs from {main}'s")
    _, blocks, _ = split_blocks(text, "feasible")
    ks = [int(m.group(1)) for name, _ in blocks for m in [re.search(r"\bK=(\d+)\b", name)] if m]
    if h.unrolled is not None and (h.unrolled not in ks or any(k != h.unrolled for k in ks)):
        probs.append(f"its queries' loop bounds ({', '.join(f'K={k}' for k in ks) or 'none'}) are not the header's "
                     f"UNROLLED K={h.unrolled}")
    cuts, _ = cut_definitions(base_text, named)
    guard, _ = guard_definitions(base_text, named)
    if cuts and h.bounded and h.unrolled is None and h.bounded_feasible and len(guard) == 2:
        want = [f"drdoom_cutB_K{guard['cutB'][0]}", f"drdoom_within_K{guard['within'][0]}"]
        for name, body in blocks:
            rest = named_assertions(body)[1]
            if [" ".join(t.split()) for t in rest] != want:
                probs.append(f"query {name!r} does not ask for exactly the guard {base} names ({', '.join(want)})")
    elif cuts:
        sym = CUT_SYMBOL.format(cuts[0][0])
        for name, body in blocks:
            rest = named_assertions(body)[1]
            if [" ".join(t.split()) for t in rest] != [sym]:
                probs.append(f"query {name!r} does not ask for exactly the cut paths {base} names ({sym})")
    elif blocks:
        probs += loose_tie_problems(base_text, base, blocks, "queries")
        notes.append(f"{base} doesn't name its cut paths (a drdoom before format 3), so nothing shows that these "
                     "queries ask exactly for them (each shares terms with the query's paths, no more is checked)")
    return probs, notes


DEFINITION_NAME = re.compile(r"assume_(?:cut|cutB|within)_K\d+")


def _asserts(forms: list, tb: TermBuilder) -> tuple[list[tuple[str, int]], int, int]:
    """([(name, term) of the assertions written (assert (! T :named assume_...)) with no other annotation in T],
    the number of assertions with no annotation at all, the number of all others). Terms are compared built
    (lets expanded): z3 numbers its let names across a whole script."""
    named, plain, other = [], 0, 0

    def annotated(e) -> bool:
        todo = [e]
        while todo:
            x = todo.pop()
            if x == "!":
                return True
            if isinstance(x, list):
                todo += x
        return False

    for f in forms:
        if not (isinstance(f, list) and f[:1] == ["assert"]):
            continue
        e = f[1] if len(f) == 2 else None
        if e is None:
            other += 1
        elif not annotated(e):
            plain += 1
        elif isinstance(e, list) and len(e) == 4 and e[0] == "!" and e[2] == ":named" and \
                isinstance(e[3], str) and e[3].startswith("assume_") and not annotated(e[1]):
            named.append((e[3], tb.build(e[1])))
        else:
            other += 1
    return named, plain, other


def pruned_block_problems(name: str, block: str, pruned: str) -> list[str]:
    """The shape of a rewritten feasibility block against its own block: it declares no symbol the block
    doesn't, asserts the block's named assumptions (all of them but the definitions of the loop-bound
    symbols), and one more assertion without any annotation (a :named would give it a second meaning to a
    solver that the link check does not read). What that assertion says is for the link check."""
    try:
        forms, want_forms = parse_sexps(pruned), parse_sexps(block)
        have, want = _decls(forms), _decls(want_forms)
        tb = TermBuilder(Terms())
        named, plain, other = _asserts(forms, tb)
        kept = [(n, t) for n, t in _asserts(want_forms, tb)[0] if not DEFINITION_NAME.fullmatch(n)]
    except (ValueError, IndexError, KeyError, TypeError, RecursionError) as e:
        return [f"query {name!r}: can't read it: {e}"]
    probs = [f"query {name!r}: declares {s} as the block of the .feasible.smt2 file does not"
             for s, sort in have.items() if want.get(s) != sort]
    if named != kept:
        probs.append(f"query {name!r}: its named assumptions are not those of the block (without the loop-bound "
                     "definitions)")
    if plain != 1 or other:
        probs.append(f"query {name!r}: needs exactly one assertion besides the named assumptions, without an "
                     "annotation")
    return probs


def pruned_header_problems(main: str, h: Header, text: str) -> list[str]:
    """The first line of a rewritten feasibility file or its link names the certificate's pair."""
    about = header_lines(text)[:1]
    want = f"{h.a_label} vs {h.b_label} ({h.arch})"
    if not (h.a_label and about and about[0].endswith(want)):
        return [f"its header ({about[0] if about else ''!r}) is not about {want!r}"]
    return []


def feasible_alternative(main: str, h: Header, feasible: str, pruned_res: FileResult, link_res: FileResult,
                         texts: dict[str, str], opts: Options) -> dict[str, str]:
    """{block name: script} of the rewritten feasibility queries (<stem>.feasible.pruned.smt2) that the link
    (<stem>.feasible.link.smt2) shows to follow from their blocks of <stem>.feasible.smt2, using the lemmas
    of <stem>.lemmas.smt2 (which must be proven for any of them to be used: check_set). Problems go to
    pruned_res and link_res; a block with one is left out."""
    pruned, link = texts[".feasible.pruned.smt2"], texts[".feasible.link.smt2"]
    pruned_res.problems += pruned_header_problems(main, h, pruned)
    link_res.problems += pruned_header_problems(main, h, link)
    ph = parse_header(pruned)
    if ph.sha_a is None or (ph.sha_a, ph.sha_b, ph.sha_parts) != (h.sha_a, h.sha_b, h.sha_parts) or \
            (ph.sha_c is not None and ph.sha_c != h.sha_c):
        pruned_res.problems.append(f"its sha256 lines are not {main}'s: it is about other code")
    prelude, blocks, _ = split_blocks(feasible, "feasible")
    other_prelude, others, probs = split_blocks(pruned, "feasible.pruned")
    pruned_res.problems += probs
    names = [n for n, _ in blocks]
    if [n for n, _ in others] != names or len(set(names)) != len(names):
        pruned_res.problems.append("its queries are not the .feasible.smt2 file's, one each in the same order")
        return {}
    parts = re.split(r"^; link of query: (.*)$", link, flags=re.M)
    titles = parts[1::2]
    if titles != names:
        link_res.problems.append("its sections are not one for each query of the .feasible.smt2 file, in order")
        return {}
    if any(ln.strip() and not ln.startswith(";") for ln in parts[0].split("\n")):
        link_res.problems.append("it has commands before its first section")
    if pruned_res.problems or link_res.problems:
        return {}
    out = {}
    for (name, body), (_, other), section in zip(blocks, others, parts[2::2]):
        shape = pruned_block_problems(name, body, other)
        pruned_res.problems += shape
        if shape:
            continue
        script = other_prelude + "\n" + other + "\n"
        t0 = time.monotonic()
        why = link_check(prelude + "\n" + body + "\n", script, texts[".lemmas.smt2"], section, opts.z3,
                         opts.timeout)
        link_res.checks.append(Check("recheck", [("link", "fails" if why else "follows", time.monotonic() - t0)]))
        if why:
            link_res.problems.append(f"query {name!r}: does not tie the rewritten query to the .feasible.smt2 "
                                     f"file's: {why}")
        else:
            out[name] = script
    return out


class QuestionSymbols:
    """The symbols a query's question (its one unnamed assertion) mentions: what a recursion or feasibility
    block must mention too to be about the query's paths at all (loose_tie_problems)."""

    def __init__(self, text: str):
        self.terms = Terms()
        self.tb = TermBuilder(self.terms)
        forms = parse_sexps(text)
        roots = [self.tb.build(f[1]) for f in forms if isinstance(f, list) and len(f) == 2 and f[0] == "assert"
                 and not (isinstance(f[1], list) and f[1][:1] == ["!"])]
        self.names = self._symbols(roots)

    def _symbols(self, roots: list[int]) -> set[str]:
        node, seen, out, todo = self.terms.node, set(), set(), list(roots)
        while todo:
            k = todo.pop()
            if k in seen:
                continue
            seen.add(k)
            if node[k][0] == "app":
                todo += list(node[k][2])
            elif node[k][0] == "sym" and node[k][1] not in ("true", "false"):
                out.add(node[k][1])
        return out

    def shared(self, body: str, renamed: str = "__2") -> bool:
        """Whether the block's assertions not named assume_* mention a symbol of the question, the block's
        X<renamed> read as X (the second activation of a recursion block is a renamed copy)."""
        roots = []
        for f in parse_sexps(body):
            if isinstance(f, list) and len(f) == 2 and f[0] == "assert":
                e = f[1]
                if isinstance(e, list) and e[:1] == ["!"] and any(
                        isinstance(x, str) and x.startswith("assume_") for x in e):
                    continue
                roots.append(self.tb.build(_strip_named(e)))
        names = {n[: -len(renamed)] if renamed and n.endswith(renamed) else n for n in self._symbols(roots)}
        return bool(names & self.names)


def loose_tie_problems(base_text: str, base: str, blocks: list[tuple[str, str]], what: str) -> list[str]:
    """Each block (of a recursion or feasibility file) must mention, beyond its named assumptions, a symbol of
    the question of base (QuestionSymbols): it is about the inputs of the query's paths. A block of the named
    assumptions and `false`, or of constants alone, is about nothing the proof asked. This is a loose tie: a
    block that mentions a symbol may still be vacuous, and only rebuilding the query rules that out
    (certificate red team C4). A tighter one, every assertion built from subterms of the question, rejects genuine
    sets: the recursion check's path terms are not always the question's (fact on arm64)."""
    try:
        q = QuestionSymbols(base_text)
        bad = [name for name, body in blocks if not q.shared(body)]
    except (ValueError, IndexError, KeyError, TypeError, RecursionError) as e:
        return [f"could not compare its {what} with {base}'s question: {e}"]
    return [f"{name}: mentions none of the symbols of {base}'s question beyond its assumptions, so it says "
            "nothing about the query's paths" for name in bad]


def cover_parts(body: str) -> int | None:
    """How many parts a cover block's assertion (and <pair> (not (or p_0 .. p_m-1))) names, under any let
    bindings; None for any other shape."""
    try:
        forms = parse_sexps(body)
    except ValueError:
        return None
    asserts = [f for f in forms if isinstance(f, list) and f and f[0] == "assert"]
    if len(asserts) != 1 or len(asserts[0]) != 2:
        return None
    e, env = asserts[0][1], {}
    while isinstance(e, list) and len(e) == 3 and e[0] == "let" and isinstance(e[1], list):
        for b in e[1]:                  # z3 names shared subterms, and may name the (not (or ...)) itself
            if not (isinstance(b, list) and len(b) == 2 and isinstance(b[0], str)):
                return None
            env[b[0]] = b[1]
        e = e[2]

    def look(x):
        return env.get(x, x) if isinstance(x, str) else x
    if not (isinstance(e, list) and len(e) >= 3 and e[0] == "and"):
        return None
    neg = look(e[-1])                   # z3 may flatten (and (and c.. diff) (not ..)) into (and c.. diff (not ..))
    if not (isinstance(neg, list) and len(neg) == 2 and neg[0] == "not"):
        return None
    some = look(neg[1])
    if isinstance(some, list) and len(some) >= 3 and some[0] == "or":
        return len(some) - 1
    return 1                            # a single part: (not p_0)


def top_level_forms(text: str) -> list[str]:
    """The top-level S-expressions of an SMT-LIB script (comments, strings and |quoted| symbols handled), each
    with its comments cut out: callers splice these texts into other scripts, and a comment kept there would
    hide whatever is joined after it on its line (soundness review 12)."""
    forms, depth, start, i, n = [], 0, 0, 0, len(text)
    cuts: list[tuple[int, int]] = []
    while i < n:
        c = text[i]
        if c == ";":
            j = text.find("\n", i)
            if depth > 0:
                cuts.append((i, n if j < 0 else j))
            i = n if j < 0 else j
            continue
        if c == '"':
            j = i + 1
            while j < n:
                if text[j] == '"':
                    if j + 1 < n and text[j + 1] == '"':
                        j += 2
                        continue
                    break
                j += 1
            i = j + 1
            continue
        if c == "|":
            j = text.find("|", i + 1)
            i = n if j < 0 else j + 1
            continue
        if c == "(":
            if depth == 0:
                start, cuts = i, []
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                out, pos = [], start
                for a, b in cuts:
                    out += [text[pos:a], " "]
                    pos = b
                out.append(text[pos: i + 1])
                forms.append("".join(out))
        i += 1
    return forms


def _body(form: str) -> str:
    """An assertion's term, without a (! ... :named n) wrapper (names must not be defined twice when
    assertions of several files are put together)."""
    return unnamed(form[len("(assert"):-1].strip())[0]


def unnamed(term: str) -> tuple[str, str | None]:
    """(term, name) for "(! term :named name)"; (term, None) for anything else."""
    m = re.fullmatch(r"\(!\s+(.*)\s+:named\s+(\S+?)\s*\)", term, re.S)
    if m and top_level_forms(m.group(1)) in ([m.group(1)], []):
        return m.group(1), m.group(2)
    return term, None


def named_assertions(text: str) -> tuple[list[tuple[str, str]], list[str]]:
    """([(name, term)] of the assertions named assume_*, [the other assertions' terms])."""
    named, rest = [], []
    for f in top_level_forms(text):
        if f.startswith("(assert"):
            term, name = unnamed(f[len("(assert"):-1].strip())
            if name is not None and name.startswith("assume_"):
                named.append((name, " ".join(term.split())))
            else:
                rest.append(term)
    return named, rest


def assumptions_script(text: str) -> str:
    """The certificate's declarations and its named assumptions alone: must be sat."""
    forms = top_level_forms(text)
    decls = [f for f in forms if f.startswith(("(declare-", "(define-"))]
    named, _ = named_assertions(text)
    return "\n".join(decls + [f"(assert {t})" for _, t in named] + ["(check-sat)"]) + "\n"


def _conj(terms: list[str]) -> str:
    return "true" if not terms else terms[0] if len(terms) == 1 else "(and " + " ".join(terms) + ")"


def pairs_link_script(main_text: str, pairs_text: str) -> tuple[str, str]:
    """(script, problem). The pairs file proves the main certificate only if every input the main query
    allows is allowed by the shared assumptions and one of the blocks. The two files are printed differently
    (z3's solver printer vs. its term printer), so the link is itself a query: main AND NOT (shared AND
    (block 0 OR ... OR block n-1)), each block the conjunction of its assertions, which must be unsat.
    Every block is checked unsat on its own, so this covers part and cover blocks too ("; pair i part j",
    "; pair i covered by its parts"): with the cover block, the parts and that block together cover pair i
    whatever the parts are, and the link stays as easy as for whole pairs (a disjunct of the main query
    either holds in a part, or the cover block holds)."""
    forms = top_level_forms(main_text)
    decls = [f for f in forms if f.startswith(("(declare-", "(define-"))]
    main = [_body(f) for f in forms if f.startswith("(assert")]
    prelude, blocks, _ = split_blocks(pairs_text, "pairs")
    if not blocks:
        return "", "no pair blocks"
    shared = [_body(f) for f in top_level_forms(prelude) if f.startswith("(assert")]
    some = []
    for name, body in blocks:
        terms = [_body(f) for f in top_level_forms(body) if f.startswith("(assert")]
        if not terms:
            return "", f"block {name!r} holds no assertion"
        some.append(_conj(terms))
    if not main:
        return "", "the main certificate has no assertions"
    some_block = "(or " + " ".join(some) + ")" if len(some) > 1 else some[0]
    script = "\n".join(decls + [f"(assert {_conj(main)})", f"(assert (not {_conj(shared + [some_block])}))",
                                "(check-sat)"]) + "\n"
    return script, ""


def pairs_prelude_problems(main_text: str, pairs_text: str) -> list[str]:
    """What is wrong with a pairs file's prelude against its main certificate: its declarations must be
    the main's, in order, and its shared assertions the main's assumptions (every assertion but the final
    question), compared as parsed terms (lets expanded, names dropped: the two files come from different
    printers). Otherwise a block could be unsat for a reason the main query doesn't have, such as a
    declared constant turned into a define-fun that contradicts an assumption, while the link, which reads
    the main's declarations, still holds."""
    forms = top_level_forms(main_text)
    try:
        main_decls = [parse_sexps(f)[0] for f in forms if _head(f) in DECLARATIONS]
        main_asserts = [parse_sexps(f)[0] for f in forms if _head(f) == "assert"]
        prelude, _, _ = split_blocks(pairs_text, "pairs")
        pre = [parse_sexps(f)[0] for f in top_level_forms(prelude)]
        decls = [f for f in pre if f[0] in DECLARATIONS]
        shared = [f for f in pre if f[0] == "assert"]
        if decls != main_decls:
            return ["its declarations are not exactly those of the main certificate"]
        if not main_asserts:
            return ["the main certificate has no assertions"]
        tb = TermBuilder(Terms(), flatten=True)     # drdoom prints the prelude with .sexpr(), the main with to_smt2
        if [tb.build(f[1]) for f in shared] != [tb.build(f[1]) for f in main_asserts[:-1]]:
            return ["its shared assertions are not the main certificate's assumptions"]
    except (ValueError, IndexError, KeyError, TypeError) as e:
        return [f"could not compare its prelude with the main certificate: {e}"]
    return []


def _head(form: str) -> str:
    toks = sexp_tokens(form[:200])
    return toks[1] if len(toks) > 1 and toks[0] == "(" else ""


def pairs_link(z3: list[str], timeout: float, main_text: str, pairs_text: str) -> str:
    """'' if z3 shows the pairs cover the main query (see pairs_link_script), else what went wrong."""
    script, problem = pairs_link_script(main_text, pairs_text)
    if problem:
        return problem
    answers, err, _ = run_z3(z3, script, timeout)
    if err:
        return f"z3 could not read the link query: {err[:120]}"
    if answers != ["unsat"]:
        return f"z3 answers {'/'.join(answers) or 'nothing'} to 'main query AND NOT (shared AND some block)'"
    return ""


# ------------------------------------------------------------------------------------------- solvers

def find_z3(given: str | None) -> list[str] | None:
    if given:
        return [given]
    on_path = shutil.which("z3")
    if on_path:
        return [on_path]
    here = Path(sys.prefix) / "bin" / "z3"          # the z3-solver wheel's binary, next to this Python
    if here.exists():
        return [str(here)]
    uv = shutil.which("uv")
    if uv:
        try:
            p = subprocess.run([uv, "run", "--quiet", "z3", "--version"], capture_output=True, text=True,
                               timeout=120, cwd=Path(__file__).resolve().parent)
            if p.returncode == 0 and "Z3" in p.stdout:
                return [uv, "run", "--quiet", "z3"]
        except (OSError, subprocess.SubprocessError):
            pass
    return None


def z3_version(z3: list[str]) -> str:
    try:
        p = subprocess.run(z3 + ["--version"], capture_output=True, text=True, timeout=60)
        return p.stdout.strip()
    except (OSError, subprocess.SubprocessError) as e:
        return f"unknown ({e})"


def run_z3(z3: list[str], script: str, timeout: float) -> tuple[list[str], str, float]:
    """(answers, error, seconds) for one script on the z3 command line, killed after timeout + 10 s."""
    t0 = time.monotonic()
    try:
        p = subprocess.run(z3 + ["-smt2", "-in", f"-T:{max(1, int(timeout))}"], input=script,
                           capture_output=True, text=True, timeout=timeout + 10)
    except subprocess.TimeoutExpired:
        return ["timeout"], "", time.monotonic() - t0
    secs = time.monotonic() - t0
    answers, errors = [], []
    for ln in p.stdout.splitlines():
        ln = ln.strip()
        if ln in ANSWERS:
            answers.append(ln)
        elif ln.startswith("(error"):
            errors.append(ln)
        elif ln:                        # only check-sat answers may be printed: nothing else counts as one
            errors.append(f"unexpected output {ln[:60]!r}")
    if errors:
        return answers, errors[0], secs
    if not answers:
        return [], (p.stderr.strip() or f"no answer (exit {p.returncode})")[:200], secs
    return answers, "", secs


def z3_check(z3: list[str], scripts: list[tuple[str, str]], timeout: float, jobs: int) -> Check:
    c = Check("z3")

    def one(item):
        name, script = item
        return name, run_z3(z3, script, timeout)

    with ThreadPoolExecutor(max_workers=jobs) as ex:
        for name, (answers, err, secs) in ex.map(one, scripts):
            if err:
                c.error = c.error or f"{name}: {err}"
            if len(answers) != 1 and not err:
                c.error = c.error or f"{name}: {len(answers)} answers, expected 1"
            c.blocks.append((name, answers[0] if answers else "error", secs))
    return c


def cvc5_available() -> bool:
    try:
        import importlib.util
        return importlib.util.find_spec("cvc5") is not None
    except (ImportError, ValueError):
        return False


# cvc5's parse errors for the z3 extensions drdoom writes, which cvc5 has no operator for: fp.to_ieee_bv (floating-point
# results) and bvudiv_i, bvsdiv_i, bvurem_i, bvsrem_i, bvsmod_i (z3.simplify's spelling of division by a variable,
# which z3 reads as bvudiv and the rest, division by zero included). The only reasons a script may be unreadable by
# cvc5 and still pass on z3's answer alone.
CVC5_EXCUSED = re.compile(r"^Symbol '(?:fp\.to_ieee_bv|bv(?:udiv|sdiv|urem|srem|smod)_i)' not declared")


def cvc5_worker(timeout_ms: int) -> int:
    """Hidden mode: read JSON scripts from stdin (one per line), answer each with a JSON line."""
    import cvc5
    for line in sys.stdin:
        script = json.loads(line)
        out = {"answers": [], "unreadable": "", "error": "", "seconds": 0.0}
        t0 = time.monotonic()
        try:
            tm = cvc5.TermManager()
            s = cvc5.Solver(tm)
            s.setOption("tlimit-per", str(timeout_ms))
            # Constant arrays ((as const (Array ...)) v): the C's own read-only sections in placed certificates
            # (A16) are written so; cvc5 refuses them without its extended array solver.
            s.setOption("arrays-exp", "true")
            p = cvc5.InputParser(s)
            sm = p.getSymbolManager()
            p.setStringInput(cvc5.InputLanguage.SMT_LIB_2_6, script, "certificate")
            while True:
                try:
                    cmd = p.nextCommand()
                except Exception as e:          # noqa: BLE001  (a parse error: not readable by cvc5)
                    out["unreadable"] = str(e).splitlines()[0][:200] if str(e) else type(e).__name__
                    break
                if cmd.isNull():
                    break
                try:
                    res = cmd.invoke(s, sm)
                except Exception as e:          # noqa: BLE001
                    out["error"] = str(e).splitlines()[0][:200] if str(e) else type(e).__name__
                    break
                for ln in (res or "").splitlines():
                    ln = ln.strip()
                    word = ln.split(" ", 1)[0]
                    if word == "unknown" and "TIMEOUT" in ln:      # cvc5 prints "unknown (TIMEOUT)"
                        out["answers"].append("timeout")
                    elif word in ANSWERS:
                        out["answers"].append(word)
                    elif ln.startswith("(error"):
                        out["error"] = out["error"] or ln[:200]
                    elif ln:                    # only check-sat answers may be printed
                        out["error"] = out["error"] or f"unexpected output {ln[:60]!r}"
        except Exception as e:                  # noqa: BLE001
            out["error"] = str(e)[:200] or type(e).__name__
        out["seconds"] = time.monotonic() - t0
        print(json.dumps(out), flush=True)
    return 0


def cvc5_check(scripts: list[tuple[str, str]], timeout: float, jobs: int = 1) -> Check:
    """One file's scripts in up to `jobs` cvc5 worker processes, each taking a contiguous share."""
    n = max(1, min(jobs, len(scripts) // 20 or 1))     # a worker costs ~0.2 s to start: only split big files
    if n == 1:
        return _cvc5_worker_run(scripts, timeout)
    size = -(-len(scripts) // n)
    with ThreadPoolExecutor(max_workers=n) as ex:
        parts = list(ex.map(lambda i: _cvc5_worker_run(scripts[i:i + size], timeout),
                            range(0, len(scripts), size)))
    c = Check("cvc5")
    for part in parts:
        c.blocks += part.blocks
        c.unreadable = c.unreadable or part.unreadable
        c.error = c.error or part.error
    return c


def _cvc5_worker_run(scripts: list[tuple[str, str]], timeout: float) -> Check:
    """Scripts in one cvc5 worker process (killed if a script overruns its limit)."""
    c = Check("cvc5")
    cmd = [sys.executable, str(Path(__file__).resolve()), "--_cvc5-worker", str(int(timeout * 1000))]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            text=True)
    lines: queue.Queue = queue.Queue()

    def feed():
        try:
            for _, script in scripts:
                proc.stdin.write(json.dumps(script) + "\n")
            proc.stdin.close()
        except (BrokenPipeError, OSError):
            pass

    def read():
        for ln in proc.stdout:
            lines.put(ln)
        lines.put(None)

    threading.Thread(target=feed, daemon=True).start()
    threading.Thread(target=read, daemon=True).start()
    for i, (name, _) in enumerate(scripts):
        try:
            ln = lines.get(timeout=timeout + 20)
        except queue.Empty:
            ln = "TIMEOUT"
        if ln is None or ln == "TIMEOUT":
            proc.kill()
            why = "timeout" if ln == "TIMEOUT" else "error"
            if why == "error":
                c.error = c.error or f"cvc5 worker stopped: {proc.stderr.read()[-200:].strip()}"
            for n2, _ in scripts[i:]:
                c.blocks.append((n2, why, 0.0))
            break
        r = json.loads(ln)
        if r["unreadable"] and not CVC5_EXCUSED.search(r["unreadable"]):
            # Only the z3 extensions drdoom writes (CVC5_EXCUSED) excuse cvc5. Anything else z3 reads and cvc5
            # doesn't ((concat x), a unary bvadd, (as = Bool), an array applied as a function) took the second
            # solver out at will (soundness review 23): it is a failure.
            r["error"], r["unreadable"] = f"not readable by cvc5, and not for a z3 extension drdoom writes: {r['unreadable']}", ""
        if r["unreadable"]:
            c.unreadable = c.unreadable or f"{name}: {r['unreadable']}"
        if r["error"]:
            c.error = c.error or f"{name}: {r['error']}"
        ans = r["answers"]
        if len(ans) != 1 and not r["unreadable"] and not r["error"]:
            c.error = c.error or f"{name}: {len(ans)} answers, expected 1"
        c.blocks.append((name, ans[0] if len(ans) == 1 else ("unreadable" if r["unreadable"] else "error"),
                         r["seconds"]))
    try:
        proc.wait(timeout=5)
    except subprocess.TimeoutExpired:
        proc.kill()
    return c


# ------------------------------------------------------------------------------------------- checking

@dataclass
class Options:
    z3: list[str]
    timeout: float              # seconds for a whole query (a certificate, an original, the pairs link)
    use_cvc5: bool
    originals: bool
    jobs: int
    allow_unsigned: bool
    block_timeout: float = 60   # seconds for one block of a lemma, pairs or recursion file
    allow_legacy: bool = False  # format-1 certificates: what they can't show is a note, not a failure
    code_a: str | None = None   # files to check the header's sha256 lines against (one certificate)
    code_b: str | None = None
    source: str | None = None
    # A's cold parts' bytes, one per "; sha256 A cold part" line in the header's order (default: read from the
    # binary --code-a names, at the main part's offset plus the part's distance from it).
    code_a_parts: list[str] = field(default_factory=list)
    # The build files a placed certificate's "; A16" lines come from (the C's object, the placement link):
    # each must match one of the header's sha256 lines, and the lines are recomputed from them (a16_problems).
    objects: list[str] = field(default_factory=list)
    # The --object files some certificate matched (each file is used for the certificates whose header names its
    # sha256, and ignored for the others; one that matches none is a failure, see main).
    objects_used: set[str] = field(default_factory=set)
    # The main certificates whose header was checked against --code-a, --code-b, --source (see main: those
    # options given and no certificate checked against them is a failure, as a lone companion file is not).
    hashes_checked: list[str] = field(default_factory=list)
    # True in a whole run (main): an --object file that is not a certificate's build is a note for that
    # certificate, and a failure of the run only if no certificate matched it. False (one check_set call): it
    # is a failure of the certificate, as there is no run to defer to.
    defer_objects: bool = False


def scripts_for(text: str, kind: str, res: FileResult) -> list[tuple[str, str]]:
    if kind in BLOCK_PATTERNS:
        prelude, blocks, problems = split_blocks(text, kind)
        res.problems += problems
        for name, body in blocks:                   # each block is one solver script: prelude + its body
            res.problems += [f"block {name!r}: {p}" for p in labels_in(prelude + "\n" + body)]
        return [(name, prelude + "\n" + body + "\n") for name, body in blocks]
    # A whole query (certificate, original, assumptions): run only the commands vet_forms lets through.
    forms, problems = vet_forms(text, QUERY_COMMANDS, "the query")
    res.problems += problems
    res.problems += labels_in("\n".join(f for _, f in forms))
    heads = [h for h, _ in forms]
    if heads.count("check-sat") != 1 or heads[-1:] != ["check-sat"]:
        res.problems.append(f"{heads.count('check-sat')} (check-sat) commands, or not last (needs exactly one, at "
                            "the end)")
    return [("query", "\n".join(f for _, f in forms) + "\n")]


def labels_in(text: str) -> list[str]:
    """[what is wrong with the labels and declarations of text, the commands of one script that solvers run]
    (label_problem; and no name declared twice: z3 and cvc5 take (declare-fun a () (_ BitVec 1)) then
    (declare-fun a () (_ BitVec 8)) as two constants told apart by sort, the checks here as one name, soundness
    review 13)."""
    try:
        forms = parse_sexps(text)
    except (ValueError, RecursionError) as e:
        return [f"could not read the file's labels: {e}"]
    _, problem = label_problem(forms)
    if problem:
        return [problem]
    problem = declaration_problem(forms)
    return [problem] if problem else []


DECLARED_NAME = re.compile(r"[A-Za-z0-9_]*[0-9_][A-Za-z0-9_]*")


def declaration_problem(forms: list) -> str:
    """What is wrong with the names forms declare, or ''. No name declared twice (declared_twice). Every name is
    letters, digits and '_' with at least one digit or '_', as every name drdoom writes is, so it is no SMT-LIB
    operator or constant; and a function of arguments is named drdoom_* (drdoom's only one is drdoom_pac_*).
    z3 lets a file declare its own `and` over 1-bit vectors, a function apart from the built-in one, which the
    checks here read as the built-in (soundness review 14)."""
    twice = declared_twice(forms)
    if twice:
        return f"{twice} is declared twice"
    for f in forms:
        if isinstance(f, list) and len(f) >= 2 and f[0] in ("declare-fun", "declare-const"):
            name = _symbol(f[1]) if isinstance(f[1], str) else sexp_text(f[1])
            if not DECLARED_NAME.fullmatch(name):
                return f"declares {name!r}, not a name drdoom writes (letters, digits and '_', with a digit or '_')"
            if re.fullmatch(r"bv\d+", name):
                # z3 reads ((_ bv5 3) x), a declared array bv5 indexed, as (select bv5 x) and cvc5 cannot read it
                # (soundness review 23); drdoom never names a variable so.
                return f"declares {name}, the name of a bit-vector literal's head, which drdoom does not write"
            if f[0] == "declare-fun" and len(f) >= 3 and f[2] != [] and not name.startswith("drdoom_"):
                return f"declares {name} as a function of arguments; only drdoom_* functions are allowed"
    return ""


def declared_twice(forms: list) -> str:
    """The first name forms declare (declare-fun, declare-const, declare-sort, define-sort) more than once, or ''.
    To a solver a name declared at two sorts can be two symbols told apart by sort; the checks here read names
    alone (soundness review 13)."""
    seen: set[str] = set()
    for f in forms:
        if isinstance(f, list) and len(f) >= 2 and f[0] in DECLARATIONS:
            name = _symbol(f[1]) if isinstance(f[1], str) else sexp_text(f[1])
            if name in seen:
                return name
            seen.add(name)
    return ""


def either_check(run, scripts: list[tuple[str, str]], others: dict[str, str]) -> tuple[Check, Check]:
    """run (one solver over [(name, script)]) on blocks that have a second form (others: {name: script}, each
    shown by a link to follow from its block, so that its unsat answer is the block's): the second form first,
    then the block itself where that did not answer unsat. (the answers about the blocks, the second forms')."""
    alt = run([(name, others[name]) for name, _ in scripts if name in others])
    proven = {name: secs for name, answer, secs in alt.blocks if answer == "unsat" and not alt.error
              and not alt.unreadable}
    rest = [(name, script) for name, script in scripts if name not in proven]
    own = run(rest) if rest else Check(alt.solver)
    answered = {name: (answer, secs) for name, answer, secs in own.blocks}
    spent = {name: secs for name, _, secs in alt.blocks}
    out = Check(alt.solver, unreadable=own.unreadable, error=own.error)
    for name, _ in scripts:
        answer, secs = ("unsat", 0.0) if name in proven else answered[name]
        out.blocks.append((name, answer, secs + spent.get(name, 0.0)))
    return out, alt


def check_file(path: Path, opts: Options, expect: str = "unsat", kind: str | None = None,
               others: dict[str, str] | None = None, others_res: FileResult | None = None) -> FileResult:
    """others, others_res: second forms of some blocks (either_check) and the result row their answers go to."""
    text = path.read_text(errors="replace")
    kind = kind or kind_of(path, text)
    res = FileResult(path, kind, expect)
    scripts = scripts_for(text, kind, res)
    if not (kind == "original" and not opts.originals):
        print(f"checking {path.name} ({len(scripts)} {'block' if len(scripts) == 1 else 'blocks'})",
              file=sys.stderr, flush=True)
    if kind == "original" and not opts.originals:
        res.checks.append(Check("z3", skipped="use --originals"))
        return res
    m = re.search(r"^\(set-logic (\S+)\)", text, re.M)
    uses_fp = re.search(r"\(fp\.|to_fp|\(_ FloatingPoint|Float(16|32|64|128)\b", text)
    if m and "FP" not in m.group(1) and m.group(1) != "ALL" and uses_fp:
        res.problems.append(f"declares (set-logic {m.group(1)}), which has no floating point, but uses "
                            "floating-point terms: solvers may reject them")
    if scripts:
        # A name z3 already knows (extract, const, bit1, RNE), declared or let-bound in a script a solver runs: z3
        # can read its other uses as the built-in and cvc5 as the binding, or the reverse, so the two answers are
        # about different questions (review 18: a let-bound extract made a sat query unsat to z3, and cvc5 could
        # not read the file). The link check refuses these too.
        try:
            known = z3_knows(set().union(*(bound_names(parse_sexps(sc)) for _, sc in scripts)), opts.z3)
        except ValueError as e:
            known = set()
            res.problems.append(f"could not read the file: {e}")
        if known:
            res.problems.append(f"declares or binds {', '.join(sorted(known)[:5])}, a name z3 already knows")
        try:
            res.problems += sorted({p for _, sc in scripts for p in binder_problems(parse_sexps(sc))})[:5]
        except ValueError:
            pass                        # reported above
        limit = opts.block_timeout if kind in ("lemmas", "pairs", "recursion") else opts.timeout
        runs = [lambda s: z3_check(opts.z3, s, limit, opts.jobs)]
        if opts.use_cvc5:
            runs.append(lambda s: cvc5_check(s, limit, opts.jobs))
        for run in runs:
            if others and expect == "unsat":
                own, alt = either_check(run, scripts, others)
                res.checks.append(own)
                others_res.checks.append(alt)
                through = [n for n, a, _ in alt.blocks if a == "unsat"]
                if through and not alt.error and not alt.unreadable:
                    res.notes.append(f"{alt.solver}: {len(through)} of {len(scripts)} queries proven through the "
                                     f"rewritten form in {others_res.path.name}")
            else:
                res.checks.append(run(scripts))
        if expect == "sat" and len(scripts) == 1:
            confirm_sat_with_z3_values(res, scripts[0], opts)
    return res


def z3_values(z3: list[str], script: str, timeout: float) -> dict[str, str]:
    """{name: value} of the constants the script declares, as z3's model for it gives them (not the yes/no
    ones: a :named assertion's label is one, and it is not a declared constant); {} unless z3 answers sat. The
    values are read through parse_sexps and printed back, so each is one balanced term."""
    try:
        p = subprocess.run(z3 + ["-smt2", "-in", f"-T:{max(1, int(timeout))}"], input=script + "(get-model)\n",
                           capture_output=True, text=True, timeout=timeout + 10)
        out = p.stdout.lstrip()
        if not out.startswith("sat"):
            return {}
        model = parse_sexps(out[3:])
        declared = _decls(parse_sexps(script))
    except (subprocess.TimeoutExpired, ValueError, IndexError):
        return {}
    if len(model) != 1 or not isinstance(model[0], list):
        return {}
    values = {}
    for f in model[0]:
        if (isinstance(f, list) and len(f) == 5 and f[0] == "define-fun" and f[2] == [] and f[3] != "Bool"
                and isinstance(f[1], str) and declared.get(_symbol(f[1])) == sexp_text([[], f[3]])):
            values[f[1]] = sexp_text(f[4])
    return values


def confirm_sat_with_z3_values(res: FileResult, script: tuple[str, str], opts: Options) -> None:
    """A query claimed sat that z3 answers sat and cvc5 does not decide in time: cvc5 is asked again with the
    declared constants pinned to z3's values. Pinning only adds assertions, so cvc5's sat then shows by itself
    that the query is sat; z3's values are a hint, never trusted. cvc5's row is replaced only on sat."""
    z3c = next((c for c in res.checks if c.solver == "z3"), None)
    i = next((k for k, c in enumerate(res.checks) if c.solver == "cvc5"), None)
    if z3c is None or i is None or not z3c.all_are("sat"):
        return
    cvc = res.checks[i]
    if cvc.error or cvc.unreadable or set(cvc.answers()) - {"timeout", "unknown"}:
        return
    name, text = script
    values = z3_values(opts.z3, text, opts.timeout)
    if not values:
        return
    body = text.rstrip()
    if not body.endswith("(check-sat)"):
        return
    pins = "".join(f"(assert (= {k} {v}))\n" for k, v in values.items())
    pinned = body[: -len("(check-sat)")] + pins + "(check-sat)\n"
    again = cvc5_check([(name, pinned)], opts.timeout)
    if again.all_are("sat"):
        res.checks[i] = again
        res.notes.append(f"cvc5: timed out on its own search; answered sat with the {len(values)} declared "
                         "constants pinned to z3's values, which shows the query is sat")


def judge(res: FileResult, covered_by_pairs: dict[str, bool] | None = None) -> None:
    """Set res.ok. A main query that only timed out is still fine for a solver that proved every block of
    its .pairs.smt2 (drdoom split it because the whole query ran out of budget), if the pairs file is linked."""
    ok = not res.problems
    for c in res.checks:
        if c.skipped:
            continue
        # Unreadable blocks are excused, but not a block cvc5 did read and answered against expectation (review 18:
        # one unreadable block hid cvc5's sat on another).
        # Review 19: a timeout on a block cvc5 did read was excused too. Only the unreadable blocks are: every block
        # cvc5 read must still give the expected answer, as when none is unreadable.
        read = [a for _, a, _ in c.blocks if a != "unreadable"]
        if c.solver == "cvc5" and c.unreadable and not c.error and all(a == res.expect for a in read):
            res.notes.append(f"not readable by cvc5 ({c.unreadable[:100]})")
            continue                    # reported separately, not a failure
        if c.all_are(res.expect):
            continue
        answers = set(c.answers())
        if (covered_by_pairs and covered_by_pairs.get(c.solver) and res.expect == "unsat" and not c.error
                and answers <= {"unknown", "timeout"}):
            res.notes.append(f"{c.solver}: whole query not decided; every block of the .pairs.smt2 file is unsat")
            continue
        ok = False
        bad = [f"{n} ({a})" if len(c.blocks) > 1 else a for n, a, _ in c.blocks if a != res.expect][:20]
        if c.error:
            res.problems.append(f"{c.solver}: {c.error}")
        if bad:
            more = len([1 for _, a, _ in c.blocks if a != res.expect]) - len(bad)
            res.problems.append(f"{c.solver}: expected {res.expect}, got " + ", ".join(bad) +
                                (f" and {more} more" if more > 0 else ""))
    res.ok = ok


def file_bytes(spec: str, length: int | None) -> tuple[bytes | None, str]:
    """The bytes a --code-a/--code-b argument names: a file holding exactly the function's bytes, or
    BINARY@OFFSET (the header's byte count from that file offset)."""
    p = Path(spec)
    if p.is_file():
        return p.read_bytes(), ""
    m = re.fullmatch(r"(.*)@(0x[0-9a-fA-F]+|\d+)", spec)
    if m and Path(m.group(1)).is_file():
        if length is None:
            return None, f"{spec}: the certificate's header gives no byte count"
        off = int(m.group(2), 0)
        return Path(m.group(1)).read_bytes()[off:off + length], ""
    return None, f"{spec}: no such file"


def source_bytes(path: Path) -> bytes:
    """The recovered C as drdoom hashed it: a saved <name>.c without its first line, drdoom's comment."""
    data = path.read_bytes()
    if data.startswith(b"/* drdoom:"):
        data = data.split(b"\n", 1)[1] if b"\n" in data else b""
    return data


def hash_problems(h: Header, opts: Options, source: Path | None = None) -> list[str]:
    """Check the header's sha256 lines against the files given (--code-a, --code-b, --source, or the report's
    <name>.c). A file given for a hash the header doesn't have is a failure too: nothing ties them."""
    out = []
    for what, spec, want, length in (("A (original bytes)", opts.code_a, h.sha_a, h.a_bytes),
                                     ("B (recompiled bytes)", opts.code_b, h.sha_b, h.b_bytes)):
        if spec is None:
            continue
        data, err = file_bytes(spec, length)
        if err:
            out.append(err)
        elif want is None:
            out.append(f"--code-{what[0].lower()} given, but the header has no sha256 for {what}")
        elif hashlib.sha256(data).hexdigest() != want:
            out.append(f"sha256 of {spec} does not match the header's {what}: the certificate is about other code")
    if opts.code_a is not None or opts.code_a_parts:
        out += part_problems(h, opts)
    src = Path(opts.source) if opts.source else source
    if src is not None:
        if not src.is_file():
            out.append(f"{src}: no such file")
        elif h.sha_c is None:
            out.append(f"{src.name} given, but the header has no sha256 for the recovered C")
        elif hashlib.sha256(source_bytes(src)).hexdigest() != h.sha_c:
            out.append(f"sha256 of {src.name} does not match the header's recovered C: the certificate is about "
                       "other source")
    return out


def part_problems(h: Header, opts: Options) -> list[str]:
    """Check A's cold parts against the header's "; sha256 A cold part" lines: the proof ran them as part of A
    (review F4), so --code-a checks them too. Each part's bytes come from --code-a-part, in the header's order,
    or else from the binary --code-a names (BINARY@OFFSET): at OFFSET plus the part's distance from A's main
    part, which holds when both are in one segment, as a compiler's cold parts are."""
    parts = list(h.sha_parts)
    if not parts:
        # A file given for a hash the header doesn't have is a failure, as in hash_problems (soundness review 23).
        return [f"--code-a-part given, but the header hashes no cold part of A"] if opts.code_a_parts else []
    out = []
    given = list(opts.code_a_parts)
    if given and len(given) != len(parts):
        return [f"{len(given)} --code-a-part file(s) given, but the header hashes {len(parts)} cold part(s) of A"]
    m = re.fullmatch(r"(.*)@(0x[0-9a-fA-F]+|\d+)", opts.code_a or "")
    for i, addr in enumerate(parts):
        n = h.a_parts.get(addr)
        if n is None:
            out.append(f"the header hashes a cold part of A at {addr:#x} but gives no byte count for it")
            continue
        if given:
            spec, where = given[i], ""
        elif m and not Path(opts.code_a).is_file() and h.a_addr is not None:
            spec = f"{m.group(1)}@{int(m.group(2), 0) + addr - h.a_addr:#x}"
            where = " (read where it is if it shares A's segment; else give it with --code-a-part)"
        else:
            out.append(f"the header hashes the cold part of A at {addr:#x}, which --code-a {opts.code_a} does not "
                       "hold: give the binary (--code-a BINARY@OFFSET) or the part (--code-a-part)")
            continue
        data, err = file_bytes(spec, n)
        if err:
            out.append(err)
        elif hashlib.sha256(data).hexdigest() != h.sha_parts[addr]:
            out.append(f"sha256 of {spec} does not match the header's cold part of A at {addr:#x}{where}: the "
                       "certificate is about other code")
    return out


# A16 (drdoom/equiv.py): where a linker may put the recompiled C's own sections. The limits are recheck's own,
# from the ELF psABIs and lld (checkInt / checkUInt / checkIntUInt per relocation type), not the certificate's:
# what a field of the type holds ("abs": S + A; "rel": S + A - P; "page": arm64 adrp's page(S + A) - page(P),
# within 0xfff of S + A - P either way) and the values a link accepts there.
A16_USER = {"x86_64": (0x1000, 2**47), "aarch64": (0x1000, 2**48)}
A16_FIELDS = {
    "X86_64_32": ("abs", 0, 2**32 - 1),
    "X86_64_32S": ("abs", -2**31, 2**31 - 1),
    "X86_64_PC32": ("rel", -2**31, 2**31 - 1),
    "X86_64_PLT32": ("rel", -2**31, 2**31 - 1),
    "AARCH64_ABS32": ("abs", -2**31, 2**32 - 1),
    "AARCH64_PREL32": ("rel", -2**31, 2**32 - 1),
    "AARCH64_ADR_PREL_PG_HI21": ("page", -2**32, 2**32 - 1),
    "AARCH64_ADR_PREL_LO21": ("rel", -2**20, 2**20 - 1),
    "AARCH64_LD_PREL_LO19": ("rel", -2**20, 2**20 - 1),
    "AARCH64_CONDBR19": ("rel", -2**20, 2**20 - 1),
    "AARCH64_TSTBR14": ("rel", -2**15, 2**15 - 1),
    # no CALL26 / JUMP26: a linker gives a b or bl out of range a thunk, so they limit nothing
}
OWN_VAR = re.compile(r"(?<![\w|])own\d+_[A-Za-z0-9_]*_shift(?![\w|])")


def _bv(value: int, bits: int) -> str:
    return f"(_ bv{value % 2**bits} {bits})"


def a16_expected(h: Header) -> tuple[list[str], list[str]]:
    """(terms, problems): A16 as the header's "; A16" lines and recheck's own limits say it, as SMT-LIB terms
    over the placement variables and the stack register. Each section starts at a multiple of its alignment,
    in user address space, clear of the original's segments, the stack window and the other sections; every
    relocation fit holds (in 128-bit arithmetic, exact)."""
    terms, probs = [], []
    user = A16_USER.get(h.arch)
    if user is None:
        return [], [f"A16 for architecture {h.arch!r}, which recheck doesn't know"]
    if h.a16_stack is None:
        probs.append("the header has no \"; A16 stack\" line")
    starts = {}
    for var, addr, size, align in h.a16_sections:
        n = max(size, 1)
        start = f"(bvadd {_bv(addr, 64)} {var})"
        starts[var] = start
        if align < 1 or align & (align - 1):
            probs.append(f"A16 section {var}: alignment {align:#x} is not a power of two")
            continue
        terms.append(f"(= (bvand {var} {_bv(align - 1, 64)}) {_bv(0, 64)})")
        terms.append(f"(bvuge {start} {_bv(user[0], 64)})")
        terms.append(f"(bvule {start} {_bv(user[1] - n, 64)})")
        end = f"(bvadd {start} {_bv(n, 64)})"
        for lo, hi in h.a16_keep_out:
            terms.append(f"(or (bvule {end} {_bv(lo, 64)}) (bvule {_bv(hi, 64)} {start}))")
        if h.a16_stack is not None:
            sp, below, above = h.a16_stack
            terms.append(f"(or (bvule {end} (bvsub {sp} {_bv(below, 64)})) (bvule (bvadd {sp} {_bv(above, 64)}) {start}))")
    secs = h.a16_sections
    for i in range(len(secs)):
        for j in range(i + 1, len(secs)):
            (vi, _, si, _), (vj, _, sj, _) = secs[i], secs[j]
            a, b = starts.get(vi), starts.get(vj)
            if a and b:
                terms.append(f"(or (bvule (bvadd {a} {_bv(max(si, 1), 64)}) {b}) "
                             f"(bvule (bvadd {b} {_bv(max(sj, 1), 64)}) {a}))")
    for kind, signs, cmin, cmax in h.a16_fits:
        spec = A16_FIELDS.get(kind)
        if spec is None:
            probs.append(f"A16 fit of relocation type {kind}, whose limits recheck doesn't know")
            continue
        if cmin > cmax or any(v not in starts for _, v in signs) or not signs:
            probs.append(f"A16 fit {kind}: malformed")
            continue
        how, lo, hi = spec
        slack = 0xFFF if how == "page" else 0
        x = _bv(0, 128)
        for sign, v in signs:
            x = f"({'bvadd' if sign > 0 else 'bvsub'} {x} ((_ zero_extend 64) {starts[v]}))"
        terms.append(f"(bvsge (bvadd {x} {_bv(cmin, 128)}) {_bv(lo - slack, 128)})")
        terms.append(f"(bvsle (bvadd {x} {_bv(cmax, 128)}) {_bv(hi + slack, 128)})")
    return terms, probs


A16_MAX_ALIGN = 0x1000       # drdoom aligns an own section's distance by a page at most


def a16_header_problems(h: Header, named: list[tuple[str, str]], opts: Options) -> list[str]:
    """What the "; A16" lines say that recheck can check without the build: each alignment a power of two of
    at most a page that divides the section's address; the keep-out ranges and the stack window exactly
    those of A2 (assume_A2_image_<start>, assume_A2_low, assume_A2_high, rebuilt from the lines and shown
    equal by z3)."""
    probs = []
    for var, addr, _, align in h.a16_sections:
        if align > A16_MAX_ALIGN:
            probs.append(f"A16 section {var} claims alignment {align:#x}, more than the page drdoom takes at most")
        elif align >= 1 and addr % align:
            probs.append(f"A16 section {var} claims alignment {align:#x}, which its address {addr:#x} doesn't have")
    if h.a16_stack is None:
        return probs
    sp, below, above = h.a16_stack
    a2 = {n: b for n, b in named if n.startswith("assume_A2_")}
    want = {"assume_A2_low": f"(bvuge {sp} {_bv(below, 64)})",
            "assume_A2_high": f"(bvule {sp} {_bv(2**64 - above, 64)})"}
    for lo, hi in h.a16_keep_out:
        want[f"assume_A2_image_{lo:#x}"] = (f"(or (bvule {_bv(hi, 64)} (bvsub {sp} {_bv(below, 64)})) "
                                           f"(bvule (bvadd {sp} {_bv(above, 64)}) {_bv(lo, 64)}))")
    have_images = sorted(n for n in a2 if n.startswith("assume_A2_image_"))
    want_images = sorted(n for n in want if n.startswith("assume_A2_image_"))
    if have_images != want_images:
        probs.append(f"the A16 keep-out lines ({', '.join(want_images) or 'none'}) are not A2's segments "
                     f"({', '.join(have_images) or 'none'})")
        return probs
    missing = [n for n in want if n not in a2]
    if missing:
        return probs + [f"no {missing[0]} to compare the A16 stack line with"]
    decl = f"(declare-fun {sp} () (_ BitVec 64))"
    script = "\n".join([decl, f"(assert (not {_conj([f'(= {a2[n]} {w})' for n, w in want.items()])}))",
                        "(check-sat)"]) + "\n"
    answers, err, _ = run_z3(opts.z3, script, opts.timeout)
    if answers != ["unsat"]:
        probs.append(f"the A16 keep-out and stack lines don't say what A2 assumes (z3: "
                     f"{'/'.join(answers) or err[:80] or 'nothing'})")
    return probs


# The assumptions drdoom states (equiv.named_assumptions), by name. recheck rebuilds the generic ones from its own
# constants (the stack window A2, the arguments' A3, x86-64's direction flag A5): a certificate whose
# assumption of one of these names says more than drdoom's does fails, and so does one of any other name
# (certificate red team C2: an added `assume_A3_RDI_value` pinning an argument made a+b and a^b "equivalent").
# The read-only data facts are checked for their shape (one byte of mem0 at the address their name gives),
# and against the original binary when --code-a names it (ELF). A16 is rebuilt from the header (a16_problems),
# the loop bound is a definition (cut_definitions). The question itself is not pinned: see the README.
ASSUME_ARCH = {
    "x86_64": {"sp": "in_RSP", "args": ("RDI", "RSI", "RDX", "RCX", "R8", "R9"), "align": 16, "mod": 8,
               "df": True, "return_slot": 8},
    "aarch64": {"sp": "in_sp", "args": tuple(f"x{i}" for i in range(8)), "align": 16, "mod": 0, "df": False,
                "return_slot": 0},
}
A2_BELOW = 0x10000      # the stack window A2 keeps clear of the images: [sp - below, sp + above) (equiv: stack_max,
A2_ABOVE = 0x10000      # symex.STACK_ABOVE)
ASSUME_NAME = re.compile(r"assume_(?:A2_(?:align|low|high|image_0x[0-9a-f]+)|A3_(\w+?)(_return_address)?|A5_DF|"
                         r"rodata_(?:0x[0-9a-f]+(?:_\d+)?|\d+)|A16_\w+|A19_ftfloor_[1-9]\d*|cut_K\d+|cutB_K\d+|within_K\d+)")


def _literals(term: str) -> list[tuple[int, int]]:
    """[(value, width)] of the bit-vector literals in a term ((_ bvN w), #x.., #b..)."""
    out = [(int(v), int(w)) for v, w in re.findall(r"\(_ bv(\d+) (\d+)\)", term)]
    out += [(int(x, 16), 4 * len(x)) for x in re.findall(r"#x([0-9a-fA-F]+)", term)]
    out += [(int(x, 2), len(x)) for x in re.findall(r"#b([01]+)", term)]
    return out


def elf_byte_reader(path: str):
    """A function address -> the byte the ELF file holds there (None: not in an allocated section with
    contents), or None if the file is not a little-endian ELF64."""
    try:
        _, _, secs, data = read_elf(Path(path).read_bytes())
    except (OSError, ValueError, IndexError):
        return None
    loaded = [s for s in secs if s.flags & SHF_ALLOC and s.type != 8 and s.size]     # 8: SHT_NOBITS

    def at(addr: int) -> int | None:
        for s in loaded:
            if s.addr <= addr < s.addr + s.size and s.offset + addr - s.addr < len(data):
                return data[s.offset + addr - s.addr]
        return None
    return at


def assumption_problems(h: Header, base_text: str, named: list[tuple[str, str]], base: str, opts: Options
                        ) -> tuple[list[str], list[str]]:
    """(problems, notes) of the certificate's named assumptions against the closed list drdoom states
    (ASSUME_NAME), the generic ones rebuilt and shown equal by z3, the read-only data checked for shape and,
    with --code-a BINARY@OFFSET (an ELF file), against the binary."""
    arch = ASSUME_ARCH.get(h.arch)
    if arch is None:
        return [f"{base}: recheck doesn't know the assumptions of architecture {h.arch!r}"], []
    probs, notes = [], []
    names = [n for n, _ in named]
    dup = sorted({n for n in names if names.count(n) > 1})
    if dup:
        probs.append(f"{base}: assumptions named twice: {', '.join(dup)}")
    sp, below, above = arch["sp"], A2_BELOW, A2_ABOVE
    win = f"(and (bvule (bvsub {sp} {_bv(below, 64)}) {{v}}) (bvult {{v}} {sp}))"
    want: list[tuple[str, str, str]] = []           # (name, rebuilt term, the certificate's term)
    rodata: list[tuple[str, int, int]] = []         # (name, address, byte)
    for name, term in named:
        m = ASSUME_NAME.fullmatch(name)
        if not m:
            probs.append(f"{base}: {name} is not one of the assumptions drdoom states (A2, A3, A5, the read-only data, "
                         "A16, the loop bound), so nothing shows what it narrows")
            continue
        rest = name[len("assume_"):]
        if rest == "A2_align":
            want.append((name, f"(= (bvand {sp} {_bv(arch['align'] - 1, 64)}) {_bv(arch['mod'], 64)})", term))
        elif rest == "A2_low":
            want.append((name, f"(bvuge {sp} {_bv(below, 64)})", term))
        elif rest == "A2_high":
            want.append((name, f"(bvule {sp} {_bv(2**64 - above, 64)})", term))
        elif rest.startswith("A2_image_"):
            start = int(rest[len("A2_image_"):], 16)
            window = {below, above, 2**64 - below, 2**64 - above}       # bvsub may be printed as bvadd of -below
            ends = sorted({v for v, w in _literals(term) if w == 64 and v > start and v not in window}
                          or {v for v, w in _literals(term) if w == 64 and v > start})
            if len(ends) != 1:
                probs.append(f"{base}: {name} is not A2's 'the stack window misses the image from {start:#x}'")
                continue
            want.append((name, f"(or (bvule {_bv(ends[0], 64)} (bvsub {sp} {_bv(below, 64)})) "
                               f"(bvule (bvadd {sp} {_bv(above, 64)}) {_bv(start, 64)}))", term))
        elif rest.startswith("A3_"):
            reg = m.group(1)
            if reg not in arch["args"] or (m.group(2) and not arch["return_slot"]):
                probs.append(f"{base}: {name} names no argument register of {h.arch} that A3 is stated for")
                continue
            v = f"in_{reg}"
            if m.group(2):
                want.append((name, f"(not (and (bvuge {v} {sp}) (bvult {v} (bvadd {sp} "
                                   f"{_bv(arch['return_slot'], 64)}))))", term))
            else:
                want.append((name, f"(not {win.format(v=v)})", term))
        elif rest == "A5_DF":
            if not arch["df"]:
                probs.append(f"{base}: {name} on {h.arch}, which has no direction flag")
                continue
            want.append((name, f"(= in_DF {_bv(0, 8)})", term))
        elif rest.startswith("rodata_"):
            lits = _literals(term)
            addrs = [v for v, w in lits if w == 64]
            bytes_ = [v for v, w in lits if w == 8]
            named_addr = re.match(r"rodata_0x([0-9a-f]+)", rest)
            if len(addrs) != 1 or len(bytes_) != 1 or (named_addr and int(named_addr.group(1), 16) != addrs[0]):
                probs.append(f"{base}: {name} is not one byte of read-only data at the address its name gives")
                continue
            want.append((name, f"(= (select mem0 {_bv(addrs[0], 64)}) {_bv(bytes_[0], 8)})", term))
            rodata.append((name, addrs[0], bytes_[0]))
        # A16_*: rebuilt from the header (a16_problems); A19_*: likewise (a19_problems); cut_K*: a definition
        # (cut_definitions)
    if want:
        forms = top_level_forms(base_text)
        decls = [f for f in forms if _head(f) in DECLARATIONS]
        eqs = [f"(= {r} {t})" for _, r, t in want]
        script = "\n".join(decls + [f"(assert (not {_conj(eqs)}))", "(check-sat)"]) + "\n"
        answers, err, _ = run_z3(opts.z3, script, opts.timeout)
        if answers != ["unsat"]:
            bad = []
            for name, r, t in want:          # which ones: only on failure
                one = "\n".join(decls + [f"(assert (not (= {r} {t})))", "(check-sat)"]) + "\n"
                if run_z3(opts.z3, one, opts.timeout)[0] != ["unsat"]:
                    bad.append(name)
            probs.append(f"{base}: {', '.join(bad[:5]) or 'its assumptions'} "
                         f"{'say' if len(bad) != 1 else 'says'} something other than drdoom's assumption of that name, "
                         f"as recheck rebuilds it (z3: {'/'.join(answers) or err[:80] or 'nothing'})")
    if rodata:
        spec = re.fullmatch(r"(.*)@(0x[0-9a-fA-F]+|\d+)", opts.code_a or "")
        reader = elf_byte_reader(spec.group(1)) if spec and Path(spec.group(1)).is_file() else None
        if reader is None:
            notes.append(f"its {len(rodata)} read-only data assumption(s) were checked for their shape only: give the "
                         "original binary (--code-a BINARY@OFFSET, an ELF file) to compare their bytes with it")
        else:
            wrong = [n for n, a, b in rodata if reader(a) is not None and reader(a) != b]
            unseen = [n for n, a, b in rodata if reader(a) is None]
            if wrong:
                probs.append(f"{base}: {len(wrong)} read-only data assumption(s) don't hold in {spec.group(1)}, e.g. "
                             f"{wrong[0]}")
            if unseen:
                notes.append(f"{len(unseen)} read-only data assumption(s) are at addresses {spec.group(1)} doesn't "
                             f"hold (the recompiled C's data?), e.g. {unseen[0]}: not compared")
    return probs, notes


# A19 (drdoom/equiv.py): frame temporaries. recheck's own copy of the label: the certificate must state exactly it.
A19_TEXT = ("callees neither read nor write this function's stack frame below the lowest frame address it has "
            "handed out by that call, their stack arguments excepted (assumption A19; wrong for a callee that "
            "reaches below a pointer it is given, walks the stack, or makes such an address itself)")


def floor_names(text: str) -> set[str]:
    """The symbols named ftfloor_* that text mentions, read as a solver reads them (|ftfloor_8| is ftfloor_8)."""
    out, todo = set(), parse_sexps(text)
    while todo:
        x = todo.pop()
        if isinstance(x, list):
            todo += x
        elif isinstance(x, str) and _symbol(x).startswith("ftfloor_"):
            out.add(_symbol(x))
    return out


def a19_problems(h: Header, text: str, where: str) -> list[str]:
    """What is wrong with a certificate's A19. The floors it leaves frame bytes out below are variables
    ftfloor_<n> of the query: those it mentions, those its header's "; A19 floor" lines state and those its
    assumptions assume_A19_ftfloor_<n> define must be the same; each definition must say exactly
    ftfloor_<n> = -n; no other assumption may mention one; and the header must carry the ASSUMES line with
    A19's text. That each floor is the right one for the code is drdoom's computation, not checked here."""
    body = "\n".join(ln for ln in text.split("\n") if not ln.startswith(";"))
    try:
        mentioned = floor_names(body)
    except (ValueError, RecursionError) as e:
        return [f"{where}: could not read it for its A19 floors: {e}"]
    named, _ = named_assertions(text)
    defs = [(n, t) for n, t in named if n.startswith("assume_A19_")]
    labelled = any(a.startswith("A19:") for a in h.assumes)
    if not (mentioned or defs or h.a19 or h.a19_bad or labelled):
        return []
    probs = [f"{where}: the header line {ln[:60]!r} is not an \"; A19 floor\" line" for ln in h.a19_bad]
    if f"A19: {A19_TEXT}" not in h.assumes:
        probs.append(f"{where}: it rests on A19 but has no ASSUMES line stating A19 as recheck knows it")
    stated = sorted(f"ftfloor_{n}" for n in h.a19)
    defined = sorted(n[len("assume_A19_"):] for n, _ in defs)
    if not stated or stated != defined or set(stated) != mentioned or len(set(stated)) != len(stated):
        probs.append(f"{where}: the A19 floors of its header ({', '.join(stated) or 'none'}), of its assumptions "
                     f"({', '.join(defined) or 'none'}) and of its query ({', '.join(sorted(mentioned)) or 'none'}) "
                     "are not the same")
        return probs
    for name, term in defs:
        var = name[len("assume_A19_"):]
        n = int(var[len("ftfloor_"):])
        want = (2**64 - n) % 2**64
        values = (f"#x{want:016x}", f"(_ bv{want} 64)")           # z3 prints either side first
        if not 0 < n <= A2_BELOW or " ".join(term.split()) not in [f"(= {a} {b})" for v in values
                                                                   for a, b in ((var, v), (v, var))]:
            probs.append(f"{where}: {name} does not define {var} as the floor its header states (entry sp-{n})")
    probs += [f"{where}: {n} mentions an A19 floor; only its own definition may" for n, t in named
              if not n.startswith("assume_A19_") and floor_names(t)]
    return probs


# ---- a small ELF64 reader (little-endian), for --object

R_NAMES = {62: {1: "X86_64_64", 2: "X86_64_PC32", 4: "X86_64_PLT32", 10: "X86_64_32", 11: "X86_64_32S"},
           183: {257: "AARCH64_ABS64", 258: "AARCH64_ABS32", 261: "AARCH64_PREL32", 273: "AARCH64_LD_PREL_LO19",
                 274: "AARCH64_ADR_PREL_LO21", 275: "AARCH64_ADR_PREL_PG_HI21", 279: "AARCH64_TSTBR14",
                 280: "AARCH64_CONDBR19", 282: "AARCH64_JUMP26", 283: "AARCH64_CALL26"}}
SHF_WRITE, SHF_ALLOC, SHF_EXECINSTR = 1, 2, 4


@dataclass
class ElfSection:
    name: str
    type: int
    flags: int
    addr: int
    offset: int
    size: int
    info: int
    align: int


def read_elf(data: bytes) -> tuple[int, int, list[ElfSection], bytes]:
    """(e_type, e_machine, sections, the file) of a little-endian ELF64 file; ValueError if it is none."""
    import struct
    if data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
        raise ValueError("not a little-endian ELF64 file")
    e_type, e_machine = struct.unpack_from("<HH", data, 16)
    shoff, = struct.unpack_from("<Q", data, 40)
    shentsize, shnum, shstrndx = struct.unpack_from("<HHH", data, 58)
    raw = []
    for i in range(shnum):
        name, typ, flags, addr, off, size, _, info, align, _ = struct.unpack_from("<IIQQQQIIQQ", data,
                                                                                  shoff + i * shentsize)
        raw.append((name, typ, flags, addr, off, size, info, align))
    strtab = raw[shstrndx]
    names = data[strtab[4]: strtab[4] + strtab[5]]

    def cstr(i: int) -> str:
        return names[i: names.index(b"\0", i)].decode(errors="replace")
    return e_type, e_machine, [ElfSection(cstr(n), *rest) for n, *rest in raw], data


def a16_lines_from_link(data: bytes) -> tuple[list[tuple[int, int, int, str]], list[tuple], list[str]]:
    """From the placement link (drdoom's third link, sections moved by 4**k MiB, relocations kept): the own
    sections as drdoom linked them [(address, size, output alignment, kind)] and the fits
    [(type, plus, minus, cmin, cmax)] (section indices), as placement.fits_of computes them; problems."""
    import struct
    _, machine, secs, raw = read_elf(data)
    own = sorted((i for i, s in enumerate(secs) if s.flags & SHF_ALLOC and s.size), key=lambda i: secs[i].addr)
    index = {i: k for k, i in enumerate(own)}
    out_secs = []
    for k, i in enumerate(own):
        s = secs[i]
        kind = "code" if s.flags & SHF_EXECINSTR else "writable" if s.flags & SHF_WRITE else "read-only"
        out_secs.append((s.addr - (1 << (20 + 2 * k)), s.size, max(s.align, 1), kind))
    symtab = next((s for s in secs if s.type == 2), None)
    groups: dict[tuple, list[int]] = {}
    probs = []
    for s in secs:
        if s.type != 4 or symtab is None or not secs[s.info].flags & SHF_ALLOC:
            continue
        src = index.get(s.info)
        if src is None:
            probs.append(f"a relocation section for {secs[s.info].name}, which is no own section")
            continue
        for j in range(s.size // 24):
            r_off, r_info, addend = struct.unpack_from("<QQq", raw, s.offset + 24 * j)
            kind = R_NAMES.get(machine, {}).get(r_info & 0xFFFFFFFF)
            spec = A16_FIELDS.get(kind or "")
            if spec is None:
                continue
            _, _, _, shndx, value, _ = struct.unpack_from("<IBBHQQ", raw, symtab.offset + 24 * (r_info >> 32))
            at = r_off - secs[s.info].addr
            target = value + addend
            if shndx in (0, 0xFFF1):
                dst, off = None, target
            elif shndx in index:
                dst, off = index[shndx], target - secs[shndx].addr
            else:
                probs.append(f"a relocation against {secs[shndx].name if shndx < len(secs) else shndx}, no own section")
                continue
            if spec[0] == "abs":
                if dst is None:
                    continue
                key, c = (kind, dst, None), off
            else:
                if dst == src:
                    continue
                key, c = (kind, dst, src), off - at
            groups.setdefault(key, []).append(c)
    fits = [(kd, plus, minus, min(cs), max(cs)) for (kd, plus, minus), cs in groups.items()]
    return out_secs, fits, probs


def least_alignment_from_object(data: bytes) -> dict[str, int]:
    """{kind: the smallest alignment of the object's allocated, non-empty sections of that kind}."""
    e_type, _, secs, _ = read_elf(data)
    out: dict[str, int] = {}
    for s in secs:
        if s.flags & SHF_ALLOC and s.size:
            kind = "code" if s.flags & SHF_EXECINSTR else "writable" if s.flags & SHF_WRITE else "read-only"
            out[kind] = min(out.get(kind, 1 << 62), max(s.align, 1))
    return out


BUILD_SUFFIXES = (".o", ".own.elf")     # a placed certificate's build files, as drdoom copies them next to it


def match_builds(h: Header, given: list[str], local: list[Path]) -> tuple[list[tuple[str, str, bytes]], list[str]]:
    """([(path, "object" or "link", bytes)], problems): the build files of a placed certificate, matched to its
    header's A16 sha256 lines. given: the --object files of the run, each used only for the certificates whose
    header names its sha256 (so a folder of several placed certificates can be checked with the build files
    of all or some of them); local: <stem>.o and <stem>.own.elf next to the certificate (or listed in
    report.json), which must match."""
    out, probs = [], []
    for path, mine in [(g, False) for g in given] + [(str(p), True) for p in local]:
        try:
            data = Path(path).read_bytes()
        except OSError as e:
            probs.append(f"--object {path}: {e.strerror or e}")
            continue
        sha = hashlib.sha256(data).hexdigest()
        which = "object" if sha == h.a16_object else "link" if sha == h.a16_link else None
        if which is not None:
            out.append((path, which, data))
        elif mine:
            probs.append(f"{Path(path).name}: its sha256 is neither the header's A16 object nor its placement link")
    return out, probs


def _fit_key(kind: str, terms) -> tuple:
    return kind, tuple(sorted(terms))


def a16_fit_shape_problems(h: Header) -> list[str]:
    """A fit is a relocation's S + A (one +start) or S + A - P (one +start, one -start, of two sections), or
    - P alone (a target outside the C's sections): never a section twice, never two of one sign. A16 rebuilt
    from a line that names a section twice (say +start(x) +start(x): x below 1 GiB, not 2 GiB) would narrow
    the placement while looking like the relocation's own line."""
    out = []
    for kind, terms, cmin, cmax in h.a16_fits:
        vs = [v for _, v in terms]
        if len(set(vs)) != len(vs) or sum(1 for s_, _ in terms if s_ > 0) > 1 or \
                sum(1 for s_, _ in terms if s_ < 0) > 1:
            shown = " ".join(("+" if s_ > 0 else "-") + f"start({v})" for s_, v in terms)
            out.append(f"the A16 fit line {kind} ({shown}) is no relocation's: a fit names at most one section with "
                       "+ and one other with -")
    return out


def a16_object_problems(h: Header, builds: list[tuple[str, str, bytes]]) -> list[str]:
    """The "; A16" lines recomputed from the build files (match_builds): the placement link gives the sections
    and the fits, which must be the header's exactly (each fit as its type, the multiset of its signed sections
    and its offset range), and each section's output alignment; the object gives the least alignment of each
    kind of input section. A claimed alignment above either is a narrowing."""
    probs = []
    least, link_secs = None, None
    for path, which, data in builds:
        try:
            if which == "object":
                least = least_alignment_from_object(data)
            else:
                link_secs, fits, why = a16_lines_from_link(data)
                probs += [f"--object {path}: {w}" for w in why]
                names = [v for v, *_ in h.a16_sections]
                if [(a, n) for a, n, _, _ in link_secs] != [(a, n) for _, a, n, _ in h.a16_sections]:
                    probs.append(f"--object {path}: its sections are not the header's A16 sections")
                else:
                    want = sorted((_fit_key(kd, ([(1, names[p_])] if p_ is not None else []) +
                                            ([(-1, names[m])] if m is not None else [])), lo, hi)
                                  for kd, p_, m, lo, hi in fits)
                    have = sorted((_fit_key(kd, signs), lo, hi) for kd, signs, lo, hi in h.a16_fits)
                    if want != have:
                        probs.append(f"--object {path}: the A16 fit lines are not the fits of its relocations")
                    for (var, *_rest), (_, _, align, kind) in zip(h.a16_sections, link_secs):
                        if h.a16_kinds.get(var, kind) != kind:
                            probs.append(f"--object {path}: A16 section {var} is {kind}, not {h.a16_kinds[var]}")
        except (ValueError, IndexError) as e:
            probs.append(f"--object {path}: can't read it as drdoom's build ({e})")
    for k, (var, _, _, align) in enumerate(h.a16_sections):
        kind = h.a16_kinds.get(var)
        if least is not None and kind is not None and align > least.get(kind, 1):
            probs.append(f"A16 section {var} claims alignment {align:#x}, more than the least aligned {kind} section "
                         f"of the object ({least.get(kind, 1):#x})")
        if link_secs is not None and k < len(link_secs) and align > link_secs[k][2]:
            probs.append(f"A16 section {var} claims alignment {align:#x}, more than the placement link gives it")
    return probs


def a16_note(builds: list[tuple[str, str, bytes]]) -> str:
    """What a placed certificate's "; A16" lines were taken on trust for, given the build files that matched."""
    have = {w for _, w, _ in builds}
    if have >= {"object", "link"}:
        return ""
    if "link" in have:
        return ("its A16 sections and fits were recomputed from the placement link, but not the least alignment of "
                "each kind: give the build's <func>.o (--object) to recompute it")
    if "object" in have:
        return ("its \"; A16\" sections and relocation fits were taken as given (the object alone gives only the "
                "least alignments): give the placement link <func>.own.elf (--object) to recompute them")
    return ("its \"; A16\" lines (sections, relocation fits) were taken as given: pass the build's <func>.o and "
            "<func>.own.elf with --object to recompute them")


def a16_problems(h: Header, text: str, opts: Options, where: str,
                 builds: list[tuple[str, str, bytes]] | None = None) -> list[str]:
    """What is wrong with a certificate's A16 (the placement of the C's own sections): the placement
    variables it declares must be the header's sections; only assertions named assume_A16_* may mention them;
    and those must say no more than the header's "; A16" lines and recheck's own limits allow (z3 shows the
    rebuilt A16 implies them). A certificate whose A16 assertions were narrowed, say to drdoom's own layout,
    proves the claim for fewer placements than its header states."""
    forms = top_level_forms(text)
    declared = []
    for f in forms:
        m = re.match(r"\(declare-(?:fun|const)\s+(\S+)", f)
        if m and OWN_VAR.fullmatch(m.group(1)):
            declared.append(m.group(1))
    named, _ = named_assertions(text)
    a16 = [(n, b) for n, b in named if n.startswith("assume_A16_")]
    if not (declared or a16 or h.a16 or h.a16_sections):
        return []
    probs = [f"{where}: the \"; A16\" header line {ln[:60]!r} doesn't parse" for ln in h.a16_bad]
    if not h.a16 or not h.a16_sections:
        return probs + [f"{where}: it declares placement variables or has assume_A16_* assertions, but its header "
                        "has no A16 lines saying what they are built from"]
    listed = [v for v, *_ in h.a16_sections]
    if sorted(declared) != sorted(listed) or len(set(listed)) != len(listed):
        probs.append(f"{where}: the placement variables it declares ({', '.join(sorted(declared)) or 'none'}) are "
                     f"not the header's A16 sections ({', '.join(listed)})")
    for n, b in named:
        if not n.startswith("assume_A16_") and OWN_VAR.search(b):
            probs.append(f"{where}: {n} mentions a placement variable; only the assume_A16_* assertions may say "
                         "where the C's own sections go")
    if not a16:
        return probs + [f"{where}: no assertion is named assume_A16_*"]
    probs += [f"{where}: {w}" for w in a16_header_problems(h, named, opts)]
    probs += [f"{where}: {w}" for w in a16_fit_shape_problems(h)]
    if builds is None:
        builds, why = match_builds(h, opts.objects, [])
        probs += [f"{where}: {w}" for w in why]
    probs += [f"{where}: {w}" for w in a16_object_problems(h, builds)]
    expected, why = a16_expected(h)
    probs += [f"{where}: {w}" for w in why]
    if why:
        return probs
    decls = [f for f in forms if f.startswith(("(declare-", "(define-"))]
    script = "\n".join(decls + [f"(assert {_conj(expected)})", f"(assert (not {_conj([b for _, b in a16])}))",
                                "(check-sat)"]) + "\n"
    answers, err, _ = run_z3(opts.z3, script, opts.timeout)
    if answers != ["unsat"]:
        probs.append(f"{where}: its assume_A16_* assertions say more than A16 as its header states it (z3 answers "
                     f"{'/'.join(answers) or err[:80] or 'nothing'} where unsat shows they follow): the placement "
                     "was narrowed, so the proof covers fewer placements than claimed")
    return probs


def check_set(main: Path, opts: Options, expect: dict[str, str] | None = None,
              also: dict[str, Path] | None = None, source: Path | None = None) -> list[FileResult]:
    """A main certificate and its companions (<stem>.lemmas/.pairs/.original/.link/.assumptions/.feasible/
    .recursion.smt2 next to it, or as given). source: the recovered C to check the header's hash against."""
    expect = expect or {}
    stem, folder = stem_of(main), main.parent
    companions = {s: folder / f"{stem}{s}" for s in COMPANIONS}
    for s, p in (also or {}).items():
        if s not in BUILD_SUFFIXES:         # the build files are matched to the header in the A16 check
            companions[s] = p
    have = {s: p for s, p in companions.items() if p.exists()}
    text = {s: p.read_text(errors="replace") for s, p in have.items()}
    main_text = main.read_text(errors="replace")
    h = parse_header(main_text)
    legacy = h.format < 2
    results = []
    pairs_ok: dict[str, bool] = {}
    pairs_res = None
    if ".pairs.smt2" in have:
        p = have[".pairs.smt2"]
        pairs_res = check_file(p, opts, expect.get(p.name, "unsat"), "pairs")
        link = pairs_link(opts.z3, opts.timeout, main_text, text[".pairs.smt2"])
        if link:
            pairs_res.problems.append(f"not linked to {main.name}: {link}")
        pairs_res.problems += [f"{p_} ({main.name})" for p_ in pairs_prelude_problems(main_text, text[".pairs.smt2"])]
        ph = parse_header(text[".pairs.smt2"])
        if ph.assumes != h.assumes or ph.a17 != h.a17 or ph.a19 != h.a19:
            pairs_res.problems.append(f"its ASSUMES (or A17) lines differ from {main.name}'s")
        judge(pairs_res)
        pairs_ok = {c.solver: c.all_are("unsat") for c in pairs_res.checks} if pairs_res.ok else {}
    mres = check_file(main, opts, expect.get(main.name, "unsat"))
    if mres.kind != "query":
        # An .original.smt2 is not solved without --originals, and a block file's answers are its blocks': neither
        # answers the certificate's question, so neither may stand as the certificate (soundness review 13).
        mres.problems.append(f"is a {mres.kind} file, not a certificate query")
    proof = mres.expect == "unsat"
    mres.problems += a19_problems(h, main_text, main.name)
    if proof and h.noreturn_library:
        # A18 has no label (no ASSUMES line): say what the proof takes on the library functions' names.
        mres.notes.append("rests on drdoom's assumption A18 (library functions taken by their name to never return): "
                          + ", ".join(h.noreturn_library))

    def need(msg: str, res: FileResult = mres) -> None:
        """A failure; with --allow-legacy, a note for a format-1 certificate (written before the check)."""
        if legacy and opts.allow_legacy:
            res.notes.append(f"{msg} (format-1 certificate, allowed by --allow-legacy)")
        else:
            res.problems.append(msg)

    after: list[FileResult] = []
    lres = None
    if ".lemmas.smt2" in have:          # first: a rewritten feasibility query is used only if these are proven
        p = have[".lemmas.smt2"]
        lres = check_file(p, opts, expect.get(p.name, "unsat"), "lemmas")
        about = header_lines(text[".lemmas.smt2"])[:1]
        want = f"{h.a_label} vs {h.b_label} ({h.arch})"
        if h.a_label and about and not about[0].endswith(want):
            lres.problems.append(f"its header ({about[0]!r}) is not about {want!r}")
        if not h.normalised:
            lres.notes.append(f"{main.name} does not say it is normalised")
        judge(lres)
    # A rewritten form of the feasibility queries (drdoom/prune.py) and its link: present, they must be right.
    alt_rows: list[FileResult] = []
    others: dict[str, str] = {}
    pres = None
    alt = [s for s in (".feasible.pruned.smt2", ".feasible.link.smt2") if s in have]
    if alt:
        rows = {s: FileResult(have[s], "feasible.pruned" if "pruned" in s else "feasible.link",
                              "unsat" if "pruned" in s else "follows") for s in alt}
        alt_rows = list(rows.values())
        missing = [s for s in (".feasible.smt2", ".feasible.pruned.smt2", ".feasible.link.smt2", ".lemmas.smt2")
                   if s not in have]
        if missing:
            alt_rows[0].problems.append(f"it needs {', '.join(stem + s for s in missing)}, which is missing")
        else:
            pres = rows[".feasible.pruned.smt2"]
            others = feasible_alternative(main.name, h, text[".feasible.smt2"], pres, rows[".feasible.link.smt2"],
                                          text, opts)
            if others and not lres.ok:
                others = {}
                pres.notes.append(f"not used: {stem}.lemmas.smt2, which its link rests on, did not pass")
    if not proof and (h.a16 or h.a16_sections):
        # An --object given for a counterexample's build is matched here (a proof matches it in its A16 check).
        local = [p for p in [folder / f"{stem}{s_}" for s_ in BUILD_SUFFIXES] +
                 [q for s_, q in (also or {}).items() if s_ in BUILD_SUFFIXES] if p.is_file()]
        builds, why = match_builds(h, opts.objects, list(dict.fromkeys(local)))
        opts.objects_used.update(path for path, _, _ in builds)
        mres.problems += why + a16_object_problems(h, builds)
    # The files given are checked against the header's sha256 lines whatever the answer (soundness review 22: on
    # a counterexample set, a wrong --source, --code-a or --code-b passed).
    mres.problems += hash_problems(h, opts, source)
    opts.hashes_checked.append(main.name)
    if h.sha_lines and (sorted(h.part_lines) != sorted(h.sha_lines) or len(set(h.sha_lines)) != len(h.sha_lines)):
        # drdoom writes one "; sha256 A cold part" line per "; split-off cold part of A" line (review R4).
        # (A header with no sha256 line at all is an older drdoom's: see the note below.)
        mres.problems.append("the header's cold parts of A (" + ", ".join(f"{a:#x}" for a in h.part_lines)
                             + ") and their sha256 lines (" + ", ".join(f"{a:#x}" for a in h.sha_lines)
                             + ") do not name the same addresses one to one")
    if opts.code_a is not None and h.a_parts and not h.sha_parts:
        mres.notes.append("the header names cold parts of A but has no sha256 of them (a certificate from an "
                          "older drdoom): --code-a checked the main part only")
    if proof:
        if h.normalised and ".lemmas.smt2" not in have:
            mres.problems.append(f"the header says it is normalised, but {stem}.lemmas.smt2 is missing")
        if h.normalised and ".original.smt2" not in have:
            mres.problems.append(f"the header says it is normalised, but {stem}.original.smt2 is missing: nothing "
                                 "shows that its answer is the original question's")
        # The assumptions: told apart from the question by name, and satisfiable on their own.
        base = text.get(".original.smt2", main_text) if h.normalised else main_text
        named, rest = named_assertions(base)
        if legacy:
            need("format-1 certificate: its assumptions are not named, so nothing shows they are satisfiable, and "
                 "its header has no sha256 of the code")
        elif not named:
            mres.problems.append("no assertion is named assume_*: the assumptions can't be told from the question")
        else:
            if len(rest) != 1:
                mres.problems.append(f"{len(rest)} assertions are not named assume_*; a certificate has exactly one "
                                     "(the question)")
            if h.normalised and ".original.smt2" in have:
                mnamed, mrest = named_assertions(main_text)
                if [n for n, _ in mnamed] != [n for n, _ in named] or len(mrest) != len(rest):
                    mres.problems.append(f"its named assumptions are not those of {stem}.original.smt2")
            answers, err, _ = run_z3(opts.z3, assumptions_script(base), opts.timeout)
            if answers != ["sat"]:
                mres.problems.append(f"z3 answers {'/'.join(answers) or err[:80] or 'nothing'} to the named "
                                     "assumptions alone (must be sat): the unsat answer may hold for no input at all")
            if h.sha_a is None or h.sha_b is None:
                mres.problems.append("the header has no sha256 of the original and recompiled bytes")
            probs_, notes_ = assumption_problems(h, base, named, (stem + ".original.smt2") if h.normalised
                                                 else main.name, opts)
            mres.problems += probs_
            mres.notes += notes_
            # A16: the placement of the C's own sections, rebuilt from the header (in both queries when the
            # main one is normalised: the link ties the questions, not what each assumes).
            local = [p for p in [folder / f"{stem}{s_}" for s_ in BUILD_SUFFIXES] +
                     [q for s_, q in (also or {}).items() if s_ in BUILD_SUFFIXES] if p.is_file()]
            builds, why = match_builds(h, opts.objects, list(dict.fromkeys(local)))
            opts.objects_used.update(path for path, _, _ in builds)
            if h.a16 or h.a16_sections:
                mres.problems += why
            for where, t_ in ([(main.name, main_text)] + ([(stem + ".original.smt2", base)] if base is not main_text
                                                          else [])):
                mres.problems += a16_problems(parse_header(t_) if t_ is not main_text else h, t_, opts, where, builds)
            if h.a16 and a16_note(builds):
                mres.notes.append(a16_note(builds))
            matched = {path for path, _, _ in builds}
            for o in opts.objects:
                if o in matched or not (h.a16 or h.a16_sections):
                    continue
                if opts.defer_objects:
                    mres.notes.append(f"--object {o} is not this certificate's build (its sha256 is in neither A16 "
                                      "line): not used for it")
                else:
                    mres.problems.append(f"--object {o}: its sha256 is neither the header's object nor its "
                                         "placement link")
        if ".assumptions.smt2" in have:
            p = have[".assumptions.smt2"]
            ares = check_file(p, opts, "sat", "assumptions")
            if [n for n, _ in named_assertions(text[".assumptions.smt2"])[0]] != [n for n, _ in named]:
                ares.problems.append(f"its assumptions are not the ones named in {main.name}")
            after.append(ares)
        if h.unrolled is not None:
            if ".feasible.smt2" not in have:
                mres.problems.append(f"the header says no input reaches a path past K={h.unrolled}, but "
                                     f"{stem}.feasible.smt2 (which shows it) is missing")
        if h.bounded_feasible and ".feasible.smt2" not in have:
            mres.problems.append(f"the header says the bound rests on {stem}.feasible.smt2, which is missing")
        base_name = (stem + ".original.smt2") if h.normalised else main.name
        if not legacy:
            probs_, notes_ = bound_problems(h, base, named, base_name)
            probs2, notes2 = self_call_problems(h, base, ".recursion.smt2" in have)
            mres.problems += probs_ + probs2
            mres.notes += notes_ + notes2
            if h.format < 3 and not (h.bounded or h.unrolled is not None or h.recursive):
                mres.notes.append(f"format {h.format}: a loop bound and the recursive-call rule would be marked only "
                                  "by header lines, so a BOUNDED or recursive certificate with those lines deleted "
                                  "reads as this one does (format 3 marks both in the query)")
        if ".feasible.smt2" in have:
            p = have[".feasible.smt2"]
            fres = check_file(p, opts, expect.get(p.name, "unsat"), "feasible", others, pres)
            _, blocks, _ = split_blocks(text[".feasible.smt2"], "feasible")
            for name, body in blocks:
                if named_assertions(body)[0] != named:
                    fres.problems.append(f"query {name!r}: its assumptions are not those of {base_name}")
            probs_, notes_ = feasible_problems(main.name, h, text[".feasible.smt2"], named, base_name, base)
            fres.problems += probs_
            fres.notes += notes_
            if h.unrolled is None and not h.bounded_feasible:
                fres.notes.append(f"{main.name}'s header doesn't say it rests on this file (no UNROLLED line)")
            after.append(fres)
        # The recursive-call rule's side conditions (A15): every block unsat, tied by header and assumptions.
        if h.recursive and ".recursion.smt2" not in have:
            mres.problems.append(f"the header says recursive calls were proven by induction (A15), but "
                                 f"{stem}.recursion.smt2 (its side conditions) is missing")
        if ".recursion.smt2" in have:
            p = have[".recursion.smt2"]
            rres = check_file(p, opts, expect.get(p.name, "unsat"), "recursion")
            rres.problems += recursion_problems(main.name, h, text[".recursion.smt2"], named, base_name, base)
            if not h.recursive:
                rres.notes.append(f"{main.name}'s header doesn't say it rests on this file (no 'Recursive calls' "
                                  "line)")
            after.append(rres)
    ores = None
    if ".original.smt2" in have:
        p = have[".original.smt2"]
        ores = check_file(p, opts, expect.get(p.name, "unsat"), "original")
        oh = parse_header(text[".original.smt2"])
        if (oh.bound, oh.bounded, oh.assumes, oh.unrolled, oh.a17) != (h.bound, h.bounded, h.assumes, h.unrolled,
                                                                       h.a17):
            ores.problems.append(f"its header (bound, ASSUMES lines) differs from {main.name}'s")
        ores.problems += a19_problems(oh, text[".original.smt2"], p.name)
        if oh.a19 != h.a19:
            ores.problems.append(f"its header's A19 floor lines differ from {main.name}'s")
        if (oh.noreturn_code, oh.noreturn_library) != (h.noreturn_code, h.noreturn_library):
            ores.problems.append(f"its header's 'never returns' lines (A12, A18) differ from {main.name}'s")
        # The same functions and code (a hash only one of the two has, as in a header from before it, is not
        # compared: the main's is checked against the files given).
        both = [(x, y) for x, y in ((oh.sha_c, h.sha_c), (oh.sha_parts or None, h.sha_parts or None))
                if x is not None and y is not None]
        if (oh.a_label, oh.a_addr, oh.sha_a, oh.sha_b) != (h.a_label, h.a_addr, h.sha_a, h.sha_b) or \
                any(x != y for x, y in both):
            ores.problems.append(f"its header (the functions, their sha256 lines) differs from {main.name}'s")
        judge(ores)
    # The link: every input the original query allows, the normalised one allows too (link_check).
    kres = None
    if proof and h.normalised:
        original_unsat = ores is not None and ores.ok and any(c.all_are("unsat") for c in ores.checks)
        if ".link.smt2" in have and ".original.smt2" in have and ".lemmas.smt2" in have:
            p = have[".link.smt2"]
            print(f"checking {p.name} (congruence)", file=sys.stderr, flush=True)
            t0 = time.monotonic()
            why = link_check(text[".original.smt2"], main_text, text[".lemmas.smt2"], text[".link.smt2"], opts.z3,
                             opts.timeout)
            kres = FileResult(p, "link", "follows")
            kres.checks.append(Check("recheck", [("link", "fails" if why else "follows", time.monotonic() - t0)]))
            if why:
                kres.problems.append(f"does not tie {main.name} to {stem}.original.smt2: {why}")
            judge(kres)
        elif ".link.smt2" not in have and not original_unsat:
            need(f"{stem}.link.smt2 is missing, so nothing ties the normalised query to {stem}.original.smt2 (or "
                 "check the original itself with --originals)")
    judge(mres, pairs_ok)
    results.append(mres)
    if lres is not None:
        results.append(lres)
    if kres is not None:
        results.append(kres)
    if pairs_res is not None:
        results.append(pairs_res)
    if ores is not None:
        results.append(ores)
    for r in after:
        judge(r)
        results.append(r)
    for r in alt_rows:              # a second way to prove the blocks: judged by its shape and link, not answers
        r.ok = not r.problems
        results.append(r)
    return results


# ------------------------------------------------------------------------------------------- report.json

def verdict_text(f: dict) -> str:
    """The verdict as drdoom shows it ("PROVEN", "BOUNDED (K=8)", "PROVEN (assumes return type int)")."""
    v, k = f.get("verdict"), (f.get("prover") or {}).get("bound")
    assumes = "; ".join(f.get("assumes") or [])
    if v in ("BOUNDED", "BOUNDED_ASSUMING"):
        inner = ", ".join(p for p in (f"K={k}" if k is not None else "", f"assumes {assumes}" if assumes else "") if p)
        return f"BOUNDED ({inner})" if inner else "BOUNDED"
    if v == "PROVEN_ASSUMING":
        return f"PROVEN (assumes {assumes})" if assumes else (f.get("label") or v)
    return str(v)


def header_verdict_text(h: Header) -> str:
    """What the certificate's header says, in the same words as verdict_text (labels as ASSUMES lines)."""
    if h.bounded:
        inner = ", ".join(p for p in (f"K={h.bound}" if h.bound is not None else "",
                                      "assumes ..." if h.assumes or h.a17 else "") if p)
        return f"BOUNDED ({inner})" if inner else "BOUNDED"
    return "PROVEN (assumes ...)" if h.assumes or h.a17 else "PROVEN"


def label_problems(assumes: list[str], h: Header) -> list[str]:
    """Each label the report names must show up in the certificate's ASSUMES lines. drdoom writes the
    detail there, not the label itself: "return type int" -> "... (return type int)"; "argument types of g"
    -> lines starting "g uses only bits" or "g reads no argument register"; "result types of g" -> "g returns".
    Other labels (e.g. the return-width ones) are written word for word."""
    out = []
    lines = h.assumes
    for lab in assumes:
        m = re.fullmatch(r"(argument|result) types of (.*)", lab)
        t = re.match(r"the functions? (?:its tail calls? jumps? to|it reaches by a tail call or by a call that never "
                     r"returns) \((.*)\) reads? only what a call passes", lab)
        if t and "(assumption A17)" in lab:
            # equiv.tail_entry_label: each target named must have its "A17: <name> at 0x..." line.
            ok = all(any(ln.startswith(f"A17: {n.strip()} at 0x") for ln in lines) for n in t.group(1).split(","))
        elif lab.startswith("return type "):
            ok = any(f"({lab})" in ln for ln in lines)
        elif m:
            names = [n.strip() for n in m.group(2).split(",")]
            verbs = (" uses only bits", " reads no argument register") if m.group(1) == "argument" else (" returns ",)
            ok = all(any(ln.startswith(n + v) for ln in lines for v in verbs) for n in names)
        else:
            ok = any(lab == ln or lab in ln for ln in lines)
        if not ok:
            out.append(f"label {lab!r} has no matching ASSUMES line in the certificate")
    if lines and not assumes:
        out.append(f"the certificate has {len(lines)} ASSUMES line(s), the report names no assumption")
    return out


def a17_problems(h: Header) -> list[str]:
    """A tail-call target taken for a C function on assumption A17 makes the claim an assumed one: each
    "; tail call to a function entry (A17)" line (or "; call to a function entry that never returns (A17)" line)
    needs its "; ASSUMES ...: A17: <the same line>" line, and the
    other way round (drdoom writes both: equiv.a17_assumes_line)."""
    have = {ln[len("A17: "):] for ln in h.assumes if ln.startswith("A17: ")}
    out = [f"the header rests on A17 for {ln.split(' at 0x', 1)[0]!r} but has no ASSUMES line for it"
           for ln in h.a17 if ln not in have]
    out += [f"an ASSUMES line names A17 for {ln.split(' at 0x', 1)[0]!r}, which no A17 line in the header names"
            for ln in sorted(have - set(h.a17))]
    return out


def entry_problems(f: dict, h: Header) -> list[str]:
    """A report entry and the certificate it points at must be about the same function: the header's
    "; A = original <name> @ <entry>" names the entry's address and one of its names (drdoom labels the
    original with the name the recovered C gives it; orig_name, the binary's, is accepted too). Otherwise a
    report.json can say one function is proven while pointing at another function's genuine certificate."""
    out = []
    try:
        entry = int(str(f.get("entry")), 16)
    except ValueError:
        entry = None
    if h.a_addr is None or not h.a_label:
        return ["the certificate's header has no \"; A = <label> @ <address>\" line to compare the entry with"]
    if entry != h.a_addr:
        out.append(f"the certificate is about {h.a_label} @ {h.a_addr:#x}, not the entry at {f.get('entry')}")
    names = [n for n in (f.get("name"), f.get("orig_name")) if isinstance(n, str) and n]
    if h.a_label not in [f"original {n}" for n in names]:
        out.append(f"the certificate's A is {h.a_label!r}, not 'original {names[0] if names else '?'}'")
    return out


def resolve(p: str | None, folder: Path) -> Path | None:
    """A path from report.json: as written, else the same file name in the report's folder (moved output)."""
    if not p or "\n" in p:
        return None
    q = Path(p)
    if q.is_file():
        return q
    r = folder / q.name
    return r if r.is_file() else None


def check_report(report: Path, opts: Options) -> tuple[list[FileResult], list[str], list[str]]:
    """(certificate results, mismatches, notes) for one drdoom output folder."""
    folder = report.parent
    mism, notes, results = [], [], []
    try:
        doc = json.loads(report.read_text())
    except (OSError, ValueError) as e:
        return [], [f"{report}: not readable JSON ({e})"], []
    if not isinstance(doc.get("report_hmac", doc.get("signature")), str):
        msg = f"{report}: no report_hmac (the HMAC itself needs the local key and is not verified here)"
        (notes if opts.allow_unsigned else mism).append(msg)
    funcs = doc.get("functions") or []
    counts: dict[str, int] = {}
    for f in funcs:
        counts[f.get("verdict")] = counts.get(f.get("verdict"), 0) + 1
    if isinstance(doc.get("counts"), dict) and doc["counts"] != counts:
        mism.append(f"{report}: counts {doc['counts']} do not match the functions listed {counts}")
    seen: set[Path] = set()
    for f in funcs:
        who = f"{f.get('name') or f.get('orig_name')} @ {f.get('entry')}"
        v = f.get("verdict")
        if v not in CERTIFIED:
            continue
        cert = resolve(f.get("certificate"), folder)
        if cert is None:
            mism.append(f"{who}: {verdict_text(f)} but no certificate file ({f.get('certificate')!r})")
            continue
        if cert.parent.resolve() != folder.resolve():
            notes.append(f"{who}: certificate is outside the report's folder ({cert})")
        seen.add(cert.resolve())
        extra = {}
        for suffix, p in (f.get("certificate_extra") or {}).items():
            q = resolve(p, folder)
            if q is None:
                mism.append(f"{who}: report lists {suffix} ({p!r}) but the file is missing")
            else:
                extra[suffix] = q
                seen.add(q.resolve())
        h = parse_header(cert.read_text(errors="replace"))
        mism += [f"{who}: {p}" for p in entry_problems(f, h)]
        want, got = verdict_text(f), header_verdict_text(h)
        base = "BOUNDED" if v.startswith("BOUNDED") else "PROVEN"
        if h.bounded != (base == "BOUNDED"):
            mism.append(f"{who}: report says {want}, certificate header says {got}")
        k = (f.get("prover") or {}).get("bound")
        if base == "BOUNDED" and h.bound != k:
            mism.append(f"{who}: report says K={k}, certificate header says K={h.bound}")
        if v.endswith("_ASSUMING") != bool(h.assumes or h.a17):
            mism.append(f"{who}: report says {want}, certificate header has {len(h.assumes)} ASSUMES line(s)"
                        + (f" and {len(h.a17)} A17 line(s)" if h.a17 else ""))
        mism += [f"{who}: {p}" for p in a17_problems(h)]
        if v.endswith("_ASSUMING") and not f.get("assumes"):
            mism.append(f"{who}: verdict {v} but the report names no assumption")
        if not v.endswith("_ASSUMING") and f.get("assumes"):
            mism.append(f"{who}: verdict {v} but the report names assumptions {f.get('assumes')}")
        mism += [f"{who}: {p}" for p in label_problems(f.get("assumes") or [], h)]
        if f.get("assumes"):
            label = f"{base} (assumes {'; '.join(f['assumes'])})"
            if f.get("label") and f["label"] != label:
                mism.append(f"{who}: label {f['label']!r} does not match its assumptions ({label!r})")
        if h.clang is not None and doc.get("clang") is not None:
            if h.clang != doc.get("clang") or (h.flags or "") != " ".join(doc.get("cflags") or []):
                mism.append(f"{who}: the certificate's compiler line differs from report.json's clang/cflags")
        rs = check_set(cert, opts, also=extra, source=resolve(f.get("c_file"), folder))
        for r in rs:
            r.claim = want
            if r.path.resolve() not in seen:
                notes.append(f"{who}: report.json does not list {r.path.name}, found next to the certificate")
                seen.add(r.path.resolve())
        results += rs
    for p in sorted(folder.glob("*.smt2")):
        if p.resolve() not in seen and not p.name.endswith(".original.smt2"):
            notes.append(f"{p.name} is in the folder but not in report.json (checked on its own below)")
    return results, mism, notes


def check_verdict_json(vj: Path, opts: Options) -> tuple[list[FileResult], list[str], list[str]]:
    """An examples/ folder: verdict.json names each file's expected answer and the verdict."""
    folder = vj.parent
    doc = json.loads(vj.read_text())
    expect = {}
    mism, notes, results = [], [], []
    for name, what in (doc.get("files") or {}).items():
        if name.endswith(".smt2"):
            if Path(name).name != name or "\\" in name:
                # check_set looks answers up by the file's own name: q/clamp.smt2's "sat" was never read, and
                # the query was checked as unsat under a COUNTEREXAMPLE claim (soundness review 14).
                mism.append(f"{vj}: lists {name}, which is not a plain file name in its folder")
                continue
            expect[name] = "sat" if str(what).startswith("sat") else "unsat"
    mains = [folder / n for n in expect if not n.endswith(COMPANIONS)]
    for n in expect:
        if not (folder / n).is_file():
            mism.append(f"{vj}: lists {n}, which is missing")
    # The answers verdict.json lists must be the ones its verdict needs: a PROVEN or BOUNDED claim rests on
    # unsat answers (the assumption file, checked sat, is not read from here), a counterexample on a sat
    # main query. Otherwise "sat" beside a certified verdict would pass the set (soundness review 11).
    v = doc.get("verdict")
    # Every certificate in the folder is one verdict.json answers for: one it leaves out would be checked as a
    # loose file, with no claim tied to its header (soundness review 12).
    for q in sorted(folder.glob("*.smt2")):
        if q.name not in expect:
            mism.append(f"{vj}: does not list {q.name}, which the folder holds")
    if not any(not n.endswith(COMPANIONS) for n in expect):
        mism.append(f"{vj}: lists no main certificate")
    for n, e in expect.items():
        main = not n.endswith(COMPANIONS)
        if v in CERTIFIED and e == "sat" and not n.endswith(".assumptions.smt2"):
            mism.append(f"{vj}: says {v} but lists {n} as sat")
        elif v == "COUNTEREXAMPLE" and main and e != "sat":
            mism.append(f"{vj}: says COUNTEREXAMPLE but lists {n} as unsat")
        elif v not in CERTIFIED and v != "COUNTEREXAMPLE" and main:
            mism.append(f"{vj}: a verdict {v!r} that recheck cannot check")
    for m in mains:
        if not m.is_file():
            continue
        h = parse_header(m.read_text(errors="replace"))
        v = doc.get("verdict")
        if v in CERTIFIED:
            base = "BOUNDED" if v.startswith("BOUNDED") else "PROVEN"
            if h.bounded != (base == "BOUNDED"):
                mism.append(f"{m.name}: verdict.json says {v}, header says {header_verdict_text(h)}")
            if base == "BOUNDED" and h.bound != doc.get("bound"):
                mism.append(f"{m.name}: verdict.json says K={doc.get('bound')}, header says K={h.bound}")
            if v.endswith("_ASSUMING") != bool(h.assumes or h.a17):
                mism.append(f"{m.name}: verdict.json says {v}, header has {len(h.assumes)} ASSUMES line(s)")
            mism += [f"{m.name}: {p}" for p in a17_problems(h)]
        rs = check_set(m, opts, expect=expect)
        for r in rs:
            r.claim = str(v) + (f" (K={doc.get('bound')})" if doc.get("bound") else "")
        results += rs
    return results, mism, notes


# ------------------------------------------------------------------------------------------- driver

def collect(paths: list[Path], opts: Options) -> tuple[list[FileResult], list[str], list[str]]:
    results, mism, notes = [], [], []
    done: set[Path] = set()

    def add(rs, ms, ns):
        results.extend(rs)
        mism.extend(ms)
        notes.extend(ns)
        for r in rs:
            done.add(r.path.resolve())

    loose: list[Path] = []
    for p in paths:
        if p.is_file():
            loose.append(p)
            continue
        if not p.is_dir():
            mism.append(f"{p}: no such file or folder")
            continue
        for d in sorted({q.parent for q in p.rglob("*") if q.name in ("report.json", "verdict.json")} | {p}):
            if (d / "report.json").is_file() and (d / "verdict.json").is_file():
                mism.append(f"{d}: holds both report.json and verdict.json; which one the certificates answer to is "
                            "not clear")
            if (d / "report.json").is_file():
                add(*check_report(d / "report.json", opts))
            elif (d / "verdict.json").is_file():
                add(*check_verdict_json(d / "verdict.json", opts))
        loose += sorted(q for q in p.rglob("*.smt2") if q.resolve() not in done)
    # Loose files: group by stem, check each main certificate with its companions.
    for q in loose:
        if q.resolve() in done:
            continue
        kind = kind_of(q, q.read_text(errors="replace"))
        if kind == "original" and q in paths:          # named on the command line: check it, however slow
            r = check_file(q, dataclasses.replace(opts, originals=True), kind=kind)
            judge(r)
            add([r], [], [])
            continue
        if kind in ("lemmas", "pairs", "original", "link", "assumptions", "feasible", "recursion", "feasible.pruned",
                    "feasible.link"):
            main = q.parent / f"{stem_of(q)}.smt2"
            if main.is_file() and main != q:
                q = main
            else:
                r = check_file(q, opts, kind=kind)
                judge(r)
                add([r], [], [])
                continue
        add(check_set(q, opts), [], [])
    return results, mism, notes


def table(results: list[FileResult], use_cvc5: bool, roots: list[Path]) -> str:
    """One row per file. Paths are shown from the current folder, else from the folder given on the
    command line that holds them."""
    bases = [Path.cwd()] + [r.resolve().parent for r in roots]

    def rel(p: Path) -> str:
        for b in bases:
            try:
                return str(p.resolve().relative_to(b))
            except ValueError:
                continue
        return str(p)

    claims = any(r.claim for r in results)
    rows = [["file"] + (["claim"] if claims else []) + ["kind", "expect", "z3"] + (["cvc5"] if use_cvc5 else [])
            + ["result"]]
    for r in results:
        by = {c.solver: c.short() for c in r.checks}
        status = "ok" if r.ok else "FAIL"
        if r.ok and r.checks and all(c.skipped for c in r.checks):
            status = "skipped"
        first = by.get("z3", by.get("recheck", "-"))            # the link check is recheck's own
        rows.append([rel(r.path)] + ([r.claim or "-"] if claims else []) + [r.kind, r.expect, first] +
                    ([by.get("cvc5", "-")] if use_cvc5 else []) + [status])
    widths = [max(len(row[i]) for row in rows) for i in range(len(rows[0]))]
    lines = ["  ".join(c.ljust(w) for c, w in zip(row, widths)).rstrip() for row in rows]
    lines.insert(1, "  ".join("-" * w for w in widths))
    return "\n".join(lines)


WHAT_A_PASS_SHOWS = """\
What a pass shows: the solvers give the answers these files claim, each companion file is tied to its
certificate, the assumptions are the ones drdoom states (recheck rebuilds the generic ones), and the hashes
match the files given. What it does not show: that these are the files drdoom wrote, or that each question
is about the hashed code. Nothing ties a query's question to the bytes, so a question edited after the fact
(or `false`) passes with the right hashes. Trust that part to where the files came from, or re-derive the
queries with drdoom (README.md, "What a pass means")."""


def main(argv: list[str] | None = None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    if argv[:1] == ["--_cvc5-worker"]:
        return cvc5_worker(int(argv[1]))
    ap = argparse.ArgumentParser(description="Re-check DrDoom certificates with z3 (and cvc5, if installed), "
                                             "without DrDoom.")
    ap.add_argument("paths", nargs="+", type=Path, help=".smt2 files, or folders (drdoom output folders with "
                                                        "report.json, or any folder holding certificates)")
    ap.add_argument("--timeout", type=float, default=300,
                    help="wall-clock seconds per query, for each solver (default 300)")
    ap.add_argument("--block-timeout", type=float, default=60,
                    help="wall-clock seconds per block of a lemma, pairs or recursion file (default 60)")
    ap.add_argument("--z3", help="the z3 program to use (default: z3 on PATH, else next to this Python, "
                                 "else `uv run z3`)")
    ap.add_argument("--no-cvc5", action="store_true", help="z3 only, even if the cvc5 package is importable")
    ap.add_argument("--originals", action="store_true",
                    help="also check <name>.original.smt2 (the query before normalisation; can be very slow)")
    ap.add_argument("--allow-unsigned", action="store_true",
                    help="a report.json without report_hmac is a note, not a failure")
    ap.add_argument("--allow-legacy", action="store_true",
                    help="format-1 certificates (no named assumptions, hashes or link): what they can't show is a "
                         "note, not a failure")
    ap.add_argument("--code-a", metavar="FILE[@OFFSET]",
                    help="the original function's bytes (a file of exactly them, or a binary at a file offset), "
                         "checked against the certificate's sha256")
    ap.add_argument("--code-a-part", metavar="FILE[@OFFSET]", action="append", default=[],
                    help="the bytes of a cold part of the original function, once per \"; sha256 A cold part\" "
                         "line, in the header's order (default: read from the binary --code-a names)")
    ap.add_argument("--code-b", metavar="FILE[@OFFSET]", help="the same for the recompiled function's bytes")
    ap.add_argument("--source", metavar="FILE", help="the recovered C (<name>.c), checked against its sha256")
    ap.add_argument("--object", metavar="FILE", action="append", default=[],
                    help="for a placed certificate (A16): the compiled C (<func>.o) or the placement link "
                         "(<func>.own.elf) from drdoom's build folder, checked against the header's sha256 lines; "
                         "the \"; A16\" lines are recomputed from it and must match")
    ap.add_argument("--jobs", type=int, default=min(8, os.cpu_count() or 2),
                    help="z3 processes at once for lemma and pair blocks (default: up to 8)")
    a = ap.parse_args(argv)
    missing = [p for p in a.paths if not p.exists()]
    if missing:
        print(f"recheck: no such file or folder: {', '.join(map(str, missing))}", file=sys.stderr)
        return 2
    z3 = find_z3(a.z3)
    if z3 is None:
        print("recheck: no z3 found. Install it (brew install z3, apt install z3, pip install z3-solver) "
              "or pass --z3 PATH.", file=sys.stderr)
        return 2
    use_cvc5 = not a.no_cvc5 and cvc5_available()
    opts = Options(z3, a.timeout, use_cvc5, a.originals, max(1, a.jobs), a.allow_unsigned, a.block_timeout,
                   a.allow_legacy, a.code_a, a.code_b, a.source, a.code_a_part, a.object, defer_objects=True)
    print(f"z3: {' '.join(z3)} ({z3_version(z3)})")
    if use_cvc5:
        import importlib.metadata
        try:
            ver = importlib.metadata.version("cvc5")
        except importlib.metadata.PackageNotFoundError:
            ver = "?"
        print(f"cvc5: Python API {ver}")
    else:
        print("cvc5: not used" + (" (--no-cvc5)" if a.no_cvc5 else " (the cvc5 package is not importable)"))
    print(f"timeouts: {a.timeout:g} s per query, {a.block_timeout:g} s per lemma, pair or recursion block\n")
    results, mism, notes = collect(a.paths, opts)
    given = [f for f, v in (("--code-a", opts.code_a), ("--code-b", opts.code_b), ("--source", opts.source),
                            ("--code-a-part", opts.code_a_parts)) if v]
    if given and not opts.hashes_checked:
        mism.append(f"{', '.join(given)} given, but no main certificate was checked against them (soundness review 23)")
    for o in opts.objects:
        if o not in opts.objects_used:
            mism.append(f"--object {o}: its sha256 is neither the A16 object nor the placement link of any certificate "
                        "checked")
    if not results and not mism:
        print("recheck: no certificates found", file=sys.stderr)
        return 2
    if results:
        print(table(results, use_cvc5, a.paths))
    problems = [(r, p) for r in results for p in r.problems]
    if problems:
        print("\nProblems:")
        for r, p in problems:
            print(f"  {r.path.name}: {p}")
    if mism:
        print("\nReport mismatches:")
        for m in mism:
            print(f"  {m}")
    unread = [r for r in results for c in r.checks if c.solver == "cvc5" and c.unreadable]
    if unread:
        print("\nNot readable by cvc5 (z3 extensions such as fp.to_ieee_bv; not counted as failures):")
        for r in unread:
            print(f"  {r.path.name}")
    notes = notes + [f"{r.path.name}: {n}" for r in results for n in r.notes]
    if notes:
        print("\nNotes:")
        for n in notes:
            print(f"  {n}")
    print("\n" + WHAT_A_PASS_SHOWS)
    failed = [r for r in results if not r.ok]
    skipped = len([r for r in results if r.ok and all(c.skipped for c in r.checks)])
    checked = [r for r in results if r not in failed and not all(c.skipped for c in r.checks)] + failed
    print(f"\n{len(checked) - len(failed)} file(s) ok, {len(failed)} failed"
          + (f", {skipped} skipped" if skipped else "")
          + (f", {len(mism)} report mismatch(es)" if mism else "")
          + (f", {len(unread)} not readable by cvc5" if unread else "") + ".")
    return 1 if failed or mism else 0


# ------------------------------------------------------------------------------------------- the link check
# A normalised certificate (<name>.smt2) answers for the original query (<name>.original.smt2) only if every
# input the original allows, the normalised query allows too. <name>.link.smt2 says how: each lemma of
# <name>.lemmas.smt2 instantiated (its variables bound to terms of the query by a `let`), with the leaves
# named by zero-argument define-funs. The check below takes the lemma bodies from the lemma file (each
# block is checked unsat there, so every instance is valid), the bindings and definitions from the link
# file (a definition only names a term, a binding only picks the values a valid lemma is used at), and the
# assertions from the two queries, and derives by congruence closure (equalities, function congruence, and
# the lemmas as Horn clauses) that each normalised assertion follows from the original ones. No arithmetic
# is re-derived and nothing in the link file can add a fact: a wrong normaliser leaves some normalised
# assertion underived. Solvers are not used for this step because their own rewriting (z3 splits an OR of
# concatenations, for one) breaks the term structure the argument follows.

def sexp_tokens(text: str) -> list[str]:
    out, i, n = [], 0, len(text)
    while i < n:
        c = text[i]
        if c in " \t\r\n":
            i += 1
        elif c == ";":
            j = text.find("\n", i)
            i = n if j < 0 else j
        elif c in "()":
            out.append(c)
            i += 1
        elif c == "|":
            j = text.find("|", i + 1)
            j = n - 1 if j < 0 else j
            out.append(text[i:j + 1])
            i = j + 1
        elif c == '"':
            j = i + 1
            while j < n and not (text[j] == '"' and (j + 1 >= n or text[j + 1] != '"')):
                j += 2 if text[j] == '"' else 1
            out.append(text[i:j + 1])
            i = j + 1
        else:
            j = i
            while j < n and text[j] not in " \t\r\n();|\"":
                j += 1
            out.append(text[i:j])
            i = j
    return out


# Atoms spelled exactly as SMT-LIB defines them. z3 and cvc5 end a literal at the first character that cannot
# continue it ("#x0x1" is the literal #x0 and then the symbol x1 to them, one atom to sexp_tokens), and read a
# |quoted| reserved word as the word itself; either way a solver and this script would read different terms. A
# control character such as a carriage return may end a comment for a solver and not here. So wherever this script
# reads a form that a solver also reads, any other spelling is refused.
_SYMBOL_CHARS = r"A-Za-z0-9~!@$%^&*_\-+=<>.?/"
PLAIN_ATOM = re.compile(rf"0|[1-9][0-9]*|(?:0|[1-9][0-9]*)\.[0-9]+|#x[0-9A-Fa-f]+|#b[01]+"
                        rf"|[A-Za-z~!@$%^&*_\-+=<>.?/][{_SYMBOL_CHARS}]*|:[{_SYMBOL_CHARS}]+|\|[^|\\]*\|")
QUOTED_SIMPLE = re.compile(rf"[A-Za-z~!@$%^&*_\-+=<>.?/][{_SYMBOL_CHARS}]*")
RESERVED_WORDS = frozenset({"!", "_", "as", "let", "exists", "forall", "match", "par", "BINARY", "DECIMAL",
                            "HEXADECIMAL", "NUMERAL", "STRING"})
CONTROL_CHAR = re.compile(r"[\x00-\x08\x0b-\x1f\x7f]")


def odd_spelling(text: str, toks: list[str] | None = None) -> str | None:
    """The first atom of text (or of its tokens toks) not spelled as SMT-LIB defines it, or a description of a
    control character in it; None if there is neither."""
    m = CONTROL_CHAR.search(text)
    if m:
        return f"a control character {m[0]!r}"
    for t in sexp_tokens(text) if toks is None else toks:
        if t in ("(", ")"):
            continue
        if not PLAIN_ATOM.fullmatch(t):
            return t
        # A quoted symbol never spells a reserved word, a literal or a keyword (z3 reads |let| as let).
        if t.startswith("|") and (QUOTED_SIMPLE.fullmatch(t[1:-1]) is None and PLAIN_ATOM.fullmatch(t[1:-1])
                                  or t[1:-1] in RESERVED_WORDS or t == "||"):
            return t
    return None


def parse_sexps(text: str) -> list:
    """Top-level S-expressions as nested lists of atoms (strings). Refuses (ValueError) an atom not spelled as
    SMT-LIB defines it (odd_spelling), where a solver could read another term than this script."""
    toks = sexp_tokens(text)
    odd = odd_spelling(text, [t for t in toks if not t.startswith('"')])
    if odd:
        raise ValueError(f"{odd[:40]!r} is not spelled as SMT-LIB defines it")
    stack: list[list] = [[]]
    for t in toks:
        if t == "(":
            stack.append([])
        elif t == ")":
            if len(stack) == 1:
                raise ValueError("unbalanced ')'")
            done = stack.pop()
            stack[-1].append(done)
        else:
            stack[-1].append(t)
    if len(stack) != 1:
        raise ValueError("unbalanced '('")
    return stack[0]


def sexp_text(e) -> str:
    """A parsed S-expression printed back (iteratively: terms nest deeper than Python's recursion limit)."""
    if isinstance(e, str):
        return e
    out: list[str] = []
    work: list = [e]
    while work:
        x = work.pop()
        if isinstance(x, str):
            out.append(x)
        elif x is None:
            out.append(")")
        else:
            out.append("(")
            work.append(None)
            for i in range(len(x) - 1, -1, -1):
                work.append(x[i])
                if i:
                    work.append(" ")
    return "".join(out)


def _symbol(s: str) -> str:
    return s[1:-1] if len(s) >= 2 and s[0] == s[-1] == "|" else s


class Terms:
    """Hash-consed terms with a congruence closure over them."""

    def __init__(self):
        self.ids: dict[tuple, int] = {}
        self.node: list[tuple] = []
        self.parent: list[int] = []
        self.members: list[list[int]] = []
        self.uses: list[list[int]] = []
        self.sig: dict[tuple, int] = {}
        self.queue: list[tuple[int, int]] = []
        self.true = self.intern(("sym", "true"))
        self.false = self.intern(("sym", "false"))

    def intern(self, key: tuple) -> int:
        k = self.ids.get(key)
        if k is not None:
            return k
        k = len(self.node)
        self.ids[key] = k
        self.node.append(key)
        self.parent.append(k)
        self.members.append([k])
        self.uses.append([])
        if key[0] == "app":
            for a in set(key[2]):
                self.uses[self.find(a)].append(k)
            s = self._sig(k)
            other = self.sig.get(s)
            if other is None:
                self.sig[s] = k
            else:
                self.queue.append((k, other))
                self.propagate()
        return k

    def find(self, k: int) -> int:
        while self.parent[k] != k:
            self.parent[k] = self.parent[self.parent[k]]
            k = self.parent[k]
        return k

    def _sig(self, k: int) -> tuple:
        _, op, args = self.node[k]
        return (op, tuple(self.find(a) for a in args))

    def merge(self, a: int, b: int) -> None:
        self.queue.append((a, b))
        self.propagate()

    def propagate(self) -> None:
        while self.queue:
            a, b = self.queue.pop()
            ra, rb = self.find(a), self.find(b)
            if ra == rb:
                continue
            if len(self.members[ra]) < len(self.members[rb]):
                ra, rb = rb, ra
            self.parent[rb] = ra
            self.members[ra] += self.members[rb]
            moved = self.uses[rb]
            self.uses[rb] = []
            for p in moved:
                s = self._sig(p)
                other = self.sig.get(s)
                if other is None:
                    self.sig[s] = p
                elif self.find(other) != self.find(p):
                    self.queue.append((p, other))
            self.uses[ra] += moved

    BOOL_OPS = ("and", "or", "not", "=", "ite", "=>", "distinct", "xor")

    def same(self, a: int, b: int) -> bool:
        return self.find(a) == self.find(b)

    def bool_round(self) -> bool:
        """One pass of the propositional identities (and/or/not/=/ite/=>/distinct over classes known to be
        true or false, and what a true conjunction or a false disjunction says of its parts). Each merge is a
        valid identity. Returns whether anything was merged."""
        T, F = self.true, self.false
        changed = False

        def merge(a, b):
            nonlocal changed
            if not self.same(a, b):
                self.merge(a, b)
                changed = True

        for k in range(len(self.node)):
            key = self.node[k]
            if key[0] != "app" or key[1] not in self.BOOL_OPS:
                continue
            op, args = key[1], key[2]
            is_t, is_f = self.same(k, T), self.same(k, F)
            if op == "and" or op == "or":
                unit, zero = (T, F) if op == "and" else (F, T)
                if any(self.same(a, zero) for a in args):
                    merge(k, zero)
                    continue
                rest = {self.find(a): a for a in args if not self.same(a, unit)}
                if not rest:
                    merge(k, unit)
                elif len(rest) == 1:
                    merge(k, next(iter(rest.values())))
                if (op == "and" and is_t) or (op == "or" and is_f):
                    for a in args:
                        merge(a, unit)
            elif op == "not" and len(args) == 1:
                a = args[0]
                if self.same(a, T) or is_f:
                    merge(a, T)
                    merge(k, F)
                elif self.same(a, F) or is_t:
                    merge(a, F)
                    merge(k, T)
                elif self.node[a][0] == "app" and self.node[a][1] == "not" and len(self.node[a][2]) == 1:
                    merge(k, self.node[a][2][0])
            elif op == "=" and len(args) >= 2:
                if all(self.same(a, args[0]) for a in args[1:]):
                    merge(k, T)
                elif is_t:
                    for a in args[1:]:
                        merge(a, args[0])
                elif len(args) == 2:
                    for x, y in ((args[0], args[1]), (args[1], args[0])):
                        if self.same(x, T):
                            merge(k, y)
                if len(args) == 2 and self.same(args[0], T) and self.same(args[1], F):
                    merge(k, F)
            elif op == "distinct" and len(args) == 2:
                if self.same(args[0], args[1]):
                    merge(k, F)
            elif op == "ite" and len(args) == 3:
                c, a, b = args
                if self.same(c, T):
                    merge(k, a)
                elif self.same(c, F):
                    merge(k, b)
                elif self.same(a, b):
                    merge(k, a)
            elif op == "=>" and len(args) == 2:
                a, b = args
                if self.same(a, F) or self.same(b, T):
                    merge(k, T)
                elif self.same(a, T):
                    merge(k, b)
        return changed

    def holds(self, k: int, depth: int = 0) -> bool:
        if self.find(k) == self.find(self.true):
            return True
        key = self.node[k]
        if key[0] != "app" or depth > 50:
            return False
        op, args = key[1], key[2]
        if op == "=" and len(args) >= 2:
            return all(self.find(a) == self.find(args[0]) for a in args[1:])
        if op == "and":
            return all(self.holds(a, depth + 1) for a in args)
        if op == "not" and len(args) == 1:
            return self.find(args[0]) == self.find(self.false)
        return False

    def assert_true(self, k: int, depth: int = 0) -> None:
        self.merge(k, self.true)
        key = self.node[k]
        if key[0] != "app" or depth > 50:
            return
        op, args = key[1], key[2]
        if op == "=" and len(args) >= 2:
            for a in args[1:]:
                self.merge(args[0], a)
        elif op == "and":
            for a in args:
                self.assert_true(a, depth + 1)
        elif op == "not" and len(args) == 1:
            self.merge(args[0], self.false)


def _literal(t: str) -> tuple | None:
    if t.startswith("#x"):
        return ("lit", int(t[2:], 16), 4 * (len(t) - 2))
    if t.startswith("#b"):
        return ("lit", int(t[2:], 2), len(t) - 2)
    if t[:1].isdigit():
        return ("num", t)
    return None


# The indexed identifiers a term may be besides (_ bvN w): SMT-LIB's floating-point constants, and the sorts (in an
# `as`), each with numeral indices.
INDEXED_CONSTANTS = ("+oo", "-oo", "+zero", "-zero", "NaN", "BitVec", "FloatingPoint")
INDEXED_OPERATORS = ("extract", "zero_extend", "sign_extend", "repeat", "rotate_left", "rotate_right", "to_fp",
                     "to_fp_unsigned", "fp.to_sbv", "fp.to_ubv")


class TermBuilder:
    """Builds Terms from parsed S-expressions: lets and define-funs expanded, `!` annotations dropped,
    (_ bvN w) and #x/#b literals made one canonical form. flatten: an and (or) directly under an and (or) is
    spliced into it, as z3's term printer (.sexpr()) prints it and its solver printer (to_smt2) doesn't."""

    def __init__(self, terms: Terms, flatten: bool = False):
        self.t = terms
        self.defs: dict[str, int] = {}
        self.flatten = flatten

    def build(self, e, env: dict[str, int] | None = None) -> int:
        """The term of e under env (let-bound names). Iterative: z3 prints a long chain of nested lets, and
        terms can nest deeper than Python's recursion limit (a tree walk's certificate does)."""
        vals: list[int] = []
        work: list[tuple] = [("eval", e, env or {})]
        while work:
            task = work.pop()
            if task[0] == "app":
                _, op, n = task
                args = tuple(vals[len(vals) - n:])
                del vals[len(vals) - n:]
                if self.flatten and op in ("and", "or"):
                    node = self.t.node
                    args = tuple(x for a in args for x in (node[a][2] if node[a][0] == "app" and node[a][1] == op
                                                            else (a,)))
                vals.append(self.t.intern(("app", op, args)))
                continue
            if task[0] == "let":
                _, names, env_, body = task
                inner = dict(env_)
                vals_ = vals[len(vals) - len(names):]
                del vals[len(vals) - len(names):]
                inner.update(zip(names, vals_))         # a parallel let: each binding sees only env_
                work.append(("eval", body, inner))
                continue
            _, x, env_ = task
            if isinstance(x, str):
                vals.append(self._leaf(x, env_))
                continue
            if not x:
                raise ValueError("empty application")
            head = x[0]
            if head == "let":
                if not well_formed_let(x):
                    raise ValueError("a let that is not (let ((name term) ...) body) with distinct names")
                binds = x[1]
                work.append(("let", [_symbol(b[0]) for b in binds], env_, x[2]))
                work += [("eval", b[1], env_) for b in reversed(binds)]
                continue
            if head == "!":
                work.append(("eval", x[1], env_))
                continue
            if head == "_" and len(x) == 3 and isinstance(x[1], str) and x[1].startswith("bv") and \
                    x[1][2:].isdigit():
                vals.append(self.t.intern(("lit", int(x[1][2:]), int(x[2]))))
                continue
            if head == "_":
                # Any other indexed identifier in a term's place is one of SMT-LIB's fixed constants, such as
                # (_ +zero 8 24), or a sort, with numeral indices: one symbol, which no let or definition renames for a
                # solver, so none may here (review 15). Nothing else: z3 reads (_ x) and (_ x 3) as plain x, a name a
                # let or a lemma binding reaches (review 16).
                if len(x) < 3 or x[1] not in INDEXED_CONSTANTS or \
                        not all(isinstance(i, str) and i.isdigit() for i in x[2:]):
                    raise ValueError(f"{sexp_text(x)[:60]} is not an indexed constant the link check reads")
                vals.append(self.t.intern(("indexed", sexp_text(x))))
                continue
            if head in ("forall", "exists", "lambda"):
                raise ValueError(f"{head} is not supported in the link check")
            # What is applied is read as a name, never through a binding: z3 applies a value of array sort (a
            # select), and there it honours a let, a lemma's variable or a definition, where this reading kept
            # the raw text, so two different arrays passed as one function (review 17). So an applied name may
            # not be bound here, and an applied term must be one of the theory's indexed operators.
            if isinstance(head, str):
                op = _symbol(head)
                if op in env_ or op in self.defs:
                    raise ValueError(f"{op} is applied, and it is bound by a let, a lemma or a definition")
            elif len(head) >= 3 and head[0] == "_" and head[1] in INDEXED_OPERATORS and \
                    all(isinstance(i, str) and i.isdigit() for i in head[2:]):
                op = sexp_text(head)
            elif len(head) == 3 and head[0] == "as" and head[1] == "const" and len(x) == 2:
                op = sexp_text(head)            # a constant array, ((as const (Array I E)) v): no name to rebind
            else:
                raise ValueError(f"{sexp_text(head)[:60]} is applied, and it is not an operator the link check reads")
            work.append(("app", op, len(x) - 1))
            work += [("eval", a, env_) for a in reversed(x[1:])]
        if len(vals) != 1:
            raise ValueError("malformed term")
        return vals[0]

    def _leaf(self, e: str, env: dict[str, int]) -> int:
        lit = _literal(e)
        if lit is not None:
            return self.t.intern(lit)
        name = _symbol(e)
        if name in env:
            return env[name]
        if name in self.defs:
            return self.defs[name]
        return self.t.intern(("sym", name))


def _decls(forms: list) -> dict[str, str]:
    """{name: "(argument sorts) result sort"} of the declare-funs and declare-consts (a declare-const's as the
    zero-argument declare-fun it is, so the two spellings compare equal)."""
    out = {}
    for f in forms:
        if isinstance(f, list) and len(f) >= 3 and f[0] == "declare-fun":
            out[_symbol(f[1])] = sexp_text(f[2:])
        elif isinstance(f, list) and len(f) == 3 and f[0] == "declare-const":
            out[_symbol(f[1])] = sexp_text([[], f[2]])
    return out


def _result_sort(f: list):
    """The (parsed) sort of a declare-fun or declare-const."""
    return f[3] if f[0] == "declare-fun" else f[2]


def _no_strings(e) -> bool:
    """No string literal anywhere in e (a parsed S-expression): what recheck hands z3 is rebuilt from parsed
    forms, and a string is the one token whose reprinting a solver's lexer might read otherwise."""
    todo = [e]
    while todo:
        x = todo.pop()
        if isinstance(x, str):
            if x.startswith('"') or (x.startswith("|") and "\\" in x):
                return False
        else:
            todo += x
    return True


LABEL = re.compile(r"assume_[A-Za-z0-9_]+")


def label_problem(forms: list) -> tuple[set[str], str]:
    """(the labels, '' or what is wrong) of parsed top-level forms, all of one solver script. To a solver
    (! t :named n) defines n as t; the link check reads n as a free symbol. So an annotation may only be
    (assert (! TERM :named assume_...)) at the top, with no annotation inside TERM, and each label is
    written once in the script, there: no other mention of it, in any form, can mean something else to a
    solver than to the link (soundness review 11)."""
    labels: set[str] = set()
    for f in forms:
        shaped = (isinstance(f, list) and len(f) == 2 and f[0] == "assert" and isinstance(f[1], list)
                  and len(f[1]) == 4 and f[1][0] == "!" and f[1][2] == ":named" and isinstance(f[1][3], str))
        inner = f[1][1] if shaped else f
        todo = [] if isinstance(f, list) and f[:1] in (["set-info"], ["set-option"]) else [inner]
        while todo:
            x = todo.pop()
            if isinstance(x, str):
                if x == "!" or x.startswith(":"):
                    return labels, (f"an annotation or keyword other than one (assert (! TERM :named assume_...)) "
                                    f"at the top: {sexp_text(f)[:60]!r}")
            else:
                todo += x
        if shaped:
            name = f[1][3]
            if not LABEL.fullmatch(name):
                return labels, f"a label {name!r} not named assume_ followed by letters, digits or _"
            if name in labels:
                return labels, f"the label {name} is given twice"
            labels.add(name)
    if labels:
        todo = [f for f in forms]
        count: dict[str, int] = {}
        while todo:
            x = todo.pop()
            if isinstance(x, str):
                s = _symbol(x)
                if s in labels:
                    count[s] = count.get(s, 0) + 1
            else:
                todo += x
        again = sorted(s for s, k in count.items() if k > 1)
        if again:
            return labels, f"the label {again[0]} is mentioned outside its (! ... :named {again[0]})"
    return labels, ""


def mentions(forms: list, names: set[str]) -> str:
    """The first of names written (plain or |quoted|) anywhere in parsed forms, or ''."""
    todo = list(forms)
    while todo:
        x = todo.pop()
        if isinstance(x, str):
            if _symbol(x) in names:
                return _symbol(x)
        else:
            todo += x
    return ""


def bound_names(forms: list) -> set[str]:
    """Every name forms give a meaning of their own: declared (declare-fun, declare-const), defined
    (define-fun) or let-bound."""
    out: set[str] = set()
    todo = list(forms)
    while todo:
        x = todo.pop()
        if not isinstance(x, list) or not x:
            continue
        if x[0] in ("declare-fun", "declare-const", "define-fun") and len(x) >= 2 and isinstance(x[1], str):
            out.add(_symbol(x[1]))
        elif x[0] == "let" and len(x) >= 2 and isinstance(x[1], list):
            out |= {_symbol(b[0]) for b in x[1] if isinstance(b, list) and b and isinstance(b[0], str)}
        todo += x
    return out


# The names z3's printer gives let bindings, the only ones a script a solver runs may bind (review 19: z3's probe
# missed `divisible`, which it reads at an indexed use as the binding, and a blacklist misses whatever it doesn't
# know). Link files are read by recheck itself, with their own rules.
PRINTER_LET = re.compile(r"(?:\$x|\?x|a!)\d+")
UNWRITTEN_BINDERS = ("forall", "exists", "lambda", "match", "par")


def well_formed_let(x: list) -> bool:
    """Whether x is (let ((n1 t1) ... (nk tk)) body), k >= 1, with distinct names: the one shape z3 and cvc5 both
    read and the link check reads alike. z3 also takes a let with more bodies than one, reading the last where the
    link check read the first, and cvc5 can't read it, so cvc5 was excused (review 20: a false PROVEN, exit 0)."""
    return (len(x) == 3 and isinstance(x[1], list) and len(x[1]) >= 1
            and all(isinstance(b, list) and len(b) == 2 and isinstance(b[0], str) for b in x[1])
            and len({b[0] for b in x[1]}) == len(x[1]))


def binder_problems(forms: list) -> list[str]:
    """What binds names in forms (a script a solver runs) that drdoom never writes: a quantifier, lambda, match or
    par term (their bound names are never probed, review 19), a let binding a name z3's printer doesn't give,
    or an indexed identifier that is not a theory's."""
    out, todo = [], list(forms)
    while todo:
        x = todo.pop()
        if not isinstance(x, list) or not x:
            continue
        if x[0] in UNWRITTEN_BINDERS:
            out.append(f"a {x[0]} term, which drdoom does not write")
        elif x[0] == "_" and not (len(x) >= 3 and isinstance(x[1], str) and
                                  (re.fullmatch(r"bv\d+", x[1]) or x[1] in INDEXED_CONSTANTS + INDEXED_OPERATORS)
                                  and all(isinstance(i, str) and re.fullmatch(r"\d+", i) for i in x[2:])):
            # z3 reads ((_ a 3) x), a declared array indexed, as (select a x) and cvc5 cannot read it, so cvc5 was
            # excused (soundness review 22): an indexed identifier must be one of the theories' that drdoom writes.
            out.append(f"an indexed identifier {sexp_text(x)[:40]}, which drdoom does not write")
        elif x[0] == "let" and not well_formed_let(x):
            out.append("a let that is not (let ((name term) ...) body) with distinct names, which drdoom does not write")
        elif x[0] == "let":
            for b in x[1]:
                if not (isinstance(b, list) and b and isinstance(b[0], str) and PRINTER_LET.fullmatch(b[0])):
                    out.append(f"a let binds {sexp_text(b[0] if isinstance(b, list) and b else b)[:40]}, "
                               "a name z3's printer does not write")
        todo += x
    return out


_Z3_KNOWS: dict[str, bool] = {}
PLAIN_SYMBOL = re.compile(r"[A-Za-z0-9~!@$%^&*_+=<>.?/-]+")


def z3_knows(names: set[str], z3: list[str]) -> set[str]:
    """The names z3 reads without a declaration: a constant or operator of a theory (RNE, bit1, bv2nat, true).
    A file may declare, define or let-bind such a name and z3 takes it, yet it can still read the name's other
    uses as the built-in, or a let can rename it for the link check and not for z3 (soundness review 15: a link
    file defining RTZ as RNE, or bit1 as #b0; a lemma about z3's bit1 applied to the queries' own bit1). z3 is
    asked for every name at once: `(assert (= |n| |n|))` is an "unknown constant" error exactly when n has no
    meaning yet. Fails closed: a name z3 was not asked about, or whose answer is unclear, counts as known."""
    # Only names of plain symbol characters are asked about (any other counts as known): z3 echoes the name in its
    # error, and a name such as |! line 72 column 1: unknown constant| forged the answer for another line (review
    # 16). An answer counts only as the whole error line, naming the name that line asked about.
    todo = sorted(n for n in names if n not in _Z3_KNOWS and PLAIN_SYMBOL.fullmatch(n))
    if todo:
        script = "(set-logic ALL)\n" + "".join(f"(assert (= {n} {n}))\n" for n in todo)
        try:
            p = subprocess.run(z3 + ["-smt2", "-in"], input=script, capture_output=True, text=True, timeout=120)
            free = {(int(m.group(1)), m.group(2)) for m in
                    re.finditer(r'^\(error "line (\d+) column \d+: unknown constant ([^"]*)"\)$', p.stdout, re.M)}
        except (OSError, subprocess.SubprocessError):
            free = set()
        for i, n in enumerate(todo):
            _Z3_KNOWS[n] = (i + 2, n) not in free
    return {n for n in names if _Z3_KNOWS.get(n, True)}


def _strip_named(e):
    while isinstance(e, list) and len(e) >= 2 and e[0] == "!":
        e = e[1]
    return e


def link_sort_script(orig_forms: list, main_forms: list, link_forms: list,
                     bindings: list[tuple[str, object, object]]) -> tuple[str, list[str]]:
    """(script, the label of each of its lines) that z3 can read only if every term the link check uses is
    well sorted: the queries' declarations, the link file's definitions as written (with their declared sorts),
    each assertion of the two queries as a Bool definition, and each lemma binding as a definition typed with
    the sort its lemma declares for the variable (bindings: (label, sort, term)). The congruence closure of
    link_check ignores sorts, and a lemma's validity depends on them: 1-bit xor is 1-bit addition, 32-bit xor
    is not (certificate red team C1). Definitions add no fact, so (check-sat) answers sat when z3 reads it all."""
    lines, labels, declared = ["(set-logic ALL)"], ["logic"], set()
    for where, forms in (("the original", orig_forms), ("the normalised query", main_forms),
                         ("the link file", link_forms)):
        for f in forms:
            if isinstance(f, list) and f and f[0] in DECLARATIONS and len(f) >= 2:
                name = _symbol(f[1]) if isinstance(f[1], str) else sexp_text(f[1])
                if name in declared:
                    continue
                declared.add(name)
                lines.append(sexp_text(f))
                labels.append(f"{where}'s declaration of {name}")
    for f in link_forms:
        if isinstance(f, list) and f and f[0] == "define-fun":
            lines.append(sexp_text(f))
            labels.append(f"the link file's definition of {_symbol(f[1])}")
    k = 0
    for where, forms in (("the original", orig_forms), ("the normalised query", main_forms)):
        for i, body in enumerate(_assert_bodies(forms)):
            lines.append(f"(define-fun drdoom_recheck_{k} () Bool {sexp_text(_strip_named(body))})")
            labels.append(f"assertion {i} of {where}")
            k += 1
    for label, sort, term in bindings:
        lines.append(f"(define-fun drdoom_recheck_{k} () {sexp_text(sort)} {sexp_text(term)})")
        labels.append(label)
        k += 1
    lines.append("(check-sat)")
    labels.append("check-sat")
    return "\n".join(lines) + "\n", labels


def _assert_bodies(forms: list) -> list:
    return [f[1] for f in forms if isinstance(f, list) and len(f) == 2 and f[0] == "assert"]


def link_check(original_text: str, main_text: str, lemmas_text: str, link_text: str,
               z3: list[str] | None = None, timeout: float = 300) -> str:
    """'' if the link file, with the lemma file's blocks, shows that every assertion of the normalised
    query (main_text) follows from the original query's assertions; else what is missing. z3: the program
    that sort-checks the terms first (link_sort_script; default: find_z3)."""
    try:
        return _link_check(original_text, main_text, lemmas_text, link_text, z3, timeout)
    except (ValueError, IndexError, KeyError, TypeError, RecursionError) as e:
        return f"could not read the link: {e}"


def _link_check(original_text: str, main_text: str, lemmas_text: str, link_text: str,
                z3: list[str] | None = None, timeout: float = 300) -> str:
    orig_forms, main_forms, link_forms = parse_sexps(original_text), parse_sexps(main_text), parse_sexps(link_text)
    if not all(_no_strings(f) for f in (orig_forms, main_forms, link_forms)):
        return "a string literal or a backslash in a quoted symbol in the queries or the link file"
    # A label is a definition to a solver and a free symbol here: each query names its labels once and
    # never mentions them again, and the link file (which solvers don't run) mentions none (review 11).
    labels = set()
    for what, forms in (("the original query", orig_forms), ("the normalised query", main_forms)):
        found, problem = label_problem(forms)
        if problem:
            return f"{what}: {problem}"
        labels |= found
    _, problem = label_problem(link_forms)
    if problem or mentions(link_forms, {"!"}):
        return f"the link file: {problem or 'an annotation'}"
    named = mentions(link_forms, labels)
    if named:
        return f"the link file mentions {named}, a label of the queries"
    # Declarations are compared by their text, which names a sort, and by name alone: no sort of our own (a
    # define-sort can give a built-in name such as RoundingMode another meaning, soundness reviews 12 and 13),
    # and no name declared twice in one file (two constants g of different widths, review 13).
    for what, forms in (("the original query", orig_forms), ("the normalised query", main_forms),
                        ("the link file", link_forms)):
        if any(isinstance(f, list) and f[:1] in (["declare-sort"], ["define-sort"]) for f in forms):
            return f"{what} declares or defines a sort"
        problem = declaration_problem(forms)
        if problem:
            return f"{what}: {problem}"
    for f in link_forms:
        if isinstance(f, list) and len(f) >= 2 and f[0] == "define-fun":
            name = _symbol(f[1]) if isinstance(f[1], str) else sexp_text(f[1])
            if not DECLARED_NAME.fullmatch(name):
                return (f"the link file defines {name!r}, not a name drdoom writes (letters, digits and '_', with "
                        "a digit or '_')")
            # A new name: the original is not run by default, so a name it uses undeclared would get its meaning
            # from the link file alone (review 16).
            if mentions(orig_forms, {name}) or mentions(main_forms, {name}):
                return f"the link file defines {name}, which a query mentions"
    z3 = z3 or find_z3(None)
    if z3 is None:
        return "z3 not found (needed to check the link's names)"
    known = z3_knows(bound_names(orig_forms) | bound_names(main_forms) | bound_names(link_forms), z3)
    if known:
        return (f"the queries or the link file declare, define or let-bind {min(known)}, a name z3 already "
                "knows (a theory's constant or operator)")
    decls = _decls(orig_forms)
    for name, sort in _decls(main_forms).items():
        if decls.setdefault(name, sort) != sort:
            return f"{name} is declared differently in the two queries"
    terms = Terms()
    tb = TermBuilder(terms)
    # Definitions: zero-argument define-funs of new names, in order (each may use only earlier ones).
    for f in link_forms:
        if isinstance(f, list) and f and f[0] == "define-fun":
            name = _symbol(f[1])
            if f[2] != [] or name in decls or name in tb.defs:
                return f"the link file's definition of {name} is not a new constant"
            tb.defs[name] = tb.build(f[4])
        elif isinstance(f, list) and f and f[0] not in ("assert", "set-logic", "declare-fun", "declare-const",
                                                        "set-info", "set-option"):
            return f"the link file has a {f[0]} command"
    for name, sort in _decls(link_forms).items():
        if decls.get(name, sort) != sort:
            return f"the link file declares {name} differently from the queries"
    # The lemma blocks, by name.
    _, blocks, problems = split_blocks(lemmas_text, "lemmas")
    problems = [p for p in problems if p != "no blocks found"]      # a rewrite may need no lemma at all
    if problems:
        return "the lemma file is malformed: " + "; ".join(problems)
    lemmas: dict[str, tuple[dict[str, str], list, dict[str, object]]] = {}
    for name, body in blocks:
        forms = parse_sexps(body)
        if name in lemmas:
            return f"two lemma blocks are named {name!r}"
        sorts = {}
        for f in forms:
            if isinstance(f, list) and f and f[0] in ("declare-fun", "declare-const"):
                if f[0] == "declare-fun" and (len(f) != 4 or f[2] != []):
                    # The link binds constants only, and the term builder reads an operator by its name, never
                    # through the bindings: a lemma's own function would stand for any same-named function.
                    return (f"lemma {name!r} declares {sexp_text(f[1])} as a function of arguments; a lemma's "
                            "variables must be constants")
                sorts[_symbol(f[1])] = _result_sort(f)
        if mentions(forms, labels):
            return f"lemma {name!r} mentions {mentions(forms, labels)}, a label of the queries"
        if declaration_problem(forms):
            return f"lemma {name!r}: {declaration_problem(forms)}"
        known = z3_knows(bound_names(forms), z3)
        if known:
            return f"lemma {name!r} declares or let-binds {min(known)}, a name z3 already knows"
        lemmas[name] = (_decls(forms), _assert_bodies(forms), sorts)
    # The instances: `; instance: NAME` then (assert (let (BINDINGS) ...)) or (assert ...) with no bindings.
    inst_asserts = []
    parts = re.split(r"^; instance: (.*)$", link_text, flags=re.M)
    for name, seg in zip(parts[1::2], parts[2::2]):
        forms = parse_sexps(seg)
        if len(forms) != 1 or not (isinstance(forms[0], list) and len(forms[0]) == 2 and forms[0][0] == "assert"):
            return f"instance {name!r} is not followed by exactly one assertion"
        inst_asserts.append((name, forms[0]))
    clauses: list[list[int]] = []
    typed: list[tuple[str, object, object]] = []         # (label, the lemma's sort of a variable, its binding)
    for i, (name, line) in enumerate(inst_asserts):
        if name not in lemmas:
            return f"instance {i} names {name!r}, which is not a block of the lemma file"
        ldecls, bodies, sorts = lemmas[name]
        inner = line[1]
        binds = inner[1] if isinstance(inner, list) and inner and inner[0] == "let" else []
        env: dict[str, int] = {}
        for b in binds:
            v = _symbol(b[0])
            if v in ldecls:                     # a binding of anything else changes nothing
                if v in env:
                    return f"instance {i} ({name!r}) binds {v} twice"
                env[v] = tb.build(b[1])
                typed.append((f"instance {i} ({name!r}): its binding of {v}, which the lemma declares "
                              f"{sexp_text(sorts[v])}", sorts[v], b[1]))
        for v, sort in ldecls.items():
            if v in env:
                continue
            if v in decls and decls[v] == sort:
                continue                        # the query's own symbol: the lemma holds for every value
            env[v] = terms.intern(("sym", f"{v}#fresh{i}"))
        clauses.append([tb.build(b, env) for b in bodies])
    # Every binding has the sort its lemma's variable is declared with, and every term is well sorted: z3
    # reads them all (link_sort_script). Without this a lemma valid at one width could be applied at another.
    z3 = z3 or find_z3(None)
    if z3 is None:
        return "no z3 to check the sorts of the link's bindings"
    script, labels = link_sort_script(orig_forms, main_forms, link_forms, typed)
    answers, err, _ = run_z3(z3, script, timeout)
    if err or answers != ["sat"]:
        m = re.search(r"line (\d+)", err or "")
        where = labels[int(m.group(1)) - 1] if m and 0 < int(m.group(1)) <= len(labels) else ""
        return ("a term is not well sorted" + (f": {where}" if where else "") +
                f" (z3: {(err or '/'.join(answers) or 'no answer')[:160]})")
    # The original's assertions hold; then the instances, as Horn clauses: (not (and A1 .. Ak)).
    origs = [tb.build(b) for b in _assert_bodies(orig_forms)]
    mains = [tb.build(b) for b in _assert_bodies(main_forms)]
    for k in origs:
        terms.assert_true(k)
    pending = list(range(len(clauses)))
    changed = True
    while changed:
        changed = terms.bool_round()
        if terms.same(terms.true, terms.false):
            return ""           # the original's assertions contradict valid facts: it is unsat on its own
        left = []
        for c in pending:
            lits = clauses[c]
            open_ = [k for k in lits if not terms.holds(k)]
            if len(open_) > 1:
                left.append(c)
                continue
            if not open_:
                return ""       # as above: the original query is unsat on its own
            k = open_[0]
            key = terms.node[k]
            if key[0] == "app" and key[1] == "not" and len(key[2]) == 1:
                terms.assert_true(key[2][0])
            else:
                terms.merge(k, terms.false)
            changed = True
        pending = left
    missing = [i for i, k in enumerate(mains) if not terms.holds(k)]
    if missing:
        return (f"{len(missing)} of the {len(mains)} assertions of the normalised query do not follow from the "
                f"original's with the lemmas (the first: assertion {missing[0]})")
    return ""


if __name__ == "__main__":
    sys.exit(main())
