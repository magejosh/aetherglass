extends SceneTree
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
    style.live_backdrop = false
    check(panel._glass_material.shader == panel.FLAT_SHADER and not panel.is_processing(), "flat mode preserves original fallback")
    style.live_backdrop = true
    e.frost_drift_enabled = false
    e.edge_light_enabled = true
    e.palette_mode = AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
    check(not panel.is_processing(), "simultaneous light static")
    e.palette = PackedColorArray()
    check(panel._glass_material.get_shader_parameter("palette_count") == 1, "empty palette uses white fallback")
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
    check(panel._glass_material.shader == panel.GLASS_SHADER, "old resource detached")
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
    ui.scenery._process(1)
    check(ui.scenery.elapsed > bgtime, "background moves independent of material")
    ui.toggles[3].button_pressed = false
    bgtime = ui.scenery.elapsed
    ui.scenery._process(1)
    check(ui.scenery.elapsed == bgtime, "background pause")
    ui.queue_free()
    panel.queue_free()
    copy.queue_free()
    await process_frame
    print("EFFECT REGRESSION: %s checks, %s failures" % [checks,failures])
    quit(1 if failures else 0)
