# Aetherglass provenance

Aetherglass is distributed under the [MIT license](LICENSE). Copyright © 2026 magejosh. Keep the copyright and permission notice with redistributed copies.

## Glass and effects

The [live glass](glass/glass.gdshader) and [effect glass](glass/effect_glass.gdshader) shaders build on `ui/frosted_glass.gdshader`, written for the Dwarf UI. Aetherglass adds adjustable tint, opacity, blur, rim lighting and UV bounds.

Edge Light, Frost Drift and the moving background in the showcase originated in an earlier Aetherglass lighting study.

## Library assets

The [four geometric icons](icons/PROVENANCE.md) were designed for Aetherglass. The runtime scripts, [flat shader](glass/flat_glass.gdshader), resources and demo wiring were developed for the library. The package contains no game character art, saves or gameplay models. Replacement assets retain their own terms.

The checkbox tick uses procedural geometry. The scrollbar uses native Godot behavior with transparent placeholder textures for the arrows. The add-on contains no copy of Godot's scrollbar code.

The [visualizer shader](visualizers/visualizer.gdshader), 15 patterns, preset colors and host bindings were written for Aetherglass. They contain no third-party plug-in code, textures, music or recordings. The source-only gallery includes a separate host-defined meter shader. The [portable example](examples/first_meter.tscn) uses only Godot and Aetherglass resources. Audio analysis uses a host-provided analyzer when requested.
