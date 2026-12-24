"""Regenerate the certificate sets in examples/ from spike/target.c.

    uv run python examples/generate.py

Needs clang and ld.lld (and, for the arm64 Mach-O example, macOS with Xcode's SDK), but no Ghidra,
no Java and no model: the "recovered" C below is written by hand, standing in for what the model
would write. Everything else is DrDoom's own code path: build the original, recompile the recovered C
pinned to the original's addresses and for the original's calling convention (contract.abi_of), run
the equivalence check (verify.Pair.prove), replay a counterexample, and fuzz a proof. Each certificate
gets the `; recompiled with: ...` and `; drdoom ...` header lines the pipeline writes
(pipeline.build_record), with clang's resource folder replaced by "<clang resource dir>/include" so that
no local path is checked in. You only need this script to rebuild the examples; checking them
needs nothing but z3 (see examples/README.md).
"""

from __future__ import annotations

import json
import shutil
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

from drdoom import binfmt, build, contract, cproto, equiv, pipeline, verify
from drdoom.arch import AARCH64, X86_64

HERE = Path(__file__).resolve().parent
TARGET_C = HERE.parent / "spike" / "target.c"
TARGETS = {"x86_64-elf": (X86_64, "elf"), "aarch64-macho": (AARCH64, "macho")}
H = "#include <stddef.h>\n#include <stdint.h>\n\n"


@dataclass
class Example:
    directory: str
    function: str          # the function in spike/target.c
    target: str            # a key of TARGETS
    prototype: str         # the recovered prototype: the widths the proof is about
    recovered_c: str
    expect: str            # the verdict this example demonstrates
    about: str             # one line for verdict.json


EXAMPLES = [
    Example(
        "clamp", "clamp", "x86_64-elf", "int clamp(int value, int low, int high)",
        H + "int clamp(int value, int low, int high)\n{\n"
            "    if (value < low)\n        return low;\n"
            "    if (value > high)\n        return high;\n"
            "    return value;\n}\n",
        equiv.PROVEN,
        "Loop-free function, proven equal to the original x86-64 machine code."),
    Example(
        "header_sum", "header_sum", "aarch64-macho", "uint32_t header_sum(const uint8_t *header)",
        H + "uint32_t header_sum(const uint8_t *header)\n{\n"
            "    uint32_t sum = header[6] ^ header[7];\n"
            "    sum += header[0];\n"
            "    sum += header[1] * 3u;\n"
            "    sum += header[2] * 5u;\n"
            "    sum += header[3] * 7u;\n"
            "    sum += (uint32_t)header[5] << 16;\n"
            "    sum += (uint32_t)header[4] << 8;\n"
            "    return sum;\n}\n",
        equiv.PROVEN,
        "Byte loads and a weighted sum in a different order, proven on arm64; the query is "
        "normalised, so it comes with the un-normalised query and one lemma per rewrite."),
    Example(
        "str_len", "str_len", "x86_64-elf", "size_t str_len(const char *s)",
        H + "size_t str_len(const char *s)\n{\n"
            "    const char *p = s;\n"
            "    while (*p)\n        p++;\n"
            "    return (size_t)(p - s);\n}\n",
        equiv.BOUNDED,
        "A strlen-like loop: proven equal for every input on which the loops stay within the bound "
        "(here, every string of up to 8 characters)."),
    Example(
        "clamp-counterexample", "clamp", "x86_64-elf", "int clamp(int value, int low, int high)",
        H + "int clamp(int value, int low, int high)\n{\n"
            "    if (value <= low)          /* wrong: the original uses < */\n        return low;\n"
            "    if (value > high)\n        return high;\n"
            "    return value;\n}\n",
        equiv.COUNTEREXAMPLE,
        "A planted off-by-one: z3 finds an input where the two versions differ, and replaying "
        "that input on both versions in the emulator shows the difference."),
]


def _hexify(d: dict[int, int]) -> dict[str, str]:
    return {f"{k:#x}": f"{v:#x}" for k, v in sorted(d.items())}


def _arguments(cx: equiv.Counterexample, arch, sig) -> list[str]:
    """The argument registers the prototype uses, at their declared widths, e.g. "RDI = 3 (0x3)"."""
    out = []
    for reg, nbytes in zip(arch.arg_regs, sig.arg_bytes):
        bits = nbytes * 8
        v = cx.regs.get(reg, 0) & ((1 << bits) - 1)
        signed = v - (1 << bits) if v >> (bits - 1) else v
        out.append(f"{reg} = {signed} ({v:#x})")
    return out


def _counterexample(cx: equiv.Counterexample, arch, sig) -> dict:
    return {"arguments": _arguments(cx, arch, sig),
            "registers": {k: f"{v:#x}" for k, v in sorted(cx.regs.items())},
            "memory_default_byte": f"{cx.mem_default:#x}", "memory": _hexify(cx.mem),
            "call_results": _hexify(cx.call_results), "differs": cx.differs}


def _local_path(arg: str) -> str:
    """A flag that names a folder on this machine, as a placeholder (the examples are checked in)."""
    if arg.startswith("/") or arg.startswith("~"):
        return "<clang resource dir>/include" if arg.rstrip("/").endswith("/include") else "<local path>"
    return arg


def _build_record(arch, abi: str) -> dict:
    """pipeline.build_record (what the certificate headers and report.json record), without this machine's
    paths: clang's resource folder in the flags becomes "<clang resource dir>/include"."""
    rec = pipeline.build_record(arch, abi)
    rec["cflags"] = [_local_path(a) for a in rec.get("cflags", [])]
    return rec


def generate(ex: Example, images: dict[str, binfmt.Image], out_root: Path) -> equiv.Result:
    orig = images[ex.target]
    arch = orig.arch
    abi = contract.abi_of(orig)
    record = _build_record(arch, abi)
    entry, code = orig.function_bytes(ex.function)
    sig = cproto.parse_prototype(ex.prototype)
    with tempfile.TemporaryDirectory(prefix="drdoom-example-") as work:
        rec = build.recompile(ex.recovered_c, ex.function, arch, {}, workdir=Path(work),
                              base=build.recompile_base(orig), abi=abi)
        pair = verify.Pair(orig, entry, code, rec, sig, {}, ex.function)
        res = pair.prove(60000)
        if res.verdict != ex.expect:
            raise SystemExit(f"{ex.directory}: expected {ex.expect}, got {res.verdict} ({res.reason})")
        replay = pair.replay(res.counterexample) if res.counterexample else None
        fuzz = pair.fuzz(200, seed=f"example:{ex.directory}") if res.verdict != equiv.COUNTEREXAMPLE else None
    if fuzz is not None and not fuzz.ok:
        raise SystemExit(f"{ex.directory}: proven, but fuzzing found a difference: {fuzz.failure}")
    if res.counterexample and not replay:
        raise SystemExit(f"{ex.directory}: the counterexample did not replay")

    d = out_root / ex.directory
    shutil.rmtree(d, ignore_errors=True)
    d.mkdir(parents=True)
    stem = ex.function
    (d / f"{stem}.c").write_text(
        f"/* drdoom: {res.verdict}. Recovered C for {ex.function} in spike/target.c, "
        f"{ex.target} build. */\n" + ex.recovered_c)
    files: dict[str, str] = {f"{stem}.c": "the recovered C"}

    def write(name: str, smt2: str, what: str) -> None:
        # the `; recompiled with: ...` and `; drdoom ...` lines drdoom's own certificates carry
        (d / name).write_text(pipeline._with_build_lines(smt2, record))
        files[name] = what
    if res.verdict == equiv.COUNTEREXAMPLE:
        write(f"{stem}.query.smt2", res.smt2, "sat: an input where the versions differ exists")
    else:
        write(f"{stem}.smt2", res.smt2, "unsat")
        if res.original_smt2:
            write(f"{stem}.original.smt2", res.original_smt2, "unsat")
        if res.lemmas_smt2:
            write(f"{stem}.lemmas.smt2", res.lemmas_smt2, "unsat for every block")
    doc = {
        "example": ex.directory, "about": ex.about,
        "function": ex.function, "source": "spike/target.c", "target": ex.target, "arch": arch.name,
        "entry": f"{entry:#x}", "original_bytes": code.hex(),
        "prototype": ex.prototype,
        "signature": {"ret_bytes": sig.ret_bytes, "arg_bytes": list(sig.arg_bytes)},
        "verdict": res.verdict, "reason": res.reason, "bound": res.bound,
        "paths": list(res.paths),
        "abi": abi, "compiler": record["clang"], "recompile_flags": record["cflags"],
        "drdoom_version": record["drdoom_version"], "compiler_sandbox": record["sandbox"],
        "files": files,
    }
    if res.assumptions:
        doc["assumptions"] = res.assumptions
    if res.counterexample:
        doc["counterexample"] = _counterexample(res.counterexample, arch, sig)
        doc["replay"] = replay
    if fuzz is not None:
        doc["fuzz"] = fuzz.to_dict()
    (d / "verdict.json").write_text(json.dumps(doc, indent=2) + "\n")
    return res


def main() -> int:
    work = Path(tempfile.mkdtemp(prefix="drdoom-examples-"))
    images = {}
    for name in sorted({ex.target for ex in EXAMPLES}):
        arch, fmt = TARGETS[name]
        out = work / ("target.dylib" if fmt == "macho" else "target.elf")
        images[name] = binfmt.load(build.build_original(TARGET_C, arch, out, fmt))
    for ex in EXAMPLES:
        res = generate(ex, images, HERE)
        extra = f" ({res.reason})" if res.reason else ""
        print(f"{ex.directory:<22} {res.verdict}{extra}")
    shutil.rmtree(work, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
