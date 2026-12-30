# API contract

[Quick start](../README.md) · [Install and upgrade](../INSTALL.md) · [Source catalog](../addons/aetherglass/components.json) · [Examples](examples.md) · [Shaders](shaders.md)

Names in code blocks and tables use GDScript spelling. Inspector labels use title case. For example, `base_opacity` appears as **Base Opacity**. Defaults describe new objects before presets or host themes. These are the public entry points.

| Task | Resource or node |
|---|---|
| Edit the material stack | [AetherglassMaterial](#aetherglassmaterial) · [Widget properties](#material-aware-common-widgets) |
| Display an amount | [Progress and fill slots](#aetherglassprogressbar) · [Capacity states](#aetherglasscapacity) |
| React to a host or bus | [Visualizer](#aetherglassvisualizer) · [Input](#aetherglassvisualizerinput) · [Binding](#aetherglasseffectbinding) |
| Configure stock glass | [Style](#aetherglassstyle) · [Effects](#aetherglasseffectstyle) · [Sidebar](#aetherglasssidebar) |
| Use a saved layout | [Layout](#aetherglasslayout) · [Reaction](#aetherglassreaction) · [Warnings](#aetherglasswarningstack) · [Workbench](workbench.md) |

## AetherglassLayout

[layout/layout.gd](../addons/aetherglass/layout/layout.gd) extends `Control`. Instance [relay.tscn](../addons/aetherglass/examples/relay.tscn), or export a design from [Workbench](workbench.md). The root owns its registered controls. Each instance isolates materials used for state changes. Scenes contain ordinary nodes and Resources without the designer.

| Member | Behavior |
|---|---|
| `initial_state: Dictionary[String, float] = {}` | Starting levels for linked channels. Assign before the layout enters the tree. |
| `reactions: Array[AetherglassReaction] = []` | Connections resolved once on ready. Configure targets relative to this root. |
| `set_state(channel: StringName, level: float) -> bool` | After ready, clamps finite input to 0–1. Unknown channels and nonfinite levels return false. An unchanged normalized level returns true without another update. |
| `get_state(channel: StringName, fallback := 0.0) -> float` | Last accepted level, or the fallback if unset. |
| `state_changed(channel: StringName, level: float)` | Signal after a level changes. The initial assignment happens in ready. Read `get_state` when connecting later. |
| `action(control: StringName, value: Variant)` | User action from a control tagged with `design_kind`. Buttons send true, toggles send a boolean, dropdowns send their index, pickers send a Color and interactive ranges send the native amount. Text fields send submitted text, multiline inputs send changes. |
| `designing: bool = false` | Workbench sets this before entering the tree to display authored values without runtime connections. Keep false in games. |

## AetherglassReaction

[layout/reaction.gd](../addons/aetherglass/layout/reaction.gd) is a Resource. Set `target: NodePath` to a child Control, `channel: StringName` (default `&"level"`), `response: Response` (default `VALUE`) and `threshold: float` (0–1, default 0.35). Choose the outer control for framed fields. For example, the relay's slider at `Console/Content/Power` publishes `power`. Its meter, button, status and rim consume the channel.

| Response | Target and effect |
|---|---|
| `VALUE` | Range amount from minimum to maximum minus page, capacity fraction or check box at the threshold. Sends the level to any patterns on the surface. |
| `PUBLISH` | Slider, number input or toggle drives the channel. Also follows incoming values without echoing an action. A publishing toggle stays off at zero even when the threshold is zero. |
| `READOUT` | Label or status pill displays the rounded percentage. |
| `ENABLE` | Enables a button or editable field at or above the threshold. |
| `SHOW`, `WARN` | Visible at or above the threshold, or visible below it, respectively. |
| `TINT`, `FROST` | Changes tint strength or live frosting from 0 to 1. Set the tint color or expose the backdrop first. Positive frost reactivates diffusion on the local copy. |
| `EDGE_BELOW` | Lights a live edge below the threshold independently of hover. |
| `PATTERN` | Sends a normalized scalar to all visualizer layers and pulses those mapped to Event. |

For additional signal targets including named shader parameters, use [AetherglassEffectBinding](#aetherglasseffectbinding). Use a different property for each response on a control. A layout accepts one publishing channel per input.

## AetherglassWarningStack

[widgets/warning_stack.gd](../addons/aetherglass/widgets/warning_stack.gd) extends `VBoxContainer`. Set `limit: int` (1–12, default 3) to control visible rows. Higher priority appears first. Equal priority preserves insertion order. Overflow reappears when higher items are dismissed. The [row_scene](../addons/aetherglass/widgets/warning_row.tscn) property accepts a PackedScene with a Control root and a Label child named **Text**. The default `initial_messages: String` is empty. One message per line seeds keys `initial_0`, `initial_1` and so on.

Call `set_warning(id: StringName, message: String, priority := 0) -> bool` to add or update by key. An empty message calls `dismiss(id: StringName) -> bool`. A missing key returns false on dismissal. No timer or polling runs.

## AetherglassBackdrop

[glass/glass_backdrop.gd](../addons/aetherglass/glass/glass_backdrop.gd) extends `BackBufferCopy`.

One `COPY_MODE_VIEWPORT` capture before panels in the same CanvasLayer/draw order. Host controls lifetime and can select `COPY_MODE_DISABLED` when glass is unused. Panels never create capture nodes. All-flat configurations need no capture. Changing z order can invalidate compositing order.

## AetherglassPanel

[glass/glass_panel.gd](../addons/aetherglass/glass/glass_panel.gd) extends `PanelContainer`.

| Export | Type | Default | Meaning |
|---|---|---|---|
| glass_style | AetherglassStyle | null, saved frost fallback | Background shader settings |

Add ordinary Control children as content. The glass ColorRect lives under a non-Control wrapper so PanelContainer lays out only content, leaving the glass at the full panel bounds. It ignores input; each panel owns its material. Type variation `AetherglassPanel` supplies a transparent StyleBox with 18px content margins in the saved default Theme. Apply it at the UI root; ordinary Theme inheritance styles child controls.

## AetherglassStyle

[glass/glass_style.gd](../addons/aetherglass/glass/glass_style.gd) extends `Resource`.

| Export | Type | Default | Meaning |
|---|---|---|---|
| opacity | float | 0.94 | 0–1 overlay fade, multiplied by tint alpha. Does not change backing opacity |
| frosting | float | 1 | 0–1, Inspector step 0.01. Clear at 0, full authored diffusion at 1. Affects live glass only |
| tint | Color | (0.91, 0.93, 0.95, 1) | Multiplicative scene tint in live mode |
| corner_radius | float | 12 | 0–64 local px in Inspector. Direct assignment accepts larger nonnegative values. The shader caps the visible radius at half the shorter side. |
| blur_spacing | float | 7 | Screen pixel tap spacing, 0-16 |
| blur_lod | float | 3 | Mipmap LOD, 0-5 |
| diffusion_enabled | bool | true | Enables blur. With `frosting` above zero use 25 taps at positive spacing or one mip tap at zero spacing. Otherwise sample the sharp scene once. An opaque backing skips the samples. |
| live_backdrop | bool | true | Live screen shader vs flat tint/rim shader |
| rim_strength | float | 1 | 0-1 rim lighting |

Nonfinite scalar inputs use the defaults above. Zero overlay opacity or tint alpha hides the glass, corner shadow, pattern and host overlay. The solid base stays visible at its own opacity.

`frosting` scales the supplied spacing by its square and LOD by its value, keeping taps close together at low blur. Existing styles keep their original settings. Bind a normalized signal with `AetherglassEffectBinding.new(material.glass_style, &"frosting")`. The setting does not change the tint, surface light, pattern intensity or sharp controls.

Changes emit `Resource.changed` and refresh attached panels, including panels using the null-property fallback. Switching to a custom style detaches the fallback subscription; switching back to null restores it. Shared Resources intentionally update all users; call `duplicate(true)` for independent edits. Save custom styles as `.tres`. Flat mode does not read the screen. Frost and ember presets remain shared defaults; do not mutate them for per-panel variation.

## AetherglassCapacity

[capacity/capacity_indicator.gd](../addons/aetherglass/capacity/capacity_indicator.gd) extends `HBoxContainer`.

| Export | Type | Default | Meaning |
|---|---|---|---|
| current_amount | float | 0 | Presentation value |
| maximum_amount | float | 100 | Presentation limit |
| near_full_ratio | float | 0.9 | Warning threshold, clamped 0–1. Nonfinite values use 0.9 |
| caption | String | Capacity | Translatable label |
| units | String | empty | Host-provided units |
| icon_set | AetherglassCapacityIcons | null, saved default fallback | Four replaceable Texture2D slots |
| fill_material | AetherglassMaterial | null | Gauge only. Uses themed fill when empty |
| gauge_height | float | 10 | Local minimum height. Inspector 1–128 px or greater. Nonfinite values reset to 10 |

`set_capacity(amount: float, maximum: float) -> void` updates atomically. Read the state with `get_ratio() -> float`, `get_status() -> StringName` and `get_status_icon() -> Texture2D`. The host enforces gameplay limits.

| Ratio/input | Status |
|---|---|
| Below near threshold | normal |
| At threshold, below 1 | near_full |
| Exactly 1 | full |
| Above 1 | over_capacity |
| Negative amount, non-positive limit, non-finite input/result | unavailable |

Valid ratio stays unclamped; visible gauge clamps to 0-100%. Invalid ratio is -1. `status_changed(status: StringName, ratio: float)` emits once on a status transition after ready, including initial state. Values changing within one status do not emit. Pre-tree values render on ready. Updates do not poll the host or read saves. Amounts use one decimal place; conversion/localized numeric formatting remains a host concern. Captions, units and warning messages use `tr()`.

Theme type `AetherglassCapacity` has colors `normal`, `near_full`, `full`, `over_capacity`, `unavailable`. A local color override takes priority, then the nearest Theme with that entry, even without a registered type variation. Saved Theme colors are the fallback. Warning text conveys status independently of color. The readout is passive. Assign a fill material explicitly for optional animation.

## AetherglassCapacityIcons

[capacity/capacity_icons.gd](../addons/aetherglass/capacity/capacity_icons.gd) extends `Resource`.

Typed exports `normal`, `near_full`, `full`, `over_capacity`, all Texture2D and null by default. [default_icons.tres](../addons/aetherglass/icons/default_icons.tres) assigns the library SVGs. Assign a custom saved Resource or `duplicate(true)` before editing a shared set. Null hides the associated icon without removing its layout slot; unavailable has no icon. `Resource.changed` refreshes ready widgets, including those using the null-property fallback. Switching icon sets detaches the previous effective Resource subscription.

## Host ownership

Inventory, energy, counts, unit conversion and maximum calculation stay outside the add-on. Feed changed values explicitly. No game-manager, autoload, filesystem, persistence, network or AI dependency exists in the runtime classes. No editor plugin is needed.

## AetherglassEffectPanel

[glass/effect_panel.gd](../addons/aetherglass/glass/effect_panel.gd) extends `AetherglassPanel`.

Adds exported `effects: AetherglassEffectStyle`, default null. Null or both effect flags off uses the original live glass shader. The inherited `glass_style` and Theme behavior remain unchanged. Flat mode uses the original flat shader. Each panel tracks its own `elapsed: float` phase in seconds, initially 0; switching resources preserves phase. `motion_enabled` freezes/resumes it, and visibility pauses updates. Hosts may call `apply_effects() -> void` for an immediate refresh, although ordinary Resource changes already refresh the panel.

The exported `interaction_target: Control` defaults to null. Assign the node that receives hover and focus, or use the built-in targets on material widgets. Targets are per panel, independent of other users of the same effect resource. A held BaseButton or dragged Slider uses 1.4× the configured brightness. A hidden or disabled control loses its interaction highlight.

## AetherglassEffectStyle

[glass/effect_style.gd](../addons/aetherglass/glass/effect_style.gd) extends `Resource`.

| Export | Type | Default | Meaning |
|---|---|---|---|
| edge_light_enabled | bool | false | Independent opt-in to inward edge lighting |
| edge_on_interaction | bool | false | Require a hovered, focused or held target. An untargeted passive panel stays dark. Requires edge_light_enabled and live glass |
| frost_drift_enabled | bool | false | Independent opt-in to blur variation |
| motion_enabled | bool | true | Freeze/resume material phase |
| palette_mode | PaletteMode | SINGLE | SINGLE (0), CYCLE (1), SIMULTANEOUS (2) |
| palette | PackedColorArray | `#75D9ED`, `#B9A0F7`, `#F3BC83` | Up to eight RGB colors; empty uses white |
| intensities | PackedFloat32Array | 1, 0.8, 0.65 | Nonnegative per-color strength; missing uses 1 |
| brightness | float | 0.28 | Nonnegative strength; 0–1 common Inspector range |
| spread_px | float | 42 | At least 1 px; 1–180 common Inspector range |
| cycle_speed | float | 0.12 | Nonnegative transitions/sec; 0–1 common Inspector range |
| drift_amount | float | 0.035 | Nonnegative modulation; 0–1 demo track, 0.035 gentle default |
| drift_speed | float | 0.16 | Nonnegative rate; 0–2 common Inspector range |

Property setters emit `Resource.changed`. Reassign packed arrays after editing elements so notification occurs. New effect scalar/color inputs are finite and nonnegative; invalid scalar values use zero (spread remains at least 1). Visual upper ranges are recommendations and allow greater values. RGB values above 1 are allowed; output behavior depends on the viewport/renderer. Palette count remains capped at eight declared slots. Palette alpha is ignored. Cycle interpolation includes per-color intensity. Animation runs only for visible live panels with effective animated drift or a nonzero cycle using multiple colors. A host reduced-motion preference must explicitly set `motion_enabled`; no gameplay or global preference lookup occurs.

## AetherglassSidebar

[sidebar/sidebar.gd](../addons/aetherglass/sidebar/sidebar.gd) extends `Control`.

Exported `heading: String = "Controls"`, `collapsed: bool = false`, `collapsed_width: float = 52`, and `glass_style: AetherglassStyle = null`. Inspector rail width is 44–160 px or greater, clamped to at least 44. A nonfinite width resets to 52. The visible rail stays within the host-defined expanded width. `get_content_container() -> VBoxContainer` builds/returns retained content, including before tree entry. `toggle() -> void` reverses state. `collapsed_changed(collapsed: bool)` emits on a state transition after ready, not repeated assignments or initial construction.

The internal box is the original AetherglassPanel. The header reserves toggle space; collapse hides the body/header and fixes the same right edge. No capture, host model, persistence, reflow policy or collapse animation is added. Use ordinary Control position/size/anchors for the expanded overlay. See [sidebar reuse](sidebar.md) and [component catalog](components.md).

Sidebar `toggle_effects: AetherglassEffectStyle` defaults to null. Assign it to the separate mouse-ignoring glass layer behind the toggle Button; this uses the same existing effect-panel API and shared backdrop. It does not change the content panel effects.

## AetherglassMaterial

[glass_material.gd](../addons/aetherglass/glass/glass_material.gd) extends `Resource`. Assign it to an Aetherglass control's **Shared Material**, **Local Material** or **Fill Material** property. Use a ShaderMaterial for the custom layer only. See [first_meter.tscn](../addons/aetherglass/examples/first_meter.tscn) and the [offline walkthrough](../addons/aetherglass/README.md#material-fills).

| Export | Type | Default | Limits and behavior |
|---|---|---|---|
| `base_color` | Color | white | RGB clamped to 0–1. Alpha ignored. Nonfinite RGB leaves the old color |
| `base_opacity` | float | 0 | 0–1, nonfinite → 0. Zero leaves the original glass. One blocks the entire background at normal panel scale. |
| `glass_style` | AetherglassStyle | new | Source for the glass overlay. Null resolves to a fresh default style |
| `effects` | AetherglassEffectStyle | new | Both effects off. Null disables both |
| `tint_color` | Color | white | Film RGB, ignores alpha. Each negative channel becomes 0, nonfinite becomes 1. HDR allowed |
| `tint_strength` | float | 0 | 0–1, nonfinite → 0. Interpolates from white to the film |
| `visualizer` | AetherglassVisualizer | null | First built-in pattern |
| `overlays` | Array[AetherglassVisualizer] | [] | Up to two additional presets, back to front. Reassign the array after structural edits. Empty slots are skipped |
| `stack_limit` | float | 0.65 | 0–1, nonfinite → 0. With at least two assigned patterns, bounds total intensity and RGB peak. Zero suspends the stack |
| `custom_effect` | ShaderMaterial | null | Optional host canvas shader over the pattern |
| `custom_effect_enabled` | bool | true | Switches the host shader independently |

The base and glass share a shader pass and a rounded boundary, including on inverted and vertical bars. Base opacity controls the blend between the backing and the transmitted scene. Surface reflections and edge light remain above it. The [built-in layers](visualizers.md#mix-patterns), custom shader and sharp controls draw next. The resolved glass opacity and tint alpha fade the combined pattern light once. A host shader should respect incoming `COLOR.a`.

- `resolve_style() -> AetherglassStyle` returns a cached glass style with the tint film applied. Edit the source properties and let the resource invalidate its cache. Base-only edits skip that rebuild.
- `get_visualizers() -> Array[AetherglassVisualizer]` returns a new array of the current non-null resources in draw order.
- `set_visualizers(layers: Array[AetherglassVisualizer]) -> bool` assigns zero to three resources together, preserving phase when reordering. An empty array clears the stack. More than three entries or any null entry returns false without an edit.
- `make_local() -> AetherglassMaterial` copies appearance settings, nested style, effects, all presets and ShaderMaterial. Shader code and runtime visualizer input remain shared. Assign `copy.visualizer.input = AetherglassVisualizerInput.new()` on a visualizer for an independent driver.
- Material setters and nested style/effect changes propagate through `Resource.changed`. Active visualizer layers observe the preset directly. Host shader uniform changes use Godot's ShaderMaterial API.

## Material-aware common widgets

All six controls below export `shared_material: AetherglassMaterial` and `local_material: AetherglassMaterial`, both null by default. Local replaces the entire shared resource. With both empty, each control resolves its own default. Assign the material explicitly to each child that should follow it. Native control input and signals remain available.

| Control and source | Base | Additional properties and public methods |
|---|---|---|
| [AetherglassMaterialPanel](../addons/aetherglass/glass/material_panel.gd) | AetherglassEffectPanel | `content_padding: float = 18` px (Inspector 0–64), `radius_override: float = -1` px (−1–64, negative inherits), `opacity_scale: float = 1` (0–1), `tint_scale: Color = Color.WHITE` |
| [AetherglassMaterialSidebar](../addons/aetherglass/sidebar/material_sidebar.gd) | AetherglassSidebar | Same sidebar API. The body uses the material, while `toggle_effects` controls the arrow |
| [AetherglassButton](../addons/aetherglass/widgets/glass_button.gd) | Button | Native `pressed()` and `disabled` |
| [AetherglassCheckBox](../addons/aetherglass/widgets/glass_check_box.gd) | CheckBox | `content_padding: float = 2` px (Inspector 0–24), native `toggled(toggled_on: bool)` |
| [AetherglassScrollBar](../addons/aetherglass/widgets/glass_scroll_bar.gd) | VScrollBar | `scroll_target: ScrollContainer = null`, `bind_scroll_container(target: ScrollContainer) -> void`, `get_thumb_rect() -> Rect2` |
| [AetherglassSlider](../addons/aetherglass/widgets/glass_slider.gd) | HSlider | `fill_material: AetherglassMaterial = null`, `get_thumb_rect() -> Rect2`, `get_focus_style() -> StyleBox` and native `value_changed(value: float)` |

On a material panel, change `glass_style` and `effects` on the material itself. Panel overrides leave the shared style intact. `opacity_scale` affects both the solid base and the glass. `tint_scale` multiplies glass tint only. Direct padding and radius setters honor the lower bounds but allow larger values than the Inspector sliders.

See [slider colors, opacity and checkmark keys](widgets.md#glass-material-sliders-and-checkboxes), [capacity styles](widgets.md#capacity-and-energy-gauge-theme) and [scroll target lifetime](widgets.md#bind-a-real-scrollbar).

## AetherglassProgressBar

[AetherglassProgressBar](../addons/aetherglass/widgets/glass_progress_bar.gd) extends [ProgressBar](https://docs.godotengine.org/en/stable/classes/class_progressbar.html). Set `value`, `min_value`, `max_value`, `ratio`, `fill_mode`, `show_percentage` and `indeterminate` using Godot’s normal properties. The `fill_material: AetherglassMaterial` export defaults to null. Connect `value_changed(value: float)` for native Range updates. Read `ratio` for a normalized signal. `get_fill_rect() -> Rect2` gives the determinate material bounds in local coordinates, including the RTL direction and clamped fraction. A zero fraction hides the fill.

| Control | `fill_material: AetherglassMaterial` | When empty |
|---|---|---|
| AetherglassProgressBar | Replaces the determinate fill, retaining the host track, theme minimum and percentage | Native ProgressBar theme |
| AetherglassCapacity | Styles its internal gauge, with `gauge_height` in local px (default 10, minimum 1) | Host or library gauge styles |
| AetherglassSlider | Takes precedence on the fill only. Per-part theme factors still apply | Local, then shared material |

An indeterminate bar uses Godot’s own moving indicator. [Example with a game signal](../addons/aetherglass/README.md#material-fills).

## Reactive materials

[Layer order](#aetherglassmaterial) · [Inspector setup and signals](../addons/aetherglass/README.md#add-an-effect-without-replacing-the-glass) · [Custom shader](../addons/aetherglass/README.md#plug-in-your-own-shader)

### AetherglassVisualizer

[visualizer.gd](../addons/aetherglass/visualizers/visualizer.gd) extends `Resource`. Use `AetherglassVisualizer.preset(algorithm: Pattern) -> AetherglassVisualizer` for a fresh named starting look. The [algorithm table](visualizers.md#choose-a-pattern) lists IDs and presets. These defaults apply to `AetherglassVisualizer.new()` before a preset.

| Property | Type | Default | Values |
|---|---|---|---|
| `enabled` | bool | true | false hides and detaches |
| `pattern` | Pattern | AURORA | [0–44](visualizers.md#choose-a-pattern) |
| `quality` | Quality | FULL | FULL, ECONOMY or STILL |
| `shadow`, `midtone`, `highlight` | Color | #3731AC, #16C5AB, #BFFFEA | Three RGB colors |
| `intensity` | float | 0.55 | 0–1, multiplied by surface opacity and tint alpha |
| `speed` | float | 0.72 | 0–3, zero holds time and accepts new levels |
| `pattern_scale` | float | 1 | 0.4–2.5 |
| `aspect_correction` | float | 1 | 0–1, from fitting the fill to preserving proportions on aspect-aware patterns |
| `mapping` | Mapping | ALL | ALL, LOW, MID, HIGH, EVENT or INVERT_LOW |
| `gain` | float | 1 | 0–2, applied before clamping |
| `blend` | Blend | ADD | ADD (0), NORMAL (1), SCREEN (2), MULTIPLY (3). Applies to earlier pattern light |
| `gradient` | GradientMode | UNIFORM | UNIFORM (0), LINEAR (1), RADIAL (2), DRIFT (3) |
| `gradient_strength` | float | 0.8 | 0–1 attenuation. Zero is uniform |
| `gradient_angle` | float | 0 | 0–360 clockwise degrees for Linear and Drift. Zero increases toward the right |
| `input` | AetherglassVisualizerInput | new | Runtime only. Assign the same driver to share game and audio signals |

Direct assignment clamps the enum IDs and scalar ranges. Nonfinite intensity, speed, gradient strength and angle reset to 0. Nonfinite scale, aspect and gain reset to 1. Assigning null to `input` creates a new driver.

### AetherglassVisualizerInput

[visualizer_input.gd](../addons/aetherglass/visualizers/visualizer_input.gd) extends `RefCounted`. This runtime driver belongs to the host. A preset can animate without any input calls.

| Property | Type | Default | Behavior |
|---|---|---|---|
| `attack`, `release` | float | 0.05, 0.22 | Rise and fall time constants in seconds. Zero responds immediately |
| `pulse_decay` | float | 0.38 | Event decay in seconds. Zero clears on the next tick |
| `paused` | bool | false | Stops this driver's frame clock |
| `levels` | Vector3 | Vector3.ZERO | Smoothed low, mid and high levels, each 0–1 |
| `spectrum` | PackedFloat32Array | 12 zeros | Analyzer output, 35 Hz to 13.5 kHz |
| `impulse` | float | 0 | Current event strength, 0–1 |
| `elapsed` | float | 0 | Seconds of active animation |

- `set_scalar(value: float) -> void` sets all three channels. `set_vector(value: Vector3) -> void` sets them independently. `pulse(strength: float = 1.0) -> void` queues a peak. These inputs clamp to 0–1 and replace nonfinite values with 0.
- `listen_to_bus(bus: StringName) -> bool` replaces any previous connection. It needs an enabled SpectrumAnalyzer on a non-bypassed bus. One driver samples at up to 30 Hz. `stop_listening() -> void` clears analysis, leaving host input intact. See [audio setup](visualizers.md#optional-host-audio).
- Observe `sampled()` for updates while active viewers need frames. Read `levels`, `spectrum`, `impulse` and `elapsed` there. Without active viewers the driver sleeps.

### AetherglassEffectBinding

[effect_binding.gd](../addons/aetherglass/glass/effect_binding.gd) extends `Resource`. Set `target: Resource = null` and `parameter: StringName = &""` in the Inspector, or construct `AetherglassEffectBinding.new(resource, &"parameter")`. Choose the resource that owns the property. For example, target the material for `base_opacity`, its glass style for `opacity` and a ShaderMaterial for a uniform name without a prefix.

`apply(value: Variant) -> bool` returns true for a compatible value, including an unchanged one. It honors range hints and calls the setter only when the value differs. It returns false for unresolved names, unsupported types, unknown enum entries or nonfinite scalar, vector or color values. Call once to initialize, then on changes. The [binding table](../addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) lists supported targets, shader types and example signal connections.
