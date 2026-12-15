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
  bone_warden) heights=(79 78 80 79 78 80 87 86 66 61 66 79);offset=(-1 -2 -2 -2 -2 -2 -1 0 0 0 0 -1);;
  *) exit 2;;
 esac
 for i in {0..11};do
  a=$((i%3));b=$((i/3))
  left=(0 362 724);right=(362 724 1086);top=$((b*362));bottom=$((top+362))
  crop="$((right[a]-left[a]))x$((bottom-top))+${left[a]}+$top"
  file="$stage/$i.png"
  magick "$source" -crop "$crop" +repage -background none -channel A -level 33%,94% +channel -trim +repage -filter Lanczos -resize "90x${heights[i]}" -channel A -level 13%,85% +channel -trim +repage -depth 8 "$file"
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
