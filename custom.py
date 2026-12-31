# Godot-Smash 4.8 (4.8-stable, 6b1d9928d) SCons profile for your 3D Godot game.
# Target: AMD Zen 2 (Ryzen 7 4700U laptop + Steam Deck). Template builds only.
# Usage: scons platform=linuxbsd target=template_release arch=x86_64 profile=custom.py
# Every key below was verified against `scons --help` of the cloned 4.8-stable tree
# (see verify_flags.sh): 0 invalid options.

# ---- Optimization / link ----
optimize = "speed"
lto = "full"
debug_symbols = False
use_static_cpp = True
production = True
deprecated = False       # drop 3.x/4.x compat shims
tests = False
werror = False
disable_exceptions = True
disable_overrides = False  # keep override.cfg lookups for Mobile/Toaster switching

# Zen 2 instruction scheduling (-mtune=znver2 avoids Embree multi-ISA AVX2/LTO mismatch while tuning for Ryzen 4700U + Steam Deck!)
# SMASH_TARGET=linuxbsd (default) | windows-mingw | windows-msvc  (set by build_godot_smash.sh / env)
import os as _os
_t = _os.environ.get("SMASH_TARGET", "linuxbsd")
if _t == "windows-msvc":
    ccflags = "/arch:AVX2 /Oi /fp:fast"   # MSVC has no -mtune; AVX2 baseline = Zen 2+
    cxxflags = ""
elif _t == "windows-mingw":
    ccflags = "-mtune=znver2 -O3 -fno-math-errno -fomit-frame-pointer"   # -fno-plt/-fno-semantic-interposition are ELF-only
    cxxflags = ""
else:
    ccflags = "-mtune=znver2 -O3 -fno-math-errno -fno-plt -fomit-frame-pointer"
    cxxflags = "-fno-semantic-interposition"

# ---- Feature disables (engine-level) ----
disable_physics_2d = True
disable_navigation_2d = True
disable_navigation_3d = True
disable_xr = True
opengl3 = False           # Vulkan only (Mobile renderer)
vulkan = True
wayland = False           # Deck runs gamescope via XWayland; avoids wayland-scanner dep
accesskit = False
speechd = False
fontconfig = False
graphite = False

# ---- Stripped modules ----
module_openxr_enabled = False
module_mobile_vr_enabled = False
module_visionos_xr_enabled = False
module_webrtc_enabled = False
module_websocket_enabled = False
module_enet_enabled = False
module_multiplayer_enabled = False
module_navigation_2d_enabled = False
module_navigation_3d_enabled = False
module_theora_enabled = False
module_camera_enabled = False
module_upnp_enabled = False
module_webxr_enabled = False
module_xatlas_unwrap_enabled = False
module_vhacd_enabled = False
module_gridmap_enabled = False
module_csg_enabled = False
module_cvtt_enabled = False
module_bcdec_enabled = True            # VRAM-compressed BPTC/BCn texture decoding (compress/mode=2)
module_betsy_enabled = False
module_lightmapper_rd_enabled = False
module_text_server_adv_enabled = False   # keep text_server_fb
module_mono_enabled = False
module_fbx_enabled = False
module_basis_universal_enabled = True  # VRAM-compressed BasisU/BPTC texture decoding (compress/mode=2)
module_astcenc_enabled = False
module_ktx_enabled = False
module_mbedtls_enabled = False
module_jsonrpc_enabled = False
module_objectdb_profiler_enabled = False
module_interactive_music_enabled = False

# ---- Kept (explicitly True for documentation) ----
module_gdscript_enabled = True
module_gltf_enabled = True
module_ogg_enabled = True
module_vorbis_enabled = True
module_webp_enabled = True
module_jpg_enabled = True
module_svg_enabled = True
module_freetype_enabled = True
module_msdfgen_enabled = True
module_text_server_fb_enabled = True
module_zip_enabled = True
module_noise_enabled = True
module_godot_physics_3d_enabled = False   # project.godot 3d/physics_engine="Jolt Physics"
module_jolt_physics_enabled = True   # present in 4.8
module_glslang_enabled = True
module_meshoptimizer_enabled = True
module_raycast_enabled = True        # occlusion culling (occlusion culling pass adds OccluderInstance3D)
module_visual_shader_enabled = False   # audited: 0 VisualShader refs in your project directory (templates only)
module_tilemap_enabled = False       # audited: TileMap only in addons/phantom_camera/examples (unused demo scenes)
module_godot_physics_2d_enabled = False  # matches disable_physics_2d = True
module_mp3_enabled = True            # 4 .mp3 assets in use
