#!/usr/bin/env bash
# Linux x86_64. Keep build tools outside the Godot project.
set -euo pipefail
dest=$(realpath -m "${1:?new tools directory}")
mkdir "$dest"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
fetch() {
  local tool=$1 url=$2 digest=$3
  curl -fsSL --retry 3 "$url" -o "$tool.tar.gz"
  echo "$digest  $tool.tar.gz" | sha256sum -c -
  mkdir "$tool"
  tar xzf "$tool.tar.gz" -C "$tool" --no-same-owner
  install -m755 "$(find "$tool" -type f -name "$tool" -print -quit)" "$dest/$tool"
}
fetch hullyeah https://github.com/wrong-nebula/hullyeah/releases/download/v0.4.0/hullyeah-v0.4.0-linux-x86_64.tar.gz 772c232a56312ce4855d66f5ea34df7d39a2e8681815933a3aedc187dc7eaf94
fetch clipen https://github.com/wrong-nebula/clipen/releases/download/v0.6.0/clipen-linux-x86_64-musl.tar.gz db6864b8a6d522de1b142918a99ecf3ff94fedf2669e8523538e1358ebd7b0b5
if [[ ${2:-} == --experimental ]]; then
  fetch bonedry https://github.com/wrong-nebula/bonedry/releases/download/v0.2.0/bonedry-linux-x86_64.tar.gz bfde84eb3750ac05fd2ba50cca4dab8423e83b8ca3776bfcbca9ad2a5cafb1d1
fi
fetch sculta https://github.com/wrong-nebula/sculta/releases/download/v0.5.0/sculta-linux-x86_64-musl.tar.gz 376e6c287dc23b3622499f3f01a407b3445799592fa677d11553ae0c3d2674bc
rev=211fdc43be42782a6597f5432a77b14f6e5b5b29
git init -q jolteon
cd jolteon
git fetch -q --depth=1 https://github.com/wrong-nebula/jolteon.git "$rev"
git checkout -q --detach "$rev"
test "$(git rev-parse HEAD)" = "$rev"
cargo build --locked --release --bin jolteon
install -m755 target/release/jolteon "$dest/jolteon"
