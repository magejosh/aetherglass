extends SceneTree
## Run with --headless for resource updates, or --disable-vsync for the rendered showcase.
const SHOWCASE = preload("res://demo/showcase/showcase.tscn")
const FRAMES := 150
const WARM_UP := 45

class Meter extends AetherglassMaterialPanel:
    var refreshes := 0
    var switches := 0

    func _sync_surface() -> void:
        refreshes += 1
        super._sync_surface()

    func measure(material: AetherglassMaterial) -> void:
        shared_material = material
        _glass_material.changed.connect(func(): switches += 1)
        refreshes = 0
        material.effects.brightness = 0.61
        print("brightness refreshes=", refreshes, " shader_changes=", switches)
        refreshes = 0
        switches = 0
        material.tint_strength = 0.5
        print("tint refreshes=", refreshes, " shader_changes=", switches)

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    var ui := SHOWCASE.instantiate()
    root.add_child(ui)
    for i in 6:
        await process_frame
    if DisplayServer.get_name() == "headless":
        var meter := Meter.new()
        var source := AetherglassMaterial.new()
        source.effects.edge_light_enabled = true
        root.add_child(meter)
        meter.measure(source)
        meter.queue_free()
        ui.effect.edge_light_enabled = true
        ui.effect.frost_drift_enabled = true
        _time_edits(ui.shared)
    else:
        await _time_frames(ui)
    ui.queue_free()
    await process_frame
    quit()

func _time_edits(shared: AetherglassMaterial) -> void:
    for key in ["brightness", "tint_strength"]:
        var target: Resource = shared.effects if key == "brightness" else shared
        var samples: Array[float] = []
        for batch in 8:
            var start := Time.get_ticks_usec()
            for i in 64:
                target.set(key, 0.3 if i % 2 == 0 else 0.6)
            if batch > 0:
                samples.append((Time.get_ticks_usec() - start) / 64.0)
        print(key, " us/edit ", JSON.stringify(samples))

func _time_frames(ui: Control) -> void:
    var viewport := root.get_viewport_rid()
    RenderingServer.viewport_set_measure_render_time(viewport, true)
    print("adapter=", RenderingServer.get_video_adapter_name(), " size=", root.size,
        " vsync=", DisplayServer.window_get_vsync_mode())
    for trial in 3:
        for index in 3:
            var mode: String = ["default", "frost", "interactive"][(trial + index) % 3]
            ui.toggles[0].button_pressed = mode != "default"
            ui.toggles[1].button_pressed = mode != "default"
            ui.tint_slider.value = 0
            var frames: Array[float] = []
            var gpu: Array[float] = []
            var previous := 0
            for i in WARM_UP + FRAMES:
                if mode == "interactive":
                    ui.tint_slider.value = 0.5 + 0.45 * sin(i * 0.05)
                await RenderingServer.frame_post_draw
                var now := Time.get_ticks_usec()
                if i >= WARM_UP:
                    frames.append((now - previous) / 1000.0)
                    gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
                previous = now
            var calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
            print("BENCH ", JSON.stringify({"mode":mode, "trial":trial, "draws":calls,
                "wall_ms":_stats(frames), "gpu_ms":_stats(gpu)}))

func _stats(samples: Array[float]) -> Dictionary:
    samples.sort()
    return {"median":samples[FRAMES / 2], "p95":samples[ceili(0.95 * FRAMES) - 1],
        "mean":samples.reduce(func(a, b): return a + b) / samples.size()}
