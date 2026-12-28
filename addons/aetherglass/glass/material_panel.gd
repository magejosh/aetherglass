@tool
class_name AetherglassMaterialPanel
extends AetherglassEffectPanel
const VISUAL_LAYER = preload("res://addons/aetherglass/visualizers/visualizer_layer.gd")
const BINDING=preload("res://addons/aetherglass/widgets/material_binding.gd")
@export var shared_material:AetherglassMaterial:
    set(value):
        if shared_material == value: return
        shared_material=value
        _bind_material()
@export var local_material:AetherglassMaterial:
    set(value):
        if local_material == value: return
        local_material=value
        _bind_material()
@export_range(0.0,64.0,1.0) var content_padding:float=18.0:
    set(value):
        content_padding=maxf(value,0.0)
        _padding_skin=null
        if is_node_ready():_sync_padding()
@export_range(-1.0,64.0,1.0) var radius_override:float=-1.0:
    set(value):
        if radius_override == value: return
        radius_override=maxf(value,-1.0) if is_finite(value) else -1.0
        _resolved = null
        _bind_material()
@export_range(0.0,1.0,0.01) var opacity_scale:float=1.0:
    set(value):
        if opacity_scale == value: return
        opacity_scale=clampf(value,0.0,1.0) if is_finite(value) else 1.0
        _resolved = null
        _bind_material()
@export var tint_scale:Color=Color.WHITE:
    set(value):
        if tint_scale == value: return
        tint_scale=value
        _resolved = null
        _bind_material()
var _binding=BINDING.new()
var _padding_skin:StyleBoxEmpty
var _base_skin: StyleBoxFlat
var _resolved: AetherglassStyle
var _layer_style: AetherglassStyle
var _visual_layer: VISUAL_LAYER
var _custom_layer: Panel

func _enter_tree() -> void:
    _bind_material()

func _ready() -> void:
    super._ready()
    if _binding.observed.base_opacity > 0.0:
        _sync_base(_binding.observed)
    if _binding.observed.visualizer != null:
        _set_visualizer(_binding.observed.visualizer)
    if _binding.observed.custom_effect != null:
        _set_custom_effect(_binding.observed)

func _exit_tree() -> void:
    _binding.release()

func _bind_material() -> void:
    if is_inside_tree():
        _binding.configure(shared_material, local_material, _apply_material)

func _apply_material(source: AetherglassMaterial) -> void:
    # A nested effect edit also emits material.changed. The effect panel observes it directly.
    var resolved := source.resolve_style()
    if _resolved != resolved:
        _resolved = resolved
        if radius_override < 0.0 and opacity_scale == 1.0 and tint_scale == Color.WHITE:
            glass_style = resolved
            _layer_style = null
        else:
            _apply_overrides(resolved)
    if effects != source.effects:
        effects = source.effects
    if _surface == null: return
    if source.base_opacity > 0.0 or _base_skin != null:
        _sync_base(source)
    if source.visualizer != null or _visual_layer != null:
        _set_visualizer(source.visualizer)
    if source.custom_effect != null or _custom_layer != null:
        _set_custom_effect(source)

# Draw on the existing GlassLayer, behind the glass even when GlassSurface is hidden.
# The owning widget already sized this panel to its physical fill rectangle.
func _sync_base(source: AetherglassMaterial) -> void:
    var canvas := _surface.get_parent() as Node2D
    var alpha := source.base_opacity * opacity_scale
    if alpha <= 0.0:
        if _base_skin != null:
            canvas.draw.disconnect(_draw_base)
            resized.disconnect(canvas.queue_redraw)
            _base_skin = null
            canvas.queue_redraw()
        return
    var color := Color(source.base_color, alpha)
    var radius := roundi(glass_style.corner_radius)
    if _base_skin == null:
        _base_skin = StyleBoxFlat.new()
        _base_skin.anti_aliasing_size = 0.5
        canvas.draw.connect(_draw_base)
        resized.connect(canvas.queue_redraw)
    elif _base_skin.bg_color == color and _base_skin.corner_radius_top_left == radius:
        return
    _base_skin.bg_color = color
    _base_skin.set_corner_radius_all(radius)
    canvas.queue_redraw()

func _draw_base() -> void:
    var canvas := _surface.get_parent() as Node2D
    var bounds := Rect2(Vector2.ZERO, size)
    # StyleBoxFlat feathers half its antialiasing band outside the requested rect.
    if _base_skin.corner_radius_top_left > 0:
        var scale_factor := get_viewport().get_oversampling()
        var feather := _base_skin.anti_aliasing_size / scale_factor if scale_factor > 0.0 else _base_skin.anti_aliasing_size
        bounds = bounds.grow(-0.5 * feather)
    if bounds.has_area(): canvas.draw_style_box(_base_skin, bounds)

func _set_visualizer(preset: AetherglassVisualizer) -> void:
    if preset == null:
        _surface.remove_child(_visual_layer)
        _visual_layer.queue_free()
        _visual_layer = null
    elif _visual_layer == null:
        _visual_layer = VISUAL_LAYER.new()
        _visual_layer.configure(preset)
        _visual_layer.set_mask(glass_style if glass_style != null else DEFAULT_STYLE)
        _surface.add_child(_visual_layer)
        if _custom_layer != null: _surface.move_child(_visual_layer, 0)
    else:
        _visual_layer.configure(preset)

func _set_custom_effect(source: AetherglassMaterial) -> void:
    if source.custom_effect == null:
        _surface.remove_child(_custom_layer)
        _custom_layer.queue_free()
        _custom_layer = null
        return
    if _custom_layer == null:
        # The rounded mesh clips even a host shader which writes the whole quad.
        _custom_layer = Panel.new()
        _custom_layer.name = "CustomEffect"
        _custom_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
        _custom_layer.layout_direction = Control.LAYOUT_DIRECTION_LTR
        _custom_layer.add_theme_stylebox_override("panel", StyleBoxFlat.new())
        _surface.add_child(_custom_layer)
        _custom_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 1)
        _sync_custom_mask()
    if _custom_layer.material != source.custom_effect:
        _custom_layer.material = source.custom_effect
    var shader := source.custom_effect.shader
    var can_draw := source.custom_effect_enabled and shader != null and not shader.code.is_empty() and shader.get_mode() == Shader.MODE_CANVAS_ITEM
    _custom_layer.visible = can_draw and (glass_style.live_backdrop or not shader.code.contains("hint_screen_texture"))

func _sync_custom_mask() -> void:
    var style: AetherglassStyle = glass_style if glass_style != null else DEFAULT_STYLE
    var face := _custom_layer.get_theme_stylebox("panel") as StyleBoxFlat
    var radius := maxi(0, ceili(style.corner_radius) - 1)
    if face.corner_radius_top_left != radius: face.set_corner_radius_all(radius)
    var alpha := style.opacity * style.tint.a
    if not is_equal_approx(face.bg_color.a, alpha):
        face.bg_color = Color(1.0, 1.0, 1.0, alpha)

func _sync_surface() -> void:
    super._sync_surface()
    if _visual_layer != null:
        _visual_layer.set_mask(glass_style if glass_style != null else DEFAULT_STYLE)
    if _custom_layer != null:
        _sync_custom_mask()

func _apply_overrides(source: AetherglassStyle) -> void:
    # Keep the layer private and notify once for the whole edit, even during a slider drag.
    if _layer_style == null:
        _layer_style = AetherglassStyle.new()
    var radius := radius_override if radius_override >= 0.0 else source.corner_radius
    var opacity := source.opacity * opacity_scale
    var tint := source.tint * tint_scale
    _layer_style.set_block_signals(true)
    if _layer_style.corner_radius != radius: _layer_style.corner_radius = radius
    if _layer_style.opacity != opacity: _layer_style.opacity = opacity
    if _layer_style.tint != tint: _layer_style.tint = tint
    if _layer_style.blur_spacing != source.blur_spacing: _layer_style.blur_spacing = source.blur_spacing
    if _layer_style.blur_lod != source.blur_lod: _layer_style.blur_lod = source.blur_lod
    if _layer_style.diffusion_enabled != source.diffusion_enabled: _layer_style.diffusion_enabled = source.diffusion_enabled
    if _layer_style.live_backdrop != source.live_backdrop: _layer_style.live_backdrop = source.live_backdrop
    if _layer_style.rim_strength != source.rim_strength: _layer_style.rim_strength = source.rim_strength
    _layer_style.set_block_signals(false)
    if glass_style == _layer_style:
        _layer_style.emit_changed()
    else:
        glass_style = _layer_style

func _sync_padding() -> void:
    if _padding_skin==null:
        _padding_skin=StyleBoxEmpty.new()
        for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:_padding_skin.set_content_margin(side,content_padding)
    if not has_theme_stylebox_override("panel") or get_theme_stylebox("panel")!=_padding_skin:add_theme_stylebox_override("panel",_padding_skin)
