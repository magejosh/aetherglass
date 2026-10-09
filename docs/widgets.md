# Functional glass widgets and shared appearance

This review adds a bounded set of common controls: buttons, a checkbox and a **vertical scrollbar bound to real content**, plus a material-aware panel and sidebar. It reuses the existing three glass shaders; it adds no new shader. Horizontal scrollbars and arbitrary other containers are outside this slice.

![The current widget showcase with one material preview and functional common controls.](assets/screenshots/restyle_widgets_default.webp)

## Try the showcase

Open `demo/showcase/showcase.tscn`. The upper panel is the only material preview. The lower panel contains Activate/Reset buttons, an Enable actions checkbox, scrollable loadout buttons and a nested local-material button. Material controls on the right now include window tint. Changing shared tint, glow, frost or animation updates assigned panels and widgets together. The local button and sidebar toggle visibly demonstrate intentional exceptions.

Activate increments the counter; Reset clears it. Enable actions toggles those two controls' disabled state. Drag the scrollbar thumb, use its keyboard arrows/Home/End, scroll the content with the wheel, or focus a loadout button. The native ScrollContainer and vertical scrollbar stay synchronized. Selecting a loadout changes the counter readout to the selection. The thumb is proportional to visible viewport height divided by content height; adding content reduces its size.

The nested button toggles a simulated low-energy condition. Only that widget's tint/glow changes; the surrounding nested panel retains its assigned shared material. The host also updates the energy readout. There is no game manager or game-specific calculation inside the add-on.

## Common Inspector and code API

| Class | Native base / role | Appearance API |
|---|---|---|
| AetherglassMaterial | Resource containing base style, effects and tint mixing | glass_style, effects, tint_color, tint_strength |
| AetherglassMaterialPanel | AetherglassEffectPanel with explicit shared/local binding | shared_material, local_material |
| AetherglassMaterialSidebar | AetherglassSidebar with a material-aware content panel | shared_material, local_material; existing toggle_effects remains separate |
| AetherglassButton | Button; preserves pressed, disabled, text, focus and keyboard behavior | shared_material, local_material |
| AetherglassCheckBox | CheckBox; preserves toggled and button_pressed | shared_material, local_material |
| AetherglassScrollBar | VScrollBar; preserves Range, dragging and keyboard behavior | shared_material, local_material; scroll_target |

`local_material` takes precedence over `shared_material`. Null local means the widget follows the explicitly assigned shared Resource. Both null means that control's fresh library-default material, with optional effects off. Binding is explicit; a widget does not inspect arbitrary ancestors or secretly mutate parent appearance. Godot Theme inheritance continues to provide native text/dropdown/field styles.

A local Resource is a **complete material override**, not a per-property patch. `shared.make_local()` copies the nested style and effect Resources. It retains the appearance at that point and then stops following later shared changes. Clearing `local_material` returns to live shared defaults. This behavior is intentional and visible in the demo.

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

Assign a shared `.tres` Resource to **Shared Material** in the Inspector, then assign a different `.tres` to **Local Material** where needed. `demo/showcase/inspector_setup.tscn` is a saved scene with shared Resource references and a nested local warning override. Open its nodes and Resources to inspect the exact same properties used by code. This review does not replace the existing lower-level panel/style APIs.

## Material properties

`glass_style` uses AetherglassStyle: neutral tint, opacity, blur, live/flat rendering, radius and rim. `effects` uses AetherglassEffectStyle: glow palettes, strengths, spread, cycle speed and frost settings. Defaults retain the existing 0.94 opacity and 3.5% optional frost amplitude; optional glow/drift start off. `tint_strength` mixes from neutral to the selected film at 0–1. Film alpha is ignored; style opacity controls transparency separately. Nonfinite strength falls back to zero, nonfinite film channels to one, and negative film channels to zero. Positive HDR channels are permitted through code; renderer output limits still apply.

`resolve_style()` returns the cached effective style. It is an implementation-facing view: edit the source material, not that derived Resource. The film uses `neutral_tint * Color.WHITE.lerp(tint_color, tint_strength)`, retaining scene detail and leaving a black backdrop black. Standard picker colors attenuate channels; values above one can brighten existing scene color.

Material-aware panels additionally export `content_padding` (18 px), `radius_override` (-1 means material radius) and `opacity_scale` (1). Buttons use an 8 px geometry override, checkbox squares 6 px, and scroll surfaces 8 px. Track and thumb use different opacity scales to distinguish them while retaining their shared tint/effects. Geometry adjustments duplicate derived style without modifying the shared Resource.

## Bind a real scrollbar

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

Place the scrollbar beside the target and give it the same height using your host layout. Assign **Scroll Target** in the Inspector or call `bind_scroll_container(scroll)`. The target uses `SCROLL_MODE_SHOW_NEVER` to hide its stock vertical bar while retaining real scrolling. The custom bar mirrors native min/max/page/value and sends its value back to `scroll_vertical`. It disconnects its old target when rebound or removed and restores that target's prior native scrollbar mode, provided the host has not changed it meanwhile. Bind one custom bar per target. `get_thumb_rect()` exposes the local visual thumb rectangle for inspection.

The glass panels ignore mouse input. Godot owns the scrollbar's drag, wheel, track-page click and keyboard logic. The translucent layers do not simulate a decorative slider. Its empty native skins and one-pixel transparent arrow icons let the layers match the qualified engine's native thumb geometry; see the [pinned native scrollbar implementation](https://github.com/godotengine/godot/blob/8898c2b3d/scene/gui/scroll_bar.cpp#L454). This geometry is qualified on the tested engine only. An enormous content range can make its mathematically proportional thumb small; this slice does not invent a separate minimum-thumb policy.

## Dynamic host game conditions

```gdscript
# Host-owned event handler; no game singleton is required by the library.
func set_low_energy(low: bool) -> void:
    warning_button.local_material.tint_color = Color("cf572a") if low else Color("087f5b")
    warning_button.local_material.tint_strength = 0.6 if low else 0.35
    warning_button.local_material.effects.brightness = 0.6 if low else 0.31
```

The runnable showcase's `set_energy_warning(low)` also updates its energy data and restores its local palette/cycle mode. The special toggle retains purple #B9A0F7 / emerald #087F5B, cycle 0.17, brightness 0.31 and frost off, using the existing effect-panel support.

## Capture, nesting and limits

Use one shared AetherglassBackdrop after the scene background and before the glass UI. Nested widgets sample that captured scene, then composite their own material over the parent; they do not recapture the parent's UI or multiply the parent's tint settings. Text and checkmarks stay separate sharp layers. The custom checkmark is procedural vector geometry; no external artwork is bundled.

Every live glass surface still pays its shader cost. Scroll clipping limits visible child draws, but this slice makes no performance-budget claim. Prefer the existing flat/diffusion-off options where appropriate. Only the installed Godot 4.8.dev6 Mono Compatibility environment is targeted by this review. Native interaction/render evidence is recorded separately from source/headless checks.

Current [native interaction and capture evidence](progress_theme_verification.md) qualifies this review on the installed Compatibility target.

## Capacity and energy gauge Theme

The energy readout remains an actual ProgressBar driven by AetherglassCapacity. The library defaults replace the opaque white appearance with two rounded translucent tinted StyleBoxFlat Resources. Configure **AetherglassCapacity → gauge_background** and **gauge_fill** in a host Theme to choose color, alpha, border and radius; assign the Theme to the capacity widget or an ancestor. These native styles remain separate from the shader material controls and sample no screen texture. Their translucency lets the panel beneath show through.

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

The material sidebar now uses AetherglassCheckBox and **AetherglassSlider** (native HSlider). Their native signals, keyboard behavior and live Resource callbacks remain intact; dropdowns, text fields and numeric editors keep their existing skins. Native white slider skins/icons are transparent, while separate mouse-ignoring glass track, value-fill and thumb surfaces supply the appearance. No shader is added. `shared_material` and `local_material` use the same precedence as other controls. The thumb uses the tested engine's 16 px geometry; a slider displays/edits a value, whereas the distinct AetherglassScrollBar still scrolls real content with a proportional thumb.

Theme type **AetherglassSlider** exposes colors `track_tint`, `fill_tint`, `thumb_tint`, `focus`; constants `track_opacity`, `fill_opacity`, `thumb_opacity` (percent) and `track_height` (pixels). These defaults live in the library Theme and can be overridden by a host Theme or explicit Control theme overrides. Native value/step/range/editable/tick behavior remains available. Geometry is qualified against the [pinned Slider implementation](https://github.com/godotengine/godot/blob/8898c2b3d/scene/gui/slider.cpp#L64); other engines need qualification.

AetherglassCheckBox exposes compact `content_padding` (2 px default), uses a themed `checkmark` color under **AetherglassCheckBox**, and dims its glass/tick when disabled. Slider hover/drag marks its thumb and keyboard focus outlines the control; disabled sliders retain a dimmed visible thumb and do not edit values.

```gdscript
var slider := AetherglassSlider.new()
slider.shared_material = shared
slider.min_value = 0.0
slider.max_value = 1.0
slider.step = 0.01
slider.value_changed.connect(func(value: float): shared.tint_strength = value)
add_child(slider)
```

The current caret-only effect brightness is **0.42**, raised from 0.31 because it was below the requested minimum. Purple/emerald cycling remains 0.17. Other material/global brightness values are unchanged; the nested warning button's normal brightness remains 0.31. Earlier capture records describe their earlier 0.31 caret configuration.

This source/theme pass was captured and exercised in the [completed native restyle pass](progress_theme_verification.md). The user's observed 36–37 FPS with glow/drift enabled and no obvious toggle difference is qualitative feedback, not a measured claim of zero effects overhead. Wizard QA is allowed to finish; this pass does not start or pause any other render work.
