@tool
class_name AetherglassVisualizerInput
extends RefCounted
## Share one driver between materials to sample one spectrum and clock.
## Runtime signals and audio links are deliberately absent from saved presets.
signal sampled

const BINS := [35.0, 70.0, 110.0, 170.0, 280.0, 460.0, 760.0, 1250.0, 2000.0, 3200.0, 5200.0, 8400.0, 13500.0]
const AUDIO_INTERVAL := 1.0 / 30.0

## Time constants in seconds. Zero makes a transition immediate.
var attack := 0.05
var release := 0.22
var pulse_decay := 0.38
var paused := false:
    set(value):
        paused = value
        _sync_clock()

var levels := Vector3.ZERO
var impulse := 0.0
var elapsed := 0.0
var spectrum := PackedFloat32Array()
var _target := Vector3.ZERO
var _peak := 0.0
var _audio := Vector3.ZERO
var _bus: StringName
var _slot := -1
var _audio_time := 0.0
var _viewers := 0
var _animated := 0
var _clock: SceneTree
# Studio auditions every algorithm through one driver. Ordinary games keep
# the smaller shader programs for their chosen effects.
var _preview_all_patterns := false

func _init() -> void:
    spectrum.resize(BINS.size() - 1)

func set_scalar(value: float) -> void:
    _target = Vector3.ONE * _unit(value)
    _sync_clock()

func set_vector(value: Vector3) -> void:
    _target = Vector3(_unit(value.x), _unit(value.y), _unit(value.z))
    _sync_clock()

func pulse(strength := 1.0) -> void:
    _peak = maxf(_peak, _unit(strength))
    _sync_clock()

## Use the first enabled SpectrumAnalyzer on this bus. Never edit a host's mix.
func listen_to_bus(bus: StringName) -> bool:
    stop_listening()
    var index := AudioServer.get_bus_index(bus)
    if index < 0 or AudioServer.is_bus_bypassing_effects(index):
        return false
    for i in AudioServer.get_bus_effect_count(index):
        if AudioServer.is_bus_effect_enabled(index, i) and AudioServer.get_bus_effect(index, i) is AudioEffectSpectrumAnalyzer:
            _slot = i
            _bus = bus
            _audio_time = AUDIO_INTERVAL
            _sync_clock()
            return true
    return false

func stop_listening() -> void:
    _slot = -1
    _bus = &""
    _audio = Vector3.ZERO
    spectrum.fill(0.0)
    _sync_clock()

func _subscribe(callback: Callable, animated: bool) -> void:
    sampled.connect(callback)
    _viewers += 1
    _animated += int(animated)
    _sync_clock()

func _unsubscribe(callback: Callable, animated: bool) -> void:
    sampled.disconnect(callback)
    _viewers -= 1
    _animated -= int(animated)
    _sync_clock()

func _sync_clock() -> void:
    var active := _viewers > 0 and not paused and not Engine.is_editor_hint()
    var moving := _animated > 0 or _slot >= 0 or levels != _target or impulse > 0.0 or _peak > 0.0
    if active and moving:
        if _clock == null:
            _clock = Engine.get_main_loop() as SceneTree
            _clock.process_frame.connect(_tick)
    elif _clock != null:
        _clock.process_frame.disconnect(_tick)
        _clock = null

func _tick() -> void:
    var delta := _clock.root.get_process_delta_time()
    if _animated > 0:
        elapsed += delta
    if _slot >= 0:
        _audio_time += delta
        if _audio_time >= AUDIO_INTERVAL:
            _sample_audio(_audio_time)
            _audio_time = fmod(_audio_time, AUDIO_INTERVAL)
    var goal := _target.max(_audio)
    for i in 3:
        levels[i] = _smooth(levels[i], goal[i], delta)
    if impulse > 0.0:
        impulse = impulse * exp(-delta / pulse_decay) if pulse_decay > 0.0 and is_finite(pulse_decay) else 0.0
    impulse = maxf(_peak, impulse)
    _peak = 0.0
    if impulse < 0.0001:
        impulse = 0.0
    sampled.emit()
    if _animated == 0 and _slot < 0:
        _sync_clock()

func _sample_audio(delta: float) -> void:
    var index := AudioServer.get_bus_index(_bus)
    if index < 0 or _slot >= AudioServer.get_bus_effect_count(index):
        stop_listening()
        return
    var analyzer := AudioServer.get_bus_effect_instance(index, _slot) as AudioEffectSpectrumAnalyzerInstance
    if analyzer == null or AudioServer.is_bus_bypassing_effects(index) or not AudioServer.is_bus_effect_enabled(index, _slot):
        stop_listening()
        return
    _audio = Vector3.ZERO
    for i in spectrum.size():
        var magnitude := analyzer.get_magnitude_for_frequency_range(BINS[i], BINS[i + 1])
        var amplitude := maxf(magnitude.x, magnitude.y)
        var level := clampf((linear_to_db(maxf(amplitude, 0.00001)) + 55.0) / 50.0, 0.0, 1.0)
        spectrum[i] = _smooth(spectrum[i], level, delta)
        var band := i >> 2
        _audio[band] = maxf(_audio[band], level)

func _smooth(value: float, goal: float, delta: float) -> float:
    var seconds := attack if goal > value else release
    if seconds <= 0.0 or not is_finite(seconds) or absf(goal - value) < 0.0001:
        return goal
    return lerpf(goal, value, exp(-delta / seconds))

static func _unit(value: float) -> float:
    return clampf(value, 0.0, 1.0) if is_finite(value) else 0.0
