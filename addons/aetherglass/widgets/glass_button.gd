@tool
class_name AetherglassButton
extends Button
const SKIN=preload("res://addons/aetherglass/widgets/widget_skin.gd")
@export var shared_material:AetherglassMaterial:
    set(value):
        shared_material=value
        _sync_material()
@export var local_material:AetherglassMaterial:
    set(value):
        local_material=value
        _sync_material()
var _glass:AetherglassMaterialPanel
func _ready() -> void:
    SKIN.apply(self)
    _glass = SKIN.layer("ButtonGlass", 8.0)
    _glass.interaction_target = self
    _sync_material()
    add_child(_glass,false,Node.INTERNAL_MODE_FRONT)
    resized.connect(_sync_layout)
    _sync_layout()
func _sync_material() -> void:
    if is_instance_valid(_glass):
        _glass.shared_material=shared_material
        _glass.local_material=local_material
func _sync_layout() -> void:
    _glass.size=size
    _glass.position=Vector2.ZERO
