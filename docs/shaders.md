# Use the shaders without a packaged widget

[Catalog](components.md) · [Panel setup](getting_started.md) · [Effects](effects.md) · [API](api.md)

Aetherglass includes **three shader files** in this review: live glass, flat glass, and live glass with optional edge light/frost variation. Single, Cycle and Simultaneous are color modes; they are not separate shader files. All three declare `shader_type canvas_item`. They draw a 2D surface and are **not drop-in 3D Spatial materials**.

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

## Raw shader parameters

These are actual GLSL uniform names, not Inspector property names from the wrapper Resources.

| Uniform | Shader(s) | Raw default / meaning |
|---|---|---|
| quad_size | all | `(64, 64)`; actual local quad size supplied by host |
| corner_radius | live/effect, flat | `10`, `12` respectively; local px, internally limited to the quad's smaller half extent |
| opacity | all | `0.94`; normal use 0–1, multiplied by tint alpha |
| tint | all | `(0.91, 0.93, 0.95, 1)`; live multiplication or darkened flat tint |
| rim_strength | all | `1`; wrapper normal use 0–1 |
| backdrop | live/effect | screen texture supplied by Godot; mip-filtered sampling |
| sample_spacing | live/effect | `7`; screen pixel tap spacing, wrapper range 0–16 |
| blur_lod | live/effect | `3`; effect shader clamps resulting LOD to 0–5 |
| diffusion_enabled | live/effect | `true`; 25 taps versus one sharp screen sample |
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

The Resources sanitize non-finite/negative inputs and limit palette length. Direct ShaderMaterial usage bypasses those helpers: your host must provide valid finite values, a positive size, matching arrays, and a count that fits the eight-element declarations. Extremely large inputs can exceed shader floating-point precision; “adjustable” does not make malformed data valid. Colors above 1 are permitted by the new effect Resource, but visible HDR behavior depends on your viewport/renderer; it is not guaranteed by this example.

## TextureRect and Sprite2D reuse

A suitable TextureRect or Sprite2D can use these CanvasItem materials if its drawn quad has the expected 0–1 UVs and you pass the actual draw size. For a plain Sprite2D quad, start from `get_rect().size`. Atlas regions, TextureRect aspect/region modes, rotation/scale, clipping and custom geometry need their own UV/size verification. The rendered gallery validates ColorRect usage; those other combinations are reuse directions, not tested compatibility claims.

These shaders ignore the sprite's `TEXTURE` alpha mask. They replace its quad face with their own rounded boundary; they are not an alpha-silhouette-preserving sprite filter. Keep sharp text/icons on separate CanvasItems with their own materials. If you need a silhouette mask, selective texture input, a different blur kernel, or a 3D mesh material, adapt the source and verify the resulting pipeline.

All live variants sample the pre-UI viewport. Extra shader math, covered area, overdraw and palette size affect cost. Headless tests cannot establish GPU appearance or a frame-time budget. [Review checks](review_verification.md) record the actual local configuration.
