extends Control
const PANEL := preload("res://addons/aetherglass/glass/glass_panel.gd")
const CAPACITY := preload("res://addons/aetherglass/capacity/capacity_indicator.gd")
const BACKDROP := preload("res://addons/aetherglass/glass/glass_backdrop.gd")
const FROST := preload("res://addons/aetherglass/themes/frost.tres")
const EMBER := preload("res://addons/aetherglass/themes/ember.tres")
const UI_THEME := preload("res://addons/aetherglass/themes/default_theme.tres")
var inventory: Dictionary = {"weight": 45.0, "limit": 50.0}
var battery: Dictionary = {"stored": 24.0, "capacity": 80.0}
var indicators: Array[AetherglassCapacity] = []
var sliders: Array[HSlider] = []
func _ready() -> void:
	theme = UI_THEME
	queue_redraw()
	add_child(BACKDROP.new())
	var scroll := ScrollContainer.new()
	scroll.name = "DemoScroll"
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 24
	scroll.offset_top = 24
	scroll.offset_right = -24
	scroll.offset_bottom = -24
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 24)
	scroll.add_child(stack)
	var title := Label.new()
	title.text = "Aetherglass: two sources, two styles"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(title)
	_add_example(stack, "Inventory weight", "kg", FROST, inventory.weight, inventory.limit, true)
	_add_example(stack, "Energy storage", "kWh", EMBER, battery.stored, battery.capacity, false)
	var help := Label.new()
	help.text = "Move either slider through normal, near, full and over capacity.\nPanels share one backdrop copy; labels stay sharp."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(help)
func _add_example(parent: Control, caption: String, units: String, style: AetherglassStyle, amount: float, maximum: float, is_inventory: bool) -> void:
	var panel := PANEL.new()
	panel.glass_style = style
	parent.add_child(panel)
	var content := VBoxContainer.new()
	panel.add_child(content)
	var indicator := CAPACITY.new()
	indicator.caption = caption
	indicator.units = units
	indicator.set_capacity(amount, maximum)
	if not is_inventory:
		var amber_theme: Theme = UI_THEME.duplicate(true)
		amber_theme.set_color("normal", "AetherglassCapacity", Color("ffe0a0"))
		panel.theme = amber_theme
		indicator.near_full_ratio = 0.75
	content.add_child(indicator)
	indicators.append(indicator)
	var slider := HSlider.new()
	slider.max_value = maximum * 1.2
	slider.step = maximum / 100.0
	slider.value = amount
	slider.custom_minimum_size.y = 32
	content.add_child(slider)
	sliders.append(slider)
	slider.value_changed.connect(func(value: float) -> void:
		if is_inventory:
			inventory.weight = value
			indicator.set_capacity(inventory.weight, inventory.limit)
		else:
			battery.stored = value
			indicator.set_capacity(battery.stored, battery.capacity)
	)
func _draw() -> void:
	# Original geometry demonstrates blur without copied game art.
	for index in range(28):
		var x: float = float(index) * 43.0
		draw_line(Vector2(x, 0), Vector2(x - 260, size.y), Color(0.18, 0.25, 0.38), 14)
	draw_circle(size * Vector2(0.75, 0.55), 170, Color(0.35, 0.18, 0.08))
