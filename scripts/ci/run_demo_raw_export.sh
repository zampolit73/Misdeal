#!/usr/bin/env bash
# Internal diagnostic only. Use a clean, disposable Git checkout.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
godot=$(realpath "${GODOT:?set GODOT to the tested Godot editor binary}")
out=${1:?provide an output directory outside the checkout}
mkdir -p "$out"
out=$(realpath "$out")
case "$out/" in "$root/"*) echo "Output must be outside the project." >&2; exit 2;; esac
addon=addons/misdeal_raw_export_probe
for p in export_presets.cfg "$addon"; do
  if [[ -e "$p" || -L "$p" ]]; then
    echo "Refusing to overwrite $p" >&2; exit 2
  fi
done
if ! git diff --quiet HEAD -- || [[ -n $(git ls-files --others --exclude-standard) ]]; then
  echo "Use a clean disposable checkout." >&2; exit 2
fi
tmp=$(mktemp -d /tmp/misdeal-control-export-XXXXXX)
cp project.godot "$tmp/project.godot"
trap 'cp "$tmp/project.godot" "$root/project.godot"; rm -f "$root/export_presets.cfg"; rm -rf "$root/$addon" "$tmp"' EXIT
mkdir -p "$tmp/empty" "$tmp/profile" "$addon"
export PYTHONDONTWRITEBYTECODE=1
export MISDEAL_RAW_EXPORT_MANIFEST="$out/raw-manifest.json"
git rev-parse HEAD > "$out/revision.txt"
"$godot" --version > "$out/godot-version.txt"
python3 scripts/ci/raw_export_manifest.py --root . --output "$MISDEAL_RAW_EXPORT_MANIFEST"
cp scripts/ci/raw_export_presets.cfg export_presets.cfg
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
p = Path("project.godot")
s = p.read_text()
old = 'enabled=PackedStringArray("res://addons/gut/plugin.cfg")'
new = 'enabled=PackedStringArray("res://addons/gut/plugin.cfg", "res://addons/misdeal_raw_export_probe/plugin.cfg")'
if s.count(old) != 1:
    raise SystemExit("Editor plugin configuration changed; review the diagnostic")
p.write_text(s.replace(old, new))
PY
cp scripts/ci/raw_pack_probe.gd.txt "$tmp/raw_pack_probe.gd"
# The only accepted engine errors in campaign logs are the recorded teardown
# resource-in-use diagnostics; retain them in evidence, never suppress output.
check_parse() {
  if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|Failed to load script' "$1"; then
    echo "Engine parse/script error in $1" >&2; exit 1
  fi
}
check_runtime() {
  check_parse "$1"
  if grep '^ERROR:' "$1" | grep -Ev '^ERROR: [0-9]+ resources still in use at exit \(run with `--verbose` for details\)\.$'; then
    echo "Unexpected runtime error in $1" >&2; exit 1
  fi
}
XDG_DATA_HOME="$tmp/profile" timeout 300s "$godot" --headless --path . --editor --import --quit > "$out/import.log" 2>&1
check_parse "$out/import.log"
XDG_DATA_HOME="$tmp/profile" timeout 300s "$godot" --headless --path . --export-pack RawCandidate "$tmp/RawCandidate.zip" > "$out/export.log" 2>&1
check_parse "$out/export.log"
test -s "$tmp/RawCandidate.zip"
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/raw-profile" timeout 120s "$godot" --headless --main-pack "$tmp/RawCandidate.zip" \
  --script "$tmp/raw_pack_probe.gd" -- "$MISDEAL_RAW_EXPORT_MANIFEST") > "$out/raw-runtime.log" 2>&1
check_runtime "$out/raw-runtime.log"
python3 scripts/ci/audit_raw_export.py --root . --pack "$tmp/RawCandidate.zip" --manifest "$MISDEAL_RAW_EXPORT_MANIFEST" \
  --runtime-log "$out/raw-runtime.log" --export-log "$out/export.log" --output "$out/raw-audit.json" | tee "$out/summary.log"
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/travel-profile" timeout 180s "$godot" --headless --fixed-fps 60 --main-pack "$tmp/RawCandidate.zip" \
  --script res://scripts/dev/act2_travel_batch2_motion_smoke.gd) > "$out/travel-packed.log" 2>&1
check_runtime "$out/travel-packed.log"
grep -E '^TRAVEL II motion: ([1-9][0-9]*)/\1 checks; 0 failures; [1-9][0-9]* cases$' "$out/travel-packed.log"
# Real Act I victory, then resume that precise persisted campaign in Act II.
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/campaign-profile" timeout 240s "$godot" --headless --fixed-fps 60 --main-pack "$tmp/RawCandidate.zip" \
  --script res://scripts/dev/act1_control_run.gd -- ranger 29002 baseline assault) > "$out/act1-packed.log" 2>&1
check_runtime "$out/act1-packed.log"
python3 - "$out/act1-packed.log" <<'PY'
import json, sys
from pathlib import Path
rows = [json.loads(s[8:]) for s in Path(sys.argv[1]).read_text().splitlines() if s.startswith("CONTROL ")]
summary = rows[-1]
assert summary["kind"] == "summary" and summary["status"] == "ended", summary
assert summary["state"]["boss"] is True and summary["state"]["failed"] is False, summary
print("Packed Act I: actual terminal victory", summary["battles"], summary["wins"])
PY
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/campaign-profile" timeout 240s "$godot" --headless --fixed-fps 60 --main-pack "$tmp/RawCandidate.zip" \
  --script res://scripts/dev/act2_campaign_natural_smoke.gd -- 713) > "$out/act2-packed.log" 2>&1
check_runtime "$out/act2-packed.log"
grep -E '^ACT II natural campaign: ([1-9][0-9]*)/\1 checks; 0 failures$' "$out/act2-packed.log"
# No packs leave tmp. Only text evidence is uploaded.
