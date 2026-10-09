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
 var ui:Control=load("res://demo/showcase/showcase.tscn").instantiate()
 root.size=Vector2i(1280,800)
 root.add_child(ui)
 await frames(5)
 check(ui.sidebar._panel.size.y<=760,"material controls fit sidebar")
 check(ui.scroll.size.y>100 and ui.nested_panel.size.y>100,"scroll and nested widget get usable viewport")
 check(ui.capacity.current_amount==72,"host energy data starts at 72")
 check(ui.preview is AetherglassMaterialPanel and ui.widget_panel is AetherglassMaterialPanel,"one preview and widget host")
 check(ui.shared.tint_strength==0.0 and ui.shared.effects.drift_amount==0.035,"neutral tint and accepted frost defaults")
 check(ui.preview.effects==ui.shared.effects and ui.action_button._glass.effects==ui.shared.effects,"explicit shared effects")
 check(ui.scrollbar.page>0 and ui.scrollbar.max_value>ui.scrollbar.page,"real scroll range from content")
 var ratio:float=ui.scrollbar.get_thumb_rect().size.y/(ui.scrollbar.size.y-2.0)
 check(is_equal_approx(ratio,ui.scrollbar.page/(ui.scrollbar.max_value-ui.scrollbar.min_value)),"thumb proportional to viewport")
 ui.scrollbar.value=80
 await frames()
 check(ui.scroll.scroll_vertical==80 and ui.content.position.y<0,"range changes move actual content")
 ui.scroll.scroll_vertical=120
 await frames()
 check(is_equal_approx(ui.scrollbar.value,120),"native scrolling updates custom thumb")
 var old_ratio:float=ratio
 var extra:=Label.new()
 extra.text="More content"
 extra.custom_minimum_size.y=200
 ui.content.add_child(extra)
 await frames(5)
 ratio=ui.scrollbar.get_thumb_rect().size.y/(ui.scrollbar.size.y-2.0)
 check(ratio<old_ratio,"thumb shrinks when content grows")
 ui.action_button.pressed.emit()
 check(ui.actions==1 and ui.readout.text=="Activations: 1","button action")
 ui.reset_button.pressed.emit()
 check(ui.actions==0,"reset button action")
 ui.checkbox.button_pressed=false
 check(not ui.checkbox._mark.checked and ui.action_button.disabled and ui.reset_button.disabled,"checkbox disables actual actions and updates tick")
 ui.checkbox.button_pressed=true
 check(ui.checkbox._mark.checked and not ui.action_button.disabled,"checkbox tick and actions restored")
 var local_tint:Color=ui.local_button._glass.glass_style.tint
 var parent_before:Color=ui.nested_panel.glass_style.tint
 ui.tint_slider.value=0.55
 await frames()
 check(ui.preview.glass_style.tint==ui.widget_panel.glass_style.tint and ui.sidebar._panel.glass_style.tint==ui.preview.glass_style.tint,"shared tint reaches displayed panels")
 check(ui.action_button._glass.glass_style.tint==ui.preview.glass_style.tint and ui.checkbox._glass.glass_style.tint==ui.preview.glass_style.tint,"shared tint reaches button and checkbox")
 check(ui.scrollbar._thumb.glass_style.tint==ui.preview.glass_style.tint and ui.scrollbar._track.glass_style.tint==ui.preview.glass_style.tint,"shared tint reaches real scrollbar layers")
 check(ui.nested_panel.glass_style.tint!=parent_before and ui.local_button._glass.glass_style.tint==local_tint,"local widget isolates its tint from parent changes")
 var parent_tint:Color=ui.nested_panel.glass_style.tint
 ui.set_energy_warning(true)
 await frames()
 check(ui.warning_state and ui.condition_label.text=="Energy: low","dynamic host game condition")
 check(ui.local_button._glass.glass_style.tint!=local_tint and ui.nested_panel.glass_style.tint==parent_tint,"dynamic local effect leaves parent unchanged")
 check(ui.local_button.local_material.effects.brightness==0.6 and ui.shared.effects.brightness==0.28,"local glow does not change shared effect")
 ui.set_energy_warning(false)
 check(ui.local_button.local_material.effects.cycle_speed==0.17 and ui.local_button.local_material.effects.brightness==0.31,"normal restores requested local animation")
 ui.toggles[0].button_pressed=true
 await frames()
 for surface in [ui.preview,ui.widget_panel,ui.action_button._glass,ui.checkbox._glass,ui.scrollbar._track,ui.scrollbar._thumb]:
  check(surface._glass_material.shader==surface.EFFECT_SHADER,"live shared toggle reaches surface")
 ui.local_button.local_material=null
 await frames()
 check(ui.local_button._glass.glass_style.tint==ui.shared.resolve_style().tint,"clearing override returns to shared defaults")
 var original_target:ScrollContainer=ui.scroll
 ui.scrollbar.scroll_target=null
 await frames()
 check(original_target.vertical_scroll_mode==ScrollContainer.SCROLL_MODE_AUTO,"unbind restores native scrollbar mode")
 ui.scrollbar.bind_scroll_container(original_target)
 await frames()
 check(original_target.vertical_scroll_mode==ScrollContainer.SCROLL_MODE_SHOW_NEVER,"rebind resumes native content sync")
 var invalid:=AetherglassMaterial.new()
 invalid.tint_strength=NAN
 invalid.tint_color=Color(NAN,-1,0.5,0)
 check(invalid.tint_strength==0.0 and invalid.tint_color==Color(1,0,0.5,1),"film accepts finite channels and normalized strength")
 var duplicate:AetherglassMaterial=ui.shared.make_local()
 duplicate.glass_style.opacity=0.25
 duplicate.effects.brightness=0.8
 check(ui.shared.glass_style.opacity==0.94 and ui.shared.effects.brightness==0.28,"local copy deep-copies configuration Resources")
 var button:=ui.action_button as AetherglassButton
 button.grab_focus()
 await frames()
 var press:=InputEventKey.new()
 press.keycode=KEY_ENTER
 press.pressed=true
 root.push_input(press,true)
 var release:=InputEventKey.new()
 release.keycode=KEY_ENTER
 root.push_input(release,true)
 await frames()
 check(ui.actions==1 and button.has_focus(),"native button keyboard activation")
 ui.checkbox.grab_focus()
 await frames()
 root.push_input(press,true)
 root.push_input(release,true)
 await frames()
 check(not ui.checkbox.button_pressed,"custom checkbox keyboard toggle")
 ui.scrollbar.grab_focus()
 await frames()
 var old_value:float=ui.scrollbar.value
 press.keycode=KEY_DOWN
 release.keycode=KEY_DOWN
 root.push_input(press,true)
 root.push_input(release,true)
 await frames()
 check(ui.scrollbar.value>old_value and ui.scroll.scroll_vertical>old_value,"scrollbar keyboard scrolls content")
 var inspector:Control=load("res://demo/showcase/inspector_setup.tscn").instantiate()
 root.add_child(inspector)
 await frames()
 var saved_button:AetherglassButton=inspector.get_node("SharedPanel/Content/NestedPanel/Content/LocalButton")
 check(saved_button.local_material.tint_strength==0.6 and saved_button._glass.effects.edge_light_enabled,"Inspector-saved local material restores")
 var exported:=PackedStringArray()
 for property in saved_button.get_property_list():
  if property.usage & PROPERTY_USAGE_EDITOR:exported.append(property.name)
 check("shared_material" in exported and "local_material" in exported,"Inspector exposes the same shared/local API")
 check(inspector.get_node("SharedPanel").shared_material==saved_button.shared_material,"Inspector resource reference is shared")
 inspector.queue_free()
 ui.queue_free()
 await frames()
 print("WIDGET REGRESSION: ",checks," checks, ",failures," failures")
 quit(1 if failures else 0)
