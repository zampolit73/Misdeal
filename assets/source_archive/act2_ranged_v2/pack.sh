#!/usr/bin/env bash
# Misdeal ranged road enemies. ImageMagick 7.1.1-43 and GNU coreutils.
set -euo pipefail
export MAGICK_THREAD_LIMIT=1
echo '8ede5d8d70c4d326b550a255e03605815e3cb809614b35d3927f80f3dfd13e9b  crossbow.png
95f005d0d3c499fec3ddb398f230232db4737ef606053d61e868bb2d8844c3ea  scout.png
3cf2b0844b1ac9cd046334846635669c7be86b4484dcfe10d4904c38075a8e00  steps.png' |sha256sum --check
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
rows=(4 6 6 3 6)
for role in road_scout road_deserter_crossbow;do
 parts=()
 for r in {0..4};do
  for ((i=0;i<rows[r];i++)); do
   file="$stage/$r-$i.png"
   crop="229x229+$((i*229))+$((r*229))"
   dx=0
   if [[ $role = road_scout ]];then
    source=scout.png
    factor=41.1
    if [[ $r = 1 ]];then offsets=(1 0 0 2 1 2);dx=${offsets[i]};fi
    if [[ $r = 2 ]];then offsets=(0 1 4 7 2 0);dx=${offsets[i]};fi
   else
    source=crossbow.png
    factor=40.1
    if [[ $r = 2 ]];then offsets=(0 1 3 5 2 0);dx=${offsets[i]};fi
   fi
   if [[ $r = 1 && $i -ge 3 ]];then
    source=steps.png
    if [[ $role = road_scout ]];then
     crop="512x512+$(((i-3)*512))+0"
     factor=18.15
     offsets=(0 0 0 -2 1 1)
    else
     crop="512x512+$(((i-3)*512))+512"
     factor=17.95
     offsets=(0 0 0 0 0 0)
    fi
    dx=${offsets[i]}
   fi
   magick "$source" -crop "$crop" +repage -channel A -level 10%,92% +channel -background none -trim +repage -filter Lanczos -resize "$factor%" -channel A -level 14%,83% +channel -background none -trim +repage -depth 8 "$file"
   read -r w h < <(magick identify -format '%w %h\n' "$file")
   x=$(((96-w)/2+dx));y=$((93-h))
   printf '%s %d %d @ %d %d size %dx%d\n' "$role" "$r" "$i" "$x" "$y" "$w" "$h"
   ((x>=2 && x+w<=94 && y>=2))
   parts+=("$file" -geometry "+$((i*96+x))+$((r*96+y))" -composite)
  done
 done
 magick -size 576x480 xc:none "${parts[@]}" -depth 8 -strip -define webp:lossless=true -define webp:method=6 "$role-v2.webp"
 base64 -w0 "$role-v2.webp" > "$role-v2.webp.b64"
 sha256sum "$role-v2.webp" "$role-v2.webp.b64"
done
