extends "res://tests/suite.gd"

func run() -> void:
    var ui: Control=load("res://demo/light_study/demo.tscn").instantiate()
    root.add_child(ui)
    ui.fps.text = "waiting"
    await process_frame
    await process_frame
    var sidebar: AetherglassSidebar=ui.sidebar
    check(sidebar._panel is AetherglassPanel,"uses original glass panel")
    check(sidebar._panel.get_script().resource_path=="res://addons/aetherglass/glass/glass_panel.gd","original script is intact")
    check(not sidebar.collapsed and sidebar.get_content_container().visible,"expanded initial state")
    var right: float=sidebar._panel.position.x+sidebar._panel.size.x
    var signals:=[]
    sidebar.collapsed_changed.connect(func(on: bool):signals.append(on))
    ui.toggles[0].button_pressed=true
    check(ui.effect.edge_light_enabled and ui.sample._glass_material.get_shader_parameter("edge_light_enabled"),"checkbox updates immediately")
    var slider: HSlider=ui.find_children("*","HSlider",true,false)[3]
    slider.value=0.75
    check(is_equal_approx(ui.effect.drift_amount,0.75),"slider updates resource live")
    check(is_equal_approx(ui.sample._glass_material.get_shader_parameter("drift_amount"),0.75),"slider updates shader live")
    var spin: SpinBox=ui.find_children("*","SpinBox",true,false)[0]
    check(not spin.update_on_text_changed,"numeric Enter behavior unchanged")
    var previous: float=spin.value
    spin.get_line_edit().text="0.4"
    spin.get_line_edit().text_changed.emit("0.4")
    check(spin.value==previous,"typing numeric input waits for Enter")
    spin.get_line_edit().text_submitted.emit("0.4")
    await process_frame
    await process_frame
    check(is_equal_approx(spin.value,0.4) and is_equal_approx(ui.effect.intensities[0],0.4),"numeric Enter updates resource")
    check(is_equal_approx(ui.sample._glass_material.get_shader_parameter("light_intensities")[0],0.4),"numeric Enter updates shader")
    sidebar._toggle.pressed.emit()
    await process_frame
    await process_frame
    check(sidebar.collapsed and not sidebar.get_content_container().visible,"button collapses body")
    check(is_equal_approx(sidebar._panel.size.x,52.0),"rail width 52")
    check(is_equal_approx(sidebar._panel.position.x+sidebar._panel.size.x,right),"right edge stays fixed")
    check(ui.effect.edge_light_enabled and is_equal_approx(slider.value,0.75),"collapse preserves settings")
    sidebar._toggle.pressed.emit()
    await process_frame
    await process_frame
    check(not sidebar.collapsed and sidebar.get_content_container().visible,"button reopens body")
    check(is_equal_approx(sidebar._panel.size.x,sidebar.size.x),"expanded width restored")
    check(signals==[true,false],"one signal for each transition")
    sidebar.collapsed=false
    check(signals.size()==2,"same-state assignment emits nothing")
    check(ui.fps.text.begins_with("FPS ") and ui.fps.text.trim_prefix("FPS ").is_valid_int(), "corner FPS updates")
    ui.effect.cycle_speed=3.0
    ui.effect.drift_speed=5.0
    ui.effect.brightness=2.0
    ui.effect.spread_px=300.0
    check(ui.effect.cycle_speed==3.0 and ui.effect.drift_speed==5.0,"valid user speeds not capped to recommendations")
    check(ui.effect.brightness==2.0 and ui.effect.spread_px==300.0,"visual guidance not enforced as hard limits")
    ui.effect.drift_amount=2.0
    check(ui.effect.drift_amount==2.0,"strength can exceed demo track")
    sidebar.layout_direction = Control.LAYOUT_DIRECTION_RTL
    for closed in [true, false]:
        sidebar.collapsed = closed
        await frames()
        check(sidebar._panel.get_rect().end.x == sidebar.size.x and sidebar._toggle.get_rect().end.x == sidebar.size.x - 8, "RTL rail and toggle stay on the right")
    sidebar.collapsed = true
    sidebar.layout_direction = Control.LAYOUT_DIRECTION_LTR
    await frames()
    check(sidebar._panel.get_rect().end.x == sidebar.size.x and sidebar._toggle.get_rect().end.x == sidebar.size.x - 8, "direction switch keeps collapsed rail and arrow aligned")
    var style := AetherglassStyle.new()
    sidebar.glass_style = style
    style.live_backdrop = false
    check(sidebar._toggle_glass._glass_material.shader == AetherglassPanel.FLAT_SHADER and not sidebar._toggle_glass.is_processing(), "flat toggle needs no capture or animation")
    style.live_backdrop = true
    check(sidebar._toggle_glass._glass_material.shader == AetherglassEffectPanel.EFFECT_SHADER and sidebar._toggle_glass.is_processing(), "live toggle restores separate effect")
    ui.queue_free()
    await process_frame
    finish("SIDEBAR REGRESSION")
