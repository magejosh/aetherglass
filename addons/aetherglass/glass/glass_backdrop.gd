@tool
class_name AetherglassBackdrop
extends BackBufferCopy
## One shared capture before glass panels in the same CanvasLayer/draw order.
func _init() -> void:
	copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
