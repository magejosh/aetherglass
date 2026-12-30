extends Control
## Studio controls edit the same resources a host would assign in the Inspector.
signal back_requested
signal workbench_requested
signal health_changed(fraction: float)

const VIS = preload("res://addons/aetherglass/visualizers/visualizer.gd")
const TILE = preload("res://demo/visualizers/tile.tscn")
const MINT := Color("82eed7")
const COLORS := [&"shadow", &"midtone", &"highlight"]
const PARAMETERS := [&"intensity", &"speed", &"pattern_scale", &"gain"]
const RESTRAINED := {
    VIS.Pattern.VORONOI: "1–4%", VIS.Pattern.LIQUID_INTERFERENCE: "1–4%",
    VIS.Pattern.TESSELLATION: "4–11%", VIS.Pattern.FLOWING_NOISE: "4–11%",
    VIS.Pattern.PLASMA_FIELD: "2–5%",
}
const PAGE_SIZE := 15
const ORDER := [
    VIS.Pattern.TESLA_COIL, VIS.Pattern.PLASMA_GLOBE, VIS.Pattern.LAVA_LAMP,
    VIS.Pattern.AURORA, VIS.Pattern.CIRCULAR_SPECTRUM, VIS.Pattern.WAVEFORM,
    VIS.Pattern.PLASMA_FIELD, VIS.Pattern.VORTEX, VIS.Pattern.FLOWING_NOISE,
    VIS.Pattern.KALEIDOSCOPE, VIS.Pattern.STARFIELD, VIS.Pattern.VORONOI,
    VIS.Pattern.RADIAL_PULSE, VIS.Pattern.TESSELLATION, VIS.Pattern.LIQUID_INTERFERENCE,
    VIS.Pattern.EQUALIZER, VIS.Pattern.PULSE_TRACE, VIS.Pattern.VECTORSCOPE,
    VIS.Pattern.RADAR, VIS.Pattern.DATA_RAIN, VIS.Pattern.CIRCUIT_BOARD,
    VIS.Pattern.LIGHT_CHASE, VIS.Pattern.HEX_SHIELD, VIS.Pattern.TWIN_HELIX,
    VIS.Pattern.ORRERY, VIS.Pattern.CLOCKWORK, VIS.Pattern.MOIRE,
    VIS.Pattern.NEON_HORIZON, VIS.Pattern.LASER_FAN, VIS.Pattern.IRIS_SHUTTER,
    VIS.Pattern.COMET_TRAILS, VIS.Pattern.SOLAR_CORONA, VIS.Pattern.RINGWORLD,
    VIS.Pattern.FLAME, VIS.Pattern.SURF, VIS.Pattern.RAIN,
    VIS.Pattern.ICE_CRYSTAL, VIS.Pattern.DUNES, VIS.Pattern.CONTOURS,
    VIS.Pattern.WILD_GRASS, VIS.Pattern.BLOSSOM, VIS.Pattern.PEACOCK,
    VIS.Pattern.NAUTILUS, VIS.Pattern.JELLYFISH, VIS.Pattern.JULIA_REEF,
]

@export var starting_pattern: VIS.Pattern = VIS.Pattern.TESLA_COIL
## Optional art direction for individual algorithms. Runtime edits use copies.
@export var preset_overrides: Array[AetherglassVisualizer] = []
@export var game_shader: ShaderMaterial
@export var warning_light: AetherglassEffectStyle
@export var quiet_glass: AetherglassMaterial

@onready var preview: AetherglassMaterialPanel = %Preview
@onready var bar: AetherglassProgressBar = %Bar
@onready var swatches: Array[ColorPickerButton] = [%Shadow, %Midtone, %Highlight]
@onready var parameters: Array[AetherglassSlider] = [%Intensity, %Speed, %Scale, %Sensitivity]
@onready var preview_fill: AetherglassSlider = %PreviewFill
@onready var manual: Button = %Manual
@onready var quality: OptionButton = %Quality
@onready var mapping: OptionButton = %Mapping
@onready var live: Button = %Live
@onready var pause: Button = %Pause
@onready var name_field: LineEdit = %VariantName
@onready var saved: OptionButton = %Saved
@onready var status: Label = %Status
@onready var _values: Array[Label] = [%IntensityValue, %SpeedValue, %ScaleValue, %SensitivityValue]
@onready var _atlas: SubViewport = %Atlas
@onready var _sheet: Control = %Sheet
@onready var _pages: Array[Button] = [%Originals, %Signals, %Worlds]
@onready var _slots: Array[Button] = [%Layer1, %Layer2, %Layer3]
@onready var _capture: AetherglassBackdrop = %Capture
@onready var _game: Button = %GameOverlay
@onready var _meter: Label = %Meter
@onready var _original := preview.shared_material.make_local()
var preset_dir := "user://aetherglass_visualizers"
var source := AetherglassVisualizerInput.new()
var current: AetherglassVisualizer
var thumbnails: Array[AetherglassMaterialPanel] = []
var tiles: Array[Button] = []
var _page := -1
var _live_count := 0
var _looks: Dictionary[int, AetherglassVisualizer] = {}
var _previous: AetherglassMaterial
var _previous_looks: Dictionary[int, AetherglassVisualizer] = {}
var _previous_slot := 0
var _previous_page := 0
var _previous_game := false
var _previous_whole := false
var _slot := 0
var _charge: AetherglassEffectBinding
var _warning: AetherglassEffectBinding
var _base_light: AetherglassEffectStyle
var _base_shader: ShaderMaterial
var _base_shader_enabled := true
var _base_live := true
var _health := 0.0
var _simulation_time := 0.0
var _meter_time := 0.0

func _ready() -> void:
    source._preview_all_patterns = true
    var show_game := _game.button_pressed
    _game.button_pressed = false
    _game.disabled = game_shader == null or warning_light == null
    if _game.disabled: _game.tooltip_text = "Assign Game Shader and Warning Light on VisualizerStudio first."
    preview.interaction_target = preview
    preview.gui_input.connect(_preview_input)
    bar.gui_input.connect(_preview_input)
    _share_help()
    _library()
    %Blend.item_selected.connect(_set_blend)
    %Gradient.item_selected.connect(_set_gradient)
    %LayerIntensity.value_changed.connect(_edit_parameter.bind(0))
    %Depth.value_changed.connect(func(value: float):
        current.gradient_strength = value
        %DepthValue.text = _percent(value)
        _sync_gradient())
    %Angle.value_changed.connect(func(value: float):
        current.gradient_angle = value
        %AngleValue.text = "%d°" % roundi(value))
    %Limit.value_changed.connect(func(value: float):
        preview.shared_material.stack_limit = value
        %LimitValue.text = _percent(value)
        _mix_hint())
    %Variation.value_changed.connect(func(value: float):
        preview.shared_material.effects.drift_amount = value
        %VariationValue.text = "%.1f%%" % (value * 100.0)
        _sync_frost_hint())
    %FrostSpeed.value_changed.connect(func(value: float):
        preview.shared_material.effects.drift_speed = value
        %FrostSpeedValue.text = "%.2f×" % value)
    for i in swatches.size():
        swatches[i].color_changed.connect(_edit_color.bind(i))
    for i in parameters.size():
        parameters[i].value_changed.connect(_edit_parameter.bind(i))
    preview_fill.value_changed.connect(_edit_fill)
    %BaseColor.color_changed.connect(_edit_base)
    %BaseOpacity.value_changed.connect(_set_base_opacity)
    quality.item_selected.connect(func(i: int):
        current.quality = i as VIS.Quality
        _sync_pattern_controls())
    mapping.item_selected.connect(func(i: int):
        current.mapping = i as VIS.Mapping
        _sync_input_ui())
    name_field.text_submitted.connect(func(_text: String): _save_preset())
    %Tint.color_changed.connect(_edit_tint)
    %TintStrength.value_changed.connect(_set_tint_strength)
    %Frosting.value_changed.connect(_set_frosting)
    %Radius.value_changed.connect(_set_radius)
    %Rim.value_changed.connect(_set_rim)
    %Aspect.value_changed.connect(_set_aspect)
    _reload_list()
    var authored := preview.shared_material.get_visualizers()
    if authored.is_empty():
        _select(ORDER.find(starting_pattern))
    else:
        # Retain an Inspector-authored mix. Studio edits and the preview driver
        # belong to this session, even when the material comes from a .tres.
        preview.shared_material = _original.make_local()
        _set_layers(preview.shared_material.get_visualizers(), 0)
    _set_tab()
    _set_fill(%FillMode.button_pressed)
    _set_mode(manual.button_pressed)
    if show_game and not _game.disabled:
        _game.button_pressed = true
        _toggle_game()
    visibility_changed.connect(_sync_playback)

func _share_help() -> void:
    # Author each setting's help once, on its editor. The name and readout
    # are equally useful hover targets, including when the editor is disabled.
    for section in [%Pattern, %Glass, %Layers, %Solid, %Inputs]:
        for field in section.get_children():
            if field is Slider or field is OptionButton:
                _field_help(field, field.tooltip_text)

func _field_help(field: Control, message: String) -> void:
    field.tooltip_text = message
    for suffix in ["Label", "Value"]:
        var label := field.get_parent().get_node_or_null(String(field.name) + suffix) as Label
        if label:
            label.mouse_filter = Control.MOUSE_FILTER_PASS
            label.tooltip_text = message

func _show_widgets() -> void:
    if back_requested.has_connections():
        back_requested.emit()
    else:
        get_tree().change_scene_to_file("res://demo/showcase/showcase.tscn")

func _show_workbench() -> void:
    if workbench_requested.has_connections():
        workbench_requested.emit()
        return
    # F6 opens Studio on its own, without the surrounding workspace switcher.
    var tree := get_tree()
    var snapshot := get_workbench_material()
    if tree.change_scene_to_file("res://demo/showcase/showcase.tscn") == OK:
        tree.scene_changed.connect(_open_workbench.bind(tree, snapshot), CONNECT_ONE_SHOT)

static func _open_workbench(tree: SceneTree, snapshot: AetherglassMaterial) -> void:
    tree.current_scene.call("show_workbench", snapshot)

## A portable snapshot. No demo warning, running simulation or paused clock.
func get_workbench_material() -> AetherglassMaterial:
    var appearance := preview.shared_material.make_local()
    appearance.resource_name = preview.shared_material.resource_name
    if _game.button_pressed:
        appearance.custom_effect = _base_shader.duplicate() if _base_shader != null else null
        appearance.custom_effect_enabled = _base_shader_enabled
        appearance.effects = _base_light.duplicate()
        appearance.glass_style.live_backdrop = _base_live
    var independent := AetherglassVisualizerInput.new()
    for look in appearance.get_visualizers():
        look.input = independent
    return appearance

func _sync_playback() -> void:
    source.paused = pause.button_pressed or not is_visible_in_tree()
    # Stop frost and animated edges too, without saving the preview's pause state.
    preview.process_mode = PROCESS_MODE_DISABLED if pause.button_pressed else PROCESS_MODE_INHERIT
    bar.process_mode = preview.process_mode
    _toggle_previews()
    pause.text = "Resume" if pause.button_pressed else "Pause"
    live.disabled = pause.button_pressed
    live.tooltip_text = "Resume the preview to animate tiles." if live.disabled else "Switch the visible page between reference images and 15 live samples."
    _sync_input_ui()
    set_process(not source.paused and not manual.button_pressed)

func _preset(pattern: VIS.Pattern) -> AetherglassVisualizer:
    for look in preset_overrides:
        if look != null and look.pattern == pattern:
            return look.duplicate()
    return VIS.preset(pattern)

func _library() -> void:
    var grid: GridContainer = %Grid
    %SheetView.texture = _atlas.get_texture()
    for i in _pages.size():
        _pages[i].pressed.connect(_show_page.bind(i))
    for i in _slots.size():
        _slots[i].pressed.connect(_pick_layer.bind(i))
    var group := ButtonGroup.new()
    var inset := Vector2.ZERO
    for i in PAGE_SIZE:
        var tile: Button = TILE.instantiate()
        var thumb: AetherglassMaterialPanel = tile.get_node("Thumb")
        inset = thumb.position
        thumb.owner = null
        thumb.reparent(_sheet, false)
        tile.button_group = group
        tile.pressed.connect(_select_tile.bind(i))
        grid.add_child(tile)
        tiles.append(tile)
        thumbnails.append(thumb)
    grid.sort_children.connect(_layout_previews.bind(inset))

func _layout_previews(inset: Vector2) -> void:
    _atlas.size = %Grid.size
    for i in tiles.size():
        thumbnails[i].position = tiles[i].position + inset

func _pattern_name(id: int) -> String:
    return String(VIS.Pattern.keys()[id]).capitalize()

func _show_page(page: int) -> void:
    if page == _page: return
    _page = page
    _pages[page].button_pressed = true
    var art := %Reference.texture as AtlasTexture
    var region := art.region
    region.position.y = page * region.size.y
    art.region = region
    _live_count = 0
    for i in PAGE_SIZE:
        var id: VIS.Pattern = ORDER[page * PAGE_SIZE + i]
        var label := _pattern_name(id)
        var tile := tiles[i]
        tile.accessibility_name = label
        tile.tooltip_text = "Use %s on the selected layer. Starts with %s." % [label, VIS.PRESETS[id][0]]
        tile.get_node("Caption").text = label
        tile.set_pressed_no_signal(current != null and current.pattern == id)
        thumbnails[i].hide()
    _toggle_previews()

func _toggle_previews() -> void:
    var playing := live.button_pressed and not source.paused
    _atlas.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if playing else SubViewport.UPDATE_DISABLED
    _sheet.visible = playing
    %SheetView.visible = live.button_pressed and (_live_count == PAGE_SIZE or playing)
    %Reference.visible = not %SheetView.visible or _live_count < PAGE_SIZE
    live.text = "Freeze tiles" if live.button_pressed else "Animate tiles"
    # Build only the visible page, progressively. No per-frame tile work once
    # it is complete. The real shader samples remain visible underneath.
    if playing and _live_count < PAGE_SIZE and not get_tree().process_frame.is_connected(_next_preview):
        get_tree().process_frame.connect(_next_preview, CONNECT_ONE_SHOT)

func _next_preview() -> void:
    if not is_inside_tree() or not live.button_pressed or source.paused: return
    _fill_tile(_live_count)
    _live_count += 1
    _toggle_previews()

func _fill_tile(index: int) -> void:
    var thumb := thumbnails[index]
    var reference := _preset(ORDER[_page * PAGE_SIZE + index])
    reference.input = source
    thumb.shared_material.visualizer = reference
    thumb.show()

func _select_tile(i: int) -> void:
    _select(_page * PAGE_SIZE + i)

func _select(index: int) -> void:
    var id: VIS.Pattern = ORDER[index]
    if current != null and current.pattern == id: return
    var layers := preview.shared_material.get_visualizers()
    var look: AetherglassVisualizer = _looks.get(id)
    if look == null:
        look = _preset(id)
        if layers.size() > 1: look.intensity = current.intensity
    elif layers.has(look):
        look = look.duplicate()
    # Solo tiles recall their own preset. In a stack, the slot owns the mix.
    if current != null and layers.size() > 1: _keep_mix(look)
    _replace(look)

func _keep_mix(look: AetherglassVisualizer) -> void:
    look.blend = current.blend
    look.gradient = current.gradient
    look.gradient_angle = current.gradient_angle
    look.gradient_strength = current.gradient_strength

func _replace(look: AetherglassVisualizer) -> void:
    var layers := preview.shared_material.get_visualizers()
    if layers.is_empty(): layers.append(look)
    else: layers[_slot] = look
    _set_layers(layers, _slot)

func _set_layers(layers: Array[AetherglassVisualizer], selected: int) -> void:
    for look in layers:
        if look.input != source: look.input = source
    preview.shared_material.set_visualizers(layers)
    _pick_layer(selected)

func _pick_layer(slot: int) -> void:
    var layers := preview.shared_material.get_visualizers()
    _slot = slot
    current = layers[_slot]
    var index := ORDER.find(current.pattern)
    _looks[current.pattern] = current
    _show_page(floori(float(index) / PAGE_SIZE))
    tiles[index % PAGE_SIZE].button_pressed = true
    %PatternName.text = _pattern_name(current.pattern)
    for i in _slots.size():
        var button := _slots[i]
        button.visible = i < layers.size()
        if button.visible:
            button.tooltip_text = "Edit layer %d  ·  %s" % [i + 1, _pattern_name(layers[i].pattern)]
            button.accessibility_name = button.tooltip_text
    _slots[_slot].button_pressed = true
    %AddLayer.visible = layers.size() < _slots.size()
    %Backward.disabled = _slot == 0
    %Forward.disabled = _slot == layers.size() - 1
    %RemoveLayer.disabled = layers.size() == 1
    %Limit.editable = layers.size() > 1
    %Quiet.disabled = quiet_glass == null or quiet_glass.get_visualizers().is_empty()
    for i in COLORS.size():
        swatches[i].color = current.get(COLORS[i])
        _tint_swatch(swatches[i])
    for i in PARAMETERS.size():
        parameters[i].set_value_no_signal(current.get(PARAMETERS[i]))
        _values[i].text = _format(i, parameters[i].value)
    quality.select(current.quality)
    mapping.select(current.mapping)
    saved.select(0)
    %Enabled.set_pressed_no_signal(current.enabled)
    _set_enabled(current.enabled)
    _sync_pattern_controls()
    _sync_glass_controls()
    _save_hint()

func _sync_pattern_controls() -> void:
    var still := current.quality == VIS.Quality.STILL
    %Speed.editable = not still
    %Sensitivity.editable = not still
    mapping.disabled = still
    %Aspect.editable = current.quality != VIS.Quality.ECONOMY and not VIS.FULL_WIDTH.has(current.pattern)
    _set_aspect_readout()
    _sync_input_ui()

func _set_aspect_readout() -> void:
    %AspectValue.text = _percent(current.aspect_correction) if %Aspect.editable else "Auto"

func _show_variant() -> void:
    var layers := preview.shared_material.get_visualizers()
    if layers.size() > 1:
        var summary := PackedStringArray()
        for look in layers:
            summary.append(_pattern_name(look.pattern) + " " + (_percent(look.intensity) if look.enabled else "off"))
        %Variant.text = ("Quiet mix    ·    " if _previous != null else "") + "    /    ".join(summary)
        return
    var title := current.resource_name
    if current.pattern in RESTRAINED:
        title += "   ·   Subtle background  " + RESTRAINED[current.pattern]
    %Variant.text = title

func _add_layer(mode: VIS.Blend = VIS.Blend.SCREEN) -> void:
    var layers := preview.shared_material.get_visualizers()
    if layers.size() >= 3: return
    var added := _preset(VIS.Pattern.AURORA if current.pattern != VIS.Pattern.AURORA else VIS.Pattern.STARFIELD)
    added.intensity = 0.28
    added.blend = mode
    added.gradient = VIS.GradientMode.DRIFT
    added.gradient_angle = 35.0
    layers.append(added)
    %LayersTab.button_pressed = true
    %WholeMaterial.button_pressed = true
    _set_tab()
    _set_layers(layers, layers.size() - 1)

func _move_layer(step: int) -> void:
    var layers := preview.shared_material.get_visualizers()
    var index := _slot + step
    if index < 0 or index >= layers.size(): return
    layers.remove_at(_slot)
    layers.insert(index, current)
    _set_layers(layers, index)

func _remove_layer() -> void:
    var layers := preview.shared_material.get_visualizers()
    if layers.size() <= 1: return
    layers.remove_at(_slot)
    _set_layers(layers, mini(_slot, layers.size() - 1))

func _quiet() -> void:
    if _previous != null:
        var restored := _previous
        _previous = null
        _looks = _previous_looks
        _previous_looks = {}
        _load_material(restored, _previous_slot)
        _show_page(_previous_page)
        %WholeMaterial.button_pressed = _previous_whole
        if _previous_game:
            _game.button_pressed = true
            _toggle_game()
        %Quiet.text = "Load quiet mix"
        status.text = "Previous material restored"
        return
    _previous = preview.shared_material
    _previous_slot = _slot
    _previous_page = _page
    _previous_whole = %WholeMaterial.button_pressed
    _previous_game = _game.button_pressed
    _previous_looks = _looks
    _looks = {}
    _load_material(quiet_glass.make_local(), 1)
    %Quiet.text = "Restore previous"
    status.text = "Quiet mix loaded  ·  Hover the glass"

func _sync_blend() -> void:
    var layers := preview.shared_material.get_visualizers()
    var menu: OptionButton = %Blend
    if layers.size() == 1:
        %BlendLabel.text = "Add layer with"
        menu.select(-1)
        menu.text = "Choose blend…"
        _field_help(menu, "Choose a blend to add a second layer. Layer 1 is the base light.")
    else:
        var target := maxi(_slot, 1)
        %BlendLabel.text = "Blend 2 over 1" if target == 1 else "Blend 3 over 1 + 2"
        menu.select(layers[target].blend)
        _field_help(menu, "Layer 1 is the base. Changing this blend selects layer 2." if _slot == 0 else "Combine this light with the layers beneath it.")

func _set_blend(mode: int) -> void:
    var layers := preview.shared_material.get_visualizers()
    if layers.size() == 1:
        _add_layer(mode as VIS.Blend)
        return
    if _slot == 0: _pick_layer(1)
    current.blend = mode as VIS.Blend
    _sync_blend()

func _set_gradient(mode: int) -> void:
    current.gradient = mode as VIS.GradientMode
    _sync_gradient()

func _sync_gradient() -> void:
    %Depth.editable = current.gradient != VIS.GradientMode.UNIFORM
    %Angle.editable = current.gradient_strength > 0.0 and current.gradient in [VIS.GradientMode.LINEAR, VIS.GradientMode.DRIFT]

func _mix_hint() -> void:
    _show_variant()
    var layers := preview.shared_material.get_visualizers()
    if layers.size() == 1:
        %MixHint.text = "Choose a blend to add a second light."
        return
    var total := 0.0
    for look in layers:
        if look.enabled: total += look.intensity
    var limit := preview.shared_material.stack_limit
    var target := "Blend edits layer 2" if _slot == 0 else "%d layers" % layers.size()
    %MixHint.text = "%s  ·  %s total" % [target, _percent(total)]
    if total > limit: %MixHint.text += " → " + _percent(limit)

func _set_tab() -> void:
    %Glass.visible = %GlassTab.button_pressed
    %Pattern.visible = %PatternTab.button_pressed
    %Layers.visible = %LayersTab.button_pressed
    %Solid.visible = not %Layers.visible
    %MaterialDivider.visible = %Solid.visible
    if %Layers.visible:
        %Reset.tooltip_text = "Reset the displayed blend, this layer’s gradient and the combined light limit."
    elif %Glass.visible:
        %Reset.tooltip_text = "Reset the glass, base, edge light and frost settings."
    else:
        %Reset.tooltip_text = "Restore the selected pattern. Keep its blend, gradient and the other layers."

func _set_fill(fill: bool) -> void:
    preview.visible = not fill
    %FillCaption.visible = fill
    bar.visible = fill
    bar.fill_material = preview.shared_material if fill else null
    if fill: bar.ratio = _health
    if _charge != null:
        if not fill: _charge.apply(_health)
        preview.shared_material.custom_effect_enabled = not fill
    _sync_input_ui()

func _set_enabled(enabled: bool) -> void:
    if current.enabled != enabled: current.enabled = enabled
    %Enabled.text = "Pattern on" if enabled else "Pattern off"
    _mix_hint()

func _reset() -> void:
    var preset := _preset(current.pattern)
    if %GlassTab.button_pressed:
        var reset := _original.make_local()
        var appearance := preview.shared_material
        appearance.glass_style = reset.glass_style
        appearance.base_color = reset.base_color
        appearance.base_opacity = reset.base_opacity
        appearance.tint_color = reset.tint_color
        appearance.tint_strength = reset.tint_strength
        if _game.button_pressed:
            _base_light = reset.effects
            _base_live = reset.glass_style.live_backdrop
        else:
            appearance.effects = reset.effects
        _sync_glass_controls()
    elif %LayersTab.button_pressed:
        current.gradient = preset.gradient
        current.gradient_angle = preset.gradient_angle
        current.gradient_strength = preset.gradient_strength
        var layers := preview.shared_material.get_visualizers()
        var target := layers[1] if _slot == 0 and layers.size() > 1 else current
        target.blend = _preset(target.pattern).blend
        preview.shared_material.stack_limit = _original.stack_limit
        _sync_glass_controls()
    else:
        _keep_mix(preset)
        _replace(preset)

func _load_material(appearance: AetherglassMaterial, selected := 0) -> void:
    for look in appearance.get_visualizers(): look.input = source
    _apply_glass(appearance)
    %WholeMaterial.button_pressed = true
    _pick_layer(mini(selected, appearance.get_visualizers().size() - 1))

func _apply_glass(material: AetherglassMaterial) -> void:
    if _game.button_pressed:
        _game.button_pressed = false
        _toggle_game()
    preview.shared_material = material
    if bar.visible: bar.fill_material = material

func _sync_glass_controls() -> void:
    var appearance := preview.shared_material
    var glass := appearance.glass_style
    var light := _base_light if _game.button_pressed else appearance.effects
    _sync_blend()
    %Gradient.select(current.gradient)
    %LayerIntensity.set_value_no_signal(current.intensity)
    %LayerIntensityValue.text = _percent(current.intensity)
    %Depth.set_value_no_signal(current.gradient_strength)
    %DepthValue.text = _percent(current.gradient_strength)
    %Angle.set_value_no_signal(current.gradient_angle)
    %AngleValue.text = "%d°" % roundi(current.gradient_angle)
    %Limit.set_value_no_signal(appearance.stack_limit)
    %LimitValue.text = _percent(appearance.stack_limit)
    %Drift.set_pressed_no_signal(light.frost_drift_enabled and light.motion_enabled)
    %Variation.set_value_no_signal(light.drift_amount)
    %VariationValue.text = "%.1f%%" % (light.drift_amount * 100.0)
    %FrostSpeed.set_value_no_signal(light.drift_speed)
    %FrostSpeedValue.text = "%.2f×" % light.drift_speed
    _sync_gradient()
    _mix_hint()
    %BaseColor.color = appearance.base_color
    _tint_swatch(%BaseColor)
    %BaseOpacity.set_value_no_signal(appearance.base_opacity)
    %BaseOpacityValue.text = _percent(appearance.base_opacity)
    %Tint.color = appearance.tint_color
    _tint_swatch(%Tint)
    %LiveGlass.set_pressed_no_signal(glass.live_backdrop or _game.button_pressed)
    %Edge.set_pressed_no_signal(appearance.effects.edge_light_enabled)
    %TintStrength.set_value_no_signal(appearance.tint_strength)
    %Frosting.set_value_no_signal(glass.frosting if glass.diffusion_enabled else 0.0)
    %Rim.set_value_no_signal(glass.rim_strength)
    %Radius.set_value_no_signal(glass.corner_radius)
    %Aspect.set_value_no_signal(current.aspect_correction)
    %TintStrengthValue.text = _percent(appearance.tint_strength)
    %RimValue.text = _percent(glass.rim_strength)
    %RadiusValue.text = "%d px" % roundi(glass.corner_radius)
    _set_aspect_readout()
    _sync_capture()

func _sync_capture() -> void:
    var active: bool = _game.button_pressed or %LiveGlass.button_pressed
    _capture.visible = active
    %Scene.visible = active
    %Edge.disabled = _game.button_pressed or not active
    %LiveGlass.disabled = _game.button_pressed
    if _game.button_pressed:
        %Edge.tooltip_text = "Game overlay lights the edge below 35% fill. Turn the overlay off to edit lighting."
    elif not active:
        %Edge.tooltip_text = "Enable Live glass to light the preview’s edges."
    elif preview.shared_material.effects.edge_on_interaction:
        %Edge.tooltip_text = "Hover or focus the preview to see its directional lighting."
    else:
        %Edge.tooltip_text = "This preset uses continuous edge lighting. Toggle to switch to hover lighting."
    if preview.shared_material.glass_style.live_backdrop != active:
        preview.shared_material.glass_style.live_backdrop = active
    %Frosting.editable = active
    _sync_frost_hint()

func _set_drift(on: bool) -> void:
    var effects := preview.shared_material.effects
    effects.frost_drift_enabled = on
    if on: effects.motion_enabled = true
    _sync_frost_hint()

func _sync_frost_hint() -> void:
    %Drift.disabled = _game.button_pressed or not %Frosting.editable or %Frosting.value == 0.0 or %BaseOpacity.value >= 1.0
    %Variation.editable = %Drift.button_pressed and not %Drift.disabled
    %FrostSpeed.editable = %Variation.editable and %Variation.value > 0.0
    %FrostingValue.text = _percent(%Frosting.value) if %Frosting.editable else "Flat"
    if _game.button_pressed:
        %Hint.text = "Game overlay sets lighting"
    elif not %Frosting.editable:
        %Hint.text = "Enable Live glass for frost"
    elif %BaseOpacity.value >= 1.0:
        %Hint.text = "Lower base to see frost"
    elif %Frosting.value == 0.0:
        %Hint.text = "Raise Frosting to add drift"
    elif not preview.shared_material.effects.motion_enabled:
        %Hint.text = "Enable drift to resume motion"
    elif %Drift.button_pressed and %Variation.value == 0.0:
        %Hint.text = "Raise Variation for drift"
    elif %Edge.button_pressed:
        %Hint.text = "Hover to light the edges" if preview.shared_material.effects.edge_on_interaction else "Continuous edge light"
    else:
        %Hint.text = "Vary blur across the glass"

func _set_edge(on: bool) -> void:
    preview.shared_material.effects.edge_on_interaction = true
    %Edge.tooltip_text = "Hover or focus the preview to see its directional lighting."
    preview.shared_material.effects.edge_light_enabled = on
    _sync_frost_hint()

func _edit_base(color: Color) -> void:
    preview.shared_material.base_color = color
    _tint_swatch(%BaseColor)

func _set_base_opacity(value: float) -> void:
    preview.shared_material.base_opacity = value
    %BaseOpacityValue.text = _percent(value)
    _sync_frost_hint()

func _edit_tint(color: Color) -> void:
    preview.shared_material.tint_color = color
    _tint_swatch(%Tint)

func _set_tint_strength(value: float) -> void:
    preview.shared_material.tint_strength = value
    %TintStrengthValue.text = _percent(value)

func _set_frosting(value: float) -> void:
    var glass := preview.shared_material.glass_style
    glass.frosting = value
    if value > 0.0 and not glass.diffusion_enabled:
        glass.diffusion_enabled = true
    _sync_frost_hint()

func _set_radius(value: float) -> void:
    preview.shared_material.glass_style.corner_radius = value
    %RadiusValue.text = "%d px" % roundi(value)

func _set_rim(value: float) -> void:
    preview.shared_material.glass_style.rim_strength = value
    %RimValue.text = _percent(value)

func _set_aspect(value: float) -> void:
    current.aspect_correction = value
    _set_aspect_readout()

func _percent(value: float) -> String:
    return "%d%%" % roundi(value * 100.0)

func _edit_color(color: Color, index: int) -> void:
    current.set(COLORS[index], color)
    _tint_swatch(swatches[index])

func _tint_swatch(picker: ColorPickerButton) -> void:
    var color := picker.color
    var hex := picker.get_node("Hex") as Label
    hex.text = "#" + color.to_html(false).to_upper()
    hex.add_theme_color_override("font_color", Color("061421") if color.get_luminance() > 0.53 else Color.WHITE)
    for state in ["normal", "hover", "pressed"]:
        var skin := picker.get_theme_stylebox("normal", "Button").duplicate() as StyleBoxFlat
        skin.bg_color = color
        skin.border_color = color if state == "normal" else Color.WHITE
        skin.set_content_margin_all(7)
        picker.add_theme_stylebox_override(state, skin)

func _edit_parameter(value: float, index: int) -> void:
    current.set(PARAMETERS[index], value)
    _values[index].text = _format(index, value)
    if index == 0:
        parameters[0].set_value_no_signal(value)
        %LayerIntensity.set_value_no_signal(value)
        %LayerIntensityValue.text = _percent(value)
        _mix_hint()

func _format(index: int, value: float) -> String:
    return _percent(value) if index == 0 else "%.2f×" % value

func _set_mode(by_hand: bool) -> void:
    if by_hand: _edit_fill(preview_fill.value)
    else: _simulate()
    _sync_playback()

func _preview_input(event: InputEvent) -> void:
    if source.paused or current.quality == VIS.Quality.STILL or current.mapping != VIS.Mapping.EVENT: return
    if event.is_action_pressed(&"ui_accept") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
        source.pulse()
        get_viewport().set_input_as_handled()

func _sync_input_ui() -> void:
    var meter := bar.visible or _game.button_pressed
    %Inputs.visible = manual.button_pressed and meter
    %SourceHint.visible = not %Inputs.visible
    var events := current.quality != VIS.Quality.STILL and current.mapping == VIS.Mapping.EVENT
    preview.tooltip_text = "Click or press Space here to send a pulse to the shared input." if events and not pause.button_pressed else ""
    bar.tooltip_text = preview.tooltip_text
    if pause.button_pressed:
        %SourceHint.text = "Resume to animate the preview."
    elif events:
        %SourceHint.text = "Click the preview to send an event."
    elif manual.button_pressed:
        %SourceHint.text = "Input held at %s. Edit it on Fill bar." % _percent(_health)
    elif meter:
        %SourceHint.text = "The preview sweeps from 12% to 95%."
    elif current.quality == VIS.Quality.STILL:
        %SourceHint.text = "Still freezes this pattern."
    else:
        %SourceHint.text = "The pattern follows simulated input."

func _edit_fill(value: float) -> void:
    source.set_scalar(value)
    %PreviewFillValue.text = _percent(value)
    _show_fill(value)

func _show_fill(fraction: float) -> void:
    var amount := snappedf(fraction, 0.01)
    if _health == amount: return
    _health = amount
    if bar.visible: bar.ratio = amount
    health_changed.emit(amount)

func _toggle_game() -> void:
    var appearance := preview.shared_material
    _meter.visible = _game.button_pressed
    if _game.button_pressed:
        _base_light = appearance.effects
        _base_shader = appearance.custom_effect
        _base_shader_enabled = appearance.custom_effect_enabled
        _base_live = appearance.glass_style.live_backdrop
        appearance.custom_effect = game_shader
        # A segmented fraction inside an already clipped fill would show value².
        appearance.custom_effect_enabled = not bar.visible
        appearance.effects = warning_light
        _charge = AetherglassEffectBinding.new(game_shader, &"charge")
        _warning = AetherglassEffectBinding.new(warning_light, &"edge_light_enabled")
        health_changed.connect(_health_warning)
        health_changed.emit(_health)
    else:
        health_changed.disconnect(_health_warning)
        appearance.effects = _base_light
        appearance.custom_effect = _base_shader
        appearance.custom_effect_enabled = _base_shader_enabled
        appearance.glass_style.live_backdrop = _base_live
        _base_shader = null
        _base_light = null
        _charge = null
        _warning = null
    _sync_glass_controls()
    _sync_input_ui()

func _health_warning(fraction: float) -> void:
    if not bar.visible: _charge.apply(fraction)
    var low := fraction < 0.35
    _warning.apply(low)
    %Edge.set_pressed_no_signal(low)
    _meter.text = ("LOW HEALTH" if low else "HEALTH") + "   %d%%" % roundi(fraction * 100.0)
    var color := Color("ffd9bf") if low else MINT
    if _meter.get_theme_color("font_color") != color:
        _meter.add_theme_color_override("font_color", color)

func _process(delta: float) -> void:
    _simulation_time += delta
    _meter_time += delta
    if _meter_time >= 1.0 / 30.0:
        _meter_time = fmod(_meter_time, 1.0 / 30.0)
        _simulate()

func _simulate() -> void:
    var t := _simulation_time
    var amount := 0.535 + 0.415 * sin(t * 0.87)
    source.set_vector(Vector3(amount, 0.47 + 0.36 * cos(t * 1.43), pow(0.5 + 0.5 * sin(t * 3.72), 3)))
    # A frozen or disabled visualizer has no clock. The bar still previews its range.
    _show_fill(amount)

func _save_hint() -> void:
    status.text = "Glass + all layers  ·  .tres" if %WholeMaterial.button_pressed else "Pattern only  ·  .tres"
    status.tooltip_text = "Save an editable Godot resource. Preview signals and the game overlay stay in Studio."

func _open_folder() -> void:
    if DirAccess.make_dir_recursive_absolute(preset_dir) != OK or OS.shell_open(ProjectSettings.globalize_path(preset_dir)) != OK:
        status.text = "Could not open the preset folder."

func _reload_list() -> void:
    saved.clear()
    saved.add_item("Load saved preset")
    if DirAccess.dir_exists_absolute(preset_dir):
        for file in DirAccess.get_files_at(preset_dir):
            if file.begins_with("ag_") and file.ends_with(".tres"):
                saved.add_item(file.get_basename().trim_prefix("ag_"))
                saved.set_item_metadata(saved.item_count - 1, preset_dir.path_join(file))
    saved.disabled = saved.item_count == 1
    if saved.disabled: saved.set_item_text(0, "No saved presets")

func _save_preset() -> void:
    var stem := name_field.text.strip_edges().validate_filename()
    if stem.is_empty():
        stem = (current.resource_name + " custom").strip_edges().validate_filename()
    if DirAccess.make_dir_recursive_absolute(preset_dir) != OK:
        status.text = "Could not create the preset folder."
        return
    var title := stem
    var path := preset_dir.path_join("ag_" + title + ".tres")
    var number := 1
    while FileAccess.file_exists(path):
        number += 1
        title = "%s %d" % [stem, number]
        path = preset_dir.path_join("ag_" + title + ".tres")
    var copy: Resource
    if %WholeMaterial.button_pressed:
        copy = get_workbench_material()
    else:
        copy = current.duplicate()
    copy.resource_name = title
    var error := ResourceSaver.save(copy, path)
    if error != OK:
        status.text = "Save failed — " + error_string(error)
        return
    _reload_list()
    if %WholeMaterial.button_pressed: preview.shared_material.resource_name = title
    else:
        current.resource_name = title
        _show_variant()
    name_field.clear()
    status.text = "Saved " + path.get_file()
    status.tooltip_text = ProjectSettings.globalize_path(path)

func _load_preset(index: int) -> void:
    if index == 0: return
    var path: String = saved.get_item_metadata(index)
    var asset := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
    if asset is AetherglassMaterial and not asset.get_visualizers().is_empty() and asset.glass_style != null and asset.effects != null:
        _previous = null
        _previous_looks.clear()
        %Quiet.text = "Load quiet mix"
        _load_material(asset)
    elif asset is AetherglassVisualizer:
        %WholeMaterial.button_pressed = false
        _replace(asset)
    else:
        status.text = "Could not load " + path.get_file()
        return
    saved.select(index)
    status.text = "Loaded " + path.get_file()
    status.tooltip_text = ProjectSettings.globalize_path(path)
