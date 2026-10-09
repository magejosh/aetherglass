extends SceneTree
var checks:=0
var failures:=0
func check(ok:bool,label:String) -> void:
 checks+=1
 if not ok:
  failures+=1
  push_error(label)
func _initialize() -> void:
 call_deferred("run")
func frames(count:int=3) -> void:
 for frame in range(count):await process_frame
func run() -> void:
 root.size=Vector2i(1280,800)
 var ui:Control=load("res://demo/showcase/showcase.tscn").instantiate()
 root.add_child(ui)
 await frames(5)
 check(ui.sidebar._panel.size.y<=760,"custom checkbox/slider controls still fit sidebar")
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
 var press:=InputEventKey.new()
 press.keycode=KEY_RIGHT
 press.pressed=true
 root.push_input(press,true)
 var release:=InputEventKey.new()
 release.keycode=KEY_RIGHT
 root.push_input(release,true)
 await frames()
 check(slider.value>0.035 and ui.effect.drift_amount==slider.value,"keyboard changes actual live parameter")
 slider.editable=false
 var saved:=slider.value
 root.push_input(press,true)
 root.push_input(release,true)
 await frames()
 check(slider.value==saved,"disabled slider blocks keyboard edits")
 slider.editable=true
 var local:AetherglassMaterial=ui.shared.make_local()
 local.tint_color=Color("087f5b")
 local.tint_strength=0.6
 slider.local_material=local
 check(slider._thumb.shared_material==ui.shared and slider._thumb.local_material==local,"consistent local/shared API")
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
 print("SLIDER SKIN REGRESSION: ",checks," checks, ",failures," failures")
 quit(1 if failures else 0)
