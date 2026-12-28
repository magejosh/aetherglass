@tool
class_name AetherglassEffectPanel
extends AetherglassPanel
## Optional live-glass effects; null or disabled effects use the original shader.
const EFFECT_SHADER: Shader = preload("res://addons/aetherglass/glass/effect_glass.gdshader")
@export var effects: AetherglassEffectStyle:
    set(value):
        effects = value
        if is_inside_tree():
            _observe_effects()
            _effects_changed()
var elapsed: float = 0.0
var _observed_effects: AetherglassEffectStyle
var _palette_mode := -1
var _colors := PackedColorArray()
var _powers := PackedFloat32Array()
var _drifting := false
var _cycling := false
var _cycle_colors := PackedColorArray()
var _cycle_powers := PackedFloat32Array()
func _ready() -> void:
    _observe_effects()
    super._ready()
func _observe_effects() -> void:
    if _observed_effects == effects:
        return
    if _observed_effects != null and _observed_effects.changed.is_connected(_effects_changed):
        _observed_effects.changed.disconnect(_effects_changed)
    _observed_effects = effects
    if _observed_effects != null:
        _observed_effects.changed.connect(_effects_changed)
func _notification(what: int) -> void:
    match what:
        NOTIFICATION_VISIBILITY_CHANGED:
            if is_node_ready(): _sync_motion()
        NOTIFICATION_EXIT_TREE:
            if _observed_effects != null:
                _observed_effects.changed.disconnect(_effects_changed)
                _observed_effects = null
            set_process(false)
        NOTIFICATION_POST_ENTER_TREE:
            if is_node_ready():
                _observe_effects()
                _effects_changed()
func _shader_for(style: AetherglassStyle) -> Shader:
    if style.live_backdrop and effects != null and (effects.edge_light_enabled or effects.frost_drift_enabled):
        return EFFECT_SHADER
    return super._shader_for(style)

func _effects_changed() -> void:
    if not is_instance_valid(_glass_material):
        return
    var style: AetherglassStyle = glass_style if glass_style != null else DEFAULT_STYLE
    if _glass_material.shader != _shader_for(style):
        _sync_surface()
    elif _glass_material.shader == EFFECT_SHADER:
        apply_effects()
        _sync_motion()

func _sync_surface() -> void:
    var previous: Shader = _glass_material.shader if _glass_material else null
    super._sync_surface()
    if is_instance_valid(_glass_material):
        if previous != EFFECT_SHADER and _glass_material.shader == EFFECT_SHADER:
            _palette_mode = -1
            apply_effects()
        _sync_motion()

## Refresh bounded configuration immediately; normal edits arrive through Resource.changed.
func apply_effects() -> void:
    if effects == null or _glass_material == null or _glass_material.shader != EFFECT_SHADER:
        return
    var palette_changed := _colors.is_empty() or _colors != effects.palette or _powers != effects.intensities
    if palette_changed:
        _colors = effects.palette.duplicate()
        _powers = PackedFloat32Array()
        if _colors.is_empty():
            _colors.append(Color.WHITE)
        for i in range(_colors.size()):
            _powers.append(effects.intensities[i] if i < effects.intensities.size() else 1.0)
        _cycle_colors = _colors.duplicate()
        _cycle_powers = _powers.duplicate()
        _cycle_colors.resize(8)
        _cycle_powers.resize(8)
    _glass_material.set_shader_parameter("edge_light_enabled", effects.edge_light_enabled)
    _glass_material.set_shader_parameter("frost_drift_enabled", effects.frost_drift_enabled)
    _glass_material.set_shader_parameter("edge_brightness", effects.brightness)
    _glass_material.set_shader_parameter("edge_spread", effects.spread_px)
    _glass_material.set_shader_parameter("drift_amount", effects.drift_amount)
    _glass_material.set_shader_parameter("drift_speed", effects.drift_speed)
    _glass_material.set_shader_parameter("effect_time", elapsed)
    # A brightness signal need not upload both arrays again. A cycle also depends on phase.
    if palette_changed or _palette_mode != effects.palette_mode or effects.palette_mode == AetherglassEffectStyle.PaletteMode.CYCLE:
        _palette_mode = effects.palette_mode
        var multi := _palette_mode == AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
        _glass_material.set_shader_parameter("palette_count", _colors.size() if multi else 1)
        _glass_material.set_shader_parameter("simultaneous", multi)
        _upload_palette()

func _upload_palette() -> void:
    if effects.palette_mode == AetherglassEffectStyle.PaletteMode.CYCLE:
        var phase := elapsed * effects.cycle_speed
        var first := int(floor(phase)) % _colors.size()
        var second := (first + 1) % _colors.size()
        var blend := smoothstep(0.0, 1.0, fmod(phase, 1.0))
        _cycle_colors[0] = _colors[first].lerp(_colors[second], blend)
        _cycle_powers[0] = lerpf(_powers[first], _powers[second], blend)
    else:
        _cycle_colors[0] = _colors[0]
        _cycle_powers[0] = _powers[0]
    _glass_material.set_shader_parameter("light_colors", _cycle_colors)
    _glass_material.set_shader_parameter("light_intensities", _cycle_powers)

func _sync_motion() -> void:
    _drifting = false
    _cycling = false
    if is_instance_valid(_glass_material) and _glass_material.shader == EFFECT_SHADER and effects != null and effects.motion_enabled:
        var style: AetherglassStyle = glass_style if glass_style != null else DEFAULT_STYLE
        _drifting = effects.frost_drift_enabled and style.diffusion_enabled and effects.drift_amount > 0.0 and effects.drift_speed > 0.0
        _cycling = effects.edge_light_enabled and effects.brightness > 0.0 and effects.palette_mode == AetherglassEffectStyle.PaletteMode.CYCLE and effects.cycle_speed > 0.0 and _colors.size() > 1
    set_process((_drifting or _cycling) and _surface.visible and is_visible_in_tree())
func _process(delta: float) -> void:
    if not is_processing() or effects == null:
        return
    elapsed += delta
    if _drifting:
        _glass_material.set_shader_parameter("effect_time", elapsed)
    if _cycling:
        _upload_palette()
