# Verification: first milestone

Date: 2026-10-02. Engine: `Godot v4.8.dev6.mono.official.8898c2b3d`, executable `C:/Godot/4.8-dev6-mono/Godot_v4.8-dev6_mono_win64/Godot_v4.8-dev6_mono_win64_console.exe`.
Project renderer setting: `gl_compatibility`. All runs were headless; no foreground window or user input was used. Headless runs do not prove GPU shader compilation or appearance.

| Command after assigning $godot to the engine above | Final result |
|---|---|
| `& $godot --headless --path E:/GameDev/Aetherglass --editor --import --quit` | Exit 0, classes/assets imported |
| `& $godot --headless --path E:/GameDev/Aetherglass --script res://tests/regression.gd` | 47 checks, zero failures; exit 0; no warnings |
| `& $godot --headless --path E:/GameDev/Aetherglass --quit-after 3` | Demo smoke exit 0; no warnings |

Regression acceptance cases: normal/near/full/over boundaries; zero/negative/non-finite input; unclamped ratio vs clamped gauge; custom threshold; icon Resource replacement/update/omission; status-transition event counts; shared-resource and material isolation; shader mode selection; resize uniforms; inherited capacity palette updates; padding/theme updates; actual internal layout sizing; independent inventory/energy adapters and runnable component scenes.

Local raw logs are in ignored `evidence/import.log`, `evidence/regression.log`, `evidence/demo.log`. An initial import attempt completed class registration/asset import but crashed during shutdown with `0xC0000005` in `Godot.NativeInterop.NativeFuncs.godotsharp_internal_object_get_associated_gchandle` / `GodotObject.Finalize`. The final import and runtime checks exited cleanly; the initial shutdown failure has not been attributed to a confirmed cause.

Both Dwarf shader references matched SHA-256 `7638ad3d00735005f864ff9127f9548af30c04bc2b02bbeea05385c0f24529d1d` when read. References were not modified; only isolated Aetherglass files were written. Shader derivation is recorded in `source_provenance.json`.

Not yet verified: rendered Compatibility appearance, screen-copy ordering on a GPU, shader edge/overlap/scale behavior, device frame times and other Godot versions/renderers. No performance guarantee or universal compatibility claim is made. No game integration, release or distribution license is included.
