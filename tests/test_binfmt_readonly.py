"""Memory the loader write-protects after its fixups is read-only: Mach-O `__DATA_CONST` (SG_READ_ONLY) and
ELF PT_GNU_RELRO in what ld.so loads.

Both hold const tables that need fixups (pointer tables in a dylib or a .so). A store into them crashes on
hardware, and their bytes are constants the original was compiled against, except the pointer slots the
loader fills: rebases (RELATIVE) resolve to the link address, binds (imports) stay unknown, never the
file's chained-fixup encodings.
"""
from __future__ import annotations

import sys
import tempfile
from pathlib import Path

import pytest

from drdoom import binfmt, build
from drdoom.equiv import COUNTEREXAMPLE, PROVEN
from drdoom.symex import Signature as S
from tests.helpers import _pair, original, prove_and_replay

TABLE = """
extern void *malloc(unsigned long);
int a(int x) { return x + 1; }
int b(int x) { return x * 3; }
struct E { long id; int (*fn)(int); };
const struct E T[2] = {{3, a}, {5, b}};
void *(*const ext[1])(unsigned long) = {malloc};
"""
REC_DECLS = ("struct E { long id; int (*fn)(int); };\nextern const struct E T[2];\n"
             "int a(int x);\nint b(int x);\n")


def _macho(extra: str):
    if sys.platform != "darwin" or not build.macos_sdk():
        pytest.skip("Mach-O test builds need macOS (the SDK from xcrun)")
    return original(TABLE + extra, "aarch64-macho")


def _elf_so(extra: str, arch_name: str) -> binfmt.Image:
    """A shared library, linked as ld.so would load it (lld's default -z relro). For aarch64, RELRO is padded
    to 64 KiB pages: lld pads it to 4 KiB by default, and on a 16/64 KiB-page kernel that tail stays
    writable, so binfmt treats it as writable (tests/test_binfmt_elf.py)."""
    from drdoom.arch import AARCH64, X86_64
    arch = {"x86_64": X86_64, "aarch64": AARCH64}[arch_name]
    work = Path(tempfile.mkdtemp(prefix="drdoom-so-"))
    (work / "lib.c").write_text(TABLE + extra)
    build._run([build.clang(), f"--target={arch.clang_target_elf}", *build.COMMON_CFLAGS, "-fPIC",
                "-fvisibility=hidden", *arch.extra_cflags, "-c", "-o", str(work / "lib.o"), str(work / "lib.c")],
               "compile", workdir=work.resolve())
    pages = ["-z", "common-page-size=65536", "-z", "max-page-size=65536"] if arch_name == "aarch64" else []
    build._run([build.tool("ld.lld"), "-shared", *pages, "-o", str(work / "lib.so"), str(work / "lib.o")], "link",
               workdir=work.resolve())
    return binfmt.load(work / "lib.so")


def _segment_at(im: binfmt.Image, addr: int) -> binfmt.Segment:
    return next(s for s in im.segments if s.addr <= addr < s.addr + len(s.data))


def _known(im: binfmt.Image, addr: int, n: int) -> bytes | None:
    for a, d in im.rodata:
        if a <= addr and addr + n <= a + len(d):
            return d[addr - a:addr - a + n]
    return None


def _overlaps_rodata(im: binfmt.Image, addr: int, n: int) -> bool:
    return any(a < addr + n and addr < a + len(d) for a, d in im.rodata)


def _q(v: int) -> bytes:
    return v.to_bytes(8, "little")


IMAGES = [pytest.param(lambda: _macho(""), id="macho-arm64"),
          pytest.param(lambda: _elf_so("", "x86_64"), id="elf-so-x86_64"),
          pytest.param(lambda: _elf_so("", "aarch64"), id="elf-so-aarch64")]


@pytest.mark.parametrize("load", IMAGES)
def test_table_segment_is_not_writable(load):
    im = load()
    seg = _segment_at(im, im.symbols["T"])
    assert not seg.writable and not seg.executable


@pytest.mark.parametrize("load", IMAGES)
def test_table_bytes_are_known_with_rebases_resolved(load):
    im = load()
    t = im.symbols["T"]
    # ids are plain constants; the function pointers are rebased to the functions' link addresses.
    assert _known(im, t, 32) == _q(3) + _q(im.symbols["a"]) + _q(5) + _q(im.symbols["b"])
    assert im.read(t + 8, 8) == _q(im.symbols["a"])          # the loaded value, not the fixup encoding


@pytest.mark.parametrize("load", IMAGES)
def test_import_pointer_is_unknown(load):
    """ext[0] = malloc is bound at load time: no file byte says where malloc is."""
    im = load()
    assert not _overlaps_rodata(im, im.symbols["ext"], 8)


def test_macho_other_segments_keep_their_writability():
    im = _macho("int counter;\nint bump(void) { return ++counter; }\n")
    assert _segment_at(im, im.symbols["counter"]).writable
    assert not _segment_at(im, im.symbols["bump"]).writable


def test_static_elf_relro_unchanged():
    """A static executable has no loader to re-protect RELRO (musl, bare _start): it stays writable."""
    im = original("int g(int x) { return x; }\nint (*const P[1])(int) = {g};\n"
                  "int counter;\nint bump(void) { return ++counter; }\n", "x86_64-elf")
    assert _segment_at(im, im.symbols["counter"]).writable


# --- through the prover -------------------------------------------------------------------------------

def test_store_into_data_const_is_a_crash():
    """Was wrongly PROVEN: the original rewrites a __DATA_CONST entry with its own value. The model let
    the store land (initprot rw-), but dyld has write-protected the segment, so it crashes every time."""
    orig = _macho("int f(int i) { volatile long *q = (volatile long *)&T[0].id; *q = *q; return i; }\n")
    res, diffs, _ = prove_and_replay(orig, "f", "int f(int i) { return i; }\n", S(4, [4]), {}, [], fuzz=20)
    assert res.verdict == COUNTEREXAMPLE, (res.verdict, res.reason)
    assert any("fault" in d for d in diffs), diffs


def test_data_const_id_is_a_constant():
    """Was a false alarm (liblzma coder_find): the original folds T[1].id to 5, the recovery loads it, and
    the solver chose the __DATA_CONST bytes freely."""
    orig = _macho("long f(void) { return T[1].id; }\n")
    res, _, fuzz = prove_and_replay(orig, "f", REC_DECLS + "long f(void) { return T[1].id; }\n",
                                    S(8, []), {}, ["T"], fuzz=20)
    assert res.verdict == PROVEN, (res.verdict, res.reason)
    assert not fuzz, fuzz


def test_data_const_function_pointer_is_rebased():
    """The pointer slot holds the rebased address of a (a chained-fixup encoding in the file)."""
    orig = _macho("int f(void) { return T[0].fn == a; }\n")
    res, _, fuzz = prove_and_replay(orig, "f", REC_DECLS + "int f(void) { return T[0].fn == a; }\n",
                                    S(4, []), {}, ["T", "a"], fuzz=20)
    assert res.verdict == PROVEN, (res.verdict, res.reason)
    assert not fuzz, fuzz


def test_data_const_import_slot_is_not_the_file_bytes():
    """Soundness: ext[0] is bound to malloc at load time. Claiming it holds the file's fixup encoding must
    not be PROVEN."""
    orig = _macho("void *g(void) { return (void *)ext[0]; }\n")
    raw = int.from_bytes(orig.read(orig.symbols["ext"], 8), "little")
    res = _pair(orig, "g", f"void *g(void) {{ return (void *){raw:#x}ul; }}\n", S(8, []), {}, []).prove()
    assert res.verdict != PROVEN, (res.verdict, res.reason)


def test_store_into_relro_is_a_crash_elf_so():
    orig = _elf_so("int f(int i) { volatile long *q = (volatile long *)&T[0].id; *q = *q; return i; }\n",
                   "x86_64")
    pair = _pair(orig, "f", "int f(int i) { return i; }\n", S(4, [4]), {}, [])
    res = pair.prove()
    assert res.verdict == COUNTEREXAMPLE, (res.verdict, res.reason)
    assert any("fault" in d for d in pair.replay(res.counterexample))


def test_store_into_import_slot_is_a_crash():
    """ext[0] is in __DATA_CONST but left out of rodata (its loaded value is unknown): the store still
    crashes on hardware."""
    orig = _macho("int f(int i) { void *volatile *p = (void *volatile *)&ext[0]; *p = *p; return i; }\n")
    res = _pair(orig, "f", "int f(int i) { return i; }\n", S(4, [4]), {}, []).prove()
    assert res.verdict == COUNTEREXAMPLE, (res.verdict, res.reason)
