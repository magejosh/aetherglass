# Install Aetherglass

**0.1.0-rc.5** is a private add-on candidate. The ZIP contains a [version](VERSION), [changes](CHANGELOG.md), [MIT license](LICENSE) and `PACKAGE.json` with the source commit, local-change flag and SHA-256 of every payload file. Extract the ZIP outside your game first.

1. Copy the complete `addons/aetherglass/` folder into your project. You should have `res://addons/aetherglass/components.json`. Keep that exact path.
2. Open the project in Godot and let it import assets and register script classes. The add-on uses GDScript. There is nothing to enable under Plugins and no autoload or .NET setup.
3. Open [examples/first_meter.tscn](addons/aetherglass/examples/first_meter.tscn) in the FileSystem dock and press **F6**. Expect a floating card, a green starry fill and a 72% readout. Save a copy outside the add-on before editing.
4. Follow the [offline guide](addons/aetherglass/README.md) for existing scenes, [material layers](addons/aetherglass/README.md#material-fills), [signals](addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) and [custom effects](addons/aetherglass/README.md#plug-in-your-own-shader).

The ZIP includes the small example above. The full Widget Showcase, Visualizer Studio, tests and illustrated docs live in the source project. The `res://demo/`, `test` and `documentation` paths in [components.json](addons/aetherglass/components.json) refer to that project.

## Upgrade

- Compare the installed folder with the candidate first. Preserve local changes, custom shaders, themes and presets in your project. Close the editor and replace the add-on as a unit, including `.uid` files. Keep only one copy under `res://` to avoid duplicate global classes. Reopen Godot and wait for import.
- **From RC4**, existing materials and Studio presets load with `base_opacity = 0`. Pattern IDs, the four shader interfaces, `pulse()` and `listen_to_bus()` remain unchanged. The old audio and pulse buttons were demo controls. No game-side audio migration is needed.
- **From earlier builds**, keep using ordinary panels or themed gauges. For a material fill, attach [glass_progress_bar.gd](addons/aetherglass/widgets/glass_progress_bar.gd) to a ProgressBar and assign **Fill Material**. If the node already has a host script, extend `AetherglassProgressBar` in that script or add a separate child. Preserve host behavior and existing signal connections.
- Keep the earlier version and your own saved resources under version control. Older builds lack the new base properties. Use a copy of a material when trying it in an older editor.

## Qualification

The candidate was exercised on Windows, Intel Iris Plus, Godot 4.8.dev7 Mono official c971f93e7, Compatibility OpenGL 3.3. The earlier 4.8.dev6 review covers an earlier version. Stable releases, other renderers, other platforms and exported games require their own checks. See `docs/release_readiness.md` in the source project.
