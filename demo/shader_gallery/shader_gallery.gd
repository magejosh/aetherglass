extends Control
## Standalone CanvasItem shader use: stock nodes/materials, no packaged panel class.
var elapsed := 0.0
var effect_material: ShaderMaterial
var colors := PackedColorArray([Color("75D9ED"),Color("B9A0F7"),Color("F3BC83")])
func _ready() -> void:
    _fit_viewport()
    get_viewport().size_changed.connect(_fit_viewport)
    var scenery := Control.new()
    scenery.set_script(load("res://demo/light_study/scenery.gd"))
    scenery.size=Vector2(1280,800)
    add_child(scenery)
    var capture := BackBufferCopy.new()
    capture.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    add_child(capture)
    label(self,"AETHERGLASS / STANDALONE SHADERS",Vector2(40,25),28)
    label(self,"Three ColorRects with ShaderMaterials; ordinary labels stay sharp.",Vector2(42,70),18)
    make_surface("Live glass", "glass.gdshader",Vector2(40,180),"Screen texture + diffusion
One shared backdrop capture.")
    make_surface("Flat tint + rim", "flat_glass.gdshader",Vector2(450,180),"No screen-texture reads.
Useful for static UI surfaces.")
    effect_material=make_surface("Edge light + frost", "effect_glass.gdshader",Vector2(860,180),"Opt-in light and frost motion.
A host-fed time uniform.")
    var powers:=PackedFloat32Array([1.0,0.8,0.65])
    colors.resize(8)
    powers.resize(8)
    for entry in [["edge_light_enabled",true],["frost_drift_enabled",true],["drift_amount",0.035],["drift_speed",0.16],["edge_brightness",0.28],["edge_spread",42.0],["palette_count",3],["simultaneous",true],["light_colors",colors],["light_intensities",powers]]:
        effect_material.set_shader_parameter(entry[0],entry[1])
    label(self,"Attach these CanvasItem shaders to ColorRect, suitable TextureRect or Sprite2D quads.",Vector2(42,660),18)
    label(self,"Set quad_size yourself; screen-reading variants need capture ordering. These are not 3D Spatial shaders.",Vector2(42,704),16)
func make_surface(heading: String,shader_file: String,at: Vector2,body: String) -> ShaderMaterial:
    var surface:=ColorRect.new()
    surface.position=at
    surface.size=Vector2(360,410)
    surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var material:=ShaderMaterial.new()
    material.shader=load("res://addons/aetherglass/glass/"+shader_file)
    material.set_shader_parameter("quad_size",surface.size)
    material.set_shader_parameter("corner_radius",24.0)
    surface.material=material
    if shader_file=="flat_glass.gdshader":material.set_shader_parameter("tint",Color(0.20,0.36,0.43,1))
    add_child(surface)
    label(surface,heading,Vector2(22,28),25)
    label(surface,body,Vector2(22,102),17)
    var bar:=ProgressBar.new()
    bar.position=Vector2(22,220)
    bar.size=Vector2(316,14)
    bar.value=72
    bar.show_percentage=false
    surface.add_child(bar)
    label(surface,"72 / 100  •  stock ProgressBar",Vector2(22,266),16)
    return material
func label(parent: Node,text: String,at: Vector2,font_size: int) -> void:
    var item:=Label.new()
    item.text=text
    item.position=at
    item.add_theme_font_size_override("font_size",font_size)
    parent.add_child(item)
func _process(delta: float) -> void:
    elapsed+=delta
    if effect_material!=null:effect_material.set_shader_parameter("effect_time",elapsed)
func _fit_viewport() -> void:
    var viewport_size:=get_viewport_rect().size
    scale=Vector2.ONE*minf(viewport_size.x/1280.0,viewport_size.y/800.0)
