@tool
@icon("res://addons/aetherglass/icons/aetherglass.png")
class_name AetherglassPanel
extends PanelContainer
const GLASS_SHADER: Shader = preload("res://addons/aetherglass/glass/glass.gdshader")
const FLAT_SHADER: Shader = preload("res://addons/aetherglass/glass/flat_glass.gdshader")
const DEFAULT_STYLE: Resource = preload("res://addons/aetherglass/themes/frost.tres")
const DEFAULT_THEME: Theme = preload("res://addons/aetherglass/themes/default_theme.tres")
@export var glass_style: AetherglassStyle:
	set(value):
		glass_style = value
		_observe_style()
		_sync_surface()
var _observed_style: AetherglassStyle
var _surface: ColorRect
var _glass_material: ShaderMaterial
var _base_layer := Color.TRANSPARENT
func _init() -> void:
	theme_type_variation = &"AetherglassPanel"
func _ready() -> void:
	_observe_style()
	# A non-Control wrapper prevents PanelContainer from sorting/insetting the glass.
	var surface_layer := Node2D.new()
	surface_layer.name = "GlassLayer"
	surface_layer.show_behind_parent = true
	add_child(surface_layer, false, Node.INTERNAL_MODE_FRONT)
	_surface = ColorRect.new()
	_surface.name = "GlassSurface"
	_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.layout_direction = Control.LAYOUT_DIRECTION_LTR
	surface_layer.add_child(_surface)
	_glass_material = ShaderMaterial.new()
	_surface.material = _glass_material
	resized.connect(_sync_bounds)
	_sync_padding()
	_sync_surface()
func _observe_style() -> void:
	var effective: AetherglassStyle = glass_style if glass_style != null else DEFAULT_STYLE
	if _observed_style == effective:
		return
	if _observed_style != null and _observed_style.changed.is_connected(_sync_surface):
		_observed_style.changed.disconnect(_sync_surface)
	_observed_style = effective
	_observed_style.changed.connect(_sync_surface)
func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_sync_padding()
func _sync_padding() -> void:
	var padding: StyleBox = DEFAULT_THEME.get_stylebox("panel", "AetherglassPanel")
	var ancestor: Node = self
	while ancestor != null:
		if ancestor is Control and ancestor.theme != null and ancestor.theme.has_stylebox("panel", "AetherglassPanel"):
			padding = ancestor.theme.get_stylebox("panel", "AetherglassPanel")
			break
		ancestor = ancestor.get_parent()
	if not has_theme_stylebox_override("panel") or get_theme_stylebox("panel") != padding:
		add_theme_stylebox_override("panel", padding)
func _sync_bounds() -> void:
	# Resizing changes the physical x position of RTL controls.
	_surface.size = size
	_surface.position = Vector2.ZERO
	_glass_material.set_shader_parameter("quad_size", size)

func _shader_for(style: AetherglassStyle) -> Shader:
	return GLASS_SHADER if style.live_backdrop else FLAT_SHADER

func _sync_surface() -> void:
	if not is_instance_valid(_surface):
		return
	var style: AetherglassStyle = glass_style if glass_style != null else DEFAULT_STYLE
	var desired_shader := _shader_for(style)
	if _glass_material.shader != desired_shader:
		_glass_material.shader = desired_shader
		_sync_bounds()
		if _base_layer.a > 0.0:
			_glass_material.set_shader_parameter("base_layer", _base_layer)
	_surface.visible = _base_layer.a > 0.0 or (style.opacity > 0.0 and style.tint.a > 0.0)
	_glass_material.set_shader_parameter("corner_radius", style.corner_radius)
	_glass_material.set_shader_parameter("opacity", style.opacity)
	_glass_material.set_shader_parameter("tint", style.tint)
	_glass_material.set_shader_parameter("rim_strength", style.rim_strength)
	if style.live_backdrop:
		# Mip footprint grows exponentially. Keep taps close together near the clear end.
		var frost := style.frosting
		_glass_material.set_shader_parameter("sample_spacing", style.blur_spacing * frost * frost)
		_glass_material.set_shader_parameter("blur_lod", style.blur_lod * frost)
		_glass_material.set_shader_parameter("diffusion_enabled", style.diffusion_enabled and frost > 0.0)
