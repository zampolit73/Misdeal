#!/usr/bin/env python3
"""Isolated F5 quit and resource-loader A/B; keep actual terminal diagnostics."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
LOAD_MODES = ("direct", "threaded", "subthreads")
MINIMAL = {
    "project.godot": 'config_version=5\n[application]\nconfig/name="Threaded resource lifetime minimal"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',
    "empty.tscn": '[gd_scene format=3]\n[node name="Empty" type="Node"]\n',
    "probe_shader.gdshader": "shader_type canvas_item;\nvoid fragment() { COLOR = vec4(1.0); }\n",
    "simple.gd": "extends RefCounted\n",
    "shader_constant.gd": 'extends RefCounted\nconst SHADER := preload("res://probe_shader.gdshader")\n',
    "shader_local.gd": 'extends RefCounted\nfunc get_shader() -> Shader:\n\treturn preload("res://probe_shader.gdshader")\n',
    "shader_dynamic.gd": 'extends RefCounted\nfunc get_shader() -> Shader:\n\treturn load("res://probe_shader.gdshader")\n',
    "script_constant.gd": 'extends RefCounted\nconst SIMPLE := preload("res://simple.gd")\n',
    "resource.tres": '[gd_resource type="Resource" format=3]\n[resource]\n',
    "resource_constant.gd": 'extends RefCounted\nconst RES := preload("res://resource.tres")\n',
}
ANSI = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]")
OBJECT = re.compile(r"WARNING: (\d+) ObjectDB instances? (?:was|were) leaked at exit \(run with (?:`--verbose`|--verbose) for details\)\.")
RESOURCE = re.compile(r"ERROR: (\d+) resources? still in use at exit(?: \(run with (?:`--verbose`|--verbose) for details\))?\.")


def inspect(log, expected, family, display, mode, count):
    lines = [ANSI.sub("", line) for line in log.splitlines()]
    if any(re.search(r"SCRIPT ERROR|Parse Error|Parser Error|Failed to load script", line) for line in lines):
        raise ValueError("script/parse error")
    if lines.count(expected) != 1:
        raise ValueError("missing or duplicate completion")
    done = lines.index(expected)
    diagnostics = []
    for i, line in enumerate(lines):
        obj, res = OBJECT.fullmatch(line), RESOURCE.fullmatch(line)
        if obj or res:
            match, kind = (obj, "ObjectDB") if obj else (res, "resource")
            location = r"\s+at: cleanup \(core/object/object\.cpp:\d+\)" if obj else r"\s+at: clear \(core/io/resource\.cpp:\d+\)"
            if i <= done or i+1 >= len(lines) or not re.fullmatch(location, lines[i+1]):
                raise ValueError("misplaced shutdown diagnostic")
            diagnostics.append({"kind": kind, "count": int(match[1]), "line": i+1, "message": line})
        elif line.lstrip().startswith("ERROR:"):
            raise ValueError("unexpected runtime error: " + line)
    def rows(prefix):
        return [json.loads(line.removeprefix(prefix)) for line in lines if line.startswith(prefix)]
    if family == "f5":
        env = rows("F5_QUIT_ENV ")
        if len(env) != 1 or env[0]["headless"] != (display == "headless") or env[0]["mode"] != mode or env[0]["cycles"] != count:
            raise ValueError("wrong renderer or route")
        if display == "native" and env[0]["display"] != "X11":
            raise ValueError("native X11 not exercised")
        checks = rows("F5_QUIT_CHECK ")
        expected_checks = {"main": 3, "fresh": 9+6*count, "resume": 7+6*count}[mode]
        if len(checks) != expected_checks or not all(row["pass"] is True for row in checks):
            raise ValueError("failed or incomplete F5 checks")
        samples = rows("F5_QUIT_SAMPLE ")
        labels = ["main_0"]
        if mode != "main":
            labels += ["table_0"] + [label for i in range(1, count+1) for label in (f"main_{i}", f"table_{i}")] + ["save_exit"]
        if [row["label"] for row in samples] != labels:
            raise ValueError("incomplete sample sequence")
    else:
        samples = rows("TRAVEL_LOAD_SAMPLE ")
        if [row["iteration"] for row in samples] != list(range(count+1)) or any(row["mode"] != mode for row in samples):
            raise ValueError("incomplete load samples")
        # Verify actual renderer, not merely the requested command line.
        if display == "native" and not any("OpenGL" in line and ("Compatibility" in line or "Renderer" in line) for line in lines):
            raise ValueError("native OpenGL renderer not observed")
    if any(row["orphan_nodes"] != 0 for row in samples):
        raise ValueError("orphan node observed")
    leaked = [line for line in lines if line.lstrip().startswith("Leaked instance:")]
    retained = [line for line in lines if line.lstrip().startswith("Resource still in use:")]
    shutdown_open = bool(diagnostics or leaked or retained)
    return {"functional_gate": "PASS", "shutdown_status": "OPEN" if shutdown_open else "NO_OBSERVED_DIAGNOSTIC",
            "diagnostics": diagnostics, "samples": samples,
            "leaked_instances": leaked,
            "resources_in_use": retained,
            "other_warnings": [line for line in lines if line.startswith("WARNING:") and not OBJECT.fullmatch(line)]}


def shutdown_failures(reports):
    # Raw loader controls deliberately exercise Godot's pooled-loader retention.
    return [row["name"] for row in reports
            if row["family"] == "f5" and row.get("shutdown_status") == "OPEN"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True)
    parser.add_argument("--display", choices=("headless", "native"), required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    if any(out.iterdir()):
        parser.error("Output must be an empty directory")
    prefix = [args.godot, "--headless"] if args.display == "headless" else [
        "xvfb-run", "-a", "-s", "-screen 0 1600x1000x24 +extension GLX +render -noreset",
        args.godot, "--rendering-method", "gl_compatibility", "--audio-driver", "Dummy", "--resolution", "1280x720"]
    reports = []
    revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    version = subprocess.check_output([args.godot, "--version"], text=True).strip()
    with tempfile.TemporaryDirectory(prefix="misdeal-control-f5-lifetime-") as temp:
        base = Path(temp)
        probe = base / "load.gd"
        f5 = base / "f5.gd"
        shutil.copyfile(HERE / "travel_load_lifetime_probe.gd.txt", probe)
        shutil.copyfile(HERE / "f5_quit_lifetime_probe.gd.txt", f5)
        mini = base / "minimal"
        mini.mkdir()
        for name, data in MINIMAL.items():
            (mini / name).write_text(data, encoding="utf-8")
        def execute(name, project, script, params, family, expected, profile, mode, count):
            profile.mkdir(exist_ok=True)
            env = dict(os.environ, XDG_DATA_HOME=str(profile), XDG_CONFIG_HOME=str(profile/"config"),
                       XDG_CACHE_HOME=str(profile/"cache"), LIBGL_ALWAYS_SOFTWARE="1")
            log = out / (name+".log")
            command = prefix + ["--verbose", "--path", str(project), "--script", str(script), "--", *params]
            if family == "f5":
                command.insert(len(prefix), "--fixed-fps")
                command.insert(len(prefix)+1, "60")
            with log.open("wb") as file:
                try:
                    code = subprocess.run(command, env=env, cwd=project, stdout=file, stderr=subprocess.STDOUT, timeout=180).returncode
                except subprocess.TimeoutExpired:
                    code = 124
            row = {"name":name, "mode":mode, "count":count, "family":family, "exit":code,
                   "sha256":hashlib.sha256(log.read_bytes()).hexdigest()}
            try:
                if code:
                    raise ValueError(f"process exit {code}")
                row.update(inspect(log.read_text(encoding="utf-8",errors="replace"),expected,family,args.display,mode,count))
            except ValueError as exc:
                row.update({"functional_gate":"FAIL","error":str(exc)})
            reports.append(row)
            print(name, row["functional_gate"], row.get("shutdown_status",row.get("error")), flush=True)
        for mode,count,checks in [("main",0,3),("fresh",3,27),("resume",0,7)]:
            execute("f5-"+mode, ROOT, f5, [mode,str(count)], "f5", f"F5_QUIT_RESULT {mode} {checks} {checks} 0",
                    base/"f5-profile",mode,count)
        for mode in LOAD_MODES:
            name = "travel-"+mode
            execute(name, ROOT, probe, [mode,"24","res://scenes/travel/travel_transition.tscn"], "load",
                    f"TRAVEL_LOAD_LIFETIME_RESULT {mode} 24 24 0",base/name,mode,24)
        for fixture in ("empty.tscn","simple.gd","shader_constant.gd","shader_local.gd","shader_dynamic.gd","script_constant.gd","resource_constant.gd"):
            for mode in LOAD_MODES:
                name = fixture.replace(".","-")+"-"+mode
                execute(name, mini, probe, [mode,"1","res://"+fixture], "load", f"TRAVEL_LOAD_LIFETIME_RESULT {mode} 1 1 0",base/name,mode,1)
    report = {"revision":revision,"godot":version,"display":args.display,"cases":reports,
              "functional_pass":sum(row["functional_gate"]=="PASS" for row in reports),"total":len(reports),
              "f5_shutdown_failures": shutdown_failures(reports),
              "open_shutdown":sum(row.get("shutdown_status")=="OPEN" for row in reports)}
    (out/"report.json").write_text(json.dumps(report,indent=2)+"\n")
    if report["f5_shutdown_failures"]:
        print("F5 shutdown failed:", ", ".join(report["f5_shutdown_failures"]), flush=True)
        return 1
    return 0 if report["functional_pass"] == report["total"] else 1

if __name__ == "__main__":
    raise SystemExit(main())
