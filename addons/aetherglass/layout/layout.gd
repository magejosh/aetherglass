class_name AetherglassLayout
extends Control
## An ordinary tree of editable Controls. Only connected channels receive updates.
signal state_changed(channel: StringName, level: float)
signal action(control: StringName, value: Variant)

@export var initial_state: Dictionary[String, float] = {}
@export var reactions: Array[AetherglassReaction] = []

# Authoring instances show the nodes' own properties without applying game state.
var designing := false
var _targets := {}
var _levels := {}

func _ready() -> void:
    if designing: return
    var publishers := {}
    var isolated := {}
    for reaction in reactions:
        if reaction == null or reaction.channel == &"" or reaction.target.is_empty(): continue
        var item := get_node_or_null(reaction.target) as Control
        if item == null or not is_ancestor_of(item): continue
        var key := reaction.channel
        if not _targets.has(key): _targets[key] = []
        _targets[key].append([reaction, item])
        if reaction.response == AetherglassReaction.Response.PUBLISH:
            publishers[item] = key
        # Editing the exported theme must not unintentionally couple instances.
        if not isolated.has(item) and reaction.response in [
            AetherglassReaction.Response.VALUE, AetherglassReaction.Response.PUBLISH,
            AetherglassReaction.Response.TINT, AetherglassReaction.Response.FROST,
            AetherglassReaction.Response.EDGE_BELOW, AetherglassReaction.Response.PATTERN
        ]:
            var material := AetherglassReaction.appearance(item)
            if material != null:
                item.set(AetherglassReaction.material_slot(item), AetherglassReaction.isolated(material))
                isolated[item] = true
    _bind_controls(self, publishers)
    for key: StringName in _targets:
        if initial_state.has(String(key)): set_state(key, initial_state[String(key)])

func _bind_controls(parent: Node, publishers: Dictionary) -> void:
    for child in parent.get_children():
        if child is AetherglassLayout: continue
        if child is Control and (child.has_meta("design_kind") or publishers.has(child)):
            var node := AetherglassReaction.content(child)
            if child is AetherglassMaterialPanel and child.interaction_target == null:
                child.interaction_target = child if node is Label else node
            var key: StringName = publishers.get(child, &"")
            if node is OptionButton:
                node.item_selected.connect(_notify.bind(child.name))
            elif node is ColorPickerButton:
                node.color_changed.connect(_notify.bind(child.name))
            elif node is BaseButton:
                if node.toggle_mode:
                    node.toggled.connect(_toggle.bind(child.name, key))
                else:
                    node.pressed.connect(_notify.bind(true, child.name))
            elif node is Range and not node is ProgressBar:
                node.value_changed.connect(_amount.bind(child.name, key, node))
            elif node is LineEdit:
                node.text_submitted.connect(_notify.bind(child.name))
            elif node is TextEdit:
                node.text_changed.connect(_text.bind(node, child.name))
        _bind_controls(child, publishers)

func _notify(value: Variant, id: StringName) -> void:
    action.emit(id, value)

func _text(node: TextEdit, id: StringName) -> void:
    action.emit(id, node.text)

func _toggle(on: bool, id: StringName, key: StringName) -> void:
    if key != &"": set_state(key, 1.0 if on else 0.0)
    action.emit(id, on)

func _amount(value: float, id: StringName, key: StringName, node: Range) -> void:
    if key != &"": set_state(key, node.ratio)
    action.emit(id, value)

func get_state(channel: StringName, fallback := 0.0) -> float:
    return _levels.get(channel, fallback)

## Call from a host event after ready. Unknown channels and invalid inputs do nothing.
func set_state(channel: StringName, level: float) -> bool:
    if not is_finite(level) or not _targets.has(channel): return false
    level = clampf(level, 0.0, 1.0)
    if _levels.has(channel) and _levels[channel] == level: return true
    _levels[channel] = level
    for pair: Array in _targets[channel]:
        if is_instance_valid(pair[1]) and is_ancestor_of(pair[1]):
            pair[0].apply(pair[1], level)
    state_changed.emit(channel, level)
    return true
