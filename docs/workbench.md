# Designer Workbench

[Launch on Windows](../Try_Aetherglass_Showcase.cmd) · [Godot scene](../demo/workbench/workbench.tscn) · [Layout API](api.md#aetherglasslayout) · [Agent skill](../skills/aetherglass/SKILL.md)

Run the source project with **F5** and open **Designer Workbench** from Widget Showcase or Visualizer Studio. A game using an exported layout only needs the matching [runtime add-on](../INSTALL.md).

![Editing the Beacon relay in Designer Workbench with the layer tree, live canvas and material inspector.](assets/screenshots/workbench.webp)

## Start with a working control

The [beacon relay](../addons/aetherglass/examples/relay.tscn) opens with power at 72%. In **Preview layout**, lower **Transmission power** below 35%. The gauge follows, the rim lights up, **Low power** replaces the online status and **Transmit** disables. Raise power and press **Transmit** to see its action. **Edit layout** restores the authored starting values.

Choose **Open → Control kit** to explore input fields, a status pill, a percentage readout, an icon button, a warning stack and a linked scrollbar. These [native nodes](../addons/aetherglass/examples/control_kit.tscn) also supply the palette. Edit either example directly in Godot with F6. Use your own copy for changes.

## Compose a layout

1. Choose **New** and set the **Canvas** width and height in pixels. Workbench fits the entire design on screen. The percentage is the preview scale. It does not resize exported content.
2. Add a panel. Drag a button or meter from the palette onto the panel, or use **More controls** and **Layout → Inside** to choose a parent. To ungroup a child, choose **Canvas**. A scroll area has a separate scrollable height. Give a scrollbar a **Scroll area** target to link it.
3. Select a control on the canvas or in **Layers**. Drag its body to move it or the lower-right handle to resize. Hold Alt to bypass **Snap 8**. With the canvas focused, arrow keys move one pixel and Shift moves eight. **Align** works within the parent. **Back** and **Forward** change sibling draw order. **Duplicate** copies a branch and its links.
4. Under **Layout**, set exact coordinates and choose how the item follows its parent. **Center** keeps the current displacement from center. **Stretch** preserves all four margins. **Wide top** and **Wide bottom** preserve horizontal margins. Godot controls can grow to fit their native minimum sizes.
5. Use **Content** to edit labels, ranges and hints. Leave a multiline field or press Ctrl+Enter to commit. Give choices and warning messages one line each. Controls have unique node names. These names also identify their actions. Renaming or moving a branch updates its links.

To move a design between layouts, choose **Reuse → Copy selection**, save your work, open the destination and choose **Reuse → Paste**. Ctrl+C and Ctrl+V work outside text fields. The copied branch lands on the canvas with its children and state links. Colliding names get numeric suffixes. Matching channels share the destination's starting level. Change the channel if the copy should react independently. A single **Undo** removes the whole insertion.

## Style and behavior

**Material** applies to the selected surface or a meter's fill. **Base opacity** controls the backing. **Frost** diffuses detail in the live backdrop. Keep the backing transparent to see the world, or raise it to hold a resource color under the pattern. For a menu button, turn on **Edge light** and **On hover**, then test focus and press in Preview. Use **Flat glass** by switching off **Live glass** when the scene needs no screen sampling.

**Pattern** selects one of 45 algorithms. Try a low intensity before raising it. To mix up to three lights, visit [Visualizer Studio](visualizers.md#mix-patterns), build the stack and return via **Designer Workbench**. Select a target and press **Use Studio look**. The material, including its backing and ordered layers, is copied. Changes stay local.

For a mix, open **Pattern → Edit layer**. Tune one layer’s colors, intensity, scale, speed, input, quality and gradient. Lower **Aspect** to spread centered patterns across wide meters. Full-width patterns and Economy use automatic sizing. **Blend** appears on layers 2 and 3 because each combines with the light below it. **Stack limit** applies to the whole mix. Clear **Layer on** to mute one light without losing its settings. Choose **Remove layer** to delete it. **Undo** restores the mix and the selected layer.

For game data, choose **State response** and give the control a channel such as `power`. The starting level belongs to the channel and affects every connected control. A slider, number input or check box can **Drive channel**. Link a second control to **Follow value**, **Read percent**, **Light below** or **Enable above**. **Test state** also accepts temporary input. **Show above** and **Enable above** include the threshold. **Show below** and **Light below** exclude it. **Pattern input** sends the same normalized value to every layer, including an impulse for Event mapping. A valid pattern is required.

**Pattern input** needs at least one enabled layer in Full or Economy quality with nonzero intensity and sensitivity. **Frost** and **Light below** need live glass. The response menu explains unavailable choices. Switching to flat glass preserves existing links for when you turn live glass back on.

Workbench edits the first response on each control. In the Godot Inspector, open **Reactions** on the exported root to inspect targets, add independent responses or adjust their thresholds. Use [effect bindings](../addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) for other material properties, direct signals and custom shader uniforms. The add-on never reads game state on its own.

## Save a scene and use it in a game

- **Save** writes a new editable `.tscn` under `user://workbench/layouts/`. Use **Open** to reopen a version. **Folder** opens the parent directory. Saving an existing name adds a number. Save before closing the application.
- **Export → Full layout** writes the complete scene to `user://workbench/exports/`. A new layout includes one shared backdrop. The Workbench landscape stays behind in the designer.
- **Export → Selected component** saves the selected subtree under `user://workbench/exports/components/`. Its origin is reset to zero and its size matches the selected control. Its children and their local links stay together. A scroll target outside the branch is cleared. Insert it later from **Reuse → Insert exported component**. In a game, place the component after the host’s shared backdrop, or use flat glass.
- Copy an exported scene into your game beside the matching [add-on](../INSTALL.md), keeping `res://addons/aetherglass/` intact. Instance the scene under your own Control. Its layout root provides the same API for either export. Keep one shared capture per glass group. If you already have one, remove the redundant Backdrop in the copied layout.

For the relay, instance the scene as **Relay**. Add this to its parent. Connect your own battery or resource signal to `on_power_changed`.

```gdscript
extends Control

@onready var relay: AetherglassLayout = $Relay

func _ready() -> void:
    relay.action.connect(on_action)
    on_power_changed(42.0, 100.0)

func on_power_changed(amount: float, maximum: float) -> void:
    if maximum > 0.0:
        relay.set_state(&"power", amount / maximum)

func on_action(control: StringName, value: Variant) -> void:
    if control == &"Transmit" and value == true:
        print("Transmission requested")
```

An exported **Charge** alone accepts the same `set_state(&"power", level)` call. Authorize game actions in your host code even if a button is disabled in the UI. Game-side changes to a follower do not emit a new user action through the layout.

## Query and edit from an agent

Install the [first-party skill](../skills/aetherglass/SKILL.md) with its scripts. The skill uses Python 3.10 or later, with no external packages. The source project supplies the Workbench and offline editor. The portable runtime needs neither Python nor a running designer.

Enable **Live edits** in the visible Workbench. From the project root on Windows, inspect the installed controls, then check the project path and session ID against the ID shown in the workspace. Use one local session at a time for this example.

```powershell
$cli = 'skills/aetherglass/scripts/aetherglass.py'
python -B $cli catalog --project . --class AetherglassLayout
python -B $cli sessions
$session = Read-Host 'Workbench session ID'
python -B $cli describe $session
$doc = python -B $cli inspect $session | ConvertFrom-Json
$doc.items | Select-Object id, kind
```

For a fresh beacon layout in edit mode, change just the panel's solid backing. The canvas, tree and Inspector in the open app reflect the edit. **Undo** restores the previous settings.

```powershell
$edit = '{"op":"set","id":"Console","props":{"base_color":"#087C70","base_opacity":0.86}}'
$edit | python -B $cli apply $session --layout $doc.layout_id --revision $doc.revision --op -
python -B $cli inspect $session
```

Each successful edit advances the revision. Opening another layout changes its ID. Read again after a conflict or timeout. Inspect returns the selection, authored item properties and preview levels. Preview also reports displayed values and the most recent action.

For a layered target, read the item's `layers` array in draw order. The optional `layer` field on `select` and `set` is **one-based**. For example, after applying the quiet mix to Charge, this operation changes only its third light.

```json
{"op":"set","id":"Charge","layer":3,"props":{"intensity":0.04,"blend":"SCREEN","gradient":"LINEAR","gradient_angle":120}}
```

If you omit `layer` on a `set`, the selected item keeps its current layer. A different target starts at layer 1. The reply to `inspect` includes `selected_layer`. File operations and script execution are unavailable over the local session. Disable **Live edits** or leave Workbench to revoke it. Keep it off on untrusted machines. Processes with access to this account's live folder can issue edits while it is enabled.

## Build without an open window

Use [tools/design.gd](../tools/design.gd) in the imported source project. Set `GODOT` to the full path of your Godot console executable or assign that path directly to `$godot` below. The [water example](../demo/workbench/water.json) is a list of the same design operations. The result is an editable Godot scene. Choose new output names on each run.

```powershell
$godot = $env:GODOT
& $godot --headless --path . --script res://tools/design.gd -- --describe
& $godot --headless --path . --script res://tools/design.gd -- --ops res://demo/workbench/water.json --output res://Water.tscn
& $godot --headless --path . --script res://tools/design.gd -- --input res://Water.tscn --component Water --output res://Gauge.tscn
'[{"op":"paste"}]' | Out-File -FilePath Paste.json -Encoding ascii -NoClobber
& $godot --headless --path . --script res://tools/design.gd -- --reuse res://Gauge.tscn --ops res://Paste.json --output res://Reused.tscn
```

Use `--input` with a trusted Workbench scene. Omit `--ops` and `--output` to read its current design. A trusted `--studio` material supplies the `studio` operation. Use `--reuse` with a trusted component to make it available to `paste`. If you assign your own resources or shaders, include their dependencies in the game. Use **Preview layout** or a game for interactive input, and choose a named channel under **Test state** for temporary changes.

The designer edits Workbench scenes with unique IDs and tagged Controls. Use the Godot editor to integrate a layout into an arbitrary existing scene. Canvas dimensions range from 64 to 8192 pixels. One layout can contain 96 design items and keeps the last 40 design changes in memory. Large live surfaces and many layers can be costly. Use flat glass, Economy, Still or fewer patterns when profiling a crowded HUD.
