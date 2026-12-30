extends RefCounted
## Read or edit native node properties. The inspector never persists a second model.
const Fields = preload("res://demo/workbench/fields.gd")
const Reaction = preload("res://addons/aetherglass/layout/reaction.gd")
const STYLE_KEYS := ["frosting", "opacity", "corner_radius", "rim_strength"]
const LIGHT_KEYS := ["brightness", "drift_amount", "drift_speed"]
const COLOR_KEYS := ["shadow", "midtone", "highlight"]
const ENUMS := {"blend": AetherglassVisualizer.Blend, "quality": AetherglassVisualizer.Quality, "gradient": AetherglassVisualizer.GradientMode, "mapping": AetherglassVisualizer.Mapping}

static func kind(item: Control) -> String:
    return item.get_meta("design_kind", "")

static func parent_id(item: Control) -> String:
    var container := item.get_parent()
    if container == null or container is AetherglassLayout: return ""
    return String(container.get_parent().name)

static func anchor(item: Control) -> String:
    var current := Vector4(item.anchor_left, item.anchor_top, item.anchor_right, item.anchor_bottom)
    var found: Variant = Fields.ANCHORS.find_key(current)
    return "top_left" if found == null else found

static func extent(parent: Control) -> Vector2:
    if parent is AetherglassLayout: return parent.size
    var size := rect(parent).size
    if parent is ScrollContainer: size.y = maxf(size.y, parent.get_node("Content").custom_minimum_size.y)
    return size

static func parent_extent(item: Control) -> Vector2:
    if item.get_parent() == null: return Vector2.ZERO
    var owner_node := item.get_parent()
    if owner_node is AetherglassLayout: return owner_node.size
    return extent(owner_node.get_parent())

# Off-tree Containers have not laid out their content yet. Use the native
# offsets and the design surface instead of the running viewport dimensions.
static func rect(item: Control) -> Rect2:
    var size := parent_extent(item)
    var origin := Vector2(item.offset_left, item.offset_top) + Vector2(item.anchor_left, item.anchor_top) * size
    var end := Vector2(item.offset_right, item.offset_bottom) + Vector2(item.anchor_right, item.anchor_bottom) * size
    return Rect2(origin, end - origin)

static func position_at(item: Control, box: Rect2, mode: String) -> void:
    var anchors: Vector4 = Fields.ANCHORS[mode]
    var size := parent_extent(item)
    for side in 4: item.set_anchor(side, anchors[side], false, true)
    item.offset_left = box.position.x - anchors.x * size.x
    item.offset_top = box.position.y - anchors.y * size.y
    item.offset_right = box.end.x - anchors.z * size.x
    item.offset_bottom = box.end.y - anchors.w * size.y

static func _hex(color: Color) -> String:
    return "#" + color.to_html(false).to_upper()

static func read(item: Control, layer := 1) -> Dictionary:
    var type := kind(item)
    var node := Reaction.content(item)
    var box := rect(item)
    var result := {
        "name": String(item.name), "parent": parent_id(item), "anchor": anchor(item),
        "x": box.position.x, "y": box.position.y, "width": box.size.x, "height": box.size.y,
        "tooltip": node.tooltip_text if not node.tooltip_text.is_empty() else item.tooltip_text,
    }
    if type in Fields.FONTS:
        result.font_size = node.get_theme_font_size("font_size") if node.has_theme_font_size_override("font_size") else (15 if type == "progress" else 16)
        result.font_color = _hex(node.get_theme_color("font_color")) if node.has_theme_color_override("font_color") else "#FFFFFF"
    if type in Fields.VALUES and node is Range:
        result.value = node.value
        result.maximum = node.max_value
    match type:
        "label", "readout", "pill":
            result.align = Fields.ALIGN[clampi(node.horizontal_alignment, 0, 2)]
            result.text = node.text
        "checkbox", "button":
            result.text = node.text
            if type == "checkbox": result.checked = node.button_pressed
        "icon_button":
            result.icon = Fields.ICONS.find_key(node.icon)
            if result.icon == null: result.icon = "capacity"
        "input", "text_area":
            result.text = node.text
            result.placeholder = node.placeholder_text
        "choice":
            var options := PackedStringArray()
            for i in node.item_count: options.append(node.get_item_text(i))
            result.text = "\n".join(options)
        "color": result.color = _hex(node.color)
        "warnings":
            result.text = node.initial_messages
            result.limit = node.limit
        "capacity":
            result.text = node.caption
            result.value = node.current_amount
            result.maximum = node.maximum_amount
            result.units = node.units
            result.gauge_height = node.gauge_height
        "scroll": result.content_height = item.get_node("Content").custom_minimum_size.y
        "scrollbar": result.target = String(node.scroll_target.name) if is_instance_valid(node.scroll_target) else ""
    if type in Fields.HAS_MATERIAL:
        var material := Reaction.appearance(item)
        result.merge(read_material(material if material != null else AetherglassMaterial.new(), layer))
    if type == "capacity": result.erase("tooltip")
    if type in Fields.FIXED_RADIUS: result.erase("corner_radius")
    return result

static func read_layer(look: AetherglassVisualizer) -> Dictionary:
    var result := {}
    for key in Fields.PATTERN:
        if key == "stack_limit": continue
        var value: Variant = look.get(key)
        if key in COLOR_KEYS: result[key] = _hex(value)
        elif key in ENUMS: result[key] = ENUMS[key].find_key(value)
        else: result[key] = value
    return result

static func read_material(material: AetherglassMaterial, layer := 1) -> Dictionary:
    var glass := material.glass_style if material.glass_style != null else AetherglassStyle.new()
    var light := material.effects if material.effects != null else AetherglassEffectStyle.new()
    var layers := material.get_visualizers()
    var result := {
        "live": glass.live_backdrop, "base_color": _hex(material.base_color), "base_opacity": material.base_opacity,
        "tint_color": _hex(material.tint_color), "tint_strength": material.tint_strength,
        "edge": light.edge_light_enabled, "hover_only": light.edge_on_interaction,
        "drift": light.frost_drift_enabled and light.motion_enabled, "pattern": -1, "_layers": layers.size(),
        "_responds": false, "_patterns": [],
        "stack_limit": material.stack_limit,
    }
    for key in STYLE_KEYS: result[key] = glass.get(key)
    for key in LIGHT_KEYS: result[key] = light.get(key)
    if not glass.diffusion_enabled: result.frosting = 0.0
    for look in layers:
        result._patterns.append(look.pattern)
        if (look.enabled and look.quality != AetherglassVisualizer.Quality.STILL and look.intensity > 0 and look.gain > 0
            and glass.opacity > 0 and (layers.size() < 2 or material.stack_limit > 0)):
            result._responds = true
    if not layers.is_empty():
        result.layer = clampi(layer, 1, layers.size())
        result.merge(read_layer(layers[result.layer - 1]), true)
        if result.layer == 1: result.erase("blend")
    return result

static func local(source: AetherglassMaterial) -> AetherglassMaterial:
    var material := Reaction.isolated(source) if source != null else AetherglassMaterial.new()
    if material.glass_style == null: material.glass_style = AetherglassStyle.new()
    if material.effects == null: material.effects = AetherglassEffectStyle.new()
    return material

static func write(item: Control, changes: Dictionary, reuse_material := false, layer := 1) -> void:
    var type := kind(item)
    var node := Reaction.content(item)
    if changes.has("maximum"):
        if type == "capacity": node.maximum_amount = changes.maximum
        else: node.max_value = changes.maximum
    var material: AetherglassMaterial
    for key in changes:
        var value: Variant = changes[key]
        match key:
            "tooltip":
                node.tooltip_text = value
                if node != item: item.tooltip_text = value
                if node is Label: node.mouse_filter = Control.MOUSE_FILTER_PASS if not value.is_empty() else Control.MOUSE_FILTER_IGNORE
            "text":
                match type:
                    "choice":
                        node.clear()
                        for option in value.split("\n", false): node.add_item(option)
                        node.select(0)
                    "warnings": node.initial_messages = value
                    "capacity": node.caption = value
                    _: node.text = value
            "font_size": node.add_theme_font_size_override("font_size", int(value))
            "font_color": node.add_theme_color_override("font_color", Color(value))
            "placeholder": node.placeholder_text = value
            "checked": node.button_pressed = value
            "icon": node.icon = Fields.ICONS[value]
            "color": node.color = Color(value)
            "align": node.horizontal_alignment = Fields.ALIGN.find(value)
            "value":
                if type == "capacity": node.current_amount = value
                else: node.value = value
            "units", "limit", "gauge_height": node.set(key, value)
            "content_height": item.get_node("Content").custom_minimum_size.y = value
            _:
                if material == null and (key in Fields.MATERIAL or key in Fields.PATTERN):
                    material = Reaction.appearance(item) if reuse_material else local(Reaction.appearance(item))
    if material != null:
        write_material(material, changes, layer)
        item.set(Reaction.material_slot(item), material)

static func write_material(material: AetherglassMaterial, changes: Dictionary, layer := 1) -> void:
    var layers := material.get_visualizers()
    var index := layer - 1
    var look := layers[index] if index < layers.size() else null
    if "pattern" in changes:
        if changes.pattern == -1:
            if look != null: layers.remove_at(index)
            material.set_visualizers(layers)
        elif look == null or look.pattern != changes.pattern:
            var preset := AetherglassVisualizer.preset(int(changes.pattern))
            if look != null:
                preset.aspect_correction = look.aspect_correction
                preset.mapping = look.mapping
                preset.gain = look.gain
                preset.quality = look.quality
                preset.enabled = look.enabled
            if layers.size() > 1:
                preset.intensity = look.intensity
                preset.blend = look.blend
                preset.gradient = look.gradient
                preset.gradient_strength = look.gradient_strength
                preset.gradient_angle = look.gradient_angle
            if look == null: layers.append(preset)
            else: layers[index] = preset
            look = preset
            material.set_visualizers(layers)
    for key in changes:
        var value: Variant = changes[key]
        match key:
            "base_color", "tint_color": material.set(key, Color(value))
            "base_opacity", "tint_strength", "stack_limit": material.set(key, value)
            "live": material.glass_style.live_backdrop = value
            "edge": material.effects.edge_light_enabled = value
            "hover_only": material.effects.edge_on_interaction = value
            "drift":
                material.effects.frost_drift_enabled = value
                if value: material.effects.motion_enabled = true
            "frosting":
                material.glass_style.frosting = value
                if value > 0: material.glass_style.diffusion_enabled = true
            _:
                if key in STYLE_KEYS: material.glass_style.set(key, value)
                elif key in LIGHT_KEYS: material.effects.set(key, value)
                elif key in Fields.PATTERN and key != "pattern":
                    if key in COLOR_KEYS: value = Color(value)
                    elif key in ENUMS: value = ENUMS[key][value]
                    look.set(key, value)
