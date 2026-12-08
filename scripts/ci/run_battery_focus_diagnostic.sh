#!/usr/bin/env bash
# Fresh 6.9k/l candidate arms against a user-supplied exact prior pilot archive.
# Never overwrite the historical controls or run held target fights.
set -euo pipefail
dest=${1:?output directory}
archive=${2:?prior pilot root}
variant=${3:?early or level}
case "$variant" in
  early) mode=guarded_early_support; driver=battery_campaign_early_support_run; config=69k; args=() ;;
  level) mode=guarded_level_support; driver=battery_campaign_level_support_run; config=69l; args=(--level) ;;
  *) exit 2 ;;
esac
mkdir -p "$dest/pilot"
dest=$(realpath "$dest")
archive=$(realpath "$archive")
[[ "$dest" != "$archive" && ! -e "$dest/pilot/routes" ]]
cp -a "$archive/pilot/routes" "$archive/pilot/probes" "$dest/pilot/"
export DEST="$dest" MODE="$mode" DRIVER="$driver" GODOT="${GODOT:-godot}"
focus_trial() {
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 resume=$6 home log status=0
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX); trap "rm -rf '$home'" EXIT
  log="$DEST/pilot/routes/holdout/$role-$seed-$policy-$slot-$MODE"
  [[ "$resume" == 1 ]] && log="$log-resumed"
  [[ ! -e "$log.log" ]] || return 2
  MISDEAL_QA_DIRECT_LOAD=1 MISDEAL_BATTERY_COUNTERPART=1 MISDEAL_BATTERY_TABLE_RESUME="$resume" MISDEAL_BATTERY_PREP="$MODE" MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script "res://scripts/dev/$DRIVER.gd" -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$log.log" 2>&1 || status=$?
  echo "$status" >"$log.exit"
  echo "TERMINAL $seed resume=$resume exit=$status"
  return "$status"
}
export -f focus_trial
status=0
awk '{print $1,$2,$3,$4,$5,0;print $1,$2,$3,$4,$5,1}' "docs/qa/combat_diversity_$config/pilot_inputs.txt" | \
  xargs -r -P"${PARALLEL:-2}" -n6 bash -c 'focus_trial "$@"' _ || status=1
python3 scripts/ci/verify_battery_campaign_early_support_pilot.py "$DEST" "$DEST/results.json" "${args[@]}" || status=1
exit "$status"
