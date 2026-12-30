@tool
class_name AetherglassVisualizer
extends Resource
## A reusable preset for the optional, screen-independent layer behind UI content.
enum Pattern {
    AURORA, PLASMA_FIELD, LIQUID_INTERFERENCE, CIRCULAR_SPECTRUM, WAVEFORM,
    STARFIELD, FLOWING_NOISE, VORONOI, RADIAL_PULSE, VORTEX, TESSELLATION,
    KALEIDOSCOPE, TESLA_COIL, PLASMA_GLOBE, LAVA_LAMP,
    EQUALIZER, PULSE_TRACE, VECTORSCOPE, RADAR, DATA_RAIN,
    CIRCUIT_BOARD, LIGHT_CHASE, HEX_SHIELD, TWIN_HELIX, ORRERY,
    CLOCKWORK, MOIRE, NEON_HORIZON, LASER_FAN, IRIS_SHUTTER,
    COMET_TRAILS, SOLAR_CORONA, RINGWORLD, FLAME, SURF,
    RAIN, ICE_CRYSTAL, DUNES, CONTOURS, WILD_GRASS,
    BLOSSOM, PEACOCK, NAUTILUS, JELLYFISH, JULIA_REEF,
}
enum Mapping { ALL, LOW, MID, HIGH, EVENT, INVERT_LOW }
enum Quality { FULL, ECONOMY, STILL }
enum Blend { ADD, NORMAL, SCREEN, MULTIPLY }
enum GradientMode { UNIFORM, LINEAR, RADIAL, DRIFT }

## These patterns always use normalized panel coordinates, even on a long bar.
const FULL_WIDTH := [
    Pattern.AURORA, Pattern.WAVEFORM, Pattern.TESLA_COIL,
    Pattern.EQUALIZER, Pattern.PULSE_TRACE, Pattern.LIGHT_CHASE,
    Pattern.TWIN_HELIX, Pattern.FLAME, Pattern.SURF, Pattern.DUNES, Pattern.WILD_GRASS,
]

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
    Pattern.EQUALIZER: ["Peak hold", "204bbe", "00dcbc", "ffec70", 0.93, 1.0, 0.74],
    Pattern.PULSE_TRACE: ["Vital signs", "0d507a", "0efa9b", "ceffeb", 0.76, 1.0, 0.82],
    Pattern.VECTORSCOPE: ["Phase portrait", "245ace", "26c4fa", "fdeaff", 0.52, 1.0, 0.77],
    Pattern.RADAR: ["Long watch", "046979", "2ddd8c", "fffda8", 0.73, 1.0, 0.76],
    Pattern.DATA_RAIN: ["Cipherfall", "1a5276", "25dd9c", "e3ffe2", 0.75, 1.0, 0.74],
    Pattern.CIRCUIT_BOARD: ["Copper paths", "72509c", "f18437", "fff6ad", 0.78, 1.0, 0.74],
    Pattern.LIGHT_CHASE: ["Afterburner", "a22257", "ff643b", "fff3b2", 0.80, 1.0, 0.71],
    Pattern.HEX_SHIELD: ["Ion mesh", "233699", "15acd8", "bcfff2", 0.62, 1.0, 0.69],
    Pattern.TWIN_HELIX: ["Double strand", "463297", "36b8e9", "ffcdf1", 0.74, 1.0, 0.82],
    Pattern.ORRERY: ["Celestial clock", "4338ad", "f98954", "fff5b4", 0.61, 1.0, 0.79],
    Pattern.CLOCKWORK: ["Escapement", "792c44", "ec9448", "fff6ca", 0.54, 1.0, 0.69],
    Pattern.MOIRE: ["Silk screen", "742596", "f570b2", "fff5ee", 0.46, 1.0, 0.61],
    Pattern.NEON_HORIZON: ["Midnight drive", "4623b3", "f13b99", "ffd182", 0.73, 1.0, 0.79],
    Pattern.LASER_FAN: ["Centre stage", "5822c7", "2cddf2", "f6fff9", 0.68, 1.0, 0.68],
    Pattern.IRIS_SHUTTER: ["Through the lens", "183890", "329fe8", "ddffe4", 0.58, 1.0, 0.68],
    Pattern.COMET_TRAILS: ["Meteor shower", "363da7", "37b5e9", "f1fcff", 0.78, 1.0, 0.78],
    Pattern.SOLAR_CORONA: ["Totality", "721451", "fa5327", "fff08e", 0.59, 1.0, 0.79],
    Pattern.RINGWORLD: ["Amber giant", "473595", "ed7a57", "ffedbd", 0.52, 1.0, 0.77],
    Pattern.FLAME: ["Phoenix", "981948", "ff5823", "fff2a7", 0.88, 1.0, 0.68],
    Pattern.SURF: ["Whitewater", "09437f", "1ac2c4", "eeffef", 0.68, 1.0, 0.71],
    Pattern.RAIN: ["Rain on glass", "154884", "398fe6", "cefffa", 0.76, 1.0, 0.77],
    Pattern.ICE_CRYSTAL: ["First frost", "3d54bf", "66cbf6", "f1fffb", 0.42, 1.0, 0.86],
    Pattern.DUNES: ["Saffron wind", "7b2752", "f48444", "ffe8a4", 0.55, 1.0, 0.69],
    Pattern.CONTOURS: ["Relief map", "0d5281", "21d4a8", "fdf3aa", 0.55, 1.0, 0.74],
    Pattern.WILD_GRASS: ["Firefly meadow", "145057", "6bcb59", "fcfcb4", 0.66, 1.0, 0.76],
    Pattern.BLOSSOM: ["Lotus dawn", "6e238a", "f058a5", "fff4be", 0.47, 1.0, 0.73],
    Pattern.PEACOCK: ["Silk plumage", "283db1", "15cfb7", "ffdd65", 0.47, 1.0, 0.70],
    Pattern.NAUTILUS: ["Pearl chambers", "44318c", "e4926f", "fffcce", 0.46, 1.0, 0.71],
    Pattern.JELLYFISH: ["Midnight bloom", "2b37b2", "d269ff", "c0fff9", 0.76, 1.0, 0.81],
    Pattern.JULIA_REEF: ["Fractal garden", "3a2082", "11bfba", "ffed9d", 0.36, 1.0, 0.71],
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

@export_group("Compositing")
## How this layer combines with earlier visualizers, never the glass or the game.
@export var blend: Blend = Blend.ADD:
    set(value):
        blend = clampi(value, 0, Blend.size() - 1) as Blend
        emit_changed()
@export var gradient: GradientMode = GradientMode.UNIFORM:
    set(value):
        gradient = clampi(value, 0, GradientMode.size() - 1) as GradientMode
        emit_changed()
## The gradient only attenuates light. Drift advances with this preset's clock.
@export_range(0.0, 1.0, 0.01) var gradient_strength := 0.8:
    set(value):
        gradient_strength = clampf(value, 0.0, 1.0) if is_finite(value) else 0.0
        emit_changed()
## Clockwise in panel space, from left to right at zero degrees.
@export_range(0.0, 360.0, 1.0, "degrees") var gradient_angle := 0.0:
    set(value):
        gradient_angle = clampf(value, 0.0, 360.0) if is_finite(value) else 0.0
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
