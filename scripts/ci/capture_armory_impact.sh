#!/usr/bin/env bash
# Native paired recordings for the movement comparison. Keep the normal
# center focus fight and a separate solo run with real strong impacts.
set -euo pipefail

function capture_armory_pair() {
  local name=$1 roster=$2 plan=$3
  local dest="$OUT/$name" frames="$RUNNER_TEMP/$name"
  mkdir -p "$dest" "$frames"
  XDG_DATA_HOME=$(mktemp -d) timeout 360s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' \
    "$GODOT" --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 \
    --script res://scripts/dev/armory_choreography_audit.gd -- impact "$roster" 0 "$plan" "$frames" 2>&1 | tee "$dest/trace.log"
  if grep -E 'SCRIPT ERROR|ERROR:|Assertion failed' "$dest/trace.log"; then exit 1; fi
  for v in c d; do
    cp "$frames/${v}_"{prep,result}.jpg "$dest/"
    ffmpeg -nostdin -loglevel error -framerate 30 -i "$frames/${v}_%04d.jpg" -an -c:v libx264 -threads 2 -preset fast -crf 13 -pix_fmt yuv420p -movflags +faststart "$dest/$v.mp4"
  done
  (
    cd "$dest"
    python3 - "$roster" <<'PY'
import json, subprocess, sys
from pathlib import Path
lines = Path("trace.log").read_text().splitlines()
def rows(tag):
    return [json.loads(line.split(" ", 1)[1]) for line in lines if line.startswith(tag+" ")]
c, d = rows("ARMORY_LINK")
result, = rows("ARMORY_STAGE_RESULT")
motion, = rows("IMPACT_RESULT")
assert result["failures"] == 0 and result["pairs"] == 1 and result["ticks"] > 100
assert c.pop("version") == "c" and d.pop("version") == "d" and c == d
assert motion["kills"] == 3 and motion["hits"] > 0 and motion["peak_offset"] > 5
assert max(motion["travel"].values()) > 10 and len(motion["travel"]) == 2
if sys.argv[1] == "0":
    assert motion["strong"] > 0 and c["contact_at"] > 0
else:
    assert c["break_at"] > 0 and c["contact_at"] < 0
    assert all(motion["windup"].get(role) for role in ("knight","mage","ranger"))
for v in ("c","d"):
    stream = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",v+".mp4"]))["streams"][0]
    assert (stream["width"],stream["height"],stream["avg_frame_rate"],int(stream["nb_frames"])) == (1280,720,"30/1",c["frames"])
PY
    sha256sum *.mp4 *.jpg trace.log > evidence.sha256
  )
}

capture_armory_pair trio 4 focus
capture_armory_pair knight 0 assault
