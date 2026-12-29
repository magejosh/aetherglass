@tool
class_name AetherglassProgressBar
extends ProgressBar
## A native ProgressBar with an optional glass fill. Leave Fill Material empty
## to use the original theme. Values, percentages and accessibility stay native.
const SKIN = preload("res://addons/aetherglass/widgets/widget_skin.gd")

@export var fill_material: AetherglassMaterial:
    set(next):
        if fill_material == next: return
        fill_material = next
        if is_node_ready(): _sync_material()

var _fill: AetherglassMaterialPanel
var _track: Panel
var _background: ReservedSpace
var _paint: ReservedSpace
var _updating := false
var _shown_ratio := -1.0
var _shown_mode := -1

func _ready() -> void:
    value_changed.connect(_sync_fill)
    changed.connect(_sync_fill)
    resized.connect(_sync_fill)
    _sync_material()

func _notification(what: int) -> void:
    if not is_node_ready() or _updating: return
    match what:
        NOTIFICATION_DRAW:
            # fill_mode, indeterminate and set_value_no_signal only invalidate the draw.
            if (_fill != null) != (fill_material != null and not indeterminate):
                _sync_material.call_deferred()
            elif _fill != null and (_shown_ratio != get_as_ratio() or _shown_mode != fill_mode):
                _sync_fill()
        NOTIFICATION_LAYOUT_DIRECTION_CHANGED:
            _sync_fill()
        NOTIFICATION_THEME_CHANGED:
            if _fill != null: _sync_track()
        NOTIFICATION_EDITOR_PRE_SAVE:
            if _fill != null: _restore_theme()
        NOTIFICATION_EDITOR_POST_SAVE:
            if _fill != null: _sync_track()

func _sync_material() -> void:
    if fill_material == null or indeterminate:
        if _fill != null:
            _restore_theme()
            for child in [_fill, _track]:
                remove_child(child)
                child.queue_free()
            _fill = null
            _track = null
            _background = null
            _paint = null
        return
    if _fill == null:
        # Keep Godot's percentage text above both surfaces.
        _background = ReservedSpace.new()
        _paint = ReservedSpace.new()
        _track = Panel.new()
        _track.name = "ProgressTrack"
        _track.mouse_filter = MOUSE_FILTER_IGNORE
        _track.show_behind_parent = true
        add_child(_track, false, Node.INTERNAL_MODE_FRONT)
        _track.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
        _fill = SKIN.layer("ProgressFill", -1.0)
        _fill.interaction_target = self
        _fill.shared_material = fill_material
        add_child(_fill, false, Node.INTERNAL_MODE_FRONT)
        _sync_track()
    else:
        _fill.shared_material = fill_material
    _sync_fill()

func _sync_track() -> void:
    _updating = true
    _background.replace(self, _track, &"background")
    _paint.replace(self, _track, &"fill")
    if _track.get_theme_stylebox("panel") != _background.source:
        _track.add_theme_stylebox_override("panel", _background.source)
    _updating = false

func _restore_theme() -> void:
    _updating = true
    _background.restore(self, &"background")
    _paint.restore(self, &"fill")
    _updating = false

## Physical rectangle of the material fill, in the bar's local coordinates.
func get_fill_rect() -> Rect2:
    var fraction := clampf(get_as_ratio(), 0.0, 1.0)
    var vertical := fill_mode == FILL_TOP_TO_BOTTOM or fill_mode == FILL_BOTTOM_TO_TOP
    var extent := size
    if vertical: extent.y *= fraction
    else: extent.x *= fraction
    var reverse := fill_mode == FILL_BOTTOM_TO_TOP if vertical else (fill_mode == FILL_END_TO_BEGIN) != is_layout_rtl()
    return Rect2(size - extent if reverse else Vector2.ZERO, extent)

func _sync_fill(_value := 0.0) -> void:
    if _fill == null: return
    _shown_ratio = get_as_ratio()
    _shown_mode = fill_mode
    var rect := get_fill_rect()
    _fill.visible = rect.has_area()
    _fill.size = rect.size
    _fill.position = rect.position

# Suppress native paint while retaining the host's layout and live style edits.
class ReservedSpace extends StyleBoxEmpty:
    var source: StyleBox
    var overridden := false

    func replace(bar: ProgressBar, track: Panel, key: StringName) -> void:
        var style := bar.get_theme_stylebox(key)
        if style != self:
            overridden = bar.has_theme_stylebox_override(key)
            bar.add_theme_stylebox_override(key, self)
        if not overridden:
            var kind := bar.theme_type_variation if not bar.theme_type_variation.is_empty() else &"ProgressBar"
            style = track.get_theme_stylebox(key, kind)
        if style == self or style == source: return
        if source != null: source.changed.disconnect(_sync_size)
        source = style
        source.changed.connect(_sync_size)
        _sync_size()

    func restore(bar: ProgressBar, key: StringName) -> void:
        if overridden: bar.add_theme_stylebox_override(key, source)
        else: bar.remove_theme_stylebox_override(key)

    func _sync_size() -> void:
        var minimum := source.get_minimum_size()
        if get_minimum_size() == minimum: return
        set_content_margin(SIDE_LEFT, minimum.x)
        set_content_margin(SIDE_TOP, minimum.y)
