# Visualizer Studio and game signals

[Portable setup and host script](../addons/aetherglass/README.md#add-an-effect-without-replacing-the-glass) · [Inspector API](api.md#reactive-materials) · [Raw shader](shaders.md#procedural-overlay) · [Measurements](release_readiness.md)

Press **F5**, then choose **Visualizer Studio** at the top of **Widget Showcase**. Hover over a setting name, value or control for help. The three workspaces retain your edits while the project is open. Studio stops animating and rendering thumbnails while hidden.

Choose **Designer Workbench** to try your material on a layout. Select a component there and choose **Use Studio look**. The copy keeps your glass, base, custom shader and ordered layers. It has its own input, so a Workbench edit leaves Studio untouched.

To run Studio on its own, open [gallery.tscn](../demo/visualizers/gallery.tscn) and press **F6**. Either navigation button opens the full showcase. **Designer Workbench** also carries over the current material. Save any other variants before leaving this standalone session. The gallery lives in the source project. Everything a game needs to draw its materials is in the portable add-on.

![The quiet mix with layer 2 selected, all three intensities and the Restore previous button.](assets/screenshots/quiet_glass.webp)

## Compare and save

1. Select **Originals**, **Signals** or **Worlds** for 15 patterns per page. Switching pages browses the library without changing the preview. Click a tile to apply it to the selected layer. **Panel** and **Fill bar** use the same material. **Pattern on** mutes the selected layer. The tiles show reference looks so you can still find a muted or very faint pattern. Selecting a tile recalls its last edit.
2. **Simulated** drives the patterns automatically. The bar sweeps between 12% and 95%. **Manual** holds the input steady. **Preview fill** appears only for a bar or the **Game overlay** meter. It controls the actual value and supplies one normalized input to all three channels. **Pause** stops animation and simulation. **Animate tiles** runs live samples on the visible page, progressively replacing the rendered reference sheet. **Freeze tiles** restores the reference sheet. Neither control changes the large preview.
3. Under **Pattern**, edit the three colors, intensity, speed, scale and sensitivity. Lower **Aspect** to stretch a circular motif across a bar. **Auto** means this pattern or its Economy fallback already follows the panel shape. **Respond to** selects the input channels. Try **Events only**, then click the large preview or focus it and press **Space** to send a pulse. In a game, call [`pulse()`](#share-input-across-looks) on the shared input. **Still** suspends motion and incoming signals for this layer.
4. **Base & glass** sets the backing color and transparency. Turn **Pattern** off briefly and try **Base opacity** at 45%. Move **Frosting** from 0% to 100% to diffuse the scenery while the foreground stays sharp. At 100% base opacity the scene is fully covered. Try Starfield over `#0BBB67` with **Edge light** and drag **Preview fill** to check the endpoint.
5. Under **Glass**, adjust tint, rim, corners, edge light and frost motion. Turning off **Live glass** disables frosting and selects a flat tint without scene sampling. Tint, base and glass carry across tiles. **Reset** on Pattern restores the selected preset while preserving the layer’s blend and gradient. On Glass it restores the base, tint, frost and lighting. On Layers it resets the blend, gradient and shared limit. Older presets retain their overlay opacity, which remains editable under **Glass Style → Opacity** in the Inspector.
6. Give the variant a name. **Save** writes the selected `AetherglassVisualizer`. Enable **+ Glass** to save an `AetherglassMaterial` with the base, glass style, tint, effects, ordered layers and limit. Adding a layer turns this option on. The value, driver, clock and demo overlay stay out of the saved file.

**Load saved preset** restores a variant to the matching tile. Select it again to discard subsequent edits. **Open folder** shows `user://aetherglass_visualizers/ag_<name>.tres`. Reusing a name appends a number. Copy a full material into a project with the add-on installed, then drag it into **Fill Material** on a progress bar, slider or capacity gauge, or **Shared Material** on a material panel. Drop a pattern-only preset into the material’s **Visualizer** slot.

![Starfield on a 78% fill with an opaque green backing, full frosting and Edge light.](assets/screenshots/material_fill.webp)

For editor work, open [gallery.tscn](../demo/visualizers/gallery.tscn). The **Frame → Stage → Preview → Shared Material** resource supplies the starting glass and solid base. **Frame → Editor → InspectorGlass → Shared Material** styles the settings panel independently. Use **Frame → Editor → Inputs → PreviewFill → Value** for the starting manual fraction. The **VisualizerStudio** root exposes **Starting Pattern**, **Preset Overrides**, **Quiet Glass**, **Game Shader** and **Warning Light**. A saved visualizer in Preset Overrides supplies that pattern’s starting look. The [tile scene](../demo/visualizers/tile.tscn) defines the repeated preview layout. The [meter scene](widgets.md#material-fills) shows four independent materials and button-driven updates.

## Mix patterns

Choose **Layers → Load quiet mix** to compare your work with [the installed material](../addons/aetherglass/examples/quiet_glass.tres). It uses live glass with no backing, Flowing Noise at 7%, Voronoi at 3% and Liquid Interference at 2%. The caption gives each pattern’s current strength. Layer 2 opens for editing. **Restore previous** returns to your earlier material, layer and library page.

Hover or focus the preview for three directional edge colors. Turn **Glass → Frost drift** off to isolate the moving gradient. **Variation** controls unevenness across the glass. Raise it above zero, then adjust **Frost speed** to move the blur independently. These settings need live glass, nonzero frosting and some visible scenery. Turn off **Game overlay** to edit them.

1. Start with one pattern. **Layers → Add layer with** adds a second light using the blend you choose. **+ Layer** on the preview adds a second or third light with Screen blending. Select **1**, **2** or **3** to edit that layer. Choosing another tile replaces only that pattern, preserving its blend and gradient. **Pattern** edits colors, speed, mapping and sensitivity.
2. Use **Move back** to draw the selected layer closer to the glass. **Move forward** draws it later. **Remove** drops it. Layer 1 supplies the initial light. **Blend 2 over 1** always edits layer 2. If you start on the base, choosing a mode selects layer 2 so its intensity and gradient are ready to edit. On layer 3, **Blend 3 over 1 + 2** combines the last light with the first pair. The game and backing remain visible beneath the lights.

   | Blend | Effect |
   |---|---|
   | Add | Sum the emitted light. Useful for sparks and fine highlights. |
   | Normal | Fade earlier patterns under the selected pattern’s local strength. |
   | Screen | Brighten while leaving less room for extra light in bright areas. |
   | Multiply | Filter overlapping light through the new color. The scene underneath remains visible. |

3. Choose **Linear**, **Radial** or **Drift** for an uneven fade. **Depth** sets the maximum attenuation. **Direction** rotates Linear and Drift. Drift follows the layer’s speed and stops in Still mode. **Uniform** applies the same intensity everywhere.
4. **Light limit** caps the sum of enabled intensities in a stack. At 60% and 30% with a 45% limit, the layers contribute weights of 30% and 15%. Peaks are also limited. A gradient can reduce light further. The limit stays in effect if you mute a layer. Removing all but one restores its full single-pattern range.
5. Choose **+ Glass → Save** for the entire material. In another project with the add-on, drop the saved file into **Shared Material** or **Fill Material**. In the Inspector, **Visualizer** is first, followed by **Overlays** in array order. Expand an entry’s **Compositing** group to change the blend or gradient. Use [`set_visualizers()`](api.md#aetherglassmaterial) for a runtime reorder.

For a gameplay background, try the following starting intensities under text. The slider still spans 0–100% for every pattern.

| Pattern | Subtle range |
|---|---|
| Voronoi, Liquid Interference | 1–4% |
| Tessellation, Flowing Noise | 4–11% |
| Plasma Field | 2–5% |

## Try a real game event

Select **Panel → Manual → Game overlay**. Move **Preview fill** below 35% and back up. A segmented health meter follows the value and the edge lights up below the threshold. Switch to **Fill bar** for a single native endpoint with the same warning. Game overlay temporarily uses live glass and the demo warning style. Turning it off restores your previous lighting, live or flat glass, and any custom shader. The demo overlay stays out of saved materials and Workbench copies.

![The host shader shows 17 percent Health over Plasma Globe. A stock warm edge light indicates the low value.](assets/screenshots/material_warning.webp)

Inspect [the gallery’s health signal](../demo/visualizers/gallery.gd) and [the host shader](../demo/visualizers/charge.gdshader). The shader lives entirely outside the add-on. See the [copyable shader and signal example](../addons/aetherglass/README.md#plug-in-your-own-shader) for a smaller integration. You can [bind any supported stock setting](../addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) without enabling a visualizer.

## Choose a pattern

An **algorithm** defines the geometry and motion. A **preset** supplies editable parameters for that algorithm. Pick a preset with `AetherglassVisualizer.preset(AetherglassVisualizer.Pattern.TESLA_COIL)`. Assigning `pattern` directly keeps the current parameters. These IDs match the standalone shader’s integer `algorithm`. Existing materials retain their IDs. For the exact enum name, uppercase the pattern name and replace spaces with underscores. For example, **Pulse Trace** is `AetherglassVisualizer.Pattern.PULSE_TRACE`.

[Originals](#originals) · [Signals](#signals) · [Worlds](#worlds)

### Originals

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

### Signals

**Hex Shield** is layer 2 in this example. It adds facets to a 74% fill over Tesla Coil. A third light, Rain, uses Multiply. Use the numbered buttons to select each light and **Pattern on** to mute it for comparison.

![The Signals page with a three-layer manual meter and the Hex Shield controls.](assets/screenshots/signals.webp)

| ID | Pattern | Starting preset | What moves |
|---:|---|---|---|
| 15 | Equalizer | Peak hold | Twelve columns of illuminated segments with peaks, one column per frequency bin |
| 16 | Pulse Trace | Vital signs | A sweeping vital-sign trace with a bright moving head |
| 17 | Vectorscope | Phase portrait | Two oscillators draw a rotating, changing Lissajous figure |
| 18 | Radar | Long watch | A rotating sweep reveals fading contacts and range rings |
| 19 | Data Rain | Cipherfall | Columns of dot-matrix glyphs fall at independent rates |
| 20 | Circuit Board | Copper paths | Packets follow angled traces between contact pads |
| 21 | Light Chase | Afterburner | Bands of luminous chevrons move along a bar |
| 22 | Hex Shield | Ion mesh | Light spreads across the beveled edges of a honeycomb field |
| 23 | Twin Helix | Double strand | Revolving strands cross over a ladder of connecting rungs |
| 24 | Orrery | Celestial clock | Four satellites follow inclined elliptical orbits |
| 25 | Clockwork | Escapement | Three coupled gears turn at different speeds |
| 26 | Moire | Silk screen | Two offset gratings produce shifting interference bands |
| 27 | Neon Horizon | Midnight drive | A perspective grid races toward a striped sun |
| 28 | Laser Fan | Centre stage | A pair of spotlights fans out through haze |
| 29 | Iris Shutter | Through the lens | Nine rotating blades change the opening of an iris |

### Worlds

Use **Animate tiles** to compare motion without changing the selected material. The large preview here shows **Julia Reef**. Try **Surf** or **Dunes** for a wider silhouette.

![Julia Reef on a panel with the Worlds page animating.](assets/screenshots/worlds.webp)

| ID | Pattern | Starting preset | What moves |
|---:|---|---|---|
| 30 | Comet Trails | Meteor shower | Bright heads pull tapered tails across a night sky |
| 31 | Solar Corona | Totality | Flaring rays and a moving bead surround a dark solar disk |
| 32 | Ringworld | Amber giant | A banded planet turns inside tilted rings that cross in front and behind |
| 33 | Flame | Phoenix | Hot plumes curl upward from the bottom edge |
| 34 | Surf | Whitewater | Four layers of rolling crests carry moving foam |
| 35 | Rain | Rain on glass | Sliding drops leave beads of water behind |
| 36 | Ice Crystal | First frost | A sixfold branching crystal catches a traveling glint |
| 37 | Dunes | Saffron wind | Overlapping ridges shift at different speeds in raking light |
| 38 | Contours | Relief map | Elevation lines drift across a continuously changing height field |
| 39 | Wild Grass | Firefly meadow | Slender blades bend in gusts under scattered points of light |
| 40 | Blossom | Lotus dawn | Three rings of petals open and rotate around a golden center |
| 41 | Peacock | Silk plumage | Overlapping fans of feathers carry expanding eye markings |
| 42 | Nautilus | Pearl chambers | Curved partitions divide a logarithmic shell into chambers |
| 43 | Jellyfish | Midnight bloom | A pulsating bell trails seven independently waving tendrils |
| 44 | Julia Reef | Fractal garden | A changing complex quadratic produces a branching reef with bright filaments |

Waveform and Pulse Trace synthesize traces from amplitudes. Circular Spectrum and Equalizer also use individual analysis bins in All mode. All 45 effects work with ordinary game values and no audio.

For a long, narrow fill, try Light Chase, Pulse Trace, Hex Shield, Circuit Board, Surf, Liquid Interference, Aurora, Voronoi, Flowing Noise, Waveform, Starfield, Lava Lamp or Tesla Coil. Plasma Globe, Circular Spectrum, Vortex, Kaleidoscope and Radial Pulse emphasize the center. Let the base carry the endpoint or use those motifs on a broader panel. A circular motif still follows the rectangular widget geometry.

## Create a visualizer

- **New preset** — Choose a built-in look, edit its parameters and save a variant. In the Inspector, use **Visualizer → New AetherglassVisualizer** or load a saved `.tres`. Set **Pattern** to change only the algorithm. A new preset needs no new ID.
- **New algorithm** — Put your own CanvasItem shader in your game. Assign its ShaderMaterial to **Custom Effect**. Leave **Visualizer** and **Overlays** empty to use the custom shader alone, or keep the built-in layers beneath it. Name your uniforms, keep your geometry in bounds and multiply by `COLOR.a`. Use the [working example](../addons/aetherglass/README.md#plug-in-your-own-shader) for a signal-driven strip or the [demo shader](../demo/visualizers/charge.gdshader) for segments. Supply your own time or signal uniforms. A custom shader does not register another Studio tile.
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

Start with glass alone and add [faint patterns](#mix-patterns) only where they help. Use a numeric label or icon for critical state. Pick **Still** for a frozen pattern, **Economy** for a simpler animated gradient, and **Speed 0** for stationary geometry that still reacts to input. Still retains the shader draw when Godot redraws the panel. Disabling a layer skips its algorithm and input updates. Disabling every layer removes the procedural draw. For reduced motion also turn off the original effect style’s `motion_enabled` and stop any time source in your own shader.

The base glass remains responsible for diffusion, rim, tint and backdrop capture. The built-in overlay uses no screen texture. Up to three patterns share one rounded draw. Extra active algorithms increase per-pixel work. Studio prepares the whole library at launch so browsing does not switch shader programs. In a game, the first use of a pattern group or a particular combination of groups can pause for shader compilation. Changing uniforms, moving a layer within a stack or selecting a different algorithm in the same group reuses the compiled program. A single preview, a shared material on dozens of surfaces, and a frozen thumbnail grid have different costs on the [tested tablet](release_readiness.md).
