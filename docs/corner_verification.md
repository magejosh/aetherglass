# Corner-seam correction review

The coordinated native capture completed with 31 checks and zero failures. This is a separate candidate; the open sidebar review is preserved.

## Diagnosis and bounded change

The optional edge glow uses an exponential of the exact nearest-edge signed distance. Its derivative switches at the equal-distance bisector from each corner. That creates a straight 45-degree crease, which becomes clearer with higher glow brightness. The user confirmed that switching edge light off removes it.

The candidate smooths only that interior nearest-side switch over a local band proportional to edge spread. The exact rounded distance still controls silhouette, alpha, shadow and the original rim. The immediate boundary and regions outside the small bisector band are unchanged. The accepted frost field, default variation 3.5%, full 0–100% slider, sample count, shared backdrop capture, and animation API are unchanged.

Mathematical probes at 42, 55, 70 and 85 pixels inward reduce cross-bisector second differences by roughly 90%; these probes explain the mechanism but are not a substitute for native rendering. Matched single/multi-palette, edge-off/on, default/high brightness and default/high frost fixtures are prepared for native verification.

## Toggle layer

The demo's Button now draws a separate AetherglassEffectPanel behind its arrow, with edge light only, smooth purple/deep-emerald cycling, cycle speed 0.17 and brightness 0.31. Chosen colors are #B9A0F7 and #087F5B. The normal stock-gray fill is transparent; hover/press wash and keyboard focus outline remain. Shared screen capture is reused; no second capture or new animation API is introduced. The host can assign the optional `toggle_effects` Resource; reusable sidebars default to null.

## Existing qualification

Godot 4.8.dev6.mono.official.8898c2b3d, Windows Compatibility renderer. Original regression, effects, sidebar and new toggle checks run headless. The shader compiled cleanly in native Compatibility rendering. Matched images reproduce the original sharp crease and show its softened falloff afterward. Human visual acceptance remains pending.

The earlier [sidebar verification](review_verification.md) covers its earlier review, not this modified candidate. The [current manifest](assets/corner_capture_manifest.json) records all ten captures, image hashes, metrics and foreground evidence.

## Window tint controls

The reference and effect comparison headings now have separate color pickers and live strength sliders. They use existing AetherglassStyle.tint, each starting at zero strength to preserve the neutral baseline. This is host-side configuration, not another shader. The demo holds each neutral tint and multiplies it by a white-to-film-color blend. Blur and edge-light settings remain independent. See the [effects guide](effects.md).

This candidate passed 53 original, 34 effects, 22 sidebar and 25 corner/toggle/tint headless checks. Its native capture also passed 31 checks. Human visual acceptance remains pending.

## Matched native evidence

![Matched before/after single and simultaneous glow at high brightness, showing a softened nearest-edge crease.](assets/screenshots/corner_glow_high.webp)

![The same matched comparison at default brightness; the surrounding edge glow remains.](assets/screenshots/corner_glow_default.webp)

At high brightness, accumulated cross-bisector second differences fall from 0.89935 to 0.12549 for a single palette (86.0% reduction), and from 0.81830 to 0.08889 for simultaneous colors (89.1% reduction). At default brightness the reductions are 78.6% and 92.1%. These metrics describe the sharp crease in this fixture; they do not promise every diagonal shading gradient disappears. The broader gradient belongs to the existing nearest-edge glow design.

All four edge-OFF single/multi/default/high-frost comparisons have **zero changed samples**. Tested boundary bands remain identical even with glow on. The actual demo's accepted 3.5% frost sample has **zero changed samples** with matched scene/material phases. The glow adds local arithmetic, with no extra screen taps, capture or render target.

![Expanded demo with separately configured edge-lit toggle and zero-strength tint controls.](assets/screenshots/corner_demo_toggle_normal.webp)

![Collapsed sidebar retains the lit toggle, focus outline and reopen arrow.](assets/screenshots/corner_demo_toggle_collapsed.webp)

![Independent reference and effect tints retain blurred scene detail and sharp child UI.](assets/screenshots/corner_demo_independent_tints.webp)

Owned-Viewport pointer injection confirms the decorative glass does not block the Button. Headless checks exercise Enter collapse/reopen, focus retention, requested 0.17/0.31 settings, existing smooth-cycle updates and tint Resource-to-material propagation. The toggle is frozen at purple only in the capture fixture; the interactive demo cycles normally.

The hidden process exited cleanly after ten captures with no diagnostics. Foreground monitoring sampled 1,242 times, recorded zero owned foreground observations, and retained the same foreground PID. No OS input was injected or user demos closed. The GPU window is released. FPS values in these frames are startup/capture averages, not performance qualification.

Run the manual launcher beside the review project, or open `demo/light_study/demo.tscn` with the qualified Godot version. No changes have been committed or pushed.
