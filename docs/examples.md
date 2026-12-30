# Examples and host data

[Overview](../README.md) · [Installation](getting_started.md) · [Customization](customizing.md) · [API](api.md)

## Run the supplied scenes

Open the repository's `project.godot` and let import finish. Run the project (F5) for the widget showcase. Choose **Game meters** for event-driven examples or **Visualizer Studio** to design a material. To isolate a control, open a scene below and run the current scene (F6).

| Scene | What to inspect |
|---|---|
| [addons/aetherglass/examples/first_meter.tscn](../addons/aetherglass/examples/first_meter.tscn) | [One editable card and progress bar](getting_started.md#open-a-complete-panel-and-bar), also in the portable ZIP |
| [addons/aetherglass/examples/relay.tscn](../addons/aetherglass/examples/relay.tscn) | A shared signal drives the fill, safety switch, status and edge light. Try the slider below 35% |
| [addons/aetherglass/examples/control_kit.tscn](../addons/aetherglass/examples/control_kit.tscn) | Native controls, input frames, a scroll pair, warning stack and the palette templates |
| [demo/workbench/workbench.tscn](../demo/workbench/workbench.tscn) | [Design and export layouts](workbench.md) or [create them from a script](workbench.md#build-without-an-open-window) |
| [demo/showcase/showcase.tscn](../demo/showcase/showcase.tscn) | Shared tint, controls, native scrolling and a nested local warning |
| [demo/showcase/meters.tscn](../demo/showcase/meters.tscn) | [Four material fills](widgets.md#material-fills), editable starting values, button actions and event bindings |
| [demo/showcase/inspector_setup.tscn](../demo/showcase/inspector_setup.tscn) | Inspector-authored shared and local materials |
| [demo/visualizers/gallery.tscn](../demo/visualizers/gallery.tscn) | [Panel and bar previews, 45 patterns, base and glass settings, saved variants and a custom meter](visualizers.md) |
| [demo/light_study/demo.tscn](../demo/light_study/demo.tscn) | Edge light, drifting frost, palette/speed controls, collapsible glass sidebar, FPS counter |
| [demo/sidebar/sidebar_demo.tscn](../demo/sidebar/sidebar_demo.tscn) | Separate settings-sidebar use case using the guide's exact function |
| [demo/shader_gallery/shader_gallery.tscn](../demo/shader_gallery/shader_gallery.tscn) | Three standalone ShaderMaterials on stock ColorRects |
| [demo/demo.tscn](../demo/demo.tscn) | Two host dictionaries, styles, palettes, thresholds, and sliders |
| [demo/panel_demo.tscn](../demo/panel_demo.tscn) | Background → shared backdrop → glass panel → sharp content |
| [demo/capacity_demo.tscn](../demo/capacity_demo.tscn) | Cargo readout configured to 95/100 kg |

### Start with a meter

Use the [short shield script](../README.md#install-and-build-your-first-meter) on a copy of **FirstMeter**. For low-health lighting, independent base color and a pulse on impact, use the [full signal example](../addons/aetherglass/README.md#material-fills). The [four-meter example](../demo/showcase/meters.gd) shows one way to separate state changes from visual responses. For an optional audio source use [the bus setup](visualizers.md#optional-host-audio).

### Try the inventory and energy demo

Open [demo.tscn](../demo/demo.tscn) for this example.

![Original interactive demo at inventory 45/50 kg and energy storage 24/80 kWh.](assets/screenshots/examples_initial.webp)

*The shipped scene starts with an inventory dictionary at 45/50 and a battery dictionary at 24/80. Inventory warns at 90%; energy warns at 75%.*

Move the inventory slider to `60` and the energy slider to `60`. The existing slider handlers update their respective dictionaries and call `set_capacity`. Inventory becomes over capacity at 60/50; energy becomes near capacity at 60/80.

![Same interactive demo after host updates: inventory 60/50 kg is over capacity; energy 60/80 kWh is near capacity.](assets/screenshots/examples_updated.webp)

*The captured run set the existing sliders' values, triggering their real `value_changed` handlers. Assertions checked both host dictionaries and both widget statuses.*

## Connect your own host

In your scene, name the widget `Capacity` and enable **Access as Unique Name** from its Scene tree context menu. Attach a script to its owning CanvasLayer root. `%Capacity` then resolves that node. The standalone examples do not require this flag until you use the following host script.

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

The [effects walkthrough](effects.md) demonstrates the moving-background comparison and typed opt-in Resource. The [widget guide](widgets.md) covers sliders, buttons and scrollbar binding.

For practical uses and setup for every supplied class, preset and texture, use the [catalog](components.md). For Material/CanvasItem use without a widget, use [standalone shaders](shaders.md).
