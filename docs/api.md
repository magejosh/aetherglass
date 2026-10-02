# API contract

## AetherglassBackdrop : BackBufferCopy

One `COPY_MODE_VIEWPORT` capture before panels in the same CanvasLayer/draw order. Host controls lifetime and can select `COPY_MODE_DISABLED` when glass is unused. Panels never create capture nodes. All-flat configurations need no capture. Changing z order can invalidate compositing order.

## AetherglassPanel : PanelContainer

| Export | Type | Default | Meaning |
|---|---|---|---|
| glass_style | AetherglassStyle | null, saved frost fallback | Background shader settings |

Add ordinary Control children as content. The glass ColorRect lives under a non-Control wrapper so PanelContainer lays out only content, leaving the glass at the full panel bounds. It ignores input; each panel owns its material. Type variation `AetherglassPanel` supplies a transparent StyleBox with 18px content margins in the saved default Theme. Apply it at the UI root; ordinary Theme inheritance styles child controls.

## AetherglassStyle : Resource

| Export | Type | Default | Meaning |
|---|---|---|---|
| opacity | float | 0.94 | 0-1 opacity, multiplied by tint alpha |
| tint | Color | (0.91, 0.93, 0.95, 1) | Multiplicative scene tint in live mode |
| corner_radius | float | 12 | Local pixels |
| blur_spacing | float | 7 | Screen pixel tap spacing, 0-16 |
| blur_lod | float | 3 | Mipmap LOD, 0-5 |
| diffusion_enabled | bool | true | 25-tap blur vs sharp single sample |
| live_backdrop | bool | true | Live screen shader vs flat tint/rim shader |
| rim_strength | float | 1 | 0-1 rim lighting |

Changes emit `Resource.changed` and refresh attached panels, including panels using the null-property fallback. Switching to a custom style detaches the fallback subscription; switching back to null restores it. Shared Resources intentionally update all users; call `duplicate(true)` for independent edits. Save custom styles as `.tres`. Flat mode does not read the screen. Frost and ember presets remain shared defaults; do not mutate them for per-panel variation.

## AetherglassCapacity : HBoxContainer

| Export | Type | Default | Meaning |
|---|---|---|---|
| current_amount | float | 0 | Presentation value |
| maximum_amount | float | 100 | Presentation limit |
| near_full_ratio | float | 0.9 | Warning threshold, clamped 0-1 |
| caption | String | Capacity | Translatable label |
| units | String | empty | Host-provided units |
| icon_set | AetherglassCapacityIcons | null, saved default fallback | Four replaceable Texture2D slots |

Methods: `set_capacity(amount: float, maximum: float) -> void` updates atomically; `get_ratio() -> float`, `get_status() -> StringName`, `get_status_icon() -> Texture2D`. No gameplay limit enforcement.

| Ratio/input | Status |
|---|---|
| Below near threshold | normal |
| At threshold, below 1 | near_full |
| Exactly 1 | full |
| Above 1 | over_capacity |
| Negative amount, non-positive limit, non-finite input/result | unavailable |

Valid ratio stays unclamped; visible gauge clamps to 0-100%. Invalid ratio is -1. `status_changed(status: StringName, ratio: float)` emits once on a status transition after ready, including initial state. Values changing within one status do not emit. Pre-tree values render on ready. Updates do not poll the host or read saves. Amounts use one decimal place; conversion/localized numeric formatting remains a host concern. Captions, units and warning messages use `tr()`.

Theme type `AetherglassCapacity` has colors `normal`, `near_full`, `full`, `over_capacity`, `unavailable`. Saved Theme colors are the fallback. Warning text conveys status independently of color. The widget is read-only and does not take keyboard focus. It has no pulse/flash animation. Demo sliders use standard Godot focus styles.

## AetherglassCapacityIcons : Resource

Typed exports `normal`, `near_full`, `full`, `over_capacity`, all Texture2D and null by default. `icons/default_icons.tres` assigns the library SVGs. Assign a custom saved Resource or `duplicate(true)` before editing a shared set. Null hides the associated icon without removing its layout slot; unavailable has no icon. `Resource.changed` refreshes ready widgets, including those using the null-property fallback. Switching icon sets detaches the previous effective Resource subscription.

## Host ownership

Inventory, energy, counts, unit conversion and maximum calculation stay outside the add-on. Feed changed values explicitly. No game-manager, autoload, filesystem, persistence, network or AI dependency exists in the runtime classes. No editor plugin is needed.
