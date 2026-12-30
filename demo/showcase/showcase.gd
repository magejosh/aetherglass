extends "res://demo/material_controls.gd"
const WORKBENCH := "res://demo/workbench/workbench.tscn"

@export_group("Energy")
@export var low_energy_material: AetherglassMaterial
@export_range(0, 100, 1) var low_energy := 15.0
@export_group("Tint samples")
## Named swatches for the live scrolling list. Each entry edits the same shared tint.
@export var tint_samples: Dictionary[String, Color] = {}
## Choosing a color when the glass is neutral starts here. Otherwise keep the current strength.
@export_range(0.01, 1.0, 0.01) var sample_strength := 0.35

@onready var capacity: AetherglassCapacity = %Capacity
@onready var preview: AetherglassMaterialPanel = %Preview
@onready var shared: AetherglassMaterial = preview.shared_material
@onready var widget_panel: AetherglassMaterialPanel = %WidgetPanel
@onready var nested_panel: AetherglassMaterialPanel = %NestedPanel
@onready var local_button: AetherglassButton = %LocalButton
@onready var action_button: AetherglassButton = %Activate
@onready var reset_button: AetherglassButton = %Reset
@onready var checkbox: AetherglassCheckBox = %EnableActions
@onready var scroll: ScrollContainer = %Scroll
@onready var scrollbar: AetherglassScrollBar = %ScrollBar
@onready var content: VBoxContainer = %Items
@onready var sidebar: AetherglassMaterialSidebar = %Sidebar
@onready var readout: Label = %Readout
@onready var condition_label: Label = %Condition
@onready var _normal: AetherglassMaterial = local_button.local_material
@onready var _normal_energy: float = capacity.current_amount
@onready var tint_picker: ColorPickerButton = %WindowTint
@onready var tint_slider: AetherglassSlider = %TintStrength
@onready var _studio: Control = $VisualizerStudio
@onready var _modes: OptionButton = %PaletteMode
@onready var _lights: AetherglassMaterialPanel = %Lights
var _workbench: Control
var _preparing := false
var _opening := false
var actions := 0
var warning_state := false

func _enter_tree() -> void:
    # Overlap disk reads with the first Showcase draw. No Workbench tree or
    # sample controls are instantiated unless the user opens the workspace.
    if DisplayServer.get_name() != "headless" and _workbench == null and not _preparing and not ResourceLoader.has_cached(WORKBENCH):
        _preparing = ResourceLoader.load_threaded_request(WORKBENCH, "PackedScene") == OK

func _ready() -> void:
    setup(shared)
    _show_meters(%GameMeters.button_pressed)
    _enable_actions(checkbox.button_pressed)
    _bind_tints()
    _bind_material_controls()
    # The opaque scenery covers Studio for this single launch draw. Prepare
    # the actual controls, text, atlas and selected light in the same viewport.
    if DisplayServer.get_name() != "headless" and scenery.background.a == 1.0:
        _studio.show()
        RenderingServer.frame_post_draw.connect(_finish_startup, CONNECT_ONE_SHOT)

func _finish_startup() -> void:
    if $Frame.visible: _studio.hide()

func show_widgets() -> void:
    var from_workbench := is_instance_valid(_workbench) and _workbench.visible
    _present($Frame)
    var destination: Button = $Frame/DesignerWorkbench if from_workbench else $Frame/VisualizerGallery
    destination.grab_focus()

func show_studio() -> void:
    _present(_studio)
    _studio.get_node("%Back").grab_focus()

func show_workbench(from_studio: AetherglassMaterial = null) -> void:
    if _opening: return
    if _workbench == null:
        var scene: PackedScene
        if _preparing:
            _opening = true
            var source: Button = $Frame/DesignerWorkbench if $Frame.visible else _studio.get_node("%Workbench")
            var original := source.text
            source.text = "Opening…"
            while ResourceLoader.load_threaded_get_status(WORKBENCH) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
                await get_tree().process_frame
            source.text = original
            _opening = false
            _preparing = false
            scene = ResourceLoader.load_threaded_get(WORKBENCH)
            if not source.is_visible_in_tree(): return
        else:
            scene = load(WORKBENCH)
        if scene == null:
            readout.text = "Unable to load Designer Workbench."
            return
        _workbench = scene.instantiate() as Control
        _workbench.hide()
        _workbench.connect("widgets_requested", show_widgets)
        _workbench.connect("studio_requested", show_studio)
        add_child(_workbench)
    _workbench.set_studio_material(from_studio if from_studio != null else _studio.get_workbench_material())
    _present(_workbench)
    _workbench.focus_workspace()

func _present(view: Control) -> void:
    # Keep each workspace's unsaved edits, but stop its hidden resources and clocks.
    var widgets := view == $Frame
    for workspace: Control in [$Frame, _studio, _workbench]:
        if workspace == null: continue
        workspace.visible = workspace == view
        workspace.process_mode = PROCESS_MODE_INHERIT if workspace == view else PROCESS_MODE_DISABLED
    $Backdrop.visible = widgets
    scenery.visible = widgets
    scenery.set_process(widgets and scenery.motion_enabled)
    set_process(widgets)

func _show_meters(enabled: bool) -> void:
    %Meters.visible = enabled
    %EnergyBody.visible = not enabled

func _activate() -> void:
    actions += 1
    readout.text = "Activations: %d" % actions

func _reset() -> void:
    actions = 0
    readout.text = "Activations: 0"

func _enable_actions(enabled: bool) -> void:
    action_button.disabled = not enabled
    reset_button.disabled = not enabled

func _toggle_warning() -> void:
    set_energy_warning(not warning_state)

func set_energy_warning(low: bool) -> void:
    warning_state = low
    capacity.current_amount = low_energy if low else _normal_energy
    local_button.local_material = low_energy_material if low else _normal
    condition_label.text = "Energy: low" if low else "Energy: normal"
    local_button.text = "Restore energy" if low else "Simulate low energy"
    local_button.tooltip_text = "Restore the initial energy and local button style." if low else "Lower the gauge and light this button without changing the shared material."

func _bind_tints() -> void:
    var sample: AetherglassButton = %Loadout
    var first := true
    for label: String in tint_samples:
        var item := sample if first else sample.duplicate(Node.DUPLICATE_SCRIPTS) as AetherglassButton
        if not first: content.add_child(item)
        first = false
        var rgb := tint_samples[label]
        item.text = label
        item.get_node("Color").color = rgb
        item.tooltip_text = "Tint the shared glass %s (#%s). The energy button keeps its local color." % [label, rgb.to_html(false).to_upper()]
        item.pressed.connect(_apply_tint.bind(rgb))
    %Samples.visible = not tint_samples.is_empty()
    tint_picker.color = shared.tint_color
    tint_picker.color_changed.connect(_apply_tint)
    _help(%WindowTintLabel, tint_picker.tooltip_text)
    _help(%TintHex, tint_picker.tooltip_text)
    _bind_slider(tint_slider, shared, &"tint_strength", "%.0f%%", 100.0)
    tint_slider.value_changed.connect(_update_tint_readout)
    %ClearTint.pressed.connect(func(): tint_slider.value = 0.0)
    _update_tint_readout()

func _apply_tint(rgb: Color) -> void:
    tint_picker.color = rgb
    shared.tint_color = rgb
    if tint_slider.value == 0.0:
        tint_slider.value = sample_strength
    else:
        _update_tint_readout()

func _update_tint_readout(_strength := 0.0) -> void:
    %TintHex.text = "#" + shared.tint_color.to_html(false).to_upper()
    %ClearTint.disabled = tint_slider.value == 0.0

func _bind_material_controls() -> void:
    %Settings.visible = not sidebar.collapsed
    sidebar.collapsed_changed.connect(func(folded: bool): %Settings.visible = not folded)
    _bind_toggle(%EdgeLight, effect, &"edge_light_enabled")
    _bind_toggle(%FrostDrift, effect, &"frost_drift_enabled")
    _bind_toggle(%Animate, effect, &"motion_enabled")
    _bind_toggle(%MoveBackground, scenery, &"motion_enabled")
    _bind_slider(%Brightness, effect, &"brightness", "%.0f%%", 100.0)
    _bind_slider(%Spread, effect, &"spread_px", "%.0f px")
    _bind_slider(%CycleSpeed, effect, &"cycle_speed", "%.2f/s")
    _bind_slider(%Frosting, shared.glass_style, &"frosting", "%.0f%%", 100.0)
    _bind_slider(%FrostVariation, effect, &"drift_amount", "%.1f%%", 100.0)
    _bind_slider(%FrostSpeed, effect, &"drift_speed", "%.2f×")
    _modes.selected = effect.palette_mode
    _modes.item_selected.connect(func(mode: int):
        effect.palette_mode = mode as AetherglassEffectStyle.PaletteMode
        _sync_options())
    status = %PaletteStatus
    _bind_accents()
    _sync_options()
    get_viewport().gui_focus_changed.connect(_preview_edge)

func _bind_accents() -> void:
    var template: HBoxContainer = %Accent
    for i in maxi(1, effect.palette.size()):
        var row := template if i == 0 else template.duplicate(Node.DUPLICATE_SCRIPTS) as HBoxContainer
        if i > 0: %Accents.add_child(row)
        var field: LineEdit = row.get_node("Hex")
        var power: SpinBox = row.get_node("Power")
        var picker: ColorPickerButton = row.get_node("Swatch")
        power.get_line_edit().tooltip_text = power.tooltip_text
        bind_palette_entry(i, field, power, picker, 100.0)

func _preview_edge(control: Control) -> void:
    # While editing an accent, use that actual input's focus for the surrounding light.
    _lights.interaction_target = control if control != null and _lights.is_ancestor_of(control) else _lights

func _bind_toggle(control: AetherglassCheckBox, target: Object, key: StringName) -> void:
    toggles.append(control)
    control.set_pressed_no_signal(target.get(key))
    control.toggled.connect(func(enabled: bool):
        target.set(key, enabled)
        _sync_options())

func _bind_slider(control: AetherglassSlider, target: Resource, key: StringName, pattern: String, units := 1.0) -> void:
    var row := control.get_parent()
    var caption: Label = row.get_node("Name")
    var value: Label = row.get_node("Value")
    _help(caption, control.tooltip_text)
    _help(value, control.tooltip_text)
    control.accessibility_name = caption.text
    control.set_value_no_signal(target.get(key))
    value.text = pattern % (control.value * units)
    control.value_changed.connect(func(amount: float):
        target.set(key, amount)
        value.text = pattern % (amount * units)
        if key == &"frosting" or key == &"drift_amount": _sync_options())

func _sync_options() -> void:
    var single := effect.palette_mode == AetherglassEffectStyle.PaletteMode.SINGLE
    var cycling := effect.edge_light_enabled and effect.palette_mode == AetherglassEffectStyle.PaletteMode.CYCLE and fields.size() > 1
    _lights.visible = effect.edge_light_enabled
    _modes.visible = effect.edge_light_enabled and fields.size() > 1
    for i in fields.size():
        var row := fields[i].get_parent() as HBoxContainer
        row.visible = i == 0 or not single
        var side: Label = row.get_node("Direction")
        if not single and not cycling and fields.size() == 3:
            side.text = ["Upper left", "Right", "Bottom"][i]
        else:
            side.text = "Color %d" % (i + 1)
        _help(side, row.get_node("Swatch").tooltip_text)
        fields[i].accessibility_name = side.text + " hex code"
        row.get_node("Power").accessibility_name = side.text + " intensity"
    refresh_palette_validation()
    var drift_possible := shared.glass_style.frosting > 0.0 and shared.glass_style.diffusion_enabled and shared.glass_style.live_backdrop
    var drift := drift_possible and effect.frost_drift_enabled
    %FrostDrift.disabled = not drift_possible
    %FrostVariation.get_parent().visible = drift
    %FrostSpeed.get_parent().visible = drift and effect.drift_amount > 0.0 and effect.motion_enabled
    %CycleSpeed.get_parent().visible = cycling and effect.motion_enabled
    %Animate.visible = cycling or (drift and effect.drift_amount > 0.0)

static func _help(label: Label, message: String) -> void:
    label.mouse_filter = Control.MOUSE_FILTER_PASS
    label.tooltip_text = message
