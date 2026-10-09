> Current restyle review: **76 native checks passed**; the owner accepted the canonical showcase on 2026-10-06, separately from these automated checks. [Current verification and screenshot provenance](docs/progress_theme_verification.md). The [earlier 56-check widget pass](docs/widgets_verification.md) is a separate historical record.

# Aetherglass

## Current functional showcase

Run `demo/showcase/showcase.tscn` for one material preview, common tint/effect controls, buttons, a checkbox, real content scrolling and a nested local-material warning. [Inspector/code setup](docs/widgets.md) · [verification](docs/progress_theme_verification.md).

![Current functional widget showcase.](docs/assets/screenshots/restyle_widgets_default.webp)


Reusable liquid-glass UI controls for Godot: a glass panel, configurable visual styles, and a capacity indicator driven by your own data.

![Three rendered capacity panels comparing Frost live glass, Ember live glass, and flat tint with a rim.](docs/assets/screenshots/showcase.webp)

*Real Compatibility-renderer output. The showcase arranges the shipped controls with Frost, Ember, and a duplicated Frost resource in flat mode.*

Private, early development. Licensed under [MIT](LICENSE). The portable add-on includes its own [license copy](addons/aetherglass/LICENSE); retain the copyright and permission notice when redistributing it.

## Start here

1. [Install and build a scene](docs/getting_started.md): copy the add-on, arrange the backdrop, and configure the Inspector.
2. [Run the examples and connect your data](docs/examples.md): inventory weight and energy storage use independent models and thresholds.
3. [Browse every component, widget and shader](docs/components.md), including independent shader reuse.
4. [Replace icons and customize styles](docs/customizing.md): save your own resources and Theme without changing the defaults.

Open this repository's `project.godot` in Godot and run the project to try the interactive demo. For another project, copy **only** `addons/aetherglass/` and follow the installation guide. Runtime GDScript requires no editor plugin, autoload, .NET dependency, game manager, or online service.

## Components

- [AetherglassPanel](docs/api.md): full-bounds glass around ordinary Control children.
- [AetherglassBackdrop](docs/getting_started.md): shared viewport capture before live glass.
- [AetherglassStyle](docs/api.md): opacity, tint, radius, blur and rim settings.
- [AetherglassCapacity](docs/api.md): amount/limit, progress, warnings and status signals.
- [AetherglassCapacityIcons](docs/customizing.md): four replaceable texture slots.
- [Effect panel and style](docs/effects.md): edge light, frost and palette/speed settings.
- [Sidebar](docs/sidebar.md): retained controls with right-edge collapse.
- [Material-aware widgets](docs/widgets.md): shared/local materials, buttons, checkbox, scrollbar and slider.


![Six rendered capacity examples: empty, available, near capacity, at capacity, over capacity, and unavailable limit.](docs/assets/screenshots/capacity_states.webp)

*Empty is the `normal` status. Invalid input becomes `unavailable`; the widget never enforces gameplay limits.*

Your host owns inventory calculations, unit conversion, storage limits, and persistence. Feed changes explicitly with `set_capacity(amount, maximum)`. See the [typed API](docs/api.md), [component manifest](addons/aetherglass/components.json), [contribution guide](CONTRIBUTING.md), and [roadmap](docs/roadmap.md).

## Edge light and drifting frost

![Rendered reference glass above a softly edge-lit panel with drifting frost, alongside the interactive material controls.](docs/assets/screenshots/light_study.webp)

*Optional effects start off. This current-sidebar capture enables edge light and an intentionally stronger 100% frost value for comparison; the starting frost value remains 3.5%.*

Open `demo/light_study/demo.tscn` and run the current scene (F6). Its material controls now live in the [reusable glass sidebar](docs/sidebar.md), with a corner FPS counter. Try a single hex color, smooth palette cycling, or all colors at once; set each color's intensity and pause material motion separately from the moving background. [The illustrated effects guide](docs/effects.md) covers setup, reduced motion, palette editing, and rendering limits.

`AetherglassEffectPanel` extends the existing panel with an `AetherglassEffectStyle` Resource. A null resource or both disabled effects uses the original glass shader. Ordinary `AetherglassPanel` users keep their existing behavior.

For quality presets, keep **Frost Drift off for low/budget** and enable it for **high/ultra where performance permits**. The owner observed approximately 60 to 50 FPS when enabling it in a Microsoft Surface Pro showcase playtest; this is a device-specific observation. See [quality tiers and the performance note](docs/effects.md#quality-tiers-and-observed-performance).

## Reuse shaders on their own

![Live, flat and effect shaders applied to stock ColorRects with sharp child labels.](docs/assets/screenshots/standalone_shaders.webp)

The three shader files can be used independently through ShaderMaterial. Run [shader_gallery.tscn](demo/shader_gallery/shader_gallery.tscn) for the stock-node example. [The standalone guide](docs/shaders.md) covers capture ordering, size uniforms, every parameter, practical uses and CanvasItem/3D limitations. Color modes are settings within the effect shader.

## Rendering and validation

The illustrated guides were captured on **Godot 4.8.dev6 Mono official 8898c2b3d**, with the Compatibility renderer and Intel Iris Plus OpenGL 3.3. This is the tested configuration; other versions, renderers, devices, and frame-time budgets need their own checks. [Screenshot provenance and documentation checks](docs/documentation_verification.md) describe the evidence. [Implementation verification](docs/verification.md) records the earlier regression results. [This local review](docs/review_verification.md) records the sidebar, broader effect controls and standalone shader checks.

Use one shared backdrop copy. Live diffusion uses 25 mip-filtered taps per glass fragment; disabling diffusion uses one sharp sample. `live_backdrop = false` selects a separate tint/rim shader with no screen-texture reads. All-flat scenes can omit the capture. Overlapping panels sample the same pre-UI backdrop. Profile covered pixel area and overdraw on your target device.

Run the regressions after import, replacing `$godot` with your Godot executable path:

```powershell
& $godot --headless --path . --editor --import --quit
& $godot --headless --path . --script res://tests/regression.gd
& $godot --headless --path . --script res://tests/effects_regression.gd
& $godot --headless --path . --script res://tests/sidebar_regression.gd
```

The visual pipeline comes from the user's Dwarf UI reference. Neither Dwarf checkout is modified or integrated. The package includes no game saves, inventory model, or character art. [Default icon provenance](addons/aetherglass/icons/PROVENANCE.md) is included.

The current review entry scene is `demo/showcase/showcase.tscn`: one effect preview, shared material/tint controls, native glass buttons/checkbox and a real vertical scrollbar. [Widget setup and API](docs/widgets.md).
