extends "res://tests/suite.gd"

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
 var ratio:float=ui.scrollbar._thumb.size.y/(ui.scrollbar.size.y-2.0)
 check(is_equal_approx(ratio,ui.scrollbar.page/(ui.scrollbar.max_value-ui.scrollbar.min_value)),"thumb proportional to viewport")
 ui.scrollbar.value=80
 await frames()
 check(ui.scroll.scroll_vertical==80 and ui.content.position.y<0,"range changes move actual content")
 ui.scroll.scroll_vertical=120
 await frames()
 var area:float=ui.scrollbar.size.y-2.0
 var expected_y:float=1.0+area*120.0/(ui.scrollbar.max_value-ui.scrollbar.min_value)
 check(is_equal_approx(ui.scrollbar.value,120) and is_equal_approx(ui.scrollbar._thumb.position.y,expected_y),"native scrolling updates custom thumb")
 var old_ratio:float=ratio
 var extra:=Label.new()
 extra.text="More content"
 extra.custom_minimum_size.y=200
 ui.content.add_child(extra)
 await frames(5)
 ratio=ui.scrollbar._thumb.size.y/(ui.scrollbar.size.y-2.0)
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
 var expected_tint:Color=parent_before*Color.WHITE.lerp(Color("73b3e6"),0.55)
 check(ui.preview.glass_style.tint.is_equal_approx(expected_tint) and ui.widget_panel.glass_style.tint==ui.preview.glass_style.tint and ui.sidebar._panel.glass_style.tint==ui.preview.glass_style.tint,"shared tint reaches displayed panels")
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
 var action: AetherglassMaterialPanel = ui.action_button._glass
 var light := action._glass_material
 check(ui.shared.effects.edge_on_interaction and ui.shared.effects.edge_light_enabled and ui.shared.base_opacity == 0.0, "showcase uses interactive edges over true glass")
 ui.action_button.grab_focus()
 await frames()
 check(light.get_shader_parameter("edge_light_enabled") and light.get_shader_parameter("simultaneous") and light.get_shader_parameter("palette_count") == 3, "focus lights three directional accents")
 check(light.get_shader_parameter("light_intensities")[0] > light.get_shader_parameter("light_intensities")[1] and light.get_shader_parameter("light_intensities")[1] > light.get_shader_parameter("light_intensities")[2], "the three accents have independent powers")
 check(ui.preview._glass_material.shader == ui.preview.GLASS_SHADER and ui.widget_panel._glass_material.shader == ui.widget_panel.GLASS_SHADER and not ui.reset_button._glass._glass_material.get_shader_parameter("edge_light_enabled"), "shared light stays off on passive surfaces and siblings")
 ui.action_button.button_down.emit()
 check(light.get_shader_parameter("edge_brightness") > ui.shared.effects.brightness, "press boosts only the active control")
 ui.action_button.button_up.emit()
 ui.checkbox.grab_focus()
 check(not light.get_shader_parameter("edge_light_enabled") and ui.checkbox._glass._glass_material.get_shader_parameter("edge_light_enabled"), "moving focus transfers the edge without changing the shared resource")
 ui.checkbox.release_focus()
 ui.action_button.mouse_entered.emit()
 check(light.get_shader_parameter("edge_light_enabled") and is_equal_approx(light.get_shader_parameter("edge_brightness"), ui.shared.effects.brightness), "hover restores normal brightness")
 ui.action_button.mouse_exited.emit()
 check(not light.get_shader_parameter("edge_light_enabled") and not action.is_processing(), "leaving clears hover and sleeps")
 ui.scrollbar.grab_focus()
 check(ui.scrollbar._track._glass_material.get_shader_parameter("edge_light_enabled") and ui.scrollbar._thumb._glass_material.get_shader_parameter("edge_light_enabled"), "focused scroll controls light both layers")
 ui.toggles[0].button_pressed = false
 check(ui.scrollbar._thumb._glass_material.shader == action.GLASS_SHADER, "disabling interactive edges restores the original shader")
 ui.toggles[0].button_pressed = true
 ui.scrollbar.release_focus()
 ui.shared.effects.edge_on_interaction = false
 for surface in [ui.preview,ui.widget_panel,action,ui.checkbox._glass,ui.scrollbar._track,ui.scrollbar._thumb]:
  check(surface._glass_material.shader == surface.EFFECT_SHADER and surface._glass_material.get_shader_parameter("edge_light_enabled"), "explicit constant edge still reaches all shared surfaces")
 ui.shared.effects.edge_on_interaction = true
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
 send_key(KEY_ENTER)
 await frames()
 check(ui.actions==1 and button.has_focus(),"native button keyboard activation")
 ui.checkbox.grab_focus()
 await frames()
 send_key(KEY_ENTER)
 await frames()
 check(not ui.checkbox.button_pressed,"custom checkbox keyboard toggle")
 ui.scrollbar.grab_focus()
 await frames()
 var old_value:float=ui.scrollbar.value
 send_key(KEY_DOWN)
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
 var shared_panel := inspector.get_node("SharedPanel") as AetherglassMaterialPanel
 var material := shared_panel.shared_material.make_local()
 material.tint_color = Color.RED
 shared_panel.shared_material = material
 var panel_children := shared_panel.get_child_count(true)
 material.effects.frost_drift_enabled = true
 var original_speed := material.effects.drift_speed
 inspector.remove_child(shared_panel)
 material.effects.drift_speed = 1.3
 check(not shared_panel.is_processing() and is_equal_approx(shared_panel._glass_material.get_shader_parameter("drift_speed"),original_speed), "detached panel suspends effect callbacks")
 inspector.add_child(shared_panel)
 check(shared_panel.is_processing() and is_equal_approx(shared_panel._glass_material.get_shader_parameter("drift_speed"),1.3), "returning panel applies changes made while away")
 material.tint_strength = 0.8
 check(shared_panel.glass_style.tint==material.resolve_style().tint and shared_panel.get_child_count(true)==panel_children,"re-entered panel resumes material observation once")
 var bar := ui.scrollbar as AetherglassScrollBar
 var row := bar.get_parent()
 row.remove_child(bar)
 check(ui.scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO,"leaving restores native mode")
 bar.scroll_target = ui.scroll
 check(ui.scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO,"detached target assignments wait for re-entry")
 row.add_child(bar)
 await frames()
 ui.scroll.scroll_vertical = 110
 await frames()
 check(bar.value==110 and ui.scroll.vertical_scroll_mode==ScrollContainer.SCROLL_MODE_SHOW_NEVER,"re-entered scrollbar tracks content")
 ui.shared.glass_style.live_backdrop = false
 check(ui.sidebar._toggle_glass._glass_material.shader == AetherglassPanel.FLAT_SHADER,"flat material reaches sidebar toggle")
 var studio: Control = ui._studio
 check(not studio.visible and studio.source._viewers == 0 and studio.source._clock == null and not studio.is_processing(), "prepared Studio stays dormant until the first click")
 ui.get_node("Frame/VisualizerGallery").pressed.emit()
 check(studio.is_visible_in_tree() and not ui.is_processing() and not ui.scenery.is_processing() and not ui.get_node("Backdrop").visible, "Studio suspends the entire showcase backdrop and clock")
 studio.get_node("%AddLayer").pressed.emit()
 studio.get_node("%Back").pressed.emit()
 check(not studio.visible and studio.source._clock == null and ui.scenery.is_processing() and ui.actions == 1, "back resumes the original widget state")
 ui.get_node("Frame/VisualizerGallery").pressed.emit()
 check(ui._studio == studio and studio.preview.shared_material.overlays.size() == 1, "reopening preserves the same Studio and unsaved stack")
 studio.get_node("%Back").pressed.emit()
 await check_silent_controls()
 inspector.queue_free()
 ui.queue_free()
 await frames()
 finish("WIDGET REGRESSION")

func check_silent_controls() -> void:
 var bar := AetherglassScrollBar.new()
 bar.size = Vector2(24,202)
 bar.page = 20
 root.add_child(bar)
 var box := AetherglassCheckBox.new()
 box.size = Vector2(230,40)
 root.add_child(box)
 var events := []
 bar.value_changed.connect(func(_v): events.append("bar"))
 box.toggled.connect(func(_v): events.append("box"))
 await frames()
 bar.set_value_no_signal(60)
 box.set_pressed_no_signal(true)
 await frames()
 check(events.is_empty() and box._mark.checked, "silent checkbox updates the mark without toggling")
 check(events.is_empty() and bar._thumb.position.y==121, "silent scrolling moves the thumb without triggering the host")
 box.add_theme_color_override("checkmark",Color.RED)
 await frames()
 check(box._mark.color==Color.RED, "local checkmark color overrides widget Theme")
 bar.layout_direction = Control.LAYOUT_DIRECTION_RTL
 bar.size.x = 40
 box.layout_direction = Control.LAYOUT_DIRECTION_RTL
 box.size.x = 240
 await frames()
 check(box._mark.position.x==212 and box._glass.get_rect()==box._mark.get_rect(), "RTL checkmark and glass occupy the native slot")
 check(bar._track.position.x==0 and bar._thumb.position.x==0, "widened RTL scrollbar stays inside bounds")
 bar.queue_free()
 box.queue_free()
 await frames()
