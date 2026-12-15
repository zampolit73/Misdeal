#!/usr/bin/env bash
# From this directory with ImageMagick 7.1.1-43 and GNU coreutils.
# Source rectangles are half-open. Normalize occupied alpha to baseline 93.
set -euo pipefail
export MAGICK_THREAD_LIMIT=1
echo '94d85e15e036fd92014a4617d91d373c62c8f1ba0ca620cd328f8a0d6ade2348  v2.png
13ba10b762af0c0b51e8ecd060869c3a7ebe3e83fe13bc9bbe31678d80f33061  gait.png' |sha256sum --check
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
parts=()
rows=(4 6 6 3 6)
# Use the face and shoulder to register the walk. Foot travel stays inside the cell.
for r in {0..4}; do
 for ((i=0;i<rows[r];i++)); do
  file="$stage/$r-$i.png"
  source=v2.png
  factor=38.5
  dx=0
  crop="229x229+$((i*229))+$((r*229))"
  if [[ $r = 4 && $i = 3 ]];then crop=223x229+683+916;fi
  if [[ $r = 2 && $i = 4 ]];then crop=229x241+916+458;fi
  if [[ $r = 4 && $i = 4 ]];then crop=225x229+912+916;fi
  if [[ $r = 4 && $i = 5 ]];then crop=236x229+1138+916;fi
  if [[ $r = 1 ]];then
   source=gait.png
   crop="512x512+$((i%3*512))+$((i/3*512))"
   factor=15.9
   offsets=(0 4 2 0 4 2)
   dx=${offsets[i]}
  fi
  magick "$source" -crop "$crop" +repage -channel A -level 9%,92% +channel -background none -trim +repage -filter Lanczos -resize "$factor%" -channel A -level 18%,83% +channel -background none -trim +repage -depth 8 "$file"
  read -r w h < <(magick identify -format '%w %h\n' "$file")
  x=$(((96-w)/2+dx)); y=$((93-h))
  printf '%d %d @ %d %d size %dx%d\n' "$r" "$i" "$x" "$y" "$w" "$h"
  ((x>=2 && x+w<=94 && y>=2))
  parts+=("$file" -geometry "+$((i*96+x))+$((r*96+y))" -composite)
 done
done
magick -size 576x480 xc:none "${parts[@]}" -depth 8 -strip -define webp:lossless=true -define webp:method=6 road_cleaver.webp
base64 -w0 road_cleaver.webp > road_cleaver.webp.b64
sha256sum road_cleaver.webp road_cleaver.webp.b64
