# Visualizer Studio and game signals

[Portable setup and host script](../addons/aetherglass/README.md#add-an-effect-without-replacing-the-glass) · [Inspector API](api.md#reactive-materials) · [Raw shader](shaders.md#procedural-overlay) · [Measurements](release_readiness.md)

Press **F5**, then choose **Visualizer Studio** at the top of the widget showcase. To run only the gallery, open [gallery.tscn](../demo/visualizers/gallery.tscn) and press **F6**. **Widget Showcase** returns to the original floating glass demo. The gallery lives in the source project. Everything a game needs to display the layers is in the portable add-on.

![Tesla Coil with the 15 live pattern thumbnails and controls for colors, intensity, mapping and signals.](assets/screenshots/material_studio.webp)

## Compare and save

1. Pick a tile. **Panel** and **Fill bar** use the same material. **Pattern on** lets you hide the visualizer for comparison. Each tile keeps its own pattern edits.
2. **Simulated** drives the patterns automatically. The bar sweeps between 12% and 95%. **Manual** holds the input steady. **Preview fill** appears only for a bar or the **Game overlay** meter. It controls the actual value and supplies one normalized input to all three channels. **Pause** stops animation and simulation. **Live previews** controls the thumbnail grid only.
3. Under **Pattern**, edit the three colors, intensity, speed, scale and sensitivity. **Respond to** configures the saved input mapping. **Events only** needs a host `pulse()` to react to events. Individual channels are useful for vector or spectrum inputs in a game.
4. **Solid base** sets the color under the glass. **Base opacity** controls only that layer. **Glass opacity** fades the glass and its overlays together. Try **Starfield** with `#0BBB67`, base 100%, glass 34%. Under **Glass**, turn on **Live glass** and **Edge light**. Move **Preview fill** to check the endpoint against the empty track.
5. Under **Glass**, adjust tint, rim and corners. **Aspect** belongs to the selected pattern. Lower it to spread an aspect-aware motif over a long bar. Tint, base and glass carry across tiles. **Reset** restores the open tab. Glass reset also restores the base and opacities.
6. Give the variant a name. **Save** writes an `AetherglassVisualizer`. Enable **+ Glass** to save an `AetherglassMaterial` with the base, glass style, tint, effects and pattern. The value, driver, clock and demo overlay stay out of the saved file.

**Load saved preset** restores a variant to the matching tile. **Open folder** shows `user://aetherglass_visualizers/ag_<name>.tres`. Reusing a name appends a number. Copy a full material into a project with the add-on installed, then drag it into **Fill Material** on a progress bar, slider or capacity gauge, or **Shared Material** on a material panel. Drop a pattern-only preset into the material’s **Visualizer** slot.

![Starfield over solid green, clipped at 87% on a native bar with live glass and manual controls.](assets/screenshots/material_fill.webp)

For editor work, open [gallery.tscn](../demo/visualizers/gallery.tscn). The **Frame → Stage → Preview → Shared Material** resource supplies the starting glass and solid base. Use **Frame → Editor → Inputs → PreviewFill → Value** for the starting manual fraction. The **VisualizerStudio** root exposes **Starting Pattern**, **Preset Overrides**, **Game Shader** and **Warning Light**. A saved visualizer in Preset Overrides supplies that pattern’s starting look. The [tile scene](../demo/visualizers/tile.tscn) defines the repeated preview layout. The [meter scene](widgets.md#material-fills) shows four independent materials and button-driven updates.

## Try a real game event

Select **Panel → Manual → Game overlay**. Move **Preview fill** below 35% and back up. The gallery starts flat. The overlay temporarily uses live glass and the demo warning style. Turning it off restores the previous glass selection. A host-defined segmented meter follows Health and the original edge light turns on only below the threshold. The text readout stays above both layers.

![The host shader shows 17 percent Health over Plasma Globe. A stock warm edge light indicates the low value.](assets/screenshots/material_warning.webp)

Inspect [the gallery’s health signal](../demo/visualizers/gallery.gd) and [the host shader](../demo/visualizers/charge.gdshader). The shader lives entirely outside the add-on. See the [copyable shader and signal example](../addons/aetherglass/README.md#plug-in-your-own-shader) for a smaller integration. You can [bind any supported stock setting](../addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) without enabling a visualizer.

## Choose a pattern

An **algorithm** defines the geometry and motion. A **preset** supplies editable parameters for that algorithm. Pick a preset with `AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.TESLA_COIL)`. Assigning `pattern` directly keeps the current parameters. These IDs match the standalone shader’s integer `algorithm`.

| ID | Pattern | Starting preset | What moves |
|---:|---|---|---|
| 12 | Tesla Coil | Stormglass | Angular discharges with luminous cores, jagged forks and smaller splits |
| 13 | Plasma Globe | Helios | Curving, branching radial filaments from a common source |
| 14 | Lava Lamp | Ember wax | Soft wax pools stretch, join and separate as blobs rise |
| 0 | Aurora | Polar silk | Ribbon folds with vertical rays and a secondary veil |
| 3 | Circular Spectrum | Sundial | Mirrored radial bars, tips and a center ring, with 12 measured bands in All mode |
| 4 | Waveform | Night radio | Three intersecting oscillating traces shaped by input amplitudes |
| 1 | Plasma Field | Ultraviolet | Warped color bands flowing through one another |
| 9 | Vortex | Event horizon | Logarithmic tunnel with spiral lanes and moving ribs |
| 6 | Flowing Noise | Jade mist | Layers of warped noise drifting through a luminous threshold |
| 11 | Kaleidoscope | Rosette | Repeated mirrored folds forming nested petals |
| 5 | Starfield | Perseids | Three depths of moving stars with sparkles and diffraction streaks |
| 7 | Voronoi | Sea opal | Mobile cell centers and bright shifting boundaries |
| 8 | Radial Pulse | Echo chamber | Concentric fronts, fading tails and an event-driven displacement |
| 10 | Tessellation | Sunstone | Triangular facets catching a traveling wave of light |
| 2 | Liquid Interference | Tidal glass | Crossing ripple sources with luminous interference ridges |

Waveform synthesizes traces from amplitudes. Circular Spectrum responds to real analysis bins plus procedural movement. Both also work with ordinary game values and no audio.

For a long, narrow fill, try Liquid Interference, Aurora, Voronoi, Flowing Noise, Waveform, Starfield, Lava Lamp or Tesla Coil. Plasma Globe, Circular Spectrum, Vortex, Kaleidoscope and Radial Pulse emphasize the center. Let the base carry the endpoint or use those motifs on a broader panel. A circular motif still follows the rectangular widget geometry.

## Create a visualizer

- **New preset** — Choose a built-in look, edit its parameters and save a variant. In the Inspector, use **Visualizer → New AetherglassVisualizer** or load a saved `.tres`. Set **Pattern** to change only the algorithm. A new preset needs no new ID.
- **New algorithm** — Put your own CanvasItem shader in your game. Assign its ShaderMaterial to **Custom Effect**. Leave **Visualizer** empty to use the custom shader alone or keep it for two effects. Name your uniforms, keep your geometry in bounds and multiply by `COLOR.a`. Use the [working example](../addons/aetherglass/README.md#plug-in-your-own-shader) for a signal-driven strip or the [demo shader](../demo/visualizers/charge.gdshader) for segments. Supply your own time or signal uniforms. A custom shader does not register another Studio tile.
- **Independent stock shader** — For a custom CanvasItem that does its own layout and masking, see [the raw overlay inputs](shaders.md#procedural-overlay). The add-on wrapper normally supplies size, mask, phase and mapped signals.

## Share input across looks

Put the following members in a host script. Call `configure` once with two panels that already have different Shared Materials. Supply health, mana and combat as fractions in 0–1. Connect host impacts to `on_impact`.

```gdscript
var signal_source := AetherglassVisualizerInput.new()
var meter := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.CIRCULAR_SPECTRUM)
var ambience := AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.FLOWING_NOISE)

func configure(meter_panel: AetherglassMaterialPanel, menu: AetherglassMaterialPanel) -> void:
    meter.input = signal_source
    ambience.input = signal_source
    ambience.intensity = 0.24
    ambience.mapping = AetherglassVisualizer.Mapping.MID
    meter_panel.shared_material.visualizer = meter
    menu.shared_material.visualizer = ambience
    signal_source.attack = 0.04
    signal_source.release = 0.3
    signal_source.pulse_decay = 0.48

func on_combat_changed(health: float, mana: float, combat: float) -> void:
    signal_source.set_vector(Vector3(1.0 - health, mana, combat))

func on_impact(strength: float) -> void:
    signal_source.pulse(strength)
```

## Optional host audio

The Studio preview uses simulated and manual signals. Audio analysis belongs to the host. For sound, put one [SpectrumAnalyzer](https://docs.godotengine.org/en/stable/classes/class_audioeffectspectrumanalyzer.html) on your project’s desired audio bus. Check the return from `signal_source.listen_to_bus(&"Music")`. The driver never edits a host’s mixer. [AudioServer](https://docs.godotengine.org/en/stable/classes/class_audioserver.html) supplies the existing effect instance. Call `signal_source.stop_listening()` to disconnect. A missing or bypassed analyzer returns `false` on connection. After replacing or reordering bus effects, reconnect by name. No microphone or player is required by Aetherglass.

The 12 bins extend from 35 Hz to 13.5 kHz. Four bins form each band. Levels combine with the game vector by component-wise maximum, so high game values can mask quieter sounds. Use separate drivers if your menu needs unrelated signals. With no visible active clients the driver disconnects from the frame clock. At zero speed and without audio, a stable value needs no frame updates.

## Budget and readability

Start around 0.2–0.35 intensity under body text. Use a numeric label or icon for critical state. Pick **Still** for a frozen pattern, **Economy** for a simpler animated gradient, and **Speed 0** for stationary geometry that still reacts to input. Still retains the shader draw when Godot redraws the panel. Disable the layer to remove the draw. For reduced motion also turn off the original effect style’s `motion_enabled` and stop any time source in your own shader.

The base glass remains responsible for diffusion, rim, tint and backdrop capture. The built-in overlay uses no screen texture. Each enabled layer adds covered pixels. A single preview, a shared material on dozens of surfaces, and a frozen thumbnail grid have different costs on the [tested tablet](release_readiness.md).
