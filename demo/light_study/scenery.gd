@tool
extends Control
## Scene motion is independent of material animation. Foreground UI never moves.
@export var motion_enabled := true:
 set(value):
  motion_enabled = value
  set_process(motion_enabled and not Engine.is_editor_hint())
@export var background := Color("#142B39"):
 set(value):
  background = value
  queue_redraw()
@export_range(-100.0, 100.0, 1.0, "suffix:px/s") var stripe_speed := 14.0
var elapsed := 0.0

func _ready() -> void:
 set_process(motion_enabled and not Engine.is_editor_hint())
 resized.connect(queue_redraw)

func _process(delta: float) -> void:
 elapsed += delta
 queue_redraw()

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO, size), background)
 var cover := maxf(size.x / 1280.0, size.y / 800.0)
 draw_set_transform((size - Vector2(1280, 800) * cover) * 0.5, 0.0, Vector2.ONE * cover)
 var travel := fposmod(elapsed * stripe_speed, 288.0)
 for i in range(-5, 20):
  var x: float = float(i) * 72.0 + travel
  draw_rect(Rect2(x, 90, 32, 710), Color(0.19 + float(posmod(i, 4)) * 0.055, 0.32, 0.37, 0.65))
 for j in range(8):
  draw_line(Vector2(0, 110 + j * 90), Vector2(1280, 160 + j * 90), Color(0.6, 0.69, 0.6, 0.24), 3)
 var drift: float = sin(elapsed * 0.18) * 130.0
 draw_circle(Vector2(105 + drift, 278), 90, Color("#597D8E"))
 draw_circle(Vector2(580 - drift, 586), 85, Color("#596773"))
 draw_circle(Vector2(700 - drift * 0.7, 262), 100, Color("#685E79"))
