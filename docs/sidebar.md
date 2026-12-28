# Reusable right-hand glass sidebar

[Catalog](components.md) · [Setup](getting_started.md) · [API](api.md) · [Effects example](effects.md)

![Expanded sidebar with material controls on original AetherglassPanel glass and a corner FPS label.](assets/screenshots/sidebar_expanded.webp)

## Try it

Run `demo/light_study/demo.tscn`. Use the arrow at the upper right of Material controls. Collapse moves the visible glass into a narrow right-hand rail. Click the reverse arrow to reopen; colors, numeric values, flags and material state remain intact.

![Collapsed rail with its reopen button; the material preview remains visible and continues with its existing settings.](assets/screenshots/sidebar_collapsed.webp)

Checkboxes update immediately. Numeric intensity boxes retain native SpinBox Enter submission. Sliders update live. There is no added debounce, Apply button, animation transition or saving policy. The demo's FPS text reads Godot's frame-rate average; startup may initially show zero. It is not an isolated GPU benchmark or proof of a target-device budget.

## Add a sidebar to another game

Use the [shared backdrop setup](getting_started.md) for live glass and assign the default Theme to your Control UI root. This code belongs on that root. The example sets a fixed rectangle; anchors/resizing belong to your host layout.

```gdscript
func add_settings_sidebar() -> AetherglassSidebar:
    var sidebar := AetherglassSidebar.new()
    sidebar.heading = "Audio settings"
    sidebar.position = Vector2(624, 20)
    sidebar.size = Vector2(320, 360)
    add_child(sidebar)

    var volume := HSlider.new()
    volume.min_value = 0.0
    volume.max_value = 1.0
    volume.step = 0.01
    volume.value = 0.8
    sidebar.get_content_container().add_child(volume)
    # Connect value_changed to your own audio/settings model.
    return sidebar
```

The runnable `demo/sidebar/sidebar_demo.tscn` uses this exact setup function for a separate audio-settings use case. It demonstrates UI presentation only; connect the slider to your own settings model.

The underlying box uses the original AetherglassPanel, so **Glass Style** works the same way as other panels. A duplicated flat style lets an all-flat menu omit screen capture. A live sidebar still needs capture even if every other panel is flat. Use `heading` for a filters/debug/settings title, and connect `collapsed_changed` if your host wants to react to visibility changes.

## Configuration

| Property/API | Default | Purpose |
|---|---|---|
| heading | Controls | Header text, translated and clipped to leave toggle space |
| collapsed | false | Hide/show the retained content body |
| collapsed_width | 52 px | Rail width; minimum 44 px for the 36 px toggle and inset |
| glass_style | null | Original panel's Frost fallback; assign a saved style for customization |
| Control position/size | host-defined | Full expanded overlay rectangle; use a width of at least 44 px |
| get_content_container() | VBoxContainer | Add ordinary controls before or after tree entry |
| toggle() | — | Reverse collapsed state |
| collapsed_changed(bool) | transition signal | Emits after ready only when the state changes |

Collapse is instant and reversible. It preserves the right edge and the outer Control's expanded rectangle; neighboring panels do not reflow. The invisible part ignores pointer input at the sidebar root. The rail and button remain active. Content is built in code in this version; adding arbitrary direct editor children is not an automatic content-slot operation. The library creates no host settings model or persistence layer.

## Layered edge-lit toggle

The toggle keeps a 36×36 keyboard-focusable Button. A mouse-ignoring AetherglassEffectPanel draws behind its arrow, using the shared scene capture for live glass. The arrow switches to the flat shader with the body and resumes its independent effects when live glass returns. Normal Button fill is transparent, hover/press adds a light wash, and focus retains an outline. `toggle_effects` optionally supplies a separate AetherglassEffectStyle. Its motion is independent from the main material preview.

The light-study demo sets edge light on, frost drift off, smooth palette cycling, `cycle_speed = 0.17` and `brightness = 0.31`. Its chosen colors are **#B9A0F7** purple and **#087F5B** deep emerald. These hex values are implementation choices for review, not exact user-specified colors. The default reusable sidebar has no optional toggle animation unless a host assigns this Resource.
