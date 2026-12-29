# Gallows Volley V1 · approved for Act I · 29 December 2026

The owner approved the paving shown in `Misdeal_Gallows_Volley_AB.mp4` on 29 December 2026. The comparison remains on `visual/gallows-volley-v1` at `5a2e190863ef7b60debc061ab5836cd2d9feb91d`. The approved floor removes the red reticle beneath the fighters. The nooses, ravens, moon, castle and existing animated light anchors are retained. A rope with a cuff and a snapped arrow sit at the near edges. The old painting remains available through the plain `gallows` ID. Only `gallows_volley` on that arena selects the new resource. No new runtime layer, collision, actor, HUD or balance change. The D337 run card remains unchanged.

## Provenance

- Original project input `assets/pixel/battle/arenas/arena_redraw_v2/gallows.webp`, SHA-256 `6fa27f841cbca614702448f556a9b34552fdef85ffd9e27c817add21c9458796`. The capture session started from `6be842e268a19c5293d5bd2a84f9b02d9bd4ef5e`. The branch includes the subsequent Archive 4.1 change at `8ae072b9efb062688d97078786f77fca8ae495e4`.
- OpenAI ImageGen edit `exec-c59bf36e-eb1d-46ea-9b9f-4c74faa02edd.png`, SHA-256 `1a11ec4f52c7e7f00f2abc9007ad22576ac2cf5d2a31f245a97534381e26df90`. Sole image reference was the project painting. Brief condensed from the original prompt below.
- Resize the generated plate once to 1280×720 with Lanczos. Composite just the paving over the source with a 4 px feather and save a single lossless WebP. The top 360 rows are pixel identical to the original. Exact output hash in THIRD_PARTY_ASSETS.json. The comparison covers the gameplay artwork only. Review the release package separately.

> Remove the entire painted floor emblem. Use broad staggered wet graphite flagstones, softened diagonal wear, subdued cool light and warm edges. Keep the center clear. Set a frayed rope and dull cuff on the near left and a broken arrow on the near right. Preserve the night castle, gallows and all four braziers.

## Reproduce the comparison

Run from a Godot project with imported assets on a graphical Linux session. The default of the shared runner remains Grave Crossfire. Use fresh profiles and the following arguments for Gallows Volley. The same Ranger, Knight, Mage and Jack face a skeleton and two bone archers with seed 713. The scripted order starts at sample 105.

```sh
set -eu
output=$(mktemp -d)
for variant in A B
do
    dest="$output/$variant"
    mkdir -p "$dest/profile"
    XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --disable-vsync --fixed-fps 60 \
        --resolution 1280x720 --write-movie "$dest/full.avi" \
        --script res://scripts/dev/grave_crossfire_review.gd -- "$dest" "$variant" --gallows
    alt="$output/alt$variant"
    mkdir -p "$alt/profile"
    XDG_DATA_HOME="$alt/profile" godot --path . --audio-driver Dummy --disable-vsync --fixed-fps 60 \
        --resolution 960x540 --script res://scripts/dev/grave_crossfire_review.gd -- "$alt" "$variant" --gallows --small --alternate
done
cmp "$output/A/fight.jsonl" "$output/B/fight.jsonl"
cmp "$output/altA/fight.jsonl" "$output/altB/fight.jsonl"
```

## Evidence

Local native Godot 4.8 stable with Mesa GL Compatibility. Target project version remains Godot 4.7.x. Both complete state and damage logs matched byte for byte within each pair.

| Formation | Render size | State samples | Damage events | Victory sample |
| --- | --- | ---: | ---: | ---: |
| Standard | 1280×720 | 877 | 31 | 838 |
| Alternate | 960×540 | 802 | 28 | 763 |

The 33.2 second review film `Misdeal_Gallows_Volley_AB.mp4` opens on a 4.2 second matched wipe of the arena and then shows the standard formation twice at 60 fps, source frames 160–1029 inclusive. Original game ambience under the wipe and captured game audio during combat. Check sample 307 in both variants. The lower archer's health bar crosses the upper archer's face in the standard formation. The issue already appears in A. Keep this separate from floor approval.

Local headless checks passed for arena selection (113/113), 22 campaign encounters, party variants, special fallback and wave handoff.
