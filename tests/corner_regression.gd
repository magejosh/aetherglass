extends SceneTree
var checks:=0
var failures:=0
func check(ok: bool,label: String) -> void:
    checks+=1
    if not ok:
        failures+=1
        push_error(label)
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var sidebar:=AetherglassSidebar.new()
    sidebar.size=Vector2(320,360)
    root.add_child(sidebar)
    var button:=sidebar._toggle
    check(button.get_theme_stylebox("normal").bg_color.a==0.0,"normal toggle has no gray fill")
    check(button.get_theme_stylebox("hover").bg_color.a>0.0,"hover remains discoverable")
    check(not button.get_theme_stylebox("focus").draw_center and button.get_theme_stylebox("focus").border_width_left>0,"visible focus outline")
    check(button.size==Vector2(36,36) and button.focus_mode==Control.FOCUS_ALL,"hit area and keyboard focus retained")
    button.grab_focus()
    await process_frame
    check(button.has_focus(),"button accepts keyboard focus")
    var press:=InputEventKey.new()
    press.keycode=KEY_ENTER
    press.pressed=true
    root.push_input(press,true)
    var release:=InputEventKey.new()
    release.keycode=KEY_ENTER
    root.push_input(release,true)
    await process_frame
    check(sidebar.collapsed,"Enter collapses focused button")
    check(button.has_focus() and button.accessibility_name=="Expand sidebar","focus and accessible label retained")
    root.push_input(press,true)
    root.push_input(release,true)
    await process_frame
    check(not sidebar.collapsed,"Enter reopens focused button")
    var e:=AetherglassEffectStyle.new()
    check(e.drift_amount==0.035,"accepted frost default retained")
    e.drift_amount=1.0
    check(e.drift_amount==1.0,"full frost range retained")
    var ui:Control=load("res://demo/light_study/demo.tscn").instantiate()
    root.add_child(ui)
    var glow:AetherglassEffectPanel=ui.sidebar._toggle_glass
    check(glow.show_behind_parent and glow.mouse_filter==Control.MOUSE_FILTER_IGNORE,"glass behind arrow cannot consume input")
    check(glow.effects.edge_light_enabled and not glow.effects.frost_drift_enabled,"toggle edge light only")
    check(glow.effects.cycle_speed==0.17 and glow.effects.brightness==0.31,"requested cycle and brightness")
    check(glow.effects.palette_mode==AetherglassEffectStyle.PaletteMode.CYCLE and glow.effects.palette.size()==2,"two-color smooth cycle")
    check(glow.is_processing(),"toggle uses existing panel animation")
    var phase:=glow.elapsed
    glow._process(1.0)
    check(glow.elapsed>phase,"toggle animation advances independently")
    var neutral:Color=ui.reference.glass_style.tint
    check(ui.tint_strengths.size()==2 and ui.tint_colors.size()==2,"independent tint controls on both panels")
    check(ui.tint_strengths[0].value==0.0 and ui.tint_strengths[1].value==0.0 and ui.sample.glass_style.tint==neutral,"zero strength preserves starting appearance")
    var effect_tint:Color=ui.sample.glass_style.tint
    ui.tint_colors[0].color=Color("20c080")
    ui.tint_colors[0].color_changed.emit(ui.tint_colors[0].color)
    check(ui.reference.glass_style.tint==neutral,"color alone does not alter zero strength")
    ui.tint_strengths[0].value=0.6
    check(ui.reference.glass_style.tint==neutral*Color.WHITE.lerp(Color("20c080"),0.6),"live reference tint strength")
    check(ui.sample.glass_style.tint==effect_tint,"reference tint leaves effect panel alone")
    ui.tint_colors[1].color=Color("a080f0")
    ui.tint_colors[1].color_changed.emit(ui.tint_colors[1].color)
    ui.tint_strengths[1].value=0.4
    check(ui.sample._glass_material.get_shader_parameter("tint")==ui.sample.glass_style.tint,"effect tint uploads through existing style API")
    check(ui.sample.glass_style.diffusion_enabled and ui.reference.glass_style.diffusion_enabled,"tint retains blur")
    check(ui.sidebar.toggle_effects.brightness==0.31 and ui.effect.brightness==0.28,"tint independent of edge glow")
    ui.tint_strengths[0].value=0.0
    check(ui.reference.glass_style.tint==neutral,"zero restores exact neutral tint")
    ui.queue_free()
    sidebar.queue_free()
    await process_frame
    print("CORNER REGRESSION: ",checks," checks, ",failures," failures")
    quit(1 if failures else 0)
