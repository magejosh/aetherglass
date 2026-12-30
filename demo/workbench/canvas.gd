extends Control
## Editing overlay above the native layout. In Preview it ignores all input.
signal requested(operation: Dictionary)
signal dropped(kind: String, point: Vector2, group: String)
const Document = preload("res://demo/workbench/document.gd")
const Item = preload("res://demo/workbench/item.gd")
const Fields = preload("res://demo/workbench/fields.gd")
const HANDLE := 15.0
const ACCENT := Color("75ffe0")
var model: Document
var scene: AetherglassLayout
var snap := true
var _nodes := {}
var _moving := ""
var _start := Vector2.ZERO
var _original := Rect2()
var _resize := false
var _changed := false

func bind(document: Document, instance: AetherglassLayout) -> void:
    cancel()
    model = document
    scene = instance
    _nodes.clear()
    for id: String in model.items:
        var path := model.draft.get_path_to(model.items[id])
        _nodes[id] = scene.get_node(path)
        if _nodes[id] is ScrollContainer:
            _nodes[id].get_v_scroll_bar().value_changed.connect(_scroll_changed)
    visible = not model.preview
    queue_redraw()
    _after_layout.call_deferred()

func _scroll_changed(_value: float) -> void:
    queue_redraw()

func _after_layout() -> void:
    if not is_inside_tree(): return
    await get_tree().process_frame
    if is_inside_tree(): queue_redraw()

func cancel() -> void:
    if _changed and _nodes.has(_moving) and is_instance_valid(_nodes[_moving]):
        var node: Control = _nodes[_moving]
        node.position = _original.position
        node.size = _original.size
    _moving = ""
    _changed = false
    mouse_default_cursor_shape = CURSOR_ARROW
    queue_redraw()

func selection_changed(reveal: bool) -> void:
    if not _moving.is_empty() and _moving != model.selected: cancel()
    if _nodes.has(model.selected) and reveal:
        var node: Control = _nodes[model.selected]
        var parent := node.get_parent()
        while parent != scene and parent != null:
            if parent is ScrollContainer: parent.ensure_control_visible(node)
            parent = parent.get_parent()
    queue_redraw()

func _rect(item: Control) -> Rect2:
    var transform := get_global_transform().affine_inverse() * item.get_global_transform()
    return transform * Rect2(Vector2.ZERO, item.size)

func _visible_rect(item: Control) -> Rect2:
    var rect := _rect(item)
    var parent := item.get_parent()
    while parent != scene and parent != null:
        if parent is Control and parent.clip_contents: rect = rect.intersection(_rect(parent))
        parent = parent.get_parent()
    return rect.intersection(_rect(scene))

func _hit(pos: Vector2, group_only := false) -> String:
    var ids := _nodes.keys()
    ids.reverse()
    for id: String in ids:
        var node: Control = _nodes[id]
        if group_only and Item.kind(node) not in ["panel", "scroll"]: continue
        if node.is_visible_in_tree() and _visible_rect(node).has_point(pos): return id
    return ""

func _handle(rect: Rect2) -> Rect2:
    return Rect2(rect.end - Vector2.ONE * HANDLE * 0.5, Vector2.ONE * HANDLE)

func _over_handle(pos: Vector2) -> bool:
    if not _nodes.has(model.selected): return false
    var node: Control = _nodes[model.selected]
    var rect := _rect(node)
    return _handle(rect).grow(5).has_point(pos) and _visible_rect(node).end.is_equal_approx(rect.end)

func _gui_input(event: InputEvent) -> void:
    if model == null or model.preview: return
    if event is InputEventKey and event.pressed and _nodes.has(model.selected):
        var directions := {KEY_LEFT: Vector2.LEFT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN, KEY_RIGHT: Vector2.RIGHT}
        if directions.has(event.keycode):
            var rect := Item.rect(model.items[model.selected])
            var next: Vector2 = rect.position + directions[event.keycode] * (8 if event.shift_pressed else 1)
            requested.emit({"op": "set", "id": model.selected, "props": {"x": roundi(next.x), "y": roundi(next.y)}})
            accept_event()
            return
    if event is InputEventMouseButton:
        if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP] and event.pressed:
            var target := _hit(event.position)
            var node: Node = _nodes.get(target)
            while node != null and node != scene:
                if node is ScrollContainer:
                    node.scroll_vertical += 56 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -56
                    accept_event()
                    break
                node = node.get_parent()
        if event.button_index != MOUSE_BUTTON_LEFT: return
        if not event.pressed:
            _commit()
            return
        grab_focus()
        _resize = _over_handle(event.position)
        _moving = model.selected if _resize else _hit(event.position)
        if _moving.is_empty(): return
        _start = event.position
        var node: Control = _nodes[_moving]
        _original = Rect2(node.position, node.size)
        _changed = false
        if model.selected != _moving: requested.emit({"op": "select", "id": _moving})
        accept_event()
    elif event is InputEventMouseMotion:
        if _moving == "":
            mouse_default_cursor_shape = CURSOR_FDIAGSIZE if _over_handle(event.position) else (CURSOR_MOVE if _hit(event.position) != "" else CURSOR_ARROW)
        elif (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
            _drag(event.position, snap and not event.alt_pressed)
        else:
            cancel()

func _drag(pos: Vector2, grid: bool) -> void:
    var node: Control = _nodes[_moving]
    var delta := (pos - _start) * scene.size / _rect(scene).size
    var step := Vector2.ONE * (8.0 if grid else 1.0)
    if delta.length_squared() < 4.0 and not _changed: return
    if _resize:
        var next := (_original.size + delta).snapped(step)
        node.size = next.clamp(Vector2(8, 8), Vector2(8192, 8192))
        node.position = _original.position
    else:
        var extent := node.get_parent_control().size
        var grab := node.size.min(Vector2(24, 24))
        var next := (_original.position + delta).snapped(step)
        node.position = next.clamp(grab - node.size, extent - grab)
    _changed = true
    queue_redraw()

func _commit() -> void:
    if not _changed or _moving == "":
        _moving = ""
        return
    var node: Control = _nodes[_moving]
    var id := _moving
    var props := {"x": roundi(node.position.x), "y": roundi(node.position.y)}
    if _resize: props = {"width": roundi(node.size.x), "height": roundi(node.size.y)}
    # Roll back the temporary drag before applying the validated edit. If a
    # stretched child would collapse, the visible parent keeps its old bounds.
    cancel()
    requested.emit({"op": "set", "id": id, "props": props})

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
    return data is Dictionary and data.get("kind") in Fields.KINDS and _rect(scene).has_point(at_position)

func _drop_data(at_position: Vector2, data: Variant) -> void:
    var group := _hit(at_position, true)
    var destination: Control = scene if group == "" else _nodes[group].get_node("Content")
    var location := destination.get_global_transform().affine_inverse() * (get_global_transform() * at_position)
    dropped.emit(data.kind, location.snapped(Vector2.ONE * (8.0 if snap else 1.0)), group)

func _draw() -> void:
    if scene == null or model.preview: return
    var board := _rect(scene)
    draw_rect(board.grow(1), Color("85d6ef77"), false, 1)
    if not _nodes.has(model.selected): return
    var node: Control = _nodes[model.selected]
    var box := _visible_rect(node)
    if not box.has_area(): return
    if _changed:
        draw_line(Vector2(board.position.x, box.position.y), Vector2(board.end.x, box.position.y), Color("a0f9f05e"))
        draw_line(Vector2(box.position.x, board.position.y), Vector2(box.position.x, board.end.y), Color("a0f9f05e"))
    draw_rect(box.grow(2), Color("0b162bc4"), false, 4)
    draw_rect(box.grow(2), ACCENT, false, 1.7)
    if box.end.is_equal_approx(_rect(node).end):
        var handle := _handle(box)
        draw_rect(handle.grow(1), Color("0b162b"))
        draw_rect(handle, ACCENT)
        draw_line(handle.position + Vector2(4, 11), handle.position + Vector2(11, 4), Color("087378"), 2)
