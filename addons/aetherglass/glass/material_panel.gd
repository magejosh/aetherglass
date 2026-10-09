@tool
class_name AetherglassMaterialPanel
extends AetherglassEffectPanel
const BINDING=preload("res://addons/aetherglass/widgets/material_binding.gd")
@export var shared_material:AetherglassMaterial:
    set(value):
        shared_material=value
        _bind_material()
@export var local_material:AetherglassMaterial:
    set(value):
        local_material=value
        _bind_material()
@export_range(0.0,64.0,1.0) var content_padding:float=18.0:
    set(value):
        content_padding=maxf(value,0.0)
        _padding_skin=null
        if is_node_ready():_sync_padding()
@export_range(-1.0,64.0,1.0) var radius_override:float=-1.0:
    set(value):
        radius_override=maxf(value,-1.0)
        _bind_material()
@export_range(0.0,1.0,0.01) var opacity_scale:float=1.0:
    set(value):
        opacity_scale=clampf(value,0.0,1.0)
        _bind_material()
@export var tint_scale:Color=Color.WHITE:
    set(value):
        tint_scale=value
        _bind_material()
var _binding=BINDING.new()
var _padding_skin:StyleBoxEmpty
func _ready() -> void:
    super._ready()
    _bind_material()
func _exit_tree() -> void:
    _binding.release()
func _bind_material() -> void:
    if _binding!=null and is_node_ready():_binding.configure(shared_material,local_material,_apply_material)
func _apply_material(source:AetherglassMaterial) -> void:
    var style:=source.resolve_style()
    if radius_override>=0.0 or opacity_scale!=1.0 or tint_scale!=Color.WHITE:
        style=style.duplicate()
        if radius_override>=0.0:style.corner_radius=radius_override
        style.opacity*=opacity_scale
        style.tint*=tint_scale
    glass_style=style
    effects=source.effects
func _sync_padding() -> void:
    if _padding_skin==null:
        _padding_skin=StyleBoxEmpty.new()
        for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:_padding_skin.set_content_margin(side,content_padding)
    if not has_theme_stylebox_override("panel") or get_theme_stylebox("panel")!=_padding_skin:add_theme_stylebox_override("panel",_padding_skin)
