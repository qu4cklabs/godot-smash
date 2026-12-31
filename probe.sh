#!/usr/bin/env bash
# Host probe for Godot-Smash build host
for c in scons python3 git x86_64-w64-mingw32-g++ x86_64-w64-mingw32-g++-posix clang++ ld.lld mold ccache pkg-config g++ gold; do
  printf "%s: " "$c"; command -v "$c" || echo MISSING
done
g++ --version | head -1
nproc; free -g | sed -n 2p; df -h ~ | tail -1
for p in x11 xcursor xinerama xi xrandr gl alsa libpulse udev xkbcommon dbus-1 wayland-client; do
  pkg-config --exists $p && echo "pc:$p ok" || echo "pc:$p MISSING"
done
python3 -m venv --help >/dev/null 2>&1 && echo venv-ok || echo venv-MISSING
python3 -c "import ensurepip" 2>&1 | head -1
timeout 20 git ls-remote --tags https://github.com/godotengine/godot.git '4.8*' 2>&1 | tail -3
ls ~/godot-smash 2>&1 | head
