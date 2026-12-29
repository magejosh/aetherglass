@tool
class_name AetherglassEffectStyle
extends Resource
## Optional light and drift inputs. Reassign packed arrays after editing elements.
enum PaletteMode { SINGLE, CYCLE, SIMULTANEOUS }
@export var edge_light_enabled: bool = false:
    set(value):
        edge_light_enabled = value
        emit_changed()
## Gate the edge per control. Ordinary warnings and existing materials stay explicit.
@export var edge_on_interaction := false:
    set(value):
        if edge_on_interaction == value: return
        edge_on_interaction = value
        emit_changed()
@export var frost_drift_enabled: bool = false:
    set(value):
        frost_drift_enabled = value
        emit_changed()
@export var motion_enabled: bool = true:
    set(value):
        motion_enabled = value
        emit_changed()
@export var palette_mode: PaletteMode = PaletteMode.SINGLE:
    set(value):
        palette_mode = clampi(value, PaletteMode.SINGLE, PaletteMode.SIMULTANEOUS) as PaletteMode
        emit_changed()
@export var palette: PackedColorArray = PackedColorArray([Color("75D9ED"), Color("B9A0F7"), Color("F3BC83")]):
    set(value):
        palette = _bounded_palette(value)
        emit_changed()
@export var intensities: PackedFloat32Array = PackedFloat32Array([1.0, 0.8, 0.65]):
    set(value):
        intensities = _bounded_intensities(value)
        emit_changed()
@export_range(0.0, 1.0, 0.01, "or_greater") var brightness: float = 0.28:
    set(value):
        brightness = _nonnegative(value)
        emit_changed()
@export_range(1.0, 180.0, 1.0, "or_greater") var spread_px: float = 42.0:
    set(value):
        spread_px = maxf(_nonnegative(value), 1.0)
        emit_changed()
@export_range(0.0, 1.0, 0.01, "or_greater") var cycle_speed: float = 0.12:
    set(value):
        cycle_speed = _nonnegative(value)
        emit_changed()
@export_range(0.0, 1.0, 0.001, "or_greater") var drift_amount: float = 0.035:
    set(value):
        drift_amount = _nonnegative(value)
        emit_changed()
@export_range(0.0, 2.0, 0.01, "or_greater") var drift_speed: float = 0.16:
    set(value):
        drift_speed = _nonnegative(value)
        emit_changed()
static func _bounded_palette(value: PackedColorArray) -> PackedColorArray:
    var result := PackedColorArray()
    for i in range(mini(value.size(), 8)):
        var color := value[i]
        result.append(Color(_nonnegative(color.r), _nonnegative(color.g), _nonnegative(color.b), 1.0))
    return result
static func _bounded_intensities(value: PackedFloat32Array) -> PackedFloat32Array:
    var result := PackedFloat32Array()
    for i in range(mini(value.size(), 8)):
        result.append(_nonnegative(value[i]))
    return result

static func _nonnegative(value: float) -> float:
    return maxf(value, 0.0) if is_finite(value) else 0.0
