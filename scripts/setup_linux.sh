#!/usr/bin/env bash
# Set up DrDoom on a fresh Debian or Ubuntu machine (a cloud VM, a container, a new laptop), the same way CI
# does (.github/actions/setup): Ubuntu's clang, lld, LLVM's tools, z3 and bubblewrap, then Python 3.12 and the
# locked dependencies through uv.
#
#   scripts/setup_linux.sh             # enough for the test suite (tests that need Ghidra skip themselves)
#   scripts/setup_linux.sh --ghidra    # also JDK 21, Ghidra 12.1.4 (checksum verified) and PyGhidra
#
# With --ghidra, Ghidra goes to ~/.drdoom/ghidra and the last line printed is the export to run:
#   export GHIDRA_INSTALL_DIR=...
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

# Ubuntu 24.04 and later stop unprivileged user namespaces, which bubblewrap (the compiler sandbox) needs.
# Landlock is the fallback when this can't be changed (in many containers it can't).
$SUDO sysctl -w kernel.apparmor_restrict_unprivileged_userns=0 >/dev/null 2>&1 || true

if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi
uv python install 3.12
if [ "$GHIDRA" = 1 ]; then uv sync --locked --extra ghidra; else uv sync --locked; fi
uv run python -c "from drdoom import sandbox; print('compiler sandbox:', sandbox.pick())"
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
  echo "export GHIDRA_INSTALL_DIR=$GHIDRA_INSTALL_DIR"
fi
