#!/usr/bin/env bash
# Run from an unmodified game checkout. The replay driver stays outside it.
set -euo pipefail
build=$1
driver="$(cd "$(dirname "$0")"/../dev && pwd)/armory_comparison.gd"
for case in solo-focus-0 trio-focus-0 trio-assault-0 solo-assault-0 solo-focus-1 solo-assault-1 trio-focus-1 trio-assault-1; do
  IFS=- read -r roster plan lane <<< "$case"
  dir="$OUT/$case"
  mkdir -p "$dir"
  export XDG_DATA_HOME
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-armory20-XXXXXXXX)
  args=(--path . --fixed-fps 60 --audio-driver Dummy --script "$driver" -- "$build" "$roster" "$plan" "$lane")
  if [[ "$case" == solo-focus-0 || "$case" == trio-*-0 ]]; then
    frames="$RUNNER_TEMP/$case"
    mkdir -p "$frames"
    timeout 360s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' \
      "$GODOT" --windowed --resolution 1280x720 --rendering-method gl_compatibility "${args[@]}" "$frames" > "$dir/trace.log" 2>&1 || { tail -c 1800 "$dir/trace.log"; exit 1; }
    cp "$frames"/{prep,result}.jpg "$dir/"
    if [[ "$build" == main ]]; then cp "$frames/table.jpg" "$dir/"; fi
    ffmpeg -nostdin -loglevel error -framerate 60 -i "$frames/%04d.jpg" -an -c:v libx264 -threads 2 -preset fast -crf 12 -pix_fmt yuv420p -movflags +faststart "$dir/fight.mp4"
  else
    timeout 120s "$GODOT" --headless "${args[@]}" > "$dir/trace.log" 2>&1 || { tail -c 1800 "$dir/trace.log"; exit 1; }
  fi
  if grep -E 'SCRIPT ERROR|ERROR:|Assertion failed' "$dir/trace.log"; then exit 1; fi
  python3 - "$dir" "$build" <<'PY'
from pathlib import Path
import json, subprocess, sys
d = Path(sys.argv[1])
lines = (d / "trace.log").read_text().splitlines()
def read(key):
    [value] = [json.loads(line.split(" ",1)[1]) for line in lines if line.startswith("ARMORY_"+key+" ")]
    return value
r = read("COMPARE")
assert r["version"] == sys.argv[2] and not r["failures"]
assert len(read("CLOCK")) == r["ticks"] and len(read("EVENTS")) == r["events"]
assert r["coverage"][1] > 0 and r["ticks"] > 100
if (d / "fight.mp4").exists():
    stream = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",str(d/"fight.mp4")]))["streams"][0]
    assert r["frames"] == r["ticks"] + r["tail"] == int(stream["nb_frames"])
    assert (stream["width"],stream["height"],stream["avg_frame_rate"]) == (1280,720,"60/1")
else:
    assert r["frames"] == 0
print(d.name, r["version"], r["ticks"], r["lost"], r["interrupted"], r["half_hidden"])
PY
done
(cd "$OUT" && sha256sum revision.txt driver.txt */* > evidence.sha256)
