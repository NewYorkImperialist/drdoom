#!/usr/bin/env bash
# Set up DrDoom on a fresh Debian or Ubuntu machine (a cloud VM, a container, a new laptop), the same way CI
# does (.github/actions/setup): Ubuntu's clang, lld, LLVM's tools, z3 and bubblewrap, then Python 3.12 and the
# locked dependencies through uv.
#
#   scripts/setup_linux.sh             # enough for the test suite (tests that need Ghidra skip themselves)
#   scripts/setup_linux.sh --ghidra    # also JDK 21, Ghidra 12.1.4 (checksum verified) and PyGhidra
#
# With --ghidra, Ghidra goes to ~/.drdoom/ghidra. If the system's LLVM is not 21 or 23 (Ubuntu 24.04 has 18),
# LLVM 23's release build goes to ~/.drdoom/llvm. The script ends with the export lines to run, one per line:
#   export PATH=...            (only when it installed LLVM)
#   export GHIDRA_INSTALL_DIR=... (only with --ghidra)
# Run it from the repository root. It uses sudo for apt when not run as root.
set -euo pipefail

GHIDRA=0
for arg in "$@"; do
  case "$arg" in
    --ghidra) GHIDRA=1 ;;
    *) echo "unknown option: $arg (only --ghidra)" >&2; exit 2 ;;
  esac
done
[ -f pyproject.toml ] && grep -q '^name = "drdoom"' pyproject.toml || { echo "run this from the DrDoom repository root" >&2; exit 2; }

SUDO=""
[ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null && SUDO="sudo"

pkgs=(clang lld llvm z3 bubblewrap curl ca-certificates unzip)
[ "$GHIDRA" = 1 ] && pkgs+=(openjdk-21-jdk-headless)
$SUDO apt-get update -q
DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -q "${pkgs[@]}"
clang --version | head -1
ld.lld --version
z3 --version

# Every proof checks Ghidra's decoding with llvm-objdump and llvm-mc from LLVM 21 or 23 (decode_check.LLVM_TESTED).
# Ubuntu 24.04's packages are LLVM 18. Then use LLVM's own release build (checksum verified) in ~/.drdoom/llvm,
# first on PATH for the rest of this script; the last line printed says to put it first on PATH.
llvm_major() { "$1" --version 2>/dev/null | grep -o 'version [0-9]*' | head -1 | grep -o '[0-9]*'; }
objdump=$(command -v llvm-objdump || ls /usr/lib/llvm-*/bin/llvm-objdump 2>/dev/null | sort -V | tail -1 || true)
LLVM_PATH=""
case "$(llvm_major clang)/$( [ -n "$objdump" ] && llvm_major "$objdump")" in
  21/21|23/23) ;;
  *)
    lver=23.1.8
    tarball=LLVM-${lver}-Linux-X64.tar.zst
    lsha=d14d3b1a4aa77813d489e79ea27c9dd8f9d560f6be416ece307dffaf8e3a4c0b   # the GitHub release's asset digest
    ldest="$HOME/.drdoom/llvm/LLVM-${lver}-Linux-X64"
    if [ ! -x "$ldest/bin/llvm-objdump" ]; then
      [ "$(uname -m)" = x86_64 ] || { echo "LLVM $lver's release build is x86-64 only here; install LLVM 21 or 23 yourself" >&2; exit 1; }
      DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -q zstd
      mkdir -p "$HOME/.drdoom/llvm"
      tmp=$(mktemp -d)
      echo "clang/llvm-objdump are not LLVM 21 or 23: downloading LLVM $lver (1.2 GB)"
      curl -fL --retry 3 -o "$tmp/$tarball" "https://github.com/llvm/llvm-project/releases/download/llvmorg-${lver}/$tarball"
      echo "$lsha  $tmp/$tarball" | sha256sum -c -
      # Static libraries and C++ headers are most of the size and nothing here uses them (clang's own
      # headers, lib/clang/<N>/include, are kept: freestanding builds need stdint.h and friends).
      # (The archive is compressed with a 1 GB window: zstd needs --long=31 to unpack it.)
      zstd -dc --long=31 "$tmp/$tarball" | tar -xf - -C "$HOME/.drdoom/llvm" --exclude='*.a' --exclude="LLVM-${lver}-Linux-X64/include"
      rm -rf "$tmp"
    fi
    LLVM_PATH="$ldest/bin"
    export PATH="$LLVM_PATH:$PATH"
    ;;
esac
clang --version | head -1
llvm-objdump --version | grep -i 'llvm version'

# Ubuntu 24.04 and later stop unprivileged user namespaces, which bubblewrap (the compiler sandbox) needs.
# Landlock is the fallback when this can't be changed (in many containers it can't).
$SUDO sysctl -w kernel.apparmor_restrict_unprivileged_userns=0 >/dev/null 2>&1 || true

if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi
uv python install 3.12
if [ "$GHIDRA" = 1 ]; then uv sync --locked --extra ghidra; else uv sync --locked; fi
uv run python -c "
import sys
from drdoom import sandbox
k = sandbox.pick()
print('compiler sandbox:', k)
sys.exit(f'no compiler sandbox works here (DrDoom refuses to compile without one): run uv run drdoom setup to see why' if k == 'none' else 0)
"
uv run python -c "
import os
from drdoom import build
tools = {t: build.tool(t) for t in ('clang', 'ld.lld', 'llvm-mc', 'llvm-objcopy', 'llvm-objdump',
                                    'llvm-readelf', 'llvm-strip', 'llvm-nm')}
missing = [t for t, p in tools.items() if not os.path.isabs(p)]
assert not missing, f'not found: {missing}'
print('LLVM tools found')
"

if [ "$GHIDRA" = 1 ]; then
  ver=12.1.4
  zip=ghidra_${ver}_PUBLIC_20260921.zip
  sha=ddac49f903da9d5bac833e5cc79395098b9c33cfd3279be5f31bd00387d2d4db   # from the GitHub release's asset digest
  dest="$HOME/.drdoom/ghidra"
  if [ ! -x "$dest/ghidra_${ver}_PUBLIC/support/analyzeHeadless" ]; then
    mkdir -p "$dest"
    tmp=$(mktemp -d)
    curl -fL --retry 3 -o "$tmp/$zip" "https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_${ver}_build/$zip"
    echo "$sha  $tmp/$zip" | sha256sum -c -
    unzip -q "$tmp/$zip" -d "$dest"
    rm -rf "$tmp"
  fi
  export GHIDRA_INSTALL_DIR="$dest/ghidra_${ver}_PUBLIC"
  uv run python -c "import pyghidra; print('pyghidra', pyghidra.__version__)"
fi
echo "Setup done. Run these before using DrDoom in this shell:"
if [ -n "$LLVM_PATH" ]; then echo "export PATH=$LLVM_PATH:\$PATH"; fi
if [ "$GHIDRA" = 1 ]; then echo "export GHIDRA_INSTALL_DIR=$GHIDRA_INSTALL_DIR"; fi
