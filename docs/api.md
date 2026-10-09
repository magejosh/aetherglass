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

## AetherglassEffectPanel : AetherglassPanel

Adds exported `effects: AetherglassEffectStyle`, default null. Null or both effect flags off uses the original live glass shader. The inherited `glass_style` and Theme behavior remain unchanged. Flat mode uses the original flat shader. Each panel tracks its own `elapsed` phase; switching resources preserves phase. `motion_enabled` freezes/resumes it, and visibility pauses updates. Hosts may call `apply_effects()` for an immediate refresh, although ordinary Resource changes already refresh the panel.

## AetherglassEffectStyle : Resource

| Export | Type | Default | Meaning |
|---|---|---|---|
| edge_light_enabled | bool | false | Independent opt-in to inward edge lighting |
| frost_drift_enabled | bool | false | Independent opt-in to blur variation |
| motion_enabled | bool | true | Freeze/resume material phase |
| palette_mode | PaletteMode | SINGLE | SINGLE, CYCLE, SIMULTANEOUS |
| palette | PackedColorArray | cyan, lilac, amber | Up to eight RGB colors; empty uses white |
| intensities | PackedFloat32Array | 1, 0.8, 0.65 | Nonnegative per-color strength; missing uses 1 |
| brightness | float | 0.28 | Nonnegative strength; 0–1 common Inspector range |
| spread_px | float | 42 | At least 1 px; 1–180 common Inspector range |
| cycle_speed | float | 0.12 | Nonnegative transitions/sec; 0–1 common Inspector range |
| drift_amount | float | 0.035 | Nonnegative modulation; 0–1 demo track, 0.035 gentle default |
| drift_speed | float | 0.16 | Nonnegative rate; 0–2 common Inspector range |

Property setters emit `Resource.changed`. Reassign packed arrays after editing elements so notification occurs. New effect scalar/color inputs are finite and nonnegative; invalid scalar values use zero (spread remains at least 1). Visual upper ranges are recommendations and allow greater values. RGB values above 1 are allowed; output behavior depends on the viewport/renderer. Palette count remains capped at eight declared slots. Palette alpha is ignored. Cycle interpolation includes per-color intensity. Animation runs only for visible live panels with effective animated drift or a nonzero cycle using multiple colors. A host reduced-motion preference must explicitly set `motion_enabled`; no gameplay or global preference lookup occurs.

## AetherglassSidebar : Control

Exported `heading: String = "Controls"`, `collapsed: bool = false`, `collapsed_width: float = 52`, and `glass_style: AetherglassStyle = null`. Rail width is at least 44 px for the button/inset; the visible rail never exceeds the host-defined expanded Control width. `get_content_container() -> VBoxContainer` builds/returns retained content, including before tree entry. `toggle() -> void` reverses state. `collapsed_changed(collapsed: bool)` emits on a state transition after ready, not repeated assignments or initial construction.

The internal box is the original AetherglassPanel. The header reserves toggle space; collapse hides the body/header and fixes the same right edge. No capture, host model, persistence, reflow policy or collapse animation is added. Use ordinary Control position/size/anchors for the expanded overlay. See [sidebar reuse](sidebar.md) and [component catalog](components.md).

Sidebar `toggle_effects: AetherglassEffectStyle` defaults to null. Assign it to the separate mouse-ignoring glass layer behind the toggle Button; this uses the same existing effect-panel API and shared backdrop. It does not change the content panel effects.

## Material-aware common widgets

See the [functional widget guide](widgets.md) for complete properties, signal use, Inspector setup, scrollbar binding, shared/local precedence and host game conditions. The runtime classes are AetherglassMaterial (Resource), AetherglassMaterialPanel (AetherglassEffectPanel), AetherglassMaterialSidebar (AetherglassSidebar), AetherglassButton (Button), AetherglassCheckBox (CheckBox) and AetherglassScrollBar (VScrollBar). All five controls export `shared_material: AetherglassMaterial` and `local_material: AetherglassMaterial`; local replaces the full appearance. The material exports `glass_style`, `effects`, `tint_color`, `tint_strength`, with `resolve_style()` and `make_local()`. The scrollbar exports `scroll_target: ScrollContainer`, with `bind_scroll_container()` and `get_thumb_rect()`.

Capacity Theme StyleBoxes: `gauge_background` and `gauge_fill`, under type `AetherglassCapacity`, style the internal native ProgressBar. Host Theme entries override the translucent library defaults. See [gauge styling](widgets.md#capacity-and-energy-gauge-theme).

AetherglassSlider extends HSlider; exports `shared_material`, `local_material`; exposes `get_thumb_rect()` and native Range/Slider signals. Its Theme colors/constants are listed in [widgets](widgets.md#glass-material-sliders-and-checkboxes). MaterialPanel `tint_scale: Color` defaults to white and multiplies a copied effective style for themed child surfaces, without modifying the material Resource. AetherglassCheckBox adds `content_padding` and a themed checkmark color.
