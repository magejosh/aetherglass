# Component and asset catalog

[Overview](../README.md) · [Install](getting_started.md) · [Shaders on their own](shaders.md) · [API](api.md)

Choose the smallest piece that fits your game. You can use the packaged controls, their configuration Resources, or a shader independently. This catalog covers every public script class, shader file, saved preset/Theme, and default SVG in the add-on. See the [widget table](#material-widgets) for controls that accept a material.

| Public class | Purpose | Practical uses | First example |
|---|---|---|---|
| AetherglassPanel | Glass PanelContainer for ordinary Control children | Inventory window, dialogue card, HUD group | [Panel setup](getting_started.md) |
| AetherglassBackdrop | One viewport capture before live glass | Several HUD panels sharing one background, UI over a 3D game's rendered view | [Capture ordering below](#aetherglassbackdrop) |
| AetherglassStyle | Shared visual Resource | Frost/Ember themes, per-window tint, flat menu style | [Style editing](customizing.md) |
| AetherglassCapacity | Host-fed amount, optional material gauge, status and warning | Carry weight, battery charge, population/budget limit | [Host examples](examples.md) |
| AetherglassCapacityIcons | Four replaceable Texture2D slots | Game-specific capacity symbols, warning-only icon sets | [Icon replacement](customizing.md) |
| AetherglassEffectPanel | Glass panel with optional light and drift | Ambient menu card, magical status panel, configurable visual treatment | [Effect controls](effects.md) |
| AetherglassEffectStyle | Independent light/drift/palette/motion Resource | Hover and focus highlights, state warnings and ambient drift | [Effect API](api.md) |
| AetherglassVisualizer | Optional procedural layer Resource | 45 patterns, up to three ordered layers and editable saved looks | [Gallery](visualizers.md) · [Quiet Glass](../addons/aetherglass/examples/quiet_glass.tres) |
| AetherglassVisualizerInput | Shared runtime input and clock | React to game values, impacts and an audio bus | [Inputs](visualizers.md#share-input-across-looks) |
| AetherglassEffectBinding | One typed signal target | Connect game events to glass settings or shader uniforms | [Host setup](../addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) |
| AetherglassSidebar | Right-collapsing overlay using original glass panel | Material controls, audio/settings panel, inventory filters | [Sidebar guide](sidebar.md) |
| AetherglassLayout | Editable Control root with named state and action signals | Reusable HUD, menu or single exported component | [Beacon relay](../addons/aetherglass/examples/relay.tscn) |
| AetherglassReaction | Resource connecting one channel to a Control | Fill, label, tint, frost, threshold or event-driven styling | [Layout API](api.md#aetherglassreaction) |
| AetherglassWarningStack | Prioritized keyed alerts | Low resources and status warnings | [Control kit](../addons/aetherglass/examples/control_kit.tscn) |

The [Workbench palette](workbench.md) also uses standard Godot controls. The pill is an editable glass panel and label, the readout is a label, the icon button uses a native Button icon, and the [layout theme](../addons/aetherglass/themes/layout.tres) styles native fields and tooltips. Customize the [warning row](../addons/aetherglass/widgets/warning_row.tscn) by assigning a replacement scene.

## AetherglassPanel

![Frost, Ember and flat panel examples rendered with ordinary sharp capacity children.](assets/screenshots/showcase.webp)

Attach `glass/glass_panel.gd` to a PanelContainer, assign the UI root's default Theme, and add a VBoxContainer or other Control children. The [setup walkthrough](getting_started.md) gives exact node paths and Inspector pictures. Assign **Glass Style** or leave it empty for the saved Frost fallback.

Adjust opacity, tint, radius, diffusion, blur spacing/LOD and rim through AetherglassStyle. One panel has its own material, while shared Resources deliberately update all attached panels. Live mode needs a backdrop capture; flat mode does not. It does not calculate your inventory or create a game manager. Containers lay out sharp content; the glass covers the full panel bounds.

## AetherglassBackdrop

The background visible behind the three panels above comes from one shared copy:

```text
UI (Control)
├── Background/world already drawn
├── Backdrop (BackBufferCopy + glass_backdrop.gd)
├── InventoryPanel
├── StatusPanel
└── Sidebar
```

Attach `glass/glass_backdrop.gd` to a BackBufferCopy, or call `AetherglassBackdrop.new()`. The script selects COPY_MODE_VIEWPORT. Put it before all live glass on the same CanvasLayer/z order. A second panel or sidebar reuses that copy; it does not need another capture. For standalone shaders, a stock BackBufferCopy with the same copy mode works too.

Use it for a collection of HUD panels or an overlay above a 3D game's viewport. It captures that rendered viewport; it does not turn the shader into a 3D mesh material. Disable/omit it only when every glass surface is flat or no visible surface needs screen sampling. All panels sample the same pre-UI background, so overlapping panels do not blur each other's sharp labels. Regional copies are not the documented setup.

## AetherglassStyle

![Actual style Inspector with opacity, tint, radius, blur settings and independent diffusion/live switches.](assets/screenshots/style_inspector.webp)

Create a Resource of this type or duplicate Frost/Ember, save it outside the add-on and assign it to **Glass Style**. For a pause-menu card, choose flat mode. For sharp translucent glass, retain Live Backdrop and disable Diffusion. For a warmer inventory window, use Ember or edit a duplicated tint.

The [API table](api.md) records implemented bounds and units. Opacity is 0–1; radius is nonnegative local pixels; blur spacing is 0–16 screen pixels and LOD is 0–5 in the existing visual pipeline; rim strength is 0–1. These inherited blur bounds are current implementation limits, not a claim that other values would always be invalid. To design a different sampling kernel or wider LOD range, reuse/adapt the [shader source](shaders.md) rather than assuming the wrapper exposes it. Per-panel variation requires duplication of shared Resources.

## AetherglassCapacity

![Six capacity examples showing valid normal states, near/full/over warnings and an unavailable limit.](assets/screenshots/capacity_states.webp)

Attach `capacity/capacity_indicator.gd` to an HBoxContainer and call `set_capacity(amount, maximum)`. Set caption, units, near-full ratio, and icon set independently. A backpack can feed weight/limit; a battery can feed stored/max energy; a strategy game can feed population/housing. The shipped inventory/energy example demonstrates two separate data models.

The threshold is clamped to 0–1. Valid ratios may exceed 1; only the visible gauge clamps. Invalid inputs produce Unavailable. Status transitions emit `status_changed`; changes inside one status do not. The widget always includes its readout/gauge/warning layout; it does not expose hide-gauge or current-only options. Arithmetic, unit conversion, gameplay enforcement, persistence and host accessibility preferences remain outside.

## AetherglassCapacityIcons

![Default texture slots for normal, near-full, full and over-capacity states.](assets/screenshots/icons_inspector.webp)

Duplicate `icons/default_icons.tres` or create this Resource and fill its four Texture2D slots. Assign it to **Icon Set**. Use battery symbols for an energy widget or your game's own art for a weight widget. A null slot hides its image while preserving layout space; unavailable has no icon slot. Replace textures by status rather than changing gameplay values to force an icon. Shared-resource changes refresh ready widgets.

## AetherglassEffectPanel and AetherglassEffectStyle

![Edge light and drifting frost compared with ordinary glass, with editable material controls.](assets/screenshots/light_study.webp)

Attach `glass/effect_panel.gd` to a PanelContainer and assign an AetherglassEffectStyle Resource to **Effects**. A null resource or both flags off uses the original shader. Edge light and drift are independent; the material-controls example has no required Apply action.

For a restrained ambient card, start with drift 0.035, brightness 0.28, cycle speed 0.12 and drift speed 0.16. Those are suggestions. New effect strength, brightness, spread and speed APIs allow higher finite values; the Inspector's common ranges are not enforced aesthetic ceilings. A cycle speed of 0.12 crosses one adjacent palette interval in about 8.33 seconds; use 0 to stop cycle progression, 0.5 for a two-second interval, or your own positive speed. The existing **Cycle · transitions / second** demo control edits that same API.

Palette modes are Single, Cycle and Simultaneous, not three shader files. Up to eight colors is a real limit of the current uniform arrays/loop. Negative/non-finite numeric inputs are sanitized, spread stays at least one pixel, and blur scale cannot become negative. The shader's LOD remains 0–5. Host motion preferences explicitly freeze phase through `motion_enabled`. Flat glass keeps its original fallback; drift needs diffusion. [Effects](effects.md) explains resource sharing, live controls and costs.

## AetherglassSidebar

![Expanded reusable sidebar uses original glass, with the material controls and FPS overlay.](assets/screenshots/sidebar_expanded.webp)

![Collapsed sidebar retains a narrow strip and reopen button at the same right edge.](assets/screenshots/sidebar_collapsed.webp)

Add a Control with `sidebar/sidebar.gd`, set its position and full expanded size, then add your controls through `get_content_container()`. Collapse hides the contents and narrows its internal original AetherglassPanel to a 52 px rail; it does not destroy controls or their values. The arrow is a normal keyboard-focusable Button.

Use it for settings, filters or diagnostic tools. Change heading, collapsed state, rail width and inherited glass style. The root remains an overlay with its full footprint; neighboring layouts are not automatically reflowed. Current content setup is code-driven rather than automatic reparenting of arbitrary editor children. See the [minimal sidebar example](sidebar.md).

## Saved presets, Theme and icon assets

| File | Use and customization |
|---|---|
| `themes/frost.tres` | Saved AetherglassStyle, neutral tint, 12 px radius and default diffusion; duplicate for a cool HUD/window |
| `themes/ember.tres` | Saved AetherglassStyle, warm tint, 20 px radius, opacity 0.88 and spacing 4; useful for a different project's visual identity |
| `themes/default_theme.tres` | Godot Theme with panel padding and semantic capacity colors; assign to a Control ancestor and duplicate for fonts/colors/margins |
| `icons/default_icons.tres` | Saved four-slot AetherglassCapacityIcons set; fallback when Icon Set is empty |
| `icons/capacity.svg` | Original normal-capacity geometric icon |
| `icons/warning.svg` | Original triangle warning icon |
| `icons/full.svg` | Original full-capacity octagon icon |
| `icons/over_capacity.svg` | Original over-capacity chevrons |
| [icons/aetherglass.png](../addons/aetherglass/icons/aetherglass.png) | Liquid Horizon Ring class icon for the editor. [Large transparent artwork](assets/brand/liquid_horizon_ring.png) and [banner](assets/brand/aetherglass.webp) live in the source project |

The actual icon previews are shown above. [Customization](customizing.md) includes resource replacement and Theme-editor pictures. These textures can also be used in an ordinary TextureRect or other host UI; status behavior comes from the widget, not the SVG file. Replace host art only with assets whose rights you can document. Included assets carry [provenance and MIT notices](../addons/aetherglass/PROVENANCE.md).

## Shader files

| File | Purpose | Standalone dependencies |
|---|---|---|
| `glass/glass.gdshader` | Live diffusion, tint, rounded boundary and rim | CanvasItem quad, ShaderMaterial, correct quad_size, pre-UI viewport capture |
| `glass/flat_glass.gdshader` | Darkened tint, rounded boundary and rim without sampling the scene | CanvasItem quad, ShaderMaterial, correct quad_size; no capture |
| `glass/effect_glass.gdshader` | Live glass plus optional edge illumination and organic blur variation | Live dependencies plus explicit palette uniforms and host-fed effect_time for motion |
| `visualizers/visualizer.gdshader` | Optional procedural layer with 45 algorithms | CanvasItem quad, size, phase and input uniforms, no capture |

[Standalone shader guide](shaders.md) includes the real stock-node gallery, parameter tables, ColorRect code and TextureRect/Sprite2D limitations. A shader replaces that CanvasItem's drawn face; it is not a drop-in 3D Spatial shader or a sprite-alpha-preserving filter.

## Material widgets

| Component | Practical uses | Setup |
|---|---|---|
| [AetherglassMaterial](api.md#aetherglassmaterial) | A solid resource color under glass with optional visualizer and host shader | Assign the Resource to Shared Material, Local Material or Fill Material |
| AetherglassMaterialPanel | Single material preview, grouped settings, nested widget container | Shared Material + optional Local Material; ordinary children |
| AetherglassMaterialSidebar | Common material controls, filters, debug settings | Same sidebar content API with shared/local material binding |
| AetherglassButton | Actions, loadout selection, local game-condition warning | Native Button signals plus shared/local material |
| AetherglassCheckBox | Enable actions, settings flags, feature toggles | Native CheckBox state/signals plus shared/local material |
| AetherglassScrollBar | Scrollable loadouts, menus, text lists | Bind a real ScrollContainer for vertical scrolling |
| AetherglassSlider | Settings, draggable values and material controls | [HSlider](widgets.md#glass-material-sliders-and-checkboxes) with shared/local styling and an optional separate Fill Material |
| AetherglassProgressBar | Health, charge, loading progress | [First meter](../addons/aetherglass/examples/first_meter.tscn) with a themed track and [layered fill](widgets.md#material-fills) |

The [widget guide](widgets.md) contains Inspector and code examples, a saved declarative scene and dynamic game-condition use. The widget showcase is `demo/showcase/showcase.tscn`. The existing dropdown and text-field styles are preserved. Helper scripts for binding, native skins and the procedural checkmark are internal implementation details, not additional public widgets.
