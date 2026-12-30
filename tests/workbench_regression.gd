extends "res://tests/suite.gd"
const Document = preload("res://demo/workbench/document.gd")
const Item = preload("res://demo/workbench/item.gd")
const Fields = preload("res://demo/workbench/fields.gd")
const Workbench = preload("res://demo/workbench/workbench.tscn")

func run() -> void:
    var doc := Document.new()
    var id := doc.layout_id
    var before := doc.inspect()
    var meta := doc.describe()
    check(meta.patterns.size() == 45 and meta.kinds.size() == 19 and doc.items.size() == 9, "Discover catalog and Relay")
    check(not doc.execute({"op": "set", "id": "Console", "props": {"name": "Oops", "base_opacity": 2}}).ok and doc.inspect() == before, "Out of range edit leaves selection, scene and revision unchanged")
    check(not doc.execute({"op": "set", "id": "Console", "props": {"parent": "Console"}}).ok, "Reject parent cycle")
    check(not doc.execute({"op": "set", "id": "Charge", "props": {"channel": "power", "response": "publish"}}).ok, "Reject invalid reaction for ProgressBar")
    check(doc.execute({"op": "set", "id": "Console", "props": {"name": "Station", "base_opacity": 0.35}}).ok and doc.items.Station.local_material.base_opacity == 0.35, "Scoped material and node rename")
    check(doc.properties("Charge").response == "value" and doc.execute({"op": "duplicate", "id": "Station"}).ok, "Renamed parent keeps nested links")
    check(doc.properties("Power2").response == "publish" and doc.items.Power2.get_parent().get_parent() == doc.items.Station2, "Duplicate reconnects copied descendants")
    doc.execute({"op": "set", "id": "Charge2", "props": {"parent": "", "name": "Spare", "x": 8, "y": 16, "anchor": "bottom_right", "base_opacity": 0.2, "intensity": 0.15}})
    var spare := doc.properties("Spare")
    check(spare.get("anchor") == "bottom_right" and spare.x == 8 and spare.y == 16 and spare.parent == "" and spare.response == "value", "Reparent and anchor preserve native rect and state")
    check(doc.properties("Charge").intensity != spare.intensity, "Local material edit does not bleed into original")
    doc.execute({"op": "canvas", "width": 768, "height": 512})
    check(doc.properties("Spare").x == 104 and doc.properties("Spare").y == 80, "Position follows the chosen parent edges")
    check(doc.execute({"op": "undo"}).ok and doc.properties("Spare").x == 8 and doc.properties("Spare").response == "value", "Undo restores authored coordinates and reaction")
    check(doc.execute({"op": "redo"}).ok and doc.properties("Spare").x == 104 and doc.layout_id == id, "Redo remains in the same document")
    doc.execute({"op": "remove", "id": "Station2"})
    check(not doc.items.has("Power2") and doc.items.has("Spare") and doc.draft.reactions.size() == 7, "Deleting a parent removes only its own nested state links")
    var component := doc.component("Spare").instantiate() as AetherglassLayout
    root.add_child(component)
    check(component.get_child_count() == 1 and component.set_state(&"power", 0.23) and component.get_node("Spare").value == 23 and component.get_node("Spare").size == component.size, "Component exports one branch with scoped state and uses its host capture")
    component.free()
    check(doc.execute({"op": "set", "id": "Offline", "props": {"response": "readout"}}).ok and doc.items.Offline.visible, "Removing conditional visibility restores normal label")
    var copied := doc.component("Station")
    check(doc.open_scene(copied) and doc.layout_id != id and doc.items.has("Charge") and not doc.items.has("Spare") and doc.previous.is_empty(), "Reopen component and invalidate old edit scope")
    check(doc.execute({"op": "copy", "id": "Station"}).ok and doc.inspect().copied == "Station", "Copy a whole branch without changing its source")
    doc.open_scene(Document.Relay)
    doc.execute({"op": "set", "id": "Power", "props": {"initial": 0.26}})
    check(doc.execute({"op": "paste"}).ok and doc.items.has("Station") and doc.items.has("Power2"), "Insert across layouts with unique IDs")
    check(doc.draft.initial_state.power == 0.26 and doc.properties("Power2").response == "publish" and doc.properties("Charge2").parent == "Station", "Reused components inherit host levels and retain their own links")
    var placed := doc.packed().instantiate() as AetherglassLayout
    root.add_child(placed)
    placed.get_node("Station/Content/Power2").value = 43
    check(placed.get_node("Console/Content/Charge").value == 43 and placed.get_node("Station/Content/Charge2").value == 43, "Pasted input updates both linked branches")
    placed.free()
    check(doc.execute({"op": "undo"}).ok and doc.items.size() == 9 and doc.draft.initial_state.power == 0.26, "One undo removes the inserted branch and retains the host edit")
    doc.execute({"op": "set", "id": "Console", "props": {"anchor": "stretch"}})
    var sized := doc.inspect()
    check(not doc.execute({"op": "canvas", "width": 64, "height": 64}).ok and doc.inspect() == sized, "Reject a resize that would invert the stretched panel")
    doc.execute({"op": "set", "id": "Heading", "props": {"anchor": "stretch"}})
    check(not doc.execute({"op": "set", "id": "Console", "props": {"width": 32}}).ok and doc.properties("Heading").width == 272, "Invalid parent resize also rolls back child geometry")
    var second := AetherglassReaction.new()
    second.target = doc.draft.get_path_to(doc.items.Charge)
    second.response = AetherglassReaction.Response.TINT
    second.channel = &"alert"
    doc.draft.reactions.append(second)
    doc.execute({"op": "set", "id": "Charge", "props": {"channel": "battery"}})
    doc.execute({"op": "set", "id": "Charge", "props": {"initial": 0.33}})
    check(doc.properties("Charge").channel == "battery" and doc.draft.initial_state.battery == 0.33 and doc.draft.reactions.back() == second, "Consecutive edits preserve the first Inspector link and all additional links")
    doc.execute({"op": "set", "id": "Repeat", "props": {"response": "publish", "channel": "play", "threshold": 0.0, "initial": 1.0}})
    var only := AetherglassMaterial.new()
    only.overlays.append(AetherglassVisualizer.new())
    doc.items.Charge.fill_material = only
    var copy_a := doc.packed().instantiate() as AetherglassLayout
    var copy_b := doc.packed().instantiate() as AetherglassLayout
    root.add_child(copy_a)
    root.add_child(copy_b)
    var tick: CheckBox = copy_a.get_node("Console/Content/Repeat")
    tick.button_pressed = false
    check(not tick.button_pressed and copy_a.get_state("play") == 0 and copy_b.get_state("play") == 1, "Zero-threshold publisher can turn off without self-feedback")
    var input_a: AetherglassVisualizerInput = copy_a.get_node("Console/Content/Charge").fill_material.get_visualizers()[0].input
    var input_b: AetherglassVisualizerInput = copy_b.get_node("Console/Content/Charge").fill_material.get_visualizers()[0].input
    check(input_a != input_b and input_a != only.overlays[0].input and Item.local(only).visualizer.input != only.overlays[0].input, "Independent overlay-only inputs in editor and runtime")
    copy_a.free()
    copy_b.free()
    doc.open_scene()
    check(doc.execute({"op": "canvas", "width": 64, "height": 64}).ok, "Resize empty canvas")
    for kind in Fields.KINDS:
        var result := doc.execute({"op": "add", "kind": kind})
        var props := doc.properties(doc.selected)
        check(result.ok and props.x < 64 and props.y < 64 and Item.kind(doc.items[doc.selected]) == kind, "Place " + kind + " within a small canvas")
    doc.open_scene(Document.Kit)
    var linked := doc.packed().instantiate() as AetherglassLayout
    check(linked.get_node("ScrollBar").scroll_target == linked.get_node("Scroll"), "Packed native scroll target retained")
    linked.free()
    doc.execute({"op": "remove", "id": "Scroll"})
    check(doc.items.ScrollBar.scroll_target == null and doc.execute({"op": "undo"}).ok and doc.items.ScrollBar.scroll_target == doc.items.Scroll, "Remove and undo restore native node links")
    var changes := {"font_color": "#56DCA3", "hover_only": true, "edge": true, "text": "Call"}
    doc.execute({"op": "set", "id": "Button", "props": changes})
    doc.execute({"op": "set", "id": "Input", "props": {"edge": true, "hover_only": true}})
    doc.execute({"op": "set", "id": "Slider", "props": {"response": "value", "channel": "energy", "initial": 0.2}})
    linked = doc.packed().instantiate()
    var actions := []
    linked.action.connect(func(name, amount): actions.append([name, amount]))
    root.add_child(linked)
    linked.set_state(&"energy", 0.6)
    check(actions.is_empty() and linked.get_node("Slider").value == 60, "Host changes do not echo as player input")
    check(linked.get_node("Input").interaction_target == linked.get_node("Input/Field"), "Hover lights follow the framed input")
    check(linked.get_node("Button").get_theme_color("font_color").is_equal_approx(Color("56DCA3")), "Authored button color survives ready")
    linked.free()
    var workbench = Workbench.instantiate()
    root.add_child(workbench)
    await frames()
    check(workbench.rendered is AetherglassLayout and workbench.document.selected == "Console" and workbench.get_node("%InspectorDock") is AetherglassMaterialPanel, "Workbench uses genuine glass and opens the editable Relay")
    var name_field: LineEdit = workbench.inspector.get_node("%NodeName")
    name_field.text = "Heading"
    name_field.text_submitted.emit(name_field.text)
    await frames()
    check(name_field.text == "Console" and workbench.document.selected == "Console", "Rejected duplicate name snaps back to the real selection")
    var layer := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.STARFIELD)
    var stack := AetherglassMaterial.new()
    stack.set_visualizers([layer, AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.VORONOI)])
    stack.overlays[0].blend = AetherglassVisualizer.Blend.SCREEN
    stack.overlays[0].gradient = AetherglassVisualizer.GradientMode.DRIFT
    stack.base_opacity = 1.0
    workbench.set_studio_material(stack)
    workbench.execute({"op": "studio", "id": "Charge"})
    workbench.execute({"op": "set", "id": "Charge", "layer": 2, "props": {"blend": "MULTIPLY"}})
    workbench.execute({"op": "set", "id": "Charge", "layer": 1, "props": {"intensity": 0.06}})
    await frames()
    var charge: AetherglassProgressBar = workbench.rendered.get_node("Console/Content/Charge")
    check(charge.fill_material.visualizer.intensity == 0.06 and charge.fill_material.base_opacity == 1.0 and charge.fill_material.overlays[0].blend == AetherglassVisualizer.Blend.MULTIPLY and charge.fill_material.overlays[0].gradient == AetherglassVisualizer.GradientMode.DRIFT, "Studio stack and changed blend reach the actual fill")
    check(layer.intensity != 0.06 and stack.overlays[0].blend == AetherglassVisualizer.Blend.SCREEN and charge.fill_material.visualizer.input != layer.input, "Studio resources and inputs remain isolated")
    workbench.execute({"op": "set", "id": "Charge", "props": {"enabled": false, "live": false}})
    workbench.inspector.get_node("%ResponseHeading").button_pressed = true
    workbench.inspector.get_node("%PatternHeading").button_pressed = true
    await frames()
    var menu: OptionButton = workbench.inspector._editors.response
    var choices := Fields.answers("progress")
    check(not charge.fill_material.visualizer.enabled and workbench.inspector._editors.enabled.is_visible_in_tree() and not workbench.inspector._editors.intensity.is_visible_in_tree() and not menu.is_item_disabled(choices.find("pattern")), "Muted first layer can be restored while the second layer still receives input")
    check(menu.is_item_disabled(choices.find("frost")) and menu.is_item_disabled(choices.find("edge_below")), "Flat material explains unavailable responses")
    workbench.execute({"op": "set", "id": "Charge", "props": {"enabled": true, "live": true, "base_opacity": 0.4}})
    await frames()
    check(charge.fill_material.visualizer.enabled and charge.fill_material.visualizer.intensity == 0.06 and not menu.is_item_disabled(choices.find("frost")), "Restoring first layer preserves settings and Live enables frost")
    var layers: OptionButton = workbench.inspector._editors.layer
    layers.select(1)
    layers.item_selected.emit(1)
    await frames()
    check(workbench.inspect().selected_layer == 2 and workbench.inspector._editors.blend.is_visible_in_tree() and workbench.document.properties("Charge").pattern == AetherglassVisualizer.Pattern.VORONOI, "Inspector layer selection is visible to the client and scoped to the second light")
    var mix: Dictionary = workbench.inspect()
    var update := {"op": "set", "id": "Charge", "props": {"intensity": 0.14, "mapping": "INVERT_LOW", "gradient_angle": 140}}
    check(not workbench.execute({"op":"set", "id":"Charge", "layer":3, "props":{"blend":"SCREEN"}}).ok and workbench.inspect() == mix, "Invalid slot leaves the stack untouched")
    check(workbench.execute(update).ok and charge.fill_material.visualizer.intensity == 0.06 and charge.fill_material.overlays[0].intensity == 0.14 and charge.fill_material.overlays[0].gradient_angle == 140 and charge.fill_material.overlays[0].mapping == AetherglassVisualizer.Mapping.INVERT_LOW, "Edits to the selected light preserve the first layer and reach the fill")
    var record: Dictionary = workbench.inspect().items.filter(func(entry): return entry.id == "Charge")[0]
    check(record.layers.size() == 2 and record.layers[1].intensity == 0.14 and record.layers[1].blend == "MULTIPLY", "Inspect exposes ordered layer parameters")
    check(workbench.execute({"op":"set", "id":"Charge", "props":{"pattern":-1}}).ok and charge.fill_material.overlays.is_empty() and charge.fill_material.visualizer.intensity == 0.06, "Remove a light without removing the stack")
    check(workbench.execute({"op":"undo"}).ok and workbench.document.selected_layer == 2 and workbench.document.properties("Charge").intensity == 0.14, "Undo restores material and layer selection")
    workbench.execute({"op": "state", "channel": "power", "value": 0.22})
    await frames()
    var snap: Dictionary = workbench.inspect()
    var ui := workbench.rendered as AetherglassLayout
    check(snap.preview and snap.levels.power == 0.22 and not ui.get_node("Console/Content/Online").visible and ui.get_node("Console/Content/Transmit").disabled, "Agent-visible state matches runtime responses")
    ui.get_node("Console/Content/Power").value = 91
    check(workbench.inspect().levels.power == 0.91 and workbench.get_node("%Percent").text == "91%" and ui.get_node("Console/Content/Charge").value == 91, "Human changes are readable by agents and the test slider")
    check(not workbench.execute({"op": "remove", "id": "Charge"}).ok and not workbench.execute({"op": "state", "channel": "unknown", "value": 0.1}).ok, "Preview cannot mutate the document or unknown channels")
    workbench.get_node("%Preview").button_pressed = false
    check(not workbench.document.preview and workbench.document.draft.initial_state.power == 0.72 and workbench.rendered.get_node("Console/Content/Power").value == 72, "Leaving preview discards test input")
    workbench.execute({"op": "set", "id": "Repeat", "props": {"response": "value", "channel": "power"}})
    workbench.execute({"op": "state", "channel": "power", "value": 0.86})
    var toggle: Dictionary = workbench.inspect().items.filter(func(entry): return entry.id == "Repeat")[0]
    check(toggle.shown.checked and not toggle.props.checked, "Live inspection distinguishes visible toggle from saved value")
    workbench.queue_free()
    await frames()
    finish("WORKBENCH REGRESSION")
