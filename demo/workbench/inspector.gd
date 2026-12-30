extends VBoxContainer
## Stable controls for the selected component. The document owner validates
## and commits the same property dictionaries it accepts from live edits.
signal edit_requested(props: Dictionary)
signal layer_requested(layer: int)
signal preview_requested(props: Dictionary)
signal studio_requested

const FIELDS = preload("res://demo/workbench/fields.gd")
const ROW = preload("res://demo/workbench/row.tscn")
const GEOMETRY_PAIRS := {"x": "Position", "y": "Position", "width": "Size", "height": "Size"}
const RESPONSE_HELP := {
    "none": "Use the authored settings without a state link.",
    "value": "Follow the channel from empty to full. A check box uses the threshold.",
    "publish": "Send a value from this control. Match the channel on a second control to drive it in Preview.",
    "tint": "Use the channel as the tint strength. Set the tint color in Material.",
    "frost": "Diffuse live glass as the channel rises. Leave some scenery visible behind it.",
    "edge_below": "Light the edge when the level drops below the threshold.",
    "enable": "Allow input at or above the threshold.",
    "show": "Show this control at or above the threshold.",
    "warn": "Show this control below the threshold.",
    "pattern": "Send the level to the pattern. Choose a pattern and adjust Sensitivity to see it respond.",
    "readout": "Display the channel as a percentage.",
}

@export var slider_material: AetherglassMaterial
@onready var _headings: Array[Button] = [%ContentHeading, %LayoutHeading, %ResponseHeading, %MaterialHeading, %PatternHeading]
@onready var _sections: Array[VBoxContainer] = [%Content, %Layout, %Response, %Material, %Pattern]

var _catalog := FIELDS.catalog()
var _kind := ""
var _props := {}
var _parents := []
var _targets := []
var _patterns := []
var _binding := true
var _drag := ""
var _groups := {}
var _rows: Dictionary[String, HBoxContainer] = {}
var _editors: Dictionary[String, Control] = {}
var _sliders: Dictionary[String, AetherglassSlider] = {}
var _popups: Array[Window] = []


func _ready() -> void:
    _editors["name"] = %NodeName
    _connect_text(%NodeName, "name")
    for index in _headings.size():
        _headings[index].toggled.connect(_toggle_section.bind(index))
    %Studio.pressed.connect(func():
        if not _binding: studio_requested.emit())
    display("", {}, [], [], false, false)


## Save and export may be invoked by a shortcut with a field still focused.
func commit_pending() -> void:
    if _binding: return
    if not _drag.is_empty(): _end_drag(true, _drag)
    var focus := get_viewport().gui_get_focus_owner()
    if focus != null and is_ancestor_of(focus): focus.release_focus()


## Call before replacing the selection. Focus loss belongs to the old item.
## Ignore any remaining callbacks until the new selection has been bound.
func before_selection_change() -> void:
    commit_pending()
    _binding = true
    _close_editors()


func has_open_editor() -> bool:
    if _drag != "": return true
    for popup in _popups:
        if popup.visible: return true
    return false


func _close_editors() -> void:
    _drag = ""
    for popup in _popups:
        if popup.visible: popup.hide()
    var focus := get_viewport().gui_get_focus_owner()
    if focus != null and is_ancestor_of(focus): focus.release_focus()


func display(kind: String, props: Dictionary, parents: Array, targets: Array, studio_available: bool, preview: bool) -> void:
    _binding = true
    var switched: bool = kind != _kind or props.get("name") != _props.get("name")
    if switched or preview: _close_editors()
    var previous := _props
    _kind = kind
    _props = props.duplicate()
    _parents = parents
    _targets = targets
    var selected := FIELDS.KINDS.has(kind)
    var editing := selected and not preview
    %Selection.visible = selected
    %Kind.text = FIELDS.KINDS.get(kind, "")
    %NodeName.editable = editing
    if switched or not %NodeName.has_focus(): %NodeName.text = props.get("name", "")
    %Studio.visible = editing and studio_available and kind in FIELDS.HAS_MATERIAL
    %Scroll.visible = editing
    %Message.visible = not editing
    if not editing:
        %Message.text = ("Try the controls on the canvas. Leave Preview to edit their settings."
            if preview else "Select a control on the canvas or add one to start editing.")
        return
    _groups.clear()
    for key: String in FIELDS.keys(kind):
        if key == "name" or not props.has(key) or not _relevant(key): continue
        var section := FIELDS.GROUPS.find(FIELDS.group(key))
        if not _groups.has(section): _groups[section] = []
        if key == "pattern" and props._layers > 1: _groups[section].append("layer")
        _groups[section].append(key)
    for index in _headings.size():
        _refresh_section(index, previous)
    if switched: %Scroll.scroll_vertical = 0
    _binding = false


func _relevant(key: String) -> bool:
    var answer: String = _props.get("response", "none")
    if key in FIELDS.PATTERN and key not in ["pattern", "enabled", "stack_limit"] and not _props.get("enabled", false):
        return false
    match key:
        "channel", "initial": return answer != "none"
        "threshold":
            return answer in ["edge_below", "enable", "show", "warn"] or (_kind == "checkbox" and answer in ["value", "publish"])
        "frosting": return _props.live
        "edge": return _props.live and answer != "edge_below"
        "hover_only": return _props.live and _props.edge and answer != "edge_below"
        "brightness": return _props.live and (_props.edge or answer == "edge_below")
        "drift", "drift_amount", "drift_speed":
            if not _props.live or _props.base_opacity >= 1.0 or _props.opacity == 0.0: return false
            if _props.frosting == 0.0 and answer != "frost": return false
            return key == "drift" or (_props.drift and (key == "drift_amount" or _props.drift_amount > 0.0))
        "stack_limit": return _props._layers >= 2
        "blend": return _props.layer > 1
        "speed", "gain", "mapping": return _props.quality != "STILL"
        "aspect_correction": return _props.quality != "ECONOMY" and _props.pattern not in AetherglassVisualizer.FULL_WIDTH
        "gradient_strength": return _props.gradient != "UNIFORM"
        "gradient_angle": return _props.gradient in ["LINEAR", "DRIFT"] and _props.gradient_strength > 0
    return key not in FIELDS.PATTERN or key == "pattern" or _props.pattern >= 0


func _toggle_section(open: bool, index: int) -> void:
    if _binding: return
    _binding = true
    _refresh_section(index, {})
    _binding = false
    if open:
        # Let the container lay out the new fields before scrolling to them.
        var selection: String = _props.name
        await get_tree().process_frame
        if _props.get("name") == selection and _sections[index].is_visible_in_tree():
            %Scroll.scroll_vertical = int(_headings[index].position.y)


func _summary(index: int) -> String:
    match FIELDS.GROUPS[index]:
        "Layout": return "%d × %d" % [_props.width, _props.height]
        "State response": return FIELDS.ANSWERS[_props.response]
        "Material": return "Live glass" if _props.live else "Flat glass"
        "Pattern":
            var count: int = _props.get("_layers", 0)
            if count and not _props.enabled: return "Layer %d muted" % _props.layer if count > 1 else "Muted"
            if count > 1: return "Layer %d of %d" % [_props.layer, count]
            return _choice_label("pattern", int(_props.pattern))
    return ""


func _refresh_section(index: int, previous: Dictionary) -> void:
    var heading := _headings[index]
    var section := _sections[index]
    heading.visible = _groups.has(index)
    section.visible = heading.visible and heading.button_pressed
    if not heading.visible: return
    var summary := _summary(index)
    heading.text = ("▾  " if section.visible else "▸  ") + FIELDS.GROUPS[index]
    if not summary.is_empty(): heading.text += "   ·   " + summary
    if not section.visible: return
    # Only create rows when opened. Keep them alive across edits so a material
    # refresh cannot reset the caret, a slider drag or a color picker.
    var keys: Array = _groups[index]
    var old_keys: Array = section.get_meta(&"fields", [])
    if keys != old_keys:
        for key: String in old_keys:
            if not keys.has(key): _rows[key].hide()
        for key: String in keys:
            if not _rows.has(key): _create_row(section, key)
            var row := _rows[key]
            row.show()
            var item: Node = row.get_parent() if GEOMETRY_PAIRS.has(key) else row
            section.move_child(item, -1)
        section.set_meta(&"fields", keys)
    for key: String in keys:
        _bind_field(key, previous)


func _create_row(section: VBoxContainer, key: String) -> void:
    var row: HBoxContainer = ROW.instantiate()
    row.name = key
    _rows[key] = row
    var caption: Label = row.get_node("Caption")
    var box: HBoxContainer = row.get_node("Value")
    if GEOMETRY_PAIRS.has(key):
        var pair := section.get_node_or_null(GEOMETRY_PAIRS[key]) as HBoxContainer
        if pair == null:
            pair = HBoxContainer.new()
            pair.name = GEOMETRY_PAIRS[key]
            section.add_child(pair)
        pair.add_child(row)
        caption.custom_minimum_size.x = 45
    else:
        section.add_child(row)
    var field: Dictionary = _catalog[key]
    caption.text = field.label
    var editor: Control
    match field.type:
        "number" when key != "pattern":
            editor = _make_number(key, field, box)
        "choice", "number":
            var menu := OptionButton.new()
            menu.fit_to_longest_item = false
            menu.clip_text = true
            menu.item_selected.connect(func(index: int): _submit(key, menu.get_item_metadata(index)))
            _popups.append(menu.get_popup())
            editor = menu
        "bool":
            var toggle := CheckButton.new()
            toggle.toggled.connect(func(on: bool):
                toggle.text = "On" if on else "Off"
                _submit(key, on))
            editor = toggle
        "color":
            var color := ColorPickerButton.new()
            color.edit_alpha = false
            var hex := Label.new()
            hex.name = "Hex"
            hex.mouse_filter = Control.MOUSE_FILTER_IGNORE
            hex.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
            hex.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
            hex.add_theme_font_size_override("font_size", 13)
            color.add_child(hex)
            hex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
            color.picker_created.connect(func():
                color.get_picker().deferred_mode = true
                _popups.append(color.get_popup()))
            color.color_changed.connect(func(value: Color):
                _color_readout(hex, value)
                _submit(key, hex.text))
            editor = color
        "multiline":
            var text := TextEdit.new()
            text.custom_minimum_size.y = 63
            text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
            text.add_theme_font_size_override("font_size", 14)
            text.gui_input.connect(func(event: InputEvent):
                if event is InputEventKey and event.pressed and (event.ctrl_pressed or event.meta_pressed):
                    if event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
                        text.accept_event()
                        text.release_focus())
            text.focus_exited.connect(func(): _submit(key, text.text))
            editor = text
        _:
            var line := LineEdit.new()
            line.max_length = 64 if field.type == "id" else 256
            _connect_text(line, key)
            editor = line
    _editors[key] = editor
    editor.name = "Edit"
    editor.accessibility_name = field.label
    if not _sliders.has(key): editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    box.add_child(editor)


func _color_readout(label: Label, color: Color) -> void:
    label.text = "#" + color.to_html(false).to_upper()
    label.add_theme_color_override("font_color", Color("061421") if color.get_luminance() > 0.53 else Color.WHITE)


func _connect_text(line: LineEdit, key: String) -> void:
    line.text_submitted.connect(func(value: String): _submit(key, value))
    line.focus_exited.connect(func(): _submit(key, line.text))


func _make_number(key: String, field: Dictionary, box: HBoxContainer) -> SpinBox:
    var spin := SpinBox.new()
    spin.min_value = field.min
    spin.max_value = field.max
    spin.step = field.step
    spin.value_changed.connect(_number_changed.bind(key))
    if field.step < 1.0:
        var slider := AetherglassSlider.new()
        slider.name = "Adjust"
        slider.shared_material = slider_material
        slider.min_value = field.min
        slider.max_value = field.max
        slider.step = field.step
        slider.scrollable = false
        slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        slider.accessibility_name = field.label
        slider.drag_started.connect(func(): _drag = key)
        slider.drag_ended.connect(_end_drag.bind(key))
        slider.value_changed.connect(_number_changed.bind(key))
        _sliders[key] = slider
        box.add_child(slider)
        spin.custom_minimum_size.x = 78
    return spin


func _number_changed(value: float, key: String) -> void:
    if _binding: return
    if _sliders.has(key):
        _binding = true
        _sliders[key].set_value_no_signal(value)
        (_editors[key] as SpinBox).value = value
        _binding = false
        if _drag == key:
            preview_requested.emit({key: value})
            return
    _submit(key, roundi(value) if _catalog[key].step == 1 else value)


func _end_drag(_changed: bool, key: String) -> void:
    if _drag != key: return
    _drag = ""
    _submit(key, _sliders[key].value)


func _submit(key: String, value: Variant) -> void:
    if _binding or _props.get(key) == value: return
    if key == "layer":
        layer_requested.emit(int(value))
        return
    _props[key] = value
    edit_requested.emit({key: value})


func _inactive_reason(answer: String) -> String:
    if answer == "pattern":
        if _props.pattern < 0: return "Choose a pattern or use a Studio look first."
        if _props.opacity <= 0.0: return "Raise Glass alpha in Material."
        if _props._layers > 1 and _props.stack_limit <= 0.0: return "Raise Stack limit in Pattern."
        if not _props._responds: return "Enable a moving pattern with Intensity and Sensitivity above zero."
    if answer in ["frost", "edge_below"]:
        if not _props.live: return "Turn on Live glass in Material."
        if _props.opacity <= 0.0: return "Raise Glass alpha in Material."
        if answer == "frost" and _props.base_opacity >= 1.0: return "Lower Base opacity below one to see the scene diffuse."
    return ""

func _bind_field(key: String, previous: Dictionary) -> void:
    var field: Dictionary = _catalog[key]
    var value: Variant = _props[key]
    var editor := _editors[key]
    var hint: String = field.hint
    if key == "response":
        var reason := _inactive_reason(value)
        hint = RESPONSE_HELP[value] if reason.is_empty() else "Inactive. " + reason
    if key == "frosting" and _props.base_opacity >= 1.0:
        hint += " Lower Base opacity below one to see the scene diffuse."
    if key == "text":
        hint = "One entry per line." if _kind in ["choice", "warnings"] else "Caption or starting text."
        hint += " Press Ctrl+Enter or leave the field to apply."
    if key in ["edge", "hover_only"] and _props.response == "edge_below":
        hint += " In Preview, the channel threshold controls the light."
    if key == "pattern" and _props.response == "pattern" and _props._layers == 1:
        hint = "Change this pattern. To remove the last pattern, clear Pattern input under State response."
    if editor is OptionButton:
        _fill_menu(editor, key, value, field)
        if editor.disabled:
            hint = "Add a scroll area to link this bar." if key == "target" else "Add a panel or scroll area to nest this control."
    elif editor is CheckButton:
        editor.set_pressed_no_signal(value)
        editor.text = "On" if value else "Off"
    elif editor is ColorPickerButton:
        var color := Color.from_string(value, Color.WHITE)
        if editor.color != color: editor.color = color
        _color_readout(editor.get_node("Hex"), color)
    elif editor is SpinBox:
        if key == "value" and _kind != "capacity": editor.max_value = _props.maximum
        if _drag != key and (not editor.get_line_edit().has_focus() or previous.get(key) != value):
            editor.value = value
            if _sliders.has(key): _sliders[key].set_value_no_signal(value)
        editor.get_line_edit().tooltip_text = hint
    elif editor is LineEdit or editor is TextEdit:
        if editor.text != value and (not editor.has_focus() or previous.get(key) != value):
            editor.text = value
    editor.tooltip_text = hint
    _rows[key].get_node("Caption").tooltip_text = hint
    if _sliders.has(key): _sliders[key].tooltip_text = hint


func _fill_menu(menu: OptionButton, key: String, value: Variant, field: Dictionary) -> void:
    var options: Array
    match key:
        "parent": options = _parents
        "target": options = _targets
        "response": options = FIELDS.answers(_kind)
        "layer": options = range(1, _props._layers + 1)
        "pattern":
            if _patterns.is_empty():
                _patterns.append(-1)
                var names := AetherglassVisualizer.Pattern.keys()
                names.sort()
                for label in names: _patterns.append(AetherglassVisualizer.Pattern[label])
            options = _patterns
            value = int(value)
        _: options = field.options
    if menu.get_meta(&"choices", []) != options:
        menu.clear()
        for option in options:
            var index := menu.item_count
            menu.add_item(_choice_label(key, option))
            menu.set_item_metadata(index, option)
            if key == "response": menu.get_popup().set_item_tooltip(index, RESPONSE_HELP[option])
        menu.set_meta(&"choices", options.duplicate())
    if key == "response" and "pattern" in options:
        for answer in ["pattern", "edge_below", "frost"]:
            var index := options.find(answer)
            var reason := _inactive_reason(answer)
            menu.set_item_disabled(index, not reason.is_empty())
            menu.get_popup().set_item_tooltip(index, RESPONSE_HELP[answer] if reason.is_empty() else reason)
    elif key == "pattern":
        menu.set_item_text(0, "Remove layer" if _props._layers > 1 else "Off")
        menu.set_item_disabled(0, _props.response == "pattern" and _props._layers == 1)
    elif key == "layer":
        for i in _props._patterns.size():
            menu.set_item_text(i, "%d · %s" % [i + 1, _choice_label("pattern", _props._patterns[i])])
    menu.disabled = options.size() < 2
    menu.select(options.find(value))


func _choice_label(key: String, value: Variant) -> String:
    match key:
        "parent": return "Canvas" if value == "" else value
        "target": return "Unlinked" if value == "" else value
        "response": return FIELDS.ANSWERS[value]
        "layer": return str(value)
        "pattern": return "Off" if value < 0 else String(AetherglassVisualizer.Pattern.keys()[value]).capitalize()
    return String(value).capitalize()
