#!/usr/bin/env bash
# Native paired recordings for the movement comparison. Keep the normal
# center focus fight and a separate solo run with real strong impacts.
set -euo pipefail

function capture_armory_pair() {
  local name=$1 roster=$2 plan=$3 mode=${4:-impact} formation=${5:-0}
  local first=c second=d
  if [[ $mode == footwork ]]; then first=d; second=e; fi
  local dest="$OUT/$name" frames="$RUNNER_TEMP/$name"
  mkdir -p "$dest" "$frames"
  XDG_DATA_HOME=$(mktemp -d) timeout 360s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' \
    "$GODOT" --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 \
    --script res://scripts/dev/armory_choreography_audit.gd -- "$mode" "$roster" "$formation" "$plan" "$frames" 2>&1 | tee "$dest/trace.log"
  if grep -E 'SCRIPT ERROR|ERROR:|Assertion failed' "$dest/trace.log"; then exit 1; fi
  for v in "$first" "$second"; do
    cp "$frames/${v}_"{prep,result}.jpg "$dest/"
    ffmpeg -nostdin -loglevel error -framerate 30 -i "$frames/${v}_%04d.jpg" -an -c:v libx264 -threads 2 -preset fast -crf 13 -pix_fmt yuv420p -movflags +faststart "$dest/$v.mp4"
  done
  (
    cd "$dest"
    python3 - "$roster" "$first" "$second" "$formation" <<'PY'
import json, subprocess, sys
from pathlib import Path
lines = Path("trace.log").read_text().splitlines()
def rows(tag):
    return [json.loads(line.split(" ", 1)[1]) for line in lines if line.startswith(tag+" ")]
c, d = rows("ARMORY_LINK")
result, = rows("ARMORY_STAGE_RESULT")
motions = rows("IMPACT_RESULT")
first, second, formation = sys.argv[2:]
assert len(motions) == (2 if second == 'e' else 1)
motion = motions[-1]
assert result["failures"] == 0 and result["pairs"] == 1 and result["ticks"] > 100
assert c.pop("version") == first and d.pop("version") == second and c == d
assert c["formation"] == int(formation)
assert motion["kills"] == 3 and motion["hits"] > 0 and motion["peak_offset"] > 5
assert max(motion["travel"].values()) > 10 and len(motion["travel"]) == 2
if second == "e":
    foot, = rows("FOOTWORK_RESULT")
    assert foot["samples"] > 100 and foot["errors"] == 0 and 0 < foot["max_step"] <= 3.01
    old, new = rows("STAGE_COVERAGE")
    assert old["samples"] == new["samples"] > 100 and new["fraction"] < old["fraction"]
    assert new["worst"] < 0.5 and new["worst"] < old["worst"]
    if sys.argv[1] == "0":
        assert old["worst"] > 0.85 and new["worst"] < 0.25
    for k in ("hits","strong","kills","release"):
        assert motions[0][k] == motions[1][k]
if sys.argv[1] == "0":
    assert motion["strong"] > 0 and c["contact_at"] > 0
elif sys.argv[1] == "4":
    assert c["break_at"] > 0 and c["contact_at"] < 0
    assert all(motion["windup"].get(role) for role in ("knight","mage","ranger"))
for v in (first,second):
    stream = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",v+".mp4"]))["streams"][0]
    assert (stream["width"],stream["height"],stream["avg_frame_rate"],int(stream["nb_frames"])) == (1280,720,"30/1",c["frames"])
PY
    sha256sum *.mp4 *.jpg trace.log > evidence.sha256
  )
}

capture_armory_pair trio 4 focus
capture_armory_pair knight 0 assault
capture_armory_pair passing 0 assault footwork 1
capture_armory_pair crossing 3 focus footwork 1
capture_armory_pair center 4 focus footwork 0
