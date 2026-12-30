extends SceneTree

const COMPONENTS := [
    "AetherglassPanel", "AetherglassCapacity", "AetherglassEffectPanel",
    "AetherglassMaterialPanel", "AetherglassSidebar", "AetherglassMaterialSidebar",
    "AetherglassButton", "AetherglassCheckBox", "AetherglassScrollBar", "AetherglassSlider",
    "AetherglassProgressBar", "AetherglassLayout", "AetherglassWarningStack",
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failures += 1
        push_error(label)

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    var host := Control.new()
    host.size = Vector2(960, 640)
    host.theme = load("res://addons/aetherglass/themes/default_theme.tres")
    root.add_child(host)
    var backdrop := AetherglassBackdrop.new()
    host.add_child(backdrop)
    check(backdrop.copy_mode == BackBufferCopy.COPY_MODE_VIEWPORT, "backdrop copies the viewport")
    var catalog = JSON.parse_string(FileAccess.get_file_as_string("res://addons/aetherglass/components.json"))
    check(catalog is Dictionary and catalog.get("feature_id") == "workbench-v1", "installed catalog distinguishes the Workbench feature set from earlier RC5 builds")
    var entries = catalog.get("components") if catalog is Dictionary else null
    var remaining := COMPONENTS.duplicate()
    if entries is Array:
        for entry in entries:
            var name: String = entry.get("class", "") if entry is Dictionary else ""
            if not remaining.has(name):
                check(false, "unexpected or duplicate component: " + name)
                continue
            remaining.erase(name)
            var path: String = "res://addons/aetherglass/" + entry.get("script", "")
            var script := load(path) as Script
            if not script or not script.can_instantiate():
                check(false, "component script missing or invalid: " + path)
                continue
            var base := script.get_base_script()
            var base_name := base.get_global_name() if base else script.get_instance_base_type()
            var widget := script.new() as Node
            if not widget:
                check(false, "component must be a Node: " + path)
                continue
            host.add_child(widget)
            check(widget.get_script() == script and script.get_global_name() == name and base_name == entry.get("base"),
                "component class and base: " + name + " at " + path)
            widget.queue_free()
    check(remaining.is_empty(), "components missing from catalog: " + str(remaining))
    await process_frame
    var panel := AetherglassMaterialPanel.new()
    panel.size = Vector2(468, 148)
    var shared := AetherglassMaterial.new()
    panel.shared_material = shared
    host.add_child(panel)
    var content := VBoxContainer.new()
    panel.add_child(content)
    var capacity := AetherglassCapacity.new()
    content.add_child(capacity)
    check(capacity is HBoxContainer, "documented capacity base")
    for state in [[0.0, "normal"], [95.0, "near_full"], [100.0, "full"], [120.0, "over_capacity"]]:
        capacity.set_capacity(state[0], 100.0)
        check(capacity.get_status() == StringName(state[1]), "capacity state " + state[1])
    capacity.set_capacity(-1.0, 100.0)
    check(capacity.get_status() == &"unavailable", "invalid capacity")
    capacity.set_capacity(1.0, 0.0)
    check(capacity.get_ratio() == -1.0, "zero limit")
    var button := AetherglassButton.new()
    button.shared_material = shared
    content.add_child(button)
    await process_frame
    check(button._glass.shared_material == shared, "shared material reaches button")
    var local := shared.make_local()
    button.local_material = local
    check(local != shared and local.glass_style != shared.glass_style and local.effects != shared.effects, "local nested resources independent")
    shared.glass_style.live_backdrop = false
    await process_frame
    check(panel._glass_material.shader == panel.FLAT_SHADER, "flat fallback selected")
    shared.glass_style.live_backdrop = true
    await process_frame
    check(panel._glass_material.shader == panel.GLASS_SHADER, "live glass restored")
    check(not shared.effects.frost_drift_enabled and not shared.effects.edge_light_enabled, "effects default off")
    check(shared.visualizer == null and panel._surface.get_child_count() == 0, "visualizer is opt-in")
    var preset := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.PLASMA_GLOBE)
    shared.visualizer = preset
    preset.input.attack = 0.0
    preset.input.set_scalar(0.8)
    await process_frame
    await process_frame
    var surface := panel._visual_layer.material as ShaderMaterial
    check(surface.shader != null and surface.get_shader_parameter("algorithm") == 13 and is_equal_approx(surface.get_shader_parameter("drive").x, 0.8), "installed visualizer shader receives a host signal")
    preset.pattern = AetherglassVisualizer.Pattern.LAVA_LAMP
    check(surface.get_shader_parameter("algorithm") == 14 and button._glass._visual_layer == null, "pattern switches keep local overrides isolated")
    var program := surface.shader
    preset.pattern = AetherglassVisualizer.Pattern.EQUALIZER
    preset.input.spectrum[6] = 0.74
    preset.input.sampled.emit()
    check(surface.shader != program and surface.get_shader_parameter("algorithm") == 15 and is_equal_approx(surface.get_shader_parameter("spectrum")[6], 0.74), "the installed equalizer receives the shared bins when switching groups")
    preset.pattern = AetherglassVisualizer.Pattern.JULIA_REEF
    check(surface.get_shader_parameter("algorithm") == 44 and is_equal_approx(surface.get_shader_parameter("drive").x, 0.8) and surface.get_shader_parameter("quad_size") == panel.size, "the last installed pattern keeps its live input and dimensions")
    preset.pattern = AetherglassVisualizer.Pattern.LAVA_LAMP
    check(surface.shader == program and surface.get_shader_parameter("algorithm") == 14, "returning to a legacy ID reuses the original program")
    var overlay := ShaderMaterial.new()
    overlay.shader = Shader.new()
    overlay.shader.code = "shader_type canvas_item; uniform float heat; void fragment() { COLOR = vec4(heat, 0.0, 0.0, COLOR.a); }"
    shared.custom_effect = overlay
    var link := AetherglassEffectBinding.new(overlay, &"heat")
    check(link.apply(0.75) and panel._custom_layer.material.get_shader_parameter("heat") == 0.75, "installed host shader receives named data")
    link.target = shared.effects
    link.parameter = &"edge_light_enabled"
    check(link.apply(true) and panel._glass_material.shader == panel.EFFECT_SHADER, "installed binding controls the stock glass shader")
    var bar := AetherglassProgressBar.new()
    bar.size = Vector2(300, 40)
    bar.fill_material = shared
    host.add_child(bar)
    bar.value = 40
    check(bar._fill.size == Vector2(120, 40) and bar._fill._glass_material.shader == panel.EFFECT_SHADER and bar._fill._custom_layer.material == overlay and bar._fill._visual_layer.preset == preset, "installed ProgressBar composes glass, visualizer and host shader at the native fraction")
    check(bar._fill._base_layer.a == 0.0 and shared.glass_style.frosting == 1.0, "existing materials keep the full blur kernel and no backing")
    var first: Control = load("res://addons/aetherglass/examples/first_meter.tscn").instantiate()
    host.add_child(first)
    await process_frame
    var shield: AetherglassProgressBar = first.get_node("%Shield")
    var style := shield.fill_material
    var face := shield._fill._glass_material
    check(shield.value == 72 and face.get_shader_parameter("base_layer") == Color(style.base_color, 1.0) and shield._fill._glass_material.shader == panel.EFFECT_SHADER and shield._fill._visual_layer.preset.pattern == AetherglassVisualizer.Pattern.STARFIELD, "portable example includes solid color, edge light and stars")
    var quiet := load("res://addons/aetherglass/examples/quiet_glass.tres") as AetherglassMaterial
    check(quiet != null and quiet.get_visualizers().size() == 3 and quiet.base_opacity == 0.0 and quiet.effects.edge_on_interaction, "portable Quiet Glass loads three optional lights over a transparent backing")
    var own := style.make_local()
    shield.fill_material = own
    if DisplayServer.get_name() != "headless":
        # A cached uniform can change even when the renderer still draws a blank shader.
        own.visualizer.input.paused = true
        own.custom_effect = overlay
        overlay.shader = Shader.new()
        overlay.shader.code = "shader_type canvas_item; uniform float heat; void fragment() { COLOR = vec4(heat, 0.0, 1.0 - heat, COLOR.a); }"
        link.target = overlay
        link.parameter = &"heat"
        link.apply(0.0)
        await RenderingServer.frame_post_draw
        var point := Vector2i(shield.get_global_transform_with_canvas() * (shield.size * Vector2(0.18, 0.5)))
        var cold := root.get_texture().get_image().get_pixelv(point)
        link.apply(1.0)
        await RenderingServer.frame_post_draw
        var hot := root.get_texture().get_image().get_pixelv(point)
        check(hot.r - cold.r > 0.25 and cold.b - hot.b > 0.25, "late shader code and named input recolor the filled pixels")
        own.custom_effect = null
        own.visualizer.enabled = false
        own.effects.brightness = 0.0
        own.glass_style.opacity = 1.0
        # A screen sample that replaces the backing can pass every uniform check.
        for live in [true, false]:
            own.glass_style.live_backdrop = live
            var colors: Array[Color] = []
            for strength in [0.0, 0.5, 1.0]:
                own.base_opacity = strength
                await RenderingServer.frame_post_draw
                colors.append(root.get_texture().get_image().get_pixelv(point))
            var expected := colors[0].lerp(own.base_color, 0.5)
            check(colors[2].to_html(false) == own.base_color.to_html(false), "opaque backing keeps its color under full glass, live=%s" % live)
            check(absf(colors[1].g - expected.g) < 0.02 and absf(colors[1].b - expected.b) < 0.02, "half backing mixes the scene and base once, live=%s" % live)
        own.glass_style.live_backdrop = true
        own.visualizer.enabled = true
        own.visualizer.input.paused = false
    var color := AetherglassEffectBinding.new(own, &"base_color")
    var alpha := AetherglassEffectBinding.new(own, &"base_opacity")
    check(own.base_opacity == 1 and own.base_color == style.base_color and color.apply(Color.BLUE) and alpha.apply(0.5) and face.get_shader_parameter("base_layer") == Color(0, 0, 1, 0.5) and style.base_color != Color.BLUE and style.base_opacity == 1, "local base bindings change only this fill")
    own.glass_style.opacity = 0.0
    check(shield._fill._surface.visible and not shield._fill._visual_layer.is_visible_in_tree() and face.get_shader_parameter("base_layer") == Color(0, 0, 1, 0.5) and own.visualizer.input._clock == null, "turning off the overlay leaves the independently colored base")
    check(not alpha.apply(INF) and alpha.apply(-1.0) and not shield._fill._surface.visible and own.base_opacity == 0, "base opacity is bounded and zero hides a fully transparent surface")
    if DisplayServer.get_name() != "headless":
        await check_stack_pixels(shield)
    var sidebar := AetherglassSidebar.new()
    host.add_child(sidebar)
    check(sidebar.get_content_container() is VBoxContainer, "sidebar host content")
    host.queue_free()
    await process_frame
    await check_relay()
    await check_control_kit()
    print("PACKAGE SMOKE: ", checks, " checks, ", failures, " failures")
    quit(1 if failures else 0)

func press_key(control: Control, key: Key) -> void:
    control.grab_focus()
    for down in [true, false]:
        var event := InputEventKey.new()
        event.keycode = key
        event.pressed = down
        root.push_input(event, true)

func check_relay() -> void:
    var scene := load("res://addons/aetherglass/examples/relay.tscn") as PackedScene
    var relay := scene.instantiate() as AetherglassLayout
    var other := scene.instantiate() as AetherglassLayout
    other.hide()
    root.add_child(other)
    root.add_child(relay)
    await process_frame
    var console: AetherglassMaterialPanel = relay.get_node("Console")
    var content := console.get_node("Content")
    var power: AetherglassSlider = content.get_node("Power")
    var charge: AetherglassProgressBar = content.get_node("Charge")
    var transmit: AetherglassButton = content.get_node("Transmit")
    var online: Control = content.get_node("Online")
    var offline: Label = content.get_node("Offline")
    var actions := []
    var changes := []
    relay.action.connect(func(id: StringName, value: Variant): actions.append([id, value]))
    relay.state_changed.connect(func(channel: StringName, level: float): changes.append([channel, level]))
    var width := charge._fill.size.x
    check(is_equal_approx(relay.get_state(&"power"), 0.72) and charge.value == 72 and power.value == 72 and width > 0 and online.visible and not offline.visible, "Relay loads its authored power and visible status")
    var point := Vector2i(charge.get_global_transform_with_canvas() * (charge.size * Vector2(0.62, 0.5)))
    var charged: Color
    if DisplayServer.get_name() != "headless":
        await RenderingServer.frame_post_draw
        charged = root.get_texture().get_image().get_pixelv(point)
    check(not relay.set_state(&"missing", 0.9) and not relay.set_state(&"power", NAN) and changes.is_empty(), "invalid host data is ignored")
    relay.set_state(&"power", 0.2)
    relay.set_state(&"power", 0.2)
    check(changes == [[&"power", 0.2]] and actions.is_empty() and power.value == 20 and charge.value == 20 and charge._fill.size.x < width and offline.visible and not online.visible and transmit.disabled and console.local_material.effects.edge_light_enabled, "one host update shrinks the fill, warns and disables Transmit without echoing an action")
    if DisplayServer.get_name() != "headless":
        await RenderingServer.frame_post_draw
        var drained := root.get_texture().get_image().get_pixelv(point)
        check(charged.g + charged.b - drained.g - drained.b > 0.2, "the installed Relay actually removes the cyan fill past its new endpoint")
    var peer: AetherglassProgressBar = other.get_node("Console/Content/Charge")
    check(peer.value == 72 and peer.fill_material.visualizer.input != charge.fill_material.visualizer.input and not other.get_node("Console").local_material.effects.edge_light_enabled, "two Relay instances keep separate power, light and visualizer input")
    press_key(power, KEY_RIGHT)
    var amount := power.value
    check(amount > 20 and charge.value == amount and is_equal_approx(relay.get_state(&"power"), power.ratio) and actions == [[&"Power", amount]], "native slider publishes a normalized channel and a single raw action")
    relay.set_state(&"power", 0.35)
    check(online.visible and not offline.visible and not transmit.disabled and not console.local_material.effects.edge_light_enabled and actions.size() == 1, "threshold recovery restores the interactive Relay")
    press_key(content.get_node("Repeat"), KEY_ENTER)
    press_key(transmit, KEY_ENTER)
    check(actions == [[&"Power", amount], [&"Repeat", true], [&"Transmit", true]], "native toggle and button send their own named actions")
    relay.queue_free()
    other.queue_free()
    await process_frame

func warning_labels(stack: AetherglassWarningStack) -> Array:
    var visible := []
    for row in stack.get_children(true):
        var label := row.get_node_or_null("Text") as Label
        if label != null and label.is_visible_in_tree(): visible.append(label.text)
    return visible

func check_control_kit() -> void:
    var kit: AetherglassLayout = load("res://addons/aetherglass/examples/control_kit.tscn").instantiate()
    root.add_child(kit)
    await process_frame
    await process_frame
    var bar: AetherglassScrollBar = kit.get_node("ScrollBar")
    var scroll: ScrollContainer = kit.get_node("Scroll")
    bar.value = 96
    await process_frame
    check(bar.scroll_target == scroll and scroll.scroll_vertical == 96 and scroll.get_node("Content").position.y < 0, "Control Kit ships with a working linked glass scrollbar")
    scroll.scroll_vertical = 48
    await process_frame
    check(bar.value == 48 and bar.page > 0 and bar.max_value > bar.page, "the native scroll view updates the glass thumb")
    var actions := []
    kit.action.connect(func(id: StringName, value: Variant): actions.append([id, value]))
    var input: LineEdit = kit.get_node("Input/Field")
    input.text = "Harbor"
    press_key(input, KEY_ENTER)
    check(actions == [[&"Input", "Harbor"]], "a framed native field reports the outer control ID")
    var warnings: AetherglassWarningStack = kit.get_node("Warnings")
    warnings.initial_messages = ""
    warnings.limit = 2
    warnings.set_warning(&"wind", "Wind", 1)
    warnings.set_warning(&"rain", "Rain", 1)
    warnings.set_warning(&"fog", "Fog", 5)
    check(warning_labels(warnings) == ["Fog", "Wind"], "priority wins and equal-priority overflow retains insertion order")
    warnings.set_warning(&"rain", "Storm", 6)
    check(warning_labels(warnings) == ["Storm", "Fog"], "updating a hidden key changes its text and priority in place")
    check(warnings.dismiss(&"rain") and warning_labels(warnings) == ["Fog", "Wind"] and warnings.get_child_count(true) == 2, "dismissal restores hidden alerts without a duplicate")
    kit.queue_free()
    await process_frame

func check_stack_pixels(bar: AetherglassProgressBar) -> void:
    # A single-color Economy pattern makes the light order measurable on any GPU.
    var stack := AetherglassMaterial.new()
    stack.glass_style.live_backdrop = false
    stack.glass_style.opacity = 1.0
    stack.base_color = Color("101010")
    stack.base_opacity = 1.0
    stack.stack_limit = 1.0
    bar.show_percentage = false
    bar.fill_material = stack
    var transform := bar.get_global_transform_with_canvas()
    var left := Vector2i(transform * (bar.size * Vector2(bar.ratio * 0.2, 0.5)))
    var right := Vector2i(transform * (bar.size * Vector2(bar.ratio * 0.8, 0.5)))
    var outside := Vector2i(transform * (bar.size * Vector2(0.9, 0.5)))
    await RenderingServer.frame_post_draw
    var blank := root.get_texture().get_image()
    var layers: Array[AetherglassVisualizer] = []
    for color in [Color.RED, Color.BLUE, Color.GREEN]:
        var look := AetherglassVisualizer.new()
        look.quality = AetherglassVisualizer.Quality.ECONOMY
        look.input.paused = true
        look.shadow = color
        look.midtone = color
        look.highlight = color
        look.intensity = 0.5
        look.blend = AetherglassVisualizer.Blend.NORMAL
        layers.append(look)
    stack.set_visualizers([layers[0], layers[1]])
    await RenderingServer.frame_post_draw
    var blue := root.get_texture().get_image().get_pixelv(left)
    stack.set_visualizers([layers[1], layers[0]])
    await RenderingServer.frame_post_draw
    var red := root.get_texture().get_image().get_pixelv(left)
    check(blue.b - red.b > 0.04 and red.r - blue.r > 0.04, "reversing Normal layers reverses the dominant emitted color")
    stack.glass_style.opacity = 0.5
    await RenderingServer.frame_post_draw
    var half := root.get_texture().get_image().get_pixelv(left)
    var expected := blank.get_pixelv(left).lerp(red, 0.5)
    check(absf(half.r - expected.r) < 0.008 and absf(half.b - expected.b) < 0.008, "glass opacity fades the mixed light once")
    stack.glass_style.opacity = 1.0
    layers[2].gradient = AetherglassVisualizer.GradientMode.LINEAR
    layers[2].gradient_strength = 1.0
    stack.set_visualizers(layers)
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    check(image.get_pixelv(right).g - image.get_pixelv(left).g > 0.03 and image.get_pixelv(outside) == blank.get_pixelv(outside), "a directional third light stops at the real fill endpoint")
    stack.stack_limit = 0.0
    await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().get_pixelv(left) == blank.get_pixelv(left), "muting a stack restores the backing pixel")
