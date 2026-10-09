extends RefCounted
const DEFAULT_THEME:Theme=preload("res://addons/aetherglass/themes/default_theme.tres")
static func apply(button:BaseButton,padding:float=10.0) -> void:
    for state in ["normal","hover","pressed","disabled"]:
        var skin:=StyleBoxFlat.new()
        skin.bg_color=Color(1,1,1,0.07 if state=="hover" else (0.12 if state=="pressed" else 0.0))
        skin.set_corner_radius_all(8)
        for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:skin.set_content_margin(side,padding)
        button.add_theme_stylebox_override(state,skin)
    var focus:=StyleBoxFlat.new()
    focus.draw_center=false
    focus.border_color=Color(0.88,0.96,1,0.95)
    focus.set_border_width_all(1)
    focus.set_corner_radius_all(8)
    button.add_theme_stylebox_override("focus",focus)
    for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:button.add_theme_color_override(key,Color(0.95,0.98,1))
    button.add_theme_color_override("font_disabled_color",Color(0.65,0.7,0.75))
    button.focus_mode=Control.FOCUS_ALL
static func empty_icon(size:int=1) -> Texture2D:
    var image:=Image.create(size,size,false,Image.FORMAT_RGBA8)
    image.fill(Color.TRANSPARENT)
    return ImageTexture.create_from_image(image)

static func theme_color(control:Control,key:String,type:String) -> Color:
    if control.has_theme_color_override(key):return control.get_theme_color(key,type)
    var ancestor:Node=control
    while ancestor!=null:
        if ancestor is Control and ancestor.theme!=null and ancestor.theme.has_color(key,type):return ancestor.theme.get_color(key,type)
        ancestor=ancestor.get_parent()
    return DEFAULT_THEME.get_color(key,type)
static func theme_constant(control:Control,key:String,type:String) -> int:
    if control.has_theme_constant_override(key):return control.get_theme_constant(key,type)
    var ancestor:Node=control
    while ancestor!=null:
        if ancestor is Control and ancestor.theme!=null and ancestor.theme.has_constant(key,type):return ancestor.theme.get_constant(key,type)
        ancestor=ancestor.get_parent()
    return DEFAULT_THEME.get_constant(key,type)
