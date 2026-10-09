extends Control
var effect := AetherglassEffectStyle.new()
var tint_colors: Array[ColorPickerButton] = []
var tint_strengths: Array[HSlider] = []
var reference: AetherglassPanel
var sample: AetherglassEffectPanel
var scenery: Control
var sidebar: AetherglassSidebar
var fps: Label
var status: Label
var fields: Array[LineEdit] = []
var toggles: Array[CheckBox] = []
var recording: bool = false
var frame_index: int = 0
var capture_dir: String = ""
func _ready() -> void:
 _fit_viewport()
 get_viewport().size_changed.connect(_fit_viewport)
 effect.palette_mode = AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
 var bg := Control.new()
 scenery = bg
 bg.set_script(load("res://demo/light_study/scenery.gd"))
 bg.size = Vector2(1280, 800)
 add_child(bg)
 add_child(AetherglassBackdrop.new())
 label_at("AETHERGLASS / LIGHT STUDY", Vector2(42, 24), 28)
 label_at("Reusable glass effects · Compatibility renderer · effects start off", Vector2(44, 66), 15)
 label_at("REFERENCE  /  original frosted glass", Vector2(44, 125), 16)
 var baseline := AetherglassPanel.new()
 reference = baseline
 baseline.position = Vector2(42, 162)
 baseline.size = Vector2(720, 230)
 baseline.glass_style = AetherglassStyle.new()
 baseline.glass_style.corner_radius = 26
 add_child(baseline)
 fill_card(baseline, "Quiet material. Clear information.", "The original blur, tint and rim stay intact.", "72 / 100    CAPACITY")
 label_at("EFFECT PANEL  /  live controls", Vector2(44, 435), 16)
 sample = AetherglassEffectPanel.new()
 sample.effects = effect
 sample.position = Vector2(42, 471)
 sample.size = Vector2(720, 230)
 sample.glass_style = baseline.glass_style.duplicate()
 add_child(sample)
 fill_card(sample, "Light at the edge. Frost beneath.", "Text and child controls never enter the effect shader.", "72 / 100    CAPACITY")
 label_at("Background moves behind both cards. Pause it independently →", Vector2(44, 741), 15)
 sidebar = AetherglassSidebar.new()
 sidebar.position = Vector2(794, 20)
 sidebar.size = Vector2(460, 760)
 sidebar.heading = "Material controls"
 var toggle_light := AetherglassEffectStyle.new()
 toggle_light.edge_light_enabled = true
 toggle_light.frost_drift_enabled = false
 toggle_light.palette_mode = AetherglassEffectStyle.PaletteMode.CYCLE
 toggle_light.palette = PackedColorArray([Color("b9a0f7"), Color("087f5b")])
 toggle_light.intensities = PackedFloat32Array([1.0, 1.0])
 toggle_light.cycle_speed = 0.17
 toggle_light.brightness = 0.31
 sidebar.toggle_effects = toggle_light
 add_child(sidebar)
 var v := sidebar.get_content_container()
 fps = Label.new()
 fps.name = "FPS"
 fps.position = Vector2(1158, 0)
 fps.add_theme_font_size_override("font_size", 14)
 fps.text = "FPS —"
 add_child(fps)
 toggle(v, "Edge light", false, func(on: bool): effect.edge_light_enabled = on)
 toggle(v, "Frost drift (independent)", false, func(on: bool): effect.frost_drift_enabled = on)
 toggle(v, "Animate • off freezes current appearance", true, func(on: bool): effect.motion_enabled = on)
 toggle(v, "Move background • independent pause", true, func(on: bool): scenery.motion_enabled = on)
 var modes := OptionButton.new()
 for text in ["Single hex color", "Smooth palette cycle", "All colors at once"]:
  modes.add_item(text)
 modes.selected = 2
 modes.item_selected.connect(func(index: int): effect.palette_mode = index as AetherglassEffectStyle.PaletteMode)
 v.add_child(modes)
 title(v, "HEX COLOR                         INTENSITY", 12)
 for i in range(3):
  var row := HBoxContainer.new()
  v.add_child(row)
  var field := LineEdit.new()
  field.text = "#" + effect.palette[i].to_html(false).to_upper()
  field.custom_minimum_size.x = 130
  fields.append(field)
  row.add_child(field)
  var color_index: int = i
  field.text_changed.connect(func(text: String):
   if is_valid_hex(text):
    var palette := effect.palette.duplicate()
    palette[color_index] = Color(text)
    effect.palette = palette
   refresh_palette_validation()
  )
  var spin := SpinBox.new()
  spin.min_value = 0
  spin.max_value = 1
  spin.allow_greater = true
  spin.step = 0.05
  spin.value = effect.intensities[i]
  spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  spin.value_changed.connect(func(value: float):
   var powers := effect.intensities.duplicate()
   powers[color_index] = value
   effect.intensities = powers
  )
  row.add_child(spin)
 status = title(v, "Valid #RRGGBB colors. Single uses row 1.", 12)
 slider(v, "Overall brightness", 0, 1, 0.01, effect.brightness, func(value: float): effect.brightness = value)
 slider(v, "Inward spread · pixels", 1, 180, 1, effect.spread_px, func(value: float): effect.spread_px = value)
 slider(v, "Cycle · transitions / second", 0, 1, 0.01, effect.cycle_speed, func(value: float): effect.cycle_speed = value)
 slider(v, "Frost variation · 0–100% (default 3.5%)", 0, 1.0, 0.001, effect.drift_amount, func(value: float): effect.drift_amount = value)
 slider(v, "Frost drift speed", 0, 2, 0.01, effect.drift_speed, func(value: float): effect.drift_speed = value)
 title(v, "Palette API supports 1–8 colors; demo edits 3.\nEdge light and frost drift are independent.", 13)
 title(v, "High frost values exaggerate the effect for comparison.", 12)
 tint_controls(baseline, Vector2(435, 119))
 tint_controls(sample, Vector2(435, 429))
 var args := OS.get_cmdline_user_args()
 for arg in args:
  if arg.begins_with("--capture="):
   capture_dir = arg.trim_prefix("--capture=")
   DirAccess.make_dir_recursive_absolute(capture_dir)
   effect.edge_light_enabled = true
   effect.frost_drift_enabled = true
   effect.motion_enabled = false
   effect.palette_mode = AetherglassEffectStyle.PaletteMode.CYCLE
   modes.selected = 1
   toggles[0].set_pressed_no_signal(true)
   toggles[1].set_pressed_no_signal(true)
   scenery.motion_enabled = false
   recording = true
func _process(_delta: float) -> void:
 if fps != null:
  fps.text = "FPS %d" % int(Engine.get_frames_per_second())
 if recording:
  scenery.elapsed = float(frame_index) / 12.0
  scenery.queue_redraw()
  sample.elapsed = float(frame_index) / 12.0
  sample.apply_effects()
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(capture_dir.path_join("frame_%04d.png" % frame_index))
  frame_index += 1
  if frame_index >= 192:
   recording = false
   get_tree().quit()
func title(parent: Node, text: String, font_size: int) -> Label:
 var label := Label.new()
 label.text = text
 label.add_theme_font_size_override("font_size", font_size)
 parent.add_child(label)
 return label
func label_at(text: String, at: Vector2, font_size: int) -> void:
 var label := title(self, text, font_size)
 label.position = at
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
func toggle(parent: Node, text: String, initial: bool, callback: Callable) -> void:
 var control := CheckBox.new()
 control.text = text
 control.button_pressed = initial
 toggles.append(control)
 control.toggled.connect(callback)
 parent.add_child(control)
func slider(parent: Node, text: String, minimum: float, maximum: float, step: float, initial: float, callback: Callable) -> void:
 var row := HBoxContainer.new()
 parent.add_child(row)
 var label := title(row, text, 13)
 label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 var percent: bool = text.begins_with("Frost variation")
 var readout := title(row, ("%.1f%%" % (initial * 100.0)) if percent else str(initial), 13)
 var control := HSlider.new()
 control.min_value = minimum
 control.max_value = maximum
 control.allow_greater = true
 control.step = step
 control.value = initial
 control.value_changed.connect(callback)
 control.value_changed.connect(func(value: float): readout.text = ("%.1f%%" % (value * 100.0)) if percent else str(snappedf(value, 0.001)))
 parent.add_child(control)

static func is_valid_hex(text: String) -> bool:
 return text.length() == 7 and text.begins_with("#") and Color.html_is_valid(text)
func refresh_palette_validation() -> void:
 var invalid_rows := PackedStringArray()
 for i in range(fields.size()):
  var valid: bool = is_valid_hex(fields[i].text)
  fields[i].modulate = Color.WHITE if valid else Color("#FFB6A6")
  if not valid:
   invalid_rows.append(str(i + 1))
 if status != null:
  status.text = "Valid #RRGGBB colors. Single uses row 1." if invalid_rows.is_empty() else "Invalid row(s): %s. Use #RRGGBB; last valid kept." % ", ".join(invalid_rows)

func _fit_viewport() -> void:
 var viewport_size := get_viewport_rect().size
 var fit := minf(viewport_size.x / 1280.0, viewport_size.y / 800.0)
 scale = Vector2.ONE * fit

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
