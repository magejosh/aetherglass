# Examples and host data

[Overview](../README.md) · [Installation](getting_started.md) · [Customization](customizing.md) · [API](api.md)

## Run the supplied scenes

Open the repository's `project.godot` and let import finish. Run the project (F5) for the interactive example. To isolate a control, open a scene below and run the current scene (F6).

| Scene | What to inspect |
|---|---|
| `demo/light_study/demo.tscn` | Edge light, drifting frost, palette/speed controls, collapsible glass sidebar, FPS counter |
| `demo/sidebar/sidebar_demo.tscn` | Separate settings-sidebar use case using the guide's exact function |
| `demo/shader_gallery/shader_gallery.tscn` | Three standalone ShaderMaterials on stock ColorRects |
| `demo/demo.tscn` | Two host dictionaries, styles, palettes, thresholds, and sliders |
| `demo/panel_demo.tscn` | Background → shared backdrop → glass panel → sharp content |
| `demo/capacity_demo.tscn` | Cargo readout configured to 95/100 kg |

![Original interactive demo at inventory 45/50 kg and energy storage 24/80 kWh.](assets/screenshots/examples_initial.webp)

*The shipped scene starts with an inventory dictionary at 45/50 and a battery dictionary at 24/80. Inventory warns at 90%; energy warns at 75%.*

Move the inventory slider to `60` and the energy slider to `60`. The existing slider handlers update their respective dictionaries and call `set_capacity`. Inventory becomes over capacity at 60/50; energy becomes near capacity at 60/80.

![Same interactive demo after host updates: inventory 60/50 kg is over capacity; energy 60/80 kWh is near capacity.](assets/screenshots/examples_updated.webp)

*The captured run set the existing sliders' values, triggering their real `value_changed` handlers. Assertions checked both host dictionaries and both widget statuses.*

## Connect your own host

In your scene, name the widget `Capacity` and enable **Access as Unique Name** from its Scene tree context menu. Attach a script to its owning scene root; `%Capacity` then resolves that node. The standalone examples do not require this flag until you use the following host script.

```gdscript
extends CanvasLayer

@onready var capacity: AetherglassCapacity = %Capacity

func _ready() -> void:
    inventory_changed(45.0, 50.0)

func inventory_changed(weight: float, limit: float) -> void:
    capacity.set_capacity(weight, limit)
```

Call `inventory_changed` from your inventory system when its totals change. Another game can feed charge and battery capacity through the same method on a separate widget. Set its caption, units, threshold, and icon set independently. The widget does not fetch or calculate those values.

## Check status behavior

![Rendered capacity state gallery with amount and warning text for each state.](assets/screenshots/capacity_states.webp)

| Call, with threshold 0.9 | Status | Display |
|---|---|---|
| `set_capacity(0, 100)` | `normal` | Empty, valid capacity |
| `set_capacity(50, 100)` | `normal` | Available capacity |
| `set_capacity(95, 100)` | `near_full` | Near capacity |
| `set_capacity(100, 100)` | `full` | At capacity |
| `set_capacity(120, 100)` | `over_capacity` | Over capacity; gauge clamps visually |
| `set_capacity(95, 0)` | `unavailable` | Unavailable limit |

`get_ratio()` preserves a valid ratio above 1 and returns -1 for invalid input. `status_changed(status, ratio)` fires on status transitions, not every value update. A parent connecting in its `_ready()` should read `get_status()` for the initial state because its child has already completed `_ready()`. Use [the API contract](api.md) for invalid input rules and signal details.

The [effects walkthrough](effects.md) demonstrates the moving-background comparison and typed opt-in Resource. The original inventory/energy demo remains unchanged.

For practical uses and setup for every supplied class, preset and texture, use the [catalog](components.md). For Material/CanvasItem use without a widget, use [standalone shaders](shaders.md).

- `demo/showcase/showcase.tscn`: one material preview, real widgets, shared tint/effects and nested local warning.
- `demo/showcase/inspector_setup.tscn`: Inspector-authored shared/local `.tres` material setup.

See [widgets](widgets.md) for code examples.
