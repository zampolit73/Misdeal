#!/usr/bin/env bash
# The trace deliberately separates the post-result frames from combat ticks.
set -euo pipefail
function record_armory_finish() {
  local name=$1 roster=$2 plan=$3
  local dest="$OUT/$name" frames="$RUNNER_TEMP/$name"
  mkdir -p "$dest" "$frames"
  XDG_DATA_HOME=$(mktemp -d) timeout 360s xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' \
    "$GODOT" --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 \
    --script res://scripts/dev/armory_choreography_audit.gd -- falls "$roster" 0 "$plan" "$frames" 2>&1 | tee "$dest/trace.log"
  if grep -E 'SCRIPT ERROR|ERROR:|Assertion failed' "$dest/trace.log"; then exit 1; fi
  for v in j k; do
    cp "$frames/${v}_"{prep,result}.jpg "$dest/"
    ffmpeg -nostdin -loglevel error -framerate 60 -i "$frames/${v}_%04d.jpg" -an -c:v libx264 -threads 2 -preset fast -crf 13 -pix_fmt yuv420p -movflags +faststart "$dest/$v.mp4"
  done
  (
    cd "$dest"
    python3 - "$name" <<'PY'
from pathlib import Path
import json, subprocess, sys
lines=Path('trace.log').read_text().splitlines()
def rows(tag):
    return [json.loads(l.split(' ',1)[1]) for l in lines if l.startswith(tag+' ')]
result,=rows("ARMORY_STAGE_RESULT")
assert result['failures']==0 and result['pairs']==1 and result['ticks']>100
old,new=rows("ARMORY_LINK")
assert old.pop('version')=='j' and new.pop('version')=='k' and old==new
assert new['frames']==result['ticks'] and new['won']
j,k=rows('FALL_RESULT')
assert (j['variant'],k['variant'])==('j','k')
assert j['panel']==0 and k['panel']==42 and j['tail']==k['tail']==54
assert len(k['deaths'])==3 and j['deaths'][-1]['seen']==[]
for a,b in zip(j['deaths'],k['deaths']):
    assert a['at']==b['at'] and a['role']==b['role'] and a['source']==b['source']
    assert b['seen']==b['cels']==list(range(6)) and b['landing']
    assert b['alpha']>=0.90 and b['travel']<=43.75
if sys.argv[1]=='trio':
    assert new['break_at']>0 and new['resolved']==0
    assert k['deaths'][0]['at']==k['deaths'][1]['at'] and k['deaths'][0]['source']=='mage'
assert rows("MELEE_RESULT")[0]['gaps']==rows("MELEE_RESULT")[1]['gaps']
assert all(s['worst']<0.50 for s in rows("STAGE_COVERAGE"))
for v in ('j','k'):
    stream=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-of','json',v+'.mp4']))['streams'][0]
    assert (stream['width'],stream['height'],stream['avg_frame_rate'],int(stream['nb_frames']))==(1280,720,'60/1',new['frames']+54)
PY
    sha256sum *.mp4 *.jpg trace.log > evidence.sha256
  )
}
record_armory_finish knight 0 focus
record_armory_finish normal 0 assault
record_armory_finish trio 4 focus
