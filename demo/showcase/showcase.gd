extends Control
var shared:=AetherglassMaterial.new()
var effect:AetherglassEffectStyle
var capacity:AetherglassCapacity
var preview:AetherglassMaterialPanel
var widget_panel:AetherglassMaterialPanel
var nested_panel:AetherglassMaterialPanel
var local_button:AetherglassButton
var action_button:AetherglassButton
var reset_button:AetherglassButton
var checkbox:AetherglassCheckBox
var scroll:ScrollContainer
var scrollbar:AetherglassScrollBar
var content:VBoxContainer
var sidebar:AetherglassMaterialSidebar
var scenery:Control
var fields:Array[LineEdit]=[]
var toggles:Array[CheckBox]=[]
var status:Label
var tint_picker:ColorPickerButton
var tint_slider:HSlider
var fps:Label
var readout:Label
var actions:int=0
var condition_label:Label
var warning_state:bool=false
func _ready() -> void:
 _fit_viewport()
 get_viewport().size_changed.connect(_fit_viewport)
 shared.glass_style.corner_radius=26.0
 effect=shared.effects
 effect.palette_mode=AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
 scenery=Control.new()
 scenery.set_script(load("res://demo/light_study/scenery.gd"))
 scenery.size=Vector2(1280,800)
 add_child(scenery)
 add_child(AetherglassBackdrop.new())
 label_at("AETHERGLASS / WIDGET SHOWCASE",Vector2(42,22),26)
 label_at("Material preview",Vector2(44,88),17)
 preview=make_panel(Vector2(42,120),Vector2(720,190))
 var preview_body:=VBoxContainer.new()
 preview_body.add_theme_constant_override("separation",12)
 preview.add_child(preview_body)
 capacity=AetherglassCapacity.new()
 capacity.caption="Energy"
 capacity.set_capacity(72,100)
 preview_body.add_child(capacity)
 label_at("Widgets",Vector2(44,335),17)
 widget_panel=make_panel(Vector2(42,365),Vector2(720,365))
 var body:=VBoxContainer.new()
 body.add_theme_constant_override("separation",12)
 widget_panel.add_child(body)
 var buttons:=HBoxContainer.new()
 buttons.add_theme_constant_override("separation",12)
 body.add_child(buttons)
 action_button=make_button("Activate")
 action_button.pressed.connect(func():actions+=1;readout.text="Activations: %d"%actions)
 buttons.add_child(action_button)
 reset_button=make_button("Reset")
 reset_button.pressed.connect(func():actions=0;readout.text="Activations: 0")
 buttons.add_child(reset_button)
 readout=title(buttons,"Activations: 0",16)
 checkbox=AetherglassCheckBox.new()
 checkbox.text="Enable actions"
 checkbox.shared_material=shared
 checkbox.button_pressed=true
 checkbox.toggled.connect(func(on:bool):action_button.disabled=not on;reset_button.disabled=not on)
 body.add_child(checkbox)
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",14)
 row.size_flags_vertical=Control.SIZE_EXPAND_FILL
 body.add_child(row)
 var scroll_row:=HBoxContainer.new()
 scroll_row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll_row.size_flags_vertical=Control.SIZE_EXPAND_FILL
 row.add_child(scroll_row)
 scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.follow_focus=true
 scroll_row.add_child(scroll)
 content=VBoxContainer.new()
 content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",8)
 scroll.add_child(content)
 for index in range(14):
  var item:=AetherglassButton.new()
  item.text="Loadout %02d"%(index+1)
  item.shared_material=shared
  item.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  item.pressed.connect(func():readout.text="Selected loadout %02d"%(index+1))
  content.add_child(item)
 scrollbar=AetherglassScrollBar.new()
 scrollbar.shared_material=shared
 scrollbar.scroll_target=scroll
 scrollbar.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll_row.add_child(scrollbar)
 nested_panel=AetherglassMaterialPanel.new()
 nested_panel.shared_material=shared
 nested_panel.custom_minimum_size.x=270
 nested_panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
 row.add_child(nested_panel)
 var nested_body:=VBoxContainer.new()
 nested_body.add_theme_constant_override("separation",12)
 nested_panel.add_child(nested_body)
 title(nested_body,"Local material override",17)
 local_button=make_button("Simulate low energy")
 local_button.local_material=shared.make_local()
 local_button.local_material.tint_color=Color("087f5b")
 local_button.local_material.tint_strength=0.35
 local_button.local_material.effects.edge_light_enabled=true
 local_button.local_material.effects.palette=PackedColorArray([Color("b9a0f7"),Color("087f5b")])
 local_button.local_material.effects.intensities=PackedFloat32Array([1,1])
 local_button.local_material.effects.palette_mode=AetherglassEffectStyle.PaletteMode.CYCLE
 local_button.local_material.effects.cycle_speed=0.17
 local_button.local_material.effects.brightness=0.31
 local_button.local_material.effects.frost_drift_enabled=false
 local_button.pressed.connect(func():set_energy_warning(not warning_state))
 nested_body.add_child(local_button)
 condition_label=title(nested_body,"Energy: normal",16)
 sidebar=AetherglassMaterialSidebar.new()
 sidebar.position=Vector2(794,20)
 sidebar.size=Vector2(460,760)
 sidebar.heading="Material controls"
 sidebar.shared_material=shared
 var toggle_light:=AetherglassEffectStyle.new()
 toggle_light.edge_light_enabled=true
 toggle_light.frost_drift_enabled=false
 toggle_light.palette_mode=AetherglassEffectStyle.PaletteMode.CYCLE
 toggle_light.palette=PackedColorArray([Color("b9a0f7"),Color("087f5b")])
 toggle_light.intensities=PackedFloat32Array([1,1])
 toggle_light.cycle_speed=0.17
 toggle_light.brightness=maxf(toggle_light.brightness,0.42)
 sidebar.toggle_effects=toggle_light
 add_child(sidebar)
 build_material_controls(sidebar.get_content_container())
 fps=Label.new()
 fps.position=Vector2(1158,0)
 fps.add_theme_font_size_override("font_size",14)
 add_child(fps)
func _process(_delta:float) -> void:
 fps.text="FPS %d"%int(Engine.get_frames_per_second())
func make_panel(at:Vector2,extent:Vector2) -> AetherglassMaterialPanel:
 var panel:=AetherglassMaterialPanel.new()
 panel.position=at
 panel.size=extent
 panel.shared_material=shared
 add_child(panel)
 return panel
func make_button(text:String) -> AetherglassButton:
 var button:=AetherglassButton.new()
 button.text=text
 button.shared_material=shared
 return button
# A host game can call this from its energy/status event. No game singleton required.
func set_energy_warning(low:bool) -> void:
 warning_state=low
 capacity.set_capacity(15 if low else 72,100)
 var appearance:AetherglassMaterial=local_button.local_material
 appearance.tint_color=Color("cf572a") if low else Color("087f5b")
 appearance.tint_strength=0.6 if low else 0.35
 appearance.effects.brightness=0.6 if low else 0.31
 appearance.effects.palette=PackedColorArray([Color("ff9c66")]) if low else PackedColorArray([Color("b9a0f7"),Color("087f5b")])
 appearance.effects.palette_mode=AetherglassEffectStyle.PaletteMode.SINGLE if low else AetherglassEffectStyle.PaletteMode.CYCLE
 condition_label.text="Energy: low" if low else "Energy: normal"
 local_button.text="Restore energy" if low else "Simulate low energy"
func build_material_controls(v:VBoxContainer) -> void:
 toggle(v,"Edge light",false,func(on:bool):effect.edge_light_enabled=on)
 toggle(v,"Frost drift",false,func(on:bool):effect.frost_drift_enabled=on)
 toggle(v,"Animate material",true,func(on:bool):effect.motion_enabled=on)
 toggle(v,"Move background",true,func(on:bool):scenery.motion_enabled=on)
 var modes:=OptionButton.new()
 for text in ["Single hex color","Smooth palette cycle","All colors at once"]:modes.add_item(text)
 modes.selected=2
 modes.item_selected.connect(func(index:int):effect.palette_mode=index as AetherglassEffectStyle.PaletteMode)
 v.add_child(modes)
 title(v,"HEX COLOR                         INTENSITY",12)
 for i in range(3):
  var row:=HBoxContainer.new()
  v.add_child(row)
  var field:=LineEdit.new()
  field.text="#"+effect.palette[i].to_html(false).to_upper()
  field.custom_minimum_size.x=130
  fields.append(field)
  row.add_child(field)
  var index:int=i
  field.text_changed.connect(func(text:String):
   if is_valid_hex(text):
    var palette:=effect.palette.duplicate()
    palette[index]=Color(text)
    effect.palette=palette
   refresh_palette_validation())
  var spin:=SpinBox.new()
  spin.min_value=0
  spin.max_value=1
  spin.allow_greater=true
  spin.step=0.05
  spin.value=effect.intensities[i]
  spin.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  spin.value_changed.connect(func(value:float):
   var powers:=effect.intensities.duplicate()
   powers[index]=value
   effect.intensities=powers)
  row.add_child(spin)
 status=title(v,"",12)
 status.hide()
 slider(v,"Brightness",0,1,0.01,effect.brightness,func(value:float):effect.brightness=value)
 slider(v,"Inward spread",1,180,1,effect.spread_px,func(value:float):effect.spread_px=value)
 slider(v,"Cycle speed",0,1,0.01,effect.cycle_speed,func(value:float):effect.cycle_speed=value)
 slider(v,"Frost variation",0,1,0.001,effect.drift_amount,func(value:float):effect.drift_amount=value)
 slider(v,"Frost speed",0,2,0.01,effect.drift_speed,func(value:float):effect.drift_speed=value)
 var tint_row:=HBoxContainer.new()
 v.add_child(tint_row)
 title(tint_row,"Window tint",14)
 tint_picker=ColorPickerButton.new()
 tint_picker.color=Color("73b3e6")
 tint_picker.edit_alpha=false
 shared.tint_color=tint_picker.color
 tint_picker.custom_minimum_size=Vector2(42,28)
 tint_row.add_child(tint_picker)
 tint_picker.color_changed.connect(func(color:Color):shared.tint_color=color)
 slider(v,"Tint strength",0,1,0.01,0.0,func(value:float):shared.tint_strength=value)
 tint_slider=v.get_child(v.get_child_count()-1) as HSlider
 tint_slider.allow_greater=false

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
 var control := AetherglassCheckBox.new()
 control.shared_material = shared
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
 var control := AetherglassSlider.new()
 control.shared_material = shared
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
  status.visible = not invalid_rows.is_empty()
  status.text = "" if invalid_rows.is_empty() else "Invalid row(s): %s. Use #RRGGBB; last valid kept." % ", ".join(invalid_rows)

func _fit_viewport() -> void:
 var viewport_size := get_viewport_rect().size
 var fit := minf(viewport_size.x / 1280.0, viewport_size.y / 800.0)
 scale = Vector2.ONE * fit

