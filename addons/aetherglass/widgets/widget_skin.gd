extends RefCounted
const DEFAULT_THEME:Theme=preload("res://addons/aetherglass/themes/default_theme.tres")
static func layer(label: String, radius: float, opacity := 1.0) -> AetherglassMaterialPanel:
    var panel := AetherglassMaterialPanel.new()
    panel.name = label
    # Geometry is already mirrored by the owning control in physical coordinates.
    panel.layout_direction = Control.LAYOUT_DIRECTION_LTR
    panel.content_padding = 0.0
    panel.radius_override = radius
    panel.opacity_scale = opacity
    panel.show_behind_parent = true
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return panel

static func focus_outline(alpha := 0.95) -> StyleBoxFlat:
    var focus := StyleBoxFlat.new()
    focus.draw_center = false
    focus.border_color = Color(0.88, 0.96, 1, alpha)
    focus.set_border_width_all(1)
    focus.set_corner_radius_all(8)
    return focus

static func apply(button: BaseButton, padding := 10.0, focus_alpha := 0.95) -> void:
    for state in ["normal","hover","pressed","disabled"]:
        var skin:=StyleBoxFlat.new()
        skin.bg_color=Color(1,1,1,0.07 if state=="hover" else (0.12 if state=="pressed" else 0.0))
        skin.set_corner_radius_all(8)
        for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:skin.set_content_margin(side,padding)
        button.add_theme_stylebox_override(state,skin)
    button.add_theme_stylebox_override("focus", focus_outline(focus_alpha))
    for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
        if not button.has_theme_color_override(key):
            button.add_theme_color_override(key, Color(0.65, 0.7, 0.75) if key == "font_disabled_color" else Color(0.95, 0.98, 1))
    button.focus_mode=Control.FOCUS_ALL
static func empty_icon(size:int=1) -> Texture2D:
    var image:=Image.create(size,size,false,Image.FORMAT_RGBA8)
    image.fill(Color.TRANSPARENT)
    return ImageTexture.create_from_image(image)

# An unregistered variation can still be present in a host's bare Theme.
static func _theme_for(control: Control, kind: Theme.DataType, key: StringName, type: StringName) -> Theme:
    var ancestor: Node = control
    while ancestor != null:
        if ancestor is Control and ancestor.theme and ancestor.theme.has_theme_item(kind, key, type):
            return ancestor.theme
        ancestor = ancestor.get_parent()
    return DEFAULT_THEME

static func theme_color(control: Control, key: String, type: String) -> Color:
    if control.has_theme_color_override(key):
        return control.get_theme_color(key)
    return _theme_for(control, Theme.DATA_TYPE_COLOR, key, type).get_color(key, type)

static func theme_constant(control: Control, key: String, type: String) -> int:
    if control.has_theme_constant_override(key):
        return control.get_theme_constant(key)
    return _theme_for(control, Theme.DATA_TYPE_CONSTANT, key, type).get_constant(key, type)

static func theme_style(control: Control, key: String, type: String) -> StyleBox:
    if control.has_theme_stylebox_override(key):
        return control.get_theme_stylebox(key)
    return _theme_for(control, Theme.DATA_TYPE_STYLEBOX, key, type).get_stylebox(key, type)
