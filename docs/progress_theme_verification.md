# Translucent progress-theme review

The existing user-open widget showcase is preserved. This separate candidate began with the capacity ProgressBar theme and now includes the bounded checkbox/slider restyle described below. It adds no shader or screen capture. Godot owns the actual checkbox and slider interaction behavior.

The defaults use rounded translucent tinted track/fill resources instead of opaque white. Hosts can replace `gauge_background` and `gauge_fill` under Theme type `AetherglassCapacity`, on the widget or an ancestor, including with other StyleBox types. Alpha, color, border and corner radius are design choices in the Theme, not enforced runtime aesthetics. Readable amount data, actual proportions, clamping and warnings remain unchanged.

The original 53 regression checks and 11 focused theme checks are run headless. Focused coverage verifies real ProgressBar values, translucent defaults, custom Theme track/fill replacement, live StyleBox edits, default restoration and invalid/over-capacity behavior. The later native restyle run completed 76 checks and 8 captures, as recorded below. The owner later accepted the canonical showcase on 2026-10-06; that human review is recorded separately below, and earlier screenshot records are explicitly historical.

The script-class registry and unchanged SVG imports are reused from the preceding qualified project for the headless checks. No editor or GPU renderer was used for that headless phase. The later native capture ran one bounded hidden engine process and exited cleanly. The prepared Theme example is documented in [widgets](widgets.md#capacity-and-energy-gauge-theme).

## Expanded restyle scope

The same isolated pass now replaces every material-sidebar checkbox with AetherglassCheckBox and all six sliders with AetherglassSlider. Native dropdown/text/numeric-field styling is retained. The slider extends HSlider with actual translucent glass track, value fill and thumb, the common shared/local material API, and configurable Theme color/opacity/height values. Native white skins/icons are transparent; the visual layers are mouse-ignoring. The checkbox uses a tinted procedural checkmark, compact padding and disabled-state dimming. The existing shader files are unchanged.

Additional headless results: 40 widget regressions and 25 slider/control/theme checks pass. The caret's previous 0.31 brightness is below the requested 0.42 minimum; current showcase caret brightness is now 0.42 only, with cycle speed 0.17 preserved. Global brightness remains 0.28 and the local warning's normal brightness remains 0.31.

The later bounded native restyle run produced eight captures, including focused and disabled material sliders, alongside the real pointer/scroll/material scenario. Its 76 checks passed. That run is complete, and no owned renderer or server remains running.

The first Theme-focused test failed three custom override/live-resource checks. The named gauge styles now resolve explicitly through the nearest assigned host Theme, with local Control style overrides honored, instead of relying on generic theme-type lookup. The repeat passes all 11 checks. That correction fixed Theme override behavior and was then exercised in the native restyle pass. The owner later accepted the canonical showcase on 2026-10-06; see the separate human review below.

## Native restyle result

The coordinated native Compatibility pass completed with **76 checks, zero failures and eight captures**. It exercised actual thumb dragging, real scrolling, pointer buttons/custom checkboxes, native tint input, live shared effects, nested local overrides, keyboard focus/Home/step, disabled slider behavior and caret-only brightness 0.42. Slider drag forwards the real value to the frost Resource; native disabled keyboard input preserves it. Screenshots show the translucent energy theme, custom sidebar checkboxes and tinted glass slider surfaces. The installed driver is Intel Iris Plus Graphics / OpenGL 3.3 Build 31.0.101.2145.

The hidden process exited cleanly with no diagnostics, 1,070 foreground observations, zero owned foreground observations and the same foreground PID before/after. The GPU window is released; no renderer/server remains owned by this task. The actual capture pixels were inspected after the native checks; the owner later accepted the canonical showcase on 2026-10-06, as recorded separately below. Historical widget records above and elsewhere belong to earlier candidates.

![Current showcase with translucent themed energy progress and glass sidebar controls.](assets/screenshots/restyle_widgets_default.webp)

![Focused glass material slider after real thumb drag and keyboard edits.](assets/screenshots/restyle_slider_focus.webp)

![Disabled slider retains a dimmed tinted thumb and ignores edits.](assets/screenshots/restyle_slider_disabled.webp)

The [current restyle manifest](assets/restyle_capture_manifest.json) binds all eight screenshots to their actual PNG/WebP hashes, dimensions, lossy VP8 encoding, unchanged capture fixture and 76-check safety/log records. The 53-file add-on identity is:

```text
0480b0d52d0a76f7e072313abf7f9f7d08370bf90a761365488821948db37c7c
```
 The separate [historical widget record](widgets_verification.md) retains its 56-check images under distinct filenames.

## Human showcase acceptance (2026-10-06)

The owner played the canonical showcase in `E:\GameDev\Aetherglass` on a **Microsoft Surface Pro** and approved its appearance and behavior as within expected parameters. This is human acceptance of that showcase, separate from the 76 automated native checks and earlier headless results; no new automated or controlled performance run was performed for this record.

The owner reported approximately **60 FPS average with Frost Drift off, versus around 50 FPS average with it on**, across the other settings they tried. Edge Light had no consistent measurable impact; a possible change of around one FPS was within variation. These are device- and scene-specific user observations, not universal benchmarks. The owner found the Frost Drift cost acceptable and requested the [low/budget versus high/ultra quality-tier guidance](effects.md#quality-tiers-and-observed-performance). Runtime defaults are unchanged.
