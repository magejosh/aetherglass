@tool
class_name AetherglassCapacityIcons
extends Resource
## Null textures intentionally omit icons; warning text always remains available.
@export var normal: Texture2D:
	set(value):
		normal = value
		emit_changed()
@export var near_full: Texture2D:
	set(value):
		near_full = value
		emit_changed()
@export var full: Texture2D:
	set(value):
		full = value
		emit_changed()
@export var over_capacity: Texture2D:
	set(value):
		over_capacity = value
		emit_changed()
