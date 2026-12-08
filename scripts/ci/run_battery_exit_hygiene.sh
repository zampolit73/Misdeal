#!/usr/bin/env bash
# An exact ordinary/verbose pair, using the unchanged campaign QA drivers.
set -euo pipefail
dest=${1:?output directory}; case_id=${2:?case id}
case "$case_id" in
  29402-default) seed=29402; slot=7; mode=default; resume=0 ;;
  29402-support-resumed) seed=29402; slot=7; mode=guarded_support_finish; resume=1 ;;
  29525-probe) seed=29525; slot=6; mode=probe; resume=0 ;;
  29823-probe) seed=29823; slot=6; mode=probe; resume=0 ;;
  29851-probe) seed=29851; slot=6; mode=probe; resume=0 ;;
  *) echo "Unknown frozen exit diagnostic case" >&2; exit 2 ;;
esac
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
driver=battery_campaign_support_focus_run
[[ "$mode" == probe ]] && driver=battery_campaign_formation_run
for label in ordinary verbose; do
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
  opts=()
  [[ "$label" == verbose ]] && opts+=(--verbose)
  status=0
  MISDEAL_BATTERY_COUNTERPART=1 MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "${GODOT:-godot}" --headless "${opts[@]}" --path . --fixed-fps 60 --script "res://scripts/dev/$driver.gd" -- knight "$seed" recruit assault "$slot" battery135 >"$dest/$label.log" 2>&1 || status=$?
  echo "$status" >"$dest/$label.exit"
  rm -rf "$home"
done
python3 scripts/ci/check_battery_exit_hygiene.py "$dest" "$case_id" "$mode"
