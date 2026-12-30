extends Timer
## Opt-in local session for the visible Designer Workbench only.
## The Workbench owns the document, validation, undo history and screen updates.
signal changed
signal applied(summary: String)

const ROOT := "user://workbench/live"
const REQUEST_LIMIT := 16384
const RESPONSE_LIMIT := 1048576
const FIELDS = preload("res://demo/workbench/fields.gd").OPERATIONS

var session_id := ""
var error := ""
var _directory := ""
var _renew_at := 0
var _host: Control
var _describe: Callable
var _inspect: Callable
var _execute: Callable


func _ready() -> void:
    _host = get_parent() as Control
    _describe = Callable(_host, &"describe")
    _inspect = Callable(_host, &"inspect")
    _execute = Callable(_host, &"execute")
    _host.visibility_changed.connect(_visibility_changed)
    wait_time = 0.15
    ignore_time_scale = true
    timeout.connect(_poll)


func _visibility_changed() -> void:
    if not session_id.is_empty() and not _host.is_visible_in_tree():
        set_enabled(false)


func _exit_tree() -> void:
    _close()


func folder() -> String:
    return ProjectSettings.globalize_path(ROOT)


func set_enabled(enabled: bool) -> bool:
    if enabled and not session_id.is_empty():
        return true
    _close()
    error = ""
    if enabled:
        if not is_instance_valid(_host) or not _host.is_visible_in_tree():
            error = "Open Designer Workbench to allow live edits."
        elif not _describe.is_valid() or not _inspect.is_valid() or not _execute.is_valid():
            error = "The Workbench does not expose its editing commands."
        elif not _open():
            _close()
            error = "Cannot start live edits. Check write access to " + folder()
        else:
            start()
    changed.emit()
    return error.is_empty()


func _open() -> bool:
    if DirAccess.make_dir_recursive_absolute(folder()) != OK:
        return false
    var key := Crypto.new().generate_random_bytes(8).hex_encode()
    var path := folder().path_join(key)
    if key.length() != 16 or DirAccess.make_dir_absolute(path) != OK:
        return false
    session_id = key
    _directory = path
    if not _renew(): return false
    return _write("session.json", {
        "protocol": 1, "session": session_id, "pid": OS.get_process_id(),
        "project": ProjectSettings.globalize_path("res://"),
        "engine": Engine.get_version_info().string,
    })


func _renew() -> bool:
    # Session metadata stays immutable while clients read it. Only this
    # timestamp advances, avoiding a read/rename race on Windows.
    _renew_at = Time.get_ticks_msec() + 10000
    var stamp := FileAccess.open(_directory.path_join("active"), FileAccess.WRITE)
    if stamp == null: return false
    stamp.store_64(_renew_at)
    var written := stamp.get_error() == OK
    stamp.close()
    return written


func _close() -> void:
    stop()
    if session_id.is_empty():
        return
    session_id = ""
    var path := _directory
    _directory = ""
    if not DirAccess.dir_exists_absolute(path):
        return
    # A client may still be waiting for a reply. Remove only our protocol files.
    for name in DirAccess.get_files_at(path):
        if name in ["session.json", "session.json.tmp", "active"] or (
            _valid_key(name.get_slice(".", 0)) and name.get_extension() in ["request", "reply", "tmp"]
        ):
            DirAccess.remove_absolute(path.path_join(name))
    DirAccess.remove_absolute(path)


func _valid_key(key: String) -> bool:
    if key.length() != 16:
        return false
    for character in key:
        if character not in "0123456789abcdef":
            return false
    return true


func _write(name: String, data: Dictionary) -> bool:
    var bytes := JSON.stringify(data).to_utf8_buffer()
    if bytes.size() > RESPONSE_LIMIT:
        return false
    var path := _directory.path_join(name)
    var temp := path + ".tmp"
    var file := FileAccess.open(temp, FileAccess.WRITE)
    if file == null:
        return false
    file.store_buffer(bytes)
    var written := file.get_error() == OK
    file.close()
    return written and DirAccess.rename_absolute(temp, path) == OK


func _poll() -> void:
    if session_id.is_empty() or not _host.is_visible_in_tree():
        return
    if Time.get_ticks_msec() >= _renew_at and not _renew():
        _close()
        error = "Live edits stopped. Check write access to " + folder()
        changed.emit()
        return
    # Read at most one bounded request per tick. The filename never comes from JSON.
    for name in DirAccess.get_files_at(_directory):
        var key := name.trim_suffix(".request")
        if key == name or not _valid_key(key):
            continue
        var path := _directory.path_join(name)
        var source := FileAccess.open(path, FileAccess.READ)
        if source == null:
            return
        var size := source.get_length()
        var text := source.get_buffer(size).get_string_from_utf8() if size > 0 and size <= REQUEST_LIMIT else ""
        source.close()
        # Claim the operation before executing. Failed IO must never replay it.
        if DirAccess.remove_absolute(path) != OK:
            return
        var packet: Variant = JSON.parse_string(text) if not text.is_empty() else null
        var reply := {"ok": false, "error": "Expected one JSON request up to 16 KiB."}
        if packet is Dictionary:
            reply = _answer(packet, key)
        if not session_id.is_empty():
            reply["session"] = session_id
            reply["request"] = key
            if not _write(key + ".reply", reply):
                _close()
                error = "Live edits stopped. The response could not be written. Inspect before retrying."
                changed.emit()
        return


func _answer(packet: Dictionary, key: String) -> Dictionary:
    if (typeof(packet.get("protocol")) not in [TYPE_FLOAT, TYPE_INT] or packet.protocol != 1
            or not packet.get("session") is String or packet.session != session_id
            or not packet.get("request") is String or packet.request != key):
        return {"ok": false, "error": "Session mismatch. List live sessions again."}
    var deadline: Variant = packet.get("expires")
    var now := Time.get_unix_time_from_system()
    if typeof(deadline) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(deadline) or deadline <= now or deadline > now + 20.0:
        return {"ok": false, "error": "Request expired. Inspect the current layout first."}
    match packet.get("verb"):
        "describe":
            var catalog: Dictionary = _describe.call()
            var result := catalog.duplicate()
            result["ok"] = true
            result["live_operations"] = FIELDS
            return result
        "inspect":
            var snapshot: Dictionary = _inspect.call()
            var info := snapshot.duplicate()
            info["ok"] = true
            return info
        "apply":
            return _apply(packet)
        _:
            return {"ok": false, "error": "Choose describe, inspect or apply."}


func _apply(packet: Dictionary) -> Dictionary:
    var before: Dictionary = _inspect.call()
    if before.get("editing", false):
        return {"ok": false, "error": "A local edit is in progress. Inspect again after it finishes."}
    if (not packet.get("layout_id") is String or packet.layout_id != before.layout_id
            or typeof(packet.get("revision")) not in [TYPE_INT, TYPE_FLOAT] or packet.revision != before.revision):
        return {"ok": false, "error": "Layout or revision changed. Inspect before editing.",
            "layout_id": before.layout_id, "revision": before.revision}
    var operation: Variant = packet.get("operation")
    if not operation is Dictionary or not operation.get("op") is String or not FIELDS.has(operation.op):
        return {"ok": false, "error": "Unknown live operation. Use describe for supported edits."}
    # The same validated edit path used by the on-screen controls.
    var result: Dictionary = _execute.call(operation)
    var after: Dictionary = _inspect.call()
    var reply := result.duplicate()
    reply["layout_id"] = after.layout_id
    reply["revision"] = after.revision
    if reply.get("ok", false):
        applied.emit("Live · %s · r%d" % [_summary(operation, reply), after.revision])
    return reply


func _summary(operation: Dictionary, reply: Dictionary) -> String:
    match operation.op:
        "preview": return "Preview on" if operation.enabled else "Preview off"
        "state": return "%s → %s" % [operation.channel, operation.value]
        "canvas": return "Canvas %d × %d" % [operation.width, operation.height]
    var target := str(operation.get("id", reply.get("id", "")))
    var action: String = ("%s %s" % [operation.op.capitalize(), target]).strip_edges()
    if operation.has("props") and not operation.props.is_empty():
        action += " · " + ", ".join(PackedStringArray(operation.props.keys()))
    return action if action.length() <= 64 else action.left(63) + "…"
