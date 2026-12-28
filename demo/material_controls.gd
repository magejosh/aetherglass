extends Control
## Shared by the native Light Study controls and the glass widget showcase.
var effect: AetherglassEffectStyle
var scenery: Control
var fps: Label
var status: Label
var fields: Array[LineEdit] = []
var toggles: Array[CheckBox] = []
var _appearance: AetherglassMaterial
var _valid_message: String
var _last_fps := -1

func setup(appearance: AetherglassMaterial = null) -> void:
 if appearance:
  _appearance = appearance
  effect = appearance.effects
  scenery = %Scenery
  fps = %FPS
  return
 effect = AetherglassEffectStyle.new()
 effect.palette_mode = AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
 scenery = preload("res://demo/light_study/scenery.gd").new()
 add_child(scenery)
 add_child(AetherglassBackdrop.new())
 _fit_viewport()
 resized.connect(_fit_viewport)

func _fit_viewport() -> void:
 var fit := minf(size.x / 1280.0, size.y / 800.0)
 if fit <= 0.0: return
 scale = Vector2.ONE * fit
 scenery.size = size / fit

func add_fps() -> void:
 fps = Label.new()
 fps.name = "FPS"
 fps.position = Vector2(1158, 0)
 fps.add_theme_font_size_override("font_size", 14)
 fps.text = "FPS —"
 add_child(fps)

func _process(_delta: float) -> void:
 var rate := int(Engine.get_frames_per_second())
 if rate != _last_fps:
  _last_fps = rate
  fps.text = "FPS %d" % rate

static func cycle_light(brightness: float) -> AetherglassEffectStyle:
 var light := AetherglassEffectStyle.new()
 light.edge_light_enabled = true
 light.frost_drift_enabled = false
 light.palette_mode = AetherglassEffectStyle.PaletteMode.CYCLE
 light.palette = PackedColorArray([Color("b9a0f7"), Color("087f5b")])
 light.intensities = PackedFloat32Array([1.0, 1.0])
 light.cycle_speed = 0.17
 light.brightness = brightness
 return light

func palette_editor(v: VBoxContainer, message: String = "") -> OptionButton:
 var modes := OptionButton.new()
 for text in ["Single hex color", "Smooth palette cycle", "All colors at once"]:
  modes.add_item(text)
 modes.selected = effect.palette_mode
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
 _valid_message = message
 status = title(v, message, 12)
 status.visible = not message.is_empty()
 return modes

static func is_valid_hex(text: String) -> bool:
 return text.length() == 7 and text.begins_with("#") and Color.html_is_valid(text)
func refresh_palette_validation() -> void:
 var invalid_rows := PackedStringArray()
 for i in range(fields.size()):
  var valid: bool = is_valid_hex(fields[i].text)
  fields[i].modulate = Color.WHITE if valid else Color("#FFB6A6")
  if not valid:
   invalid_rows.append(str(i + 1))
 status.text = _valid_message if invalid_rows.is_empty() else "Invalid row(s): %s. Use #RRGGBB; last valid kept." % ", ".join(invalid_rows)
 status.visible = not status.text.is_empty()

func title(parent: Node, text: String, font_size: int) -> Label:
 var label := Label.new()
 label.text = text
 label.add_theme_font_size_override("font_size", font_size)
 parent.add_child(label)
 return label
func label_at(text: String, at: Vector2, font_size: int) -> void:
 var label := title(self, text, font_size)
 label.position = at

func toggle(parent: Node, text: String, initial: bool, callback: Callable) -> void:
 var control: CheckBox = AetherglassCheckBox.new() if _appearance else CheckBox.new()
 if control is AetherglassCheckBox:
  control.shared_material = _appearance
 control.text = text
 control.button_pressed = initial
 toggles.append(control)
 control.toggled.connect(callback)
 parent.add_child(control)

func slider(parent: Node, text: String, minimum: float, maximum: float, step: float, initial: float, callback: Callable) -> HSlider:
 var row := HBoxContainer.new()
 parent.add_child(row)
 var label := title(row, text, 13)
 label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 var percent: bool = text.begins_with("Frost variation")
 var readout := title(row, ("%.1f%%" % (initial * 100.0)) if percent else str(initial), 13)
 var control: HSlider = AetherglassSlider.new() if _appearance else HSlider.new()
 if control is AetherglassSlider:
  control.shared_material = _appearance
 control.min_value = minimum
 control.max_value = maximum
 control.allow_greater = true
 control.step = step
 control.value = initial
 control.value_changed.connect(callback)
 control.value_changed.connect(func(value: float): readout.text = ("%.1f%%" % (value * 100.0)) if percent else str(snappedf(value, 0.001)))
 parent.add_child(control)
 return control
