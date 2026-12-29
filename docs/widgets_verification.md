# Historical widget-showcase verification (56-check pass)

## Milestone contract

This page records the earlier widget candidate. The [current restyle verification](progress_theme_verification.md) covers the53-file source and76-check pass. Its images and manifest are separate.

One material preview replaces the redundant comparison in the new entry scene. The freed area demonstrates actual buttons, a custom checkbox and a real vertical scrollbar. Common material controls, including tint, reach the displayed assigned surfaces. Explicit complete local overrides demonstrate a nested widget-only warning without altering its parent. Inspector and code APIs use the same exported Resources. Existing dropdown/hex/numeric-field styles and live update semantics are retained. No unrelated container redesign or publication is included.

## Qualification of the earlier widget pass

Source is implemented in an isolated E: candidate; the preceding corner review and main repository are preserved. **174 headless checks pass**: 53 original, 34 effects, 22 sidebar, 25 corner/tint and 40 new widget checks. New checks cover functional button actions, checkbox-enabled actions, actual scroll content position, viewport-proportional thumb, content growth, native-range synchronization, keyboard input through the owned Viewport, shared/local propagation, deep local copies, unbind/rebind cleanup, film-value sanitization and Inspector-saved Resources.

The native capture fixture passes the engine parser check. It exercised pointer clicks, thumb dragging, wheel scrolling, keyboard Home/End, visible focus, native tint slider input, shared shader switches, nested local warnings, numeric Enter, hex validation and sidebar collapse/reopen. The corrected native pass completed with **56 checks, zero failures and six captures**. Actual pointer, keyboard and rendering criteria below are verified on this engine; human appearance acceptance remains pending.

The installed Godot is 4.8.dev6.mono.official.8898c2b3d on Windows. Headless editor import populated its caches then encountered the previously observed Mono finalizer shutdown crash; all runtime regression processes exited cleanly. Native Compatibility rendering is qualified for this focused slice on Intel Iris Plus Graphics / OpenGL 3.3 driver 31.0.101.2145. Other engines/renderers/devices and a target performance budget are not claimed.

## Evidence and ownership

This is an implementer-owned verification pass, not a separate QA worker's assessment. Logs and source checks accompany the local review. Older screenshot/verification records in this copied project retain their older build identities; they do not prove this new showcase. The candidate has no hidden server, background review instance or owned port. It does not mutate user-open demos, game projects, the staged licensing diff or remote repository.

The bounded native capture, pixel inspection and interaction retest are complete. Human appearance acceptance remains separate from automated qualification. See [widget setup](widgets.md) and [API](api.md).

## Native test and retest

The first native fixture passed its earlier button/checkbox/scroll checks, then failed 14 later input checks. Diagnosis reproduced the same behavior headless: the synthetic wheel event lacked its release and left Viewport mouse routing captured. Adding the matching release made the exact headless sequence pass its 44 interaction checks. No production/widget code change was required. The compact failed-run [checks](provenance/widget-failed-run-01/widgets_native_checks.json) and [safety receipt](provenance/widget-failed-run-01/widgets_review_safety.json) are retained here. The historical staging script, raw logs and PNGs are excluded from the canonical evidence set; this failed fixture is not the corrected pass.

The corrected native pass verifies Activate and Reset through actual pointer events, checkbox-controlled disabled actions, focused Enter activation, thumb dragging that moves content, wheel sync, Home/End, proportional thumb sizing, a native tint-slider click, shared tint and shader propagation, nested warning material isolation, host energy-data changes, numeric Enter semantics, hex validation and sidebar collapse/reopen. All events are injected only into the owned hidden Godot Viewport, with no OS input.

The range in this fixture is 0–706 with a 216 px page. Thumb proportion is **216/706 = 30.5949%**. Track and thumb are translucent separate glass surfaces, use the same shared material, and preserve native drag geometry.

The hidden process exited cleanly after six captures with zero diagnostics. Foreground monitoring recorded 645 observations, zero owned foreground observations, and the same foreground PID before/after. The resource window is released. Captured FPS numbers are startup/test averages from a capped process, not a target performance budget.

## Historical visual evidence

![Default one-panel material preview, functional widgets and common material controls.](assets/screenshots/widgets56/widgets_default.webp)

![Focused Activate button and the actual native focus outline.](assets/screenshots/widgets56/widgets_button_focus.webp)

![Loadout content after actual thumb dragging, with a viewport-proportional glass thumb.](assets/screenshots/widgets56/widgets_scrolled.webp)

![Shared tint and edge glow apply across preview, widget hosts, buttons, checkbox, scrollbar and material sidebar.](assets/screenshots/widgets56/widgets_shared_material.webp)

![Only the nested warning button changes to orange while its parent retains the shared blue material.](assets/screenshots/widgets56/widgets_local_warning.webp)

![The material sidebar collapsed to its lit reopen rail; the showcase remains visible.](assets/screenshots/widgets56/widgets_collapsed.webp)

The [historical capture manifest](assets/widgets_capture_manifest.json) retains the earlier original PNG hashes and the actual lossy VP8 WebP hashes. Images here were restored from that preserved earlier review and match those hashes; they are not the newer restyle images. The fixtures freeze scene/material motion for comparable stills; controls labeled Animate material and Move background show the interactive scene's enabled starting states, while the fixture temporarily freezes their implementation. The interactive launcher resumes normal motion. In this earlier pass, the local button and sidebar toggle used 0.17 cycle speed, 0.31 brightness, purple #B9A0F7 / emerald #087F5B and frost off.

The saved Inspector example is loaded/instantiated and its exported shared/local properties and Resource references are checked. Editing those properties through a visible editor has not been manually exercised. No separate QA worker or human visual acceptance is claimed. No new engine/device coverage or broad container library is implied.
