#!/usr/bin/env bash
# Exact legacy headless or strict warmed candidate, with independent native shards.
set -euo pipefail
mode=$1 dest=$2 filter_role=${3:-}
case "$mode" in
  headless|candidate-headless) [[ -z "$filter_role" ]];;
  native) [[ "$filter_role" == knight || "$filter_role" == ranger || "$filter_role" == mage ]];;
  *) exit 2;;
esac
mkdir -p "$dest/logs"
git rev-parse HEAD > "$dest/revision.txt"
export mode dest
run_case() {
  local role=$1 seed=$2 policy=$3 plan=$4 expect=$5 home base status=0 captures
  home=$(mktemp -d /tmp/misdeal-control-XXXXXX)
  base="$dest/logs/$role-$seed-$policy"
  if [[ "$mode" == native ]]; then
    captures="$dest/screenshots/$role-$seed-$policy"
    mkdir -p "$captures"
    XDG_DATA_HOME="$home" MISDEAL_QA_KENNELS_WARM_SCENE_SCRIPTS=1 timeout 300s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' env LIBGL_ALWAYS_SOFTWARE=1 "$GODOT" --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 --script res://scripts/dev/kennels_live_campaign_run.gd -- "$role" "$seed" "$policy" "$plan" "$captures" > "$base.log" 2>&1 || status=$?
  else
    local warm=0
    [[ "$mode" != candidate-headless ]] || warm=1
    XDG_DATA_HOME="$home" MISDEAL_QA_KENNELS_WARM_SCENE_SCRIPTS="$warm" timeout 300s "$GODOT" --headless --path . --fixed-fps 60 --script res://scripts/dev/kennels_live_campaign_run.gd -- "$role" "$seed" "$policy" "$plan" > "$base.log" 2>&1 || status=$?
  fi
  echo "$status" > "$base.exit"
  rm -rf "$home"
  if [[ "$status" != 0 ]]; then tail -40 "$base.log"; return 1; fi
  if [[ "$mode" == headless ]]; then
    if [[ "$expect" == pass ]]; then grep '^KENNELS_LIVE_PASS ' "$base.log"; else grep '^KENNELS_LIVE_NO_OFFER ' "$base.log"; fi
  else
    grep -E '^KENNELS_LIVE_(PASS|NO_OFFER) ' "$base.log"
  fi
}
export -f run_case
if [[ "$mode" == headless ]]; then
  xargs -P2 -n5 bash -c 'run_case "$@"' _ < docs/qa/combat_diversity_511/cases.txt
  python3 scripts/ci/verify_kennels_live_campaign.py "$dest/logs" "$dest/results.json"
elif [[ "$mode" == candidate-headless ]]; then
  cat docs/qa/combat_diversity_511/{cases,native_supplement}.txt | xargs -P2 -n5 bash -c 'run_case "$@"' _
  python3 scripts/ci/verify_kennels_live_campaign.py "$dest/logs" "$dest/results.json" --candidate
else
  status=0
  while read -r role seed policy plan expect; do
    if [[ "$role" == "$filter_role" ]]; then run_case "$role" "$seed" "$policy" "$plan" "$expect" || status=1; fi
  done < <(cat docs/qa/combat_diversity_511/{cases,native_supplement}.txt)
  exit "$status"
fi
