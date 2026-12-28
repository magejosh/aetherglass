@tool
extends ColorRect
## A child of GlassSurface. Both live and flat glass keep their own original shader.
const SHADER := preload("res://addons/aetherglass/visualizers/visualizer.gdshader")
const Pattern = AetherglassVisualizer.Pattern
const Mapping = AetherglassVisualizer.Mapping
const Quality = AetherglassVisualizer.Quality

var preset: AetherglassVisualizer
var _material := ShaderMaterial.new()
var _listening: AetherglassVisualizerInput
var _moving := false
var _phase := 0.0
var _previous := 0.0
var _drive := Vector4.ZERO
var _spectrum := PackedFloat32Array()
var _surface_alpha := 1.0

func _init() -> void:
    name = "Visualizer"
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    layout_direction = Control.LAYOUT_DIRECTION_LTR
    _material.shader = SHADER
    material = _material
    resized.connect(_resize)
    visibility_changed.connect(_sync_input)

func _enter_tree() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _resize()
    preset.changed.connect(_refresh)
    _refresh()

func _exit_tree() -> void:
    _detach()
    preset.changed.disconnect(_refresh)

func configure(style: AetherglassVisualizer) -> void:
    if preset == style:
        return
    if is_inside_tree():
        preset.changed.disconnect(_refresh)
    preset = style
    _phase = preset.speed * preset.input.elapsed
    _material.set_shader_parameter("phase", _phase)
    if is_inside_tree():
        preset.changed.connect(_refresh)
        _refresh()

func set_mask(glass: AetherglassStyle) -> void:
    _surface_alpha = glass.opacity * glass.tint.a
    _material.set_shader_parameter("corner_radius", glass.corner_radius)
    _material.set_shader_parameter("intensity", preset.intensity * _surface_alpha)

func _resize() -> void:
    _material.set_shader_parameter("quad_size", size)
    _sync_input()

func _refresh() -> void:
    visible = preset.enabled and preset.intensity > 0.0
    if visible:
        _material.set_shader_parameter("algorithm", preset.pattern)
        _material.set_shader_parameter("economy", preset.quality == Quality.ECONOMY)
        _material.set_shader_parameter("shadow", preset.shadow)
        _material.set_shader_parameter("midtone", preset.midtone)
        _material.set_shader_parameter("highlight", preset.highlight)
        _material.set_shader_parameter("intensity", preset.intensity * _surface_alpha)
        _material.set_shader_parameter("pattern_scale", preset.pattern_scale)
        _material.set_shader_parameter("aspect_correction", preset.aspect_correction)
        _material.set_shader_parameter("spectrum_gain", preset.gain if preset.mapping == Mapping.ALL else 0.0)
        _sync_input(true)

func _detach() -> void:
    if _listening != null:
        _listening._unsubscribe(_render_frame, _moving)
        _listening = null

func _sync_input(refresh := false) -> void:
    if preset == null or not is_visible_in_tree() or size.x <= 0 or size.y <= 0 or preset.quality == Quality.STILL:
        _detach()
        if refresh: _render_frame()
        return
    var animate := preset.speed > 0.0
    if _listening == preset.input and animate == _moving:
        if refresh: _render_frame()
        return
    _detach()
    _listening = preset.input
    _moving = animate
    _previous = _listening.elapsed
    _listening._subscribe(_render_frame, _moving)
    _render_frame()

func _render_frame() -> void:
    var source := preset.input
    if _listening != null and _moving and source.elapsed != _previous:
        _phase += maxf(source.elapsed - _previous, 0.0) * preset.speed
        _previous = source.elapsed
        _material.set_shader_parameter("phase", _phase)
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
        _material.set_shader_parameter("drive", drive)
    if preset.pattern == Pattern.CIRCULAR_SPECTRUM and preset.mapping == Mapping.ALL and source.spectrum != _spectrum:
        _spectrum = source.spectrum.duplicate()
        _material.set_shader_parameter("spectrum", _spectrum)
