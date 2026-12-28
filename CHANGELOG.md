# Changelog

## 0.1.0-rc.5 · Private review

- Added opt-in `base_color` and `base_opacity` to AetherglassMaterial. The rounded solid color and translucent glass share the same bounds. Existing materials retain the original appearance.
- Fixed a custom layer that could stay white when a host set the shader code after assigning an empty Shader.
- Included a [runnable panel and meter](addons/aetherglass/examples/first_meter.tscn) with a green fill, live glass, edge light and Starfield. Updated the [offline guide](addons/aetherglass/README.md) and [upgrade notes](INSTALL.md#upgrade).
- Simplified Visualizer Studio to Simulated and Manual. One Preview fill slider appears for the bar or game overlay. Game Meters and all 15 algorithms remain available. Host audio analysis and event pulses remain public APIs.
- Added the Liquid Horizon Ring editor icon and demo branding. The Windows launcher imports new artwork on upgrade.

## 0.1.0-rc.4 · Local material fills candidate

- Added AetherglassProgressBar and optional fill materials for capacity gauges and sliders. Existing widgets keep their default appearance.
- Added a tunable aspect correction for narrow fills.
- Added editable Health, Mana, Shield and Combat examples. Studio now previews the same material on a panel or bar, exposes glass controls, and can save either a pattern or a complete glass material.
- Separated read-only signal levels from Manual tuning. Added visible navigation in both directions and a backdrop that covers the game viewport through resize.
- The Windows source launcher runs the showcase directly. Pass `--editor` for the scene editor.

## 0.1.0-rc.3 · Local visualizer candidate

- Kept the original glass appearance as the default. Added two optional layers between glass and sharp content, a built-in visualizer and a host ShaderMaterial.
- Added 15 procedural algorithms and editable starting looks, including Tesla Coil, Plasma Globe and Lava Lamp. Configure colors, speed, scale, intensity, input mapping and sensitivity. Economy and Still modes support simpler or motion-free panels.
- Added shared scalar, vector, pulse and optional audio-spectrum input. Game signals can target stock glass, lighting, tint, visualizer settings and named shader uniforms through `AetherglassEffectBinding`.
- Added Visualizer studio to the source showcase. Compare patterns, save `.tres` variants, try synthetic audio or simulated and manual channels, and toggle the host meter and low-health edge light.
- The portable add-on includes the runtime and [integration examples](addons/aetherglass/README.md). The separate rc.2 cleanup ZIP remains available locally. No downstream installs or release access changed.

## 0.1.0-rc.2 · Local cleanup candidate

- Restored material and scroll observation when controls return to the scene tree. Fixed silent Range and checkbox updates, interrupted drags, disabled slider skins, bare Theme and local override lookup, and right-to-left alignment.
- Kept the sidebar toggle on the same flat/live path as its body. Preserved the separate arrow palette, independent local materials and default glass appearance.
- Reused widget styles during film edits. Updated effect uniforms directly, stopped redundant shader changes, and avoided unnecessary blur work for sharp, zero-spacing and transparent glass.
- Applied finite defaults to invalid glass settings and capacity thresholds. Removed stray punctuation and spaces from capacity readouts.
- Tightened ZIP inventory and consumer checks, verified suite completion and made Light Study report failed captures. Updated the Windows editor launcher.

## 0.1.0-rc.1 · Historical local candidate

First proposed public release candidate. No public release or tag has been created.

- Reusable glass/backdrop panels, style and effect resources, shared/local material controls, capacity indicators, collapsible sidebar, buttons, checkbox, scrollbar and slider.
- Live diffusion, flat no-screen mode, optional edge light and drifting frost; accepted visual defaults are unchanged.
- MIT license and shader/icon provenance included with the portable add-on.
- Offline installation guide retained inside the add-on, with the correct HBoxContainer capacity base.
- Reproducible ZIP packaging, file hashes, package validation and clean-consumer smoke test tooling.

The rc.1 runtime matched `b45e68a6dc895f51d19210b72e90498cf1fc6a18`. Dwarf Miner uses the same runtime source. Integration is separate from the owner's successful-use acceptance and permission to publish.

Known limits: rendered qualification is Windows/Compatibility on Godot 4.8.dev6; stable Godot releases and other platforms/renderers need separate validation. Screen-space capture cannot sample panels drawn after the capture, and every live panel adds fill/overdraw cost. Frost Drift is intended for higher quality settings where the device budget permits.
