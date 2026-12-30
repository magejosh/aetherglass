# Release readiness

## Designer Workbench · [Public alpha](https://github.com/magejosh/aetherglass/releases/tag/v0.1.0-rc.5) · 2026-12-30

The release tag [`v0.1.0-rc.5`](https://github.com/magejosh/aetherglass/tree/df0b796214532d8a21355f07380485b1ed9a04c7) points to the tested source `df0b796`. The developer kit is the original Workbench archive, with its build-time manifest and changelog. The add-on ZIP contains the same 80 files under `addons/aetherglass/` with no other project files. Compare either download to [SHA256SUMS.txt](https://github.com/magejosh/aetherglass/releases/download/v0.1.0-rc.5/SHA256SUMS.txt).

Identify this build by `feature_id: workbench-v1` in [components.json](../addons/aetherglass/components.json). The runtime version remains `0.1.0-rc.5`. The [installer](../INSTALL.md) explains which files to put in a game. The source [launcher](../Try_Aetherglass_Showcase.cmd) opens all three workspaces.

On Windows x64, standard Godot 4.8 stable (`6b1d9928d`) passed 346 focused headless checks across [Workbench](../tests/workbench_regression.gd), [effects](../tests/effects_regression.gd), [sliders](../tests/slider_skin_regression.gd), [widgets](../tests/widgets_regression.gd) and [progress bars](../tests/progress_theme_regression.gd). The [offline scene builder](workbench.md#build-without-an-open-window) created and reopened a water gauge and inserted it in another layout.

The Windows launcher ran with Compatibility OpenGL 3.3 on Intel Iris Plus. Pointer checks covered canvas movement and resizing, preview input, navigation, saved layouts and component reuse. An installed [skill](../skills/aetherglass/SKILL.md) queried the visible selection, edited one layer of a three-light mix and read back a manual edit to a different layer. The displayed shader and controls reflected the change. The live session also rejected an outdated revision and closed when leaving Workbench.

The [rendered package check](../tests/package_smoke.gd) passed 67 checks in a clean project. These included backing color at full frost, layer order, clipping, linked scrolling and warning priority. A second project loaded an exported meter and the complete relay with only the add-on installed. Both showed 36 pixels at 9% and 208 pixels at 52% on a 400-pixel track. The player reopened a label edited through Godot's Inspector. Both shipped Themes have stable resource IDs to keep the first scene save from rewriting add-on files.

These checks use simulated input and Dummy audio. They do not establish physical touch behavior, exported game performance or support for other operating systems or renderers.

## Studio 45 · Earlier build · 2026-12-29

The [Studio guide](visualizers.md) describes the current 45 patterns and three-layer editor. The [earlier single-layer view](assets/screenshots/material_studio.webp) shows the separate Frosting control before the library expanded. Both builds still report `0.1.0-rc.5`. Check the package hash when identifying a build.

On Windows with Godot 4.8 stable, the Studio 45 source passed 121 effects checks and 66 widget checks. The [showcase launcher](../Try_Aetherglass_Showcase.cmd) passed 31 pointer interaction checks. The isolated [package smoke test](../tests/package_smoke.gd) passed 50 checks in Compatibility OpenGL, including the 41 headless checks. With a common palette and fixed time, all 45 patterns produced distinct images and responded to a changed host input.

The tested `Studio45.zip` contained 74 payload files and a manifest. Its SHA-256 was `c5487c046b932af16f5e32d6264ab5fe0b901e4abcfd3e15a7e2ff10e1639748`. The manifest records the working tree before commit. Rebuilding from a commit changes the manifest and archive hash.

## 0.1.0-rc.5 · Liquid Horizon Ring · 2026-12-26

[Install and upgrade](../INSTALL.md) · [First meter in the ZIP](../addons/aetherglass/examples/first_meter.tscn) · [Studio controls](visualizers.md#compare-and-save) · [Layer API](api.md#aetherglassmaterial) · [Brand assets](../addons/aetherglass/icons/PROVENANCE.md#liquid-horizon-ring)

### Godot 4.8 stable

On 2026-12-28 UTC, the RC5 add-on from `7527e89` passed on Windows x64 with standard [Godot 4.8 stable](https://godotengine.org/download/archive/4.8-stable/) (`4.8.stable.official.6b1d9928d`). Both SHA-256 and SHA-512 matched the [official release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable). The graphics checks used Compatibility OpenGL 3.3 on Intel Iris Plus.

| Check | Result |
|---|---|
| Source import and seven headless suites | 315 passed |
| Isolated ZIP import and headless package smoke | 37 passed |
| Standard editor | Opened the packaged [first meter](../addons/aetherglass/examples/first_meter.tscn) without the demo project |
| [Rendered package smoke](../tests/package_smoke.gd) | 38 passed, including the 37 above and a pixel check for a shader that receives its code after assignment |
| Windows shortcut | Widget Showcase opened with the stable executable and exited successfully. Set `GODOT` to select a particular installation. |

The Godot 4.8 stable test archive had SHA-256 `84fc57c9a47b8691e64270ab75d26444ae86ce3fd8afe4f03fb8f5cd6d0ad302`. All 73 payload files matched the tested commit after Git line-ending normalization. Only the add-on README and generated manifest differed from the original RC5 ZIP. All runtime bytes matched that ZIP exactly.

The stable run used Dummy audio. It did not measure performance or qualify other platforms, renderers or exports. The timings and broader walkthrough below belong to the earlier 4.8.dev7 Mono run.

### Original RC5 package

The original `dist/aetherglass-addon-0.1.0-rc.5.zip` has 74 entries and 70,368 bytes. SHA-256 is `12d13b09f03239733c1646533517bb191680d557520858e9641ab41faea1af80`. The ZIP contains the add-on, runnable meter, offline instructions and manifest. Use [the source launcher](../Try_Aetherglass_Showcase.cmd) for the complete Showcase and Studio.

### Try the examples

Use the current source for these examples. The original RC5 package predates the separate **Frosting** control and the fix for glass covering the backing color.

- In **Visualizer Studio → Fill bar → Manual**, drag **Preview fill**. Try Starfield with a green base, **Live glass** and **Edge light**. Compare 45% and 100% **Base opacity** while changing **Frosting**. Enable **+ Glass** to save all layers.
- In **Widget Showcase → Game meters**, try taking two hits, casting, guarding and restoring.
- In the [editor guide](getting_started.md#open-a-complete-panel-and-bar), edit the example’s Shield and save a local variant. The Studio preview uses simulated or manual input. Games can still use [audio analysis](visualizers.md#optional-host-audio), [event pulses and named shader inputs](../addons/aetherglass/README.md#plug-in-your-own-shader).

### RC4 comparison on the tablet

Windows, Intel Iris Plus, OpenGL 3.3 Compatibility, Godot 4.8.dev7 Mono official c971f93e7. A was the hash-verified RC4 package with its matching demo resources. B was this working project. The order was ABBA followed by BAAB. These timings precede a final fix confined to host shaders that start empty. None of the timed views used that path.

| Headless operation, µs per edit | RC4 | RC5 |
|---|---:|---:|
| Shared brightness | 275.2 | 278.8 |
| Shared tint strength | 434.1 | 419.5 |
| Base opacity on one Studio material | — | 7.7 |

Headless figures measure resource and widget updates only. Each median covers 28 batches of 64 alternating assignments after warm-up. The shared showcase material had edge light and frost drift on. The base test changed opacity on an already active base, excluding initial allocation.

| Rendered view | Median GPU ms, RC4 → RC5 | Median frame ms | Frame p95 ms | Draws |
|---|---:|---:|---:|---:|
| Widget Showcase | 2.123 → 2.062 | 3.023 → 3.088 | 4.349 → 5.453 | 141 → 142 |
| Game meters | 2.097 → 2.086 | 2.990 → 2.915 | 4.061 → 4.104 | 170 → 171 |
| Studio, Tesla Coil and live grid | 1.193 → 1.147 | 2.519 → 2.699 | 3.482 → 4.683 | 178 → 179 |
| Studio, 65% Starfield bar | 1.684 → 1.586 | 3.010 → 2.917 | 3.921 → 3.753 | 189 → 183 |
| Same bar with opaque green base | — → 1.604 | — → 3.010 | — → 4.499 | — → 184 |

Four runs per version, each with 30 warm-up and 105 measured frames per view, VSync off and Dummy audio. Values are medians of run statistics. The 1280×800 showcase and 1280×816 Studio include the new header icon. GPU timing includes the live thumbnail viewport. Frame time is the interval between completed draws. The Starfield bar used 34% live glass, edge light and all 15 previews. Enabling the base added one draw and about 0.018 ms of median GPU time in that view. At zero, there is no base style, draw callback or extra surface.

Frame times varied with device load. The short runs had higher frame p95 for the default views. A second BAAB check measured 520 frames per view per run after 120 warm-up frames. Showcase p95 ranged from 3.754–4.508 ms on RC4 and 3.745–4.779 ms on RC5. Studio ranged from 3.509–4.298 ms on RC4 and 3.229–5.125 ms on RC5. One RC4 frame and zero RC5 frames exceeded 16.67 ms out of 2,080 per version. These are short device checks. They establish neither a general speedup nor a sustained frame-rate guarantee.

### Rendered and installation checks

- The release verifier passed 315 source assertions and 37 clean-install assertions. Running the package smoke test with rendering enabled passed 38, including the same 37. The extra check failed on the pre-fix ZIP when a host assigned an empty Shader and supplied its code later. Aetherglass now [reassigns the shader](https://github.com/godotengine/godot/blob/c971f93e7/scene/resources/material.cpp#L361-L386) once when the first code arrives. All ten tested assignment, replacement and sharing cases produced the expected color change.
- The installed [example](../addons/aetherglass/examples/first_meter.tscn) launched directly from the extracted ZIP. Its rendered image matched [the guide](assets/screenshots/first_meter.webp) byte for byte. The clean project passed 36 checks covering the copied code examples, custom shader, pulse, a shared driver on two panels, RC4 Voronoi preset, RC5 Starfield material, slider, progress and capacity fills. Another 65 checks covered the fill boundary, opacity, tint, mirrored layouts and vertical modes.
- The base draws on the existing glass canvas through its [draw signal](https://docs.godotengine.org/en/stable/classes/class_canvasitem.html#class-canvasitem-signal-draw). A fractional-edge test caught native antialiasing extending past the bar. The corrected inset passed 192 comparisons at six scales from 0.6× to 2.5× against the actually drawn glass rectangle, sampling rows around the edge and center.
- In the Godot editor, an isolated copy changed from green at 72% to red at 41%, 75% base and 15% glass. A separate player rendered those saved Inspector values. The original scene remained green.
- The rendered showcase walkthrough passed 81 checks including navigation, all 15 tiles, meter actions, manual input, the 12–95% sweep with patterns disabled, pause, duplicate preset names and material reload. At 1280×800, Energy, Game meters and the warning state matched RC4 pixel for pixel below the top 72 px. The striped background reached the bottom through resize, including both checks at 2404×1603.
- The Windows launcher logged the showcase load after 2.37 and 2.67 seconds on two warm runs. A one-time upgrade with both new imported icons absent took 29.73 seconds. These are launch-to-log intervals, including engine startup. The launcher skipped import on both warm runs.

### Commands and limits

Run from the repository root. The second command exercises the extra rendered smoke check. The package run used the same test script at `res://package_smoke.gd` in a temporary, imported ZIP consumer. The last command exercises the launcher's default choice with a bounded run.

```powershell
$godot = "C:\Godot\4.8-dev7-mono\Godot_v4.8-dev7_mono_win64\Godot_v4.8-dev7_mono_win64_console.exe"
python -B tools/verify_release.py --godot $godot --label horizon-rc5
& $godot --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --path . --resolution 960x640 --position 0,0 --disable-vsync --quit-after 150 --script res://tests/package_smoke.gd
.\Try_Aetherglass_Showcase.cmd --quit-after 75 --windowed --audio-driver Dummy --verbose --log-file "$PWD\evidence\rc5\launcher-final.log"
```

The local results, command records, hashes and source patch are in `evidence/release/horizon-rc5/`. Diagnostic scripts ran temporarily under the project and their logs are in `evidence/rc5/`. A test tone at 880 Hz through one host-supplied analyzer and Dummy audio raised the mid channel from 0 to 0.714 in both Circular Spectrum and Aurora. Disconnecting cleared the spectrum. A separate pulse still reached the driver, which stopped processing when hidden. Speaker output, other platforms and renderers, exported games, sustained play and downstream integration were outside this run. The separate [stable check](#godot-48-stable) covers the packaged add-on on Windows.

Earlier evidence covers [widget behavior](widgets_verification.md), [restyle and progress bars](progress_theme_verification.md), [standalone shader review](review_verification.md), [implementation](verification.md) and [documentation captures](documentation_verification.md).

## 0.1.0-rc.4 · Material fills · 2026-12-26

The [showcase](../demo/showcase/showcase.tscn) opens on the original Energy preview. Choose **Game meters** for the four [editable bars](../demo/showcase/meters.tscn). In [Visualizer Studio](visualizers.md), switch between Panel and Fill bar and use **+ Glass** to save a complete material. The [portable API](../addons/aetherglass/README.md#material-fills) also supports independent capacity and slider fills. The 15 algorithms keep their IDs and existing presets retain their original proportions.

The private ZIP has 72 members and 63,899 bytes. SHA-256 is `5c42a39819ce63eb93957babad752c7b6bf81b17a3f54db3bbd150ad27445683`. The RC3 source receipt and archive remain available. No game installation or release access changed.

### Tablet comparison

Windows, Godot 4.8.dev7 Mono c971f93e7, Intel Iris Plus, OpenGL 3.3 Compatibility. RC3 ran from its verified ZIP with the original demo sources checked against the RC3 receipt. RC4 ran from this project. Both used the same display dimensions. The order was ABBA then BAAB, with RC3 as A.

| Headless operation | RC3 median | RC4 median |
|---|---:|---:|
| Shared brightness | 322 µs | 286 µs |
| Shared tint strength | 447 µs | 414 µs |
| Change Combat value, input and speed | — | 25 µs |

Each shared result covers 28 batches of 64 alternating changes after warm-up, with light and frost enabled. Combat used 256 changes per batch. After the initial palette upload, 200 brightness edits issued zero additional palette uploads. Tint timings varied in both directions across passes.

| Rendered view | GPU ms, RC3 → RC4 | Frame ms, RC3 → RC4 | RC4 frame p95, ms | Draws, RC3 → RC4 |
|---|---:|---:|---:|---:|
| Widget Showcase | 2.009 → 2.074 | 2.985 → 3.074 | 4.48 | 135 → 141 |
| Moving tint with light and frost | 2.974 → 2.953 | 3.941 → 4.003 | 5.84 | 137 → 143 |
| Four meters with game events | — → 2.188 | — → 3.499 | 4.65 | — → 170 |
| Studio, live grid and panel | 1.185 → 1.155 | 2.373 → 2.484 | 3.40 | 169 → 178 |
| Studio, frozen grid | 0.906 → 0.897 | 1.888 → 2.000 | 2.79 | 139 → 148 |
| Studio, live grid and fill bar | — → 0.949 | — → 2.661 | 3.95 | — → 183 |

These are medians across four runs per view with VSync off and Dummy audio. Each used 30 warm-up and 105 measured frames. Showcase ran at 1280×800 and Studio at 1280×816. GPU figures include the thumbnail viewport while active. Frame time measures elapsed time between completed draws. The new navigation and controls cost extra draws. The meter view added about 0.11 ms of GPU time over the RC4 Energy view. Device load varied. These short runs do not predict sustained performance or frame rates in host games.

### Checks

- The release verifier passed 314 source checks and 32 clean-install checks. One missing script and one missing UID were each rejected. Four temporary fault cases each failed their intended assertion for background pause, automatic slider motion, low-health lighting and combat speed.
- The extracted ZIP passed 48 rendered checks in a consumer without the demo tree. A material saved in Studio loaded on a progress bar, capacity gauge and slider. All 15 patterns reacted to changed input with distinct images. Sampled empty track pixels stayed unchanged. Mirrored filled and empty regions exchanged sides exactly. The portable examples exercised custom uniforms, signal bindings and the raw shader.
- The Studio walkthrough passed 75 checks, including both navigation buttons, manual tuning, audio demo lifecycle, individual and complete material saving, duplicate names and reload. The synthetic input tests used Dummy audio. No speaker or microphone check was required for rendering.
- A real editor session inspected the three authored scenes. An isolated Inspector edit set Mana to 43 and its visualizer speed to 1.75. A separate player showed a 43% fill with the expected phase rate and preserved track. The source starts at 76 and 0.65.
- All 76 checks in the original widget walkthrough passed. Of eight frozen 1280×800 frames, seven matched RC3 exactly outside the navigation and FPS regions. The low-energy material differed by one level out of 255 in 77 RGB channels. The full-viewport background left zero exposed rows across six resizes, including both visits to 2404×1603. RC3 left 100 rows there. The editor's own surrounding gutters are outside the game viewport.
- The Windows launcher opened the showcase directly. Passing `--editor` opened the same scene in Godot. Run the following from the checkout with `$godot` set to the console executable to repeat the release check. Omit the test flags when playing.

```powershell
python -B tools/verify_release.py --godot $godot --label materials-rc4
.\Try_Aetherglass_Showcase.cmd --quit-after 240 --windowed --audio-driver Dummy --verbose --log-file "$PWD\evidence\rc4\launcher-direct.log"
.\Try_Aetherglass_Showcase.cmd --editor --quit-after 120 --windowed --audio-driver Dummy --verbose --log-file "$PWD\evidence\rc4\launcher-editor.log"
```

The local receipts are under `evidence/release/materials-rc4/`. Appearance, feel, other platforms and integration into individual games still need evaluation.

## 0.1.0-rc.3 · Reactive materials · 2026-12-26

The option to add layers ships separately from the rc.2 cleanup measurements below. Empty Visualizer and Custom Effect slots keep the liquid glass. The project opens the widget showcase. Choose **Visualizer studio** for the [15-pattern gallery and host example](visualizers.md). Both ZIPs remain local, with the original rc.1 archive intact.

### Tablet results

Windows, Godot 4.8.dev7 Mono official c971f93e7, Intel Iris Plus, Compatibility OpenGL 3.3. The ABBA and BAAB passes used the same rc.3 showcase, alternating the preserved rc.2 ZIP and current add-on. Each CPU number summarizes 28 headless batches of 64 alternating updates to all shared surfaces after warm-up. The additional rc.3 changes skip unchanged private style setters and avoid rebuilding palette arrays when the light power changes.

| Shared edit, ms | rc.2 median (range) | rc.3 median (range) |
|---|---:|---:|
| Brightness | 0.507 (0.348–1.486) | 0.313 (0.275–0.341) |
| Tint strength | 0.522 (0.437–2.734) | 0.408 (0.374–0.482) |

With overlays off both runtimes issued 138 default draws and 140 with light and frost. These figures include the studio link. GPU timings moved between two distinct ranges during the paired runs. In the reverse pass, default GPU medians were 3.449 and 3.458 ms, and light with frost took 5.222 and 5.263 ms. In that pass the interactive frame median was higher on rc.3 (10.53 vs 8.35 ms). The forward pass showed the opposite ordering (3.77 vs 5.78 ms). Both passes are recorded. The data does not establish a GPU speedup or sustained frame-rate guarantee.

### Cost of enabling layers

A separate, single-process run put one local effect on the showcase preview, keeping the other controls unchanged. The full-menu case used Aurora across 45 subscribed surfaces. The two passes ran in opposite order with a no-overlay reference at each end. Trials used 30 warm-up and 105 measured frame completions, a 1280×800 window with VSync off, and the project’s normal stretch settings. Godot reported a root viewport texture size of 1500×1000. The gallery totals include its thumbnail viewport while running.

| Workload | Draws | GPU median, ms | Frame median, ms | Frame p95, ms |
|---|---:|---:|---:|---:|
| Showcase, original glass | 138 | 3.470 | 9.747 | 26.630 |
| Economy gradient | 139 | 3.554 | 10.126 | 24.929 |
| Aurora | 139 | 3.630 | 10.304 | 22.390 |
| Tesla Coil | 139 | 3.871 | 9.709 | 20.915 |
| Plasma Globe | 139 | 3.714 | 9.778 | 16.496 |
| Lava Lamp | 139 | 3.793 | 9.820 | 21.427 |
| Plasma Globe and host meter | 140 | 3.742 | 10.415 | 21.411 |
| Full menu with Aurora | 177 | 4.480 | 12.613 | 25.923 |
| Studio, 15 live previews | 169 | 2.139 | 8.370 | 12.636 |
| Studio, audio analysis | 171 | 2.173 | 10.776 | 21.133 |
| Studio, frozen thumbnails | 139 | 1.578 | 4.846 | 7.555 |

Each cell summarizes the trial medians or p95s. Frame intervals include operating-system load. The studio renders a different scene from the showcase. Compare its three rows with one another. Freezing the grid removed 30 draws while the selected pattern continued. For text-heavy menus, start with one low-intensity layer and profile the actual scene.

### Validation

- `python -B tools/verify_release.py --godot $godot --label visualizers-rc3` passed both imports, 290 checks across seven source suites and 30 checks against the extracted ZIP. The 70-member, 59,908-byte ZIP has SHA-256 `586974b2853e96701996e6f13210c952d42b67d7c17c6f4e5302c7598a697d6a`.
- The validator rejected 18 damaged payloads, including missing visualizer files and a 3D shader labeled as CanvasItem. Ten simulated bad process results failed every script stage. An earlier check accepted a shader diagnostic alongside the expected summary. The verifier now rejects that output.
- The isolated Compatibility consumer ran the meter shader and GDScript from the offline guide plus the two-panel example and raw ColorRect shader from the source docs. All 19 checks passed, including saved binding reload, named uniform updates, pulse and base light response, and flat/live transitions. The custom effect changed no pixels outside the rounded boundary or on the foreground marker.
- Each of the 15 algorithms produced a distinct image, changed with a new vector while time was held fixed, and animated after speed resumed. The Circular Spectrum render distinguished two individual frequency bins and returned exactly to rest after clearing them.
- Five panels shared a single analyzer and driver in a 4.1-second sweep. Low, middle and high bands dominated in turn with peaks 0.802, 0.790 and 0.775. Hiding all five stopped polling. Removing the demo player restored the original bus count. The Dummy driver exercised audio processing without speaker output.
- The main-scene shortcut, all 15 tiles, live and frozen thumbnails, manual controls, audio transitions, event pulse, low-health warning, variant saving, duplicate naming, reload and return all worked. The 960×640 project window passed 55 checks. The 1280×816 run passed 57 including two guide captures.
- The widget showcase passed 78 rendered interaction checks. All nine frozen 1280×800 captures matched rc.2 outside the FPS counter and studio button rectangles (x 1150–1279, y 0–19 and x 565–764, y 18–65). The Windows launcher opened the canonical showcase and preserved `project.godot`. Both the normal project and the studio scene also ran as standalone players and exited 0.

To repeat the release check from the repository root, set `$godot` to the local console executable. Pick a fresh label to keep the previous receipt.

```powershell
python -B tools/verify_release.py --godot $godot --label local-rc3
```

These historical commands used the RC3 launcher, which opened the editor by default. Use `--editor` on RC4 to reproduce the editor route.

```powershell
.\Try_Aetherglass_Showcase.cmd --quit-after 240 --windowed --audio-driver Dummy --verbose --log-file "$PWD\evidence\rc3\launcher.log"
& $godot --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --path . --log-file "$PWD\evidence\rc3\entry-main.log" --verbose --quit-after 90
& $godot --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --path . --log-file "$PWD\evidence\rc3\entry-studio.log" --verbose --quit-after 90 --scene res://demo/visualizers/gallery.tscn
```

The optional shader is a preloaded dependency. The normal player log shows it loading, even with the layer unassigned. Empty slots create no overlay nodes or draws. Startup time and resident memory were not benchmarked.

The local receipt folder `evidence/release/visualizers-rc3/` contains the exact source hashes, patch, verification results and machine-readable timing details. Raw device logs and captures are in `evidence/rc3/`. The cleanup receipt and ZIP are independent. This work has no publication, access, install or downstream game changes. Human review, audible hardware output, other renderers, stable Godot releases, other operating systems and game-specific integrations remain outside these checks.

## 0.1.0-rc.2 · Cleanup candidate · 2026-12-26

This is a local build against Godot 4.8.dev7 Mono official c971f93e7. The original rc.1 ZIP and its historical results remain intact. No game integration, access or release settings changed.

- The rc.2 verifier required 248 checks across seven source scripts and 25 in an isolated consumer. Each script must report exactly one expected summary and exit successfully without engine or script errors. The two import steps have separate exit and diagnostic checks.
- Controlled failures included a stopped FPS updater, a disconnected tint control, missing demo content, an incorrect empty-palette color and a stale signal subscription. The package smoke test rejected empty, mislabeled, misrouted, duplicate and wrong-base catalogs. The file validator rejected 14 invalid payloads. Nine simulated bad process results failed every script stage.
- Windows Compatibility, Intel Iris Plus, OpenGL 3.3. The launcher opened the requested scene. Main-project, direct showcase, Light Study and standalone shader entry points ran. The interaction capture passed 78 checks. All nine 1280×800 frames matched rc.1 exactly outside the FPS area (x 1150–1279, y 0–19). The Light Study capture wrote 192 distinct 300×200 frames in a 320×200 window. Directory and image-write fault cases exited 1.
- Local receipts are in `evidence/release/cleanup-rc2/`. The ZIP includes the portable runtime. The reverse-checked patch and source hashes identify the checkout changes for the local candidate. `evidence/rc2/` contains the timing, rendering and fault logs. The owner’s earlier acceptance belongs to the earlier showcase.

### Tablet measurements

The one-panel probe counted full surface refreshes and shader changes. Brightness went from 3 refreshes and 6 shader changes to 0 and 0. Tint went from 2 and 4 to 1 and 0. Brightness still updates effect uniforms.

Two passes alternated the rc.1 add-on ZIP (A) and the cleanup runtime (B) in the same showcase, in ABBA and BAAB order. The temporary comparison loaded the ZIP with `ProjectSettings.load_resource_pack()` before loading the scene. The panel and shader hashes confirmed which runtime loaded. Logs are named `cleanAB*` and `cleanBA*`.

| Headless CPU, ms per shared edit | rc.1 median (range) | rc.2 median (range) |
|---|---:|---:|
| Brightness | 5.683 (3.392–25.625) | 0.744 (0.407–1.421) |
| Tint strength | 4.376 (2.240–12.158) | 0.900 (0.717–1.839) |

Each side has 28 measured batches of 64 alternating edits after warm-up. Times include all subscribed layers. The material edits complete synchronously without rendering.

| Rendered scene, ms | rc.1 GPU | rc.2 GPU | rc.1 frame | rc.2 frame | rc.1 frame p95 | rc.2 frame p95 |
|---|---:|---:|---:|---:|---:|---:|
| Default | 3.449 | 3.454 | 5.993 | 5.863 | 11.559 | 11.695 |
| Edge light and frost | 5.257 | 5.254 | 7.733 | 8.296 | 16.925 | 16.085 |
| Both effects and continuous tint adjustment | 5.263 | 5.262 | 14.465 | 9.846 | 21.937 | 14.252 |

Window 1280×800, VSync off. Each cell is the median of 12 trial medians or 12 trial p95s per configuration. Trials rotate order with 45 warm-up frames and 150 measured frames each. GPU time comes from the root viewport timer. Frame time measures intervals between completed draws. Draw counts stayed at 137 for default and 139 with effects.

The edit path improved. GPU medians were essentially flat. The stationary frost frame median rose 0.56 ms and its p95 fell 0.84 ms. This shared tablet had variable load and one severely stalled rc.1 run, retained in the results. The reverse pass also showed lower interactive frame times in both candidate runs (8.76 and 9.16 ms versus 14.92 and 12.90 ms). These are local observations, without a sustained FPS or universal speed claim.

To repeat on the current source after import, set `$godot` to the console executable. The first run measures resource updates without a GPU. The second uses the rendered showcase.

```powershell
& $godot --headless --path . --script res://tools/benchmark.gd
& $godot --windowed --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3 --path . --disable-vsync --resolution 1280x800 --script res://tools/benchmark.gd
```

## Historical 0.1.0-rc.1 preparation · 2026-11-07

The following rc.1 results describe the earlier source snapshot and installed engines as of that date.

### Original package

- The development repository was private on 2026-11-07.
- Runtime source baseline: `b45e68a6dc895f51d19210b72e90498cf1fc6a18`. Runtime scripts, shaders, resource defaults and behavior are unchanged.
- One reproducible candidate: `dist/aetherglass-addon-0.1.0-rc.1.zip`, 60 members, 39,923 bytes.
- SHA-256: `7ab6607e57d319f706520cf5d78df6826a3efcde804992492d1386952a9f6478`.
- The ZIP contains only the portable add-on, offline guide, installation/release notes, MIT terms, version and per-file hash manifest. No `.git`, imported caches, game data, local logs, engine binary or private credentials are packaged.
- Rebuilding twice produced identical bytes. ZIP CRC, exact membership/bytes, runtime resource paths, portable Markdown links and matching licenses passed. Four negative cases correctly reject a missing license, shader, guide or unsafe path (five checks including reproducibility).
- Prior b45e68a ZIPs are historical, not the current candidate. They are left intact; this work does not create a backup checkout.

### What changed for release preparation

- Added a complete offline README inside the add-on, retained when a consumer copies only `addons/aetherglass`.
- Replaced the private-link-dependent installation instructions with the offline guide; the capacity widget correctly uses HBoxContainer.
- Added `VERSION`, `CHANGELOG.md`, deterministic package creation/validation and fresh-consumer verification tooling.
- Set the project run scene to the already accepted current widget showcase, matching the README and existing F6 launcher. No showcase runtime source changed.
- Ignored reproducible `dist/` artifacts and Python bytecode. Pre-existing working-tree changes were preserved.

### Historical verification

- Historical rendered baseline: Godot 4.8.dev6 Mono, Windows, Compatibility/Intel Iris Plus. The canonical showcase was accepted by the owner on 2026-10-06; its 76 native checks and device-specific FPS observation remain historical evidence, not a new graphics run.
- **Godot 4.8.dev6 Mono official 8898c2b3d:** source import, all seven regression scripts (**210 checks**), clean ZIP consumer import and **24 consumer smoke checks** passed without logged warnings/errors.
- **Godot 4.8.dev7 Mono official c971f93e7:** all seven regression scripts (**210 checks**), clean ZIP consumer import and **24 consumer smoke checks** passed without logged warnings/errors. Its first canonical-project editor import exited 0 but emitted an engine `singleton` null error and ObjectDB/thread shutdown warnings; that stage was correctly recorded as failed. One bounded identical repeat exited 0 with no warnings/errors. Both receipts are preserved; this does not establish the root cause or guarantee it cannot recur.
- Total behavior assertions: **468 passed**, zero assertion failures, across two engine versions. Clean consumers were built from the exact candidate SHA above and removed afterward. Four scheduled import stages ran, plus the one dev7 repeat; the initial dev7 canonical-import diagnostic is not hidden in the pass count.
- Receipts: `evidence/release/dev6/results.json`, `evidence/release/dev7/results.json`, and `evidence/release/dev7/source_import_repeat.log`. The dev7 initial aggregate remains `passed: false` to preserve that first import outcome. `evidence/release/summary.json` records final disposition separately.
- All owned Godot/Python test processes and command sessions exited; no pending launches remain. Runtime scripts/shaders/resources still have no diff from the accepted baseline.
- Stable Godot versions, other operating systems/renderers, mobile/web exports and new controlled performance measurements: not validated by this preparation.
- A comparison against an installed copy found 53 of 54 non-import files identical. The only difference was the slider `.gd.uid`. This records file identity alone.

## Rebuild and verify

The current verifier writes to `dist/Workbench.zip` even when a different evidence label is used. It leaves the earlier RC5 and Studio 45 archives in place. From the repository root, set `$godot` to the full path of a Godot console executable and choose a fresh evidence label.

```powershell
python -B tools/verify_release.py --godot $godot --label current-engine
```

The verifier builds the ZIP, checks all regression entry points, imports a fresh consumer containing only the packaged files, and runs `tests/package_smoke.gd` against that consumer. It logs exact results under ignored `evidence/release/<label>/`. Temporary consumer files are removed when finished; they are not a permanent second project. Headless tests do not certify rendering quality.
