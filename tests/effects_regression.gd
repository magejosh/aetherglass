extends "res://tests/suite.gd"

func run() -> void:
    var panel := AetherglassEffectPanel.new()
    panel.size = Vector2(720,230)
    root.add_child(panel)
    check(panel._glass_material.shader == panel.GLASS_SHADER and not panel.is_processing(), "null effects preserve original shader and no polling")
    var e := AetherglassEffectStyle.new()
    panel.effects = e
    check(not e.edge_light_enabled and not e.frost_drift_enabled, "resource defaults off")
    check(is_equal_approx(e.drift_amount, 0.035), "subtle default unchanged")
    e.drift_amount = 2.0
    check(e.drift_amount == 2.0, "inspector recommendation does not cap valid user strength")
    e.drift_amount = 0.035
    check(panel._glass_material.shader == panel.GLASS_SHADER and not panel.is_processing(), "disabled effects preserve exact baseline path")
    e.edge_light_enabled = true
    check(panel._glass_material.shader == panel.EFFECT_SHADER, "resource change selects effect shader immediately")
    check(panel._glass_material.get_shader_parameter("quad_size") == panel.size, "full bounds retained")
    check(not panel.is_processing(), "single static edge light does not poll")
    check(not panel._glass_material.get_shader_parameter("frost_drift_enabled"), "edge independent of drift")
    e.palette_mode = AetherglassEffectStyle.PaletteMode.CYCLE
    check(panel.is_processing(), "cycle animation starts")
    panel._process(1)
    var phase := panel.elapsed
    e.motion_enabled = false
    check(not panel.is_processing(), "reduced motion stops processing")
    panel._process(1)
    check(panel.elapsed == phase, "freeze retains phase")
    e.motion_enabled = true
    panel._process(1)
    check(panel.elapsed > phase, "resume continues phase")
    e.edge_light_enabled = false
    e.frost_drift_enabled = true
    check(not panel._glass_material.get_shader_parameter("edge_light_enabled") and panel.is_processing(), "drift independent of edge")
    var style := AetherglassStyle.new()
    panel.glass_style = style
    style.diffusion_enabled = false
    check(not panel.is_processing(), "drift does not process for sharp glass")
    style.diffusion_enabled = true
    check(panel.is_processing(), "diffusion restores drift")
    var frosting := AetherglassEffectBinding.new(style, &"frosting")
    check(frosting.apply(-1.0) and not panel.is_processing() and not panel._glass_material.get_shader_parameter("diffusion_enabled"), "clear glass takes the sharp path and suspends drift")
    check(frosting.apply(2.0) and not frosting.apply(NAN) and style.frosting == 1.0 and panel.is_processing() and panel._glass_material.get_shader_parameter("sample_spacing") == style.blur_spacing, "full frosting restores the authored kernel and motion")
    style.live_backdrop = false
    check(panel._glass_material.shader == panel.FLAT_SHADER and not panel.is_processing(), "flat mode preserves original fallback")
    style.live_backdrop = true
    e.frost_drift_enabled = false
    e.edge_light_enabled = true
    var cycled: Color = panel._glass_material.get_shader_parameter("light_colors")[0]
    e.palette_mode = AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
    check(not panel.is_processing(), "simultaneous light static")
    check(cycled != e.palette[0] and panel._glass_material.get_shader_parameter("light_colors")[0] == e.palette[0] and panel._glass_material.get_shader_parameter("light_intensities")[0] == e.intensities[0], "leaving cycle restores the first light and power")
    e.brightness = 0.53
    style.live_backdrop = false
    e.palette = PackedColorArray([Color.GOLD, Color.DEEP_PINK])
    e.intensities = PackedFloat32Array([0.75, 0.5])
    style.live_backdrop = true
    check(panel._glass_material.get_shader_parameter("edge_brightness") == 0.53 and panel._glass_material.get_shader_parameter("palette_count") == 2 and panel._glass_material.get_shader_parameter("light_colors")[1] == Color.DEEP_PINK and panel._glass_material.get_shader_parameter("light_intensities")[1] == 0.5, "re-entering live glass uploads palette edits made in flat mode")
    e.palette = PackedColorArray()
    check(panel._glass_material.get_shader_parameter("palette_count") == 1 and panel._glass_material.get_shader_parameter("light_colors")[0] == Color.WHITE, "empty palette uses white fallback")
    var colors := PackedColorArray()
    for i in range(12): colors.append(Color(2,-1,0.5,0))
    e.palette = colors
    check(e.palette.size() == 8 and e.palette[0] == Color(2,0,0.5,1), "palette bounded to eight and finite nonnegative RGB")
    e.intensities = PackedFloat32Array([-1,2,NAN])
    var powers = panel._glass_material.get_shader_parameter("light_intensities")
    check(powers[0] == 0 and powers[1] == 2 and powers[2] == 0 and powers[3] == 1, "nonnegative intensity and missing fallback")
    e.drift_amount = NAN
    e.brightness = INF
    check(e.drift_amount == 0 and e.brightness == 0, "nonfinite controls sanitized")
    var replacement := AetherglassEffectStyle.new()
    panel.effects = replacement
    e.edge_light_enabled = false
    e.frost_drift_enabled = true
    check(e.changed.get_connections().is_empty() and panel._glass_material.shader == panel.GLASS_SHADER, "old resource detached")
    replacement.frost_drift_enabled = true
    panel.hide()
    check(not panel.is_processing(), "hidden effect pauses processing")
    panel.show()
    check(panel.is_processing(), "visible effect resumes processing")
    replacement.motion_enabled = false
    var packed := PackedScene.new()
    check(packed.pack(panel) == OK, "effect panel packs")
    var copy := packed.instantiate() as AetherglassEffectPanel
    root.add_child(copy)
    check(copy.effects.frost_drift_enabled and not copy.effects.motion_enabled, "packed resource flags survive reload")
    var ui: Control = load("res://demo/light_study/demo.tscn").instantiate()
    root.add_child(ui)
    check(not ui.effect.edge_light_enabled and not ui.effect.frost_drift_enabled, "demo starts off")
    var drift_slider: HSlider = ui.find_children("*", "HSlider", true, false)[3]
    ui.toggles[1].button_pressed = true
    drift_slider.value = 1.0
    check(ui.effect.drift_amount == 1.0 and ui.sample._glass_material.get_shader_parameter("drift_amount") == 1.0, "slider drives 100 percent through resource to shader")
    drift_slider.value = 0.035
    ui.toggles[1].button_pressed = false
    ui.toggles[0].button_pressed = true
    check(ui.sample._glass_material.shader == ui.sample.EFFECT_SHADER, "real checkbox updates material")
    ui.fields[0].text = "#112233"
    ui.fields[0].text_changed.emit("#112233")
    check(ui.effect.palette[0] == Color("112233"), "hex editor reassigns resource palette")
    ui.fields[0].text = "invalid"
    ui.fields[0].text_changed.emit("invalid")
    check(ui.effect.palette[0] == Color("112233") and ui.status.text.contains("Invalid"), "invalid hex retains valid color")
    ui.toggles[2].button_pressed = false
    var bgtime: float = ui.scenery.elapsed
    await frames()
    check(ui.scenery.elapsed > bgtime, "background moves independent of material")
    ui.toggles[3].button_pressed = false
    bgtime = ui.scenery.elapsed
    await frames()
    check(ui.scenery.elapsed == bgtime and not ui.scenery.is_processing(), "background pause stops the frame callback")
    ui.toggles[3].button_pressed = true
    await frames()
    check(ui.scenery.elapsed > bgtime, "the background can resume without the material")
    var shared := AetherglassMaterial.new()
    shared.effects.edge_light_enabled = true
    var bound := AetherglassMaterialPanel.new()
    shared.tint_color = Color("9850bd")
    bound.radius_override = 6.0
    bound.shared_material = shared
    root.add_child(bound)
    var switches := []
    bound._glass_material.changed.connect(func(): switches.append(bound._glass_material.shader))
    var layer := bound.glass_style
    var edits := []
    layer.changed.connect(func(): edits.append(true))
    shared.effects.brightness = 0.48
    shared.tint_strength = 0.4
    check(switches.is_empty() and is_equal_approx(bound._glass_material.get_shader_parameter("edge_brightness"), 0.48), "editing live uniforms never switches shaders")
    var film := shared.glass_style.tint * Color.WHITE.lerp(Color("9850bd"), 0.4)
    check(edits.size() == 1 and bound.glass_style == layer and bound._glass_material.get_shader_parameter("tint") == film, "one private layer update per film change")
    shared.glass_style.blur_lod = 1.25
    check(layer.blur_lod == 1.25 and layer.corner_radius == 6.0 and shared.glass_style.corner_radius == 12.0, "overrides follow source without mutating shared style")
    shared.glass_style.frosting = 0.5
    check(layer.frosting == 0.5 and bound._glass_material.get_shader_parameter("sample_spacing") == 1.75 and bound._glass_material.get_shader_parameter("blur_lod") == 0.625 and shared.glass_style.blur_spacing == 7.0, "private overrides scale the kernel without overwriting the shared settings")
    bound.radius_override = -1.0
    check(bound.glass_style == shared.resolve_style() and bound.glass_style != layer, "clearing the last override restores the resolved style")
    var previous := shared.effects
    shared.effects = AetherglassEffectStyle.new()
    check(switches == [panel.GLASS_SHADER] and previous.changed.get_connections().is_empty(), "replacing effects switches shader once and detaches old effect")
    bound.queue_free()
    ui.queue_free()
    panel.queue_free()
    copy.queue_free()
    await process_frame
    await check_visualizers()
    finish("EFFECT REGRESSION")

func check_visualizers() -> void:
    var panel := AetherglassMaterialPanel.new()
    var appearance := AetherglassMaterial.new()
    panel.size = Vector2(304, 118)
    panel.shared_material = appearance
    root.add_child(panel)
    check(panel._surface.get_child_count() == 0, "ordinary material has no visualizer layer")
    var style := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.TESLA_COIL)
    var input := style.input
    appearance.visualizer = style
    var layer := panel._visual_layer
    var shader := layer.material as ShaderMaterial
    check(layer.size == panel.size and layer.mouse_filter == Control.MOUSE_FILTER_IGNORE, "overlay stays behind content at panel bounds")
    check(shader.get_shader_parameter("algorithm") == 12 and style.resource_name == "Stormglass", "Tesla Coil preset selects the electrical algorithm")
    panel.size = Vector2(352, 132)
    panel.radius_override = 25
    panel.opacity_scale = 0.75
    check(shader.get_shader_parameter("quad_size") == panel.size and shader.get_shader_parameter("corner_radius") == 25.0, "mask follows size and private radius")
    check(is_equal_approx(shader.get_shader_parameter("intensity"), style.intensity * 0.75 * 0.94), "mask follows surface opacity")
    appearance.glass_style.live_backdrop = false
    check(panel._glass_material.shader == panel.FLAT_SHADER and layer == panel._visual_layer and not shader.shader.code.contains("hint_screen_texture"), "visuals keep flat mode free of capture")
    appearance.effects.edge_light_enabled = true
    appearance.glass_style.live_backdrop = true
    check(panel._glass_material.shader == panel.EFFECT_SHADER and panel._visual_layer == layer, "optional overlay coexists with live edge light")
    input.attack = 1.0
    input.set_scalar(1.0)
    await frames()
    check(input.levels.x > 0 and input.levels.x < 1 and input.levels.x == input.levels.z, "smoothed scalar approaches its target across all channels")
    input.attack = 0.0
    input.release = 0.0
    input.set_vector(Vector3(1.4, 0.6, NAN))
    await frames()
    check(shader.get_shader_parameter("drive").is_equal_approx(Vector4(1.0, 0.6, 0.0, 0.0)), "vector enters shader with normalized finite channels")
    style.mapping = AetherglassVisualizer.Mapping.MID
    style.gain = 0.5
    check(shader.get_shader_parameter("drive").is_equal_approx(Vector4(0.3, 0.3, 0.3, 0.0)), "mapping and gain select the intended input")
    style.mapping = AetherglassVisualizer.Mapping.EVENT
    input.pulse()
    await frames(2)
    var peak: float = shader.get_shader_parameter("drive").w
    await frames(3)
    check(peak > 0.0 and shader.get_shader_parameter("drive").w < peak, "pulse reaches shader and decays")
    var copy := appearance.make_local()
    copy.visualizer.highlight = Color.ORANGE
    check(copy.visualizer.input == input and copy.visualizer.highlight != style.highlight, "local appearance edits keep shared drive independent of the palette")
    panel.local_material = copy
    check(input.sampled.get_connections().size() == 1, "local switch reuses one subscription")
    panel.hide()
    check(input.sampled.get_connections().is_empty() and input._clock == null, "hidden panel stops the shared clock")
    panel.show()
    panel.local_material = null
    style.quality = AetherglassVisualizer.Quality.STILL
    var still: float = shader.get_shader_parameter("phase")
    await frames()
    check(input._clock == null and shader.get_shader_parameter("phase") == still, "still quality stops updates")
    style.quality = AetherglassVisualizer.Quality.ECONOMY
    check(shader.get_shader_parameter("economy") and input._clock != null, "economy chooses the lightweight gradient")
    style.enabled = false
    check(not layer.visible and input._clock == null, "disabled layer stops updates")
    style.enabled = true
    appearance.glass_style.opacity = 0.0
    check(not layer.is_visible_in_tree() and input._viewers == 0 and input._clock == null, "transparent material suspends the visualizer")
    appearance.glass_style.opacity = 0.8
    check(layer.is_visible_in_tree() and input._viewers == 1 and is_equal_approx(shader.get_shader_parameter("intensity"), 0.8 * 0.75 * style.intensity), "opacity restores the existing masked layer")
    var top := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.VORONOI)
    top.intensity = style.intensity * 0.5
    top.blend = AetherglassVisualizer.Blend.SCREEN
    top.gradient = AetherglassVisualizer.GradientMode.LINEAR
    top.gradient_angle = 90.0
    top.input.attack = 0.0
    top.input.set_scalar(0.75)
    appearance.stack_limit = 0.45
    appearance.overlays = [top]
    await frames()
    check(panel._surface.get_child_count() == 1 and shader.get_shader_parameter("layer_count") == 2 and shader.get_shader_parameter("b_blend") == 2, "two built-in lights share one masked surface")
    check(is_equal_approx(shader.get_shader_parameter("intensity"), 0.30) and is_equal_approx(shader.get_shader_parameter("b_intensity"), 0.15) and is_equal_approx(layer.self_modulate.a, 0.6), "the combined limit preserves the two-to-one ratio through opacity and widget scaling")
    check(is_equal_approx(shader.get_shader_parameter("b_drive").x, 0.75) and shader.get_shader_parameter("drive").x == 0.0 and is_equal_approx(shader.get_shader_parameter("b_gradient").w, 1.0), "the upper pattern has independent input and gradient direction")
    var local_stack := appearance.make_local()
    local_stack.overlays[0].intensity = 0.0
    check(local_stack.stack_limit == 0.45 and local_stack.overlays[0].input == top.input and top.intensity > 0.0, "copying a stack shares its sources and isolates its edits")
    var top_phase: float = shader.get_shader_parameter("b_phase")
    check(appearance.set_visualizers([top, style]) and shader.get_shader_parameter("phase") == top_phase and shader.get_shader_parameter("b_algorithm") == style.pattern, "moving a pattern preserves its phase and changes its draw order")
    check(not appearance.set_visualizers([style, top, style, top]) and appearance.visualizer == top, "an oversized stack is rejected without a partial edit")
    top.enabled = false
    check(top.input._viewers == 0 and input._viewers == 1 and shader.get_shader_parameter("intensity") == 0.0, "a muted first slot releases only its own input")
    top.enabled = true
    appearance.stack_limit = 0.0
    check(not layer.visible and top.input._clock == null and input._clock == null, "zero light budget releases all clocks")
    appearance.stack_limit = 0.45
    check(layer.visible and top.input._viewers == 1 and input._viewers == 1, "restoring the budget resumes both inputs once")
    appearance.set_visualizers([style])
    check(top.changed.get_connections().is_empty() and top.input._viewers == 0 and is_equal_approx(shader.get_shader_parameter("intensity"), 0.8 * 0.75 * style.intensity), "removing overlays restores the original unbounded single preset")
    root.remove_child(panel)
    check(input._clock == null and style.changed.get_connections().is_empty(), "leaving releases input and preset observers")
    root.add_child(panel)
    check(input.sampled.get_connections().size() == 1 and input._clock != null, "returning subscribes exactly once")
    appearance.visualizer = null
    await frames()
    check(panel._surface.get_child_count() == 0 and input._clock == null, "clearing the preset removes all overlay work")
    check_bindings(panel)
    panel.queue_free()
    var buses := AudioServer.bus_count
    check(not input.listen_to_bus(&"No Aetherglass analyzer") and AudioServer.bus_count == buses, "missing audio source leaves host mixer unchanged")
    var gallery: Control = load("res://demo/visualizers/gallery.tscn").instantiate()
    gallery.preset_dir = "res://tests"
    root.add_child(gallery)
    await frames()
    check(gallery.source._viewers == 1 and gallery._atlas.render_target_update_mode == SubViewport.UPDATE_DISABLED and gallery.get_node("%Reference").texture.get_width() > 0, "the first Studio frame needs only one live effect and a real reference sheet")
    var missing_help := PackedStringArray()
    for control: Control in gallery.get_node("Frame").find_children("*", "Control", true, true):
        var caption := control is Label and (control.name.ends_with("Label") or control.name.ends_with("Value"))
        if caption or control is BaseButton or control is HSlider or control is LineEdit:
            if control.tooltip_text.is_empty() or control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
                missing_help.append(control.name)
    check(missing_help.is_empty() and not gallery.get_node("%Speed").tooltip_text.is_empty(), "Studio controls and setting names need hover help. Missing " + ", ".join(missing_help))
    gallery.quality.select(AetherglassVisualizer.Quality.STILL)
    gallery.quality.item_selected.emit(gallery.quality.selected)
    check(gallery.source._viewers == 0 and gallery.mapping.disabled and not gallery.get_node("%Speed").editable and not gallery.get_node("%Sensitivity").editable, "Still detaches the input and marks inactive controls")
    gallery.quality.select(AetherglassVisualizer.Quality.FULL)
    gallery.quality.item_selected.emit(gallery.quality.selected)
    gallery.mapping.select(AetherglassVisualizer.Mapping.EVENT)
    gallery.mapping.item_selected.emit(gallery.mapping.selected)
    gallery.preview.grab_focus()
    send_key(KEY_SPACE)
    await frames(2)
    var event_drive: Vector4 = gallery.preview._visual_layer.material.get_shader_parameter("drive")
    check(not gallery.mapping.disabled and event_drive.w > 0.0 and event_drive.x == 0.0, "a focused preview sends a real event to the selected Events only shader")
    gallery.mapping.select(AetherglassVisualizer.Mapping.ALL)
    gallery.mapping.item_selected.emit(gallery.mapping.selected)
    var ids := {}
    var opening_program: Shader = gallery.preview._visual_layer.material.shader
    for page in gallery._pages:
        page.pressed.emit()
        for tile in gallery.tiles:
            tile.pressed.emit()
            var pattern: int = gallery.current.pattern
            var active: ShaderMaterial = gallery.preview._visual_layer.material
            if tile.accessibility_name == String(AetherglassVisualizer.Pattern.keys()[pattern]).capitalize() and active.get_shader_parameter("algorithm") == pattern and active.shader == opening_program:
                ids[pattern] = true
    check(ids.size() == 45 and ids.size() == AetherglassVisualizer.Pattern.size(), "all three pages select distinct labeled algorithms without switching the Studio shader")
    gallery.get_node("%Originals").pressed.emit()
    gallery.tiles[0].pressed.emit()
    gallery.live.button_pressed = true
    gallery.live.pressed.emit()
    await frames(17)
    check(gallery.source._viewers == 16 and gallery.thumbnails[0].shared_material.visualizer.pattern == AetherglassVisualizer.Pattern.TESLA_COIL, "only one page of reference lights animates on demand")
    var manual: AetherglassSlider = gallery.preview_fill
    var initial := manual.value
    gallery.get_node("%FillMode").button_pressed = true
    var bar: AetherglassProgressBar = gallery.bar
    gallery._simulation_time = PI / (2.0 * 0.87)
    gallery._simulate()
    check(not manual.is_visible_in_tree() and manual.value == initial and bar.value == 95, "simulation sweeps the real bar and leaves the hidden manual control alone")
    gallery.manual.button_pressed = true
    manual.value = 0.61
    await frames()
    check(manual.is_visible_in_tree() and not gallery.is_processing() and bar.value == 61 and bar.fill_material == gallery.preview.shared_material, "manual preview fill owns the native value")
    var glass: AetherglassStyle = bar.fill_material.glass_style
    var frost: HSlider = gallery.get_node("%Frosting")
    var live: Button = gallery.get_node("%LiveGlass")
    var opacity := glass.opacity
    gallery.get_node("%BaseOpacity").value = 1.0
    frost.value = 0.5
    check(live.button_pressed and frost.editable and bar.fill_material.base_opacity == 1.0 and glass.frosting == 0.5 and glass.opacity == opacity and bar._fill._glass_material.get_shader_parameter("blur_lod") == glass.blur_lod * 0.5, "Studio controls independently reach a real fill")
    live.button_pressed = false
    live.pressed.emit()
    check(not frost.editable and bar._fill._glass_material.shader == panel.FLAT_SHADER and bar._fill._glass_material.get_shader_parameter("base_layer") == bar.fill_material.base_color, "flat mode keeps the backing and disables the live frosting control")
    gallery.get_node("%PanelMode").button_pressed = true
    check(not manual.is_visible_in_tree() and gallery.preview.visible and not bar.visible and gallery.source._viewers == 16, "a plain panel has no fill slider and releases the preview fill")
    gallery._game.button_pressed = true
    gallery._game.pressed.emit()
    manual.value = 0.18
    var game: AetherglassMaterial = gallery.preview.shared_material
    check(manual.is_visible_in_tree() and is_equal_approx(game.custom_effect.get_shader_parameter("charge"), 0.18) and game.effects.edge_light_enabled, "low health sets the host meter and stock edge light")
    var snapshot: AetherglassMaterial = gallery.get_workbench_material()
    check(snapshot.custom_effect == null and not snapshot.effects.edge_light_enabled and not snapshot.glass_style.live_backdrop and game.glass_style.live_backdrop and snapshot.base_opacity == 1.0, "Workbench gets the authored backing and glass without the temporary health demo")
    gallery.get_node("%FillMode").button_pressed = true
    check(is_equal_approx(bar.ratio, 0.18) and not game.custom_effect_enabled and not bar._fill._custom_layer.visible and game.effects.edge_light_enabled, "a warning keeps one actual 18% endpoint without another segmented fill inside it")
    gallery.get_node("%PanelMode").button_pressed = true
    manual.value = 0.85
    check(gallery.preview._custom_layer.visible and is_equal_approx(game.custom_effect.get_shader_parameter("charge"), 0.85) and not game.effects.edge_light_enabled, "returning to Panel restores segments and healing clears the warning")
    gallery._game.button_pressed = false
    gallery._game.pressed.emit()
    check(game.custom_effect == null and gallery.health_changed.get_connections().is_empty() and not game.glass_style.live_backdrop, "overlay removal detaches the host and restores flat glass")
    check(not manual.is_visible_in_tree() and AudioServer.bus_count == buses, "leaving the meter hides preview fill and Studio owns no audio bus")
    var authored := ShaderMaterial.new()
    authored.shader = preload("res://demo/visualizers/charge.gdshader")
    authored.set_shader_parameter("charge", 0.47)
    game.custom_effect = authored
    game.custom_effect_enabled = false
    gallery._game.button_pressed = true
    gallery._game.pressed.emit()
    snapshot = gallery.get_workbench_material()
    gallery._game.button_pressed = false
    gallery._game.pressed.emit()
    check(game.custom_effect == authored and not game.custom_effect_enabled and snapshot.custom_effect != null and snapshot.custom_effect != authored and not snapshot.custom_effect_enabled and is_equal_approx(snapshot.custom_effect.get_shader_parameter("charge"), 0.47), "leaving the demo and taking a snapshot both preserve a host shader, its uniforms and its disabled state")
    game.custom_effect = null
    game.custom_effect_enabled = true
    # The public driver must still accept an analyzer supplied by a game.
    AudioServer.add_bus()
    var bus := StringName("Aetherglass test %d" % gallery.get_instance_id())
    AudioServer.set_bus_name(buses, bus)
    AudioServer.add_bus_effect(buses, AudioEffectSpectrumAnalyzer.new())
    check(gallery.source.listen_to_bus(bus) and gallery.source._viewers == 16 and AudioServer.get_bus_effect_count(buses) == 1, "one host analyzer serves the shared input")
    gallery.source.stop_listening()
    var menu: OptionButton = gallery.get_node("%Blend")
    check(not menu.disabled and menu.selected == -1 and gallery.get_node("%BlendLabel").text == "Add layer with", "a single light offers a meaningful blend action")
    menu.item_selected.emit(AetherglassVisualizer.Blend.MULTIPLY)
    check(gallery._slot == 1 and game.overlays.size() == 1 and game.overlays[0].blend == AetherglassVisualizer.Blend.MULTIPLY and menu.selected == 3, "the first blend choice creates and selects an overlay")
    gallery.get_node("%LayerIntensity").value = 0.16
    var added: AetherglassVisualizer = gallery.current
    check(game.overlays.size() == 1 and game.overlays[0] == added and added.intensity == 0.16 and gallery.parameters[0].value == 0.16, "Studio intensity controls edit the selected overlay")
    gallery.get_node("%Backward").pressed.emit()
    check(game.visualizer == added and gallery._slot == 0 and not menu.disabled and menu.selected == game.overlays[0].blend, "after reorder the base menu shows the actual blend above it")
    menu.item_selected.emit(AetherglassVisualizer.Blend.NORMAL)
    check(gallery._slot == 1 and game.overlays[0].blend == AetherglassVisualizer.Blend.NORMAL and added.blend == AetherglassVisualizer.Blend.MULTIPLY, "a blend from the base targets and selects the second light without overwriting the base")
    gallery.get_node("%Worlds").pressed.emit()
    gallery.tiles[14].pressed.emit()
    check(game.overlays[0].pattern == AetherglassVisualizer.Pattern.JULIA_REEF and gallery.current.blend == AetherglassVisualizer.Blend.NORMAL and gallery.preview._visual_layer.material.get_shader_parameter("b_blend") == 1, "choosing the last tile preserves the selected mix across shader groups")
    check(gallery.preview._visual_layer.material.shader == opening_program and gallery.preview._visual_layer.material.get_shader_parameter("layer_count") == 2, "mixing groups uses the same precompiled Studio program")
    gallery.get_node("%Gradient").item_selected.emit(AetherglassVisualizer.GradientMode.LINEAR)
    gallery.get_node("%Depth").value = 0.37
    gallery.get_node("%PatternTab").button_pressed = true
    gallery.get_node("%PatternTab").pressed.emit()
    gallery.get_node("%Reset").pressed.emit()
    check(gallery.current.blend == AetherglassVisualizer.Blend.NORMAL and gallery.current.gradient == AetherglassVisualizer.GradientMode.LINEAR and is_equal_approx(gallery.current.gradient_strength, 0.37), "Pattern reset leaves the edited blend and gradient intact")
    gallery.get_node("%LayersTab").button_pressed = true
    gallery.get_node("%LayersTab").pressed.emit()
    gallery.get_node("%Signals").pressed.emit()
    gallery.get_node("%Quiet").pressed.emit()
    var quiet: AetherglassMaterial = gallery.preview.shared_material
    check(quiet.base_opacity == 0 and quiet.overlays.size() == 2 and quiet.effects.edge_on_interaction and quiet.effects.drift_amount == 1.0 and quiet.glass_style.live_backdrop, "the authored quiet stack retains a transparent live backing")
    snapshot = gallery.get_workbench_material()
    snapshot.overlays[0].intensity = 0.28
    snapshot.effects.edge_light_enabled = false
    check(quiet.effects.edge_light_enabled and is_equal_approx(quiet.overlays[0].intensity, 0.03) and snapshot.visualizer.input != gallery.source and snapshot.visualizer.input == snapshot.overlays[0].input and not snapshot.visualizer.input._preview_all_patterns, "Workbench can edit its own lights with a fresh shared driver independent of Studio")
    gallery.get_node("%FillMode").button_pressed = true
    check(bar.fill_material == quiet and bar._fill._visual_layer.material.get_shader_parameter("c_algorithm") == AetherglassVisualizer.Pattern.LIQUID_INTERFERENCE, "the third pattern reaches the actual progress fill")
    gallery.hide()
    check(gallery.source._viewers == 0 and gallery.source._clock == null and not gallery.is_processing() and gallery._atlas.render_target_update_mode == SubViewport.UPDATE_DISABLED, "the dormant Studio releases input and disables its thumbnail viewport")
    gallery.show()
    await frames(17)
    check(gallery.source._viewers == 18 and gallery.current == quiet.overlays[0] and bar.fill_material == quiet, "Studio resumes the selected quiet overlay with no duplicate viewers")
    check(gallery.get_node("%Variant").text.contains("Voronoi 3%") and gallery.get_node("%Quiet").text == "Restore previous", "the quiet comparison shows its actual mix and a return action")
    gallery.get_node("%Quiet").pressed.emit()
    check(gallery.preview.shared_material == game and gallery.current == game.overlays[0] and gallery.current.pattern == AetherglassVisualizer.Pattern.JULIA_REEF and bar.fill_material == game and gallery._page == 1, "restore returns the Worlds layer and the independently browsed Signals page on the real meter")
    gallery.live.button_pressed = false
    gallery.live.pressed.emit()
    await frames()
    check(gallery.source._viewers == 2 and gallery._atlas.render_target_update_mode == SubViewport.UPDATE_DISABLED, "turning off animation during a page change detaches all tiles")
    gallery.get_node("%RemoveLayer").pressed.emit()
    check(bar._fill._visual_layer.material.get_shader_parameter("layer_count") == 1 and menu.selected == -1, "going back to one layer removes both overlay uniforms from the active draw")
    gallery.queue_free()
    await frames()
    var layered: Control = load("res://demo/visualizers/gallery.tscn").instantiate()
    var original: AetherglassMaterial = layered.quiet_glass.make_local()
    original.effects.motion_enabled = false
    layered.get_node("%Preview").shared_material = original
    root.add_child(layered)
    await frames()
    check(layered.current.pattern == original.visualizer.pattern and layered.current != original.visualizer and layered.preview.shared_material.overlays.size() == 2 and layered.current.input == layered.source, "An Inspector-assigned Studio stack opens intact on an isolated preview driver")
    check(not layered.get_node("%Drift").button_pressed and not layered.get_node("%FrostSpeed").editable, "Saved reduced motion hides inactive drift settings")
    layered.get_node("%Drift").button_pressed = true
    check(layered.get_node("%FrostSpeed").editable and layered.preview.shared_material.effects.motion_enabled and not original.effects.motion_enabled, "Explicitly resuming frost only changes the preview")
    layered.queue_free()
    await frames()
    check(AudioServer.get_bus_index(bus) == buses and AudioServer.get_bus_effect_count(buses) == 1, "disconnect and scene teardown preserve the host audio bus")
    AudioServer.remove_bus(buses)

func check_bindings(panel: AetherglassMaterialPanel) -> void:
    var appearance := panel.shared_material
    var binding := AetherglassEffectBinding.new(appearance.glass_style, &"opacity")
    var edits := []
    appearance.changed.connect(func(): edits.append(true))
    check(binding.apply(2.0) and binding.apply(1) and appearance.glass_style.opacity == 1.0 and edits.size() == 1, "bounded bindings skip duplicate changes")
    check(not binding.apply(NAN) and not binding.apply(true) and appearance.glass_style.opacity == 1.0, "invalid input preserves the previous value")
    binding.parameter = &"resource_name"
    check(not binding.apply("renamed"), "only exported appearance parameters are bindable")
    binding.target = appearance.effects
    binding.parameter = &"palette_mode"
    check(binding.apply(2) and not binding.apply(3) and appearance.effects.palette_mode == AetherglassEffectStyle.PaletteMode.SIMULTANEOUS, "enum values must be declared")
    binding.parameter = &"brightness"
    check(binding.apply(1.7) and appearance.effects.brightness == 1.7, "or_greater permits higher light power")
    binding.parameter = &"palette"
    check(binding.apply(PackedColorArray([Color.SKY_BLUE])) and panel._glass_material.get_shader_parameter("light_colors")[0] == Color.SKY_BLUE, "palette binding reaches the stock shader")
    var custom := ShaderMaterial.new()
    appearance.custom_effect = custom
    binding.target = custom
    binding.parameter = &"health"
    check(not binding.apply(0.8) and not panel._custom_layer.visible, "an empty shader draws nothing")
    custom.shader = preload("res://demo/visualizers/charge.gdshader")
    binding.parameter = &"charge"
    check(binding.apply(-0.8) and custom.get_shader_parameter("charge") == 0.0 and panel._custom_layer.visible, "new shader exposes its named range")
    var local := appearance.make_local()
    local.custom_effect.set_shader_parameter("charge", 0.6)
    check(custom.get_shader_parameter("charge") == 0.0 and local.custom_effect.shader == custom.shader, "local overrides share shader code and isolate uniforms")
    appearance.visualizer = AetherglassVisualizer.new()
    binding.target = appearance.visualizer
    binding.parameter = &"speed"
    check(binding.apply(8.0) and appearance.visualizer.speed == 3.0, "animation speed is bounded")
    binding.parameter = &"highlight"
    check(binding.apply(Color.SALMON) and not binding.apply(Color(INF, 1, 1)) and panel._visual_layer.material.get_shader_parameter("highlight") == Color.SALMON, "finite colors reach the layer")
    binding.target = appearance
    binding.parameter = &"custom_effect_enabled"
    check(binding.apply(false) and not panel._custom_layer.visible and panel._visual_layer.visible, "host layer can be switched independently")
    check(binding.apply(true) and panel._custom_layer.get_index() > panel._visual_layer.get_index(), "the custom effect stays above a later visualizer")
    appearance.custom_effect = null
    check(panel._custom_layer == null and custom.changed.get_connections().is_empty(), "removal releases the previous custom material")
