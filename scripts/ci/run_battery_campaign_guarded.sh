#!/usr/bin/env bash
# Frozen 6.9b input and independent holdout, all controls rerun in CI.
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
dest=${1:?output directory required}
mkdir -p "$dest"/{probes/{primary,wounded,holdout},routes/{primary,wounded,diagnostic,holdout}}
export DEST=$(cd "$dest" && pwd)
run69b() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 category=$6 mode=$7
  local risk=0 resume=0 home log
  if [[ "$category" == wounded || "$category" == diagnostic ]]; then risk=1; fi
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
  trap "rm -rf -- '$home'" EXIT
  if [[ "$mode" == probe ]]; then log="$DEST/probes/$category/$role-$seed-$policy-$slot.log"
  else log="$DEST/routes/$category/$role-$seed-$policy-$slot-$mode.log"; fi
  if [[ "$mode" == guarded-resumed ]]; then mode=guarded; resume=1; fi
  MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK="$risk" XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script res://scripts/dev/battery_campaign_guarded_run.gd -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log" 2>&1 || { tail -60 "$log"; exit 1; }
  echo "TERMINAL $category $role $seed $policy $slot $mode resume=$resume"
}
export -f run69b
{ awk '{print $0,"primary","probe"}' docs/qa/combat_diversity_68/cases.txt; awk '{print $0,"wounded","probe"}' docs/qa/combat_diversity_68/wounded_probe_inputs.txt; awk '{print $0,"holdout","probe"}' docs/qa/combat_diversity_69b/holdout_inputs.txt; } | xargs -r -P"$PARALLEL" -n7 bash -c 'run69b "$@"' _
python3 scripts/ci/verify_battery_campaign_preparation.py --select-wounded "$DEST/probes/wounded" "$DEST/wounded_cases.txt"
python3 scripts/ci/verify_battery_campaign_guarded.py --select-holdout "$DEST/probes/holdout" "$DEST/holdout_cases.txt"
{ awk '{print $0,"primary"}' docs/qa/combat_diversity_68/cases.txt; awk '{print $0,"wounded"}' "$DEST/wounded_cases.txt"; printf '%s\n' 'knight 29010 baseline assault 7 diagnostic' 'knight 29016 baseline assault 7 diagnostic'; awk '{print $0,"holdout"}' "$DEST/holdout_cases.txt"; } |
  awk '{print $0,"default";print $0,"spread";print $0,"guarded"}' | xargs -r -P"$PARALLEL" -n7 bash -c 'run69b "$@"' _
awk '{print $0,"holdout","guarded-resumed"}' "$DEST/holdout_cases.txt" | xargs -r -P"$PARALLEL" -n7 bash -c 'run69b "$@"' _
python3 scripts/ci/verify_battery_campaign_guarded.py "$DEST" "$DEST/results.json"
