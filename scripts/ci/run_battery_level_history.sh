#!/usr/bin/env bash
# Run exact historical profile probes, level and actual Continue. Screen only.
set -euo pipefail
dest=${1:?output directory}; cohort=${2:?frozen inputs file}
mkdir -p "$dest"/{routes,probes}/holdout
variant=${3:-level}
case "$variant" in
  level) export MODE=guarded_level_support DRIVER=battery_campaign_level_support_run ;;
  reserve) export MODE=guarded_reserve_support DRIVER=battery_campaign_reserve_support_run ;;
  *) exit 2 ;;
esac
export DEST=$(cd "$dest" && pwd) GODOT="${GODOT:-godot}"
history_trial() {
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 group=$6 mode=$7
  local driver="$DRIVER" counterpart=1 resume=0 log home status=0
  [[ "$group" != review ]] || counterpart=0
  if [[ "$mode" == probe ]]; then
    driver=battery_campaign_formation_run
    log="$DEST/probes/holdout/$role-$seed-$policy-$slot"
  else
    log="$DEST/routes/holdout/$role-$seed-$policy-$slot-$mode"
  fi
  if [[ "$mode" == *-resumed ]]; then mode=${mode%-resumed};resume=1;fi
  if [[ -e "$log.log" && -e "$log.exit" ]]; then return 0;fi
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX); trap "rm -rf '$home'" EXIT
  MISDEAL_QA_DIRECT_LOAD=1 MISDEAL_BATTERY_COUNTERPART="$counterpart" MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script "res://scripts/dev/$driver.gd" -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log.log" 2>&1 || status=$?
  echo "$status" >"$log.exit"
  echo "TERMINAL $seed $mode resume=$resume exit=$status"
  return "$status"
}
export -f history_trial
awk -v mode="$MODE" '{print $0,"probe";print $0,mode;print $0,mode"-resumed"}' "$cohort" | \
  xargs -r -P"${PARALLEL:-2}" -n7 bash -c 'history_trial "$@"' _
