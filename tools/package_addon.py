"""Build and validate one deterministic portable Aetherglass ZIP. Standard library only."""
from pathlib import Path
import hashlib, json, re, subprocess, zipfile

ROOT = Path(__file__).resolve().parents[1]
ADDON = "addons/aetherglass"
FEATURE_ID = "workbench-v1"

# Portable inventory is independent of the checkout contents and the catalog under test.
COMPONENTS = (
    "glass/glass_panel.gd", "glass/effect_panel.gd", "glass/material_panel.gd",
    "capacity/capacity_indicator.gd", "sidebar/sidebar.gd", "sidebar/material_sidebar.gd",
    "widgets/glass_button.gd", "widgets/glass_check_box.gd",
    "widgets/glass_scroll_bar.gd", "widgets/glass_slider.gd", "widgets/glass_progress_bar.gd",
    "layout/layout.gd", "widgets/warning_stack.gd",
)
SOURCES = COMPONENTS + (
    "capacity/capacity_icons.gd", "glass/glass_backdrop.gd", "glass/glass_style.gd",
    "glass/effect_style.gd", "glass/glass_material.gd", "glass/effect_binding.gd",
    "widgets/check_mark.gd", "layout/reaction.gd",
    "widgets/material_binding.gd", "widgets/widget_skin.gd",
    "glass/glass.gdshader", "glass/effect_glass.gdshader", "glass/flat_glass.gdshader",
    "visualizers/visualizer.gd", "visualizers/visualizer_input.gd",
    "visualizers/visualizer_layer.gd", "visualizers/visualizer.gdshader",
)
ASSETS = (
    "LICENSE", "PROVENANCE.md", "README.md", "components.json", "icons/PROVENANCE.md",
    "icons/aetherglass.png", "icons/capacity.svg", "icons/warning.svg", "icons/full.svg", "icons/over_capacity.svg",
    "examples/first_meter.tscn", "examples/quiet_glass.tres",
    "examples/relay.tscn", "examples/control_kit.tscn", "widgets/warning_row.tscn", "themes/layout.tres",
    "icons/default_icons.tres", "themes/default_theme.tres", "themes/frost.tres", "themes/ember.tres",
)
PORTABLE = {
    "LICENSE", "INSTALL.md", "CHANGELOG.md", "VERSION",
    "skills/aetherglass/SKILL.md", "skills/aetherglass/scripts/aetherglass.py",
}
PORTABLE.update(f"{ADDON}/{path}" for path in ASSETS + SOURCES)
PORTABLE.update(f"{ADDON}/{path}.uid" for path in SOURCES)

def digest(data):
    return hashlib.sha256(data).hexdigest()

def payload():
    # Match the repository's LF text policy even in older Windows checkouts.
    files = {}
    for name in sorted(PORTABLE):
        data = (ROOT / name).read_bytes()
        if name.endswith((".gd", ".gdshader", ".uid", ".tscn", ".tres", ".json", ".md", ".py", ".svg", "LICENSE", "VERSION")):
            data = data.replace(b"\r\n", b"\n")
        files[name] = data
    return files

def validate(files):
    errors = []
    for name in sorted(PORTABLE - files.keys()):
        errors.append("Missing required file: " + name)
    for name in sorted(files.keys() - PORTABLE):
        errors.append("Unexpected package member: " + name)
    if errors:
        raise RuntimeError("\n".join(errors))

    catalog = json.loads(files[f"{ADDON}/components.json"])
    records = catalog.get("components") if isinstance(catalog, dict) else None
    if not isinstance(records, list) or len(records) != len(COMPONENTS):
        raise RuntimeError(f"components.json must list exactly {len(COMPONENTS)} components")
    if catalog.get("feature_id") != FEATURE_ID or catalog.get("version") != files["VERSION"].decode().strip():
        errors.append("Installed feature or version marker differs from the package")
    seen = set()
    for index, entry in enumerate(records):
        path = entry.get("script") if isinstance(entry, dict) else None
        if path not in COMPONENTS or path in seen:
            errors.append(f"components[{index}] has an unexpected or repeated script: {path}")
            continue
        seen.add(path)
        script = files[f"{ADDON}/{path}"].decode("utf-8")
        for field, keyword in (("class", "class_name"), ("base", "extends")):
            declaration = re.search(rf"^{keyword}\s+(\w+)", script, re.MULTILINE)
            if not declaration or entry.get(field) != declaration[1]:
                errors.append(f"components[{index}].{field} does not match {path}")
    helpers = []
    for path in SOURCES:
        if path.endswith(".gd") and path not in COMPONENTS:
            helpers.extend(re.findall(r"^class_name\s+(\w+)", files[f"{ADDON}/{path}"].decode("utf-8"), re.MULTILINE))
    if sorted(catalog.get("helpers", []), key=str) != sorted(helpers):
        errors.append("Helper catalog does not match the exported classes")
    shaders = {p for p in SOURCES if p.endswith(".gdshader")}
    for item in catalog.get("shaders", []):
        path = item.get("file") if isinstance(item, dict) else None
        if path not in shaders:
            errors.append(f"Unknown or duplicate shader: {path}")
            continue
        shaders.remove(path)
        source = files[f"{ADDON}/{path}"].decode("utf-8")
        needs_capture = "hint_screen_texture" in source
        canvas_shader = re.search(r"^\s*shader_type\s+canvas_item\s*;", source, re.MULTILINE)
        if not canvas_shader or item.get("type") != "canvas_item" or item.get("screen_capture_required") is not needs_capture:
            errors.append(f"Incorrect shader type or capture requirement: {path}")
    if shaders:
        errors.append(f"Shaders missing from catalog: {sorted(shaders)}")
    if files.get("LICENSE") != files.get(ADDON + "/LICENSE"):
        errors.append("Root/add-on licenses differ")
    # Saving an unrelated Label in the Inspector rewrites external Themes
    # that lack a persistent ID. Keep both shipped Themes stable on install.
    theme_ids = set()
    for theme in ("default_theme", "layout"):
        path = f"{ADDON}/themes/{theme}.tres"
        header = files[path].partition(b"\n")[0]
        uid = re.search(rb'\buid="uid://([a-z0-9]+)"', header)
        if not uid or uid[1] in theme_ids:
            errors.append("Missing or duplicate theme UID: " + path)
        else:
            theme_ids.add(uid[1])
    for name, data in files.items():
        if name.endswith((".gd", ".gdshader", ".tres", ".tscn")):
            for ref in re.findall(r'res://([^"\s]+)', data.decode("utf-8")):
                if ref not in files:
                    errors.append(name + " missing runtime resource " + ref)
        if name.endswith(".md"):
            for ref in re.findall(r'\[[^\]]*\]\(([^)]+)\)', data.decode("utf-8")):
                if "://" in ref or ref.startswith("#"):
                    continue
                target = (ROOT / name).parent / ref.split("#")[0]
                rel = target.resolve().relative_to(ROOT).as_posix()
                if rel not in files:
                    errors.append(name + " has unavailable local link " + ref)
    if errors:
        raise RuntimeError("\n".join(errors))

def build():
    files = payload()
    validate(files)
    version = files["VERSION"].decode().strip()
    commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    dirty = bool(subprocess.check_output(["git", "status", "--porcelain", "--untracked-files=normal"], cwd=ROOT, text=True).strip())
    manifest = {"name": "Aetherglass", "version": version, "feature_id": FEATURE_ID,
                "source_commit": commit, "local_changes": dirty, "published": False,
                "files": {name: digest(data) for name, data in sorted(files.items())}}
    files["PACKAGE.json"] = (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode()
    # Earlier RC5 builds have the same VERSION and must stay independently identifiable.
    out = ROOT / "dist" / "Workbench.zip"
    out.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(out, "w") as archive:
        for name, data in sorted(files.items()):
            info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            archive.writestr(info, data, compresslevel=9)
    with zipfile.ZipFile(out) as archive:
        if archive.testzip() is not None or archive.namelist() != sorted(files):
            raise RuntimeError("Archive member/integrity mismatch")
        for name, data in files.items():
            if archive.read(name) != data:
                raise RuntimeError("Archive hash mismatch: " + name)
    print(json.dumps({"path": str(out), "sha256": digest(out.read_bytes()), "bytes": out.stat().st_size, "members": len(files)}, indent=2))
    return out

if __name__ == "__main__":
    build()
