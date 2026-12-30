extends SceneTree
## Run in the Aetherglass source project. Input scenes and materials must be trusted.
const Document = preload("res://demo/workbench/document.gd")
const USAGE := {
    "--describe": "Print current schema, usage and available offline operations.",
    "--input": "Optional trusted Workbench .tscn to reopen. The default is an empty layout.",
    "--ops": "Optional UTF-8 JSON array of operations in order.",
    "--studio": "Optional trusted AetherglassMaterial .tres for the studio operation.",
    "--reuse": "Trusted exported component .tscn to supply the paste operation.",
    "--output": "New .tscn to write. Existing files are never overwritten. Omit for inspection.",
    "--component": "Optional ID for exporting only its branch, with a layout root.",
}

func _initialize() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    print(JSON.stringify({"ok": false, "error": message}))
    quit(1)

func _path(value: String) -> String:
    if value.is_absolute_path(): return value.simplify_path()
    return "res://".path_join(value).simplify_path()

func _run() -> void:
    var document := Document.new()
    var args := OS.get_cmdline_user_args()
    if args.is_empty() or args == PackedStringArray(["--describe"]):
        var schema := document.describe()
        schema["usage"].append("Offline state and preview operations are unavailable. Export reactions and drive set_state in your game.")
        schema["operations"] = schema.operations.duplicate()
        schema.operations.erase("state")
        schema.operations.erase("preview")
        schema["options"] = USAGE
        schema["ok"] = true
        print(JSON.stringify(schema))
        quit(0)
        return
    var options := {}
    for i in range(0, args.size(), 2):
        var key := args[i]
        if not USAGE.has(key) or key == "--describe" or options.has(key) or i + 1 >= args.size() or args[i + 1].begins_with("--"):
            _fail("Invalid option or missing argument. Use --describe.")
            return
        options[key] = args[i + 1]
    var source: PackedScene
    if "--input" in options:
        var input := _path(options["--input"])
        if input.get_extension() == "tscn" and FileAccess.file_exists(input): source = load(input) as PackedScene
        if source == null:
            _fail("Expected an existing Workbench layout scene.")
            return
    if not document.open_scene(source):
        _fail("Incompatible Workbench layout.")
        return
    if "--reuse" in options:
        var path := _path(options["--reuse"])
        if path.get_extension() != "tscn" or not FileAccess.file_exists(path) or not document.use_component(load(path) as PackedScene):
            _fail("Expected a Workbench component for --reuse.")
            return
    if "--studio" in options:
        var material := _path(options["--studio"])
        if material.get_extension() == "tres" and FileAccess.file_exists(material):
            document.studio = load(material) as AetherglassMaterial
        if document.studio == null:
            _fail("Expected an AetherglassMaterial resource.")
            return
    if "--ops" in options:
        var path := _path(options["--ops"])
        var edits: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
        if not edits is Array:
            _fail("Expected a UTF-8 JSON array of edits.")
            return
        for i in edits.size():
            var edit: Variant = edits[i]
            if not edit is Dictionary or edit.get("op") in ["preview", "state"]:
                _fail("Operation %d needs an offline design edit." % (i + 1))
                return
            var result := document.execute(edit)
            if not result.ok:
                _fail("Operation %d failed. %s" % [i + 1, result.error])
                return
    var component: String = options.get("--component", "")
    if "--component" in options and ("--output" not in options or component not in document.items):
        _fail("Supply a component ID from this layout and a new --output file.")
        return
    var snapshot := document.inspect()
    if "--output" in options:
        var target := _path(options["--output"])
        if target.get_extension() != "tscn" or FileAccess.file_exists(target):
            _fail("Use a new .tscn output path.")
            return
        var packed := document.component(component) if component != "" else document.packed()
        if packed == null or ResourceSaver.save(packed, target) != OK:
            _fail("Could not save the scene. Check the output directory.")
            return
        snapshot["output"] = target
    snapshot["ok"] = true
    print(JSON.stringify(snapshot))
    quit(0)
