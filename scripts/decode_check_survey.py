"""decode_check against whatever LLVM is installed: false refusals on clang output, and the random sweep.

Run from the repo root:  uv run python scripts/decode_check_survey.py [--quick] [--out survey.json]

It prints the LLVM version of each tool, then
  1. the corpus check: every .c file git tracks, compiled with the installed clang for x86_64-linux-gnu and
     aarch64-linux-gnu at several flag sets (and arm64-apple-macos on a Mac), every function swept with SLEIGH
     and checked; every problem here is a false refusal, since compilers emit nothing the CPU rejects;
  2. the random sweep (the red team's generators: x86 60,000 strings with seed 3, arm64 100,000 words with
     seed 7, keeping what pypcode lifts with no CALLOTHER): the refusals by reason. When the host can run the
     architecture (x86-64 Linux or macOS under Rosetta 2, arm64 natively), each refused encoding and a sample of
     1,000 accepted ones are run once on the CPU in a forked child: a refused encoding that does not trap with
     SIGILL at its first byte is a false refusal, an accepted one that does is a miss.

LLVM_TESTED is ignored for the run (the point is to test other versions); nothing is changed in the module.
Compare the numbers with the baseline in CONTRIBUTING.md before widening LLVM_TESTED.
"""

from __future__ import annotations

import argparse
import collections
import hashlib
import json
import os
import platform
import random
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import lief
import pypcode

from drdoom import build
from drdoom import decode_check as dc
from drdoom.arch import AARCH64, X86_64

ROOT = Path(__file__).resolve().parents[1]
X86, A64, MAC = "x86_64-linux-gnu", "aarch64-linux-gnu", "arm64-apple-macos13"
CONFIGS = [(X86, o) for o in ("-O0", "-O2", "-Os", "-O3")] + [
    (X86, "-O2 -mavx2"), (X86, "-O3 -march=x86-64-v3"), (X86, "-O3 -march=x86-64-v4"),
    (X86, "-O3 -march=sapphirerapids"), (X86, "-O3 -march=znver4"), (X86, "-O2 -march=haswell"),
    (X86, "-O2 -mno-sse2"),
] + [(A64, o) for o in ("-O0", "-O2", "-Os", "-O3")] + [
    (A64, "-O3 -mcpu=apple-m1"), (A64, "-O3 -march=armv8.5-a+memtag"), (A64, "-O3 -mcpu=neoverse-n1"),
    (A64, "-O2 -march=armv8.1-a"), (A64, "-O3 -march=armv9-a"),
]
MAC_CONFIGS = [(MAC, o) for o in ("-O0", "-O2", "-Os", "-O3")] + [(MAC, "-O3 -mcpu=apple-m2")]
QUICK = [(X86, "-O2"), (X86, "-O3 -march=x86-64-v4"), (A64, "-O2"), (A64, "-O3 -mcpu=apple-m1")]
# Intrinsics-heavy files (AVX2, AVX-512 F/BW/DQ/VL/VBMI/VNNI/FP16, GFNI, AES, SHA, BMI, CRC32, x87; NEON, AES,
# SHA2, CRC, dotprod, FP16, LSE), freestanding, at flag sets that enable what they use.
INTRIN = [("decode_check_intrin_x86.c", X86, f) for f in (
    "-O0 -march=sapphirerapids", "-O2 -march=sapphirerapids", "-Os -march=znver4",
    "-O3 -march=x86-64-v4 -mavx512vbmi -mavx512vnni -mgfni -mavx512fp16 -mcrc32 -msha -maes -mpclmul -mprefetchi "
    "-mavx512vbmi2")] + [("decode_check_intrin_a64.c", t, f) for t in (A64, MAC) for f in (
        "-O0 -march=armv8.4-a+crypto+fp16+dotprod+crc+lse+sha2+aes", "-O2 -mcpu=apple-m1",
        "-O3 -march=armv8.6-a+crypto+fp16+lse", "-Os -mcpu=apple-m2")]


def kind(why: str) -> str:
    """The reason class of a problem, as the survey's tables count them."""
    for k, pat in (("unavailable", dc.UNAVAILABLE), ("rejects", "rejects the encoding"),
                   ("softfail", "potentially undefined"), ("over 15 bytes", "more than the 15"),
                   ("length", r"LLVM decodes \d+ bytes"), ("no SLEIGH text", "gives no text"),
                   ("other instruction", "another instruction"), ("width", r"byte\(s\) where Ghidra reads"),
                   ("write-back", "writes back"), ("rep", "prefix on an instruction"), ("mov cs", "into CS"),
                   ("prefix on no-prefix insn", "which allows none"), ("0x67 prefix", "0x67 .32-bit address"),
                   ("0x66 twice", "0x66 twice"), ("prefix before VEX", "in front of a VEX"),
                   ("66 on near branch", "on a near branch"), ("66 with F2/F3", "0x66 together with"),
                   ("EVEX reserved", "its EVEX prefix"), ("66 on enter/leave", "on enter or leave"),
                   ("vector class", "reads its vector registers as"),
                   ("outside", "outside the function")):
        if re.search(pat, why):
            return k
    return "other: " + why[:60]


# --------------------------------------------------------------------------- versions

def versions() -> dict:
    out = {}
    for t in ("clang", "llvm-objdump", "llvm-mc"):
        path = build.tool(t)
        try:
            v = subprocess.run([path, "--version"], capture_output=True, text=True, timeout=60).stdout
        except OSError as e:
            v = f"not runnable: {e}"
        line = next((ln.strip() for ln in v.splitlines() if "version" in ln.lower()), v.strip()[:100])
        m = re.search(r"version (\d+)\.", line)
        out[t] = {"path": path, "version": line, "major": int(m.group(1)) if m else None}
    return out


# --------------------------------------------------------------------------- corpus

def sources() -> list[Path]:
    names = subprocess.run(["git", "ls-files", "*.c"], cwd=ROOT, capture_output=True, text=True,
                           check=True).stdout.split()
    seen, out = set(), []
    for n in names:
        p = ROOT / n
        try:
            h = hashlib.sha256(p.read_bytes()).hexdigest()
        except OSError:
            continue
        if h not in seen:
            seen.add(h)
            out.append(p)
    return out


def _functions(obj: Path):
    """(section bytes, [(name, offset, size)]) for each executable section with function symbols."""
    b = lief.parse(str(obj))
    res = []
    if isinstance(b, lief.ELF.Binary):
        for idx, sec in enumerate(b.sections):
            if not (sec.flags & 0x4) or sec.size == 0:      # SHF_EXECINSTR
                continue
            fns = [(s.name, s.value, s.size) for s in b.symbols
                   if s.type == lief.ELF.Symbol.TYPE.FUNC and s.shndx == idx and s.size]
            if fns:
                res.append((bytes(sec.content), fns))
    elif isinstance(b, lief.MachO.Binary):
        for secno, sec in enumerate(b.sections, 1):
            if sec.name != "__text" or sec.size == 0:
                continue
            data = bytes(sec.content)
            syms = sorted({(s.value - sec.virtual_address, s.name) for s in b.symbols
                           if (s.raw_type & 0xe) == 0xe and s.numberof_sections == secno
                           and not s.name.startswith(("ltmp", "l_", "L"))})
            fns = [(name, off, (syms[i + 1][0] if i + 1 < len(syms) else len(data)) - off)
                   for i, (off, name) in enumerate(syms)]
            fns = [f for f in fns if f[2] > 0]
            if fns:
                res.append((data, fns))
    return res


# Debian/Ubuntu's cross headers (libc6-dev-arm64-cross), which clang doesn't search without a cross gcc.
CROSS = {A64: Path("/usr/aarch64-linux-gnu/include")}


def _compile(job):
    """(config, path, functions), or (config, path, None, why it didn't compile)."""
    src, (tgt, flags), sdk = job
    cfg, rel = f"{tgt} {flags}", str(src.relative_to(ROOT))
    if "apple" in tgt and not sdk:
        return cfg, rel, None, "no macOS SDK on this host"
    with tempfile.TemporaryDirectory(prefix="dcsurvey-") as tmp:
        obj = Path(tmp) / "x.o"
        cmd = [build.clang(), f"--target={tgt}", *flags.split(), "-w", "-c", "-o", str(obj), str(src),
               "-fno-asynchronous-unwind-tables", "-I", str(src.parent)]
        if "apple" in tgt:
            cmd += ["-isysroot", sdk]
        elif tgt in CROSS and CROSS[tgt].is_dir() and platform.machine().lower() not in ("aarch64", "arm64"):
            cmd += ["-isystem", str(CROSS[tgt])]
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
        except (subprocess.TimeoutExpired, OSError) as e:
            return cfg, rel, None, type(e).__name__
        if r.returncode != 0:
            err = next((ln for ln in r.stderr.splitlines() if "error:" in ln), r.stderr.strip()[:200])
            err = re.sub(r"^.*?error: ", "", err)
            err = re.sub(r"'[^']*'", "'...'", err)           # one line per kind of error, not per name
            return cfg, rel, None, err[:150]
        return cfg, rel, _functions(obj), ""


def corpus(configs, jobs: int, examples: int) -> dict:
    files = sources()
    sdk = ""
    if sys.platform == "darwin":
        sdk = subprocess.run(["xcrun", "--show-sdk-path"], capture_output=True, text=True).stdout.strip()
    work = [(f, c, sdk) for c in configs for f in files]
    work += [(Path(__file__).with_name(f), (t, fl + " -ffreestanding"), sdk) for f, t, fl in INTRIN]
    t0 = time.monotonic()
    with ThreadPoolExecutor(jobs) as ex:
        done = list(ex.map(_compile, work))
    objs = [(cfg, path, secs) for cfg, path, secs, _ in done if secs is not None]
    print(f"corpus: {len(files)} distinct .c files, {len(configs)} configs, and {len(INTRIN)} builds of the "
          f"intrinsics files; {len(objs)} objects compiled "
          f"({len(work) - len(objs)} failed to compile) in {time.monotonic() - t0:.0f}s", flush=True)
    # Why builds failed, by target: files that need another OS's headers, deliberately broken C, missing cross
    # headers. Each reason once, with how many files and builds and one file it is from.
    fails: dict = collections.defaultdict(lambda: collections.defaultdict(list))
    for cfg, path, secs, why in done:
        if secs is None:
            fails[cfg.split()[0]][why].append(path)
    for tgt in sorted(fails):
        n = sum(len(v) for v in fails[tgt].values())
        nfiles = len({p for v in fails[tgt].values() for p in v})
        print(f"  {tgt}: {n} builds of {nfiles} files failed; by first error:")
        for why, paths in sorted(fails[tgt].items(), key=lambda kv: -len(set(kv[1])))[:12]:
            print(f"    {len(set(paths)):4d} files ({len(paths)} builds): {why}  [e.g. {sorted(set(paths))[0]}]")
    per = collections.defaultdict(lambda: collections.Counter())
    kinds, shown = collections.Counter(), collections.defaultdict(list)
    t0 = time.monotonic()
    for cfg, path, secs in objs:
        arch = X86_64 if cfg.startswith("x86") else AARCH64
        per[cfg]["files"] += 1
        for data, fns in secs:
            insns = [i for _, off, size in fns for i in dc.sweep(arch, data[off:off + size], off)]
            per[cfg]["functions"] += len(fns)
            per[cfg]["instructions"] += len(insns)
            for p in dc.check(arch, data, 0, insns):
                per[cfg]["refused"] += 1
                k = kind(p.why)
                kinds[k] += 1
                if len(shown[k]) < examples:
                    shown[k].append(f"{cfg} {path} +{p.addr:#x}: {p}")
    print(f"corpus check: {time.monotonic() - t0:.0f}s", flush=True)
    print(f"{'config':48} {'functions':>10} {'instructions':>13} {'refused':>8}")
    for cfg in sorted(per):
        c = per[cfg]
        print(f"{cfg:48} {c['functions']:10d} {c['instructions']:13d} {c['refused']:8d}")
    total = {k: sum(c[k] for c in per.values()) for k in ("functions", "instructions", "refused")}
    print(f"{'total':48} {total['functions']:10d} {total['instructions']:13d} {total['refused']:8d}")
    for k, n in kinds.most_common():
        print(f"  false refusals, {k}: {n}")
        for s in shown[k]:
            print(f"    {s}")
    return {"per_config": {k: dict(v) for k, v in per.items()}, "total": total, "kinds": dict(kinds),
            "examples": dict(shown)}


# --------------------------------------------------------------------------- random sweep

ORACLE_C = r"""
#define _GNU_SOURCE
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <fcntl.h>
#include <sys/wait.h>
#include <unistd.h>
#ifndef __APPLE__
#include <ucontext.h>
#endif
#ifdef __APPLE__
#include <libkern/OSCacheControl.h>
#include <pthread.h>
#endif
static unsigned char *page;
static int outfd;
static void handler(int sig, siginfo_t *si, void *ctx) {
    ucontext_t *uc = (ucontext_t *)ctx;
    uintptr_t pc;
#if defined(__APPLE__) && defined(__aarch64__)
    pc = uc->uc_mcontext->__ss.__pc;
#elif defined(__APPLE__)
    pc = uc->uc_mcontext->__ss.__rip;
#elif defined(__aarch64__)
    pc = uc->uc_mcontext.pc;
#else
    pc = uc->uc_mcontext.gregs[REG_RIP];
#endif
    char buf[64];
    const char *n = sig == SIGILL ? "ILL" : sig == SIGSEGV ? "SEGV" : sig == SIGBUS ? "BUS" : sig == SIGTRAP ? "TRAP"
                    : sig == SIGFPE ? "FPE" : "OTHER";
    int len = snprintf(buf, sizeof buf, "%s %ld\n", n, (long)(pc - (uintptr_t)page));
    write(outfd, buf, len);
    _exit(0);
}
int main(void) {
    char line[256];
    int idx = 0;
    while (fgets(line, sizeof line, stdin)) {
        unsigned char code[64];
        int n = 0;
        for (char *p = strtok(line, " \n"); p && n < 48; p = strtok(NULL, " \n")) code[n++] = strtoul(p, NULL, 16);
        int fds[2];
        if (pipe(fds)) return 1;
        pid_t pid = fork();
        if (pid == 0) {
            close(fds[0]);
            outfd = fds[1];
            int devnull = open("/dev/null", O_RDWR);   /* the code under test can't write into the results */
            dup2(devnull, 0), dup2(devnull, 1), dup2(devnull, 2);
#if defined(__APPLE__) && defined(__aarch64__)
            page = mmap(NULL, 0x4000, PROT_READ | PROT_WRITE | PROT_EXEC, MAP_PRIVATE | MAP_ANON | MAP_JIT, -1, 0);
            pthread_jit_write_protect_np(0);
#else
            page = mmap(NULL, 0x4000, PROT_READ | PROT_WRITE | PROT_EXEC, MAP_PRIVATE | MAP_ANON, -1, 0);
#endif
            memcpy(page, code, n);
#if defined(__aarch64__)
            static const unsigned char ret[] = {0xc0, 0x03, 0x5f, 0xd6};
            memcpy(page + n, ret, 4);
#if defined(__APPLE__)
            pthread_jit_write_protect_np(1);
            sys_icache_invalidate(page, 0x4000);
#else
            __builtin___clear_cache((char *)page, (char *)page + 0x4000);
#endif
#else
            page[n] = 0xc3;
#endif
            struct sigaction sa;
            memset(&sa, 0, sizeof sa);
            sa.sa_sigaction = handler;
            sa.sa_flags = SA_SIGINFO;
            int sigs[] = {SIGILL, SIGSEGV, SIGBUS, SIGTRAP, SIGFPE, SIGSYS};
            for (unsigned i = 0; i < sizeof sigs / sizeof *sigs; i++) sigaction(sigs[i], &sa, NULL);
            alarm(1);
            ((void (*)(void))page)();
            write(outfd, "OK 0\n", 5);
            _exit(0);
        }
        close(fds[1]);
        char res[64] = {0};
        int r = read(fds[0], res, sizeof res - 1);
        close(fds[0]);
        int st;
        waitpid(pid, &st, 0);
        if (r <= 0) snprintf(res, sizeof res, "%s 0\n", WIFSIGNALED(st) && WTERMSIG(st) == SIGALRM ? "TIMEOUT" : "OTHER");
        printf("%d %s", idx++, res);
        fflush(stdout);
    }
    return 0;
}
"""


def _oracle(which: str, tmp: Path) -> tuple[str | None, str]:
    """A built oracle for the architecture, or None and why not."""
    m = platform.machine().lower()
    native = {"x86_64": "x86", "amd64": "x86", "arm64": "a64", "aarch64": "a64"}.get(m)
    target = None
    if which == native:
        target = None
    elif which == "x86" and sys.platform == "darwin" and native == "a64":
        target = "x86_64-apple-macos11"            # Rosetta 2
    else:
        return None, f"this host ({sys.platform} {m}) can't run {which} code"
    src, exe = tmp / "oracle.c", tmp / f"oracle-{which}"
    src.write_text(ORACLE_C)
    cmd = [build.clang(), "-O1", "-o", str(exe), str(src)] + ([f"--target={target}"] if target else [])
    if sys.platform == "darwin":
        sdk = subprocess.run(["xcrun", "--show-sdk-path"], capture_output=True, text=True).stdout.strip()
        cmd += ["-isysroot", sdk]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        return None, f"the oracle didn't build: {r.stderr.strip()[:300]}"
    return str(exe), "Rosetta 2" if target else "native"


def sweep(which: str, seed: int, n: int, examples: int) -> dict:
    arch = X86_64 if which == "x86" else AARCH64
    ctx = pypcode.Context(arch.sleigh)
    rng = random.Random(seed)
    pref = [b"", b"", b"\x66", b"\xf3", b"\xf2", b"\x48", b"\xc5", b"\xc4", b"\x62", b"\x0f", b"\x0f\x38",
            b"\x0f\x3a", b"\x66\x0f", b"\xc5\xf9", b"\xc5\xf1", b"\xc4\xe2"]
    cands: dict[bytes, bytes] = {}
    for _ in range(n):
        if which == "x86":
            b = (rng.choice(pref) + bytes(rng.getrandbits(8) for _ in range(14)))[:15]
        else:
            b = rng.getrandbits(32).to_bytes(4, "little")
        try:
            tx = ctx.translate(b, base_address=0x1000, max_instructions=1)
        except Exception:  # noqa: BLE001 - not an instruction to SLEIGH
            continue
        ops = tx.ops
        if any(op.opcode == pypcode.OpCode.CALLOTHER for op in ops) or \
                not any(op.opcode != pypcode.OpCode.IMARK for op in ops):
            continue
        k = next(op.inputs[0].size for op in ops if op.opcode == pypcode.OpCode.IMARK)
        cands.setdefault(b[:k], b)
    keys = list(cands)
    parts = [(0x10000 + 0x100 * i, cands[k]) for i, k in enumerate(keys)]
    insns = [(0x10000 + 0x100 * i, len(k)) for i, k in enumerate(keys)]
    t0 = time.monotonic()
    probs = dc.check(arch, parts[0][1], parts[0][0], insns, parts[1:])
    by = {(p.addr - 0x10000) // 0x100: p for p in probs}
    print(f"sweep {which}: {len(keys)} encodings lifted with no CALLOTHER, {len(by)} refused "
          f"({time.monotonic() - t0:.0f}s)", flush=True)
    kinds = collections.Counter(kind(p.why) for p in by.values())
    with tempfile.TemporaryDirectory(prefix="dcsurvey-oracle-") as tmp:
        exe, how = _oracle(which, Path(tmp))
        hw: dict[int, tuple[str, int]] = {}
        sample = random.Random(1).sample([i for i in range(len(keys)) if i not in by],
                                         min(1000, len(keys) - len(by)))
        if exe:
            run = sorted(by) + sample
            inp = "".join(" ".join(f"{x:02x}" for x in keys[i]) + "\n" for i in run)
            out = subprocess.run([exe], input=inp, capture_output=True, text=True, timeout=7200).stdout
            for line in out.splitlines():
                m = re.fullmatch(r"(\d+) ([A-Z]+) (-?\d+)", line.strip())
                if m and int(m.group(1)) < len(run):
                    hw[run[int(m.group(1))]] = (m.group(2), int(m.group(3)))

    def traps(i: int) -> bool:
        return hw.get(i, ("?", -1)) == ("ILL", 0)
    res: dict = {"encodings": len(keys), "refused": len(by), "kinds": dict(kinds), "oracle": how}
    print(f"  oracle: {how}")
    print(f"  {'reason':22} {'refused':>8} {'trap':>6} {'run (false refusal)':>20}")
    rows = {}
    for k, cnt in kinds.most_common():
        idx = [i for i, p in by.items() if kind(p.why) == k]
        t = sum(traps(i) for i in idx) if exe else None
        rows[k] = {"refused": cnt, "trap": t}
        print(f"  {k:22} {cnt:8d} {t if t is not None else '-':>6} {cnt - t if t is not None else '-':>20}")
        if exe:
            for i in [i for i in idx if not traps(i)][:examples]:
                print(f"      runs: {keys[i].hex()} {by[i]}")
    res["by_kind"] = rows
    if exe:
        miss = [i for i in sample if traps(i)]
        res["accepted_sample"] = {"run": len(sample), "trap": len(miss)}
        print(f"  accepted sample: {len(sample)} run, {len(miss)} trap with SIGILL at the first byte")
        for i in miss[:examples]:
            d = ctx.disassemble(keys[i], 0x1000, max_instructions=1).instructions[0]
            print(f"      traps: {keys[i].hex()} {d.mnem} {d.body}")
    return res


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--quick", action="store_true", help="four configs and smaller sweeps")
    ap.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    ap.add_argument("--examples", type=int, default=10, help="examples printed per reason")
    ap.add_argument("--skip-corpus", action="store_true")
    ap.add_argument("--skip-sweep", action="store_true")
    ap.add_argument("--out", type=Path, help="also write the results as JSON")
    a = ap.parse_args()
    v = versions()
    print(f"host: {platform.system()} {platform.machine()}, python {platform.python_version()}, "
          f"pypcode {getattr(pypcode, '__version__', '?')}")
    for t, d in v.items():
        print(f"{t}: {d['version']} ({d['path']})")
    print(f"LLVM_TESTED in decode_check.py: {dc.LLVM_TESTED} (ignored for this run)", flush=True)
    dc.LLVM_TESTED = range(10 ** 6)
    dc._MAJORS.clear()
    for t in ("llvm-objdump", "llvm-mc"):
        dc._tool(t)                           # a version that can't be read still stops the run here
    results: dict = {"versions": v}
    if not a.skip_corpus:
        configs = QUICK if a.quick else CONFIGS + (MAC_CONFIGS if sys.platform == "darwin" else [])
        results["corpus"] = corpus(configs, a.jobs, a.examples)
    if not a.skip_sweep:
        scale = 10 if a.quick else 1
        results["sweep"] = {"x86": sweep("x86", 3, 60000 // scale, a.examples),
                            "arm64": sweep("a64", 7, 100000 // scale, a.examples)}
    majors = sorted({d["major"] for t, d in v.items() if t != "clang" and d["major"]})
    total = results.get("corpus", {}).get("total", {})
    print(f"SUMMARY: LLVM {'/'.join(map(str, majors)) or '?'}: corpus false refusals "
          f"{total.get('refused', '-')} of {total.get('instructions', '-')} instructions"
          + "".join(f"; sweep {w}: {s['refused']} refused of {s['encodings']}"
                    + (f", {sum(r['refused'] - r['trap'] for r in s['by_kind'].values())} of them run on the CPU, "
                       f"{s['accepted_sample']['trap']} of {s['accepted_sample']['run']} accepted trap"
                       if "accepted_sample" in s else ", no oracle")
                    for w, s in results.get("sweep", {}).items()))
    if a.out:
        a.out.write_text(json.dumps(results, indent=1))


if __name__ == "__main__":
    main()
