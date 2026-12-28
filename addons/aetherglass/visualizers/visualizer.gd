@tool
class_name AetherglassVisualizer
extends Resource
## A reusable preset for the optional, screen-independent layer behind UI content.
enum Pattern {
    AURORA, PLASMA_FIELD, LIQUID_INTERFERENCE, CIRCULAR_SPECTRUM, WAVEFORM,
    STARFIELD, FLOWING_NOISE, VORONOI, RADIAL_PULSE, VORTEX, TESSELLATION,
    KALEIDOSCOPE, TESLA_COIL, PLASMA_GLOBE, LAVA_LAMP,
}
enum Mapping { ALL, LOW, MID, HIGH, EVENT, INVERT_LOW }
enum Quality { FULL, ECONOMY, STILL }

# Preset name, shadows, midtones, highlights, speed, scale, intensity.
const PRESETS := {
    Pattern.AURORA: ["Polar silk", "3731ac", "16c5ab", "bfffea", 0.72, 1.0, 0.66],
    Pattern.PLASMA_FIELD: ["Ultraviolet", "3516ac", "e24b93", "ffcb80", 0.77, 1.06, 0.62],
    Pattern.LIQUID_INTERFERENCE: ["Tidal glass", "0957a4", "35d5ed", "e3ffe6", 0.8, 1.05, 0.65],
    Pattern.CIRCULAR_SPECTRUM: ["Sundial", "d83a68", "ff8152", "fff4a3", 0.67, 1.0, 0.76],
    Pattern.WAVEFORM: ["Night radio", "3948cf", "4bb3ff", "adfff7", 1.0, 1.0, 0.79],
    Pattern.STARFIELD: ["Perseids", "4549bf", "d786ff", "fff5dc", 0.85, 1.1, 0.79],
    Pattern.FLOWING_NOISE: ["Jade mist", "005691", "04c894", "f4fb8b", 0.55, 1.15, 0.62],
    Pattern.VORONOI: ["Sea opal", "413ca5", "4095f4", "82ffdc", 0.66, 1.0, 0.7],
    Pattern.RADIAL_PULSE: ["Echo chamber", "006d86", "4aefbf", "e4ffe5", 0.8, 1.12, 0.74],
    Pattern.VORTEX: ["Event horizon", "4e22b9", "b844ed", "ffe0aa", 0.68, 1.0, 0.73],
    Pattern.TESSELLATION: ["Sunstone", "a32e51", "f28042", "ffe7a9", 0.62, 1.0, 0.7],
    Pattern.KALEIDOSCOPE: ["Rosette", "6635cd", "ef659c", "fff7cd", 0.53, 0.97, 0.72],
    Pattern.TESLA_COIL: ["Stormglass", "3050e6", "459eff", "d3faff", 0.8, 1.0, 0.84],
    Pattern.PLASMA_GLOBE: ["Helios", "7422cc", "fb4bb1", "ffe8bd", 0.69, 1.0, 0.83],
    Pattern.LAVA_LAMP: ["Ember wax", "a41949", "ff5f2d", "ffde78", 0.6, 1.0, 0.71],
}

@export var enabled := true:
    set(value):
        enabled = value
        emit_changed()
@export var pattern: Pattern = Pattern.AURORA:
    set(value):
        pattern = clampi(value, 0, Pattern.size() - 1) as Pattern
        emit_changed()
@export var quality: Quality = Quality.FULL:
    set(value):
        quality = clampi(value, 0, Quality.size() - 1) as Quality
        emit_changed()
@export_color_no_alpha var shadow := Color("3731ac"):
    set(value):
        shadow = value
        emit_changed()
@export_color_no_alpha var midtone := Color("16c5ab"):
    set(value):
        midtone = value
        emit_changed()
@export_color_no_alpha var highlight := Color("bfffea"):
    set(value):
        highlight = value
        emit_changed()
@export_range(0.0, 1.0, 0.01) var intensity := 0.55:
    set(value):
        intensity = clampf(value, 0.0, 1.0) if is_finite(value) else 0.0
        emit_changed()
@export_range(0.0, 3.0, 0.01) var speed := 0.72:
    set(value):
        speed = clampf(value, 0.0, 3.0) if is_finite(value) else 0.0
        emit_changed()
@export_range(0.4, 2.5, 0.01) var pattern_scale := 1.0:
    set(value):
        pattern_scale = clampf(value, 0.4, 2.5) if is_finite(value) else 1.0
        emit_changed()
## Reduce on a long, thin bar to spread a radial pattern across the fill.
@export_range(0.0, 1.0, 0.01) var aspect_correction := 1.0:
    set(value):
        aspect_correction = clampf(value, 0.0, 1.0) if is_finite(value) else 1.0
        emit_changed()
@export var mapping: Mapping = Mapping.ALL:
    set(value):
        mapping = clampi(value, 0, Mapping.size() - 1) as Mapping
        emit_changed()
@export_range(0.0, 2.0, 0.01) var gain := 1.0:
    set(value):
        gain = clampf(value, 0.0, 2.0) if is_finite(value) else 1.0
        emit_changed()

## Runtime-only. Assign the same input to synchronize several different presets.
var input := AetherglassVisualizerInput.new():
    set(value):
        input = value if value != null else AetherglassVisualizerInput.new()
        emit_changed()

static func preset(algorithm: Pattern) -> AetherglassVisualizer:
    var style := AetherglassVisualizer.new()
    style.pattern = algorithm
    var row: Array = PRESETS[style.pattern]
    style.resource_name = row[0]
    style.shadow = Color(row[1])
    style.midtone = Color(row[2])
    style.highlight = Color(row[3])
    style.speed = row[4]
    style.pattern_scale = row[5]
    style.intensity = row[6]
    return style
