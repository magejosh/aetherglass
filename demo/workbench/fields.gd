extends RefCounted
## One vocabulary for the inspector, live discovery and offline scene edits.
const OPERATIONS := {
    "add": ["kind", "id", "props"], "set": ["id", "props", "layer"],
    "select": ["id", "layer"], "duplicate": ["id"], "remove": ["id"],
    "copy": ["id"], "paste": [], "forward": ["id"], "back": ["id"], "studio": ["id"],
    "preview": ["enabled"], "state": ["channel", "value"],
    "canvas": ["width", "height"], "undo": [], "redo": [],
}
const KINDS := {
    "panel": "Panel", "button": "Button", "label": "Label", "progress": "Progress bar",
    "slider": "Slider", "input": "Text field", "icon_button": "Icon button",
    "checkbox": "Check box", "pill": "Status pill", "readout": "Readout",
    "capacity": "Capacity", "warnings": "Warning stack", "text_area": "Text area",
    "choice": "Dropdown", "number": "Number", "color": "Color picker",
    "scroll": "Scroll area", "scrollbar": "Scrollbar", "separator": "Separator",
}
const GROUPS := ["Content", "Layout", "State response", "Material", "Pattern"]
const ANCHORS := {
    "top_left": Vector4.ZERO, "center": Vector4(0.5, 0.5, 0.5, 0.5),
    "top_right": Vector4(1, 0, 1, 0), "bottom_left": Vector4(0, 1, 0, 1),
    "bottom_right": Vector4.ONE, "stretch": Vector4(0, 0, 1, 1),
    "wide_top": Vector4(0, 0, 1, 0), "wide_bottom": Vector4(0, 1, 1, 1),
}
const ANSWERS := {
    "none": "No link", "value": "Follow value", "publish": "Drive channel",
    "tint": "Tint strength", "frost": "Frost", "edge_below": "Light below",
    "enable": "Enable above", "show": "Show above", "warn": "Show below",
    "pattern": "Pattern input", "readout": "Read percent",
}
const PATTERN := [
    "pattern", "enabled", "intensity", "blend", "speed", "pattern_scale", "aspect_correction",
    "mapping", "gain", "gradient", "gradient_strength", "gradient_angle", "quality",
    "shadow", "midtone", "highlight", "stack_limit",
]
const MATERIAL := ["base_color", "base_opacity", "live", "frosting", "opacity", "tint_color", "tint_strength", "corner_radius", "rim_strength", "edge", "hover_only", "brightness", "drift", "drift_amount", "drift_speed"]
const STATE := ["response", "channel", "threshold", "initial"]
const GEOMETRY := ["name", "parent", "anchor", "x", "y", "width", "height"]
const HAS_MATERIAL := ["panel", "button", "icon_button", "checkbox", "progress", "slider", "scrollbar", "input", "text_area", "number", "choice", "capacity", "pill"]
const TEXT := ["button", "label", "checkbox", "input", "text_area", "pill", "readout", "capacity", "warnings", "choice"]
const FONTS := ["button", "label", "checkbox", "input", "text_area", "pill", "readout", "progress", "choice"]
const VALUES := ["progress", "slider", "capacity", "number"]
const FIXED_RADIUS := ["button", "icon_button", "checkbox", "slider", "scrollbar"]
const ALIGN := ["left", "center", "right"]
const ICONS := {
    "capacity": preload("res://addons/aetherglass/icons/capacity.svg"),
    "full": preload("res://addons/aetherglass/icons/full.svg"),
    "warning": preload("res://addons/aetherglass/icons/warning.svg"),
    "over_capacity": preload("res://addons/aetherglass/icons/over_capacity.svg"),
    "aetherglass": preload("res://addons/aetherglass/icons/aetherglass.png"),
}

static func keys(kind: String) -> Array:
    var list := []
    if kind in TEXT: list.append("text")
    if kind in ["input", "text_area"]: list.append("placeholder")
    if kind in FONTS: list.append_array(["font_size", "font_color"])
    if kind in ["label", "readout", "pill"]: list.append("align")
    if kind == "checkbox": list.append("checked")
    if kind == "icon_button": list.append("icon")
    if kind in VALUES: list.append_array(["maximum", "value"])
    if kind == "capacity": list.append_array(["units", "gauge_height"])
    if kind == "scroll": list.append("content_height")
    if kind == "scrollbar": list.append("target")
    if kind == "warnings": list.append("limit")
    if kind == "color": list.append("color")
    if kind != "capacity": list.append("tooltip")
    list.append_array(GEOMETRY)
    list.append_array(STATE)
    if kind in HAS_MATERIAL:
        list.append_array(MATERIAL)
        if kind in FIXED_RADIUS: list.erase("corner_radius")
        list.append_array(PATTERN)
    return list

static func answers(kind: String) -> Array:
    var list := ["none"]
    if kind in VALUES or kind == "checkbox": list.append("value")
    if kind in ["slider", "number", "checkbox"]: list.append("publish")
    if kind in ["label", "readout", "pill"]: list.append("readout")
    if kind in ["button", "icon_button", "checkbox", "input", "text_area", "number", "choice", "color", "slider"]:
        list.append("enable")
    if kind in HAS_MATERIAL: list.append_array(["tint", "frost", "edge_below", "pattern"])
    list.append_array(["show", "warn"])
    return list

static func _choice(label: String, hint: String, options: Array) -> Dictionary:
    return {"label": label, "hint": hint, "type": "choice", "options": options}

static func _number(label: String, hint: String, low := 0.0, high := 1.0, step := 0.01) -> Dictionary:
    return {"label": label, "hint": hint, "type": "number", "min": low, "max": high, "step": step}

static func _field(label: String, hint: String, type := "text") -> Dictionary:
    return {"label": label, "hint": hint, "type": type}

static func catalog() -> Dictionary:
    var fields := {
        "name": _field("Name", "Unique Godot node name and action ID. Use letters, digits or underscores.", "id"),
        "parent": _choice("Inside", "Move into a panel or scroll area. Children move with their parent.", []),
        "anchor": _choice("Anchor", "Choose which edges follow a resized parent. Stretch keeps the current margins.", ANCHORS.keys()),
        "x": _number("X", "Left position in parent pixels.", -8192, 8192, 1),
        "y": _number("Y", "Top position in parent pixels.", -8192, 8192, 1),
        "width": _number("Width", "Requested width in pixels. Controls enforce their minimum size.", 4, 8192, 1),
        "height": _number("Height", "Requested height in pixels. Controls enforce their minimum size.", 4, 8192, 1),
        "text": _field("Text", "Caption or initial text. Separate choices and warning messages with new lines.", "multiline"),
        "placeholder": _field("Hint", "Instruction shown in an empty field."),
        "font_size": _number("Type size", "Font size in pixels.", 8, 120, 1),
        "font_color": _field("Text color", "Text color at rest.", "color"),
        "align": _choice("Align", "Horizontal alignment inside the label.", ALIGN),
        "icon": _choice("Icon", "Bundled icon. Assign your own to Button.icon in Godot.", ICONS.keys()),
        "checked": _field("Checked", "Whether the switch starts on.", "bool"),
        "value": _number("Value", "Initial amount before state is applied.", 0, 1000000, 1),
        "maximum": _number("Maximum", "The amount at full scale.", 1, 1000000, 1),
        "units": _field("Units", "Suffix shown after the amount."),
        "gauge_height": _number("Bar height", "Thickness of the capacity gauge in pixels.", 1, 128, 1),
        "limit": _number("Row limit", "Maximum visible alerts, highest priority first.", 1, 12, 1),
        "color": _field("Swatch", "Initial color presented by this picker.", "color"),
        "content_height": _number("Scroll height", "Height of the scrollable inner surface. Add children with Inside.", 16, 8192, 1),
        "target": _choice("Scroll area", "Link to a scroll area. Clear to use this bar independently.", []),
        "tooltip": _field("Tooltip", "Help shown over this control in Preview and in your game."),
        "response": _choice("Response", "Drive channel sends input. Other responses follow a channel from a control or game.", ANSWERS.keys()),
        "channel": _field("Channel", "Name shared by controls and layout.set_state(). Use an identifier like power.", "id"),
        "threshold": _number("Threshold", "Above includes the threshold. Below excludes it."),
        "initial": _number("Start level", "Shared starting value for this channel. Preview changes leave this intact."),
        "base_color": _field("Base color", "Solid backing under the glass and pattern. Raise Base opacity to see it.", "color"),
        "base_opacity": _number("Base opacity", "Zero lets the background through. One covers the scene but keeps the pattern."),
        "live": _field("Live glass", "Sample the scene behind this surface. Switch off for flat, lower-cost glass.", "bool"),
        "frosting": _number("Frost", "Diffuse the live scene while retaining backing color and light."),
        "opacity": _number("Glass alpha", "Strength of the glass surface. Use Frost to diffuse detail."),
        "tint_color": _field("Tint", "Color mixed into the surface and its pattern.", "color"),
        "tint_strength": _number("Tint mix", "How much the tint recolors the glass."),
        "corner_radius": _number("Radius", "Corner rounding in pixels, limited by the control size.", 0, 64, 1),
        "rim_strength": _number("Rim", "Strength of the reflective outline."),
        "edge": _field("Edge light", "Enable colored highlights along the edge of live glass.", "bool"),
        "hover_only": _field("On hover", "Light only while hovered or focused. Test interactions in Preview.", "bool"),
        "brightness": _number("Brightness", "Strength of the colored edge highlights."),
        "drift": _field("Animate frost", "Vary the haze across the live surface.", "bool"),
        "drift_amount": _number("Variation", "Spread between clearer and cloudier regions."),
        "drift_speed": _number("Frost speed", "Rate of movement across the glass.", 0, 2),
        "layer": _choice("Edit layer", "Select a light by draw order. The backing, glass and other patterns keep their settings.", [1, 2, 3]),
        "pattern": _number("Pattern", "Replace this pattern. Off removes the selected light. Use Layer on to mute it instead.", -1, AetherglassVisualizer.Pattern.size() - 1, 1),
        "enabled": _field("Layer on", "Show or mute this pattern without losing its settings or changing other layers.", "bool"),
        "intensity": _number("Intensity", "Contribution of this pattern. Try 0.04 for subtle motion."),
        "speed": _number("Speed", "Animation multiplier. Zero freezes the clock.", 0, 3),
        "pattern_scale": _number("Scale", "Size of the pattern inside this surface.", 0.4, 2.5),
        "aspect_correction": _number("Aspect", "Reduce to spread a centered pattern across a wide meter. One keeps circular shapes round."),
        "mapping": _choice("Respond to", "Choose an input band. Scalar game levels drive all bands. Pattern input also sends an impulse to Event.", AetherglassVisualizer.Mapping.keys()),
        "gain": _number("Sensitivity", "Strength of incoming state or audio.", 0, 2),
        "blend": _choice("Blend", "Combine this light with the lights below it, from back to front.", AetherglassVisualizer.Blend.keys()),
        "gradient": _choice("Gradient", "Redistribute the effect across the surface.", AetherglassVisualizer.GradientMode.keys()),
        "gradient_strength": _number("Depth", "Attenuate one part of this pattern. Zero restores uniform intensity."),
        "gradient_angle": _number("Direction", "Turn a linear or drifting gradient clockwise in degrees.", 0, 360, 1),
        "quality": _choice("Quality", "Choose full detail, economy or still.", AetherglassVisualizer.Quality.keys()),
        "shadow": _field("Shadows", "Dark pattern color.", "color"),
        "midtone": _field("Midtones", "Middle pattern color.", "color"),
        "highlight": _field("Highlights", "Brightest pattern accents.", "color"),
        "stack_limit": _number("Stack limit", "Maximum combined light for two or three patterns from Studio."),
    }
    for key in fields:
        fields[key].group = group(key)
    return fields

static func group(key: String) -> String:
    if key in GEOMETRY: return GROUPS[1]
    if key in STATE: return GROUPS[2]
    if key in MATERIAL: return GROUPS[3]
    if key == "layer" or key in PATTERN: return GROUPS[4]
    return GROUPS[0]

static func valid_id(value: Variant) -> bool:
    return value is String and value.length() <= 64 and value.is_valid_identifier()

static func validate(field: Dictionary, value: Variant) -> String:
    match field.type:
        "id":
            if not valid_id(value): return field.label + " needs a short identifier without spaces."
        "text", "multiline":
            if not value is String or value.length() > (2048 if field.type == "multiline" else 256):
                return field.label + " needs a short string."
        "color":
            if not value is String or value.length() != 7 or not value.begins_with("#") or not Color.html_is_valid(value):
                return field.label + " needs #RRGGBB."
        "bool":
            if not value is bool: return field.label + " needs true or false."
        "choice":
            if not value is String or not value in field.options: return "Invalid choice for " + field.label + "."
        "number":
            if typeof(value) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(value) or value < field.min or value > field.max:
                return "%s must be between %s and %s." % [field.label, field.min, field.max]
            if field.step == 1 and value != roundf(value): return field.label + " needs an integer."
    return ""
