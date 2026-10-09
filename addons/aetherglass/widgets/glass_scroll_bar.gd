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
        if is_node_ready():_bind_target()
var _track:AetherglassMaterialPanel
var _thumb:AetherglassMaterialPanel
var _bound_target:ScrollContainer
var _saved_mode:int=ScrollContainer.SCROLL_MODE_AUTO
var _native:VScrollBar
var _syncing:bool=false
func _ready() -> void:
    focus_mode=Control.FOCUS_ALL
    custom_minimum_size.x=24
    custom_step=24.0
    var empty:=StyleBoxEmpty.new()
    for key in ["scroll","grabber","grabber_highlight","grabber_pressed"]:add_theme_stylebox_override(key,empty)
    var focus:=StyleBoxFlat.new()
    focus.draw_center=false
    focus.border_color=Color(0.88,0.96,1,0.95)
    focus.set_border_width_all(1)
    focus.set_corner_radius_all(8)
    add_theme_stylebox_override("scroll_focus",focus)
    var icon:=SKIN.empty_icon()
    for key in ["increment","increment_pressed","increment_highlight","decrement","decrement_pressed","decrement_highlight"]:add_theme_icon_override(key,icon)
    add_theme_constant_override("padding_left",0)
    add_theme_constant_override("padding_right",0)
    _track=_surface("TrackGlass",0.45)
    _thumb=_surface("ThumbGlass",0.94)
    resized.connect(_sync_layout)
    changed.connect(_sync_layout)
    value_changed.connect(_write_target)
    _sync_material()
    _bind_target()
    _sync_layout()
func _surface(label:String,alpha:float) -> AetherglassMaterialPanel:
    var panel:=AetherglassMaterialPanel.new()
    panel.name=label
    panel.content_padding=0.0
    panel.radius_override=8.0
    panel.opacity_scale=alpha
    panel.show_behind_parent=true
    panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(panel,false,Node.INTERNAL_MODE_FRONT)
    return panel
func _exit_tree() -> void:
    _disconnect_target()
func _disconnect_target() -> void:
    if is_instance_valid(_native):
        if _native.changed.is_connected(_read_target):_native.changed.disconnect(_read_target)
        if _native.value_changed.is_connected(_native_value_changed):_native.value_changed.disconnect(_native_value_changed)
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
    _native.value_changed.connect(_native_value_changed)
    _read_target()
func _native_value_changed(_value:float) -> void:
    _read_target()
func _read_target() -> void:
    if _syncing or not is_instance_valid(_native):return
    _syncing=true
    min_value=_native.min_value
    max_value=_native.max_value
    page=_native.page
    set_value_no_signal(_native.value)
    _syncing=false
    _sync_layout()
func _write_target(next:float) -> void:
    if not _syncing and is_instance_valid(scroll_target):scroll_target.scroll_vertical=roundi(next)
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
    if not is_instance_valid(_track):return
    _track.position=Vector2(0,1)
    _track.size=Vector2(size.x,maxf(size.y-2.0,0.0))
    var rect:=get_thumb_rect()
    _thumb.position=rect.position
    _thumb.size=rect.size
    _thumb.visible=max_value-min_value>page and page>0.0
