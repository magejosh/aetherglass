@tool
class_name AetherglassEffectBinding
extends Resource
## Bind a host signal to one exported appearance setting or custom shader uniform.
## The binding holds a concrete Resource. Call apply() once for the initial value.
@export_custom(PROPERTY_HINT_RESOURCE_TYPE, "AetherglassStyle,AetherglassEffectStyle,AetherglassMaterial,AetherglassVisualizer,ShaderMaterial")
var target: Resource:
    set(value):
        if target == value: return
        if target is ShaderMaterial:
            target.property_list_changed.disconnect(_resolve)
        target = value
        if target is ShaderMaterial:
            target.property_list_changed.connect(_resolve)
        _resolve()
@export var parameter: StringName:
    set(value):
        parameter = value
        _resolve()

var _names := PackedStringArray()
var _key: StringName
var _type: int = TYPE_NIL
var _shader: Shader
var _minimum := -INF
var _maximum := INF
var _enum := PackedInt32Array()

func _init(resource: Resource = null, field: StringName = &"") -> void:
    parameter = field
    target = resource

func _validate_property(property: Dictionary) -> void:
    if property.name == "parameter" and not _names.is_empty():
        property.hint = PROPERTY_HINT_ENUM
        property.hint_string = ",".join(_names)

func _resolve() -> void:
    var shader: Shader = target.shader if target is ShaderMaterial else null
    if shader != _shader:
        if _shader != null: _shader.changed.disconnect(_resolve)
        _shader = shader
        if _shader != null: _shader.changed.connect(_resolve)
    _names.clear()
    _key = &""
    _minimum = -INF
    _maximum = INF
    _enum.clear()
    if target is AetherglassStyle or target is AetherglassEffectStyle or target is AetherglassMaterial or target is AetherglassVisualizer or (_shader != null and not _shader.code.is_empty()):
        for field in target.get_property_list():
            if (field.usage & PROPERTY_USAGE_EDITOR) == 0: continue
            var label: String = field.name
            if target is ShaderMaterial:
                if not label.begins_with("shader_parameter/"): continue
                label = label.trim_prefix("shader_parameter/")
            elif (field.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
                continue
            var palette: bool = target is AetherglassEffectStyle and field.type in [TYPE_PACKED_COLOR_ARRAY, TYPE_PACKED_FLOAT32_ARRAY]
            if not palette and field.type not in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_COLOR, TYPE_VECTOR2, TYPE_VECTOR3, TYPE_VECTOR4]:
                continue
            _names.append(label)
            if label != parameter: continue
            _key = field.name
            _type = field.type
            var hints: PackedStringArray = field.hint_string.split(",")
            if field.hint == PROPERTY_HINT_RANGE and hints.size() >= 2:
                if "or_less" not in hints: _minimum = hints[0].to_float()
                if "or_greater" not in hints: _maximum = hints[1].to_float()
            elif field.hint == PROPERTY_HINT_ENUM:
                for i in hints.size():
                    _enum.append(hints[i].get_slice(":", 1).to_int() if ":" in hints[i] else i)
    notify_property_list_changed()

## Reject unknown names, incompatible types and non-finite scalar/vector/color values.
## Native range hints and the Resource's existing setters govern valid values.
func apply(value: Variant) -> bool:
    if _key == &"": return false
    if _type == TYPE_FLOAT and typeof(value) == TYPE_INT:
        value = float(value)
    if typeof(value) != _type: return false
    match _type:
        TYPE_FLOAT:
            if not is_finite(value): return false
            value = clampf(value, _minimum, _maximum)
        TYPE_INT:
            if not _enum.is_empty() and not _enum.has(value): return false
            if value < _minimum: value = int(_minimum)
            if value > _maximum: value = int(_maximum)
        TYPE_COLOR:
            if not (is_finite(value.r) and is_finite(value.g) and is_finite(value.b) and is_finite(value.a)): return false
        TYPE_VECTOR2, TYPE_VECTOR3, TYPE_VECTOR4:
            if not value.is_finite(): return false
    if target.get(_key) != value:
        target.set(_key, value)
    return true
