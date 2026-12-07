#!/usr/bin/env bash
# 6.9c full independent formation/role coverage, including rejected results.
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
dest=${1:?output directory required}
mkdir -p "$dest"/{probes/holdout,routes/holdout,counterpart/{probes/holdout,routes/holdout}}
export DEST=$(cd "$dest" && pwd)

run69c() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 stratum=$6 mode=$7
  local base="$DEST" driver=battery_campaign_guarded_run counterpart=0 resume=0 home log
  if [[ "$stratum" == counterpart ]]; then base="$DEST/counterpart";driver=battery_campaign_formation_run;counterpart=1;fi
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
  trap "rm -rf -- '$home'" EXIT
  if [[ "$mode" == probe ]]; then log="$base/probes/holdout/$role-$seed-$policy-$slot.log"
  else log="$base/routes/holdout/$role-$seed-$policy-$slot-$mode.log";fi
  if [[ "$mode" == guarded-resumed ]]; then mode=guarded;resume=1;fi
  MISDEAL_BATTERY_COUNTERPART="$counterpart" MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script "res://scripts/dev/$driver.gd" -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log" 2>&1 || { tail -60 "$log";exit 1; }
  echo "TERMINAL $stratum $role $seed $policy $slot $mode resume=$resume"
}
export -f run69c

{ awk '{print $0,"natural","probe"}' docs/qa/combat_diversity_69c/natural_inputs.txt; awk '{print $0,"counterpart","probe"}' docs/qa/combat_diversity_69c/counterpart_inputs.txt; } |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69c "$@"' _
python3 scripts/ci/verify_battery_campaign_formation.py --select "$DEST" "$DEST/natural_cases.txt" natural
python3 scripts/ci/verify_battery_campaign_formation.py --select "$DEST/counterpart" "$DEST/counterpart_cases.txt" counterpart
{ awk '{print $0,"natural"}' "$DEST/natural_cases.txt";awk '{print $0,"counterpart"}' "$DEST/counterpart_cases.txt"; } |
  awk '{print $0,"default";print $0,"spread";print $0,"guarded";print $0,"guarded-resumed"}' |
  xargs -r -P"$PARALLEL" -n7 bash -c 'run69c "$@"' _
python3 scripts/ci/verify_battery_campaign_formation.py "$DEST" "$DEST/results.json"
