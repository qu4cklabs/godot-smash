# godot-smash

Reproducible, stripped **Godot 4.8-stable** (`template_release`) SCons build profile, cross-target compiler flags, and idempotent C++ shader-buffer patch tuned for integrated-GPU laptops (Ryzen 4700U class) and Steam Deck.

Built by [QuackLabs](https://quacklabs.dev) | [Hugging Face Config Repo](https://huggingface.co/qu4cklabs/godot-smash-profiles) | [Contact](mailto:contact@quacklabs.dev)

---

## Part 1: In Plain English

Default Godot export templates include almost everything turned on: 2D physics, VR/XR, multiplayer networking, video decoding, navigation meshes, and C# bindings. That is great for general projects, but if you are building a focused 3D Vulkan game targeting integrated laptops or handheld PCs, you end up shipping dozens of subsystems you never use.

`godot-smash` strips out ~30+ unused modules, keeps the exact 3D runtime pieces we need (Vulkan Mobile, Jolt 3D physics, BasisU/BCdec VRAM texture decoding, occlusion culling, audio, fonts), tunes compiler flags for AMD Zen 2 without breaking LTO, and applies one tiny shader-buffer patch. On our own integrated-GPU test build, pairing this engine profile with a GLB texture stripper removed **87 MB of unused embedded textures** in one pass (plus ~8 MB on a follow-up prop pass) while targeting **35 to 56 FPS** on integrated graphics. Those numbers are from our specific project and hardware, not guaranteed universal benchmarks.

## Part 2: Technical Details & For AI Agents

### Included Files
- `custom.py`: Flag-verified SCons profile for Godot `4.8-stable` (`6b1d9928daae3867beddb1110a99468b4b09cf34`), `template_release` (`x86_64`), `optimize="speed"`, `lto="full"`, `debug_symbols=False`, `use_static_cpp=True`, `production=True`, `deprecated=False`, `tests=False`, `disable_exceptions=True`, `disable_overrides=False`.
- `build_godot_smash.sh`: Reproducible `linuxbsd` + `windows-mingw` template builder with commit hash verification and forward/reverse `git apply --check` idempotency gates.
- `verify_flags.sh`: Checks every `disable_*`, `module_*`, compiler, and linker option directly against `scons --help` (zero invalid flags).
- `probe.sh`: Build-host dependency check (`scons`, `mingw`, `pkg-config`, `python3-venv`, `git`).
- `patches/0001-global-shader-var-buffer-262144.patch`: Raises default `rendering/limits/global_shader_variables/buffer_size` from `65536` to `262144` in `servers/rendering/rendering_server.cpp`.
- `override.cfg.example`: Sample Vulkan Mobile runtime preset (`directional_shadow/size=1024`, `positional_shadow/atlas_size=512`).

### Key Cross-Target SCons Gotchas Solved
1. **Zen 2 Tuning vs. Embree LTO:** Uses `-mtune=znver2 -O3 -fno-math-errno -fomit-frame-pointer` instead of `-march=znver2` to avoid Embree multi-ISA AVX2/LTO mismatches.
2. **ELF vs. Windows Flag Split (`SMASH_TARGET`):**
   - `linuxbsd`: adds `-fno-plt` and `-fno-semantic-interposition`.
   - `windows-mingw`: omits ELF-only flags while keeping Zen 2 tuning.
   - `windows-msvc`: uses `/arch:AVX2 /Oi /fp:fast`.
3. **Gamescope / Steam Deck:** Sets `wayland=False` (gamescope runs via XWayland) to drop the `wayland-scanner` build dependency.
4. **Module Allowlist vs. Strip List:** Keeps `jolt_physics`, `raycast`, `meshoptimizer`, `glslang`, `bcdec`, `basis_universal`, `gdscript`, `gltf`, `ogg`/`vorbis`/`mp3`, `webp`/`jpg`/`svg`, `freetype`/`msdfgen`/`text_server_fb`, `zip`, `noise`; strips `godot_physics_3d`, `godot_physics_2d`, XR/VR, networking/WebRTC/WebSocket/ENet, `navigation_2d/3d`, `theora`, `camera`, `upnp`, `xatlas_unwrap`, `vhacd`, `gridmap`, `csg`, `cvtt`, `betsy`, `lightmapper_rd`, `text_server_adv`, `mono`, `fbx`, `astcenc`, `ktx`, `mbedtls`, `jsonrpc`, `objectdb_profiler`, `interactive_music`, `visual_shader`, and `tilemap`.

### Quick Start
```bash
bash probe.sh
JOBS=$(nproc) bash build_godot_smash.sh
# Linux only (skip MinGW cross-compile):
SKIP_WINDOWS=1 JOBS=$(nproc) bash build_godot_smash.sh
```

> **Note:** Upstream Godot keeps `global_shader_variables/buffer_size` at `65536` to stay lean for web and mobile targets; if you prefer stock Godot binaries, override that key in `project.godot` instead of patching C++.

## License
MIT License. See [LICENSE](./LICENSE).
## Links

- GitHub Profile: [github.com/qu4cklabs](https://github.com/qu4cklabs)
- Lab Log (Dev Blog): [quacklabs.dev/blog](https://quacklabs.dev/blog)
- Hugging Face Org: [huggingface.co/qu4cklabs-org](https://huggingface.co/qu4cklabs-org)
- LinkedIn: [linkedin.com/in/darcy-maloney](https://www.linkedin.com/in/darcy-maloney/)
- Sibling Repos: [local-token-saver](https://github.com/qu4cklabs/local-token-saver) | [duck-hli](https://github.com/qu4cklabs/duck-hli)
