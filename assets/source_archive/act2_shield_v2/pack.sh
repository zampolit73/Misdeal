#!/usr/bin/env bash
# Run in this directory, ImageMagick 7.1.1-43, GNU coreutils.
set -euo pipefail
export MAGICK_THREAD_LIMIT=1
echo 'c3a95503014d848b4fe05404dd3463bfbfe5931d18b1d083aa3bd6aa59bad8e6  v2.png
a2f5d61561e17abad714a034002697a97275a2722bc0a82d4138bb8663d672b5  motion.png
dcf9da1f055e0e9b0e863a6b06fae28f295b3d31638d4618b338ae1b245db6eb  left.png
f49015ebc5f29c581564ddb25600197a3392563e3b86f05757ff2301861ec765  right.png'|sha256sum --check
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
parts=()
rows=(4 6 6 3 6)
for r in {0..4};do
 for ((i=0;i<rows[r];i++)); do
  file="$stage/$r-$i.png"
  source=v2.png
  factor=41
  dx=0
  crop="229x229+$((i*229))+$((r*229))"
  if [[ $r = 1 || $r = 2 ]]; then
   source=motion.png
   crop="362x362+$((i%3*362))+$(((r-1)*724+i/3*362))"
   factor=23.7
   if [[ $r = 1 ]];then
    # Two dedicated half-strides. Register head, let planted foot travel.
    if [[ $i -lt 3 ]]; then source=left.png;else source=right.png;fi
    crop="724x724+$((i%3*724))+0"
    stride=(11.45 11.7 11.6 11.4 11.7 11.55)
    factor=${stride[i]}
    offsets=(0 0 2 0 2 1)
   else
    offsets=(0 -3 -5 2 2 0)
    if [[ $i = 3 ]];then crop=406x362+0+1086; fi
    if [[ $i = 4 ]];then crop=315x362+409+1086;fi
   fi
   dx=${offsets[i]}
  fi
  magick "$source" -crop "$crop" +repage -channel A -level 10%,92% +channel -background none -trim +repage -filter Lanczos -resize "$factor%" -channel A -level 18%,83% +channel -background none -trim +repage -depth 8 "$file"
  read -r w h < <(magick identify -format '%w %h\n' "$file")
  x=$(((96-w)/2+dx));y=$((93-h))
  printf '%d %d @ %d %d size %dx%d\n' "$r" "$i" "$x" "$y" "$w" "$h"
  ((x>=2 && x+w<=94 && y>=2))
  parts+=("$file" -geometry "+$((i*96+x))+$((r*96+y))" -composite)
 done
done
magick -size 576x480 xc:none "${parts[@]}" -depth 8 -strip -define webp:lossless=true -define webp:method=6 royal_deserter_shield.webp
base64 -w0 royal_deserter_shield.webp > royal_deserter_shield.webp.b64
sha256sum royal_deserter_shield.webp royal_deserter_shield.webp.b64
