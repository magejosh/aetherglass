extends SceneTree
var checks:=0
var failures:=0
var captures:=[]
var ui:Control
const OUT="E:/GameDev/AetherglassProgressReview/native_capture/"
func check(ok:bool,label:String) -> void:
 checks+=1
 if not ok:
  failures+=1
  push_error(label)
func _initialize() -> void:
 root.set_flag(Window.FLAG_NO_FOCUS,true)
 root.content_scale_size=Vector2i(1280,800)
 call_deferred("run")
func frames(count:int=3) -> void:
 for frame in range(count):await process_frame
func capture(id:String) -> void:
 await frames(4)
 await RenderingServer.frame_post_draw
 var image:=root.get_texture().get_image()
 check(image.save_png(OUT+id+".png")==OK,"PNG "+id)
 check(image.save_webp("E:/GameDev/AetherglassProgressReview/project/docs/assets/screenshots/"+id+".webp",true)==OK,"WebP "+id)
 captures.append(id)
 print("DOC_CAPTURE ",id)
func motion(at:Vector2,mask:int=0) -> void:
 var event:=InputEventMouseMotion.new()
 event.position=at
 event.global_position=at
 event.button_mask=mask
 root.push_input(event,true)
func mouse(at:Vector2,pressed:bool) -> void:
 var event:=InputEventMouseButton.new()
 event.position=at
 event.global_position=at
 event.button_index=MOUSE_BUTTON_LEFT
 event.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
 event.pressed=pressed
 root.push_input(event,true)
func click(control:Control) -> void:
 var at:=control.get_global_rect().get_center()
 motion(at)
 mouse(at,true)
 mouse(at,false)
 await frames()
func key(control:Control,code:int) -> void:
 control.grab_focus()
 await frames()
 var press:=InputEventKey.new()
 press.keycode=code
 press.pressed=true
 root.push_input(press,true)
 var release:=InputEventKey.new()
 release.keycode=code
 root.push_input(release,true)
 await frames()
func run() -> void:
 ui=load("res://demo/showcase/showcase.tscn").instantiate()
 root.add_child(ui)
 ui.scenery.motion_enabled=false
 ui.scenery.elapsed=6
 ui.scenery.queue_redraw()
 ui.effect.motion_enabled=false
 ui.local_button.local_material.effects.motion_enabled=false
 ui.sidebar.toggle_effects.motion_enabled=false
 await frames(6)
 check(ui.sidebar._panel.size.y<=760.0,"expanded controls fit intended sidebar")
 check(ui.scrollbar.page>0 and ui.scrollbar.max_value>ui.scrollbar.page,"real content exceeds viewport")
 check(ui.local_button._glass.effects.edge_light_enabled and not ui.effect.edge_light_enabled,"clear local override default")
 check(ui.capacity._gauge.get_theme_stylebox("fill").bg_color.a<1.0,"energy fill translucent")
 for toggle in ui.toggles:check(toggle is AetherglassCheckBox,"sidebar checkbox glass class")
 for slider in ui.find_children("*","HSlider",true,false):check(slider is AetherglassSlider,"every material slider glass class")
 check(ui.sidebar.toggle_effects.brightness==0.42 and ui.effect.brightness==0.28,"caret-only minimum brightness")
 await capture("widgets_default")
 await click(ui.action_button)
 check(ui.actions==1,"native pointer button action")
 await click(ui.reset_button)
 check(ui.actions==0,"native pointer reset")
 await click(ui.checkbox)
 check(not ui.checkbox.button_pressed and not ui.checkbox._mark.checked and ui.action_button.disabled,"native pointer custom checkbox disables action")
 await click(ui.action_button)
 check(ui.actions==0,"disabled action cannot fire")
 await click(ui.checkbox)
 check(ui.checkbox.button_pressed and not ui.action_button.disabled,"checkbox reenables action")
 await key(ui.action_button,KEY_ENTER)
 check(ui.actions==1 and ui.action_button.has_focus(),"keyboard button and visible focus")
 await capture("widgets_button_focus")
 var bar:AetherglassScrollBar=ui.scrollbar
 bar.value=0
 await frames()
 var start:Vector2=bar.global_position+bar.get_thumb_rect().get_center()
 motion(start)
 mouse(start,true)
 motion(start+Vector2(0,85),MOUSE_BUTTON_MASK_LEFT)
 mouse(start+Vector2(0,85),false)
 await frames()
 check(bar.value>0 and ui.scroll.scroll_vertical>0,"actual thumb drag scrolls real content")
 check(ui.content.position.y<0 and is_equal_approx(bar.value,float(ui.scroll.scroll_vertical)),"drag synchronizes content and range")
 var ratio:float=bar.get_thumb_rect().size.y/(bar.size.y-2.0)
 check(is_equal_approx(ratio,bar.page/(bar.max_value-bar.min_value)),"native proportional thumb")
 await capture("widgets_scrolled")
 await key(bar,KEY_END)
 check(is_equal_approx(bar.value,bar.max_value-bar.page),"keyboard End reaches content end")
 await key(bar,KEY_HOME)
 check(bar.value==bar.min_value,"keyboard Home returns start")
 var wheel:=InputEventMouseButton.new()
 wheel.position=ui.scroll.get_global_rect().get_center()
 wheel.global_position=wheel.position
 wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
 wheel.pressed=true
 wheel.factor=1.0
 root.push_input(wheel,true)
 wheel.pressed=false
 root.push_input(wheel,true)
 await frames()
 check(ui.scroll.scroll_vertical>0 and bar.value>0,"wheel over content syncs custom bar")
 ui.tint_picker.color=Color("73b3e6")
 ui.tint_picker.color_changed.emit(ui.tint_picker.color)
 var at:Vector2=ui.tint_slider.get_global_rect().get_center()
 motion(at)
 mouse(at,true)
 mouse(at,false)
 await frames()
 check(ui.shared.tint_strength>0.3 and ui.shared.tint_strength<0.7,"actual tint slider updates live")
 for panel in [ui.preview,ui.widget_panel,ui.nested_panel,ui.sidebar._panel,ui.action_button._glass,ui.checkbox._glass,bar._track,bar._thumb]:
  check(panel.glass_style.tint==ui.shared.resolve_style().tint,"shared tint reaches assigned surface")
 var local_before:Color=ui.local_button._glass.glass_style.tint
 check(local_before!=ui.shared.resolve_style().tint,"local tint is an explicit exception")
 await click(ui.toggles[0])
 check(ui.effect.edge_light_enabled,"checkbox instantly enables shared glow")
 for panel in [ui.preview,ui.widget_panel,ui.sidebar._panel,ui.action_button._glass,ui.checkbox._glass,bar._track,bar._thumb]:
  check(panel._glass_material.shader==panel.EFFECT_SHADER,"shared shader switch reaches surface")
 await capture("widgets_shared_material")
 var parent_tint:Color=ui.nested_panel.glass_style.tint
 await click(ui.local_button)
 check(ui.warning_state and ui.condition_label.text=="Energy: low","native local button drives game condition")
 check(ui.local_button._glass.glass_style.tint!=local_before and ui.nested_panel.glass_style.tint==parent_tint,"nested local warning leaves parent unchanged")
 check(ui.capacity.current_amount==15 and ui.shared.effects.brightness==0.28,"host data and shared glow stay distinct")
 await capture("widgets_local_warning")
 await key(ui.local_button,KEY_ENTER)
 check(not ui.warning_state and ui.capacity.current_amount==72,"keyboard restores host condition")
 var spin:SpinBox=ui.find_children("*","SpinBox",true,false)[0]
 spin.get_line_edit().text="0.4"
 spin.get_line_edit().text_submitted.emit("0.4")
 await frames()
 check(is_equal_approx(ui.effect.intensities[0],0.4),"numeric Enter preserves existing update semantics")
 ui.fields[0].text="#112233"
 ui.fields[0].text_changed.emit(ui.fields[0].text)
 check(ui.effect.palette[0]==Color("112233"),"existing hex editor remains live")
 var previous:Color=ui.effect.palette[0]
 ui.fields[0].text="bad"
 ui.fields[0].text_changed.emit("bad")
 check(ui.effect.palette[0]==previous and ui.status.visible,"invalid hex retains last valid and shows useful error")
 ui.fields[0].text="#112233"
 ui.fields[0].text_changed.emit(ui.fields[0].text)
 check(not ui.status.visible,"valid input removes error filler")
 await click(ui.sidebar._toggle)
 check(ui.sidebar.collapsed,"native material sidebar collapse")
 await capture("widgets_collapsed")
 await click(ui.sidebar._toggle)
 check(not ui.sidebar.collapsed,"native sidebar reopens")
 await key(ui.checkbox,KEY_ENTER)
 check(not ui.checkbox.button_pressed,"keyboard custom checkbox toggles")
 var sliders:=ui.find_children("*","HSlider",true,false)
 var slider:AetherglassSlider=sliders[3]
 slider.value=0.035
 var center:Vector2=slider.global_position+slider.get_thumb_rect().get_center()
 motion(center)
 mouse(center,true)
 motion(center+Vector2(110,0),MOUSE_BUTTON_MASK_LEFT)
 mouse(center+Vector2(110,0),false)
 await frames()
 check(slider.value>0.035 and ui.effect.drift_amount==slider.value,"glass thumb drag drives live frost parameter")
 await key(slider,KEY_HOME)
 check(slider.value==0.0,"glass slider keyboard Home")
 slider.value=0.035
 await key(slider,KEY_RIGHT)
 check(slider.value>0.035,"glass slider keyboard step")
 await capture("restyle_slider_focus")
 slider.editable=false
 var saved:float=slider.value
 await key(slider,KEY_RIGHT)
 check(slider.value==saved,"disabled slider preserves value")
 await capture("restyle_slider_disabled")
 slider.editable=true

 var f:=FileAccess.open(OUT+"widgets_native_checks.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"scroll_range":[bar.min_value,bar.max_value,bar.page],"thumb_ratio":ratio},"  "))
 ui.queue_free()
 await frames()
 print("WIDGET_NATIVE_CHECKS ",checks," failures ",failures)
 quit(1 if failures else 0)
