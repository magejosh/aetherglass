# Changelog

## [Public alpha · 0.1.0-rc.5](https://github.com/magejosh/aetherglass/releases/tag/v0.1.0-rc.5)

The first public build is [`workbench-v1`](https://github.com/magejosh/aetherglass/tree/df0b796214532d8a21355f07380485b1ed9a04c7). The [add-on](https://github.com/magejosh/aetherglass/releases/download/v0.1.0-rc.5/Aetherglass-0.1.0-rc.5-addon.zip) contains only `addons/aetherglass/`. The [developer kit](https://github.com/magejosh/aetherglass/releases/download/v0.1.0-rc.5/Aetherglass-0.1.0-rc.5-kit.zip) adds the installation guide and optional agent skill. For all three workspaces, use the [source project](https://github.com/magejosh/aetherglass/archive/refs/tags/v0.1.0-rc.5.zip).

### Designer Workbench

- Compose 19 kinds of native and glass controls. Test state links, undo edits and save editable Godot scenes. Export a full layout or a reusable branch. Copy a panel with its children and reactions between layouts.
- Added [AetherglassLayout](addons/aetherglass/layout/layout.gd), [AetherglassReaction](addons/aetherglass/layout/reaction.gd), a keyed [warning stack](addons/aetherglass/widgets/warning_stack.gd) and two portable examples.
- Added an [agent skill](skills/aetherglass/SKILL.md) with installation discovery and opt-in live edits. The source project also supports creating scenes offline.
- Simplified Showcase and Studio settings, added contextual help and made the active workspace and effect controls clearer. A button's explicit font color survives startup.

### Visualizer Studio

- Expanded the library from 15 to 45 procedural patterns. Signals and Worlds add 30 algorithms. The original pattern IDs and saved presets still work. Equalizer and Circular Spectrum share the host’s optional 12 audio bins.
- The source project’s Visualizer Studio opens from the Widget Showcase with a live preview. Choose a page to see 15 reference samples, then use **Animate tiles** to run that page.
- Layer up to three lights inside the same glass panel or fill. Use the numbered buttons and choose a blend, intensity and gradient per layer. **Load quiet mix** compares three restrained lights, with an option to return to your previous material.
- Frosting controls background detail independently of base transparency. Directional edge light can follow hover, focus and press.

## 0.1.0-rc.5 · Layered fills and custom shader updates

- Added opt-in `base_color` and `base_opacity` to AetherglassMaterial. The rounded solid color and translucent glass share the same bounds. Existing materials retain the original appearance.
- Fixed a custom layer that could stay white when a host set the shader code after assigning an empty Shader.
- Included a [runnable panel and meter](addons/aetherglass/examples/first_meter.tscn) with a green fill, live glass, edge light and Starfield. Updated the [offline guide](addons/aetherglass/README.md) and [upgrade notes](INSTALL.md#upgrade).
- Simplified Visualizer Studio to Simulated and Manual. One Preview fill slider appears for the bar or game overlay. Game Meters and all 15 algorithms remain available. Host audio analysis and event pulses remain public APIs.
- Added the Liquid Horizon Ring editor icon and demo branding. The Windows launcher imports new artwork on upgrade.

## 0.1.0-rc.4 · Material fills

- Added AetherglassProgressBar and optional fill materials for capacity gauges and sliders. Existing widgets keep their default appearance.
- Added a tunable aspect correction for narrow fills.
- Added editable Health, Mana, Shield and Combat examples. Studio now previews the same material on a panel or bar, exposes glass controls, and can save either a pattern or a complete glass material.
- Separated read-only signal levels from Manual tuning. Added visible navigation in both directions and a backdrop that covers the game viewport through resize.
- The Windows source launcher runs the showcase directly. Pass `--editor` for the scene editor.

## 0.1.0-rc.3 · Procedural visualizers

- Kept the original glass appearance as the default. Added two optional layers between glass and sharp content, a built-in visualizer and a host ShaderMaterial.
- Added 15 procedural algorithms and editable starting looks, including Tesla Coil, Plasma Globe and Lava Lamp. Configure colors, speed, scale, intensity, input mapping and sensitivity. Economy and Still modes support simpler or motion-free panels.
- Added shared scalar, vector, pulse and optional audio-spectrum input. Game signals can target stock glass, lighting, tint, visualizer settings and named shader uniforms through `AetherglassEffectBinding`.
- Added Visualizer studio to the source showcase. Compare patterns, save `.tres` variants, try synthetic audio or simulated and manual channels, and toggle the host meter and low-health edge light.
- The portable add-on includes the runtime and [integration examples](addons/aetherglass/README.md).

## 0.1.0-rc.2 · Widget fixes and performance

- Restored material and scroll observation when controls return to the scene tree. Fixed silent Range and checkbox updates, interrupted drags, disabled slider skins, bare Theme and local override lookup, and right-to-left alignment.
- Kept the sidebar toggle on the same flat/live path as its body. Preserved the separate arrow palette, independent local materials and default glass appearance.
- Reused widget styles during film edits. Updated effect uniforms directly, stopped redundant shader changes, and avoided unnecessary blur work for sharp, zero-spacing and transparent glass.
- Applied finite defaults to invalid glass settings and capacity thresholds. Removed stray punctuation and spaces from capacity readouts.
- Tightened ZIP inventory and consumer checks, verified suite completion and made Light Study report failed captures. Updated the Windows editor launcher.

## 0.1.0-rc.1 · Initial controls and materials

- Reusable glass/backdrop panels, style and effect resources, shared/local material controls, capacity indicators, collapsible sidebar, buttons, checkbox, scrollbar and slider.
- Live diffusion, flat no-screen mode, optional edge light and drifting frost; accepted visual defaults are unchanged.
- MIT license and shader/icon provenance included with the portable add-on.
- Offline installation guide retained inside the add-on, with the correct HBoxContainer capacity base.
- Reproducible ZIP packaging, file hashes, package validation and clean-consumer smoke test tooling.

The rc.1 runtime matched `b45e68a6dc895f51d19210b72e90498cf1fc6a18`.

The rc.1 rendered check covered Windows with Godot 4.8.dev6 and the Compatibility renderer. See [installation and qualification](INSTALL.md#qualification) for the current version. Screen-space capture cannot sample panels drawn after the capture. Live panels add overdraw, so profile Frost Drift on target hardware.
