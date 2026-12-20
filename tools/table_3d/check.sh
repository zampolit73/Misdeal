#!/usr/bin/env bash
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
printf 'config_version=5\n' > "$work/project.godot"
cp "$src/check_sleeve.gd" "$work/"
blender -b --factory-startup -t 2 --python-exit-code 1 -P "$src/dealer_sleeve.py" -- "$work/dealer.glb"
godot --headless --path "$work" --editor --import --quit
godot --headless --path "$work" --script res://check_sleeve.gd | grep -F DEALER_SLEEVE_PASS
