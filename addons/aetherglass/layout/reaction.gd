@tool
class_name AetherglassReaction
extends Resource
## One normalized channel and one Control in its owning AetherglassLayout.
enum Response { VALUE, TINT, FROST, EDGE_BELOW, ENABLE, SHOW, PATTERN, PUBLISH, READOUT, WARN }

@export_node_path("Control") var target: NodePath
@export var channel: StringName = &"level"
@export var response: Response = Response.VALUE
@export_range(0.0, 1.0, 0.01) var threshold := 0.35

## A field or text box can have an editable glass frame as its root.
static func content(item: Control) -> Control:
    return item.get_node("Field") as Control if item.has_node("Field") else item

static func material_slot(item: Control) -> StringName:
    if item is AetherglassProgressBar or item is AetherglassCapacity:
        return &"fill_material"
    if item is AetherglassSlider and item.fill_material != null:
        return &"fill_material"
    if "local_material" in item:
        return &"local_material"
    return &""

static func appearance(item: Control) -> AetherglassMaterial:
    var slot := material_slot(item)
    if slot == &"": return null
    var result: AetherglassMaterial = item.get(slot)
    if result == null and "shared_material" in item:
        result = item.get("shared_material")
    return result

## Runtime inputs are deliberately shared by make_local(). A layout instead
## needs one driver per reactive surface, including overlay-only materials.
static func isolated(source: AetherglassMaterial) -> AetherglassMaterial:
    var local := source.make_local()
    var layers := local.get_visualizers()
    if not layers.is_empty():
        var driver := AetherglassVisualizerInput.new()
        for layer in layers: layer.input = driver
        if local.visualizer == null: local.set_visualizers(layers)
    return local

## The layout owns the per-instance material copy used here.
func apply(item: Control, level: float) -> void:
    var node := content(item)
    match response:
        Response.VALUE, Response.PUBLISH:
            if node is Range:
                var end: float = node.max_value - node.page
                var value: float = lerpf(node.min_value, end, level)
                if not node is ProgressBar:
                    node.set_value_no_signal(value)
                else:
                    node.value = value
            elif node is AetherglassCapacity:
                node.set_capacity(level * node.maximum_amount, node.maximum_amount)
            elif node is BaseButton and node.toggle_mode:
                # An explicit off input must stay off, even at threshold zero.
                node.set_pressed_no_signal(level >= threshold and (response != Response.PUBLISH or level > 0.0))
            var material := appearance(item)
            if material != null:
                for look in material.get_visualizers():
                    look.input.set_scalar(level)
        Response.SHOW, Response.WARN:
            item.visible = level < threshold if response == Response.WARN else level >= threshold
        Response.ENABLE:
            if node is BaseButton: node.disabled = level < threshold
            elif "editable" in node: node.editable = level >= threshold
        Response.READOUT:
            if node is Label:
                node.text = "%d%%" % roundi(level * 100.0)
        _:
            var material := appearance(item)
            if material == null: return
            match response:
                Response.TINT:
                    material.tint_strength = level
                Response.FROST:
                    if material.glass_style != null:
                        material.glass_style.frosting = level
                        if level > 0 and not material.glass_style.diffusion_enabled:
                            material.glass_style.diffusion_enabled = true
                Response.EDGE_BELOW:
                    if material.effects != null:
                        material.effects.edge_on_interaction = false
                        material.effects.edge_light_enabled = level < threshold
                Response.PATTERN:
                    for look in material.get_visualizers():
                        look.input.set_scalar(level)
                        if look.mapping == AetherglassVisualizer.Mapping.EVENT:
                            look.input.pulse(level)
