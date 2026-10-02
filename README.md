# Aetherglass

Reusable liquid-glass UI controls for Godot. Private, early development; no distribution license has been selected.

The first milestone contains a glass panel, shared backdrop capture, visual-style Resource, and capacity indicator with a replaceable icon-set Resource. Runtime GDScript only: no editor plugin, autoload, .NET dependency, cloud call, save access or game manager is required.

## Install and run

1. Copy `addons/aetherglass/` into your Godot project and allow the editor to import assets/register classes.
2. Set `themes/default_theme.tres` on your UI root for padding and semantic capacity colors.
3. In a CanvasLayer, add one BackBufferCopy with `glass/glass_backdrop.gd` attached **before** the glass panels in draw order. Background/world draws before capture; sharp UI draws after it. Keep the capture and panels on the same layer/z order.
4. Add a PanelContainer with `glass/glass_panel.gd` attached. Put ordinary Control/container children inside it. Assign `themes/frost.tres`, `themes/ember.tres` or a custom AetherglassStyle to `glass_style`.
5. Add an HBoxContainer with `capacity/capacity_indicator.gd` attached. Call `set_capacity(amount, maximum)` from the host data source. Replace `icon_set` with a custom AetherglassCapacityIcons Resource in the Inspector.

Open this repository's `project.godot` and run `demo/demo.tscn` to compare inventory weight and energy storage, with different styles/palettes, thresholds and independent sliders. Individual runnable examples are `demo/panel_demo.tscn` and `demo/capacity_demo.tscn`. After import, scripts can also be instantiated through `AetherglassPanel.new()` and `AetherglassCapacity.new()`.

```gdscript
@onready var capacity: AetherglassCapacity = %Capacity

func inventory_changed(weight: float, limit: float) -> void:
    capacity.set_capacity(weight, limit)
```

For humans and agents: [typed API](docs/api.md), [component manifest](addons/aetherglass/components.json), [contribution guide](CONTRIBUTING.md), and [executable regressions](tests/regression.gd). AI-native means readable source, deterministic APIs and documented runnable checks; no runtime AI service is added.

## Validate

```powershell
& $godot --headless --path . --editor --import --quit
& $godot --headless --path . --script res://tests/regression.gd
& $godot --headless --path . --quit-after 3
```

Initial engine: Godot **4.8.dev6 Mono official 8898c2b3d**, using GDScript and the Compatibility project setting. See [verification](docs/verification.md) for actual results. Headless checks establish loading, widget behavior, resource isolation and demo initialization. They do not establish GPU appearance, blur quality, frame-time budget or support for other versions/renderers. Rendered checks and device profiling remain required before release.

## Rendering cost and limits

Use one shared viewport backdrop copy, never one per panel. The live glass shader preserves the Dwarf 25 mip-filtered taps per glass fragment. `diffusion_enabled = false` selects a single sharp screen sample. `live_backdrop = false` selects a separate tint/rim shader with **no screen-texture uniform or reads**; disable/omit the shared capture if all panels use flat mode.

Materials are independent per panel because sizes/styles differ. Updates happen on value/resource changes and resize, with no per-frame polling or warning animation. Disable the capture when no visible glass needs it. Profile covered pixel area and overdraw on each platform. Overlapping panels sample the same pre-UI backdrop, not one another. One shared viewport copy also avoids undefined samples beyond a regional copy.

The shader derives from the user's Dwarf UI reference. Neither Dwarf checkout is modified or integrated. No game character art, saves, inventory model or capacity calculation is included. Default icons have [documented provenance](addons/aetherglass/icons/PROVENANCE.md). Additional widgets are tracked in [the roadmap](docs/roadmap.md).
