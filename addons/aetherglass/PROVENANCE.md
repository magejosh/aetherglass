# Aetherglass provenance

Aetherglass is distributed under the accompanying [MIT license](LICENSE), selected by the project owner on 2026-10-02. The copyright notice uses `magejosh`, the verified repository owner and existing commit attribution, rather than inferring a legal name.

The live glass shader is adapted from the user's Dwarf UI `ui/frosted_glass.gdshader`. Its verified extraction-source SHA-256 is `7638ad3d00735005f864ff9127f9548af30c04bc2b02beea05385c0f24529d1d`. Aetherglass adds generic tint, opacity, blur LOD, rim, full-bounds and clamped-UV options. The local source snapshots establish this derivation but do not contain earlier Git history or an original shader-authoring record. No external attribution or license notice was found; that absence is not proof of original authorship. The licensing basis is the user's direction to extract their own project UI and explicit selection of MIT.

The default geometric icons were authored specifically for Aetherglass; see [icon provenance](icons/PROVENANCE.md). Runtime scripts, flat shader, resource configurations, and demo wiring were implemented for this extracted library. No Dwarf character art, saves, or gameplay models are included. Preserve this provenance record and the MIT copyright/permission notice with portable copies. Replacement host assets retain their own licensing obligations.

The material-aware widget slice is original GDScript integration code. Its checkbox tick is procedural vector geometry and native-arrow placeholder textures are transparent runtime-generated UI resources; no external artwork is added. Native scrollbar behavior remains Godot-owned; the qualified engine implementation is referenced in documentation rather than copied into the add-on.

The [visualizer shader](visualizers/visualizer.gdshader), 15 patterns, preset colors and host bindings were written for Aetherglass. They contain no third-party plug-in code, textures, music or recordings. The source-only gallery includes a separate host-defined meter shader. The [portable example](examples/first_meter.tscn) uses only Godot and Aetherglass resources. Audio analysis uses a host-provided analyzer when requested.
