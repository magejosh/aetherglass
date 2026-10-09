@tool
extends Control
var color:Color=Color(0.75,0.95,1,0.9):
    set(value):
        color=value
        queue_redraw()
var checked:bool=false:
    set(value):
        checked=value
        queue_redraw()
func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
    if checked:
        draw_line(Vector2(5,13),Vector2(11,19),color,2.5,true)
        draw_line(Vector2(11,19),Vector2(21,7),color,2.5,true)
