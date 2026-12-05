#!/usr/bin/env bash
# Internal resource-footprint diagnostic. Run only in a disposable Git checkout.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
godot=${GODOT:?set GODOT to the tested Godot editor binary}
out=${1:?provide an output directory outside the checkout}
mkdir -p "$out"
out=$(realpath "$out")
case "$out/" in "$root/"*) echo "Output must be outside the project." >&2; exit 2;; esac
if [[ -e export_presets.cfg || -L export_presets.cfg ]]; then
  echo "Existing export_presets.cfg; refusing to overwrite it." >&2
  exit 2
fi
if ! git diff --quiet HEAD -- || [[ -n $(git ls-files --others --exclude-standard) ]]; then
  echo "Use a clean, disposable checkout; import may update local Godot metadata." >&2
  exit 2
fi
tmp=$(mktemp -d)
trap 'rm -f "$root/export_presets.cfg"; rm -rf "$tmp"' EXIT
mkdir -p "$tmp/empty" "$tmp/profile"
git rev-parse HEAD > "$out/revision.txt"
"$godot" --version > "$out/godot-version.txt"
cp scripts/ci/demo_export_presets.cfg export_presets.cfg
cp export_presets.cfg "$out/presets.txt"
cp scripts/ci/demo_export_pack_probe.gd.txt "$tmp/pack_probe.gd"
export XDG_DATA_HOME="$tmp/profile"
timeout 300s "$godot" --headless --path . --editor --import --quit > "$out/import.log" 2>&1
if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|Failed to load script' "$out/import.log"; then
  echo "Project import/parse failed" >&2; exit 1
fi
for v in Baseline Candidate; do
  timeout 300s "$godot" --headless --path . --export-pack "$v" "$tmp/$v.zip" > "$out/$v.log" 2>&1
  test -s "$tmp/$v.zip"
  if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|Failed to load script' "$out/$v.log"; then
    echo "$v export parse error" >&2; exit 1
  fi
  # The source tree must not satisfy a missing packed resource. Run from an empty cwd.
  (cd "$tmp/empty"; XDG_DATA_HOME="$tmp/profile-$v" timeout 90s "$godot" --headless \
    --main-pack "$tmp/$v.zip" --script "$tmp/pack_probe.gd") > "$out/$v-runtime.log" 2>&1
  grep -Fxq 'PACK_PROBE_RESULT 9' "$out/$v-runtime.log"
  if grep -Eq 'SCRIPT ERROR|Parse Error|Parser Error|Failed to load script' "$out/$v-runtime.log"; then
    echo "$v pack runtime probe failed" >&2; exit 1
  fi
done
python3 scripts/ci/audit_export_footprint.py --root . \
  --baseline "$tmp/Baseline.zip" --candidate "$tmp/Candidate.zip" \
  --baseline-runtime-log "$out/Baseline-runtime.log" --candidate-runtime-log "$out/Candidate-runtime.log" \
  --output "$out/footprint.json" | tee "$out/summary.log"
# Trap removes transient data packs even on failure. Output contains text evidence only.
