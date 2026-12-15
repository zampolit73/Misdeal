#!/usr/bin/env bash
# Supply a repository directory containing the approved D420 input sheets.
set -euo pipefail
export MAGICK_THREAD_LIMIT=1
dir="$1/assets/pixel/units/enemy_visual_polish"
shift
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
for role in "$@";do
 base="$dir/$role.webp.b64"
 base64 -d "$base" > "$stage/in.webp"
 source="masters/$role.png"
 parts=()
 case "$role" in
  skeleton) heights=(72 71 73 72 70 73 69 76 64 61 65 68);offset=(0 -1 0 0 -1 0 -2 -1 1 1 1 0); gamma=1;;
  crypt_guard) heights=(78 77 79 78 77 79 74 81 82 65 72 77);offset=(0 -1 0 0 -1 0 0 -1 0 2 0 0);gamma=1;;
  bone_thrall) heights=(81 80 82 81 80 82 72 81 86 74 66 75);offset=(0 0 0 0 0 0 0 -1 -1 1 1 1); gamma=1;;
  ossuary_lamb) heights=(63 62 61 62 62 63 52 60 56 46 53 60);offset=(0 0 0 0 0 0 0 -2 0 1 1 0); gamma=1;;
 esac
 for i in {0..11};do
  a=$((i%3));b=$((i/3))
  # Midpoints between the neighbouring characters. Tip of the extended sword enters the first gutter.
  left=(0 362 724);right=(362 724 1086);top=$((b*362));bottom=$((top+362))
  if [[ $b = 3 && $role = bone_thrall ]];then left[1]=343;right[0]=343; elif [[ $b = 3 && $role = crypt_guard ]];then left[1]=380;right[0]=380; elif [[ $b = 3 && $role = skeleton ]];then left[1]=413;right[0]=413;fi
  crop="$((right[a]-left[a]))x$((bottom-top))+${left[a]}+$top"
  file="$stage/$i.png"
  magick "$source" -crop "$crop" +repage -background none -channel A -level 16%,92% +channel -trim +repage -filter Lanczos -resize "90x${heights[i]}" -channel A -level 13%,85% +channel -trim +repage -channel RGB -gamma "$gamma" +channel -depth 8 "$file"
  read -r w h < <(magick identify -format '%w %h\n' "$file")
  x=$(((96-w)/2+offset[i]));y=$((93-h))
  echo "$role $i ${w}x$h at $x,$y"
  ((x>=2 && x+w<=94 && y>=2))
  parts+=("$file" -geometry "+$((i%6*96+x))+$((i/6*96+y))" -composite)
 done
 magick -size 576x192 xc:none "${parts[@]}" -depth 8 -strip "$stage/new.png"
 magick \( "$stage/in.webp" -crop 576x96+0+0 +repage \) "$stage/new.png" \( "$stage/in.webp" -crop 576x192+0+288 +repage \) -append -strip -depth 8 -define webp:exact=true -define webp:lossless=true -define webp:method=6 "$role-v3.webp"
 base64 -w0 "$role-v3.webp" >"$role-v3.webp.b64"
done
