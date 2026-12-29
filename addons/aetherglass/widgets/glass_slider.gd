@tool
class_name AetherglassSlider
extends HSlider
const SKIN=preload("res://addons/aetherglass/widgets/widget_skin.gd")
@export var shared_material:AetherglassMaterial:
    set(value):
        shared_material=value
        _sync_material()
@export var local_material:AetherglassMaterial:
    set(value):
        local_material=value
        _sync_material()
## Optional independent fill. Track and thumb still obey the shared/local material.
@export var fill_material: AetherglassMaterial:
    set(value):
        fill_material = value
        _sync_material()

var _track:AetherglassMaterialPanel
var _fill:AetherglassMaterialPanel
var _thumb:AetherglassMaterialPanel
var _hovered:bool=false
var _dragging:bool=false
var _focus_skin:StyleBoxFlat
var _displayed_value: float
var _displayed_editable := true
var _track_height := 6.0
func _ready() -> void:
    focus_mode=Control.FOCUS_ALL
    var empty:=StyleBoxEmpty.new()
    for key in ["slider","grabber_area","grabber_area_highlight"]:add_theme_stylebox_override(key,empty)
    var icon:=SKIN.empty_icon(16)
    for key in ["grabber","grabber_highlight","grabber_disabled"]:add_theme_icon_override(key,icon)
    add_theme_constant_override("center_grabber",0)
    add_theme_constant_override("grabber_max_size",16)
    _track = SKIN.layer("SliderTrack", 3.0)
    _fill = SKIN.layer("SliderFill", 3.0)
    _thumb = SKIN.layer("SliderThumb", 8.0)
    _sync_material()
    for panel in [_track, _fill, _thumb]:
        panel.interaction_target = self
        add_child(panel, false, Node.INTERNAL_MODE_FRONT)
    resized.connect(_sync_layout)
    value_changed.connect(_sync_layout)
    changed.connect(_sync_layout)
    mouse_entered.connect(func(): _hovered = true; queue_redraw())
    mouse_exited.connect(func(): _hovered = false; queue_redraw())
    drag_started.connect(func(): _dragging = true; queue_redraw())
    drag_ended.connect(func(_changed: bool): _dragging = false; queue_redraw())
    _sync_theme()

func _notification(what: int) -> void:
    if not is_instance_valid(_thumb): return
    match what:
        NOTIFICATION_THEME_CHANGED:
            if is_node_ready(): _sync_theme()
        NOTIFICATION_LAYOUT_DIRECTION_CHANGED:
            _sync_layout()
        NOTIFICATION_VISIBILITY_CHANGED, NOTIFICATION_EXIT_TREE:
            if not is_visible_in_tree() or what == NOTIFICATION_EXIT_TREE:
                _dragging = false
                _hovered = false
        NOTIFICATION_DRAW:
            # Native silent setters request a redraw without emitting value_changed.
            if _displayed_editable != editable:
                _sync_theme()
            elif _displayed_value != value:
                _sync_layout()
            if has_focus():
                draw_style_box(get_focus_style(), Rect2(Vector2.ZERO, size))
            elif editable and (_hovered or _dragging):
                draw_style_box(get_focus_style(), get_thumb_rect())

func get_focus_style() -> StyleBox:
    if _focus_skin == null:
        _focus_skin = SKIN.focus_outline()
    _focus_skin.border_color = SKIN.theme_color(self, "focus", "AetherglassSlider")
    return _focus_skin

func _sync_material() -> void:
    for panel in [_track,_fill,_thumb]:
        if is_instance_valid(panel):
            panel.shared_material=shared_material
            panel.local_material = fill_material if panel == _fill and fill_material != null else local_material
func _sync_theme() -> void:
    if not is_instance_valid(_thumb):return
    _displayed_editable = editable
    if not editable: _dragging = false
    _track_height = maxf(float(SKIN.theme_constant(self,"track_height","AetherglassSlider")),1.0)
    var state:=1.0 if editable else 0.45
    for pair in [[_track,"track"],[_fill,"fill"],[_thumb,"thumb"]]:
        var panel:AetherglassMaterialPanel=pair[0]
        var key:String=pair[1]
        panel.opacity_scale=float(SKIN.theme_constant(self,key+"_opacity","AetherglassSlider"))/100.0*state
        panel.tint_scale=SKIN.theme_color(self,key+"_tint","AetherglassSlider")
    queue_redraw()
    _sync_layout()
func get_thumb_rect() -> Rect2:
    var ratio:=get_as_ratio()
    if is_layout_rtl():ratio=1.0-ratio
    return Rect2(Vector2(maxf(size.x-16.0,0.0)*ratio,(size.y-16.0)*0.5),Vector2(16,16))
func _sync_layout(_value := 0.0) -> void:
    if not is_instance_valid(_thumb): return
    _displayed_value = value
    _track.size = Vector2(size.x, _track_height)
    _track.position = Vector2(0, (size.y - _track_height) * 0.5)
    var thumb := get_thumb_rect()
    _thumb.size = thumb.size
    _thumb.position = thumb.position
    var center := clampf(thumb.get_center().x, 0.0, size.x)
    var rtl := is_layout_rtl()
    _fill.size = Vector2(size.x - center if rtl else center, _track_height)
    _fill.position = Vector2(center if rtl else 0.0, _track.position.y)
