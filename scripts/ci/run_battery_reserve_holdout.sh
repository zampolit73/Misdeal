#!/usr/bin/env bash
# Fresh nine frozen profiles and all ten prior comparator/candidate arms.
# No held target battle unless the historical strict acceptance input is green.
set -euo pipefail
dest=${1:?output directory}; phase=${2:?probes or routes}
mkdir -p "$dest"/{routes,probes}/holdout
export DEST=$(cd "$dest" && pwd) GODOT="${GODOT:-godot}"
if [[ "$phase" == routes ]]; then
  screen=${3:?full historical gate result}
  python3 - "$screen" <<'PY'
import json,sys
r=json.load(open(sys.argv[1]))
assert r["verdict"]=="HISTORICAL_PASS" and len(r["records"])==66 and not r["errors"] and not r["risks"] and not r["aggregate_risks"], "historical gate not passed"
PY
elif [[ "$phase" != probes ]]; then exit 2;fi
holdout_trial() {
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 mode=$6
  local driver=battery_campaign_reserve_support_run resume=0 log home status=0
  if [[ "$mode" == probe ]]; then
    driver=battery_campaign_formation_run
    log="$DEST/probes/holdout/$role-$seed-$policy-$slot"
  else
    log="$DEST/routes/holdout/$role-$seed-$policy-$slot-$mode"
  fi
  if [[ "$mode" == *-resumed ]]; then mode=${mode%-resumed};resume=1;fi
  [[ ! -e "$log.log" ]] || return 2
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX); trap "rm -rf '$home'" EXIT
  MISDEAL_QA_DIRECT_LOAD=1 MISDEAL_BATTERY_COUNTERPART=1 MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script "res://scripts/dev/$driver.gd" -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log.log" 2>&1 || status=$?
  echo "$status" >"$log.exit"
  echo "TERMINAL $seed $mode resume=$resume exit=$status"
  return "$status"
}
export -f holdout_trial
cohort=docs/qa/combat_diversity_69l/frozen_holdout_inputs.txt
if [[ "$phase" == probes ]]; then
  awk '{print $0,"probe"}' "$cohort"
else
  awk '{n=split("default spread guarded guarded_front4 guarded_depth40 guarded_finish guarded_late_finish guarded_support_finish guarded_early_support guarded_level_support guarded_reserve_support guarded_reserve_support-resumed",a," ");for(i=1;i<=n;i++) print $0,a[i]}' "$cohort"
fi | xargs -r -P"${PARALLEL:-2}" -n6 bash -c 'holdout_trial "$@"' _
