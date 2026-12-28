extends Control
## Keep the authored layout centered. Backgrounds are full-rect siblings.
func _ready() -> void:
    var canvas := get_parent() as Control
    if get_tree().current_scene == canvas:
        get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
    canvas.resized.connect(_fit)
    resized.connect(_fit)
    _fit()

func _fit() -> void:
    if size.x <= 0.0 or size.y <= 0.0: return
    var available := (get_parent() as Control).size
    scale = Vector2.ONE * minf(available.x / size.x, available.y / size.y)
    position = (available - size * scale) * 0.5
