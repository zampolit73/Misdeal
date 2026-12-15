#!/usr/bin/env bash
# Lossless atlas packing. ImageMagick 7.1.1-43, GNU coreutils.
set -euo pipefail
export MAGICK_THREAD_LIMIT=1
echo 'db83bc0eb50c7bdd3866140a5b6cf6bba07367919d23f7d493d75b04fa01b1e8  medic.png
1c04ae3a2345d1ef18310a8d702a7ac0c8b7f49de3c65fc39a4e889a58264e1e  trapper.png
84fed6435ea85907273832e50860e21447bd8f639079bf65c92288493ffaf7b2  cutthroat.png
7965fccc2726e32a4ed59e002cbecba03aa12d9f4c0f7defb9aacf327057a59d  steps.png' | sha256sum --check
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
rows=(4 6 6 3 6)
roles=(road_field_medic road_trapper road_cutthroat)
masters=(medic.png trapper.png cutthroat.png)
scales=(40.1 40.6 40)
turns=(21.8 22.2 22.3)
exposure=(0.894 0.87 0.875)
for j in 0 1 2;do
 role=${roles[j]}
 parts=()
 for r in {0..4};do
  for ((i=0;i<rows[r];i++)); do
   file="$stage/$r-$i.png"
   crop="229x229+$((i*229))+$((r*229))"
   source=${masters[j]}
   factor=${scales[j]}
   gamma=1
   offsets=(0 0 0 0 0 0)
   if [[ $r = 1 ]];then
     case $j in
       0) offsets=(0 0 -2 0 1 -1);;
       1) offsets=(-1 2 -1 -2 2 1);;
       2) offsets=(-2 1 -1 -1 2 0);;
     esac
     if [[ $i -ge 3 ]];then
       source=steps.png
       crop="418x418+$(((i-3)*418))+$((j*418))"
       factor=${turns[j]}
       gamma=${exposure[j]}
     fi
   elif [[ $r = 2 ]];then
     case $j in
       0) offsets=(0 -1 0 5 4 1);;
       1) offsets=(0 0 1 4 3 0);;
       2) offsets=(0 0 1 4 5 0);;
     esac
   elif [[ $r = 4 ]];then
     offsets=(0 0 1 1 1 0)
   fi
   dx=${offsets[i]}
   fit="$factor%"
   if [[ $r = 0 ]];then
     # Keep the footprint steady and cap the idle height change at two pixels.
     case $j in
       0) idle=(46x82 47x82 47x82 46x81);;
       1) idle=(58x78 57x79 56x79 58x77);;
       2) idle=(50x77 50x77 50x78 50x76);;
     esac
     fit="${idle[i]}!"
   fi
   magick "$source" -crop "$crop" +repage -channel A -level 16%,92% +channel -background none -trim +repage -filter Lanczos -resize "$fit" -channel A -level 14%,83% +channel -background none -trim +repage -channel RGB -gamma "$gamma" +channel -depth 8 "$file"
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
