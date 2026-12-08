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
elif [[ "${3:-}" == "--frozen-depth" ]]; then
  # Independently exercise the last exact 6.9e revision even if a fresh
  # experimental headless job fails before artifact upload.
  python3 scripts/ci/verify_battery_campaign_rear_depth.py --native-cases "$results" "$DEST/native_cases.txt"
else
  python3 scripts/ci/verify_battery_campaign_formation.py --native-cases "$results" "$DEST/native_cases.txt"
fi
# Native isolation negative control: setting the opt-in on an unrelated
# script must not activate the resolver, even in a disposable X11 profile.
native_guard_home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
trap 'rm -rf -- "$native_guard_home"' EXIT
MISDEAL_BATTERY_NATIVE_QA=1 XDG_DATA_HOME="$native_guard_home" timeout 120s \
  xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' env LIBGL_ALWAYS_SOFTWARE=1 \
  "$GODOT" --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy \
  --script res://scripts/dev/battery_campaign_guard_smoke.gd >"$DEST/native_guard_negative.log" 2>&1
python3 - "$DEST/native_guard_negative.log" <<'PYQA'
import json,sys
lines=open(sys.argv[1]).read().splitlines()
results=[json.loads(x.split(" ",1)[1]) for x in lines if x.startswith("BATTERY_CAMPAIGN_GUARD_RESULT ")]
assert len(results)==1 and results[0]["renderer"]=="X11" and results[0]["isolated"] and not results[0]["allowed"] and not results[0]["failures"],"native guard negative failed"
assert not any(x.startswith(("ERROR:","SCRIPT ERROR")) for x in lines),"native guard runtime error"
PYQA
native69c() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 stratum=$6
  local home counterpart=0 output="$DEST/$role-$seed-$policy-$slot"
  [[ "$stratum" != counterpart ]] || counterpart=1
  mkdir -p "$output"
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX);trap "rm -rf -- '$home'" EXIT
  MISDEAL_BATTERY_NATIVE_QA=1 MISDEAL_BATTERY_COUNTERPART="$counterpart" MISDEAL_BATTERY_TABLE_RESUME=1 MISDEAL_BATTERY_PREP=guarded MISDEAL_BATTERY_RISK=0 MISDEAL_BATTERY_CAPTURE_DIR="$output" XDG_DATA_HOME="$home" \
    timeout 1200s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' env LIBGL_ALWAYS_SOFTWARE=1 \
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
