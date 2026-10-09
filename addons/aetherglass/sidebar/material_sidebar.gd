@tool
class_name AetherglassMaterialSidebar
extends AetherglassSidebar
@export var shared_material:AetherglassMaterial:
    set(value):
        shared_material=value
        _sync_material()
@export var local_material:AetherglassMaterial:
    set(value):
        local_material=value
        _sync_material()
func _create_panel() -> AetherglassPanel:
    var panel:=AetherglassMaterialPanel.new()
    panel.radius_override=12.0
    return panel
func _ready() -> void:
    super._ready()
    _sync_material()
func _sync_material() -> void:
    if is_instance_valid(_panel):
        var panel:=_panel as AetherglassMaterialPanel
        panel.shared_material=shared_material
        panel.local_material=local_material
