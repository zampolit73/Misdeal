#!/usr/bin/env bash
# Freeze selection at the natural mounted probe; reproduce every review route.
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
dest=${1:?output directory required}
mkdir -p "$dest"/{targeted,review,review-counterpart}/{probes,routes}/holdout
export DEST=$(cd "$dest" && pwd)
run69d() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 group=$6 mode=$7
  local base="$DEST/$group" driver=battery_campaign_formation_run counterpart=0 resume=0 home log
  [[ "$group" == review ]] || counterpart=1
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX);trap "rm -rf -- '$home'" EXIT
  if [[ "$mode" == probe ]]; then log="$base/probes/holdout/$role-$seed-$policy-$slot.log"
  else log="$base/routes/holdout/$role-$seed-$policy-$slot-$mode.log";fi
  if [[ "$mode" == *-resumed ]]; then mode=${mode%-resumed};resume=1;fi
  if [[ "$mode" == guarded3 ]]; then driver=battery_campaign_late_cycle_run;fi
  MISDEAL_BATTERY_COUNTERPART="$counterpart" MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script "res://scripts/dev/$driver.gd" -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log" 2>&1 || { tail -60 "$log";exit 1; }
  echo "TERMINAL $group $role $seed $policy $slot $mode resume=$resume"
}
export -f run69d
awk '{print $0,"targeted","probe"}' docs/qa/combat_diversity_69d/inputs.txt |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69d "$@"' _
python3 scripts/ci/verify_battery_campaign_late_cycle.py --select "$DEST/targeted" "$DEST/selected.txt"
awk '{print $0,"probe"}' docs/qa/combat_diversity_69d/review_inputs.txt |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69d "$@"' _
{ cat docs/qa/combat_diversity_69d/review_inputs.txt; awk '{print $0,"targeted"}' "$DEST/selected.txt"; } |
  awk '{print $0,"default";print $0,"spread";print $0,"guarded";print $0,"guarded-resumed";print $0,"guarded3";print $0,"guarded3-resumed"}' |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69d "$@"' _
python3 scripts/ci/verify_battery_campaign_late_cycle.py "$DEST" "$DEST/results.json"
