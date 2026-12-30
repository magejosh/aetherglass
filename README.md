# Aetherglass

**Aetherglass is a liquid-glass UI library for Godot with built-in state-reactive controls that respond to player state, gameplay events and environmental conditions.**

**[Free public alpha](https://github.com/magejosh/aetherglass/releases/tag/v0.1.0-rc.5)** · Godot 4.8 · [MIT](LICENSE)

[Install the add-on](https://github.com/magejosh/aetherglass/releases/download/v0.1.0-rc.5/Aetherglass-0.1.0-rc.5-addon.zip) in an existing game. [Download the source project](https://github.com/magejosh/aetherglass/archive/refs/tags/v0.1.0-rc.5.zip) to open Widget Showcase, Visualizer Studio or Designer Workbench. For the add-on, offline instructions and first-party agent skill together, download the [developer kit](https://github.com/magejosh/aetherglass/releases/download/v0.1.0-rc.5/Aetherglass-0.1.0-rc.5-kit.zip).

![Aetherglass · Liquid Horizon Ring](docs/assets/brand/aetherglass.webp)

Wrap ordinary Godot Controls in floating glass panels or give buttons, sliders and meters a shared glass material. Plain glass is the default. Your game supplies the values and signals that change the UI. Aetherglass has no built-in knowledge of your player, combat rules or weather system.

[Install](INSTALL.md) · [First meter](addons/aetherglass/examples/first_meter.tscn) · [Designer Workbench](docs/workbench.md) · [Agent skill](skills/aetherglass/SKILL.md) · [Inspector guide](docs/getting_started.md) · [API](docs/api.md)

## What the glass can tell the player

| Signal from your game | Response in the UI |
|---|---|
| Health falls below 35% | A warm edge lights up around a live glass panel. It switches off when health recovers. |
| A spell goes on cooldown | Its button disables and reads **Recharging**. When the spell is ready, the button lights up and reads **Cast**. |
| Fog rolls in | A cool tint deepens across panels sharing a material. The spell button keeps its own colors. |

See the [panel and button example](addons/aetherglass/README.md#react-to-game-signals) for all three signal handlers. To drive another effect, [choose a target property in the Inspector](addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) and call `apply()` when the value changes.

## Try it

Open [project.godot](project.godot) in Godot 4.8 stable and press **F5**. On Windows, double-click [Try_Aetherglass_Showcase.cmd](Try_Aetherglass_Showcase.cmd) to play directly. Pass `--editor` to edit the showcase. To choose a specific Godot installation, set `GODOT` to the full path of its executable.

- **Widget Showcase → Activate**. Hover or tab to a button to see three directional highlights. Hold it down for a brighter edge. The shared panels stay clear.
- **Widget Showcase → Simulate low energy**. Watch the button change tint and glow while its surrounding panel keeps its appearance. **Restore energy** switches it back. See [`set_energy_warning()`](demo/showcase/showcase.gd).
- **Widget Showcase → Game meters**. Take two hits to see the health rim light up. Cast a spell to drain mana and accelerate the vortex. Guard restores shield facets. See [the value and event handlers](demo/showcase/meters.gd).
- **Visualizer Studio**. Browse 45 patterns across Originals, Signals and Worlds. Try Pulse Trace on a health bar, Hex Shield on an armor bar or Rain on a window. **Animate tiles** brings the visible page to life.
- **Visualizer Studio → Layers → Load quiet mix**. Compare three faint patterns over a moving, frosted backdrop. The numbered buttons select a layer. **Restore previous** brings back your edits. [Use the same material in your game](docs/visualizers.md#mix-patterns).
- **Visualizer Studio → Fill bar → Manual**. Drag **Preview fill**. Set **Base opacity** to 45% and move **Frosting** from clear to fully diffused. Set the base to 100% for solid color under Starfield and **Edge light**. Enable **+ Glass** to save the whole material.
- **Designer Workbench → Preview layout**. Drag transmission power below 35%. The meter falls, a low-power rim appears and the transmitter disables. **Edit layout** returns to your design. Select a control and choose **Use Studio look** to copy the current glass and patterns. For a mix, use **Pattern → Edit layer** to tune one light. [Build a layout or reuse a component](docs/workbench.md).

![Starfield and live glass over an opaque green fill.](docs/assets/screenshots/material_fill.webp)

## Install and build your first meter

1. Copy the entire [addons/aetherglass](addons/aetherglass/README.md) directory to `res://addons/aetherglass/` in your project. Wait for Godot to import it. There is no plugin to enable. The add-on uses GDScript without an autoload, .NET or service dependency.
2. Open [first_meter.tscn](addons/aetherglass/examples/first_meter.tscn) and press **F6**. Its backdrop captures the background once. **Card** is a glass panel. Its child **Content → Shield** is a native ProgressBar with a material fill.
3. Save the scene under your own project path. On **Shield**, edit **Value**, then open **Fill Material → Solid Base**. Change **Base Color**, **Base Opacity**, **Glass Style → Opacity** or **Visualizer → Pattern**. Clear **Fill Material** for the native theme.

To drive your copy, attach this script to its **FirstMeter** root. Connect a host signal carrying the new value to `set_shield`. The bar uses 0–100. Its pattern receives the normalized fraction.

```gdscript
extends Control

@onready var shield: AetherglassProgressBar = %Shield

func set_shield(points: float) -> void:
    shield.value = points
    shield.fill_material.visualizer.input.set_scalar(shield.ratio)
```

For an existing HUD, keep **world → shared BackBufferCopy → glass panels → content** in draw order. Use [flat mode](docs/getting_started.md#3-choose-a-glass-style) to skip screen reads. [Build a panel](demo/panel_demo.tscn) or [connect a game event](addons/aetherglass/README.md#material-fills).

## Work with an agent

Copy [skills/aetherglass](skills/aetherglass/SKILL.md) with its scripts into `$CODEX_HOME/skills/aetherglass` or `~/.codex/skills/aetherglass`. Start a fresh session and invoke `$aetherglass`. From the source project or unpacked ZIP, query this installation with Python 3.10+.

```powershell
python -B skills/aetherglass/scripts/aetherglass.py catalog --project . --class AetherglassLayout
```

In **Designer Workbench**, enable **Live edits** to let an agent inspect the current selection and apply a named change. Each edit checks the layout and revision. You can undo it on screen. Leaving the workspace closes access. See the [live workflow](docs/workbench.md#query-and-edit-from-an-agent) and [offline scene builder](docs/workbench.md#build-without-an-open-window).

## Developer map

| Goal | Start here |
|---|---|
| Choose a widget, Theme or icon | [Catalog](docs/components.md) · [Scenes](docs/examples.md) · [Customization](docs/customizing.md) |
| Reuse a whole layout | [Beacon relay](addons/aetherglass/examples/relay.tscn) · [Control kit](addons/aetherglass/examples/control_kit.tscn) · [State and actions](docs/api.md#aetherglasslayout) |
| Reuse a material or isolate one widget | [Inspector setup](demo/showcase/inspector_setup.tscn) · [Widgets](docs/widgets.md) · [Sidebar](docs/sidebar.md) |
| Use signals, audio or a custom shader | [Studio and all 45 patterns](docs/visualizers.md) · [Host examples](addons/aetherglass/README.md) · [Raw shaders](docs/shaders.md) |
| Look up exact names, types and defaults | [API reference](docs/api.md) · [Machine-readable inventory](addons/aetherglass/components.json) |
| Upgrade, diagnose or profile | [Migration](INSTALL.md#upgrade) · [Troubleshooting](docs/getting_started.md#if-the-result-differs) · [Effects and cost](docs/effects.md#quality-tiers-and-observed-performance) |
| Work on the library | [Contributor and agent instructions](CONTRIBUTING.md) · [Roadmap](docs/roadmap.md) · [Changelog](CHANGELOG.md) |

## Compatibility

The Workbench build carries `feature_id: workbench-v1` in [components.json](addons/aetherglass/components.json). It retains the 0.1.0-rc.5 runtime version. Current checks target standard Godot 4.8 stable on Windows x64 with Compatibility OpenGL 3.3 on Intel Iris Plus. The [earlier RC5 results](docs/release_readiness.md#godot-48-stable) also cover 4.8.dev7 Mono. Other renderers, platforms and exported game executables remain unverified. Aetherglass uses the [MIT license](LICENSE).

## Credits & Inspiration

Thank you to rdev for [Liquid Glass React](https://github.com/rdev/liquid-glass-react). The way light catches the edges of its translucent controls inspired us to give Godot panels that same sense of depth above a game world.

Special thanks to Matsynth.

Aetherglass uses native Godot Controls and shaders and has no React dependency. See the [code and shader history](addons/aetherglass/PROVENANCE.md), [icon credits](addons/aetherglass/icons/PROVENANCE.md) and [Liquid Horizon Ring artwork](docs/assets/brand/liquid_horizon_ring.png).
