extends Button
## Palette click and drag both call the document's add operation.
@export var kind: String

func _get_drag_data(_position: Vector2) -> Variant:
    var label := Label.new()
    label.text = text
    label.add_theme_constant_override("outline_size", 5)
    label.add_theme_color_override("font_outline_color", Color("092034"))
    set_drag_preview(label)
    return {"kind": kind}
