#!/usr/bin/env bash
# Run from an unmodified game checkout. The replay driver stays outside it.
set -euo pipefail
build=live
driver="$(cd "$(dirname "$0")"/../dev && pwd)/ritual_replay.gd"
for case in trio-hunt trio-assault mage-assault duo-assault duo-hunt ranger-assault pack-assault knight-assault; do
  IFS=- read -r roster plan <<< "$case"
  dir="$OUT/$case"
  mkdir -p "$dir"
  export XDG_DATA_HOME
  XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-ritual-XXXXXXXX)
  args=(--path . --fixed-fps 60 --audio-driver Dummy --script "$driver" -- "$build" "$roster" "$plan")
  if [[ "$case" == duo-hunt || "$case" == pack-assault || "$case" == trio-hunt ]]; then
    frames="$RUNNER_TEMP/$case"
    mkdir -p "$frames"
    timeout 360s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' \
      "$GODOT" --windowed --resolution 1280x720 --rendering-method gl_compatibility "${args[@]}" "$frames" > "$dir/trace.log" 2>&1 || { tail -c 1800 "$dir/trace.log"; exit 1; }
    ffmpeg -nostdin -loglevel error -framerate 60 -i "$frames/%04d.jpg" -an -c:v libx264 -threads 2 -preset veryfast -crf 14 -pix_fmt yuv420p -movflags +faststart "$dir/fight.mp4"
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
    [value] = [json.loads(line.split(" ",1)[1]) for line in lines if line.startswith("RITUAL_"+key+" ")]
    return value
r = read("REPORT")
assert r["build"] == sys.argv[2] and r["total"] > 0
assert len(read("CLOCK")) == r["ticks"] == len(read("VIEW"))
assert len(read("EVENTS")) == r["events"] and r["ticks"] > 100
if (d / "fight.mp4").exists():
    stream = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",str(d/"fight.mp4")]))["streams"][0]
    assert r["ticks"] + 30 == int(stream["nb_frames"])
    assert (stream["width"],stream["height"],stream["avg_frame_rate"]) == (1280,720,"60/1")
print(d.name, r["ticks"], r["loss"], r["covered"], r["total"], r["half"])
PY
done
(cd "$OUT" && sha256sum revision.txt driver.txt */* > evidence.sha256)
