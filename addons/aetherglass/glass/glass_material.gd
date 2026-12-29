@tool
@icon("res://addons/aetherglass/icons/aetherglass.png")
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
## Leave empty for the original glass with no procedural layer.
@export var visualizer: AetherglassVisualizer:
    set(value):
        if visualizer == value: return
        visualizer = value
        emit_changed()
## Up to two more lights, back to front. Reassign after editing the array in code.
@export var overlays: Array[AetherglassVisualizer] = []:
    set(value):
        if value.size() > 2:
            push_warning("Aetherglass supports one visualizer plus two overlays.")
            return
        overlays = value.duplicate()
        emit_changed()
## Total light budget when two or more presets are assigned. Zero mutes the stack.
@export_range(0.0, 1.0, 0.01) var stack_limit := 0.65:
    set(value):
        var next := clampf(value, 0.0, 1.0) if is_finite(value) else 0.0
        if next == stack_limit: return
        stack_limit = next
        emit_changed()
## An optional host CanvasItem material, composited after any built-in visualizer.
@export var custom_effect: ShaderMaterial:
    set(value):
        if custom_effect == value: return
        if custom_effect != null: custom_effect.changed.disconnect(_observe_shader)
        custom_effect = value
        if custom_effect != null: custom_effect.changed.connect(_observe_shader)
        _observe_shader()
@export var custom_effect_enabled := true:
    set(value):
        if custom_effect_enabled == value: return
        custom_effect_enabled = value
        emit_changed()
@export var tint_color:Color=Color.WHITE:
    set(value):
        tint_color=Color(maxf(value.r,0.0) if is_finite(value.r) else 1.0,maxf(value.g,0.0) if is_finite(value.g) else 1.0,maxf(value.b,0.0) if is_finite(value.b) else 1.0,1.0)
        _rebuild()
@export_range(0.0,1.0,0.01) var tint_strength:float=0.0:
    set(value):
        tint_strength=clampf(value,0.0,1.0) if is_finite(value) else 0.0
        _rebuild()
@export_group("Solid Base")
## Independent RGB below the glass, including under a fully transparent overlay.
@export_color_no_alpha var base_color := Color.WHITE:
    set(value):
        if not (is_finite(value.r) and is_finite(value.g) and is_finite(value.b)): return
        var rgb := Color(value, 1.0).clamp()
        if base_color == rgb: return
        base_color = rgb
        emit_changed()
## Zero keeps the original surface. Raise to one for opaque resource color.
@export_range(0.0, 1.0, 0.01) var base_opacity := 0.0:
    set(value):
        var alpha := clampf(value, 0.0, 1.0) if is_finite(value) else 0.0
        if base_opacity == alpha: return
        base_opacity = alpha
        emit_changed()

var _custom_shader: Shader
var _style:AetherglassStyle
var _watched_style:AetherglassStyle
var _watched_effects:AetherglassEffectStyle
func _init() -> void:
    _observe()

func _observe_shader() -> void:
    if _custom_shader != null:
        if _custom_shader.changed.is_connected(_bind_first_code):
            _custom_shader.changed.disconnect(_bind_first_code)
        else:
            _custom_shader.changed.disconnect(emit_changed)
    _custom_shader = custom_effect.shader if custom_effect != null else null
    if _custom_shader != null:
        _custom_shader.changed.connect(_bind_first_code if _custom_shader.code.is_empty() else emit_changed)
    emit_changed()

func _bind_first_code() -> void:
    if _custom_shader.code.is_empty(): return
    # A shader assigned before its first code has no render handle yet.
    # Rebind it once so an existing ShaderMaterial also picks up the new handle.
    custom_effect.shader = _custom_shader

func _observe() -> void:
    if _watched_style!=glass_style:
        if _watched_style!=null and _watched_style.changed.is_connected(_rebuild):_watched_style.changed.disconnect(_rebuild)
        _watched_style=glass_style
        if _watched_style!=null:_watched_style.changed.connect(_rebuild)
    if _watched_effects!=effects:
        if _watched_effects!=null and _watched_effects.changed.is_connected(emit_changed):_watched_effects.changed.disconnect(emit_changed)
        _watched_effects=effects
        if _watched_effects!=null:_watched_effects.changed.connect(emit_changed)
func _rebuild() -> void:
    _style=null
    emit_changed()
func resolve_style() -> AetherglassStyle:
    if _style==null:
        _style=glass_style.duplicate() if glass_style!=null else AetherglassStyle.new()
        _style.tint*=Color.WHITE.lerp(tint_color,tint_strength)
    return _style
## Ordered snapshot. Change the resources directly, or use set_visualizers to reorder.
func get_visualizers() -> Array[AetherglassVisualizer]:
    var layers: Array[AetherglassVisualizer] = []
    if visualizer != null: layers.append(visualizer)
    for overlay in overlays:
        if overlay != null and layers.size() < 3: layers.append(overlay)
    return layers

## Replace the stack atomically so moving an active layer preserves its phase.
func set_visualizers(layers: Array[AetherglassVisualizer]) -> bool:
    if layers.size() > 3 or layers.has(null): return false
    var blocked := is_blocking_signals()
    set_block_signals(true)
    visualizer = layers[0] if not layers.is_empty() else null
    overlays = layers.slice(1)
    set_block_signals(blocked)
    if not blocked: emit_changed()
    return true

## Explicit local copy, including nested Resources, for host-owned edits.
func make_local() -> AetherglassMaterial:
    var copy:=AetherglassMaterial.new()
    copy.glass_style=glass_style.duplicate() if glass_style!=null else null
    copy.effects=effects.duplicate() if effects!=null else null
    if visualizer != null:
        copy.visualizer = visualizer.duplicate()
        copy.visualizer.input = visualizer.input
    for overlay in overlays:
        var layer := overlay.duplicate() as AetherglassVisualizer if overlay != null else null
        if layer != null: layer.input = overlay.input
        copy.overlays.append(layer)
    copy.stack_limit = stack_limit
    if custom_effect != null: copy.custom_effect = custom_effect.duplicate()
    copy.custom_effect_enabled = custom_effect_enabled
    copy.tint_color=tint_color
    copy.tint_strength=tint_strength
    copy.base_color = base_color
    copy.base_opacity = base_opacity
    return copy
