#!/usr/bin/env bash
set -euo pipefail

install_dir="${1:?provide the Godot installation directory}"
release='4.7.2-stable'
binary="Godot_v${release}_linux.x86_64"
checksum='cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4'
archive='/tmp/godot.zip'

curl --fail --retry 3 -L "https://github.com/godotengine/godot/releases/download/${release}/${binary}.zip" -o "$archive"
printf '%s  %s\n' "$checksum" "$archive" | sha256sum -c -
unzip -q "$archive" -d "$install_dir"
chmod +x "$install_dir/$binary"
