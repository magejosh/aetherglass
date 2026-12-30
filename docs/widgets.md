# Functional glass widgets and shared appearance

Use the same material on panels, the sidebar, buttons, checkboxes, sliders and scrollbars. Progress bars, sliders and capacity gauges have a separate [Fill Material](#material-fills) slot. The [solid base](api.md#aetherglassmaterial), [visualizer and host shader](visualizers.md) are optional.

![Widget Showcase with a different material in each of four progress bars.](assets/screenshots/widget_meters.webp)

## Try the showcase

Open [showcase.tscn](../demo/showcase/showcase.tscn) and press **F6**. Hover a setting name, readout or control for help.

- **Energy**. Choose **Simulate low energy**. The gauge falls and the button switches to a warm local material. Its surrounding panel keeps the shared material. **Restore energy** reverses both changes.
- **Game meters**. Take a hit, cast or guard to change [four live fills](#material-fills). Each has its own material. **Restore all** returns to the authored starting values.
- **Enable actions**. Turn this off to see both counter buttons disable. **Activate** adds one and **Reset count** clears the counter.
- **Tint samples**. Choose a swatch or pick a custom **Shared tint**. Choosing a color starts neutral glass at 35% tint, then preserves your chosen strength. **Clear tint** returns to neutral and remembers the color. Edit **Tint Samples** and **Sample Strength** on the showcase root in the Inspector.
- **Light & motion**. [Edge light](effects.md#light-a-control-on-hover-or-focus) responds to hover, focus and press. Set the colors with the pickers or enter `#RRGGBB`. Try **Smooth cycle** for color transitions. **Frosting** controls background blur. Enable **Frost drift** for uneven diffusion, then adjust variation and speed. **Animate material** pauses the active cycle or drift independently of **Move scenery**.

Drag the tint list's scrollbar thumb, use its arrows, Home or End keys, scroll with the wheel or focus a sample button. The native `ScrollContainer` and glass scrollbar stay synchronized. The thumb shrinks as the list grows.

Choose [Visualizer Studio](../demo/visualizers/gallery.tscn) to edit a look on a panel or bar, or [Designer Workbench](../demo/workbench/workbench.tscn) to compose a layout. Switching workspaces keeps edits in memory and pauses the hidden view.

## Common Inspector and code API

| Class | Native base / role | Appearance API |
|---|---|---|
| AetherglassMaterial | Resource containing solid base, glass and optional layers | base_color, base_opacity, glass_style, effects, tint_color, tint_strength, visualizer, overlays, stack_limit, custom_effect, custom_effect_enabled |
| AetherglassMaterialPanel | AetherglassEffectPanel with explicit shared/local binding | shared_material, local_material, interaction_target |
| AetherglassMaterialSidebar | AetherglassSidebar with a material-aware content panel | shared_material, local_material; existing toggle_effects remains separate |
| AetherglassButton | Button; preserves pressed, disabled, text, focus and keyboard behavior | shared_material, local_material |
| AetherglassCheckBox | CheckBox; preserves toggled and button_pressed | shared_material, local_material |
| AetherglassScrollBar | VScrollBar; preserves Range, dragging and keyboard behavior | shared_material, local_material; scroll_target |
| AetherglassSlider | HSlider with themed glass track, fill and thumb | shared_material, local_material, fill_material |
| AetherglassProgressBar | ProgressBar with a native track and percentage | fill_material |
| AetherglassCapacity | Amount, gauge and host status | fill_material, gauge_height |

`local_material` takes precedence over `shared_material`. Null local means the widget follows the explicitly assigned shared Resource. Both null means that control's fresh library-default material, with optional effects off. Binding is explicit; a widget does not inspect arbitrary ancestors or secretly mutate parent appearance. Godot Theme inheritance continues to provide native text/dropdown/field styles.

A local Resource is a **complete material override**, not a per-property patch. `shared.make_local()` copies the nested style, effects, visualizer presets and custom ShaderMaterial. The input driver and shader code remain shared. It retains the appearance at that point and then stops following later shared changes. Clearing `local_material` returns to live shared defaults. This behavior is intentional and visible in the demo.

In a Control’s `_ready()` method, you can build the same hierarchy in code.

```gdscript
var shared := AetherglassMaterial.new()
shared.effects.edge_light_enabled = true
shared.tint_color = Color("73b3e6")
shared.tint_strength = 0.25

var panel := AetherglassMaterialPanel.new()
panel.shared_material = shared
add_child(panel)

var button := AetherglassButton.new()
button.text = "Equip"
button.shared_material = shared
panel.add_child(button)

# This changes only the button's own glass layer.
button.local_material = shared.make_local()
button.local_material.tint_color = Color("087f5b")
button.local_material.tint_strength = 0.6
# Later, restore inheritance:
button.local_material = null
```

Assign a shared `.tres` Resource to **Shared Material** in the Inspector, then assign a different `.tres` to **Local Material** where needed. [inspector_setup.tscn](../demo/showcase/inspector_setup.tscn) is a saved scene with shared Resource references and a nested local warning override. Open its nodes and Resources to inspect the exact same properties used by code.

## Material properties

Set `base_color` to choose the backing RGB and `base_opacity` to blend it over the scene (0–1, default 0). `glass_style.frosting` controls live blur (0–1, default 1). A solid backing leaves no scene to blur. `glass_style.opacity` fades the overlay, and `visualizer.intensity` controls the first pattern. Add up to two more under **Overlays** and adjust each independently. See [mixing instructions](visualizers.md#mix-patterns) and [all layer settings](api.md#aetherglassmaterial).

`glass_style` uses AetherglassStyle: neutral tint, opacity, blur, live/flat rendering, radius and rim. `effects` uses AetherglassEffectStyle: glow palettes, strengths, spread, cycle speed and frost settings. Defaults retain the existing 0.94 opacity and 3.5% optional frost amplitude; optional glow/drift start off. `tint_strength` mixes from neutral to the selected film at 0–1. Film alpha is ignored; style opacity controls transparency separately. Nonfinite strength falls back to zero, nonfinite film channels to one, and negative film channels to zero. Positive HDR channels are permitted through code; renderer output limits still apply.

`resolve_style()` returns the cached effective style. It is an implementation-facing view: edit the source material, not that derived Resource. The film uses `neutral_tint * Color.WHITE.lerp(tint_color, tint_strength)`, retaining scene detail and leaving a black backdrop black. Standard picker colors attenuate channels; values above one can brighten existing scene color.

Material-aware panels additionally export `content_padding` (18 px), `radius_override` (-1 means material radius) and `opacity_scale` (1). This factor scales both the base and overlay. `tint_scale` (white) multiplies only the glass tint. Buttons use an 8 px geometry override, checkbox squares 6 px, and scroll surfaces 8 px. Track and thumb use different opacity scales to distinguish them while retaining their shared tint/effects. Each layer with overrides updates its private style in place. The shared Resource stays intact.

## Bind a real scrollbar

Use this inside the same method with `shared` assigned as above. Place both controls in your own layout.

```gdscript
var scroll := ScrollContainer.new()
scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
# Add a content Control with height greater than the viewport.
add_child(scroll)

var bar := AetherglassScrollBar.new()
bar.shared_material = shared
bar.scroll_target = scroll
add_child(bar)
```

Place the scrollbar beside the target and give it the same height using your host layout. Assign **Scroll Target** in the Inspector or call `bind_scroll_container(scroll)`. The target uses `SCROLL_MODE_SHOW_NEVER` to hide its stock vertical bar while retaining real scrolling. The custom bar mirrors native min/max/page/value and sends its value back to `scroll_vertical`. It disconnects its old target when rebound or removed and restores that target's prior native scrollbar mode, provided the host has not changed it meanwhile. Re-entering the tree resumes the binding. Bind one custom bar per target. `get_thumb_rect()` exposes the local visual thumb rectangle for inspection.

The glass panels ignore mouse input. Godot owns the scrollbar's drag, wheel, track-page click and keyboard logic. The translucent layers do not simulate a decorative slider. Its empty native skins and one-pixel transparent arrow icons let the layers match the qualified engine's native thumb geometry; see the [pinned native scrollbar implementation](https://github.com/godotengine/godot/blob/8898c2b3d/scene/gui/scroll_bar.cpp#L454). This geometry is qualified on the tested engine only. An enormous content range can make its mathematically proportional thumb small; this slice does not invent a separate minimum-thumb policy.

Silent native setters update the displayed range or checkbox on the next draw without emitting host change signals. Use the target's `scroll_vertical` for an intentional content scroll. Right-to-left layouts mirror the slider and checkbox. The sidebar stays on the physical right.

## Dynamic host game conditions

[Bind any stock effect or custom shader uniform](../addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) to your own signals with `AetherglassEffectBinding`. Use a panel-local appearance for a visualizer when the smaller controls should retain ordinary glass. Assigning a visualizer to the common material draws a separate layer on every surface using it, including the slider’s track, fill and thumb.

```gdscript
# Host-owned event handler; no game singleton is required by the library.
func set_low_energy(low: bool) -> void:
    warning_button.local_material.tint_color = Color("cf572a") if low else Color("087f5b")
    warning_button.local_material.tint_strength = 0.6 if low else 0.35
    warning_button.local_material.effects.brightness = 0.6 if low else 0.31
```

In the runnable showcase, [`set_energy_warning(low)`](../demo/showcase/showcase.gd) switches between the button’s original local material and [local_warning.tres](../demo/showcase/local_warning.tres). It also updates the capacity gauge. The host chooses the warning state and values.

## Capture, nesting and limits

Use one shared AetherglassBackdrop after the scene background and before the glass UI. Nested widgets sample that captured scene, then composite their own material over the parent; they do not recapture the parent's UI or multiply the parent's tint settings. Text and checkmarks stay separate sharp layers. The custom checkmark is procedural vector geometry; no external artwork is bundled.

Every live glass surface still pays its shader cost. Scroll clipping limits visible child draws, but this slice makes no performance-budget claim. Prefer the existing flat/diffusion-off options where appropriate. See the [current candidate checks](release_readiness.md) for the tested engine and device. The [restyle captures](progress_theme_verification.md) document the previous review.

## Material fills

Start with the [single meter](../addons/aetherglass/examples/first_meter.tscn) for a color-first fill. On **Shield**, the **Fill Material** combines an opaque base with Starfield and 34% live glass. Adjust the native **Value** to move both layers together. The percentage stays above them. [Follow the Inspector steps](getting_started.md#open-a-complete-panel-and-bar) or [use a game signal](../addons/aetherglass/README.md#material-fills).

### Four event-driven meters

Open [meters.tscn](../demo/showcase/meters.tscn) in Godot. In **Values → ManaMeter → Mana**, change **Value**, then expand **Fill Material → Visualizer**. Try **Speed** 1.75, a warm **Highlight** or a different **Pattern**. Expand **Glass Style** for opacity, corners and live rendering. With the meter scene open, press **F6**. Use **Cast spell** to change the value and send a pulse. **Restore all** returns to the values authored on the four bars.

| Bar | Effect | Demo response |
|---|---|---|
| Health | Radial Pulse | Two hits take 82 to 34 and enable a warm edge light at or below 35% |
| Mana | Voronoi | Casting spends 20 and pulses the remaining cells |
| Shield | Tessellation | Damage removes facets, Guard restores 35 |
| Combat | Vortex | Hits and casts raise the value and speed, Guard reduces both |

The **Meters** root exposes step sizes, the danger threshold and two **Responses** bindings. If you replace Health’s effect style or Combat’s entire visualizer, set the corresponding binding’s **Target** to the new resource. A binding can also point at a different surface. Clear it to remove that response. The scene uses ordinary `value_changed` signals. [meters.gd](../demo/showcase/meters.gd) supplies example responses. A host can choose its own units, event names and effects. [Copy the short host example](../addons/aetherglass/README.md#material-fills) to connect a game signal.

For a new HUD, add **AetherglassProgressBar**, set the native range and give the bar a useful minimum height. Assign an **AetherglassMaterial** under **Fill Material** or drop in a [saved composition](visualizers.md#compare-and-save). Reuse the same Resource on other widgets for synchronized changes. To isolate a bar use `make_local()` and give its visualizer a new input when it needs independent signals. The four demo bars use scene-local materials.

An **AetherglassSlider** can use the same material just for its fill while its thumb and track retain their normal style. On **AetherglassCapacity**, raise **Gauge Height** if a pattern needs more room. For all three, clearing **Fill Material** restores the regular appearance. Indeterminate progress uses the native theme.

## Capacity and energy gauge Theme

With Fill Material empty, the energy readout uses a themed ProgressBar driven by AetherglassCapacity. The library defaults replace the opaque white appearance with two rounded translucent tinted StyleBoxFlat Resources. Configure **AetherglassCapacity → gauge_background** and **gauge_fill** in a host Theme to choose color, alpha, border and radius; assign the Theme to the capacity widget or an ancestor. These native styles remain separate from the shader material controls and sample no screen texture. Their translucency lets the panel beneath show through.

In a method with `capacity` pointing to the readout, you can set a Theme override.

```gdscript
var theme := Theme.new()
var fill := StyleBoxFlat.new()
fill.bg_color = Color(0.45, 0.79, 0.96, 0.38)
fill.set_corner_radius_all(5)
theme.set_stylebox("gauge_fill", "AetherglassCapacity", fill)
capacity.theme = theme
capacity.set_capacity(72, 100)
```

Progress proportions, readable numeric data, clamping, warning statuses and status signals are unchanged. A host can use a more opaque style if desired; the defaults are preferences, not enforced styling constraints. Mutating the assigned StyleBox Resource updates the existing native gauge. The [76-check native restyle pass](progress_theme_verification.md) includes this theme; the owner accepted the canonical showcase on 2026-10-06 in a [separate human review](progress_theme_verification.md#human-showcase-acceptance-2026-10-06).

## Glass material sliders and checkboxes

The material sidebar now uses AetherglassCheckBox and **AetherglassSlider** (native HSlider). Their native signals, keyboard behavior and live Resource callbacks remain intact; dropdowns, text fields and numeric editors keep their existing skins. Native white slider skins/icons are transparent, while separate mouse-ignoring glass track, value-fill and thumb surfaces supply the appearance. `shared_material` and `local_material` use the same precedence as other controls. The thumb uses the tested engine's 16 px geometry; a slider displays/edits a value, whereas the distinct AetherglassScrollBar still scrolls real content with a proportional thumb.

Theme type **AetherglassSlider** exposes colors `track_tint`, `fill_tint`, `thumb_tint`, `focus`; constants `track_opacity`, `fill_opacity`, `thumb_opacity` (percent) and `track_height` (pixels). These defaults live in the library Theme and can be overridden by a host Theme or explicit Control theme overrides. Native value/step/range/editable/tick behavior remains available. Geometry is qualified against the [pinned Slider implementation](https://github.com/godotengine/godot/blob/8898c2b3d/scene/gui/slider.cpp#L64); other engines need qualification.

AetherglassCheckBox exposes compact `content_padding` (2 px default), uses a themed `checkmark` color under **AetherglassCheckBox**, and dims its glass/tick when disabled. Slider hover/drag marks its thumb and keyboard focus outlines the control; disabled sliders retain a dimmed visible thumb and do not edit values.

This method excerpt binds a new slider to the `shared` material from the [first example](#common-inspector-and-code-api).

```gdscript
var slider := AetherglassSlider.new()
slider.shared_material = shared
slider.min_value = 0.0
slider.max_value = 1.0
slider.step = 0.01
slider.value_changed.connect(func(value: float): shared.tint_strength = value)
add_child(slider)
```

The showcase caret and the local energy button use their own three-color interaction styles, with brightness 0.42 and 0.31 respectively. The host’s low-energy state selects a separate warm light that stays on until energy recovers.

This source/theme pass was captured and exercised in the [completed native restyle pass](progress_theme_verification.md). The user's observed 36–37 FPS with glow/drift enabled and no obvious toggle difference is qualitative feedback, not a measured claim of zero effects overhead.
