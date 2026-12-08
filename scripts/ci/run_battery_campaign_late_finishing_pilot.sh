#!/usr/bin/env bash
# Early diagnostic rejection cannot promote a tactic. Full 66+ fresh independent gates remain mandatory.
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
dest=${1:?output directory required}
mkdir -p "$dest"/pilot/{probes,routes}/holdout "$dest"/independent/probes/holdout
export DEST=$(cd "$dest" && pwd)
latefinish() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 subset=$6 mode=$7
  local driver=battery_campaign_formation_run log home resume=0
  if [[ "$mode" == probe ]]; then log="$DEST/$subset/probes/holdout/$role-$seed-$policy-$slot.log"
  else log="$DEST/$subset/routes/holdout/$role-$seed-$policy-$slot-$mode.log";fi
  if [[ "$mode" == *-resumed ]]; then mode=${mode%-resumed};resume=1;fi
  case "$mode" in
    guarded_front4) driver=battery_campaign_front_hold_run;;
    guarded_depth40|guarded_finish) driver=battery_campaign_front_pressure_run;;
    guarded_late_finish) driver=battery_campaign_late_finishing_run;;
  esac
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX);trap "rm -rf '$home'" EXIT
  MISDEAL_BATTERY_COUNTERPART=1 MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script "res://scripts/dev/$driver.gd" -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log" 2>&1
  echo "TERMINAL $subset $seed $mode resume=$resume"
}
export -f latefinish
if [[ "${BATTERY69H_FUNCTIONS_ONLY:-0}" == 1 ]]; then return 0;fi
status=0
awk '{print $1,$2,$3,$4,$5,"pilot","probe";for (i=1;i<=8;i++) {split("default spread guarded guarded_front4 guarded_depth40 guarded_finish guarded_late_finish guarded_late_finish-resumed",a," ");print $1,$2,$3,$4,$5,"pilot",a[i]}}' docs/qa/combat_diversity_69h/pilot_inputs.txt |
  xargs -r -P"$PARALLEL" -n7 bash -c 'latefinish "$@"' _ || status=1
awk '{print $0,"independent","probe"}' docs/qa/combat_diversity_69h/inputs.txt |
  xargs -r -P"$PARALLEL" -n7 bash -c 'latefinish "$@"' _ || status=1
python3 scripts/ci/verify_battery_campaign_late_finishing_pilot.py "$DEST" "$DEST/results.json" || status=1
python3 scripts/ci/test_battery_campaign_late_finishing_gate.py "$DEST" "$DEST/negative.json" || status=1
exit "$status"
