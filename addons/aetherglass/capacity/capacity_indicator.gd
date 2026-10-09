@tool
class_name AetherglassCapacity
extends HBoxContainer
## Presentation only. Host owns models, conversions, limits and persistence.
signal status_changed(status: StringName, ratio: float)
const DEFAULT_THEME: Theme = preload("res://addons/aetherglass/themes/default_theme.tres")
const DEFAULT_ICONS: Resource = preload("res://addons/aetherglass/icons/default_icons.tres")
@export var current_amount: float = 0.0:
	set(value):
		current_amount = value
		_refresh()
@export var maximum_amount: float = 100.0:
	set(value):
		maximum_amount = value
		_refresh()
@export_range(0.0, 1.0) var near_full_ratio: float = 0.9:
	set(value):
		near_full_ratio = clampf(value, 0.0, 1.0)
		_refresh()
@export var caption: String = "Capacity":
	set(value):
		caption = value
		_refresh()
@export var units: String = "":
	set(value):
		units = value
		_refresh()
@export var icon_set: AetherglassCapacityIcons:
	set(value):
		icon_set = value
		_observe_icons()
		_refresh()
var _observed_icons: AetherglassCapacityIcons
var _icon: TextureRect
var _amount: Label
var _warning: Label
var _gauge: ProgressBar
var _last_status: StringName = &""
var _batch_update: bool = false
func _init() -> void:
	theme_type_variation = &"AetherglassCapacity"
func _ready() -> void:
	_observe_icons()
	_icon = TextureRect.new()
	_icon.name = "StatusIcon"
	_icon.custom_minimum_size = Vector2(36, 36)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_icon, false, Node.INTERNAL_MODE_BACK)
	var content := VBoxContainer.new()
	content.name = "Readout"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(content, false, Node.INTERNAL_MODE_BACK)
	_amount = Label.new()
	_amount.name = "Amount"
	content.add_child(_amount)
	_gauge = ProgressBar.new()
	_gauge.name = "Fill"
	_gauge.custom_minimum_size.y = 10
	_gauge.show_percentage = false
	content.add_child(_gauge)
	_warning = Label.new()
	_warning.name = "Warning"
	content.add_child(_warning)
	_refresh()
func _observe_icons() -> void:
	var effective: AetherglassCapacityIcons = icon_set if icon_set != null else DEFAULT_ICONS
	if _observed_icons == effective:
		return
	if _observed_icons != null and _observed_icons.changed.is_connected(_refresh):
		_observed_icons.changed.disconnect(_refresh)
	_observed_icons = effective
	_observed_icons.changed.connect(_refresh)
func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED:
		_refresh()
## Atomic update; invalid values show Unavailable. No gameplay enforcement.
func set_capacity(amount: float, maximum: float) -> void:
	_batch_update = true
	current_amount = amount
	maximum_amount = maximum
	_batch_update = false
	_refresh()
func get_ratio() -> float:
	if not is_finite(current_amount) or not is_finite(maximum_amount) or current_amount < 0.0 or maximum_amount <= 0.0:
		return -1.0
	var ratio: float = current_amount / maximum_amount
	return ratio if is_finite(ratio) else -1.0
func get_status() -> StringName:
	var ratio: float = get_ratio()
	if ratio < 0.0:
		return &"unavailable"
	if ratio > 1.0:
		return &"over_capacity"
	if ratio >= 1.0:
		return &"full"
	if ratio >= near_full_ratio:
		return &"near_full"
	return &"normal"
func get_status_icon() -> Texture2D:
	var icons: AetherglassCapacityIcons = icon_set if icon_set != null else DEFAULT_ICONS
	match get_status():
		&"near_full": return icons.near_full
		&"full": return icons.full
		&"over_capacity": return icons.over_capacity
		&"unavailable": return null
	return icons.normal
func _refresh() -> void:
	if not is_instance_valid(_amount) or _batch_update:
		return
	var status: StringName = get_status()
	var ratio: float = get_ratio()
	_icon.texture = get_status_icon()
	# Preserve layout even when the host removes an icon.
	_icon.self_modulate.a = 1.0 if _icon.texture != null else 0.0
	_amount.text = "%s: %.1f / %.1f %s" % [tr(caption), current_amount, maximum_amount, tr(units)] if ratio >= 0.0 else tr(caption)
	_gauge.value = clampf(ratio, 0.0, 1.0) * 100.0
	_sync_gauge_style()
	var messages: Dictionary = {&"normal": "", &"near_full": tr("Near capacity"), &"full": tr("At capacity"), &"over_capacity": tr("Over capacity"), &"unavailable": tr("Unavailable")}
	_warning.text = messages[status]
	var color: Color = get_theme_color(status, "AetherglassCapacity") if has_theme_color(status, "AetherglassCapacity") else DEFAULT_THEME.get_color(status, "AetherglassCapacity")
	_warning.add_theme_color_override("font_color", color)
	_icon.modulate = color
	tooltip_text = _amount.text + (" — " + _warning.text if not _warning.text.is_empty() else "")
	if status != _last_status:
		_last_status = status
		status_changed.emit(status, ratio)

## Theme StyleBoxes preserve the real native ProgressBar's geometry and value.
func _sync_gauge_style() -> void:
	for mapping in [["background","gauge_background"],["fill","gauge_fill"]]:
		var source:StyleBox=DEFAULT_THEME.get_stylebox(mapping[1],"AetherglassCapacity")
		var ancestor:Node=self
		while ancestor!=null:
			if ancestor is Control and ancestor.theme!=null and ancestor.theme.has_stylebox(mapping[1],"AetherglassCapacity"):
				source=ancestor.theme.get_stylebox(mapping[1],"AetherglassCapacity")
				break
			ancestor=ancestor.get_parent()
		if has_theme_stylebox_override(mapping[1]):source=get_theme_stylebox(mapping[1],"AetherglassCapacity")
		if not _gauge.has_theme_stylebox_override(mapping[0]) or _gauge.get_theme_stylebox(mapping[0])!=source:
			_gauge.add_theme_stylebox_override(mapping[0],source)
