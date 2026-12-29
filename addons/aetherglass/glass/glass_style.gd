@tool
class_name AetherglassStyle
extends Resource
## Shared styles intentionally update all panels. Duplicate before local edits.
## Fade the entire glass overlay, including light and patterns. The base stays independent.
@export_range(0.0, 1.0) var opacity: float = 0.94:
	set(value):
		opacity = clampf(value, 0.0, 1.0) if is_finite(value) else 0.94
		emit_changed()
@export var tint: Color = Color(0.91, 0.93, 0.95):
	set(value):
		tint = value
		emit_changed()
@export_range(0.0, 64.0) var corner_radius: float = 12.0:
	set(value):
		corner_radius = maxf(value, 0.0) if is_finite(value) else 12.0
		emit_changed()
## Live glass only. Zero is clear, one uses the full blur settings below.
## This never fades a base color, pattern, edge light or custom effect.
@export_range(0.0, 1.0, 0.01) var frosting := 1.0:
	set(value):
		var strength := clampf(value, 0.0, 1.0) if is_finite(value) else 1.0
		if strength == frosting: return
		frosting = strength
		emit_changed()
@export_range(0.0, 16.0) var blur_spacing: float = 7.0:
	set(value):
		blur_spacing = clampf(value, 0.0, 16.0) if is_finite(value) else 7.0
		emit_changed()
@export_range(0.0, 5.0) var blur_lod: float = 3.0:
	set(value):
		blur_lod = clampf(value, 0.0, 5.0) if is_finite(value) else 3.0
		emit_changed()
@export var diffusion_enabled: bool = true:
	set(value):
		diffusion_enabled = value
		emit_changed()
@export var live_backdrop: bool = true:
	set(value):
		live_backdrop = value
		emit_changed()
@export_range(0.0, 1.0) var rim_strength: float = 1.0:
	set(value):
		rim_strength = clampf(value, 0.0, 1.0) if is_finite(value) else 1.0
		emit_changed()
