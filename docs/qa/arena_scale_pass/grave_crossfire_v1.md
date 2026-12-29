# Grave Crossfire V1 · approved for Act I · 29 December 2026

The owner approved the forked grave road in `Misdeal_Grave_Crossfire_AB.mp4` for main on 29 December 2026. The comparison is preserved on `visual/grave-crossfire-v1` at `0b2ea16dcf1cea75d8c43c2cb6ac49cc504d1212`. Main uses the same art and battle code. Check the silhouettes of the archers against the right brazier and the mage above the left rut at the first exchange.

## Artwork

The only source was the project plate `assets/pixel/battle/arenas/arena_redraw_v2/grave_crossfire.webp` at `e526965e6997015c0f527aaa2ee0905baa128dbe`, SHA-256 `01995c0fc1618255e2acc08c75c5297d043b26b7ad7d5325afb0dbf39ecb762d`. ImageGen edit brief, condensed from the original prompt:

> Keep the locked camera, night valley, tower, shelter, banners, fire baskets and the existing fighting band open. Bring the moonlit muddy cart track from the gap to the foreground. Replace the parade-square grid with a fork, worn earth and wet ruts. Place a leaning chipped marker and cart wheel beside the fence, low gravestones at the corners. No combatants or text.

OpenAI ImageGen output `exec-735160b2-bd37-4c24-855e-387019a4f584.png`, 1672×941, SHA-256 `0c84d5b4446bd22f9ac32f3c91153ff9bcf4fe4fc073fdab64dea2da13a5f6fc`. Lanczos resize once to 1280×720 and lossless WebP encode. The exact resource hash is in THIRD_PARTY_ASSETS.json. Project-origin inputs only. Existing rights review applies before any distribution.

## Behaviour

Only the explicit grave_crossfire encounter selects V1. The plain arena ID retains the original A texture. Both paths use the grave_crossfire light and valley profile. No changes to formations, attacks, simulation, campaign data, rewards, HUD or camera.

## Reproduce

Use separate, fresh output directories and profiles on Linux. Run from the imported project with a graphical display. The first 156 frames show the bare plate. The player side consists of Ranger, Knight, Mage and Jack. The opposing force uses the encounter as authored. The runner starts the combat plan at sample 105 with seed 713 and observes the outcome.

```sh
output=$(mktemp -d)
for variant in A B; do
    dir="$output/$variant"
    mkdir -p "$dir/profile"
    XDG_DATA_HOME="$dir/profile" godot --path . --fixed-fps 60 --disable-vsync --audio-driver Dummy \
        --resolution 1280x720 --write-movie "$dir/full.avi" \
        --script res://scripts/dev/grave_crossfire_review.gd -- "$dir" "$variant"
done
cmp "$output/A/fight.jsonl" "$output/B/fight.jsonl"
```

For 960×540 use that window size, omit --write-movie and append --small after the variant. Compare traces within each size. The bare-plate lead-in is shorter in small mode.

## Checks

Local Godot 4.8 stable, Linux, GL Compatibility via Mesa. The project target remains 4.7.x. The arena scale smoke passed 95 checks. Campaign planning passed 22 encounters and the second-wave transition. At 960×540 both complete logs match byte for byte (845 state samples, 31 damage events, victory at sample 806). The first local load lacked generated import metadata for battle UI textures. Restored the matching import data in the capture workspace before recording. No import changes for existing assets are included.

A complete 1280×720 run for each variant produced 1,011 frames per recording and identical battle traces (SHA-256 `7b26acae2b4464e0bf47c1c6c830148a57bcc5cfeb56729d6848377d3c76efcb`). Both runs again logged 845 states, 31 damage events and victory at sample 806. Each PNG run matched its full recording throughout the selected interval.

The 21.2-second review clip uses a 4.2-second wipe comparison of the two empty arenas followed by two matched 8.5-second extracts from the 1280×720 PNG recordings, frames 160–669 inclusive. The PNG writers timed out after the selected intervals. No incomplete frames are in the edit. The intro uses the project's outdoor ambience and the combat sections retain their captured game sound.
