#!/usr/bin/env bash
set -euo pipefail
export GODOT="${GODOT:-godot}" PARALLEL="${PARALLEL:-2}"
mkdir -p "$1"/{reward,cold,natural}
export DEST=$(cd "$1" && pwd)
reward() {
  local mode=$1 route=$2 scope=$3 prefix=misdeal-control
  [[ "$scope" == exact ]] || prefix=misdeal-ordinary
  local home; home=$(mktemp -d /tmp/"$prefix"-XXXXXX)
  trap "rm -rf '$home'" EXIT
  XDG_DATA_HOME="$home" timeout 120s "$GODOT" --headless --path . --fixed-fps 60 --script res://scripts/dev/reward_checkpoint_smoke.gd -- "$mode" "$route" "$scope" >"$DEST/reward/$mode-$route-$scope.log" 2>&1
}
cold() {
  local mode=$1 scope=$2 prefix=misdeal-control route
  [[ "$scope" == exact ]] || prefix=misdeal-ordinary
  local home; home=$(mktemp -d /tmp/"$prefix"-XXXXXX)
  trap "rm -rf '$home'" EXIT
  for route in cold_write cold_read; do
    XDG_DATA_HOME="$home" timeout 120s "$GODOT" --headless --path . --fixed-fps 60 --script res://scripts/dev/reward_checkpoint_smoke.gd -- "$mode" "$route" "$scope" >"$DEST/cold/$mode-$route-$scope.log" 2>&1
  done
}
natural() {
  local role=$1 seed=$2 policy=$3 boss=$4 slot=$5 counterpart=$6 variant=$7 early=0
  [[ "$variant" != early ]] || early=1
  local home; home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
  trap "rm -rf '$home'" EXIT
  MISDEAL_REWARD_EARLY="$early" MISDEAL_BATTERY_COUNTERPART="$counterpart" MISDEAL_BATTERY_TABLE_RESUME=0 MISDEAL_BATTERY_PREP=guarded_depth40 MISDEAL_BATTERY_RISK=0 XDG_DATA_HOME="$home" \
    timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script res://scripts/dev/reward_checkpoint_natural_run.gd -- "$role" "$seed" "$policy" "$boss" "$slot" battery135 >"$DEST/natural/$role-$seed-$policy-$slot-$variant.log" 2>&1
}
export -f reward cold natural
(
  for mode in major_upgrade normal_loot elite_artifact death_wager bonus_upgrade; do
    for route in direct immediate legacy auto pause; do echo "$mode $route exact"; done
    for route in direct auto pause; do echo "$mode $route ordinary"; done
  done
) | xargs -r -P"$PARALLEL" -n3 bash -c 'reward "$@"' _
(
  for mode in major_upgrade normal_loot elite_artifact death_wager bonus_upgrade; do
    echo "$mode exact";echo "$mode ordinary"
  done
) | xargs -r -P"$PARALLEL" -n2 bash -c 'cold "$@"' _
printf '%s\n' 'knight 29211 recruit assault 7 0' 'knight 29203 recruit assault 7 0' 'knight 29402 recruit assault 7 1' 'knight 29718 recruit assault 7 1' |
  awk '{print $0,"direct";print $0,"early"}' | xargs -r -P"$PARALLEL" -n7 bash -c 'natural "$@"' _
python3 scripts/ci/verify_reward_checkpoint.py "$DEST" "$DEST/results.json"
python3 scripts/ci/test_reward_checkpoint_gate.py "$DEST" "$DEST/negative.json"
