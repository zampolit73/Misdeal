#!/usr/bin/env bash
# Frozen rear-depth contrast; fresh natural holdout, exact eight-route groups.
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
dest=${1:?output directory required}
mkdir -p "$dest"/{independent,holdout,review,review-counterpart,targeted}/{probes,routes}/holdout "$dest"/pressure
export DEST=$(cd "$dest" && pwd)
run69f() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 group=$6 mode=$7 pressure=${8:-0}
  local base="$DEST/$group" driver=battery_campaign_formation_run counterpart=1 resume=0 home log
  [[ "$group" != review ]] || counterpart=0
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX);trap "rm -rf -- '$home'" EXIT
  if [[ "$mode" == probe ]]; then log="$base/probes/holdout/$role-$seed-$policy-$slot.log"
  else log="$base/routes/holdout/$role-$seed-$policy-$slot-$mode.log";fi
  if [[ "$mode" == *-resumed ]]; then mode=${mode%-resumed};resume=1;fi
  if [[ "$mode" == guarded_front4 ]]; then driver=battery_campaign_front_hold_run;fi
  if [[ "$mode" == guarded_depth40 ]]; then driver=battery_campaign_rear_depth_run;fi
  if [[ "$pressure" == 1 ]]; then
    driver=battery_campaign_front_pressure_run
    log="$DEST/pressure/$role-$seed-$policy-$slot-$mode.log"
  fi
  MISDEAL_BATTERY_COUNTERPART="$counterpart" MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script "res://scripts/dev/$driver.gd" -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log" 2>&1 || { tail -60 "$log";exit 1; }
  echo "TERMINAL $group $role $seed $policy $slot $mode resume=$resume"
}
export -f run69f
awk '{print $0,"independent","probe"}' docs/qa/combat_diversity_69f/inputs.txt |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69f "$@"' _
python3 scripts/ci/verify_battery_campaign_rear_depth.py --select "$DEST/independent" "$DEST/selected.txt"
awk '{print $0,"probe"}' docs/qa/combat_diversity_69f/review_inputs.txt |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69f "$@"' _
{ cat docs/qa/combat_diversity_69f/review_inputs.txt; awk '{print $0,"independent"}' "$DEST/selected.txt"; } |
  awk '{print $0,"default";print $0,"spread";print $0,"guarded";print $0,"guarded-resumed";print $0,"guarded_front4";print $0,"guarded_front4-resumed";print $0,"guarded_depth40";print $0,"guarded_depth40-resumed"}' |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69f "$@"' _
status=0
python3 scripts/ci/verify_battery_campaign_rear_depth.py "$DEST" "$DEST/results.json" || status=$?
# The pressure ledger is a separate exact replay, including rejected candidates.
awk '$2==29402||$2==29419||$2==29424||$2==29433||$2==29421||$2==29426||$2==29210||$2==29507||$2==29526||$2==29531||$2==29555||$2==29559 {print $0,"guarded",1;print $0,"guarded_depth40",1}' docs/qa/combat_diversity_69f/review_inputs.txt |
  xargs -r -P"$PARALLEL" -n8 bash -c 'run69f "$@"' _ || status=1
python3 scripts/ci/verify_battery_campaign_rear_depth.py --pressure "$DEST" "$DEST/results.json" "$DEST/pressure_results.json" || status=1
exit "$status"
