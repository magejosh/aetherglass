# Install and build a scene

[Overview](../README.md) · [Examples](examples.md) · [Customization](customizing.md) · [API](api.md)

## 1. Copy the add-on

Follow [installation and upgrade](../INSTALL.md) to copy the whole `addons/aetherglass/` directory and let Godot import it. Keep the path `res://addons/aetherglass/`. There is no plugin to enable.

![Actual Godot FileSystem subtree showing the aetherglass capacity, glass, icons, and themes folders.](assets/screenshots/install_files.webp)

*The FileSystem view shows part of the folder. Include `examples/`, `visualizers/`, `widgets/` and the other files when copying it.*

### Open a complete panel and bar

Open [first_meter.tscn](../addons/aetherglass/examples/first_meter.tscn) and press **F6**. Use **Scene → Save Scene As** to keep your changes outside the add-on.

![The sample runs on its own with a sharp percentage and translucent stars over a solid green shield.](assets/screenshots/first_meter.webp)

1. Select **Card → Content → Shield**. Edit **Value** from 72 to 41. The colored base and glass should end at the percentage shown. The empty track comes from **Theme Overrides → Styles → Background**.
2. Expand **Fill Material → Solid Base**. Set **Base Opacity** to 1 for a solid backing. Lower it to 0.45 and open **Glass Style**. Set **Opacity** to 1 and move **Frosting** from 0 to 1. Only the scene behind the fill softens. Set **Opacity** to 0 to see the base alone.
3. Under **Fill Material**, change **Tint Color** and increase **Tint Strength**. Open **Visualizer** for **Pattern**, **Intensity**, **Pattern Scale**, **Speed** and **Gain**. In **Effects**, toggle **Edge Light Enabled**. Run with **F6** for motion. The editor preview is static.
4. Save the **Fill Material** resource as a `.tres` in your game. Drop it into another fill or a material panel's **Shared Material** slot. Select **Card** to see its separate panel appearance. Use [the signal example](../addons/aetherglass/README.md#material-fills) for independent per-instance changes.

For your own scene, choose the simple panel below for just glass, or attach [material_panel.gd](../addons/aetherglass/glass/material_panel.gd) instead and assign **Shared Material** for the complete stack.

## 2. Arrange the backdrop and panel

Create this structure in your host scene. The background/world draws before the HUD. Keep the backdrop and panels on the same CanvasLayer and z order, with the backdrop before the panels in scene draw order.

```text
HUD (CanvasLayer)
└── UI (Control, Full Rect)
    ├── Backdrop (BackBufferCopy)
    └── GlassPanel (PanelContainer)
        └── Content (VBoxContainer)
            └── Capacity (HBoxContainer)
```

In the Inspector, assign the root Theme and attach scripts in each node’s **Script** field.

- On **UI** assign [default_theme.tres](../addons/aetherglass/themes/default_theme.tres).
- On **Backdrop** attach [glass_backdrop.gd](../addons/aetherglass/glass/glass_backdrop.gd).
- On **GlassPanel** attach [glass_panel.gd](../addons/aetherglass/glass/glass_panel.gd).
- On **Capacity** attach [capacity_indicator.gd](../addons/aetherglass/capacity/capacity_indicator.gd).

Set the panel's position to `(32, 32)` and size to `(468, 148)` for a first example. A PanelContainer lays out its Control children; use containers inside it for your actual content. The default Theme supplies 18 px content margins.

![Actual panel example Scene tree with Background, Backdrop, GlassPanel, and nested Content.](assets/screenshots/panel_scene.webp)

*The shipped `demo/panel_demo.tscn` uses a Control root and a Background sibling so it runs by itself. The backdrop-before-panel ordering is the same.*

## 3. Choose a glass style

Select GlassPanel. Assign [frost.tres](../addons/aetherglass/themes/frost.tres) to **Glass Style**, or use `ember.tres` for the warmer preset.

![GlassPanel Inspector with Glass Style assigned to frost.tres.](assets/screenshots/panel_inspector.webp)

Expand the resource to edit the glass.

![Frost style Inspector showing opacity 0.94, radius 12, blur spacing 7, LOD 3, diffusion enabled, live backdrop enabled, and rim strength 1.](assets/screenshots/style_inspector.webp)

**Frosting** controls how much of the configured blur is applied. **Diffusion Enabled** switches blur off or on. **Live Backdrop** switches between sampling the scene and flat tint/rim rendering. For flat UI, turn off Live Backdrop on every glass style and remove or disable the backdrop capture. [Duplicate the resource](customizing.md) before editing a shared preset for a single panel.

## 4. Configure capacity

Select Capacity. Set **Current Amount** to `95`, **Maximum Amount** to `100`, **Near Full Ratio** to `0.9`, **Caption** to `Cargo`, and **Units** to `kg`. Assign [default_icons.tres](../addons/aetherglass/icons/default_icons.tres) to **Icon Set**. An empty Icon Set property also uses that saved fallback.

![Capacity Inspector configured as Cargo, 95 of 100 kg, with threshold 0.9 and default icons.](assets/screenshots/capacity_inspector.webp)

Run your scene. At these values it displays “Near capacity.” For live data, use the [host update example](examples.md). Avoid putting inventory calculations into the widget.

## If the result differs

Start with the [troubleshooting table](../addons/aetherglass/README.md#troubleshooting) for missing classes, unexpected tint, empty bars, shared changes or idle signals. For unusual padding or status colors, check that child Controls inherit the root Theme. For live glass, check the draw order above at your shipping viewport size. See [renderer limits and measured costs](release_readiness.md).
