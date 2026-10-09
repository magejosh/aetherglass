extends Control
func _ready() -> void:
    theme=preload("res://addons/aetherglass/themes/default_theme.tres")
    var background:=ColorRect.new()
    background.color=Color(0.12,0.22,0.30)
    background.size=Vector2(960,640)
    add_child(background)
    add_child(AetherglassBackdrop.new())
    add_settings_sidebar()
func add_settings_sidebar() -> AetherglassSidebar:
    var sidebar := AetherglassSidebar.new()
    sidebar.heading = "Audio settings"
    sidebar.position = Vector2(624, 20)
    sidebar.size = Vector2(320, 360)
    add_child(sidebar)

    var volume := HSlider.new()
    volume.min_value = 0.0
    volume.max_value = 1.0
    volume.step = 0.01
    volume.value = 0.8
    sidebar.get_content_container().add_child(volume)
    # Connect value_changed to your own audio/settings model.
    return sidebar
