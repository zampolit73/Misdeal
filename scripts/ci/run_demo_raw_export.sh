#!/usr/bin/env bash
# Internal diagnostic only. Use a clean, disposable Git checkout.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
godot=$(realpath "${GODOT:?set GODOT to the tested Godot editor binary}")
out=${1:?provide an output directory outside the checkout}
profile=${2:-trimmed-travel-02}
scope=${3:-full}
case "$scope" in full|battery) ;; *) echo "Unknown internal scope: $scope" >&2; exit 2 ;; esac
case "$profile" in
  conservative) preset=scripts/ci/raw_export_presets.cfg ;;
  trimmed-final-five) preset=scripts/ci/raw_export_presets_trimmed.cfg; baseline_profile=conservative; baseline_preset=scripts/ci/raw_export_presets.cfg ;;
  trimmed-travel-02) preset=scripts/ci/raw_export_presets_travel02.cfg; baseline_profile=trimmed-final-five; baseline_preset=scripts/ci/raw_export_presets_trimmed.cfg ;;
  *) echo "Unknown internal profile: $profile" >&2; exit 2 ;;
esac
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
python3 scripts/ci/raw_export_manifest.py --root . --profile "$profile" --output "$MISDEAL_RAW_EXPORT_MANIFEST"
cp "$preset" export_presets.cfg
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
cp scripts/ci/raw_export_final_five_probe.gd.txt "$tmp/five_probe.gd"
cp scripts/ci/raw_export_travel_batch02_probe.gd.txt "$tmp/batch02_probe.gd"
# The parser accepts only documented exact terminal diagnostics, records them
# as OPEN, and fails actual runtime errors. Never strip them from the evidence.
check_parse() {
  if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|Failed to load script' "$1"; then
    echo "Engine parse/script error in $1" >&2; exit 1
  fi
}
check_runtime() {
  local stage=$1 log=$2 report=$3
  shift 3
  python3 scripts/ci/check_packed_runtime_log.py --stage "$stage" --log "$log" --output "$report" "$@"
}
XDG_DATA_HOME="$tmp/profile" timeout 300s "$godot" --headless --path . --editor --import --quit > "$out/import.log" 2>&1
check_parse "$out/import.log"
run_raw_audit() {
  local pack=$1 manifest=$2 export_log=$3 prefix=$4
  (cd "$tmp/empty"; XDG_DATA_HOME="$tmp/${prefix}raw-profile" timeout 120s "$godot" --headless --main-pack "$pack" \
    --script "$tmp/raw_pack_probe.gd" -- "$manifest") > "$out/${prefix}raw-runtime.log" 2>&1
  check_runtime raw "$out/${prefix}raw-runtime.log" "$out/${prefix}raw-gate.json"
  python3 scripts/ci/audit_raw_export.py --root . --pack "$pack" --manifest "$manifest" \
    --runtime-log "$out/${prefix}raw-runtime.log" --export-log "$export_log" --output "$out/${prefix}raw-audit.json" | tee "$out/${prefix}summary.log"
  python3 scripts/ci/audit_raw_duplication.py --root . --pack "$pack" --manifest "$manifest" \
    --audit "$out/${prefix}raw-audit.json" --output "$out/${prefix}duplication.json" | tee "$out/${prefix}duplication-summary.log"
}
if [[ "$profile" != conservative && "$scope" == full ]]; then
  python3 scripts/ci/raw_export_manifest.py --root . --profile "$baseline_profile" --output "$out/baseline-manifest.json"
  cp "$baseline_preset" export_presets.cfg
  cp export_presets.cfg "$out/baseline-presets.txt"
  MISDEAL_RAW_EXPORT_MANIFEST="$out/baseline-manifest.json" XDG_DATA_HOME="$tmp/profile" timeout 300s "$godot" --headless --path . --export-pack RawCandidate "$tmp/Baseline.zip" > "$out/baseline-export.log" 2>&1
  check_parse "$out/baseline-export.log"
  run_raw_audit "$tmp/Baseline.zip" "$out/baseline-manifest.json" "$out/baseline-export.log" "baseline-"
  (cd "$tmp/empty"; XDG_DATA_HOME="$tmp/baseline-batch02-profile" timeout 240s "$godot" --headless --main-pack "$tmp/Baseline.zip" \
    --script "$tmp/batch02_probe.gd" -- "$baseline_profile") > "$out/baseline-batch02-packed.log" 2>&1
  check_runtime travel_batch02 "$out/baseline-batch02-packed.log" "$out/baseline-batch02-gate.json"
  cp "$preset" export_presets.cfg
fi
XDG_DATA_HOME="$tmp/profile" timeout 300s "$godot" --headless --path . --export-pack RawCandidate "$tmp/RawCandidate.zip" > "$out/export.log" 2>&1
check_parse "$out/export.log"
test -s "$tmp/RawCandidate.zip"
run_raw_audit "$tmp/RawCandidate.zip" "$MISDEAL_RAW_EXPORT_MANIFEST" "$out/export.log" ""
if [[ "$scope" == battery ]]; then
  python3 scripts/ci/run_battery_packed.py "$tmp/RawCandidate.zip" "$out/battery"
  exit 0
fi
if [[ "$profile" != conservative && "$scope" == full ]]; then
  python3 scripts/ci/compare_trimmed_export.py --baseline "$tmp/Baseline.zip" --candidate "$tmp/RawCandidate.zip" \
    --baseline-manifest "$out/baseline-manifest.json" --candidate-manifest "$MISDEAL_RAW_EXPORT_MANIFEST" \
    --output "$out/trimmed-comparison.json" | tee "$out/trimmed-comparison.log"
fi
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/five-profile" timeout 120s "$godot" --headless --main-pack "$tmp/RawCandidate.zip" \
  --script "$tmp/five_probe.gd" -- "$profile") > "$out/final-five-packed.log" 2>&1
check_runtime final_five "$out/final-five-packed.log" "$out/final-five-gate.json"
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/travel-profile" timeout 180s "$godot" --headless --fixed-fps 60 --main-pack "$tmp/RawCandidate.zip" \
  --script res://scripts/dev/act2_travel_batch2_motion_smoke.gd) > "$out/travel-packed.log" 2>&1
check_runtime travel "$out/travel-packed.log" "$out/travel-gate.json"
grep -E '^TRAVEL II motion: ([1-9][0-9]*)/\1 checks; 0 failures; [1-9][0-9]* cases$' "$out/travel-packed.log"
# Exercise the retained legacy F6 route from the actual mounted ZIP.
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/batch02-profile" timeout 240s "$godot" --headless --main-pack "$tmp/RawCandidate.zip" \
  --script "$tmp/batch02_probe.gd" -- "$profile") > "$out/batch02-packed.log" 2>&1
check_runtime travel_batch02 "$out/batch02-packed.log" "$out/batch02-gate.json"
# Normal production V5 routing, exact transaction timing, renderer isolation,
# and one finish/navigation for the five Batch 02 live renderer families.
for family in merchant forge road relic ritual; do
  (cd "$tmp/empty"; XDG_DATA_HOME="$tmp/v5-${family}-profile" timeout 180s "$godot" --headless --fixed-fps 60 --main-pack "$tmp/RawCandidate.zip" \
    --script "res://scripts/dev/travel_${family}_v5_live_smoke.gd") > "$out/v5-${family}-packed.log" 2>&1
  # 14.3: these three have repeated clean source/mounted shutdown evidence.
  # Keep their diagnostic artifacts, but fail the gate on a recurrence.
  clean=()
  case "$family" in forge|relic|ritual) clean=(--require-clean);; esac
  check_runtime "v5_$family" "$out/v5-${family}-packed.log" "$out/v5-${family}-gate.json" "${clean[@]}"
done
# Real event buttons -> committed grant + save -> cinematic -> Table. The
# receipt driver has a wall-time watchdog; do not accelerate its frame clock.
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/blood-ledger-profile" timeout 180s "$godot" --headless --main-pack "$tmp/RawCandidate.zip" \
  --script res://scripts/dev/blood_ledger_receipt_smoke.gd) > "$out/blood-ledger-packed.log" 2>&1
check_runtime blood_ledger "$out/blood-ledger-packed.log" "$out/blood-ledger-gate.json"
# Real Act I victory, then resume that precise persisted campaign in Act II.
(cd "$tmp/empty"; XDG_DATA_HOME="$tmp/campaign-profile" timeout 240s "$godot" --headless --fixed-fps 60 --main-pack "$tmp/RawCandidate.zip" \
  --script res://scripts/dev/act1_control_run.gd -- ranger 29002 baseline assault) > "$out/act1-packed.log" 2>&1
check_runtime act1 "$out/act1-packed.log" "$out/act1-gate.json"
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
check_runtime act2 "$out/act2-packed.log" "$out/act2-gate.json"
grep -E '^ACT II natural campaign: ([1-9][0-9]*)/\1 checks; 0 failures$' "$out/act2-packed.log"
# No packs leave tmp. Only text evidence is uploaded.
