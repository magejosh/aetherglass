extends Control
signal widgets_requested
signal studio_requested

const Document = preload("res://demo/workbench/document.gd")
const Item = preload("res://demo/workbench/item.gd")
const Fields = preload("res://demo/workbench/fields.gd")
const Live = preload("res://demo/workbench/live.gd")
const ROOT := "user://workbench/"
const LAYOUTS := ROOT + "layouts/"
const EXPORTS := ROOT + "exports/"
const COMPONENTS := EXPORTS + "components/"
const EDIT_ACTIONS := ["undo", "redo", "duplicate", "remove", "back", "forward", "studio"]
const ALIGNMENTS := ["Left", "Center horizontally", "Right", "Top", "Center vertically", "Bottom", "Center both"]

@export var starting_layout: PackedScene = Document.Relay
@export_range(1, 1.5, 0.05) var max_zoom := 1.25
@onready var inspector = %Inspector
@onready var canvas = %Canvas
@onready var _tools: Array[Button] = [%Add0, %Add1, %Add2, %Add3, %Add4, %Add5]
@onready var _level: AetherglassSlider = %Level
@onready var _tree: Tree = %Layers
@onready var _edit_hint: String = %Guidance.text
var document := Document.new()
var live := Live.new()
var rendered: AetherglassLayout
var _dirty := false
var _syncing := false
var _pending := ""
var _branch := {}
var _channel := ""
var _more := []
var _files := []
var _last_action := {}
var _previewing := ""
var _binding_scheduled := false

func _ready() -> void:
    if starting_layout != Document.Relay: document.open_scene(starting_layout)
    %Widgets.pressed.connect(_navigate.bind(false))
    %Studio.pressed.connect(_navigate.bind(true))
    %New.pressed.connect(_request_open.bind(""))
    %Open.about_to_popup.connect(_open_menu)
    %Open.get_popup().id_pressed.connect(func(index: int): _request_open(_files[index]))
    %Save.pressed.connect(_save.bind(false, false))
    %Folder.pressed.connect(_folder)
    %Export.get_popup().add_item("Full layout", 0)
    %Export.get_popup().add_item("Selected component", 1)
    %Export.get_popup().id_pressed.connect(func(index: int): _save(true, index == 1))
    %Reuse.about_to_popup.connect(_reuse_menu)
    %Reuse.get_popup().id_pressed.connect(_reuse)
    %Discard.confirmed.connect(_open_pending)
    %Preview.toggled.connect(_preview)
    %Live.toggled.connect(live.set_enabled)
    live.changed.connect(_session)
    live.applied.connect(_status)
    add_child(live)
    _session()
    _setup_design_tools()
    inspector.edit_requested.connect(_edit)
    inspector.layer_requested.connect(func(layer: int): execute({"op": "select", "id": document.selected, "layer": layer}))
    inspector.preview_requested.connect(_temporary)
    inspector.studio_requested.connect(_command.bind("studio"))
    %Channel.item_selected.connect(_choose_channel)
    _level.value_changed.connect(_drive)
    visibility_changed.connect(_visibility)
    _refresh(true)

func _setup_design_tools() -> void:
    _more = Fields.KINDS.keys()
    for button in _tools:
        _more.erase(button.kind)
        button.pressed.connect(_add.bind(button.kind))
    var menu: PopupMenu = %More.get_popup()
    for i in _more.size(): menu.add_item(Fields.KINDS[_more[i]], i)
    menu.id_pressed.connect(func(i: int): _add(_more[i]))
    for i in ALIGNMENTS.size(): %Align.get_popup().add_item(ALIGNMENTS[i], i)
    %Align.get_popup().id_pressed.connect(_align)
    for op in EDIT_ACTIONS:
        if op != "studio": get_node("%" + op.capitalize()).pressed.connect(_command.bind(op))
    _tree.item_selected.connect(_choose_item)
    %CanvasWidth.value_changed.connect(_resize_board)
    %CanvasHeight.value_changed.connect(_resize_board)
    %Snap.toggled.connect(func(value: bool): canvas.snap = value)
    canvas.snap = %Snap.button_pressed
    canvas.requested.connect(execute)
    canvas.dropped.connect(_add)
    %Stage.resized.connect(_fit)

func set_studio_material(material: AetherglassMaterial) -> void:
    document.studio = material
    if is_node_ready(): _bind_inspector()

func focus_workspace() -> void:
    if not document.preview: canvas.grab_focus()
    else: %Preview.grab_focus()
    _fit()

func _navigate(studio: bool) -> void:
    inspector.commit_pending()
    var destination := studio_requested if studio else widgets_requested
    if not destination.get_connections().is_empty():
        destination.emit()
        return
    var tree := get_tree()
    # F6 runs this workspace without its usual parent. Keep the open
    # document when starting from this scene, too.
    var showcase := load("res://demo/showcase/showcase.tscn") as PackedScene
    var shell := showcase.instantiate()
    tree.root.add_child(shell)
    tree.current_scene = shell
    reparent(shell, false)
    shell._workbench = self
    widgets_requested.connect(shell.show_widgets)
    studio_requested.connect(shell.show_studio)
    if studio: shell.show_studio()
    else: shell.show_widgets()

func _visibility() -> void:
    if not is_visible_in_tree():
        canvas.cancel()
        _tree.release_focus()
    elif is_node_ready():
        _fit()

func _session() -> void:
    var previous: bool = not %Session.text.is_empty()
    var active := not live.session_id.is_empty()
    %Live.set_pressed_no_signal(active)
    %Session.text = "Session   " + live.session_id if active else ""
    %Session.tooltip_text = live.folder()
    if not live.error.is_empty(): _status(live.error, true)
    elif active: _status("Live edits on this layout are enabled until you leave Workbench.")
    elif previous: _status("Live edits are off. This session has ended.")

func describe() -> Dictionary:
    return document.describe()

func _local_edit_in_progress() -> bool:
    var focus := get_viewport().gui_get_focus_owner()
    if focus is LineEdit or focus is TextEdit or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): return true
    if inspector.has_open_editor() or %Discard.visible or get_viewport().gui_is_dragging(): return true
    for menu in [%Open, %Export, %More, %Reuse, %Align, %Channel]:
        if menu.get_popup().visible: return true
    return false

func inspect() -> Dictionary:
    var snapshot := document.inspect()
    snapshot["editing"] = _local_edit_in_progress()
    snapshot["action"] = _last_action
    if document.preview and is_instance_valid(rendered):
        for record in snapshot.items:
            var item: Control = rendered.get_node(document.draft.get_path_to(document.items[record.id]))
            var node := AetherglassReaction.content(item)
            var result := {"visible": item.is_visible_in_tree()}
            if node is Range: result.value = node.value
            if node is BaseButton: result.enabled = not node.disabled
            if node is CheckBox: result.checked = node.button_pressed
            if node is OptionButton: result.selected = node.selected
            if node is ColorPickerButton: result.color = "#" + node.color.to_html(node.edit_alpha)
            if "editable" in node: result.editable = node.editable
            if node is Label: result.text = node.text
            if node is AetherglassCapacity: result.value = node.current_amount
            var surface := AetherglassReaction.appearance(item)
            if surface != null:
                result.tint_strength = surface.tint_strength
                if surface.glass_style != null: result.frosting = surface.glass_style.frosting
                if surface.effects != null: result.edge = surface.effects.edge_light_enabled
            record["shown"] = result
    return snapshot

func _status(text: String, error := false) -> void:
    %Status.text = text
    %Status.tooltip_text = text
    %Status.mouse_filter = Control.MOUSE_FILTER_PASS
    %Status.add_theme_color_override("font_color", Color("ffb28c") if error else Color("b5dbe4"))

# All document changes, including local-session requests, enter here.
func execute(operation: Dictionary) -> Dictionary:
    var action: String = operation.get("op", "") if operation.get("op") is String else ""
    var was_preview := document.preview
    var prior := document.selected
    var prior_layer := document.selected_layer
    var switching := action in ["add", "paste", "duplicate", "select", "remove", "preview", "undo", "redo"] or (action == "state" and not was_preview)
    if switching: inspector.before_selection_change()
    var result := document.execute(operation)
    if not result.ok:
        if action == "canvas":
            _syncing = true
            _sync_dimensions()
            _syncing = false
        _schedule_inspector()
        if not _previewing.is_empty(): _render()
        _status(result.error, true)
        return result
    if action == "copy":
        _status("Copied %s and its children. Use Reuse → Paste in any layout." % document.copied_id)
        return result
    if action == "state" and was_preview:
        _channel = operation.channel
        _syncing = true
        rendered.set_state(_channel, operation.value)
        _syncing = false
        _read_channel()
        return result
    if action == "select":
        _select()
        _schedule_inspector()
        return result
    if action == "state": _channel = operation.channel
    if action not in ["preview", "state"]:
        _dirty = true
        var detail := ", ".join(operation.props.keys()) if action == "set" else action.capitalize()
        _status(("%s   ·   %s" % [document.selected, detail]).strip_edges())
    elif document.preview:
        _status("Preview uses temporary values. Select Edit layout to return to your design.")
    else:
        _status("Editing the saved starting values again.")
    var full := true
    if action == "set" and prior == document.selected:
        var changes: Dictionary = operation.props
        if not changes.has("parent") and not changes.has("target") and not changes.has("name"):
            var item := _shown(prior)
            if item != null:
                var source: Control = document.items[prior]
                Item.position_at(item, Item.rect(source), Item.anchor(source))
                var local := AetherglassReaction.appearance(item)
                var auditioning := local != null and local.visualizer != null and local.visualizer.input._preview_all_patterns
                Item.write(item, changes, auditioning, int(operation.get("layer", prior_layer)))
                if changes.has("pattern"): _audition(item)
                _previewing = ""
                if changes.has("response"): item.visible = source.visible or prior == document.selected
                full = false
    _refresh(full)
    return result

func _shown(id: String) -> Control:
    if not document.items.has(id) or not is_instance_valid(rendered): return null
    return rendered.get_node_or_null(document.draft.get_path_to(document.items[id])) as Control

func _command(op: String) -> void:
    var command := {"op": op}
    if op not in ["undo", "redo", "paste"]: command.id = document.selected
    execute(command)

func _edit(props: Dictionary) -> void:
    execute({"op": "set", "id": document.selected, "props": props})

func _temporary(props: Dictionary) -> void:
    if document.preview: return
    var current := _shown(document.selected)
    if current == null: return
    var slot := AetherglassReaction.material_slot(current)
    if slot == &"" or props.is_empty(): return
    for key in props:
        if key not in Fields.MATERIAL and key not in Fields.PATTERN: return
    if _previewing != document.selected:
        if AetherglassReaction.appearance(current) == AetherglassReaction.appearance(document.items[document.selected]):
            current.set(slot, Item.local(AetherglassReaction.appearance(current)))
        _previewing = document.selected
    Item.write_material(AetherglassReaction.appearance(current), props, document.selected_layer)

func _add(kind: String, point := Vector2.INF, group := "") -> void:
    var props := {}
    if point.is_finite():
        var size := Item.rect(document._templates[kind]).size
        var extent := Item.extent(document.draft if group == "" else document.items[group])
        var position_in_group := point.clamp(Vector2.ZERO, (extent - size).max(Vector2.ZERO))
        props = {"parent": group, "x": roundi(position_in_group.x), "y": roundi(position_in_group.y)}
    execute({"op": "add", "kind": kind, "props": props})

func _resize_board(_value: float) -> void:
    if not _syncing: execute({"op": "canvas", "width": roundi(%CanvasWidth.value), "height": roundi(%CanvasHeight.value)})

func _preview(enabled: bool) -> void:
    if not _syncing: execute({"op": "preview", "enabled": enabled})

func _align(index: int) -> void:
    if not document.items.has(document.selected): return
    var node: Control = document.items[document.selected]
    var rect := Item.rect(node)
    var extent := Item.parent_extent(node) - rect.size
    var props := {}
    match index:
        0: props.x = 0
        1: props.x = roundi(extent.x * 0.5)
        2: props.x = roundi(extent.x)
        3: props.y = 0
        4: props.y = roundi(extent.y * 0.5)
        5: props.y = roundi(extent.y)
        6: props = {"x": roundi(extent.x * 0.5), "y": roundi(extent.y * 0.5)}
    _edit(props)

func _sync_dimensions() -> void:
    %CanvasWidth.value = document.draft.size.x
    %CanvasHeight.value = document.draft.size.y

func _refresh(full: bool) -> void:
    _syncing = true
    var trial := document.preview
    %Preview.set_pressed_no_signal(trial)
    %Preview.text = "Edit layout" if trial else "Preview layout"
    %Guidance.text = "Preview   ·   Interact with the controls or change a test channel below." if trial else _edit_hint
    _sync_dimensions()
    %CanvasWidth.editable = not trial
    %CanvasHeight.editable = not trial
    %Snap.disabled = trial
    %Undo.disabled = trial or document.previous.is_empty()
    %Redo.disabled = trial or document.future.is_empty()
    %More.disabled = trial
    %Reuse.disabled = trial
    for button in _tools: button.disabled = trial
    if full:
        _render()
        _build_tree()
    _select()
    _load_channels()
    _schedule_inspector()
    _syncing = false

func _render() -> void:
    _previewing = ""
    var scrolls := {}
    if is_instance_valid(rendered):
        for node in rendered.find_children("*", "ScrollContainer"):
            scrolls[String(node.name)] = node.scroll_vertical
        %Paper.remove_child(rendered)
        rendered.queue_free()
    rendered = document.packed().instantiate() as AetherglassLayout
    rendered.designing = not document.preview
    if rendered.designing:
        for id: String in document.items: _audition(_shown(id))
    _last_action = {}
    if document.preview:
        rendered.state_changed.connect(_state_changed)
        rendered.action.connect(_action)
    %Paper.add_child(rendered)
    if document.preview:
        for key in document.levels: rendered.set_state(key, document.levels[key])
    else:
        for node in rendered.find_children("*", "ScrollContainer"):
            if scrolls.has(String(node.name)): node.set_deferred("scroll_vertical", scrolls[String(node.name)])
    _fit()
    canvas.bind(document, rendered)

# Studio already compiled its entire pattern library. Reuse that program
# while designing. Preview and exported scenes use the native smaller variants.
func _audition(item: Control) -> void:
    var material := AetherglassReaction.appearance(item)
    if material == null or (material.visualizer == null and material.overlays.is_empty()): return
    var look := Item.local(material)
    if look.visualizer == null: return
    look.visualizer.input._preview_all_patterns = true
    item.set(AetherglassReaction.material_slot(item), look)

func _fit() -> void:
    if not is_instance_valid(rendered): return
    var paper: Control = %Paper
    var area: Vector2 = %Stage.size
    paper.size = document.draft.size
    var ratio := (area - Vector2(20, 20)) / paper.size
    var zoom := minf(max_zoom, minf(ratio.x, ratio.y))
    paper.scale = Vector2.ONE * zoom
    paper.position = ((area - paper.size * zoom) * 0.5).round()
    %Fit.text = "%d%%" % roundi(zoom * 100)
    %Landscape.material.set_shader_parameter("extent", paper.size)
    canvas.queue_redraw()

func _build_tree() -> void:
    _branch.clear()
    _tree.clear()
    var root := _tree.create_item()
    for id: String in document.items:
        var node: Control = document.items[id]
        var parent := Item.parent_id(node)
        var row := _tree.create_item(_branch.get(parent, root))
        row.set_text(0, id)
        row.set_tooltip_text(0, "%s  ·  %s" % [id, Fields.KINDS[Item.kind(node)]])
        row.set_metadata(0, id)
        _branch[id] = row

func _choose_item() -> void:
    var row := _tree.get_selected()
    if _syncing or row == null: return
    var id: String = row.get_metadata(0)
    if id != document.selected: execute({"op": "select", "id": id})

func _select() -> void:
    var id := document.selected
    var exists := document.items.has(id)
    var allowed := exists and not document.preview
    %Duplicate.disabled = not allowed
    %Remove.disabled = not allowed
    %Align.disabled = not allowed
    %Export.get_popup().set_item_disabled(1, not exists)
    %Back.disabled = true
    %Forward.disabled = true
    if exists:
        var target: Control = document.items[id]
        var index := target.get_index()
        var parent := target.get_parent()
        %Back.disabled = not allowed or index == 0 or not parent.get_child(index - 1).has_meta("design_kind")
        %Forward.disabled = not allowed or index + 1 >= parent.get_child_count()
        var row: TreeItem = _branch[id]
        if not row.is_selected(0):
            row.uncollapse_tree()
            row.select(0)
            _tree.scroll_to_item(row)
    if not document.preview:
        for other: String in document.items:
            if not document.items[other].visible: _shown(other).visible = other == id
        canvas.selection_changed(true)

func _schedule_inspector() -> void:
    if not _binding_scheduled:
        _binding_scheduled = true
        _bind_inspector.call_deferred()

func _bind_inspector() -> void:
    _binding_scheduled = false
    var node: Control = document.items.get(document.selected)
    var kind := Item.kind(node) if node != null else ""
    inspector.display(kind, document.properties(document.selected), document.containers(node),
        document.containers(node, true), document.studio != null, document.preview)

func _load_channels() -> void:
    var names := document.draft.initial_state.keys()
    var present := not names.is_empty()
    %Channel.visible = present
    %Level.visible = present
    %Percent.visible = present
    %EmptyState.visible = not present
    %Channel.clear()
    for key in names: %Channel.add_item(key)
    if not present:
        _channel = ""
        return
    if _channel not in names: _channel = names[0]
    _read_channel()

func _read_channel() -> void:
    if _channel == "": return
    %Channel.select(document.draft.initial_state.keys().find(_channel))
    var level: float = document.levels.get(_channel, document.draft.initial_state[_channel])
    _level.set_value_no_signal(level)
    %Percent.text = "%d%%" % roundi(100 * level)

func _choose_channel(index: int) -> void:
    _channel = %Channel.get_item_text(index)
    _read_channel()

func _drive(value: float) -> void:
    if not _syncing and _channel != "": execute({"op": "state", "channel": _channel, "value": value})

func _state_changed(channel: StringName, value: float) -> void:
    if _syncing: return
    _channel = String(channel)
    document.levels[_channel] = value
    document.revision += 1
    _read_channel()

func _action(id: StringName, value: Variant) -> void:
    if _syncing: return
    var detail := str(value).replace("\n", " ").left(120)
    _last_action = {"control": String(id), "value": detail}
    document.revision += 1
    _status("Preview   ·   %s   ·   %s" % [id, detail])

func _reuse_menu() -> void:
    var menu: PopupMenu = %Reuse.get_popup()
    menu.clear()
    menu.add_item("Copy selection   Ctrl+C", 0)
    menu.set_item_disabled(0, document.selected.is_empty())
    menu.add_item("Paste %s   Ctrl+V" % document.copied_id, 1)
    menu.set_item_disabled(1, document.clipboard == null)
    if not DirAccess.dir_exists_absolute(COMPONENTS): return
    for name in DirAccess.get_files_at(COMPONENTS):
        if name.get_extension() != "tscn": continue
        if menu.item_count == 2: menu.add_separator("Insert exported component")
        menu.add_item(name.get_basename(), menu.item_count)
        menu.set_item_metadata(menu.item_count - 1, COMPONENTS + name)

func _reuse(index: int) -> void:
    if index == 0:
        _command("copy")
        return
    if index > 1:
        var path: String = %Reuse.get_popup().get_item_metadata(index)
        var scene := ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
        if not document.use_component(scene):
            _status("Could not load that component.", true)
            return
    _command("paste")

func _open_menu() -> void:
    var menu: PopupMenu = %Open.get_popup()
    menu.clear()
    _files = [Document.Relay.resource_path, Document.Kit.resource_path]
    menu.add_separator("Examples")
    menu.add_item("Beacon relay", 0)
    menu.add_item("Control kit", 1)
    for folder in [LAYOUTS, EXPORTS, COMPONENTS]:
        if not DirAccess.dir_exists_absolute(folder): continue
        var first := true
        for name in DirAccess.get_files_at(folder):
            if name.get_extension() != "tscn": continue
            if first:
                menu.add_separator("Saved layouts" if folder == LAYOUTS else ("Components" if folder == COMPONENTS else "Exports"))
                first = false
            menu.add_item(name.get_basename(), _files.size())
            _files.append(folder + name)

func _request_open(path: String) -> void:
    inspector.commit_pending()
    _pending = path
    if _dirty: %Discard.popup_centered()
    else: _open_pending()

func _open_pending() -> void:
    var scene: PackedScene
    if not _pending.is_empty():
        scene = ResourceLoader.load(_pending, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
        if scene == null:
            _status("Could not read that layout. The current layout is unchanged.", true)
            return
    inspector.before_selection_change()
    if not document.open_scene(scene):
        _bind_inspector()
        _status("Open a layout from Designer Workbench or one of its examples.", true)
        return
    if _pending.is_empty(): %Filename.text = "New layout"
    elif _pending == Document.Relay.resource_path: %Filename.text = "Beacon relay"
    elif _pending == Document.Kit.resource_path: %Filename.text = "Control kit"
    else: %Filename.text = _pending.get_file().get_basename()
    _dirty = false
    _channel = ""
    _refresh(true)
    _status("Opened   ·   " + %Filename.text)

func _folder() -> void:
    var path := ProjectSettings.globalize_path(ROOT)
    if DirAccess.make_dir_recursive_absolute(path) != OK or OS.shell_open(path) != OK:
        _status("Open this folder manually   ·   " + path, true)

func _save(exporting: bool, single: bool) -> String:
    inspector.commit_pending()
    var folder := COMPONENTS if single else (EXPORTS if exporting else LAYOUTS)
    var base: String = document.selected if single else %Filename.text.strip_edges()
    if base.is_empty() or not base.is_valid_filename() or base.begins_with(".") or base.ends_with("."):
        _status("Choose a file name without slashes or reserved characters.", true)
        return ""
    if DirAccess.make_dir_recursive_absolute(folder) != OK:
        _status("Unable to create the output folder.", true)
        return ""
    var path := folder + base + ".tscn"
    var version := 2
    while FileAccess.file_exists(path):
        path = folder + base + " " + str(version) + ".tscn"
        version += 1
    var scene := document.component(document.selected) if single else document.packed()
    if scene == null or ResourceSaver.save(scene, path) != OK:
        _status("Unable to write " + path, true)
        return ""
    if not single: _dirty = false
    var verb := "Exported" if exporting else "Saved"
    _status("%s   ·   %s   ·   Folder opens the files" % [verb, path])
    %Status.tooltip_text = ProjectSettings.globalize_path(path)
    return path

func _unhandled_key_input(event: InputEvent) -> void:
    if not is_visible_in_tree() or not event is InputEventKey or not event.pressed: return
    var focus := get_viewport().gui_get_focus_owner()
    if focus is LineEdit or focus is TextEdit: return
    if event.is_command_or_control_pressed() and event.keycode == KEY_S:
        _save(false, false)
    elif document.preview:
        if event.keycode != KEY_ESCAPE: return
        _preview(false)
    elif event.is_command_or_control_pressed():
        match event.keycode:
            KEY_Z: _command("redo" if event.shift_pressed else "undo")
            KEY_Y: _command("redo")
            KEY_D:
                if document.selected != "": _command("duplicate")
            KEY_C:
                if document.selected != "": _command("copy")
            KEY_V:
                if document.clipboard != null: _command("paste")
            _: return
    elif event.keycode == KEY_DELETE and not document.selected.is_empty():
        _command("remove")
    elif event.keycode == KEY_ESCAPE:
        canvas.cancel()
    else:
        return
    get_viewport().set_input_as_handled()
