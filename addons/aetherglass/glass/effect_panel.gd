@tool
class_name AetherglassEffectPanel
extends AetherglassPanel
## Optional live-glass effects; null or disabled effects use the original shader.
const EFFECT_SHADER: Shader = preload("res://addons/aetherglass/glass/effect_glass.gdshader")
@export var effects: AetherglassEffectStyle:
    set(value):
        effects = value
        _observe_effects()
        _sync_surface()
var elapsed: float = 0.0
var _observed_effects: AetherglassEffectStyle
var _colors := PackedColorArray()
var _powers := PackedFloat32Array()
func _ready() -> void:
    _observe_effects()
    super._ready()
func _observe_effects() -> void:
    if _observed_effects == effects:
        return
    if _observed_effects != null and _observed_effects.changed.is_connected(_sync_surface):
        _observed_effects.changed.disconnect(_sync_surface)
    _observed_effects = effects
    if _observed_effects != null:
        _observed_effects.changed.connect(_sync_surface)
func _notification(what: int) -> void:
    super._notification(what)
    if what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready():
        _sync_motion()
func _sync_surface() -> void:
    super._sync_surface()
    if not is_instance_valid(_glass_material):
        return
    var style: AetherglassStyle = glass_style if glass_style != null else DEFAULT_STYLE
    var enabled: bool = effects != null and (effects.edge_light_enabled or effects.frost_drift_enabled)
    if style.live_backdrop and enabled:
        _glass_material.shader = EFFECT_SHADER
        apply_effects()
    _sync_motion()
## Refresh bounded configuration immediately; normal edits arrive through Resource.changed.
func apply_effects() -> void:
    if effects == null or _glass_material == null or _glass_material.shader != EFFECT_SHADER:
        return
    _colors = effects.palette.duplicate()
    _powers = PackedFloat32Array()
    if _colors.is_empty():
        _colors.append(Color.WHITE)
    for i in range(_colors.size()):
        _powers.append(effects.intensities[i] if i < effects.intensities.size() else 1.0)
    var values := {
        "edge_light_enabled": effects.edge_light_enabled,
        "frost_drift_enabled": effects.frost_drift_enabled,
        "edge_brightness": effects.brightness,
        "edge_spread": effects.spread_px,
        "drift_amount": effects.drift_amount,
        "drift_speed": effects.drift_speed,
        "effect_time": elapsed,
    }
    for key in values:
        _glass_material.set_shader_parameter(key, values[key])
    _upload_palette()
func _upload_palette() -> void:
    var colors := _colors.duplicate()
    var powers := _powers.duplicate()
    var count := colors.size()
    var multi: bool = effects.palette_mode == AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
    if effects.palette_mode == AetherglassEffectStyle.PaletteMode.CYCLE:
        var phase: float = elapsed * effects.cycle_speed
        var first: int = int(floor(phase)) % count
        var second: int = (first + 1) % count
        var blend: float = smoothstep(0.0, 1.0, fmod(phase, 1.0))
        colors[0] = _colors[first].lerp(_colors[second], blend)
        powers[0] = lerpf(_powers[first], _powers[second], blend)
    if not multi:
        count = 1
    colors.resize(8)
    powers.resize(8)
    _glass_material.set_shader_parameter("palette_count", count)
    _glass_material.set_shader_parameter("simultaneous", multi)
    _glass_material.set_shader_parameter("light_colors", colors)
    _glass_material.set_shader_parameter("light_intensities", powers)
func _sync_motion() -> void:
    var moving := false
    if is_instance_valid(_glass_material) and _glass_material.shader == EFFECT_SHADER and effects != null and effects.motion_enabled:
        var style: AetherglassStyle = glass_style if glass_style != null else DEFAULT_STYLE
        var drift: bool = effects.frost_drift_enabled and style.diffusion_enabled and effects.drift_amount > 0.0 and effects.drift_speed > 0.0
        var cycle: bool = effects.edge_light_enabled and effects.brightness > 0.0 and effects.palette_mode == AetherglassEffectStyle.PaletteMode.CYCLE and effects.cycle_speed > 0.0 and _colors.size() > 1
        moving = (drift or cycle) and is_visible_in_tree()
    set_process(moving)
func _process(delta: float) -> void:
    if not is_processing() or effects == null:
        return
    elapsed += delta
    if effects.frost_drift_enabled:
        _glass_material.set_shader_parameter("effect_time", elapsed)
    if effects.edge_light_enabled and effects.palette_mode == AetherglassEffectStyle.PaletteMode.CYCLE:
        _upload_palette()
