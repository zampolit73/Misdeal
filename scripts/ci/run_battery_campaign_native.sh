#!/usr/bin/env bash
# Independent actual-render input/readability proof, including blocked headless coverage.
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
results=${1:?full headless results.json required}
dest=${2:?output directory required}
mkdir -p "$dest"
export DEST=$(cd "$dest" && pwd)
if [[ "${3:-}" == "--late-cycle" ]]; then
  python3 scripts/ci/verify_battery_campaign_late_cycle.py --native-cases "$results" "$DEST/native_cases.txt"
else
  python3 scripts/ci/verify_battery_campaign_formation.py --native-cases "$results" "$DEST/native_cases.txt"
fi
native69c() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 stratum=$6
  local home counterpart=0 output="$DEST/$role-$seed-$policy-$slot"
  [[ "$stratum" != counterpart ]] || counterpart=1
  mkdir -p "$output"
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX);trap "rm -rf -- '$home'" EXIT
  MISDEAL_BATTERY_COUNTERPART="$counterpart" MISDEAL_BATTERY_TABLE_RESUME=1 MISDEAL_BATTERY_PREP=guarded MISDEAL_BATTERY_RISK=0 MISDEAL_BATTERY_CAPTURE_DIR="$output" XDG_DATA_HOME="$home" \
    timeout 600s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' env LIBGL_ALWAYS_SOFTWARE=1 \
    "$GODOT" --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 \
    --script res://scripts/dev/battery_campaign_guarded_native_run.gd -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$output/native.log" 2>&1 || { tail -60 "$output/native.log";exit 1; }
  echo "NATIVE TERMINAL $role $seed $policy $slot"
}
export -f native69c
# Do not skip strict aggregate verification when any native run fails.
status=0
xargs -r -P"$PARALLEL" -n6 bash -c 'native69c "$@"' _ <"$DEST/native_cases.txt" || status=$?
python3 scripts/ci/verify_battery_campaign_formation.py --native "$DEST" "$results" "$DEST/native_results.json" || status=1
exit "$status"
