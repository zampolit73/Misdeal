#!/usr/bin/env bash
# 6.9 fixed inputs only. Preserve the full raw receipts; no seed substitution.
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
dest=${1:?output directory required}
mkdir -p "$dest"/{new,probes/{primary,wounded},routes/{primary,wounded,diagnostic}}
export DEST=$(cd "$dest" && pwd)
run69() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 category=$6 mode=$7
  local risk=1 resume=0 trace=0 home log
  [[ "$category" != primary ]] || risk=0
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
  trap "rm -rf -- '$home'" EXIT
  case "$mode" in
    uninterrupted|resumed)
      trace=1
      [[ "$mode" != resumed ]] || resume=1
      log="$DEST/new/$seed-$mode.log"; mode=probe;;
    probe)
      log="$DEST/probes/$category/$role-$seed-$policy-$slot.log";;
    *)
      log="$DEST/routes/$category/$role-$seed-$policy-$slot-$mode.log";;
  esac
  MISDEAL_TRACE_RNG="$trace" MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK="$risk" XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script res://scripts/dev/battery_campaign_replay_run.gd -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log" 2>&1 || { tail -60 "$log"; exit 1; }
  echo "TERMINAL $category $role $seed $policy $slot $mode"
}
export -f run69
printf '%s\n' 'knight 29010 baseline assault 7 diagnostic' 'knight 29016 baseline assault 7 diagnostic' > "$DEST/diagnostic_cases.txt"
awk '{print $0,"uninterrupted";print $0,"resumed"}' "$DEST/diagnostic_cases.txt" | xargs -r -P"$PARALLEL" -n7 bash -c 'run69 "$@"' _
{ awk '{print $0,"primary","probe"}' docs/qa/combat_diversity_68/cases.txt; awk '{print $0,"wounded","probe"}' docs/qa/combat_diversity_68/wounded_probe_inputs.txt; } | xargs -r -P"$PARALLEL" -n7 bash -c 'run69 "$@"' _
python3 scripts/ci/verify_battery_campaign_preparation.py --select-wounded "$DEST/probes/wounded" "$DEST/wounded_cases.txt"
{ awk '{print $0,"primary"}' docs/qa/combat_diversity_68/cases.txt; awk '{print $0,"wounded"}' "$DEST/wounded_cases.txt"; cat "$DEST/diagnostic_cases.txt"; } |
  awk '{print $0,"default";print $0,"spread";print $0,"quick";print $0,"screen"}' | xargs -r -P"$PARALLEL" -n7 bash -c 'run69 "$@"' _
python3 scripts/ci/verify_battery_campaign_replay.py "$DEST" "$DEST/results.json"
