@tool
extends ColorRect
## One rounded draw, regardless of how many lights are active.
const SHADER := preload("res://addons/aetherglass/visualizers/visualizer.gdshader")
const PREFIXES := ["", "b_", "c_"] # Indexed in back-to-front order.

# Three adjacent pattern IDs share a program. A stack needs only the union of
# its groups, independent of order, colors, blend mode, phase and signal values.
const GROUP_SIZE := 3
const GROUP_COUNT := 15
const STACK_BIT := 1 << GROUP_COUNT
const FULL_LIBRARY := (STACK_BIT << 1) - 1
const CACHE_SIZE := 32
static var _variants: Dictionary[int, Shader] = {}

static func _shader(key: int) -> Shader:
    if _variants.has(key): return _variants[key]
    var defines := "#define AG_SELECT\n"
    if key & STACK_BIT: defines += "#define AETHERGLASS_STACK\n"
    for group in GROUP_COUNT:
        if key & (1 << group): defines += "#define AG_GROUP_%d\n" % group
    var variant := Shader.new()
    variant.code = defines + SHADER.code
    # Bound the cache even when browsing every combination. Active materials
    # retain their Shader independently of this lookup.
    if _variants.size() >= CACHE_SIZE: _variants.erase(_variants.keys()[0])
    _variants[key] = variant
    return variant

var _program := 0
var preset: AetherglassVisualizer:
    get: return _layers[0].preset if not _layers.is_empty() else null
var _layers: Array[Slot] = []
var _material := ShaderMaterial.new()
var _radius := 0.0
var _surface_alpha := 1.0
var _limit := 1.0

func _init() -> void:
    name = "Visualizer"
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    layout_direction = Control.LAYOUT_DIRECTION_LTR
    material = _material
    resized.connect(_resize)
    visibility_changed.connect(_sync_inputs)

func _enter_tree() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _material.set_shader_parameter("quad_size", size)
    for layer in _layers: layer.observe()
    _refresh()

func _exit_tree() -> void:
    for layer in _layers: layer.release()

func configure(source: AetherglassMaterial) -> void:
    if source.overlays.is_empty() and _layers.size() == 1 and preset == source.visualizer: return
    var looks := source.get_visualizers()
    var limit := source.stack_limit if looks.size() > 1 else 1.0
    var same := looks.size() == _layers.size()
    for i in looks.size():
        if not same or _layers[i].preset != looks[i]:
            same = false
            break
    if not same:
        # Retain animation phase when an artist moves a preset up or down.
        var ordered: Array[Slot] = []
        for look in looks:
            var slot: Slot
            for existing in _layers:
                if existing.preset == look and not ordered.has(existing):
                    slot = existing
                    break
            if slot == null:
                slot = Slot.new(look, _material, _refresh)
            ordered.append(slot)
        for old in _layers:
            if not ordered.has(old): old.release()
        _layers = ordered
        _sync_shader()
        if _program & STACK_BIT: _material.set_shader_parameter("layer_count", _layers.size())
        for i in _layers.size():
            _layers[i].assign(PREFIXES[i])
            if is_inside_tree(): _layers[i].observe()
    elif limit == _limit:
        return
    _limit = limit
    if is_inside_tree(): _refresh()

func set_mask(glass: AetherglassStyle) -> void:
    if _radius != glass.corner_radius:
        _radius = glass.corner_radius
        _material.set_shader_parameter("corner_radius", _radius)
    var alpha := glass.opacity * glass.tint.a
    if _surface_alpha == alpha: return
    _surface_alpha = alpha
    if is_inside_tree(): _refresh()

func _resize() -> void:
    _material.set_shader_parameter("quad_size", size)
    _sync_inputs()

func _sync_shader() -> void:
    var key := STACK_BIT if _layers.size() > 1 else 0
    if not _layers.is_empty() and preset.input._preview_all_patterns:
        key = FULL_LIBRARY
    else:
        for layer in _layers:
            key |= 1 << floori(float(layer.preset.pattern) / GROUP_SIZE)
    if key == _program: return
    _program = key
    _material.shader = _shader(key)
    _material.set_shader_parameter("quad_size", size)
    _material.set_shader_parameter("corner_radius", _radius)

func _refresh() -> void:
    _sync_shader()
    var total := 0.0
    for layer in _layers: total += layer.weight()
    # Apply film opacity after mixing lights. Fading the glass must not change
    # the relative contribution of a foreground Normal or Multiply layer.
    var stacked := _layers.size() > 1
    var scale_by := _limit / total if total > _limit else 1.0
    if stacked: _material.set_shader_parameter("stack_peak", _limit)
    self_modulate.a = _surface_alpha if stacked else 1.0
    for layer in _layers: layer.set_weight(scale_by if stacked else _surface_alpha)
    visible = _surface_alpha > 0.0 and scale_by > 0.0 and total > 0.0
    _sync_inputs()

func _sync_inputs() -> void:
    var active := is_visible_in_tree() and size.x > 0.0 and size.y > 0.0
    for layer in _layers: layer.sync_input(active)

# Independent preset state. Input.sampled is shared between all its consumers.
class Slot:
    const Pattern = AetherglassVisualizer.Pattern
    const Mapping = AetherglassVisualizer.Mapping
    const Quality = AetherglassVisualizer.Quality

    var preset: AetherglassVisualizer
    var _material: ShaderMaterial
    var _changed: Callable
    var _prefix: String
    var _drive_key: StringName
    var _time_key: StringName
    var _listening: AetherglassVisualizerInput
    var _moving := false
    var _phase := 0.0
    var _previous := 0.0
    var _drive := Vector4.ZERO
    var _spectrum := PackedFloat32Array()

    func _init(look: AetherglassVisualizer, target: ShaderMaterial, changed: Callable) -> void:
        preset = look
        _phase = preset.speed * preset.input.elapsed
        _material = target
        _changed = changed

    func assign(prefix: String) -> void:
        _prefix = prefix
        _drive_key = StringName(prefix + "drive")
        _time_key = StringName(prefix + "phase")
        _material.set_shader_parameter(_time_key, _phase)
        _material.set_shader_parameter(_drive_key, _drive)
        _spectrum.clear()

    func observe() -> void:
        if not preset.changed.is_connected(_on_edit): preset.changed.connect(_on_edit)
        _upload()

    func release() -> void:
        _detach()
        if preset.changed.is_connected(_on_edit): preset.changed.disconnect(_on_edit)

    func _on_edit() -> void:
        _upload()
        _changed.call()

    func _upload() -> void:
        if weight() <= 0.0: return
        _material.set_shader_parameter(_prefix + "algorithm", preset.pattern)
        _material.set_shader_parameter(_prefix + "economy", preset.quality == Quality.ECONOMY)
        _material.set_shader_parameter(_prefix + "shadow", preset.shadow)
        _material.set_shader_parameter(_prefix + "midtone", preset.midtone)
        _material.set_shader_parameter(_prefix + "highlight", preset.highlight)
        _material.set_shader_parameter(_prefix + "pattern_scale", preset.pattern_scale)
        _material.set_shader_parameter(_prefix + "aspect_correction", preset.aspect_correction)
        _material.set_shader_parameter(_prefix + "spectrum_gain", preset.gain if preset.mapping == Mapping.ALL else 0.0)
        if not _prefix.is_empty(): _material.set_shader_parameter(_prefix + "blend", preset.blend)
        var axis := Vector2.from_angle(deg_to_rad(preset.gradient_angle))
        _material.set_shader_parameter(_prefix + "gradient", Vector4(preset.gradient, preset.gradient_strength, axis.x, axis.y))
        _render_frame()

    func weight() -> float:
        return preset.intensity if preset.enabled else 0.0

    func set_weight(scale_by: float) -> void:
        _material.set_shader_parameter(_prefix + "intensity", weight() * scale_by)

    func _detach() -> void:
        if _listening != null:
            _listening._unsubscribe(_render_frame, _moving)
            _listening = null

    func sync_input(active: bool) -> void:
        if not active or weight() <= 0.0 or preset.quality == Quality.STILL:
            _detach()
            return
        var animate := preset.speed > 0.0
        if _listening == preset.input and animate == _moving: return
        _detach()
        _listening = preset.input
        _moving = animate
        _previous = _listening.elapsed
        _listening._subscribe(_render_frame, _moving)
        _render_frame()

    func _render_frame() -> void:
        var source := preset.input
        if _listening == source and _moving and source.elapsed != _previous:
            _phase += maxf(source.elapsed - _previous, 0.0) * preset.speed
            _previous = source.elapsed
            _material.set_shader_parameter(_time_key, _phase)
        var levels := source.levels
        var event := source.impulse
        match preset.mapping:
            Mapping.LOW, Mapping.MID, Mapping.HIGH:
                levels = Vector3.ONE * levels[preset.mapping - 1]
                event = 0.0
            Mapping.EVENT:
                levels = Vector3.ZERO
            Mapping.INVERT_LOW:
                levels = Vector3.ONE * (1.0 - levels.x)
                event = 0.0
        var drive := (Vector4(levels.x, levels.y, levels.z, event) * preset.gain).clampf(0.0, 1.0)
        if drive != _drive:
            _drive = drive
            _material.set_shader_parameter(_drive_key, drive)
        if (preset.pattern == Pattern.CIRCULAR_SPECTRUM or preset.pattern == Pattern.EQUALIZER) and preset.mapping == Mapping.ALL and source.spectrum != _spectrum:
            _spectrum = source.spectrum.duplicate()
            _material.set_shader_parameter(_prefix + "spectrum", _spectrum)
