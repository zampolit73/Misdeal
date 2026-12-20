#!/usr/bin/env bash
# Shared, strict native evidence gate; run from the repository root.
set -euo pipefail
python3 scripts/ci/verify_travel_batch03.py
dest="${1:?Usage: capture_travel_batch03_native.sh OUTPUT_DIR}"
mkdir -p "$dest"
timeout 240s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' \
  env LIBGL_ALWAYS_SOFTWARE=1 /tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64 \
  --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy \
  --script res://scripts/dev/travel_batch03_capture.gd -- "$dest" --table-2d 2>&1 | tee "$dest/capture.log"
grep -Fq 'BATCH03_NATIVE_PASS: 72/72 live V5 Event → Travel → Table routes; 288 legacy V4 samples; 576 V5 samples; 360 native frames' "$dest/capture.log"
test "$(find "$dest" -maxdepth 1 -name '*.jpg' -type f | wc -l)" -eq 360
if grep -Eq 'SCRIPT ERROR|Parse Error|Assertion failed|Shader compilation failed' "$dest/capture.log"; then exit 1; fi
(cd "$dest" && find . -maxdepth 1 -name '*.jpg' -type f -print0 | sort -z | xargs -0 sha256sum > frames.sha256)
