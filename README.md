# Aetherglass

Reusable liquid-glass UI controls for Godot: a glass panel, configurable visual styles, and a capacity indicator driven by your own data.

![Three rendered capacity panels comparing Frost live glass, Ember live glass, and flat tint with a rim.](docs/assets/screenshots/showcase.webp)

*Real Compatibility-renderer output. The showcase arranges the shipped controls with Frost, Ember, and a duplicated Frost resource in flat mode.*

Private, early development. No distribution license has been selected.

## Start here

1. [Install and build a scene](docs/getting_started.md): copy the add-on, arrange the backdrop, and configure the Inspector.
2. [Run the examples and connect your data](docs/examples.md): inventory weight and energy storage use independent models and thresholds.
3. [Replace icons and customize styles](docs/customizing.md): save your own resources and Theme without changing the defaults.

Open this repository's `project.godot` in Godot and run the project to try the interactive demo. For another project, copy **only** `addons/aetherglass/` and follow the installation guide. Runtime GDScript requires no editor plugin, autoload, .NET dependency, game manager, or online service.

## Components

| Component | Purpose |
|---|---|
| `AetherglassPanel` | PanelContainer with full-bounds glass and ordinary Control children |
| `AetherglassBackdrop` | One shared viewport copy before live glass panels |
| `AetherglassStyle` | Opacity, tint, radius, diffusion, blur spacing/LOD, live backdrop, and rim |
| `AetherglassCapacity` | Amount/limit, gauge, warning text, and status transitions |
| `AetherglassCapacityIcons` | Four replaceable Texture2D slots |

![Six rendered capacity examples: empty, available, near capacity, at capacity, over capacity, and unavailable limit.](docs/assets/screenshots/capacity_states.webp)

*Empty is the `normal` status. Invalid input becomes `unavailable`; the widget never enforces gameplay limits.*

Your host owns inventory calculations, unit conversion, storage limits, and persistence. Feed changes explicitly with `set_capacity(amount, maximum)`. See the [typed API](docs/api.md), [component manifest](addons/aetherglass/components.json), [contribution guide](CONTRIBUTING.md), and [roadmap](docs/roadmap.md).

## Rendering and validation

The illustrated guides were captured on **Godot 4.8.dev6 Mono official 8898c2b3d**, with the Compatibility renderer and Intel Iris Plus OpenGL 3.3. This is the tested configuration; other versions, renderers, devices, and frame-time budgets need their own checks. [Screenshot provenance and documentation checks](docs/documentation_verification.md) describe the evidence. [Implementation verification](docs/verification.md) records the earlier regression results.

Use one shared backdrop copy. Live diffusion uses 25 mip-filtered taps per glass fragment; disabling diffusion uses one sharp sample. `live_backdrop = false` selects a separate tint/rim shader with no screen-texture reads. All-flat scenes can omit the capture. Overlapping panels sample the same pre-UI backdrop. Profile covered pixel area and overdraw on your target device.

Run the regressions after import, replacing `$godot` with your Godot executable path:

```powershell
& $godot --headless --path . --editor --import --quit
& $godot --headless --path . --script res://tests/regression.gd
```

The visual pipeline comes from the user's Dwarf UI reference. Neither Dwarf checkout is modified or integrated. The package includes no game saves, inventory model, or character art. [Default icon provenance](addons/aetherglass/icons/PROVENANCE.md) is included.
