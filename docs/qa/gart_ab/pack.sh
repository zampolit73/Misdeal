#!/usr/bin/env bash
# ImageMagick 7.1.1-43. Technical extraction of the two passing poses.
set -euo pipefail
echo '38cb7575b7f45aea50dabb989549fedc54fe27661e75278508f45298711678bb  base.webp
2032a372ddc61788578a5e5cd16a5ba4b3e30ad400401c7525791e5078cac3da  passing.png' | sha256sum -c -
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
for row in 0 1; do
    x=$((8+3*row))
    rect=34x44+35+38
    if [[ "$row" == 1 ]]; then rect=26x41+33+39; fi
    magick -size 96x96 xc:none \( passing.png -crop "887x887+0+$((row*887))" +repage \
        -channel A -threshold 50% +channel -background none -alpha background -trim +repage -sample x80 \) \
        -geometry "+$x+13" -composite -crop "$rect" +repage "png32:$temp/arm$row.png"
done
# Copy each trimmed arm including the transparent gap under the hand.
magick base.webp -define compose:outside-overlay=false -compose src \
    "$temp/arm0.png" -geometry +131+134 -composite \
    "$temp/arm1.png" -geometry +417+135 -composite \
    -define webp:lossless=true -define webp:exact=true -quality 100 gart_v21.webp
base64 -w0 gart_v21.webp >gart_v21.webp.b64
