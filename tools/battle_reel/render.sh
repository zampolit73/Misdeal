#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p output
cut="${1:?variant}"
arena="${2:?stage}"
root="${TAKES:-/tmp}"
src="$root/$arena/clean.mp4"
if [[ "$cut" == 0 ]]; then src="$root/$arena/game.mp4"; fi
start="$(node timeline.cjs "$arena")"
export START="$start"
frames="${FRAMES:-330}"
stop=$((start+frames))
part="output/${cut}_${arena}.mp4"
ffmpeg -nostdin -loglevel error -threads 2 -i "$src" -an -vf "trim=start_frame=$start:end_frame=$stop,setpts=PTS-STARTPTS" -fps_mode passthrough -pix_fmt rgba -f rawvideo -threads 2 - | \
node --max-old-space-size=680 hud.cjs "$cut" "$arena" | \
ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt rgba -s 1920x1164 -r 30 -i - -an -threads 3 -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 18 -g 60 -movflags +faststart "$part"
ffprobe -v error -show_entries stream=nb_frames,duration -of csv=p=0 "$part"
