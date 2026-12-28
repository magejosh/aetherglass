extends VBoxContainer
## Only this demo knows what the four values mean.
@export_group("Actions")
@export_range(1, 100, 1) var damage := 24.0
@export_range(1, 100, 1) var spell_cost := 20.0
@export_range(1, 100, 1) var guard_strength := 35.0
@export_range(1, 100, 1) var combat_step := 18.0

@export_group("Responses")
@export_range(0.0, 1.0, 0.01) var danger_ratio := 0.35
## Assign the effect property to change when health crosses the threshold.
@export var low_health_light: AetherglassEffectBinding
## Targets the visualizer whose speed increases with combat.
@export var combat_speed: AetherglassEffectBinding
@export_range(0.0, 3.0, 0.05) var extra_speed := 1.9

@onready var health: AetherglassProgressBar = %Health
@onready var mana: AetherglassProgressBar = %Mana
@onready var shield: AetherglassProgressBar = %Shield
@onready var combat: AetherglassProgressBar = %Combat
var _initial: Dictionary[AetherglassProgressBar, float] = {}
var _base_speed: float

func _ready() -> void:
    if combat_speed != null and combat_speed.target is AetherglassVisualizer:
        _base_speed = combat_speed.target.speed
    for bar: AetherglassProgressBar in [health, mana, shield, combat]:
        _initial[bar] = bar.value
        bar.value_changed.connect(_respond.bind(bar))
        _respond(bar.value, bar, false)

func _respond(_value: float, bar: AetherglassProgressBar, pulse := true) -> void:
    if bar.fill_material != null and bar.fill_material.visualizer != null:
        var input := bar.fill_material.visualizer.input
        input.set_scalar(bar.ratio)
        if pulse:
            input.pulse()
    if bar == health and low_health_light != null:
        low_health_light.apply(health.ratio <= danger_ratio)
    elif bar == combat and combat_speed != null:
        combat_speed.apply(_base_speed + combat.ratio * extra_speed)

func _hit() -> void:
    health.value -= damage
    shield.value -= damage
    combat.value += combat_step

func _cast() -> void:
    mana.value -= spell_cost
    combat.value += combat_step

func _guard() -> void:
    shield.value += guard_strength
    combat.value -= combat_step

func _reset() -> void:
    for bar in _initial:
        bar.value = _initial[bar]
