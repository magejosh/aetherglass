@tool
class_name AetherglassMaterial
extends Resource
## Share this Resource deliberately; local_material replaces the whole appearance.
@export var glass_style:AetherglassStyle=AetherglassStyle.new():
    set(value):
        glass_style=value
        _observe()
        _rebuild()
@export var effects:AetherglassEffectStyle=AetherglassEffectStyle.new():
    set(value):
        effects=value
        _observe()
        emit_changed()
@export var tint_color:Color=Color.WHITE:
    set(value):
        tint_color=Color(maxf(value.r,0.0) if is_finite(value.r) else 1.0,maxf(value.g,0.0) if is_finite(value.g) else 1.0,maxf(value.b,0.0) if is_finite(value.b) else 1.0,1.0)
        _rebuild()
@export_range(0.0,1.0,0.01) var tint_strength:float=0.0:
    set(value):
        tint_strength=clampf(value,0.0,1.0) if is_finite(value) else 0.0
        _rebuild()
var _style:AetherglassStyle
var _watched_style:AetherglassStyle
var _watched_effects:AetherglassEffectStyle
func _init() -> void:
    _observe()
func _observe() -> void:
    if _watched_style!=glass_style:
        if _watched_style!=null and _watched_style.changed.is_connected(_rebuild):_watched_style.changed.disconnect(_rebuild)
        _watched_style=glass_style
        if _watched_style!=null:_watched_style.changed.connect(_rebuild)
    if _watched_effects!=effects:
        if _watched_effects!=null and _watched_effects.changed.is_connected(_effects_changed):_watched_effects.changed.disconnect(_effects_changed)
        _watched_effects=effects
        if _watched_effects!=null:_watched_effects.changed.connect(_effects_changed)
func _effects_changed() -> void:
    emit_changed()
func _rebuild() -> void:
    _style=null
    emit_changed()
func resolve_style() -> AetherglassStyle:
    if _style==null:
        _style=glass_style.duplicate() if glass_style!=null else AetherglassStyle.new()
        var film:=Color(maxf(tint_color.r,0.0),maxf(tint_color.g,0.0),maxf(tint_color.b,0.0),1.0)
        _style.tint*=Color.WHITE.lerp(film,tint_strength)
    return _style
## Explicit local copy, including nested Resources, for host-owned edits.
func make_local() -> AetherglassMaterial:
    var copy:=AetherglassMaterial.new()
    copy.glass_style=glass_style.duplicate() if glass_style!=null else null
    copy.effects=effects.duplicate() if effects!=null else null
    copy.tint_color=tint_color
    copy.tint_strength=tint_strength
    return copy
