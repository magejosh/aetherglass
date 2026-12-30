#!/usr/bin/env python3
"""Inspect an installed Aetherglass library or an opt-in Designer Workbench session."""

import argparse
import json
import os
from pathlib import Path
import re
import secrets
import sys
import time


REQUEST_LIMIT = 16 * 1024
RESPONSE_LIMIT = 1024 * 1024


def read_object(raw, limit=RESPONSE_LIMIT):
    if len(raw) > limit:
        raise ValueError(f"JSON exceeds {limit} bytes.")
    value = json.loads(raw.decode("utf-8-sig"))
    if not isinstance(value, dict):
        raise ValueError("Expected one JSON object.")
    return value


def read_file(path):
    with path.open("rb") as stream:
        return read_object(stream.read(RESPONSE_LIMIT + 1))


def declarations(source):
    """Read direct GDScript declarations as text. Do not run an installed game's code."""
    settings = [s.replace("\n", " ").rstrip(":") for s in re.findall(
        r"(?m)^@export(?:_\w+(?:\([^\n]*?\))?)?\s+var[ \t]+[^\n]+", source)]
    return {
        "settings": settings,
        "public_fields": [line.rstrip(":") for line in re.findall(r"(?m)^var [a-zA-Z][^\n]*", source)
                          if not any(prop.endswith(line.rstrip(":")) for prop in settings)],
        "methods": [s.rstrip(":") for s in re.findall(r"(?m)^(?:static )?func [a-zA-Z][^\n]*", source)],
        "signals": re.findall(r"(?m)^signal [^\n]+", source),
        "enums": {
            name: [entry.strip() for entry in body.split(",") if entry.strip()]
            for name, body in re.findall(r"(?m)^enum\s+(\w+)\s*\{([^}]*)\}", source)
        },
    }


def catalog(project, symbol=None):
    """Resolve names and resources against this install, including partial/older copies."""
    path = Path(project).expanduser().absolute()
    # A game can link just the add-on from a source checkout. Its own root
    # determines which examples, tests and authoring tools are installed.
    addon = path / "addons/aetherglass"
    if not (addon / "components.json").is_file() and (path / "components.json").is_file():
        addon = path
    root = addon.parent.parent.resolve()
    real_addon = addon.resolve()
    manifest = read_file(addon / "components.json")
    if manifest.get("name") != "Aetherglass":
        raise ValueError("Expected the installed Aetherglass components.json.")
    files = {p.relative_to(addon).as_posix(): p for p in addon.rglob("*")
             if p.is_file() and p.resolve().is_relative_to(real_addon)}
    classes = {}
    for relative, script in sorted(files.items()):
        if script.suffix != ".gd":
            continue
        source = script.read_text(encoding="utf-8-sig")
        name = re.search(r"(?m)^class_name\s+(\w+)", source)
        base = re.search(r"(?m)^extends\s+(\w+)", source)
        if name and base:
            classes[name[1]] = {"class": name[1], "base": base[1], "script": relative,
                                **declarations(source)}

    def present(uri):
        if not isinstance(uri, str) or not uri.startswith("res://"):
            return False
        if uri.startswith("res://addons/aetherglass/"):
            return uri.removeprefix("res://addons/aetherglass/") in files
        file = (root / uri[6:]).resolve()
        return file.is_relative_to(root) and file.is_file()

    def installed(row):
        # A packaged consumer typically omits the source project's demo and tests.
        return {k: v for k, v in row.items() if k != "documentation" and
                (not isinstance(v, str) or not v.startswith("res://") or present(v))}

    issues = []
    components = []
    for row in manifest["components"]:
        name = row["class"]
        entry = classes.get(name, {})
        if entry.get("script") != row["script"] or entry.get("base") != row["base"]:
            issues.append(f"{name} does not match {row['script']}.")
            continue
        components.append({**installed(row), **entry})
    helpers = []
    for name in manifest.get("helpers", []):
        if name in classes:
            helpers.append(classes[name])
        else:
            issues.append(f"Missing helper {name}.")
    shaders = []
    for shader in manifest["shaders"]:
        if shader["file"] in files:
            shaders.append(installed(shader))
        else:
            issues.append(f"Missing shader {shader['file']}.")
    if symbol:
        result = next((r for r in components + helpers if r["class"] == symbol), None)
        if result is None:
            raise ValueError(f"No installed component or helper named {symbol}. Run catalog without --class.")
        return {**result, "ok": not issues, "issues": issues, "addon": str(addon)}

    workbench = "res://demo/workbench/workbench.tscn"
    commands = "res://tools/design.gd"
    result = {
        "ok": not issues, "issues": issues, "name": manifest["name"], "addon": str(addon),
        "feature_id": manifest.get("feature_id"),
        "install": "Copy the entire addons/aetherglass folder into res://addons/aetherglass/ and import in Godot.",
        "usage": "Call the named class's new() or attach its script to the listed base. Paths are add-on relative unless prefixed by res://. Place one AetherglassBackdrop after scenery and before live glass.",
        "editor_plugin_required": manifest.get("editor_plugin_required"),
        "runtime_dependencies": manifest.get("runtime_dependencies"),
        "guide": "README.md" if "README.md" in files else None,
        "examples": sorted(f for f in files if f.startswith("examples/") and f.endswith((".tscn", ".tres"))),
        "workbench": workbench if present(workbench) else None,
        "offline_editor": commands if present(commands) else None,
        "components": components, "helpers": helpers, "shaders": shaders,
    }
    if (root / "PACKAGE.json").is_file() and (root / "VERSION").is_file():
        package = read_file(root / "PACKAGE.json")
        if package.get("name") == "Aetherglass":
            result["package"] = {key: package.get(key) for key in ("version", "feature_id", "source_commit", "local_changes")}
    return result


def live_root():
    if os.getenv("AETHERGLASS_LIVE_DIR"):
        return Path(os.environ["AETHERGLASS_LIVE_DIR"]).expanduser()
    if sys.platform == "win32":
        data = Path(os.environ["APPDATA"]) / "Godot"
    elif sys.platform == "darwin":
        data = Path.home() / "Library/Application Support/Godot"
    else:
        data = Path(os.getenv("XDG_DATA_HOME", Path.home() / ".local/share")) / "godot"
    return data / "app_userdata/Aetherglass Demo/workbench/live"


def metadata(directory):
    if not re.fullmatch("[0-9a-f]{16}", directory.name) or directory.resolve() != directory:
        raise ValueError("Invalid live session ID or folder.")
    path = directory / "session.json"
    stamp = directory / "active"
    # Opening a newly published file can briefly fail on Windows. Only
    # retry discovery. No command has been written at this point.
    for attempt in range(6):
        try:
            last_seen = (stamp if stamp.is_file() else path).stat().st_mtime
            if time.time() - last_seen > 35:
                raise ValueError("Live session inactive. Check Live edits and the session ID.")
            info = read_file(path)
            break
        except PermissionError:
            if attempt == 5:
                raise
            time.sleep(0.08)
        except FileNotFoundError as exc:
            raise ValueError("Live session closed. List sessions again.") from exc
    if info.get("protocol") != 1 or info.get("session") != directory.name:
        raise ValueError("Session metadata mismatch. Run sessions again.")
    return info


def sessions(root):
    active = []
    if root.is_dir():
        for path in sorted(root.iterdir()):
            try:
                active.append(metadata(path))
            except (OSError, ValueError):
                continue  # A session may close during enumeration.
    return {"ok": True, "directory": str(root), "sessions": active}


def request(root, args):
    if not re.fullmatch("[0-9a-f]{16}", args.session):
        raise ValueError("Specify one 16-character session ID from sessions.")
    directory = root / args.session
    metadata(directory)
    token = secrets.token_hex(8)
    payload = {"protocol": 1, "session": args.session, "request": token, "verb": args.command}
    if args.command == "apply":
        raw = sys.stdin.buffer.read(REQUEST_LIMIT + 1) if args.op == "-" else args.op.encode("utf-8")
        payload.update(layout_id=args.layout, revision=args.revision, operation=read_object(raw, REQUEST_LIMIT))
    payload["expires"] = time.time() + 12
    encoded = json.dumps(payload, allow_nan=False, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    if len(encoded) > REQUEST_LIMIT:
        raise ValueError("Request exceeds 16 KiB. Split the change into smaller edits.")
    temp = directory / (token + ".tmp")
    message = directory / (token + ".request")
    response = directory / (token + ".reply")
    stream = temp.open("xb")
    try:
        with stream:
            stream.write(encoded)
        temp.rename(message)
        end = time.monotonic() + 12
        while time.monotonic() < end:
            # Windows can briefly lock a newly renamed reply. Wait on this
            # request ID only. Resubmitting could apply a successful edit twice.
            try:
                if response.is_file():
                    reply = read_file(response)
                    if reply.get("session") != args.session or reply.get("request") != token:
                        raise ValueError("Unexpected response. Inspect the layout before retrying.")
                    return reply
            except PermissionError:
                time.sleep(0.06)
                continue
            if not (directory / "session.json").exists():
                raise ValueError("Live edits stopped. Reconnect and inspect before retrying.")
            time.sleep(0.06)
        raise ValueError("Workbench timed out. Inspect before retrying to avoid a duplicate change.")
    finally:
        for path in (temp, message, response):
            try:
                path.unlink(missing_ok=True)
            except PermissionError:
                # Godot removes remaining protocol files when the session closes.
                # An expired request is rejected even if its removal was delayed.
                pass


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--live-dir", type=Path, help="Workbench live directory shown by the app")
    commands = parser.add_subparsers(dest="command", required=True)
    inventory = commands.add_parser("catalog", help="Read installed scripts and the component manifest")
    inventory.add_argument("--project", default=".", help="Project root, unpacked package or add-on directory")
    inventory.add_argument("--class", dest="symbol", help="One installed class, e.g. AetherglassMaterial")
    commands.add_parser("sessions", help="Show local sessions with Live edits enabled")
    for command in ("describe", "inspect", "apply"):
        sub = commands.add_parser(command, help={"describe": "Get supported kinds, fields and operations",
            "inspect": "Read the active document", "apply": "Apply one revision-checked edit"}[command])
        sub.add_argument("session", help="Exact ID shown by sessions")
        if command == "apply":
            sub.add_argument("--layout", required=True, help="layout_id returned by inspect")
            sub.add_argument("--revision", required=True, type=int, help="revision returned by inspect")
            sub.add_argument("--op", required=True, help="One JSON object, or - for UTF-8 JSON on stdin")
    args = parser.parse_args()
    try:
        if args.command == "catalog":
            result = catalog(args.project, args.symbol)
        else:
            root = (args.live_dir or live_root()).resolve()
            result = sessions(root) if args.command == "sessions" else request(root, args)
    except (OSError, ValueError, KeyError, TypeError, RecursionError) as exc:
        result = {"ok": False, "error": str(exc)}
    print(json.dumps(result, indent=2))
    return 0 if result.get("ok") else 1


if __name__ == "__main__":
    raise SystemExit(main())
