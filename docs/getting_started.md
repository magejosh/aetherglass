# Install and build a scene

[Overview](../README.md) · [Examples](examples.md) · [Customization](customizing.md) · [API](api.md)

## 1. Copy the add-on

Open this repository's `project.godot` to explore the examples first. To use Aetherglass in another Godot project, copy the complete `addons/aetherglass/` directory into that project's `addons/` directory. Keep that path: the scripts use `res://addons/aetherglass/...` references. Let Godot finish importing assets and registering script classes. No plugin needs enabling.

![Actual Godot FileSystem subtree showing the aetherglass capacity, glass, icons, and themes folders.](assets/screenshots/install_files.webp)

*The complete folder also contains `components.json`. Documentation and screenshots are not required at runtime.*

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

Attach these scripts with the Inspector's Script field:

- **UI:** assign [default_theme.tres](../addons/aetherglass/themes/default_theme.tres).
- **Backdrop:** attach [glass_backdrop.gd](../addons/aetherglass/glass/glass_backdrop.gd).
- **GlassPanel:** attach [glass_panel.gd](../addons/aetherglass/glass/glass_panel.gd).
- **Capacity:** attach [capacity_indicator.gd](../addons/aetherglass/capacity/capacity_indicator.gd).


Set the panel's position to `(32, 32)` and size to `(468, 148)` for a first example. A PanelContainer lays out its Control children; use containers inside it for your actual content. The default Theme supplies 18 px content margins.

![Actual panel example Scene tree with Background, Backdrop, GlassPanel, and nested Content.](assets/screenshots/panel_scene.webp)

*The shipped `demo/panel_demo.tscn` uses a Control root and a Background sibling so it runs by itself. The backdrop-before-panel ordering is the same.*

## 3. Choose a glass style

Select GlassPanel. Assign [frost.tres](../addons/aetherglass/themes/frost.tres) to **Glass Style**, or use `ember.tres` for the warmer preset.

![GlassPanel Inspector with Glass Style assigned to frost.tres.](assets/screenshots/panel_inspector.webp)

Open that resource to see the visual controls:

![Frost style Inspector showing opacity 0.94, radius 12, blur spacing 7, LOD 3, diffusion enabled, live backdrop enabled, and rim strength 1.](assets/screenshots/style_inspector.webp)

Opacity and tint affect the glass. Diffusion controls blur; Live Backdrop switches between sampling the scene and flat tint/rim rendering. The two properties are independent. Duplicate and save a resource before changing a shared preset for only one panel; [customization](customizing.md) shows how.

## 4. Configure capacity

Select Capacity. Set **Current Amount** to `95`, **Maximum Amount** to `100`, **Near Full Ratio** to `0.9`, **Caption** to `Cargo`, and **Units** to `kg`. Assign [default_icons.tres](../addons/aetherglass/icons/default_icons.tres) to **Icon Set**; an empty Icon Set property also uses that saved fallback.

![Capacity Inspector configured as Cargo, 95 of 100 kg, with threshold 0.9 and default icons.](assets/screenshots/capacity_inspector.webp)

Run your scene. At these values it displays “Near capacity.” For live data, use the [host update example](examples.md). Avoid putting inventory calculations into the widget.

## If the result differs

If classes or textures are missing, check the copied folder path and wait for import to finish. If the background is missing from live glass, check draw order, CanvasLayer, and z order. If the scene is entirely flat, no backdrop is required. If padding or capacity colors differ, assign the default Theme to the UI root so child Controls inherit it. Test your actual viewport size and renderer before shipping.
