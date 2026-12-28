extends Control
## Studio controls edit the same resources a host would assign in the Inspector.
signal health_changed(fraction: float)

const VIS = preload("res://addons/aetherglass/visualizers/visualizer.gd")
const TILE = preload("res://demo/visualizers/tile.tscn")
const MINT := Color("82eed7")
const COLORS := [&"shadow", &"midtone", &"highlight"]
const PARAMETERS := [&"intensity", &"speed", &"pattern_scale", &"gain"]
const ORDER := [
    VIS.Pattern.TESLA_COIL, VIS.Pattern.PLASMA_GLOBE, VIS.Pattern.LAVA_LAMP,
    VIS.Pattern.AURORA, VIS.Pattern.CIRCULAR_SPECTRUM, VIS.Pattern.WAVEFORM,
    VIS.Pattern.PLASMA_FIELD, VIS.Pattern.VORTEX, VIS.Pattern.FLOWING_NOISE,
    VIS.Pattern.KALEIDOSCOPE, VIS.Pattern.STARFIELD, VIS.Pattern.VORONOI,
    VIS.Pattern.RADIAL_PULSE, VIS.Pattern.TESSELLATION, VIS.Pattern.LIQUID_INTERFERENCE,
]

@export var starting_pattern: VIS.Pattern = VIS.Pattern.TESLA_COIL
## Optional art direction for individual algorithms. Runtime edits use copies.
@export var preset_overrides: Array[AetherglassVisualizer] = []
@export var game_shader: ShaderMaterial
@export var warning_light: AetherglassEffectStyle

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
@onready var _capture: AetherglassBackdrop = %Capture
@onready var _game: Button = %GameOverlay
@onready var _meter: Label = %Meter
@onready var _original := preview.shared_material.make_local()
var preset_dir := "user://aetherglass_visualizers"
var source := AetherglassVisualizerInput.new()
var current: AetherglassVisualizer
var thumbnails: Array[AetherglassMaterialPanel] = []
var tiles: Array[Button] = []
var _looks: Array[AetherglassVisualizer] = []
var _charge: AetherglassEffectBinding
var _warning: AetherglassEffectBinding
var _base_light: AetherglassEffectStyle
var _health := 0.0
var _simulation_time := 0.0
var _meter_time := 0.0

func _ready() -> void:
    _library()
    for i in swatches.size():
        swatches[i].color_changed.connect(_edit_color.bind(i))
    for i in parameters.size():
        parameters[i].value_changed.connect(_edit_parameter.bind(i))
    preview_fill.value_changed.connect(_edit_fill)
    %BaseColor.color_changed.connect(_edit_base)
    %BaseOpacity.value_changed.connect(_set_base_opacity)
    quality.item_selected.connect(func(i: int): current.quality = i as VIS.Quality)
    mapping.item_selected.connect(func(i: int): current.mapping = i as VIS.Mapping)
    name_field.text_submitted.connect(func(_text: String): _save_preset())
    %Tint.color_changed.connect(_edit_tint)
    %TintStrength.value_changed.connect(_set_tint_strength)
    %Opacity.value_changed.connect(_set_opacity)
    %Radius.value_changed.connect(_set_radius)
    %Rim.value_changed.connect(_set_rim)
    %Aspect.value_changed.connect(_set_aspect)
    _reload_list()
    _select(ORDER.find(starting_pattern))
    _set_tab(%GlassTab.button_pressed)
    _set_fill(%FillMode.button_pressed)
    _set_mode(manual.button_pressed)
    if _game.button_pressed: _toggle_game()
    visibility_changed.connect(_sync_playback)

func _show_widgets() -> void:
    get_tree().change_scene_to_file("res://demo/showcase/showcase.tscn")

func _sync_playback() -> void:
    source.paused = pause.button_pressed or not is_visible_in_tree()
    _toggle_previews()
    pause.text = "Resume" if pause.button_pressed else "Pause"
    set_process(not source.paused and not manual.button_pressed)

func _preset(pattern: VIS.Pattern) -> AetherglassVisualizer:
    for look in preset_overrides:
        if look != null and look.pattern == pattern:
            return look.duplicate()
    return VIS.preset(pattern)

func _library() -> void:
    # One texture retains all 15 previews without drawing them while frozen.
    var grid: GridContainer = %Grid
    %SheetView.texture = _atlas.get_texture()
    var group := ButtonGroup.new()
    var inset := Vector2.ZERO
    for i in ORDER.size():
        var id: VIS.Pattern = ORDER[i]
        var preset := _preset(id)
        preset.input = source
        _looks.append(preset)
        var tile: Button = TILE.instantiate()
        var label := String(VIS.Pattern.keys()[id]).capitalize()
        tile.accessibility_name = label
        tile.tooltip_text = label + "  /  " + preset.resource_name
        tile.get_node("Caption").text = label
        tile.button_group = group
        tile.pressed.connect(_select.bind(i))
        grid.add_child(tile)
        var thumb: AetherglassMaterialPanel = tile.get_node("Thumb")
        inset = thumb.position
        thumb.reparent(_sheet, false)
        thumb.shared_material.visualizer = preset
        tiles.append(tile)
        thumbnails.append(thumb)
    grid.sort_children.connect(_layout_previews.bind(inset))

func _layout_previews(inset: Vector2) -> void:
    _atlas.size = %Grid.size
    for i in tiles.size():
        thumbnails[i].position = tiles[i].position + inset

func _toggle_previews() -> void:
    live.text = "Live previews" if live.button_pressed else "Frozen previews"
    var playing := live.button_pressed and not source.paused
    _atlas.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if playing else SubViewport.UPDATE_DISABLED
    _sheet.visible = playing

func _select(index: int) -> void:
    current = _looks[index]
    tiles[index].button_pressed = true
    preview.shared_material.visualizer = current
    %PatternName.text = tiles[index].accessibility_name
    %Variant.text = current.resource_name
    for i in COLORS.size():
        swatches[i].color = current.get(COLORS[i])
        _tint_swatch(swatches[i])
    for i in PARAMETERS.size():
        parameters[i].set_value_no_signal(current.get(PARAMETERS[i]))
        _values[i].text = _format(i, parameters[i].value)
    quality.select(current.quality)
    mapping.select(current.mapping)
    name_field.clear()
    saved.select(0)
    %Enabled.set_pressed_no_signal(current.enabled)
    _set_enabled(current.enabled)
    _sync_glass_controls()
    _save_hint()

func _replace(look: AetherglassVisualizer) -> void:
    var index := ORDER.find(look.pattern)
    look.input = source
    _looks[index] = look
    thumbnails[index].shared_material.visualizer = look
    _select(index)

func _set_tab(glass: bool) -> void:
    %Glass.visible = glass
    %Pattern.visible = not glass

func _set_fill(fill: bool) -> void:
    preview.visible = not fill
    %FillCaption.visible = fill
    bar.visible = fill
    bar.fill_material = preview.shared_material if fill else null
    if fill: bar.ratio = _health
    _sync_input_ui()

func _set_enabled(enabled: bool) -> void:
    if current.enabled != enabled: current.enabled = enabled
    %Enabled.text = "Pattern on" if enabled else "Pattern off"

func _reset() -> void:
    var preset := _preset(current.pattern)
    if %GlassTab.button_pressed:
        _apply_glass(_original.make_local())
        current.aspect_correction = preset.aspect_correction
        _sync_glass_controls()
    else:
        _replace(preset)

func _apply_glass(material: AetherglassMaterial) -> void:
    if _game.button_pressed:
        _game.button_pressed = false
        _toggle_game()
    material.visualizer = current
    preview.shared_material = material
    if bar.visible: bar.fill_material = material

func _sync_glass_controls() -> void:
    var appearance := preview.shared_material
    var glass := appearance.glass_style
    %BaseColor.color = appearance.base_color
    _tint_swatch(%BaseColor)
    %BaseOpacity.set_value_no_signal(appearance.base_opacity)
    %BaseOpacityValue.text = _percent(appearance.base_opacity)
    %Tint.color = appearance.tint_color
    _tint_swatch(%Tint)
    if not _game.button_pressed:
        %LiveGlass.set_pressed_no_signal(glass.live_backdrop)
        %Edge.set_pressed_no_signal(appearance.effects.edge_light_enabled)
    %TintStrength.set_value_no_signal(appearance.tint_strength)
    %Opacity.set_value_no_signal(glass.opacity)
    %Rim.set_value_no_signal(glass.rim_strength)
    %Radius.set_value_no_signal(glass.corner_radius)
    %Aspect.set_value_no_signal(current.aspect_correction)
    %TintStrengthValue.text = _percent(appearance.tint_strength)
    %OpacityValue.text = _percent(glass.opacity)
    %RimValue.text = _percent(glass.rim_strength)
    %RadiusValue.text = "%d px" % roundi(glass.corner_radius)
    %AspectValue.text = _percent(current.aspect_correction)
    _sync_capture()

func _sync_capture() -> void:
    var active: bool = _game.button_pressed or %LiveGlass.button_pressed
    _capture.visible = active
    %Scene.visible = active
    %Edge.disabled = _game.button_pressed or not active
    %LiveGlass.disabled = _game.button_pressed
    if preview.shared_material.glass_style.live_backdrop != active:
        preview.shared_material.glass_style.live_backdrop = active

func _set_edge(on: bool) -> void:
    preview.shared_material.effects.edge_light_enabled = on

func _edit_base(color: Color) -> void:
    preview.shared_material.base_color = color
    _tint_swatch(%BaseColor)

func _set_base_opacity(value: float) -> void:
    preview.shared_material.base_opacity = value
    %BaseOpacityValue.text = _percent(value)

func _edit_tint(color: Color) -> void:
    preview.shared_material.tint_color = color
    _tint_swatch(%Tint)

func _set_tint_strength(value: float) -> void:
    preview.shared_material.tint_strength = value
    %TintStrengthValue.text = _percent(value)

func _set_opacity(value: float) -> void:
    preview.shared_material.glass_style.opacity = value
    %OpacityValue.text = _percent(value)

func _set_radius(value: float) -> void:
    preview.shared_material.glass_style.corner_radius = value
    %RadiusValue.text = "%d px" % roundi(value)

func _set_rim(value: float) -> void:
    preview.shared_material.glass_style.rim_strength = value
    %RimValue.text = _percent(value)

func _set_aspect(value: float) -> void:
    current.aspect_correction = value
    %AspectValue.text = _percent(value)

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

func _format(index: int, value: float) -> String:
    return _percent(value) if index == 0 else "%.2f×" % value

func _set_mode(by_hand: bool) -> void:
    if by_hand: _edit_fill(preview_fill.value)
    else: _simulate()
    _sync_input_ui()
    _sync_playback()

func _sync_input_ui() -> void:
    var meter := bar.visible or _game.button_pressed
    %Inputs.visible = manual.button_pressed and meter
    %SourceHint.visible = not %Inputs.visible
    if manual.button_pressed:
        %SourceHint.text = "Choose Fill bar or Game overlay to set a value."
    elif meter:
        %SourceHint.text = "The preview sweeps from 12% to 95%."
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
        appearance.custom_effect = game_shader
        appearance.effects = warning_light
        _charge = AetherglassEffectBinding.new(game_shader, &"charge")
        _warning = AetherglassEffectBinding.new(warning_light, &"edge_light_enabled")
        health_changed.connect(_charge.apply)
        health_changed.connect(_health_warning)
        health_changed.emit(_health)
    else:
        health_changed.disconnect(_charge.apply)
        health_changed.disconnect(_health_warning)
        appearance.effects = _base_light
        appearance.custom_effect = null
        _charge = null
        _warning = null
    _sync_capture()
    _sync_input_ui()

func _health_warning(fraction: float) -> void:
    var low := fraction < 0.35
    _warning.apply(low)
    _meter.text = ("LOW HEALTH" if low else "HEALTH") + "   %d%%" % roundi(fraction * 100.0)
    _meter.add_theme_color_override("font_color", Color("ffd9bf") if low else MINT)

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
    status.text = "Base + glass + pattern  ·  .tres" if %WholeMaterial.button_pressed else "Pattern only  ·  .tres"
    status.tooltip_text = ""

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
        var material := preview.shared_material.make_local()
        if _game.button_pressed:
            material.custom_effect = null
            material.effects = _base_light.duplicate()
            material.glass_style.live_backdrop = %LiveGlass.button_pressed
        material.visualizer.resource_name = title
        copy = material
    else:
        copy = current.duplicate()
    copy.resource_name = title
    var error := ResourceSaver.save(copy, path)
    if error != OK:
        status.text = "Save failed — " + error_string(error)
        return
    _reload_list()
    current.resource_name = title
    %Variant.text = title
    name_field.clear()
    status.text = "Saved " + path.get_file()
    status.tooltip_text = ProjectSettings.globalize_path(path)

func _load_preset(index: int) -> void:
    if index == 0: return
    var path: String = saved.get_item_metadata(index)
    var asset := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
    var look := asset as AetherglassVisualizer
    if asset is AetherglassMaterial and asset.visualizer != null and asset.glass_style != null and asset.effects != null:
        look = asset.visualizer
        _apply_glass(asset)
    if look == null:
        status.text = "Could not load " + path.get_file()
        return
    %WholeMaterial.button_pressed = asset is AetherglassMaterial
    _replace(look)
    saved.select(index)
    status.text = "Loaded " + path.get_file()
    status.tooltip_text = ProjectSettings.globalize_path(path)
