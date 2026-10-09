# Verification: first milestone

Date: 2026-10-02. Engine: `Godot v4.8.dev6.mono.official.8898c2b3d`.
Project renderer setting: `gl_compatibility`. All runs were headless; no foreground window or user input was used. Headless runs do not prove GPU shader compilation or appearance.

| Command after assigning $godot to the engine above | Final result |
|---|---|
| `& $godot --headless --path . --editor --import --quit` | Exit 0, classes/assets imported |
| `& $godot --headless --path . --script res://tests/regression.gd` | 47 checks, zero failures; exit 0; no warnings |
| `& $godot --headless --path . --quit-after 3` | Demo smoke exit 0; no warnings |

Regression acceptance cases: normal/near/full/over boundaries; zero/negative/non-finite input; unclamped ratio vs clamped gauge; custom threshold; icon Resource replacement/update/omission; status-transition event counts; shared-resource and material isolation; shader mode selection; resize uniforms; inherited capacity palette updates; padding/theme updates; actual internal layout sizing; independent inventory/energy adapters and runnable component scenes.

Local raw logs are in ignored `evidence/import.log`, `evidence/regression.log`, `evidence/demo.log`. An initial import attempt completed class registration/asset import but crashed during shutdown with `0xC0000005` in `Godot.NativeInterop.NativeFuncs.godotsharp_internal_object_get_associated_gchandle` / `GodotObject.Finalize`. The final import and runtime checks exited cleanly; the initial shutdown failure has not been attributed to a confirmed cause.

Both Dwarf shader references matched SHA-256 `7638ad3d00735005f864ff9127f9548af30c04bc2b02beea05385c0f24529d1d` when read. References were not modified; only isolated Aetherglass files were written. Shader derivation is recorded in `source_provenance.json`.

Not yet verified: rendered Compatibility appearance, screen-copy ordering on a GPU, shader edge/overlap/scale behavior, device frame times and other Godot versions/renderers. No performance guarantee or universal compatibility claim is made. No game integration or release was included in this initial milestone. The owner subsequently selected [MIT](../LICENSE) on 2026-10-02.

## Reviewed QA corrections

Corrections build on the original first-milestone commit `1f5c8e3076bbad570cd9800ed8449d982d94b37a`.

Six added QA checks first reproduced six failures (53 total checks, exit 1): glass origin inset, glass size inset, actual surface vs shader quad mismatch, bounds after resize, fallback style refresh and fallback icon refresh. Log: `evidence/qa_reproduction.log`.

Corrections: glass now lives under a non-Control wrapper outside PanelContainer sorting. Panel/capacity controls observe the effective style/icon Resource, including null-property fallbacks, and detach previous subscriptions when switching. The public capacity presentation API and original demo layout remain unchanged.

Final narrowed result: **53 checks, 0 failures**, regression exit 0; import exit 0; three-frame demo exit 0; final logs contain no warnings/errors. Exact commands use the same engine and repository-root path shown above. Final narrowed checks are recorded in `evidence/qa_only_regression.log`, `evidence/qa_only_import.log`, and `evidence/qa_only_demo.log`. No GPU render, screenshot or performance run was performed. No Dwarf files were edited.

Independent QA reported that all six original defects are fixed, with **42 wrapper-aware checks passing**. The original fixture retains one structural assertion failure because it expected `show_behind_parent` directly on the ColorRect. That flag now belongs to the Node2D wrapper, which moves the glass outside PanelContainer layout. This fixture failure is retained as a documented structural mismatch, not reported as a fully passing original fixture. GPU appearance and performance remain unverified.

The independently reviewed pre-commit correction candidate had content SHA-256 `dba0f70b3f44379e7a475b77d36950bc93e649e406148276260eefec7fae9131`. Only this verification summary was subsequently sanitized/updated for the commit; runtime source and regressions match the reviewed candidate. Optional presentation work and raw local evidence are excluded from the repository commit.
