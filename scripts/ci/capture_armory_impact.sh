#!/usr/bin/env bash
# Native paired recordings for the movement comparison. Keep the normal
# center focus fight and a separate solo run with real strong impacts.
set -euo pipefail

function capture_armory_pair() {
  local name=$1 roster=$2 plan=$3 mode=${4:-impact} formation=${5:-0}
  local first=c second=d rate=30
  if [[ $mode == footwork ]]; then first=d; second=e; fi
  if [[ $mode == melee ]]; then first=e; second=f; fi
  if [[ $mode == heroes ]]; then first=f; second=g; fi
  if [[ $mode == enemies ]]; then first=g; second=h; fi
  if [[ $mode == alignment ]]; then first=h; second=i; rate=60; fi
  if [[ $mode == weight ]]; then first=i; second=j; rate=60; fi
  local dest="$OUT/$name" frames="$RUNNER_TEMP/$name"
  mkdir -p "$dest" "$frames"
  XDG_DATA_HOME=$(mktemp -d) timeout 360s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' \
    "$GODOT" --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 \
    --script res://scripts/dev/armory_choreography_audit.gd -- "$mode" "$roster" "$formation" "$plan" "$frames" 2>&1 | tee "$dest/trace.log"
  if grep -E 'SCRIPT ERROR|ERROR:|Assertion failed' "$dest/trace.log"; then exit 1; fi
  for v in "$first" "$second"; do
    cp "$frames/${v}_"{prep,result}.jpg "$dest/"
    ffmpeg -nostdin -loglevel error -framerate "$rate" -i "$frames/${v}_%04d.jpg" -an -c:v libx264 -threads 2 -preset fast -crf 13 -pix_fmt yuv420p -movflags +faststart "$dest/$v.mp4"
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
assert len(motions) == (2 if second in ('e','f','g','h','i','j') else 1)
motion = motions[-1]
assert result["failures"] == 0 and result["pairs"] == 1 and result["ticks"] > 100
assert c.pop("version") == first and d.pop("version") == second and c == d
assert c["formation"] == int(formation)
assert motion["kills"] == 3 and motion["hits"] > 0 and motion["peak_offset"] > 5
assert max(motion["travel"].values()) > 10
if second == "j":
    old, new = rows("MELEE_RESULT")
    assert (old["variant"],new["variant"]) == ("i","j")
    assert old["gaps"] == new["gaps"] and max(new["gaps"]) <= 12
    assert all(row["errors"] == 0 for tag in ("ENEMY_RESULT","FOOTWORK_RESULT","WEIGHT_RESULT") for row in rows(tag))
    assert all(row["worst"] < .5 for row in rows("STAGE_COVERAGE"))
    assert c["frames"] == result["ticks"]
    assert rows("STYLE_RESULT")[0] == rows("STYLE_RESULT")[1]
    before, after = [r["hits"] for r in rows("WEIGHT_RESULT")]
    def identity(items):
        return [(r["at"],r["target"],r["from"],r["start"]) for r in items]
    assert identity(before) == identity(after)
    assert not any(r["edge"] for r in before)
    if c["plan"] == "focus" and sys.argv[1] == "0":
        assert {r["target"] for r in after if r["edge"]} == {"bone_thrall","bone_bailiff","crypt_guard"}
        for role in ("bone_thrall","bone_bailiff"):
            old_dx,new_dx = [abs(next(r["dx"] for r in hits if r["target"]==role)) for hits in (before,after)]
            assert new_dx >= old_dx + 3
    if sys.argv[1] == "4":
        assert before == after == []
    for key in ("hits","strong","kills","release"):
        assert motions[0][key] == motions[1][key]
elif second == "i":
    old, new = rows("MELEE_RESULT")
    assert (old["variant"],new["variant"]) == ("h","i")
    assert len(old["gaps"]) == len(new["gaps"]) > 0
    assert max(old["gaps"]) > 30 and max(new["gaps"]) <= 12
    assert rows("ENEMY_RESULT")[1]["errors"] == 0
    assert rows("STYLE_RESULT")[0] == rows("STYLE_RESULT")[1]
    assert all(row["errors"] == 0 for row in rows("FOOTWORK_RESULT"))
    assert all(row["worst"] < .5 for row in rows("STAGE_COVERAGE"))
    assert c["frames"] == result["ticks"]
    assert [(r[1],r[2],r[3]) for r in rows("MELEE_CONTACT") if r[0]=="h"] == [(r[1],r[2],r[3]) for r in rows("MELEE_CONTACT") if r[0]=="i"]
    for key in ("hits","strong","kills","release"):
        assert motions[0][key] == motions[1][key]
else:
    assert len(motion["travel"]) == 2
if second == "h":
    enemies, = rows("ENEMY_RESULT")
    activity = enemies["ticks"]
    assert enemies["errors"] == 0
    for role in ("crypt_guard","bone_bailiff","bone_thrall"):
        assert activity[role+".walk"] > 0
    for role in ("bone_bailiff","bone_thrall"):
        assert activity[role+".contact"] > 0 and activity[role+".load"] > 0
    assert activity["crypt_guard.charge"] > 0
    assert (activity.get("crypt_guard.stagger",0) > 0) == (c["break_at"] > 0)
    assert (activity.get("crypt_guard.sweep",0) > 0) == (c["resolved"] > 0)
    assert len(rows("STYLE_RESULT")) == 2 and rows("STYLE_RESULT")[0] == rows("STYLE_RESULT")[1]
if second in ("g","h"):
    styles = rows("STYLE_RESULT")[-1]
    assert styles["errors"] == 0
    assert all(styles["loads"].get(hero, 0) and styles["releases"].get(hero, 0) for hero in c["party"])
    if "ranger" in c["party"]:
        assert 18 < styles["ranger_step"] <= 21
    if "knight" in c["party"]:
        assert 10 < styles["knight_set"] <= 12.01
    assert all(x["errors"] == 0 for x in rows("FOOTWORK_RESULT"))
    assert all(x["worst"] < 0.5 for x in rows("STAGE_COVERAGE"))
    for key in ("hits","strong","kills","release"):
        assert motions[0][key] == motions[1][key]
if second == "f":
    old, new = rows("MELEE_RESULT")
    assert [old["variant"],new["variant"]] == ["e","f"]
    assert old["braces"] == 0 and new["braces"] == int(c["plan"] == "guard")
    assert old["glint_ticks"] == 0 and new["glint_ticks"] == (10 if c["plan"] == "guard" else 0)
    assert len(old["gaps"]) == len(new["gaps"]) > 0
    assert sum(new["gaps"]) < sum(old["gaps"])
    assert all(x["worst"] < 0.5 for x in rows("STAGE_COVERAGE"))
    assert all(x["errors"] == 0 for x in rows("FOOTWORK_RESULT"))
    for k in ("hits","strong","kills","release"):
        assert motions[0][k] == motions[1][k]
    if c["plan"] == "guard" and c["formation"] == 1:
        assert abs(c["sweep_loss"]-24.192) < 0.001
    if c["plan"] == "assault" and c["formation"] == 0:
        assert max(new["gaps"]) < 10 and max(old["gaps"]) > 40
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
elif sys.argv[1] == "5":
    assert "jack" in c["party"] and c["break_at"] > 0
    if second == "i":
        assert c["plan"] == "staged"
    else:
        assert c["plan"] == "defense" and max(new["gaps"]) < 3
elif sys.argv[1] == "4":
    assert c["break_at"] > 0 and c["contact_at"] < 0
    assert all(motion["windup"].get(role) for role in ("knight","mage","ranger"))
for v in (first,second):
    stream = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",v+".mp4"]))["streams"][0]
    assert (stream["width"],stream["height"],stream["avg_frame_rate"],int(stream["nb_frames"])) == (1280,720,"60/1" if second in ("i","j") else "30/1",c["frames"])
PY
    sha256sum *.mp4 *.jpg trace.log > evidence.sha256
  )
}

if [[ ${1:-} == weight ]]; then
  capture_armory_pair knight 0 focus weight
  capture_armory_pair normal 0 assault weight
  capture_armory_pair trio 4 focus weight
  exit 0
fi

if [[ ${1:-} == alignment ]]; then
  capture_armory_pair knight 0 focus alignment
  capture_armory_pair duo 3 assault alignment 1
  capture_armory_pair jack 5 staged alignment 1
  exit 0
fi

if [[ ${1:-} == enemies ]]; then
  capture_armory_pair company 4 focus enemies
  capture_armory_pair knight 0 assault enemies
  capture_armory_pair lower 0 assault enemies 1
  exit 0
fi

if [[ ${1:-} == heroes ]]; then
  capture_armory_pair company 4 focus heroes
  capture_armory_pair knight 0 assault heroes
  capture_armory_pair ranger 1 assault heroes
  exit 0
fi

capture_armory_pair trio 4 focus
capture_armory_pair knight 0 assault
capture_armory_pair passing 0 assault footwork 1
capture_armory_pair crossing 3 focus footwork 1
capture_armory_pair center 4 focus footwork 0
capture_armory_pair step 0 assault melee 0
capture_armory_pair guard 0 guard melee 1
capture_armory_pair company 4 focus melee 0
capture_armory_pair defense 5 defense melee 0
