# Install Aetherglass

For [Aetherglass 0.1.0-rc.5](VERSION), install the complete `addons/aetherglass/` folder. You can import the add-on ZIP in Godot or extract it outside your project and copy the folder manually. Keep the [MIT license](LICENSE) with the add-on. See the [changelog](CHANGELOG.md) for updates.

1. Check the installed path. You should have `res://addons/aetherglass/components.json`. Keep that exact path.
2. Open the project in Godot and let it import assets and register script classes. The add-on uses GDScript. There is nothing to enable under Plugins and no autoload or .NET setup.
3. Open [examples/first_meter.tscn](addons/aetherglass/examples/first_meter.tscn) in the FileSystem dock and press **F6**. Expect a floating card, a green starry fill and a 72% readout. Save a copy outside the add-on before editing.
4. Follow the [offline guide](addons/aetherglass/README.md) for existing scenes, [material layers](addons/aetherglass/README.md#material-fills), [signals](addons/aetherglass/README.md#bind-game-data-to-any-appearance-setting) and [custom effects](addons/aetherglass/README.md#plug-in-your-own-shader).

The Workbench ZIP includes [Beacon relay](addons/aetherglass/examples/relay.tscn), [Control kit](addons/aetherglass/examples/control_kit.tscn) and the [optional agent skill](skills/aetherglass/SKILL.md). Copy only `addons/aetherglass` into your game. The skill can inspect an existing install with `python -B skills/aetherglass/scripts/aetherglass.py catalog --project PATH`.

Widget Showcase, Visualizer Studio, Designer Workbench, the offline scene builder, tests and illustrated guides live in the source project. Launch that project with **F5** or `Try_Aetherglass_Showcase.cmd`. Use **Designer Workbench → Export** and copy the resulting `.tscn` into your game. The `res://demo/`, `test` and `documentation` paths in [components.json](addons/aetherglass/components.json) refer to the source project.

## Upgrade

- Check `components.json` for `"feature_id": "workbench-v1"` before using Workbench exports. The earlier RC5 and Studio 45 builds share the runtime version but lack the layout and reaction classes. Existing controls, 45 pattern IDs, state bindings and shader contracts are preserved.
- Compare the installed folder with the new version first. Preserve local changes, custom shaders, themes and presets in your project. Close the editor and replace the add-on as a unit, including `.uid` files. Keep only one copy under `res://` to avoid duplicate global classes. Reopen Godot and wait for import.
- **From RC4**, existing materials and Studio presets load with `base_opacity = 0`. Pattern IDs, the four shader interfaces, `pulse()` and `listen_to_bus()` remain unchanged. The old audio and pulse buttons were demo controls. No game-side audio migration is needed.
- **From earlier builds**, keep using ordinary panels or themed gauges. For a material fill, attach [glass_progress_bar.gd](addons/aetherglass/widgets/glass_progress_bar.gd) to a ProgressBar and assign **Fill Material**. If the node already has a host script, extend `AetherglassProgressBar` in that script or add a separate child. Preserve host behavior and existing signal connections.
- Keep the earlier version and your own saved resources under version control. Older builds lack the new base properties. Use a copy of a material when trying it in an older editor.

## Qualification

Designer Workbench targets Windows x64 with standard Godot 4.8 stable (`6b1d9928d`) and Compatibility OpenGL 3.3. The earlier RC5 runtime also passed on 4.8.dev7 Mono (`c971f93e7`). The 4.8.dev6 result covers an earlier candidate. Other renderers, platforms and exported games need separate verification. See `docs/release_readiness.md` in the source project.
