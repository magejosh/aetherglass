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
var _track:AetherglassMaterialPanel
var _fill:AetherglassMaterialPanel
var _thumb:AetherglassMaterialPanel
var _hovered:bool=false
var _dragging:bool=false
var _focus_skin:StyleBoxFlat
func _ready() -> void:
    focus_mode=Control.FOCUS_ALL
    var empty:=StyleBoxEmpty.new()
    for key in ["slider","grabber_area","grabber_area_highlight"]:add_theme_stylebox_override(key,empty)
    var icon:=SKIN.empty_icon(16)
    for key in ["grabber","grabber_highlight","grabber_disabled"]:add_theme_icon_override(key,icon)
    add_theme_constant_override("center_grabber",0)
    add_theme_constant_override("grabber_max_size",16)
    _track=_surface("SliderTrack")
    _fill=_surface("SliderFill")
    _thumb=_surface("SliderThumb")
    _thumb.radius_override=8.0
    resized.connect(_sync_layout)
    value_changed.connect(func(_value:float):_sync_layout())
    changed.connect(_sync_layout)
    mouse_entered.connect(func():_hovered=true;_sync_theme())
    mouse_exited.connect(func():_hovered=false;_sync_theme())
    focus_entered.connect(_sync_theme)
    focus_exited.connect(_sync_theme)
    drag_started.connect(func():_dragging=true;_sync_theme())
    drag_ended.connect(func(_changed:bool):_dragging=false;_sync_theme())
    _sync_material()
    _sync_theme()
    _sync_layout()
func _surface(label:String) -> AetherglassMaterialPanel:
    var panel:=AetherglassMaterialPanel.new()
    panel.name=label
    panel.content_padding=0.0
    panel.radius_override=3.0
    panel.show_behind_parent=true
    panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(panel,false,Node.INTERNAL_MODE_FRONT)
    return panel
func _notification(what:int) -> void:
    if what==NOTIFICATION_THEME_CHANGED and is_node_ready():_sync_theme()
    if what==NOTIFICATION_DRAW and is_instance_valid(_thumb):
        var expected:float=float(SKIN.theme_constant(self,"thumb_opacity","AetherglassSlider"))/100.0*(1.0 if editable else 0.45)
        if _thumb.opacity_scale!=clampf(expected,0.0,1.0):_sync_theme()
        if has_focus():draw_style_box(get_focus_style(),Rect2(Vector2.ZERO,size))
        elif editable and (_hovered or _dragging):draw_style_box(get_focus_style(),get_thumb_rect())
func get_focus_style() -> StyleBox:
    if _focus_skin==null:
        _focus_skin=StyleBoxFlat.new()
        _focus_skin.draw_center=false
        _focus_skin.set_border_width_all(1)
        _focus_skin.set_corner_radius_all(8)
    _focus_skin.border_color=SKIN.theme_color(self,"focus","AetherglassSlider")
    return _focus_skin
func _sync_material() -> void:
    for panel in [_track,_fill,_thumb]:
        if is_instance_valid(panel):
            panel.shared_material=shared_material
            panel.local_material=local_material
func _sync_theme() -> void:
    if not is_instance_valid(_thumb):return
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
func _sync_layout() -> void:
    if not is_instance_valid(_thumb):return
    var height:=maxf(float(SKIN.theme_constant(self,"track_height","AetherglassSlider")),1.0)
    _track.position=Vector2(0,(size.y-height)*0.5)
    _track.size=Vector2(size.x,height)
    var thumb:=get_thumb_rect()
    _thumb.position=thumb.position
    _thumb.size=thumb.size
    var fill_width:=thumb.get_center().x
    _fill.position=_track.position
    _fill.size=Vector2(fill_width,height)
    if is_layout_rtl():
        _fill.position.x=fill_width
        _fill.size.x=maxf(size.x-fill_width,0.0)
