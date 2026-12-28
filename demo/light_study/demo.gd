extends "res://demo/material_controls.gd"
var tint_colors: Array[ColorPickerButton] = []
var tint_strengths: Array[HSlider] = []
var reference: AetherglassPanel
var sample: AetherglassEffectPanel
var sidebar: AetherglassSidebar
var recording: bool = false
var frame_index: int = 0
var capture_dir: String = ""
func _ready() -> void:
 setup()
 label_at("AETHERGLASS / LIGHT STUDY", Vector2(42, 24), 28)
 label_at("Reusable glass effects · Compatibility renderer · effects start off", Vector2(44, 66), 15)
 label_at("REFERENCE  /  original frosted glass", Vector2(44, 125), 16)
 reference = AetherglassPanel.new()
 reference.position = Vector2(42, 162)
 reference.size = Vector2(720, 230)
 reference.glass_style = AetherglassStyle.new()
 reference.glass_style.corner_radius = 26
 add_child(reference)
 fill_card(reference, "Quiet material. Clear information.", "The original blur, tint and rim stay intact.", "72 / 100    CAPACITY")
 label_at("EFFECT PANEL  /  live controls", Vector2(44, 435), 16)
 sample = AetherglassEffectPanel.new()
 sample.effects = effect
 sample.position = Vector2(42, 471)
 sample.size = Vector2(720, 230)
 sample.glass_style = reference.glass_style.duplicate()
 add_child(sample)
 fill_card(sample, "Light at the edge. Frost beneath.", "Text and child controls never enter the effect shader.", "72 / 100    CAPACITY")
 label_at("Background moves behind both cards. Pause it independently →", Vector2(44, 741), 15)
 sidebar = AetherglassSidebar.new()
 sidebar.position = Vector2(794, 20)
 sidebar.size = Vector2(460, 760)
 sidebar.heading = "Material controls"
 sidebar.toggle_effects = cycle_light(0.31)
 add_child(sidebar)
 var v := sidebar.get_content_container()
 add_fps()
 toggle(v, "Edge light", false, func(on: bool): effect.edge_light_enabled = on)
 toggle(v, "Frost drift (independent)", false, func(on: bool): effect.frost_drift_enabled = on)
 toggle(v, "Animate • off freezes current appearance", true, func(on: bool): effect.motion_enabled = on)
 toggle(v, "Move background • independent pause", true, func(on: bool): scenery.motion_enabled = on)
 var modes := palette_editor(v, "Valid #RRGGBB colors. Single uses row 1.")
 slider(v, "Overall brightness", 0, 1, 0.01, effect.brightness, func(value: float): effect.brightness = value)
 slider(v, "Inward spread · pixels", 1, 180, 1, effect.spread_px, func(value: float): effect.spread_px = value)
 slider(v, "Cycle · transitions / second", 0, 1, 0.01, effect.cycle_speed, func(value: float): effect.cycle_speed = value)
 slider(v, "Frost variation · 0–100% (default 3.5%)", 0, 1.0, 0.001, effect.drift_amount, func(value: float): effect.drift_amount = value)
 slider(v, "Frost drift speed", 0, 2, 0.01, effect.drift_speed, func(value: float): effect.drift_speed = value)
 title(v, "Palette API supports 1–8 colors; demo edits 3.\nEdge light and frost drift are independent.", 13)
 title(v, "High frost values exaggerate the effect for comparison.", 12)
 tint_controls(reference, Vector2(435, 119))
 tint_controls(sample, Vector2(435, 429))
 var args := OS.get_cmdline_user_args()
 for arg in args:
  if arg.begins_with("--capture="):
   capture_dir = arg.trim_prefix("--capture=")
   var result := DirAccess.make_dir_recursive_absolute(capture_dir)
   if result != OK or DisplayServer.get_name() == "headless":
    push_error("Capture requires a renderer and writable directory %s (%s)" % [capture_dir, error_string(result)])
    get_tree().quit(1)
    return
   effect.edge_light_enabled = true
   effect.frost_drift_enabled = true
   effect.motion_enabled = false
   effect.palette_mode = AetherglassEffectStyle.PaletteMode.CYCLE
   modes.selected = 1
   toggles[0].set_pressed_no_signal(true)
   toggles[1].set_pressed_no_signal(true)
   scenery.motion_enabled = false
   recording = true

func _process(delta: float) -> void:
 super._process(delta)
 if recording:
  scenery.elapsed = float(frame_index) / 12.0
  scenery.queue_redraw()
  sample.elapsed = float(frame_index) / 12.0
  sample.apply_effects()
  await RenderingServer.frame_post_draw
  var path := capture_dir.path_join("frame_%04d.png" % frame_index)
  var result := get_viewport().get_texture().get_image().save_png(path)
  if result != OK:
   recording = false
   push_error("Capture failed at %s (%s)" % [path, error_string(result)])
   get_tree().quit(1)
   return
  frame_index += 1
  if frame_index >= 192:
   recording = false
   get_tree().quit()

func fill_card(panel: PanelContainer, heading: String, body: String, footer: String) -> void:
 var margin := MarginContainer.new()
 for side in ["left", "right", "top", "bottom"]:
  margin.add_theme_constant_override("margin_" + side, 19)
 panel.add_child(margin)
 var v := VBoxContainer.new()
 v.add_theme_constant_override("separation", 18)
 margin.add_child(v)
 title(v, heading, 26)
 title(v, body, 17)
 var bar := ProgressBar.new()
 bar.value = 72
 bar.show_percentage = false
 bar.custom_minimum_size.y = 12
 v.add_child(bar)
 title(v, footer, 14)

# Host-side colored film uses the existing tint API; no shader or effect duplication.
func tint_controls(panel: AetherglassPanel, at: Vector2) -> void:
 var neutral: Color = panel.glass_style.tint
 var row := HBoxContainer.new()
 row.position = at
 row.size = Vector2(310, 30)
 row.add_theme_constant_override("separation", 8)
 add_child(row)
 title(row, "Tint", 14)
 var picker := ColorPickerButton.new()
 picker.color = Color("73b3e6")
 picker.edit_alpha = false
 picker.custom_minimum_size = Vector2(42, 28)
 picker.tooltip_text = "Window tint color; strength starts at zero"
 row.add_child(picker)
 var strength := HSlider.new()
 strength.min_value = 0.0
 strength.max_value = 1.0
 strength.step = 0.01
 strength.value = 0.0
 strength.custom_minimum_size.x = 150
 strength.tooltip_text = "Window tint strength; updates live"
 row.add_child(strength)
 var readout := title(row, "0%", 14)
 readout.custom_minimum_size.x = 36
 var refresh := func():
  panel.glass_style.tint = neutral * Color.WHITE.lerp(picker.color, strength.value)
  readout.text = "%d%%" % roundi(strength.value * 100.0)
 picker.color_changed.connect(func(_value: Color): refresh.call())
 strength.value_changed.connect(func(_value: float): refresh.call())
 tint_colors.append(picker)
 tint_strengths.append(strength)
