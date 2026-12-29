@tool
class_name AetherglassScrollBar
extends VScrollBar
const SKIN=preload("res://addons/aetherglass/widgets/widget_skin.gd")
@export var shared_material:AetherglassMaterial:
    set(value):
        shared_material=value
        _sync_material()
@export var local_material:AetherglassMaterial:
    set(value):
        local_material=value
        _sync_material()
@export var scroll_target:ScrollContainer:
    set(value):
        scroll_target=value
        if is_inside_tree() and is_node_ready(): _bind_target()
var _track:AetherglassMaterialPanel
var _thumb:AetherglassMaterialPanel
var _bound_target:ScrollContainer
var _saved_mode:int=ScrollContainer.SCROLL_MODE_AUTO
var _native:VScrollBar
var _syncing:bool=false
var _displayed_value: float

func _enter_tree() -> void:
    if is_instance_valid(_track):
        _bind_target()

func _ready() -> void:
    focus_mode=Control.FOCUS_ALL
    custom_minimum_size.x=24
    custom_step=24.0
    var empty:=StyleBoxEmpty.new()
    for key in ["scroll","grabber","grabber_highlight","grabber_pressed"]:add_theme_stylebox_override(key,empty)
    add_theme_stylebox_override("scroll_focus", SKIN.focus_outline())
    var icon:=SKIN.empty_icon()
    for key in ["increment","increment_pressed","increment_highlight","decrement","decrement_pressed","decrement_highlight"]:add_theme_icon_override(key,icon)
    add_theme_constant_override("padding_left",0)
    add_theme_constant_override("padding_right",0)
    _track = SKIN.layer("TrackGlass", 8.0, 0.45)
    _thumb = SKIN.layer("ThumbGlass", 8.0, 0.94)
    _track.interaction_target = self
    _thumb.interaction_target = self
    _sync_material()
    add_child(_track, false, Node.INTERNAL_MODE_FRONT)
    add_child(_thumb, false, Node.INTERNAL_MODE_FRONT)
    resized.connect(_sync_layout)
    changed.connect(_sync_layout)
    value_changed.connect(_write_target)
    _bind_target()
    _sync_layout()
func _notification(what: int) -> void:
    if what == NOTIFICATION_DRAW and value != _displayed_value:
        _sync_layout()

func _exit_tree() -> void:
    _disconnect_target()
func _disconnect_target() -> void:
    if is_instance_valid(_native):
        if _native.changed.is_connected(_read_target):_native.changed.disconnect(_read_target)
        if _native.value_changed.is_connected(_read_target):_native.value_changed.disconnect(_read_target)
    if is_instance_valid(_bound_target) and _bound_target.vertical_scroll_mode==ScrollContainer.SCROLL_MODE_SHOW_NEVER:
        _bound_target.vertical_scroll_mode=_saved_mode
    _bound_target=null
    _native=null
func bind_scroll_container(target:ScrollContainer) -> void:
    scroll_target=target
func _bind_target() -> void:
    _disconnect_target()
    if not is_instance_valid(scroll_target):return
    _bound_target=scroll_target
    _saved_mode=scroll_target.vertical_scroll_mode
    scroll_target.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
    _native=scroll_target.get_v_scroll_bar()
    _native.changed.connect(_read_target)
    _native.value_changed.connect(_read_target)
    _read_target()
func _read_target(_value := 0.0) -> void:
    if _syncing or not is_instance_valid(_native):return
    _syncing=true
    min_value=_native.min_value
    max_value=_native.max_value
    page=_native.page
    set_value_no_signal(_native.value)
    _syncing=false
    _sync_layout()
func _write_target(next:float) -> void:
    if _syncing: return
    if is_instance_valid(_bound_target): _bound_target.scroll_vertical = roundi(next)
    _sync_layout()
func _sync_material() -> void:
    for panel in [_track,_thumb]:
        if is_instance_valid(panel):
            panel.shared_material=shared_material
            panel.local_material=local_material
func get_thumb_rect() -> Rect2:
    # Empty native StyleBoxes and 1px transparent arrow icons keep its exact geometry.
    var area:=maxf(size.y-2.0,0.0)
    var extent:=maxf(max_value-min_value,0.0)
    var length:=area*page/extent if extent>0.0 else area
    return Rect2(Vector2(0,1.0+area*get_as_ratio()),Vector2(size.x,length))
func _sync_layout() -> void:
    if _syncing or not is_instance_valid(_track): return
    _displayed_value = value
    _track.size=Vector2(size.x,maxf(size.y-2.0,0.0))
    _track.position=Vector2(0,1)
    var rect:=get_thumb_rect()
    _thumb.size=rect.size
    _thumb.position=rect.position
    _thumb.visible=max_value-min_value>page and page>0.0
