extends "res://tests/suite.gd"

func run() -> void:
 root.size=Vector2i(1280,800)
 var ui:Control=load("res://demo/showcase/showcase.tscn").instantiate()
 root.add_child(ui)
 await frames(5)
 check(ui.sidebar._panel.size.y<=760,"custom checkbox/slider controls still fit sidebar")
 check(ui.toggles.size()==4,"four independent material toggles")
 for toggle in ui.toggles:check(toggle is AetherglassCheckBox,"all material checkboxes use reusable glass class")
 var sliders:=ui.find_children("*","HSlider",true,false)
 check(sliders.size()==6,"six actual material sliders")
 for slider in sliders:check(slider is AetherglassSlider,"every material slider uses reusable glass class")
 var slider:AetherglassSlider=sliders[3]
 check(slider.shared_material==ui.shared,"slider follows shared material")
 check(slider._track.opacity_scale<1 and slider._fill.opacity_scale<1 and slider._thumb.opacity_scale<1,"all slider parts translucent by default")
 slider.value=1.0
 check(ui.effect.drift_amount==1.0,"full Range value reaches Resource even when effects off")
 ui.toggles[1].button_pressed=true
 check(ui.preview._glass_material.get_shader_parameter("drift_amount")==1.0,"full drift Range value reaches shader")
 slider.value=0.035
 check(ui.effect.drift_amount==0.035,"accepted frost default remains selectable")
 slider.grab_focus()
 await frames()
 send_key(KEY_RIGHT)
 await frames()
 check(slider.value>0.035 and ui.effect.drift_amount==slider.value,"keyboard changes actual live parameter")
 slider.editable=false
 var saved:=slider.value
 send_key(KEY_RIGHT)
 await frames()
 check(slider.value==saved,"disabled slider blocks keyboard edits")
 slider.editable=true
 var local:AetherglassMaterial=ui.shared.make_local()
 local.tint_color=Color("087f5b")
 local.tint_strength=0.6
 slider.local_material=local
 check(slider._thumb.shared_material==ui.shared and slider._thumb.local_material==local,"consistent local/shared API")
 var accent := AetherglassMaterial.new()
 accent.visualizer = AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.AURORA)
 accent.glass_style.live_backdrop = false
 slider.fill_material = accent
 check(slider._track.local_material == local and slider._thumb.local_material == local and slider._fill._visual_layer.preset == accent.visualizer and slider._fill._glass_material.shader == slider._fill.FLAT_SHADER,"fill takes an independent material without affecting thumb or track")
 slider.fill_material = null
 check(slider._fill.local_material == local and slider._fill._visual_layer == null and accent.visualizer.input._viewers == 0,"clearing fill returns to the local material and releases the input")
 var custom:=Theme.new()
 custom.set_constant("track_opacity","AetherglassSlider",18)
 custom.set_constant("fill_opacity","AetherglassSlider",35)
 custom.set_constant("thumb_opacity","AetherglassSlider",80)
 custom.set_constant("track_height","AetherglassSlider",5)
 custom.set_color("track_tint","AetherglassSlider",Color(0.2,0.8,0.7))
 custom.set_color("fill_tint","AetherglassSlider",Color(0.3,0.9,0.8))
 custom.set_color("thumb_tint","AetherglassSlider",Color(0.7,0.9,0.8))
 custom.set_color("focus","AetherglassSlider",Color(0.5,0.9,0.7))
 slider.theme=custom
 await frames()
 check(is_equal_approx(slider._track.opacity_scale,0.18) and slider._track.size.y==5,"host Theme configures track geometry/transparency")
 check(slider._thumb.tint_scale==Color(0.7,0.9,0.8),"host Theme configures thumb tint")
 check(slider.get_theme_icon("grabber").get_size()==Vector2(16,16),"native thumb hit geometry retained")
 check(ui.sidebar.toggle_effects.brightness==0.42 and ui.sidebar.toggle_effects.cycle_speed==0.17,"caret-only brightness raised, cycle preserved")
 check(ui.effect.brightness==0.28 and ui.local_button.local_material.effects.brightness==0.31,"global and local warning brightness unchanged")
 ui.queue_free()
 await frames()
 await check_state_changes()
 await frames()
 finish("SLIDER SKIN REGRESSION")

func check_state_changes() -> void:
 var slider := AetherglassSlider.new()
 slider.size = Vector2(216,32)
 root.add_child(slider)
 var events := []
 slider.value_changed.connect(func(v): events.append(v))
 await frames()
 slider.set_value_no_signal(80)
 await frames()
 check(events.is_empty() and slider._thumb.position.x==160 and slider._fill.size.x==168,"silent value updates both slider layers without emitting")
 slider.add_theme_constant_override("track_height",13)
 slider.add_theme_color_override("thumb_tint",Color.RED)
 slider.add_theme_constant_override("thumb_opacity",0)
 await frames()
 check(slider._track.size.y==13 and slider._thumb.tint_scale==Color.RED,"local overrides win without a type variation")
 slider.editable=false
 await frames()
 check(is_equal_approx(slider._track.opacity_scale,0.135) and is_equal_approx(slider._fill.opacity_scale,0.2475),"zero-opacity thumb does not hide disabled track state")
 slider.editable=true
 slider.layout_direction=Control.LAYOUT_DIRECTION_RTL
 slider.value=75
 await frames()
 check(slider._track.position.x==0 and slider._thumb.position.x==50 and slider._fill.position.x==58 and slider._fill.get_rect().end.x==216,"RTL slider fills from thumb center to right edge")
 slider.layout_direction=Control.LAYOUT_DIRECTION_LTR
 await frames()
 check(slider._thumb.position.x==150 and slider._fill.position.x==0 and slider._fill.size.x==158,"direction changes refresh the whole slider")
 for hide in [true,false]:
  var start := slider.global_position + slider.get_thumb_rect().get_center()
  click_at(start, true)
  await frames()
  check(slider._dragging,"native pointer starts a drag")
  if hide:slider.hide()
  else:slider.editable=false
  await frames()
  click_at(Vector2(600,400),false)
  slider.show()
  slider.editable=true
  slider.release_focus()
  await frames()
  check(not slider._dragging,"interrupted drag clears highlight")
 slider.queue_free()

func click_at(at:Vector2,down:bool) -> void:
 var event:=InputEventMouseButton.new()
 event.position=at
 event.global_position=at
 event.button_index=MOUSE_BUTTON_LEFT
 event.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
 event.pressed=down
 root.push_input(event,true)
