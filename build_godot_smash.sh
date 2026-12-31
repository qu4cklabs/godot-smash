#!/usr/bin/env bash
# Godot-Smash 4.8 builder. Run on your Linux build host:  nohup bash build_godot_smash.sh > build.log 2>&1 &
# Env: JOBS (default 20), TARGETS ("linuxbsd windows"), SKIP_WINDOWS=1
set -euo pipefail
ROOT="${ROOT:-$HOME/godot-smash}"
JOBS="${JOBS:-20}"
TAG="4.8-stable"; COMMIT="6b1d9928daae3867beddb1110a99468b4b09cf34"
HERE="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$ROOT"; cd "$ROOT"

[ -d godot/.git ] || git clone --depth 1 --branch "$TAG" https://github.com/godotengine/godot.git godot
[ "$(git -C godot rev-parse HEAD)" = "$COMMIT" ] || { echo "commit mismatch"; exit 1; }
[ -x .venv/bin/scons ] || { python3 -m venv .venv; .venv/bin/pip -q install scons; }
cp "$HERE/custom.py" godot/custom.py
test -d godot/modules/jolt_physics && echo "jolt_physics: present"
export PATH="$ROOT/.venv/bin:$PATH"
cd godot

# Idempotent reproducible C++ patches (git apply --check gates; skipped if already applied).
for p in "$HERE"/patches/*.patch; do
  [ -e "$p" ] || continue
  if git apply --check -p1 "$p" 2>/dev/null; then git apply -p1 "$p" && echo "patched: $(basename "$p")"
  elif git apply --check -R -p1 "$p" 2>/dev/null; then echo "already applied: $(basename "$p")"
  else echo "PATCH CONFLICT: $p"; exit 1; fi
done
export SMASH_TARGET=linuxbsd
echo "== linuxbsd template_release (znver2) =="
time scons platform=linuxbsd target=template_release arch=x86_64 profile=custom.py -j"$JOBS"

if [ -z "${SKIP_WINDOWS:-}" ]; then
  if command -v x86_64-w64-mingw32-g++ >/dev/null; then
    echo "== windows template_release (mingw) =="
    export SMASH_TARGET=windows-mingw
    time scons platform=windows target=template_release arch=x86_64 use_mingw=yes profile=custom.py -j"$JOBS"
  else
    echo "SKIP windows: mingw missing. Fix: sudo apt install -y g++-mingw-w64-x86-64-posix"
  fi
fi
ls -la bin/
