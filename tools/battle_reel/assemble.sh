#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root="${TAKES:-/tmp}"
: > output/list.txt
for k in 0 1 2 3 4; do
  for stage in grave_bell iron_wall; do
    n="${k}_${stage}.mp4"
    test "$(ffprobe -v error -select_streams v -show_entries stream=nb_frames -of csv=p=0 "output/$n")" = "330"
    printf "file '%s'\n" "$n" >> output/list.txt
  done
done
bell=$(( $(node timeline.cjs grave_bell) * 1600 ))
wall=$(( $(node timeline.cjs iron_wall) * 1600 ))
cat > output/chapters.txt <<'CHAPTERS'
;FFMETADATA1
[CHAPTER]
TIMEBASE=1/1000
START=0
END=22000
title=Текущий интерфейс
[CHAPTER]
TIMEBASE=1/1000
START=22000
END=44000
title=A · Военный совет
[CHAPTER]
TIMEBASE=1/1000
START=44000
END=66000
title=B · Готический триптих
[CHAPTER]
TIMEBASE=1/1000
START=66000
END=88000
title=C · Театр волшебника
[CHAPTER]
TIMEBASE=1/1000
START=88000
END=110000
title=B+C · Витражи и медальоны
CHAPTERS
# Preserve the corresponding stereo mix from the reference take in every comparison.
ffmpeg -nostdin -loglevel error -y -i "$root/grave_bell/game.mp4" -i "$root/iron_wall/game.mp4" \
  -filter_complex "[0:a]atrim=start_sample=$bell:end_sample=$((bell+528000)),asetpts=PTS-STARTPTS,afade=t=in:d=0.12,afade=t=out:st=10.84:d=0.16[g];[1:a]atrim=start_sample=$wall:end_sample=$((wall+528000)),asetpts=PTS-STARTPTS,afade=t=in:d=0.12,afade=t=out:st=10.84:d=0.16[w];[g][w]concat=n=2:v=0:a=1,volume=12dB[out]" \
  -map '[out]' -ar 48000 -ac 2 -c:a pcm_s16le output/sound.wav
ffmpeg -nostdin -hide_banner -loglevel error -y -f concat -safe 0 -i output/list.txt -stream_loop 4 -i output/sound.wav -f ffmetadata -i output/chapters.txt -map_chapters 2 \
  -map 0:v:0 -map 1:a:0 -t 110 -c:v copy -c:a aac -b:a 192k -movflags +faststart \
  -metadata title='Misdeal · Интерфейс боя' -metadata comment='00:00 Текущий | 00:22 A | 00:44 B | 01:06 C | 01:28 B+C' output/Misdeal_Battle_UI_ABC.mp4
