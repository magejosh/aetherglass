# Contributing

Private development repository. The owner has not selected a distribution license.

Place reusable widgets under `addons/aetherglass/<feature>/` with typed Inspector exports, descriptive signals and explicit host inputs. Keep game managers, saves, inventory models, network services and calculations outside. Prefer composable Controls and saved Resources. Runtime widgets must work without an editor plugin.

Document types/defaults, state boundaries, invalid inputs, Theme keys, event semantics, replaceable assets and setup. Add a runnable example and deterministic regression entry; update `components.json`. Keep assets original or verify/document provenance. Use snake_case files and PascalCase nodes/classes. Shared Resource mutations require intentional ownership; duplicate for local changes.

Run README commands after editor import and report exact engine/renderer. Separate headless checks from rendered appearance. Profile changes to captures, shader taps and animation. Do not broaden compatibility from untested versions. There is no third-party test dependency.
