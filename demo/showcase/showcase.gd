extends "res://demo/material_controls.gd"

@export_range(1, 100, 1) var loadout_count := 14
@export var low_energy_material: AetherglassMaterial
@export_range(0, 100, 1) var low_energy := 15.0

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
var tint_picker: ColorPickerButton
var tint_slider: HSlider
var actions := 0
var warning_state := false
@onready var _studio: Control = $VisualizerStudio

func _ready() -> void:
    setup(shared)
    _show_meters(%GameMeters.button_pressed)
    _enable_actions(checkbox.button_pressed)
    var template: AetherglassButton = %Loadout
    var prefix := template.text
    for index in range(1, loadout_count + 1):
        var item := template if index == 1 else template.duplicate(Node.DUPLICATE_SCRIPTS) as AetherglassButton
        if index > 1:
            content.add_child(item)
        item.text = "%s %02d" % [prefix, index]
        item.pressed.connect(func(): readout.text = "Selected loadout %02d" % index)
    build_material_controls(sidebar.get_content_container())
    # The opaque scenery covers Studio for this single launch draw. Prepare
    # the actual controls, text, atlas and selected light in the same viewport.
    if DisplayServer.get_name() != "headless" and scenery.background.a == 1.0:
        _studio.show()
        RenderingServer.frame_post_draw.connect(_finish_startup, CONNECT_ONE_SHOT)

func _finish_startup() -> void:
    if $Frame.visible: _studio.hide()

func _open_studio() -> void:
    _show_studio(true)

func _close_studio() -> void:
    _show_studio(false)

func _show_studio(open: bool) -> void:
    # Keep the authored scenes and their edits alive. The hidden view has no
    # backdrop copy, thumbnail rendering, simulation or moving scenery.
    $Frame.visible = not open
    $Backdrop.visible = not open
    scenery.visible = not open
    scenery.set_process(not open and scenery.motion_enabled)
    set_process(not open)
    _studio.visible = open
    _studio.process_mode = PROCESS_MODE_INHERIT if open else PROCESS_MODE_DISABLED
    var destination: Button = _studio.get_node("%Back") if open else $Frame/VisualizerGallery
    destination.grab_focus()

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
    %Energy.button_pressed = true
    set_energy_warning(not warning_state)

func set_energy_warning(low: bool) -> void:
    warning_state = low
    capacity.current_amount = low_energy if low else _normal_energy
    local_button.local_material = low_energy_material if low else _normal
    condition_label.text = "Energy: low" if low else "Energy: normal"
    local_button.text = "Restore energy" if low else "Simulate low energy"

func build_material_controls(v: VBoxContainer) -> void:
    toggle(v, "Edge light on hover or focus", effect.edge_light_enabled, func(on: bool): effect.edge_light_enabled = on)
    toggle(v, "Frost drift", effect.frost_drift_enabled, func(on: bool): effect.frost_drift_enabled = on)
    toggle(v, "Animate material", effect.motion_enabled, func(on: bool): effect.motion_enabled = on)
    toggle(v, "Move background", scenery.motion_enabled, func(on: bool): scenery.motion_enabled = on)
    palette_editor(v)
    slider(v, "Brightness", 0, 1, 0.01, effect.brightness, func(value: float): effect.brightness = value)
    slider(v, "Inward spread", 1, 180, 1, effect.spread_px, func(value: float): effect.spread_px = value)
    slider(v, "Cycle speed", 0, 1, 0.01, effect.cycle_speed, func(value: float): effect.cycle_speed = value)
    slider(v, "Frost variation", 0, 1, 0.001, effect.drift_amount, func(value: float): effect.drift_amount = value)
    slider(v, "Frost speed", 0, 2, 0.01, effect.drift_speed, func(value: float): effect.drift_speed = value)
    var tint_row := HBoxContainer.new()
    v.add_child(tint_row)
    title(tint_row, "Window tint", 14)
    tint_picker = ColorPickerButton.new()
    tint_picker.color = shared.tint_color
    tint_picker.edit_alpha = false
    tint_picker.custom_minimum_size = Vector2(42, 28)
    tint_row.add_child(tint_picker)
    tint_picker.color_changed.connect(func(color: Color): shared.tint_color = color)
    tint_slider = slider(v, "Tint strength", 0, 1, 0.01, shared.tint_strength, func(value: float): shared.tint_strength = value)
    tint_slider.allow_greater = false
