extends "res://tests/suite.gd"
const CAPACITY := preload("res://addons/aetherglass/capacity/capacity_indicator.gd")
const PANEL := preload("res://addons/aetherglass/glass/glass_panel.gd")
const STYLE := preload("res://addons/aetherglass/themes/frost.tres")
const ICONS := preload("res://addons/aetherglass/icons/default_icons.tres")
const UI_THEME := preload("res://addons/aetherglass/themes/default_theme.tres")

func run() -> void:
	await reported_regressions()
	var widget := CAPACITY.new()
	root.add_child(widget)
	for sample in [[0.0, "normal"], [89.9, "normal"], [90.0, "near_full"], [99.9, "near_full"], [100.0, "full"], [120.0, "over_capacity"]]:
		widget.set_capacity(sample[0], 100.0)
		check(widget.get_status() == sample[1], "threshold %s" % sample[0])
		check(is_equal_approx(widget.get_ratio(), sample[0] / 100.0), "unclamped ratio")
		check(is_equal_approx(widget._gauge.value, clampf(sample[0], 0.0, 100.0)), "gauge clamped")
	for sample in [[5.0, 0.0], [5.0, -2.0], [-1.0, 100.0], [NAN, 100.0], [5.0, INF], [INF, 100.0]]:
		widget.set_capacity(sample[0], sample[1])
		check(widget.get_status() == &"unavailable", "invalid input handled")
	widget.near_full_ratio = NAN
	widget.set_capacity(95, 100)
	check(widget.get_status() == &"near_full" and widget.near_full_ratio == 0.9, "NaN threshold uses default")
	check(widget._amount.text == "Capacity: 95.0 / 100.0" and widget.tooltip_text.contains("100.0 — "), "clean units-free text")
	widget.caption = ""
	check(widget._amount.text == "95.0 / 100.0", "empty caption has no punctuation")
	widget.near_full_ratio = 0.75
	widget.set_capacity(75.0, 100.0)
	check(widget.get_status() == &"near_full", "custom threshold")
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	var replacement := ImageTexture.create_from_image(image)
	widget.icon_set = ICONS.duplicate(true)
	widget.icon_set.near_full = replacement
	check(widget.get_status_icon() == replacement, "replaceable icon")
	check(widget._icon.texture == replacement, "icon resource change updates view")
	widget.icon_set.near_full = null
	check(widget.get_status_icon() == null, "optional icon")
	check(ICONS.near_full != null, "default icon resource unchanged")
	var events: Array[StringName] = []
	widget.status_changed.connect(func(status: StringName, _ratio: float) -> void: events.append(status))
	widget.set_capacity(50.0, 100.0)
	widget.set_capacity(150.0, 300.0)
	widget.set_capacity(200.0, 100.0)
	check(events == [&"normal", &"over_capacity"], "one event per status transition")
	var first := PANEL.new()
	var second := PANEL.new()
	first.glass_style = STYLE.duplicate(true)
	second.glass_style = STYLE
	root.add_child(first)
	root.add_child(second)
	first.glass_style.opacity = 0.3
	check(is_equal_approx(second.glass_style.opacity, 0.94), "style isolation")
	check(first._glass_material != second._glass_material, "panel uniform isolation")
	check(is_equal_approx(first._glass_material.get_shader_parameter("opacity"), 0.3), "resource updates material")
	first.glass_style.live_backdrop = false
	check(first._glass_material.shader == PANEL.FLAT_SHADER, "no-screen-read mode")
	first.size = Vector2(360, 120)
	await process_frame
	check(first._glass_material.get_shader_parameter("quad_size") == first.size, "resize updates shader")
	widget.theme = UI_THEME.duplicate(true)
	widget.theme.set_color("over_capacity", "AetherglassCapacity", Color.MAGENTA)
	await process_frame
	check(widget._warning.get_theme_color("font_color") == Color.MAGENTA, "theme change updates warning")
	check(UI_THEME.get_color("over_capacity", "AetherglassCapacity") != Color.MAGENTA, "theme isolated")
	var demo: PackedScene = load("res://demo/demo.tscn")
	var instance: Node = demo.instantiate()
	root.add_child(instance)
	await process_frame
	instance.sliders[0].value = 60.0
	instance.sliders[1].value = 80.0
	check(instance.inventory.weight == 60.0, "inventory adapter")
	check(instance.battery.stored == 80.0, "energy adapter")
	check(instance.indicators[0].get_status() == &"over_capacity", "inventory widget state")
	check(instance.indicators[1].get_status() == &"full", "energy widget state")
	check(instance.indicators[0].get_combined_minimum_size().x > 200.0, "capacity minimum width includes internal layout")
	check(instance.indicators[0]._amount.size.x > 100.0, "capacity internal layout sized")
	check(first.get_theme_stylebox("panel").get_content_margin(SIDE_LEFT) == 18.0, "standalone transparent padding")
	var host_theme := Theme.new()
	var padding := StyleBoxEmpty.new()
	padding.content_margin_left = 27.0
	host_theme.set_stylebox("panel", "AetherglassPanel", padding)
	first.theme = host_theme
	check(first.get_theme_stylebox("panel") == padding, "panel theme change")
	for path in ["res://demo/panel_demo.tscn", "res://demo/capacity_demo.tscn"]:
		var example: PackedScene = load(path)
		var example_instance: Node = example.instantiate()
		root.add_child(example_instance)
		await process_frame
		if path.ends_with("panel_demo.tscn"):
			var glass := example_instance.get_node_or_null("GlassPanel")
			check(glass is AetherglassPanel and glass.get_node_or_null("Content") is Label, "panel example shows glass and content")
		else:
			var cargo := example_instance.get_node_or_null("Capacity") as AetherglassCapacity
			check(cargo != null and cargo.caption == "Cargo" and cargo.current_amount == 95 and cargo.get_status() == &"near_full", "capacity example shows near-full cargo")
		example_instance.queue_free()
	widget.queue_free()
	first.queue_free()
	second.queue_free()
	instance.queue_free()
	await process_frame
	finish("AETHERGLASS")

func reported_regressions() -> void:
	var panel := PANEL.new()
	panel.size = Vector2(400, 160)
	root.add_child(panel)
	var content := Label.new()
	content.text = "Content with padding"
	panel.add_child(content)
	await process_frame
	await process_frame
	check(panel._surface.position == Vector2.ZERO, "QA1: glass origin covers panel, not content inset")
	check(panel._surface.size == panel.size, "QA2: glass size covers full panel")
	check(panel._glass_material.get_shader_parameter("quad_size") == panel._surface.size, "QA3: shader quad matches actual surface")
	panel.size = Vector2(500, 220)
	await process_frame
	await process_frame
	check(Rect2(panel._surface.position, panel._surface.size) == Rect2(Vector2.ZERO, panel.size), "QA4: resize retains full glass bounds")
	panel.layout_direction = Control.LAYOUT_DIRECTION_RTL
	panel.size = Vector2(360, 180)
	await frames()
	check(panel._surface.position == Vector2.ZERO and panel._surface.size == panel.size, "RTL panel covers its bounds")
	var invalid := AetherglassStyle.new()
	invalid.opacity = NAN
	invalid.blur_spacing = NAN
	invalid.blur_lod = NAN
	invalid.rim_strength = NAN
	check(invalid.opacity == 0.94 and invalid.blur_spacing == 7 and invalid.blur_lod == 3 and invalid.rim_strength == 1, "nonfinite glass parameters use defaults")
	var fallback_style: AetherglassStyle = STYLE
	var original_opacity: float = fallback_style.opacity
	fallback_style.opacity = 0.42
	check(is_equal_approx(panel._glass_material.get_shader_parameter("opacity"), 0.42), "QA5: fallback style changes refresh display")
	fallback_style.opacity = original_opacity
	var capacity := CAPACITY.new()
	capacity.set_capacity(95.0, 100.0)
	root.add_child(capacity)
	var fallback_icons: AetherglassCapacityIcons = ICONS
	var original_texture: Texture2D = fallback_icons.near_full
	var replacement := ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	fallback_icons.near_full = replacement
	check(capacity._icon.texture == replacement, "QA6: fallback icon changes refresh display")
	fallback_icons.near_full = original_texture
	capacity.queue_free()
	panel.queue_free()
	await process_frame
