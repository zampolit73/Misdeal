#!/usr/bin/env bash
# Internal diagnostic only; never upload or distribute the resulting game.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
godot=$(realpath "${GODOT:?set verified editor path}")
out=$(realpath -m "${1:?evidence output outside checkout}")
case "$out/" in "$root/"*) exit 2;; esac
mkdir -p "$out"
addon=addons/misdeal_raw_export_probe
test ! -e export_presets.cfg && test ! -e "$addon"
git diff --quiet HEAD --
test -z "$(git ls-files --others --exclude-standard)"
tmp=$(mktemp -d)
cp project.godot "$tmp/project.godot"
trap 'cp "$tmp/project.godot" "$root/project.godot"; rm -f "$root/export_presets.cfg"; rm -rf "$root/$addon" "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/xdg"
export PYTHONDONTWRITEBYTECODE=1
export MISDEAL_RAW_EXPORT_MANIFEST="$out/raw-manifest.json"
git rev-parse HEAD > "$out/revision.txt"
"$godot" --version > "$out/godot-version.txt"
grep -q '^4\.7\.2\.stable' "$out/godot-version.txt"
release=4.7.2-stable
template_sha=f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011
curl --fail --retry 3 -L "https://github.com/godotengine/godot-builds/releases/download/$release/Godot_v${release}_export_templates.tpz" -o "$tmp/templates.tpz"
printf '%s  %s\n' "$template_sha" "$tmp/templates.tpz" | sha256sum -c - | tee "$out/template-verification.log"
template_dir="$XDG_DATA_HOME/godot/export_templates/4.7.2.stable"
mkdir -p "$template_dir" "$tmp/package" "$tmp/empty" "$addon"
python3 - "$tmp/templates.tpz" "$template_dir" "$out/template.json" <<'PY'
import hashlib, json, pathlib, sys, zipfile
src, dest, report = map(pathlib.Path, sys.argv[1:])
rows=[]
with zipfile.ZipFile(src) as z:
    version=z.read("templates/version.txt").decode().strip()
    assert version == "4.7.2.stable", version
    for name in ("windows_release_x86_64.exe",):
        data=z.read("templates/"+name)
        assert data[:2]==b"MZ"
        (dest/name).write_bytes(data)
        rows.append({"name":name,"size":len(data),"sha256":hashlib.sha256(data).hexdigest()})
    (dest/"version.txt").write_text(version+"\n")
report.write_text(json.dumps({"version":version,"archive_sha256":"f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011","members":rows},indent=2)+"\n")
PY
python3 scripts/ci/raw_export_manifest.py --root . --profile trimmed-travel-02 --output "$MISDEAL_RAW_EXPORT_MANIFEST"
cp scripts/ci/raw_export_presets_travel02.cfg export_presets.cfg
cat >> export_presets.cfg <<'CFG'
binary_format/embed_pck=false
application/modify_resources=false
CFG
cp export_presets.cfg "$out/presets.txt"
cp scripts/ci/raw_export_plugin.gd.txt "$addon/plugin.gd"
cat > "$addon/plugin.cfg" <<'CFG'
[plugin]
name="Misdeal internal raw export probe"
description="Temporary diagnostic original-byte copy"
author="Misdeal"
version="1"
script="plugin.gd"
CFG
python3 - <<'PY'
from pathlib import Path
p=Path("project.godot")
s=p.read_text()
old='enabled=PackedStringArray("res://addons/gut/plugin.cfg")'
new='enabled=PackedStringArray("res://addons/gut/plugin.cfg", "res://addons/misdeal_raw_export_probe/plugin.cfg")'
assert s.count(old)==1
p.write_text(s.replace(old,new))
PY
timeout 360s "$godot" --headless --path . --editor --import --quit > "$out/import.log" 2>&1
if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|Failed to load script' "$out/import.log"; then exit 1; fi
timeout 360s "$godot" --headless --path . --export-release RawCandidate "$tmp/package/Misdeal.exe" > "$out/export.log" 2>&1
if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|Failed to load script|ERROR:' "$out/export.log"; then exit 1; fi
test -s "$tmp/package/Misdeal.exe"
test -s "$tmp/package/Misdeal.pck"
cp licenses/godot-4.7.2/GODOT_LICENSE.txt licenses/godot-4.7.2/GODOT_COPYRIGHT.txt "$tmp/package/"
cp scripts/ci/raw_pack_probe.gd.txt "$tmp/raw_probe.gd"
(cd "$tmp/empty"; timeout 180s "$godot" --headless --main-pack "$tmp/package/Misdeal.pck" --script "$tmp/raw_probe.gd" -- "$MISDEAL_RAW_EXPORT_MANIFEST") > "$out/raw-runtime.log" 2>&1
python3 scripts/ci/check_packed_runtime_log.py --stage raw --log "$out/raw-runtime.log" --output "$out/raw-gate.json"
# Check every tracked GUT path, and every imported destination referenced by its sidecars.
python3 - "$tmp/gut-paths.json" <<'PY'
import json, pathlib, re, subprocess, sys
paths=subprocess.check_output(["git","ls-files","-z","addons/gut"]).decode().split("\0")
all_paths=set()
for p in filter(None,paths):
    all_paths.add("res://"+p)
    if p.endswith(".import"):
        all_paths.update(re.findall(r'"(res://\.godot/imported/[^"]+)"',pathlib.Path(p).read_text()))
pathlib.Path(sys.argv[1]).write_text(json.dumps(sorted(all_paths)))
PY
cat > "$tmp/gut_probe.gd" <<'GD'
extends SceneTree
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var paths: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	if not paths is Array or paths.is_empty():
		quit(2)
		return
	var present: Array[String] = []
	for value in paths:
		var path := str(value)
		if FileAccess.file_exists(path) or ResourceLoader.exists(path):
			present.append(path)
	print("GUT_PATH_PROBE ", JSON.stringify({"checked":paths.size(),"present":present}))
	quit(0 if present.is_empty() else 1)
GD
(cd "$tmp/empty"; timeout 60s "$godot" --headless --main-pack "$tmp/package/Misdeal.pck" --script "$tmp/gut_probe.gd" -- "$tmp/gut-paths.json") > "$out/gut-exclusion.log" 2>&1
if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|ERROR:' "$out/gut-exclusion.log"; then exit 1; fi
grep '^GUT_PATH_PROBE ' "$out/gut-exclusion.log"
python3 - "$tmp/package" "$out/package.json" <<'PY'
import hashlib, json, pathlib, struct, sys
root, report=map(pathlib.Path,sys.argv[1:])
with (root/"Misdeal.exe").open("rb") as f:
    assert f.read(2)==b"MZ"
    f.seek(0x3c)
    offset=struct.unpack("<I",f.read(4))[0]
    f.seek(offset)
    assert f.read(4)==b"PE\0\0"
    assert struct.unpack("<H",f.read(2))[0]==0x8664
with (root/"Misdeal.pck").open("rb") as f:
    assert f.read(4)==b"GDPC"
files=[]
for p in sorted(root.iterdir()):
    if p.is_file():
        with p.open("rb") as f:
            digest=hashlib.file_digest(f,"sha256").hexdigest()
        files.append({"path":p.name,"size":p.stat().st_size,"sha256":digest})
report.write_text(json.dumps({"scope":"internal Windows export; Linux-mounted PCK only; Windows execution not verified; no distribution","files":files},indent=2)+"\n")
PY
# Actual game package stays in disposable tmp; only text evidence leaves the runner.
