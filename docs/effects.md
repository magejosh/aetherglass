# Edge light and drifting frost

[Overview](../README.md) · [Setup](getting_started.md) · [API](api.md) · [Rendered checks](effects_verification.md)

## Light a control on hover or focus

In [Widget Showcase](../demo/showcase/showcase.tscn), hover **Activate**, move focus with Tab and hold the button. The controller distributes cyan `#75D9ED`, lavender `#B9A0F7` and amber `#F3BC83` at powers 1, 0.8 and 0.65. A press brightens the active edge by 40%. A shared material does not spread focus to neighboring controls.

Enable **Edge Light Enabled** and **Edge On Interaction** on the effect resource. Use **Palette Mode → Simultaneous** for directional accents. For a standalone effect or material panel, set **Interaction Target** to a Control that receives mouse input or keyboard focus. The target can be the panel itself. Leave the interaction option off when a host event controls the whole warning, such as low health. Existing effects keep that behavior. Both modes need live glass.

## Try the moving-background example

Open `demo/light_study/demo.tscn` and run the current scene (F6). The example fits inside the current viewport; 1280 × 800 gives the controls their native design size. The upper card uses ordinary AetherglassPanel glass. The lower card uses AetherglassEffectPanel. The background moves behind both; labels, gauges and card bounds stay stationary.

Both effects start **off**. Enable **Edge light** and choose **Single hex color**, **Smooth palette cycle**, or **All colors at once**. The three hex rows accept `#RRGGBB`; each intensity control presents a common 0–1 range and allows greater values. Invalid input keeps its previous valid color and reports every invalid row.

![Single cyan edge light spreading inward from the rounded panel edge, with the original glass above for comparison.](assets/screenshots/edge_light_single.webp)

Enable **Frost drift** separately. Its default `0.035` varies the existing blur by 3.5%, using a smooth field rather than moving the panel or its children. The demo track now reaches `1.0` (100%) for an exaggerated comparison, while the default remains `0.035` (3.5%). Higher finite values are also available through the Resource/API and controls' allowed-greater behavior; choose the strength that suits your game. Disable **Animate** to freeze material phase; re-enable it to continue. **Move background** independently pauses the scenery.

![Current glass-sidebar controls showing cycling edge light and 100 percent frost variation.](assets/screenshots/light_study.webp)

*The current sidebar capture uses cycling light and an intentionally strong 100% frost value. It is one rendered frame; run the scene to choose your preferred motion and strength.*

## Quality tiers and observed performance

Treat **Frost Drift** as a quality-tier option: recommend **off for low/budget presets**, and **on for high/ultra presets where target-device performance permits**. Hosts can disable it with `frost_drift_enabled = false`; freezing animation alone is not the quality-tier off setting. These are integration recommendations, not changes to the library's runtime defaults.

In the owner's **2026-10-06 Microsoft Surface Pro playtest of the canonical showcase**, average FPS was approximately **60 with Frost Drift off and 50 with it on**. The owner reported this drop across the other settings they tried and accepted the visual result and behavior. This is a user-reported observation from that device and scene, not an automated benchmark or a universal cost estimate; no Surface Pro model or controlled timing protocol was supplied.

**Edge Light showed no consistent measurable FPS impact in that playtest**. The owner mentioned a possible change of around one FPS, within observed variation. Other tested controls likewise showed no apparent impact there. This does not establish zero cost on other devices or scenes. Profile your target hardware, UI coverage and frame budget before selecting a preset. The [human acceptance record](progress_theme_verification.md#human-showcase-acceptance-2026-10-06) is separate from automated checks.

## Add the effects to your UI

Keep the existing shared backdrop and default Theme setup. Add a PanelContainer and attach `res://addons/aetherglass/glass/effect_panel.gd` instead of the ordinary panel script. Assign its **Glass Style** as before. Create an **AetherglassEffectStyle** Resource in **Effects**, save it outside the add-on, and opt into the effects you need. Null Effects or both flags off selects the base glass shader.

```gdscript
func configure_effects(panel: AetherglassEffectPanel, reduced_motion: bool) -> void:
    var effects := AetherglassEffectStyle.new()
    effects.edge_light_enabled = true
    effects.frost_drift_enabled = true
    effects.palette_mode = AetherglassEffectStyle.PaletteMode.SIMULTANEOUS
    effects.palette = PackedColorArray([Color("75D9ED"), Color("B9A0F7"), Color("F3BC83")])
    effects.intensities = PackedFloat32Array([1.0, 0.8, 0.65])
    effects.motion_enabled = not reduced_motion
    panel.effects = effects
```

The host supplies its accessibility preference explicitly. `motion_enabled = false` freezes the current effect phase; it does not disable static light or pause your game's background. You can independently disable frost drift or palette cycling when desired. No global setting is assumed.

## Edit and share resources deliberately

Each property setter emits `Resource.changed`, so attached panels refresh immediately even when animation is stopped. Duplicate a shared effect Resource before independent edits. Packed arrays require reassignment after element edits:

```gdscript
var colors := panel.effects.palette.duplicate()
colors[0] = Color("112233")
panel.effects.palette = colors
```

The palette retains at most eight colors because the shader declares eight uniform slots. Empty palettes use white; missing intensities use 1. Inputs are sanitized to finite, nonnegative values; the new visual strength/speed APIs have no enforced aesthetic upper ceiling. SINGLE uses the first color, CYCLE smoothly interpolates adjacent colors and intensities, and SIMULTANEOUS combines directionally weighted colors around the rounded edge. Alpha is not used for palette colors. See the [API table](api.md) for every setting.

## Rendering limits

Effects apply to live-backdrop glass. Flat mode keeps the original tint/rim shader. Drift modifies blur spacing and mip LOD; it stops when diffusion is off, frosting is zero or a solid backing blocks the scene. The optional shader uses 25 screen samples at normal spacing, one mip sample at zero spacing, or one sharp sample when diffusion is off. It adds fragment math, not another capture or render target.

Static configuration is uploaded on changes; animated panels update time and, for cycling light, the interpolated palette. Disabled, flat, static, hidden, or motion-paused effects do not poll each frame. Background motion in this demo is separate scene code and redraws independently. Profile the additional shader work, panel coverage, palette size, and overdraw on your target hardware. This is a stylized edge-light/frost effect, not a physical fluid simulation.

## Material controls and other reuse

The demo now uses the [reusable right-collapsing sidebar](sidebar.md), backed by the original AetherglassPanel. Collapse retains every control and its value. The corner FPS counter is demo-only. The existing cycle-speed slider controls `cycle_speed`; no second speed API is added. For independent shader use instead of a panel, follow the [standalone guide](shaders.md).

## See frost motion clearly

Turn **Move background** off and **Edge light** off. Turn **Frost drift** and **Animate** on, then raise Frost variation and Frost drift speed temporarily. This isolates material motion from scene motion and glow. The gentle starting variation remains 3.5%; the 0–100% slider is available for deliberately strong comparisons. Return to your preferred values afterward.

The horizontal bars inside both comparison panels are ordinary, noninteractive ProgressBars fixed at 72/100. They demonstrate that child UI remains sharp; they do not scroll or adjust the shader.

## Independent window tint

Each comparison heading has a color picker and live strength slider. Reference and effect panels have separate AetherglassStyle Resources, so either can be tinted independently. Both start at **0% strength**, retaining their existing neutral appearance. Color selection at zero strength changes no glass pixels. This does not change opacity, blur, drift or edge-light settings.

The demo treats tint as attenuating colored film: `style.tint = neutral_tint * Color.WHITE.lerp(film_color, strength)`. This reuses the existing multiplicative `AetherglassStyle.tint` API; it preserves blurred scene detail and does not add emission or another shader. A dark or saturated film can darken the scene, including at full strength; tint does not illuminate a black backdrop. Keep each host's original neutral tint to restore it exactly at zero. The initial selectable film color #73B3E6 is a review choice; initial strength is zero.

```gdscript
# Both panel styles are separate Resources; neutral stores the original tint.
var neutral: Color = panel.glass_style.tint
panel.glass_style.tint = neutral * Color.WHITE.lerp(film_color, strength)
```
