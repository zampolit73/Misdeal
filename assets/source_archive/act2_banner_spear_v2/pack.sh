#!/usr/bin/env bash
# Lossless atlas packing. ImageMagick 7.1.1-43, GNU coreutils.
set -euo pipefail
export MAGICK_THREAD_LIMIT=1
echo 'ba1ce8d09f67bb71de78e3761911d3c2f4b390ed2e1fdf50277f00ce7ef134ae  banner.png
b9cd18735204e143f3a7c49fcce184bf02871ee46ae79ddc2beca9d93e728e15  spearman.png
98aeaf122963855e3c11330fb7cd29bd86530e2c8eec59d7bca6f53c74269015  steps.png' | sha256sum --check
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
rows=(4 6 6 3 6)
for role in road_banner road_spearman;do
 parts=()
 for r in {0..4};do
  for ((i=0;i<rows[r];i++)); do
   file="$stage/$r-$i.png"
   # Explicit gutters preserve the wide flag and each separate silhouette.
   widths=(0 229 458 687 916 1145 1374)
   if [[ $role = road_banner ]];then
    source=banner.png
    factor=38.5
    case $r in
      0) widths=(0 218 450 665 905); offsets=(-10 -9 -10 -11);;
      1) offsets=(-6 -8 -7 -2 -7 -3);;
      2) widths=(0 204 429 670 912 1111 1374);offsets=(-8 -4 0 2 -3 -7);;
      3) widths=(0 205 440 666);offsets=(-6 -6 -5);;
      4) widths=(0 214 435 660 889 1123 1374);offsets=(-7 -5 -3 -1 0 0);;
    esac
   else
    source=spearman.png
    factor=40.8
    case $r in
      0) offsets=(4 4 4 4);;
      1) offsets=(3 4 4 1 3 4);;
      2) widths=(0 232 460 674 934 1152 1374);offsets=(3 2 3 1 1 3); if [[ $i = 3 ]];then factor=37.6;fi;;
      3) offsets=(2 4 4);;
      4) offsets=(2 3 3 1 1 0);;
    esac
   fi
   crop="$((widths[i+1]-widths[i]))x229+${widths[i]}+$((r*229))"
   gamma=1
   if [[ $r = 1 && $i -ge 3 ]];then
    source=steps.png
    if [[ $role = road_banner ]];then
      crop="512x512+$(((i-3)*512))+0";factor=16.88;gamma=0.882
    else
      crop="512x512+$(((i-3)*512))+512";factor=18.1;gamma=0.83
    fi
   fi
   dx=${offsets[i]}
   magick "$source" -crop "$crop" +repage -channel A -level 10%,92% +channel -background none -trim +repage -filter Lanczos -resize "$factor%" -channel A -level 14%,83% +channel -background none -trim +repage -channel RGB -gamma "$gamma" +channel -depth 8 "$file"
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
