# Use the shaders without a packaged widget

[Catalog](components.md) · [Panel setup](getting_started.md) · [Effects](effects.md) · [API](api.md)

Aetherglass includes three glass shaders and a separate [procedural overlay](#procedural-overlay). All four are self-contained 2D CanvasItem shaders. Single, Cycle and Simultaneous are lighting modes of the live effect shader.

![Three stock ColorRect nodes rendered with live, flat, and effect ShaderMaterials and ordinary sharp child labels.](assets/screenshots/standalone_shaders.webp)

You may copy only the shader files you need, together with their MIT notice and provenance. The GLSL files have no script-class, Theme or saved-resource dependency. Update your host's shader path after copying them.

Run `demo/shader_gallery/shader_gallery.tscn` with F6. Its three surfaces are plain ColorRects with ShaderMaterials, not AetherglassPanel instances. The gallery uses one stock viewport BackBufferCopy for the two screen-reading surfaces. The flat surface needs no capture of its own.

## Minimal live-glass setup

Create these ordinary Godot nodes. Attach your background drawing/content first, then the copy, then the ColorRect:

```text
UI (Control)
├── Background (world/image already drawn)
├── Backdrop (BackBufferCopy, Copy Mode = Viewport)
└── Glass (ColorRect, position/size chosen by you)
    └── Label (ordinary sharp child; Use Parent Material off)
```

In Glass's Material field, create a ShaderMaterial and assign `res://addons/aetherglass/glass/glass.gdshader` to its Shader field. Set `quad_size` to the ColorRect's actual local size. Update it when the rectangle resizes. The shader's default 64 × 64 value does not automatically measure your node. This small host script is equivalent:

```gdscript
extends ColorRect

func _ready() -> void:
    var glass := ShaderMaterial.new()
    glass.shader = preload("res://addons/aetherglass/glass/glass.gdshader")
    material = glass
    resized.connect(_sync_shader_size)
    _sync_shader_size()

func _sync_shader_size() -> void:
    (material as ShaderMaterial).set_shader_parameter("quad_size", size)
```

Keep capture and glass in the same viewport/layer/z order, with capture before glass. Ordinary sharp labels and controls draw afterward. Use one shared viewport copy for multiple surfaces. This is screen-reading glass: it sees the rendered backdrop, not the ColorRect's own input bitmap.

Useful variations: a HUD window, a frame over a minimap/image drawn earlier, or a 2D glass plaque in a world scene. For a UI overlay above a 3D game, the shader still runs on the 2D overlay and samples that viewport's rendered background.

## Flat tint/rim shader

Assign `glass/flat_glass.gdshader` to the ShaderMaterial instead. Retain the size/resize setup and omit the capture if there are no other live surfaces. This shader has no screen-texture uniform or reads. It draws a darkened tint with rounded alpha and rim, so opacity can still blend with what's behind it; it does not blur that background.

Useful variations: a static pause-menu card, tooltip background, or a simple 2D plaque when live sampling is unnecessary. Its face uses `tint.rgb * 0.16`; picking a tint is not equivalent to assigning an unmodified solid ColorRect color.

## Effect shader: configure colors explicitly

Assign `glass/effect_glass.gdshader`. It uses the live setup above, plus optional light and drift uniforms. Both flags default false. The raw shader does not automatically install the widget's default palette or its white empty-palette fallback; initialize color arrays/count yourself:

```gdscript
func enable_shader_effects(surface: ColorRect) -> void:
    var glass := surface.material as ShaderMaterial
    var colors := PackedColorArray([Color("75D9ED"), Color("B9A0F7"), Color("F3BC83")])
    var powers := PackedFloat32Array([1.0, 0.8, 0.65])
    colors.resize(8)
    powers.resize(8)
    glass.set_shader_parameter("light_colors", colors)
    glass.set_shader_parameter("light_intensities", powers)
    glass.set_shader_parameter("palette_count", 3)
    glass.set_shader_parameter("simultaneous", true)
    glass.set_shader_parameter("edge_light_enabled", true)
    glass.set_shader_parameter("frost_drift_enabled", true)
    glass.set_shader_parameter("drift_amount", 0.035)
```

For motion, feed `effect_time` from your host. Stop advancing it to honor reduced motion and preserve the frozen phase:

```gdscript
var material_phase := 0.0
var animate_material := true

func update_material_time(surface: ColorRect, delta: float) -> void:
    if animate_material:
        material_phase += delta
    (surface.material as ShaderMaterial).set_shader_parameter("effect_time", material_phase)
```

Useful variations: softly lit UI edges, a magical 2D surface, or intentionally pronounced local frosting. Brightness, drift strength and speeds can be increased beyond the gentle examples. The smooth field is a stylized organic approximation, not fluid simulation or a promise of a particular visual reaction on every backdrop.

Single color uses `palette_count = 1` and `simultaneous = false`. Simultaneous lighting uses up to eight directional color weights. **Cycling is host logic**, not a `cycle_speed` GLSL uniform: interpolate adjacent colors/intensities, upload the mixed first entry, and use one active color. AetherglassEffectPanel already implements that logic and exposes `cycle_speed` in transitions per second. You can reuse the shader while writing different host cycle logic.

## Raw glass shader parameters

These are actual GLSL uniform names, not Inspector property names from the wrapper Resources.

| Uniform | Shader(s) | Raw default / meaning |
|---|---|---|
| quad_size | all | `(64, 64)`; actual local quad size supplied by host |
| corner_radius | live/effect, flat | `10`, `12` respectively; local px, internally limited to the quad's smaller half extent |
| opacity | all | `0.94`, normal use 0–1. Multiplied by tint alpha to fade the overlay and hide the corner shadow at zero |
| base_layer | all | `vec4(0.0)`, optional source color. RGB is the backing and alpha is its opacity, 0–1. A full backing skips scene sampling and retains rim and lighting |
| tint | all | `(0.91, 0.93, 0.95, 1)`; live multiplication or darkened flat tint |
| rim_strength | all | `1`; wrapper normal use 0–1 |
| backdrop | live/effect | screen texture supplied by Godot; mip-filtered sampling |
| sample_spacing | live/effect | `7`; screen pixel tap spacing, wrapper range 0–16 |
| blur_lod | live/effect | `3`; effect shader clamps resulting LOD to 0–5 |
| diffusion_enabled | live/effect | `true` uses 25 taps at normal spacing or one mip sample at zero spacing. `false` uses one sharp sample |
| edge_light_enabled | effect | `false`; independent light switch |
| frost_drift_enabled | effect | `false`; independent blur-variation switch |
| effect_time | effect | `0`; host-fed phase, never moves child nodes |
| edge_brightness | effect | `0.28`; nonnegative light strength; gentle example, not an enforced upper cap |
| edge_spread | effect | `42`; inward attenuation distance, at least 1 px in shader |
| drift_amount | effect | `0.035`; fractional modulation; greater values allowed, blur scale floored at zero |
| drift_speed | effect | `0.16`; nonnegative field phase rate supplied by host |
| palette_count | effect | `1`; configure 1–8 when light is enabled |
| simultaneous | effect | `false`; combine directional colors versus one uniform color |
| light_colors | effect | eight vec4 entries; initialize explicitly, alpha unused |
| light_intensities | effect | eight float entries; initialize explicitly, nonnegative weights |

The wrapper’s `frosting` property drives the existing live uniforms. For a standalone shader with a normalized value `f`, use `sample_spacing = 7.0 * f * f` and `blur_lod = 3.0 * f` for the default blur settings. Set `diffusion_enabled` false at zero. Leave `opacity` at 1 for full glass coverage and use `base_layer.a` to control how much of the scene comes through. Flat glass has no scene sampler.

The Resources sanitize non-finite/negative inputs and limit palette length. Direct ShaderMaterial usage bypasses those helpers: your host must provide valid finite values, a positive size, matching arrays, and a count that fits the eight-element declarations. Extremely large inputs can exceed shader floating-point precision; “adjustable” does not make malformed data valid. Colors above 1 are permitted by the new effect Resource, but visible HDR behavior depends on your viewport/renderer; it is not guaranteed by this example.

## Procedural overlay

Use [visualizer.gdshader](../addons/aetherglass/visualizers/visualizer.gdshader) on a second ColorRect above glass and below text. It uses additive blending and no screen texture. It also works by itself. Assign normalized input from your host, advance the phase for motion and keep `quad_size` synchronized with the rectangle.

```gdscript
extends ColorRect

var layer := ShaderMaterial.new()
var phase := 0.0

func _ready() -> void:
    layer.shader = preload("res://addons/aetherglass/visualizers/visualizer.gdshader")
    material = layer
    mouse_filter = MOUSE_FILTER_IGNORE
    resized.connect(_update_size)
    _update_size()
    layer.set_shader_parameter("algorithm", 4)
    layer.set_shader_parameter("drive", Vector4(0.4, 0.8, 0.1, 0.0))

func _update_size() -> void:
    layer.set_shader_parameter("quad_size", size)

func _process(delta: float) -> void:
    if is_visible_in_tree():
        phase += delta
        layer.set_shader_parameter("phase", phase)
```

| Uniform | Default and meaning |
|---|---|
| quad_size, corner_radius | (320, 160), 12 local px. Use the same size and radius as the glass |
| algorithm, economy | 0, false. Choose one of the 45 [pattern IDs](visualizers.md#choose-a-pattern) or set economy for a shared gradient |
| shadow, midtone, highlight | RGB colors (0.20, 0.18, 0.67), (0.09, 0.77, 0.67), (0.75, 1.0, 0.92) |
| intensity, pattern_scale | 0.55 and 1.0. Supply 0–1 intensity and 0.4–2.5 scale |
| aspect_correction | 1.0 preserves the original proportions. Move toward 0 to stretch aspect-aware geometry over a thin rectangle. Aurora, Waveform and Tesla Coil already follow the panel UVs |
| phase | 0.0. Host time already multiplied by speed |
| drive | Vector4.ZERO. Normalized low/X, mid/Y, high/Z, event |
| gradient | Vector4.ZERO. X is the [gradient mode](api.md#aetherglassvisualizer), Y its depth (0–1), ZW a unit direction. Use `Vector4(1, 0.8, 1, 0)` for a left-to-right fade |
| spectrum, spectrum_gain | Twelve float bins and gain 1.0. Used by Circular Spectrum and Equalizer. Set gain to 0 to ignore measured bins |

The raw shader is self-contained and supports every ID from 0 to 44. The original IDs 0–14 are unchanged. Managed panels normally compile only the groups used by their material. Studio prepares the whole library once for browsing. Each group holds three consecutive IDs. [VisualizerLayer](../addons/aetherglass/visualizers/visualizer_layer.gd) enables the `AETHERGLASS_STACK` variant on demand for two or three patterns. It shares the same algorithm functions, blends the lights in one pass, limits peaks and applies the glass fade. Use [the material API](api.md#aetherglassmaterial) to drive the stack. Hover/focus lighting also belongs to the panel controller, which drives the raw glass uniforms.

The raw overlay has no audio or game hooks. Use [Visualizer studio](visualizers.md) for the packaged controls or [supply your own material](../addons/aetherglass/README.md#plug-in-your-own-shader) to an AetherglassMaterialPanel.

## TextureRect and Sprite2D reuse

A suitable TextureRect or Sprite2D can use these CanvasItem materials if its drawn quad has the expected 0–1 UVs and you pass the actual draw size. For a plain Sprite2D quad, start from `get_rect().size`. Atlas regions, TextureRect aspect/region modes, rotation/scale, clipping and custom geometry need their own UV/size verification. The rendered gallery validates ColorRect usage; those other combinations are reuse directions, not tested compatibility claims.

These shaders ignore the sprite's `TEXTURE` alpha mask. They replace its quad face with their own rounded boundary; they are not an alpha-silhouette-preserving sprite filter. Keep sharp text/icons on separate CanvasItems with their own materials. If you need a silhouette mask, selective texture input, a different blur kernel, or a 3D mesh material, adapt the source and verify the resulting pipeline.

All live variants sample the pre-UI viewport. Extra shader math, covered area, overdraw and palette size affect cost. Headless tests cannot establish GPU appearance or a frame-time budget. [Review checks](review_verification.md) record the actual local configuration.
