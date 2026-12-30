"""Verify source regressions and an isolated install, without launching a visible window."""
from pathlib import Path
import argparse, hashlib, json, re, shutil, subprocess, tempfile, zipfile
from package_addon import ROOT, build

# Exact completion contracts catch skipped assertions as well as wrong entry points.
SUITES = {
    "regression": ("AETHERGLASS", 58),
    "effects_regression": ("EFFECT REGRESSION", 132),
    "sidebar_regression": ("SIDEBAR REGRESSION", 27),
    "corner_regression": ("CORNER REGRESSION", 25),
    "widgets_regression": ("WIDGET REGRESSION", 66),
    "slider_skin_regression": ("SLIDER SKIN REGRESSION", 52),
    "progress_theme_regression": ("PROGRESS THEME REGRESSION", 27),
    "workbench_regression": ("WORKBENCH REGRESSION", 69),
}
CONSUMER = ("PACKAGE SMOKE", 57)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot", required=True)
    parser.add_argument("--label", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[A-Za-z0-9_-]+", args.label):
        raise ValueError("Use a simple label")
    godot = str(Path(args.godot).resolve())
    evidence = ROOT / "evidence" / "release" / args.label
    evidence.mkdir(parents=True, exist_ok=True)
    result = {"engine": subprocess.check_output([godot, "--version"], text=True).strip(), "headless": True, "checks": []}
    def run(name, project, extra, expected=None):
        command = [godot, "--headless", "--path", str(project)] + extra
        try:
            done = subprocess.run(command, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=90)
            output = done.stdout + done.stderr
            code = done.returncode
        except subprocess.TimeoutExpired as error:
            output = "Timeout after 90 seconds: " + str(error)
            code = -1
        (evidence / (name + ".log")).write_text(output, encoding="utf-8")
        errors = re.search(r"(?m)^\s*(?:(?:SCRIPT|SHADER) )?ERROR:", output)
        summaries = re.findall(r"(?m)^.+: \d+ checks, \d+ failures$", output)
        passed = code == 0 and not errors
        if expected is not None:
            title, count = expected
            required = f"{title}: {count} checks, 0 failures"
            if summaries != [required]:
                print(f"{name} expected exactly one '{required}', got {summaries}", flush=True)
                passed = False
        result["checks"].append({"name": name, "exit_code": code, "passed": passed, "summary": summaries})
        print(name, "PASS" if passed else "FAIL", flush=True)
        if not passed:
            print(output[-4000:], flush=True)

    run("source_import", ROOT, ["--editor", "--import", "--quit"])
    for suite, expected in SUITES.items():
        run(suite, ROOT, ["--script", "res://tests/" + suite + ".gd"], expected)
    archive = build()
    result["package_sha256"] = hashlib.sha256(archive.read_bytes()).hexdigest()
    # A source checkout could accidentally supply a resource missing from the ZIP.
    with tempfile.TemporaryDirectory(prefix="aetherglass-consumer-", dir=ROOT / "evidence") as temp:
        consumer = Path(temp)
        with zipfile.ZipFile(archive) as zipped:
            for item in zipped.infolist():
                target = (consumer / item.filename).resolve()
                if not target.is_relative_to(consumer.resolve()):
                    raise RuntimeError("Unsafe archive member")
            zipped.extractall(consumer)
        (consumer / "project.godot").write_text('config_version=5\n[application]\nconfig/name="Aetherglass package smoke"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n', encoding="utf-8")
        shutil.copyfile(ROOT / "tests/package_smoke.gd", consumer / "package_smoke.gd")
        run("consumer_import", consumer, ["--editor", "--import", "--quit"])
        run("consumer_smoke", consumer, ["--script", "res://package_smoke.gd"], CONSUMER)
    result["passed"] = all(check["passed"] for check in result["checks"])
    (evidence / "results.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result, indent=2))
    raise SystemExit(0 if result["passed"] else 1)

if __name__ == "__main__":
    main()
