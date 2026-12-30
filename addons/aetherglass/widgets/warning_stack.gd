@tool
class_name AetherglassWarningStack
extends VBoxContainer
## Keyed alerts. Higher priorities come first. Hidden rows reappear when space opens.
@export var row_scene: PackedScene = preload("res://addons/aetherglass/widgets/warning_row.tscn")
@export_range(1, 12) var limit := 3:
    set(value):
        limit = clampi(value, 1, 12)
        if is_node_ready(): _order()
@export_multiline var initial_messages := "":
    set(value):
        initial_messages = value
        if is_node_ready(): _seed()
var _rows: Dictionary = {}
var _seeded := 0
var _sequence := 0

func _ready() -> void:
    _seed()

func _seed() -> void:
    for i in _seeded: dismiss(StringName("initial_%d" % i))
    _seeded = 0
    for message in initial_messages.split("\n", false):
        set_warning(StringName("initial_%d" % _seeded), message)
        _seeded += 1

func set_warning(id: StringName, message: String, priority := 0) -> bool:
    if id == &"": return false
    if message.strip_edges().is_empty(): return dismiss(id)
    if not _rows.has(id):
        if row_scene == null: return false
        var row := row_scene.instantiate()
        if not row is Control or not row.get_node_or_null("Text") is Label:
            if row: row.free()
            return false
        _sequence += 1
        _rows[id] = {"node": row, "order": _sequence}
        add_child(row, false, Node.INTERNAL_MODE_BACK)
    var entry: Dictionary = _rows[id]
    entry.node.get_node("Text").text = message
    entry.node.tooltip_text = message
    entry.priority = priority
    _order()
    return true

func dismiss(id: StringName) -> bool:
    if not _rows.has(id): return false
    var row: Control = _rows[id].node
    _rows.erase(id)
    remove_child(row)
    row.queue_free()
    _order()
    return true

func _order() -> void:
    var items := _rows.values()
    items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
        return a.order < b.order if a.priority == b.priority else a.priority > b.priority)
    for i in items.size():
        var row: Control = items[i].node
        row.visible = i < limit
        move_child(row, i)
