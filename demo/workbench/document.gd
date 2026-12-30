extends RefCounted
## A detached editable Godot scene. Previews use fresh instances, and history
## keeps packed scenes so ephemeral controls and test signals cannot be saved.
const Fields = preload("res://demo/workbench/fields.gd")
const Item = preload("res://demo/workbench/item.gd")
const Relay = preload("res://addons/aetherglass/examples/relay.tscn")
const Kit = preload("res://addons/aetherglass/examples/control_kit.tscn")
const LayoutTheme = preload("res://addons/aetherglass/themes/layout.tres")
const MAX_ITEMS := 96
const HISTORY := 40
const OPS = Fields.OPERATIONS

var draft: AetherglassLayout
var selected := ""
var selected_layer := 1
var revision := 0
var layout_id := ""
var preview := false
var levels := {}
var studio: AetherglassMaterial
var clipboard: PackedScene
var copied_id := ""
var fields := Fields.catalog()
var items := {}
var previous: Array[Dictionary] = []
var future: Array[Dictionary] = []
var _palette: AetherglassLayout
var _templates := {}

func _init() -> void:
    _palette = Kit.instantiate()
    for node in _palette.get_children():
        if node.has_meta("design_kind"): _templates[Item.kind(node)] = node
    open_scene(Relay)

func _notification(what: int) -> void:
    if what == NOTIFICATION_PREDELETE:
        if is_instance_valid(draft): draft.free()
        if is_instance_valid(_palette): _palette.free()

func describe() -> Dictionary:
    var types := {}
    for kind in Fields.KINDS:
        types[kind] = {"label": Fields.KINDS[kind], "properties": Fields.keys(kind), "responses": Fields.answers(kind)}
    return {
        "kinds": types, "fields": fields, "operations": OPS, "patterns": AetherglassVisualizer.Pattern,
        "max_items": MAX_ITEMS, "canvas": {"min": 64, "max": 8192}, "history": HISTORY,
        "usage": [
            "Read inspect first. Use the current layout_id and revision. IDs are unique identifiers up to 64 characters.",
            "add.id and add.props are optional. Set parent to a panel or scroll ID, or an empty string for the canvas.",
            "copy keeps a branch available across layouts. paste places it on the canvas. Existing channels keep their starting levels.",
            "Colors use #RRGGBB. studio copies the current Studio material. Inspect layers in back-to-front order.",
            "select and set accept an optional one-based layer. The current selection keeps its layer on set. blend is for layers 2 and 3 only. pattern -1 removes this layer.",
            "Use response and channel together. initial sets the saved channel value. state starts a temporary preview.",
            "Set preview enabled false before design edits. Save and export belong to the person using Workbench.",
        ],
        "example": {"op": "add", "kind": "progress", "id": "Energy", "props": {
            "x": 40, "y": 40, "value": 70, "response": "value", "channel": "energy", "initial": 0.7}},
    }

func inspect() -> Dictionary:
    var list := []
    for id: String in items:
        var record := {"id": id, "kind": Item.kind(items[id]), "props": properties(id)}
        if record.props.get("_layers", 0) > 0:
            record["layers"] = []
            for look in AetherglassReaction.appearance(items[id]).get_visualizers():
                record.layers.append(Item.read_layer(look))
        list.append(record)
    return {
        "layout_id": layout_id, "revision": revision, "selected": selected, "selected_layer": selected_layer,
        "items": list, "copied": copied_id,
        "width": draft.size.x, "height": draft.size.y, "preview": preview,
        "initial_state": draft.initial_state.duplicate(), "levels": levels.duplicate(),
        "undo": not previous.is_empty(), "redo": not future.is_empty(), "studio_available": studio != null,
    }

func _link(item: Control) -> AetherglassReaction:
    var path := draft.get_path_to(item)
    for rule in draft.reactions:
        if rule.target == path: return rule
    return null

func properties(id: String) -> Dictionary:
    if not items.has(id): return {}
    var item: Control = items[id]
    var result := Item.read(item, selected_layer if id == selected else 1)
    var rule := _link(item)
    var channel := String(rule.channel) if rule != null else "level"
    result.channel = channel
    result.response = String(AetherglassReaction.Response.find_key(rule.response)).to_lower() if rule != null else "none"
    result.threshold = rule.threshold if rule != null else 0.35
    result.initial = draft.initial_state.get(channel, 0.5)
    return result

func containers(item: Control, scroll_only := false) -> Array:
    var options := [""]
    for id: String in items:
        var other: Control = items[id]
        if item != null and (other == item or item.is_ancestor_of(other)): continue
        if other is ScrollContainer or (not scroll_only and Item.kind(other) == "panel"):
            options.append(id)
    return options

func _scan(node: Node, found: Dictionary) -> bool:
    for child in node.get_children():
        if child.has_meta("design_kind"):
            var id := String(child.name)
            if not child is Control or not Fields.valid_id(id) or found.has(id) or id == "Backdrop": return false
            if Item.kind(child) not in Fields.KINDS: return false
            if Item.kind(child) in ["scroll", "panel"] and not child.get_node_or_null("Content") is Control: return false
            if not node is AetherglassLayout and node.name != &"Content": return false
            found[id] = child
        if not _scan(child, found): return false
    return true

func _adopt(node: Node, selection := "") -> bool:
    var found := {}
    if not node is AetherglassLayout or not _scan(node, found) or found.size() > MAX_ITEMS:
        if is_instance_valid(node): node.free()
        return false
    for rule in node.reactions:
        if rule == null or not node.get_node_or_null(rule.target) is Control:
            node.free()
            return false
    if draft != null: draft.free()
    draft = node
    draft.scene_file_path = ""
    draft.designing = true
    items = found
    selected = selection if found.has(selection) else ("" if found.is_empty() else String(found.keys()[0]))
    selected_layer = 1
    preview = false
    levels.clear()
    return true

func open_scene(scene: PackedScene = null) -> bool:
    var node: Node
    if scene != null:
        node = scene.instantiate()
    else:
        var blank := AetherglassLayout.new()
        blank.name = "Layout"
        blank.size = Vector2(672, 448)
        blank.theme = LayoutTheme
        blank.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var capture := AetherglassBackdrop.new()
        capture.name = "Backdrop"
        blank.add_child(capture)
        capture.owner = blank
        node = blank
    if not _adopt(node): return false
    layout_id = Crypto.new().generate_random_bytes(8).hex_encode()
    revision += 1
    previous.clear()
    future.clear()
    return true

func packed() -> PackedScene:
    var scene := PackedScene.new()
    if scene.pack(draft) != OK: return null
    return scene

func _snapshot() -> Dictionary:
    return {"scene": packed(), "selected": selected, "layer": selected_layer}

func _restore(point: Dictionary) -> bool:
    if not _adopt(point.scene.instantiate(), point.selected): return false
    selected_layer = point.layer
    return true

func _remember(before: Dictionary) -> void:
    previous.append(before)
    if previous.size() > HISTORY: previous.pop_front()
    future.clear()

static func _error(message: String) -> Dictionary:
    return {"ok": false, "error": message}

func _done() -> Dictionary:
    revision += 1
    return {"ok": true, "id": selected, "revision": revision}

func execute(operation: Dictionary) -> Dictionary:
    var op: Variant = operation.get("op")
    if not op is String or op not in OPS: return _error("Unknown operation.")
    for field in operation:
        if field != "op" and field not in OPS[op]: return _error("Unexpected field for " + op + ".")
    for field in OPS[op]:
        if field == "layer": continue
        if op == "add" and field in ["id", "props"]: continue
        if not operation.has(field): return _error("Missing " + field + ".")
    if "id" in operation and not Fields.valid_id(operation.id): return _error("Use a valid node ID.")
    if "props" in operation and not operation.props is Dictionary: return _error("Supply named properties.")
    var id: String = operation.get("id", "")
    if op != "add" and id != "" and not items.has(id): return _error("Item no longer exists.")
    var layer := selected_layer if id == selected and op == "set" else 1
    if "layer" in operation:
        var n: Variant = operation.layer
        if typeof(n) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(n) or n != roundf(n) or n < 1 or n > 3:
            return _error("Choose a whole layer number from 1 to 3.")
        var material := AetherglassReaction.appearance(items[id])
        if material == null or n > material.get_visualizers().size():
            return _error("Choose an existing layer on this control.")
        layer = int(n)
    match op:
        "preview":
            if not operation.enabled is bool: return _error("Preview needs a boolean.")
            preview = operation.enabled
            levels = draft.initial_state.duplicate() if preview else {}
            return _done()
        "state":
            if not operation.channel is String or not draft.initial_state.has(operation.channel):
                return _error("Choose a channel used by a state response.")
            var message := Fields.validate(fields.initial, operation.value)
            if not message.is_empty(): return _error(message)
            if not preview: levels = draft.initial_state.duplicate()
            preview = true
            levels[operation.channel] = operation.value
            return _done()
        "select":
            selected = id
            selected_layer = layer
            return _done()
    if preview: return _error("Leave Preview to edit this layout.")
    if op == "copy":
        clipboard = component(id)
        if clipboard == null: return _error("Unable to copy this component.")
        copied_id = id
        return _done()
    if op in ["undo", "redo"]:
        var source := previous if op == "undo" else future
        var destination := future if op == "undo" else previous
        if source.is_empty(): return _error("No more edits to " + op + ".")
        var current := _snapshot()
        if not _restore(source.back()): return _error("Unable to restore the previous layout.")
        destination.append(current)
        source.pop_back()
        return _done()
    var before := _snapshot()
    var error := _edit(operation, layer)
    if not error.is_empty(): return _error(error)
    items.clear()
    if not _scan(draft, items) or items.size() > MAX_ITEMS:
        _restore(before)
        return _error("Invalid hierarchy or too many controls.")
    for child: Control in items.values():
        if not Item.rect(child).has_area():
            var message := "This would collapse %s. Enlarge its parent or change its anchors." % child.name
            _restore(before)
            return _error(message)
    if op == "set":
        var surface := AetherglassReaction.appearance(items[selected])
        selected_layer = mini(layer, maxi(surface.get_visualizers().size(), 1)) if surface != null else 1
    elif op != "canvas" and (selected != before.selected or op == "studio"):
        selected_layer = 1
    _remember(before)
    return _done()

func _edit(op: Dictionary, layer: int) -> String:
    match op.op:
        "paste":
            if clipboard == null: return "Copy a component first."
            return _insert(clipboard)
        "canvas":
            for value in [op.width, op.height]:
                if typeof(value) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(value) or value != roundf(value) or value < 64 or value > 8192:
                    return "Use whole dimensions from 64 to 8192 pixels."
            draft.size = Vector2(op.width, op.height)
            return ""
        "add":
            if not op.kind is String or not _templates.has(op.kind): return "Choose a kind from the palette."
            var id: String = op.get("id", _unique(String(_templates[op.kind].name), items))
            if id in items or id == "Backdrop": return "This name is already in use."
            var item := _templates[op.kind].duplicate(Node.DUPLICATE_SCRIPTS) as Control
            item.name = id
            if item is ScrollContainer:
                for row in item.get_node("Content").get_children(): row.free()
            if item is AetherglassScrollBar: item.scroll_target = null
            var changes: Dictionary = op.get("props", {}).duplicate()
            var message := _configure(item, changes, true)
            if not message.is_empty(): item.free()
            return message
    var control: Control = items[op.id]
    match op.op:
        "set":
            if op.props.is_empty(): return "Choose at least one property."
            return _configure(control, op.props, false, layer)
        "studio":
            var slot := AetherglassReaction.material_slot(control)
            if slot == &"": return "Select a control with a glass surface."
            if studio == null: return "Visit Visualizer Studio first."
            control.set(slot, Item.local(studio))
        "duplicate":
            return _insert(component(op.id), control)
        "remove":
            var links := _targets()
            var parent := Item.parent_id(control)
            for id in items:
                var other: Control = items[id]
                if other is AetherglassScrollBar and is_instance_valid(other.scroll_target):
                    if other.scroll_target == control or control.is_ancestor_of(other.scroll_target): other.scroll_target = null
            control.free()
            _retarget(links)
            selected = parent
            return ""
        "forward", "back":
            var parent := control.get_parent()
            var i := control.get_index() + (1 if op.op == "forward" else -1)
            if i < 0 or i >= parent.get_child_count() or not parent.get_child(i).has_meta("design_kind"):
                return "Already at the edge of this group."
            parent.move_child(control, i)
    selected = op.id
    return ""

func _validate(item: Control, changes: Dictionary, adding: bool, layer: int) -> String:
    var kind := Item.kind(item)
    var allowed := Fields.keys(kind)
    for key in changes:
        if not key is String or key not in allowed: return "Unsupported property for " + Fields.KINDS[kind] + "."
        var value: Variant = changes[key]
        if key in ["parent", "target"]:
            if not value is String or value not in containers(item, key == "target"): return "Choose a valid container for " + key + "."
            continue
        var message := Fields.validate(fields[key], value)
        if not message.is_empty(): return message
    if "name" in changes:
        if adding: return "Use id to name a new control."
        if changes.name == "Backdrop" or (changes.name in items and items[changes.name] != item):
            return "This name is already in use."
    if kind == "choice" and "text" in changes and changes.text.strip_edges().is_empty():
        return "A dropdown needs at least one choice."
    var props := Item.read(item, layer)
    if kind in Fields.VALUES and kind != "capacity" and "value" in changes:
        if changes.value > changes.get("maximum", props.maximum): return "Value exceeds the maximum."
    if kind in Fields.HAS_MATERIAL:
        var pattern: int = changes.get("pattern", props.pattern)
        for key in Fields.PATTERN:
            if key not in changes or key == "pattern": continue
            if pattern < 0: return "Choose a pattern first."
            if key == "blend" and layer == 1: return "Choose layer 2 or 3 to edit its blend."
            if key == "stack_limit" and props._layers < 2: return "Apply a layered material from Studio first."
    var prior := _link(item) if not adding else null
    var answer: String = changes.get("response", "none" if prior == null else String(AetherglassReaction.Response.find_key(prior.response)).to_lower())
    if answer not in Fields.answers(kind): return "Choose a compatible state response."
    if answer == "none" and ("channel" in changes or "threshold" in changes or "initial" in changes):
        return "Choose a state response before assigning a channel."
    if answer == "pattern" and props._layers <= 1 and changes.get("pattern", props.pattern) == -1:
        return "Pattern input needs an active pattern. Choose a pattern or change the response."
    return ""

func _configure(item: Control, changes: Dictionary, adding: bool, layer := 1) -> String:
    var message := _validate(item, changes, adding, layer)
    if not message.is_empty(): return message
    var prior := _link(item) if not adding else null
    var edit_rule := "response" in changes or "channel" in changes or "initial" in changes or "threshold" in changes
    var rule := prior
    if edit_rule:
        rule = prior.duplicate() as AetherglassReaction if prior != null else AetherglassReaction.new()
    var links := _targets(prior, rule)
    var box := Item.rect(item)
    box.size = Vector2(changes.get("width", box.size.x), changes.get("height", box.size.y))
    var parent: String = changes.get("parent", Item.parent_id(item))
    if adding or parent != Item.parent_id(item):
        var owner_node: Control = draft if parent == "" else items[parent]
        var container: Control = draft if parent == "" else owner_node.get_node("Content")
        if adding:
            box.position = Vector2.ONE * float(24 + (items.size() % 7) * 16)
        else:
            item.get_parent().remove_child(item)
            box.position = Vector2(16, 16)
        # Clamp a newly placed control into its group unless exact coordinates were specified.
        box.position = box.position.clamp(Vector2.ZERO, (Item.extent(owner_node) - box.size).max(Vector2.ZERO))
        _attach(container, item, draft)
    if "name" in changes: item.name = changes.name
    if "target" in changes: item.scroll_target = items.get(changes.target)
    box.position = Vector2(changes.get("x", box.position.x), changes.get("y", box.position.y))
    Item.position_at(item, box, changes.get("anchor", Item.anchor(item)))
    Item.write(item, changes, false, layer)
    if edit_rule:
        if changes.get("response") == "none":
            links.erase(rule)
        else:
            if "response" in changes: rule.response = AetherglassReaction.Response[changes.response.to_upper()]
            if "channel" in changes: rule.channel = changes.channel
            if "threshold" in changes: rule.threshold = changes.threshold
            var channel := String(rule.channel)
            var initial := draft.initial_state.duplicate()
            initial[channel] = float(changes.get("initial", initial.get(channel, 0.5)))
            draft.initial_state = initial
            links[rule] = item
        if prior != null and prior.response in [AetherglassReaction.Response.SHOW, AetherglassReaction.Response.WARN] and changes.get("response", "show") not in ["show", "warn"]:
            item.show()
    _retarget(links)
    selected = String(item.name)
    return ""

# Replace the edited rule in place. An Inspector-authored node can have several
# reactions and the Workbench always presents the first one for editing.
func _targets(prior: AetherglassReaction = null, replacement: AetherglassReaction = null) -> Dictionary:
    var links := {}
    for rule in draft.reactions:
        links[replacement if rule == prior else rule] = draft.get_node_or_null(rule.target)
    return links

func _retarget(links: Dictionary) -> void:
    var reactions: Array[AetherglassReaction] = []
    var initial: Dictionary[String, float] = {}
    for source: AetherglassReaction in links:
        var item: Variant = links[source]
        if not is_instance_valid(item) or not draft.is_ancestor_of(item): continue
        var path := draft.get_path_to(item)
        var rule := source
        if path != source.target:
            rule = source.duplicate()
            rule.target = path
        reactions.append(rule)
        var channel := String(rule.channel)
        if draft.initial_state.has(channel): initial[channel] = draft.initial_state[channel]
    draft.reactions = reactions
    draft.initial_state = initial

static func _own(node: Node, owner_node: Node) -> void:
    node.owner = owner_node
    for child in node.get_children(): _own(child, owner_node)

static func _attach(parent: Node, item: Node, owner_node: Node) -> void:
    if item.owner != null: _own(item, null)
    parent.add_child(item)
    _own(item, owner_node)

static func _unique(base: String, used: Dictionary) -> String:
    if not used.has(base): return base
    base = base.left(59)
    var i := 2
    while used.has(base + str(i)): i += 1
    return base + str(i)

func use_component(scene: PackedScene) -> bool:
    if scene == null: return false
    var state := scene.get_state()
    if state.get_node_count() < 2 or state.get_node_type(0) != &"Control": return false
    copied_id = String(state.get_node_name(1))
    clipboard = scene
    return true

func _insert(scene: PackedScene, original: Control = null) -> String:
    if scene == null: return "Could not copy this selection."
    var root := scene.instantiate()
    var branch := {}
    if not root is AetherglassLayout or root.get_child_count() != 1 or not _scan(root, branch) or branch.is_empty():
        if is_instance_valid(root): root.free()
        return "Choose a single exported component."
    if branch.size() + items.size() > MAX_ITEMS:
        root.free()
        return "The component would exceed this layout's control limit."
    var copy := root.get_child(0) as Control
    # Resolve links before renaming. Imported branches join existing channels
    # intentionally, so they never overwrite the host's starting levels.
    var links := _targets()
    for rule in root.reactions:
        if rule == null or not root.get_node_or_null(rule.target) is Control:
            root.free()
            return "A component link has lost its target."
        links[rule.duplicate()] = root.get_node(rule.target)
    var initial := draft.initial_state.duplicate()
    initial.merge(root.initial_state)
    draft.initial_state = initial
    var used := items.duplicate()
    used.merge(branch)
    for id: String in branch:
        var child: Control = branch[id]
        if original != null and child is AetherglassScrollBar and child.scroll_target == null:
            child.scroll_target = items[id].scroll_target
        if items.has(id):
            var unique := _unique(id, used)
            child.name = unique
            used[unique] = child
    var parent: Node = original.get_parent() if original != null else draft
    var box := Item.rect(original) if original != null else Rect2(Vector2.ZERO, root.size)
    var extent := Item.parent_extent(original) if original != null else draft.size
    box.position = (box.position + Vector2(16, 16)).min((extent - box.size).max(Vector2.ZERO))
    root.remove_child(copy)
    _attach(parent, copy, draft)
    Item.position_at(copy, box, Item.anchor(original) if original != null else "top_left")
    root.free()
    _retarget(links)
    selected = String(copy.name)
    return ""

func component(id: String) -> PackedScene:
    if not items.has(id): return null
    var item: Control = items[id]
    var root := packed().instantiate() as AetherglassLayout
    var copy := root.get_node(draft.get_path_to(item)) as Control
    var rules: Array[AetherglassReaction] = []
    var initial: Dictionary[String, float] = {}
    for rule in root.reactions:
        var target := root.get_node_or_null(rule.target)
        if target != copy and not copy.is_ancestor_of(target): continue
        var relative := NodePath(String(copy.name)) if copy == target else NodePath(String(copy.name) + "/" + String(copy.get_path_to(target)))
        var local := rule.duplicate() as AetherglassReaction
        local.target = relative
        rules.append(local)
        var channel := String(rule.channel)
        if root.initial_state.has(channel): initial[channel] = root.initial_state[channel]
    for original: Control in items.values():
        if original is AetherglassScrollBar and (original == item or item.is_ancestor_of(original)):
            var bar := root.get_node(draft.get_path_to(original)) as AetherglassScrollBar
            if is_instance_valid(bar.scroll_target) and not copy.is_ancestor_of(bar.scroll_target):
                bar.scroll_target = null
    copy.get_parent().remove_child(copy)
    # A component joins its host's shared glass capture.
    for child in root.get_children(): child.free()
    root.reactions = rules
    root.initial_state = initial
    root.name = id + "Component"
    root.size = Item.rect(item).size
    _attach(root, copy, root)
    Item.position_at(copy, Rect2(Vector2.ZERO, root.size), "stretch")
    var scene := PackedScene.new()
    var status := scene.pack(root)
    root.free()
    return scene if status == OK else null
