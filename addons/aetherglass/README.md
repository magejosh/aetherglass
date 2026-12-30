# Aetherglass

**Aetherglass is a liquid-glass UI library for Godot with built-in state-reactive controls that respond to player state, gameplay events and environmental conditions.**

Your game supplies the signals. Plain glass needs no game data. This directory is the complete runtime add-on. Copy it to `res://addons/aetherglass/` and let Godot import it. No editor plugin, autoload, .NET, service or gameplay framework is required.

[First meter](examples/first_meter.tscn) · [Layers](#material-fills) · [Inputs and audio](#add-an-effect-without-replacing-the-glass) · [Signal targets](#bind-game-data-to-any-appearance-setting) · [Custom shaders](#plug-in-your-own-shader) · [Troubleshooting](#troubleshooting)

## Quick start

Open `res://addons/aetherglass/examples/first_meter.tscn` and press **F6**. The panel contains a 72% Shield bar. Select **Card → Content → Shield**, change **Value** and inspect **Fill Material**. Save a copy of the scene under your own game directory for local edits.

For a HUD you already have, keep the background and put the glass after it. Each Godot node has one script slot. If a node already owns a host script, inherit from the matching Aetherglass class or use a separate child. Keep your signal handlers in the host.

1. Put a full-rect Control inside your HUD CanvasLayer, after the world/background in draw order. Assign [default_theme.tres](themes/default_theme.tres) to it.
2. Add a BackBufferCopy and attach [glass_backdrop.gd](glass/glass_backdrop.gd). Keep it before the glass panels, on the same CanvasLayer and z order. Use one shared backdrop capture.
3. Add a PanelContainer after the backdrop and attach [glass_panel.gd](glass/glass_panel.gd). Assign [frost.tres](themes/frost.tres) or [ember.tres](themes/ember.tres) to Glass Style. Size it and place ordinary Controls/containers inside.
4. For a capacity display, add an **HBoxContainer**, attach [capacity_indicator.gd](capacity/capacity_indicator.gd), and call `set_capacity(amount, maximum)`. It displays normal, near-full, full, over-capacity or unavailable input; your game owns the limits and calculations.

When every surface is flat, omit the backdrop. Live glass samples the captured world. Controls on top of the glass stay sharp.

## Use a Workbench layout

The `workbench-v1` build includes two editable layouts. Open [relay.tscn](examples/relay.tscn) and press **F6**. Move the power slider below 35% to see the warning, dim the button and change the meter. Open [control_kit.tscn](examples/control_kit.tscn) for a status pill, icon button, text and numeric inputs, keyed warnings and a linked scroll area. The [layout theme](themes/layout.tres) also styles Godot's native tooltips.

Designer Workbench runs in the Aetherglass source project. Export a layout or one component, copy its `.tscn` into your game and instance it. A newly created layout includes a shared Backdrop. A component uses the host's capture. To change the appearance, select a control and edit **Local Material** or **Fill Material**. Open **Reactions** on the layout root for channel names, targets and thresholds.

With the beacon scene instanced as **Relay**, this parent script drives every control linked to `power`. Connected values are normalized. Your game decides whether a requested action is allowed.

```gdscript
extends Control

@onready var relay: AetherglassLayout = $Relay

func _ready() -> void:
    relay.action.connect(_on_action)
    relay.set_state(&"power", 0.24)

func _on_action(control: StringName, value: Variant) -> void:
    if control == &"Transmit" and value == true:
        print("Transmission requested")
```

`set_state(channel, level)` clamps finite input to 0–1, rejects unknown channels and suppresses unchanged updates. Listen to `state_changed(channel, level)` for accepted changes. A publishing slider or number input sends its normalized ratio, while `action` reports the native value. A button sends `true`, a check box sends its state and a field uses the outer control's name. For an alert stack, call `set_warning(&"heat", "Overheating", 5)` and `dismiss(&"heat")`. Higher priorities appear first.

For agent discovery, the ZIP also includes `skills/aetherglass` beside the add-on. From the unpacked directory run `python -B skills/aetherglass/scripts/aetherglass.py catalog --project .`. This works without the sample project or a running editor. The portable add-on opens no live session.

## Shared material widgets

Use [material_panel.gd](glass/material_panel.gd) on PanelContainer, [glass_button.gd](widgets/glass_button.gd) on Button, [glass_check_box.gd](widgets/glass_check_box.gd) on CheckBox, [glass_scroll_bar.gd](widgets/glass_scroll_bar.gd) on VScrollBar, or [glass_slider.gd](widgets/glass_slider.gd) on HSlider. Assign the same AetherglassMaterial resource to Shared Material for consistent styling. Native Godot signals and focus remain available.

### React to game signals

In the HUD above, use an **AetherglassMaterialPanel** named **GlassPanel** with a **Content** container and an **AetherglassButton** named **Action** inside it. Keep the shared backdrop before the panel for live edge lighting. Attach this script to the full-rect Control and name it **UI**.

```gdscript
extends Control

@onready var panel: AetherglassMaterialPanel = $GlassPanel
@onready var ability: AetherglassButton = $GlassPanel/Content/Action
var shared := AetherglassMaterial.new()
var fog_tint: AetherglassEffectBinding

func _ready() -> void:
    shared.glass_style.live_backdrop = true
    shared.glass_style.diffusion_enabled = true
    panel.shared_material = shared
    ability.shared_material = shared
    ability.local_material = shared.make_local()
    shared.effects.palette = PackedColorArray([Color("ff7145")])
    shared.tint_color = Color("92c8ff")
    fog_tint = AetherglassEffectBinding.new(shared, &"tint_strength")

func on_health_changed(fraction: float) -> void:
    shared.effects.edge_light_enabled = fraction < 0.35

func on_cooldown_changed(active: bool) -> void:
    ability.disabled = active
    ability.text = "Recharging" if active else "Cast"
    ability.local_material.effects.edge_light_enabled = not active

func on_fog_changed(density: float) -> void:
    fog_tint.apply(density)
```

Connect your game's signals to the three methods in Godot, then pass in the current values once after the UI is ready. Health and fog density use 0–1. Cooldown is true while the spell is unavailable. For example, a host with a reference to `ui` can call `player.health_changed.connect(ui.on_health_changed)` and then `ui.on_health_changed(player.health_fraction)`. Those player names and the 35% threshold belong to the example. Your game still decides when casting is allowed.

Assign `shared` to other panels to share the fog tint and health warning. The button takes its own copy before the panel's palette and tint change, so its light follows the cooldown independently.

`local_material` replaces the complete shared appearance. Clear it to follow `shared_material` again. With ordinary AetherglassPanel, duplicate the style resource before editing a shared preset. The sidebar exposes `get_content_container()` and `collapsed_changed`; [material_sidebar.gd](sidebar/material_sidebar.gd) adds shared/local appearance.

## Material fills

Attach [glass_progress_bar.gd](widgets/glass_progress_bar.gd) to a native **ProgressBar**. Set **Min Value**, **Max Value**, **Value**, **Fill Mode** and **Show Percentage** as usual. Choose a useful height in **Layout → Custom Minimum Size**. Under **Fill Material** create an **AetherglassMaterial**, or drag in a saved material. The same Resource can skin a panel, button or gauge.

The [material](glass/glass_material.gd) draws each layer inside the same physical fill, from back to front.

| Layer | Inspector and code | What it changes |
|---|---|---|
| Solid Base | `base_color: Color` defaults to white, `base_opacity: float` defaults to 0 | 0 shows the scene through the glass. 1 blocks the scene with solid color. |
| [Glass Style](glass/glass_style.gd) | `frosting: float` defaults to 1 | Live glass only. 0 keeps background detail sharp. 1 uses the full diffusion settings. |
| Overlay fade | `glass_style.opacity` defaults to 0.94 | Opacity × tint alpha fades the glass, patterns and custom effects together. The base remains. |
| Tint and effects | `tint_color`, `tint_strength` (0–1), [`effects`](glass/effect_style.gd) | Tint multiplies the glass. Live glass supports optional edge light and drifting frost. |
| Patterns | [`visualizer`](visualizers/visualizer.gd), `overlays`, `stack_limit` | One optional pattern plus up to two more. Each has its own intensity, colors, speed and mapping. |
| Host layer | `custom_effect`, `custom_effect_enabled` | A host ShaderMaterial after the pattern, below content. |

For the sample’s green fill, use **Solid Base → Base Color** `#0BBB67` and **Base Opacity** 1. Choose **Visualizer → Pattern → Starfield** and enable **Effects → Edge Light Enabled**. The sample uses **Glass Style → Opacity** 0.34 to soften the highlights. The green stays put even at 1.

To see through the fill, lower **Base Opacity** to 0.45, set **Glass Style → Opacity** to 1 and enable **Live Backdrop** and **Diffusion Enabled**. Move **Frosting** between 0 and 1. The scene softens while the percentage and pattern stay sharp. At full base opacity there is no scene left to blur. **Frosting** uses your existing **Blur Spacing** and **Blur LOD** as its maximum. The panel’s `opacity_scale` scales both layers.

Drive the two properties separately from game code. Add this method to your FirstMeter script.

```gdscript
func show_shield(coverage: float, frost: float) -> void:
    var material: AetherglassMaterial = %Shield.fill_material
    material.base_opacity = coverage
    material.glass_style.frosting = frost
```

- **Visualizer** adds optional motion inside the filled portion. For a narrow bar, try Tessellation with Pattern Scale 0.7, or Radial Pulse with Aspect Correction near 0. Set **Gain** for sensitivity. Leave Aspect Correction at 1 for circular geometry.
- **Custom Effect** accepts a host CanvasItem ShaderMaterial. Its UV range covers the fill. Use the [named signal binding](#bind-game-data-to-any-appearance-setting) for custom uniforms or regular appearance properties.
- An empty **Fill Material** and indeterminate mode use the native theme. With a material the track keeps its background and text stays above the fill. Godot handles the range, percentage text and accessibility. The fill follows all four directions and mirrors horizontal directions in RTL layouts.

The same **Fill Material** slot on **AetherglassCapacity** styles its gauge. Adjust **Gauge Height** from the default 10 px if the pattern needs more room. Continue to call `set_capacity(amount, maximum)`. On **AetherglassSlider**, Fill Material overrides just the filled part. Clearing it restores Local Material or Shared Material. Theme opacity, tint and track height still apply.

Attach this script to the **FirstMeter** root of your copy. **Shield** has **Access as Unique Name** enabled. Connect a signal carrying the current points to `on_shield_changed` and a no-argument impact signal to `on_hit`. Values below 35% change the base and enable the live rim. The bar and its effect use different units.

```gdscript
extends Control

@onready var shield: AetherglassProgressBar = %Shield
var warning: AetherglassEffectBinding

func _ready() -> void:
    shield.fill_material = shield.fill_material.make_local()
    shield.fill_material.visualizer.input = AetherglassVisualizerInput.new()
    warning = AetherglassEffectBinding.new(shield.fill_material.effects, &"edge_light_enabled")
    shield.value_changed.connect(_respond)
    _respond(shield.value)

func on_shield_changed(amount: float) -> void:
    shield.value = amount

func _respond(_amount: float) -> void:
    var look := shield.fill_material.visualizer
    look.input.set_scalar(shield.ratio)
    look.speed = 0.35 + (1.0 - shield.ratio) * 1.4
    var low := shield.ratio < 0.35
    shield.fill_material.base_color = Color("d84642") if low else Color("0bbb67")
    warning.apply(low)

func on_hit() -> void:
    shield.fill_material.visualizer.input.pulse()
```

The warning uses live glass. With `set_value_no_signal()` the geometry updates on redraw. Call your response handler explicitly if you also want signal-driven effects to change. The add-on never chooses what a value means.

## Add an effect without replacing the glass

On an AetherglassMaterialPanel, create or select **Shared Material** or **Local Material**. Leave **Visualizer**, **Overlays** and **Custom Effect** empty for the normal liquid glass. The renderer combines the base and glass in one pass. The optional visualizer and host material draw above it, followed by sharp controls. All use the same panel bounds. A shared material affects every assigned surface, including tracks and thumbs. Give a large hero panel its own material if smaller widgets should stay quiet.

For a quick preview, create an **AetherglassVisualizer** in the Visualizer slot. Select Pattern, then edit Shadow, Midtone, Highlight, Intensity, Speed, Pattern Scale, Aspect Correction, Mapping and Gain. Changing Pattern keeps your settings. To load all the defaults for one look, use `AetherglassVisualizer.preset(pattern)`. Save a variant as a normal `.tres` in your own project. Assign it to another material to share future edits. `make_local()` copies the appearance and host uniforms, keeps the shader code and input driver shared, and lets you replace the driver independently. In a host method with a material panel called `Status` and an assigned Shared Material, try this preset.

```gdscript
var look := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.LAVA_LAMP)
look.intensity = 0.28
look.input.set_vector(Vector3(0.7, 0.4, 0.05))
$Status.shared_material.visualizer = look
```

The [visualizer](visualizers/visualizer.gd) has 45 patterns. Existing IDs 0–14 keep their original meanings. Try `AetherglassVisualizer.Pattern.PULSE_TRACE` for a health signal, `HEX_SHIELD` for armor or `RAIN` for weather. The [input](visualizers/visualizer_input.gd) accepts `set_scalar(value)` for all three channels, `set_vector(Vector3(x, y, z))` or `pulse(strength)`. Values use 0–1. Nonfinite input becomes zero. Set `attack`, `release` and `pulse_decay` in seconds. Assign one input to multiple looks to share their clock, levels and optional audio analysis. Drivers, active signals and playback state stay out of saved presets.

- **All** combines X/Y/Z with events. **Low**, **Mid**, **High** and **Invert Low** isolate X, Y, Z or 1−X. **Event** uses pulses. Gain controls sensitivity.
- **Economy** uses one inexpensive moving gradient in the selected colors. **Still** freezes the current pattern and unsubscribes it. Setting speed to zero preserves input response. Set `look.input.paused = true` to pause the whole group. Disable a pattern to skip its calculation and input updates. Call `material.set_visualizers([])` to remove all built-in layers.
- **Audio is optional.** In the host project, put one AudioEffectSpectrumAnalyzer on a bus such as `Music`. Call `look.input.listen_to_bus(&"Music")` once and check its boolean return. The driver reads the first enabled analyzer on that bus at up to 30 Hz, takes the larger of each audio band and game value, and passes 12 frequency bins to Circular Spectrum and Equalizer in All mode. Use `stop_listening()` to return to host values alone. Reconnect after changing the bus or analyzer. No bus, microphone or audio player is created by the add-on.

### Stack patterns on live or flat glass

Drag [Quiet Glass](examples/quiet_glass.tres) into **Shared Material** on a panel or **Fill Material** on a bar. Keep **Base Opacity** at 0 for clear transmission. This example mixes Flowing Noise (7%), Voronoi (3%) and Liquid Interference (2%). To change just one widget, give it a local copy. In a host script with a material panel named `Status`, call this from `_ready()`.

```gdscript
var appearance := preload("res://addons/aetherglass/examples/quiet_glass.tres").make_local()
var driver := AetherglassVisualizerInput.new()
for layer in appearance.get_visualizers():
    layer.input = driver
appearance.overlays[0].mapping = AetherglassVisualizer.Mapping.LOW
appearance.overlays[1].mapping = AetherglassVisualizer.Mapping.EVENT
$Status.local_material = appearance
driver.set_scalar(0.4)
driver.pulse(0.7)
```

**Visualizer** goes first, followed by **Overlays** in array order. Under each pattern’s **Compositing** group, select Add, Normal, Screen or Multiply. The first pattern supplies the initial light. The rest combine with that light, leaving the game and base color underneath. **Gradient** can be Uniform, Linear, Radial or Drift. Strength (0–1) varies the fade. Angle (0–360°) directs Linear and Drift. Drift follows that pattern’s speed. The **Stack Limit** (0–1, default 0.65) scales the weights together when their total exceeds the limit and bounds bright peaks. This limit applies with two or three assigned patterns. A single pattern retains its full range.

`get_visualizers()` returns the current resource references in a new array. Reorder the array and pass it to `set_visualizers(layers)` to preserve animation phases. More than three entries or a null entry returns false without changing the stack. A custom effect still draws last. All built-in patterns share one rounded draw with no additional scene capture. Each active algorithm adds work per covered pixel. The first use of a new group of patterns or a new combination in a stack can incur shader compilation. Changes to speed, intensity, input and blend mode reuse the same program.

### Light only the active control

On a live material, enable **Effects → Edge Light Enabled** and **Edge On Interaction**. Select **Simultaneous** to distribute the colors around the edge. Buttons, checkboxes, sliders, scrollbars and the sidebar toggle supply their own target. For a standalone panel, set **Interaction Target** to a focusable Control in the Inspector. A progress bar can react if you enable mouse or focus input on the bar. A passive surface stays unlit. Leave **Edge On Interaction** off for persistent state such as the low-health warning. **Frost Drift** varies diffusion separately and needs a visible backdrop.

## Bind game data to any appearance setting

An [AetherglassEffectBinding](glass/effect_binding.gd) points to a specific Resource and one parameter. For Inspector setup, export `@export var link: AetherglassEffectBinding` on your script, create the binding, drag in the **same Resource** used by the panel as **Target**, and choose **Parameter**. Call `link.apply(player.charge)` once, then connect `player.charge_changed.connect(link.apply)`. For a no-argument event use `combat_started.connect(link.apply.bind(true))` on a boolean binding. Keep the binding in a field. If you replace a target Resource, assign the new target to the link.

| Target | Examples of valid parameters |
|---|---|
| AetherglassStyle | `live_backdrop`, `diffusion_enabled`, `frosting`, `opacity`, `tint`, `corner_radius`, `blur_spacing`, `blur_lod`, `rim_strength` |
| AetherglassEffectStyle | `edge_light_enabled`, `edge_on_interaction`, `frost_drift_enabled`, `motion_enabled`, `palette_mode`, `palette`, `intensities`, `brightness`, `spread_px`, `cycle_speed`, `drift_amount`, `drift_speed` |
| AetherglassMaterial | `base_color`, `base_opacity`, `tint_color`, `tint_strength`, `stack_limit`, `custom_effect_enabled` |
| AetherglassVisualizer | `enabled`, `pattern`, `quality`, `shadow`, `midtone`, `highlight`, `intensity`, `speed`, `pattern_scale`, `aspect_correction`, `mapping`, `gain`, `blend`, `gradient`, `gradient_strength`, `gradient_angle` |
| ShaderMaterial | Your uniform names, for example `charge`, `direction` or `accent` |

`apply(value) -> bool` accepts the declared type, including integer inputs for floats. It clamps to range hints, honors `or_greater`, and returns false for an unknown name, invalid enum, wrong type or nonfinite number, vector or color. Unchanged values skip the setter. Use PackedColorArray and PackedFloat32Array for stock palette and intensities. The effect Resource sanitizes each entry and keeps up to eight. Custom uniforms support bool, int, float, Vector2/3/4 and Color. Set textures and other specialized uniforms with Godot’s `set_shader_parameter()`. For a material, bind the source `glass_style`, never the cached result of `resolve_style()`.

For a color signal, bind `AetherglassEffectBinding.new(shield.fill_material, &"base_color")`. Keep a second binding targeting `shield.fill_material.glass_style` and `&"opacity"` to change the overlay without recoloring the fill. Binding to the same field that emits the source signal can create a loop. Prefer a one-way connection from the host.

## Plug in your own shader

Save this code as `res://meter_example.gdshader` in your game. Create a **ShaderMaterial** and drag the shader into its **Shader** field. You can use it as a standalone visualizer in **Custom Effect** with the built-in **Visualizer** empty, or stack both. No new built-in pattern ID or add-on edit is required. The panel supplies a rounded, inset mesh and normalized UV. Multiply by incoming `COLOR.a` to preserve opacity and antialiasing. Use a CanvasItem fragment shader that leaves the geometry in place and needs no screen reads. Flat mode hides shaders that directly declare `hint_screen_texture`. Keep includes screen-independent too. The host controls time and any special inputs.

```glsl
shader_type canvas_item;
render_mode unshaded;
uniform float charge : hint_range(0.0, 1.0) = 0.5;
uniform vec4 accent : source_color = vec4(0.2, 0.94, 0.8, 1.0);

void fragment() {
    float fill = 1.0 - smoothstep(charge - 0.004, charge + 0.004, UV.x);
    float strip = 1.0 - smoothstep(0.012, 0.022, abs(UV.y - 0.88));
    COLOR = vec4(accent.rgb, accent.a * COLOR.a * fill * strip);
}
```

In a Control with a child AetherglassMaterialPanel named `Status` and a shared backdrop before it, assign that ShaderMaterial to **Overlay** on this host script. Set `health` or emit `hit` from your game. One property drives the meter, an aurora response and the stock edge-light switch below 35%.

```gdscript
extends Control

signal health_changed(fraction: float)
signal hit
@export var overlay: ShaderMaterial
var appearance := AetherglassMaterial.new()
var charge_link: AetherglassEffectBinding
var warning_link: AetherglassEffectBinding
var health := 0.75:
    set(value):
        var next := clampf(value, 0.0, 1.0) if is_finite(value) else 0.0
        if next != health:
            health = next
            health_changed.emit(health)

func _ready() -> void:
    var look := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.AURORA)
    look.intensity = 0.32
    appearance.visualizer = look
    appearance.custom_effect = overlay
    appearance.effects.palette = PackedColorArray([Color("ff6034")])
    $Status.shared_material = appearance
    charge_link = AetherglassEffectBinding.new(overlay, &"charge")
    warning_link = AetherglassEffectBinding.new(appearance.effects, &"edge_light_enabled")
    health_changed.connect(charge_link.apply)
    health_changed.connect(_update_warning)
    hit.connect(look.input.pulse)
    health_changed.emit(health)

func _update_warning(fraction: float) -> void:
    warning_link.apply(fraction < 0.35)
    appearance.visualizer.input.set_scalar(1.0 - fraction)
```

With the default All mapping, `hit` also sends a pulse. For an inverted channel alone, pass the raw value and use `AetherglassVisualizer.Mapping.INVERT_LOW`. Set `appearance.custom_effect_enabled = false` to hide the custom layer while keeping its uniforms, or assign `null` to remove it. All of these edits can originate in ordinary setters, animations or signal handlers. Aetherglass never polls game objects.

For a reusable custom look, save the host ShaderMaterial and the enclosing [AetherglassMaterial](glass/glass_material.gd) as `.tres` files outside the add-on. Share the Shader across instances. Use `make_local()` before changing per-instance uniforms. Studio saves built-in variants. Author game shaders and their uniforms in the Inspector or your host script.

## Rendering and limits

This GDScript add-on was tested on Windows with Godot 4.8 stable (standard) and 4.8.dev7 Mono, Intel Iris Plus and Compatibility OpenGL 3.3. Mono is optional. Check other renderers, platforms and exports in your own project. Use a rendered run to judge appearance and shader performance.

Live diffusion uses 25 mip-filtered samples at normal spacing, one mip sample at zero spacing and one sharp sample at zero frosting or with diffusion disabled. A fully opaque base skips sampling. `live_backdrop = false` selects the flat tint/rim shader without screen capture. The sidebar arrow follows its panel’s mode. Overlapping panels sample the same pre-UI backdrop. Profile covered pixels and overdraw in your actual game.

Frost Drift should stay off for low/budget presets and be enabled for high/ultra only where performance permits. An earlier Surface Pro showcase playtest showed roughly 60 FPS off versus 50 FPS on. This observation is device-specific. Optional effects default off. Edge Light had no consistent observed impact in that playtest.

## Troubleshooting

| Symptom | Check |
|---|---|
| A class is missing | Confirm `res://addons/aetherglass/`, wait for asset import and check the first script error. Remove duplicate add-on copies from the project after preserving your changes. |
| Live glass looks empty | Put the backdrop after visible world content and before the glass. Match viewport, layer and z order. A black backdrop stays black under multiplicative tint. |
| Base color barely shows | Increase `base_opacity`, check the effective local material and try lowering the visualizer intensity. Pattern-only presets have no base. |
| Frosting has no effect | Turn on Live Backdrop and Diffusion Enabled, lower Base Opacity below 1, and check that blur spacing or LOD is positive. A flat style has no scene to blur. |
| A bar is blank or very thin | Give it a positive range, value above minimum and enough height. Check indeterminate mode. Use `fill_material` on the bar itself. |
| All widgets change together | Give the local widget `make_local()`. Replace `visualizer.input` too for independent signals. Retarget old bindings. |
| A shader or signal seems idle | Check `apply()`, target type, mapping, gain, visibility, layer intensity and Still mode. Use a live backdrop for edge light. Check the analyzer bus and enabled slot for audio. |

## Files, license and further examples

[components.json](components.json) lists classes, native bases, shader capture needs and scripts relative to this folder. Paths under `res://demo/`, `res://tests/` and `docs/` refer to the source project. The [first meter](examples/first_meter.tscn) and [Quiet Glass material](examples/quiet_glass.tres) ship here. This portable guide works offline and requires no GitHub account.

Keep the [MIT license](LICENSE), [code/shader provenance](PROVENANCE.md), and [icon provenance](icons/PROVENANCE.md). Host assets retain their own terms. No game art, saves or gameplay models are included.

## Credits & Inspiration

Thank you to rdev for [Liquid Glass React](https://github.com/rdev/liquid-glass-react), the visual inspiration for the depth and translucency of these panels. The Godot add-on runs independently of React.
