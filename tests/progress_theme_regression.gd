extends "res://tests/suite.gd"

func run() -> void:
 var capacity:=AetherglassCapacity.new()
 root.add_child(capacity)
 capacity.set_capacity(72,100)
 check(capacity._gauge is ProgressBar,"real native ProgressBar retained")
 check(capacity._gauge.value==72,"real 72 percent value")
 var background:StyleBoxFlat=capacity._gauge.get_theme_stylebox("background")
 var fill:StyleBoxFlat=capacity._gauge.get_theme_stylebox("fill")
 check(background.bg_color.a>0 and background.bg_color.a<1,"default track translucent")
 check(fill.bg_color.a>0 and fill.bg_color.a<1 and fill.bg_color!=Color.WHITE,"default fill tinted/translucent")
 var custom:=Theme.new()
 var custom_background:=StyleBoxFlat.new()
 custom_background.bg_color=Color(0.2,0.1,0.3,0.25)
 var custom_fill:=StyleBoxFlat.new()
 custom_fill.bg_color=Color(0.8,0.4,0.2,0.5)
 custom.set_stylebox("gauge_background","AetherglassCapacity",custom_background)
 custom.set_stylebox("gauge_fill","AetherglassCapacity",custom_fill)
 custom.set_color("near_full","AetherglassCapacity",Color.MAGENTA)
 capacity.theme=custom
 await process_frame
 check(capacity._gauge.get_theme_stylebox("background")==custom_background,"host Theme replaces track")
 check(capacity._gauge.get_theme_stylebox("fill")==custom_fill,"host Theme replaces fill")
 capacity.set_capacity(95,100)
 check(capacity._warning.get_theme_color("font_color")==Color.MAGENTA,"fresh host Theme sets capacity color without extra registration")
 capacity.set_capacity(15,100)
 check(capacity._gauge.value==15,"low energy updates progress")
 capacity.set_capacity(150,100)
 check(capacity._gauge.value==100 and capacity.get_status()==&"over_capacity","over-capacity value/status retained")
 capacity.set_capacity(-1,100)
 check(capacity._gauge.value==0 and capacity.get_status()==&"unavailable","invalid state retained")
 custom_fill.bg_color=Color(0.1,0.9,0.7,0.6)
 await process_frame
 check(capacity._gauge.get_theme_stylebox("fill").bg_color==custom_fill.bg_color,"live Theme resource edits retained")
 capacity.theme=null
 await process_frame
 check(capacity._gauge.get_theme_stylebox("fill")==fill,"clearing host Theme restores library default")
 var accent := AetherglassMaterial.new()
 accent.visualizer = AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.TESSELLATION)
 capacity.size = Vector2(320, 90)
 capacity.gauge_height = 28
 capacity.fill_material = accent
 capacity.set_capacity(1, 4)
 capacity.theme = custom
 await frames()
 var gauge := capacity._gauge
 check(gauge.size.y == 28 and gauge._fill.size.x > 0 and is_equal_approx(gauge._fill.size.x, gauge.size.x * 0.25) and gauge._track.get_theme_stylebox("panel") == custom_background, "capacity maps the fraction to its material while the host track remains in use")
 capacity.fill_material = null
 check(gauge._fill == null and gauge.get_theme_stylebox("fill") == custom_fill and gauge.get_theme_stylebox("background") == custom_background, "clearing material restores the current theme overrides")
 capacity.queue_free()
 await check_fill(accent)
 await check_meters()
 await process_frame
 finish("PROGRESS THEME REGRESSION")

func check_fill(accent: AetherglassMaterial) -> void:
 var bar := AetherglassProgressBar.new()
 bar.size = Vector2(200, 60)
 bar.max_value = 110
 bar.min_value = 10
 bar.value = 35
 root.add_child(bar)
 var track := StyleBoxFlat.new()
 track.set_content_margin_all(6)
 bar.add_theme_stylebox_override("background", track)
 var normal_size := bar.get_minimum_size()
 bar.fill_material = accent
 await frames()
 check(normal_size == bar.get_minimum_size(), "applying glass retains the host minimum size")
 track.set_content_margin(SIDE_TOP, 11)
 await frames()
 check(bar.get_minimum_size().y == normal_size.y + 5, "in-place host margin changes still resize the material bar")
 var layer := bar._fill
 var input := accent.visualizer.input
 check(bar.show_percentage and layer.show_behind_parent and layer.get_rect() == Rect2(0, 0, 50, 60), "native text stays above the fill and a nonzero minimum is respected")
 bar.layout_direction = Control.LAYOUT_DIRECTION_RTL
 await frames()
 check(layer.get_rect() == Rect2(150, 0, 50, 60), "RTL fill starts at the right edge")
 bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
 await frames()
 check(layer.get_rect() == Rect2(0, 0, 50, 60), "end-to-begin reverses the RTL fill")
 var changes := []
 bar.value_changed.connect(func(v: float): changes.append(v))
 bar.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
 bar.set_value_no_signal(70)
 await frames()
 check(changes.is_empty() and layer.get_rect().is_equal_approx(Rect2(0, 24, 200, 36)), "silent updates follow vertical fill without emitting")
 bar.fill_mode = ProgressBar.FILL_TOP_TO_BOTTOM
 bar.size = Vector2(140, 100)
 await frames()
 check(layer.get_rect().is_equal_approx(Rect2(0, 0, 140, 60)), "top-to-bottom fill follows size changes")
 bar.value = bar.min_value
 check(not layer.visible and input._viewers == 0, "empty fills stop their visualizers")
 bar.value = bar.max_value
 bar.indeterminate = true
 await frames()
 check(bar._fill == null and not bar.has_theme_stylebox_override("fill") and input._viewers == 0, "indeterminate mode returns to the native theme")
 bar.indeterminate = false
 await frames()
 check(bar._fill != null and bar._fill.size == bar.size and input._viewers == 1, "determinate mode restores a single full-size material")
 bar.queue_free()

func check_meters() -> void:
 var demo: Control = load("res://demo/showcase/meters.tscn").instantiate()
 root.add_child(demo)
 await frames()
 var health: AetherglassProgressBar = demo.health
 var base_speed: float = demo.combat.fill_material.visualizer.speed
 var start := health.value
 var before := health._fill.size.x
 demo.get_node("Actions/Hit").pressed.emit()
 demo.get_node("Actions/Hit").pressed.emit()
 var shader := health._fill._visual_layer.material as ShaderMaterial
 await frames()
 check(health.value == start - 2 * demo.damage and health._fill.size.x < before and health._fill._glass_material.shader == health._fill.EFFECT_SHADER, "a hit changes value and width and triggers the danger rim")
 check(shader.get_shader_parameter("drive").w > 0 and is_equal_approx(shader.get_shader_parameter("aspect_correction"), health.fill_material.visualizer.aspect_correction) and demo.combat.fill_material.visualizer.speed > base_speed, "the event and authored aspect reach the shader and combat accelerates")
 demo.get_node("Actions/Reset").pressed.emit()
 check(health.value == start and health._fill._glass_material.shader == health._fill.GLASS_SHADER and demo.combat.fill_material.visualizer.speed == base_speed, "reset restores authored starts and base glass")
 demo.queue_free()
