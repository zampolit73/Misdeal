#!/usr/bin/env bash
# Run the frozen cohort, scan natural wounded prefixes, and retry only an
# entire rejected prefix triplet once. No result-dependent seed selection.
set -euo pipefail
export GODOT="${GODOT:-godot}"
export PARALLEL="${PARALLEL:-2}"
dest=${1:?output directory required}
mkdir -p "$dest"/{primary,probes,wounded,rejected-wounded}
dest=$(cd "$dest" && pwd)
export LOG_DIR="$dest/primary" RISK=0
run_one() {
  set -euo pipefail
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 mode=$6
  local home log
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
  trap "rm -rf -- '$home'" EXIT
  log="$LOG_DIR/$role-$seed-$policy-$slot-$mode.log"
  [[ "$mode" != probe ]] || log="$LOG_DIR/$role-$seed-$policy-$slot.log"
  MISDEAL_BATTERY_PREP="$mode" MISDEAL_BATTERY_RISK="$RISK" XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 \
    --script res://scripts/dev/battery_campaign_preparation_run.gd -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 \
    >"$log" 2>&1 || { tail -60 "$log"; exit 1; }
  echo "TERMINAL $role $seed $policy $slot $mode"
}
export -f run_one
triplets() {
  awk '{print $0,"default"; print $0,"spread"; print $0,"quick"}' "$1"
}
triplets docs/qa/combat_diversity_68/cases.txt | xargs -r -P"$PARALLEL" -n6 bash -c 'run_one "$@"' _
export LOG_DIR="$dest/probes" RISK=1
awk '{print $0,"probe"}' docs/qa/combat_diversity_68/wounded_probe_inputs.txt | xargs -r -P"$PARALLEL" -n6 bash -c 'run_one "$@"' _
python3 scripts/ci/verify_battery_campaign_preparation.py --select-wounded "$dest/probes" "$dest/wounded_cases.txt"
export LOG_DIR="$dest/wounded"
triplets "$dest/wounded_cases.txt" | xargs -r -P"$PARALLEL" -n6 bash -c 'run_one "$@"' _
python3 scripts/ci/verify_battery_campaign_preparation.py --retry-wounded "$dest" "$dest/retry_cases.txt"
while read -r role seed policy boss slot; do
  [[ -n "$role" ]] || continue
  for mode in default spread quick; do
    mv "$dest/wounded/$role-$seed-$policy-$slot-$mode.log" "$dest/rejected-wounded/"
  done
done < "$dest/retry_cases.txt"
triplets "$dest/retry_cases.txt" | xargs -r -P1 -n6 bash -c 'run_one "$@"' _
python3 scripts/ci/verify_battery_campaign_preparation.py "$dest" "$dest/results.json"
