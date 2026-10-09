# Documentation verification and screenshot provenance

Historical record for the initial illustrated-docs milestone. Later local effect/sidebar/shader work is recorded in [review verification](review_verification.md).

The illustrated guides describe implementation baseline `23b14eae7e7a3c9468103cda0c4f2dabe4235bb5` on `main`. This documentation update changes README/docs/assets only; no runtime API, demo, default resources, or game checkout is changed.

## Actual captures

- Godot `4.8.dev6.mono.official.8898c2b3d`.
- Compatibility renderer, Intel Iris Plus Graphics, OpenGL 3.3, driver Build 31.0.101.2145.
- Ten real editor captures at 1600 × 1000 and 100% editor scale, cropped to the relevant scene tree, FileSystem subtree, Inspector properties, or Theme color controls.
- Five real runtime captures at 1200 × 760, cropped only where the lower viewport was unused.
- Showcase/state/customization galleries compose the unchanged public components in a disposable documentation fixture. The before/after examples instantiate the unchanged `demo/demo.tscn` and use its existing slider handlers.
- Original full PNG captures remain in the local capture archive. The repository includes 15 optimized WebPs totaling 456,938 bytes, with native-resolution crops, accessible alt text, and captions. No editor UI or control output was fabricated, retouched, or upscaled.

[Capture manifest](assets/capture_manifest.json) records each original PNG hash, crop rectangle, output WebP hash, dimensions, and represented scene/state. Original images and machine/profile logs are kept outside the add-on. A temporary capture plugin was used only in the disposable editor copy and removed afterward; consumers require no plugin.

## Checks

The runtime capture fixture passed **33 assertions**: capacity states, source-resource isolation, saved custom resources, actual host dictionary changes, and resulting widget statuses. A fresh consumer project containing only `addons/aetherglass` passed **23 checks** after a clean import. It constructed the documented CanvasLayer/Control/backdrop/panel/capacity hierarchy, resolved the unique-name host lookup, inherited Theme colors, ran all six capacity examples, executed the customization guide's exact GDScript block, saved/reloaded resources, and reloaded the packed host scene.

The successful editor and runtime capture sessions exited cleanly. Across 2,355 foreground samples, zero samples belonged to the capture process or engine; the original foreground process remained unchanged. No OS input was sent. An earlier startup-race editor attempt was discarded, corrected with verified scene readiness, and excluded from these assets. An intermittent Mono headless-editor shutdown crash was observed during an earlier import; the fresh consumer import and these native capture runs completed cleanly.

The images were visually reviewed at native resolution: Inspector labels and values are readable, relevant fields are retained, and runtime warning text remains sharp. Focused documentation review: typography legibility 4/5, layout/crop relevance 4/5, evidence fidelity 5/5. The small FileSystem crop retains Godot's own truncated `components.json` label; the installation text gives its complete name.

These checks validate the documented configuration and instructions. They do not establish support for every Godot version/renderer or a device frame-time budget. The earlier [implementation verification](verification.md) and [API contract](api.md) remain available.
