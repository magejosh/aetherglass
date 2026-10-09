@tool
class_name AetherglassSidebar
extends Control
## Right-edge overlay using the original AetherglassPanel. Collapse keeps content alive.
signal collapsed_changed(collapsed: bool)
@export var heading: String = "Controls":
    set(value):
        heading=value
        if is_instance_valid(_heading): _heading.text=tr(value)
@export var collapsed: bool = false:
    set(value):
        if collapsed==value: return
        collapsed=value
        _sync_layout()
        if is_node_ready(): collapsed_changed.emit(value)
@export_range(44.0,160.0,1.0,"or_greater") var collapsed_width: float = 52.0:
    set(value):
        collapsed_width=maxf(value,44.0) if is_finite(value) else 52.0
        _sync_layout()
@export var glass_style: AetherglassStyle:
    set(value):
        glass_style=value
        if is_instance_valid(_panel): _panel.glass_style=value
## Optional independently animated edge light for the toggle glass layer.
@export var toggle_effects: AetherglassEffectStyle:
    set(value):
        toggle_effects=value
        if is_instance_valid(_toggle_glass): _toggle_glass.effects=value
var _toggle_glass: AetherglassEffectPanel
var _panel: AetherglassPanel
var _header: HBoxContainer
var _heading: Label
var _content: VBoxContainer
var _toggle: Button
func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    _ensure_ui()
    resized.connect(_sync_layout)
    _sync_layout()
## Build content in code before or after adding the sidebar to the scene tree.
func get_content_container() -> VBoxContainer:
    _ensure_ui()
    return _content
func toggle() -> void:
    collapsed=not collapsed
func _create_panel() -> AetherglassPanel:
    return AetherglassPanel.new()
func _ensure_ui() -> void:
    if is_instance_valid(_panel): return
    _panel=_create_panel()
    _panel.name="GlassPanel"
    _panel.glass_style=glass_style
    add_child(_panel,false,Node.INTERNAL_MODE_FRONT)
    var column:=VBoxContainer.new()
    column.name="Column"
    column.add_theme_constant_override("separation",8)
    _panel.add_child(column)
    _header=HBoxContainer.new()
    column.add_child(_header)
    _heading=Label.new()
    _heading.name="Heading"
    _heading.text=tr(heading)
    _heading.add_theme_font_size_override("font_size",24)
    _heading.custom_minimum_size.y=36
    _heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    _heading.clip_text=true
    _header.add_child(_heading)
    var toggle_space:=Control.new()
    toggle_space.custom_minimum_size.x=44
    _header.add_child(toggle_space)
    _content=VBoxContainer.new()
    _content.name="Contents"
    _content.size_flags_vertical=Control.SIZE_EXPAND_FILL
    _content.add_theme_constant_override("separation",8)
    column.add_child(_content)
    _toggle=Button.new()
    _toggle.name="Toggle"
    _toggle.add_theme_font_size_override("font_size",24)
    _toggle.custom_minimum_size=Vector2(36,36)
    _toggle.focus_mode=Control.FOCUS_ALL
    _style_toggle()
    _toggle_glass=AetherglassEffectPanel.new()
    _toggle_glass.name="ToggleGlass"
    _toggle_glass.show_behind_parent=true
    _toggle_glass.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var toggle_style:=AetherglassStyle.new()
    toggle_style.corner_radius=8.0
    _toggle_glass.glass_style=toggle_style
    _toggle_glass.effects=toggle_effects
    _toggle.add_child(_toggle_glass,false,Node.INTERNAL_MODE_FRONT)
    _toggle.pressed.connect(toggle)
    add_child(_toggle,false,Node.INTERNAL_MODE_BACK)
    _sync_layout()
func _style_toggle() -> void:
    # The glass remains visible behind the arrow; state feedback is a light wash.
    for state in ["normal", "hover", "pressed", "disabled"]:
        var skin:=StyleBoxFlat.new()
        skin.bg_color=Color(1.0,1.0,1.0,0.07 if state=="hover" else (0.12 if state=="pressed" else 0.0))
        skin.set_corner_radius_all(8)
        _toggle.add_theme_stylebox_override(state,skin)
    var focus:=StyleBoxFlat.new()
    focus.draw_center=false
    focus.border_color=Color(0.88,0.96,1.0,0.9)
    focus.set_border_width_all(1)
    focus.set_corner_radius_all(8)
    _toggle.add_theme_stylebox_override("focus",focus)
    for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
        _toggle.add_theme_color_override(state,Color(0.95,0.98,1.0))
func _sync_layout() -> void:
    if not is_instance_valid(_panel): return
    _content.visible=not collapsed
    _header.visible=not collapsed
    var width:=minf(size.x,collapsed_width) if collapsed else size.x
    _panel.position=Vector2(size.x-width,0)
    _panel.size=Vector2(width,size.y)
    _toggle.position=Vector2(maxf(size.x-44.0,0.0),8)
    _toggle.size=Vector2(36,36)
    _toggle_glass.size=_toggle.size
    _toggle.text="‹" if collapsed else "›"
    _toggle.tooltip_text=tr("Expand sidebar") if collapsed else tr("Collapse sidebar")
    _toggle.accessibility_name=_toggle.tooltip_text
