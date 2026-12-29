@tool
class_name AetherglassCheckBox
extends CheckBox
const SKIN=preload("res://addons/aetherglass/widgets/widget_skin.gd")
const MARK=preload("res://addons/aetherglass/widgets/check_mark.gd")
@export var shared_material:AetherglassMaterial:
    set(value):
        shared_material=value
        _sync_material()
@export var local_material:AetherglassMaterial:
    set(value):
        local_material=value
        _sync_material()
@export_range(0.0,24.0,1.0) var content_padding:float=2.0:
    set(value):
        content_padding=maxf(value,0.0)
        if is_node_ready():
            SKIN.apply(self,content_padding)
            _sync_layout()
var _glass:AetherglassMaterialPanel
var _mark:Control
func _ready() -> void:
    SKIN.apply(self,content_padding)
    var empty:=SKIN.empty_icon(26)
    for key in ["checked","unchecked","checked_disabled","unchecked_disabled","radio_checked","radio_unchecked","radio_checked_disabled","radio_unchecked_disabled"]:add_theme_icon_override(key,empty)
    _glass = SKIN.layer("CheckGlass", 6.0)
    _glass.interaction_target = self
    _sync_material()
    add_child(_glass,false,Node.INTERNAL_MODE_FRONT)
    _mark=MARK.new()
    _mark.layout_direction = Control.LAYOUT_DIRECTION_LTR
    _mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(_mark,false,Node.INTERNAL_MODE_BACK)
    toggled.connect(func(_checked:bool):_mark.checked=button_pressed)
    resized.connect(_sync_layout)
    _sync_layout()
    _mark.checked=button_pressed
    _sync_theme()
func _sync_material() -> void:
    if is_instance_valid(_glass):
        _glass.shared_material=shared_material
        _glass.local_material=local_material
func _sync_layout() -> void:
    var x := size.x - content_padding - 26.0 if is_layout_rtl() else content_padding
    _glass.size = Vector2(26,26)
    _glass.position = Vector2(x, maxf((size.y - 26.0) * 0.5, 0.0))
    _mark.size = _glass.size
    _mark.position = _glass.position

func _notification(what:int) -> void:
    if what==NOTIFICATION_THEME_CHANGED and is_node_ready():_sync_theme()
    if what == NOTIFICATION_LAYOUT_DIRECTION_CHANGED and is_node_ready(): _sync_layout()
    if what==NOTIFICATION_DRAW and is_instance_valid(_mark):
        if _mark.checked != button_pressed: _mark.checked = button_pressed
        var alpha:=0.45 if disabled else 1.0
        if _glass.opacity_scale!=alpha:_glass.opacity_scale=alpha
        _mark.modulate=Color(1,1,1,alpha)
func _sync_theme() -> void:
    if is_instance_valid(_mark):_mark.color=SKIN.theme_color(self,"checkmark","AetherglassCheckBox")
