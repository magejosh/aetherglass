# Contributing

Aetherglass is licensed under [MIT](LICENSE). Contributions intended for inclusion must be available under the same license. Preserve existing copyright and third-party notices, and document the rights basis for any new assets.

Place reusable widgets under `addons/aetherglass/<feature>/` with typed Inspector exports, descriptive signals and explicit host inputs. Keep game managers, saves, inventory models, network services and calculations outside. Prefer composable Controls and saved Resources. Runtime widgets must work without an editor plugin.

Document types/defaults, state boundaries, invalid inputs, Theme keys, event semantics, replaceable assets and setup. Add a runnable example and deterministic regression entry; update `components.json` and the component catalog. Document independent shader setup/uniforms and actual reuse limitations when adding a shader, alongside its packaged-control example. Keep assets original or verify/document provenance. Use snake_case files and PascalCase nodes/classes. Shared Resource mutations require intentional ownership; duplicate for local changes.

## Project map

| Location | Responsibility |
|---|---|
| [addons/aetherglass/](addons/aetherglass/README.md) | Portable scripts, shaders, Themes, icons, [API inventory](addons/aetherglass/components.json) and [first meter](addons/aetherglass/examples/first_meter.tscn) |
| [demo/showcase/](demo/showcase/showcase.tscn) and [demo/visualizers/](demo/visualizers/gallery.tscn) | Source-project examples and host code. Keep demo dependencies out of the add-on |
| [demo/workbench/](demo/workbench/workbench.tscn) | Scene composer, shared [operations](demo/workbench/document.gd) and [property definitions](demo/workbench/fields.gd) |
| [skills/aetherglass/](skills/aetherglass/SKILL.md) | First-party instructions and Python client for actual installations and opt-in local editing |
| [docs/](docs/examples.md) | Inspector guides, [API](docs/api.md), examples, screenshots and [review history](docs/release_readiness.md) |
| [tests/](tests/package_smoke.gd) | Godot regression scripts and portable ZIP consumer |
| [tools/](tools/verify_release.py) | [Package inventory](tools/package_addon.py), verification and capture tools |
| `dist/` and `evidence/release/` | Local package and check results. Generated files stay out of source control |

## Working in the project

For a design edit, read the [live and offline workflows](docs/workbench.md#query-and-edit-from-an-agent). Preserve the current selection and inspect the revision before applying edits. Keep operations on the same validation path for UI, live requests and [offline creation](tools/design.gd). When adding a palette type, author the template in [Control kit](addons/aetherglass/examples/control_kit.tscn), describe its fields and exercise the actual export in [the Workbench suite](tests/workbench_regression.gd).

1. Start with [the scene](docs/examples.md), its assigned resources and the [public contract](docs/api.md). Prefer Inspector-editable nodes and saved resources for authored settings. For integration work in a game, keep host scripts, presets and custom shaders in the game.
2. Trace users through scenes, resources, the catalog and packaged files. Preserve standalone shader inputs. If the portable inventory changes, update [package_addon.py](tools/package_addon.py). Extend the nearest regression script for changed behavior. Keep expected assertion counts in [verify_release.py](tools/verify_release.py) in sync with the checks actually executed.
3. In PowerShell at the project root, set `GODOT` to an absolute Godot console executable path. Run the relevant script after import. For a release, use the verifier once. It includes import, all source suites, packaging and a separate clean installation. Use a fresh label for new evidence.

```powershell
$godot = $env:GODOT
& $godot --headless --path . --editor --import --quit
& $godot --headless --path . --script res://tests/effects_regression.gd
```

```powershell
python -B tools/verify_release.py --godot $godot --label local
```

4. Open [the showcase](Try_Aetherglass_Showcase.cmd) or use **F5**. For Inspector changes, edit a copy, save and reopen it and run with **F6**. For visual changes, check the rendered result at the target viewport. Profile changes to captures, shader taps and animation.
5. Report the exact engine, renderer, commands, results and unverified configurations. Separate headless behavior from rendered performance. Keep local test artifacts out of the repository. There is no third-party test dependency.

## Refresh the Studio tiles

After editing the stock shader or [tile scene](demo/visualizers/tile.tscn), use a graphical Godot build from the project root. Run `godot --path . --script res://tools/render_patterns.gd`, then `godot --headless --editor --path . --import --quit`. The first command renders the [reference sheet](demo/visualizers/patterns.webp) at a fixed time and input using Studio’s tile layout. Check each page against **Animate tiles** before committing the artwork.
