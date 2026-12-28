extends SceneTree
## Source-only helpers. The installed-package smoke test runs without this file.
var checks := 0
var failures := 0

func _initialize() -> void:
    call_deferred("run")

func check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failures += 1
        push_error(label)

func frames(count: int = 3) -> void:
    for frame in count:
        await process_frame

func send_key(code: Key) -> void:
    for down in [true, false]:
        var event := InputEventKey.new()
        event.keycode = code
        event.pressed = down
        root.push_input(event, true)

func finish(title: String) -> void:
    print("%s: %d checks, %d failures" % [title, checks, failures])
    quit(1 if failures else 0)
