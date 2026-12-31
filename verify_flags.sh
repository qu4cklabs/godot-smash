#!/usr/bin/env bash
GODOT_DIR="${GODOT_DIR:-.}"
SCONS="${SCONS:-scons}"
cd "$GODOT_DIR" || exit 1
"$SCONS" platform=linuxbsd --help 2>&1 | grep -E '^(disable_|module_(openxr|mobile_vr|webrtc|websocket|enet|multiplayer|navigation|theora|camera|upnp|webxr|xatlas|vhacd|gridmap|csg|cvtt|bcdec|betsy|lightmapper|text_server|jolt|godot_physics|tilemap|mono|fbx|ktx|etcpak|astcenc|basis|tinyexr|mp3|dds|hdr|tga|bmp|interactive|objectdb|visual_shader|jsonrpc|mbedtls|raycast|texture_streaming|minimp3|regex|svg|zip|noise|freetype|msdfgen|gdscript|gltf|ogg|vorbis|webp|jpg|glslang|meshoptimizer|visionos)|optimize|lto|debug_symbols|use_static_cpp|use_sowrap|wayland|x11|speechd|fontconfig|dbus|pulseaudio|alsa|udev|vulkan|opengl3|linker|use_llvm|production|tests|deprecated|minizip|brotli|graphite|accesskit|use_volk|target|arch|ccflags|cxxflags|linkflags|werror|precision|threads|use_lto|lto|separate_debug)' | cut -c1-150
echo ---; grep -n 'disable_' SConstruct | head -30
echo ---; grep -rn 'disable_xr\|disable_physics_2d' --include=SCons* --include=*.py . | head -5
echo ---; ls modules/regex 2>&1 | head -1; grep -n 'minimp3\|"regex"' modules/*/config.py | head
