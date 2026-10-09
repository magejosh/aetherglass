# Sidebar and standalone-shader review verification

This isolated local review extends the effects candidate. It has not been committed or pushed. Human appearance approval remains pending. The baseline game projects and earlier review copies remain separate.

## Qualified environment

Godot **4.8.dev6.mono.official.8898c2b3d**, Windows, Compatibility renderer, Intel Iris Plus Graphics, OpenGL 3.3 driver 31.0.101.2145. Other engine versions, devices and renderers are not qualified by these checks.

## Results

| Check | Result |
|---|---|
| Original panel/capacity regressions | 53 checks, zero failures |
| Effects regressions | 34 checks, zero failures |
| Sidebar interaction regressions | 22 checks, zero failures |
| Hidden native rendering and interaction | 27 checks, zero failures; four captures |
| Executed documentation examples | 10 checks passed |
| Default frost appearance | Zero changed samples against the preceding range-review default, using the same region, background and material phase |
| Foreground monitoring | 543 observations; zero owned foreground observations; foreground PID unchanged |

The native review sends pointer events only to its own hidden Godot Viewport. It verifies actual toggle hit testing, collapse/reopen, retained values, immediately applied checkboxes, Enter-submitted numeric values, live sliders, existing cycle-speed controls, and three stock ColorRects using independent ShaderMaterials. No OS input is sent to the user's window. The FPS label was observed as `FPS 27`; this is an engine average, not a performance budget.

The documentation check executes the shader adapter, resize synchronization, explicit palette arrays, animation freeze and the separate settings-sidebar setup. That setup defines `step = 0.01` so its initial 80% slider value is retained. The native SpinBox submission test awaits the engine's deferred signal processing; production adds no debounce or application delay. See the [pinned Godot SpinBox implementation](https://github.com/godotengine/godot/blob/8898c2b3d/scene/gui/spin_box.cpp#L820).

## Reproduce

From the project directory, use the qualified Godot executable:

```text
godot --headless --path . --script res://tests/regression.gd
godot --headless --path . --script res://tests/effects_regression.gd
godot --headless --path . --script res://tests/sidebar_regression.gd
```

Run `demo/light_study/demo.tscn` for material controls, `demo/sidebar/sidebar_demo.tscn` for an independent host example, and `demo/shader_gallery/shader_gallery.tscn` for plain ColorRect shader use. Local verification scripts and raw logs accompany the review outside the distributable project.

## Capture provenance and scope

The four [capture records](assets/review_capture_manifest.json) hash the native PNGs and derived documentation WebPs. `light_study.webp` is an alias of the current live-controls capture. Earlier screenshots retain their earlier verification history; they are not all regenerated for this review.

The catalog covers all eight runtime classes, all three shaders, four saved resources and four default SVG icons. Shader use on ColorRect is exercised. TextureRect/Sprite2D UV and sizing adaptations are documented but not qualified here; these canvas shaders are not 3D spatial materials. Higher effect strengths are allowed; gentle slider ranges are recommendations. Palette capacity, finite-value checks, supported mode values, and existing blur/mip limits are actual implementation constraints.

See [components](components.md), [sidebar](sidebar.md), [standalone shaders](shaders.md), and [API](api.md).
