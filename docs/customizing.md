# Replace icons and customize the glass

[Overview](../README.md) · [Installation](getting_started.md) · [Examples](examples.md) · [API](api.md)

![Same 95/100 near-capacity widget with default resources versus a custom mint tint, cyan warning color, and replacement chevron texture.](assets/screenshots/resource_swap.webp)

*Both widgets are still `near_full`. The right-hand example deliberately assigns the included chevron texture to the near-full slot to demonstrate replacement; it does not change the default icon meanings.*

## Save your own resources

Open the panel's Glass Style resource or the widget's Icon Set resource. Use the resource dropdown's **Make Unique**, then **Save As** to save your copy outside the add-on, for example `res://ui/my_glass.tres` and `res://ui/my_capacity_icons.tres`. Create the `ui` folder first. Assign those copies to the nodes you want to customize. Duplicating in code with `duplicate(true)` gives the same resource isolation.

Editing a shared resource intentionally updates every user of that resource. Keep the provided Frost, Ember, default icon set, and default Theme intact when experimenting with one scene.

## Glass settings

For the mint example, duplicate Frost, set Tint to `Color(0.72, 0.94, 0.84, 1.0)` and Corner Radius to `24`. Leave the other Frost settings unchanged.

![Actual custom style Inspector with mint tint and corner radius 24.](assets/screenshots/custom_style_inspector.webp)

Assign the saved copy to **Glass Style**. To get the flat panel shown in the README, duplicate Frost and switch **Live Backdrop** off. To retain the live background but remove diffusion, keep Live Backdrop on and switch **Diffusion Enabled** off.

## Replace icon textures

The icon-set resource exposes four Texture2D slots:

![Default icon-set Inspector: normal capacity, near-full triangle, full octagon, and over-capacity chevrons.](assets/screenshots/icons_inspector.webp)

Assign your own SVG or another imported Texture2D to any slot. In the captured replacement example, only **Near Full** changes to `res://addons/aetherglass/icons/over_capacity.svg`:

![Custom icon set Inspector showing a chevron in Near Full while the other slots remain unchanged.](assets/screenshots/custom_icons_inspector.webp)

The example reuses a verified library asset so it is reproducible without additional artwork. Your game can choose different artwork while preserving the same status API. A null texture hides that status icon while keeping its layout space. Unavailable has no icon slot. See [asset provenance](../addons/aetherglass/icons/PROVENANCE.md) for the included defaults.

## Change semantic Theme colors

Duplicate `res://addons/aetherglass/themes/default_theme.tres`, save it outside the add-on, and assign it to your panel or UI root. Open the copy in Godot's Theme editor. Select type **AetherglassCapacity**, then the Colors tab.

![Actual Theme editor showing AetherglassCapacity color items, including the default yellow near_full.](assets/screenshots/theme_editor.webp)

Change `near_full` to `#8adcf4` for the cyan warning in the replacement example:

![Actual custom Theme editor with near_full changed to cyan while full and normal retain their defaults.](assets/screenshots/custom_theme_editor.webp)

The supported capacity color names are `normal`, `near_full`, `full`, `over_capacity`, and `unavailable`. The panel uses Theme type `AetherglassPanel`; its panel StyleBox supplies content margins. Glass shader settings belong to AetherglassStyle, while padding, fonts, and semantic colors belong to Godot Theme.

## Equivalent resource changes in code

Call this after the controls are ready. The same property values were used for the captured custom example.

```gdscript
func customize(panel: AetherglassPanel, capacity: AetherglassCapacity) -> void:
    var style := preload("res://addons/aetherglass/themes/frost.tres").duplicate(true) as AetherglassStyle
    style.tint = Color(0.72, 0.94, 0.84, 1.0)
    style.corner_radius = 24.0
    panel.glass_style = style

    var icons := preload("res://addons/aetherglass/icons/default_icons.tres").duplicate(true) as AetherglassCapacityIcons
    icons.near_full = preload("res://addons/aetherglass/icons/over_capacity.svg")
    capacity.icon_set = icons

    var palette := preload("res://addons/aetherglass/themes/default_theme.tres").duplicate(true) as Theme
    palette.set_color("near_full", "AetherglassCapacity", Color("8adcf4"))
    panel.theme = palette
    capacity.set_capacity(95.0, 100.0)
```

Use `ResourceSaver.save(resource, "res://ui/your_resource.tres")` if you want generated copies to persist. Resource changes refresh the attached controls without polling a game manager.
