"""Regenerate the certificate sets in examples/ from examples/target.c (examples/backdoor/, examples/deobf/ and
examples/patchdiff/ from their source/ folders).

    uv run python examples/generate.py              # every example
    uv run python examples/generate.py backdoor     # only the folders whose path starts with "backdoor"
    uv run python examples/generate.py patchdiff    # examples/patchdiff: cJSON 1.7.17's C against 1.7.18's code

Needs clang and ld.lld (and, for the arm64 Mach-O example, macOS with Xcode's SDK), but no Ghidra,
no Java and no model: the "recovered" C below is written by hand, standing in for what the model
would write. It goes through DrDoom's own pipeline (pipeline.run), with the offline stand-ins that
the tests use (tests/fakes.py): FakeScribe hands the pipeline the C
below as the model's one answer (no repairs), and fake_analyze stands in for Ghidra with the
unstripped build's symbols. Everything else is the real thing: lint, recompile pinned to the
original's addresses and for its calling convention, the ABI facts from clang's IR, the proof (policy
U3), random testing of a proof, the replay of a counterexample, and the files the pipeline writes
(<name>.c, the certificate and its companions, with their `; recompiled with: ...`, `; drdoom ...` and
sha256 header lines). Those files are copied here unchanged except that clang's resource folder in the
flags becomes "<clang resource dir>/include", so that no local path is checked in (only comment lines
change). A counterexample has no certificate in the pipeline's output: its query (<name>.query.smt2) is
the prover's own, from the same run. You only need this script to rebuild the examples; checking them
needs nothing but z3 (see examples/README.md).
"""

from __future__ import annotations

import json
import os
import shutil
import sys
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))     # for tests.fakes
sys.path.insert(0, str(HERE))            # for patchdiff/cjson.py

from rich.console import Console

from drdoom import binfmt, build, contract, equiv, pipeline
from drdoom.arch import AARCH64, X86_64
from drdoom.decompile import DecompiledFunction
from drdoom.persona import Output
from patchdiff import cjson
from tests.fakes import FakeScribe, answer, fake_analyze

TARGET_C = HERE / "target.c"
BACKDOOR = HERE / "backdoor" / "source"
DEOBF = HERE / "deobf" / "source"
TARGETS = {"x86_64-elf": (X86_64, "elf"), "aarch64-macho": (AARCH64, "macho")}
H = "#include <stddef.h>\n#include <stdint.h>\n\n"


@dataclass
class Example:
    directory: str
    function: str          # the function in examples/target.c
    target: str            # a key of TARGETS
    prototype: str         # the recovered prototype: the widths the proof is about
    recovered_c: str
    expect: str            # the pipeline's verdict this example demonstrates
    about: str             # one line for verdict.json
    source: Path = TARGET_C    # the C the original is built from
    random_runs: int = 0   # > 0: also DrDoom's random testing alone, this many runs (verdict.json "random_testing")
    name: str | None = None    # the recovered C's name for the function, when it isn't `function` (the file stem)
    # For a function that calls others or uses globals (examples/patchdiff), what Ghidra would report: each callee
    # with its prototype as Ghidra prints it, the globals, and the function's own prototype.
    calls: dict[str, str] = field(default_factory=dict)
    data: tuple[str, ...] = ()
    ghidra: str = ""


EXAMPLES = [
    Example(
        "clamp", "clamp", "x86_64-elf", "int clamp(int value, int low, int high)",
        H + "int clamp(int value, int low, int high)\n{\n"
            "    if (value < low)\n        return low;\n"
            "    if (value > high)\n        return high;\n"
            "    return value;\n}\n",
        pipeline.PROVEN,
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
        pipeline.PROVEN_ASSUMING,
        "Byte loads and a weighted sum in a different order, proven on arm64; the query is "
        "normalised, so it comes with the un-normalised query and one lemma per rewrite. The original "
        "computes part of the sum in vector registers and leaves it in v0, so the proof assumes callers "
        "read no floating-point result from this int-returning function (label fret, A14)."),
    Example(
        "str_len", "str_len", "x86_64-elf", "size_t str_len(const char *s)",
        H + "size_t str_len(const char *s)\n{\n"
            "    const char *p = s;\n"
            "    while (*p)\n        p++;\n"
            "    return (size_t)(p - s);\n}\n",
        pipeline.BOUNDED,
        "A strlen-like loop: proven equal for every input on which the loops stay within the bound "
        "(here, every string of up to 8 characters)."),
    Example(
        "clamp-counterexample", "clamp", "x86_64-elf", "int clamp(int value, int low, int high)",
        H + "int clamp(int value, int low, int high)\n{\n"
            "    if (value <= low)          /* wrong: the original uses < */\n        return low;\n"
            "    if (value > high)\n        return high;\n"
            "    return value;\n}\n",
        pipeline.COUNTEREXAMPLE,
        "A planted off-by-one: z3 finds an input where the two versions differ, and replaying "
        "that input on both versions in the emulator shows the difference."),
]

# examples/backdoor: the published source (source/login.c) is the recovered C, checked against two builds of the
# original: the honest one, from that same source, and the "shipped" one, from source/login-shipped.c, which is the
# published source plus a master password we planted (only its hash is in the code). See examples/backdoor/README.md.
BACKDOOR_PROTOTYPE = "int check_token(uint32_t user_id, uint64_t token)"
BACKDOOR_C = (BACKDOOR / "login.c").read_text()
for _target, _arch in (("x86_64-elf", "x86_64"), ("aarch64-macho", "arm64")):
    EXAMPLES += [
        Example(
            f"backdoor/honest-{_arch}", "check_token", _target, BACKDOOR_PROTOTYPE, BACKDOOR_C, pipeline.PROVEN,
            "The honest build: the published source, proven equal to the machine code built from it.",
            source=BACKDOOR / "login.c"),
        Example(
            f"backdoor/shipped-{_arch}", "check_token", _target, BACKDOOR_PROTOTYPE, BACKDOOR_C,
            pipeline.COUNTEREXAMPLE,
            "The shipped build carries a master password we planted (not in the published source): z3 finds it "
            "as the input where the two versions differ, the emulator replay confirms it, and random testing "
            "alone (random_testing) finds no difference.",
            source=BACKDOOR / "login-shipped.c", random_runs=2000),
    ]

# examples/deobf: five functions we scrambled by hand (source/obfuscated.c). For four of them, the C a blind Claude run
# wrote from the stripped binary (source/claude-<name>.c, the name it chose) and a believable wrong rewrite we wrote
# (source/wrong-<name>.c), each checked against the scrambled original. See examples/deobf/README.md.
DEOBF_CASES = [   # (the scrambled function, the name Claude gave it, its prototype, what the scrambling is)
    ("opaque", "add_or_magic", "uint32_t add_or_magic(uint32_t a, uint32_t b)",
     "a + b behind three branches that look dead (opaque predicates); one runs for four values of a"),
    ("check_key", "check_key", "int check_key(uint32_t key)",
     "a key check whose constants are computed at run time, so the key is not in the code"),
    ("sum_widen", "add32", "int64_t add32(int32_t a, int32_t b)",
     "a 32-bit add, widened to 64 bits, written as two layers of mixed boolean-arithmetic identities"),
    ("clamp", "clamp_i32", "int32_t clamp_i32(int32_t value, int32_t lo, int32_t hi)",
     "a clamp flattened into a six-state dispatcher loop (a jump table on x86-64)"),
]


def deobf_examples(target: str) -> list[Example]:
    """examples/deobf's checks for one target: Claude's C and the wrong rewrite, for each case."""
    arch = "x86_64" if target.startswith("x86") else "arm64"
    out = []
    for func, name, proto, what in DEOBF_CASES:
        # On arm64 the original's clamp copies the whole 64-bit argument register into x0 (mov x3, x2 ... mov x0, x3),
        # so x0's upper half is the caller's, and the proof trusts the declared return type: PROVEN_ASSUMING.
        claude_verdict = pipeline.PROVEN_ASSUMING if (name, arch) == ("clamp_i32", "arm64") else pipeline.PROVEN
        out += [
            Example(
                f"deobf/{name}-claude-{arch}", func, target, proto, (DEOBF / f"claude-{name}.c").read_text(),
                claude_verdict, f"The scrambled original is {what}. The C a blind Claude run wrote for it, proven "
                "equal to the machine code.", source=DEOBF / "obfuscated.c", name=name),
            Example(
                f"deobf/{name}-wrong-{arch}", func, target, proto, (DEOBF / f"wrong-{name}.c").read_text(),
                pipeline.COUNTEREXAMPLE, f"The scrambled original is {what}. A believable wrong rewrite (ours): z3 "
                "finds an input where the two differ, the emulator replay confirms it, and random_testing is "
                "DrDoom's random testing alone on the same pair.",
                source=DEOBF / "obfuscated.c", name=name, random_runs=2000),
        ]
    return out


# Only the x86-64 folders are checked in (the blind run's target; examples/deobf/demo.py runs arm64 too).
EXAMPLES += deobf_examples("x86_64-elf")


# examples/patchdiff: a security fix in cJSON (1.7.17 -> 1.7.18, CVE-2024-31755). The original is the 1.7.18 build
# of the library (a folder: patchdiff/cjson.py makes its files into one), and the recovered C is the 1.7.17 source
# of the function. PROVEN: the release didn't change what the function does. COUNTEREXAMPLE: it did, and the input
# shows how. See examples/patchdiff/README.md.
for _target, _arch in (("x86_64-elf", "x86_64"), ("aarch64-macho", "arm64")):
    for _f in cjson.FUNCTIONS:
        EXAMPLES.append(Example(
            f"patchdiff/{_arch}/{_f.name}", _f.name, _target, _f.prototype, cjson.recovered_c(_f.name),
            pipeline.COUNTEREXAMPLE if _f.changed else pipeline.PROVEN,
            ("Changed by the fix: the 1.7.17 source differs from the 1.7.18 machine code, and the input z3 found "
             "(valuestring = NULL) is the case the fix is about; random_testing is DrDoom's random testing alone on "
             "the same pair.") if _f.changed else
            "Not changed by the release: the 1.7.17 source, proven equal to the 1.7.18 machine code.",
            source=cjson.release(cjson.NEW), random_runs=2000 if _f.changed else 0,
            calls=_f.calls, data=_f.data, ghidra=_f.ghidra))


def _analyze(ex: Example, image: binfmt.Image):
    """fake_analyze with what Ghidra would report about the function's callees, globals and prototype."""
    if not (ex.calls or ex.data or ex.ghidra):
        return fake_analyze(image, [ex.function], calls={}, data={})

    def analyze(binary: Path) -> dict[int, DecompiledFunction]:
        f = image.functions[ex.function]
        callees = [(image.functions[c].addr, c) for c in ex.calls]
        out = {f.addr: DecompiledFunction(
            name=ex.function, entry=f.addr, body=[(f.addr, f.addr + f.size)],
            c_code=f"/* Ghidra's C for {ex.function} */", signature=ex.ghidra or f"undefined4 {ex.function}(void)",
            disassembly="", callees=callees, callers=[],
            data_refs=[(image.symbols[d], d, "read/write") for d in ex.data],
            strings=[], is_thunk=False, is_external=False)}
        for addr, name in callees:
            out[addr] = DecompiledFunction(
                name=name, entry=addr, body=[(addr, addr + image.functions[name].size)], c_code="",
                signature=ex.calls[name], disassembly="", callees=[], callers=[], data_refs=[], strings=[],
                is_thunk=False, is_external=False)
        return out
    return analyze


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


def _local_paths(arch, abi: str) -> dict[str, str]:
    """This machine's folders in the recompile flags, and what the checked-in files say instead."""
    try:
        flags = build.frontend_flags(arch, abi)[1:]
    except ValueError:
        return {}
    return {a: _local_path(a) for a in flags if _local_path(a) != a}


def _unlocal(text: str, paths: dict[str, str]) -> str:
    for a, b in sorted(paths.items(), key=lambda kv: -len(kv[0])):
        text = text.replace(a, b)
    return text


def _build_record(arch, abi: str) -> dict:
    """pipeline.build_record (what the certificate headers and report.json record), without this machine's
    paths: clang's resource folder in the flags becomes "<clang resource dir>/include"."""
    rec = pipeline.build_record(arch, abi)
    rec["cflags"] = [_local_path(a) for a in rec.get("cflags", [])]
    return rec


def _run_pipeline(ex: Example, image: binfmt.Image, out: Path) -> tuple[pipeline.FunctionReport, pipeline.Proof]:
    """pipeline.run on one function with the recovered C as the model's only answer. Returns the function's
    report and the proof the pipeline settled on (prove_u3's result, which the report keeps only in part)."""
    proofs: list[pipeline.Proof] = []
    real = pipeline.prove_u3

    def keep(*a, **kw):
        proofs.append(real(*a, **kw))
        return proofs[-1]
    scribe = FakeScribe({ex.function: [answer(ex.name or ex.function, ex.recovered_c, prototype=ex.prototype,
                                              globals={d: image.symbols[d] for d in ex.data},
                                              callees_used=list(ex.calls))]})
    pipeline.prove_u3 = keep
    try:
        report = pipeline.run(image.path, out, scribe, Output("quiet", console=Console(quiet=True)),
                              functions=[ex.function], analyze=_analyze(ex, image),
                              options=pipeline.Options(max_repairs=0))
    finally:
        pipeline.prove_u3 = real
    (rep,) = report.functions
    if rep.verdict != ex.expect:
        raise SystemExit(f"{ex.directory}: expected {ex.expect}, got {rep.verdict} ({rep.detail})")
    if len(proofs) != 1:
        raise SystemExit(f"{ex.directory}: expected one proof attempt, got {len(proofs)}")
    return rep, proofs[0]


def generate(ex: Example, images: dict[str, binfmt.Image], out_root: Path, work: Path) -> pipeline.FunctionReport:
    orig = images[(ex.source, ex.target)]
    arch = orig.arch
    abi = contract.abi_of(orig)
    record = _build_record(arch, abi)
    local = _local_paths(arch, abi)
    entry, code = orig.function_bytes(ex.function)
    rep, proof = _run_pipeline(ex, orig, work / ex.directory)
    res = proof.res
    if rep.entry != entry:
        raise SystemExit(f"{ex.directory}: the pipeline checked {rep.entry:#x}, not {ex.function} at {entry:#x}")
    if rep.verdict == pipeline.COUNTEREXAMPLE and not (rep.counterexample and rep.counterexample.get("replayed")):
        raise SystemExit(f"{ex.directory}: the counterexample did not replay: {rep.counterexample}")

    d = out_root / ex.directory
    shutil.rmtree(d, ignore_errors=True)
    d.mkdir(parents=True)
    stem = ex.name or ex.function
    c_file = Path(rep.c_file)
    if c_file.name != f"{stem}.c":
        raise SystemExit(f"{ex.directory}: the pipeline saved the C as {c_file.name}")
    (d / c_file.name).write_text(_unlocal(c_file.read_text(), local))
    files: dict[str, str] = {c_file.name: "the recovered C, as the pipeline saved it"}

    what = {".smt2": "unsat", ".original.smt2": "unsat (the query before the rewriting)",
            ".lemmas.smt2": "unsat for every block", ".link.smt2": "the lemma instances tying this query to "
            "the original (checked by recheck/recheck.py, not by a solver)",
            ".assumptions.smt2": "sat: the assumptions alone allow some input",
            ".feasible.smt2": "unsat for every block", ".pairs.smt2": "unsat for every block",
            ".recursion.smt2": "unsat for every block",
            ".feasible.pruned.smt2": "unsat for every block (the feasibility queries rewritten)",
            ".feasible.link.smt2": "the lemma instances tying those to the feasibility queries (checked by "
            "recheck/recheck.py, not by a solver)",
            ".o": "the compiled C (assumption A16: recheck/recheck.py recomputes the header's \"; A16\" lines from it)",
            ".own.elf": "the C linked with its sections moved (assumption A16, as for the .o)"}
    if rep.verdict in pipeline.CERTIFIED:
        written = {".smt2": rep.certificate, **rep.certificate_extra}
        for suffix in pipeline.CERT_SUFFIXES:
            if suffix in written:
                src = Path(written[suffix])
                (d / f"{stem}{suffix}").write_text(_unlocal(src.read_text(), local))
                files[f"{stem}{suffix}"] = what[suffix]
        for suffix in pipeline.BUILD_SUFFIXES:     # binary, copied as they are (the A16 lines hold their sha256)
            if suffix in written:
                (d / f"{stem}{suffix}").write_bytes(Path(written[suffix]).read_bytes())
                files[f"{stem}{suffix}"] = what[suffix]
        extra = set(rep.certificate_extra) - set(pipeline.CERT_SUFFIXES) - set(pipeline.BUILD_SUFFIXES)
        if extra:
            raise SystemExit(f"{ex.directory}: certificate files this script doesn't know: {sorted(extra)}")
    else:
        # the prover's query, with the header lines the pipeline gives its certificates
        (d / f"{stem}.query.smt2").write_text(pipeline._with_build_lines(res.smt2, record, rep_source(c_file)))
        files[f"{stem}.query.smt2"] = "sat: an input where the versions differ exists"
    sig = proof.pair.sig
    doc = {
        "example": ex.directory, "about": ex.about,
        "function": ex.function, **({"name": ex.name} if ex.name else {}),
        "source": ex.source.relative_to(HERE.parent).as_posix(), "target": ex.target,
        "arch": arch.name,
        "entry": f"{entry:#x}", "original_bytes": code.hex(),
        "prototype": rep.prototype or ex.prototype,
        # the declared widths (from clang's IR of the C), and the widths the proof compared (policy U3: the
        # whole return register unless the proof had to trust the declared type)
        "signature": rep.signature,
        "compared": {"ret_bytes": sig.ret_bytes, "arg_bytes": list(sig.arg_bytes)},
        "verdict": rep.verdict, "shown": pipeline.verdict_text(rep),
        "reason": res.reason, "bound": res.bound, "paths": list(res.paths),
        "detail": rep.detail,
        "abi": abi, "compiler": record["clang"], "recompile_flags": record["cflags"],
        "drdoom_version": record["drdoom_version"], "compiler_sandbox": record["sandbox"],
        "files": files,
    }
    if rep.assumes:                   # the declared types a PROVEN_ASSUMING proof relies on, and its label
        doc["assumes"], doc["label"] = rep.assumes, rep.label
    if res.assumptions:
        doc["assumptions"] = res.assumptions
    if rep.verdict == pipeline.COUNTEREXAMPLE:
        doc["counterexample"] = _counterexample(res.counterexample, arch, sig)
        doc["replay"] = rep.counterexample["replay"]
        doc["replay_conclusive"] = rep.counterexample.get("replay_conclusive")
    if rep.fuzz is not None:
        doc["fuzz"] = rep.fuzz
    if ex.random_runs:
        # DrDoom's random testing alone (verify.Pair.fuzz, the differential testing the pipeline runs when it has no
        # proof), on the same pair, with its default seed: what testing would have said without the prover.
        doc["random_testing"] = proof.pair.fuzz(ex.random_runs).to_dict()
    (d / "verdict.json").write_text(_unlocal(json.dumps(doc, indent=2), local) + "\n")
    return rep


def rep_source(c_file: Path) -> str:
    """The recovered C as the pipeline hashes it: the saved file without its one-line drdoom comment."""
    return c_file.read_text().split("\n", 1)[1]


def build_originals(examples: list[Example], work: Path) -> dict[tuple[Path, str], binfmt.Image]:
    """Each (source, target) the examples need, built the way real targets are (build.build_original)."""
    images = {}
    for i, (source, name) in enumerate(sorted({(ex.source, ex.target) for ex in examples})):
        arch, fmt = TARGETS[name]
        if source.is_dir():                 # a cJSON release (examples/patchdiff), made into one file
            src, stem = cjson.amalgamate(source, work / f"orig{i}" / f"{source.name}.c"), source.name
        else:
            src, stem = source, source.stem
        out = work / f"orig{i}" / (f"{stem}.dylib" if fmt == "macho" else f"{stem}.elf")
        images[(source, name)] = binfmt.load(build.build_original(src, arch, out, fmt))
    return images


def main(argv: list[str]) -> int:
    chosen = [ex for ex in EXAMPLES if not argv or any(ex.directory.startswith(a.rstrip("/")) for a in argv)]
    if not chosen:
        raise SystemExit(f"no example folder starts with {' or '.join(argv)}")
    work = Path(tempfile.mkdtemp(prefix="drdoom-examples-"))
    os.environ["DRDOOM_HOME"] = str(work / "home")      # a fresh config, not this machine's settings
    images = build_originals(chosen, work)
    for ex in chosen:
        rep = generate(ex, images, HERE, work)
        print(f"{ex.directory:<24} {pipeline.verdict_text(rep)}  {rep.detail}")
    shutil.rmtree(work, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
